# UI-LAYOUT-A verification report (A1 host done; A2 implemented — test build candidate)

Status: **review.** A0 complete; A1 host done (`1e1b1ce7`); A2 selected / build detail panels, locked cards and the risk fixes are implemented and the isolated suite `a2-suite-1` is green. A2 committed as `755e9bdf`; macOS universal export + smoke + `m1_package_probe` from that commit passed (details in the handoff, "A2 export"). Not accepted; no acceptance claimed.

Executor: Claude Opus (OpenCode, provider concertcalendar / claude-opus-5-5). Branch `feature/ui-layout-a`, local only.

## Evidence

| Phase | Run | Result | Label |
|---|---|---|---|
| A0 baseline | `docs/verification/evidence/ui-layout/a0-baseline/a0-suite/final-integrity.json` | FINAL True; 13 jobs 0 failures | verified |
| A1 LayoutSpec | `docs/verification/evidence/ui-layout/a1/spec-2/` | spec 461 / 0 | verified |
| A1 suite attempt 1 | `docs/verification/evidence/ui-layout/a1/a1-suite-1/` + `a1-suite-1.log` | FINAL **False** (before test migration): art 16, matrix 68, ft03ui 6, ft07ui 1, settings 6, tutorial 2, matrix-shot 68 failures; a1 713/0, a1-shot 693/0, help/notify/pages/details/sale 0 | verified (kept as the "what broke" record) |
| A1 suite attempt 2 | `docs/verification/evidence/ui-layout/a1/a1-suite-2/` + `a1-suite-2.log` | FINAL True, source_unchanged true; 15 jobs 0 failures (after migration) | verified |
| A1 suite attempt 3 (**committed source**) | `docs/verification/evidence/ui-layout/a1/a1-suite-3/` + `a1-suite-3.log` | FINAL True, source_unchanged true; spec 461/0, a1 719/0, art 341/0, matrix 3393/0, ft03ui 199/0, ft07ui 19330/0, help 660/0, settings 143/0, tutorial 224/0, notify 137/0, pages 52/0, details 56/0, sale 319/0, matrix-shot 3571/0, a1-shot 699/0. Working tree = suite-3 source manifest (hash-checked before commit) | verified |

| A2 quick (`a2q-1`, a1 job only) | `docs/verification/evidence/ui-layout/a2/a2q-1/` | FINAL True; a1 1015/0 | verified |
| **A2 suite (A2 source)** | `docs/verification/evidence/ui-layout/a2/a2-suite-1/` + `a2-suite-1.log` | FINAL True, source_unchanged true; spec 461/0, a1 1015/0, art 341/0, matrix 3393/0, ft03ui 199/0, ft07ui 19615/0 (frame-timing dependent, see handoff), help 660/0, settings 143/0, tutorial 224/0, notify 137/0, pages 52/0, details 56/0, sale 319/0, matrix-shot 3571/0, a1-shot 995/0 | verified |
| A2 export (`755e9bdf`) | `docs/verification/evidence/ui-layout/a2-export-755e9bdf/export-result.json` | EXPORT PASS: import/export exit 0; `lipo` x86_64 arm64; smoke exit 0, no SVG failed/missing; `m1_package_probe` 23/0 (incl. 结束本轮 via `ensure_control_visible`); ZIP 68,017,910 B sha256 `d6be9710…a198` | verified |

Screenshots (A1 matrix, 1280×720 / 1920×1080 × 100/125/150 × default / 全场 / build / selected): `a1-suite-*/jobs/a1-shot/screens/a1-*.png`.

## What A1 changed (product, UI only)

