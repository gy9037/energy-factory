# UI-LAYOUT-A-POLISH verification report

Status: **review.** The A3 visual convergence slice (round overlay nodes hidden by default, unpurchased-expansion fog) is implemented on `feature/ui-layout-a-polish` and the full A2 UI suite is green on the committed source. Not accepted; no acceptance claimed.

- Executor: DeepSeek V4 Pro (OpenCode, provider ollama-cloud / deepseek-v4-pro:0813), **disclosed backup executor** (Claude providers were all `unknown provider` when this slice was dispatched). Single main executor; did not self-accept.
- Branch: `feature/ui-layout-a-polish`, based on the G1 baseline. Base commit note: the coordinator amended the G1 content commit during this session (`379a2c51` → `a63bdbb4`, docs-only delta: `docs/verification/G1-FOOTPRINT-1X1.md`, `docs/handoff/handoff-g1-footprint-1x1-20261029.md`; product/content trees identical). This slice's commit sits on `a63bdbb4`. Local commits only; no push / PR / merge.
- Report of the previous slice: `docs/verification/UI-LAYOUT-A.md`; this is its follow-up.

## What changed (product, UI/visual only)

1. **Overlay round nodes hidden by default** — `src/formal/ui/map_overlay.gd`:
   - Default (no hover / no selection, near zoom): nothing is drawn over the buildings; the map shows the building art and ground only. `model` still publishes every node / link (host and tests keep reading it).
   - Hover: the hovered device gets its round node + name/status tag (`overlay.hover_id`, fed by `formal_main._refresh_status` → `view.hover_device()`).
   - Selection: the selected device keeps its round node + tag + selection ring.
   - Far view (cell width below `DOT_MIN_CELL` = 36·s px, i.e. large fields at 全场): one small tone-coloured status dot per device instead of nothing (`model["dots"]`), so devices stay readable when the art is tiny.
   - Power links (incl. the dashed-red 未接通) are drawn only while **building** (`overlay.build`), while a device is **selected**, or when a future 电网 switch sets `power_visible` (var exists; no switch UI this slice — the A2 selected panel's 电网连接 section and the 建造 state cover the dispatch's 建造/选中 cases).
   - The overlay stays `MOUSE_FILTER_IGNORE`; hit-through, click-select, wheel zoom and keyboard behaviour are unchanged (existing `A1-overlay` checks).
2. **Unpurchased expansions become fog** — `src/formal/ui/field_view.gd`:
   - Removed: the per-cell `land-purchase-overlay` texture, the corner-bracket / grid-frame outlines and the `未购 N C` corner tags (the whole "Unpurchased segment outlines and labels" block). `C_ZONE_LINE` const removed; the SVG asset is untouched on disk (frozen content, now unused).
   - Added: a soft **programmatic fog** (no new asset → nothing to license/register): per fogged cell three nested translucent rects (inner high → outer low alpha, `C_FOG` × `FOG_ALPHA`, layers `[0.34, 0.24, 0.16]`) read as a soft cloud; drawn only over the unpurchased zone cells (`zone_components`), never owned land, the central mask or terrain. Buildability stays `World.land` (fog is presentation only).
   - Hover on a fogged cell: a price chip `E1 · 492 C` (short eid + `cost_C`) above the cell, clamped into the map rect (not while building); the status-bar hover text now also carries `未购 E1 · 492 C（点击购买）`.
   - Click on a fogged cell (idle state only): `expansion_clicked(eid)` → `formal_main._on_fog_click` opens the existing expansion purchase dialog (same path as the 扩建 buttons; guarded by `editable()`; build/move/pan clicks never trigger it).
   - Purchase: the zone's fog fades out over `FOG_FADE_S` (0.6 s; `_fog_ghost` list driven by `_process`, deterministically via `fog_fade_tick(dt)` for tests) and is removed; a zone already bought never re-ghosts on field switches (same-field record comparison; ghosts cleared on `setup`).
   - `fog_model` (`fogged` / `chips` / `ghost_eids`) is published for tests.
3. **顺手 items**:
   - 本场目标 card off the map's first row: already done in A2 (`a2_goal_and_tags`), re-verified green.
   - Far-view label thinning: A2 tag threshold/overlap drop kept and extended (tags now only for hovered/selected; the A2 "no tags below threshold without selection" check still passes at every zoom).
   - Selection re-centre (risk 5): **recorded, not changed** — per the dispatch's "at least record" and because the slice forbids test migration; the A2 judgment (≤ 20·s px, one-time, 定位 available) stands. Details in A2 report.
   - No change to: content / economy / five JSON / schema / save / blueprint / G1 data, A2 selected/build details, D1/D3/D6/D7, 75 %/全场 zoom, existing tests (no migration; the a1 runner only **gains** 41 new checks).

## Tests (new branch)

