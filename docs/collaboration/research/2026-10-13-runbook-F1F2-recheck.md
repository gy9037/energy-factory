# Windows runbook F1/F2 独立定点回核

日期：2026-10-13。结论：**F1 通过；F2 通过，无异议。** 两项文档修复已闭环，抽查未发现修复引入的新问题。原报告保留为 `416cf9c` 的历史验收结论，本记录承载修复后的结果。

对象：`windows/runbook-20261012` @ `df8fe9600660833eabc8c60fccd0ae9a5edcf42a`；对照 `416cf9c347185d848ed448f8cdb91598d1751d41`。产品工作树：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-runbook`。下列行号对应新提交的 `docs/verification/windows-runbook/`。

参与关系：沿用上轮独立验收会话，未参与资料编写、此次修复、Windows 执行或 PM 验收；本轮仅只读回核并写本报告。具体模型/provider/session 未由工具暴露，记 unknown。

- **F1 已验证通过。** `02-任务清单.md:27` 与 `:32` 分别保存 `$efP2First`、`$efP2Reopen`；`:29`、`:30` 先 Complete/Read 首轮，`:31` 明确核判据及封存的 one-hour 文件，通过后才重开；`:34`、`:35` 对重开使用其自身 Run 对象收尾。`:23` 禁止一次连续粘贴整段，`:38` 明确未退出、Complete/Read 失败或状态不符则停止重开，分别记录两轮 state-check，且 awaiting-state-check 不等于通过。与 Process 返回/采集逻辑一致；这是交互执行的人工判据门槛，不声称新增了自动状态验收器。
- **F2 已验证通过。** `reference/interactive-process.md:174` 要求先生成有效档并封存；`:177` 至 `:181` 检查实际 case、Assert-EFCase、P3 阶段与文件存在性，锁路径由 `$efP3LockCase.Save` 经 Join-Path 推导，未使用手填绝对路径。`02-任务清单.md:74` 引用同一变量方法。`04-汇报与分支约定.md:54` 至 `:68` 从实际 W1 case 的 Root 派生证据目录，使用五个明确文件组成的数组、缺失文件守卫及 `git add -- $efGitFiles`，删除可执行尖括号路径。PowerShell 围栏扫描无尖括号占位符；剩余目录/文件命名说明由 `:75` 限定，符合本次完成标准。
- **一致性抽查已验证。** 独立读取完整 diff 与四文件现状；新提交父节点为 `416cf9c`，差异仅指定四文件，其余 12 文件及 Process 核心定义保持原字节。工作树四文件与新提交一致、工作树干净；22 个本地 Markdown 链接可达、围栏成对，独立执行 `git diff --check 416cf9c df8fe96` 无错误。新提交示例的 thirty-minute/reopen-sixty 文件名与 W1 及采集函数匹配，产出分支仍为 `windows/acceptance-20261012`。维护者的“42 项静态检查”作为其自查记录，本次结论来自上述独立回核。

限制与交接：远端推送由统筹本次派发确认；本地 origin 跟踪引用与 HEAD 均为 `df8fe96`，本轮未重新访问远端。未执行 Windows/PowerShell、不重复整轮包核查；原轮保留的实际运行、现场、附件通道及权限依赖不因修复而通过。未改被验资料、产品代码/包或任务状态，无 commit/PR/push/merge。F1/F2 可登记为文档修复通过，交统筹接收并按既有流程推进；不将本记录作为 P1–P4 Windows 运行验收结论。

产品结果：两项资料缺口已消除。协作结果：作者修复、自查与独立回核分开记录，固定版本及行号可追溯。本次为定点回核完成通知，无需回复。
