# R9g12 固定版本独立静态审查

**结论：本次限定静态核查通过，可作为原A3新包独立运行验收的输入；不能关闭首击可靠性或发布门槛。** 固定源码 `ae3d14c86180ef2586cdd3f3061ec32d98e9e8e9`，对照 `9965ab3f0f3a61b4eb07b847989839e6e0b6dd6b`。未发现删弱旧测试、FT07漏跑既有场景或超出已批准UI意图范围的确定实现缺陷。明确发现一处报告计数口径需勘误：实际普通包probe为 **24/0（原23＋焦点前置1）**，不是总数23/0。

本报告交review，供统筹限定复核。原A3仍负责新固定包的完整独立第一验收，随后统筹终验；本人没有运行产品，不代A3签原生、视觉或整体验收。

## 身份、接受与证据范围

本人 `/root/release_gate_audit`，session `01a1a6c2-1b63-7810-80a4-d2f6fa780bb1`；当前自身rollout 2026-11-05T10:19:05.814Z 的turn_context确认模型 **gpt-6-astra/high**。本人接受时间 **2026-11-05T18:19:30.262787+08:00**，见[接受及初次读源hash](2026-11-05-r9g12-independent-static-review-acceptance.json)。曾独立审查机制、字体、性能及设计参考，未参与R9g12产品/测试实现；不是盲审。

已重读R/P规则、PROJECT、协作试点、需求地图、实际任务、FT02/FT03合同及交付报告；补充读源hash见[范围记录](2026-11-05-r9g12-independent-static-review-evidence/scope-and-read-sources.json)。固定源码由 `git show ae3d14c8:<path>` 冻结到本人目录，不把并行R9g11工作树当本轮源。没有改产品、测试、原证据或设计，没有运行引擎/浏览器、输入GUI、push/PR/merge/发布。

证据入口：

- [独立复核程序](2026-11-05-r9g12-independent-static-review-evidence/recheck.py)与[完整文件/源码/计数核对](2026-11-05-r9g12-independent-static-review-evidence/static-recheck.json)。
- [FT07逐断言、事件与观察器复核](2026-11-05-r9g12-independent-static-review-evidence/ft07-recheck.json)。
- [原始日志分类、probe与ZIP补充核对](2026-11-05-r9g12-independent-static-review-evidence/supplement.json)。
- [已读关键raw字节快照](2026-11-05-r9g12-independent-static-review-evidence/snapshot-manifest.json)，包含旧/新FT07原始result、事件、观察器和定向红绿原件，不替换原目录。

## FT07 少25项：差额解释成立，191/192不是单独充分条件

原R9g6 FT07为20,027/0，新R9g12为20,002/0。固定runner与两次runtime runner字节相同；相对9965的tests差异只有新增R9g12 runner，没有修改或删除旧测试。独立将每条 `(id,name)` 中动态 `/key-数字` 归一化计频，只有 `NAV-confirm-research-150-82` 这五类断言各少5次：baseline无旧job/queue/pending、allowed UI roots、完整中性区间为空、全部business state不变、trace健康。无其他减少，无新增抵消。

实际事件3,321→3,316，仅同一case从26→21步；差额恰为5个无Shift/echo的Tab，允许与实际业务roots均为空。旧路径进入研究页后出现 `page/devices → none → page/back → region → operations → research → devices → T1-00`，新路径为 `page/devices → FieldChoice → T1-00`；后续均经T1-01、research/go到真实确认Cancel，再输入R。新记录的该21步全部中性区间为空、前后world hash不变，目标可达/确认可见/地图身份/世界保持等末端断言均保留。**路线长短为什么变化仍未独立定位，不归因为优化或本UI修复。** 旧raw保留，不能回写同一路径。

`_nav_to_control` 固定源码:1577以“当前焦点已到目标”结束，最多256次Tab；每次 `_nav_step`(:1540)生成上述5检查。它没有承诺固定Tab步数，因此这5个额外寻路步骤不是独立业务场景。覆盖另核如下，不能只看gate的ok：

| 证明对象 | 本次独立结果 |
|---|---|
| NAV场景集合 | 两轮均174，集合完全相同：K 8、entry64、page64、confirm32、positive4、guard2，与固定循环结构一致 |
| 输入分支 | 除该case的5个Tab外，各case键值/Shift/echo/允许与实际root频次相同 |
| 阶段结束 | 两轮15个phase顺序与期望完全相同，`every phase ran to its end` 为true |
| mount覆盖 | 192个ID各出现一次，完整0…191；191必需观察器全部绑定真实RecordingSession及RealSession基类 |
| 唯一豁免 | mount16是`e02_calibrations`明确创建的原生RealSession基线，required=false/explicit_default=true；不是漏挂观察器 |
| 健康与trace | 全部健康；mount身份/健康和trace的case、方法、phase、depth、origin结构两轮相同。完整原始字节不相同，不能冒称nonce/动态event ID也相等 |

