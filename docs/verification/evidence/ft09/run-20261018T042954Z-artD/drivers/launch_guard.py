"""FT-02 v1.0.2 K-18 pre-launch guard (IR-01).

Godot opens the --log-file target for WRITE, creating any missing parent dirs, while the engine is
still setting up and before any game script runs (pinned main.cpp:2325-2340, logger.cpp:144-171).
The in-app SaveRoot check therefore comes too late to protect that path. Verification runs start
Godot only through run(), which:
  1. checks the dir and the log target;
  2. creates the dir;
  3. checks again;
  4. spawns Godot with the canonical path in both --log-file and --verification-dir.
SaveRoot stays as the second check inside the game.

POSIX only (macOS/Linux). The Windows port and its junction/case tests belong to FT-11.

usage:
  python3 -B ft02_launch_guard.py check --vdir DIR [--protect DIR]...
  python3 -B ft02_launch_guard.py run --godot BIN --vdir DIR [--protect DIR]... -- ENGINE_ARGS [++ GAME_ARGS]
  python3 -B ft02_launch_guard.py selftest                 # temp dirs only, never spawns
  python3 -B ft02_launch_guard.py engine-demo --godot BIN  # temp dirs only, real engine with HOME=temp
check/run always protect default_protected(); --protect only adds dirs.
"""
import argparse
import hashlib
import os
import pwd
import stat
import subprocess
import sys
import tempfile

LEGACY = "EnergyFactoryP4"
OWN = "EnergyFactoryFormalF1"
MAX_HOPS = 40


def default_protected(env):
    # Godot's data root is $HOME/Library/Application Support on macOS, and $XDG_DATA_HOME or
    # $HOME/.local/share on Linux. Both the HOME given to the engine and the account's real home
    # are protected.
    homes = {env.get("HOME", ""), pwd.getpwuid(os.getuid()).pw_dir}
    sub = "Library/Application Support" if sys.platform == "darwin" else ".local/share"
    roots = {os.path.join(h, sub) for h in homes if h}
    if sys.platform != "darwin" and env.get("XDG_DATA_HOME", "").startswith("/"):
        roots.add(env["XDG_DATA_HOME"])
    return sorted(os.path.join(r, n) for r in roots for n in (OWN, LEGACY))


def canonical(p):
    # Same walk as src/formal/save/save_root.gd: go segment by segment from the root and follow each
    # link one level at a time, at most 40 hops. A loop or an unreadable link gives None (reject).
    todo = [s for s in p.split("/") if s]
    cur, hops = "/", 0
    while todo:
        seg = todo.pop(0)
        if seg == ".":
            continue
        if seg == "..":
            cur = os.path.dirname(cur)
            continue
        cand = os.path.join(cur, seg)
        if os.path.islink(cand):
            hops += 1
            try:
                tgt = os.readlink(cand)
            except OSError:
                return None
            if hops > MAX_HOPS or not tgt:
                return None
            if tgt.startswith("/"):
                cur = "/"
            todo = [s for s in tgt.split("/") if s] + todo
            continue
        cur = cand
    return cur


def fold(p):
    # Compare without case on every platform. APFS is case-insensitive by default, and a stricter
    # match only rejects more paths.
    return p.casefold().rstrip("/") or "/"


def str_inside(a, b):
    a, b = fold(a), fold(b)
    return a == b or b == "/" or a.startswith(b + "/")


def ident(p):
    try:
        s = os.stat(p)
    except OSError:
        return None
    return s.st_dev, s.st_ino


def id_inside(a, b):
    # True if the canonical path a, or one of its existing ancestors, is the same directory object as
    # b. This catches aliases that strings miss, such as case variants and hard-to-see mounts.
    ib = ident(b)
    x = a
    while ib is not None:
        if ident(x) == ib:
            return True
        if x == "/":
            break
        x = os.path.dirname(x)
    return False


def overlap(c, p):
    return str_inside(c, p) or str_inside(p, c) or id_inside(c, p) or id_inside(p, c)


