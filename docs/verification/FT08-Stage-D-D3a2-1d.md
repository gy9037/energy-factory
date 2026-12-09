# FT-08 Stage D／D3a2-1d LIFE：通知续补完成／分源六 job 591/0／待独立复核

开发-Codex（临时执行者），登记 GPT-6.1-Sol xhigh／session `term_0facade5-de10-4e10-928c-00c1d2e35a05`，运行时档位无独立核实字段。按统筹“LIFE 增强前置续补授权”只修测试触发入口后完成受影响四 job。**四 job 438/0、final PASS；readonly／bankrupt 按用户授权承接旧70/0＋83/0，最终功能记录591/0为分源承接，不是同源六 job 全跑。** 执行补证完成交 review，待 Codex LIFE 独立复核；不自行验收／关闭 LIFE／Stage D／FT-08／M2。

产品仍为 **`88eb781128dbb8a40ae64426c79bc59883eee646`**，本次及整个 LIFE 产品零diff。通知修正提交 **`570904f9849b392f4b609bfbe3f4892c60513d2e`**：仅 `tests/formal/ft08_life_runner.gd` +4/−1，保留两秒真实 elapsed，在原 frame 前调用原 Main `notification(APPLICATION_FOCUS_IN)`，再原 Session.frame；无直接赋/清 resume_hint／state／summary／job／queue，无产品／公共DTO／模型／保存／五JSON改动。该通知经Node引擎分派，为**合成通知，不是 OS／HID／真人焦点操作**。

## 本次固定源与结果

新目录：[run-20261019T201307Z-life-resume](evidence/ft08/run-20261019T201307Z-life-resume/)，先 prepare／check-only parse PASS，再四 job 串行／final PASS；无overlay，源与旧553/0／23/2分开。原计划 b9324cf7（18,552B／04684c32…9f78）与部分交付 bd829133（30,143B／6531493e…88d1）分别逐字存 `plan-fixed.md`／`prior-delivery-fixed.md`，prepare绑定固定副本。本文当前新字节不冒称这两份已固定旧稿的字节／hash。

| job | checks／failures | 驱动wall秒 | 实际成立的正向前置／结果 |
| --- | --- | --- | --- |
| recovery_halt | **60/0 PASS** | 19.902 | 原真实签发 I 非空；真实跨帧／C0／两场3600＋1；末批write失败公共3600／pending3601；HALTED浏览／拒绝不改 I、pending、侧车或账；清故障原retry只接纳尾秒一次，下一online n1 |
| round_fail | **119/0 PASS** | 4.597 | 原Main通知→真实C0恢复2秒，非空完整摘要＋下一online n1＋真实未决I。new_round实际write失败保旧summary／world／epoch／I，较晚wall retry重建候选，成功才清历史／I／在线窗一次，原L重放不退款 |
| round_ok | **172/0 PASS** | 6.075 | ready路径真实非空旧恢复摘要，bankrupt路径真实破产，均预先真实选中设备1；原Main确认打开／取消／确认成功后选择0、旧历史清除，保RP／科技／L／蓝图，重置不是现金收入 |
| reload | **87/0 PASS** | 5.959 | 真实2秒恢复摘要与online n1并存；shutdown保存未检查点T3，两个独立新Session实际加载可信代，新epoch／n0／空明细／旧summary=null，原L不回灌现金 |
| 新run | **438/0、final PASS** | — | 无脚本错误／stderr异常／watchdog；原budget8000µs、外层180秒保留 |
| 承接 readonly／bankrupt | **70/0＋83/0** | 沿首轮 | 源e02a2192／旧run-20261019T195517Z-life；用户明确允许承接。相关19个函数在e02a2192与570904f9逐字相同，指纹与范围见 `reuse-binding.json` |

**实际关键数值：** NF 旧世界T3／ckpt2／seq5，现金1957700000µC／RP3034567µRP；旧完整恢复摘要2秒、sale1800000µC／research1200000µRP，online n1、I1。write失败保持这些旧已发布量不变（HALTED是实际状态变化）；retry后T3／ckpt3／seq7、币2000000000µC、RP3034567µRP，n0／I0／summary=null，epoch换新。失败候选anchor与较晚retry anchor实际不同，未错误套用普通pending全字节不变断言。原收据L仍保留，重放前后world／files／DTO／cash不变。

LD 关闭前同样T3／ckpt2／seq5，旧完整摘要2秒／online n1；真实shutdown保存为T3／ckpt3／seq6，币1957700000µC／RP3034567µRP。两次加载world均精确等于最终可信代，每次独立epoch／n0／summary=null，opening为该币RP；不是拿旧ckpt2假称重载了T3，也不从L补造旧现金。

## 观察器、证据、旧失败与验证边界

原 `result.json.input` 继承FT07基类模板，并不逐步描述本批动作；本批新轮用合成按钮pressed信号、恢复用Node.notification，实际调用与原trace为准，不据模板声称本次做了SubViewport键输入或原生输入。

