# Windows一次集中传输/回收流程（非Windows验收后才通知设备连接）

状态：仅准备，不触发连接。外层包`builds/windows/Windows-concentrated.zip`含P1–P4独立exe/pck、各阶段映射和SHA256SUMS。
准确成员hash见`evidence/p4/windows-concentrated.json`；P1固定9ccb2f5、P2固定645c50f、P3固定633812f（运行binary源码b50ae2e）、P4固定5a64ad4。
若代码定点修复，重新导出对应阶段并更新清单；旧包仍单独留存。跨阶段不得共享测试存档目录，不覆盖玩家档。

## 传输与预检

协调者在非Windows项已验收后一次传包；通过已确认通道传输，不新建公开下载/云服务。
普通权限Win11本地解压，核外层hash、各exe/pck hash、OS build/GPU、可写独立GUID测试目录。
沿已验证显式Process交互桥：参数双短线ASCII45，持Handle、等待stdout/stderr完成、Exit非null、UTC/单调wall、两个不同PID。
禁止用Server/headless替代GUI；PowerShell策略不改，凭据不写入证据。

## 逐项映射

|阶段|必须实际运行|必须回收|
|---|---|---|
|P1|固定包GUI≥1800秒+完整重开≥60秒；能源/热/场地切换|raw存档、日志、退出码/墙钟、参数、截图；沿P1-Windows.md|
|P2|GUI≥3600秒+重开≥60秒；热修/重开确认与取消|同上及维修/救助次数、混合故障场景；沿P2-Windows-mapping|
|P3|在线600+关闭60只补60；cap/重复回访；真实≥30分钟/24h回访；故障路径|同输入golden、Win→Mac及Mac→Win原档、checksum/UTC/revision；沿P3-Windows-mapping|
|P4|自然新档、GUI≥7200秒+完整恢复；中文告警/导入导出/维修；有界retry|交易日志/B解锁时间、raw与窗口截图；沿P4-Windows-mapping|

只读/满盘/占用/强退在独立可抛弃测试位置进行，额外权限先具体确认；记录实际OS故障与注入差别。24h可与其他阶段GUI并行独立等待，不能改时钟。
人工观察记录操作者、动作、理解障碍；自动脚本三档不是三名玩家。

## 一次回收

每轮`阶段/源码SHA/包hash/OS/GPU/argv/PID/startUTC/endUTC/wall/exit`清单与原stdout/stderr、active/backup envelope、截图独立子目录。
失败也保留原bytes/错误日志；先打包全部证据并SHA256后一次回传。协调者在Mac核checksum、终值/日志、跨OSgolden/原始存档再审；失败只返对应缺项。
缺证不标通过，各PR仍需用户当前SHA批准及协调者合并。
