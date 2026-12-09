# 美术 P2：超温角标加强（派工）

状态：**22px 版统筹限定终验通过（2026-10-22 12:45）；用户 12:43 反馈“不够/放大模糊”→ r2 28px 版实施中（`feature/ft10-art-p2-badge-r2`，起点 `5d611f55`，执行者 `term_4056de5d`）；P2 仍开**。分支 `feature/ft10-art-p2-badge` @ `5d611f55`（62484322 feat / 046d51d0 test / docs）；产品仅 field_view +32、tests +197；run `run-20261022T040246Z-artp2r2` 57 结果/42 job **27,901/0**、art 185/0、artshot 358/0、SHA 2,709/`9acc1df8…`；报告 11,845B/SHA `82006489…dc0e`、交接 4,332B/SHA `e52df252…48a8`；PM `2026-10-22-FT10-art-p2-badge-review.md` 26,755B/SHA `72fd28e9…7211`、统筹 `2026-10-22-FT10-art-p2-badge-coordinator-acceptance.md` 6,272B/SHA `4167ac39…06bc`；P1=0；P2 NIGHT-LIGHT-vs-B04 产品/证据满足用户②，关闭待用户 1x；P3 记录。不关闭 FT-10/M2。执行者：Claude（Claude Code，Opus 5.5）；产品源单写者。
工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`

起点：`feature/ft10-t2-fix` @ `3c67d44a`（T2+T2-fix 限定终验通过）。
新分支：`feature/ft10-art-p2-badge`（从 `3c67d44a` 新建）。
时限：**2h 硬上限；1h 检查点**。核心未绿先保 WIP commit＋交接。

## 必读

1. 用户选择 `R/decisions/2026-10-22-art-p2-badge-enhancement.md`
2. 美术接入终验 `R/research/2026-10-22-FT10-art-integration-coordinator-acceptance.md` §P2
3. 美术接入 PM `R/research/2026-10-22-FT10-art-integration-review.md` §2.6
4. `P/src/formal/ui/field_view.gd`（badge 绘制）、`art_b04.gd`（BADGE_PX/PRIORITY/badge()）、`assets/formal/art-b04/common/`
5. `P/AGENTS.md`

## 目标

- **只加强超温角标**（mode `overheat`）的可见性：在 `field_view.gd` 绘制 `overheat` 角标前加一个深色背板/描边/底环（例如 22px 角标外 2–3px 深色圆/圆角背板 + 1px 亮边，70–85% 不透明度），使暖光建筑旁仍能快速辨认；**不修改** `art_b04.gd`、冻结 `assets/formal/art-b04/` SVG、v004/v005 灯光。
- 夜景优先；昼景可同法或略低强度。其它角标（heat-broken/normal-expired/repairing/paused）保持原样。
- 角标仍为 22px 逻辑尺寸、不随地图缩放；不遮挡图标主体；不改变命中/占格/几何/经济/内容。
- 若发现更好的等价做法（新角标变体、深色底环），在报告说明；不得改冻结 B04 资源/生成表。

## 测试与证据

- 新/扩展 `tests/formal/ft10_art_runner.gd` 或新 runner：
  - 真实 FormalMain/FieldView，v005 G3/G2 与 v004 G1 各一过热；夜/昼、1280×720@100/150、1920×1080@150 离屏截图；断言 overheat 有背板、其它角标无背板；角标图标仍绘制/尺寸不变；命中/占格/世界/seq 不变。
  - 对比截图：旧角标（无背板）vs 新角标；B04 对比度/可读性记录；不改 v004 冷光。
  - 全量回归 0 failures、final PASS；新 run 目录；旧 art2/T2/T2-fix run 0 diff；一引擎串行。
- 至少 3 个变异负控：背板加到所有角标、背板遮住图标、背板改 22px 固定尺寸/缩放；等价说明。
- 1h 检查点：核心未绿则 WIP＋交接，不硬扛。

## 不做

- 不改 v005 暖光/v004 冷光/其它 B04 角标/B04 冻结资源/经济/价格/五 JSON/schema/合同/旧证据；不做其余 5 场/菜单 UI/12 档/首次玩家；不 push/PR/merge；不自我验收。
- 不把加强角标写成 M2/美术整体/性能/物理 1920 通过；完成后 PM→统筹复核，关闭 P2。

## 交付

- 提交：feat / test / docs（不夹带 `.uid` 等未跟踪生成物）。
- 报告：`P/docs/verification/FT10-art-p2-badge.md`（身份、做法、前后截图、测试、负控、未验证、P1/P2/P3）。
- 交接：`P/docs/handoff/handoff-ft10-art-p2-badge-20261022.md`。
- 完成后交 PM→统筹复核；不关闭 FT-10/M2。