本次 **14 mounts／7 required、58 trace rows**，全部原基类绑定、health／entry-exit／最终硬门通过；实际7方法（submit／layout_issue_nonce／layout_apply／sell_issue_nonce／sell_apply／new_round／retry），takeover从旧readonly动态证据承接，两源合计实际8方法。没有动态跑drop_nonce两方法，不扩称十方法全覆盖。默认Session对照比较完整business world、原L收据、pending／I／queue／状态／ckpt；world无排除字段。UI默认new_round原返回仍由Main原处理器消费，以真实后态／通知核对，不宣称额外截获其未公开原返回。

26份自有合成generation envelope逐字归档于 `proof-generations/`，独立核envelope SHA，默认档内容未读取／写入，writer token内容不归档。四张1280×720／UI150成功后场景图在 `round_ok-01/screens/`；实际查看一张ready结果，显示第2轮／2000C／保留3RP／空地图及保留说明。不是确认弹框／12档矩阵或native截图；新图不覆盖旧四图。

`drivers/audit_resume.py` **7,281/0** 为执行者归档自查：逐项核原结果、非空摘要／I、保存／重载、58行原trace、26份原始合成档及保护。**55旧run／5,554成员**全部字节／hash未变，含旧553/0、增强RH60/0、原NF23/2及final FAIL，REC／PUB／CASH及所有旧红绿／audit失败持续原样保留。旧23/2已在新源取得真实正向前置回核，**不把旧原件改写成PASS**。归档自查不是独立验收。

两源产品相同；新run固定126份source-equal路径、651份源MD5匹配纹理缓存，无脚本缓存／overlay。每阶段前后EF-P5-TEST／Godot／Energy互斥clear；原guard、实际App／argv／退出、HOME canary拒读写、默认目录仅metadata及固定输入完整性通过。原budget8000µs／180秒watchdog未改，测试wall不充作D3b性能或8ms同域证明。

本次未跑READ／V021全集／D3b／D4，不重新开REC／PUB，不改价格／经营／保存／模型／公共DTO／五JSON，不跑Windows／native／真人、不出M2包。readonly锁证据仍为一个验证进程的两个实际Store／Session，不扩称跨OS崩溃锁。查询／双读只覆盖LIFE关键状态，不冒充READ或通知系统全集；HALTED队列本例为空、I实际非空，不虚称新增真实QUEUED覆盖。源码／文档diff-check通过；原引擎stdout末尾空行（如有）按原字节留存，不修证据。

**当前交接：补证完成／review，未自验收；源570904f9已提交，报告与证据随本次交付提交。** 后续仅按统筹安排交Codex LIFE复核，不开始READ／V021／D3b／D4。无PR／push／合并。

---

## 历史原件：bd829133 部分交付正文（原23/2仍保留）

以下“已停／待续跑”等为bd829133时点事实；当前补证状态以上文为准。其完整30,143B原字节另存本次run的 `prior-delivery-fixed.md`，不将当前报告的新身份混称旧固定稿。

# FT-08 Stage D／D3a2-1d LIFE：部分交付／增强前置 FAIL 后停止／待 review

开发-Codex（临时执行者），登记 GPT-6.1-Sol xhigh／session `term_0facade5-de10-4e10-928c-00c1d2e35a05`，运行时档位无独立核实字段。产品仍为 **`88eb781128dbb8a40ae64426c79bc59883eee646`**，本批产品零 diff。仅新增 LIFE 测试／oracle／透明 Store probe／驱动／证据及本文；未改五 JSON／公共 DTO／经营／保存／模型，无 PR／push／合并／M2 包。

**当前结论：初轮六 job 553/0、final PASS；计划内非空前置增强轮 recovery_halt 60/0，round_fail 23/2 FAIL（1 条前置失败＋1 条完成门级联），final FAIL。已按“失败即停”停止，增强轮 round_ok／reload 均 NOT RUN。LIFE 未完成／未验收，Stage D／FT-08／M2 未通过。** 不将首轮绿测覆盖范围扩大到尚未取得的正向旧摘要／未决确认清除证据。当前未发现或修改产品缺陷；失败分类为测试触发路径错误，见下文。

## A. 固定版本、执行与提交

| 对象 | 固定身份／已执行事实 |
| --- | --- |
| 统筹确认的原计划 | 提交 **b9324cf7**，18,552B／SHA256 `04684c322c43e0852501cf21f0d448384ea1a2eed54ff9ce433174b103719f78`；本文下半保留其历史正文。两个 run 各有逐字 `plan-fixed.md` 原件，prepare 绑定的就是此版本，不是本次更新后的报告字节 |
| 初轮测试源 | **`e02a219226884145f4fcbaea53c95132f256b7ec`**；新增 `tests/formal/ft08_life_runner.gd`、`ft08_life_store_probe.gd`、`ft08_life_oracle.py`。独立 Python 只读 JSON／整数与字段规则，不导入产品模块 |
| 初轮证据检查点 | **1b5efe8d**；六 job／四图／44 份自有合成 generation envelope／553/0／audit 7,080/0，207 个 Git 文件（索引登记206成员），旧原件固定 |
| 增强测试源／当前运行源 | **`07d254256178584ad88fcce1200a4b1f6f03daa8`**；仅 LIFE runner +34/−3：拟真实旧恢复摘要＋online 样本、真实未决 I、成功新轮清旧设备选择。未改产品或原观察器硬门。已提交，失败后没有再修测试或重跑 |
| 产品身份 | 两源产品都与 **88eb7811** 相同；含 REC 已回核修复。LIFE 无产品 commit，不将测试故障归为产品失败 |

