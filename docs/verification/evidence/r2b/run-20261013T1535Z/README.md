# R2B self-test: round-2 batch 2, A6 / A7 (source 64b8219)

This is a worker self-test, not acceptance.
- No package was built; the batch 2 dispatch says not to package yet.
- Nothing here comes from the exported package, a template binary or human input.
- The PM copy and the A6/A7 criteria are those of `research/2026-10-13-iteration-fix-list.md` (A6, A7 and R-01 sections) and `research/2026-10-13-A6A7-pm-decisions.md`.

## Tier

**Source and engine**
- Engine: the editor engine, Godot 4.7.2.stable.official.ed1daf0bf.
- Source: commit `64b82194a14198e4d726c47af829f8ef5686e014`, run with `--path` on a git archive of it.
  - The archive's sha256 is in `SOURCE-archive.txt`: `4375c38b…9e7304d`. It was re-checked after the runs against a fresh `git archive`.
  - The archive was extracted to `/tmp/r2b/proj-64b8219` and imported once (`runs/import`).
  - After the runs, that copy differs from the archive only by `.godot/` and `*.import` files. These are import output; no source file differs.
- The repo itself was never used as `--path`.

**Run isolation**
- Every run goes through `drivers/run3.sh`.
- Each run gets its own HOME, `--log-file` and `--verification-dir` under `/tmp/r2b/runs-64b8219/<label>`.
- `run3.sh` records stat metadata of the default save dir (`~/Library/Application Support/EnergyFactoryP4`) before and after each run. It does not read the dir's contents.
- All 16 runs report `default_unchanged`; see `runs/*/default-meta-*.txt`. This means the metadata (names, sizes, mtimes) is the same; it is not proof of content.
- `runs/<label>/home/` is not kept. In every run except `import` it holds empty directories only; `import` adds Godot's editor settings and doc cache.

**Input (T2 vs real input)**
- Headless runners (`d1`, `ui`, `theme`) call the UI directly.
- Windowed drivers run the real `p5.tscn` in a real engine window, with the real session, store and settlement code.
  - Their input is synthetic: mouse button and key events sent through `Viewport.push_input` into the GUI.
  - This is T2, as in the E1 drivers. It is not OS-level input, not a human and not the export template.
- Real-input checks (M-01..M-05) were not done here; they are left to the human test.
- The synthetic parts of each driver (fixtures, time moves, picker choice) are listed under "Fixtures and synthetic steps" below.

**Not covered**
- No package was built or locked.
- The f54e9fd package, `pfix/run-20261013T1142Z`, `r2/run-20261013T1426Z` and the E1 evidence were not touched.
- Windows was not run.
- The PM copy review is pending.

## Input sources and hashes

| file | where | sha256 | status |
|---|---|---|---|
| e1_02_v3.gd | `e1/run-20261012T1543Z/drivers/` | 3b7e6b0a5061fde343ad06fdfc61e074f2a51e5dc76cc0821570788c70074252 | locked, run in place, unchanged |
| e1_05_v2.gd | same | d39721601fbfa03e3a8f0bb65d8e08ca08dc9c3e148e8e8ff3053acd6b530040 | locked, run in place, unchanged |
| e1_05_static_strings.py | same | e5e141dbe2961862e05b06ad1692508437a5ef0d099c8224222d6a20963d602d | locked generator, unchanged |
| e1_06_v2.gd | same | e9fd73f0cbcee791f22b98df3644c6839200451ac26cd34b3eb2116ee788131b | locked, run in place for comparison |
| e1_08_v2.gd | same | 153fb57dd8663030cf0b42e6f579bfcbd28a805524e7b9ea77d66c22a719365a | locked, run in place for comparison |
| e1_cmp_v2.gd | same | e4f95f3ee2497a0bdf49097a2a10a3b21b2c022abf75ef62c78035901d0baac1 | locked, run in place for comparison |
| e1_cmpd_v2.gd | same | d64d356222d65718a353386870cce3712e8ab2e507ccfac4a5d3056e084d507b | locked, run in place, unchanged |
| e1_cmpp_v3.gd | same | 7f971d1d7d7d8bac97622897de67558e95d88e8d7ddec1450ebbfd9fe4084a0e | locked, run in place, unchanged |
| lib.part | same | 85020d940ec27aadbc2a51f580bc444dad3877efcaa5cfb8bb7b18e8b92b81e2 | locked helper block; copied unchanged into r2b_a6a7.gd |
| static_strings_64b8219.json | `drivers/` | 3088912f0f129e2ea4460f26099364949e549fd76885acf8b40b40f4342e9705 | new: the locked generator run on the 64b8219 copy (549 strings, 32 flagged english). A second generation after the runs was byte-identical. |
| e1_06_r2b.gd | `drivers/` | 12304a8f14c4f08181667c533912f0526c70d123691eaff281d485a6512dc88b | new: copy of e1_06_v2.gd, changes marked `r2b` |
| e1_08_v3.gd | `drivers/` | 3c4956a9852fc8e620797a87c424beef0e88913506ee6f1de1a98b42e4224e26 | new: copy of e1_08_v2.gd, changes marked `v3` |
| e1_cmp_r2b.gd | `drivers/` | 61a899fabf3a46d51bdff635dd6cbde9a2fc0fd72ae5af328a127db052528138 | new: copy of e1_cmp_v2.gd, changes marked `r2b` |
| r2b_a6a7.gd | `drivers/` | 11702879d672d84de0d81302859d69ed2844abe7c0429d145266774f8a800d69 | new; = `dev-scratch/a6a7_head.gd` + `lib.part` + `dev-scratch/a6a7_body.gd` (checked with cmp) |
| run3.sh | `drivers/` | 200e9e0ca4fdbfea0ee93c7d18371f5677f1236b166558a6465518b2392f22df | run wrapper (isolation, metadata, watchdog) |
| run_all.sh | `drivers/` | 6421c59c2b507cb362a0ba8ff8d6883c45441d8a49b2ea22be17231f70537d80 | the run order below |

