# G1-FOOTPRINT-1X1：风力发电机占格 1×1 内容合同片 — 验证报告

日期：2026-10-29（Asia/Shanghai）。分支 `feature/g1-footprint-1x1`（基线 `feature/ui-layout-a` @ `105164c6`）。
执行者：DeepSeek V4 Pro（OpenCode 会话，**非 Claude**；本片原定执行者 Claude provider 当前不可用，
本会话为披露的备用执行者，不冒充 Claude）。本报告为执行者交付记录，**不是验收结论**。

## 1. 目标与范围

只把 **G1 风力发电机** r0 占格从 1×3/3 格改为 **1×1/1 格**，做成可追溯的内容合同版本
`formal-f1-content-1.0.1`。其他 21 个建筑（含 C3/S3/U2/U3/N1/N2/N3/N4 八项未确认候选）不改；
价格/产能/热/寿命/维护/科技、UI 布局、地图美术（v004/v005 资产）、圆点、迷雾均不改。
未做任何 push/PR/merge；未自我验收。

## 2. 版本方案（影响分析结论）

**决定：新内容合同目录 `content/formal-f1-content-1.0.1`，不动冻结的 1.0.0。**

- 五 JSON 全部 `contract_version` → `formal-f1-content-1.0.1`；内容差异仅：
  - `buildings.json`：G1 `footprint_r0` `[[0,0],[0,1],[0,2]]` → `[[0,0]]`，`shape_name` `v3` → `one`（其余字段逐字节一致）。
  - `reference-cases.json`：`bootstrap_F01` 与 `bootstrap_other_fields` 各场的 C1 锚点平移为与 1×1 G1
    **正交相邻**（F01 C1 (3,3)→(3,2)；F02 (2,5)→(2,4)；F03 (3,3)→(3,2)；F04 (3,6)→(3,5)；
    F05 (3,5)→(3,4)；F06 (4,9)→(4,8)），保持“教程引导 C1 与 G1 正交接触、风+C 正常热 0”的合同语义。
  - `economy-time.json` / `fields.json` / `technology.json`：仅 `contract_version`。
- `catalog.gd`：`CONTENT_ID`/`DEFAULT_DIR`/`FILE_SHA`×5/`CATALOG_SHA` 全部更新为 1.0.1 值
  （CATALOG_SHA `7245c410…6580`）。
- `export_presets.cfg` 两个 preset 的 include_filter 与 `tests/formal/ft03_gates.py` G4 门禁同步改指向 1.0.1。

### 影响清单（逐项结论）

| 影响面 | 结论 |
|---|---|
| 四向/mask/占格 | 全部由 `buildings.json` 派生（`Shapes.four`/`World.placed_cells`），自动变为 4×单格；mask/地形不涉及 |
| 初始 reference 布局 | 见上；开局总占格 19→17，总价 1020C、余额 980C、EV01–08 向量、bootstrap_expected 数值不变 |
| C1 邻接/散热 | C1 锚点平移后仍正交接触；ft04 M-18 冷却共享各拓扑在 1×1 下用等价坐标复现（见 §4） |
| 教程/早期平衡 | 教程面板文案泛化（无“3格风机”硬编码）；H02 帮助文案为泛化形状说明，不改 |
| 内容 hash | catalog fail-closed 校验随常量更新；`session.catalog_identity` 自动携带新 sha |
| UI 卡片/选中/overlay | 建造卡两行卡（`card_text`）、选中详情 2×2（`_footprint`）、信息文本、catalog 详情、tooltip 全部从内容派生，自动显示“1x1/1 格/one”；无写死文案需要改（`build_menu.gd:172` 的 “1x3” 只是注释，已同步） |
| 地图美术 | 不改。G1 精灵/转子/徽标仍用 v004 几何（3 格高视觉），符合用户 D-04 政策“视觉可外溢、逻辑=1格”；选中/悬停 overlay 静态 SVG 仍是 3 格视觉，为已知视觉遗留，未在本片动美术 |
| 旧档兼容 | **明确不兼容、不迁移**：旧世界档/图纸（content=1.0.0 + 旧 catalog sha）由 codec fail-closed 判 `mismatch`（“规则或内容版本不符，原文件已保留”），新档从 1.0.1 新建。schema 不变（1）。此行为即 ft05_v03 既有测试语义 |

