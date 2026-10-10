# 非Windows收尾清单

## 最新续接2026-10-10T02:44:39Z

收尾实际再核：原PID57330后来自行完成，原目录result已由其写为real-revisit-pass，真实单调关闭86401.010892秒、新PID31351重开16.668293秒Exit0，最终tick28820，原始两envelope与result/checksum独立执行者复算一致；记录UTC03:24:18Z。不是到期即通过，补测副本另保留。`tests/audit_non_windows.py`及`evidence/p4/non-windows-raw-audit.json`同时核P4固定导出7204.281987秒/重开64.146946秒通过；本节下方“原waiting”描述只对应早先时点，现在P3真实24h执行证据已齐待协调者回核。

原GPT/session实际续接，固定5a64ad4，七项未提交工作保留。上轮502为执行通道中断，不是游戏失败；本轮未改产品源码。

- **已采待独立回核**：固定Mac导出`export-20261010T025401Z`，真实GUI7204.281987秒+完整新进程64.146946秒，两Exit0、截图齐。原export-20261009T084639Z完整终值仍保留，补重开export-supplement-20261010T024534Z通过；原采集器在截图复制后才记录wall，缺图导致精确墙钟丢失，所以仅为该证据缺口重跑固定包。原因是原日志无截图回执/异步截图未完成，不是启动失败或已证实文件名错误。
- **已采待独立回核**：existing-volume-20261010T025044Z四case，P3/P4先加载有效档正常checkpoint，在线field_pause关键命令遭真实只读/ENOSPC，原主档及backup字节hash/锚/revision不变，解除条件后同session重试，固定导出新进程恢复通过。旧084732Z只证明启动离线checkpoint路径，分别保留。024715Z探针误假定源场地暂停为false，断言失败已保留，修改为前后切换值比较后通过，非产品代码改动。
- **已采待独立回核**：P3 real24-supplement-20261010T030808Z，原真实退出UTC后超过86400秒，用原initial-envelope逐字副本和固定633812f专用binary重开，cap28800秒生效，Exit0。原PID57330到期仍睡眠，原因未确认，未杀进程/改时钟/覆盖原目录；补测与原记录器分开，不能将原waiting改写成pass。
- **人工待协调者完成**：固定包新档窗口已启动，独立目录`/var/folders/bx/rfrw3l4x1sl0yhnx6vb1j63h0000gp/T/opencode/p4-coordinator-manual-20261010`，日志coordinator-manual-launch.log。按下文步骤人工操作并记录理解障碍/告警/导入界面，不用脚本结论冒称人工体验。
- **独立源码审查有限通过**：研究根RI-P4-independent-review.md；本轮新增raw尚待协调者/独立定点回核，不能自行验收。P3性能候选风险保留。
- **集中Windows传输包已备**：builds/windows/Windows-concentrated.zip，SHA256 `8eeb5e9489eb13029588851accc572aacbab05951be2da4cb2155ff42b687036`；阶段成员清单evidence/p4/windows-concentrated.json，传输/回收流程Windows-concentrated.md。Windows未连接。

下面为前轮状态快照，以上最新结果优先；当前尚有协调者人工观察和新增证据回核，不宣称只剩Windows。

本轮接受2026-10-09T08:45:30Z；concertcalendar/gpt-6-astra/session ses_efd7184daffeec2JZM1t79wzqj，原Issue9/PR10，从5a64ad4继续。产品源码保持固定审查基线，仅补测试/文档/证据。

|必需项|状态|证据/剩余|
|---|---|---|
|源码Mac2小时/三次自动自然新档|已采待协调者验收|P4报告natural-20261009T042223Z；不是三名玩家|
|固定Mac导出2小时及新进程恢复|采集中|export-*目录/result.json；独立固定p4-fixed-5a64ad4，复用自然档副本，非新档|
|P3既有档真实只读/满盘→重试→固定导出新进程恢复|已验证|existing-volume-20261009T084732Z，两个case|
|P4既有档真实只读/满盘→重试→固定导出新进程恢复|已验证|同目录，两个case|
|旧档/backup原字节和锚不变|已验证|每case原SHA256、失败后逐字hash相等；探针断言旧锚；重试后raw与新进程恢复raw齐|
|P3真实24h|等待墙钟|PID57330，到期2026-10-10T03:00:08.790321Z；原目录不变|
|P4独立审查/有界retry回审|协调者进行中|未代审查者下结论|
|人工体验/可读性目视|待协调者操作|下方可操作入口，不要求用户此时体验|
|P3≤3秒性能候选|风险待审|已记录真实profile，非硬承诺，不更改逐tick|

既有档故障路径：测试探针加载本分支未改的P3 session/store或P4 session，在16MiB自建HFS+小卷真实只读挂载/实际ENOSPC下运行；失败时主档/备份hash、revision、锚保持；解除只读（卸载后RW重挂）或删除仅本测试创建的filler后同进程retry；再启动相应固定P3/P4导出程序恢复。不是在导出GUI中自动点击retry，两个证据范围分别记录。四卷均卸载，未改系统权限、不填主盘。镜像本地留存，不纳入git。

## 协调者人工入口

产品根绝对路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory`。
固定可执行：`builds/macos/p4-fixed-5a64ad4/Energy Factory P4.app/Contents/MacOS/Energy Factory P4`。
在产品根终端运行（使用全新唯一目录，勿复用验收证据档）：
```
"builds/macos/p4-fixed-5a64ad4/Energy Factory P4.app/Contents/MacOS/Energy Factory P4" -- --verification-dir=/var/folders/bx/rfrw3l4x1sl0yhnx6vb1j63h0000gp/T/opencode/p4-coordinator-manual-001
```
记录实际观察开始/结束UTC、版本hash、操作者熟悉度、全部反馈，截图另存。检查中文建筑/选中/移动反馈，保存成功与最后revision；建造基础机组/散热/售电，维修确认取消不扣钱；主动重开确认取消不改轮次；导入取消不替换；温度/维修/故障提示可理解。自然从零路线可对照P4-contract但不得把脚本40分36秒当人工用时。观察者发现缺陷列实际复现步骤，交原执行者定点修；人工结果由协调者另记，不擅取消。

证据绝对根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/docs/verification/evidence/p4/`。尚有非Windows待验时不通知用户连接Win11。
