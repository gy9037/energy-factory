# 能源工厂：当前状态

最新2026-10-09：P4 Issue#9/PR#10由原GPT/session从633812f串联实现并交review，见docs/verification/P4.md。P3有限审查允许开发但整体未验收，24h回访/P3完整故障/Windows/性能风险保留；以下旧P4仅准备的描述为历史。P4自然三档脚本观察与Mac2h/恢复完成，独立回审/Windows待验；不是用户已批准合并。

项目类型：code。立项日期：2026-10-07。当前阶段：P3 Issue#7实现中并交部分证据检查点，feature/p3-offline-save最新c4b8156；24小时真实回访运行中，Windows最后集中。P2本地有限审查通过但Windows待补；P4仅准备，等待P3本地审查；正式名称待定。
来源Idea保留在外部研究工作区；仓库内自包含批准范围见[需求](docs/requirements.md)，不上传原版研究/存档。

目标：独立能源工厂布局与放置产品，Steam首发Windows/macOS。Godot已批准；[DR-005](docs/decisions/DR-005-p3-p4-continuation.md)将连续授权扩至既有P4，延续DR-004串联/Windows后验顺序。前继本地验证及独立审查通过后由协调者接续实现；最终各阶段Windows验收、当前SHA用户批准及协调者合并仍必需。
第一阶段：Godot双平台最小运行、单机生产循环、可靠本地保存/完整退出恢复；Win/Mac各实际5分钟运行，纯数据相同输入100次结果一致，原版代码/资源/存档分离，依赖版本与来源有记录。P0候选16–28有效工程小时，到上限未通过先报告复评，不等于模型时长或交付日历承诺。

## 当前重点

1. 用户已批准私有README种子及[DR-001人工门禁](docs/decisions/DR-001-private-manual-gates.md)；保护HTTP403，main protected=false。
2. P0用户批准head1c7a5ec、协调者合并PR#2为7e1c46badeff9d73c5ca3bcc542fa937bcecdf3d，Issue#1 Closed；本执行者fetch/API核过，人工闭环见docs/verification/P0-manual-adoption.md，不冒称服务端保护。
3. P1 Issue#3由同一OpenCode GPT执行并交review，分支feature/p1-energy-heat，P1 PR#5仍待验收/合并；[P1报告](docs/verification/P1.md)含先验/守恒/热量/保存/P0回归、Mac1804秒GUI和重开62秒证据，Windows实际运行待集中后验。P2 Issue#4已正式接受并交review，分支feature/p2-maintenance-recovery从P1 head9ccb2f5串联推进，当前head645c50f，P2本地有限审查通过。P3 Issue#7已从645c50f串联实现，PR#8 draft，当前head c4b8156；报告见docs/verification/P3.md，尚有24小时回访/完整OS矩阵/性能风险待审。P4不提前实现。

## 当前边界

P1/P2实现分别在保留任务分支；P2从9ccb2f5串联，PR base为feature/p1-energy-heat，见DR-004，已完成本地有限审查但Windows待补。P3从645c50f串联，PR base为feature/p2-maintenance-recovery，独立model/session/store/UI、离线cap/UTC锚/导入导出/故障屏障已实现；新版Mac30分钟回访和多项故障/GUI证据已交，24小时回访运行中，性能候选目标未达且待审，报告docs/verification/P3.md。P4只有准备文档。main仍已核P0合并7e1c46b，P1/2/3均未整体验收或合并。不发布/付费/云变更，Windows集中不被导出/Server替代。

高风险边界：Godot4.7.2及模板已锁；当前Mac/Win11有限运行证据已核，不证明全故障矩阵/所有GPU/IntelMac/发行签名。错误三连字符轮可能触及默认产品新档，具体副作用未核，不擅清理；正确恢复用复制原字节的新临时档。无新恢复PNG，协调者CUA观察独立记录。

## Critical Areas

纯数据模拟src/simulation.gd、时间协调src/main.gd、保存恢复src/save_store.gd、规则/存档版本及引擎模板来源。a8f4c2a独立代码复验与最新Mac长测证据独立回核已完成各自范围；未声称完整故障矩阵通过。

## 导航

批准依据及范围：[自包含需求快照](docs/requirements.md)、[人工门禁决定](docs/decisions/DR-001-private-manual-gates.md)。
实际验证入口：[D001](docs/verification/D001.md)。关键代码为src/simulation.gd、src/save_store.gd、src/main.gd；既有独立审查及raw回核范围已记录，不等于用户最终SHA批准。

人工门禁见DR-001，用户当前SHA批准后仅协调者merge。P1整体等待Windows；P2本地有限审查通过但等待Windows/合并；P3当前交部分review，24小时回访和性能/OS矩阵风险保持可见。P3本地审查通过前不接P4实现；后续入口：[P3任务](docs/tasks/P3.md)、[P3报告](docs/verification/P3.md)、[P3先验契约](docs/P3-contract.md)、[P4任务](docs/tasks/P4.md)。
