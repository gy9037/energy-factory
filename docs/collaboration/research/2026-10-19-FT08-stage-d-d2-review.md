# FT-08 Stage D D2 定点独立复核

日期：2026-10-19。**结论：通过，限本批 D-C02 协议变体及 QS/QC 成交／关闭／重放证据。无必须返修产品或补跑 D2 的项目；一处低级别、非阻塞取证口径注记见 IR-D2-01。** D-C03／D4不在本次复核范围；Stage D、FT-08、M2未因此通过，不自行关闭、合并、开后续运行或出包。

本审未参与D2实现、测试制作或自查；沿前轮独立验收链，按 Standards／Spec 两轴检查。**未启动游戏、引擎、parser或runner，未读用户／默认档内容**；Python仅复算既有归档，Swift ImageIO仅读取原PNG。仅新增本报告及自有研究证据，无代码／测试／旧报告或证据修改，无commit／PR。精确后端模型／session无本轮可核字段，记未知。

## 1. 固定对象

| 对象 | 本审核实身份／边界 |
| --- | --- |
| 交付 | **`740c7c7db358f007697a6eb56b7b93f5659de427`**；初读HEAD一致、tracked clean |
| 报告 | `product/energy-factory-formal-f1/docs/verification/FT08-Stage-D-D2.md`，**7,606B／SHA256 `c66ae323a032c0beb616bb5a88af22345108196f2658462f6bbcb83bb9eb17db`**，当前字节等于固定Git blob |
| 协议通过源 | **`91577b0f2aa7670bc2de74c4071951931c132f1c`**；`run-20261019T145515Z-d2-protocol-r2/protocol-01`，849/0、16例 |
| QS/QC通过源 | **`a35b8845c6d21ce1eda50d7c54d2949047348ae6`**；`run-20261019T150132Z-d2-integrated/queue-01`，93/0；本目录仅parse＋queue，未重跑protocol |
| 原失败 | `96371473e7babcd820157fd2c7e7cf8eabdb101b`；`run-20261019T144932Z-d2-protocol`，脚本中止、无完整内部result计数、final=false |
| 判据 | 合同v0.2.1 §4／V08-10，Stage C D-C02，以及`docs/verification/FT08-Stage-D-D2-plan.md` §4–6；原QC-Q0/H0与所有旧门禁不变 |

运行证据路径均在产品`docs/verification/evidence/ft08/`。审中HEAD新增到 **`7789a37ee03ddbdb265cc3689bc7f87f2cdec7e0`**，只增加`FT08-Stage-D-D3-plan.md`；D2源码、报告、测试和被验证据身份未变，收尾tracked仍clean。本结论始终固定740交付及上列两运行源，不采用新D3计划或开展D3复核。

## Standards

**确定规范违规0；一处非阻塞口径注记，无需单列的代码气味。**

- 相对`5d028f5f`，产品源码、内容、资源、配置及包**零diff**；只新增`tests/formal/ft08_d2_runner.gd`。旧测试、RecordingSession、共享runner和Q0/H0未改。三份运行快照各106个src/tests/content文件独立对Git核实，合计318份，均无overlay。
- seed中的科技／资金、初始库存、坏机状态是明确声明的合法测试前置，先World.validate、真实commit及正常boot；没有冒称自然成长或运行中改world。变体由真实Session命令／经营步产生，未赋伪job／queue／pending、改qk或暂停自然出队。
- 首轮修正合法：旧测试在T5误判end_t=5的维修已完成，旧确认实际仍有效且出售#1，再选择已删除目标而崩溃。原诊断payload SHA匹配，T5含`sold=[1],net_C=0`收据；新测试处理tick-start k=5后再查发布T6，thermal同理至T11。另将未购格改为合法(3,2)→(3,6)，增加目标存在和异常即停，**未把NEEDS_RECONFIRM改成允许成功**。原脚本错误／FAIL保留；这不构成对任意非法控件调用鲁棒性的通过声明。
- 作者归档`drivers/audit_d2.py`**未执行**，报告及source-bindings明确如此；本审没有执行或回写它，更未把文件存在当作者audit PASS。本审自行复算另留研究产物。