| Item | Path | Result |
|---|---|---|
| A3 overlay polish checks | `tests/formal/ft10_layout_a1_runner.gd` `a1_overlay_polish` (new) | default: no `nodes_drawn` / no `links_drawn` / no `dots`; hover: `hover_id` = G1, one round node + tag, links still off; click: still selects G1, links on; deselect: links off; far view (fit 30 forced): 5 status dots, no round nodes; build: links on |
| A3 fog checks | `tests/formal/ft10_layout_a1_runner.gd` `a1_fog` (new) | fog cells == exactly the unpurchased mask cells (no owned / central / terrain); both expansions fogged; hover chip `E1 · 492 C` + status line price; click opens the dialog for F01-E1, no device selected; buy through the real dialog → world `expansions_bought` gains E1, fog gone (fading ghost only), E2 still fogged; `fog_fade_tick` removes the ghost; `World.land` buildable + land-cells delta = expansion cells (buildability source untouched) |
| **A2 UI suite** | `docs/verification/evidence/ui-layout/polish/suite-polish1/` `final-integrity.json` | **FINAL True, source_unchanged true**; 15 jobs 0 failures, no script errors: spec 461 · a1 **1056** (A2 1015 + 41 new) · art 341 · matrix 3393 · ft03ui 199 · ft07ui 20315 · help 660 · settings 143 · tutorial 224 · notify 137 · pages 52 · details 56 · sale 319 · matrix-shot 3571 · a1-shot 995 |
| Screenshots | `docs/verification/evidence/ui-layout/polish/suite-polish1/jobs/a1-shot/screens/` | 24 PNGs: `a1-{1280x720,1920x1080}@{100,125,150}-{default,fit,build,selected}.png` (+ matrix-shot 48) |
| **Export (commit `6e3c7074`)** | `docs/verification/evidence/ui-layout/polish-export-r2/export-result.json` | **EXPORT PASS True**: import/export exit 0, no SVG error lines; ZIP 68,026,930 B sha256 `c38a9fc4…9615e`; binary sha256 `c7efe199…a068`, `lipo` **x86_64 arm64**; PCK 9,015,140 B sha256 `ffd436e3…0c22`; smoke exit 0 (generations world-1/2); **`m1_package_probe` 23 checks / 0 failures**; probe screenshots `probe/out/01..05-*.png` |

## Assertion change ledger (this slice, test-only)

| # | File:site | Old | New | Reason / spec | Layer |
|---|---|---|---|---|---|
| 1 | `m1_package_probe.gd` G1 selection click | `cell_rect(2,3)` | `cell_rect(2,2)` | G1 footprint is 1×1 on content 1.0.1 (anchor (2,2)); the G1 slice re-anchored C1 in this probe but left this click on empty land. The probe was never re-run on 1.0.1 content before this export (see the G1 addendum "导出/冒烟未做"); first run here exposed it (23 → 2 failures: selection + cascading pause). Probe now 23/0. | test fixture coordinate |
| 2 | `ft10_layout_a1_runner.gd` | a1 1015 checks | a1 1056 (+41, new A3 checks only) | overlay hidden-by-default / fog behaviour added in this slice; **no existing assertion changed or loosened** | new checks |

Harness note (recorded, not a product defect): synthetic `InputEventMouseMotion` via `SubViewport.push_input` is not routed to `FieldView._gui_input` in this test harness (button presses are; see the existing `A1-overlay` check). The new hover checks therefore drive the hover through `view._set_hover(cell)` → the real `hover_changed` → `_refresh_status` chain, the same way `ft09_b04_runner` sets `v.hover` directly. Real OS mouse delivery is exercised by the export smoke / package probe (which clicks through the real viewport, 23/0).

## Not done / out of slice

- 电网 switch UI: `map_overlay.power_visible` exists but no toggle control was added (dispatch: links on 建造/选中 is enough for this slice).
- Fog click opens the dialog only while `editable()`; no separate price tooltip on the 扩建 buttons (they already show `扩建 E1（492 C）`).
- Selection re-centre (risk 5): recorded, unchanged.
- ft05 Heisenbug / ft08 d3a1 / ft05_v03 M1 archive: explicitly out of this slice (see `research/2026-10-29-G1-validation-addendum.md`), not touched.
- Independent review, Codex PM acceptance, user approval: required, not requested by me.

## Risks

- The far-view dot threshold (`DOT_MIN_CELL` 36·s px) triggers only for the largest fields at narrow fit (e.g. F06 at 1280@150 ≈ 21 %). Visual judgment from screenshots is limited: this executor's model cannot view images (`A-default-1280.png` etc. and the new PNGs were not inspected by eye); the numbers above come from the geometry checks.
- The fog is 3-layer per cell: at extreme zooms it may look slightly banded; it never changes hit-testing or buildability.
- Commit author identity is `郭勇 <guoyong@MacBook-Pro-2.local>` (local git config), as in the G1 slice — reviewers should note it.

## Evidence labels

Suite: **verified** (files above, final-integrity.json). Export/smoke/probe: **verified** (`polish-export-r2/export-result.json`, EXPORT PASS, probe 23/0). Hover-event-routing note: **recorded** (harness limitation; the packaged probe clicks through the real viewport and passed 23/0, though it is a smoke — no manual play-through).