最终gate(:279)检查已登记mount的归档/健康/绑定，并只要求required>0，**没有硬编码191或全部业务场景期望**；单看191/192无法排除整个分支未登记。本轮结合固定源码、完整phase、174场景及逐断言频次，未发现漏跑分支。结论只覆盖既有FT07矩阵，不自动证明全部OS焦点或任意遍历路径。

## 新118红绿的范围与实现边界

有效最终红为red4 **118/21、exit1**；green3及固定PCK target-pack均 **118/0、exit0**。三轮case/name/expected顺序完全一致，新PCK外置driver与固定提交字节一致（SHA256 `fa6e13183db686d35f6e0efc14b4cbad3e1f11b0bf6bd070770c1bb7d301ee81`）。red4实际argv加载R9g6旧PCK；inputs.json里的工作树两UI hash只是当时工作树记录，不能错称红轮从这些修改后UI加载。green3为隔离源码runtime；target-pack为新固定PCK，所以包内消费者另有绿证据。三轮stdout无脚本错误，red4失败为实际断言，不是环境错误。

red1/red2的111/20受导入/extension环境问题影响，green1脚本错误，不能用作有效红绿；原件已封存。red3旧PCK的111/20与green2的111/0是早期检查点，最终新增7检查没有替换旧111。原R9g9重放/原A3失败及历史负控不由本轮成功注销。

| 授权边界 | 已有证据及限制 |
|---|---|
| 通知/时钟恢复后保持意图 | steady、FOCUS_IN/RESUMED各0/1秒、5.1秒长帧、单调时钟回退、wall偏差共8场景×5检查；真实Main→Session consumer但通知由脚本合成 |
| 恢复中禁操作/不排队 | 重复recovering；鼠标、Enter、R、右方向键；preview为空、build_calls/queue/devices均0、anchor/rot保留；ready不自动下单，新点击才买1次 |
| 显式取消/更换 | Esc、结束、收栏、运营页、布局页、锁定类型、选另类型、换场地、模态层、round/root/session身份、lock共13场景×3；不恢复旧kind、无build提交 |
| 终态 | readonly/halted/bankrupt/blocked各3检查；这是显式状态夹具，不是每种故障的自然到达证明 |
| PAN与朝向 | 中键进入PAN、pan_back=BUILD；恢复后回BUILD且anchor/rot不变，3检查 |
| 最新条件 | 钱包为0、格被占、场地停用各3；G2资格被撤4；新preview拒绝原因存在，下一点击world不变 |
| 真实保存故障 | `store.fault.write=true`经实际C0进入halted，取消意图，retry不复活，4检查；不是只改state替代这一路径 |

FT03:222明确BUILD模式保持而Esc/结束退出；FT02:663要求RECOVERING期间经营命令禁用。新增MapInput暂停只留kind/rot/anchor，隐藏preview并拦截输入；ready由 `h_preview → Commands.build` 重新算缺失原因，下一真实输入经原submit校验。FormalMain保存session实例/root/fid/round上下文，身份变、显式取消、终态或模态/锁冲突取消旧意图。`h_build`新增editable前置，不修改Session阈值、hint、队列、Commands或保存逻辑。没有缓存旧报价/自动重放点击的代码路径。

统筹提出的“ready调用resume_build失败后无条件clear context，下一changed误取消”已核：固定 `editable()`(:2294)仅为session非空且state==ready；`h_can_edit()`直接返回它，不读取tick_job/queue或其他UI状态。`_sync_build_recovery` ready分支调用时条件已成立，调用间无await；`build_paused`只在st==BUILD的pause_build设true，暂停输入不转PAN，显式结束清false。因此正常状态链不存在该疑点的h_can_edit=false条件，不凭假设列缺陷。若未来扩大editable条件，应另补此回归；本版不要求为不可达分支改代码。

**118覆盖了任务列出的主要有界合成分支，不等于全部授权行为已实际运行验收。** 只有1280/day单一测试环境；root/round/session/lock和终态是注入夹具，不能代替真实重开新档、锁冲突接管/平台恢复。没有真实后台FOCUS_OUT→返回的有效链，也未完成A3重复冷启动/停顿/重选的独立新包矩阵。原OS触发仍UNKNOWN。

## 原23断言未删弱，报告总数应改为24

