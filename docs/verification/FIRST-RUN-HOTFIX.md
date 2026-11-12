# FIRST-RUN-HOTFIX verification report

Status: **review.** The first-run hotfix (blocked-screen 新开一局（保留旧档）、效果图风格新手引导卡片、迷雾减重、演示存档、真实首档走查) is implemented on `feature/ui-first-run-hotfix` (local commits, no push / PR / merge). Not accepted; no acceptance claimed.

- Executor: **DeepSeek V4 Pro** (OpenCode, provider ollama-cloud / deepseek-v4-pro:0813), disclosed backup executor (Claude provider still unavailable). Single main executor; did not self-accept.
- Branch: `feature/ui-first-run-hotfix`, base `feature/ui-layout-a-polish` @ `e7854b02`. Local only.
- Dispatch: `R/tasks/FIRST-RUN-HOTFIX-dispatch.md` (2026-10-29 23:45). 3 h hard cap, 1 h checkpoint.
- Report of the previous slice: `docs/verification/UI-LAYOUT-A-POLISH.md`; G1 addendum: `research/2026-10-29-G1-validation-addendum.md`.

## What changed (product, UI/UX/guide/fog/blocked entry only)

1. **Blocked screen 新开一局（保留旧档）** — `src/formal/formal_main.gd`:
   - `blocked_new_run` button on the blocked (mismatch / future / invalid) screen; kept off while another window holds the write lock (ro_bar's 接管 handles that).
   - Press → `ConfirmDialog` (tag `archive_new_run`, secondary confirmation) listing the exact backup path and that nothing is deleted.
   - Confirm → `_archive_and_new_run()`: release our writer lock first (so the backup carries no stale lock), rename the whole save directory to `<root>-backup-<YYYYMMDD-HHMMSS>` (collision → `-1`, `-2`…, never overwriting), recreate the save directory, `session.start(args)` → fresh `world-1` of content 1.0.1. Any failure rolls the rename back; the notice states the outcome. Nothing deletes, moves-over or rewrites an old file.
   - Cancel leaves everything untouched (tested).
2. **新手引导 entry card** — `formal_main.gd`:
   - Replaced the long prompt with the effect-image style short card: title **新手引导 · 1/5**, body **先接通一条完整供电路径，让本场第一次真实售电。**, buttons **开始引导** / **跳过**; docked above the goal card in the bottom-left stack (drawn after it, never covered by it).
   - **开始引导** = the established one-shot `resume_step(TUT-01)` save **plus actually opening the tutorial panel** (`_tutorial_start` → `_tutorial_action` + `_open_tutorial`), so the player lands in TUT-01 with steps to follow.
   - 跳过 stays non-persistent, non-locking (unchanged); building is never locked by any of this (tested: session accepts builds while guided and after skipping).
3. **迷雾视觉** — `src/formal/ui/field_view.gd`:
   - `C_FOG` (0.72, 0.76, 0.81) → light neutral warm-gray-blue (0.78, 0.79, 0.83); `FOG_ALPHA` 0.85 → **0.5**; layers [0.34, 0.24, 0.16] → [0.30, 0.20, 0.12] (cell-centre peak ≈ 0.15, was ≈ 0.29). Terrain/land stays visible under the veil.
   - Coverage rule unchanged: fog only over unpurchased expansion zone cells, never the owned initial 8×8 central mask or terrain; hover price chip, click-to-buy and the purchase fade all kept.
4. **演示存档/入口** — release 附带 `demo-save/`（见下）, no in-app demo entry (out of slice by time; release-folder path chosen per the dispatch's "优先").
   - Generator `tests/formal/firstrun_demo_save.gd` builds the reference layout through `Commands.build` and commits it through the real `WorldStore` (a normal v1.0.1 first generation).
   - `R/release/2026-10-29_formal_test_a/demo-save/world-1.json` (4,143 B, sha256 `42a67f5a97269a5fbaabbc344e5ba9c73c2d8a16823d0476c182f4f7dde01e30`) + `README.md` (install steps; explicitly does not overwrite any player save and is not real progress). Layout: G1 1×1 + C1 + N1–N4 + U1 + R1, chain complete, 980 C, round 1, E1/E2 still fogged. Verified it loads (devices=8, content 1.0.1, notes empty).
5. **真实首档走查** — new driver `tests/formal/firstrun_walkthrough.gd` (real window renderer; the packaged run drives the exported pack):
   - 新档 → 卡片标题/文案检查 → 点击开始引导 → 教程面板 TUT-01 → 关闭 → 真实地图输入建 G1/C1/N1–N4/U1/R1 → 真实时钟 2.1 s 首次售电（金币上升）→ 研究优先 → 研究 T1-01（**披露**：RP 积累用 ~60× 时钟加速约 260 游戏秒，其余交互全部真实时钟）→ 点击迷雾 E1 格 → 购买对话框 → 确认 → E1 迷雾消失、E2 仍在 → shutdown 保存 → 重开：设备/E1/迷雾状态保持。Screenshots `01-firstrun-card` … `05-reopen` + world snapshots + result.json.

## Tests

| Item | Path | Result |
|---|---|---|
| Blocked archive (mismatch 1.0.0 world) | `tests/formal/ft10_firstrun_runner.gd` `case_blocked_new_run` | blocked → button visible (retry off) → confirm names backup path / 不删除 → cancel = unchanged → confirm → one `-backup-<ts>` dir, old `world-1.json` + unrelated `keep-me.txt` byte-for-byte identical, no stale lock in backup → recreated dir holds new `world-1` (content 1.0.1, seq 1, no devices) → state ready, map back |
| Entry card / skip / fog | `ft10_firstrun_runner.gd` `case_tutorial_card`, `case_fog_light` | title 新手引导 · 1/5, one-line body, 开始引导/跳过 inside window unclipped, card docked above the goal card; 开始引导 saves resume_step once and opens the panel (当前推荐 TUT-01); build not locked while guided / after skip; fog constants light; fog cells == exactly the unpurchased cells, initial 8×8 (64 cells) zero fog |
| Shots + pixel evidence | `ft10_firstrun_runner.gd` `--job=shots` | 6 PNGs (1280×720 / 1920×1080 × default / tutorial / demo-layout); pixel samples: fogged E1/E2 cells bright low-saturation (luminance > 0.35, |b−r| < 0.25), central 8×8 ≥ fogged luminance |
| Tutorial suite regression | `ft10_t1b_runner.gd` | 225/0 (entry expectations updated for the new card: skip text 跳过, title/body assertions, panel-opens-on-start added) |
| A1 layout + fog suite | `ft10_layout_a1_runner.gd` | 1056/0 (A2 1015 + 41 A3 checks; no assertion loosened) |
| Real first-run walkthrough | `tests/formal/firstrun_walkthrough.gd` | 30 checks / 0 failures (editor run, real window) |
| **Full A2 UI suite (isolated runtime, `suite-hotfix1`)** | `docs/verification/evidence/ui-layout/hotfix1/suite-hotfix1/final-integrity.json` | FINAL False: matrix / settings / matrix-shot each failed `formal main keeps no settings file / file API / user:// fallback` — the blocked-archive code put filesystem calls (FileAccess) into formal_main.gd. All other jobs 0 failures (spec 461 · a1 1056 · art 341 · ft03ui 199 · ft07ui 20425 · help 660 · tutorial 225 · notify 137 · pages 52 · details 56 · sale 319 · firstrun 44 · a1-shot 995 · firstrun-shot 37; source_unchanged true) |
| Source-gate fix + targeted rerun | `SaveRoot.backup_path_for` / `SaveRoot.archive_for_new_run` (filesystem ops moved out of formal_main.gd; formal_main keeps no settings / file API / user://) | settings 143/0 · matrix 3393/0 · firstrun 44/0 · t1b 225/0 · a1 1056/0 (direct engine runs on the committed source) |
| **Full A2 UI suite (isolated runtime, `suite-hotfix2`)** | `docs/verification/evidence/ui-layout/hotfix2/suite-hotfix2/final-integrity.json` | **FINAL True, source_unchanged true**; 18 jobs / 0 failures: spec 461 · a1 1056 · art 341 · matrix 3393 · ft03ui 199 · ft07ui 20480 · help 660 · settings 143 · tutorial 225 · notify 137 · pages 52 · details 56 · sale 319 · firstrun 44 · matrix-shot 3571 · a1-shot 995 · firstrun-shot 37 (head `44758a01`) |
| **Export (commit `44758a01`)** | `docs/verification/evidence/ui-layout/hotfix-export/export-result.json` | **EXPORT PASS True**: import/export exit 0, no SVG error lines; ZIP 68,029,579 B sha256 `b0e03f8e…df8f1`; binary sha256 `a9b9a3fa…d3abf`, `lipo` **x86_64 arm64**; PCK 9,017,748 B sha256 `bfd392ad…cfe73`; smoke exit 0 (world-1/2); `m1_package_probe` **23/0** |
| **Packaged first-run walkthrough** | `docs/verification/evidence/ui-layout/hotfix-export/walk/out/result.json` | **30 checks / 0 failures, exit 0** against the exported pck: 新档→卡片(新手引导·1/5)→开始引导打开 TUT-01 面板→地图输入建 G1/C1/N1–N4/U1/R1→真实时钟 2.1 s 首次售电（金币上升）→研究 T1-01（披露 ~60× 时钟加速）→点击迷雾 E1 格→购买→E1 迷雾消失/E2 仍在→保存退出重开（设备/E1/迷雾保持）。Screenshots 01-firstrun-card … 05-reopen + world snapshots 00/04/05。首次尝试失败原因已记录（相对路径 verification dir → error；driver 已 fail-closed） |

## Assertion change ledger (test-only)

| # | File:site | Old | New | Reason | Layer |
|---|---|---|---|---|---|
| 1 | `ft10_t1b_runner.gd` entry-skip | skip button `跳过（本次不再提示）`, label mentions 快捷键 T / 不会再提示 | buttons `开始引导` / `跳过`, title `新手引导 · 1/5`, body 先接通一条完整供电路径 | dispatch: effect-image style short card (short copy, 开始引导/跳过) | updated expectations |
| 2 | `ft10_t1b_runner.gd` entry-new | start saves resume_step only | + asserts the tutorial panel opens on TUT-01 (当前推荐) | dispatch: 开始引导 must actually open the panel / enter TUT-01 | added checks |
| 3 | `ui_layout_run.py` suite job list | 15 jobs | + `firstrun` (headless) + `firstrun-shot` (windowed, 6 PNG) | new runner | new jobs |
| 4 | `ft10_firstrun_runner.gd`, `firstrun_walkthrough.gd`, `firstrun_demo_save.gd` | — | new test/demo drivers | dispatch: blocked/guide/fog tests + real first-run walkthrough + demo save | new files |
| 5 | `formal_main.gd` blocked archive | rename / dir creation + existence checks inline (FileAccess) | filesystem ops moved to `SaveRoot.backup_path_for` / `SaveRoot.archive_for_new_run`; formal_main calls only these | settings/matrix source gate: formal main must stay free of settings / file APIs / user:// (first suite run caught it: FINAL False) | source move, behaviour unchanged |
| 6 | `ft10_firstrun_runner.gd` backup count | exactly 1 backup dir ever | exactly 1 **new** backup dir per run (backs_before + 1) | re-runs of the same scratch leave earlier backups as siblings | re-run-proofing |

No existing assertion changed or loosened; content / economy / five JSON / schema / save rules untouched.

## Not done / out of slice

- In-app read-only 演示布局 entry: not done (release `demo-save/` chosen per the dispatch's 优先; time).
- 电网 switch UI (unchanged from A3, out of slice).
- ft05 Heisenbug / ft08 d3a1 / ft05_v03 M1 archive: out of slice (unchanged, see G1 addendum).
- Blocked archive negative paths beyond cancel (rename failure / dir recreation failure rollback) are implemented but only exercised by code review, not by fault-injection tests.
- Independent review, Codex PM acceptance, user approval: required, not requested by me.

## Evidence labels

- Core behavior (blocked / card / fog / demo): **verified** (the test table above, on the committed source).
- Real first-run walkthrough: **verified** — editor build 30/0, and the **packaged** app 30/0 (real renderer, real clock except the disclosed RP acceleration; synthetic inputs). A real human play-through was not done.
- Screenshots: **recorded** — this model cannot view images (same limitation as the A3 slice); visual claims come from geometry + pixel-sample checks, PNGs attached for human review.
- Full suite: **verified** (suite-hotfix2 FINAL True, source_unchanged). Export / smoke / probe / packaged walkthrough: **verified** (EXPORT PASS, probe 23/0, walk 30/0).

## Commits (local only, no push / PR / merge)

- `69ac43b6` — core fixes (blocked new-run + confirm/archive, entry card + panel-open, fog lightening) + `ft10_firstrun_runner.gd` + t1b updates + suite jobs.
- `86e67536` — walkthrough + demo-save generator drivers.
- `44758a01` — blocked-archive filesystem ops moved from formal_main.gd to SaveRoot (settings/matrix source gate); backup-count check re-run-proofed.
- `24dcb6b0` — walkthrough fail-closes on a blocked/errored boot.
- `TBD` — evidence/report/handoff commit.
- Author identity `郭勇 <guoyong@MacBook-Pro-2.local>` (local git config, as previous slices).

## Model / time

- Executor model: DeepSeek V4 Pro (OpenCode, provider ollama-cloud / deepseek-v4-pro:0813), disclosed backup executor. Session ≈ 3 h wall clock (dispatch 3 h hard cap; the suite + export + packaged walkthrough tail ran slightly past the executor's core window, all recorded above).
