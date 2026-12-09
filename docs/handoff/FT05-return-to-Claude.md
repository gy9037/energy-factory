# FT-05 周期结束后交回 Claude：预备交接备忘

> **状态说明（2026-10-17，Claude 补记）**
>
> - 本说明以下的正文是 2026-10-16 开发-Codex（临时）的原文，未改动。正文中的“预备交接、尚未移交”“本轮无 commit”“当前 HEAD 13ae7e2”等，都是当时的状态。
> - 此后 Claude 按统筹派工接回 FT-05，自 fe43076 起提交，完成 V01–V09 和独立复核四项的处置。提交链与现状见 [FT-05 收尾报告](../verification/FT-05.md)。
> - 正文引用的“热查 91.3 ms”出自旧 WIP 运行（q=1），只是一个探测的成本，不是热查上界，见 [IR-02 方案](../FT05-IR-02-disposition.md) §3.1。
> - 本备忘和 WIP 证据 `run-20261016T023139Z` 随 FT-05 收尾报告一并入库。

2026-10-16；**预备交接，尚未完成角色移交，FT-05 尚未交实现 review/验收**。统筹通知 Claude 额度恢复，安排开发-Codex（临时）完成本 FT-05 周期（WIP 验证 → 设计 v2 复核通过后落实并合入）再交回；Claude 再次限额时交回 Codex。此备忘供统筹与任务表逐项核对，不能视为 Claude 已接受任务。新执行者须先回报理解和计划；实际分派、接收和执行状态由统筹登记。

交出：开发-Codex（临时），登记模型 `GPT-6.1-Sol xhigh`，session `term_0facade5-de10-4e10-928c-00c1d2e35a05`。运行时未暴露可独立核实的模型/档位字段。拟接收：Claude，session `term_69db86ce-5450-4175-9ae7-400dc9a33cdb`。临时执行者参与实现，不能充当这部分 PM 验收者或独立审查者。

## 当前事实源与范围

- 研究根 `tasks/F1-formal-playable.md`、`tasks/coordinator-session-handoff.md` 是分派/进度事实源。本会话只改 F1 工作树，任务表由统筹更新。
- 合同：`research/2026-10-14-formal-first-playable-plan.md` §8 FT-05；FT01 v1.0.0 内容合同及五 JSON；F1 `docs/FT-02-technical-proposal.md` v1.0.2。JSON 定数值/名单/mask，正文定行为。设计以 [FT05-recovery-design.md](../FT05-recovery-design.md) v2 为当前待审提案。
- 逐座 L0→L1→L2（U-10），占地不变，按锁定表付费/科技；同类、跨场、新建不联动。热/寿命/G6余数/库存/实际购价不刷新。正常自动维修、差额救助一次、再次破产/新轮按合同接入。
- 小项：可建/禁建符号仅 BUILD 显示；普通状态隐藏，MOVE 保留中性轮廓、坐标/土地/拒绝原因。
- 不动 demo、B03/B04、五 JSON、schema/rules/content、原版资源；FT-05 不等于 M2 或 FT-06/07/08 完成。未来美术修订须统筹另派。

## Git：已提交与未提交

工作树绝对路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`；分支 `feature/formal-f1-foundation`。

| 提交 | 内容与边界 |
| --- | --- |
| `c29ac5de02c8f340b60e65f8be584680a71d1f71` | 接棒自 Claude 未提交 M1 工作，A+＋B01/B02 v004；已固定旧包，不重写 |
| `bb10fcd3294f9b5547b77855d8e79ebbe8afb20e` | M1 证据/交接 |
| `6a6f80cae25718f98b62129d63d291f6197421d8` | M1 两项 P2：经营实绩、长离线结果/事件；默认写保护入口 |
| `4ea6900c881f03eb351b83d21cd444d1d7ff7318` | P2 修补证据与报告；统筹已通知 M1 agent 试玩链走通 |
| `3dc798364fef9456c7c55b8fafbb5ecc19fed844` | **FT-05 实现 WIP**，本次运行固定对象；不是最终合入/验收版本 |
| `13ae7e2811860a0b717da2defdadd8f9aa583703` | **当前 HEAD**，仅设计 v2/检查点/静态审计文档；产品和测试与 3dc7983 一致 |

3dc7983 的实现文件：`catalog.gd`、`formal_main.gd`、`commands.gd`、新增 `operating_step.gd`、`session.gd`、`field_view.gd`、`reasons.gd`、`selection_panel.gd`；测试 `tests/formal/ft05_runner.gd`；另含 `docs/verification/m1_package.py` 的互斥预检强化及当时设计/证据。

本轮**无 commit、无 push、无 PR、无合并、无最终包导出**。运行阶段开始时已跟踪文件/暂存区无差异；收尾新增对已跟踪 `docs/verification/FT-05.md` 的运行报告更新，未暂存。产品/测试/内容/资产/导出配置相对 3dc7983 无差异。未跟踪明细逐项见本轮 `git-state-before-handoff.json`（104 个 status 条目，含目录聚合；生成于本备忘之前）和最终 `git-state-final.json`；数量变化以最终快照为准。

本轮新增未提交项主要为 `docs/verification/evidence/ft05/run-20261016T023139Z/`、相邻本轮自建 `-home-canary/`，以及本备忘。已有大量历史 `.gd.uid` 和旧 M1/e1/r2/ft03/ft04 运行残留仍未跟踪，未清理、未批量暂存；不要 `git add .` 或把这些误判为本轮产品改动。最终提交必须待设计 v2 复核通过后，按实际改动与证据精确选文件。

## 本轮 WIP 验证

证据绝对根 **E**：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/evidence/ft05/run-20261016T023139Z/`。摘要入口 [E/README.md](../verification/evidence/ft05/run-20261016T023139Z/README.md)，机器结果 [execution-summary.json](../verification/evidence/ft05/run-20261016T023139Z/execution-summary.json)。以下只支持固定 WIP 的已执行子集，不声称设计 v2 的 V01–V09 已全部通过。