- Project runners (`tests/p5_*_runner.gd`) are those of the archive (`res://`).
- Each new driver's header names the locked file it was copied from, with that file's sha256.
- The locked v2 files and their evidence are kept unchanged.

## Runs

The runs are in the order of `run_all.sh`. Times are in `RUN-LOG.txt`: 2026-10-14 00:54–00:59 +0800, that is 2026-10-13 16:54–16:59Z. The directory name records when it was set up.

| label | script | result | exit |
|---|---|---|---|
| import | `--import` | import only | 0 |
| d1 | tests/p5_d1_runner.gd (headless) | 44 PASS, 0 FAIL. 36 at 71b6749; new: `a6_which_reports_get_the_card`, `a6_card_lines_match_report`, `a6_live_threshold_close_once`, `a6_save_failure_first_then_once`, `a6_queues_behind_confirmation`, `a6_import_drops_old_result`, `a6_bankrupt_card_no_restart`, `a7_save_time_and_revision_tooltip`. The runner diff only adds lines; no existing test was changed. | 0 |
| ui | tests/p5_ui_runner.gd (headless) | 38 PASS, 0 FAIL | 0 |
| theme | tests/p5_theme_runner.gd (headless) | 31 PASS, 0 FAIL | 0 |
| E1-01-layout | tests/p5_layout_runner.gd (windowed) | P5_LAYOUT_RESULT failures=0 | 0 |
| E1-02 | e1_02_v3.gd (locked) | 33 checks, 0 fail | 0 |
| E1-05 | e1_05_v2.gd (locked) `--strings=drivers/static_strings_64b8219.json` | 14 checks, 0 fail | 0 |
| E1-06-v2-locked | e1_06_v2.gd (locked) | 44 checks, **4 fail (expected, see below)** | 1 |
| E1-06-r2b | drivers/e1_06_r2b.gd | 53 checks, 0 fail | 0 |
| E1-08-v2-locked | e1_08_v2.gd (locked) | 75 checks, **3 fail (expected, see below)** | 1 |
| E1-08-v3 | drivers/e1_08_v3.gd | 82 checks, 0 fail | 0 |
| E1-CMP-v2-locked | e1_cmp_v2.gd (locked) | 166 checks, **13 fail (expected, see below)** | 1 |
| E1-CMP-r2b | drivers/e1_cmp_r2b.gd | 176 checks, 0 fail | 0 |
| E1-CMPD | e1_cmpd_v2.gd (locked) | 73 checks, 0 fail | 0 |
| E1-CMPP | e1_cmpp_v3.gd (locked) | 64 checks, 0 fail | 0 |
| R2B-A6A7 | drivers/r2b_a6a7.gd | 341 checks, 0 fail; 54 PNG; `runs/R2B-A6A7/save/r2b_a6a7_result.json` | 0 |

- A "check" in the E1-style drivers is one `E1CHK` line in `stdout.log`.
- The `0 FAIL` that `run3.sh` prints for the E1-style runs counts `^FAIL` lines only, which those drivers do not print. Their own count is the `fails=` in `E1RESULT`.