两个新 run 均独立归档、无 overlay、prepare／check-only parse PASS，绑定 126 份 source-equal 路径及 651 份纹理缓存（源 MD5 匹配，无脚本缓存），使用真实 App、原 guard `9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330`。后续产品／测试源若改变，必须新 run，不覆盖下列原结果。

## B. 运行结果与实际覆盖

初轮目录：[run-20261019T195517Z-life](evidence/ft08/run-20261019T195517Z-life/)。固定源 e02a2192；执行顺序 prepare→parse→六 job→final。

| job | checks／failures | 驱动 wall 秒 | 已取得的真实路径 |
| --- | --- | --- | --- |
| readonly | **70/0 PASS** | 12.668 | 真实同根 Store 锁冲突 readonly；未来双钟不推进／不记账／不写盘；真实 writer 正常退出后 takeover→start；新 epoch／Store／Observations；合法 L 只读重放。无可信 blocked、seq 上界非锁 readonly／takeover no-op |
| bankrupt | **83/0 PASS** | 5.353 | 原 Commands／Session 真实交易先形成 L，合法耗尽 seed 经实际经营步判破产；已提交 T1／一实际样本；未来双钟冻结、BANKRUPT 拒绝、L 重放不退款；独立可信破产加载 n0 对照 |
| recovery_halt | **56/0 PASS** | 18.414 | F01／F02 合法空场，原 C0／3600＋1 批；实际跨帧 running，候选未进可信账；末批 write 失败 HALTED、pending／侧车冻结；一次清故障 retry 只接纳 1 秒，下一实际 online n1 |
| round_fail | **105/0 PASS** | 4.374 | 实际 L＋online 旧窗；new_round 原 write 失败保旧窗／world／epoch；较晚 wall retry 重建候选成功、只重置一次；保 RP／L，旧收据重放无现金，重复 retry=NOTHING_TO_RETRY。**旧 recovery_summary 与 I 的非空前置未覆盖** |
| round_ok | **158/0 PASS** | 6.297 | ready／实际 bankrupt，真实 Main 打开／取消／重新确认新轮；币重置／RP及科技等保留，L／蓝图保留，开账 n0／无重置现金。四张1280×720、UI150截图。**非空旧恢复摘要、旧选中设备清除未在初轮取证** |
| reload | **81/0 PASS** | 5.751 | 在线 T1 超前 ckpt0，真实 shutdown 保存到可信第4代；两个新 Session 依次真实加载，逐次新 epoch／n0／空明细，从可信币 RP 开账，旧 L 不补收入。**非空旧恢复摘要重载清除未在初轮取证** |
| 合计 | **553/0、final PASS** | — | 原553检查及原件保留；不等于后述增强前置已经通过 |

初轮 **27 mounts／15 required、88 trace rows**，原基类／绑定／health／entry-exit／最终硬门通过；动态实际8方法：submit、layout_issue_nonce、layout_apply、sell_issue_nonce、sell_apply、new_round、retry、takeover。原观察器支持10方法，不宣称本批动态跑了两个 drop_nonce。takeover void 在原观察器如实记 `return_type=void`，未造 ok；同一 RecordingSession 经 start 重建内部对象，trace仍完整。每 job 有默认 Session 同业务对照，完整 business world／L 收据／pending／I／queue／状态／ckpt 精确比较，world 无排除字段；DTO随机身份／根路径／实例号独立比较，不冒称所有元数据逐字等价。Main UI 的默认 new_round 返回由其原处理器消费，核实际后态／通知；不声称默认 Main 额外暴露了未经观察的原始返回。

增强目录：[run-20261019T200451Z-life-positive](evidence/ft08/run-20261019T200451Z-life-positive/)。固定源 07d25425；只选择受影响四 job，readonly／bankrupt 不重跑。

| 阶段 | 实际结果／边界 |
| --- | --- |
| prepare／parse | PASS；新源／无 overlay／原保护 |
| recovery_halt | **60/0 PASS**，21.054秒；两 Session 对照，各先真实 layout_quote／layout_issue_nonce，I 非空；实际 running／3600公共＋1 pending／HALTED浏览不改 I／侧车／世界／文件，原 write 失败后真实 retry成功。2 mounts／1 required、8 trace rows |
| round_fail | **23/2 FAIL; STOP**，4.168秒；真实 L 建立后在“real nonempty completed history before reset”失败，随后完成门 `done=[]` 级联。1 required mount 硬门健康、10 trace rows；无脚本错误／watchdog／stderr异常。**未调用本子例的新轮故障／retry** |
| round_ok／reload | **NOT RUN**，遵守失败即停，没有创建运行子目录；不沿用初轮绿测声称增强条件通过 |
| final | **FAIL 保留**；已执行 parse／RH／NF 三项状态如实登记，后两 job 缺失；全部输入／HOME／默认目录及互斥保护仍通过 |

