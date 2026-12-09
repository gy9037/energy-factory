# R9g8 / R9g9 独立静态交付审查

状态：**review；接受字体隔离测量的有限结论、接受首击机制作为有界返修依据。未批准产品换字，未关闭 A3 原生首击失败，不作发布验收。**

## 身份、接受和版本

本人 `/root/release_gate_audit`，thread `01a1a6c2-1b63-7810-80a4-d2f6fa780bb1`，实际 `gpt-6-astra/high`；本轮自身 rollout 的 `2026-11-05T07:02:41.142Z` turn_context 已核。接受时间 `2026-11-05T07:02:57.999015Z`，见[本人接受回执](2026-11-05-r9g8-r9g9-independent-review-acceptance.json)。曾审 R9d6、R9g7、R9d7 和 R9g9 预审，未参与产品、字体隔离实验或诊断实现，不称盲审。R/P 规则、锁定审查边界沿本接续实际读源执行。

固定产品源码 `9965ab3f0f3a61b4eb07b847989839e6e0b6dd6b`；证据 HEAD 交付为 `f1e1ae231a6a34832267f75011767ae89e5b4b4c`。本审查通过 git show 读取固定源码，不把进行中的工作树当固定版。无 GUI、Godot 或浏览器运行；没有修改产品、原实验或 A3 文件。原唯一执行者和原 A3 的运行责任保持。

读源身份：R9g8 正式报告 SHA256 `038291c21c247e8a99c004b4246121af58a5f742fab9508f8ebf24048ef86425`；R9g9 正式报告 `324a044567cc10169293aecf7dac3f830903880b4371fd6681a2cdec2db4c35c`。独立数值/像素复算见 [recheck.py](2026-11-05-r9g8-r9g9-independent-evidence/recheck.py)、[recheck.json](2026-11-05-r9g8-r9g9-independent-evidence/recheck.json)；原生/重放快照及合同、源码、包身份见 [native-recheck.json](2026-11-05-r9g8-r9g9-independent-evidence/native-recheck.json)。这是既有产物静态审查，不冒称本人重跑引擎。

## R9g8：失轴和 minimum 高度确有改善，仍有失败

已验证：153 项 R9g8 manifest 的字节与 hash 全符；原 R9g7 119 项全符，未被后轮覆盖；full-run-inputs 的 8 个源文件全符。隔离 `main.gd` 为 `75eb2e5e7509f60c1e8675e97b812fc0e2550ae346f3c1f7abaf0dad6961e85e`。原 Noto 字体 `a3041811a78c361b1de50f953c805e0244951c21c5bd412f7232ef0d899af0da`、OFL `1c05c68c34f9708415aada51f17e1b0092d2cea709bf4a94cd38114f9e73d7d9` 未变。本轮没有新增字体授权结论。

源码的新方案是最终一个 FontVariation 直接引用原始字体，同时设置显式 wght 与原有负 spacing；embolden 为 0，无新增 glyph 缩放。原 plain 和 nested tight 保留为负对照。系统 fallback 禁用；861 字符语料的三档 coverage 记录没有缺字，有限于该语料。字体缓存按字号/字重分键；400→600→400 的最后一次 400 复用同 instance/RID、advance 回到195，600为200，后续 fresh lookup 仍为400。没有发现将同一400角色临时改600再改回的共享实例串轴。

每个运行有 **597 控件 + 18 宽度预算记录**。editor 与真实导出 PCK 的597个 ID对应数值和像素 mask 全相同；独立按原 PNG、请求/实际边界和颜色阈值重算，没有与提交分析不符的记录。每轮分账如下，不能写作“597全通过”：

| 方案 | 控件数 | 失轴 | minimum/实际高度超限 | minimum 宽度超限 |
|---|---:|---:|---:|---:|
| plain 负对照 | 196 | 0 | 163 | 1 |
| 原 nested tight 负对照 | 196 | 136 | 0 | 0 |
| 新 single-layer-tight | 205 | 0 | 0 | 2 |

原 R9g7 的264个对应 ID 逐项核回，原93失轴和96高度失败仍成立；新轮样本扩大后的136/163不能冒称旧失败数量被改写。原先 gate 把默认轴100未显式列出当作失轴，其错误结果 `axis-gate.json` 保留；支持轴 `(100,900,100)` 加实际400/600配置、RID及字重像素差异支持后续 checker 修正。新方案60组字重对照 mask 均不同，未靠“600退回100”取得高度通过。

**新方案每轮仍有3条墨迹越框：**