独立对照 `8af91255e` 到固定ae3d的m1_package_probe：原16个断言调用位置全部保留，8设备循环使其实际为23条；新增“窗口获焦点且启动恢复已稳定”1条，普通包raw实际 **24/0**。fail-fast只在明确前置/建造失败后保存并exit失败，不会因略过后续而成功。startup runner再加2条，为26/0；walkthrough为49/0，均核raw全部结果。

应由原执行者/统筹在交接中勘误“probe23/0”为“原23完整保留，实际24/0”，保留已封存报告旧字节或追加勘误，不能悄改旧封存hash。probe注释中“recovery intentionally cancels BUILD”是修复前说明，本版已经过时；可在后续文档性维护中注明旧行为，不能因此删启动门槛或旧断言。此为说明准确性问题，不构成本次测试放弱证据。

## suite、源码、契约与候选链

- **475/475** R9g12 sealed-manifest文件hash一致，报告hash `a28a88b7f1216c46858006b09c95764f4253444550aeff4a68b93e005753af26`匹配封存记录。
- suite28物理job（含import，R3 shots按窗/theme拆分），各exit0，无timeout；逐job exit/result hash与final记录一致。原始检查总数复算 **68,454/0**，相比R9g6 **68,479/0** 唯一差额为FT07。26个有逐条results的job合计67,993条全部ok；spec另461计数、18几何rows、failure_records空，不冒称该文件有461条逐断言日志。
- 独立重新分类28份stdout/stderr：仅import两条已明确分类的缺formal_main.tscn错误，未解释/产品脚本错误0。suite复制器未复制根场景，分类事实保留；固定包导出另有根场景和完整PCK测试，不把suite import当包验证。1135张PNG为文件计数，**本人未逐图目视**，不是视觉验收通过。
- `source_unchanged=true`已重算：2,478个声明runtime文件全部仍匹配源manifest；其中2,450个tracked文件的git blob身份匹配ae3d，另28个原未跟踪`.gd.uid`列明保留。不是将“HEAD相同”替代字节核验，也不是宣称整个工作树无未跟踪文件。复核时P HEAD为ae3d，src/tests/content只见这28 UID未跟踪，不清理它们。
- 对照9965→ae3d只有两UI文件和新增定向runner；列明model/session/save/content及FT01/02/03保护路径diff为0。旧tests没有修改。无经济/content/占地/存档/字体/导出配置变化。
- 导出使用固定commit `git archive`；独立核 **2,221个导出tracked文件** 全匹配ae3d，build manifest与export-result一致。候选 **13/13 checksum**一致；macOS ZIP7文件和Windows ZIP3文件解压字节与候选各文件相同。macOS导出记录universal、smoke/probe退出成功；本静态审查不追加运行或公证结论。
- 两平台PCK同hash：`b50a299e77376229953c05a1c39c2e6829c3648b3e5b0c5b5f2c94d00d2d3c26`；macOS executable `3df8c08ca1f0981f5c7c96889d2f101de143f62838039ac6c63e1acdafe3c9bd`。Windows PE实际machine=0x8664，只是交叉导出，**没有Windows执行通过**。

## 下一步和仍开放项

原A3应锁同一ae3d/PCK/实际executable后，用新隔离档独立验证：选择后停顿首次点击；真实切后台/返回且确有FOCUS_OUT/IN或RESUMED证据；恢复中输入无命令/排队、ready不自动买、下一次新输入仅买一次；Esc/结束/重选不恢复旧意图。绑定PID/argv、输入与焦点时间线及实际存档值，保留失败。若CUA无法产生该链，记录未验证，不把AX返回或“工具completed”当成功，也不改恢复阈值/增加重试掩盖失败。

执行者native-fixed1的25.609秒停顿首击/取消/重选是单轮本人样本，不能代独立验收；diag-native1的1849.2422秒CUA等待和360秒进程边界退出仅取得启动FOCUS_IN，后台返回仍未验证。统筹临时要求本人只读检查连接：`await cua.getState()`一次5.7483秒返回Native pipe startup failed、browser host unavailable，无应用/浏览器列表、无GUI输入。已立即回报，记录在supplement；这是工具通道可用性检查，**不是任何产品原生测试**。

请先处理24/0计数勘误并维持原A3独立复验安排；没有依据要求另派产品实现者或回滚当前有界修正。R9g11继续原唯一执行者处理确定残余。COVER125/150、600字体发布、最终地貌/G1、用户当前SHA、Windows实跑、英文、性能≤3秒、真人首玩、公证等门槛继续开放；本报告不宣布达到上线标准。

本次为限定审查交付通知，无需重复批准已授权静态工作。无commit/PR/push/merge/发布。
