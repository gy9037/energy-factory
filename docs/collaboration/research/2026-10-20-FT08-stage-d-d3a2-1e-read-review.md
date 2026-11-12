# FT-08 D3a2-1e READ 独立复核

2026-10-20（北京时间）。

**结论：保留。五组功能证据可按两源4075/0限定承接；确定产品／测试缺陷0项。保留1项已披露P2验证缺口：动态磁盘／网络IO未验，阻塞READ整体通过。** 不把工具通道不可用判成产品已失败，不以静态调用图、文件未变或无预测计数替代零IO证据。无需先改产品消错；旧notify29/2、final FAIL及R2 final INCOMPLETE均保留。不自行关闭READ／Stage D／FT-08或放行M2。

本审未参与执行、夹具修正或作者自查；按code-review流程分别核Standards／Spec，并独立复算原件。**未启动游戏、引擎、parser、runner、系统跟踪器或执行者oracle／audit，未请求／改变权限，未读用户／默认档内容。** Python仅处理固定Git／归档SHA／JSON／精确整数；ImageIO仅解码归档PNG。仅新增本报告及自有研究证据，无产品／测试／旧证据修改，无commit／PR。精确后端模型与session无独立可核字段，记未知。

## 固定对象及身份更正

| 对象 | 独立核实身份 |
| --- | --- |
| 交付／检查时HEAD | `b3089cd004d83d0ce4f3f9b742afdfa1bd881a82`，tracked clean |
| 唯一被验报告 | `b3089cd0:docs/verification/FT08-Stage-D-D3a2-1e.md`，**38,332B／SHA256 `73be329b0b946c4de242c6875e73540a52f49e2914fd22731f718ab2dafe8b7a`**；磁盘等于固定Git blob |
| 被更正预稿 | 38,048B／`e978fb1df17e579ada3c7330a5c538597b5ee078e64a05ecef09843163c4cfe5`为统筹首条引用的提交前预稿；后续明确更正，本审按固定blob改绑。未持有该预稿字节，不声称核了其内容diff |
| 产品 | `88eb781128dbb8a40ae64426c79bc59883eee646`；两个运行源与最终交付的产品路径均零diff |
| 计划／判据 | `dba9d330`固定READ计划（23,991B／`7253ec72…0452`）、D3a2总计划§7、采用稿v0.2.1 §5.1／§13及V08-12／14；Q/U/C解释稿8,366B／`b107f7c2…5852`联读，独立检查其边界是否与源码／合同相符 |

产品`docs/verification/evidence/ft08/`内两run的原始计数：

| 运行源／run | job与独立重数 | 本次使用 |
| --- | --- | --- |
| `4ec2810b9712c9e5af4f420208f70a0b4f35c989`／`run-20261019T205100Z-read` | dto **3019/0**、cursor **691/0**、browse **148/0**、predict **47/0** | 前四合计3905/0 |
| 同上 | notify **29/2**；final **FAIL; STOP**，IO未执行 | 保留原失败及级联，不并入绿色功能数 |
| `b7c10dd34e20dedbc64a65820e16c32453a2cbdb`／`run-20261019T205800Z-read-notify-r2` | notify **170/0**；IO能力预检 **NOT RUN**；final **INCOMPLETE**、functional_integrity_pass=true／pass=false | notify采用；IO不通过 |

**3905＋170＝4075/0为分源功能结果，不是同源六job全绿。** 逐份重数`results[].ok`，与封套、stdout一致；两次compile不混入功能数。

## Standards

**确定问题0，硬规范违规0，实质Fowler气味0；本轴最高严重度无。**

- `git diff 280efb56...b3089cd0`仅新增三份READ测试及本批文档／新证据；产品`src/content/assets/builds/project.godot/export_presets.cfg/formal_main.tscn`相对`88eb7811`零diff，合同／五JSON未改。旧证据无修改／删除。未引入产品seam或第二套公共接口。
- 完整读取323行READ runner、49行OperatingStep探针、35行整数oracle。`ft08_read_step_probe.gd:6–49`逐属性adopt、检查相等；11个覆盖方法各一次原参`super`，原值／返回不伪造，内省仅作测试记录。探针没有造job、cache或queue。动态正控由原Session真实经营取得，不用永不工作的空探针证明零调用。
- `b7c10dd3`仅READ runner **+5/−1**，合法预存夹具加健康G2／t1079，移除原F01暂停，使原forecast真实跨帧。原8000µs、多帧／QUEUED及自然drain硬门未降。13个承接函数的完整原始字节两源相同；另按登记采用的“去`func `前缀、末尾单换行”文本框架重算13份指纹一致，未将该指纹误写成整个原函数blob SHA。
- 两run各129份src/tests/content快照，**258份**逐份核大小／SHA／固定Git，无overlay；guard、独立verification-dir／log、互斥clear、HOME canary拒读写、默认目录仅metadata／contents_read=false及final保护在案。本审未访问默认根，也不以这些保护材料冒称系统调用全追踪。
- 已执行与未执行分开：原notify失败、空trace、IO通道exit1及R2整体pass=false均保留，符合锁定规范§19／21／23。初稿身份更正有固定blob可核，不因旧预稿已被覆盖额外判产品问题。

