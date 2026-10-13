extends SceneTree
# R2B-A6A7 (round 2 batch 2): windowed matrix for the A6 offline result card and the A7 save status,
# per research/2026-10-13-iteration-fix-list.md (A6/A7 sections) and research/2026-10-13-A6A7-pm-decisions.md.
# Input source: P5 source at the commit named in RUN-LOG.txt (git archive copy, run with --path; never the
# repo), Godot 4.7.2 editor binary, own --verification-dir and isolated HOME (run3.sh). The helper block
# below (check .. finish) is e1/run-20261012T1543Z/drivers/lib.part (sha256
# 85020d940ec27aadbc2a51f580bc444dad3877efcaa5cfb8bb7b18e8b92b81e2), copied unchanged.
# Tier: T2 = real engine window, real p5.tscn, real session / store / settlement code; input is synthetic
# (mouse button and key events through Viewport.push_input into the GUI). Not OS-level input, not a
# human, not the export template. Real-input checks (M-01..M-05) are not part of this driver.
# Fixtures (each recorded in the result file):
# - live state := earning() / aid_state() / cap12 (real p3_model build commands, same as
#   tests/p5_d1_runner.gd), then a real checkpoint;
# - an offline gap = the session boundary put `ms` before now, then the session's own batched resume and
#   pump_settlement with a refresh after each pump and frames drawn (what _ready / _process do after a
#   sleep or a closed game); the clock-back case resumes 60 s before the boundary instead;
# - focus placed on a footer button with grab_focus (stands for Tab) before a keyboard close;
# - the file picker's choice: export = current_dir / current_file set, then its own OK button clicked;
#   import = picker hidden, then file_selected emitted (its file list is not driven; same order as the
#   engine's FileDialog); the other dialogs' buttons are clicked;
# - _process is off while a case is driven (as in the E1 drivers); ui.refresh() after a click stands
#   for the per-frame refresh; the launch case turns it on;
# - the launch case moves the matrix save files aside (kept in ../matrix_saves), writes a save 2 h old
#   with the product's own p4_session store, and boots a new p5.tscn on it.

