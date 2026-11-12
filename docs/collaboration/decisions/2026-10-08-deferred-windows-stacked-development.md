# 集中 Windows 验证与串联任务分支

依据：用户要求先完成所有可独立推进工作，Windows 任务集中处理；协调者说明串联分支、保留验证和合并门禁后，用户回复“推进”。此为执行顺序调整，不增加 P4、发布、云变更、费用或权限。

P1 固定 head 9ccb2f5df5c4c115d084fa9302c5b781a653dd2d 的协调者 Mac 原始证据核对与独立代码/证据审查通过有限范围，见 research/RI-P1-coordinator-review.md 和 research/RI-P1-independent-review.md。Windows P1 未运行，全阶段未验收、PR#5 未合并、Issue#3 不关闭。

允许 P2 从上述已审 P1 分支创建 feature/p2-maintenance-recovery，PR 以 feature/p1-energy-heat 为基线；P2 本地实现、Mac 验证及独立审查通过后，P3 可同样串联。一个任务一个主要执行者，沿用 OpenCode concertcalendar/gpt-6-astra，session ses_efd7184daffeec2JZM1t79wzqj；不是重派 P1。

最后集中提交 Windows 包、准确版本/hash 与逐项映射清单，完成必要 GUI 时长、关闭重开、存档及 P1–P3 回归。不能以导出或旧 P0 结果替代。最终 Windows 原始证据验收、各 PR 当前 SHA 用户批准及协调者合并仍必需；后继 PR 基线在前继合并后再核对调整，不自动合并、不自行 Closed。

产物：原范围 P2/P3 实现与中文 PR、真实日志/截图/原始存档、独立审查、集中 Windows 验证包。完成标准保持原任务；未验证项持续可见。当前不需要用户连接 Win11。
