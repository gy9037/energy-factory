# Handoff：G1 风机占格 1×1 内容合同片（2026-10-29）

状态：**已实施、测试基本全绿、已 commit `379a2c51`（未 push）、未验收**。执行者：DeepSeek V4 Pro（备用执行者，
Claude provider 当前全部 unknown/不可用，本会话披露事实，不冒充 Claude）。3h 硬上限到达前交付本交接。

- 分支：**当前实际名为 `feature/ui-layout-a-polish`**（本片开始时为 `feature/g1-footprint-1x1`，运行中被
  统筹侧改名；本片 commit `379a2c51` 父提交仍为基线 `105164c6`，未 push）。工作树另有统筹侧并发
  修改 `src/formal/ui/field_view.gd`/`map_overlay.gd`（A3 迷雾，非本片文件，本片未触碰）。
- 版本方案：**新内容合同 `formal-f1-content-1.0.1`**（补丁版本，非 1.1；八项候选未确认不动）
- 报告：`P/docs/verification/G1-FOOTPRINT-1X1.md`（影响清单、改动、测试结果、风险）
- 任务：`R/tasks/G1-FOOTPRINT-1x1-dispatch.md`

## 已做

1. 新内容目录 `content/formal-f1-content-1.0.1/`（5 JSON）：仅 G1 footprint [[0,0]]/shape "one" +
   reference C1 锚点平移保持正交接触 + contract_version；其余字段与 1.0.0 逐字节一致。
2. `catalog.gd` CONTENT_ID/DEFAULT_DIR/FILE_SHA×5/CATALOG_SHA（7245c410…6580）更新；
   `export_presets.cfg`（2 presets）与 `ft03_gates.py` G4 门禁同步。
3. 测试更新：ft03_model（含 layout-proofs fixture G1 行重算）、ft04_model（M-18 等价坐标）、
   ft07_ui（E01/E02/草稿）、ft10_layout_a1（卡片文案 1x1）、ft08_d3a1、ft05_runner、ft05_v03、
   ft09_b04、m1_* 四个 fixture。
4. 测试跑（Godot 4.7.2 headless，引擎串行，HOME 隔离）：
   - gates 0 失败；ft03_model 400/0；ft04_model 258/0；ft03_ui 199/0；
   - ft07_ui e02 19724/0、legacy 476/0（= all 两半均绿）；
   - ft10_layout_a1 spec 1015/0；ft05 2642/0（第 5 轮 fresh scratch）。
5. 旧档策略：1.0.0 旧档/旧图纸由 codec fail-closed 判 mismatch（“规则或内容版本不符，原文件已保留”），
   不迁移、不静默；schema 不变。

## 未完成 / 下一步（按建议顺序）

1. **commit**：已在 `379a2c51` 提交（见报告 §3；未 push）。git 身份为自动配置的
   `郭勇 <guoyong@MacBook-Pro-2.local>`，与历史提交身份可能不同，统筹验收时留意。
2. **ft08_d3a1_runner --job=id**：本环境多次 10–25 分钟无结果挂起；**旧坐标同样挂起**、`--job=net`
   336/0 正常——与本片 fixture 改动无关（环境/并发问题）。建议下一片用官方 `d3a1_run.py` driver
   （180s watchdog + 沙箱）复跑；其冷却拓扑已由 ft04 M-18 等价坐标覆盖。
3. **ft05 间歇失败根因**（优先）：两轮分别出现 `V06 aid 参考道未落盘`（共享 scratch 时）与
   `IR01 online aid committed`（fresh scratch）失败，其余三轮同代码全绿。疑似既有 Heisenbug
   （救助/在线 tick 路径），与本片占格无关（纯金币算术；fixture 数值与 C1 邻接未变）。建议独立诊断片，
   先复现（多轮 fresh scratch 跑 ft05_runner），再定位 `session.gd` 救援 dry-run/落盘路径的时序。
4. **ft05_v03 load/reopen**：M1 归档世界是 1.0.0 时代字节，需按 1.0.1 重生成（M1 通道再生，外部输入）
   并更新 `M1_SHA`；reject 语义已被 ft03 单元覆盖（content 9.9.9 → mismatch）。
5. **导出/冒烟**：未做；A2 有 macOS universal 导出先例（`docs/verification/evidence/ui-layout/a2-export-755e9bdf`），
   建议下一片按同法导出 G1 候选包并跑 m1_package_probe（其 fixture 链已更新为 C1 (3,2)）。
6. 可选收尾：`docs/verification/G1-FOOTPRINT-1X1.md` 中“ft08_d3a1 运行中”一行按实际结果更新；
   删除本片临时目录 `/private/var/folders/…/T/opencode/g1-run/`。

## 风险提示（验收者关注）

- 旧档全部不兼容（明确设计，见报告 §2/§7）；无静默迁移。
- G1 地图精灵/选中 overlay 仍为 3 格高视觉（逻辑 1 格），符合用户 D-04“视觉可外溢”政策；未动美术。
- 开局占地 19→17 格；1020C 预算、EV01–08、bootstrap_expected 数值均未变；无玩家级平衡验证（本片不含）。
- 八项候选（C3/S3/U2/U3/N1/N2/N3/N4）未改，仍为 1.0.0 占格；后续若走 v1.1 全套另立内容版本片。

执行模型：DeepSeek V4 Pro。耗时约 3h（影响分析 ~1h + 实施 ~1h + 多轮测试/诊断 ~1h）。