| 项目 | 已执行结论与边界 |
| --- | --- |
| 固定输入/解析 | 选取 `git archive 3dc7983` 的 454 个输入；真实 App 路径解析通过；逐次输入完整性/默认目录元数据/结束互斥留证 |
| 功能 | `realpath-run` headless：490/0；`realpath-window` 实窗：490/0。显式合法夹具、受控时钟，非自然解锁/真实 M1 用户档兼容证明 |
| 截图 | `realpath-window/screens/` 9 张；普通/BUILD/MOVE 标志、升级/150%界面、救助/破产/新轮。SubViewport 渲染及脚本信号，不冒称原生鼠标/键盘 |
| 小负载冷热 | N=7、F=1、q=1；冷 105836/104732µs，forecast=361；热 1427µs、forecast=0、hit=1；**冷热均有 candidate_ticks=6** |
| 六场密集冷热 | N=1801、F=6、候选总数6、实际 q=1；冷 7949367/8251324µs、forecast=361；热 91329µs、forecast=0、hit=1；各次候选 tick=6。填满全部1885个已购可建格，合法性校验通过；单格 U1 填充策略，不是22类混合绝对最坏证明 |
| 六场多候选/满窗 | `realpath-costdensefull`：N=783、F=6、522个正常耗尽候选，validate通过；冷assess在40秒进程限时内未返回，watchdog停止本轮PID后未再启动引擎。样本0，实际q/forecast未知，**未全测**；默认元数据/固定输入不变，结束互斥为空 |
| 完整计划 | 未做20冷/100热/3新进程、逐因果失效矩阵、无缓存无剪枝参考等价、Session.frame/main._process 最长阻塞、最终包/原生输入；不宣称 V09 完成 |

性能数据仅为原 `assess` 调用，总耗时不含外层真实 tick、Session 校验/保存/UI。六场冷查数秒、热查91.3ms已经说明同步调用阻塞风险；4ms/33ms 是候选而非锁定硬门槛，不能用小例/平均/热态宣称预算达标。先交统筹/PM处理结构选择，禁止缩窗口/少跑候选/减设备来消红。

## 设计 v2 与在途未决项

1. **PM v2 复核结论尚未收到**；本轮只能按授权验证 WIP。当前实现仍会在未来循环中途命中布尔缓存；v2要求只允许入口复用，防止延长当前剩余1440窗口，尚未改代码。新轮/重载/内容或Econ替换等缓存生命周期须按 v2 定点落实和验证。
2. R1已撤回“热查只需一次hash”：实际仍先探测≤6q，再序列化/筛选；q包含不合格候选。冷≤6q+1440仅是核心tick上界，非耗时承诺。性能测量不能当作等价优化许可。
3. V02 要补 G/C/S/U/R/N 实际结算效果，不只是22类level/费用/状态；V03 要从**归档 M1 验证代只读复制**，不能拿 rich 新档冒充兼容。
4. V04 维护/暂停组合；V05 无缓存/无剪枝参考、逐因果变更及6/1440边界；V06 升级/自动维护/救助/破产各事务故障，新轮从 ONLINE/BANKRUPT 两入口；V07 多场/跨时段/储能的在线离线对账；V08 最终包/原生输入；V09 全成本计划仍按设计逐项补齐或说明影响。
5. 现 CountedStore 没传给纯模型，只能证明那一个 Store 实例未写；全局无IO/事件副作用须结合实际依赖/守护证据，不得单凭其计数关闭K-10/11。
6. F05-O01：统筹已隔离旧异常实例目录，约17秒墙钟一次world不直接证明超频。尚未读取隔离代的相邻 t/seq/reason 对照15个已提交tick合同；不顺手改保存节奏。
7. M1遗留4ms候选、U17原始保护反例与补证仍依原审查记录定级。本次固定 WIP 运行不替代独立复验。K-10/11/15–17由统筹另派未参与实现者审查，临时执行者不关闭。