1. `LAY320-single-layer-tight-123,456,789,012.34-amount`：请求162×26，minimum/实际169×26；墨迹向右超6 px。
2. `consumer-LAY24-123,456,789,012.34-amount`：真实24行消费者复现同样向右超6 px。不是仅旧26行假问题。
3. `24-28-w600-single-layer-tight-Button`：minimum/实际高度28合格，但墨迹向下超1 px。此处是通用零 padding Button；真实页面标题映射为 Label，不能直接宣称所有实际标题均发生该 Button 失败，也不能删此负面样本。

真实600预算：普通269、schema压力317、长压力327，最后仍 **327 > 320**。图中金币只是 ColorRect 占位，尚非产品真实图标和最终布局验证。30组相邻新方案行墨迹最小间隙3 px、无重叠；不把正间隙等同已获视觉批准，也不自行发明新的最小间距合同。

本次全部74张 full 图以数值方式扫描、80张含 gate 图的文件身份已核；本人实际目视8张原图：PCK 的18/24 plain、18/24 tight、18/24 single、24/28 single、consumer-buttons36-LAY24、consumer-actual-text single、budgets single，以及 editor 24/28 single。确认新方案100/400/600视觉粗细区分、实际24行与压力外溢。**没有声称80张逐图目视验收。** 像素算法的白/橙阈值和有限 ROI 不穷尽所有低强度抗锯齿、任意符号组合或真实产品容器裁切；minimum通过本来也不代表墨迹/视觉通过。

可交原设计的最小回应：以以上3个固定 ID 和实际消费者映射定界；先确认24/28 Button是否存在真实消费者及其合法 padding/对齐，保留真实 Label 与通用 Button 分账；金额压力仍按完整语义讨论，不能擅缩字、增宽、改锁定行高、舍弃数值或减同屏内容。可交原唯一执行者的是后续获准的隔离验证，不是立即替换产品字体。实际产品主题/尺度/控件树、真实图标、英文、Windows 本机、最终视觉及发布字体门槛仍未过。当前600合法 Regular fallback 保持。

## R9g9：机制成立，原次 OS 触发仍未知

已逐读 replay4/5 的原 source、argv、stdout、exit、result 和存档。两个结果字节一致；各为 exit1 的有意红例，stdout 为 Godot 4.7.2。以固定时钟、1280×720、真实场景实例与同一格(6,6)、点击(479,255)作对照：

| 路径 | 恢复前/后输入 | 点击后的金币 / 设备 | 持久化旁证 |
|---|---|---|---|
| steady | BUILD→BUILD，ready | 1640 / 1台G1 | world-2：seq2、t1，G1位于F01(6,6)，last_report=null |
| 多一次 FOCUS_IN | BUILD→IDLE，最终ready | 2000 / 0台 | world-3：seq3、t1，job1/ticks1/credit1100ms，金币增量0 |

两个 replay 的10份原存档 envelope SHA256 均正确；连同 native-fixed2 的3份共13份均正确。方法调用是 `fm._notification()` 和合成 InputEvent→`fm.view._gui_input()`，不是 OS 点击，也不证明真实系统发生了同样通知。

固定源码链闭合：`formal_main.gd:501–505` 置 resume_hint；`session.gd:1030–1035` 进入 recovering；`_to():233–249` 同步发 changed；`formal_main.gd:2188–2191` 在非ready调用 end_build；`map_input.gd:226–233` 清类型/预览并置IDLE。`field_view.gd:1383–1407` 将合法左键送到 input；`map_input.gd:75–95` 的 IDLE仅选择、BUILD才调用 h_build。`focus_lost():337` 本身不清 BUILD，不能笼统归因地图失焦。

**已有合同支持仅保留 UI 意图的有界修正，没有发现 recovering 必须清 BUILD 的锁定条款：**

- 研究根 `research/2026-10-14-FT01-formal-content-contract-v1.0.0.md` §8.1/行164（FT03登记锁定 hash `c8053d6d9979d04b8c3d24e5eb733b8b69b306002febc12355ffc933e5c52e6c`）要求模式持续，Esc或结束建造退出。
- 产品 `docs/FT-03-kickoff-checklist.md:214–223` 明列 BUILD 模式保持；失焦取消写在 MOVE_PREVIEW/KEY_MOVE，而不是 BUILD。
- 产品 `docs/FT-02-technical-proposal.md:662–664` U-06已接受：恢复期间可查看，改变经营命令一律禁用；`docs/FT05-IR-02-disposition.md:112–114` 继续要求 RECOVERING 拒绝，ONLINE边界排队是另一件事。