**IR-D2-01／P3／非阻塞：默认对照的测试名称略宽。** `ft08_d2_runner.gd:404–410`只保留九个现金业务键：source、t_begin、t_end、kind、scope、device_id、nonce、amount、unit；除epoch／cursor外，还不比较segment_id／event_serial／publication_id。`:509`名称“except epoch/cursor”不足以描述该白名单；`:510`比较的是`_result_summary`，并非全部返回键。交付报告第35行已列明实际现金字段，本审按**完整世界／执行前世界＋返回摘要／实际收据＋九个业务字段**接受。后续收尾引用或测试文案应按此限定；不声称默认事件全部版本元数据或所有返回键完全相等，不据此要求产品返修或D2补跑。

## Spec

**新增确定契约缺陷0，D2所派范围通过。**

### 2.1 协议16例及退款／风险

独立从原`results[]`重数 **849/0**，16例完整到达结束；16个required mount均绑定真实Session／观察器、health=true，最终硬门通过。原JSONL **238行、119对entry/exit**与逐mount归档逐条相等，调用身份完整配对。没有用台数／余额或末尾PASS代替原始比较。

| 分组 | 独立核对的实际证据及期望 |
| --- | --- |
| **ZP 零→正** | S1 #9真实经营一步由0变**12000mE**，实际charge>0；冻结摘要仍0，实时栏12000；STOCK_LOSS从zero变nonzero，原qk变化。旧确认NEEDS_RECONFIRM、I结束，无world／L／events／disk／publication出售增量；再次显式确认新摘要后只卖#9。 |
| **SR／SU／SX结构** | SR真实移动别台C，COOLING_CHANGE风险和完整qk变化；SU同场远处移动也按完整场身份保守重确认，不以“无关”放宽。SX只改F02，本场qk稳定、原nonce成交；其他场实际新位置在成交前后保留。拒绝后新签意图取当前布局，不把别台移回旧位置。 |
| **L等级** | S1分别真实0→1、1→2升级，原占地不变、qk变、旧确认拒绝；新等级摘要正确，退款仍**30C**，未返已付升级费。 |
| **R维修六支** | normal／thermal各start、cancel、complete；实际repair对象／condition身份变化须新确认。未修／维修中坏机退款0；normal完成发布T6、thermal完成T11后按执行寿命退款，分别**36／35C**，热修残热／寿命未被测试重置成满值。 |
| **ST S2／S3** | 两类各一座L0真实单售，原库存**123456／234567mE**、退款**240／320C**；四格cells独立按固定JSON与实际anchor核对。STOCK_LOSS为nonzero，库存不补偿；仅本代表rot=0，不冒称全旋转／等级矩阵。 |
| **CTRL排除项** | S1正库存变另一正值、G1正常磨损及实际余额变化，qk均稳定、冻结摘要不变、原nonce可成交。按执行边界库存／寿命结算，未把所有经营变化都归重确认。 |

本审用规范排序JSON独立重算各记录`key_doc→qk`及`items→intent_hash`，与实际报价／冻结意图报价一致；不是仅判断两个字符串是否相同。

对协议16次及QS一次、共**17次成交**，本审从固定JSON的退款比例／原价／寿命上限独立算实际整数C退款，重建“删除指定ID、加退款、目标场field_rev＋1、原格式L收据一次、正常seq＋1”的**完整执行边界world**，与原after世界逐值相等。其余每台原始列、异场、RP、科技、next_device_id均保持；单次新增现金事件恰一笔single_sale_refund（含零退款），金额uC、nonce／目标／scope／source正确，layout_refund无双计，publication只增一次。拒绝比较从变更已完成的执行前世界起算，不把先前升级、维修或经营费用当出售副作用。

### 2.2 QS真实多帧与QC关闭／重放

原 **93/0**重数一致，一个required RecordingSession挂载健康；默认Session为另一个明确直接创建的真实基类对照，不冒称第二个观察挂载。队列原JSONL **14行＝6对调用＋drain_peek／drain_return**，与观察归档逐条一致。

