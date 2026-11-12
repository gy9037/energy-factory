# R9g12 恢复期间建造意图保持的有界返修

状态：review（实现/自动验证与普通原生首击检查点），后台返回原生复验待独立补齐；未验收。实际执行者gpt-6-astra/high，session01a1a071-9775-7920-99bb-616047351bf3。历史状态及原失败保留如下。

## 证据与批准范围

实读R9g9 r9g9-native-first-click.md、replay4/5/result.json/driver/固定PCK身份、独立审查research/2026-11-05-r9g8-r9g9-independent-review.md（若仍在写，先读其实际接受/已交机制检查点，正式报告交齐后复核），以及原A3 first-click-failure原始证据。固定source9965ab3f、HEADf1e1为诊断基线；开工核真实HEAD，不reset后来改动。

非实现者release_gate_audit已独立核通知→resume_hint→Session._to(recovering)同步changed→formal_main2188 end_build→IDLE路径与两次稳定红/正对照，统筹直接读固定链及以下合同：P/docs/FT-03-kickoff-checklist.md:222要求BUILD模式保持、Esc/结束建造退出；失焦取消属于MOVE_PREVIEW/KEY_MOVE。P/docs/FT-02-technical-proposal.md:663和FT05-IR-02-disposition.md:112要求RECOVERING拒绝改变经营的命令。由此**批准仅UI意图保存/恢复的修正**，不批准放行恢复中点击或改恢复机制。A3原次OS触发原因仍UNKNOWN，不因本复现补造其事件。

## 实施边界

- 保留当前建造类型/朝向/锚点/场地等最小UI意图；仅同会话、同场地、用户未主动取消/更换意图、恢复到ready且当前合法条件允许时恢复有效预览。以最新世界重算合法性/条件/报价，不能缓存旧报价或自动下单。恢复后下一次实际输入才可经原Commands校验建造。
- RECOVERING中的点击不下单、不新增排队；readonly/halted/bankrupt/保存失败/锁冲突/新会话/新档保持禁操作与取消/失效边界。Esc、结束建造、换场地/菜单、重新选择类型等显式意图必须使旧暂存意图失效，不能恢复“幽灵建造”。PAN返回BUILD、旋转、悬停锚点与重复恢复也需覆盖。若当前合同对具体边界有不同规定，先引用并报告。
- 不改变Session恢复阈值、时钟/锚/离线预算、保存格式/发布序号、Commands合法性/排队语义、经济/content/占地。不可简单删除所有非ready保护，不清resume_hint/跳过catchup来做绿。UI实现由原执行者选最小合规方案。

## 红绿与独立复验

保留原replay4/5 exit1、原A3失败/旧自然与负控全部原件。新测试固定源→修正后对照：无通知稳态、FOCUS_IN/RESUMED通知且0/1秒、长帧恢复、选择后停顿/快选；中途点击不产生命令，ready恢复预览后同合法格下一次输入成功且一次扣款。显式取消/换场地/切菜单/类型变化、钱包/资格变化、保存失败/只读/破产/锁冲突、PAN/旋转/重复恢复须证明旧意图不误恢复。旧23首击断言和负控不删不降，原suite相关回归适配真实消费者。

原生另用新固定包、新隔离档、实际PID/argv/输入/焦点事件时间线，验证选择→停顿→首次点击、真实后台返回、重选/取消；合成通知重放与OS输入分别计数，未形成原生焦点事件不得声称已测。包探针等价检查与两级审查后才可关闭受影响项。

输出R/research/2026-10-30-ui-design-pack/r9g12-build-intent-recovery.md与P/docs/verification/evidence/ui-layout/r3s1/r9g12/，报告实现/测试固定SHA、原红/新绿/负控、受影响回归、包hash、原生局限、GUI本人释放。交review不自验、不push/PR/merge/发布。原A3 OS原因UNKNOWN可作为历史未知保留，但产品当前原生可靠性必须独立复验。COVER/字体/地貌G1与当前SHA批准/Windows/英文/性能/真人首玩/公证仍开放。

## 本人实际接受（run934） 2026-11-05T15:16:57.364938+08:00

