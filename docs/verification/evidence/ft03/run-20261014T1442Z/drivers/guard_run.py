"""FT-03 S9: start Godot only through the FT-02 v1.0.2 pre-launch guard (docs/ft02/ft02_launch_guard.py run()),
and record the exact argv the guard built.
usage: guard_run.py <guard.py> <godot-bin> <vdir> <argv-out> [ENGINE_ARGS...] [++ GAME_ARGS...]
Protected dirs = guard.default_protected(os.environ) (own + legacy dir under both the HOME given to the
engine and the account's real home). Exit 2 on REJECT (nothing created or spawned), else Godot's exit code."""
import importlib.util
import os
import subprocess
import sys

spec = importlib.util.spec_from_file_location("ft02_launch_guard", sys.argv[1])
g = importlib.util.module_from_spec(spec)
spec.loader.exec_module(g)
godot, vdir, argv_out = sys.argv[2], sys.argv[3], sys.argv[4]
rest = sys.argv[5:]


def spawn(argv):
    with open(argv_out, "w") as f:
        f.write("\n".join(argv) + "\n")
    sys.stdout.flush()
    return subprocess.call(argv)


res, out = g.run(godot, vdir, g.default_protected(os.environ), rest, spawn)
if res == "REJECT":
    print("GUARD REJECT " + out)
    sys.exit(2)
print("GUARD SPAWNED exit=%d" % out[1])
sys.exit(out[1])