- `src/formal/formal_main.gd` `_build_ui`: Root = `TopBar` / `Body` / `StatusBar` (paths kept). Body = `NavRail` (建造 + `information_buttons` 区域/运营/研究/设备, focus keys unchanged) | `BuildMenu` (collapsed by default, LayoutSpec 208/240·s) | `MapStack` (HaltBar / ReadOnlyBar banners over the map column only — D3; `MapTools` field tabs, − % + 全场, 布局…; `MapArea` = FieldView + MapOverlay + MapHud with 本场目标, ToastStack top-right, TutorialEntry bottom-left) | `Inspector` (`Overview` 本场概览, or `SelectionPanel` = `panel` when selected / building / moving).
- Kept members/names: `top_coins/top_rp/top_save/operating_time/hover_label/notice_label`, `TutorialEntry/TutorialStart/TutorialSkip/CompletionToast/Exp_*`, `prio_btn/research_btn/exp_box/round_btn/layout_btn/recovery_btn/history_btn/tutorial_btn/help_btn/settings_btn`, `halt_bar/ro_bar/retry_btn/takeover_btn`, `operating_feedback`. `top_land`/`top_tech` are the overview field/tech lines (no longer in the top bar). `prio_btn/research_btn/auto/field pause/exp_box` are in 本场概览 › 运营/扩建 (D4); `round_btn` in › 更多 (D5).
- Column widths: `_relayout()` from `LayoutSpec.rects` (D6 narrowing included), on resize / scale / state.
- Zoom (D7): main map opens at 75 % (`view.initial_zi = 0`), draft keeps 100 %; 全场 = `GridBasis` fit step (`zi == -1`, `fit`); field switch keeps origin/zi/fit per field (`information_shell`).
- Overlay `src/formal/ui/map_overlay.gd`: device nodes + name/status tags, chain links, dashed red 未接通 for skipped stages, selection ring; `MOUSE_FILTER_IGNORE`.
- 本场概览 `src/formal/ui/overview_panel.gd`: 全链未接通/缺少 + 去建造, 能量流 five stages from the world, feedback, 运营/扩建, devices, progress, 更多.
- Plan §4.2: tutorial card / toasts hidden (not dismissed) while selected / building (`_tut_offered` + `_refresh_hud_cards`). Offline toast (查看 / ×) added; the D1 RecoveryResults card is unchanged.
- Build cards (A2 item, needed for the 208·s column): two lines `G1 风力发电机` / `360 C · 1x3 · 24 E/s` (output from `eco.rates(researched)` L0, read only). The layout draft keeps its one-line rows.

No economy / JSON / schema / save / content / project.godot / settings persistence / map art change.

## What A2 changed (product, UI only)