1. **真实前置**：F01暂停、S1 #9为零库存；F02经Commands启用／建完整链，正常耗尽G1、零现金、自动维护关。真实保存／boot后从键盘进入设备页、选#9、独立确认；固定nonce仅作两Session的可比输入，不伪造队列。
2. **真实跨帧**：budget_us=0用于切片，实际记录`job=online, progress.phase=probe`、发布T0／候选T1。真实Enter接纳返回**ok=false、QUEUED、queued=1**；队列只有原项，原接受根**root_id=3**。不是凭预算值推定已跨帧。
3. **自然执行**：只读changed探针在tick已发布T1、job空而原queue仍在时抓取执行前世界／qk／现金；不改队列、不执行命令。主控自然帧推进**15次**后成交；唯一出队根为**root_id=5、origin=queue、queue_id=1、accepted_root_id=3、layout_apply**，原nonce／qk／intent_hash／目标9完整关联。执行前原冻结意图仍仅sell #9，qk稳定；收据sold=[9]、moved/bought=[]、net_C=-30，单退款30000000uC。没有手动调用_online_done／_run_queued。
4. **关闭不取消／不重发**：确认自动清空后真实Esc关页；关闭offset为8，trace未新增UI根，原queue身份不变。自然drain属于后台根，不算关闭发出的请求。成交后从原入口重开再关，原目标不再选中；整个接受后窗口无新UI根或queue_id，保持真实可达**零根**路径，不伪造_sale凑drop。
5. **合法重放**：显式API同nonce返回同收据、replayed=true；world／events／本隔离目录world文件SHA／publication前后均不变，无第二次退款。重放根标calibration，未混作UI关闭或第二次成交。
6. **默认Session**：独立目录真实commit／start，实际脚本为`src/formal/session/session.gd`；同seed、双钟、固定nonce和预算，经**14次Session.frame调用**自然完成。完整最终世界、真实执行前世界、实际收据及成功／非重放摘要、九现金业务字段一致。本审另核default完整收据等于观察侧L收据；不证明所有元数据／返回字段相等，也不把15与14的差异解读为性能等价或不等价。

因此本批补上的是原Q0之外的**queued后成功成交及关闭不重复退款**。原Q0的合法NEEDS_RECONFIRM、H0冻结与旧测试／证据均未改，不要求把它们改成成功。

## 3. 索引、失败保留与图像

本审全量重算**新3个run的174项**（52／60／62）＋D1及更早**2388项**，合计**21个run、2562项**，SHA／字节／路径集合均匹配；旧18份索引身份与前轮独立封存表一致，所有旧final状态保持。源码三快照318份逐字节等于各固定Git；产品／旧测试零diff。协议承接文件的raw及wrapper完整SHA正确，明确cross_version；849与93不相加成同源全量。

首轮脚本错误`kind`及stderr／argv／诊断隔离档原件存在，final=false，wrapper的checks／failures为null，不伪造完整检查数。r2与queue两个final=true，默认根／OS元数据、HOME canary、固定输入保护为真；这些保护项不抵消首轮失败。真实argv为固定App＋sandbox-exec＋独立verification-dir／scratch／log-file；两成功wrapper无未预期stderr／watchdog。作者的未执行audit没有被本审新增文件改写。

**8张原PNG**（首轮2、r2四、queue两）全部独立核hash、PNG CRC／解压／1280×720尺寸，并经ImageIO重建像素取样，8/8通过。全尺寸目视成功run的**6张**：ZP冻结0／实时12000、S2／S3四格及精确mE／退款／丢弃说明、QS原确认及关页后30C保存通知。与原JSON相符；请求根／重放不能仅由图片证明，以上另核trace。未重做D-C01矩阵，不声称全部新弹框组合、自然成长、原生／真人／Windows或性能通过。

本审产物：[汇总](FT08-stage-d-d2-independent-evidence-20261019/summary.json)、[3452项静态／归档断言](FT08-stage-d-d2-independent-evidence-20261019/checks.json)（0失败，非新游戏测试）、[索引重算](FT08-stage-d-d2-independent-evidence-20261019/index-recalculation.json)、[原结果与trace重数](FT08-stage-d-d2-independent-evidence-20261019/raw-result-recount.json)、[17次退款／收据重算](FT08-stage-d-d2-independent-evidence-20261019/sale-recalculation.json)、[首轮诊断档核对](FT08-stage-d-d2-independent-evidence-20261019/initial-failure-check.json)、[像素解码](FT08-stage-d-d2-independent-evidence-20261019/png-pixels.json)、[目视范围](FT08-stage-d-d2-independent-evidence-20261019/visual-samples.json)、[自编只读脚本](FT08-stage-d-d2-independent-evidence-20261019/audit.py)。

**两轴计数：Standards确定违规0、非阻塞注记1（最高P3，IR-D2-01）；Spec新增确定缺陷0、无最高项。D2定点通过，D-C03／D4及Stage D整体验收继续待验。** 交统筹复核，本次为完成通知，无需回复。