def check(vdir, protected):
    """-> (canonical vdir, "") if a verification run may start there, else (None, reason). Never writes."""
    if not vdir or not os.path.isabs(vdir):
        return None, "not an absolute path"
    if LEGACY.casefold() in vdir.casefold():
        return None, "path names the legacy demo dir"
    c = canonical(vdir)
    if c is None:
        return None, "cannot canonicalise (link loop or unreadable link)"
    if LEGACY.casefold() in c.casefold():
        return None, "real path names the legacy demo dir"
    for p in protected:
        pc = canonical(p)
        if pc is None:
            return None, "cannot canonicalise protected dir " + p
        if overlap(c, pc):
            return None, "overlaps protected dir " + p
    if os.path.exists(c) and not os.path.isdir(c):
        return None, "exists and is not a directory"
    log = os.path.join(c, "godot.log")
    if os.path.lexists(log):
        st = os.lstat(log)
        if stat.S_ISLNK(st.st_mode):
            return None, "godot.log is a link"
        if not stat.S_ISREG(st.st_mode):
            return None, "godot.log is not a regular file"
        if st.st_nlink > 1:
            return None, "godot.log has another hard link"
    return c, ""


def run(godot, vdir, protected, rest, spawn):
    """-> ("REJECT", reason) with nothing created or spawned, or ("SPAWNED", (argv, exit code))."""
    cut = rest.index("++") if "++" in rest else len(rest)
    engine, game = rest[:cut], rest[cut + 1:]
    for a in engine + game:
        if a.startswith("--log-file") or a.startswith("--verification-dir"):
            return "REJECT", "launcher owns " + a.split("=")[0]
    c, why = check(vdir, protected)
    if c is None:
        return "REJECT", why
    try:
        os.makedirs(c, exist_ok=True)
    except OSError as e:
        return "REJECT", "cannot create: " + type(e).__name__
    c2, why = check(vdir, protected)  # check again now that the dir exists (identity checks apply)
    if c2 != c:
        return "REJECT", why or "real path changed while creating it"
    argv = [godot, "--log-file", os.path.join(c, "godot.log")] + engine + ["++", "--verification-dir=" + c] + game
    return "SPAWNED", (argv, spawn(argv))


# ---------------------------------------------------------------- self-test (temp dirs only)

def put(p, data):
    with open(p, "wb") as f:
        f.write(data)


def tree(root):
    out = {}
    for d, dirs, files in os.walk(root):
        for n in dirs + files:
            p = os.path.join(d, n)
            s = os.lstat(p)
            h = ""
            if stat.S_ISREG(s.st_mode):
                with open(p, "rb") as f:
                    h = hashlib.sha256(f.read()).hexdigest()[:16]
            out[os.path.relpath(p, root)] = (stat.S_IFMT(s.st_mode), s.st_size, s.st_mtime_ns, s.st_nlink, h)
    return out


def tree_diff(a, b):
    return sorted(["+" + k for k in b if k not in a] + ["-" + k for k in a if k not in b] +
                  ["~" + k for k in a if k in b and a[k] != b[k]])


def fixture(T):
    """A stand-in "protected" layout. U and P4 are temp dirs that only mimic the real default dirs."""
    sup = os.path.join(T, "home", "Library", "Application Support")
    U, P4, W = os.path.join(sup, OWN), os.path.join(sup, LEGACY), os.path.join(T, "work")
    for d in (U, P4, W, W + "/lk", W + "/dangle", W + "/dirlog/godot.log", W + "/hard", W + "/exist", W + "/target"):
        os.makedirs(d)
    put(U + "/save.json", b"U-SAVE\n")
    put(U + "/victim.txt", b"VICTIM\n")
    put(P4 + "/save.json", b"P4-SAVE\n")
    put(W + "/afile", b"x\n")
    put(W + "/exist/godot.log", b"old run\n")
    os.symlink(U, W + "/alias_u")
    os.symlink("../home/Library/Application Support/" + OWN, W + "/alias_rel")
    os.symlink(os.path.join(T, "home"), W + "/alias_home")
    os.symlink(os.path.join(T, "home", "Library"), W + "/mid")
    os.symlink(P4, W + "/alias_p4")
    os.symlink(W + "/loop_b", W + "/loop_a")
    os.symlink(W + "/loop_a", W + "/loop_b")
    os.symlink(U + "/victim.txt", W + "/lk/godot.log")
    os.symlink(U + "/new.log", W + "/dangle/godot.log")
    os.link(U + "/save.json", W + "/hard/godot.log")
    os.symlink(W + "/target", W + "/alias_safe")
    return U, P4, W