### 为什么不是 1.1

八项候选（C3/S3/U2/U3/N1/N2/N3/N4）未确认，v1.1 完整占格合同未获批；本片只落 G1 一个已确认项，
因此用补丁版本号 1.0.1（内容 ID 含版本），语义上仍是 FT-01 v1.0 合同的定点修订。

## 3. 改动文件

**内容**（新目录，5 文件）：`content/formal-f1-content-1.0.1/{buildings,economy-time,fields,reference-cases,technology}.json`
**产品源码**：`src/formal/content/catalog.gd`（版本常量+哈希）、`export_presets.cfg`（include_filter）
**测试**：
- `tests/formal/ft03_gates.py`（G4 内容 glob）
- `tests/formal/fixtures/ft01_layout_proofs.json`（G1 合法锚计数按 1×1 重算=各阶段可建格数×4；`bootstrap_occupied_cells` 19→17；note 注明来源为 1.0.1 重生成）
- `tests/formal/ft03_model_runner.gd`（G1 四向/尺寸/形状断言；bootstrap 19→17 格；alt 布局 19→17；
  “out of field + rock”改用 N4 v3；“move onto rock + unpurchased”改用 N4 v3；“move rotate into device”改用 N2→N3；“move onto other device”目标 (3,2)）
- `tests/formal/ft04_model_runner.gd`（`bootstrap_c1_at`/`heat_world` 默认 (3,3)→(3,2)；M-18 冷却共享坐标等价重排；M-19 注释）
- `tests/formal/ft07_ui_runner.gd`（E01 拖拽主体 G1 v3 中格 → N1 方四左下格，保留“按下格偏移”功能覆盖；
  E02 键盘移动光标骑乘期望、Enter 选格、草稿 Enter/拖拽格；BOOT_ROWS C1@3,2；草稿 C1 旋转/非法落点；C1 移回 D3）
- `tests/formal/ft10_layout_a1_runner.gd`（两行卡文案 1x3→1x1；2×2 占地值 “1x1 · 1 格”；body “占格 1 格”；fixture C1 (3,2)）
- `tests/formal/ft08_d3a1_runner.gd`（混合实际流 fixture：G1#2 (4,2)→(3,3)，C1#4 (3,3)→(3,2)，保持两个 C1 各邻接两台 G1 的拓扑）
- `tests/formal/ft05_runner.gd`（`base()` C1 (3,2)；V04 移动目标 (3,4)→(3,3)，保持维修期间冷却可比）
- `tests/formal/ft05_v03_runner.gd`（content 变体字符串 1.0.0↔1.0.1 → 1.0.0↔9.9.9，保持“外来内容判 mismatch”语义）
- `tests/formal/ft09_b04_runner.gd`、`tests/formal/m1_runner.gd`、`m1_feedback_runner.gd`、`m1_package_probe.gd`、
  `m1_recovery_realtime.gd`（各 fixture 链 C1 (3,3)→(3,2)）

## 4. 测试结果（Godot 4.7.2 headless，引擎串行）

| 套件 | 结果 | 备注 |
|---|---|---|
| ft03_gates.py | files=51 presets=2 failures=0 | G1–G4 全过 |
| ft03_model_runner | 400 checks / 0 fail | 含内容 hash、四向、占格、mask、reference、存档 |
| ft04_model_runner | 258 checks / 0 fail | 含 M-18 冷却共享等价坐标、EV、bootstrap |
| ft03_ui_runner | 199 checks / 0 fail | |
| ft07_ui_runner --job=e02 | 19724 checks / 0 fail | |
| ft07_ui_runner --job=legacy | 476 checks / 0 fail | E01/D01/草稿 |
| ft10_layout_a1_runner --job=spec | 1015 checks / 0 fail | A1/A2 卡片/选中/布局 |
| ft05_runner | 2642 checks / 0 fail（第 5 轮，fresh scratch） | 见 §5 间歇失败 |
| ft08_d3a1_runner --job=net | 336 checks / 0 fail | 该套件 harness 在本环境正常 |
| ft08_d3a1_runner --job=id | **未能完成**（多次 10–25 分钟无结果，见 §6.1） | 与本次 fixture 改动无关，见 §6.1 |

