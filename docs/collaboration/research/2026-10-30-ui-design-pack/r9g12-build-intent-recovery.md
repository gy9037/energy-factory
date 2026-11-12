# R9g12 建造意图恢复返修检查点

状态：review（实现/自动验证与普通原生首击检查点）；后台返回原生复验未完成，未验收。实际执行模型 gpt-6-astra/high；session 01a1a071-9775-7920-99bb-616047351bf3；唯一主要执行者 term_566c9813。接受时间 2026-11-05T15:16:57.364938+08:00；R9g10封存review/本人GUI释放后接续。

## 固定版本与范围

- 原诊断源码 `9965ab3f0f3a61b4eb07b847989839e6e0b6dd6b`；文档HEAD `f1e1ae231a6a34832267f75011767ae89e5b4b4c`。
- 新修正提交 `ae3d14c86180ef2586cdd3f3061ec32d98e9e8e9`，仅 formal_main.gd、ui/map_input.gd 与新定向测试 ui_r9g12_build_intent_runner.gd。
- 批准依据：tasks/UI-IMPL-R3-R9g12-BUILD-INTENT-RECOVERY.md；独立审查 SHA256 `08e451c673caab1bc9c38b10c122d19cbc79a64df3ae9b04015b2b2bd1fcdb66`。FT03 BUILD保持与FT02/FT05 RECOVERING拒绝经营命令同时满足。
- 无push/PR/merge/发布，无自验收；Session/Commands/经济/content/占地/存档保持；产品字体fallback、COVER边界不变。

## 已实现的有界行为

MapInput仅增加暂停建造意图：recovering隐藏预览、保留既有类型/朝向/锚点，期间鼠标与编辑键不提交、不排队。ready时由最新世界重新计算合法性与报价；下一次真实点击才尝试原建造命令。意图保持不等于位置合法，钱包/科技/占用改变后显示无效预览，原命令校验仍拒绝购买。

FormalMain用会话实例/保存根/场地/轮次作为暂存上下文；显式取消、菜单/类型变更、模态层、终态、锁冲突、身份变化均使旧意图失效。PAN返回BUILD、重复恢复与朝向也覆盖。未改变resume_hint、时钟、恢复阈值、catchup或保存语义。

## 已验证定向红绿与原件

证据根：/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g12

|运行|结果|解释|
|---|---|---|
|red1|111/20，exit1|未导入纹理报错，INVALID，不能作有效红证据|
|red2|111/20，exit1|工作目录遗留extension错误，INVALID|
|red3|111/20，exit1|原固定PCK、独立空cwd，有效旧源红|
|green1|脚本错误，受控终止|隔离运行目录缺根场景，INVALID|
|green2|111/0，exit0|相同111断言的新UI绿，无错误|
|red4|118/21，exit1|新增科技/锁边界后最终旧固定PCK红，无脚本错误|
|green3|118/0，exit0|最终新UI绿，无错误|

没有删除、降低原断言；新增测试使用真实FormalMain/MapInput/Session及实际提交消费者。FOCUS_IN/RESUMED、0/1秒、长帧、时钟回退/偏差、恢复中点击/Enter/R/方向键、明确取消/换场地/菜单/类型/身份、最新钱包/科技/占用、readonly/halted/bankrupt/blocked、真实C0保存失败、PAN/旋转/重复恢复均有记录。终态和部分条件变化是明确注入夹具；全部属于合成事件测试，不冒充OS原生复验。

R9g9 replay4/5、原A3首次失败/空设备快照与旧自然/负控原件保留。原A3那次OS触发仍UNKNOWN，不由新回归倒推出原事件。

## 运行中与待完成

15:39:28起串行完整28-job suite，固定源码快照后导出macOS包及烟测/probe、PCK新118断言、原startup探针、walkthrough。pipeline-status.json记录实际子进程；完整suite尚未结束，不预报PASS。当前GUI独占窗口至16:24:28，正常有界子运行不打断。

新固定包的OS原生选择→停顿→首次点击、真实后台返回、取消/重选及PID/argv/焦点输入时间线尚待执行；原生输入与合成重放分账。当前自动检查点不能关闭产品当前原生可靠性。Windows运行、英文、性能3秒、真人首玩、公证、地貌/G1、字体与用户当前SHA等发布门槛继续开放。

本记录时间：2026-11-05T15:47:58.522988+08:00

## 最终检查点（此前“运行中”为当时记录）

固定SHA ae3d14c86180ef2586cdd3f3061ec32d98e9e8e9；28-job完整suite **68,454/0**，全部exit0、source_unchanged=true，新PNG1135张。保留导入缺根formal_main.tscn的2条既有分类告警；产品脚本/未解释错误0。no_settings_files=false仅匹配隔离Godot editor_settings-4.7.tres，非产品持久化，原NOFILE测试通过。相对R9g6少25项仅FT07动态Tab寻路5步×5断言；原测试字节一致，191必须观察挂载/192登记归档、最终门槛通过。具体路线变化原因未独立归因，不写成优化。

macOS universal导出/原生烟测exit0、原package probe23/0；固定PCK新定向118/0、原startup26/0、walkthrough49/0，均无脚本错误。PCK SHA256 `b50a299e77376229953c05a1c39c2e6829c3648b3e5b0c5b5f2c94d00d2d3c26`。同SHA Windows x86_64交叉导出exit0、无ERROR，机器类型8664、PCK相同；**未在Windows执行**。

候选：/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-05_ui_r9g12_candidate；SHA256SUMS含macOS与Windows文件。source/model/session/save/content及列明契约0diff见contract-diff.json。仅本地commit，无push/PR/merge/发布。

### 新包原生范围和具体限制

native-fixed1实际PID75086，argv为新release可执行文件及独立verification-dir，绑定后ps核无第二引擎。6张截图与CUA事件保留，选择到首次地图点击实际25.609秒。首击E8成功，2000→1640；Esc后点F8无购买仍1台/1640；重选G1再点F8成功，1640→1280。正常关闭exit0，最终world-13 payload校验一致、2台、1280、catchup/last_report均null。此为本执行者单轮原生样本，非独立验收，也不证明任意后台返回场景。

diag-native1实际PID81793，使用同PCK+只读日志副本，日志patch/hash在native-diag.diff/source.json；无合成通知/输入。选择G1后调用cua.getApp('Calculator')试图取得真实后台事件，工具设置10000ms仍实等1849.2422秒。360秒子进程边界正常终止(-15)，仅启动FOCUS_IN2016，无FOCUS_OUT/返回事件/地图购买；最后为ready/BUILD/G1/0台/2000。**后台返回未验证**，不得把工具返回计算器AX当作产品焦点复验通过。此具体工具限制不阻断R9g11其他已授权UI修复；需原A3在可用原生控制下独立验证同固定包。原A3那次OS触发UNKNOWN及旧失败原样保留。

### GUI释放与交接

2026-11-05T18:02:17.209107+08:00 本人完整ps无Godot/Energy Factory，两个原生档及包探针档无锁，gui-released.json已落盘。R9g12交review检查点，不自验收或宣布P1关闭；下一顺序R9g11，启动引擎前重新登记有界窗口。产品结果：有界意图保持与定向/全suite/包验证已交。协作结果：单执行者串行、所有无效尝试/工具阻塞保留；未将排队计运行，未让工具故障掩盖原生缺口。全部发布门槛维持开放。