## Locked-version runs that fail (expected; comparison only)

A6 and A7 change what three locked drivers expect. Each locked driver was run once, unchanged, to show what changed. The r2b / v3 copy is the one that checks the new behaviour.

**E1-06 v2: 4 fail. All 4 are field-B build-mode samples in the day theme:**
- `day_key_state_contrast`
- `day_F5_L2_rendered_worst_ge3`
- `day_F5_stroke_opaque_uniform`
- `day_F5_fieldB_all_cells_sampled` (valid 0, empty 32)

Cause:
- The night theme's 重试保存 runs a 2 s settlement with a net loss (金币变化 -16.00). Net losses are never exempt from the card, so the offline result card opens.
- v2 has nothing that closes the card, so it was still up when field B was sampled; see `runs/E1-06-v2-locked/save/e1_06_day_fieldB_build.png`.
- r2b records and closes that card (`night_after_retry_card_*`) and gets 0 fail.

**E1-08 v2: 3 fail, all A7:**
- The fails are `F10_{write,verify,replace}_settled_saved_and_live_alerts`.
- They expect the footer to begin with "已保存 · 第 N 版". It now reads "已保存 · 00:57:37", and the version is in the tooltip.

**E1-CMP v2: 13 fail.**

7 are A7 text:
- `M2_{125,150}_{device,ops}_F7_strip_shows_save_status` (4)
- `M2_150_device_night_F7_strip_shows_save_status`
- `M5r_125_F7_strip_shows_save_status`
- `F10t_settled_saved`

They expect "第 N 版" and see "已保存 · 00:58:28".

6 are A6:
- `repair_confirm_150_shown`, `restart_confirm_150_shown`, `repair_confirm_125_shown`, `restart_confirm_125_shown`, `repair_confirm_150_frame_inside_window`, `restart_confirm_150_frame_inside_window`.
- v2's synthetic `tick()` moves the save boundary ahead of the wall clock. Each 重试保存 settlement therefore reports clock_backwards, and the result card opens.
- v2 does not close the card, so the repair / restart click did not open its confirmation. The frame checks then measured a hidden dialog. See `runs/E1-CMP-v2-locked/save/e1_cmp_repair_confirm_150.png`.
- r2b measures and closes the card (`F10t_retry_125_card_*`, `M5_retry_125_card_*`) and gets 0 fail.

## What the new drivers check

### R2B-A6A7 (drivers/r2b_a6a7.gd, 341 checks)

The driver runs on field A at 100 %, 125 % and 150 % (1280×720 window; logical 1280×720, 1024×576, 853×480), followed by a launch case.

**Matrix (each scale).** Each case: a real checkpoint of the fixture, an offline gap, then the session's own batched resume and pump.

| case | fixture | gap | card |
|---|---|---|---|
| n26s | earning | 26 s | no |
| n59999ms | earning | 59 999 ms | no |
| n60s | earning | 60 s | yes |
| n1h | earning | 1 h | yes |
| cap8 | earning | 30 000 s (cap 8 h) | yes, capped |
| cap12 | cap 12 h | 50 000 s | yes, capped |
| clock_back | earning | resume 60 s before the save | yes, clock moved back |
| net_loss | g1 life ended, 5 000 coins, 救助 not yet used | 1 s | yes (net loss) |
| bankrupt | same, 救助 already used | 10 s | yes, bankrupt (processed 1 s) |
| expire233 (R-01) | g1 with 105 s of life, cooler beside, seller | 233 s | yes |

For every card that opens, the driver checks:
- **Lines (`_lines_from_report`):** title 离线结算结果; "实际处理 N 秒 · 本次上限 H 小时"; 金币变化 and 研究点变化 (including 0); the note lines, computed from the report's own fields; and 知道了.
  - The note "超过上限部分不再结算" appears only when the report is capped.
- **Risk line and tone (`_risk_line_and_tone`):** "当前最高风险 · …" when there are alerts. The notes use WarnTitle, or DangerTitle when bankrupt.
- **Layout (`_inside_window_not_cut`):** the card is inside the window and no line is cut. At 125 / 150 % the card does not cover the fixed strip (`card_over_strip` false in `R2BCARD`).
- **Focus (`_focus_on_ok`):** focus is on 知道了.
- **While open:** Tab keeps focus on 知道了, and a click on the map cell or region entry behind the card changes nothing in `world()`. `world()` covers the save file sha, revision, anchor, event_id, state hash, halted, settling, pending command, mode, selection, page, and the dialogs.
- **Close:** by click, Return, Space or Esc, rotated so that every method meets several cases. Before the close, focus is put on a footer button that a pass-through would trigger (`probe()`):
  - click → 导入存档…
  - Return → 重开本轮…
  - Space → 保存
  - Esc → build mode g1 on

  After the close, `world()` is unchanged, so there is no command and no revision. Focus returns to where it was. After an Esc close, build mode is still on, and the next Esc ends it.
