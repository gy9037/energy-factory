# FT-08 区域／运营／研究／设备信息合同 v0.2.1

日期：2026-10-19；维护者：Codex PM。**v0.2.1设计固定稿，交独立定点复核；未采用、未实现、未运行验收，不是开工／交包许可。** 统筹记录采用后才成为本轮实施基线。原 v0.1／v0.2及旧交接保留；采用后本稿取代相关条款，四页范围不重开；不反写历史验收。

研究根 `R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；产品根 `P=R/product/energy-factory-formal-f1`。本文 `src/`、`content/` 相对 P，其余路径相对 R。新增接口、预算均为**本稿规定的待实现／待验证目标**；“已验证”仅指下述现有源码及记录的静态核对。模型/session：本会话 Codex PM；工具未提供可独立核实的后端型号或 session 标识，记未知，不借用执行者身份。本轮无 commit/PR，不改产品、不跑游戏。

## 1. 依据、现状与硬范围

**本轮修订依据：** Codex `research/2026-10-19-FT08-v02-recheck.md`（SHA256 `bd801e0c9252f687b1838077bde4bd2903b53b95e39d6f17356b288b6df5396d`）的 R02-PUB／R-API；DeepSeek `research/2026-10-19-deepseek-ft08-v02-review.md`（SHA256 `05217916a98fde16eb816096aed0c24d64d405c9ed0b306f1ab2637c4f70eb98`）的 R1～R3及采用条件R4～R6。父稿v0.2 SHA256 `67f6c848c43fe94b5d36c2cc686564fbf936bcbc6c09e6096c8902d915fadc62`；以下§1.1旧输入和§12原修订历史保留其读取时点。本轮新增／替换仅涉及§3～5接口引用、§5.2发布、§8预算、§9定点反例、§13唯一接口表、§14采用条件。技术提案v0.1.2按§13同步，不能形成第二套合同；本稿不代执行者声明同步完成。

### 1.1 固定输入

| 输入 | 固定身份／用途 |
| --- | --- |
| 产品源码 | `e6b4eb08d65fd101a25024be6bf76e645ed8a76d`；含 B1 修复 `100f2b8a`。读取时已跟踪差异为空；有既存未跟踪 UID／证据辅助文件，本轮不处理，不声称整个目录无残留 |
| 结构 v0.1 | `research/2026-10-19-FT08-structure-outline.md`；SHA256 `e0ed4f936fd931f20722cdc0090778cf40c212642865c79873870c5bfcc3f639` |
| 独立评审 | `research/2026-10-19-FT08-outline-independent-review.md`；SHA256 `7b8faf60bf25cb246dddb1f956e7ace8d595932995ae9915c484cd0778cc6089`；IR08-01～07，原结论保留 |
| 执行者技术提案 v0.1（读取时） | `research/2026-10-19-FT08-technical-proposal.md`；原读取SHA256 `ba7ec6ad4cdc45b9466daf44df792498d9305a27742c862a57622c22c241084e`；采纳共享交易底座／Session观测方案，差异见§12。该路径本轮后段已开始改写v0.1.1，不再声称当前文件仍等于旧hash，见§12时点说明 |
| FT-06／10 提纲 | `research/2026-10-19-FT06-FT10-outline.md`；SHA256 `76173f078f79bee2801624841e52c43147292a1064ecfdcc00d2fe1a472eaef9`；本稿不代替两任务实现合同 |
| 用户 C＋固定价 | `decisions/2026-10-19-m2-scope-c-fixed-price.md`；SHA256 `bbe24a1257f10659adb605e2ec2334e5c7350e31deec197d59cb35dd06ee6fd6`；优先于旧里程碑分批描述 |
| 既有合同 | `research/2026-10-14-formal-first-playable-plan.md` §6/8/9；FT-01 v1.0.0、FT-02 v1.0.2；FT-07 v0.2 采用记录 `decisions/2026-10-19-ft07-kickoff-v02-adoption.md`（固定 `b697872`）。退款／风险身份／原子保存／启动保护不另造一套 |

**已验证的缺口：** `Session.submit`（`src/formal/session/session.gd:226`）无启用场地或独立出售；`last_step` 只有最近一步，恢复批只有聚合及末步，当前不存在本稿 60 秒／现金观测层；`Thermal.share` 无逐 C→G 边量；布局持久回执只有净额、ID 列表，不含退款／购买毛额。下文不是把这些接口当作已有能力。

### 1.2 必须完成与禁止扩展

FT-08 必交：四类真实游戏界面、共用导航／选择／焦点；独立单座出售；在线 60 有效秒与实际现金账；当前数据／最近实绩／恢复汇总分层；既有操作入口及明确原因。场内继续以地图为主，不以表格替代建造场景。

**固定价是硬范围：** 只读取现有固定分时市场、日照、需求和优先分配规则；显示下一确定时段。无 U-05 动态电价、价格编辑／滑杆、价格—效率关系、高价客户优先策略、新价格计算或额外报价规则。不改五 JSON、科技效果、自动网络、能源分配、维护救助、经营时间、预测器或 world/save schema。新增启用能力按 §3 兑现原 FT-01 条款，不改变原价／初地。

五 JSON 的本轮基线（`content/formal-f1-content-1.0.0/`）：

| 文件 | SHA256 |
| --- | --- |
| `buildings.json` | `d074de16fedec3d47231bde449a7b7856593363444204c41d8080d3a7450572f` |
| `fields.json` | `bd4fbfd46cd50c8c5809ace18a9b88cf8c61c7a20dbbecbbe8c461c932d7ec12` |
| `technology.json` | `5c5515d6f018ea64585e0ad1568a5d3b57af7512490e7ed40e4a0a212cee2980` |
| `economy-time.json` | `03ad6824d352888b435e4a66906abf70455a7b155e2db1c8bd340e933a156ee5` |
| `reference-cases.json` | `4f09c128f0f9a9db15b25c45d2a5093e11136e8affed71273724c8ea446f886d` |

不引入账号／云／联网遥测／燃料交易／跨场输电／道路航运，不重做资产、选字体或采纳候选 mask／G1 单格。FT-09 定版图形不能代替数据版本变更；F05 岛地等候选不能许诺为已购净地。已有救助预测仅由原经营流程决定；新页面浏览不得调用它。

## 2. 页面、输入与稳定身份

### 2.1 四页必须呈现

| 页面 | 内容与实际动作 |
| --- | --- |
| 区域 | 六图卡，直接点卡／Enter 进入；未满足资格列出全部缺科技，未启用显示原价／初地／资金／确认，已启用显示带时点的实绩／风险／暂停。无独立“进入场地”文字按钮。扩建另列净新增格、顺序、前置、费用和轮廓；启用不等于扩建 |
| 运营 | 本场／全局清楚区分；最近一经营秒、在线近 n 秒与当前秒事件；发电→升压／输电／降压→配电→客户，研究／储能为支路，散热为设备依赖；四网段总能力／多重瓶颈、各客户需求／接入／交付／固定价／收入、科研、库存、弃电、维护、风险定位；现有发电暂停／优先／自动正常维护命令可用 |
| 研究 | 五阶段全部 16 节点，已研究也可查；直接缺失前置及定位、RP 现有／费用／缺额、解锁和等级资格。确认研究校验最新世界，重复不二扣；T1-01／T4-01 是逐座等级资格，不批量升级 |
| 设备 | 22 类真实功能；默认本场稳定 ID 排序，类型／状态过滤；地图与列表选同一 ID。详情顺序：身份／占地朝向→额定与实绩→热寿命维修→网络／散热→费用与所有条件→动作。逐座升级／开关／移动／维修／取消沿原协议，出售走 §4；非 G 不出现虚构维修 |

字段缺失写“待统计／没有逐台分配记录”，已测为零才显示 0。N1–N4 不造逐座吞吐；U/R/S/G 仅按真实 ID 分配关联，不能复制整场实绩到每台。G6 自动待机、无日照、手动停机、场地暂停分开说明。多原因可并存，不能凭一个最小容量宣称唯一原因。

### 2.2 导航与输入仲裁

导航上下文仅驻 UI 内存：`page, field_id, device_id, viewport_by_field, filter, focus_key`；不进 world 或观测现金身份。控件稳定键使用 `page/Fxx/device_id/tech_id/action`，不使用列表行号。浏览不发经营命令、不暂停后台场地。

| 状态／层 | 输入、退出与返回规则 |
| --- | --- |
| 保存故障／HALTED、readonly、bankrupt、RECOVERING | 先执行现 Session 门禁；可查看已发布可信数据，显示状态／进度／重试，禁用被拒经营动作。不把未提交工作进度当到账值，不让输入穿透到地图 |
| 不可逆确认框 | 顶层先接 Enter／Esc；Esc 只取消未提交确认并恢复来源控件焦点。已排队／待保存只能关闭查看窗口，明确“操作仍在处理中”，不能当取消交易 |
| 布局弹框 | 沿 FT-07 草稿、应用、关闭和保存语义；新页不能以 Esc 或切页代替其确认，布局输入不传给地图。已有未决交易与单售共用单未决确认约束 |
| 恢复结果卡 | 展示已提交聚合，确认仅关闭卡，不再结算。与模态并存时结果保留待呈现，不抢走交易确认的焦点 |
| 四信息页 | Tab／Shift+Tab／Enter 可到实际入口，Esc 返回来源地图并恢复对应场视口和焦点；滚动只作用所在列表／面板；无确认时 Esc 不发经营指令 |
| 选择失效 | 删除后清 ID，不选下一行；过滤隐藏选择给提示及清筛选入口；切场只保留属于目标场的有效 ID。加载／成功新轮清选择与未决 UI 确认。导航关闭不撤销已排队业务，也不自动消费其结果 |

普通列表／卡片宽度固定，不随金额／倒计时跳动；长文本可换行／滚动且动作可达。售电和科研优先只由明确操作变更。通用键盘焦点无需等待设备轮廓资产补齐；不能据此声称 181 份 focus 资产已接入。

## 3. 场地启用合同（IR08-01；FT-06 提供）

**提供者：FT-06 模型／Session 小段，须在 FT-08 区域页集成验收前交付。** FT-08 负责资格、确认、调用和成功进场；无“UI 先写 enabled”或临时脚本替代。可与四页骨架并行准备，不形成“启用等 FT-08、FT-08 又等完整 FT-06”的循环。

待新增公开接口以**§13唯一接口表**为准：`Commands.field_enable_reasons`／`Commands.enable_field`、`Session.field_enable_quote`／`Session.submit("enable_field",[fid])`。`world`是原命令格式的候选键，`world_candidate`不是公共键；quote的`ok`及初地类型／顺序／数量按§13.1～13.2，不再由技术稿另定。

1. quote 只读已发布状态，列出所有实际缺条件；`UNKNOWN_FIELD`、`ALREADY_ENABLED`、`TECH_MISSING`、`COINS_SHORT` 与现原因结构／中文一致。`ALREADY_ENABLED` 新增原因，不假称已有。`initial_cells` 是合同初地真实坐标，不是全图或候选 mask。
2. 确认固定 fid／内容身份，显示 Catalog 原启用费和“建议另留 1020C 基础链及维护储备”（提示，不新增资金门槛）。执行时查最新科技、余额及 enabled；固定价未改时余额变化不要求重复确认，但不能用旧余额批准扣费。
3. 命令仅将该场 false→true、扣一次 Catalog 启用费、该场 field_rev＋1；保留全部设备、土地购买记录、其他场设置和科技／RP。开放合同初地，不送设备、不自动买扩建。候选通过世界校验后走现原子保存。
4. 在线作业期复用原单 FIFO、容量 16；排队仅显示“已排队”，轮到再查最新条件。重复请求最多一笔成功，其余 `ALREADY_ENABLED`，无第二次扣费或现金事件；恢复／halted／readonly／破产按既有拒绝，不另起队列。
5. 保存失败旧世界不变，原候选及启用费用观测侧车冻结，用户走 retry；成功一次发布。不得重新算一次启用并再扣费。崩溃重开只认可信档：已提交则已启用，未提交则未启用，UI 不自动重发确认。
6. 成功后只有仍停留原确认流程的用户自动进该场；用户已切页则保留成功通知／入口，不抢导航。关闭窗口不取消已排队／pending；以现 queue_id＋UI 请求关联识别结果，不凭“当前场”认领。

必须交自然路径 F01→取得资格／2000C→F02 启用／进入／保存重开。F03–F06 可用标明来源的后期合法夹具验证资格／费用／初地，不能冒称自然全流程已跑。扩建继续复用 `buy_expansion` 及原 CAS／顺序检查，不与启用合并收费。

## 4. 独立单座出售合同（O08-01／IR08-03，纳入 FT-08）

### 4.1 接口与确认身份

设备页有“出售此台…”及独立确认，不操纵布局弹框冒充动作。模型新增单售意图适配，复用现 Layout 退款、风险、报价、apply、收据、队列和原子保存；不新造经济规则／save 字段／日志版本。

四个单售公开入口及全部返回键／类型固定在**§13.2～13.3**，不再重复一份可漂移伪代码。尤其`target_summary`是指定时点不可变摘要，`stock_current_mE`是每次只读调用取到的当前库存；二者不相互覆盖。排队只沿现整数`queued`／通知`id`，`queue_id`仅UI关联别名，见§13.5。

显式 fid 避免目标已不存在时从当前场猜重放身份。调用者不能提交价格、任意 items 或风险对象。可信意图是**本场当前完整布局，仅删除指定真实 ID，其余原 kind/x/y/rot 全保留**。签发前必须核 `sold=[id]`、`moved=[]`、`bought=[]`、其他全 keep；不满足拒绝，内部形状错误用 `SINGLE_SALE_MISMATCH`，不降级成一般布局应用。

上述形状记号在报价阶段指从 `quote.lines[].op` 的 sell/move/buy/keep 行及真实设备 ID 汇总，不声称 quote 顶层已有这些数组；执行回执阶段对应 `receipt.result.sold/moved/bought`。前置报价与候选后置两处均查，不以台数相同代替同ID。

nonce→单售标记／fid／target／qk 仅附着现内存 I／pending／队列生命周期，冻结意图深拷贝；执行不按“当前布局减目标”重建。**共享 layout_apply 及队列出队路径也必须执行单售前／后置守卫**，不能只在 UI wrapper 查一次、排队后绕过。受现 I 单未决、队列 16、pending 单笔及 L 最近 32 笔边界限制，不另留无界映射。

采用保守取舍：qk 沿完整 FT-07 `layout-quote-2`，别台相关结构／风险变化也可能要求本次再确认。**不缩减为自造 sell-qk、不用 revision 代替身份。** 普通磨损、非零库存量及余额变化不要求再确认；等级／损坏维修／相关风险身份或库存零↔非零变化沿原 qk 再确认。确认保留原风险摘要，并分列实时库存／执行时退款估计／余额；B1 精确 mE 及“执行时丢弃”文案保持，不把 live 值写回已确认摘要。

### 4.2 执行、重放、故障的固定顺序

1. 先查可信世界、fid／ID／nonce／qk 格式；不先查目标存在或 ready。
2. nonce 在持久 L：必须 field／qk 相同且原收据 `sold=[目标ID], moved=[], bought=[]`，才返回原收据 `replayed=true`。任一冲突 `NONCE_CONFLICT`；**已删目标、不在当前场、当前只读／恢复／破产也不阻断合法只读重放**。不再报价、存盘、退款或发现金事件。旧通用布局收据若恰好同一形状，也只可读回既有结果；无持久 origin 字段，不能伪称能证明原操作来自单售 UI。
3. 新执行才查 ready、单售 I 绑定及目标；未签发／重开丢失 I 为 `NONCE_UNKNOWN`；目标被另一已成交操作删除为 `NOT_FOUND`，跨场／身份不符拒绝。窗口外已淘汰的收据不可猜历史结果，必须要求查看当前状态／重新确认。
4. 普通在线作业依原 FIFO 排队，重复提交沿现有确认去重／队列拒绝，不可对同 nonce 形成两次实际退款。轮到时重新从固定 I 走步骤 1 起；当前现金／磨损／库存决定实际成交量。queue accepted 不是成交，关闭 UI 不取消已确认队列。
5. `NEEDS_RECONFIRM` 终止旧 I，展示新报价，需再次显式确认；`COINS_SHORT` 沿既有保留规则，禁止余额一好转便自动成交。取消仅丢未排队／未 pending 的 I；已排队／pending 给相应原因，仍可关闭窗口。
6. 成功候选只移除目标、加其执行时精确退款、丢弃**该台**库存、field_rev＋1、追加一笔原格式收据及正常保存元数据。以执行边界世界比较，其余设备每列、其他场、RP／科技／next_device_id 不变；不触发“成功移动”成就。已有已付修费／升级费不返还，热／普通坏设备退款沿原规则，不另补偿储能。
7. 金额沿 Layout 的精确净交易算法，最终 coins 必须在原合法范围。不得截断到上限、wrap、浮点计算，或因中间加法溢出拒绝本来合法的净交易。真正越界 `AMOUNT_RANGE` 拒绝且世界／收据／现金历史不变；含负余额情形仍依原合法净额规则，不自行新增宽限或拒绝策略。
8. 保存失败保持旧已发布世界，冻结原候选／收据／侧车；retry 重存同一载荷，只成功一次。write/readback/rename 故障均验证。崩溃重开只认可信档及 L，不自动重发用户动作；新轮沿原合同保留 L，合法旧收据重放也不向新轮退款。

专项证据覆盖：目标删除／跨场／升级／维修变化、普通磨损、库存 0↔正与正→正、别台结构变化、余额改变、近 int64 上限合法／溢出、双击／队列／只读重放／32 笔窗口外、失败重试与重开。每案比较目标及**全部其他设备原始列**，不能只看台数和余额。

## 5. 观测接口、字段、单位及发布（O08-02／IR08-02）

### 5.1 一个所有者与不可变读取

Session 唯一拥有 `observations`；新观测层只接真实业务执行点压缩出的事实。四页／顶栏读取同一发布版本，不各建采样器。`formal_main` 继续作为既有 `take_command_results`／`take_recoveries` 的唯一排空者并分发 UI 通知；观测层和页面**不得调用这些 take 函数抢结果卡／排队通知**。

`Session.observation_view(fid,selected_id=0)`与`Session.cash_events(before_cursor=null,limit=32)`的唯一公开格式见**§13.2／13.4**；下文语义／单位约束继续有效。没有`current_field/device_actual`根级别名，没有`signed_amount_uC/origin`公共现金字段；RP使用`amount+unit=uRP`及两个明确kind。

DTO的根键精确集合及子项最低键集以§13.4为唯一表；本段只说明语义。页面设备列表分页默认64、最大128；同一读取的各子项带实际source_t／phase／版本，不为“统一时点”重算模型。数组／字典不可暴露活world、候选、I或私有批；对返回值的修改不能反写Session。查询不IO、不推进经营、不做Flow／Thermal／1440／救助预测。

核心现金记录最小键固定为`{epoch,segment_id,event_serial,publication_id,source,t_begin,t_end,kind,scope,device_id,nonce,amount,unit}`；公共CashEvent在此之上只按§13.4增加读取cursor。`amount`为规范有符号十进制串，`unit=uC|uRP`，scope为Fxx或global，非单座／非交易的device_id／nonce为null。全局总计=六场scope之和＋真正全局scope事件，**global不是再存一遍六场合计**；研究RP支出归global，某场启用／售电／维修等归该场。不得把全局余额拆成虚构的六份场地账户。

| 观测结构 | 最小不可变语义 |
| --- | --- |
| 发布封套 | epoch、segment_id、publication_id、round_index、source=`online/recovery/command`、`t_begin/t_end`、durable／检查点位置、完整性；命令区间 `[T,T]`，tick 区间 `[k,k+1)` |
| 闭合秒桶 | k、该步 phase、场地存在位、每场固定总量、分类 C／RP 金额、全局桶前／后余额；不含每秒全世界或全设备报告 |
| 即时现金／明细 | epoch／segment、event_serial、发布 ID、source、经营边界、kind、field 或 global、可选真实 device_id／nonce、规范十进制串有符号金额、单位。明细不含完整布局、路径、凭据或多台设备长列表 |
| 最近逐座实绩 | 真实 ID、field、sample_t、phase、配置／科技时点、实际数组字段、可用性；只保最近一份压缩投影，按 ID 关联，不按当前数组行号拼旧报告 |

量纲：库存保留 B1 **整数 mE**（1000mE=1E），大值亦不经 float；能量 mE、热 mH、寿命 ms；展示 E/s、H、寿命秒，金币／RP 分别 µC／µRP（10⁶ 倍），价格从现 mC/E 转 C/E。非储能库存为 null，不假 0。使用游戏量纲，不冒称 kW/kWh／摄氏。整数汇总后按 n 取商余显示均值；小正量可写“<最小显示单位”，不得显示成 0 或无收入。

固定 `field_sample.metrics` 的最小字段／来源如下；金额、能量、热等数值传规范十进制串，身份／t／phase／n 为原安全范围整数，布尔／枚举不混作数值。三项客户数组固定顺序 `[resident, commercial, industrial]`，四网段顺序 `[N1,N2,N3,N4]`，不可随 UI 排序改变。

| 字段（固定长度数组每元素算一个标量） | 单位／真实源 |
| --- | --- |
| `p0,gas,dis,sold,research,ch,waste,waste_up` | 每真实步 mE；`fields[].out` 同名值，8项；不是额定值或速率 |
| `income_uC,rp_uRP` | µC／µRP；同一步 out 同名值，2项 |
| `class_sold[3],class_income_uC[3]` | mE／µC；out.class_sold，收入为各类实际交付 mE×同报告 in.price_mC，6项，和必须等于 income_uC |
| `sale_req,research_req,class_req[3]` | mE；out 同名值，5项，未满足售电=请求−实际交付，不是收入损失 |
| `price_mC[3],demand_mE[3],service_mE[3]` | mC/E／mE／mE；同报告 in.price_mC、in.demand、out.class_sum，9项；旧步保留原价，窗口不据末价重算 |
| `net_capacity_mE[4],c_up,c_dist` | mE每步；in.net 与 out 同名值，6项；界面若显示 E/s 是此一步的能力，不与实际量混标 |
| `stock_before_mE,stock_after_mE,stock_capacity_mE` | mE；sum(in.s_stock)、前者＋ch−dis、sum(in.s_cap)，3项；不是从当前已变化库存回填历史 |
| `connected,priority` | bool／`sale\|research`；out.connected、in.priority，2项 |

共41个经营标量；桶另有 §6.4 的14个固定 C/RP 分类槽。多余扩展不能突破 §8 上限。`completeness` 固定含 `status=valid|waiting|stale|gap|unavailable`、原因码、最后可信边界；n=0 是 waiting，真实零是 valid，结构变化是 stale，不能用同一个零值混代。每场是否存在另作 enabled presence 位，未启用场不填伪零样本。

窗口求和／均速只用于流量（p0/gas/dis/sold/research/ch/waste/waste_up）、income/RP及各客户实际交付／收入和现金分类；每场按自身n计算。价格、能力、库存、connected及priority是各步事实，界面显示最近样本或明确起止变化，**不把它们求和成容量／余额、也不把均价用于重算收入**。请求／需求可展示逐步值与明确标注的均请求，不能标成累计库存。

### 5.2 发布点与失败规则

| 业务点 | 观测处理与可见时机 |
| --- | --- |
| 普通在线一步，不存盘 | 实际经营结果完成，压缩其事实；随 world／last_step 的内存发布接受一次，durable=false。不等 15 秒检查点，不把 seq 当 tick ID |
| 在线检查点／成功命令／布局／单售／启用 | 在实际结果／报价／支付记录仍可读时冻结侧车；保存成功才同 world 一次发布。失败不预记钱／秒，retry 沿同侧车一次接受 |
| 恢复批 | 每实际 tick 增量汇总到**固定大小私有分类合计**及最后一步压缩投影；批保存成功才发布恢复合计。无恢复逐秒尾环，见 §6.3 |
| 单纯保存／状态 changed／旧收据重放 | 不产生经营秒或现金交易；只更新检查点状态／重绘。一个真实发布的多次通知不能重复入账 |
| 模型作业失败／discard／fault | 未发布侧车丢弃；保存失败且可 retry 的原候选侧车保留；已发布现金／在线样本不回滚。预测／参考模拟从未进入此层 |

**R02-PUB固定先后，不使用“尽量捕获”：**

1. **预捕获核心事实。** 每个真实结果尚有效时，同步捕获该步区间／phase／presence／41个经营标量、实际各场及global现金／RP分类、执行身份，以及open_cash闭桶／前后余额所需数据。普通在线须在world/last_step覆盖前完成；命令须在实际paid_C／报价仍有效时完成；保存路径在commit前冻结完整核心侧车。恢复的每真实tick须先合入固定私有批分类汇总，才允许该批下一tick覆盖源。预测／排队接受不产生事实。
2. **一次接纳。** 真实业务成功发布时，同一不可重入边界内使world、核心桶／分类／open_cash或恢复合计及发布高水位一致，接纳一次，然后才发changed、允许下一业务执行／发布。不可将首步报告挂起，先跑后续tick／命令再回来补；不可持有逐发布raw报告队列。单纯通知、两读者、重放不再接纳一次。保存失败完整侧车随原pending冻结，retry成功接纳一次；模型失败／discard丢弃未提交私有账，此前成功open_cash仍保留。
3. **核心失败不拖经营。** 捕获／核心合计校验失败或在已采用预算内无法完整捕获，放弃该次不完整观测，不阻止／延后真实提交、不回滚业务、不补零／猜分类。此次真实发布成功时记录gap原因及缺失区间，以该可信world的金币／RP开新segment，n=0，旧段标断档；保存未成功时gap标记随候选等待，不能先清已发布旧窗。恢复有缺口则本episode显式不完整，从最新可信发布边界重建；不能宣称完整恢复账或用余额差补售电。预算超时照实记失败，不以gap擦掉耗时。
4. **仅派生可分帧。** 设备／页面投影可分帧，来源须为已封存、有界、不可变的必要字段及ID数组，不能事后读已覆盖last_step／活world拼历史。最多保留一份最新派生源／准备任务及一份已完成旧DTO；不是为两份全设备报告另开额度，均计入§8总上限。新发布到来可取消／替换旧准备态，不排积压任务；已完成旧DTO带自己的publication／source_t和stale。仅派生封存／投影失败时，核心账仍有效，不清核心窗口或重记钱；对应派生栏标不可用。UI可旧，核心事实不能漏。

核心捕获、接纳、版本切换及派生封存／处理均计入§8，不能借“派生”把必须账目事实搬到后帧。原保存、时间锚、队列先后、业务推进语义不变。交易正确／统计完整／预算达标分别判定；发生gap的无故障压力场景不得算通过。

### 5.3 身份与生命周期

| 情况 | 固定行为 |
| --- | --- |
| 可信加载／接管／导入 | 新 epoch、清统计窗／明细／旧观测请求，从当前余额开账；不扫描 L 或磁盘历史补交易。来源不是恢复后的完整历史 |
| 普通在线／命令 | tick 键 `(epoch, round_index, k)`；命令在实际执行时分配 event_serial，不在点击／排队时分配成交。publication_id 在成功发布时单调递增；同 seq 多 tick 全接收 |
| pending／retry | 同候选同侧车同 serial，失败不计，成功只计一次；随后重复结果通知或 L 重放不另入账；不建立无限去重 Set |
| 成功新轮 | 新 epoch；从新轮可信余额／RP 开账，清在线窗和明细。重置不是经营收入／支出；保留原业务 L 不意味着导入旧现金。失败不清旧观测，retry 成功才清一次 |
| 导航／筛选／展开／主题 | epoch／segment／窗口不变，多页读取不消费；不因重建控件重新收集历史 |
| readonly／bankrupt | 仅呈现实际已发布数据，标当前状态；合法 L 重放仍只读。未实际推进就不加秒；不因停顿按墙钟淘汰样本 |

去重依靠有界待发布侧车、单消费标记／发布高水位及既有收据窗口，不保全历史 ID 集。观测 serial／计数若到其安全上限，另开统计段并披露，不修改世界 ID／轮次或静默回绕。

其中需归零的 publication_id／event_serial 到界时，须**另开观测 epoch及统计段**，不能在同 epoch 重用身份。event_serial 关联一次实际执行及其侧车；一执行内多类费用可共用 serial，以记录子项 kind／scope／目标区分，不以明细条数当执行次数。自动修理／救助虽在步后 world.t=k+1 发生，其现金归属仍为触发它的实际步桶 k，记录 `source=online/recovery` 及该步边界；手动命令归 open_cash(T)。不得仅按支付候选的 t 将自动费用错挪下一秒。

## 6. 在线 60 秒、当前秒、恢复与精确账

### 6.1 在线窗口与每场 n

一个全局环最多 **60 个已完成且发布的真实在线经营秒桶**。每桶仅含当时已启用场地；每场 `n_f` 等于环内包含该场的桶数（0～60），全局 n 是桶数。新启用场在完成下一 tick 前 n=0，不能复制其他场历史。发电暂停但经营实际走一步仍计一有效秒，真实 0 是样本，储能／科研／维修可能继续。

窗口起止用经营 t，均速除各自 n，n=0 写待统计；0/1/59/60/61 及同帧多步须精确。满 60 按最老**整桶**淘汰，前移该窗口 opening_balance；导航不清、没有经营步不按墙钟补零或淘汰。缺失报告须标断档并重开段，不能把不完整 tick 当完整样本。窗口包含所有已启用场的事实，单场卡片不能拿自己收入解释全球金币。

### 6.2 当前秒零时长现金与对账

世界 `t=T` 已成功发布的现金命令立即计入 `open_cash(T)`，界面可见、可对账，但**不计入闭合秒均速**。tick `[T,T+1)` 成功发布时，该桶并入此前 open_cash＋本步收入／维修等并 n＋1，另开 `open_cash(T+1)`。一秒内上万命令不产生上万个秒；尚无一秒也能查看即时收支，不除以 0。

保存失败时，此前已发布命令仍留在 open_cash；未提交 tick 的侧车冻结，不把二者一并撤销。全局及固定场别分类分别累计，并保持：

```text
当前金币 = 窗口 opening_coins + 闭合桶全部金币事件合计 + 当前秒全部金币事件合计
当前 RP = 窗口 opening_RP + 闭合桶 RP 净额 + 当前秒 RP 净额
维护后净现金 = 售电收入 - 普通维修 - 热维修 - 救助即时实际维修支出
```

详细列表裁剪不影响上述合计。购置／升级／土地／启用／退款／救助补差分列，不能混入售电或维护后净现金；科研花 RP，不伪造一次金币费用。桶前基线必须在该秒首个事件之前，不能由 UI 的最后一次余额倒推类别。

### 6.3 恢复尾部策略：固定采用聚合另列

**不采纳技术提案的恢复尾 60 逐秒采样。** 恢复按已有执行批次聚合另列，在线窗口在恢复后重新累计；无尾环，无把 last_report 均摊成 60 条，无将恢复秒称在线秒。这样不增加保存字段或 3600 步报告缓存，符合 FT-02 加载后统计重累积边界。

- 进入恢复时冻结旧在线段并标过时；以进入时已发布世界余额作为本次恢复 opening（已包含此前成功的当前秒命令，不能再记一次）。恢复进度显示“工作中／已提交”分区。
- 每批私有合计仅收实际完成 tick；保存成功累加到**当前一份恢复 episode 汇总**，附真实 t 范围／时长／场别／币与 RP 分类／前后余额；末批不足 3600 也按实际数。失败未发布批不加，重试成功加一次。
- 恢复中的实际经营收入按原模型执行；cap 外／未模拟／预测不造数据。恢复聚合账与 opening／closing 对账，不用实际余额差猜售电。
- 恢复结束（ready 或 bankrupt）只建立一次新在线 segment，n=0、open_cash 空、余额基线取最后可信世界；下一真实在线步才 n=1。只在恢复中成功重试一批不创建新 epoch、不反复清段。
- 最近恢复汇总另卡保留至下一次恢复替换，确认卡只关闭呈现。明细环可保留本 epoch 旧 segment／恢复来源，必须带来源标签；当前在线均速不混入它们。当前／最近一步若来自恢复必须标明，不能暗称在线 60 秒。

### 6.4 金额来源、符号与精确累加

固定 C 分类 12 个：下表 12 名；RP 分类 `research_gain`／`research_spend` 2 个。固定 scope=F01～F06＋global，不允许用设备 ID／nonce 变成无限分类键。实际模型给的是 C 整数费用时，按 µC 精确换算后冻结；收入按真实报告价，不按当前价重算。

| kind | 符号与实际来源 |
| --- | --- |
| sale_income | ＋；真实各场 `out.income_uC`，逐客户量×其**该步**价独立核验 |
| repair_normal | －；本次手动／自动启动后候选的 `repair.paid_C`；自动按 `auto_repairs` ID 取同候选，不能数量×现费率 |
| repair_thermal | －；本次热修实际 paid_C，与普通修分开 |
| aid_grant | ＋；真实 `aid_grant_uC`，不是售电 |
| aid_repair | －；同次 aid_device 实际 paid_C，只记一次，不再放入 repair_normal；维修完成 `repaired` 不重复付费 |
| build | －；本次实际 Catalog 购置费、目标 kind／field，执行时冻结 |
| upgrade | －；本次实际 from_level 对应升级费，不按展示时当前等级反推 |
| land | －；本次 eid 实际购地费及所属场 |
| field_enable | －；§3 实际启用费及 fid，FT-06 发布点提供 |
| layout_buy | －；本次 Layout.apply 实际 quote 的购买毛额，不用净额替代 |
| layout_refund | ＋；本次 Layout.apply 实际退款毛额，在 save 前冻结，不从删后设备或 L 猜 |
| single_sale_refund | ＋；单售实际退款；与 layout_refund 互斥，不能一笔记两个 kind |

RP 产出按真实逐台／逐场 `rp_uRP`，研究花费按实际研究命令（scope=global），均 µRP。移动、取消、开关、重放不推定收费；普通修取消不退既有费用。新轮只另开基线。每项来源和阶段以字段映射／实际执行载荷交证，不能只凭“余额差能对上”证明分类正确。

窗口累计的能量／金额／RP 可超过单值 int64：观测层用独立**规范有符号十进制字符串加减**，最多 64 位十进制有效数字（符号不计）；不把大值交给仅支持 int64 的原 Dec.parse，不修改经营 Dec 算术。均值存分子／分母并整数格式化。超过边界或非法输入标统计不可用／断档并从可信余额重建，不截断累计，不让展示溢出改变业务提交结果。

## 7. 散热、科研与实绩的解释边界

### 7.1 散热合计不是边量（IR08-06）

C 行显示**该 C 总能力／实际已分／剩余**，G 行显示**来自全部相邻 C 的总受冷量**及残热。关系线／关联 ID 只表达真实正交接触，设备对去重；不标“此 C 向该 G 给 X”或将 G 总受冷量复制到各 C 之下求和。现 `c_used/cooled_mH/c_adj` 没有逐边矩阵，不新增遥测或 UI 再跑共享算法。

当前几何关联与上一经营秒实绩分区标时点；移位、升级、科技／优先／启停改变后旧实绩可作为带原时点的历史，但不能冒充新配置已生效量。按 field_rev／相关配置及科技代次失效，只在下一真实发布恢复“当前配置下实绩”。不在每帧 hash 全世界来判失效。暂停没有自然冷却，100H 与刚超阈值、热坏手修／修后停机沿原规则。

### 7.2 科研机会成本不虚构收入损失（IR08-07）

展示“实际分给科研 X E／产出 Y RP”“当前未满足售电请求 Z E”和优先策略；不直接显示“损失收入＝科研耗电×当前电价”，不新增一份反事实预测。固定反例：产 24、客户需求上限 5、科研用 6，实际售 5、研 6、弃 13；取消科研仍最多售 5，不能说少卖 6 或少赚 6×价。研究仍以牺牲可用能源／竞争分配体现，不额外扣钱／能量或新增科研计时。

### 7.3 能量、时段与逐座守恒

每真实步核 `基础实际发电+燃气实际发电+放电=售电+科研+充电+弃电`，库存净变=充−放；上游弃电是总弃电子项不能再加。逐 U/R/S/G 真实分配加回场合计；N 仅标本场网段合计。跨时段窗口逐步加真实收入与 RP，不拿最后价／均价×总电。local 昼夜主题和 24 分钟经营日独立，前台／系统时钟主题切换不改市场和日照。

## 8. 有界存储、刷新与性能预算（IR08-04）

下列是**建议采用的可判预算，尚无实现／实测 PASS**。独立评审若不能采用须明确提出调整；实现不得静默放宽。A1 旧冷查豁免不豁免本层无界增长，也不授权 S2-c／1440 改造。

### 8.1 数量与字节上限

**槽数唯一解释：48是每场经营标量上限，41是当前已定义经营标量，14个C/RP分类另计；当前每场41＋14=55槽，预留上限48＋14=62槽，另global14分类槽。六场按当前344槽、预留386槽计（6×55＋14／6×62＋14），presence／身份／封套与余额等元数据另计字节，不藏进槽数或遗漏。** 此公式不代表未启用场要产生伪样本。

| 对象 | 硬上限／淘汰方式 |
| --- | --- |
| 在线闭合桶 | 60×最多 6 场，每场经营指标最多 48 个固定标量（本稿定义41个），另加14个固定C/RP分类槽；按整桶淘汰，更新 opening／closing，不丢对账项 |
| open_cash／恢复汇总 | 各最多 7 scope×14 类 C/RP；当前 1 份恢复 episode。命令多／恢复步数长只增精确数值，不增动态键或逐步数组 |
| 私有待发布 | Session 串行作业最多 1 份活侧车／冻结候选侧车（同对象转态，不叠存无限 retry）；布局冻结世界沿既有协议，不在观测再复制 |
| 现金明细 | 256 条环，最旧整条淘汰且标明已省略；不改变桶分类。批恢复按场／类别合并明细，不能为每 tick／设备造无限记录 |
| 最近逐座投影 | 仅 1 份全局最新投影；每设备最多 32 个标量＋有界邻接引用，不能保 60 份全设备报告。六场 bbox 总 2944 格、真实最终净地 1885 格，故设备数保守上界 2944；正交接触引用保守上界 4×2944=11776。该上界用于内存，不新增游戏设备限制 |
| 页面／查询 | 只缓存 1 个活动页 DTO＋1 份区域摘要；列表最大 128 行，事件最大 64 行，每次 DTO 规范 UTF-8 JSON≤512KiB；超量分页／缩短描述但不截金额／身份，不能随导航累积旧控件／闭包／world 引用 |
| 总大小 | 所有活观测数据＋私有观测侧车＋页面 DTO 的规范 UTF-8 JSON 总长≤16MiB；同源同夹具有／无此层的 Godot 静态堆峰值增量≤64MiB，排除基础 world／素材／GPU／导入缓存，报告测量法。JSON 量不是运行堆占用的替代证明 |

固定分类字段为规范串、整数、bool、短枚举、ID 或空，不含展开的嵌套 world。预算自检可在测试中完整计量，产品不能每帧序列化全部数据来“保证限额”。超限明确统计断档／错误，业务不回滚，不静默少记钱。查询 limit 校验，旧明细 cursor 被淘汰返回 truncated；不无限保留 cursor 对应数据。

### 8.2 成本与刷新目标

在同一 Mac、同 Godot／编译档位、同固定合法输入，有／无观测适配成对比较：

- 单次真实 tick／命令的**新增采集／合计**：p95≤4ms、最大≤16ms；不含原模型／保存耗时，但包含观测复制和大整数运算。
- 所有观测工作在一次Session pump及同一可绘帧内分别计量，均为新增总耗时p95≤8ms、最大≤16ms；一个帧里多次pump／命令／派生处理也按该帧总和核，不能拆调用规避。核心同步完整捕获／接纳或gap，不能分帧；仅派生按下方剩余预算规则跨帧，未完展示旧版本，不发布半桶。
- 一次有界DTO投影目标p95≤8ms、最大≤16ms；首次页面完整投影累计准备CPU≤50ms（不含引擎／导入／着色器编译，冷启动另列），每一切片仍算该帧总量，50ms不是单帧豁免。重型刷新≤5Hz，按publication／field_rev／selection／filter／rates失效；无变化不重算。另记真实首次可见墙钟延迟，不拿跨帧等候冒充计算耗时或隐瞒长期无新DTO。
- 状态、焦点、确认按钮和最终交易结果下一可绘帧响应，动作仍用最新 Session 校验，不能以 200ms 展示节流授权旧资金／目标。不得把原 KL-05-01 长阻塞记成本层超时或反过来掩盖新增阻塞，两种耗时分别披露。

每夹具至少预热 20 次、记录 100 次以上测量，给原始 µs、固定 p95 算法（升序第 ceil(0.95N) 项，1 起算）、max、计数／字节峰值、机器／源／参数。冷路径单列，不用均值替代 max；失败则定点返修或正式修订预算，不能先写“性能通过”。

#### 8.2.1 与现有8000µs业务预算的关系（R3）

**已静态核：** `session.gd:63`现有`budget_us=8000`，`_online/_recover`把绝对deadline交真实作业，完成步后检查；这是协作式软截止，不是原每帧必≤8ms的事实。保存、原命令／不可抢占计算／旧冷查仍可能越界，必须单列。

**选定“占用同一墙钟截止域，不预约追加8ms”方案。** 核心捕获／接纳在原业务点同步执行，自然消耗原deadline内时间；不重置／延长原deadline，不先扣一份固定预留，不改原队列／tick／保存／时间锚。p95 8ms／max16ms是**全部新增观测成本的待测上限，不是可在原8000µs之外再跑8ms的许可**；采集4ms、投影8ms、首次50ms不能相加成额外额度。

派生仅使用原业务／队列优先处理后的剩余可用时间或后续帧有界切片；同帧在pump外处理也计入总量。deadline已到时先让派生停，旧DTO继续标旧；不因派生准备延迟原提交、下一业务或原有让出。一个已完成业务所需核心捕获不可挂起等下一帧；不能完整完成则按§5.2在本次发布明确gap。已经发生的不可抢占超时照实记预算未达，不静默延时或用gap遮掩。普通载荷不允许靠持续gap“保性能”。

验证A=无新层、B=观测开／页关、C=观测＋活动页，同源同输入／经营钟／机器交替对照；产品关页仍采核心。除内部CPU／堆外，记录同业务序列的tick／保存／队列发布顺序、pending峰值、完成所需pump数／墙钟延迟。允许原有协作式让出而不改变经营结果；不得新增等待统计／派生的业务门、饥饿或按墙钟丢弃tick。新增成本超上限、常规gap或业务等待新层均定点返修；原KL-05-01单列，不以其或A1豁免抵账。

## 9. 可执行验收矩阵（全部待实现后逐项核）

每项关联固定源／内容 hash、驱动版本、独立期望、隔离档／argv／日志守卫／默认目录前后**元数据**、经营 t／发布 ID／设备或命令 ID、原始 JSON、截图与 SHA256。测试现有协议按受影响范围复用，不重跑整轮 P1–P4；不裸启包或读默认档内容。最终证据区分模型／Session／合成 UI／原生／真人，不互相冒充。

| ID | 必跑步骤与通过线 |
| --- | --- |
| V08-01 目录与采用范围 | 枚举 22 建筑／16 科技／6 场／17 扩建及别名，核五 JSON hash 不变；F01 自然开局及 F02 自然资格／启用／进场可玩，后四场合法夹具标明。灰卡可用于尚未满足资格的**真实功能**，不可掩盖未实现功能 |
| V08-02 启用／购地 | 缺资格、缺钱、同时多缺、合格、取消、Enter、双击、两次排队、队列满、保存失败→retry、成功／失败后重开；仅成功扣一次且正确净地，最新余额变更可拒绝；离开页面不抢导航。17 扩建条件／净格与费用逐表对照，不把整图格数当收费净地 |
| V08-03 基础账／时点 | 合法开局参考输入实际结算科研优先：24E=18E售+6E研，0.90C／0.60RP；报告 k／phase、发布 world k+1、页面及余额相互对应，再切售电优先。独立期望与原数据对照，不用同一投影函数互证 |
| V08-04 网络／机会成本 | 分别缺 N1～N4、上游／配电限流、无 U、低需求、科研／储能支路；允许多原因。额外固定 24/5/6 反例，界面不得显示科研 6E 等价少卖 6E／少赚其电价；页面无额外预测调用 |
| V08-05 固定价／时钟 | 六时段边界前后及跨 0 点取真实步；当前／下一价分开，历史用原 phase。只切主题不改经营结果；无 U-05 编辑／高价优先／价格效率入口，价格规则 diff 和五 JSON 均不变 |
| V08-06 单座／散热 | 两 U、混合 R、库存不同两 S、多 C 多 G、两 N；真实 ID 汇总加回本场，C 总已分／G 总受冷／关系线语义正确，无伪造边量；移位／升级／科技后旧样本标旧，下一步更新。不凭当前行序拼旧报告 |
| V08-07 窗口／恢复／生命周期 | 0/1/59/60/61，新增场 n=0→1，同帧多真实发布；无生产但实际推进仍计。切页不清；加载／成功新轮清，失败新轮不清；恢复跑实际 3600、7201 步跨批及末批故障→retry，对账汇总，恢复在线 n=0，下一在线步 n=1，无恢复假尾样本／cap 外数据；另必跑§14.1跨帧派生＋连续真实发布＋零tick命令反例，核心逐发布一次／故障分层，预算与副作用不可由旧DTO掩盖 |
| V08-08 现金／精度／零秒 | 12 类 C＋2 类 RP逐类实际来源，含自动／救助启动与完成不重复；跨场＋global 与余额独立对账。观测适配夹具在同 t 注入 10000 个合法金额发布包（明确是适配压力测试），明细≤256、n=0、总额不漏；另用受控经营钟跑至少100次真实 Session 零tick成功命令验集成，再推进一步闭合，仅 n=1。覆盖 int64 外累计／64位边界、明细淘汰 cursor、open 命令后 tick失败不回滚旧事件 |
| V08-09 科技 | 16 节点全部资格、全部缺条件、RP不足、成功重复；研究花 RP 事件只一笔，T1-01 后同类两台不自动升级，五主干真实解锁由 FT-06 场景贯通。节点定位／返回焦点稳定 |
| V08-10 身份／独立出售 | 按 §4 专项逐项测试，包括共享 layout_apply／排队路径不能绕过单售守卫，旧合法收据在目标已无／非ready重放、错误 ID 拒绝；目标以外每列不变、只退款一次、不发 A03。B1 冻结摘要／实时 mE／跨零再确认在新确认框仍成立 |
| V08-11 热／维修 | 正好100H／刚超、多 C/G、残热、普通耗尽／热坏、修中移位／取消／热修后暂停；时间用真实经营步，告警不自动停发，非 G 无修理。关联不按边数倍增，不把每个 G 合计重复归给每个 C |
| V08-12 发布／故障／多读者 | ready排队、recovering、halted、readonly、bankrupt；write/readback/rename代表故障，各10次失败重试后成功，事件／窗口仅一次，半世界不可见。两并存读视图＋原结果卡仍收到唯一完整通知，take 消费者唯一；加载不从 L 重建现金，旧重放不入新轮；另必跑§14.1跨帧派生＋连续真实发布＋零tick命令反例，核心逐发布一次／故障分层，预算与副作用不可由旧DTO掩盖 |
| V08-13 布局／焦点 | 基础全矩阵=1280×720／1920×1080 × UI100/125/150% × 昼夜=12档，四页均逐档测关键控件几何／文本／Tab／Enter／Esc。长金额、六卡、16节点、多原因、密集列表无必需动作裁切；地图75/150%＋模态／边缘设备做定点组合，披露抽样而非声称全笛卡尔。原生未验按 FT-11 待验列出 |
| V08-14 预算／只读／回归 | 六场合法密集夹具，验证 §8全部计数／JSON／实际堆／时间预算；0与60/61桶、同t大量命令、3600/7201恢复、10次失败retry、1000次四页导航后无累积。相同经营输入下有／无页面世界与收据相等，查询无新增磁盘／网络／经营命令／预测；直接测新增成本，不用模型旧卡顿冒充增量。原默认根只核元数据；另必跑§14.1跨帧派生＋连续真实发布＋零tick命令反例，核心逐发布一次／故障分层，预算与副作用不可由旧DTO掩盖 |
| V08-15 理解与剩余验收 | 固定内部整合候选，观察真实首次玩家找瓶颈、缺科技、热坏机，解释单座vs合计、在线vs恢复、两个时钟；FT-10/12组织至少3名、每人15–20分钟，记录行为／原话／偏差。人员不足标待验并交统筹决定，不用作者或agent代新人；不得为此提前交部分用户M2包 |

失效／失败注入不能伪造“自然经营已玩通”；适配包压力测试不代替真实 Session 路径。原生／Windows／睡眠等缺证据标待验，有明确 FT-11 项和恢复条件；本轮不启动它们。金额／ID／前置错误、重复交易、假实绩、查询改世界、新增无界内存或主要入口不可达为返修；执行未发生只记未验，不记游戏失败。

## 10. 完成映射、责任与依赖（IR08-05／用户 C）

### 10.1 M2 前的真实完成边界

| 工作包 | M2 C 决定下必须具备 | 后续不自动完成／签收责任 |
| --- | --- | --- |
| FT-08 | 四页可用、§3接口集成、§4单售、§5～8真实观测、原因／选择／焦点与对应证据；22／16／6／17全量查询，并接已实现的实际动作。不能只交HTML或目录灰卡 | PM 产品验收→独立测试复核；后续agent／用户体验由统筹组织。原生缺证单列 FT-11，不等于本页所有输入免验 |
| FT-06 | 两重点场 F01／F02自然主线／扩建／规划挑战；22设施真实角色、五阶段16节点、六场基础可玩／17扩建／六本地成就样例；后四场可合法夹具验完整功能，记录未走自然全程。场地启用接口先行 | 不因旧M3表述把后四场／其余建筑的实现推迟到M2以后；全六场深度平衡、月级内容容量／36正式成就与Steam实接并非本轮已证。FT-06执行者交实现／事件，PM和独立链验 |
| FT-10 | 新手教学可完成／跳过／重看，真实设置（含缩放／主题／减弱动态等已定项）、帮助与四页入口；实际保存边界及无效功能说明 | 不以静态帮助代替交互教程／设置；不把Steam云／音频等未实接功能画成可用。PM脚本＋执行者实现，验收链核真行为 |
| FT-07／B1 | 复用当前已验的源码行为；B1源修复／证据已关闭，本轮不重做，其库存／身份语义须在新增单售回归 | 旧4194d26a ZIP不含B1；不能给新界面沿用旧包身份。S10 NOT PASS／人工未验仍归FT-11 |
| FT-09 | 只使用已接定版资源并披露实际覆盖；颜色／焦点有可读方案 | 446/939非全接；focus181、lifecycle300等不冒称完成；35组合方案A／夜地貌缺口按原记录另裁，不在FT08顺手补图／改mask |
| FT-11／12、M3 | 收新源及内容hash、重导ZIP/PCK/成员清单／保护、整合与故障可靠性、原生／平台、真人回归 | 旧M3中的全套收口不因三任务前移而自动PASS；Windows／跨OS／真实硬件／长期体验缺项保留。需有验收或明确承接／用户豁免记录，不能由作者自行减门禁 |

**用户交付硬门：FT-08＋FT-06＋FT-10 完成并经过适用验收链后，统筹才组织新的完整 M2 包与用户试玩；不先交部分包。** 可以按模块设计、源验证和内部候选集成。A1 仅豁免旧 P-5/KL-05-01 冷查门（已知约20～31秒卡顿仍未达），不放行本稿新增无界成本；S2-c 未授权。C2 只转交既有原生遗留，不删新页验证。M2可测不等于正式上架、月级深度已达或M3结束。

### 10.2 O08-03～06 收口表

| 项 | 本稿固定处置 | 提供／实现／验证责任 |
| --- | --- | --- |
| O08-03 名称／内容身份 | 单独显示别名 F01田野小镇、F02草原牧地、F03针叶林地、F04山城街区、F05滨海港湾、F06江边城区；Fxx、旧数据名及mask不改，引用定版索引。所有页面同一映射，调试数据可保留原数据名 | FT-08展示适配；FT-06核目录／内容，统筹采用本稿时同步采用该映射；未来mask／占格变化另有版本与批准，不留给UI猜 |
| O08-04 逐座遥测 | 已有真实 ID 数组可用；C/G合计与边关系按§7，N无逐座流量明确合计；结构／科技变化旧样本标历史或待统计 | FT-08提取／失效／显示；无新边矩阵／反事实算法，未来新遥测另案；V08-06/11定点验 |
| O08-05 焦点／资产／设置 | FT-08所有自身入口有实际键盘链、状态／风险反馈；FT-09承接focus181／其余资产及35组合／夜地貌，FT-10真实主题／缩放／reduced_motion设置及帮助，FT-11新页原生／Windows证据 | 由对应任务执行者交，PM查需求／独立链查证；不以资产未接免除可达性，不以显示策略函数存在代玩家已可达 |
| O08-06 门禁／试玩 | B1源验已关闭；C规定完整三任务后出M2；旧冷查豁免和S10未验分列。首次玩家缺员／设备未连明示待验及承接，不转为PASS | 统筹安排依赖／审查／交付，PM产品验收，独立测试复验；不由本稿关闭任务／放行M2或承诺日期 |

O08-01 归 FT-08 单售小段（§4），O08-02 归 FT-08 Session观测／投影（§5～8）；这是本次 PM 收口供采用的决定，不再让执行者二选一。接口不可行须带具体矛盾返设计审，不可自行删动作／改账目范围。

## 11. 实施切分与交付要求（建议顺序，不是本会话派工）

1. 统筹固定实际采用版本／源基线；FT-06先交§3模型／Session启用接口与测试；FT-08可同时做四页只读壳及稳定控件ID。
2. FT-08单售适配＋共享执行守卫、发布侧车／有界观测＋对账压力；先接口／生命周期测试，再接页面。关键合同供独立测试会话审，不以PM作者自检代独立审。
3. 四页真实数据／操作接入，FT-06贯通内容／成就；FT-10接控件、帮助与教学真实事件。先验数据与交易，再验布局／输入／理解。
4. 定点回归／性能／故障和遗留说明交 review；三任务及适用门禁完成后，由统筹组织M2新包、独立链及用户体验；不重写旧包／旧失败证据。

每次交付给固定源、影响面、模块接口、字段映射（含实际收费取值点）、原始测试／独立期望、全矩阵与抽样标记、内存／性能计量、缺项承接。包交付时补 ZIP/PCK/成员 hash、隔离启动 argv、默认目录元数据与保护 final；纯源阶段不能拿旧包证明新增功能。异常停手保留原证据，无真实默认档读取，无凭据／不明个人信息。

FT-10稳定锚至少含 `region.field/Fxx`、`ops.field/Fxx/{flow,cash,risk}`、`research.node/T*-*`、`devices/Fxx/{id}/{select,upgrade,repair,sell}`、`layout/{save,apply,confirm}`；事件取实际业务成功发布而非按钮点击。教学进度持久化归FT-10/06既有合同，观测临时窗不可充当成就／教程的唯一事件源。

## 12. 修订与待独立复核点

v0.2 依据 IR08-01～07 及技术提案逐项固定：新增场地启用提供接口／单售完整顺序；现金唯一收集／在线、恢复、当前秒边界；预算／C完成映射；散热和科研反例；O08责任表。技术提案的共享交易、不可变DTO、实际毛额捕获、有界明细、当前秒桶方向采纳；以下为明确调整：

- 单售API增加显式fid，并要求共享执行／出队路径保留单售守卫，避免wrapper预检失效。
- 恢复不收尾60样本，采用聚合另列＋在线重累计（§6.3），不是两案留待执行者选择。
- 新增64位十进制观察数上限、数量／字节／实际堆和时间目标（§8）；它们待独立评审采用、实现后实测，当前不记达标。
- 技术提案**原读取v0.1**止于§4.5，其中预告的§5散热未在当时文件出现，本稿依据现源码及IR08-06自行明确语义，不虚构当时已交补章。

时点说明：最后静态核对发现同路径技术稿正在更新v0.1.1（已读其版本头与修订说明，原v0.1 hash也被其保留）；不是本稿原输入被无痕替换。**本稿条款自包含，不依赖补全稿中未完成核读的章节；不提前验收该在途补稿。** 统筹交独立复核时应另锁已交完整技术稿的实际版本/hash，与本稿对照；若有新冲突仅定点返审，不需重开整轮提纲。

**后续仅需独立定点复核本稿合同闭合性及预算可采用性，由统筹记录采用和派实施；本稿没有未定“任选其一”的执行分叉。** 35组合方案A／候选mask／夜地貌／真实平台及玩家证据等外部在案事项仍保留，不被“设计收口”关闭。

## 13. 唯一公开接口表（R-API／R1／R2；本PM合同为权威）

本节是§3／4／5各接口的**唯一键名／类型／语义源**。技术提案v0.1.2及后续接口实现／驱动须逐行同步；不得同时维护另一张公共schema。技术内部局部变量可另命名，但不得作为公共别名输出。字段有修改须回本合同版本化，不靠调用方猜兼容。

### 13.1 公共类型、顺序和成功含义

- `FId`=F01～F06，`DeviceId`=世界校验合法正整数，`selected_id=0`仅表示未选；`TechId`／`KindId`来自固定Catalog。`Hash64`为64位小写十六进制，`Nonce32`为32位小写十六进制。公开适配入口先查类型，不能把字符串数字／bool强制变成设备ID。
- `Reason={code:String,arg:Variant}`、`Reason[]`沿现结构／顺序，不改成裸中文。`Money`／`Quantity`为规范十进制串（`0`或无前导零的可选负整数）；观测累计最多64位数字，实际世界值沿原int64范围。`Cell={x:int,y:int}`均为场内**0起算**整数坐标。
- `CatalogIdentity={contract_version:String,sha256:{"buildings.json":Hash64,"fields.json":Hash64,"technology.json":Hash64,"economy-time.json":Hash64,"reference-cases.json":Hash64}}`，来自本次加载时已核内容身份缓存，不在每次查询读盘。
- 所有表列返回键必须存在；已知字段即使`ok=false`也返回，确实不能获得的可空字段为null，空集合为[]或固定零分类。不得用0冒充未知费／库存。字典键顺序不具有语义；下表**参数位置**、初地坐标／科技／明细数组的顺序具有语义。内部纯模型参数cat/world使用已验证对象。
- 报价接口顶层`ok`=当前查询无理由拒绝提出该动作（`reasons=[]`），**不表示成交、签发nonce、已保存或保证到执行时仍满足**。状态／资格／资金不足时`ok=false`，仍返回能读到的完整资料供解释。单售嵌套`quote.ok`／`quote.funding`仍是原Layout语义，可能quote有效而外层因状态／资金不合格为false；不得只看嵌套ok点亮成交。签发是不同操作，仍沿原FT-07的形状／qk／ready／单I检查，**不新增“资金必须充足才可签nonce”的门**；签发成功也不保证apply可成交，COINS_SHORT可保留I但不自动再执行。
- 执行／签发／取消接口的`ok`沿既有协议：签发成功只产生内存确认，apply／submit成功为实际业务成功或明确`replayed`；排队接受仍`ok=false`且含整数`queued`，详见§13.5。查询不写world，不签确认，不产生现金或经营秒。

### 13.2 唯一方法及返回键

| 方法（从左至右为位置参数） | 必有返回键与类型 | 原因／失败约束 |
| --- | --- | --- |
| `Commands.field_enable_reasons(cat,world,fid)` | `Reason[]` | 列全部适用缺条件；未知场单独UNKNOWN_FIELD，不能计算未知场价格／初地 |
| `Commands.enable_field(cat,world,fid)` | `{ok:bool,world:Dictionary,reasons:Reason[]}` | 键只有world，**没有world_candidate**。成功为候选，失败为原world且原输入不变；UNKNOWN_FIELD／ALREADY_ENABLED／TECH_MISSING／COINS_SHORT及原金额／校验边界，§3只启用一次 |
| `Session.field_enable_quote(fid)` | `{ok:bool,reasons:Reason[],fid:FId或null,enabled:bool或null,fee_C:int或null,initial_cells:Cell[],initial_cell_count:int,required_tech:TechId[],missing_tech:TechId[],coins_uC:Money或null,catalog_identity:CatalogIdentity或null}` | 只读；fee_C单位C，coins为µC。initial_cells为mask字符0的全部真实初地，严格y升序再x升序、唯一、无矩形推断；count严格等于数组长度及Catalog初地数，F02=64。required_tech为目录顺序的直接启用科技，missing为其未满足子集；未知场cells=[]／count=0、未知标量null。未加载可信world或被状态拒绝仍列原因，不伪造已启用 |
| `Session.submit("enable_field",[fid])` | `{ok:bool,reasons:Reason[]}`，仅实际接受排队时可再有`queued:int` | 执行路径／Session状态／FIFO16／pending／retry完全按§3；失败不将候选作为公共world返回，Session不泄露pending |
| `Session.sell_quote(fid,device_id)` | `{ok:bool,reasons:Reason[],field:FId或null,device_id:DeviceId或null,quote:LayoutQuote或null,stock_current_mE:Quantity或null,target_summary:TargetSummary或null}` | quote沿原Layout.quote结构／funding；未知／错误场及目标、BAD_DEVICE_ID、SINGLE_SALE_MISMATCH、原金额／资金及Session状态原因。有效但缺钱仍有报价／摘要；非储能stock_current为null，不是0 |
| `Session.sell_issue_nonce(fid,device_id,shown_qk)` | `{ok:bool,reasons:Reason[],nonce:Nonce32或null,quote:LayoutQuote或null,target_summary:TargetSummary或null}` | 沿原签发，增加单售摘要；NO_TRUSTED_WORLD／UNKNOWN_FIELD／BAD_DEVICE_ID／NOT_FOUND／BAD_QUOTE_KEY／CONFIRM_OPEN／NEEDS_RECONFIRM／NONCE_GENERATION_FAILED／状态及原报价原因。失败nonce=null；若能构建新报价／摘要可返回供再确认，但不签旧I |
| `Session.sell_apply(fid,device_id,nonce,confirmed_qk)` | `{ok:bool,reasons:Reason[],receipt:LayoutReceipt或null,replayed:bool,quote:LayoutQuote或null}`，仅实际接受排队时可再有`queued:int` | §4.2严格顺序；BAD_NONCE／BAD_QUOTE_KEY／BAD_DEVICE_ID／NONCE_CONFLICT／NONCE_UNKNOWN／NOT_FOUND／NEEDS_RECONFIRM／SINGLE_SALE_MISMATCH／COINS_SHORT／AMOUNT_RANGE／SAVE_FAILED／原状态及Layout原因。失败／排队receipt=null、replayed=false；合法重放receipt为原L深拷贝且quote=null，不再新建摘要或付钱 |
| `Session.sell_drop_nonce(nonce)` | `{ok:bool,reasons:Reason[]}` | 复用原drop语义：成功仅结束未执行确认；NONCE_UNKNOWN／PENDING_TXN或含既有queue编号的QUEUED拒绝。此处QUEUED是“原交易不可取消”，不是又接受一个排队动作，不因此新增queued键 |
| `Session.observation_view(fid,selected_id=0)` | **ObservationView**，根键／子项固定在§13.4 | 未知场UNKNOWN_FIELD、非法ID为BAD_DEVICE_ID；外场／已删除选择给NOT_FOUND并selected=null，不换成下一台。已加载但尚无样本不是接口异常，给waiting与n=0。失败同样返回根封套及可得元数据，不出raw world |
| `Session.cash_events(before_cursor=null,limit=32)` | `{ok:bool,reasons:Reason[],events:CashEvent[],next_cursor:String或null,truncated:bool,epoch:String或null,segment_id:int或null,publication_id:int或null}` | limit必须整数1～64，否则BAD_LIMIT且events=[]；cursor见下。非消费读取，不重新采集，不改序号／高水位 |

`LayoutQuote`、`LayoutReceipt`严格沿FT-07既有结构，不在本稿重命名／扩展持久字段。新增BAD_DEVICE_ID／BAD_LIMIT／BAD_CURSOR／CURSOR_EXPIRED及§3的ALREADY_ENABLED、§4的SINGLE_SALE_MISMATCH须接Reason中文映射；本稿不声称现源码已有这些新入口／原因。原模型／保存原因保留，不用新UI包装吞掉。

### 13.3 TargetSummary：冻结摘要与当前值分开

TargetSummary必有下列键；只由Session从**同一次报价的已发布世界及quote**构建，不能从图标、行号或UI各自拼风险：

| 键 | 类型／来源／显示语义 |
| --- | --- |
| `field,device_id,kind,display_name,level` | FId、DeviceId、KindId、String、int；真实设备及Catalog显示名，不用候选ID |
| `anchor,rot,cells` | anchor为Cell、rot为0～3整数、cells为当前Catalog占地实际放置Cell[]（y→x去重）；不是影子或包围矩形，孔不算占格 |
| `status,gen_on,repair_kind,repair_paid_C` | status为现G状态枚举或null，gen_on为bool或null；repair_kind=`none\|normal\|thermal`，repair_paid_C=int或null（非G不适用为null、G未修为0）。保留当时损坏／维修及已付费用损失，不估一笔不存在的升级退款 |
| `life_ms,heat_mH,stock_snapshot_mE` | int或null、Quantity或null、Quantity或null；只有适用的G／S有值。stock_snapshot是**本次确认快照**，非实时stock_current别名 |
| `refund_C,risks,quote_key,snapshot_t` | refund_C为原quote对目标的C整数退款估计；risks深拷贝原quote.risks且不重写其schema；quote_key为Hash64；snapshot_t为当时已发布world.t。普通磨损等可使实际退款不同，标签必须为“预计退款／快照” |

流程：`sell_quote`返回本次不可变快照；准备打开确认时调用`sell_issue_nonce`，用其成功返回quote／summary**作为该nonce确认框的冻结基准**。之后新一轮sell_quote仅更新专门的实时栏（如stock_current_mE／当前预计退款），不得替换原summary或改旧qk。正库存数量变化不改变身份，跨零按原qk再确认；`NEEDS_RECONFIRM`明确关闭旧确认、再次签发并用新摘要开新确认，不静默换。

`stock_current_mE`是**该次调用时**当前S库存的精确mE规范串；返回后是值快照，不是会自动变化的引用。执行时仍读取最新实际库存并丢弃，actual退款／风险按§4，不以summary冻结磨损或库存。签发失败能给出的新summary只作查看／再确认建议，不能假称已绑定有效nonce。

### 13.4 ObservationView及CashEvent字段

ObservationView所有根键固定为下表，不输出根级`current_field`或`device_actual`兼容别名；选中设备的实绩归`latest_step.selected_actual`。`information_projection`内部处理目录／设备列表分页，不向本二参数接口偷偷添加offset／page参数；如确需新增公开接口须另列版本变更，不让客户端猜。

| 根键／嵌套最低键集 | 类型与时点 |
| --- | --- |
| `ok,reasons,epoch,segment_id,publication_id,world_t,checkpoint_t,state` | bool／Reason[]／不含主机或凭据信息的观测代次String／安全整数／安全整数／经营秒整数／已知检查点秒整数／现Session状态String；无可信值时相应身份／时点可为null，不用0假充可信检查点 |
| `current_config` | null或`{field,field_rev,config_version,rates_version,world_t,coins_uC,rp_uRP,paused,priority,auto_maint,selected}`；field为本次fid，版本为仅内存安全整数，币／RP为当前发布世界规范串，三个场设置沿原类型。selected为null或下面定义的CurrentDevice，不返回全world或I。该配置可比派生实绩新，必须显示自身时点 |
| `latest_step` | null或`{field,source,publication_id,t_begin,t_end,phase,metrics,selected_actual,completeness}`；source仅online／recovery。metrics按§5.1的41固定标量；selected_actual为null或`{device_id,kind,sample_t,source,publication_id,config_version,rates_version,scope,values,completeness}`，scope=`device\|field`；其自带来源／时点可比核心旧，values精确键见下，不把当前行序串接历史。N只标field合计 |
| `window60` | `{field,n,global_n,t_begin,t_end,totals,by_scope,opening,closing}`；n=本场样本数、global_n=桶数，均0～60；t_begin/t_end为**全局桶区间**，global_n=0才可空，本场n=0另标waiting。totals仅§5.1允许累计的本场经营量，by_scope为7scope×14分类。opening／closing为该全局区间的`{coins_uC,rp_uRP}`，用全部scope对账，不伪造本场账户；当前open_cash另加 |
| `open_cash` | `{t,by_scope,opening,current}`；t=current world_t，by_scope同固定7×14，opening／current同全局币RP结构；只含该秒成功命令，完成tick时整桶转入窗口 |
| `recovery_summary` | null或`{episode_id,t_begin,t_end,simulated_ticks,field_ticks,by_scope,opening,closing,committed_t,complete}`；episode为本epoch内安全身份String，实际步／各场实际步为安全整数，合计和币RP规范串，committed_t是已成功提交边界、complete为账目完整bool。不能把正在算的候选余额混入；运行进度仍走原Session.progress()，本项不新增另一套调度 |
| `completeness` | `{status,reasons,last_trusted,core_status,device_projection_status,page_projection_status}`；status取valid/waiting/stale/gap/unavailable，三个分项同枚举，reasons为Reason[]，last_trusted为null或`{epoch,segment_id,publication_id,world_t}`。可core有效而派生stale；不得因派生坏重置核心账。根status为当前所请求展示的综合可用性，分项必须同时提供，不用单个0概括缺数据 |

`by_scope`固定7个键F01～F06／global，每个都固定§6.4的12个C＋2个RP键、值为有符号十进制串，未发生项为"0"；这只是分类槽，不代表未启用场有经营样本。window总量／恢复分类／完整性与对应publish版本来自核心；仅selected_actual／布局显示等派生可以旧，必须保留自己的source_t／publication身份。所有返回容器深拷贝或等效不可反写，不含可修改活对象。

读取接口ok只表示参数／可信来源可查询，不把completeness的waiting／stale／gap强行改成业务错误；即使ok=true仍须呈现分项完整性，不能当统计已通过。cash_events的空列表表示该读取范围没有保留明细，不等于该场从未产生收入。

无可信world时current_config／latest_step／window60／open_cash／recovery_summary一律null、根ok=false并有原因，不能构造假余额；可信但尚无样本时window60/open_cash是完整零样本结构，latest_step可null，status=waiting。`CurrentDevice`只含`{id,field,kind,level,x,y,rot,status,gen_on,stock_mE,heat_mH,life_ms,repair}`的只读规范化副本；repair为null或`{kind,end_t,paid_C}`，不传原嵌套引用，非适用G/S量为null。它不是world整行别名。

`selected_actual.values`按角色固定：G为`{out_mE,add_mH,cut_mH,wear_ms,cooled_mH,over_ms,heat_mH,life_ms,status}`；C为`{cap_mH,used_mH,remaining_mH,adjacent_generator_ids}`（真实ID数组）；S为`{stock_before_mE,stock_after_mE,cap_mE,charge_mE,discharge_mE}`；U为`{class,delivered_mE,income_uC}`；R为`{used_mE,rp_uRP}`；N为`{field_stage,field_capacity_mE,field_delivered_mE}`且scope=field（前三段实际为原out.b0+gas、配电为out.a，均是本场合计，不是该座分配）。class固定三客户枚举，field_stage为N1～N4；数值按§5.1的规范串／明确单位，status为现状态枚举，ID／寿命毫秒沿安全整数。只允许真实报告已有值／上述精确换算，不调用模型重新分配。

派生任务必须核请求fid／selected_id身份；旧DTO若不属于新选择，不得挂到新设备详情上，给null／waiting。单最新派生源及准备态共享受限数据，不另保留旧全局逐座表；可继续显示的旧页DTO仍受512KiB上限。current_config的币RP新、selected_actual旧时各自明确标注，不为“同版外观”重写已接受核心账。

**CashEvent唯一键集：** `{epoch:String,segment_id:int,event_serial:int,publication_id:int,source:String,t_begin:int,t_end:int,kind:String,scope:String,device_id:DeviceId或null,nonce:Nonce32或null,amount:Money,unit:String,cursor:String}`。末项cursor为该明细条的有界不透明读取定位；其余字段沿§5～6，单条是一个实际现金／RP分类，不能使用`signed_amount_uC`、`origin`、`field`替代amount／source／scope或将kind写成含糊`research`。

- source仅`online|recovery|command`；scope仅F01～F06或global。12个C kind的unit一律`uC`；`research_gain`为正／零、`research_spend`为负／零，unit一律`uRP`，不得把RP放进uC字段。其他种类符号沿§6.4，类别与单位非法是统计gap，不能自动换单位。
- 公共kind及by_scope值始终为**有符号净变动**，所以用这些键写维护后净现金时是`sale_income + repair_normal + repair_thermal + aid_repair`；显示费用若取正数绝对值才写售电收入减各费用。不得把已为负的维修键再减一次；金币／RP对账均直接加有符号类别。此为符号映射澄清，不改§6的人类费用口径或经济规则。
- nonce只用于真实布局／单售回执关联；零时长命令t_begin=t_end=T，经营／恢复按实际区间。自动修理／救助归触发它的步桶，不错挪到下一秒。聚合恢复明细可device_id=null但必须保留真实场／类别和区间，不能为省明细而丢分类总额。
- 返回events为最新在前，按实际接纳顺序的单调明细序排列；同次执行的多类／多设备按固定scope→kind→device_id顺序生成定位，不以某个kind重复当重复交易。初次cursor=null取最新limit条；before_cursor取严格更早项，next_cursor为本批最末条cursor，有更多才非null。
- cursor不透明，内部最多随256条环保留，不建立无限cursor表。被裁剪或旧epoch的cursor返回`ok=false,reasons=[CURSOR_EXPIRED],events=[],next_cursor=null,truncated=true`；格式错为BAD_CURSOR，非法limit为BAD_LIMIT。历史曾裁剪则truncated=true，即使当前返回非空；不得悄悄从另一个epoch／范围续读。

下列为**设计示例，非运行证据**；共同字段取epoch="example"、segment_id=1、各自真实event_serial／publication_id及cursor，device_id／nonce无关联时为null。每行对应完整CashEvent补齐共同键，金额不是显示C而是下列微单位：

| 情形 | source／scope／kind／amount／unit | 归属 |
| --- | --- | --- |
| 一步售电0.90C | online／F01／sale_income／"900000"／uC | `[k,k+1)` |
| 普通修理实际支付3C | command／F01／repair_normal／"-3000000"／uC | `[T,T]`，若自动启动则source=online并归其步 |
| 布局买入50C且退20C | command／F01／layout_buy／"-50000000"／uC；另条layout_refund／"20000000"／uC | 同执行身份两毛额，不以net−30C代替 |
| 单座实际退20C | command／F01／single_sale_refund／"20000000"／uC | 仅一条，不另记layout_refund |
| 一步产生0.60RP | online／F01／research_gain／"600000"／uRP | `[k,k+1)` |
| 研究实际花20RP | command／global／research_spend／"-20000000"／uRP | `[T,T]`，不是金币支出 |

### 13.5 queued与queue_id只做明确映射

**已静态核：** `_enqueue`现返回`res.queued=<正整数id>`并给`QUEUED.arg=id`，`ok`仍为false；无bool型queued、无公共queue_id。唯一完成消费者收到`{id,kind,cmd,result}`，以`id`关联当初整数queued；它不是又一笔交易。`queue_id`只是在UI请求上下文内为此整数起的本地别名，不出现在新增Session公共返回或持久数据中。

因此§3／4中的“按queue_id认领”精确定义为`UI.queue_id := response.queued`，通知时匹配`notification.id`，再看notification.result；不把ok=false且带queued视作失败重发，也不把排队当成交。drop拒绝的QUEUED.arg表示既有未决操作，不能当接受了新队列项。队列满没有queued；选择页面改变不能更换其fid／目标ID／nonce。技术稿如保留内部queue_id命名，必须显式标内部，不得要求现Session同时返回两个键。

## 14. 条款修订验收与统筹采用条件

### 14.1 R02-PUB定点反例（并入V08-07／12／14；当前未执行）

强制派生投影跨至少两帧，在连续两个真实tick之间成功提交零tick命令；真实Session运行和同pump适配压力分层，不能为反例擅改原队列执行先后。合法隔离夹具以已摆好参考链且coins=2000C、t=0为取证起点，**不是声称自然新档花1020C建链后仍剩2000C（自然剩余为980C）**。夹具具备所需科技，两步无坏修／救助，仍每步售18E／科研6E=0.90C／0.60RP；建造空地不改变原链，原始报告独立核此前置，不合则用匹配实际前置重新固定期望而非硬套数字。

| 真实发布 | 独立期望，不依赖投影函数互证 |
| --- | --- |
| 首步 `[0,1)` | 已同步接受n=1、sale_income=900000uC、research_gain=600000uRP；world.t=1，余额2000.90C |
| t=1在F01 (9,9)、rot=0建造一台原价50C的C1 | 仍n=1／t=1，open_cash.build=−50000000uC，余额1950.90C；首步报告即使被本命令清空，首步核心仍在，不等派生完成 |
| t=1再提交`submit("priority",["F01","research"])`（已是research） | 不增秒／现金，字段状态正确；界面重绘／两读者不重复加钱 |
| 第二步 `[1,2)` | n=2，闭合桶售电合计1800000uC、build=−50000000uC，open_cash为0；余额1951.80C，RP比初始＋1200000uRP。每publication只接受一次，独立账逐发布对齐 |

UI在过程中可保持旧完整DTO并标stale／来源t，当前余额用新world标时点；完成新派生时只按它封存的版本显示，不能读第二步活数据拼首步。记录每发布序号／核心桶／现金、实际raw结果、暂存数／字节、每pump及每帧µs、pending／队列推进，不只看最后余额。

追加四反例：(a)第二步保存失败→10次retry→成功，n=1及已发布−50C保留，成功后仅一次n=2；(b)首步核心捕获故障，world仍发布2000.90C，gap记录缺失区间并新段开账，**不补一条900000uC收入**；(c)仅派生故障，核心完整账不清；(d)连续新发布使旧派生准备被替换，最多单最新源／单准备和旧DTO，无raw报告积压。无故障案要求core有效、无gap且不丢事实；注入gap案单列，不算完整两步统计通过。预算按§8，常规载荷不靠gap蒙混。

### 14.2 R4／R5／R6采用记录所需的明确内容

以下是**供统筹记录的拟采用文字，不是PM已替统筹采用，也不等于用户新批准／实现通过**。独立定点复核通过后，采用记录须列PM v0.2.1及技术v0.1.2完整稿各自实际hash，不能只说“按最新版”。

| 条件 | 需在采用记录明确的范围／验收边界 | 未记录时处理 |
| --- | --- | --- |
| R4／O08-01（及O08-02） | “独立单座出售纳入FT-08，执行§4／13的共享事务协议；在线60秒／现金／恢复观测按§5～8／13实现。不是FT-07布局弹框的替代证明，未验不得宣称设备／账目页完整。” | 等统筹范围采用，不由执行者删除单售／观测或擅自改成后置。若改为单列任务，须正式记录依赖／M2范围及新hash，不能仍用本稿全范围PASS |
| R5／O08-03 | “采用F01田野小镇／F02草原牧地／F03针叶林地／F04山城街区／F05滨海港湾／F06江边城区六显示别名；所有页面统一。Fxx／原JSON名／mask／价格／存档身份保持，候选净地或G1占格不一并采用。” | 未采用前保持统一旧数据名，不半页新半页旧；不能把未采用的别名说成已落地。本表等待的是正式采用记录，不重新要求用户选一遍已确认美术方向 |
| R6／C及FT-06/10 | “不先交部分用户M2包；FT-08四页＋单售＋观测实际完成，FT-06的22设施／五阶段16节点／六场接入及17扩建、6本地成就样例完成：F01/F02自然主线深入验证，后四场全功能合法夹具基础可玩验证，不称自然全程。FT-10完成可跳过／复看／进度真实的教学、设置和帮助；三任务经适用链后统筹组织新源ZIP/PCK绑定及用户M2。” | 未完成项保持待验／依赖，不能用全量灰卡、静态文案或旧M3标签减项出包；如调整三任务边界，须具体记录变更，不由本稿自行放行 |

R6的FT-10“设置／帮助完成”具体沿`research/2026-10-19-FT06-FT10-outline.md` §3.3：窗口／1280×720及1920×1080可读、UI100/125/150%、reduced_motion真实生效并另存设置；本地06–18自动主题＋会话临时覆盖且重启回自动；当前有效快捷键／帮助、真实保存故障／恢复／退出说明、版本可查；没有音频不造有效音量，本测试版Steam云未启用须明示，不因帮助页实现便声称云／导出或平台验证通过。设置不进经营世界，教学不发资源，不以打开页面作为完成事件。

A1旧冷查豁免／S2-c未放行、C2原生遗留交FT-11、Windows／真人待验、35组合A／focus181／夜地貌等保留继续按原记录，采用本稿不关闭它们。M3仍承接整套可靠性／长期内容／平台和整合，不自动PASS；C2不免新增四页的合成／原生覆盖登记。采用后再实施、实现后产品验收→独立链，PM本轮不派工／合并／关闭／放行M2。