**旧档兼容**：codec `mismatch` 路径（内容版本不符、原文件保留）由 ft03 单元断言（content 9.9.9 → mismatch）
与 ft05_v03 的 reject 用例覆盖；因 M1 归档世界（v1.0.0 时代字节）不再能 decode 为 valid，ft05_v03 的
load/reopen 模式需按 1.0.1 重生成 M1 输入（外部输入，不在仓库内），本片未做，见 §6。

## 5. 观察到的间歇失败（不归因于本片改动）

- 第 1 轮 ft05（与 ft03/04/ui 共享 scratch）`V06 aid` 参考道未落盘（19 条级联失败）。
- 第 4 轮 ft05（fresh scratch）`IR01 online aid committed` 金币边界用例失败（2 条）。
- 相同代码在第 2/3/5 轮（fresh scratch）全部 2642/0 通过；失败点在救助（first-aid）在线 tick 路径，
  与 G1 占格无关（纯金币算术；fixture 数值与 C1 邻接均保持不变）。**疑似既有 Heisenbug（救援/在线 tick
  路径的时序/预算相关不确定行为），未在本片根因定位**，已列入交接风险，需独立诊断片。

## 6. 未完成与 blocker

1. **ft08_d3a1_runner --job=id 未能完成**：本环境多次运行（10/25 分钟）均无结果文件即被终止；
   **用旧坐标（本片改前）运行同样挂起**，且同套件 `--job=net` 336/0 正常通过——故该 hang 与本片的
   fixture 坐标改动**无关**（环境或并发状态问题，见 §8），需下一片用官方 `d3a1_run.py` driver
   （每 job 180s watchdog + 沙箱）复跑并定位。id job 涉及的冷却拓扑（两 C1 各邻接两 G1）已在
   ft04 M-18 以等价坐标通过。
2. **ft05_v03 load/reopen 模式**：需要按 1.0.1 重生成 M1 归档世界（外部输入）与更新 M1_SHA 常量，
   属 M1 通道再生，本片未做（reject 语义已由 ft03 单元覆盖）。
3. **导出/冒烟包**：未做。A2 曾导出 macOS universal；本片时间到上限，导出交下一片（或统一导出）。
4. **ft07_ui 全量（--job=all）**：分 job 已全绿（e02 + legacy 合计覆盖 all 的两半），未再跑合成 all。
5. **间歇失败根因**：见 §5，需独立诊断（建议下一片先做）。
6. 美术视觉遗留：G1 精灵/overlay 静态图仍为 3 格高视觉（逻辑 1 格），符合用户 D-04 政策，未动美术。

## 7. 风险

- 旧档（1.0.0 内容）全部不兼容：玩家已有进度需重开新档；升级到本内容版本时 codec 会明确报
  “规则或内容版本不符”，原文件保留，无静默迁移。
- 八项候选建筑仍按 1.0.0 占格；若后续用户确认 v1.1 全套，另立内容版本片。
- 早期平衡：开局占地 19→17 格、起步预算 1020C 不变；EV 向量不变；未做玩家级平衡验证（本片不含）。

## 8. 协作环境观察（非本片改动）

- 交付过程中分支被改名为 `feature/ui-layout-a-polish`（原 `feature/g1-footprint-1x1`），本片 commit
  `379a2c51` 仍以其原基线 `105164c6` 为父、内容不变；交接引用分支名以当前实际为准。
- 工作树中出现并发修改 `src/formal/ui/field_view.gd`、`src/formal/ui/map_overlay.gd`（A3 迷雾相关，
  非本片文件）；本片未包含也未触碰这两个文件，测试运行时间线早于其 mtime（21:13），本片测试结果
  不受其影响。ft08_d3a1 --job=id 的挂起在并发修改前已可复现（旧坐标同样挂起），归因与上述并发改动无关。

执行模型：DeepSeek V4 Pro（备用执行者，披露事实）。耗时约 3h（含 1h 影响分析 + 实现 + 多轮测试）。
commit：`379a2c51`（分支现名 `feature/ui-layout-a-polish`，未 push）。