- **Alerts after close:** the alert card title, its first 3 lines and the compact strip head equal the order of `current_alerts()` (priority order). They are also the same as while the card was up.
- **Not shown again:** three forced refreshes do not bring the card back.

Other matrix checks:
- n26s and n59999ms: no card, no busy card, nothing queued.
- `cap8_busy_card_seen_during_settlement`: during the 8 h settlement, the busy card (正在结算离线进度) is up and turns into the result card in place. See the observation on its progress text below.
- `expire233_r01_life_end_stops_output_not_simulation` (R-01):
  - 233 s processed, ticks +233;
  - coins +105.00, research 0, not capped;
  - g1 `normal_expired`, heat 0;
  - risk line "当前最高风险 · 寿命耗尽：场地A A1 基础机组 停止发电，维修后恢复。", no note.

**A7 (each scale), after a real 保存 click:**
- The footer reads "已保存 · HH:MM:SS". The time is the local time of `utc_anchor` as read back from save.json, computed in the driver with `Time`, not with the product's helper.
- The tooltip reads "保存版本 N", where N is the file's revision (rev0 + 1).
- The text contains no "版", and the label is not cut.
- At 125 / 150 % the fixed strip shows the same text and tooltip, fits, and sits on the window bottom. This holds both at the page top and at the page end. At 150 %: strip y 452, h 28, viewport 853×480; at the page end the scroll is 205 and the strip is unchanged.
- At 100 % there is no strip.

**Flows (each scale):**
- F1 save failure first:
  - With an injected write failure, the result waits while "尚未保存 · 经营已暂停" shows. The tooltip keeps the reason and the technical detail.
  - After a real 重试保存 click, the card opens once with the 70 s result. Its revision equals the file's.
  - Further refreshes and a 6 s resume do not repeat it.
- F2: the card queues behind the export picker, then behind the 已导出最后确认快照 notice. It opens after the notice's 知道了.
- F3: a result waiting behind the import confirmation is dropped by the import. No card appears, and the revision goes up by 2, because import_save commits twice.
- F4: the card waits behind the export picker and opens after the picker's 取消.
- F5: the card waits behind 确认重开本轮, which keeps its pending command. It opens after 取消. Closing it with Return (focus back on 重开本轮…) does not restart.

**Launch:**
- New save: no card.
- Then a save written 9 h before now by the product's own p4_session, and a real `p5.tscn` `_ready` with `_process` on.
  - The card opens with 28 800 s processed, capped.
  - Under the open card the game keeps running: ticks 28800→28815, and the online autosave moves the revision 3→4, with the file revision 4.
  - The card stays open with focus on 知道了. The driver ran frames until it saw the autosave revision (1369 frames, 11.6 s).
- Closed by click with no change.
- A second launch on the same save seconds later gets a new offline report under 60 s: no card, and the 9 h result is not shown again.

### E1-06 r2b (53 checks; v2 had 44)
- After each theme's 重试保存, the card that the retry's own settlement may open is recorded and closed by click.
- One clock-moved-back card per theme is then opened on purpose. Its text, notes line, risk line and 知道了 go through the same live contrast harvest as the other controls.
- No theme colour, threshold or sampling changed.

### E1-08 v3 (82 checks; v2 had 75)
- `F10_*_settled_*` now expects "已保存 · HH:MM:SS". The driver reads `utc_anchor` and revision back from save.json independently of the UI.
- New checks:
  - `a7_text_and_tooltip_follow_commits`: two real builds, one revision each.
  - `a7_<stage>_failed_keeps_reason`: no time and no version on failure; the reason and technical detail are kept.
  - `a7_<stage>_retry_moves_revision`.
- Real revision advance and recovery are still checked.

### E1-CMP r2b (176 checks; v2 had 166)
- A7 text and tooltip; the strip must equal the footer. The halted expectations are v2's, unchanged.
- The retry cards at 125 % (`F10t_retry_125_card_*`, `M5_retry_125_card_*`): inside the window, lines match the report, focus, and closed by click with no save change.

