"""FT-02 v1.0.1 author sensitivity probe: plant known-wrong rules into the R1/R2 checkers and confirm each is caught.

Not product code, not an independent test. Prints one line per mutant; exit 0 only if every mutant is detected.
usage: python3 -B ft02_v101_mutation_probe.py --content <FT-01 v1.0.0 dir>
"""
import argparse
import copy
import importlib.util
import os
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))


def load(name):
    spec = importlib.util.spec_from_file_location(name, os.path.join(HERE, name + ".py"))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def r1_v01(content):
    # R1 mutant: v0.1 carry (remainder kept against the CURRENT rating, not rescaled on upgrade)
    m = load("ft02_r1_carry_check")

    def v01_step(coef, out, rated, carry, D):
        q, r = divmod(coef * out + (carry % rated), rated)
        return q, r * (D // rated)
    m.step = v01_step
    out = os.path.join(tempfile.mkdtemp(), "r1.json")
    sys.argv = ["x", "--content", content, "--output", out, "--sequences", "60", "--ticks", "300"]
    try:
        m.main()
    except SystemExit as e:
        return str(e.code)
    return "not detected"


def r2(mut):
    m = load("ft02_r2_anchor_model")
    mut(m)
    try:
        m.cases()
    except Exception as e:
        m.FAILS.append("exception " + type(e).__name__)
    return "%d failures: %s" % (len(m.FAILS), "; ".join(m.FAILS[:3])) if m.FAILS else "not detected"


def mono_credit(m):
    # R2 mutant A: no sleep/jump detection, monotonic delta consumed as ticks
    def frame(self, resume=False):
        if self.mode != "ONLINE":
            return
        dm = self.clk.mono - self.mono_last
        self.mono_last, self.wall_last = self.clk.mono, self.clk.wall
        self.acc += max(0, dm)
        while self.acc >= 1_000_000:
            self.acc -= 1_000_000
            m.tick(self.mem, self.stats)
            self.mem["anchor"] += 1000
    m.Session.frame = frame


def keep_anchor(m):
    # R2 mutant B: new round keeps the old anchor (time spent bankrupt credited to the new round)
    def cand(self):
        c = copy.deepcopy(self.mem)
        c.update(coins=2_000_000_000, bankrupt=0, bankrupt_at=None, round=c["round"] + 1, catchup=None)
        return c
    m.Session.new_round_candidate = cand


def early_report(m):
    # R2 mutant C: catch-up report counts a batch before its commit succeeds
    orig = m.Session.run_job

    def run_job(self):
        j = self.mem["catchup"]
        if j:
            self.shown["ticks"] += min(m.BATCH, j["target_t"] - self.mem["t"])
        return orig(self)
    m.Session.run_job = run_job


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--content", required=True)
    a = ap.parse_args()
    res = [("R1_v0.1_carry", r1_v01(a.content)), ("R2_A_mono_credit_no_detection", r2(mono_credit)),
           ("R2_B_new_round_keeps_anchor", r2(keep_anchor)), ("R2_C_report_before_commit", r2(early_report))]
    for name, msg in res:
        print(name, "->", msg)
    raise SystemExit(0 if all(msg != "not detected" for _, msg in res) else 1)


if __name__ == "__main__":
    main()