## C. 23/2 的 product vs test 分类（未重跑）

**已验证的材料事实：** `round_fail-01/result.json` 原失败正是两个上述断言，主失败未记录详细 DTO，不事后手填；该 job 的原 trace 只有真实 build／issue／apply，没有 new_round／retry。自有合成档已逐字复制到 `proof-generations/round_fail/L-NF-rec/`，envelope 校验通过：第2／3代 T0，退出时第4代 **T2、next_job=1、catchup=null、last_report=null、coins_uC=1956800000、rp_uRP=2434567**。没有发生真实 C0 job。失败／首轮绿测／文件字节均未改写。

**源码定位：** 固定 `source/tests/formal/ft08_life_runner.gd:155` 的 `life_history()` 仅 `wall += 2000ms; mono += 2000000us; Session.frame()`，没有请求原 resume 通知。原 `source/src/formal/session/session.gd:854–879`／`LONG_FRAME_US=5000000` 规定恢复由 resume_hint、倒退、**≥5秒**长帧或 >2秒双钟偏差触发；本例两钟同增2秒，只走正常 ONLINE。故测试期待2秒 recovery_summary 不成立；保存 T2／next_job1与此路径一致。这是**测试夹具触发错误**，没有证明产品违约，禁止据此改产品或删断言。后续材料可能补充运行中 DTO，但不能回填为原轮已捕获。

**下一步测试修法建议，尚未实现／未运行：** 保留两秒真实 elapsed，在调用 frame 前经原 Main `notification(APPLICATION_FOCUS_IN)` 请求恢复，再由 Session.frame 实际 C0／提交；沿既有 REC／IR01 的真实通知入口，不直接赋 resume_hint／state／summary。补失败取点的实际 state／T／DTO／tick_job 以避免再缺诊断；保持必须有完整非空恢复摘要及 online n1的判据。新测试提交／新run，从受影响 job 按依赖串行，失败仍停。无需产品 seam、公共合同或价格／保存修改；本次已按统筹规则停止，等待续跑安排。

## D. 证据、保护、自查与未覆盖

- 每个 run 的 `fixed-input.json`、`scope-preflight.json`、`candidate-overlays.json`、`*-argv.json`／`*-exit.json`、`*-input-integrity.json`、`*-default-comparison.json`、HOME canary、process gate、final 和 SHA256SUMS 自包含。默认目录只 lstat 元数据、绝不读／写内容；实际 Godot 受 HOME sandbox 限制，仅本 run 自有验证根写入。原 `budget_us=8000`／180秒 watchdog 未变，记录 wall 不作为 D3b性能或8ms同域证明。
- 初轮 `cases.json` 留完整前后 DTO／world／pending／I／queue／files；每次读者两份相同、无业务变化，无 take 抢消费。Main 仍原消费者；本批不宣称 READ 全组／多视图通知全集。HALTED 队列本例为空，增强 I 实际非空；不虚称新增真实 QUEUED 证据，既有 QC/D2 不改。
- 初轮44份、增强7份**自有合成 generation envelope**已逐字归档；不归档 writer token 内容。`proof-generations.json` 关联原 scratch 相对路径及字节／SHA。初轮四图在 `round_ok-01/screens/`，实际查看一张，图中当前轮2、2000C、原RP保留、清空地图、保留说明；这四图是成功后主场景，不冒充确认弹框截图或完整视效矩阵。
- 初轮 `drivers/audit_life.py` **7,080/0**；增强 `drivers/audit_partial.py` **6,982/0**，后者明确只证明原FAIL／保护／归档保留，**不把23/2转PASS**。均为执行者自查，待独立审查。初轮核53旧run／5,261成员未变；增强核54旧run／5,467成员（含初轮206成员）未变，旧REC/PUB/CASH及全部红绿／audit失败均保留。
- `git diff --check` 对源码无问题；初轮证据 `parse-life-01-stdout.txt` 原引擎末尾空行产生 whitespace 提示，作为原始stdout保留，不“修”证据字节。增强parse同样有EOF空行，增强round_fail原FAIL行还有行尾空白；两者均按原stdout保留。
- 本批不跑 READ／V021／D3b／D4，不重新开 REC／PUB，不改产品／五JSON／public DTO／价格／经营／保存／模型；无native／真人／Windows，无M2包。只读锁证明为同一验证进程两个实际 Store／Session，未证明跨OS进程崩溃锁／真人操作。

**交接状态：部分交付，已停在增强 round_fail 前置错误；产品 tracked 零diff、源／测试均已提交，失败与未执行明确留证。** 建议统筹确认测试触发修正后新源新run续补非空历史／新轮／重载条件，再交独立链；不自行关闭 LIFE／Stage D／FT-08／M2。

