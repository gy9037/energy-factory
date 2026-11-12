# Handoff · UI-LAYOUT-A · 2026-10-29

- Executor: Claude Opus (OpenCode session, provider concertcalendar / claude-opus-5-5), single main executor.
- Sessions: 11:13–14:00 (A0 + LayoutSpec, commit `ddc49876`), 14:02–~16:20 (A1 host + part of A2, this commit). 3 h cap for session 2 = 17:02; handed off before it.
- Branch: `feature/ui-layout-a` from `fix/export-include-ui-svg` @ `3efd9d9f`. Local commits only; no push, no PR, no merge.
- Status: **A0 done; A1 done (`1e1b1ce7`); A2 implemented, `a2-suite-1` green; export/probe in the A2 section below.** Not accepted; no acceptance claimed. Report: `docs/verification/UI-LAYOUT-A.md` (includes the assertion-change ledger).

## Done (verified unless marked)

| Item | Path | Verification |
|---|---|---|
| A0 baseline | `docs/verification/evidence/ui-layout/a0-baseline/` | FINAL True, 13 jobs 0 failures |
| LayoutSpec + table tests | `src/formal/ui/layout_spec.gd`, `tests/formal/ft10_layout_spec_runner.gd` | 461 / 0 |
| A1 host (Root/TopBar · Body[NavRail · BuildMenu · MapStack · Inspector] · StatusBar) | `src/formal/formal_main.gd` | `a1-suite-3` FINAL True on the committed source (15 jobs 0 failures; numbers in the report); `a1-suite-2` FINAL True one cosmetic step earlier |
| Fit / 75 % zoom (D7), 全场 step, per-field fit restore | `grid_basis.gd`, `field_view.gd`, `information_shell.gd` | a1 runner: opens at 75 %, 全场 fits all six fields at 6 slots |
| Map overlay (IGNORE, nodes / links / 未接通 / selection ring) | `src/formal/ui/map_overlay.gd` | a1 runner: hover hit = FieldView, click through selects G1, wheel zooms |
| 本场概览 (chain card, 5-stage flow, ops/扩建, devices, progress, 更多) | `src/formal/ui/overview_panel.gd` | a1 runner: flow `[1,1,1,0,0]`, missing 降压/配电 |
| Plan §4.2 hide-not-dismiss; offline toast; D1 card unchanged | `formal_main.gd` `_refresh_hud_cards` | a1 runner `A1-hud` |
| Two-line build cards at 208/240·s (A2 item) | `src/formal/ui/build_menu.gd` `card_text` | art / matrix / a1 |
| A1 test + screenshot matrix | `tests/formal/ft10_layout_a1_runner.gd`; suite jobs `a1`, `a1-shot` | 24 PNGs in `a1-suite-*/jobs/a1-shot/screens/` |
| Test migrations (10 entries, old → new → reason → layer) | report ledger | all functional assertions kept |

### a1-suite-2 (FINAL True, source_unchanged true)

