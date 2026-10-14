import sys

# usage: smut.py <file> <index> — FT-04 R2 session/UI mutation <index>, in place (back up first)
MUTS = [
    # session.gd -> ft04_session_runner
    ("session.gd", "\t\t\tpending = w\n\t\t\t_to(\"halted\"", "\t\t\tpending = w\n\t\t\tworld = w\n\t\t\t_to(\"halted\""),  # 0 failed save publishes
    ("session.gd", "if c[\"t\"] - ckpt_t < SAVE_EVERY and", "if c[\"t\"] - ckpt_t < SAVE_EVERY + 5 and"),                # 1 save every 20
    ("session.gd", "c[\"wall_consumed_ms\"] = int(c[\"wall_consumed_ms\"]) + 1000", "c[\"wall_consumed_ms\"] = int(c[\"wall_consumed_ms\"]) + 0"),  # 2 online anchor frozen
    ("session.gd", "\"target_t\": c[\"t\"] + credit / 1000", "\"target_t\": c[\"t\"] + gap / 1000"),                       # 3 no cap
    ("session.gd", "mini(int(_batch[\"t\"]) + BATCH, ", "mini(int(_batch[\"t\"]) + BATCH * 2, "),                          # 4 7200-tick batches
    ("session.gd", "absi(dw - dm / 1000) > SKEW_MS", "false"),                                                            # 5 no skew trigger
    ("session.gd", "\tvar c := _save(pending)", "\tTick.step(cat, eco, pending)\n\tvar c := _save(pending)"),             # 6 retry re-steps
    # formal_main.gd -> ft03_ui_runner
    ("formal_main.gd", "\tsession.frame()\n", "\tpass\n"),                                                               # 7 no frame()
    ("formal_main.gd", "prio_btn.disabled = not editable()", "prio_btn.disabled = false"),                               # 8 prio enabled while recovering
    ("formal_main.gd", "var to: String = \"sale\" if World.field_rec(session.world, fid)[\"priority\"] == \"research\" else \"research\"", "var to: String = \"sale\""),  # 9 no toggle
    ("formal_main.gd", "not why.is_empty() or not editable())", "not editable())"),                                       # 10 unaffordable item enabled
    # S-08 event save points (session.gd -> ft04_session_runner)
    ("session.gd", "SAVE_EVERY and r[\"repaired\"].is_empty() and r[\"expired\"].is_empty():", "SAVE_EVERY:"),           # 11 no event save
    ("session.gd", "SAVE_EVERY and r[\"repaired\"].is_empty() and r[\"expired\"]", "SAVE_EVERY and r[\"expired\"]"),     # 12 repair not a save point
    ("session.gd", "r[\"repaired\"].is_empty() and r[\"expired\"].is_empty():", "r[\"repaired\"].is_empty():"),          # 13 expiry not a save point
]
path, idx = sys.argv[1], int(sys.argv[2])
name, old, new = MUTS[idx]
assert path.endswith(name), (path, name)
src = open(path).read()
assert src.count(old) == 1, ("mutation anchor not unique/absent", idx, src.count(old))
open(path, "w").write(src.replace(old, new))
print("mutated", name, idx)
