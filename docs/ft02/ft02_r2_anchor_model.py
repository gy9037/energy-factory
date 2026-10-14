"""FT-02 v1.0.2 R2 author check: executable logic model of the time-anchor state machine (§10).

Pure Python 3. Simulated wall clock (int ms) and monotonic clock (int us), a toy deterministic tick,
an in-memory generation store (sha256 envelopes, seq high-water mark, §9.4 load selection with quarantine)
with commit-failure and kill injection. No Godot, no files except --output.
This models the PROPOSED protocol; it is NOT product code, NOT a platform clock/sleep test, NOT an
independent test. Real sleep/Windows behaviour stays open for FT-11.
v1.0.2: IR-02 online ticks run on a candidate (save-triggering ticks are published only after commit);
IR-03 load invariants (problems()) plus hash-valid relational-error rejection cases.

usage: python3 -B ft02_r2_anchor_model.py --output <out.json>
"""
import argparse
import copy
import hashlib
import json

BATCH = 3600                 # ticks per catch-up commit (proposal value)
LONG_FRAME_US = 5_000_000    # candidate: one frame >= 5 s of monotonic time enters recovery
DRIFT_MS = 2_000             # candidate: |d_wall - d_mono| > 2 s in one frame enters recovery
SAVE_EVERY = 15              # U-13: periodic save every 15 committed online ticks
A0 = 1_791_900_000_000       # an epoch-ms anchor of realistic magnitude
H = 3_600_000
CAPS = {28800: "8h", 57600: "16h", 86400: "24h"}
MAXI = (1 << 53) - 1         # integer range of every time/count field (JSON-safe)
MONEY = 1 << 62              # |coins| bound in the toy state
JOB_KEYS = {"job", "start_t", "target_t", "start_anchor", "trunc", "credit", "wall0", "rep_ticks", "rep_coins"}
REPORT_KEYS = {"job", "ticks", "coins", "trunc", "credit", "bankrupt", "dropped_ticks"}
FAILS = []


class Crash(Exception):
    pass


def check(cond, msg):
    if not cond:
        FAILS.append(msg)


def income(k):
    return 1_000_000 + (k % 7) * 1000          # uC; depends on t so duplicates/omissions change sums


def tick(st, stats):
    """One tick on st. Returns True if it produced a save-worthy event (§9.7)."""
    stats["calls"] += 1
    k = st["t"]
    st["coins"] += income(k)
    st["chain"] = (st["chain"] * 1000003 + k + 1) % (1 << 61)
    st["t"] = k + 1
    ev = False
    if st["bankrupt_at"] == k:
        st["bankrupt"] = 1                     # stands in for "second aid failure" (§6)
        ev = True
    if st["repair_at"] == k:
        st["repairs"] += 1                     # stands in for "repair finished" (§9.7 event save)
        ev = True
    return ev


def ref(t0, t1, chain=0):
    coins = 0
    for k in range(t0, t1):
        coins += income(k)
        chain = (chain * 1000003 + k + 1) % (1 << 61)
    return coins, chain


def initial(anchor=A0, cap_s=28800, t=0, bankrupt=0, bankrupt_at=None, repair_at=None):
    return dict(t=t, anchor=anchor, coins=2_000_000_000, chain=0, round=0, bankrupt=bankrupt,
                bankrupt_at=bankrupt_at, cap_s=cap_s, catchup=None, last_report=None, next_job=1,
                repairs=0, repair_at=repair_at)


def isint(v, lo=0, hi=MAXI):
    return type(v) is int and lo <= v <= hi        # bool and float are rejected


def problems(st):
    """§10.1 load invariants (v1.0.2, IR-03). Returns every violated rule; empty list = valid."""
    p = []
    if type(st) is not dict:
        return ["state type"]
    for k in ("t", "anchor", "round", "repairs"):
        if not isint(st.get(k)):
            p.append("int range " + k)
    if not isint(st.get("next_job"), 1):
        p.append("int range next_job")
    if not isint(st.get("bankrupt"), 0, 1):
        p.append("bankrupt not 0/1")
    if not isint(st.get("coins"), -MONEY, MONEY):
        p.append("int range coins")
    if not isint(st.get("chain"), 0, (1 << 61) - 1):
        p.append("int range chain")
    if st.get("cap_s") not in CAPS or type(st.get("cap_s")) is not int:
        p.append("cap_s not a content cap")
    for k in ("bankrupt_at", "repair_at"):             # model-only test hooks
        if st.get(k) is not None and not isint(st[k]):
            p.append("int range " + k)
    j, lr = st.get("catchup"), st.get("last_report")
    if j is not None and (type(j) is not dict or set(j) != JOB_KEYS):
        p.append("job keys")
    if lr is not None and (type(lr) is not dict or set(lr) != REPORT_KEYS):
        p.append("report keys")
    if p:
        return p
    if j is not None:
        for k in sorted(JOB_KEYS - {"rep_coins"}):
            if not isint(j[k], 1 if k == "job" else 0):
                p.append("job int range " + k)
        if not isint(j["rep_coins"], -MONEY, MONEY):
            p.append("job int range rep_coins")
    if lr is not None:
        for k in ("job", "ticks", "trunc", "credit", "dropped_ticks"):
            if not isint(lr[k], 1 if k == "job" else 0):
                p.append("report int range " + k)
        if not isint(lr["bankrupt"], 0, 1):
            p.append("report bankrupt not 0/1")
        if not isint(lr["coins"], -MONEY, MONEY):
            p.append("report int range coins")
    if p:
        return p
    cap = st["cap_s"] * 1000
    if j is not None:
        if st["bankrupt"]:
            p.append("bankrupt save holds a job")
        if j["job"] != st["next_job"] - 1:
            p.append("job != next_job - 1")
        if not 1000 <= j["credit"] <= cap:
            p.append("credit not in [1000, cap_ms]")
        if j["trunc"] > 0 and j["credit"] != cap:
            p.append("trunc > 0 but credit != cap_ms")
        if j["wall0"] - j["start_anchor"] != j["credit"] + j["trunc"]:
            p.append("wall0 - start_anchor != credit + trunc")
        if j["target_t"] - j["start_t"] != j["credit"] // 1000:
            p.append("target_t - start_t != credit // 1000")
        if not j["start_t"] <= st["t"] <= j["target_t"]:
            p.append("t not in [start_t, target_t]")
        if j["rep_ticks"] != st["t"] - j["start_t"]:
            p.append("rep_ticks != t - start_t")
        if st["anchor"] != j["start_anchor"] + j["trunc"] + (st["t"] - j["start_t"]) * 1000:
            p.append("job anchor identity")
    if lr is not None:
        if lr["job"] >= st["next_job"]:
            p.append("report job >= next_job")
        if j is not None and lr["job"] >= j["job"]:
            p.append("report job >= running job")
        if lr["credit"] < 1000:
            p.append("report credit < 1000")
        if lr["ticks"] + lr["dropped_ticks"] != lr["credit"] // 1000:
            p.append("report ticks + dropped != credit // 1000")
        if lr["dropped_ticks"] > 0 and not lr["bankrupt"]:
            p.append("report dropped ticks without bankrupt")
    return p


