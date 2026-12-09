# FT-08 技术提案：区域／运营／研究／设备信息

日期：2026-10-19。版本：**v0.1.2固定稿，交独立定点review；未采用、未实现、无运行验收结论**。作者：开发-Codex（临时执行者）；登记模型/session：GPT-6.1-Sol xhigh / term_0facade5-de10-4e10-928c-00c1d2e35a05，运行时档位无独立核实字段。仅作静态源码／合同核对；不改产品、任务、五JSON、包或旧证据，不跑游戏。无本轮 commit／PR。**本次交付固定后不再原位续写；后续若获派修订另建版本并保留本稿身份。**

建议：独立出售新增单座入口，复用现有交易底座；60秒统计由 Session 在真实发布点推送到有界只读观测层；单座实绩复用真实ID分配数组。**这些是待 PM／独立审确认的接口合同，不能把本稿当开工许可。**

v0.1.1修订历史：按统筹补全派工补齐§5–8，辅助HTML省略；当时同步PM v0.2的显式fid单售、恢复聚合另列及预算目标，**未代PM修改／采用合同**。原v0.1（仅§1–4）SHA256为ba7ec6ad4cdc45b9466daf44df792498d9305a27742c862a57622c22c241084e，PM v0.2原输入引用的是该旧固定稿，不是后来补全稿。§8.5列待审映射。

v0.1.2在[原v0.1.1固定副本](FT08-v02-independent-evidence-20261019/technical-v0.1.1.md)（SHA256 1c7300c1b86c754d20b87de6839e16c1c8335a09a12b3eff6844ed8aac521c01）上定点修订，不重开四页／单售／恢复／遥测方案。输入为[Codex定点复核](2026-10-19-FT08-v02-recheck.md)（SHA256 bd801e0c9252f687b1838077bde4bd2903b53b95e39d6f17356b288b6df5396d）及[DeepSeek复核](2026-10-19-deepseek-ft08-v02-review.md)（SHA256 05217916a98fde16eb816096aed0c24d64d405c9ed0b306f1ab2637c4f70eb98），两者结论均保留；本次只回应R02-PUB、R-API及R1～R3，不改写原复核结论。O08-01／O08-03／C完成边界仍由统筹采用记录明确。

**v0.1.2固定接口权威：** [PM v0.2.1固定稿](2026-10-19-FT08-structure-outline-v0.2.1.md) **80,940B／497行，SHA256 eea2199b8b96ada6496c3d7eb53e1934199ba7e88d791d686f11b5316fb88084**，按[最终handoff §4](2026-10-19-FT08-v021-handoff.md)同步；不沿用此前写入中稿的5bd15f73…119a身份。公开接口的唯一权威为该固定稿§13.1～13.5，发布／预算分别按§5.2／8.2／14.1。本文只记录实现映射及核对索引，不另定公共schema或兼容别名；下文历史PM v0.2输入及hash保留当时事实。变更须回PM合同版本化，该稿仍待独立复核／统筹采用，不是开工许可。

## 1. 输入、固定基线与已确定边界

- 产品根 P=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1。
- 静态核对产品HEAD：**e6b4eb08d65fd101a25024be6bf76e645ed8a76d**，含B1 fix 100f2b8a；读取开始跟踪树干净。本文所有产品行号绑定该HEAD。B1关闭事实取任务表及统筹记录，不由本作者重新验收。
- PM [结构提纲 v0.1](2026-10-19-FT08-structure-outline.md)，SHA256 e0ed4f936fd931f20722cdc0090778cf40c212642865c79873870c5bfcc3f639；FT-01 §9.1、F1方案 §6.2／§8、FT-02 v1.0.2及已采用FT-07 v0.2仍约束实施。
- [用户C＋固定价决定](../decisions/2026-10-19-m2-scope-c-fixed-price.md)，SHA256 bbe24a1257f10659adb605e2ec2334e5c7350e31deec197d59cb35dd06ee6fd6：**FT-08／06／10完成前不出部分M2包**。M2只读现有固定分时价，不实现U-05动态定价、价格编辑或价格—效率关系，不改五JSON。
- A1仅豁免M2前P-5／KL-05-01性能门禁，卡顿事实不变；不授权S2-c／1440预测改造。C2将S10原生／人工未验转FT-11，不在本批补跑。
- 已读[DeepSeek验收预准备](2026-10-19-deepseek-ft08-acceptance-plan.md)的九项设计门；它不是已执行验收。补全时已读[独立提纲评审](2026-10-19-FT08-outline-independent-review.md)，SHA256 7b8faf60bf25cb246dddb1f956e7ace8d595932995ae9915c484cd0778cc6089，原结论保留；本稿提供IR08-01～07的技术回应，不自行宣告闭合。
- 补全对齐[PM合同v0.2](2026-10-19-FT08-structure-outline-v0.2.md)，初读SHA256 dfb08058af1a97e63651fbbc55255af0e47ea2e838f2510133a56322e38f2730；并行补充字段／时点后复读SHA256 67f6c848c43fe94b5d36c2cc686564fbf936bcbc6c09e6096c8902d915fadc62。本文已按后者的41个经营标量＋另14类账及预算更新。该稿同样待独立复核／统筹采用；本文不是另一套并行产品合同。后续PM若再修订，实施前核固定采用版本及差异。
- 旧包source4194d26a不含B1，不能当未来FT-08／M2整合包。本轮不导包。FT-08功能实现中允许定点源验证，用户C限制的是提前出部分M2试玩包。

### 1.1 与提纲相比需纠正的源码事实

| 静态核对结果（已验证） | 设计影响 |
|---|---|
| Session.submit，session/session.gd:226，只有build/move/buy_expansion/research/priority/repair/cancel_repair/gen_on/upgrade/auto_maint/paused；无sell、无enable_field | 出售需本稿新接口；场地启用是FT-06依赖，不能写成现成可调用 |
| model/tech.gd:34只扣RP并追加researched，没有付费启用场地 | 科技解锁资格不等于场地已启用；区域页不能用研究按钮假充启用 |
| Session._online_done:773有不写盘的在线内存发布；_published:461才是保存成功发布 | 采样不能只挂保存成功，也不能只按seq去重 |
| Session._batch_run:638一批最多3600 tick，现只留_batch_step最新一步及批聚合 | 恢复分类账需在批内从真实逐tick增量收集，成功发布前不可见；不造恢复60秒窗 |
| Layout.apply:479回执只留net_C与ID列表，不留购买／退款毛额 | 在实际执行报价尚在内存时捕获毛额；不能从历史回执净额重建毛额 |
| Thermal.share:51只返回每G cooled、每C used，不返回逐边分配矩阵 | 不能把某G总受冷量说成所选C对它的贡献；详见§5 |
| Commands.new_round:297不重置next_device_id，也未清layout_txn_log | 观测epoch必须主动清窗；不能通过扫描旧L日志重新灌入本轮现金历史 |

## 2. 模块边界与建议接口

所有下列新增模块／方法均为**草案，当前不存在**。现有命令仍由Session仲裁；UI不直接写world或调用模型执行交易。

| 拟建／改动位置 | 单一职责／界面 |
|---|---|
| model/single_sale.gd（新） | 以真实设备ID生成“仅卖这一台、其他全保留”的可信意图；调用既有Layout报价，检查单售后置条件，不重写退款公式 |
| session/session.gd（改） | 新单售入口；在在线、保存、重试、恢复发布点协调观测侧车；保留原状态机、队列顺序、容量16和保存协议 |
| session/observations.gd（新） | 最多60个在线有效tick、当前秒现金桶、独立恢复聚合、256条明细和最新单座实绩；只读查询、精确汇总、内存限额 |
| ui/information_projection.gd（新） | 将Catalog／Econ／观测数据投成四页DTO；额定、实绩、当前状态分时点，不重新算Flow／Thermal／恢复 |
| ui/information_shell.gd（新）及四页（新） | 导航／焦点／选择身份；四页只渲染DTO及发出动作意图，设备页内含独立出售确认 |
| formal_main.gd／selection_panel.gd等（改） | 接壳、复用现有单座详情与地图输入。确切文件拆分随接口审定，不全量重写主场景 |
| FT-06模型／Session接口（外部依赖） | 付费场地启用等缺失能力；FT-08接其只读条件与成功事件，不在UI内扣费 |

公开查询入口按PM v0.2.1 §13.2／13.4；以下仅定位签名与根键，不另定类型／失败结构：

~~~gdscript
# 草案。只返回有界、与活world容器分离的展示数据；没有副作用。
Session.observation_view(fid,selected_id=0) -> ObservationView
Session.cash_events(before_cursor=null,limit=32) -> 公共查询结果
~~~

ObservationView根键准确为ok/reasons/epoch/segment_id/publication_id/world_t/checkpoint_t/state/current_config/latest_step/window60/open_cash/recovery_summary/completeness；无current_field／device_actual根级别名。selected_actual只在latest_step内。current_config.selected是当前设备参数，latest_step.selected_actual是其带来源版本实绩，不相互替代。current_config使用config_version／rates_version；completeness含status/reasons/last_trusted/core_status/device_projection_status/page_projection_status，可core=valid而派生=stale。

内部投影到公共DTO的嵌套键对齐索引如下；**类型、null、状态失败值及固定顺序仍只取PM §13.4**，不在技术稿另造schema：

| 公共子项 | 按权威表逐键核对的输出位置 |
| --- | --- |
| current_config | field/field_rev/config_version/rates_version/world_t/coins_uC/rp_uRP/paused/priority/auto_maint/selected |
| latest_step | field/source/publication_id/t_begin/t_end/phase/metrics/selected_actual/completeness；selected_actual自带来源／发布身份的十键见§5.1 |
| window60 | field/n/global_n/t_begin/t_end/totals/by_scope/opening/closing；t_begin/t_end为全局桶区间，只有global_n=0才可空；opening／closing为该区间全局coins_uC/rp_uRP，不伪造本场余额 |
| open_cash | t/by_scope/opening/current；opening／current为全局coins_uC/rp_uRP |
| recovery_summary | episode_id/t_begin/t_end/simulated_ticks/field_ticks/by_scope/opening/closing/committed_t/complete；只含已提交事实，原运行进度仍取Session.progress() |
| completeness | status/reasons/last_trusted/core_status/device_projection_status/page_projection_status；last_trusted为null或epoch/segment_id/publication_id/world_t |

