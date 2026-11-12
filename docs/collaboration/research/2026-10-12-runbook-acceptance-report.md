# Windows 集中验收资料包独立验收

结论：**有保留**。未发现高严重度问题；完整性、版本与项目纪律核对通过，可执行性有一项中严重度缺口，“无遗留占位符”按字面要求尚未完全满足。

验收日期：2026-10-13（沿用派发指定的报告文件名）。对象：`windows/runbook-20261012` @ `416cf9c347185d848ed448f8cdb91598d1751d41`，根目录 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-runbook`。下文行号均对应此提交的 `docs/verification/windows-runbook/`。

角色：本新会话为独立验收者，未参与资料编写、Windows 执行或 PM 验收；仅只读检查产物，另写本报告。具体模型/provider/session 未由本轮工具暴露，记 unknown。不冒称独立 Windows 实机复跑。

问题清单（按严重度）：

1. **中｜F1：W2 启动示例未保存 Run 对象。** `02-任务清单.md:23` 的首轮与重开调用直接输出 `Start-EFPhase` 返回值；`reference/interactive-process.md:96` 返回持有 Process、Handle、双流 Task 的 Run 对象，`:99` 的 `Complete-EFPhase` 必须接收该对象。逐条照示例执行会缺少收尾所需变量，影响原进程归属与证据回收。建议参照 W1，分别保存为 `$efP2First`、`$efP2Reopen`，明确先 Complete/封存首轮，再启动重开并收尾；在 W2 启动前补齐。
2. **低｜F2：仍有显式路径模板占位符。** `04-汇报与分支约定.md:55` 的 `git add <经过检查的报告及证据文件路径>`、`reference/interactive-process.md:177` 的锁定路径尚需替换；前者原样粘贴到 PowerShell 不可执行，后者不是实际文件路径。`:62` 与 `:178` 已警示不得原样执行，属于有意模板，未发现 TODO/TBD/FIXME 或漏填关键词、分支、Issue 的占位。若验收严格要求无占位符，需改成由已核实变量/明确文件列表组成的命令；目录图中的 `<32hex>/<UTC>/<phase>` 则是命名说明。

已验证：

- 固定提交仅新增本目录 16 个文件，共 69,849 字节；五份主文档、准备记录及 10 份 reference 齐全，工作树字节与提交一致且干净。22 个本地 Markdown 链接均可达，3 份 JSON 可解析，围栏成对，`git diff --check` 无错误。
- `README.md:3` 的关键词 `EF-WIN-ACCEPT-20261012` 与 [Issue #12](https://github.com/gy9037/energy-factory/issues/12) 链接正确。通过既有登录实际执行 `gh issue view 12`，返回编号 12、OPEN、标题“Windows 集中验收执行（P1–P4 运行与证据回收）”；正文范围、两道 Mac 验收及 `windows/acceptance-20261012` 与手册一致。Connector 先前 404、Web 读取失败，不据此判断 Issue 不存在。
- 独立 Python 重算本地原包 `product/energy-factory/builds/windows/Windows-concentrated.zip`：138,327,757 字节，SHA256=`8eeb5e9489eb13029588851accc572aacbab05951be2da4cb2155ff42b687036`；13 业务成员全部匹配，另有 SHA256SUMS.txt，共 14 个文件，无额外文件。SUMS 原字节/哈希与 13 键覆盖一致；五份 reference 指南与包中字节一致；两份 P2 原 envelope 的字节哈希、payload UTF8 checksum 与提炼检查点均一致。
- `01-执行规范.md:9` 禁读默认档、隔离 GUID save/evidence；`:10` 明确唯一 `--verification-dir=`、单独 `--` 分界及 ASCII45；`:21` 禁凭据、截图/路径脱敏与原件映射；`:22` 大附件不走 git。`04-汇报与分支约定.md:5`、`:13`、`:59` 产出分支一致，保留 review、独立性和用户当前 SHA 合并门禁。人工读件及常见凭据模式扫描未发现真实凭据。
- PowerShell 定义已静态逐行检查：目录/身份/hash/参数守卫、Process Handle、异步双流、退出码与起止时间、checksum 计算未发现其他明显错误；P1–P4 固定源码中的参数解析、schema/rules、日志前缀与保存截图路径和手册相符。历史指南过期措辞由 `README.md:43` 明确限定，不作为当前执行入口。

未验证与交接：本机无 pwsh；按派发要求未执行 PowerShell、Windows GUI 或故障场景，不将静态检查计为运行通过。远端 `git ls-remote` 沙箱内 DNS 失败，扩大网络权限后仍无输出，主动中断（Exit130）；未核实远端分支 SHA，不影响本地固定提交的核查。Windows 现场、附件通道、挂起许可、安全满盘卷及跨 OS 输入仍需实际执行确认；P5-F 保持未启动。未修改被验资料、产品代码/包或任务状态，无 commit/PR/push/merge。本报告交统筹接收，建议仅将 F1/F2 定点返作者，修订后按新固定提交回核。

产品结果：资料包主要要求已核实，保留两项文档问题，尚不作无保留通过。协作结果：独立读件、复算与可核行号已记录，作者自查和本次审查分开；Windows 执行接受、运行及后续验收闭环未在本任务中发生。