spec 461/0 · a1 713/0 · art 341/0 · matrix 3393/0 · ft03ui 199/0 · ft07ui 19530/0 · help 660/0 · settings 143/0 · tutorial 224/0 · notify 137/0 · pages 52/0 · details 56/0 · sale 319/0 · matrix-shot 3571/0 · a1-shot 693/0.
Check counts differ from A0 where a test path changed (art 343→341: two width checks became one LayoutSpec check per theme; matrix 3405→3393 / matrix-shot 3583→3571: the main menu's two "≥250·s / 210·s" checks became one LayoutSpec check per slot; ft07ui 19489→19530: one is the added wheel step; the other +40 are all in `NAV-confirm-research-*` (5 per-frame trace checks repeated per polled frame). Verified by diffing the two result.json files by check name: the per-key counts vary 114/119/149 in **both** A0 and A1, with different keys getting the long runs, so that total depends on frame timing, not on the layout). a1-suite-1 is the pre-migration failure record.

## A2 session (2026-10-29 ~16:19–19:20, same executor)

Checkpoint note: the 1 h checkpoint (≈17:19) passed without a separate written checkpoint; work state at that time was "A2 implementation in progress, no runs yet".

### Done

| Item | Path | Verification |
|---|---|---|
| Selected detail: hero (icon / name / L# · status), 2×2 出力·热度·寿命·维护 (non-generators: role metric / 占地 / 等级 / 已付), 电网连接 上游 / 下游 / 当前产能, action groups 升级 / 维修·暂停 / 定位·移动 (+取消选中); old body text, warn, problems, states, hint kept | `src/formal/ui/selection_panel.gd`, `formal_main.gd` `selected_detail` / `_locate_selected`, `field_view.gd` `center_cells` | a1 runner A2 checks at 6 slots; panel members used by m1 / ft05 / b04 / notice runners unchanged |
| Build detail: hero, 2×2 造价·占地·出力·热度, 放置规则 (✓/✗ from the real preview reasons) | `formal_main.gd` `build_detail` | a1 runner, 6 slots |
| Locked kinds as cards (`Locked_<kind>`, `需 T2-00 …` / `T3-00` / …) under `未解锁 · N` | `src/formal/ui/build_menu.gd` | a1 runner (exact text, disabled, FOCUS_NONE, T2 + T3 present) |
| Risk 1 top bar 1280@150 one row (compact: brand hidden, 设置 icon-only + tooltip) | `formal_main.gd` `_relayout` | a1 runner: top bar = spec height at all 6 slots (ledger #11) |
| Risk 2 本场目标 no longer covers row 1 (moved bottom-left above the tutorial card) | `formal_main.gd` `_build_ui` | a1 runner: goal card ∩ row 1 / labels = ∅ |
| Risk 3 overlay tags thinned (40·s px/cell threshold, overlap rejection, selected first) | `src/formal/ui/map_overlay.gd` `tag_boxes` | a1 runner: tags disjoint at 75 % and 全场; none below threshold without selection |
| Risk 4 全场 < 75 % | report "What A2 changed" | stated as expected |
| Risk 5 one re-centre on selection | report "What A2 changed" | recorded, not changed |
| Suite | `docs/verification/evidence/ui-layout/a2/a2-suite-1/` + `.log` | FINAL True, source_unchanged; spec 461 · a1 1015 · art 341 · matrix 3393 · ft03ui 199 · ft07ui 19615 · help 660 · settings 143 · tutorial 224 · notify 137 · pages 52 · details 56 · sale 319 · matrix-shot 3571 · a1-shot 995; all 0 failures. Working tree hash-checked = suite source manifest before commit |
| Screenshots | `a2-suite-1/jobs/a1-shot/screens/a1-{1280x720,1920x1080}@{100,125,150}-{default,fit,build,selected}.png` (24) | — |
| Runner hooks | `docs/formal-art/ui_layout_run.py` (`a2q-*` = a1 only; `panel-*` = panel regression set), `docs/formal-art/ui_layout_export.py` (export / smoke / probe) | — |

ft07ui 19615 vs 19330 (A1 suite-3): frame-timing dependent per-frame trace checks (see the A1 note below); 0 failures.

### Not done / out of this slice

- Panel regression set (`m1_runner`, `ft09_b04`, `ft05_v03`, `ft05_runner`, `m1_feedback`, notice runner) was **not run** separately (hook `panel-*` exists); ft03ui (which reads `panel.title/body/move_btn/clear_btn`) is in the green suite. Members / signals these runners use are unchanged → inferred, not verified.
- Category tabs (optional D10) not done; search deferred (D10).
- User feedback received later (not in this slice, schedule separately): overlay round nodes hidden by default; expansion fog; G1 shown 1×1.
- 去建造 still only opens the build column.
- Independent review, Codex PM acceptance, user approval — required, not requested by me.

### Export (macOS universal release)

Done from `755e9bdf`, EXPORT PASS; details in "A2 export" at the end of this file.

## Not done after A1 (historical, superseded by the A2 section above for items 1, 2, 6)

1. **A2 selected inspector**: the 2×2 device detail (造价/占地/出力/热度), grid connection line, 升级/维修/暂停/定位 grouping. Today the selected state shows the existing `SelectionPanel` (all actions work) at the LayoutSpec `insp_sel` width.
2. **A2 build inspector**: hero + 2×2 + 放置规则 + 放置到场地/取消. Today: title / price / footprint / hint text (`_fill_panel` build branch); locked kinds are listed with their tech in the menu ("未解锁：G2（需 T3-00）…") as before, not as cards.
3. Category tabs (D10 optional) — not done; search deferred per D10.
4. **macOS universal export + export smoke + `m1_package_probe`** — not run at A1 (`m1_package_probe.gd` edited: deselect + `ensure_control_visible(round_btn)` before the 结束本轮 click). **Resolved in A2:** export done and the packaged probe passed 23/0, see "A2 export".
5. Overview chain-card "去建造" only opens the build column (no stage filtering).
6. Visual polish seen in the screenshots: at 1280@150 the top bar wraps to two rows (settings on row 2; the spec height is a minimum so tests pass but it differs from the mockup); the 本场目标 card can cover the first map rows/labels at 75 % (it is pointer-transparent); overlay tags of adjacent devices overlap at small zoom.
7. Independent review, Codex PM acceptance, user approval — required, not requested by me.

## Risks / notes

- `top_land` / `top_tech` moved from the top bar into the overview (labels kept as members). Tests that read their text still pass; any external doc that says "top bar shows land" is now stale.
- Fit zoom can go below 75 % (e.g. 28 % at 1280@150 build); `ft10_art_runner.gd:845` asserting 75 % minimum still passed because it does not press 全场.
- Selecting a device widens the inspector (300→320·s), so the map re-centres once (ledger #3). Intentional per README.
- The working tree has many pre-existing untracked `.uid`/evidence files; only intended files were staged. Run directories are not committed (large); they stay on disk.
- No Godot process left running at hand-off.

## Commit

See the commit on `feature/ui-layout-a` after `ddc49876` (SHA in the session receipt). Staged: the product UI files, the test runners listed in the ledger, `ft10_layout_a1_runner.gd`, `ui_layout_run.py`, the report, this handoff, and the suite logs `a1-suite-*.log`.

## A2 commits

- `755e9bdf` — A2 source + tests + report/handoff + `a2-suite-1` log/manifest (working tree hash-checked = `a2-suite-1` source manifest before commit; 1987 files, 0 mismatches).
- Follow-up commit — this export record + small export evidence (`export-result.json`, exit/argv files, smoke/probe logs, probe `result.json`); product source unchanged vs `755e9bdf`.
- Local only on `feature/ui-layout-a`: no push / PR / merge.
- Time: A2 session ≈16:19–18:55, inside the 3 h cap (19:19).

## A2 export (from commit `755e9bdf`, run 18:50–18:52)

Script: `python3 docs/formal-art/ui_layout_export.py 755e9bdf docs/verification/evidence/ui-layout/a2-export-755e9bdf` (`git archive` of the commit → `builds/formal-f1/755e9bdf/source`, import, `--export-release macOS`, `ditto` unzip, `lipo`, smoke, packaged probe). Old builds (`3efd9d9f`, `ba0d867c`, `e01f9de2`) untouched. Result: `docs/verification/evidence/ui-layout/a2-export-755e9bdf/export-result.json` — **EXPORT PASS True**.

| Item | Value |
|---|---|
| ZIP | `builds/formal-f1/755e9bdf/macos/EnergyFactoryFormalF1.zip` — 68,017,910 bytes, sha256 `d6be97103152a0cd940e8b88b379564aa26c42f43fd51f25bc2e1a43d3f2a198` |
| App | `builds/formal-f1/755e9bdf/macos/unzipped/Energy Factory Formal Test.app` (172 MB), bundle id `org.energylab.energyfactory.formaltest` 0.1.0 |
| Binary | `Contents/MacOS/Energy Factory Formal Test`, sha256 `500211a91e9719d66467ef0ef56a835942f23fa1cce43699392335c4774398ff`; `lipo`: **x86_64 arm64** (universal) |
| PCK | `Contents/Resources/Energy Factory Formal Test.pck` — 8,962,856 bytes, sha256 `0771574240483e15435cc88aaaf39c2d343a0bbae12ff0a04828d232be72ecff` |
| Import / export | exit 0 / exit 0; no SVG error lines |
| Launch smoke (release binary, `--quit-after 240`) | exit 0; no script error; no `UI art SVG failed` / `missing`; save generations world-2/3/4 written to the isolated home |
| `m1_package_probe` (pinned engine `--main-pack <pck>`, probe script from the commit, driver sha256 `5a064a15…6309`) | exit 0, **23 checks / 0 failures**: real window renderer (macOS), pause / resume via visible control, 结束本轮 opens confirmation (the A1 deselect + `ensure_control_visible(round_btn)` click — now **verified in the package**), cancel keeps the chain, save / reopen; screenshots `probe/out/01..05-*.png` |
| Log grep | `ERROR` / `SCRIPT` / `missing` / `failed` in smoke + probe `godot.log` / `stderr.txt`: 0 matches |

Labels: verified (files above). The smoke runs headful for 240 frames only; no manual play-through was done.