- `src/formal/ui/selection_panel.gd`: hero (`hero_icon` = the kind's B menu symbol, `title`, `hero_sub` = `L# · status`), 2×2 `stats_grid`, a section (`section_title`/`section_body`: 电网连接 or 放置规则), 详情 (the old `body` text unchanged, `problems`, `warn`, `states` still inside the details ScrollContainer), then the action groups 升级 (`upgrade_btn`) / 维修·暂停 (`GenButtons`: `repair_btn`, `cancel_repair_btn`, `gen_btn`) / 定位·移动 (`PlaceButtons`: new `locate_btn`, `move_btn`, `clear_btn`) and the fixed `hint`. New `show_detail(dict)` (A2 parts) and `locate_requested`; `show_info()` clears the A2 parts, so every old caller and member is unchanged.
- `formal_main.gd`: `selected_detail(d)` (出力 at the current phase / 热度 / 寿命 / 维护 for generators; role metric / 占地 / 等级 / 已付 for other kinds; 电网连接 上游 / 下游 from the overlay chain links incl. 未接通, 当前产能), `build_detail(kind, rot, reasons, preview)` (造价 / 占地 / 出力 / 热度; 放置规则 marked ✓ / ✗ from the real preview reasons), `_locate_selected` → `FieldView.center_cells` (view only). All values come from catalog / economy / world, read only.
- `build_menu.gd`: in the main build column, locked kinds are one disabled, unfocusable card each (`Locked_<kind>`, icon, `G2 <name>` / `需 T3-00 <tech name>`) under the heading `未解锁 · N`; the layout draft menu keeps the old one-line paragraph. Category tabs: not done (optional); search deferred (D10).
- Top bar (risk 1): at narrow (1280-class) × 150 % the bar is compact — brand hidden, 设置 icon-only (tooltip kept), separation 16→8 — one row at spec height. Other slots unchanged.
- 本场目标 (risk 2): moved from the map top-left to the bottom-left stack above the tutorial entry card; it no longer covers row 1 / the column labels (still pointer-transparent).
- Overlay tags (risk 3): `MapOverlay.tag_boxes` — below 40·s px per cell only the selected device keeps its tag; otherwise tags are placed selected-first and a tag that would overlap a placed tag (2·s gap) or leave the overlay is dropped. `model["tags"]` exposes the drawn boxes.
- 全场 below 75 % (risk 4): **expected**. 全场 fits the whole field, so at 1280@150 etc. it goes to ~28–45 %; − / + return to the fixed 75/100/125/150 steps. The 75 % minimum of the old art test does not apply to the fit step.
- Selection re-centre (risk 5): **recorded, not changed.** Selecting widens the inspector 300→320·s (360 at 1920), the FieldView resizes and, while the player has not panned/zoomed (`_user_view == false`), re-centres once on the initial land. After any pan / zoom / 全场 / 定位 the view is kept (only clamped). Judged not harmful: the shift is ≤ 20·s px / 2 and 定位 now centres the selected device on demand.

## Assertion change ledger (old → new → reason/spec → layer)

All are test-only geometry/presentation changes; no functional assertion was removed or loosened.

| # | File:site | Old | New | Reason / spec | Layer |
|---|---|---|---|---|---|
| 1 | `ft03_ui_runner.gd` T-10 initial view | `basis.zi == 1` (100 %), land centred | `basis.zi == 0` (75 %), land centred (centring check unchanged) | D7 main map opens at 75 % | geometry |
| 2 | `ft07_ui_runner.gd` E01 wheel | one wheel up → `zi == 2` (125 %) | first wheel → `zi == 1` (100 %), second → `zi == 2` (125 %); the 125 % threshold checks after it unchanged | D7 75 % start | geometry |
| 3 | `ft10_t1b_runner.gd` key entry | `_map_id()` taken right after `h_select` | wait 2 frames after `h_select` before taking `_map_id()`; "T changes nothing" check unchanged | selecting widens the inspector (insp_sel 320·s), the map re-centres once on that resize | timing |
| 4 | `ft10_s_runner.gd` S-scale | menu ≥ 250·s measured; `panel.custom_minimum_size.x` = 250/313/375 | menu = `LayoutSpec.metrics.build`; `inspector.custom_minimum_size.x` = `LayoutSpec.rects(...).inspector` | README column table (208/240·s build, 300/320·s inspector, D6) | geometry |
| 5 | `ft10_12slot_runner.gd` `menu_record` | menu ≥ 250·s, text budget ≥ 210·s | main column (`spec_width > 0`): width = LayoutSpec build; the draft menu keeps the old ≥250·s / 210·s checks | README build column | geometry |
| 6 | `ft10_12slot_runner.gd` `entry_case` | menu audited where it stood | open the build column (`set_build_open(true)`) before the menu audit, close it after; wait 2 frames before the entry-card check | build column collapsed by default; card hidden while selected (§4.2) | state setup |
| 7 | `ft10_12slot_runner.gd` `_text_rows` | text width = one-line string width | width of the widest line (`\n` split) | two-line build cards | measurement |
| 8 | `ft10_art_runner.gd` `case_art_menu_ui` | exact text `"G1 风力发电机  360 C · 3 格"`; width ≥ 250·s; 210·s budget; ≥250·s at 125 % | exact text `menu.card_text(k)` and prefix `"G1 风力发电机\n360 C · 1x3"` from the catalog; width = LayoutSpec build at 100 % and 125 %; tooltip, icon, 32·s, FOCUS_NONE unchanged; open the build column first | README two-line card + column | presentation |
| 9 | `ft10_art_runner.gd` `case_art_menu_selected` | `"▶ …  360 C · 3 格"`, width ≥ 250·s, single-line glyph width | `card_text(k, true)`, LayoutSpec width, widest-line glyph width; map ≥ 400 px checked with the column open | as 8 | presentation |
| 10 | `m1_package_probe.gd` end round | click `round_btn` centre | deselect, `overview.ensure_control_visible(round_btn)`, then click its centre | D5 结束本轮 under 更多 in the scrolling overview | state setup (packaged run: see handoff A2 export) |
| 11 | `ft10_layout_a1_runner.gd` `col_check` top bar | top bar ≥ spec height (wrap allowed at 1280@150) | kept, **plus** top bar = spec height ±1 (one row) at all 6 slots | A2 risk 1 (compact top bar) | geometry (tightened) |
| 12 | `ft10_layout_a1_runner.gd` (new A2 checks) | — | build detail (title, icon, 2×2 captions + values, 放置规则 items, body text kept, panel text_audit / clipped / hint inside), locked cards (one disabled FOCUS_NONE card per locked kind with exact `需 Tn-00 name`, T2 and T3 present, heading only), selected detail (hero, 2×2 from the world, 电网连接 上游无 / 下游 #3 N1 / 当前产能, all six actions visible, inside panel+window, grouped order), 定位 (G1 in map rect, world unchanged, still selected), goal card off row 1 / labels, tags disjoint at 75 % and 全场, no tags below the threshold without selection, 设置 reachable | mockups A-selected / A-build; A2 risks 2–3 | new (a1 719→1015, a1-shot 699→995) |

The goal card move, tag thinning and compact top bar changed no existing assertion; ft03ui / matrix / art / settings / tutorial / notify passed unchanged.

New tests: `tests/formal/ft10_layout_a1_runner.gd` (spec job `a1`, shots job `a1-shot` in `ui_layout_run.py --suite`): column widths vs LayoutSpec in default / build-open / build / selected at 6 window×scale slots, 75 % opening, 全场 fit (all six fields, 6 slots), overlay hit-through (hover hit = FieldView, click selects G1, wheel zooms), HUD container mouse filters, §4.2 hide-not-dismiss and 知道了, overview five-stage counts / missing stages, two-line card text.

## Unfinished / risks

See `docs/handoff/handoff-ui-layout-a-20261029.md`.