def validate(st):
    p = problems(st)
    if p:
        raise ValueError("; ".join(p))


def sha(text):
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def envelope(st, seq):
    payload = json.dumps(dict(st, seq=seq), sort_keys=True)
    return json.dumps(dict(payload=payload, sha256=sha(payload)), sort_keys=True)


def load_env(text, seq):
    """§9.4 per-file check: envelope hash, payload seq == file seq, then the §10.1 invariants."""
    e = json.loads(text)
    if sha(e["payload"]) != e["sha256"]:
        return "invalid", ["envelope sha256"], None
    st = json.loads(e["payload"])
    if st.pop("seq", None) != seq:
        return "invalid", ["payload seq != file seq"], None
    p = problems(st)
    return ("invalid" if p else "valid"), p, st


class Clock:
    def __init__(self, wall, mono=10_000_000):
        self.wall, self.mono = wall, mono

    def adv(self, dw_ms, dm_us):
        self.wall += dw_ms
        self.mono += dm_us


class Store:
    def __init__(self, st):
        self.gens, self.seqs, self.kinds = [], [], []   # committed envelopes, their file seq, commit kind
        self.quarantine = []           # (seq, reasons) of generations rejected by §9.4 load selection
        self.seq_hw = 0                # §9.2 high-water mark: a failed attempt still consumes its seq
        self.attempts = []             # (kind, seq, ok) of every commit attempt
        self.fail = 0
        self.kill = None               # (phase, kind, nth) -> raise Crash
        self.seen = {}
        self.inject(st, "init")

    def inject(self, st, kind):
        """Write a generation without validating it (init, or a test's hash-valid bad payload)."""
        self.seq_hw += 1
        env = envelope(st, self.seq_hw)
        self.gens.append(env)
        self.seqs.append(self.seq_hw)
        self.kinds.append(kind)
        return env

    def disk(self):
        """§9.4: highest valid generation; higher invalid ones move to quarantine (seq stays counted)."""
        while self.gens:
            verdict, why, st = load_env(self.gens[-1], self.seqs[-1])
            if verdict == "valid":
                return st
            self.quarantine.append((self.seqs[-1], why))
            self.gens.pop(), self.seqs.pop(), self.kinds.pop()
        raise ValueError("no valid generation")

    def states(self):
        return [load_env(g, n)[2] for g, n in zip(self.gens, self.seqs)]

    def payload(self, i):
        return load_env(self.gens[i], self.seqs[i])[2]

    def commit(self, cand, kind):
        n = self.seen[kind] = self.seen.get(kind, 0) + 1
        self.seq_hw += 1
        seq = self.seq_hw
        if self.kill == ("before", kind, n):
            raise Crash()
        if self.fail:
            self.fail -= 1
            self.attempts.append((kind, seq, False))
            return False
        validate(cand)
        self.gens.append(envelope(cand, seq))
        self.seqs.append(seq)
        self.kinds.append(kind)
        self.attempts.append((kind, seq, True))
        if self.kill == ("after", kind, n):
            raise Crash()              # renamed on disk, never swapped into memory
        return True