---

## 历史：b9324cf7 首提交的实施准备正文

以下保留原计划文字，仅作历史计划；其“未运行”等为首提交时点状态，当前实际结果以上文为准。原18,552B逐字副本见两个run的 `plan-fixed.md`，不得将本更新报告的新hash冒称原计划hash。

# FT-08 Stage D／D3a2-1d LIFE：实施准备／未运行

开发-Codex（临时执行者），登记 GPT-6.1-Sol xhigh／session `term_0facade5-de10-4e10-928c-00c1d2e35a05`，运行时档位无独立核实字段。2026-10-20（Asia/Shanghai），接受统筹 LIFE 派工。本首提交仅只读核对范围、现有端点和实施切分，**未新增 runner／测试、未编译、未运行引擎、未创建 LIFE run**。不把源码推断写成运行 PASS，不自行验收。

读取基线 **`76d3ec489bd7e74fe046d4f7e9724b70b4fd4595`**，分支 `feature/formal-f1-foundation`，tracked clean；产品与 **`88eb781128dbb8a40ae64426c79bc59883eee646`** 相同。已只读比较 `src/formal/`、`content/`、`project.godot`、`formal_main.tscn`、`assets/formal/`，无 diff。本批预计仅新增 LIFE 测试／驱动／报告／证据，产品预期零 diff；如需产品修改，先携具体证据报统筹。既有未跟踪生成物不清理、不混入提交。

## 1. 范围、前置与固定身份

| 输入 | 本次只读核对的固定身份／用途 |
| --- | --- |
| [D3a2 plan](FT08-Stage-D-D3a2-plan.md) §3／§7／§9 | 26,502B／SHA256 `ff363ecf77d85b1af799edfc528a9c065e4708ed31c3e58391ffa6f848c3b06e`；LIFE 生命周期、原十入口观察器、默认 Session 对照及故障保留要求。旧准备稿的历史进度不代替本次派工 |
| [已采用 PM v0.2.1](../../../../research/2026-10-19-FT08-structure-outline-v0.2.1.md) | 80,940B／`eea2199b8b96ada6496c3d7eb53e1934199ba7e88d791d686f11b5316fb88084`；§2.2、§4.2、§5.3、§6.3、V08-07／12／14，公开 DTO／状态门禁不变 |
| [REC R1 独立回核](../../../../research/2026-10-20-FT08-stage-d-d3a2-1c-rec-ir01-r1-recheck.md) | 12,521B／`bdbfcc3ae3b4db6704a476963acb0df47c0b55f04c1353402d48e49217740477`；P2 闭合、无功能残留，另 P3 材料勘误非阻塞 |
| [REC 限定验收记录](../../../../decisions/2026-10-20-ft08-rec-acceptance.md) | 1,653B／`9f1b09ab6ab84b3e30910eb890eca6c72208f321e2adfc7fda6875847e3bbf70`；REC 按明示分源范围通过，允许承接产品 88eb7811，未覆盖 LIFE |

已读取任务、协作交接、协作试点补充和需求地图；当前仍为 F1／FT-08 Stage D 的功能验证子批，不是阶段迁移。REC 的六 job、IR01／R1 红绿和各 audit 原件全部保留，不在 LIFE 首提交改写。REC 通过不等于 Stage D／FT-08／M2 通过。

**P3 R1-N01 材料回执：** 修前 `run-20261019T192407Z-rec-r1-red-r2` 的 episode baseline=1，完整 A 实为 `:2`，B 当前为 `:3`，错误公开回退 A 仍为 `:2`；修后 `run-20261019T192559Z-rec-r1` baseline=2，A 为 `:3`、B 为 `:4`。旧 R1 报告将修前 A 写成 3，应为 2。本处按独立回核澄清，不修改已固定的旧报告／原始记录／hash，不重新运行 REC。

## 2. 六 job 切分与真实路径（均 NOT RUN）

每个 job 及其中相互独立子例使用 fresh Session／独立自有验证根；固定 wall／mono 在 start 前注入。合法 seed 由固定 JSON 与真实 Commands 前置构建，World.validate、Codec 和真实隔离 Store 保存通过，种子 writer 正常退出后正常 boot。测试资金／耗尽状态／已购科技等 seed 与自然经营结果分开标注。不直接赋 Session.state、pending、catchup、job、queue、ckpt 或观测 summary，不调用 `_to` 伪造状态，不伪造 tick／预测／通知。

