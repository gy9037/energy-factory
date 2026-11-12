# Handoff · UI-LAYOUT-A-POLISH · 2026-10-29

- Executor: **DeepSeek V4 Pro (OpenCode, provider ollama-cloud / deepseek-v4-pro:0813), disclosed backup executor** (Claude providers were all `unknown provider` at dispatch). Single main executor; not self-accepted.
- Branch: `feature/ui-layout-a-polish`, local only. No push / PR / merge.
- Base: G1 baseline commit `379a2c51`; the coordinator amended it to `a63bdbb4` during this session (docs-only: `G1-FOOTPRINT-1X1.md`, `handoff-g1-footprint-1x1-20261029.md`; product/content trees identical). This slice's commit sits on `a63bdbb4`.
- Status: A3 visual convergence implemented; full A2 UI suite green on the committed source (`suite-polish1` FINAL True); export below. **Not accepted**; PM/统筹 acceptance + independent review still required.
- Report: `docs/verification/UI-LAYOUT-A-POLISH.md`.

## Done (verified unless marked)

| Item | Path | Verification |
|---|---|---|
| Round overlay nodes hidden by default; hover/selected show node + tag + ring; far view (cell < 36·s px) small status dots | `src/formal/ui/map_overlay.gd` (`hover_id`, `build`, `power_visible`, `DOT_MIN_CELL`, `model.nodes_drawn/dots/links_drawn`) | new `A1-overlay-polish` checks; existing `A1-overlay` hit-through / click-select / wheel unchanged |
| Power links only while 建造 / selected / a future 电网 switch (`power_visible` var; no switch UI this slice) | `map_overlay.gd` | `A1-overlay-polish` (links off by default, on when selected / building) |
| Unpurchased expansions: corner brackets / grid frames / 未购 tags removed; soft programmatic fog (no asset) over exactly the unpurchased zone cells | `src/formal/ui/field_view.gd` (`C_FOG`/`FOG_ALPHA`/`FOG_LAYERS`, `_fog_draw`, `fog_model`) | new `A1-fog` checks (fog cells == unpurchased mask, owned/central untouched) |
| Hover price chip `E1 · 492 C` on fogged cells + status-bar price | `field_view.gd`, `formal_main._hover_text` | `A1-fog` |
| Click a fogged cell opens the expansion dialog (same 扩建 path; `editable()` guarded; idle state only) | `field_view.expansion_clicked` → `formal_main._on_fog_click` | `A1-fog` (dialog opens for F01-E1, no device selected) |
| Purchase fades the fog (`FOG_FADE_S` 0.6 s, `_fog_ghost`, `fog_fade_tick` test hook); no re-ghost on field switch | `field_view.gd` | `A1-fog` (buy via dialog → fog gone / ghost fades → removed; `World.land` + land-cells delta prove buildability unchanged) |
| 顺手: goal card off row 1 / tag thinning (A2, kept), selection re-centre recorded not changed | — | suite green; report notes |
| A2 suite on the new branch | `docs/verification/evidence/ui-layout/polish/suite-polish1/` | FINAL True, source_unchanged; 15 jobs / 0 failures: spec 461 · a1 **1056** (+41 new) · art 341 · matrix 3393 · ft03ui 199 · ft07ui 20315 · help 660 · settings 143 · tutorial 224 · notify 137 · pages 52 · details 56 · sale 319 · matrix-shot 3571 · a1-shot 995 |
| Screenshots | `…/suite-polish1/jobs/a1-shot/screens/` | 24 PNGs `a1-{1280x720,1920x1080}@{100,125,150}-{default,fit,build,selected}.png` (+ matrix-shot 48) |

## Harness note (recorded, not a product defect)

Synthetic `InputEventMouseMotion` via `SubViewport.push_input` is not routed to `FieldView._gui_input` in this harness (presses are). Hover checks drive `view._set_hover(cell)` → the real `hover_changed` → `_refresh_status` chain, like `ft09_b04_runner` sets `v.hover`. Real mouse delivery is exercised only by the packaged smoke (240 frames; no manual play-through).

## Not done / out of slice

- 电网 switch UI (only `power_visible` plumbed).
- Selection re-centre (risk 5): recorded, unchanged (test migration forbidden this slice).
- ft05 Heisenbug / ft08 d3a1 / ft05_v03 M1 archive: out of slice, see `research/2026-10-29-G1-validation-addendum.md`.
- Independent review, Codex PM acceptance, user approval — required, not requested by me.

## Export (macOS universal, from commit `6e3c7074`)

`python3 docs/formal-art/ui_layout_export.py 6e3c7074 docs/verification/evidence/ui-layout/polish-export-r2` → **EXPORT PASS True** (`export-result.json`). A first attempt at `a9639d8e` exposed a pre-existing stale coordinate in `m1_package_probe.gd` (see ledger): probe 2 failures (G1 selection + cascading pause). Fixed test-only in `6e3c7074`, then re-exported green.

| Item | Value |
|---|---|
| ZIP | `builds/formal-f1/6e3c7074/macos/EnergyFactoryFormalF1.zip` — 68,026,930 B, sha256 `c38a9fc41c943e58b2bac9eeb11f27c2550e7fed75c440602b070df131f9615e` |
| App | `builds/formal-f1/6e3c7074/macos/unzipped/Energy Factory Formal Test.app` |
| Binary | `Contents/MacOS/Energy Factory Formal Test`, sha256 `c7efe1995598de3147910c84f52929d263d74f6b6c81e60f98c333b440f1a068`; `lipo`: **x86_64 arm64** (universal) |
| PCK | `Contents/Resources/Energy Factory Formal Test.pck` — 9,015,140 B, sha256 `ffd436e307757e340c5e2d2c30bdbb76708c80e3098fea57318487840e810c22` |
| Import / export | exit 0 / exit 0; no SVG error lines |
| Smoke (release binary, isolated HOME) | exit 0; no script error; no `UI art SVG failed` / `missing`; save generations world-1/2 |
| `m1_package_probe` (pinned engine `--main-pack <pck>`, driver sha256 `5c5efe76…4e3146`) | exit 0, **23 checks / 0 failures**; real window renderer; screenshots `probe/out/01..05-*.png` |
| Log grep | `ERROR` / `SCRIPT` / `missing` / `failed`: 0 matches (smoke + probe) |

The smoke runs headful for 240 frames only; no manual play-through.

## Commits

- `a9639d8e` — A3 source (overlay hidden-by-default + fog), new A3 checks (+41), report, this handoff.
- `6e3c7074` — `m1_package_probe.gd` selection click cell 2,3 → 2,2 (test-only; G1 1×1 anchor on content 1.0.1). This is the exported/tested commit.
- Local only on `feature/ui-layout-a-polish`: no push / PR / merge. Evidence run dirs stay on disk (not committed), as in the A2 slice; commit author identity `郭勇 <guoyong@MacBook-Pro-2.local>` (local git config, reviewers note).

## Export record

Done, see the export table above (`polish-export-r2`, EXPORT PASS, from `6e3c7074`).