by_scope固定F01～F06/global七键，每键固定12C＋2RP分类、未发生项为规范串"0"；窗口可加总量／恢复分类／完整性来自核心对应发布。仅设备／页面派生可旧，核心状态有效不得因派生失败重置。Query未知场为UNKNOWN_FIELD、非法ID为BAD_DEVICE_ID，跨场／已删选择为NOT_FOUND且selected=null；不跳选另一台。所有返回与活world／I／pending隔离，不可反写。

无可信world时current_config/latest_step/window60/open_cash/recovery_summary均null，根ok=false并有原因；可信且尚无样本时window60/open_cash仍是完整零样本结构、latest_step可null、状态waiting。读取ok=true仅表示可查询，不表示统计完整或通过预算；cash_events空列表仅表示该范围无保留明细。current_config.selected采用PM CurrentDevice的准确键{id,field,kind,level,x,y,rot,status,gen_on,stock_mE,heat_mH,life_ms,repair}，repair为null或{kind,end_t,paid_C}规范化副本，不输出活world整行或嵌套引用，非适用G/S量为null。

cash_events返回键准确为ok/reasons/events/next_cursor/truncated/epoch/segment_id/publication_id。limit为整数1～64，cursor为String或null；明细最新在前、分页严格更早，过期／旧epoch返回CURSOR_EXPIRED及truncated=true，格式错BAD_CURSOR、非法limit为BAD_LIMIT。具体空值／失败完整结构和排序按权威表，不将无样本waiting误作接口错误。

Session拥有观测层，页面不各建一个采样器；查询不排空历史，不调用take_recoveries消费别的视图通知。现有changed只触发刷新通知，**不是逐tick事件总线**。同帧多个发布先全部入观测，再合并UI刷新。

队列字段按已核现源码解释：_enqueue（session.gd:310）在接受排队时返回**queued:正整数**（队列关联ID），此时ok仍为false／reasons含QUEUED；不是queued:true。_qres（:322）最终通知为{id,kind,cmd,result}，其中id与先前queued相同。本文“queue_id”仅指UI内的概念变量，取初始res.queued，之后匹配通知.id；**不声称公共返回已有queue_id键，不要求新增键／第二队列／改日志。** 非消费观测查询不得接管take_command_results，原formal_main继续唯一排空／分发。

导航上下文只存page、Fxx、真实device_id、各场视口／筛选条件，不进世界档。回图恢复原视口；切页／切场不暂停后台场地、不发经营命令、不重置样本。删除选择后清ID，不将其替换为下一行设备。

### 2.1 十个公开方法的核对入口（只索引PM唯一表）

以下签名逐项对应PM §13.2，不新增返回定义；完整键／类型／失败码引用权威表及本稿对应映射。

| 位置参数签名 | 本稿核对位置／成功及失败边界 |
| --- | --- |
| Commands.field_enable_reasons(cat,world,fid) | §8.2；直接Reason[]，不是ok字典，未知场单独UNKNOWN_FIELD |
| Commands.enable_field(cat,world,fid) | §8.2；ok/world/reasons，成功候选、失败原world，输入不变 |
| Session.field_enable_quote(fid) | §8.2；包含ok与所有已知解释数据，未知标量null、Cell[]及count严格配对 |
| Session.submit("enable_field",[fid]) | §8.2；ok/reasons及实际接受排队时的queued:int，不输出候选world |
| Session.sell_quote(fid,device_id) | §3.1；七必有键；资金不足可保留quote／summary，非S库存null |
| Session.sell_issue_nonce(fid,device_id,shown_qk) | §3.1；五必有键，失败nonce=null；不新加资金足额签发门 |
| Session.sell_apply(fid,device_id,nonce,confirmed_qk) | §3.1～3.2；五必有键；失败／排队receipt=null且replayed=false，合法L重放quote=null |
| Session.sell_drop_nonce(nonce) | §3.1；ok/reasons；拒绝取消的QUEUED不等于接受新排队，不添queued键 |
| Session.observation_view(fid,selected_id=0) | §2及§5～6；14根键、可信／无样本／无可信状态分开，未知或外场选择不跳选另一ID |
| Session.cash_events(before_cursor=null,limit=32) | §2及§4.5；八返回键、14键CashEvent、非消费、limit／cursor错误严格按表 |

公共共同规则取PM §13.1：FId／DeviceId／Nonce32／Hash64／Reason及规范Money／Quantity类型不强制转换，不能把字符串数字或bool当ID；selected_id=0只表示未选。必有返回键失败时仍存在，未知可空字段用null而非假0，空集合为[]／固定零分类；模型原因数组保持现结构及顺序。报价ok不代表签发／成交／保存，执行ok含实际成功或明确重放，排队接受仍ok=false。内部局部名world_candidate若存在只能映射为公共world，origin若存在只能映射为公共source；不得对外输出这两个别名或另一套schema。本稿内部侧车不是公开DTO或世界保存格式。

## 3. O08-01：独立出售接口合同草案

### 3.1 推荐方案：单座入口，共用事务底座

**设备页直接提供“出售此台…”及独立确认，不打开或操纵布局弹框。** 底层复用Layout.refund_C／quote／apply及Session既有nonce／原子保存，以避免第二套经济规则、日志格式和重试语义。

四入口的位置参数、必有键、类型／null及错误原因**唯一取PM v0.2.1 §13.2**：sell_quote(fid,device_id)、sell_issue_nonce(fid,device_id,shown_qk)、sell_apply(fid,device_id,nonce,confirmed_qk)、sell_drop_nonce(nonce)。LayoutQuote／LayoutReceipt沿FT-07原结构，不改其持久字段。