def selftest():
    T = os.path.realpath(tempfile.mkdtemp(prefix="ft02-guard-"))
    U, P4, W = fixture(T)
    sup = os.path.dirname(U)
    rej = [
        ("relative path", "work/new", []),
        ("vdir = protected U", U, []),
        ("vdir inside U (absent subdir)", U + "/run1", []),
        ("vdir = data root (ancestor of U)", sup, []),
        ("vdir = filesystem root", "/", []),
        ("absolute link alias -> U", W + "/alias_u", []),
        ("relative link alias -> U", W + "/alias_rel", []),
        ("link alias -> ancestor of U", W + "/alias_home", []),
        ("link in a middle segment, into U", W + "/mid/Application Support/" + OWN + "/run1", []),
        ("dot-dot into U", W + "/../home/Library/Application Support/" + OWN, []),
        ("case variant of U", sup + "/" + OWN.lower() + "/run1", []),
        ("raw path names legacy dir", W + "/" + LEGACY + "-copy", []),
        ("link alias -> P4", W + "/alias_p4", []),
        ("link loop", W + "/loop_a/x", []),
        ("godot.log is a link to a protected file", W + "/lk", []),
        ("godot.log is a dangling link into U", W + "/dangle", []),
        ("godot.log is a directory", W + "/dirlog", []),
        ("godot.log is a hard link of a protected file", W + "/hard", []),
        ("vdir is a regular file", W + "/afile", []),
        ("caller passes its own --log-file", W + "/new2", ["--log-file", U + "/godot.log"]),
        ("caller passes its own --verification-dir", W + "/new3", ["++", "--verification-dir=" + U]),
    ]
    ok = [
        ("control: absent safe dir", W + "/new1", W + "/new1"),
        ("control: safe dir with a regular godot.log", W + "/exist", W + "/exist"),
        ("control: link alias -> safe dir (argv uses the real path)", W + "/alias_safe", W + "/target"),
    ]
    before = tree(os.path.join(T, "home"))
    calls = []
    fails = 0

    def spawn(argv):
        calls.append(argv)
        return 0

    def show(s):
        return s.replace(T, "$T")

    print("T = <temp>; protected = [$T/home/.../%s, $T/home/.../%s]" % (OWN, LEGACY))
    for name, vdir, rest in rej:
        existed = os.path.lexists(vdir) if os.path.isabs(vdir) else None
        n = len(calls)
        res, why = run("GODOT", vdir, [U, P4], rest, spawn)
        good = res == "REJECT" and len(calls) == n and (existed is None or os.path.lexists(vdir) == existed)
        fails += not good
        print("%s REJECT-expected  %-48s -> %s: %s" % ("PASS" if good else "FAIL", name, res, show(str(why))))
    for name, vdir, real in ok:
        res, out = run("GODOT", vdir, [U, P4], ["--headless", "++", "--x"], spawn)
        want = ["GODOT", "--log-file", real + "/godot.log", "--headless", "++", "--verification-dir=" + real, "--x"]
        good = res == "SPAWNED" and out[0] == want
        fails += not good
        print("%s SPAWN-expected   %-48s -> %s: %s" % ("PASS" if good else "FAIL", name, res, show(" ".join(out[0]) if res == "SPAWNED" else out)))
    after = tree(os.path.join(T, "home"))
    d = tree_diff(before, after)
    fails += bool(d)
    print("%s protected tree $T/home unchanged: %d entries, diff=%s" % ("PASS" if not d else "FAIL", len(after), d))
    print("default_protected(env) =", default_protected(os.environ))
    print("selftest:", "ALL PASS" if not fails else "%d FAIL" % fails)
    return 0 if not fails else 1


