"""FT-02 v1.0.1 R2 author check: executable logic model of the time-anchor state machine (§10).

Pure Python 3. Simulated wall clock (int ms) and monotonic clock (int us), a toy deterministic tick,
an in-memory generation store with commit-failure and kill injection. No Godot, no files except --output.
This models the PROPOSED protocol; it is NOT product code, NOT a platform clock/sleep test, NOT an
independent test. Real sleep/Windows behaviour stays open for FT-11.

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
FAILS = []


class Crash(Exception):
    pass


def check(cond, msg):
    if not cond:
        FAILS.append(msg)


def income(k):
    return 1_000_000 + (k % 7) * 1000          # uC; depends on t so duplicates/omissions change sums


def tick(st, stats):
    stats["calls"] += 1
    k = st["t"]
    st["coins"] += income(k)
    st["chain"] = (st["chain"] * 1000003 + k + 1) % (1 << 61)
    st["t"] = k + 1
    if st["bankrupt_at"] == k:
        st["bankrupt"] = 1                     # stands in for "second aid failure" (§6)


def ref(t0, t1, chain=0):
    coins = 0
    for k in range(t0, t1):
        coins += income(k)
        chain = (chain * 1000003 + k + 1) % (1 << 61)
    return coins, chain


def initial(anchor=A0, cap_s=28800, t=0, bankrupt=0, bankrupt_at=None):
    return dict(t=t, anchor=anchor, coins=2_000_000_000, chain=0, round=0, bankrupt=bankrupt,
                bankrupt_at=bankrupt_at, cap_s=cap_s, catchup=None, last_report=None, next_job=1)


def validate(st):
    if st["bankrupt"] and st["catchup"]:
        raise ValueError("bankrupt save must not hold a catch-up job")
    j = st["catchup"]
    if j:
        if not (j["start_t"] <= st["t"] <= j["target_t"]):
            raise ValueError("job t range")
        if st["anchor"] != j["start_anchor"] + j["trunc"] + (st["t"] - j["start_t"]) * 1000:
            raise ValueError("job anchor identity")


class Clock:
    def __init__(self, wall, mono=10_000_000):
        self.wall, self.mono = wall, mono

    def adv(self, dw_ms, dm_us):
        self.wall += dw_ms
        self.mono += dm_us


class Store:
    def __init__(self, st):
        self.gens = [json.dumps(st, sort_keys=True)]
        self.kinds = ["init"]          # commit kind of each generation, for the committed ledger
        self.fail = 0
        self.kill = None               # (phase, kind, nth) -> raise Crash
        self.seen = {}

    def disk(self):
        st = json.loads(self.gens[-1])
        validate(st)
        return st

    def commit(self, cand, kind):
        n = self.seen[kind] = self.seen.get(kind, 0) + 1
        if self.kill == ("before", kind, n):
            raise Crash()
        if self.fail:
            self.fail -= 1
            return False
        validate(cand)
        self.gens.append(json.dumps(cand, sort_keys=True))
        self.kinds.append(kind)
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
        if self.s.commit(cand, kind):
            self.mem, self.pending, self.pending_kind = cand, None, None
            return True
        self.mode, self.pending, self.pending_kind = "HALTED", cand, kind
        return False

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
            tick(self.mem, self.stats)
            self.mem["anchor"] += 1000
            self.since_save += 1
            if self.mem["bankrupt"] or self.since_save >= SAVE_EVERY:
                if not self.commit(copy.deepcopy(self.mem), "periodic"):
                    return
                self.since_save = 0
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
        if not self.commit(cand, kind):        # fixed candidate: identical bytes, ticks not recomputed
            return False
        if self.mem["bankrupt"]:
            self.mode = "BANKRUPT"
        else:
            self.recover()
        return True


def global_invariants(store, name):
    prev = None
    for g in store.gens:
        st = json.loads(g)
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
    for i in range(1, len(store.gens)):
        a, b, kind = json.loads(store.gens[i - 1]), json.loads(store.gens[i]), store.kinds[i]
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
                    expect_ticks=28800 + 600, extra=dict(retry_candidate_fixed=json.loads(st.gens[1]) == json.loads(pend))))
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
    return rows


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--output", required=True)
    a = ap.parse_args()
    rows = cases()
    rep = dict(scope="Author logic model of proposed FT-02 v1.0.1 §10; not product code, not a platform clock test, "
                     "not independent test",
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