| job／子例 | 真实 Session／frames／故障路径 | 必核独立期望与边界 |
| --- | --- | --- |
| **readonly**：L-RO／L-TK／L-BLOCK | 一实际 Store／Session 持有自有根真实 writer.lock；另一 RecordingSession.start 同根，分别读取有可信档的 readonly、无可信档的 blocked。可信 readonly 案先核只读，再让原 writer 正常 shutdown／释放锁，调用原 `takeover(args)` 并真实 start。另用合法 seq 上界自有档制造非锁 readonly 负控 | readonly 只从实际可信余额开新 epoch、n=0／空明细，不扫描 L 重建现金；推进双钟＋frames／浏览／合法旧 L 重放均不写盘、不添秒、不退款。无可信 blocked 的五块观测为 null／ok=false，不冒充零余额。非锁 readonly 不得接管。实际接管返回 void，trace 记录 null，核新 Store／Observations、新 epoch、可信开账、n=0、旧请求失效。只在原 writer 退出后接管，不夺活锁 |
| **bankrupt**：L-BK／L-BK-LOAD | 合法完整售电链、已用救助、发电机正常耗尽且无力恢复售电的 seed；由原 Session.frame→OperatingStep 的真实判定进入 bankrupt。独立根再正常加载可信 bankrupt 档作冻结对照 | 活跃案保留致破产前后实际已发布账／最后真实步；墙钟大幅增加＋frames 不补样本、不按停顿淘汰窗。拒新经营动作沿原 BANKRUPT；已在 L 的合法收据仍可只读重放，不能笼统断言所有 apply 均拒绝。加载案新 epoch／n=0，可信余额开账，不将加载解释成恢复经营或完整离线目标 |
| **recovery_halt**：L-RH | 合法 F01／F02 零流 seed，以固定真实离线间隔 3601 秒触发原 C0／3600＋1 批；实际逐帧记录至少一个未提交 running 状态。透明 Store 控制器只在真实末批候选 T3601 设置既有 write 故障，进入 HALTED；清故障后一次真实 retry | C0 target／credit 真实命中；未提交 running 不入可信账。首批成功后仅 3600 已到账；尾批失败时 public world／摘要／窗口仍在已提交边界，pending／侧车／I／queue 与双钟冻结，浏览及被拒新命令不使其变化。retry 成功只接纳末批一次，恢复后 online n=0，下一真实在线步 n=1；这是 LIFE 状态边界，不重做 REC 六 job 或三类十 retry 矩阵。若未实际取得跨帧点则夹具前置失败，不靠赋状态或改断言通过 |
| **round_fail**：L-NF | 真实在线样本＋真实已提交 L／收据＋未决确认的合法世界，固定双钟；实际 new_round 注入原 write 故障，失败后再于明确较晚 retry-wall 清故障调用原 retry。Main 确认入口和直接 Session 调用分别标记，不混记 | 失败保留旧 world、epoch、桶／明细／恢复摘要，pending_new_round=true，候选不提前当到账。retry **按重试时钟重建新轮候选**，故不套用普通保存重试的 pending 全字节相同断言；核 anchor=max(retry now, old anchor)、round 只加 1、成功一次才换 epoch／清窗明细／确认。重试后无额外离线 credit，原 L 保留，重放旧收据不导入旧现金 |
| **round_ok**：L-NS-READY／L-NS-BK | ready 与真实 bankrupt 各自 fresh 根；至少一例经真实 Main 打开新轮确认、先取消再确认执行，另例原 Session.new_round。真实 L 与蓝图保留控制，同一业务身份重放和重复查询 | 仅打开／取消确认不执行。成功轮次只增 1、T 保留、现金回固定初值，**RP／research／achievements／tutorial／priority 按原合同保留**；设备／等级／库存／付费启用／扩地清理、F01 初地、救助恢复、next_device_id 不回绕。新 epoch、n=0、明细空、旧恢复摘要不跨新轮；重置不记收入／支出。原 L／蓝图保留，旧收据重放不再退款；不以第二次主动 new_round 充“重复通知” |
| **reload**：L-LD／L-CTRL | 合法在线世界保留部分未检查点内存步，真实 shutdown 后核最终可信代；两个独立新 Session 依次正常加载同一自有档，再正常退出。与原 RecordingSession 各 job 同输入的默认 Session 对照，完整记录返回及收据 | 先核 shutdown 依法保存了什么，再比较可信加载，不拿关闭前旧 ckpt 当最终档。每次 start 新 epoch、n=0／空明细／无旧恢复摘要，opening 等于该次实际可信币／RP，不从 L 导入收入；同 epoch 窗口保留的普通 retry 与跨实例重载分案。对照含完整业务 world／收据／返回，不声称仅排除 epoch 就所有元数据全等 |

`readonly` 的互斥夹具拟先用同一验证进程中两个独立 Store／Session，证明真实文件锁路径；**不据此声称跨进程抢占、崩溃后 PID 判断或操作系统多用户锁已验证**。非锁只读采用自有合法 seq 上界档，不触碰默认目录、外部链接或其他会话文件。

L-RH 的 3601 秒为跨批状态样本，不与 REC 3600／7201 旧原件数量合并。保持原 `budget_us=8000`；“至少一真实跨帧”须以实际 job／phase／frame_id 证据证实，`budget_us=0` 不能保证多帧。若合法零流夹具不足以取得所需 running 取点，先停留证并修合法测试夹具，不伪造 queue／job、不更改产品预算。

## 3. 已读端点、透明观察与插入风险

以下行号基于产品 88eb7811／读取 HEAD 76d3ec48，为已读源码事实；运行可达性仍待实施后验证。

