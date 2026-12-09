# R9d7 对字体隔离失败的定点设计处理

状态：accepted-limited（仅静态设计处理/隔离续测规格；字体与产品未通过）；2026-11-05 已完成静态设计处理与回读，原隔离失败保留，等待统筹安排最小隔离续测。原设计term_3bf3e085-0458-4e54-989c-b678c5b2dd36/session01a18ba8-2388-7d23-89b5-46df2a28e41b；唯一统筹thread01a1a640-708b-7523-b70d-ee432f591134，唯一产品执行者term_566c9813不变。

先读R/P规则、11-03字体决定、R9d6候选及独立预审、tasks/UI-IMPL-R3-R9g7-FONT-ISOLATION.md、research/2026-10-30-ui-design-pack/r9g7-font-isolation.md和font-isolation-r9g7/findings.json/raw/截图；新独立审查research/2026-11-05-r9g7-font-independent-review.md正在进行，存在后纳入且不冒充自己独立验收。先写实际model/session/接受时间/开工读源记录再in-progress。

仅设计/静态证据：区分嵌套FontVariation丢400/600与plain最小高度、金额327>320。原失败/原图/原默认100负对照保持，不换产品fallback、不放宽字号/行框24/26/28/32、不缩字/裁字/改金额格式或业务范围。先给同一执行者一个最小隔离返修/再测清单（例如单层显式轴及既有spacing；方案是建议须真引擎验证），明确失败会改变哪些具体消费者/视觉验收。现有预算不能满足时列精确字符串/实际rect/允许重排方案，标待PM/统筹或用户决定，禁止悄改锁定规范。当前优先证明真实400/600后再谈完整布局，IBM备选缺字不能掩盖。

输出research/2026-10-30-ui-design-pack/r9d7-font-design-response.md及新font-design-r9d7/证据，只写设计记录；不改P、不运行GUI/Godot、不制作第二份主要实现。原A3持有新候选独立复验窗口，不能抢。与独立审查并行准备，审查结果到后明确回应，交review给统筹，不自签字体发布通过。COVER扩围及所有发布/用户批准门槛保持，无push/PR/merge/发布。

## 实际接受与开工
- 时间：2026-11-05 01:06:26 UTC / 09:06:26 Asia/Singapore。
- 身份：Codex（系统标识基于 GPT-6；精确服务模型后缀未暴露）；实际 thread/session：`01a18ba8-2388-7d23-89b5-46df2a28e41b`，读取指定环境键核验；未查询协调会话。
- 参与关系：原设计执行者，非主要产品实现者、独立验收者或统筹。
- 开工证据：完整实读本任务，读取时 SHA256 `49d9603d069bd3398198cfc24404e5040abba352f4c607fc101cf5f46a2feb49`；记录在 `research/2026-10-30-ui-design-pack/font-design-r9d7/acceptance.json`。继续静态读取隔离实验源码、原始失败及独立审查。
- 边界：不启动 Godot/游戏，不占 GUI，不改产品/release及字号/行高，无 commit/push/PR/merge/发布。

## 实际交付 / review
- 完成：完整实读R9d6及其独立预审、R9g7任务/报告/原与补充实验源码/raw、固定9965产品7文件消费者；自行静态复算editor/PCK各93轴/96高失败，核96含默认100的32项；逐张查看既有18/24矩阵和plain LAY补图两图。未声称看完18图或新运行。
- 新独立审查开始时未落盘，工作中出现后已全文读取并逐项同意；记录其SHA与回应，不冒充该独立审查。
- 提案：同一层原FontFile+显式400/600+既有spacing；先过实际RID/字形/PCK第一停止点，再测布局。旧nested/默认100/原93/96/327负例保持。追加采购24而非原隔离26、路径20/26、右栏22/28及24/28的消费者探针。
- 设计待决：先核真实格式域，压力327保留；“应用后余额”紧凑标签是needs-PM提案，不改金额格式；完整原文两行会使采购卡200→224，未批准，不纳入第一次轴修复。字号/行高与既有spacing不变。
- 未做：任何Godot/headless/import/游戏/GUI、新修复代码、产品/release字体替换、Windows或产品验收。A3原生复验窗口不占用；现用合法fallback没有因本实验而回归。COVER及全部发布/用户批准门槛保持。
- 身份：Codex（系统标识基于GPT-6；精确服务模型后缀未暴露）；实际session01a18ba8-2388-7d23-89b5-46df2a28e41b；原设计参与者，非独立审查/实现/统筹。无commit/PR/push/merge/发布。
- 绝对路径：
  - `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/r9d7-font-design-response.md`
  - `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/font-design-r9d7/`
  - `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/r9d7-font-design-response.done`
- 下一步：唯一统筹01a1a640-708b-7523-b70d-ee432f591134安排原唯一执行者在A3窗口释放后做隔离续测，再交非实施者独立审查。当前只交建议，不声称新运行已派到/已获批准或发布通过。
- 回读：2026-11-05T01:13:32.333617+00:00；报告SHA256 `c12e7656046978fd611a9f65a854c9368942bc96040f3a6d3e85c2469f55a727`；12项原输入hash未变，报告本地链接均存在。

统筹限定终复核：已实际读正式稿及非设计者独立审查（2026-11-05-r9d7-design-independent-review.md），接受§3作为单层轴隔离续测规格；金额缩文案/卡高重排未批准，产品字体接入/视觉批准/双OS/发布门槛仍开。终复核证据logs/coordinator-r9d7-limited-review-20261105.json；R9g8已补明确排除条款，尚待GUI交回后实际发送。统筹未参与设计或字体实现，不称盲审。