## Spec

**功能确定缺陷0；验证残留1项P2（IR-READ-01）。本轴最严重P2，READ整体保留。**

### DTO：嵌套突变隔离和两个读者

`ft08_read_runner.gd:36–60,70–103`在两个真实Session控制组分别测试waiting、实绩／非空恢复、真实priority变化后stale、既有query-failure seam、实际write失败HALTED／非空pending。合法seed经World.validate、Codec／真实Store提交后正常boot；维修由原submit创建，未手填DTO。

每状态／所选ID32轮，两读者并存；读者A递归改写全部dict／array及叶值后，保留B与后续新查询都必须等于改写前快照。归档有**46个ID／状态正控，共1472轮**，本审逐份按独立递归规则核A确实被改写，并核before=after的完整world／核心账／pending／I／L／queue／自有文件。ID10实际维修嵌套与非空两秒恢复摘要、冷／热selected读取、错误参数及派生失败后的null／旧来源分支在案，没有用空DTO撑全部断言。

两个控制组最终HALTED业务字段逐项一致；原`life_compare`的完整world没有排除字段。不是只看现金或台数不变，也未要求允许更新的query计时环／单座缓存保持整个实例字节冻结。本项不扩成所有状态组合或PUB／REC已验全集重跑。

### cursor：130真实步、256淘汰、API64与UI32

`read_cursor:105–148`逐次受控钟+1秒、原frame泵实际Session，未直接调用内部tick、改checkpoint或SAVE_EVERY。按固定JSON初始offset360／06:00早高峰独立以Fraction核130份原报告：G1 24E−R1 6E＝18E售电，每秒**900000µC／600000µRP**；合计**117000000µC／78000000µRP**，余额**2117000000µC**，worldT130／ckpt120。

实际260条收入／科研事件保留最新256。本审核四页各64，cursor全唯一、链接严格取上一页实际opaque cursor，不解析其内部编号定义正确性；完整倒序集合等于保留ledger，事件范围为实际t2至129、类型／金额／来源／publication与独立130步相符，裁去较早四条而非裁掉累计。60桶窗口仍有**54000000µC／36000000µRP**，n60。

UI三页各32与独立256集合的连续切片相符，原正文32行逐条核时段／来源／金额／单位；默认32、limit1、五项BAD_LIMIT、五项BAD_CURSOR、真实最早淘汰及新epoch CURSOR_EXPIRED原断言成立。真实shutdown／新Session加载后n0／无旧明细，不从L补历史。该重载产生**第二个required mount**，已计入本审最终总数。

### browse：四页、64＋4、筛选和隐藏选择

`read_many_seed/read_browse:150–241`用原Commands扩地／启F02／布置68设备，再由原维修命令取得修中状态。原结果的第1页IDs1–64、第2页65–68与独立种子集合相符。22类型和6状态共28记录，本审直接遍历原world按合同字段计算匹配ID／数量／排序，与actual及expected逐项一致；不调用被验`_matches`算期望。未在夹具出现的类型为空正控，不称22类都有实体。

原四页实际显示／刷新，真实OptionButton选择信号触发筛选；选择ID1被隐藏后仍1／有隐藏提示，切F02才清0。清筛选、翻页、关闭／重开后完整业务核心不变；没有额外签nonce、apply、研究或启用命令。这里为合成控件／方法路径，不冒称原生键鼠；不扩成12档或筛选笛卡尔全集。

### predict：透明OperatingStep正控与无预测边界

`read_predict:244–269`两个控制组都由原经营步取得 **begin=1、advance=1、_collect=1、_aid=1**。随后每组160对同步DTO/events查询，无await或中间证据写盘；Q后及四页刷新后计数不增、forecast／candidate／probe计数为0、原cache内容不变、完整业务核心不变，默认Session完整业务对照相等。