## Fixtures and synthetic steps (T2 parts)

Every fixture is recorded as `E1FIXTURE` in `stdout.log` and in the result JSON.
- **Live state:**
  - `earning()`, `aid_state()`, cap12 and `expire_state()` are real `p3_model` build commands (the same as `tests/p5_d1_runner.gd`), each followed by a real checkpoint.
  - `expire_state()` then sets g1 durability 105 and heat 0.
- **Offline gap:** the session boundary is put `ms` before now. Then come the session's own batched `resume` and `pump_settlement`, with a refresh after each pump. This is what `_ready` / `_process` do after a sleep or a closed game. The clock-back case resumes 60 s before the boundary instead.
- **Focus before a keyboard close:** set with `grab_focus`, standing for Tab.
- **File picker:**
  - Export (save mode): `current_dir` / `current_file` are set and the picker's own OK button is clicked.
  - Import (open mode): the OK button stays disabled until a list item is selected, and the list is not driven. The driver hides the picker and then emits `file_selected`, the order Godot 4.7.2's FileDialog uses (`dev-scratch/fd_order/`).
  - The other dialogs' buttons are clicked.
- **`_process`:** off while a matrix case is driven, as in the E1 drivers. `ui.refresh()` after a click stands for the per-frame refresh. The launch case turns `_process` on.
- **Launch case:** the matrix save files are moved aside, and kept in `runs/R2B-A6A7/save/matrix_saves/`.
- **Export files:** written next to the save dir (`runs/R2B-A6A7/r2b_a6_export_s{100,125,150}.json`).
- **Save failures:** injected through the existing `configure_failure` / `store.failure_stage` test seam.

## Observations (not changed in this batch)

**1. The busy card's progress text and bar stay at 0 during a settlement.**
- In `cap8_busy_card_seen_during_settlement`, after 3 pumps the settlement had processed 216 of 28 800 s. The card still read "已处理0 / 28800秒，完成前暂不可操作。", with bar value 0.
- Cause: `refresh()` returns early when its key is unchanged (`src/p5_main.gd:791-793`). The key holds `settlement.is_empty()` but not the progress, and ticks do not move until the settlement ends. So lines 806-809 do not run again.
- The same gate is at 71b6749 (`src/p5_main.gd:756-758`), so this predates A6. Under A6 this busy card is the one that turns into the result.
- Not changed: it is outside the A6/A7 scope.

**2. Leftover settlement notice when the card opens.**
- In the launch case, at the frame the card opened, the footer notice label held "正在结算离线，操作暂不可用；已保存 revision 3". After the 1369 frames it was empty.
- Path: on the last pump, `p3_main.gd:115` sets that text after `refresh()`. `p5_main.gd:683` clears it only while a settlement is running. So the text stays until the next refresh whose key changes, at the latest the next tick or save.
- The same path exists at 71b6749 and f54e9fd.
- Not measured: how long it stays on screen, and whether that frame was drawn.
- This text contains "revision", which A7 moved out of the visible footer. Whether to clear it is left to the coordinator / PM.

**3. Stale comment in r2b_a6a7.gd.**
- Header line 23 says the launch save is "2 h old"; the code writes it 9 h old (lines 537-549).
- The file was not edited after the run, so that it stays the file that ran.

## Dev runs (dev-scratch/)

**Scratch runs (not evidence)**
- Before the commit, the drivers were developed against a scratch copy, `/tmp/r2b/scratch`.
- `dev-scratch/sync.sh` copied the three working-tree files into it. `dev-scratch/dev-run3.sh` is the wrapper for those runs, and `dev-scratch/scratch_e1.sh` ran the locked E1 drivers against it to see which expectations A6/A7 touch.
- Those runs are not evidence and their outputs are not kept, except `fd_order/`.

**fd_order**
- `fd_order/` holds the probe `fd_order.gd` and its output.
- In modes 4 and 0, Godot 4.7.2's FileDialog emits `file_selected` after it has hidden itself (`visible_in_handler: false`).

**First run_all attempt (not kept)**
- The first `run_all.sh` attempt on the archive hung after `import`. The watchdog's background `sleep` held the pipe of `$(… | tail -1)` open.
- It was stopped. `run3.sh` was then changed: the watchdog's output now goes to /dev/null, and its sleep is killed with it.
- The archive was re-extracted fresh, and the runs dir and `RUN-LOG.txt` were reset.
- All 16 runs above come from the second attempt.

## Index

`INDEX-SHA256SUMS.txt` lists the sha256 of every file in this directory except itself.
