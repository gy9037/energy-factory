# FT-08 D3a2-1a PUB-D：内部失败返回方案（仅文档，未实现／未运行）

开发-Codex（临时执行者）；登记模型 GPT-6.1-Sol xhigh，session `term_0facade5-de10-4e10-928c-00c1d2e35a05`，运行时档位无独立核实字段。本批为统筹要求的只读定位与方案归档；不是实现交付、运行验证或独立验收。

起点 HEAD：`364fddcbecddcc14305d107f80ceaad9a46b59e9`；产品基线：`5d028f5fbbbced786bfcbde5f0026e20ebd4cc79`，本批开始时 tracked clean，`src/formal`／content／project.godot 相对产品基线零 diff。本文件所引源码行号均绑定该起点，不是将来补丁后的行号。报告绝对路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/FT08-Stage-D-D3a2-1a-PUB-D-plan.md`。

**状态：方案交 review；两个默认关闭入口及分开的恢复方向已获统筹确认，具体接口／分层／用例如下，暂未实施。** 最新派工明确本批只提交本文，不改产品／测试，不跑引擎；P3 IR-PUB-02 探针满额省略暂不修。PUB-D 仍为 NOT RUN，PUB 整体保留；N／G／S／readers 的限定通过不替代 PUB-D，也不因本方案而重跑或改变旧结论。

## 1. 依据与直接回答

| 事实源 | 固定身份／用途 |
| --- | --- |
| 研究根 `research/2026-10-19-FT08-stage-d-d3a2-1a-pub-review.md` | 14,264B；SHA256 `f32d6886a0e06fb5182bf0706d17b0e09378dfe210b80100e7a9b608fee38189`；IR-PUB-01 P2、§14.1(c)／R02-PUB 补证边界 |
| 研究根 `research/2026-10-19-FT08-structure-outline-v0.2.1.md` | 80,940B；SHA256 `eea2199b8b96ada6496c3d7eb53e1934199ba7e88d791d686f11b5316fb88084`；§5.2 核心／派生分层、§13.4 唯一 DTO、§8 预算 |
| `FT08-Stage-D-D3a2-plan.md` | 26,502B；SHA256 `ff363ecf77d85b1af799edfc528a9c065e4708ed31c3e58391ffa6f848c3b06e`；PUB-D 原缺口和后续组边界 |
| `FT08-Stage-D-D3a2-1a.md` 与旧 PUB runs | 原 PUB 交付 `0a2a6b572ffce7a4ac767a72c4a77517c28ec64b`；保留正常链／core gap／hold／readers 及全部原失败 |
| 本轮统筹两条指令 | 先只读方案；随后明确两个默认关闭入口方向可接受，查询清故障重读当前封存源、封存故障等下一真实经营步，不读活 world 补历史；仍只落本文 |

**① 现有入口不能直接完成这项证明（静态已核）。** `hold_for_test` 只延迟逐座投影；`fail_core_for_test` 使核心包 invalid 并清窗／建 gap；`enabled_for_test=false` 关闭观测。三者都不能产生“核心包完整，只有封存或查询返回失败，原产品继续处理”的路径。当前没有独立派生失败 Result／非致命屏障可供透明探针直接触发。

**② 建议在原 `InformationProjection` 加两个默认 false 的故障开关及内部 Result，原 `publish`／`Observations.view` 处理失败。** 开关只能令原函数返回失败，不能携带或提供 DTO、状态、金额或样本。封存与查询分开补证；不使用测试子类重写 `observation_view`／`selected` 来直接返回预期值。

**③ 只改派生侧车和相应显示。** 核心 capture／accept 的 n、分类、窗口、publication 及真实经营／保存路径不改。清查询故障从同一最新可信封存表重投影；清封存故障本身不创造数据，下一真实经营步成功封存并正常发布后才恢复。此处是静态可隔离性论证与待测判据，尚无运行通过结论。

## 2. 原产品调用链与消费者（已读源码）

| 固定文件／行 | 当前行为 | 失败缺口／隔离位置 |
| --- | --- | --- |
| `src/formal/session/observations.gd:152–157,160–184` | `_packet` 核现金及对账，`capture_step` 形成核心 41 标量；182 直接 `InfoProjection.freeze` | 派生复制没有显式失败结果；应在核心包已形成后返回独立的封存 Result，绝不能写坏 `p.valid` |
| `observations.gd:233–234` | `seal_batch` 直接 freeze 恢复末步 | 同一封存入口也须接入；不能只改在线182而遗漏恢复侧车 |
| `src/formal/ui/information_projection.gd:28–44` | `freeze` 直接取字段、复制报告中的逐座数组 | 没有 tagged failure 或类型／长度失败返回；不能假称 GDScript 会捕获任意异常 |
| `observations.gd:275–319` | 先发布 core，315–317 写最新核心步并调用 `projection.publish`，318 继续 `_details` | 派生错误必须不进入281的 core gap 分支，不跳过318，不重复 accept |
| `information_projection.gd:47–52` | publish 接收 Dictionary，补来源和 pub 后替换唯一 source；非 hold 时清 selected_cache | 没有失败输入分支。需在这里拒收失败封存，避免把空／部分表当成新 source |
| `observations.gd:345–358` | 依据核心版本先算 derived；349 直接 selected；350 只识别 hold | selected 返回 null 未区分正常无样本与派生失败，可能仍标 valid。需消费内部 Result，原产品决定 stale／unavailable |
| `information_projection.gd:55–106` | 验当前选择；hold 可返回一个旧 DTO；否则从 source 数组直接索引生成实际值 | 没有独立查询失败。正常无选择／没有该样本不应误记为故障；失败也不能替换成伪零值 |
| `src/formal/session/session.gd:320–322` | `observation_view` 仅转发 `observations.view` | 保持二参数与公开根封套，不增加公开方法／参数 |
| `session.gd:922–943,594–610` | capture 在线候选；无需保存时随真实 world 发布，需保存时侧车等成功 `_published` 才 accept | `try_seal` 必须无发布副作用，失败结果随原 `_obs_pending` 等待；不能在 capture 时改变已发布派生状态 |
| `session.gd:779–827`，尤其822 | 恢复批的最终／非最终保存共用 `seal_batch` 调用，再保存候选 | 只有这一个共用 seal_batch 调用点；本方案不改恢复调度／保存，也不借此验完整 REC／V021 |
| `src/formal/ui/information_shell.gd:201–212,257–260,381–401` | 区域／运营读聚合 DTO；设备读带稳定 ID 的 DTO；shell 不做逐座分配 | 保持 shell／输入／经营语义；由 DTO 与原 Text 显示状态，不新增 take |
| `src/formal/ui/information_text.gd:10,68–103,123–139` | COMPLETE 已支持 unavailable；运营显示核心数；设备128–129将所有 null 写作待统计 | 设备 null 失败需要一个最小文案分支，不能用“待统计”掩盖明确 unavailable；保留所有核心数与当前配置 |
| `src/formal/formal_main.gd:134–178,625–627` | 唯一主控推进 frame、take 命令／恢复通知；每次 session change 使信息页 dirty | 不改主控，不让失败读者抢 take。查询故障清除本身无 changed；UI 复取需既有切页／invalidate，不能声称自动刷新已发生 |

现有 `selected` 的 source/config/rates 比较是正常 stale 依据；其 null 路径不是完整错误协议。以上只能证明缺少显式处理，**不据静态直接判定真实可达崩溃或经营缺陷**。

## 3. 受控失败模型与范围

本次模型是两个**显式、非致命的派生阶段不可用返回**，不是资源耗尽／引擎崩溃模拟：

- **SEAL：** 核心数据已捕获，但本次派生封存阶段拒绝提供完整逐座表。真实经营结果、41标量与现金事件保持原值；只在原封存函数入口使 Result 失败，原 publish 处理。
- **PROJECT：** 最新封存表仍可信，针对当前合法选择的本次派生查询拒绝提供新 DTO。原 view 选择可信旧 DTO／不可用；不动当前源，不运行模型补算。

两个开关独立，不叠加 `hold_for_test`、`fail_core_for_test` 或关闭观测。冷／热缓存各测；正常 missing ID／未启用场／尚未经营的 waiting 与显式故障分开。测试只设 bool；不向开关传入 reason、DTO、old sample、expected status 或自选数值。原模块生成失败 Result、原处理层决定公开完整性。

适当的结构校验也走同一失败返回：封存只检查**所复制的派生字段**存在、容器类型可复制；查询检查所访问角色数组类型、所选下标及散热邻接下标边界，避免在已可检测缺项／越界后继续直接索引。不额外复制／重扫全表、不重新验证经营公式。类型校验须接受当前真实报告的 Array／Packed 数组，不能误拒合法报告；精确类型白名单在实施前由固定真实报告记录确定。缺少核心 income／metrics 的坏报告仍不是本故障模型，不通过修改核心报告来造“仅派生”失败。

**不承诺兜底任意 GDScript 错误、内存分配失败、引擎中止或线程故障。** 显式失败入口只能证明所列受控分支；若实现发现需要通用异常捕获、worker、重算模型、Session 改造或新公共字段，超出本最小方案，先报范围。

## 4. 确切拟改文件与内部返回契约（尚未改）

### 4.1 `src/formal/ui/information_projection.gd`

定位28–44／47–52／55–106；保留 current_device、金额精度、角色 values 键、固定价换算及默认成功逻辑。

新增默认状态：`fail_seal_for_test := false`、`fail_project_for_test := false`；生产启动无配置入口、无 argv／JSON／存档／公开 Session setter 连接，默认不触发故障。另有两个固定大小的私有状态：`_seal_error := ""`、`_published_boundary: Dictionary = {}`；不建错误历史／重试队列。现有 `source` 仍至多一份全局封存表，`selected_cache` 仍至多一份完成 DTO。

统一内部 Result 的键固定为 **`{ok: bool, value: Variant, error: String}`**，不是任何公开 DTO；错误码只用于模块处理与证据，不输出第二套公共键／新公开 Reason 码。

| 内部函数 | 返回契约／确切责任 |
| --- | --- |
| 将 static `freeze(w,r,configs,rates_version)` 改为实例 `try_seal(w,r,configs,rates_version) -> Dictionary` | 默认检查可复制输入后执行原28–44复制；成功 `{ok:true,value:完整旧格式sealed,error:""}`；开关或可检测派生输入错误失败 `{ok:false,value:null,error:"SEAL_UNAVAILABLE"或"SEAL_INPUT_INVALID"}`。不改变 source／cache／已发布边界；不保存 w／r 引用，不写 world |
| `publish(seal_result, origin: String, boundary: Dictionary) -> Dictionary` 替换旧47签名 | boundary 私有精确四键 `{epoch,segment_id,publication_id,world_t}`，来自已接受核心边界。成功校验 origin 为 online／recovery、seal.t+1=world_t 等身份，再按原方式补 source／publication_id、替换唯一 source、清 `_seal_error`；非 hold 时依旧清 selected_cache。失败记录当前边界及有限 error、令 source={}，保留至多一个合身份旧 selected_cache；返回 `{ok:false,value:null,error:...}`。拒收不完整封存，不将旧 source 贴上新 pub；failure state 只能由这个原产品分支改变 |
| `selected(cat,eco,w,fid,id,config,rates) -> Dictionary` 改为返回内部 Result | 默认成功 value 是原 DTO 或正常无样本 null；保留原 values／versions。故障入口返回 `{ok:false,value:null,error:"PROJECT_UNAVAILABLE"}`；已发布 seal 失败也返回失败；类型／下标可检测错误返回 `PROJECT_INPUT_INVALID`。正常无选择／无该历史分配的 null 返回 ok=true。失败分支不生成任何期望 DTO，不改 source／核心；成功才更新原 selected_cache |
| 新增 `cached_selected(w,fid,id,boundary) -> Variant` | 仅由原 view 在显式失败时调用；验证当前设备仍存在、field／id／kind 一致，缓存属于同 epoch／segment，返回深拷贝或 null。旧缓存不重标时点／版本／values；测试不能提供缓存内容 |

cache 完成时保留已有 `_field`，并附一个私有 `_trusted` 四键边界（来自生成该 DTO 的 `_published_boundary`）；公开返回须同时去掉这两个私有键。epoch／segment 改变、ID失效／异场／kind不符不得借用旧值。`reset` 与既有 core-gap 新建 projection 继续清源、缓存及故障开关；测试必须记录实际实例，不能以丢失的旧实例开关声称故障仍生效。

`publish` 校验／记录的 pub 是**最新非 command 实绩的 pub**。真实零tick命令会推进根 publication，而不产生新逐座样本；不得强制 `source.publication_id == 根 publication_id`，应核其与 `latest.publication_id` 对应、旧 config/rates 如实 stale。`_published_boundary` 不因只读查询或零tick命令虚增。

为保持默认行为，**不额外保留上一个全局 source，也不将成功 publish 后清 cache 改成无限保留。** warm 查询故障使用同一已完成缓存；成功新 publish 若按原逻辑清掉 cache，再查询失败就 unavailable，这是正确冷态，不能为测试强塞旧 DTO。失败 seal 的 publish 则可保留失败之前那一份已完成 DTO。

### 4.2 `src/formal/session/observations.gd`

- **182、234：** 改调用同一 `projection.try_seal`，结果只放现侧车 `p["sealed"]`／`batch["sealed"]`；这个键仍私有，值改内部 Result。`seal=false` 的逐tick恢复捕获继续不封存，恢复批只在原 `seal_batch` 点封一次；command 不调用 publish，不消费空 sealed。
- **315–319：** 保留 latest 和所有核心更新顺序，在317把 Result、原 source、已接受的四键边界传给原 publish；失败不 return、不 reset／_segment、不改 `p.valid`，318 `_details` 继续一次。publish 的可失败返回只供派生状态／诊断，不作为 Session 业务失败或保存失败。
- **345–358：** 消费 selected Result；成功保留现版本／hold路径；显式失败才调用 `cached_selected`，有可信同选择缓存则原 view 深拷贝并标 stale，没有则 selected_actual=null 且标 unavailable。fallback 的 completeness.last_trusted 用旧缓存四键；旧 sample_t／source／pub／config／rates／values 全保留。根 last_trusted 继续指**核心可信边界**，不能把核心降回旧设备边界。
- 不改 `_packet`／metrics／cash_events／桶／金额计算／事件分类，不重建核心，不清 `gap` 掩盖旧核心断档。查询不调用 accept、capture、frame、commit、Flow／Thermal／预测，也不 take 业务通知。

### 4.3 `src/formal/ui/information_text.gd`

定位123–139，尤其129的 null 文案。只在 `device_projection_status=="unavailable"` 的 null 分支显示“逐座实绩暂不可用；核心账仍按已发布数据展示”；正常无样本仍为“待统计／没有该ID的分配记录”。有旧 DTO 时继续显示其原 sample_t／来源与 stale，再补一句“派生暂不可用，保留上述旧实绩”，不得改写成新T的值。该句依据公开已有完整性分项，不读取私有开关／诊断码。

运营68–103继续显示当前真实核心值，不因为逐座不可用隐藏最近步／窗口／现金；不改价格、经营秒或 G1。默认无故障文案不变。

**预计产品文件仅上述三份。** Session／Main／MapInput／FieldView／InformationShell／WorldStore／Codec／模型／五JSON均不改。若实际 UI 不经既有刷新入口便无法展示，先报告，不擅自增加刷新调度。当前 shell 已有 invalidate，足够安排真实切页重取；不把只改 bool 当成自动 UI 更新。

## 5. 分层和公开状态映射（拟实施判据）

`ok` 继续只反映可信来源／参数可查询；显式派生失败下，合法查询仍 ok=true，核心部分仍完整返回。**不加／删／改公共键、类型、方法参数、values键或状态枚举，不新增公开原因码。** 内部 error 不泄漏，公开 completeness.reasons 维持原 Reason[] 结构；本新增分支无新原因码时为[]，中文状态解释由上节 Text 给出。

| 条件 | 原产品拟返回／必须保留 |
| --- | --- |
| 默认开关 false、所有成功输入 | 原成功值、config/rates stale、waiting、hold、core gap 语义不变；只多内部 Result 包装 |
| 封存失败已接受，或选中设备投影显式失败；有同选择可信旧 DTO | 旧 selected_actual 原值／身份，completeness.status=stale；设备分项 stale；当前 current_config、latest_step 的41核心 metrics、n／cash／根 pub 仍是新发布值 |
| 同上，没有该请求的可信旧 DTO | selected_actual=null，设备分项 unavailable；不能借别的ID／场缓存，不能填0。若是正常新选择尚无历史记录而未命中故障，则仍走 null／waiting，而不是误造错误 |
| 真实非法／已删除／异场选择 | 仍按原 BAD_DEVICE_ID／NOT_FOUND 与 current selected=null，不把别的缓存挂到它，也不让测试错误优先于参数门禁 |
| 请求 selected_id=0 的区域／运营聚合读者 | core 与该页41标量不依赖逐座表；page 分项沿该核心实绩的版本／状态，设备分项可 unavailable；综合状态按本次实际请求显示，不把完整经营账写成缺失。正常无选择仍不是查询故障 |
| 请求合法具体设备且故障命中 | page 分项跟随所需逐座数据的 stale／unavailable；latest_step.completeness 明示此请求不完整；root status 在已有 gap 优先下取该失败状态，core_status 不变。仅在**显式失败分支**调整综合状态，不顺手重写健康的 waiting／recovery／配置失效优先级 |
| core 自身已有 gap、或在 recovery | core_status 与原 gap／recovery 语义保留；根 gap 不被派生错误覆盖。设备／页面分项仍分别说明缺失。recovery_complete 只由核心账决定，不能因为派生 seal 失败把它设 false |

`latest_step` 是核心最新步封套；selected_actual 可更旧，自带身份，不能为了同版外观回滚 metrics／根 publication。旧设备值为 stale 与当前核心 valid 可以共存。这正是既定 §13.4 分项语义，不增“shadow DTO”。

## 6. 清故障后的恢复和提交边界

**查询失败：** keep 最新 source 不变。清 `fail_project_for_test` 后下一次真实 observation_view 从这个 source 再执行原 selected 成功路径；不推进经营、不重封存、不追加核心 publication／事件。若失败期间 T2／T3 连续成功封存，清故障后只能使用最终 T3 封存对应的 sample／pub，不能取先前缓存冒充恢复。若当前配置已被真实命令改变，恢复后的 DTO 必须按真实 source config/rates 仍标 stale，不能强求 valid；等下一真实样本才 valid。

**封存失败：** capture 的 Result 失败没有触碰已发布 source；只有真实 accept 后 publish 消费失败，才使该派生源 unavailable／旧 DTO stale。清 `fail_seal_for_test` 本身不恢复丢失的逐座表，不读取 last_step／world.last_report／活 world 去重造历史。直到下一真实经营步（或原恢复批末步）成功 try_seal，且该步经过原发布边界，替换为最新 source，才可重投影。只做零tick命令不能补出丢失样本。

**有保存要求的候选：** Result 留在 `_obs_pending`，不得在 save 未成功时提前改变已发布派生状态；retry 仍消费原候选侧车一次，不重新 seal／重新扣费。清开关不能把已经失败的 pending 封存包改成成功包。这里只保留正确边界并列为有限用例，不宣称完成 V021 W/R/N/D 全矩阵；不修改任何保存代码。

**生命周期：** reset／成功新轮／接管后新 epoch 与已有 core-gap 新 projection 不能遗留旧缓存／旧故障。故障注入只对记录的当前实例生效；状态不进存档、重启不恢复错误开关。此处不借方案宣布 LIFE／REC 全组已测。

## 7. 测试 oracle 与有限实施切分（全部待运行）

拟新增 `tests/formal/ft08_pub_d_runner.gd`，复用现 PUB 的合法 seed／真实双钟 boot／Session／Commands／真实帧及透明 RecordingSession；加入独立 Python 整数参考。新 driver／新 run 固定实施后的源／测试 SHA，无 overlay，串行 job，先 parse 再业务；本批文档不创建这些文件、不运行它们。

参考八台 seed 的手工整数基线：首步售电 `18000mE × 50mC = 900000µC`、科研 `6000mE × 100 = 600000µRP`；第二同配置步累计 `1800000µC`／`1200000µRP`；真实 build C1 扣 `50000000µC`。oracle 只读固定JSON并用独立整数计算；不得调用产品 projection／金额累计器生成期望，也不得把 UI DTO 当自己的数值 oracle。具体世界前后、原命令返回与 core packet 均留原件，验证其与独立期望对应。

| 子例／真实路径 | 核心与派生判据／负控 |
| --- | --- |
| D-S0 冷封存失败 | 开 seal 开关后做真实首步；packet.valid=true、真实world到T1、n1／售电900000／RP600000，pub恰增1，现金／明细正常；无旧DTO则 unavailable，而非等待或伪0。清开关立即读仍不可用；真实第二步后 sample_t=1／n2／核心累计正确、valid |
| D-S1 热封存失败 | 真实首步并读取G1取得 sample0／pub1／life599000；只开 seal 故障，真实T2／T3发布，中间真实 build C1；core n／每个pub／open与桶按实际时序完整，费用只一次。原产品保留旧 sample0／源版本／全部 values、stale；source 不是旧全表重标新pub。清故障后零tick读不假恢复；真实下一步成功后仅最新 sample及 config 恢复 |
| D-P0 冷查询失败 | 正常封存首步但尚未生成完成的设备缓存，只开 project；source hash／身份不变，合法设备读 unavailable，core正常。清开关后同一 pub／同一封存源立即生成有效真实DTO，n／事件／seq不变 |
| D-P1 热查询与连续替换 | 同一已完成选择先读 valid，再开 project，原 view 从自己的缓存返回 stale 原值；随后连续真实经营并在每次新 source 下查询失败，成功publish按原逻辑清cache则 unavailable，不伪造保留。清开关只用最终 source.t／pub，旧sample不得回流；故障期间真实命令和核心账完整 |
| D-ID 身份／正常空值负控 | 同ID同场旧DTO才可 fallback；换有效ID／换场／删除／新epoch分别不串值，非法参数仍原拒绝。无故障的 selected_id0／未有样本 waiting 对照，不能将正常 null 计成触发故障。记录不同请求各自的分项状态与精确DTO键集 |
| D-R 读者／Main／通知 | 至少一个 seal 分支和一个 project 分支各挂两非消费读者与真实Main；真实submit，若用queued必须合法多帧job并记录真实queue_id／accepted_root_id，自然drain。core／命令结果到Main一次，读者不take，不置hint／result；开关只改变派生返回，不能阻断真实通知。真实恢复结果卡若复用则只读已提交聚合，不用卡片替代失败证据 |
| D-B 边界有限用例 | 对有实际保存要求的一步，记录 capture Result、未提交侧车、published前后；故障Result不提前发布，真实retry后core仅接纳一次。该子例不扩称完整保存故障矩阵；无透明有限入口则明确未验，先报，不能伪造成功 |
| D-DEFAULT 默认及失败守卫 | 开关默认false，健康实例的指定core／公开DTO与原基线按字段对比（epoch等随机身份对应归一化，不删业务值）；独立内部单元负例只给缺派生槽／错下标，真实原函数返回失败。它们是 guard 负控，不能当作真实Session失败主证据 |

每个主例必须同时记录：开关关闭前、故障命中、故障期间真实发布／命令、清开关未推进读、恢复后读；不能只提供最后一张 stale 截图。至少核故障点 Result 的 ok=false／value=null 与真实原脚本绑定，证明不是测试覆写完整 DTO。主证据通过真实 public observation_view，不能只测内部 helper。

数值判据包含：七scope signed分类独立对账、cash明细身份无重复、n／global_n及实际区间、核心pub与原事件serial、latest核心metrics／当前余额／RP、新旧sample_t／pub／config／rates／原values、完整性分项和last_trusted。查询前后 world／seq／core快照不变；允许原受限选中缓存／计时采样变化，不把它们当业务写入。

## 8. 证据清单与测试兼容边界

将来实施阶段至少新增以下归档，**现阶段未生成／未执行**：

1. 新 run README、fixed-input／source-bindings、完整argv、引擎／守卫／新runner／driver／独立oracle SHA；双钟boot与合法World校验、HOME／默认档保护及每次运行前后EF-P5-TEST互斥记录。
2. 每例原 capture包／seal Result／publish返回／selected失败 Result及默认关闭对照；epoch／segment／source边界／原缓存边界；日志限额与是否截断明确，不能用静默跳过证明完整。
3. 真实命令前后world、返回／nonce／queue身份、原step、每个核心pub及独立整数重算；两个读者读取与Main唯一消费的顺序记录。
4. 真实设备页的 unavailable／stale／恢复三状态图及页面正文、source_t／pub／版本；聚合运营页仍可读核心的记录。查询清开关后通过既有真实切页或 invalidate 重取并截图，不篡改label；封存恢复必须等真实新步。截图不是数值唯一证据，不扩称12档／native／真人。
5. 原 observer 最终硬门：真实Session脚本绑定、health、exit配对、overflow、trace owner／原super；任一缺失为NOT PASS。预先界定探针记录数低于现上限，全部必要阶段逐项核对。P3满额修复不混入本批；不可用截断日志装作完整证明。
6. 新 raw结果／失败stderr／final与每文件hash索引；独立归档审计比对公开键精确集合、深拷贝不可反写、源/故障Result对应关系、数值与旧证据hash。全部实际失败留原 run，不覆盖旧PUB／CASH证据。
7. 文件级diff与五JSON／schema／WorldStore／经营模型零diff清单；新增状态空间上限、source与cache数量，实际JSON量计量。D3b完整A/B/C／512KiB／16MiB／64MiB／8ms同域仍单列待测，不能仅因seam小就判性能通过。

现 PUB-S `tests/formal/ft08_d3a2_pub_runner.gd:177` **精确断言projection仅三个属性**；采用新私有状态后这一结构断言必然需要定点更新。后续实现若获派工，须将允许的固定新属性逐项列出，继续核“一张source＋一份selected_cache＋固定大小诊断”，而非删除内存守卫或把任意属性都放行。旧脚本和旧run身份不改写；新源新run对照。此项是已知测试兼容改动，不能等运行FAIL后不说明就消错。

`ft08_pub_observations_probe.gd:9–19`透明复制原全部状态并核同一projection；新故障开关必须在adopt后对当前原模块设定，原super仍只调用一次。Main探针 IR-PUB-02 本批不修；不得扩大记录上限或删日志来绕过。

## 9. “不改”逐项核对及默认 no-op 证明方式

| 边界 | 只读所见／拟保持 | 实施后必须交的验证 |
| --- | --- | --- |
| 经营与价格 | 所有新失败发生在观测派生复制／读取；不向Commands／OperatingStep／Flow／Thermal／Tech传故障，不改JSON、时钟或运行预算 | 源diff零；默认／故障组真实world、原step与独立整数账符合相同经营期望；测试不伪造job／queue／模型返回 |
| 保存与schema | Session保留原_pending／accept时序；`WorldStore.commit`（`src/formal/save/world_store.gd:328–408`）只用Codec.envelope_bytes(cand)，不序列化projection或内部Result | Session／Store／Codec／worldschema零diff；合法保存boot；Result／私有开关不出现在generation payload；保存写次数不因只读／派生故障增加 |
| 公共DTO／10公开方法 | 只将内部调用改Result，Session.observation_view二参数及§13.4所有根／子项键、类型、role values、整数串与既有状态枚举保留；不新增公开error码／字段／方法 | 递归键集／类型／默认成功值对照；故障只改变既定完整性与真实旧DTO/null的可用性。允许旧source自身版本，不强制根pub同版 |
| 五JSON／经营规则 | 不需要内容变更；仅三个观测/显示文件候选 | 五JSON SHA与baseline逐项相同，schema／规则文件零diff |
| 默认开关 | 两bool初始化false；无外部入口；try_seal/selected走原成功算法。新状态不持有活world／rawreport | 健康对照及默认构造断言、启动/重置后false、真实原函数绑定；不能以“注释说test-only”代替运行证据 |
| 恢复与有界性 | 查询重用最新source；seal清故障后等真实新seal；无历史表／后台重算／自动重试 | 连续多pub及清故障前后读；固定source/cache数量与错误状态长度；无跨epoch／跨选择复用 |
| 当前批实际改动 | **仅新增本文**；没有任何产品/测试修改、没有引擎／parser／game运行 | 文档提交路径清单及提交后tracked状态；旧证据不改。本表右列其余项目均是计划，不写PASS |

## 10. 选项、风险与交接

**选项A：复用现有hold／core fail——不能闭合，排除。** 这些证明滞后／核心缺口，不是本合同故障。脚本报错中止、测试直接清source、替身返回预期DTO同样排除。

**选项B：本方案两个默认关闭返回入口＋原publish/view分层——推荐，方向已确认，尚未实施。** 预计三份最小产品文件、新失败runner/oracle及必要的旧属性结构断言适配；不动业务与保存。实施前固定上述内部Result与状态表；封存／查询分别出主证据，不用N/G/S/readers抵替。

**选项C：通用异常隔离／新异步投影服务——本批不选。** 超出已确认显式失败模型，会引入调度、内存和更大合同面，当前没有证据要求。

仍需实现时验证的风险：派生输入类型校验误拒Packed数组；新状态下的请求身份与正常waiting优先级；warm缓存去除私有键／last_trusted来源；清查询故障无Session.changed时UI需真实重取；新增分支耗时及受限DTO空间；原PUB-S属性断言适配。均不能据文档宣称已解决。严禁把seal丢失样本从活world补造，也不能在清故障时直接塞回旧DTO充当最新恢复。

本次交付为**仅方案文档提交／交review通知，无需回复**；实际产品／测试seam及新run等待统筹后续明确派工。本批未补写已通过、未改变PUB-D NOT RUN，未验收或关闭Stage D／FT-08／M2；REC／LIFE／READ／V021全组／D3b／D4未启动，P3探针不修，不出M2包／PR／push／合并。