| 文件／函数 | 已有处理／LIFE 使用限制 |
| --- | --- |
| `src/formal/session/session.gd:117` start | 重建 Observations／OperatingStep／Store，清 job／pending／队列与通知，可信 loaded 调 reset，真实 lock 冲突区分 readonly／blocked。接管前的旧 Store／观测探针不能继续冒充 start 后实例 |
| `session.gd:198` `_to`、`:222` `_refusal`、`:522` layout_apply | 原状态门禁；readonly／bankrupt 清未决 I，合法 L 匹配重放先于当前状态拒绝且不再执行。记录真实理由及调用身份，不改拒绝顺序 |
| `session.gd:594` `_published`、`:620` `_save` | Store 成功后才替换已发布世界／接纳侧车；新轮成功才 observations.reset。故障候选属于 pending，不得投进旧窗或提前清旧统计 |
| `session.gd:654` retry、`:686` new_round | 普通 pending 原载荷与新轮 retry 重建候选分开；新轮失败不清 forecast cache／旧统计，成功再清。无 pending 的重复 retry 应沿 NOTHING_TO_RETRY，不能为了凑成功新造一次候选 |
| `session.gd:712–824` `_resume`／frame／`_recover`／`_c0`／`_batch_run` | 实际状态、C0、批候选、成功提交及 HALTED 边界。已加载 bankrupt 不再推进。running 不属于已提交 summary，原8ms域不改变 |
| `session.gd:980` takeover、`:990` shutdown | takeover 返回 void，真实 Store.takeover 后 start；shutdown 仅 ready 且内存领先 ckpt 时尝试保存，HALTED／RECOVERING 不提交。要记录关闭前后 trusted generation，不能假定 shutdown 零 IO |
| `src/formal/save/world_store.gd:180` open、`:330` commit、`:417` takeover、`:426` close | 实际锁、Codec／readback 与原 fault；takeover 本身不鉴定外部 writer 是否活跃，由测试先正常退出自己 writer。只查自己根，不读取用户默认档或猜锁 token；证据仅留 writer token 的摘要 |
| `src/formal/session/observations.gd:70` reset、`:80` begin、`:91` end、`:283` accept、`:332` view | 新加载／成功新轮重置；最近完整恢复摘要与 `_recovery_committed` 已由 REC 回核。LIFE 只走真实生命周期核显示，不手填 recovery／last complete、不重新打开 REC 修复方案 |
| `src/formal/model/commands.gd:329` new_round | 固定初始现金；RP、研究、成就、tutorial、priority、L 及 next_device_id 保留，其他清理依原合同。独立期望从原 JSON／输入与字段规则生成，不调用被验 new_round 充 expected |
| `tests/formal/ft07_recording_session.gd:104–122` | 原 new_round／retry／takeover entry→一次 super→exit；takeover exit 为 null。沿用十方法、队列 provenance、trace 完整性与最终硬门，不重写观察器使其适应被测结果 |

已有夹具可承接但不能替代新证据：`ft07_ui_runner.gd:600` 实际第二实例 readonly，`:632` 可信破产加载，`:1754` 新轮确认／L／蓝图保留；前两者没有活跃破产／真实 takeover 的全链证据。`ft08_rec_runner.gd` 及 IR01／R1 runner、透明 Store／Observations／Main probes 可复用真实保存、frames 与取点方法，**每个 LIFE 子例必须 fresh mount，不能在已推进 Session 上重跑 T0 期望**。旧 Stage A 测试中直接 `_to` 的状态制造不能作为 LIFE 的真实来源。

测试侧拟新增 `tests/formal/ft08_life_runner.gd` 与只读 oracle，必要时新增 LIFE 专用透明探针；不改既有测试判据。Store／Observations 探针只记录、一次 super、原参原返回，不生成业务 world／预期 DTO。需要接入时沿已运行 REC 的同一真实 writer／完整状态透明 adopt 方法，核接入前后 world／seq／锁摘要不变，不为安装 spy 关闭再开 writer。takeover 内真实 start 后须重新绑定当前对象；RecordingSession 实例及原 trace 不替换、不清空，旧／新 mount 身份分开归档。若无法保留原守卫或透明观察，不造通过，报告端点缺口。

## 4. Oracle、预算和证据清单

**独立期望。** 五 JSON 原价、初始币及真实合法 seed 输入；整数／规范十进制计算币与 RP，不以 Observations.reconciles、结果 DTO 或被验 Commands.new_round 生成预期。保留实际 Session 返回、原收据、逐步真实报告、成功 Store commit／Codec 回读，再核窗口／开账／event 分类。加载与新轮“清统计”均不重置 RP 业务值，不将空窗当作余额为零；恢复／HALTED 的候选与可信发布分别记录。

