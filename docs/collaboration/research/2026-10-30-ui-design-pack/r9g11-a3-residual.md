# R9g11 A3确定残余返修：部分交付检查点

状态：review（部分交付），最终固定提交 95fbad8f8618e8faf484a84250953a2674208abe；32项布局断言仍FAIL，待原设计定值与独立复核。未验收、未发布。首次运行和采集续修历史保留如下。

固定源码 **554d8782387e102a9b1f6c4b973659af14882477**，基于R9g12 ae3d14c86180ef2586cdd3f3061ec32d98e9e8e9。11文件，310新增/27删除行。只提交UI/测试，没有push/PR/merge/发布。原A3源码9965ab3f及538图结论保持；original-evidence-readback.json重核原finding引证哈希，原图/raw不覆盖。

证据根P/docs/verification/evidence/ui-layout/r3s1/r9g11；P=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2，R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle。

## 实现与边界

|差异|实际修改|本执行者实测/尚未通过|
|---|---|---|
|G6-LAY-LEGEND150|用MoneyLabel实际已绘制图标/金额宽度预留位置，不使用隐藏“金币”字宽；内部间距8，caption实际resize后选完整文案；不改外框/字号/字体/金额|G1完整图例12条件、无选择提示均通过；扩查22种消费者，1280/UI150的G3/G4/G5/G6/S3/U1/U2/U3昼夜16条仍FAIL|
|G6-DEV-ALERT-DESIGN|设备告警标题；真实repair_quote费用/秒数与热修后暂停提示；详情空条件改真实可维修/原因；恢复四主动作顺序；风险状态不重复占摘要行|真实120/10、真实支付后已付/完成时刻、只读刷新通过；125/150四主动作首屏16条FAIL，不能以滚动可达当通过|
|G6-OPS-DETAIL-DESIGN|按实际观测/风险选列表/详情/告警标题；658/488列比，滚动条放现有右边距内；从哈希核定原市场表读取居民需求倍率，仅UI展示|1280/100昼夜658/488新断言通过；两尺寸三档昼夜完整标签通过；992/980仍属合法状态差别|
|G6-LAND-HOVER-OVERLAP|从实际绘制函数提取hover文字矩形，与正常锚定土地chip测交；发生文字或底座碰撞才复用既有工具栏土地行|同原昼夜map150平移hover红转绿；world/相机/选择/其他正常chip条件保持；不是独立OS原生复验|
|G6-TERRAIN-CLEARED-SHOT|共享shot先等两次process_frame再force_draw，并保留原post_draw有界失败断言；新增清除状态与PNG不同hash断言|F01/F02各自fading与cleared不同帧、alpha0/真实完成句、购买失败/重入无重复扣费通过；不改清除逻辑|
|G6-SCENE-A01DAY|新受控12条件身份捕获，明确世界t10、last_report=null、原保存身份与独立UI/字级/map元数据|新受控组通过；旧离线1秒/只有5秒窗口原件仍保留，OS触发UNKNOWN，不用新图追认原图|

## 红绿与固定版结果

|运行|检查/失败|说明|
|---|---:|---|
|red1|1745/94|原UI消费者红，48图|
|green1|1745/22|首轮UI修正；保留原断言|
|green2|2009/34|增加22种图例消费者；其中OPS列宽2、LAY16、DEV16|
|green3|2041/32|滚动条不再扣内容宽，另增加16长名失败图及原shot断言|
|green4|2058/32|补真实支付后的显示、按钮禁用与世界只读断言|
|land-red1→land-green1|327/4→327/0|真实UI输入消费者/固定夹具，不冒充OS输入|
|clear-red1→clear-green1|452/2→452/0|抓取排队渲染更改后完成帧；未改清除业务|
|fixed-target|2058/32|最终提交重跑，65张PNG；失败正是16 LAY+16 DEV|
|land-fixed|327/0|最终提交，24张PNG|
|clear-fixed|452/0|最终提交，20张PNG，含12张A01身份图|

全部旧红例和原断言保留。检查数增量来自新增消费者、失败截图沿用shot同步断言、真实维修场景，不删除失败。定向使用冻结时钟/注入状态夹具+真实产品UI消费者；非原生输入、非独立视觉验收。

## 确切待设计请求

已另交 [r9g11-geometry-request.md](r9g11-geometry-request.md) 与geometry-request.json。LAY150完整文案需381px，8种建筑的可用宽325–367，缺14–56px；当前中心宽616/头高44/地图y128固定，不能自行缩字体/挪价格或删语义。提出仅该条件两行头68高（+24px）供原设计审定，尚未实施。

DEV125操作底719而视口底674，差45px；DEV150维修底852而视口底672，差180px。提出固定操作条两档矩形供原设计审定，尚未改变正常设计。全部32 FAIL保留，任务只能部分review，不能关闭。

## 完整回归与候选包

21:22:29登记45分钟有界独占窗口，3组固定定向结束后串行完整28-job suite正在运行。流水线/private/tmp/r3s1/r9g11-pipeline.py；D/pipeline-status.json有实际PID/阶段，正常子运行不中止。待补实际suite/source_unchanged、新图总数、新导出与probe/walk结果、包hash及GUI释放，当前不预报PASS。