## 启动与重现陷阱

- 每次跑游戏/runner/editor之前查无所有游戏/EF-P5-TEST；结束查清零，只终止本轮自建PID，不碰其它人的实例。旧PID10719是归属误判，用户确认非本人；统筹已关闭、隔离默认写入物、清陈旧锁。不能继续称用户正在玩或要求用户处理旧PID。
- 首次启动在 `sandbox-exec execvp` 被拒：argv用 `.tools` **别名路径**，HOME读例外用真实App路径。引擎尚未执行，属于验证基建问题。真实路径与别名二进制hash相同；用户两次明确批准仅改真实路径、保护不变的继续。原拒绝日志/结果保留，不能算产品解析失败。
- 正确重现入口 `E/drivers/wip_validate_realpath.py`，引擎实际位于另一工作树只读工具目录 `product/energy-factory/.tools/godot-macos/Godot.app/Contents/MacOS/Godot`。只使用其工具，不改 demo 工作树。不要裸开解压模板副本。
- **HOME账户/环境身份不替换**；用sandbox拒绝子进程读写真实HOME，例外仅E及只读锁定引擎App，固定source仅`.godot`可写；两个真实默认档根另deny-write。canary读/写真实拒绝，前后hash/mtime不变。此为HOME访问隔离，不能记成换HOME变量。默认档只读递归元数据，不读内容。
- `source/`是454文件冻结副本，非当前活动工作树；SVG渲染缓存198项按固定资源SHA/源MD5绑定，仅放`.godot/imported`。不要在只读snapshot跑editor导入以生成`.uid/.import`，也不要把原script cache拷入冒充编译。
- 性能外部驱动 `E/drivers/ft05_cost.gd` 构造全科技/购地的合法显式状态，规则/表/产品实现保持固定；不是自然经营路径。每次先validate并写fixture，40秒看门狗，异常/超时即停；未返回的样本不能填计数或0ms。
- 当前 harness 保留 parse-v1/function-v2 快照及hash；新增模式只为外部成本/实窗证据。已执行标签不能覆盖；复跑须新证据目录/标签并保留失败。

## 证据索引与建议顺序

| 路径（相对F1，另注研究根） | 用途 |
| --- | --- |
| `docs/FT05-recovery-design.md` | 当前设计v2，R1/R2/R3/R4及V01–V09 |
| `docs/verification/FT-05.md` | WIP静态历史与本轮运行交接入口 |
| `docs/verification/evidence/ft05/design-v2/design-v2-check.json` | PM输入、v1/v2hash、文档范围审计 |
| 研究根 `research/2026-10-16-FT05-design-pm-check.md` + inputs.json | PM保留条目；不是v2批准回执 |
| E `fixed-input.json` / `import-cache-binding.json` | 454固定输入、198渲染缓存绑定 |
| E `parse-*` / `launch-path-analysis.json` | 首次别名exec拒绝原证据 |
| E `realpath-parse-*` / `realpath-run-*` / `realpath-window-*` | 解析、490断言、实窗/9截图及逐次保护记录 |
| E `realpath-costsmall/` / `realpath-costdense/` / `realpath-costdensefull/` | N/F/q、核心tick计数、完整/部分成本原样本 |
| E `home-canary.json` / `home-and-default-protection.sb` / `isolation.json` | HOME访问隔离与真实默认根保护 |
| E `execution-summary-first-stop.json` / `execution-summary.json` / `SHA256SUMS` | 原停止结论、最新结果与文件索引 |
| `docs/verification/M1-IR-fixes.md` + `evidence/m1/run-20261015T093548Z/` | 上批两项P2、固定6a6f80c包与离线证据 |
| `docs/handoff/M1-temporary-executor.md` | 首次Claude意外切换及M1历史，不当FT05当前状态 |

下一步：先将本次WIP运行/成本及预备备忘交统筹核对；等PM v2明确通过再落实待实现约束及受影响验证，并就同步阻塞方案走所需评审。产品和证据定稿提交后交review，由未参与实现者验收/独立复验，统筹确认周期完成及交接时机。实际交回Claude前更新本备忘的最终commit/git/未验证清单，避免现在宣布周期完成或已移交。