对齐核对：sell_quote必有ok/reasons/field/device_id/quote/stock_current_mE/**target_summary**；sell_issue_nonce必有ok/reasons/nonce/quote/target_summary；sell_apply必有ok/reasons/receipt/replayed/quote，仅实际接受排队额外有queued:int；sell_drop_nonce必有ok/reasons。所有表列键始终存在，确不可得的可空字段用null。外层ok表示本次接口无理由拒绝，不能只看嵌套quote.ok点亮成交。失败／排队receipt=null、replayed=false；合法旧L重放quote=null、receipt为原收据深拷贝。drop的QUEUED是旧操作不可撤销，不增加queued键。

报价与签发不是同一操作：sell_quote的外层ok=false可因资金／状态，但签发仍沿原FT-07形状／qk／ready／单I检查，**不新增“必须先资金充足才可签nonce”的门**。签发成功不等于成交，apply遇COINS_SHORT可保留I，需玩家再次显式执行；不自动成交或二次排队。

TargetSummary完整键集按§13.3为field/device_id/kind/display_name/level/anchor/rot/cells/status/gen_on/repair_kind/repair_paid_C/life_ms/heat_mH/stock_snapshot_mE/refund_C/risks/quote_key/snapshot_t。由Session从**同一报价世界与quote**建立：anchor为0起算Cell；cells为真实占格y→x去重；repair_kind为none/normal/thermal，非G不适用字段为null、G未修repair_paid_C=0；热／库存使用适用Quantity规范串，life_ms为适用整数；退款／paid_C为C整数，风险深拷贝原quote.risks。不能在UI按图标／行号重造摘要。

sell_quote只给本次查询快照；**确认框以sell_issue_nonce成功返回quote／target_summary为该nonce冻结基准**，保留snapshot_t／quote_key。之后轮询sell_quote只更新单独实时栏，不替换旧summary／qk。stock_current_mE是每次调用取出的精确mE规范十进制串，非储能null；返回后是值快照，不是自动更新引用。summary.stock_snapshot_mE是签发时快照，实时库存不是其别名。签发失败返回的新摘要只能供查看／再确认，不冒充已绑定nonce；NEEDS_RECONFIRM须结束旧确认、显式再签并换新摘要。

fid显式传入，目标已消失时也不从当前页面猜重放场地。可信意图在Session侧按当前世界建立：本场所有设备的原kind/x/y/rot，**只移除指定ID对应的一条**。复用精确匹配后必须检查：sell=[指定ID]，move=[]，buy=[]，其余均keep；任何不满足直接拒绝，不签nonce。共享layout_apply执行点及队列出队点仍须保留单售前／后置守卫，不能只在UI wrapper预检。用户不能提交任意items、费用或风险对象。

签发时额外保留仅内存的单售绑定nonce→{device_id,field,qk}，并用现有I保存深拷贝意图。执行使用I内冻结意图，**不按执行时当前布局重建意图**。ID／field／qk不符拒绝。建议沿统一layout_apply队列执行，界面按queue_id及nonce认领最终结果；不新增第二条销售队列或改变排队先后。

**对齐PM v0.2的保守取舍（待采用）：** 复用现有qk会同时绑定本场其它设备的布局／风险身份；别的设备若改变相关身份，也可能要求此次单售再确认。普通磨损、非零库存数量、余额增减仍不入qk。本稿不再将target-only sell-qk作为本轮可选方案；未来若要缩减身份，须另审版本及持久化兼容，不得用revision替代。

### 3.2 身份、重放和失败次序

1. 可信世界及参数格式检查沿FT-07；不先按当前目标是否存在拒绝重放。
2. nonce已在L：核field/qk一致，且原回执为仅售该device_id、无移动／新建，才返回原收据replayed=true；任一不符NONCE_CONFLICT。**已经出售的ID不存在也可查询旧收据；不再交易、不发现金事件。**
3. 新执行才查ready、单售I绑定及真实目标；未签发／重开丢失的nonce返回NONCE_UNKNOWN。跨重启仅最近32笔持久收据支持重放，窗口外不猜结果。
4. 在线作业未完：使用原排队策略。排队不是执行；不可用排队前的库存／余额作成交结果，轮到时重新走既有qk／风险／金额校验。
5. NEEDS_RECONFIRM废旧I并展示新报价，由玩家再次显式确认；COINS_SHORT保留确认但不自动成交。库存实时显示与本次报价快照按B1分列，统一精确mE；零↔非零要求再确认，非零→另一非零不要求。
6. 一次候选提交：只移除目标、按执行时寿命退款、丢弃该台执行时库存；保留其它台的全部状态。普通修／热修已付费不退，升级费不退，散热／断链／研究停止风险用原规则。
7. 保存失败：HALTED保留原世界及冻结候选／nonce／回执／观测侧车；retry只重存原载荷，不重报价／再扣费。取消窗口不能撤销已经待保存或已排队的交易。
8. 旧L与layout_pending/I继续共用32笔日志／单未决确认约束。不得新增save字段／新日志版本，除非独立审明确认定此复用不可行并另提合同修订。

对齐PM v0.2新增SINGLE_SALE_MISMATCH（内部单售形状不符）；普通未知目标复用NOT_FOUND。原日志没有origin，旧通用布局收据若恰好同一单售形状，可以合法只读重放，不能声称证明原入口来自单售。公开接口、共享执行守卫、单售绑定生命周期和§3.2重放校验仍须独立复核／采用后实施。

## 4. O08-02：60有效秒与现金事件

### 4.1 一个发布点，一份原始事实

推荐在Session内部产生“观测发布包”，再由只读观测层消费。包只含从**已经完成的真实经营步骤／实际命令结果**压缩出的数据；不挂Tick.step或Flow.route全局探针，因此试修、1440预测、参考对照不会混进历史。

~~~gdscript
# 草案。只驻内存；不能送入WorldStore／world字典。
var packet = {
    "epoch": "...", "segment_id": 1, "round_index": 1, "publication_id": 1,
    "source": "online",           # online | recovery | command
    "t_begin": 10, "t_end": 11,    # tick为[k,k+1)；命令为[t,t]
    "durable": false,             # 内存发布与检查点分开
    "online_bucket": null,        # 普通在线一步的固定总量；恢复不填
    "recovery_totals": null,      # 恢复批固定场别／类别合计；无逐秒尾环
    "cash_totals": {},            # 固定类别合计；非无限逐笔数组
    "cash_detail_tail": [],       # 最多256条压缩明细
    "latest_step": {},            # 仅最新一步压缩投影；不另留全raw报告
}
~~~

| 现有挂接点（基线行号） | 采样／发布规则 |
|---|---|
| _online_done:773，非保存分支world=c、last_step=r之前 | 私有压缩包准备完，随已发布内存一起接受1 tick；标未写入当前检查点。不等15秒存盘 |
| _online_done保存分支、submit:226、layout_apply:399 | 在实际候选／实际报价仍可读时准备侧车；保存成功后才接受；失败冻结侧车，不先记收入／费用 |
| _published:461及retry:515 | 同一成功候选与侧车一次发布。重试沿原侧车，不按当前费率重建；readonly但本次确已成功提交仍记一次 |
| _batch_run:638 | 每个真实完成tick增量压缩场合计／现金到固定分类汇总，保存成功再发布恢复合计；只压缩最后一步供单座投影，不留逐秒尾环或全设备报告历史 |
| _fault:447、_drop_job:754、模型批失败 | 丢弃未发布侧车／私有合计，不回滚已发布样本或命令；可retry的保存失败仍冻结原侧车，未提交步骤不计有效秒 |
| C0／单纯保存／状态通知／重放收据 | 不生成经营秒。无现金变化的保存不生成现金事件；changed多次触发不重复计 |
| start／重开／接管新世界；成功新轮 | 以新epoch清内存窗与事件、从当前余额开账。新轮失败不清；retry成功新轮才清。不从旧L恢复历史 |

“发布包”不是另一份可写世界，UI从不读_job_w／_batch／pending。**R02-PUB：核心账目必须在本次真实业务发布边界完整捕获／接纳或明确进入gap，然后才允许下一业务执行／发布覆盖原来源；不能写成“尽量捕获”。** 不通过改原保存协议或延迟经营提交来满足面板刷新。捕获／校验失败保持真实经营结果，标统计断档／不可用并从本次可信发布余额重建基线，不把0或不完整总量冒充实绩。

#### 4.1.1 核心账与派生投影的唯一先后（R02-PUB）

核心账包括真实区间／phase／启用presence、41个固定经营标量、每场及global的实际C/RP分类、事件身份／发布身份、open_cash闭桶及opening／closing、恢复批分类合计。它们不依赖设备列表或页面投影，不由UI轮询最终last_step补采。

1. **预捕获：** 每步真实报告完成且仍有效时，捕获该步完整有界核心事实；命令在实际费用／报价／paid_C仍可读时捕获。在线内存发布前已捕获；保存路径在commit前冻结核心侧车，恢复在每实际步把核心事实合入固定私有批合计。排队接受／预测不捕获成交。
2. **成功接纳：** 真实业务成功发布时，在同一不可重入发布边界一次接纳核心桶／分类／open_cash或恢复合计及高水位，再发changed／允许下一业务。真实world和核心账要么同版本可对账，要么明确gap；不能先推进多个world再补账。不从changed回调重新执行命令或收集一次。
3. **失败与retry：** 保存失败不接纳；原候选＋完整冻结侧车随pending保留，retry成功仅消费一次。模型失败／discard丢弃未提交私有账；此前已成功命令的open_cash保留。只读但本次已成功提交仍一次接纳，合法旧回执重放不产生新账。
4. **核心捕获失败：** 不阻止／回滚真实业务，不猜费用／补零或留一个等以后重算的报告队列。本次成功发布时记gap原因／缺失边界，并从该可信world的coins_uC／rp_uRP开新segment基线，在线n=0、清未闭合不完整账；旧段只能标历史／断档。保存未成功则gap标记随该候选等待，不在失败时先改已发布观测。恢复内缺账时分类汇总明确不完整，不伪称整episode逐类对账；从最后可信发布边界重建，下一真实事实重新累计。重建不能把余额差分类成售电。
5. **仅派生可分帧：** 设备／页面投影可跨帧，但须有封存、只读且有界的来源版本（必要字段／ID数组，计入暂存预算）；禁止事后再读已被覆盖的last_step或活world来拼历史。最多一份最新派生源／准备任务及一份已完成旧DTO，不是给两份全设备raw报告另开额度；新发布到来时淘汰／替换未完成旧派生任务，不为每次发布排队留全报告。已完成旧DTO可继续带旧publication／source_t／stale显示；最新派生源封存失败仅使对应实绩不可用，不能使已完整接纳核心账变旧或漏项。

同一个Session调用可完成多步或随后接零tick命令；每次均走上述边界，不以“本帧只通知一次”合并掉中间账。观测源封存、精确加减、版本切换及同帧所有派生CPU均计入§7预算；分帧不是留半桶或追加无界工作额度。

### 4.2 身份与去重

- epoch在加载或成功新轮生成，含本地代次；tick键为(epoch,round_index,k)，k为开始t。seq不是tick身份：15秒内多个在线发布共享seq。
- 命令在实际开始执行时分配内存event_serial；排队／点击不分配成交身份。保存失败沿用serial与冻结侧车，重试成功后只消费一次。
- 布局／独立出售同时带receipt.nonce作关联；replayed=true不产生新包。新世界加载只开新窗，不扫描旧收据补现金。
- 不维护无限去重Set：发布高水位、待发布侧车、已消费标志及既有有限收据窗口即可。相同对象重复通知只能重绘；不能多计。序号异常须明确断档，不静默拼接。
- 发布、复制、侧车入账的具体先后及失败退路须独立审；不得让新信号回调写world或影响调度。

### 4.3 统计窗与恢复策略（对齐PM v0.2）

**在线60秒窗与恢复聚合分开；不采用v0.1恢复尾60样本建议。** 全局环最多60个真实完成且发布的在线秒桶；每条包含当时已启用场地。场地n为环中有该场的桶数，0≤n≤60；新启用场地下一真实步前n=0，切页／切场不清。暂停发电但仍实际推进经营秒也算样本，真实0仍是有效样本。

进入恢复冻结旧在线段并标过时，opening取进入恢复时已发布余额（已含先前成功open_cash，不能重复计）。恢复批只累计真实逐步的固定分类合计及最后单座投影，批保存成功累加到一份episode汇总；失败未发布批不加，retry成功一次。恢复结束或破产只开一次新在线segment，n=0、open_cash为空、基线取最后可信世界；下一在线步才n=1，不在每批重清。

分别显示在线起止t／n、恢复起止t／实际时长／来源／完整性。未模拟cap外时间、失败候选、预测、丢弃作业均不计；不能均摊last_report造样本。最近恢复汇总另卡保留至下一episode替换，不消费旧结果通知；当前最近一步来自恢复也明确标来源。现last_report只有净变等聚合，新增分类来自实际执行期间收集，不能从旧报告补猜。

### 4.4 零时长现金命令的边界

**建议用“已完成秒桶＋当前秒即时事件”双区，避免把未过一秒的出售混成稳定秒收益。**

- 闭合桶k覆盖真实步骤[k,k+1)，包含此前已发布、发生在world.t=k的命令事件，以及该步骤的售电、自动维护、救助。成功发布该tick才使n增加。
- 当前world.t=T的命令立即进入open_cash(T)，界面即时可见，但在T步骤未完成前不并入“近n有效秒”均速。它们不会消失；下一tick成功后随桶T进入窗口。
- 0秒时仍可看即时现金事件及余额；不能除以0。多个同t购买／退款／维修逐笔即时更新，未产生经营秒就不编造样本。
- 保留窗口最老桶开始前的opening_balance和最新闭合桶closing_balance；用精确分类和open_cash对账当前余额。满60后按桶整体移出，不从墙钟删除已发生事件。
- 已发布命令后发生tick保存失败，open_cash中已发布命令保留；未发布tick支出继续冻结，不得一并撤销。
- 这套纳入边界已对齐**PM v0.2待采用合同**；不再留“当前秒立即并入均速”的执行分叉。恢复episode另账及重开segment不将旧open_cash重复带入。

### 4.5 现金字段来源与对账

每个已发布现金记录准确使用PM v0.2.1 §13.4的14个公共键{epoch,segment_id,event_serial,publication_id,source,t_begin,t_end,kind,scope,device_id,nonce,amount,unit,**cursor**}。amount为规范有符号十进制串，unit为uC或uRP；source为online/recovery/command，scope为Fxx或global，非单座／非交易的device_id／nonce为null。cursor为随256条环保留的不透明String，不另建无限定位表。**不再使用signed_amount_uC／origin／field-or-global这组旧草稿键。** 每场事实归所属Fxx，真正全局事件归global；global不是六场合计再抄一遍。明细裁剪不能裁掉60秒分类总额，桶内按固定类别聚合，UI显示明细已省略；排序、同一执行多项定位与过期行为按权威表。

kind／unit逐项取PM §6.4／13.4：12个C类为sale_income、repair_normal、repair_thermal、aid_grant、aid_repair、build、upgrade、land、field_enable、layout_buy、layout_refund、single_sale_refund，unit均uC；RP类只有research_gain／research_spend，unit均uRP。收入／补差／退款为非负变动，购置／升级／维修／购地／启用等支出为非正变动；实际Catalog费或paid_C是正数费用时先精确换成负µC再入公共amount／by_scope，不能保正数费用却沿有符号合计。非法类别／单位标统计gap，不自动换单位或另造research别名。

| 类别 | 实际金额来源；不得替代为 |
|---|---|
| sale_income | 真实r.fields[].out.income_uC；按报告phase逐tick收累，不从余额差、末时段价或当前价回算 |
| repair_normal／repair_thermal | 手动成功候选device.repair.paid_C；自动r.auto_repairs中的ID在同一候选的repair.paid_C；维修结束r.repaired不重复收支，不用数量×当前统一费率 |
| aid_grant、aid_repair | grant取r.aid_grant_uC；支出取同候选aid_device的repair.paid_C。分两条，救助不是售电；aid_repair与repair_normal互斥，不遗漏或重复即时付掉的维修费 |
| build／upgrade／land／field_enable | 本次执行时的实际Catalog费及实际from_level／eid／fid；分别在Commands候选准备时冻结。场地启用待FT-06接口；不从后来等级反查旧费 |
| layout_buy、layout_refund／single_sale_refund | Layout.apply返回的**本次实际quote.buy_C／refund_C**；在_save前冻结毛额。持久回执仅net_C，不足以重建二者；不可事后用剩余设备猜退款 |
| research_gain／research_spend | gain取真实out.rp_uRP为正，scope=该场；spend取实际研究费用为负，scope=global；unit=uRP，不放进uC字段，不当金币支出 |
| cancel_repair／开关／移动／重放 | 按原规则没有新增收费；取消不退已付维修费。不能因出现动作便推定有金额 |
| new_round | 成功后另开epoch及余额基线，标新轮重置，不当持续经营收入或支出 |

**公共有符号键的维护后净现金＝sale_income + repair_normal + repair_thermal + aid_repair。** 三个维修类已经是负支出，必须直接相加，不能再减一次；手动、自动、救助即时实际维修只各记一次，aid_grant另列。若文案使用正数费用绝对值，才写“售电收入−普通维修费用绝对值−热维修费用绝对值−救助维修费用绝对值”。金币净变直接相加全部12个C类的有符号值，RP净变直接相加research_gain＋research_spend；余额差只用作独立对账，不作为类别推算源。

固定符号反例（设计期望、未运行）：sale_income="900000" uC且repair_normal="-3000000" uC，其余维修类为"0"，则900000＋(−3000000)=−2100000uC，**0.90C售电＋3C维修的维护后净现金为−2.10C，不能得到＋3.90C**。总量和除n均速都先合有符号整数；不通过显示费用绝对值改写公共账。

现金示例按PM §13.4（设计示意，非运行／新增收费规则）：一步0.90C为sale_income/amount="900000"/unit=uC；实际普通修3C为repair_normal/"-3000000"/uC；实际布局买50C退20C为同执行的layout_buy/"-50000000"及layout_refund/"20000000"两条uC；单售实际退20C仅single_sale_refund/"20000000"/uC；一步0.60RP为research_gain/"600000"/uRP；实际研究花20RP为research_spend/"-20000000"/uRP、scope=global。14键共同封套仍须完整，例中金额不替代实际Catalog／paid_C／quote来源。自动维修／救助归触发其经营步桶，即使候选world.t已为k+1也不挪到open_cash(k+1)。

所有窗口累计（金额、RP、能量等）用精确有符号十进制串加减，绝对值最多64位数字；单tick合法int64不保证60倍或现金命令累计仍装得下int64。不得把累计交给只支持int64的经营Dec.parse。均值保留分子／n，用整数商余格式化；不经float，小正量可标“<最小显示单位”，不显示为0。超64位／非法输入标统计断档并从可信余额开新段，不截断、不回写world、不改经营算术。实际量纲与字段见§6；字节／堆及耗时预算见§7。

## 5. O08-04／IR08-06：单座遥测与散热边量

### 5.1 只投影最近真实报告，按ID关联

**已验证的来源：** Tick.step（model/tick.gd:26）报告t为开始k，真实区间为[k,k+1)，发布世界t=k+1；fields每项为{in,out,heat}。Flow.blank／gather／route（model/flow.gd:50／63／113）给出下表并行数组；Tick._heat（model/tick.gd:131）给出G/C数组。它们已经是实际分配结果，UI无需再执行路由或冷却。

每座内部投影保留必要身份／来源，**公共输出固定为latest_step.selected_actual={device_id,kind,sample_t,source,publication_id,config_version,rates_version,scope,values,completeness}或null**（PM §13.4）；scope=device或field，N合计为field。其来源／发布身份／sample_t可比核心旧，不能冒用latest_step当前封套的身份；不另输出旧草案device_actual／config_generation等公共别名。每座只保最近一次记录，不为每座开60秒数组。先在一次真实发布中按数组自带ID建索引，后续查询按ID取；不得用新列表第i行拼旧报告第i项。报告里的旧ID已删除时不重新绑定新设备，也不把它算进当前设备合计。

| 类别 | 当前额定／状态来源 | 最近真实一步的准确取值；不允许的替代 |
| --- | --- | --- |
| G1–G6 | eco.rates(world.researched).kind[kind][level].power[当前phase]及heat；world设备gen_on/status/repair、场paused | heat.ids→out为该台实际mE，add_mH／cooled_mH／cut_mH／heat_mH、wear_ms／over_ms／life_ms／status同一索引；G6亦可用in.gas_ids→out.gas_out核对。不能把gas_rated当实际调峰或把整场p0给每G |
| C1–C3 | rates.cool及当前真实正交关联ID | heat.c_ids→c_cap/c_used/c_adj；剩余=c_cap−c_used，用**同一报告**容量。当前科技升级后的新容量与旧used分开，不能相减伪造新配置剩余；无逐C→G边量 |
| S1–S3 | 当前world设备.stock_mE，rates.cap/chg/dis，库存精确整数mE | in.s_ids→in.s_stock、out.s_ch/s_dis，同步末库存=旧stock+ch−dis。显示当前库存与样本末库存时分标签；非零变化不改B1 qk |
| U1–U3 | rates.svc，eco.klass及当期市场需求／价 | in.cu_ids[class][i]→out.cu_sold[class][i]；该台收入µC=该台实际mE×in.price_mC[class]。分配后逐台乘，不能用场收入按台数均分；类需求是市场合计，不复制成每U独占需求 |
| R1–R3 | rates.load/eff及当前科技资格 | in.r_ids[i]→out.r_use[i]/r_rp[i]。该台实际科研耗电／RP按自己的效率核验，不将本场rp_uRP复制给每R |
| N1–N4 | 单台rates.thr与eco.stage，当前本场同网段总额定 | **现无逐N分配记录。** 明示“本场网段合计”；前三段实际共用out.b0+out.gas，配电段为out.a，保持现Feedback.network（ui/operating_feedback.gd:69）的合计语义。单台额定与合计实绩分行，不按容量比例编逐座吞吐 |

上述当前额定取Econ.rates（model/econ.gd:291）既有只读缓存；科技倍率按现max规则，不另连乘、不修改缓存。额定是能力而不是产出承诺。无日照、G6待机、手动停机、场暂停、损坏／维修必须按真实状态分别说明。当前已启用但尚无该ID报告为待统计；只有报告实际包含ID且值为0才是实测0。disabled场不借其他场的数据填充。

上述来源到公共selected_actual.values的exact keys按PM §13.4：G为out_mE/add_mH/cut_mH/wear_ms/cooled_mH/over_ms/heat_mH/life_ms/status；C为cap_mH/used_mH/remaining_mH/adjacent_generator_ids；S为stock_before_mE/stock_after_mE/cap_mE/charge_mE/discharge_mE；U为class/delivered_mE/income_uC；R为used_mE/rp_uRP；N为field_stage/field_capacity_mE/field_delivered_mE且scope=field。class为三客户枚举，field_stage为N1～N4；数值规范串、ID／寿命毫秒安全整数等类型仍以权威表为准。source／publication_id／completeness在selected_actual自身，不藏进values另起schema。

派生任务必须核请求fid／selected_id。旧DTO属于旧场或旧设备时，不能仅换标题套到新选择，selected_actual=null并标waiting；同身份旧值才可明确标旧。单最新派生源／准备态共享受限数据，不另保留旧全局逐座表；可留的旧页DTO仍受512KiB上界。

### 5.2 散热只画接触，不虚构边量

Thermal.adjacency返回c_adj[ci]的**G数组下标**，展示前须经同一报告heat.ids[gi]转真实ID；不能把gi直接当设备ID。当前几何关系可用现World.placed_cells／Commands.adjacent_coolers（model/commands.gd:279）按field_rev缓存；历史报告关联使用当步c_adj，二者时点不同不可混用。正交接触、多格边界、多处接触同一对只列一条设备对，斜角不连。

Thermal.share（model/thermal.gd:51）只返回used[每C]及cooled[每G]，没有逐边矩阵。本轮固定口径为：

- C详情：“本台总能力／本步总已分／本步剩余”，附关联G ID；不在每个G子行写本C供给X。
- G详情：“本步来自全部相邻C的受冷合计”，附产热、截断、末热及寿命；不把该合计复制成每条边量。
- 地图高亮／线仅表示真实接触。若列相关G的末热／总受冷，列头明确“该G合计，含其他C”，不将子行再次相加当本C输出。

反例（拟测，**非本轮实测**）：两C能力各3H，两个G冷却前各有2H，两C都邻接两G。各C总used=2H、各G总cooled=2H；展示四条关系，但不能在每条边都标2H（会把4H冷却说成8H）。再构造一C邻两G、两C邻一G以及邻接但used=0，验证关系存在不等于实际给热。只核总量与真实几何，当前产品不提供边量期望。

未来若PM确需边量，另案在原共享算法实际接受分配处记录，只读证明其不改结果／平分顺序并给成本；本轮不改Thermal.share、不在UI重跑它，也不取缓存预测冒充事实。

### 5.3 时点、失效与科研解释

实绩和当前配置分别带版本。建议Session维护**仅内存**配置代次：布局／升级／启用按field_rev，优先、gen_on、paused、repair／cancel、科技成功发布另使相关代次失效。**field_rev不是唯一失效键**：源码Commands.set_priority:141、field_switch:196、repair:238、set_gen_on:267不都会增加它。原世界字段／存档不因此新增；不每帧hash全world。

新报告保留执行时配置身份与phase；命令成功后旧报告可明确标“上次配置／第k秒历史”，或当前栏写待下一真实秒。尤其命令保存会清现last_step，投影若另留旧报告必须标旧，不把保留缓存误说成当前。自动维修／救助在该步末新开维修时，当前设备状态与本步已发生的产电允许不同，分别显示；不得为消除差异而重算本步。同一发布版本可含当前world与带自己source_t的历史记录，不能把未提交候选暴露给UI。

IR08-07同时约束科研解释：显示实际耗电／产RP和售电请求未满足量max(sale_req−sold,0)，不声称前者等于少卖量或损失收入。固定反例为产24E、客户上限5E、科研6E、弃13E：取消科研也最多售5E。页面不得显示“少卖6E／少赚6×当前价”，不新增反事实模拟、价格效率规则或1440预测。

## 6. 四页字段、来源、时点、单位与固定价

### 6.1 共用读取封套

每次DTO包含epoch／segment_id／publication_id、world_t／checkpoint_t／state及completeness。内容元数据另带catalog身份；current_config取已发布world，latest_step带[k,k+1)／phase／online或recovery来源，window60的t_begin/t_end是**全局在线桶区间**、n是所查场样本数、global_n是全局桶数；recovery_summary带独立episode／已提交范围。只有global_n=0时窗口t边界才可null，本场n=0仅标waiting，不清全局区间／opening／closing。例：全局已有60桶[100,160)，刚启用场本场n=0，仍返回global_n=60及t_begin=100／t_end=160、对应全局余额基线；不为它造60个样本或本场账户。此为未来DTO反例，未运行。缺历史、断档、统计仍在准备均明确标记，不能为了让数值同时变化而推进模型。

当前余额／选择／动作状态在下一可绘帧更新；重型列表与统计≤5Hz合并刷新。**核心账不能分帧后补，必须按§4.1.1在下一业务之前完成接纳或gap重建。** 只在派生设备／页面投影尚未完成时，保留上一份完整DTO，附旧publication／source_t／stale／准备中标记；最新核心账及当前余额仍以同次发布为准。UI可展示滞后，账目事实不可滞后等待旧报告；禁止把旧DTO标为新版本、发布半桶、延迟真实提交或放松§7预算。

information_projection内部按区域摘要、指定场运营、科研目录及分页设备组织；**不向二参数observation_view偷偷添加offset／page参数或另造返回格式**，确需新公开方法须回PM版本化。设备列表默认64／最多128行，现金默认32／最多64条；查询只返回展示必要原语和有界邻接，不返回活world引用。多页／顶栏／结果卡不争抢消费性take接口，formal_main继续唯一排空并分发通知，观测由业务点直接收集。

### 6.2 区域与研究页

| 页面／字段 | 权威源及实际字段 | 时点／动作／未知边界 |
| --- | --- | --- |
| 区域身份／六卡 | Catalog.field_order/fields[fid]；Fxx稳定，显示别名按待采用PM v0.2 §10.2统一映射 | catalog静态；别名不改五JSON原名、mask或价格。无额外“进入场地”文字按钮，卡点击／Enter同一路径 |
| 未解锁／可启用／已启用 | fields[fid].unlock、world.researched；world.fields[].enabled；FT-06 field_enable_quote给所有缺科技、最新coins_uC/reasons | 当前已发布世界；科技资格≠enabled。缺接口时标设计依赖，不假装按钮已可用 |
| 启用价／初地 | Catalog.fields.activation_C；mask rows字符0的真实坐标／格数，Catalog加载已核初地 | 固定原价C，quote可读µC余额；执行由FT-06最新校验。F02原价2000C，建议另留1020C基础链是提示，不加资金门槛 |
| 扩建 | Catalog.expansions[eid].cells/unit_C/cost_C/prereqs/tech，world土地购买记录、原expansion_reasons | 当前资格／顺序／资金，净新增格及轮廓；不把bbox总格数、河岩或候选mask算收费地，buy_expansion仍独立命令 |
| 卡片经营／热坏／暂停 | 观测最近场income_uC及其t／phase；当前world设备status计数、field.paused | 实绩与当前状态标时点；恢复中仅展示已发布数。无记录为待统计，不给未启用场造收入 |
| 研究五阶段16节点 | Catalog.node_order/nodes[].stage/name/prereqs/cost_RP，world.researched/rp_uRP | 静态目录＋当前余额，所有缺失前置均列、可定位；研究动作走submit("research",[nid])，排队不是研究成功 |
| 研究完整效果 | 现Catalog节点只留unlock_buildings/unlock_fields/offline_cap_s；完整effects取**本次已校验内容身份**对应technology.json元数据 | 新增一次只读内容投影或Catalog只读展示元数据，由实现选择并记录；不每帧重读JSON，不凭节点名猜效果、不改effects或文件 |
| 逐座等级资格 | 既有Tech／Commands.upgrade_reasons及选中设备level | T1-01／T4-01只开放逐座L1／L2资格，不使同类全升级；展示节点解锁与每台实际等级分开 |

研究图的节点定位／焦点用tech_id，余额变化只更新条件，不丢已查节点。启用或研究排队后离开页面，不抢导航；结果由请求关联认领。保存故障只展示旧已发布状态和pending进度，不提前将新场／新科技渲染为已完成。

### 6.3 运营与设备页

| 页面／字段 | 准确来源及量纲 | 时点／显示限制 |
| --- | --- | --- |
| 运营全局金币／RP | world.coins_uC/rp_uRP规范串，µC／µRP→C／RP（10⁶） | 当前world；不拿本场收入解释全球余额。检查点另列，未保存在线内存已发布亦是真实余额 |
| 四网段／自动电网 | 最近报告in.net/net_n、out.connected/c_up/c_dist/b0/gas/a；当前额定另从rates加总 | 前三段场合计实际b0+gas，配电a；四段缺失、多个容量约束／需求少可并列；自动连通不画虚构手拉线 |
| 三类客户 | in.demand、out.class_sum/class_req/class_sold、in.price_mC；各类income=class_sold×当步price_mC | 需求／接入能力／最终请求／交付分开。mE每步、价格mC/E、收入µC；未满足请求非市场总需求，详情可解释两者 |
| 发电／科研／储能／弃电 | out.p0/gas/research/rp_uRP/ch/dis/waste/waste_up；库存取样本in.s_stock+ch−dis或当前world分列 | mE→E／E/s，µRP→RP／RP/s；waste_up是waste子项，不再次相加。守恒p0+gas+dis=sold+research+ch+waste |
| 在线近n秒 | §4在线闭合桶可加的流量／收入／RP／现金分类精确累加、每场n与区间 | 展示总量及除n均速；价格／能力／库存不累加成新余额或容量。当前配置／上一秒／近n秒不混栏；n=0待统计，恢复不进入分母 |
| 当前秒事件／维护后净现金 | open_cash及12类C／2类RP固定合计；实际来源见§4.5、PM v0.2.1 §6.4／13.4 | 公共有符号净现金=sale_income + repair_normal + repair_thermal + aid_repair；aid_grant单列，aid_repair不重复算repair_normal。只有改成正数费用绝对值展示才做减法；购置／升级／地块／启用／退款不混入稳定收益 |
| 恢复／离线结果 | 新适配实际恢复分类汇总及t范围；原last_report的ticks/trunc_ms/dropped_ticks/repairs/first_aid/heat_broken/net变化 | 原结果卡语义保留，确认不再结算；新分类不得从旧净变倒推。工作中未提交与已到账分开，无cap外假收入 |
| 优先／暂停／自动维护 | world字段priority/paused/auto_maint，submit原命令 | 当前状态与上一秒策略可不同；T2-01条件沿原命令。开页不更改优先、不暂停经营、不触发预测 |
| 风险列表／定位 | 已发布world真实G status/repair/heat_mH/life_ms、原阈值与原因；ID定位 | 热坏、普通耗尽、维修中、手动关闭／暂停分开；100H与刚超阈值按原规则，不由UI自动停机或修理 |
| 设备列表／身份／占地 | world.devices真实id/field/kind/level/x/y/rot，Catalog.size/cells/World.placed_cells，类型／状态过滤 | 本场默认ID稳定排序；地图联选同ID。删除清选择、过滤隐藏给恢复入口，加载／新轮清旧ID；不以行号绑定动作 |
| 设备额定／实绩／热冷 | §5逐G/C/S/U/R字段；N单台额定＋明确本场网段合计 | 当前额定与最近一步实绩标时点／失效，不把场合计当台量、不显示未经记录的C→G边量 |
| 设备费用／所有条件 | Catalog.purchase_C/upgrade_C、Commands.upgrade_reasons/repair_quote/repair_reasons、Layout退款、Session状态 | C→显示C，执行最新精确值；全条件而非单个布尔值。健康机维修禁用给原因，非G无维修，升级占地不变 |
| 设备操作／单售 | 原升级、gen_on、move、repair、cancel_repair；§3显式fid＋id单售协议 | 单售独立确认；B1冻结快照／实时值／执行时丢弃、跨零再确认原样保留。新增单售证据不由旧B1界面证明 |

拟建field_sample.metrics对齐PM v0.2 §5.1的**41个经营标量**：p0/gas/dis/sold/research/ch/waste/waste_up（8），income_uC/rp_uRP（2），class_sold[3]/class_income_uC[3]（6），sale_req/research_req/class_req[3]（5），price_mC[3]/demand_mE[3]/service_mE[3]（9，后两者映射in.demand／out.class_sum），net_capacity_mE[4]/c_up/c_dist（6），stock_before_mE/stock_after_mE/stock_capacity_mE（3），connected/priority（2）。数值为规范十进制串，t／phase／n／身份为原安全整数，后两状态为bool／短枚举；三客户顺序resident/commercial/industrial、四网段N1～N4。启用presence、封套及14个现金C/RP分类另计，不藏在41内；未来经营字段总数≤48。

流量／实际收入／RP可求和及除n；价格、能力、库存、connected和priority只展示最近或明确的起止变化，不相加成余额／容量，均价不用于回算收入。请求／需求若展示均值须写均请求。completeness.status取valid/waiting/stale/gap/unavailable并附原因及最后可信边界：n=0是waiting、实测0是valid、结构改变是stale，三者不混成0。

### 6.4 单位、价格与两个时钟的硬边界

库存逐座详情／出售确认统一**精确整数mE**，保留最长数字换行及滚动；运营合计若沿现Feedback.amount显示E，须做精确÷1000转换并明确字段标签，不能把同一原整数换标签。单tick能量mE按1有效秒展示E/s；n秒均速为总mE÷(1000n)。热mH→H、寿命／维修剩余ms→秒；不冒称摄氏度／kW。C/RP用10⁶，市场价mC/E用1000，收入mE×mC/E直接得到µC。复用现Feedback.fixed/add格式化语义，累计和除n新增边界须专测，不浮点化长整数。

当前经营价取eco.phase_index(world.t)及eco.phases[phase].price_mC，最近一步用报告phase与in.price_mC；跨时段在线／恢复合计逐步加实际income_uC，不用最后价×总电量。下一时段显示现固定表的下一个边界／价，跨周期回到首段；倒计时以经营t而非系统时间计算。Econ.phase_index（model/econ.gd:267）按(offset_s+t)%cycle_s及[start_s,end_s)，保留六既定时段与1440有效秒经营日。

本地昼夜主题与经营时钟独立；切主题／夜景／暂停窗口都不能重定市场价、需求或日照。M2没有价格写入口、滑杆、高价客户调度、U-05动态价格／价格效率关系或新报价规则。验收既查UI入口，也查价格规则／五JSON diff；“随固定分时表换价”不能被误称为U-05已实现。

## 7. IR08-04：性能、内存、刷新边界与反例

### 7.1 计数和字节均有上限

本节对齐PM v0.2 §8目标，**均为待采用／待实现／待测预算，不是本轮结果**。新增观测不保世界历史、不保60份逐设备报告、不复制恢复批3600份报告。六场bbox共2944格、最终编号净地1885格是内容静态数；每设备至少占一非重叠格，故N≤2944是保守容器推导上界，**不是已测试可达最大台数或六场性能证明**。唯一正交C/G设备对引用可保守界为4×2944=11776；不在此新增游戏设备限制。

| 容器 | 计数上界／淘汰／对账规则 |
| --- | --- |
| 在线桶 | 60桶；**48是每场经营标量上限，41是当前已定义数，14是另计的12C＋2RP分类槽**。本稿当前每场41＋14=55槽，预留上限48＋14=62槽；另global14类账／有界封套。第61桶整桶挤出，opening前移；无逐设备数组、事件数组或动态分类键 |
| open_cash及恢复 | 各最多7个scope（6场＋global）×14固定币／RP分类；一份当前恢复episode。无tick命令数量或恢复步数只改变数值，不改变键数；恢复成功批合并后释放批侧车 |
| 最新单座 | 每座≤32个短键标量＋邻接引用；单最新派生源／准备态共享受限数据，不保留旧全局逐座表。仅可继续显示有界已完成旧页DTO，报告提取后不另留整份raw report引用 |
| 现金明细 | 256条环；每条仅固定身份、金额、来源和可选单台ID／nonce，无全布局／设备列表。最旧整条淘汰，cursor失效返回truncated，合计不随明细删除 |
| pending／去重 | 观测最多一份活动／冻结侧车，同对象随pending/retry转态；批末投影也在此预算内，不每次失败再复制。已有队列16／I／L32不再配无限旁路映射，去重只保高水位／未决单消费状态 |
| UI读取 | 一活动页DTO＋一份区域摘要；设备分页默认64／最多128行，事件最多64；单个DTO规范UTF-8 JSON≤512KiB。旧页卸载／释放订阅，不为每次导航保控件或world闭包 |
| 数值／字符串 | 累计最多64位十进制数字、符号另计；ID及单步值保持原int64／JSON约束；kind／状态为固定短枚举。原始观测不含本地化长描述或任意用户文本，描述只在有界页DTO生成 |

字节边界不能用“60条”代替：建议实现按固定短键schema计算保守载荷尺寸，测试用规范JSON重算。在线每桶≤48KiB，则60桶≤2.8125MiB；每场48个经营字段与14类账**分别计数**，不额外嵌套无限事件。以ASCII键≤32B、每值最多64位数字＋符号／JSON定界，每标量保守≤104B，6×(48＋14)＋global14共386槽约40144B，尚留封套空间；定长数组不逐元素重复长键。每座压缩行（不含邻接）≤1536B，2944行约4.313MiB，另11776个至多16位ID引用约0.191MiB；连同短封套／索引，最新投影分配目标≤5MiB。无法满足schema必须返审／减展示冗余，不截真实金额或ID。

按当前定义为6×(41＋14)＋14=344槽；预留按386槽。presence／t／身份／opening／closing及封套均另计实际字节，不能藏进槽数。未启用场固定分类槽为"0"不等于该场存在经营样本；n仍按真实presence计。

建议把**规范JSON总长≤16MiB**拆成可实现的保留预算：在线桶3MiB、已发布最新投影5MiB、准备中最新投影／侧车5MiB、open／恢复分类512KiB、明细256KiB、活动DTO及区域摘要合计1MiB、索引／封套256KiB，共15MiB，余1MiB容纳受控暂存；实际所有活副本仍须总计≤16MiB，不是每项都可另留副本。单项预算属实现分配建议，调整不得突破PM总上界。超过界限标统计不可用／断档，业务照原规则提交，不悄悄丢钱／截累计。

以上保留v0.1.1的字节分配估算，**两个5MiB限额不是两份raw报告或“旧全局逐座表＋新全局表”的保留许可**。按PM §13.4只保单最新派生源／共享准备态；旧的全局源／表必须释放或被新版本替换，最多留下有界旧页DTO。准备／侧车及不可避免临时峰值仍计入16MiB；不能因分配预留存在而复制完整来源。

JSON字节数不等于Godot堆：Variant、Dictionary、String／索引及控件有额外开销。**成对静态堆峰值增量≤64MiB**也须实测，包含新观测、准备／冻结侧车、DTO及新页控件；基础world、既有报告、素材／GPU／导入缓存另列。临时复制峰值同样算，不能只测稳定持有量或靠进程RSS差声称达标。产品不每帧序列化全观测自检；测试完整计量，产品靠结构限额／长度检查和有界增量工作。

### 7.2 复杂度、失效与可判耗时

采集只线性读取真实报告已有数组；全场固定汇总O(6×固定字段)，最近ID投影O(N＋接触引用)。不在每个列表行扫描全world，不每帧重建邻接／Flow.route／Thermal.share。设备ID索引在发布或结构变更时重建一次；当前额定复用Econ.rates，几何键为catalog身份＋fid＋field_rev；遥测有效性另含§5.3配置／科技代次、phase与publication_id。切选择／筛选仅使对应页投影失效，多页共享同一观测。

| 计量对象 | 对齐PM v0.2的目标（待采用） |
| --- | --- |
| 单次真实tick／命令新增采集及合计 | p95≤4ms、max≤16ms；含复制／十进制运算，不含原模型／保存 |
| 一次Session pump及同一可绘帧内全部新增观测工作（分别计量） | 两者均p95≤8ms、max≤16ms；含多tick／批／命令／封存／所有派生处理；同帧多个pump也按总和核，不拆调用规避 |
| 一次有界DTO投影 | p95≤8ms、max≤16ms；首次完整投影累计准备CPU≤50ms，每切片仍受帧总量约束；另记首次可见墙钟延迟，原引擎启动／导入／shader另列 |
| 刷新 | 重型刷新≤5Hz，无版本／选择／过滤变化不重投影；焦点／状态／确认及最终结果在下一可绘帧处理，交易永远用最新Session校验 |

计量同时记录内部精确计时及成对总耗时，不能只减两个抖动的wall-time即宣称新增成本。先基准A（无新观测／页面）、B（观测开、页关闭）、C（观测＋活动页）；同固定合法世界、输入、时钟序列、Godot／编译配置及机器，交替A/B/C顺序。每夹具预热20次，采至少100次，保存原始µs；p95为升序第ceil(0.95N)项（1起算），另给max／N、冷首次值、堆峰值与JSON计数。设置是否开启只供测试隔离，产品不得按“不开页就不记账”。

恢复聚合在每实际步做固定字段累加、只在末步生成最近投影，避免每步复制全设备；仍须把每泵所有观测工作计入预算。若大投影需分帧，使用有界游标和完整版本替换，未完状态按§6.1标旧／准备中，不得读到半桶或阻塞原提交。A1只豁免既有P-5/KL-05-01，不豁免新增无界内存／长阻塞，不授权S2-c或改预测；原模型20～31秒冷查与新增耗时必须分栏。

#### 7.2.1 与现budget_us=8000的占用／追加／回退关系

已核基线Session.budget_us=8000（session.gd:63）；frame／_online／_recover把同一调用的墙钟deadline传给真实作业（:582／714／593），已完成tick后还会检查deadline。**该deadline是已有协作式软工作预算，不是每帧耗时≤8ms的既成保证**；保存、命令、不可抢占工作及旧冷查耗时须单列，不借本稿改预算或声明旧卡顿消失。

本稿的新增观测p95≤8ms／max≤16ms是**同一pump／帧内全部新增工作的测量上限，不是允许在原8000µs之外再预约8000µs，也不能把采集4ms＋投影8ms相加当新增许可。** 处理顺序仍为原业务／原队列／原deadline；观测运行自然消耗同一墙钟区间，不重置／延长deadline、不另减一份固定预留、不改tick／保存顺序或时间锚。到期时保留原作业已有的让出逻辑；核心按§4.1.1本次接纳或gap，不能留到下一业务补齐。

“占用”不表示模型把软deadline用尽后便故意跳过该步核心账：已完成业务的同步捕获／接纳仍走完整发布边界，再按原检查点让出；若由此超过软deadline，记录实际总耗时及观测增量，不能重新开一个8000µs窗口。只有观测自身校验／捕获失败才走gap，不把“模型本来很慢”自动变成漏采许可。

派生投影只使用剩余可用时间／后续帧的有界切片；同一可绘帧即使在pump外做投影，也计入该帧全部新增观测总耗时。到预算边界先让出派生，保留旧完整DTO；不让旧派生阻塞下一真实业务、不建立积压源队列。首次页面≤50ms及单次投影8／16ms目标也不豁免每pump／帧总量上限。

若核心捕获本身失败／无法在所采用边界内完整完成，丢弃未完观测并明确gap／重建，不静默追加时间或改变经营调度。实际不可抢占操作若已经超时，如实记超时／预算未达；不能借gap擦去耗时结果，亦不能靠后补原报告伪造完整账。**正常无故障压力载荷出现gap、常规gap或业务等待新观测均是返修，不得靠持续gap“保性能”。** A/B/C须另外比较相同输入下原作业推进顺序、保存／队列发布顺序、pending峰值、完成所需pump数／墙钟延迟，披露占用时间是否产生新饥饿／卡顿；仅观测自计时达标不足以证明无影响。本段对齐PM v0.2.1 §8.2.1，不新开调度或预测优化方案。

### 7.3 压力反例及独立期望

下列全部是**后续执行计划**；设计阶段未跑，不给PASS。

| 反例／压力输入 | 必须观察的结论及失败判据 |
| --- | --- |
| 0／1／59／60／61在线步，同帧发布多步 | n、区间及整桶淘汰准确；同seq多步不漏、重复changed不多；每场n按其实际存在桶计 |
| 同t适配器10000个合法发布包；另真实Session至少100次零tick成功命令 | 前者明确适配压力，后者集成；n仍0，明细≤256／分类键固定，总额和当前余额独立对账；下一步才n=1。不能只测10000包就声称10000次真实交易 |
| 64位累计／超过int64／第65位、最长正负数 | 64位内精确，格式不float；越界明确断档／重基线，世界和收据不变；裁剪明细不丢分类金额 |
| 六场合法密集，不同G/C/S/U/R/N比例 | 校验合法净地／不重叠及N／接触数，记录实际台数；逐台量加回本场、N不假分配，数量／JSON／堆／耗时都核。原1885或2944不能代替本轮真实夹具数 |
| 实际恢复3600／7201步，末批write/readback/rename故障 | 私有合计固定大小、未提交不见；各类故障10次失败retry后成功仅加一次，episode账闭合，在线n=0，后续在线才1；无恢复尾环 |
| 同候选10次retry／重复收据／两读者＋旧结果卡 | 冻结侧车数不增、钱和秒各一次，两个只读视图一致；旧排队／恢复通知未被观测消费，加载不从L补历史 |
| 1000次四页往返／筛选／选择，另适配器10000次发布 | 活DTO／控件／订阅／cursor引用不随历史次数增；量到上限后保持上界，GC稳定后持有量不增长，峰值亦≤预算 |
| 开页／关页／切主题／跨经营时段 | A/B/C相同输入的世界、收据、经营结果相等；查询无磁盘／网络写读、无额外命令／预测。历史价不随当前价／主题改写 |
| 强制派生投影跨帧，连续tick k／k+1之间插入零tick成功命令 | 核心每次发布先于下一业务捕获／接纳；旧DTO可stale，但不丢中间收入／命令费，不留无界原报告，逐发布账独立对齐；重复通知不重复入账。详见下方固定反例 |

故障／统计不可用是显式可判结果，不能把“业务没坏”当观测预算通过。若只跑部分密集场或样本不足，按夹具列未全测；不沿用旧S2时长或豁免覆盖新层。

**R02-PUB固定反例（未来V08-07／12／14，当前未执行）：** 用合法受控Session夹具，取证起点t=0、余额2000C、现RP为R，已经摆好参考链／原科技，无两步内到期维修；**这是隔离夹具，不声称自然花1020C建链后仍剩2000C（自然剩980C）**。独立核原始输入／报告确有每步售18E／研6E及0.90C／0.60RP，前置不符先修夹具／重定期望，不硬套数字。强制派生投影至少跨两帧，在连续两个真实tick之间、t=1时按PM §14.1在F01 (9,9)、rot=0成功build原价50C的C1（先断言真实空地／合法占格），不改变两步发电／网络／客户／科研输入。真实路径可跨相邻pump，不为测试假称现调度一定同pump执行队列；另在观测适配测试中强制同pump多发布压力。

独立期望：首步后t=1／n=1／余额2000.90C；建造后仍t=1／n=1，open_cash.build=−50C、余额1950.90C；第二步后t=2／n=2／余额1951.80C、RP=R＋1.20RP，闭合桶售电合计1.80C、build=−50C、open_cash=0。零现金命令、重绘／多视图不得加秒或重复费用。账必须在第一步last_step被命令清空之前已接纳；完成的派生DTO应使用自己封存版本，不能读第二步数据补第一步。记录所有publication_id／event_serial／t及分类金额、活暂存峰值和逐pumpµs，不只看最终余额。

PM §14.1的同值submit("priority",["F01","research"])行按现Commands.set_priority:141为PRIORITY_SAME拒绝（原来已research），不扣费／不推进／不新增真实发布；不能伪记成成功命令来增加event_serial。这里成功的零tick业务由前一建造覆盖；同值请求额外核“拒绝不入账”，不会改变第二步研究分配或固定期望。

派生跨帧期间再分别验证：(a)第二步保存失败→10次retry→成功，旧n=1和已发布−50C事件保留，成功才n=2且仅一次；(b)首步核心捕获故障，真实2000.90C仍发布，标gap并以该余额开新段，缺失0.90C不得补作一条售电，随后建造／下一步仅记录新段真实事实；(c)只坏派生封存／投影，核心完整账不清零，实绩DTO明确不可用；(d)强制源被下一发布替换，旧任务可取消但核心账不丢，暂存／耗时仍满足预算。故障夹具与无故障账分开取证，不把gap段说成完整两步对账通过。

## 8. 实施切分、测试计划与FT-06依赖

### 8.1 依赖先冻结，源验证不等于提前交M2包

**本节仅供统筹排实施，当前派工仍为设计补全。** 用户C要求FT-08／FT-06／FT-10完成并经适用验收链后才组织完整M2新包／用户试玩。设计、内部源验证可以分段；任何阶段不能拿旧4194d26a ZIP证明新功能。FT-08不因尚待接口便把启用／单售／采样隐藏后宣称完整。

| 切分／提供方 | 交付与完成依赖 | 该段定点验证 |
| --- | --- | --- |
| D0 合同固定（PM／独立审／统筹） | 固定PM v0.2.1及本稿技术映射、IR08响应、源／内容hash、预算、接口采用记录；不由执行者自己批准 | 源字段／时点／边量／现金类别、单售守卫、启用契约可接；任何冲突先返设计，不擅改合同 |
| D1 FT-06启用接口先行 | FT-06交Commands.field_enable_reasons／enable_field、Session.field_enable_quote及submit("enable_field",[fid])，含实际付费发布侧车。FT-08可先做只读壳／稳定ID，不等完整FT-06内容后才发现接口缺失 | 资格／2000C／初地、重复／排队／最新余额、故障retry／重开及非目标字段不变；自然F02完整链由FT-06＋08共同验 |
| D2 Session观测及只读DTO（FT-08） | 实现§4发布侧车、在线／open／恢复、精确分类和预算；与原通知drain分离，先独立期望账，再接UI | V08-03／07／08／12／14，0到61、现金／故障／多读者及对照成本；报告明确新增和旧模型耗时 |
| D3 单售适配（FT-08） | 实现显式fid＋id、nonce绑定／共享出队守卫、独立确认；不改qk／日志／保存协议／退款规则 | V08-10专项及受影响FT-07/B1回归，目标外所有原始列不变；有逻辑无独立确认UI不算交齐 |
| D4 四页／单座投影（FT-08） | 区域／研究接真实资格及FT-06，运营／设备接同一观测；地图联选、模态焦点、原因／固定价／单位 | V08-01～06／09～13；多C多G反例、科研反例、失效后待统计、12档布局全矩阵 |
| D5 FT-06全量及FT-10集成 | FT-06兑付22真实建筑／16科技／六场基础可玩／17扩建／六成就样例及两重点自然路径；FT-10兑现教程／真实设置／帮助 | 不拿灰卡目录当内容已实装；FT-06后四场合法夹具标来源、不冒充自然全程；教程事件用真实成功业务，不用临时观测窗持久化 |
| D6 review／整合交付（统筹组织） | 三任务及适用门禁完成后重导完整M2固定源／ZIP/PCK／成员hash、隔离启动证据；PM、独立／DeepSeek及统筹按分工验 | FT-11／12补整合可靠性／平台／原生／真实首次玩家；C2既有S10遗留保留，不自动免新四页输入验收 |

### 8.2 FT-06启用接口交接清单（IR08-01）

接口只取PM v0.2.1 §13.1～13.2，FT-06提供、FT-08调用／展示，当前源码尚无这些方法。Commands.field_enable_reasons(cat,world,fid)返回Reason[]；Commands.enable_field(cat,world,fid)返回ok/world/reasons，成功world为候选、失败为原world，**不输出world_candidate**。Session.submit("enable_field",[fid])只返回原ok/reasons及实际接受排队时的queued:int，不向页面泄露候选world。

Session.field_enable_quote(fid)必有ok/reasons/fid/enabled/fee_C/initial_cells/**initial_cell_count**/required_tech/missing_tech/coins_uC/catalog_identity。类型／null／失败含义按权威表：initial_cells为0起算Cell={x:int,y:int}数组，mask所有字符0格按y升序再x升序，唯一且count=数组长度=Catalog初地数，F02=64；不是[x,y,w,h]矩形。required_tech按目录顺序列直接启用科技，missing_tech取其未满足子集。fee_C为C整数或null、coins_uC为µC规范串或null；未知场fid等未知标量null、cells=[]／count=0，不用未知0费用假充免费。catalog_identity准确为{contract_version,sha256:{五JSON文件名→Hash64}}，取加载时已校验缓存，不每次查询读盘。所有必有键即使ok=false也存在；quote.ok只表示本次动作资格无拒绝理由，不代表已启用或保证执行资金。

