# R2 self-test: round-2 fixes A3 / A4 / A5 (source 71b6749)

Worker self-test. This is not acceptance. Nothing here is the exported package, a template binary
or human input.

## Tier

**Source and engine**
- Engine: editor engine Godot 4.7.2.stable.official.ed1daf0bf, run with `--path` on a git archive of commit `71b67493389cc26206d05d434aaf47c5d2338c75`.
- The archive's sha256 is in `SOURCE-archive.txt`. The archive was extracted to `/tmp/r2-run-20261013/proj-71b6749` and imported once (`runs/import`).

**Run isolation**
- Every run goes through `drivers/run2.sh`.
- Each run gets its own HOME, `--log-file` and `--verification-dir` under `/tmp/r2-run-20261013/runs-71b6749/<label>`.
- `run2.sh` writes stat metadata of the default save dir (`~/Library/Application Support/EnergyFactoryP4`) before and after each run, without reading its content.
- All runs report `default_unchanged`; see `runs/*/default-meta-*.txt`.

**Input**
- Headless runners (d1 / ui / theme) call the UI directly.
- Windowed drivers send synthetic input through `Viewport.push_input`, the same T2 style as the E1 drivers.

**Not covered**
- No package was built or locked.
- The f54e9fd package and `pfix/run-20261013T1142Z` were not touched.
- Windows was not run.

## Runs (all exit 0)

| label | script | result |
|---|---|---|
| d1 | tests/p5_d1_runner.gd (headless) | 36 PASS, 0 FAIL (34 on 914c765; new: a4_repair_confirm_heat_branches, compact_mode_line_fits_150; seller_lab_battery_flow_copy extended) |
| ui | tests/p5_ui_runner.gd (headless) | 38 PASS, 0 FAIL |
| theme | tests/p5_theme_runner.gd (headless) | 31 PASS, 0 FAIL |
| E1-01-layout | tests/p5_layout_runner.gd (windowed) | P5_LAYOUT_RESULT failures=0 |
| E1-02 | evidence/e1/run-20261012T1543Z/drivers/e1_02_v3.gd | 33 checks, fails=0 |
| E1-CMP | …/e1_cmp_v2.gd | 166 checks, fails=0 |
| E1-CMPD | …/e1_cmpd_v2.gd | 73 checks, fails=0 |
| E1-CMPP | …/e1_cmpp_v3.gd | 64 checks, fails=0 |
| R2-A4A5 | drivers/r2_a4a5_v2.gd (new) | 414 checks, fails=0; 63 PNG; `runs/R2-A4A5/save/r2_a4a5_result.json` |

The E1 drivers are the locked ones from `e1/run-20261012T1543Z/drivers`; they were run in place and
not changed.

## R2-A4A5 driver (drivers/r2_a4a5_v2.gd)

**How the file is put together**
- Lines 5-103 are the E1 helper block, copied unchanged from `e1_cmp_v2.gd` lines 5-103.
- The case body follows.

**A5 checks**
- Covers 5 conditions: 可建, 缺钱, 缺科技, 未扩建研究室, 左侧满 (with E2 locked), each at 100 / 125 / 150 %.
- Each type is chosen from the keyboard: focus moves onto the build button, then Enter, with the mouse parked on the title.
  - Each choice starts from the page top with nothing focused.
  - At 150 % the scroller's `follow_focus` then scrolls the page by 22 px. This is what a keyboard user gets.
- Arrow keys then move focus to B2, or to E2 for 左侧满.
- Each reading records:
  - the text;
  - the label's own font width at its own font size, against the label width (670 / 438 / 267 px);
  - the scroll;
  - whether the mode line, the end button and all 24 field-A cells are inside the scroller's rect, that is, not under the status strip;
  - whether the mode line, the end-button slot and cell A1 keep their idle page rects. Page rect = global y + scroll, so the 96×72 cells and the row did not move or widen.
- Widest compact line: 256 px of 267 at 150 %.

**Also covered**
- The 需扩建 tag shows "300.00 金币" at every scale.
- Occupied-cell hover and click flash (14 px DangerTitle) at every scale.
- The end button ends build mode and cancels move mode.
- Move mode is read at the page top, where it is recorded only, and after scrolling the build bar into view, where it is checked.

**A4 checks**
- Fixture: g2 running + 1 cooler; g2 paused + 1 cooler; g2 running, no cooler; heat-broken + cooler; heat-broken, no cooler.
- First checked against one real `p1_model.step`: A1 65000→69000, D1 →55000, A3 →79000, B4 72000→62000, A4 72000→72000.
- Then each dialog is opened from the real repair button at 100 / 125 / 150 %. Each one checks:
  - title and heat lines;
  - frame and both buttons inside the window;
  - cancel leaves save, revision, event_id, ticks and state unchanged.

**Fixtures**
- In-memory edits of the run's own save, each followed by a real checkpoint and logged as `E1FIXTURE`.
- After each fixture the driver clears p5_main's hint / first-condition caches. They are keyed on ticks|event_id|field, and a fixture moves neither.

## Dev runs before this one (dev-scratch/)

These ran on the scratch copy: archive of 914c765 plus the three working-tree files, byte-identical to 71b6749.

**try1 (`r2_a4a5_v1.gd`): 9 FAIL, all driver faults**
- 6 × stale condition. The driver did not clear the caches after a fixture.
- 2 × "rects changed" at 150 %. This was a 22 px follow_focus scroll compared in global coordinates.
- 1 × end-button click missed at 150 %. The driver had scrolled the page to 0, which put the button under the strip.
- v2 fixes the driver, as described above. No product code changed between try1 and v2.

**try3: v2 on the scratch, 0 FAIL**
- try2 stopped on a parse error in the driver (an untyped `:=`) and is not kept.

## Known limits (found or confirmed here)

**Mode row under the status strip at 150 %, page top**
- At 150 % (logical 853×480) the build bar starts at y 434 and the strip covers y ≥ 452. With the page at its top, the mode line and end button sit under the strip (`idle_150`, `move_occupied_150_page_top`: on screen = false).
- They come into view after a scroll of ≥ 22 px. Focusing a build button does this by itself (follow_focus).
- Move mode is started from the detail card further down, so whether the row is visible depends on where the user scrolls back to. At 30 px both the row and all field-A cells are visible.
- This layout predates this batch: E1-CMP accepted it as "reachable by scroll". It was not changed here.
- Field B (6 rows) at 150 % was not measured.

**Expansion price not on the compact mode line**
- The compact line drops the expansion price ("需先扩建场地A").
- The price is still on the map tag, the 扩建 button and the build-button tooltip, and on the E2 cell hint.

**One heat-warning branch only reached with fixtures**
- The branch "相邻散热当前未使温度下降，修好后仍会损耗。" (a paused or damaged device beside a cooler whose heat does not fall) is only reached with synthetic fixtures. The real rule normally cools such a device.

**Copy not reviewed**
- The copy is pending PM review.
