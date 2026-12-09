# R9g9 首次点击诊断检查点 — review / 原次OS触发仍UNKNOWN

实际执行者gpt-6-astra/high（本轮自己的rollout turn_context核实），session01a1a071-9775-7920-99bb-616047351bf3，唯一产品执行者，不自验收。接受09:49:07，固定源码9965ab3f、HEADf1e1ae23，产品未改。

**已确定一条失效机制，未证明A3原次OS触发来源。** 固定PCK实际代码的稳定对照：选择G1后，无恢复通知则同一合法格首次点击建造成功；增加一次FOCUS_IN通知后，session恢复帧将BUILD清为IDLE，同样点击不建造、金币2000，并产生1秒离线记录。两次独立运行replay4/5同结果、exit1，不把红例改为通过。该路径是合成InputEvent/实际UI与Session方法，不冒充原生OS输入。

## 直接证据

证据根 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/native-first-click-r9g9/`。

- A3最终events/launch、三张原图及first-click-failure快照只读，hash在a3-inputs-readonly.json；原图已目视，2000/0设备→重试1640。原失败不改、不关闭，不把旧冷启动/26检查替代本次。
- `native-fixed2`：实际固定候选exe PID85645，完整argv指定全新save，原生鼠标选G1后约9.5秒点击地图，成功1640/1G1，原生关闭exit0。前后两图及建造菜单已保存。只能证明一次延迟首次点击成功，不能抹去A3失败。
- `replay4/result.json`与`replay5/result.json`：同固定PCK，固定wall/mono，1280×720，view.hit_cell实际(6,6)，稳态BUILD→BUILD、1设备/1640；唯一变量增加FOCUS_IN后BUILD→IDLE、0设备/2000，Session最终ready、recovery job1 ticks1/credit1100ms。`replay-focus-path.gd`是可运行的判红闭环，启动命令及exit另在各目录；数据路径真实，输入为合成。
- `diag-native3`：固定引擎+同PCK，外部main复制仅插日志（diag-layer.diff/diag-source.json）。真实鼠标已选G1；Command-Tab及最小化尝试后日志没有FOCUS_OUT/IN，故不称完成明确OS焦点对照。之后CUA读取Finder等待423.8秒，240秒有界运行自行结束exit-15，未完成地图失败/快选对照；3张PNG和trace原样保留。不以未执行判产品失败。

## 因果链与最小修正范围建议（未实施）

固定`src/formal/formal_main.gd:501`在APPLICATION_FOCUS_IN/RESUMED置resume_hint；`session/session.gd:1030`看到hint进入recovering，`_to()`同步发changed；`formal_main.gd:2188`在state!=ready时调用input.end_build；`ui/map_input.gd:226`清空build_kind并置IDLE。后续field_view._gui_input仍接收合法地图点击，但IDLE路径仅选择，不调用h_build。`MapInput.focus_lost():337`自身不清BUILD，不能把原因笼统写成地图失焦。原探针没有这个先选择→恢复→首次点击时序。

这个通知→状态→意图清除的链已由replay4/5实测；A3原运行没有OS焦点日志，因此其是否由焦点返回、长帧、其他恢复触发或观察机制导致，继续UNKNOWN。不把本执行者后续工具问题套到A3原失败上。

建议统筹限定下一返修为**UI建造意图跨瞬时recovering保存/恢复**：类型、朝向、锚点仅在同场地/用户未取消/恢复后仍可建时恢复；恢复中仍不能执行不合法建造，readonly/halted/bankrupt/锁冲突等保持取消，实际下单仍走原Commands重新校验。另一较小条件改法需先核恢复中点击拒绝/排队语义，不能直接把所有非ready都放行。当前任务只交诊断/范围，没有产品补丁。

建议回归：无焦点/通知0秒与1秒/真实后台返回/长帧恢复；选择后停顿与快选；恢复中点击、Esc、换场地、切菜单、钱包变化；只读/保存失败/破产仍禁操作；原23首击断言和红负控完整保留。原生成功不能由合成替代，最终还须A3独立复验。

## 失败与取证限制保留

1. native-fixed首轮启动脚本未守候，预期PID消失；getApp重开无参数默认档PID82732，已立即原生关闭。未进行游戏点击，但启动恢复可能写默认档；未清理/回滚用户档。
2. diag-native1导出release exe忽略--script，没有trace，不能算诊断运行。后用固定Godot+相同PCK加载外部诊断层；不把它叫原封未诊断包。
3. 原CUA helper闭包仍捕获旧app/旧目录，12:58:17截图调用误重开默认产品PID77864。完整事件存在native-fixed/native-events.json；存活的01/02/03图已按时间映射复制到native-fixed2；00-initial被本执行者两次覆盖，不能声称原始本地首屏文件完整保留，早先工具输出仍有图。误启动/默认档影响保留，A3原图未动。修正后所有新调用显式用独立对象/路径，无旧helper。
4. 10:09:19 CUA调用等待10144.3秒，不能追认10:24后的预约为持续原生复验。本人94539空闲诊断经准确kill审批结束exit-15，未知PID疑点经上述自身helper证据解除、原生关闭77864；未冒认用户操作。锁保留，不伪造正常退出。diag-native3增加240秒上限避免再次无限占用。
5. replay1工厂lambda误写导致null，replay2/3控件布局/点击坐标不成立，均保留。replay4/5才有有效稳态正控；没有把夹具错误当产品红例。诊断trace的revision=-1不是实际保存序号，未拿该字段证明保存revision，实际档另保留。

## 状态

本检查点交review：机制已复现、最小修正建议可审；原次OS触发、原生明确焦点失败路径及修复尚未闭合。全部发布门槛保持，无push/PR/merge/发布，无经济/content/占地/存档改动。独立可做的R9g8隔离实验按既定顺序接续，不因原生局限空等。R9g10仍排在R9g8后。

## 补证/独立预审回应（本人实际读取后追加）

已实读独立预审research/2026-11-05-r9g9-diagnostic-static-prereview.md，hash 0c3279759d0a22be7688961fe5b3560dc7c6b23b7b7134dd4c8492cb8d5155c7，非最终验收。launch-identity-supplement.json分开实际argv首项Godot、正式exe参考、PCK与外部脚本当前hash，原launch.exe_sha256误指正式exe字段不覆盖。diag-native2/3启动未冻结加载时脚本字节，现值与独立预审副本一致仍不能倒签为加载时逐字节证明。诊断runner直接new脚本，非原tscn实例化；时序/日志同步I/O的观察干扰保留。

原IDLE非ready日志不能计BUILD取消，revision=-1不能计版本，未完成真实OS触发判据/输入路由/提交结果全链原生补证。replay4/5提供实际BUILD→IDLE和field.hit_cell/实际_gui_input正负控，可证明该受控通知机制；不补写旧trace缺失字段、不代替原生失败链。检查点不是完整诊断done。

统筹GUI观察原记录logs/coordinator-gui-observation-r9g9-20261105.json已实读：10:05:41.945 AX读取、10:05:47.065项目页点击，在82732关闭动作记录之后、85645启动前。工具动作时间不是系统完成时间，影响范围未证；既不能认定造成首击问题，也不能隐去。不得外推到A3原09:10失败。

G6-SCENE-A01DAY另账：本人逐文件重算原day3份/night2份存档hash，匹配独立旁证。day seq2/t4的C0 start_t4→target_t5/credit1000，seq3/t5 last_report ticks1/收入1200000，seq4/t10仍带report；night两份无catchup/last_report。证据a01-original-save-recheck.json。原day不能标纯在线10秒；旧图/raw不改，恢复触发源和与首击关系仍UNKNOWN。没有事后补图追认旧图，也未判为经济错误。该P2留待带真实clock/focus日志的新采集，未闭合。