固定交接语义：检查Fxx存在、所有前置、最新金币及enabled；已启用重复请求ALREADY_ENABLED，不扣第二次。候选只启用目标场、扣原activation_C一次、目标field_rev＋1，初地为原mask的0格；不送设备、不买扩建、不改其他场／设备／科技／RP。最新资金不足拒绝；1020C储备只是文案建议。

沿原FIFO16排队及ready／recovering／halted／readonly／bankrupt门禁。实际执行时冻结field_enable金额／fid进同一保存侧车，失败不发布、retry只重存候选；成功后按请求身份通知，离页不抢进场，重开不自动重发。确认取消不提交，已排队／pending不可伪称已撤销。扩建仍走buy_expansion原协议，启用≠扩建；A02成就的“启用＋两场真实售电”等持久判据由FT-06提供业务事件，不从60秒临时窗猜。

### 8.3 测试分层和V08覆盖索引

| 层次 | 独立期望与覆盖 | 对应V项 |
| --- | --- | --- |
| 静态／纯投影 | 五JSON哈希及22／16／6／17；单位换算、真实ID索引、G/C总量非边量、N合计、六固定时段、长十进制／除n；科技完整effects来源 | 01、04、05、06、09、11；不能代替实际Session与界面验收 |
| 模型／Session | 实际真实经营参考24=18售＋6研、0.90C／0.60RP；完整现金12C类／2RP类、跨场账、重试／队列／重放、恢复与在线分段；单售只删一台／余额合法边界 | 02、03、07、08、10、12、14，含§7.3反例 |
| 合成UI／实际渲染 | 四页＋所有真实动作、稳定焦点和地图选择；冻结／实时mE；多原因／缺统计／状态；尺寸1280×720及1920×1080×UI100/125/150%×昼夜共12档，四页均核关键控件几何／Tab／Enter／Esc | 01～13中界面项；长64位累计与最长设备库存、16节点／六卡／密集表／模态动作可见，截图标输入通道 |
| 源回归／性能 | 受影响FT-07报价／qk／nonce／队列／净交易／故障，B1非零→非零／正↔零／确认期间更新／执行丢弃；FT-05/04发布／新轮／检查点／恢复；§7 A/B/C时间／内存 | 05、07、08、10、12、14；不重做无影响的整轮P1–P4，不以旧测试行数抵新功能 |
| 原生／真人／跨OS | 新页鼠标／键盘／窗口／平台实际证据分列；内部整合候选首次玩家≥3人各15–20分钟，观察瓶颈、前置、热坏、合计／单座、在线／恢复、两个时钟理解 | 13、15及FT-11／12；人员／设备不具备留待验，agent不冒充首次玩家，旧S10 NOT PASS不改写 |