contract-diff.json：固定源码相对9965ab3f的model/Session/save/content及列明FT契约0diff；src/tests/assets/content/scenes/project/export/场景定点tracked与cached空diff。600 fallback/COVER边界保持，地图命中/占地/存档未改。Windows后续如交叉导出只报导出，不当Windows运行通过。

## 开放门槛与协作交接

R9g12普通首击/取消/重选已有单轮样本；真实后台返回未验证，原A3事件UNKNOWN。其probe计数另见[r9g12-probe-count-erratum.md](r9g12-probe-count-erratum.md)，实际24/0而非原摘要23/0，原封存不改。

A3矩阵M01两完整自然周期、M02玩家设置入口、M04原生按钮态与其余原报告not-covered仍未关闭；本次不把注入静帧当自然时间路径。特殊精确设计覆盖、COVER125/150、产品发布字体、用户当前SHA地貌/G1批准、Windows真实运行、英文、真人首玩、公证保持开放。R9g10约14秒实测未达3秒，未优化或放宽；不能宣称达到上线标准。

本报告记录时间：2026-11-05T21:26:30.064041+08:00

## A01启动采集时序续修（第一包后发现，原件保留）

第一固定版554d87823的28-job suite实际68749/0、1135 PNG，source_unchanged=true；macOS导出/probe24/0、startup26/0、walk49/0、R9g12意图118/0及Windows交叉导出均完成。但追加A01身份核对为12/3 FAIL：1280/100日夜与1920/100夜间出现离线1秒、收入窗口5/5/4秒，虽world_t10，不能当纯在线10秒图。原suite/raw/hash保留于suite-r3r9g11，补审计r9g11/suite-a01-identity-audit.json，不修改为PASS。

隔离诊断直接记录真实root.focus_entered：红样本在frame0无焦点时开始夹具，frame7窗口获得焦点，99/3（首例last_report、窗口n、total三项失败）；先等真实窗口连续12帧有焦点、在任何Session创建前开始夹具后，四个新进程（两尺寸×昼夜，各100/125/150）均100/0。诊断override特意移除基类resume_hint=false，不合成通知、不清恢复提示。其结论限于新采集启动条件，不能倒推原A3 OS事件。

已正式修复截图测试并提交 **95fbad8f8618e8faf484a84250953a2674208abe**：仅ui_r3_s1_runner.gd新增启动前置条件与A01四项身份断言，删除原hint清除。src/assets/content/scenes/导出配置与554d87823逐字节相同，契约0diff。四组冷启动诊断保留于r9g11/identity-*，汇总r9g11-capture2/capture-diagnostic-summary.json。

新固定定向2059/32、土地328/0、clear453/0；新增数来自真实窗口前置条件，没有放宽原断言。完整28-job suite、新图、新包及串行Windows交叉导出正在接续，输出r9g11-capture2及suite-r3r9g11-capture2。第一候选release/2026-11-05_ui_r9g11_candidate保留；新的候选另出release/2026-11-05_ui_r9g11-capture2_candidate，不覆盖旧证据。最终结果与GUI释放待本轮实际结束记录。

## 最终部分交付 2026-11-06T00:19:55.419928+08:00

最终SHA **95fbad8f8618e8faf484a84250953a2674208abe**（产品源码与554d87823相同，后者是UI修正提交）。28-job完整suite **68781/0**，1135张新PNG，source_unchanged=true；2452个tracked输入与提交逐字节一致，额外28个仅旧引擎.gd.uid，逐项列出。导入保留2条既有缺根场景分类告警，产品脚本/未解释错误0；隔离editor_settings-4.7.tres不当产品存档，NOFILE原断言通过。

最终定向 **2059/32**（16长名图例+16设备首屏）；土地 **328/0**，完成帧/身份 **453/0**。定向新PNG109张；完整suite的A01 12条件世界t10、n10、总收入12.00、无离线提示和PNG哈希另核 **12/0**。上一轮554d87823的12/3失配及冷启动红99/3原件不改。完整suite绿不覆盖32项未通过设计要求。

macOS universal新导出/烟测exit0；原probe **24/0**，startup **26/0**，walk **49/0**，新包保留R9g12意图 **118/0**。Windows x86_64仅交叉导出exit0，未运行；mac/Windows PCK相同：`c0aef0f74132eb8f48c783c9630064df52c09455129ec34a097b0a80e443d48b`。候选 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-05_ui_r9g11-capture2_candidate`；旧候选保留，均未发布。

所有验证结果与hash：r9g11-capture2/final-summary.json、suite-source-commit-equivalence.json、suite-a01-identity-audit.json、candidate-integrity.json、sealed-manifest.json。FT07动态路径检查数差见ft07-count-difference.json，测试体相同，191必须观察挂载/192登记归档均通过，不据计数变化伪称新增功能。

2026-11-06T00:19:55.419928+08:00 本人完整ps核无Godot/Energy Factory、隔离测试档无writer.lock，GUI已释放，回执r9g11-capture2/gui-released.json。未写完成done标记，任务保留部分review：精确几何请求两项仍需原设计/统筹审定；原A3需独立新图/原生复验。COVER/600 fallback/经济/content/占地/存档不变，0契约diff，无push/PR/merge/发布。此前审批等待不是引擎运行时间；第一流水线21:22:29–21:53:53，第一Windows23:34:05–23:34:11，新流水线实际起止见pipeline-status及各process/exit。