因此，现有 `state != ready → end_build` 是实现行为，不自动等于锁定输入语义。建议原唯一执行者仅处理以下范围：

1. 只将既有 BUILD（含PAN返回BUILD）的类型、朝向、锚点及场地/会话身份作为短期 UI 意图保存；恢复期间仍不建造，不缓存/重放点击，不新增经营命令队列，不自动下单。
2. 同会话/同场地/同轮恢复ready后，且未被用户取消或其他明确交互取代，按最新世界重新计算预览、价格和缺失条件。保留意图不意味着落点已合法；真正下一次点击仍走原 Commands 与保存校验。
3. Esc、结束建造、换场地、换会话/新轮、切换不兼容菜单或模态、readonly/halted/bankrupt/锁冲突使暂存意图失效。不得在下一次ready复活用户已取消的动作；不要放宽 MOVE/PAN 等现有取消规则。
4. 不改 Session恢复通知/时钟阈值、经营、content、占地、存档格式、入队策略或 Commands。若实现发现必须改这些，暂停该扩展并交具体合同冲突，不由本报告授权。

独立回归应含：稳态、FOCUS_IN/RESUMED 0秒及1秒、长帧/时钟恢复触发、快选与停顿、同帧及跨帧恢复；恢复中点击不执行也不延后执行；Esc/结束/换场/换菜单/新轮不复活；钱包、占格、科技状态变化重新校验；失败/破产/只读保持拒绝；旋转/锚点和PAN返回正确。保留 replay4/5 的旧源红例及原23首击断言，修后单独存证。原 A3 还须独立对固定新包执行真实前台首击、真实后台返回与窗口/PID/焦点时间线，不以合成成功取代原生。

## 预审补证核对与残余限制

已重读此前[诊断静态预审](2026-11-05-r9g9-diagnostic-static-prereview.md)。这轮接受的是“稳定受控机制”，不是完整原生诊断通过：

| 预审事项 | 本轮实际状态 |
|---|---|
| 实际引擎与正式exe身份混用 | **尚有记录缺口。** replay4/5 launch 的 argv[0] 是Godot，exe_sha256仍写正式exe `904e399c…`；diag-source也未包含完整加载manifest。本人重算Godot为 `c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf`，PCK为 `f31fb0bb0f6de8b801e8159bbb6b9a6760d1abef9ffba8c366137392675388b5`。应追加实际engine/PCK/脚本版本/加载时身份，不改历史错误字段；当前hash不能倒证启动时绝对路径脚本字节。 |
| 两轮 native 归属 | **补充成立。** native-fixed2/native-events-recovered.json 的16事件均能在原combined事件中找到；01/02/03幸存图另行归属。00首屏覆盖两次已有明确承认，不能重建为完整原图。 |
| 默认档误启动 | PID82732与77864已明确分账；未游戏点击不证明启动恢复未写档。未清理/回滚，默认档影响仍未知。不能把执行者helper闭包错误归给A3原失败。 |
| revision、事件命名及输入路由 | 报告不再用 revision=-1证明保存版本，实际存档可核；但原诊断字段和缺事件限制未全面补齐。IDLE的nonready日志仍不能统计为BUILD取消，诊断同步写盘仍可能扰动时序。受控replay补上机制区分，不补足OS原次日志。 |
| 原生FOCUS对照 | diag-native3虽真实选G1，未取得FOCUS_OUT/IN及完整地图点击对照；240秒退出-15。未执行部分不记产品FAIL/PASS。native-fixed2一次成功不抵销A3失败。 |
| 统筹潜在干扰 | 原预审和 `logs/coordinator-gui-observation-r9g9-20261105.json` 仍保留10:05:41/47记录；本轮正式报告未重新详述此限制。其顺序在82732 close记录后、85645 launch前，完整进程退出/OS焦点仍不足，既不定责也不证明完全无影响。 |

A3输入登记8项 hash本轮均仍匹配，包括三张原图、events/launch与原失败存档。原生约9.5秒延迟首击成功只算一份样本；diag-native1脚本未加载、replay1 null、replay2/3布局/坐标错误均保留且不作为产品负例。CUA长等待10144.3秒和后续423.8秒没有被追认为持续有效巡查或首击运行。

交接：原统筹可按以上合同依据准备 UI 意图返修；字体3处失败及压力交原设计有限回应，原唯一执行者按授权验证。本人无 commit/PR/push/merge/发布。原 A3独立运行复验与统筹终验仍必须完成；所有未核发布门槛继续开放。