本次动态cache是空字典，不能写成已量测所有非空forecast cache身份场景。静态追读Session查询→Observations→Projection／World／Big，以及壳刷新→Text／Tech／Commands原因查询／Econ.rates，支持查询不进入Flow／Thermal／预测／经营路径；没有把实例探针说成全进程静态函数hook或OS IO监控。该限定证据足以承接本次无预测功能项；成本／1000次导航／内存仍归D3b。

### notify：真实forecast、自然drain和原Main唯一take

R1在原8000预算下一泵完成T0→1，没有真实多帧job；原发断言失败后提前返回，完成门级联，原trace空，无QUEUED命令。两份真实generation与此一致。这是未取得前置，不是产品错误；R2更换合法夹具后保留原期望。

R2原件首泵world仍T1079、原job为online／forecast、forecast_tick9／window1440／work13／budget8000。原Main priority→sale真正接纳 **queue_id1、root1**；原自然drain观察到peek／return，实际执行为 **origin=queue、root2、accepted_root_id1**，参数仍`[F01,sale]`。未手填_queue、暂停作业、改预算、先take再放回或直接伪造结果。

六条Main阶段记录为两组三阶段：命令前两读者看到相同DTO／events及非空结果，原`super._command_results`后数组空、notice含“排队第1号／售电”；恢复前两读者看到同一完整通知，command take不清恢复数组，原Main后恢复数组才空且recovery_records收到整份6秒。实际T1080→1086、summary complete／6秒，两读者、开关卡／浏览后核心账不变。原Main是产品源码中两个take的唯一调用方；未扩大为任意进程／第三方插件的全局take hook证明。

绿色五job合计 **8 mounts／6 required、14 trace行**；含旧失败notify的全归档为9／7。14行中12行为submit入口／出口、2行为drain关联；逐call及关联身份均核，动态方法只submit，不声称十入口全覆盖。required绑定／基类／health／最终门通过；两个默认mount明确explicit_default、无观察器trace。

本审先前漏计cursor重载mount而提出计数P3猜测，已按原件纠正并撤回；**固定报告8／6本来正确，不计为交付问题**。自有审计中止及修正记录保留。

### Q／U／C与首建资源：能证明什么

独立核源码：`Session.observation_view/cash_events:321–329`为同一Observations只读转发；`information_shell.gd:172–176`首次open才_build，`field_thumbnail.gd:13–21`在setup加载本地美术。**C建壳资源装载不等同Q数据查询链IO**，当前合同将两者分列合理；不因此放过UI网络、业务保存／锁写、历史扫描或每页重读目录。

首建原件PID45611、_built=false→true，单调ticks区间3826949→4120123µs，差**293174µs**；wall3826→4120ms，差**294ms**。原键名cpu_us实际上来自`Time.get_ticks_usec`，报告已明确纠正为经过时间。不能拿294ms直接判首次投影CPU≤50ms失败，也不能据此判投影预算通过。

六缩略图实例和持有路径在同壳reopen不变：F01／F02整图PNG，F03–F06持有三类既有terrain SVG。**5个唯一资源文件**本审核字节／SHA与固定Git一致；用途及首建路径可核。它们是持有资源身份，不是系统调用事件。本次只知壳冷／同壳暖，资源缓存／系统页缓存冷热未知；无独立资源CPU／投影CPU／峰值内存量测。不得隐去首建后宣称首次open零IO，也不把全部PCK读取泛称美术资源读取。

## 问题清单：IR-READ-01／P2，动态IO验证未闭合

**判据：**采用稿§5.1“查询不IO”、V08-14“无新增磁盘／网络”，固定READ计划§5.2及Q/U/C解释稿§2要求有效通道、目标PID、读写／必要mmap正控，网络须另有覆盖与loopback正控，归因／丢失情况可核。

**实际：**R2 `io-01-result.json`及原stderr记录自身harness PID55361／euid502，命令为`/usr/bin/fs_usage -w -f filesys -t 2 55361`，实际exit1：`must be run as root`。自有open／write／fsync／read4125B／mmap16B操作执行了，但监控通道未启动、stdout空、channel_validated=false。**操作发生不等于正控被看见。** 未采Godot Q/U/C系统事件、未做网络／loopback，不具备零IO判据；驱动即使预检退出正常也不改变内部pass=false／NOT RUN。

