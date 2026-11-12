# R9g9 诊断层静态独立预审

**状态：review，仅有界预审，不作最终诊断或验收。** 主文件差异确为增加观测语句，未发现删除或改写原业务语句；但当前启动身份、跨轮事件归属和关键日志仍须补证。已有trace不能证明已执行原生首击，更不能闭合A3失败或认定根因。

## 1. 接受、参与关系与冻结边界

本人 `/root/release_gate_audit`，实际thread `01a1a6c2-1b63-7810-80a4-d2f6fa780bb1`，自身rollout已核 `gpt-6-astra/high`。未参与R9g9诊断实现、产品实现或原A3审查；曾静态审查相关发布/字体/原capture证据，不称盲审。[接受回执](2026-11-05-r9g9-diagnostic-static-prereview-acceptance.json)。

在原执行者仍持有GUI期间读取 `native-first-click-r9g9`，保存诊断源、diff、launch、native-events和trace的**当前字节快照，未sealed**。快照时间、原路径、hash/bytes/mtime见 [snapshot-manifest.json](2026-11-05-r9g9-diagnostic-static-prereview-evidence/snapshot-manifest.json)。trace快照577行，范围UTC `02:09:04.762970–02:18:32.087220`；此后继续运行的记录不在本结论范围。未操作引擎/GUI/浏览器，没有改诊断、产品或A3文件。

## 2. 改动及启动身份核对

固定源 `9965ab3f0f3a61b4eb07b847989839e6e0b6dd6b` 的 `formal_main.gd` SHA256 `5ab283aed54462a7540cd43d7ea4e73830ef3611f638e7f3d887c466b72414be`；诊断副本 `4bf01af5335ccf34db4d648ba39fe9098d5f025a4b5f03c337dbfa016866c1f4`。二者与diag-source相符。本人重新生成unified diff，与 `diag-layer.diff` 字节一致，删除行0；新增点为frame前hint、通知、session前/非ready后、choose_kind、mouse_button、h_build及追加文件日志函数。[独立核对](2026-11-05-r9g9-diagnostic-static-prereview-evidence/static-checks.json)。

这支持“**复制主文件中只加日志、未见业务数据写入**”的有限结论，不证明完全无观察干扰：每条记录同步打开/序列化/写盘/关闭，运行时长与调度会变化；FileAccess打开结果未检查，日志写入失败是否影响诊断运行尚未验证。不能用加日志后的单轮成功证明原路径无故障。

`diag-runner.gd` 新建SceneTree并直接加载绝对路径诊断脚本、`.new()`、`root.add_child(fm)`，不是通过原 `formal_main.tscn` 主场景实例化。原场景还声明FormalMain名称、anchors/grow属性；主脚本 `_build_ui():909` 本身会设full-rect，但这不能证明启动时序/窗口获得焦点与正式app等价。此差异应登记为诊断启动层，不归类为产品修复或已证明原因。

实际字节身份分别重算如下：

| 对象 | SHA256 | 结论 |
|---|---|---|
| `P/.tools/godot-macos/Godot.app/Contents/MacOS/Godot` | `c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf` | diag-native2实际argv[0]；351312912字节；stdout为4.7.2.stable.official.ed1daf0bf |
| R9g6候选 `Energy Factory Formal Test.pck` | `f31fb0bb0f6de8b801e8159bbb6b9a6760d1abef9ffba8c366137392675388b5` | 与固定候选PCK身份一致；275567756字节，argv通过--main-pack引用 |
| R9g6正式app可执行文件 | `904e399cb413f75e517f95171b69affe7e297acfd97afb68040e6416f8294cdc` | native-fixed2实际exe；170963648字节；不是diag-native2所执行的二进制 |

**PREREVIEW-ID-01：** diag-native2 launch的 `exe_sha256`仍是正式exe hash，不能作为实际Godot身份。统筹已静态附记该问题。保留原launch，交付增加补充manifest，分别记录actual_engine、candidate_executable_reference、PCK、诊断main/runner/source版本、argv、PID、save/home和加载时间；不要覆盖历史字段掩盖失配。

当前absolute脚本路径可在运行中被修改；本次读取hash只能证明读取时版本，不能单独证明PID94539加载时字节。交付须将启动时源hash与实际加载版本关联，保留v1失败尝试，不把后来修正的diag-source回填为旧轮已加载。

## 3. 当前trace能证明什么、缺什么

[trace-summary.json](2026-11-05-r9g9-diagnostic-static-prereview-evidence/trace-summary.json)：572次session_changed_before_ui、2次session_nonready_ui_cancelled、2次notification、1次before_frame_resume_hint。**mouse_button、choose_kind、h_build均为0**；设备始终0，金币始终2000，world_t从0至567。这只证明诊断引擎及日志在推进，不证明CUA鼠标任务已返回或首击在运行。

**PREREVIEW-LOG-01：事件名不等于已发生取消。** `_on_session()`中只要非ready就写 `session_nonready_ui_cancelled`，即使输入不是BUILD。快照两次都是IDLE状态，不能写成“两次BUILD被取消”。应保存进入分支前后input.st/build_kind及实际执行 `end_build`/focus_lost 的条件，明确未发生转移；不改取消行为来配合日志。

**PREREVIEW-LOG-02：revision不足以标识发布/保存版本。** `_diag`读取 `world.get("revision",-1)`，577行全部−1；不能拿它关联保存序号或DTO发布。需分别记录真实world.seq、last_saved_seq、观察DTO的实际版本标识（若有），以及每条记录的run_id/PID/本地序号。trace当前没有run_id/PID、加载源hash或窗口身份，依靠外部目录对应，交付时必须绑定。