地图75／150%与边缘设备／模态采用定点组合，报告逐档列抽样，不声称所有维度的全笛卡尔积已验。自然F01→F02必须真实命令／资金／科技／保存重开；后期夹具、适配器压力包、故障注入各标来源及用途。两个视图相等不足以证明账正确，需独立按实际输入／费用表逐笔期望并核全场余额，逐台守恒另与真实报告对照。

### 8.4 未来执行证据与当前交付状态

后续每次源验证建立新run目录，不覆盖旧B1／S2／S10证据；记录模型／session、固定源及内容hash、runner版本、参数／隔离HOME／argv、测试步骤／实际值／独立期望、µs原样样本、容器／JSON／堆峰值、截图及索引。启动游戏前后检查EF-P5-TEST／Godot互斥，默认根只做前后元数据核对、绝不读写内容，异常停保留证据。当前设计-only未启动引擎／runner／原生、不做这些运行检查或给它们PASS。

本次产品结果：保留v0.1.1主体，v0.1.2补齐R02-PUB同步核心捕获／gap／派生分帧、连续tick＋零tick命令反例、PM v0.2.1 §13 exact keys及48/41/14／原8000µs预算关系，交定点review；未自行判残留闭合。仅静态核源、权威接口键集及文档完整性，所有新接口／性能／玩法测试仍未执行。协作结果：先完成可独立写的边界，等PM §13完整落盘后再逐键同步；原v0.1.1独立审副本及旧证据未变，未触碰PM稿。产品HEAD仍为e6b4eb08，本轮无commit／PR，不自验收关闭FT-08，不开始实现。

