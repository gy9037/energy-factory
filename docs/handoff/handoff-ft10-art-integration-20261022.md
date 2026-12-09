# 交接：美术接入切片（A1 v005 35 组合＋A2 F01 夜地貌＋10 菜单登记，review）

- **状态**：review。执行者不自我验收；未关闭 FT-10/M2；不写 M2／美术整体／物理 1920／Windows／性能通过。
- **执行者**：Claude Opus 5.5（`claude-opus-5-5`），Claude Code CLI；session ID 执行者侧不可见，记为未知；唯一主要执行者。
- **派工**：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/tasks/ART-INTEGRATION-dispatch.md`；用户选择：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/decisions/2026-10-22-art-a1-a2-user-choice.md`。
- **时间**：UTC 2026-10-22 00:57:47 开工；约 01:16 核心通过并提交 feat/test；01:17–01:28 run 1 PASS；01:30–01:38 run 2 PASS（判据）；01:41 负控 r2 7/7；随后写文档，约 1 小时。未触 2.5h 检查点和 5h 上限；无中断、无 WIP 提交。
- **分支／SHA**：`feature/ft10-art-integration`，自 `7f389e4e`。提交依次为 `9511cbff` feat → `af4f36a5` test → `ede1bdb1` test（视图用例健壮性）→ docs 提交（本交接、报告、README、run 与负控证据）。无 push／PR／merge。

## 产物（绝对路径，P＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`）

- 报告：`P/docs/verification/FT10-art-integration.md`
- 导入器与记录：
  - `P/docs/formal-art/a1_import.py`（新）、`P/docs/formal-art/a1-import-record.json`（新）
  - `P/docs/formal-art/field_import.py`、`fields-import-record.json`（NIGHT）
  - `P/docs/formal-art/v005_import.py`（表归 A1）
  - `P/docs/formal-art/b04_import.py`、`b04-import-record.json`（轮廓族判定；`art_b04.gd` 未变）
  - `P/docs/formal-art/README.md`（新增“A1 接入”“A2 F01 夜地貌”两节）
- 产品：
  - `P/src/formal/ui/art_v005.gd`（生成，MAP 40）
  - `P/src/formal/ui/field_art.gd`（生成，`WHOLE_NIGHT`）
  - `P/src/formal/ui/field_view.gd`（`_whole_for`、`set_art_theme` 重新取整图、`_outline_rect`）
  - `P/assets/formal/art-v005/buildings/*-v005-a1.svg`（35）、`P/assets/formal/art-v005/menu/*.svg`（10）、`P/assets/formal/fields/F01-v006/F01-whole-night.png`，均含 `.import`
- 测试：`P/tests/formal/ft10_art_runner.gd`
- 受保护 run 2（判据，快照 `ede1bdb1`）：`P/docs/verification/evidence/ft10/run-20261022T013048Z-art2`
  - final PASS；54 结果精确集合；40 job 27,457/0
  - art 129/0；artshot 238/0，含 12 PNG＋`shots.json`（对比度/地表记录）
  - h 650/0、t1b 224/0、ft07ui 19,539/0、m1 766/0
  - 110 process gate 全 `games:[]`；SHA256SUMS 2,578 文件／`eddf4a7e…455b6`
- 受保护 run 1（被取代，保留）：`P/docs/verification/evidence/ft10/run-20261022T011721Z-art`（快照 `af4f36a5`，final PASS 27,463/0）
- 负控（就地变异，非受保护）：
  - `P/docs/verification/evidence/ft10/art-mutations-20261022T0141Z-r2`（判据，7/7 被杀，0 脚本错误）
  - `P/docs/verification/evidence/ft10/art-mutations-20261022T0129Z`（r1，MA 靠脚本错误被杀，已由 r2 取代）

## 已做

1. **A1**：35 张 SVG 逐字节导入；`art_v005.gd` MAP 由 5 项扩到 40 项，几何来自 manifest，并按 v004 同向 GEOM 核对（宽相同、高 +18、锚点相同）；`a1-import-record.json` 逐项登记来源/目标 SHA、manifest SHA、几何、权利/限制/替换计划。C1/S1/C3/G2/G3 的 40 个组合不再回退 v004。
2. **A2**：F01 方法 A 夜图逐字节导入；`WHOLE_NIGHT` 只有 F01；夜主题选夜图，切换主题时重新取纹理并重绘；其余 5 场夜主题仍用昼图/逐格，不伪造、不加滤镜。
3. **菜单**：10 张 100×100 昼/夜 SVG 登记（记录＋README），**未接 UI**（`build_menu.gd` 0 diff，`src/` 无引用）。
4. **连带修正**（必要偏差，请复核）：35 个 A1 组合在 B04 包中只有 v004 轮廓，`field_view._outline_rect` 按 v004 画布从同一左上角绘制，避免轮廓被拉伸错位；`b04_import.py` 门禁随之调整，`art_b04.gd` 逐字节未变。`v005_import.py` 的 `--check` 适配 A1 生成表，`v005-import-record.json` 保留为批C 历史。
5. 测试：MAP/几何/无回退/轮廓/命中/夜图切换/其他场/B04 角标/截图/对比度；全量回归 0 failures；变异负控 7 个（MAP 少项、夜图未切换、夜图从不选、geometry 错、轮廓拉伸、菜单误接、伪造他场夜图）。
6. B04 超温角标对比度已记录：与 v005 暖光 ΔE76 约 11–14，几乎同色相，靠形状/尺寸区分。**记 P2，交后续决定**；未改 v004 冷光，未统一暖光。

## 未做

- 按派工不做：其余 5 场夜地貌、C3/G3 独立菜单构图、`build_menu.gd` 图标、v004 冷光统一、经济/价格/五 JSON/schema/经营规则/合同/旧证据。
- 未做：35 组合的 v005 轮廓（新美术）；像素级轮廓比对；性能（帧时/纹理内存）；物理 1920/Windows；`field_thumbnail.gd` 夜图；作者归属与许可。

## 下一步

1. PM（Codex）首验 `9511cbff`／`af4f36a5`／`ede1bdb1` 与 run 2 证据，重点看 §3.2 连带修正与 P2 → 统筹终验。
2. 后续另立：NIGHT-LIGHT-vs-B04 方案、v004 灯光统一（须批准）、其余 5 场夜地貌、菜单图标 UI（32px 复核）、权利审查。
3. 本分支不合并、不 push；用户对当前 SHA 的批准与协调者合并仍为必需。