def engine_demo(godot):
    """IR-01 counterexample on the real engine, temp dirs only. Phase A uses the v1.0.1 argv with no
    pre-launch check; phase B runs the same targets through run()."""
    quit_gd = b'extends SceneTree\n\n\nfunc _init() -> void:\n\tprint("ft02-logprobe")\n\tquit()\n'
    fails = 0
    for phase in ("A_unguarded_v101_argv", "B_guarded"):
        T = os.path.realpath(tempfile.mkdtemp(prefix="ft02-ir01-"))
        U, P4, W = fixture(T)
        put(U + "/godot.log", b"PRE-EXISTING U LOG\n")
        proj = os.path.join(T, "proj")
        os.makedirs(proj)
        put(proj + "/project.godot", b'config_version=5\n\n[application]\n\nconfig/name="FT02 IR01 log probe"\n')
        put(proj + "/quit.gd", quit_gd)
        env = dict(os.environ, HOME=os.path.join(T, "ghome"))
        engine = ["--headless", "--path", proj, "--script", "res://quit.gd"]

        def spawn(argv):
            return subprocess.run(argv, env=env, capture_output=True, timeout=120).returncode

        targets = [("A1 link alias -> U", W + "/alias_u"), ("A2 absent subdir of U", U + "/run1"),
                   ("A3 godot.log link -> U/victim.txt", W + "/lk")]
        if phase.startswith("B"):
            targets.append(("B4 control: safe absent dir", W + "/new1"))
        for name, vdir in targets:
            b = tree(os.path.join(T, "home"))
            if phase.startswith("A"):
                argv = [godot, "--log-file", vdir + "/godot.log"] + engine + ["++", "--verification-dir=" + vdir]
                res, why = "SPAWNED", (argv, spawn(argv))
            else:
                res, why = run(godot, vdir, [U, P4], engine, spawn)
            d = tree_diff(b, tree(os.path.join(T, "home")))
            extra = ""
            if res == "SPAWNED":
                extra = " exit=%d" % why[1]
                why = ""
            if name.startswith("B4"):
                lg = W + "/new1/godot.log"
                has = os.path.isfile(lg) and not os.path.islink(lg) and b"ft02-logprobe" in open(lg, "rb").read()
                extra += " vdir_log_regular_with_probe_line=%s" % has
                good = res == "SPAWNED" and has and not d
            elif phase.startswith("B"):
                good = res == "REJECT" and not d
            else:
                good = bool(d)  # the counterexample: the protected stand-in is changed before any game check
            fails += not good
            print("%s %s %-36s -> %s%s %s protected_diff=%s" % ("PASS" if good else "FAIL", phase, name, res, extra,
                                                               str(why).replace(T, "$T"), d))
        if phase.startswith("A"):
            print("   A: $T/home/.../%s/godot.log first bytes now: %r" % (OWN, open(U + "/godot.log", "rb").read()[:18]))
            print("   A: $T/home/.../%s/victim.txt first bytes now: %r" % (OWN, open(U + "/victim.txt", "rb").read()[:18]))
    print("engine-demo:", "ALL PASS" if not fails else "%d FAIL" % fails)
    return 0 if not fails else 1


def main():
    a = sys.argv[1:]
    cut = a.index("--") if "--" in a else len(a)
    opts, rest = a[:cut], a[cut + 1:]
    ap = argparse.ArgumentParser()
    ap.add_argument("mode", choices=["check", "run", "selftest", "engine-demo"])
    ap.add_argument("--vdir")
    ap.add_argument("--godot")
    ap.add_argument("--protect", action="append", default=[])
    o = ap.parse_args(opts)
    if o.mode == "selftest":
        raise SystemExit(selftest())
    if o.mode == "engine-demo":
        raise SystemExit(engine_demo(o.godot))
    protected = default_protected(os.environ) + o.protect
    if o.mode == "check":
        c, why = check(o.vdir, protected)
        print("OK " + c if c else "REJECT " + why)
        raise SystemExit(0 if c else 2)
    res, out = run(o.godot, o.vdir, protected, rest, lambda argv: subprocess.call(argv))
    if res == "REJECT":
        print("REJECT " + out)
        raise SystemExit(2)
    raise SystemExit(out[1])


if __name__ == "__main__":
    main()