前轮40/40仅覆盖当时键结构／算术等，**未覆盖公共负费用的公式语义及PM最终稿的全局桶区间，不沿用为本固定稿通过依据**；原交付身份74552B／027bdf7d12931c4fd2f6272ce46cfd1b99d82464036fc9fb4de8b3ee833aab7b由最终handoff保留。此次以80,940B的PM固定合同重核10个方法、完整返回／嵌套键及null行为、冻结／实时、全局区间、有符号−2.10C反例、类别／单位与队列映射；只形成文档一致性结果，不是产品或独立验收，不声称预算已达。

### 8.5 交PM／独立审的接口确认映射

| 审查项 | 本稿定位／对齐PM v0.2.1 | 仍需确认的对象 |
| --- | --- | --- |
| IR08-01 启用 | §6.2／8.1–8.2 ↔ PM §3 | FT-06提供者／交付顺序、字段／门禁／真实支付发布接点，F02自然路径完成边界 |
| IR08-02 采样与现金 | §2／4／6 ↔ PM §5–6 | 唯一所有者／take消费者、发布侧车失败退路、当前秒桶、恢复聚合另列／重开在线段、实际金额来源／归属 |
| IR08-03 单售 | §3／8.1 ↔ PM §4 | 显式fid、共享执行／出队守卫、I／pending／L生命周期及只读重放、原qk保守范围、不变列与故障专项 |
| IR08-04 边界 | §7 ↔ PM §8及V08-14 | 16MiB／64MiB与时间目标可采用性、短键schema能否装下、A/B/C测法与分帧一致性；不是性能已达 |
| IR08-05 C完成映射 | §1／8.1 ↔ PM §10–11 | FT-08／06／10完整范围、提供／签收与M2整包门，原生／平台／内容缺项显式承接 |
| IR08-06 O08-04 | §5／6.3 ↔ PM §7.1 | G/C合计与无逐边量口径、真实邻接下标转ID、旧报告失效／当前状态分层 |
| IR08-07 科研解释 | §5.3／6.3 ↔ PM §7.2 | 24／5／6反例、实际科研与未满足请求标签，无反事实收入或新增预测 |
| R02-PUB／P2 | §4.1.1／6.1／7.2.1／7.3 ↔ PM §5.2／8.2／14.1 | 核心先捕获、成功接纳后下一业务；仅派生分帧；核心失败gap／重基线，连续真实tick＋零tick命令、10次retry及派生替换反例 |
| R-API／DeepSeek R1–R2 | §2／3.1／4.5／5.1／8.2 ↔ PM唯一§13 | enable_field的world／quote.ok与初地，TargetSummary19键冻结／实时串，ObservationView14根键及嵌套、CashEvent14键含cursor／amount＋unit、queued:int→通知id |
| DeepSeek R3／采用条件R4–R6 | §7／8.1 ↔ PM §8／14.2 | 当前344／预留386槽；占用现截止域不预约追加8ms，帧／pump分别计量，常规gap不算达标；范围／别名／C仍待统筹采用，非本次作者自动批准 |

采用对象及预算调整由PM／独立审／统筹正式记录；本表是交review索引，**不声明七项已通过复核、不构成产品实施授权**。