**默认 Session 对照。** 相同 seed、时钟、命令、故障输入，在独立根走原 Session，比较完整业务 world／实际收据／原返回及状态序列。每 job 列明原值与最小差异白名单：只对确有随机性或执行实例差异的 epoch／cursor、随机签发 nonce、锁 token、路径作结构化映射；seq／时间锚如不同必须解释具体路径，不能全局抹除。余额、T、round、L 对应关系、设备、科技、分类、pending／已发布边界不允许用宽泛忽略掩盖差异。对照是业务等价，不冒充所有观测版本元数据逐字一致。

**执行预算。** 先静态／parse，再按 `readonly → bankrupt → recovery_halt → round_fail → round_ok → reload` 串行；先验证合法协议／状态前置，前一 job 失败则不启动后续。原业务 pump `budget_us=8000` 保留；每 job 外层 watchdog 拟沿已用驱动 180 秒、runner 内提前有界退出，记录实际 wall／frames／tick 数，不预许运行 PASS。超时或无可达边界保留 partial／FAIL 或 NOT RUN，先报告，不临时提高预算／缩小已承诺边界。L-RH 仅一轮 write 失败＋一次清故障 retry，不复测 REC 三类各11失败；本批 wall 与测试探针 IO 不作为 D3b 的8ms同域或增量性能结论。

**新源／new run。** 首提交固定本文；后续新增测试提交后再固定完整 SOURCE（产品仍应等于 88eb7811），无 overlay，新建 `docs/verification/evidence/ft08/run-<UTC>-life/`。本稿不预填尚不存在的 run／test SHA／通过数。prepare 绑定实际已固定合同、REC 验收／回核、源码、五 JSON、测试／oracle／driver／原启动守卫 hash，不能照搬旧 REC 驱动的过时批准记录指纹。后续报告按实际版本更新，不覆盖旧 run。

每 job 拟归档：

- 自有 fixture／验证／实际 commit、双钟输入、state／job／progress、可信 world／ckpt／seq／实际 generation 与必要的合成档 Codec 回读；未提交 candidate／pending_new_round／侧车／I／queue／L 分列，nonce 与收据保持可追踪。
- 前后公开 ObservationView／CashEvent 页、epoch／segment／publication／n／opening／recovery 来源、实际信息页状态与新轮确认／结果正文。至少两并存只读者核关键边界，不抢主控的 take；浏览仅用于 LIFE 状态取点，不声称 READ 全组通过。
- new_round／retry／takeover 原 trace 的 case／event／entry／exit／实际 null 返回、队列 provenance（若实际发生）、完整 mount health／trace binding。缺 exit／溢出／未绑定／health=false 任一项使 final NOT PASS；真实 start 更换对象后重核，不遗留失联探针。
- 有意义的状态／确认截图与对应文字／source_t；不重跑12档／120图或 native。主控仍唯一消费结果，读者只查 DTO，不先 take 再塞回；关闭卡／查询不清统计、不生成业务根。
- 运行前后 EF-P5-TEST／Godot／Energy 实例互斥、实际 App 路径／argv／原 guard、隔离 HOME 与默认目录仅 metadata 前后比较、只允许证据／自有验证根写入、canary／退出／日志、固定输入及 SHA256SUMS。默认档内容绝不读取／写入。
- 原 REC／PUB／CASH／D1／D2／D3a1 各红绿／parse／final／审计失败及旧索引只读保留；LIFE 失败新标签／新 run 原样归档。执行者 archive audit 只作自查，不冒充独立审查。

## 5. 当前状态、风险出口与未覆盖

**已完成：** LIFE 范围、六 job、真实端点、生命周期陷阱、预期 oracle／保护／预算的只读准备；REC R1 回核及 P3 材料差异回执。**未执行：** LIFE runner／测试代码、prepare／parse、六 job、截图／trace／oracle／默认 Session 对照均 NOT RUN，无新增运行证据、无产品／测试改动。

重点风险依次是：takeover 的 start 重建对象后探针失联；活跃破产 seed 实际仍可被救助／维修而未破产；C0 同帧跨批导致没有真实未提交取点；failed new_round 重试重建与普通 pending 冻结混断言；shutdown 的正常保存改变 reload 基线；boot 平台通知可能新增零credit episode，须记录相对 baseline 和真实通知时序，不手清 resume_hint／episode。先静态核前置，实际未命中即夹具／端点失败，不先判产品缺陷。确认产品缺陷或需产品 seam／公共合同变更时先报，不自行扩大实现。

本批不扩 READ（多读者改写／四页筛选／动态 IO／无预测全集）、V021-01 W/R/N/D／rename=done／12 commit 计数、D3b A/B/C／512KiB／16MiB／64MiB／8ms同域／FT-04新增成本、D4 全量回归，也不重跑已限定通过 REC、native／真人／Windows，不改五 JSON／价格／经营／保存／模型／公共 DTO，不出 M2 包。普通 LIFE retry 取点不替代 V021 全集；两读者局部取点不替代 READ。

首提交交统筹核对切分；后续依 LIFE 授权在新固定源／新 run 实施，失败即停并保留。执行者只交 review，由独立审查与统筹按范围验收；不宣布 LIFE／Stage D／FT-08／M2 通过。无 PR／push／合并。