实际模型gpt-6-astra/high，session01a1a071-9775-7920-99bb-616047351bf3，term_566c9813；唯一主要执行者，不另派实现者。已实读全文及全部追加、R9g8/R9g9独立审查并核SHA08e451c6…，新HEAD f1e1ae231a6a34832267f75011767ae89e5b4b4c；定点src/tests/content相对9965ab3f空diff。本人接受accepted-queued，排队第1：R9g10当前诊断封存review/本人GUI释放 → R9g12 UI意图返修 → R9g11确定残余。排队不计运行，不以Working代接受，不中断正常子运行。产品fallback/COVER/经济/content/占地/存档边界保持，不自验、不push/PR/merge/发布。


### 统筹实际发送 2026-11-05T15:17:06.862453+08:00

已通过原指定会话实际发送并在目标rollout核到user消息，详logs/coordinator-run934-actual-dispatch.json。此处仅记录已发送，仍须本人接受回写才计in-progress。静态设计不启动引擎；原执行者待当前R9g10收尾后按R9g12→R9g11接续，不重复R9g10、不把排队当运行。

## 本人开工 2026-11-05T15:27:12.847347+08:00

R9g10已封存review/本人15:22:14释放。已重读P规则及FT03:222/FT02:663、独立审查。当前先新增真实FormalMain/MapInput/Session定向断言取旧源红；拟仅UI保留类型/旋转/锚点身份，recovering隐藏预览并拒绝输入，ready重算，显式取消/身份变化失效，不改Session/Commands。未启动引擎，下一有界窗口另记。

### 统筹当前任务头校正 2026-11-05T15:34:15.932055+08:00

原任务头保留（历史，不作当前状态）：
> 状态：in-progress，尚未发送/未接受。统筹01a1a640-708b-7523-b70d-ee432f591134于2026-11-05T15:11:36.396492+08:00在用户持续返修授权内具体化；唯一执行者仍term_566c9813/session01a1a071-9775-7920-99bb-616047351bf3，不另设实现者。原A3独立复验、统筹终复核，执行者不能自验。当前R9g10已运行，不中断其正常有界子任务；收到后本人记录实际模型/session/时间/源hash/接受和真实顺序。

## 本人固定源码/定向检查点 2026-11-05T15:47:58.522988+08:00

已提交ae3d14c86180ef2586cdd3f3061ec32d98e9e8e9（仅两UI文件+新定向测试）。有效原PCK红red4=118/21、修后green3=118/0，全部旧失败与无效环境尝试保留并分账；未降断言。15:39:28完整suite→固定包/probe流水线在跑，当前in-progress；R9g11仍accepted-queued，仅静态读源。不预报完整通过，不自验。详情research/2026-10-30-ui-design-pack/r9g12-build-intent-recovery.md。

## 本人交review检查点 2026-11-05T18:02:17.209107+08:00

新固定SHA ae3d14c86180ef2586cdd3f3061ec32d98e9e8e9；最终红118/21→绿118/0；完整28-job 68454/0，source_unchanged，保护范围0diff。新包原probe23/0、startup26/0、walk49/0、PCK定向118/0。普通原生延迟首击/取消/重选成功；后台切换CUA实等1849.2422秒导致360秒有界轮退出，未获得FOCUS_OUT/返回，不报PASS。Windows仅交叉导出，不当运行通过。报告research/2026-10-30-ui-design-pack/r9g12-build-intent-recovery.md；release/2026-11-05_ui_r9g12_candidate/；D12/native-checkpoint.json/gui-released.json。本人完整ps无引擎、无测试锁，已释放GUI；后接R9g11已授权修复，不等待额外口令。不自验，不push/PR/merge/发布。


### 独立复核确定的报告口径待补（原件保留） 2026-11-05T18:27:37.502783+08:00

非实施者与统筹均已读导出probe/out/result.json：实际24/0，原23项保留＋1项window focused and startup recovery settled。报告“原probe23/0”应加独立勘误说明，不改原封存报告/hash来追认；logs/coordinator-r9g12-probe-count-correction-20261105.json。非断言减少，不据此签原生通过。原执行者当前R9g11审批等待且统筹CUA宿主故障，尚未实际送达此勘误要求；收到接续后请本人追加新版本勘误及链接。

### 本人已接收并核计数勘误 2026-11-05T20:00:14.851056+08:00

原raw SHA256 bd58c4a0b8be52b02638e9157612dbead60f5505a798fc9ebf3290d1cde8757e、实际24/0，原23+焦点稳定门槛1。新增 research/2026-10-30-ui-design-pack/r9g12-probe-count-erratum.md；原封存报告/hash不改，不冒充原生通过。继续R9g11主线。
