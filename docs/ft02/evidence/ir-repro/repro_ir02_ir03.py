# FT-02 v1.0.2: re-run the independent review's counterexamples (research/2026-10-14-FT02-independent-review.md).
# IR-02 uses the reviewer's minimal repro logic verbatim. IR-03 uses the reviewer's bad job, which carries a
# valid hash but has wrong relations between its fields.
# usage: python3 -B repro_ir02_ir03.py <path to ft02_r2_anchor_model.py>
#   v1.0.1 model: git show 4f70ca4:docs/ft02/ft02_r2_anchor_model.py > /tmp/r2_v101.py
import importlib.util, sys
p = sys.argv[1]
sp = importlib.util.spec_from_file_location('r2', p)
r2 = importlib.util.module_from_spec(sp); sp.loader.exec_module(r2)
st = r2.Store(r2.initial()); clk = r2.Clock(r2.A0)
s = r2.Session(st, clk, {'calls': 0}); s.open(); s.run_online(14)
st.fail = 1; s.run_online(1)
print("IR-02 live_t candidate_t disk_t mode:", s.mem['t'], s.pending['t'], st.disk()['t'], s.mode)
x = r2.initial()
x["catchup"] = dict(job=1, start_t=0, target_t=86400, start_anchor=r2.A0, trunc=0, credit=1000, wall0=r2.A0 + 1000,
                    rep_ticks=0, rep_coins=0)
try:
    r2.validate(x)
    print("IR-03 reviewer bad job: ACCEPTED")
except ValueError as e:
    print("IR-03 reviewer bad job: REJECTED:", e)