**PREREVIEW-OBS-01：恢复触发仍不能排他地区分。** 固定 `session.gd:1023–1035` 可由resume_hint、单调时间回退、长帧、wall/mono偏移进入恢复；现日志只在hint为true时记frame前事件，没有同一决策点的dm/dw、前后clock/anchor和触发判据。`notification`发生在主代码设hint之前，因此其resume_hint=false不等于本次通知没有触发作用。只看后续recovering或最后一份last_report无法区别这些分支，也不能排除日志/调度延迟。

最小补证应在诊断层记录触发判断实际输入及命中的条件、原state→新state、catchup/job ID/目标、保存结果/seq，不改系统阈值、不强制清hint、不跳过恢复。启动时recovering本身是既有流程；不把它自动称为故障。

**PREREVIEW-OBS-02：输入路由和提交结果不完整。** 当前main `_input`的mouse_button只表示主树看到了按钮事件，不说明FieldView收到、MapInput接受、有效格/窗口坐标一致或被GUI/modal拦截。choose_kind和h_build都只在调用前记录，h_build之后submit成功/拒绝/queued及失败原因未记；缺原生点击前后预览/旋转/有效位置、焦点控件/hover控件/active modal、地图局部位置和实际提交结果。

交付前最小要求是使同一次原生点击可串起“工具动作时间→窗口/PID及坐标系→事件进入/被消费位置→MapInput状态→建造提交或未到达原因→保存/最终世界”。不要求另做新输入系统，也不能注入合成事件冒充原生。正式原生失败与诊断层结果分账，原唯一执行者补观测；原A3后续独立复验。

## 4. 原生轮次归属与图片命名

**PREREVIEW-PROV-01：native-fixed目录同时承载第一轮无效启动和第二轮有效输入。** `native-fixed/launch.json`对应PID81971/10:04:41，events中10:05:38确认期待PID已不存在、getApp另起82732且无隔离argv；该轮无游戏点击，不能计首击FAIL或PASS。10:05:40.853记录82732 native-close，但没有凭此建立完整进程退出/焦点链。

events从10:06:15.914的confirmed-launch起属于**第二轮PID85645**，应关联 `native-fixed2/launch.json`（10:05:57.305982）、native-fixed2/save/home和10:07:03.892833 exit0。第二轮events声明10:07:02首击built/1640，此预审不代替看图判定；该成功样本不抵销A3原失败。

第二轮图片实际仍落 `native-fixed/`：当前00/01/02/03的mtime分别为10:06:18.513、10:06:29.689、10:06:40.493、10:06:50.898，与第二轮截图事件相符。完整路径/hash见 [image-inventory](2026-11-05-r9g9-diagnostic-static-prereview-evidence/native-fixed-image-inventory.json)。events中第一轮10:05:14也有名为00-initial的截图事件，而目前此目录只有一份该文件；第一轮原图是否另存/已被同名写入替换，当前证据不足，需如实说明，不把现文件认作两轮各一张原始图。

建议追加分段归属manifest，保留原native-events不改：每段run_id/PID/launch/save/home/截图hash/开始结束/有效性/退出证据明确绑定。第二轮缺open-build的input-end，应注明该字段未记录，不能杜撰时间。`diag-native1`则已单独记“diagnostic-not-loaded / no native inputs / no trace”，正确保持无效诊断，不纳入通过样本。

## 5. 统筹潜在干扰记录

已冻结 `logs/coordinator-gui-observation-r9g9-20261105.json` 和pending记录：统筹10:05:41.945读取Orca AX，10:05:47.065点击项目页，依据的是过时10:03无进程检查。记录顺序在82732的native-close事件之后、85645第二轮launch之前。

**该顺序不证明完全无影响，也不证明其造成窗口消失或首击问题。** 未见完整进程退出/系统焦点事件链，不能把工具动作时间视为系统事件完成时间；所有时钟要注明UTC/+08和来源。第一轮期待81971的消失也不能凭这两次晚于已记录异常的操作归因。保留统筹原样时间线和不确定性，交付时按run关联并声明污染/不确定范围，不隐去，也不外推到A3原生09:10失败。

pending记录指10:09:19.862选择诊断Godot的CUA调用未见返回；本次快照无鼠标事件与此相容，但不构成工具永久挂起/审批拒绝的证明。本预审不向该窗口发任何操作，也不要求并行另开引擎。

## 6. 正式交付前的有限补证清单

1. 补actual engine/PCK/诊断层/启动源hash分账及加载身份；冻结正式交付版本，说明当前577行只是运行中快照。
2. 原生两轮、无效diag-native1、diag-native2分别列有效/无效范围；补跨目录图片与事件归属、同名初始图去向及未记录时间。
3. 修正日志解释：IDLE非ready不计BUILD取消，revision−1不作版本；实际状态转移、clock触发判据、输入路由和submit结果足以区分候选原因。
4. 保留原A3失败、原capture恢复链、统筹潜在干扰和无效启动；没有可辨识红例/反例及正式路径独立复验前，根因继续UNKNOWN。诊断运行成功不等于修复、产品验收或发布达标。

以上交原唯一执行者作为诊断交付补证要求，不授权本人改实验/产品。原A3仍负责最终独立运行复验，统筹再终验。无commit/PR/push/merge/发布；本报告交review，无需等待GUI释放。