class Session:
    def __init__(self, store, clk, stats):
        self.s, self.clk, self.stats = store, clk, stats
        self.mem = self.pending = self.pending_kind = self.mode = None
        self.acc = self.since_save = self.mono_last = self.wall_last = 0
        self.calc = []
        self.shown = dict(ticks=0, coins=0)    # report = committed batches only

    def open(self):
        self.mem = self.s.disk()
        if self.mem["bankrupt"]:
            self.mode = "BANKRUPT"            # persisted bankrupt checked first: no catch-up job
            return
        self.recover()

    def commit(self, cand, kind):
        if self.s.commit(cand, kind):          # every candidate is a full copy, so memory == disk now
            self.mem, self.pending, self.pending_kind, self.since_save = cand, None, None, 0
            return True
        self.mode, self.pending, self.pending_kind = "HALTED", cand, kind
        return False

    def display(self):
        """What the player sees: always the published memory state, never a pending candidate."""
        return dict(source="memory", t=self.mem["t"], coins=self.mem["coins"], round=self.mem["round"],
                    bankrupt=self.mem["bankrupt"], repairs=self.mem["repairs"],
                    footer="保存故障·重试" if self.mode == "HALTED" else "")

    def enter_online(self):
        self.mode, self.acc = "ONLINE", 0
        self.mono_last, self.wall_last = self.clk.mono, self.clk.wall

    def recover(self):
        self.mode = "RECOVERING"
        while True:
            if self.mem["catchup"]:
                if not self.run_job():
                    return
                if self.mem["bankrupt"]:
                    self.mode = "BANKRUPT"
                    return
                continue
            now = self.clk.wall
            gap = max(0, now - self.mem["anchor"])
            cap = self.mem["cap_s"] * 1000
            credit = min(gap, cap)
            trunc = gap - credit
            n = credit // 1000
            self.calc.append(dict(gap_ms=gap, cap_ms=cap, credit_ms=credit, truncated_ms=trunc, ticks=n,
                                  applied_ms=n * 1000, remainder_ms=credit % 1000))
            if n == 0:
                break
            cand = copy.deepcopy(self.mem)
            cand["anchor"] += trunc
            cand["catchup"] = dict(job=cand["next_job"], start_t=cand["t"], target_t=cand["t"] + n,
                                   start_anchor=self.mem["anchor"], trunc=trunc, credit=credit, wall0=now,
                                   rep_ticks=0, rep_coins=0)
            cand["next_job"] += 1
            if not self.commit(cand, "C0"):
                return
            self.since_save = 0
        self.enter_online()

    def run_job(self):
        while self.mem["catchup"]:
            cand = copy.deepcopy(self.mem)
            j = cand["catchup"]
            c0, ran = cand["coins"], 0
            for _ in range(min(BATCH, j["target_t"] - cand["t"])):
                tick(cand, self.stats)
                ran += 1
                if cand["bankrupt"]:
                    break
            cand["anchor"] += ran * 1000
            j["rep_ticks"] += ran
            j["rep_coins"] += cand["coins"] - c0
            if cand["t"] == j["target_t"] or cand["bankrupt"]:
                cand["last_report"] = dict(job=j["job"], ticks=j["rep_ticks"], coins=j["rep_coins"], trunc=j["trunc"],
                                           credit=j["credit"], bankrupt=cand["bankrupt"],
                                           dropped_ticks=j["target_t"] - cand["t"])
                cand["catchup"] = None
            if not self.commit(cand, "batch"):
                return False
            self.shown["ticks"] += ran
            self.shown["coins"] += cand["coins"] - c0
        return True

    def frame(self, resume=False):
        if self.mode != "ONLINE":
            return
        dm, dw = self.clk.mono - self.mono_last, self.clk.wall - self.wall_last
        self.mono_last, self.wall_last = self.clk.mono, self.clk.wall
        if resume or dm < 0 or dm >= LONG_FRAME_US or abs(dw - dm // 1000) > DRIFT_MS:
            self.acc = 0                       # this frame's mono and the sub-tick remainder are NOT consumed
            self.recover()                     # amount comes from wall - anchor, capped
            return
        self.acc += dm
        while self.acc >= 1_000_000:
            self.acc -= 1_000_000
            cand = copy.deepcopy(self.mem)     # IR-02: every online tick runs on a candidate
            ev = tick(cand, self.stats)
            cand["anchor"] += 1000
            if not ev and self.since_save + 1 < SAVE_EVERY:
                self.mem = cand                # no save due: publish now (memory leads disk by <= 14 ticks)
                self.since_save += 1
                check(self.since_save == self.mem["t"] - self.s.disk()["t"] < SAVE_EVERY, "online lead over disk")
                continue
            if not self.commit(cand, "event" if ev else "periodic"):
                return                         # memory keeps the pre-tick state; cand is the frozen pending
            if self.mem["bankrupt"]:
                self.mode = "BANKRUPT"
                return

    def run_online(self, seconds, step_ms=16):
        total = seconds * 1000                 # exactly `seconds` of both clocks, 16 ms frames + one remainder frame
        for _ in range(total // step_ms):
            self.clk.adv(step_ms, step_ms * 1000)
            self.frame()
        if total % step_ms:
            self.clk.adv(total % step_ms, (total % step_ms) * 1000)
            self.frame()

    def exit(self):
        if self.mode == "ONLINE":
            self.commit(copy.deepcopy(self.mem), "exit")

    def new_round_candidate(self):
        c = copy.deepcopy(self.mem)            # mem is still the pre-round committed state
        c.update(coins=2_000_000_000, bankrupt=0, bankrupt_at=None, round=c["round"] + 1, catchup=None,
                 anchor=max(self.clk.wall, self.mem["anchor"]))
        return c

    def new_round(self):
        if self.mode not in ("BANKRUPT", "ONLINE") and self.pending_kind != "new_round":
            raise RuntimeError("new round not allowed in " + str(self.mode))
        if not self.commit(self.new_round_candidate(), "new_round"):
            return False
        self.enter_online()
        return True

    def retry(self):
        kind, cand = self.pending_kind, self.pending
        if kind == "new_round":
            return self.new_round()            # same reset, anchor rebased to max(now_retry, old anchor)
        if not self.commit(cand, kind):        # fixed payload, ticks not recomputed; only seq (and so the envelope hash) is new
            return False
        if self.mem["bankrupt"]:
            self.mode = "BANKRUPT"
        else:
            self.recover()
        return True


def global_invariants(store, name):
    prev = None
    check(store.seqs == sorted(set(store.seqs)), name + ": generation seqs not strictly increasing")
    for st in store.states():
        validate(st)
        if prev is not None:
            check(st["anchor"] >= prev["anchor"], name + ": anchor decreased on disk")
            check(st["t"] >= prev["t"], name + ": t decreased on disk")
        prev = st


def ledger(store):
    # committed ledger from consecutive generations: batch = offline ticks; periodic/exit = online ticks;
    # C0 / new_round may also carry online ticks still in memory (anchor +1000 each), the rest of their anchor move
    # is truncation (C0) or the rebase over the bankrupt gap (new_round)
    led = dict(offline_ticks=0, online_ticks=0, truncated_ms=0, rebase_ms=0)
    sts = store.states()
    for i in range(1, len(sts)):
        a, b, kind = sts[i - 1], sts[i], store.kinds[i]
        dt, da = b["t"] - a["t"], b["anchor"] - a["anchor"]
        if kind in ("C0", "new_round"):
            led["online_ticks"] += dt
            led["truncated_ms" if kind == "C0" else "rebase_ms"] += da - 1000 * dt
            check(da - 1000 * dt >= 0, kind + ": anchor moved back")
        else:
            check(da == 1000 * dt, kind + ": anchor moved %d ms for %d ticks" % (da, dt))
            led["offline_ticks" if kind == "batch" else "online_ticks"] += dt
    return led


def row(name, store, sess, a_in, dw, dm, t0=0, expect_ticks=None, extra=None):
    d = store.disk()
    global_invariants(store, name)
    coins_ref, chain_ref = ref(t0, d["t"])
    led = ledger(store)
    r = dict(case=name, anchor_in_ms=a_in, d_wall_ms=dw, d_mono=dm, ticks=d["t"] - t0,
             anchor_after_ms=d["anchor"], anchor_delta_ms=d["anchor"] - a_in,
             effective_ms=1000 * led["offline_ticks"], truncated_ms=led["truncated_ms"],
             online_ticks=led["online_ticks"], rebase_ms=led["rebase_ms"],
             coins_delta_uC=d["coins"] - 2_000_000_000 if d["round"] == 0 else None,
             mode=sess.mode, commits=len(store.gens) - 1, tick_calls=sess.stats["calls"], calc_last_open=sess.calc)
    check(r["anchor_delta_ms"] == 1000 * r["ticks"] + r["truncated_ms"] + r["rebase_ms"], name + ": committed anchor identity")
    check(r["ticks"] == led["offline_ticks"] + led["online_ticks"], name + ": ticks not split into offline/online")
    if d["round"] == 0:
        check(d["coins"] - 2_000_000_000 == coins_ref, name + ": coins differ from exact tick sum")
    check(d["chain"] == chain_ref, name + ": tick sequence duplicated or skipped")
    ra = d["repair_at"]
    check(d["repairs"] == (1 if ra is not None and t0 <= ra < d["t"] else 0), name + ": repair event duplicated or lost")
    if expect_ticks is not None:
        check(r["ticks"] == expect_ticks, "%s: ticks %d != %d" % (name, r["ticks"], expect_ticks))
    if extra:
        r.update(extra)
    return r


def offline(name, gap, cap_s=28800, expect=None):
    st = Store(initial(cap_s=cap_s))
    clk = Clock(A0 + gap)
    s = Session(st, clk, dict(calls=0))
    s.open()
    r = row(name, st, s, A0, gap, "进程未运行", expect_ticks=expect)
    check(s.mode == "ONLINE", name + ": not online after recovery")
    check(0 <= clk.wall - st.disk()["anchor"] < 1000 or st.disk()["anchor"] == A0, name + ": lag >= 1000 ms")
    check(r["ticks"] * 1000 == r["effective_ms"] and r["anchor_delta_ms"] == r["truncated_ms"] + 1000 * r["ticks"],
          name + ": anchor identity")
    return r


def cases():
    rows = []
    # unit boundaries
    for g in (0, 999, 1000, 1999):
        rows.append(offline("unit_%dms" % g, g, expect=g // 1000))
    st = Store(initial()); clk = Clock(A0 + 1999); s = Session(st, clk, dict(calls=0)); s.open(); s.exit()
    clk.adv(1, 0); s2 = Session(st, clk, dict(calls=0)); s2.open()
    rows.append(row("unit_1999ms_then_+1ms_reopen", st, s2, A0, 2000, "进程未运行", expect_ticks=2,
                    extra=dict(note="999 ms remainder kept in wall-anchor, credited next time, not lost or doubled")))
    # caps and +-1 ms, plus 8/16/24 h gaps at the base cap
    for cap_s in CAPS:
        for dg in (-1, 0, 1):
            rows.append(offline("cap_%s_gap_cap%+dms" % (CAPS[cap_s], dg), cap_s * 1000 + dg, cap_s,
                                expect=cap_s - (1 if dg < 0 else 0)))
    for hrs in (8, 16, 24):
        rows.append(offline("base_cap_8h_gap_%dh" % hrs, hrs * H, 28800, expect=28800))
    # online paths
    def online_case(name, dw, dm, expect, resume=False, pre=10, post_check=None):
        st = Store(initial()); clk = Clock(A0); s = Session(st, clk, dict(calls=0)); s.open()
        s.run_online(pre)
        a_in = s.mem["anchor"]
        clk.adv(dw, dm)
        s.frame(resume=resume)
        s.run_online(1)
        s.exit()
        r = row(name, st, s, A0, dw, dm, expect_ticks=expect)
        r["anchor_in_ms"] = a_in
        if post_check:
            post_check(r, st, clk, s)
        return r
    rows.append(online_case("online_10s_frames", 0, 0, 11))
    rows.append(online_case("online_stall_3s_both_clocks", 3000, 3_000_000, 14))
    rows.append(online_case("sleep_both_clocks_+9h", 9 * H, 9 * H * 1000, 10 + 28800 + 1,
                            post_check=lambda r, st, clk, s: check(r["truncated_ms"] >= H - 1000, "sleep both: truncation missing")))
    rows.append(online_case("sleep_wall_only_+9h_mono_paused", 9 * H, 16_000, 10 + 28800 + 1))
    rows.append(online_case("wall_jump_forward_2h", 2 * H, 16_000, 10 + 7200 + 1))
    rows.append(online_case("mono_only_anomaly_+5h", 16, 5 * H * 1000, 10 + 1,
                            post_check=lambda r, st, clk, s: check(r["truncated_ms"] == 0, "mono anomaly credited")))
    rows.append(online_case("resume_signal_no_delta", 16, 16_000, 11, resume=True))
    def rollback_check(r, st, clk, s):
        check(st.disk()["anchor"] > clk.wall, "rollback: anchor should stay ahead of wall")
    rows.append(online_case("wall_rollback_-2h", -2 * H, 16_000, 11, post_check=rollback_check))
    # rollback then closed 1 h and 3 h
    st = Store(initial()); clk = Clock(A0); s = Session(st, clk, dict(calls=0)); s.open(); s.run_online(10)
    clk.adv(-2 * H, 16_000); s.frame(); s.run_online(5); s.exit()
    clk.adv(H, 0); s2 = Session(st, clk, dict(calls=0)); s2.open(); t_mid = st.disk()["t"]; s2.exit()
    clk.adv(2 * H, 0); s3 = Session(st, clk, dict(calls=0)); s3.open()
    rows.append(row("rollback_-2h_then_closed_1h_then_2h", st, s3, A0, "-2h,+1h,+2h", "16ms", expect_ticks=10 + 5 + 3600,
                    extra=dict(ticks_after_1h_reopen=t_mid - 15,
                               note="rollback is never re-credited; it reduces later offline credit by up to the rollback amount")))
    check(t_mid == 15, "rollback then 1h: should credit 0")
    # commit failure before truncation (C0), then crash and reopen; and retry without crash
    st = Store(initial()); clk = Clock(A0 + 9 * H); st.fail = 1; s = Session(st, clk, dict(calls=0)); s.open()
    check(s.mode == "HALTED" and len(st.gens) == 1 and s.stats["calls"] == 0, "C0 failure must not tick or write")
    clk.adv(10 * 60_000, 0); s2 = Session(st, clk, dict(calls=0)); s2.open()
    rows.append(row("C0_commit_fail_then_crash_reopen_+10min", st, s2, A0, 9 * H + 600_000, "进程未运行", expect_ticks=28800))
    st = Store(initial()); clk = Clock(A0 + 9 * H); st.fail = 1; s = Session(st, clk, dict(calls=0)); s.open()
    pend = json.dumps(s.pending, sort_keys=True); clk.adv(10 * 60_000, 0); s.retry()
    rows.append(row("C0_commit_fail_retry_same_candidate_+10min", st, s, A0, 9 * H + 600_000, "进程未运行",
                    expect_ticks=28800 + 600, extra=dict(retry_candidate_fixed=st.payload(1) == json.loads(pend))))
    # batch commit failure + retry: fixed candidate, no recomputation
    st = Store(initial()); clk = Clock(A0 + 3 * H); s = Session(st, clk, dict(calls=0)); s.s.fail = 0
    orig = st.commit
    def flaky(cand, kind, _n=[0]):
        if kind == "batch":
            _n[0] += 1
            if _n[0] == 2:
                st.fail = 1
        return orig(cand, kind)
    st.commit = flaky; s.open()
    check(s.mode == "HALTED", "batch failure should halt")
    shown_mid, calls_mid = dict(s.shown), s.stats["calls"]
    s.retry()
    rows.append(row("batch2_commit_fail_retry", st, s, A0, 3 * H, "进程未运行", expect_ticks=10800,
                    extra=dict(report_while_halted=shown_mid, tick_calls_before_retry=calls_mid,
                               recomputed_ticks=s.stats["calls"] - 10800)))
    check(shown_mid["ticks"] == 3600, "report must count committed batches only")
    check(s.stats["calls"] == 10800, "retry recomputed ticks")
    # kill before / after any batch commit, reopen
    for phase in ("before", "after"):
        for nth in (1, 2, 3):
            st = Store(initial()); clk = Clock(A0 + 3 * H); st.kill = (phase, "batch", nth)
            s = Session(st, clk, dict(calls=0))
            try:
                s.open()
            except Crash:
                pass
            st.kill = None
            clk.adv(5000, 0); s2 = Session(st, clk, dict(calls=0)); s2.open()
            rows.append(row("kill_%s_batch%d_commit_reopen_+5s" % (phase, nth), st, s2, A0, 3 * H + 5000, "进程未运行",
                            expect_ticks=10800 + 5, extra=dict(recomputed_after_crash=s.stats["calls"] + s2.stats["calls"] - 10805)))
    # kill after C0 before any batch
    st = Store(initial()); clk = Clock(A0 + 9 * H); st.kill = ("after", "C0", 1); s = Session(st, clk, dict(calls=0))
    try:
        s.open()
    except Crash:
        pass
    st.kill = None; clk.adv(H, 0); s2 = Session(st, clk, dict(calls=0)); s2.open()
    rows.append(row("kill_after_C0_reopen_+1h", st, s2, A0, 10 * H, "进程未运行", expect_ticks=28800 + 3600,
                    extra=dict(note="fixed job target 28800 finished first, then the new 1 h gap is its own recovery")))
    # repeated recovery
    st = Store(initial()); clk = Clock(A0 + 2 * H)
    for i in range(4):
        s = Session(st, clk, dict(calls=0)); s.open(); s.exit(); clk.adv(10, 0)
    rows.append(row("repeated_recovery_x4", st, s, A0, 2 * H + 30, "进程未运行", expect_ticks=7200))
    # online unsaved ticks then kill
    st = Store(initial()); clk = Clock(A0); s = Session(st, clk, dict(calls=0)); s.open(); s.run_online(20)
    disk_t = st.disk()["t"]; clk.adv(500, 0)
    s2 = Session(st, clk, dict(calls=0)); s2.open()
    rows.append(row("online_20s_kill_unsaved_reopen", st, s2, A0, 20500, "进程被杀", expect_ticks=20,
                    extra=dict(disk_t_at_kill=disk_t)))
    # bankrupt save left 9 h, reload, new round; then 10 s
    st = Store(initial(bankrupt=1)); clk = Clock(A0 + 9 * H); s = Session(st, clk, dict(calls=0)); s.open()
    check(s.mode == "BANKRUPT" and len(st.gens) == 1 and s.stats["calls"] == 0, "bankrupt load must not catch up")
    s.new_round(); a_nr = st.disk()["anchor"]; s.exit(); clk.adv(10_000, 0)
    s2 = Session(st, clk, dict(calls=0)); s2.open()
    rows.append(row("bankrupt_left_9h_load_new_round_then_10s", st, s2, A0, 9 * H + 10_000, "进程未运行", expect_ticks=10,
                    extra=dict(new_round_anchor_ms=a_nr, new_round_anchor_equals_now=a_nr == A0 + 9 * H)))
    # new round save failure, crash; and retry after 1 h
    st = Store(initial(bankrupt=1)); clk = Clock(A0 + 9 * H); s = Session(st, clk, dict(calls=0)); s.open()
    st.fail = 1; ok = s.new_round()
    check(not ok and s.mem["bankrupt"] == 1 and s.mem["coins"] == 2_000_000_000 and s.mem["round"] == 0
          and len(st.gens) == 1, "failed new round must not pay or start")
    clk.adv(H, 0); s.retry(); a_retry = st.disk()["anchor"]; s.exit(); clk.adv(5000, 0)
    s2 = Session(st, clk, dict(calls=0)); s2.open()
    rows.append(row("new_round_save_fail_retry_after_1h", st, s2, A0, 10 * H + 5000, "进程未运行", expect_ticks=5,
                    extra=dict(retry_anchor_ms=a_retry, retry_anchor_is_retry_time=a_retry == A0 + 10 * H)))
    st = Store(initial(bankrupt=1)); clk = Clock(A0 + 9 * H); s = Session(st, clk, dict(calls=0)); s.open()
    st.fail = 1; s.new_round(); clk.adv(H, 0); s2 = Session(st, clk, dict(calls=0)); s2.open()
    rows.append(row("new_round_save_fail_then_crash_reopen", st, s2, A0, 10 * H, "进程未运行", expect_ticks=0,
                    extra=dict(mode_after_reopen=s2.mode)))
    check(s2.mode == "BANKRUPT", "crash after failed new round must reopen bankrupt")
    # bankrupt during catch-up; and new round with wall behind anchor
    st = Store(initial(bankrupt_at=5000)); clk = Clock(A0 + 3 * H); s = Session(st, clk, dict(calls=0)); s.open()
    clk.adv(2 * H, 0); s2 = Session(st, clk, dict(calls=0)); s2.open()
    rows.append(row("bankrupt_during_catchup_then_+2h", st, s2, A0, 5 * H, "进程未运行", expect_ticks=5001,
                    extra=dict(last_report=st.disk()["last_report"], mode=s2.mode)))
    check(s2.mode == "BANKRUPT" and st.disk()["last_report"]["dropped_ticks"] == 10800 - 5001, "bankrupt drop")
    st = Store(initial(bankrupt=1)); clk = Clock(A0 - H); s = Session(st, clk, dict(calls=0)); s.open(); s.new_round()
    rows.append(row("new_round_with_wall_1h_behind_anchor", st, s, A0, -H, "进程未运行", expect_ticks=0,
                    extra=dict(anchor_not_decreased=st.disk()["anchor"] == A0)))
    # online vs offline: same N ticks, same state
    st1 = Store(initial()); c1 = Clock(A0); s1 = Session(st1, c1, dict(calls=0)); s1.open(); s1.run_online(3600); s1.exit()
    st2 = Store(initial()); c2 = Clock(A0 + 3600_000 + 16 * 0); s2 = Session(st2, c2, dict(calls=0)); s2.open()
    d1, d2 = st1.disk(), st2.disk()
    same = all(d1[k] == d2[k] for k in ("t", "coins", "chain")) and d1["t"] == d2["t"]
    rows.append(dict(case="online_3600s_vs_offline_3600s", online=dict(t=d1["t"], coins=d1["coins"], chain=d1["chain"]),
                     offline=dict(t=d2["t"], coins=d2["coins"], chain=d2["chain"]), equal=same))
    check(same, "online vs offline differ")
    rows += ir02_cases()
    rows += ir03_cases()
    return rows


def halt_snapshot(s, st):
    d = st.disk()
    return dict(live_t=s.mem["t"], live_coins_uC=s.mem["coins"], live_bankrupt=s.mem["bankrupt"],
                live_repairs=s.mem["repairs"], live_round=s.mem["round"],
                candidate_t=s.pending["t"] if s.pending else None,
                candidate_bankrupt=s.pending["bankrupt"] if s.pending else None,
                candidate_repairs=s.pending["repairs"] if s.pending else None,
                candidate_round=s.pending["round"] if s.pending else None,
                pending_kind=s.pending_kind, disk_t=d["t"], disk_round=d["round"], mode=s.mode,
                display=s.display(), failed_seq=st.attempts[-1][1] if st.attempts and not st.attempts[-1][2] else None)


def ir02_cases():
    """IR-02: a save-triggering online tick is published only after its commit succeeds."""
    rows = []
    want_14 = 2_000_000_000 + ref(0, 14)[0]

    def periodic(crash):
        st = Store(initial()); clk = Clock(A0); s = Session(st, clk, dict(calls=0)); s.open(); s.run_online(14)
        st.fail = 1; s.run_online(1)                       # reviewer repro: the 15th tick's periodic save fails
        h = halt_snapshot(s, st)
        check(h["live_t"] == 14 and h["live_coins_uC"] == want_14 and h["candidate_t"] == 15 and h["disk_t"] == 0
              and h["mode"] == "HALTED" and h["pending_kind"] == "periodic", "IR-02 periodic: live/candidate/disk %s" % h)
        check(h["display"]["t"] == 14 and h["display"]["footer"], "IR-02 periodic: display must be memory t=14 + fault")
        pend = json.dumps(s.pending, sort_keys=True)
        if crash:
            clk.adv(10_000, 0); s2 = Session(st, clk, dict(calls=0)); s2.open(); s2.exit()
            return row("ir02_online_periodic_save_fail_t15_then_crash_reopen_+10s", st, s2, A0, 25_000, "进程被杀",
                       expect_ticks=25, extra=dict(at_halt=h, mode_after_reopen=s2.mode,
                                                  note="memory (t=14) and candidate (t=15) dropped; disk t=0; 25 s re-credited offline"))
        clk.adv(10_000, 10_000_000); s.retry()
        i = st.kinds.index("periodic")
        same = st.payload(i) == json.loads(pend)
        check(same and st.seqs[i] == h["failed_seq"] + 1, "IR-02 periodic retry: payload fixed, seq new")
        s.exit()
        return row("ir02_online_periodic_save_fail_t15_retry_+10s", st, s, A0, 25_000, "16ms 帧 + 10 s 停在 HALTED",
                   expect_ticks=25, extra=dict(at_halt=h, retry_payload_equal=same, retry_seq=st.seqs[i],
                                              tick_calls=s.stats["calls"],
                                              note="retry commits t=15 unchanged, then recovery credits the 10 s halted"))
    rows += [periodic(False), periodic(True)]

    def event(kind, crash):
        hook = dict(bankrupt_at=7) if kind == "bankrupt" else dict(repair_at=7)
        st = Store(initial(**hook)); clk = Clock(A0); s = Session(st, clk, dict(calls=0)); s.open()
        st.fail = 1; s.run_online(10)                      # tick 8 (k=7) raises the event; its event save fails
        h = halt_snapshot(s, st)
        check(h["live_t"] == 7 and h["candidate_t"] == 8 and h["disk_t"] == 0 and h["mode"] == "HALTED"
              and h["pending_kind"] == "event", "IR-02 %s event: live/candidate/disk %s" % (kind, h))
        if kind == "bankrupt":
            check(h["live_bankrupt"] == 0 and h["candidate_bankrupt"] == 1 and not h["display"]["bankrupt"],
                  "IR-02 bankrupt event: memory must not be bankrupt before commit")
        else:
            check(h["live_repairs"] == 0 and h["candidate_repairs"] == 1, "IR-02 repair event: memory must not count it")
        name = "ir02_online_%s_event_save_fail_" % kind
        if crash:
            clk.adv(5000, 0); s2 = Session(st, clk, dict(calls=0)); s2.open(); s2.exit()
            r = row(name + "then_crash_reopen_+5s", st, s2, A0, 15_000, "进程被杀",
                    expect_ticks=8 if kind == "bankrupt" else 15, extra=dict(at_halt=h, mode_after_reopen=s2.mode))
            check(s2.mode == ("BANKRUPT" if kind == "bankrupt" else "ONLINE"), name + "crash: reopen mode")
            return r
        clk.adv(5000, 5_000_000); s.retry()
        if kind == "bankrupt":
            check(s.mode == "BANKRUPT", "IR-02 bankrupt retry -> BANKRUPT")
            s2 = Session(st, clk, dict(calls=0)); s2.open()
            check(s2.mode == "BANKRUPT" and s2.stats["calls"] == 0, "IR-02 bankrupt retry: reopen stays bankrupt")
            return row(name + "retry_+5s", st, s2, A0, 15_000, "16ms 帧 + 5 s 停在 HALTED", expect_ticks=8,
                       extra=dict(at_halt=h, mode_after_retry=s.mode))
        s.run_online(1); s.exit()
        return row(name + "retry_+5s", st, s, A0, 16_000, "16ms 帧 + 5 s 停在 HALTED", expect_ticks=16,
                   extra=dict(at_halt=h, mode_after_retry=s.mode))
    for kind in ("bankrupt", "repair"):
        rows += [event(kind, False), event(kind, True)]
    b_retry, b_crash = rows[2], rows[3]
    check(b_retry["ticks"] == b_crash["ticks"] and b_retry["coins_delta_uC"] == b_crash["coins_delta_uC"],
          "IR-02 bankrupt: retry and crash paths must end in the same committed state")

    # IR-04: ONLINE manual end-round whose save fails keeps the ORIGINAL round (not bankrupt) and HALTs
    def manual(crash):
        st = Store(initial()); clk = Clock(A0); s = Session(st, clk, dict(calls=0)); s.open(); s.run_online(20)
        st.fail = 1; ok = s.new_round()
        h = halt_snapshot(s, st)
        check(not ok and h["mode"] == "HALTED" and h["live_round"] == 0 and h["live_bankrupt"] == 0 and h["live_t"] == 20
              and h["candidate_round"] == 1 and h["disk_t"] == 15 and h["disk_round"] == 0,
              "IR-04 manual end-round fail: original round kept %s" % h)
        clk.adv(H, 0 if crash else H * 1000)
        if crash:
            s2 = Session(st, clk, dict(calls=0)); s2.open(); s2.exit()
            check(s2.mode == "ONLINE" and st.disk()["round"] == 0, "IR-04 crash: reopen loads the original round")
            return row("ir04_online_manual_new_round_save_fail_then_crash_reopen_+1h", st, s2, A0, 20_000 + H, "进程被杀",
                       expect_ticks=20 + 3600, extra=dict(at_halt=h, mode_after_reopen=s2.mode, round_after_reopen=0))
        s.retry(); a_nr = st.disk()["anchor"]; s.exit()
        check(st.disk()["round"] == 1 and a_nr == A0 + 20_000 + H, "IR-04 retry: new round anchored at retry time")
        return row("ir04_online_manual_new_round_save_fail_retry_+1h", st, s, A0, 20_000 + H, "16ms 帧 + 1 h 停在 HALTED",
                   expect_ticks=20, extra=dict(at_halt=h, retry_anchor_ms=a_nr, round_after_retry=1))
    rows += [manual(False), manual(True)]
    return rows


def ir03_cases():
    """IR-03: generations whose envelope hash is correct but whose fields contradict each other are rejected."""
    rows = []
    # real, valid sources from the protocol itself
    st = Store(initial()); clk = Clock(A0 + 3 * H); st.kill = ("after", "batch", 1); s = Session(st, clk, dict(calls=0))
    try:
        s.open()
    except Crash:
        pass
    mid = st.disk()                                        # job 1, t=3600 of 10800
    st = Store(initial()); s = Session(st, Clock(A0 + 3 * H), dict(calls=0)); s.open()
    done = st.disk()                                       # job finished, last_report set
    st = Store(initial(bankrupt_at=5000)); s = Session(st, Clock(A0 + 3 * H), dict(calls=0)); s.open()
    brk = st.disk()                                        # bankrupt during catch-up, dropped_ticks > 0
    reviewer_job = dict(job=1, start_t=0, target_t=86400, start_anchor=A0, trunc=0, credit=1000, wall0=A0 + 1000,
                        rep_ticks=0, rep_coins=0)

    def m_reviewer(x, nj):
        x["catchup"] = dict(reviewer_job); x["next_job"] = nj

    def m_set(where, **kv):
        def f(x):
            (x if where is None else x[where]).update(kv)
        return f

    def m_del(where, key):
        return lambda x: x[where].pop(key)

    def m_both(*fs):
        def f(x):
            for g in fs:
                g(x)
        return f
    controls = [("valid_mid_job_t3600", mid), ("valid_finished_job_report", done), ("valid_bankrupt_report", brk)]
    bad = [
        ("reviewer_job_target86400_credit1000_next_job2", initial(), lambda x: m_reviewer(x, 2),
         "target_t - start_t != credit // 1000"),
        ("reviewer_job_exact_next_job1", initial(), lambda x: m_reviewer(x, 1), "target_t - start_t != credit // 1000"),
        ("job_credit_over_cap", mid, m_set("catchup", credit=28_801_000, target_t=28801, wall0=A0 + 28_801_000),
         "credit not in [1000, cap_ms]"),
        ("job_zero_tick_credit999", initial(), lambda x: x.update(next_job=2, catchup=dict(
            job=1, start_t=0, target_t=0, start_anchor=A0, trunc=0, credit=999, wall0=A0 + 999, rep_ticks=0, rep_coins=0)),
         "credit not in [1000, cap_ms]"),
        ("job_c0_gap_mismatch", mid, m_set("catchup", wall0=A0 + 3 * H + 5000), "wall0 - start_anchor != credit + trunc"),
        ("job_trunc_without_full_credit", mid, m_both(m_set("catchup", trunc=1000, wall0=A0 + 3 * H + 1000),
                                                      lambda x: x.update(anchor=x["anchor"] + 1000)),
         "trunc > 0 but credit != cap_ms"),
        ("job_rep_ticks_mismatch", mid, m_set("catchup", rep_ticks=7200), "rep_ticks != t - start_t"),
        ("job_number_not_next_job_minus_1", mid, m_set(None, next_job=5), "job != next_job - 1"),
        ("job_anchor_identity", mid, lambda x: x.update(anchor=x["anchor"] + 1000), "job anchor identity"),
        ("job_t_beyond_target", mid, m_set(None, t=10801), "t not in [start_t, target_t]"),
        ("job_negative_trunc", mid, m_set("catchup", trunc=-1000), "job int range trunc"),
        ("job_float_credit", mid, m_set("catchup", credit=10_800_000.0), "job int range credit"),
        ("job_bool_rep_ticks", mid, m_set("catchup", rep_ticks=True), "job int range rep_ticks"),
        ("job_missing_key_wall0", mid, m_del("catchup", "wall0"), "job keys"),
        ("job_extra_key", mid, m_set("catchup", extra=1), "job keys"),
        ("bankrupt_save_with_job", mid, m_set(None, bankrupt=1), "bankrupt save holds a job"),
        ("negative_t", initial(), m_set(None, t=-1), "int range t"),
        ("report_ticks_plus_dropped_mismatch", done, m_set("last_report", ticks=10799), "report ticks + dropped != credit // 1000"),
        ("report_dropped_without_bankrupt", brk, m_set("last_report", bankrupt=0), "report dropped ticks without bankrupt"),
        ("report_job_not_below_next_job", done, m_set("last_report", job=2), "report job >= next_job"),
        ("report_job_not_below_running_job", mid, m_set(None, last_report=dict(job=1, ticks=1, coins=0, trunc=0, credit=1000,
                                                                               bankrupt=0, dropped_ticks=0)),
         "report job >= running job"),
    ]
    for name, src in controls:
        env = envelope(src, 7)
        verdict, why, _ = load_env(env, 7)
        check(verdict == "valid", "IR-03 control %s rejected: %s" % (name, why))
        rows.append(dict(case="ir03_" + name, group="IR-03", hash_ok=sha(json.loads(env)["payload"]) == json.loads(env)["sha256"],
                         verdict=verdict, reasons=why))
    for name, src, mut, want in bad:
        x = copy.deepcopy(src)
        mut(x)
        env = envelope(x, 7)
        e = json.loads(env)
        verdict, why, _ = load_env(env, 7)
        check(verdict == "invalid" and want in why, "IR-03 %s: want '%s', got %s %s" % (name, want, verdict, why))
        rows.append(dict(case="ir03_" + name, group="IR-03", hash_ok=sha(e["payload"]) == e["sha256"],
                         verdict=verdict, expected_reason=want, reasons=why))
    # load selection: a hash-valid bad top generation is quarantined, the previous one is used, no 86400-tick run
    st = Store(initial())
    x = initial(); m_reviewer(x, 2)
    bad_seq = st.seq_hw + 1
    st.inject(x, "injected_bad_job")
    clk = Clock(A0 + 1000); s = Session(st, clk, dict(calls=0)); s.open(); s.exit()
    check(st.quarantine and st.quarantine[0][0] == bad_seq and min(st.seqs[1:]) > bad_seq,
          "IR-03 fallback: bad generation quarantined, later seqs above it")
    rows.append(row("ir03_hash_valid_bad_job_on_top_fallback_reopen_+1s", st, s, A0, 1000, "进程未运行", expect_ticks=1,
                    extra=dict(quarantined=[dict(seq=q, reasons=w) for q, w in st.quarantine], tick_calls=s.stats["calls"],
                               note="the bad job (credit 1000, target 86400) is never run; real gap 1000 ms -> 1 tick")))
    check(s.stats["calls"] == 1, "IR-03 fallback: bad job must not run")
    return rows


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--output", required=True)
    a = ap.parse_args()
    rows = cases()
    rep = dict(scope="Author logic model of proposed FT-02 v1.0.2 §9.2/§9.4/§10; not product code, not a platform clock "
                     "test, not independent test",
               script_sha256=hashlib.sha256(open(__file__, "rb").read()).hexdigest(),
               params=dict(BATCH=BATCH, LONG_FRAME_US=LONG_FRAME_US, DRIFT_MS=DRIFT_MS, SAVE_EVERY=SAVE_EVERY, A0=A0),
               cases=rows, failures=FAILS, ok=not FAILS)
    with open(a.output, "w", encoding="utf-8") as f:
        json.dump(rep, f, ensure_ascii=False, indent=1)
        f.write("\n")
    print(json.dumps(dict(ok=rep["ok"], cases=len(rows), failures=FAILS[:40])))
    raise SystemExit(0 if rep["ok"] else 1)


if __name__ == "__main__":
    main()