**定级与影响：**这是已披露、可定位的**P2验收证据缺口**，不是P3措辞项，也不是已证隐私泄漏／产品IO违规。它阻塞R-I／READ整体通过；不阻塞本报告对4075/0功能证据的限定接收。Q/U的文件SHA未变只能支持未观察到文件变化，不能证明没有读、短命文件、网络或syscall；无预测与静态调用图也不能替代动态系统观测。

**可选闭合／处置路径（本审均未执行、未请求权限）：**

1. **受控root通道补证：**由统筹在另行获准窗口安排，仅自有canary PID及固定隔离游戏PID；先证明文件open/read/write/fsync／必要mmap可观测，再证明相应socket/connect/send/recv等网络类别及自有loopback正控。固定Q同步无中间写盘窗口、U已建壳区间、C完整首建区间；记录开始／结束、类别、退出／丢失、原事件及准确路径／fd归因。C必要本地资源事件单列，未知事件不得宽泛过滤成零。
2. **具备有效观测能力的替代环境：**保留同固定源码／内容／相同行为窗口及隔离约束，先验证监测通道和正控，再取相同原始证据。记录引擎／平台／缓存差异；只能证明对应环境命题，不能把另一OS结果直接写成Mac系统调用已验。采用等价证据标准须有明确授权方决定，不能由执行者或本审临时降低。
3. **继续保留未验：**可先接收五功能限定证据，READ维持INCOMPLETE／review，动态IO与相应V08-14条件继续开放；这是合规处置，**不是本项已闭合**。如统筹要正式调整范围／豁免，应另留决定和适用边界，不得改写旧NOT RUN或称原指标通过。

有效补证若观察到Q新增磁盘／网络或不应有的业务调用，再按具体来源返修；现在没有证据要求先删load、加新产品seam或更改经营逻辑。

## 完整性、图片与交接

两新增索引 **157＋70＝227成员**全量重算；此前本审持有56旧索引／5705成员再全量重算、索引身份一致，共 **58run／5932成员**，路径唯一不越界。固定计划、Q/U/C解释稿及LIFE交接身份均按原件核。20份自有合成generation的文件SHA、信封payload SHA及列式devices结构通过；最终通知后world与真实归档T1086保存副本相符。本审未读任何用户／默认档或实际scratch目录，只核归档proof副本。

三张PNG均SHA／块CRC／1280×720结构及ImageIO像素解码通过，并全部目视：区域页t0／风险列表；运营页t130／ckpt120；通知后运营页t1086／ckpt1086。**分页图只露顶部正文，通知图不是卡截图**；32×3正文及6秒卡行为由cases、原处理器、断言和trace核，不扩大为可见列表／卡截图或完整视效矩阵。

本审归档／源码／JSON／整数核 **7064＋9＝7073项、0失败**；不是新引擎复跑或作者8778/0的替代名。自有脚本对函数指纹文本框架、drain关联行、cursor第二mount的格式／计数适配中止均保留，最终按真实格式严格核；未改变被验材料、原断言或预算。证据：[说明](FT08-stage-d-d3a2-1e-read-independent-evidence-20261020/README.md)、[身份更正](FT08-stage-d-d3a2-1e-read-independent-evidence-20261020/identity-correction.json)、[脚本](FT08-stage-d-d3a2-1e-read-independent-evidence-20261020/audit.py)、[结果](FT08-stage-d-d3a2-1e-read-independent-evidence-20261020/audit-results.json)、[补核](FT08-stage-d-d3a2-1e-read-independent-evidence-20261020/supplemental-checks.json)、[索引](FT08-stage-d-d3a2-1e-read-independent-evidence-20261020/index-recalculation.json)、[原事实](FT08-stage-d-d3a2-1e-read-independent-evidence-20261020/raw-recalculation.json)、[图片](FT08-stage-d-d3a2-1e-read-independent-evidence-20261020/visual-notes.md)、[问题与边界](FT08-stage-d-d3a2-1e-read-independent-evidence-20261020/review-findings.json)。

**交接：功能4075/0可分源限定承接；READ整体保留，仅IR-READ-01／P2动态IO未验阻塞整体通过，无确定产品／测试返修项。** 旧29/2及final FAIL不改写，R2 final INCOMPLETE保持。V021全集、D3b／D4、性能／内存、Stage D／FT-08／M2、Windows／native／真人仍按原边界，不由本审关闭／合并／出包／放行。

Standards：0项／最高无；Spec：1项验证缺口／最高P2。两轴最坏结果：保留。
