# DR-005 P3/P4连续推进与Windows后验顺序

最新接续：P2固定645c50f已获协调者及非执行者本地有限审查通过（研究根RI-P2-coordinator-review.md/RI-P2-independent-review.md）。用户正式分派P3，Issue#7、feature/p3-offline-save，base为P2；以下“先做文档”是此前准备阶段记录。P3已允许实现，P4仍待P3本地审查。Windows后验/用户当前SHA批准/协调者合并不变。

日期：2026-10-08。用户依据`decisions/2026-10-08-p4-continuation-authorization.md`
确认沿RI-R005原范围连续推进P2、P3、P4，不重规划、不新增发布内容。

P2当前固定head为`645c50f9218fbde8b68da95047fbb146063f8a36`，PR#6仍review；协调者已启动
非执行者`p2_independent_review`，P2本地审查通过前不得正式开始P3实现。当前OpenCode
执行者仍为`concertcalendar/gpt-6-astra`，session`ses_efd7184daffeec2JZM1t79wzqj`。

本轮先做P3/P4产品自包含任务、先验契约、依赖与证据计划的文档准备。允许文档并行准备，
不创建实现分支、不实现、不导出、不连接Windows、不merge/Closed。P2若审查发现必修项，
只按定点返修；不得以准备文档代替P2审查或验收。

P3正式实现前置：P2本地实现与Mac证据交review、协调者检查、非执行者P2经济/状态审查通过；
P3完成后再由协调者独立审查，才可接P4实现。Windows最后集中，必须保留P1固定版本实机
GUI/关闭重开和P2/P3对应版本的真实原始证据；导出、Mac或Server不能代替Windows。

各PR当前SHA仍需用户逐一批准，随后由协调者按base顺序合并；执行者不合并、不关闭Issue。
Steam发布、签名购买、云存档、费用、权限变更、外部服务均不在本次授权内。
