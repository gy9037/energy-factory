# FT-08 Stage C 产品首验

日期：2026-10-19。角色：Codex PM，参与本项目规格设计，本轮为**产品第一道验收，不是独立测试复核**。登记执行者为开发-Codex（临时），模型 GPT-6.1-Sol xhigh、会话 `term_0facade5-de10-4e10-928c-00c1d2e35a05`，来自任务及交付记录；后端运行档位未由本轮独立认证。本 PM 后端精确模型/session 未有可核字段，记未知。

## 1. 结论及适用范围

**通过：限 Stage C 的运营／设备／独立单售接入及已采用 E02 输入补修、请求取证子门，可交独立 Stage C 复核。** 没有发现本轮必须先返修产品代码才能送审的新确定缺陷。已有 F07MAT-01 由固定 popup 独立报告定点闭合，本轮原始记录与之相符。

此结论**不是 FT-08 全部 V08 通过，也不是 Stage C 已由全链关闭或 Stage D 已获启动授权**。Stage D 的完整业务／内容视觉矩阵／故障／性能内存仍须补证，见 §5；原生／真人／Windows 等另由 FT-11/12 承接，不以本稿减门禁。FT-06、FT-10 及用户 C 决定继续有效，不导出部分 M2 包，不关闭 Stage C/D/M2，不合并。

本轮“已验证”指只读源码、Git 对象、原始 JSON/trace、索引哈希与截图核对；**未启动游戏、引擎、parser、runner、导入或导出**。对尚无运行证据的内容明确保留，不将未执行判为游戏失败。新运行结果不能由本轮静态复算替代。

## 2. 固定对象与事实入口

研究根 `R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；产品根 `P=R/product/energy-factory-formal-f1`。下文 `docs/`、`src/`、`tests/`、`content/` 相对 P；`research/`、`tasks/`、`decisions/` 相对 R。

| 对象 | 本轮确认的身份／边界 |
| --- | --- |
| 总提交 | `728c2556f2b960c46e34cbbcdefd5d8e0dc7815b`；该 commit 仅新增 `docs/verification/FT08-Stage-C-submission.md`，9,596B／SHA256 `a51cd3bfec0c3b16380e987140deaff88cafc1b290f347551ab6921dba0e0590`。开始读取时 HEAD 一致、tracked clean；不将既存未跟踪辅助物说成不存在 |
| FT-08 合同 | `research/2026-10-19-FT08-structure-outline-v0.2.1.md`，80,940B／`eea2199b8b96ada6496c3d7eb53e1934199ba7e88d791d686f11b5316fb88084`；采用 `decisions/2026-10-19-ft08-v021-adoption.md`，范围见 `tasks/FT-08-information-pages.md` |
| E02 采用 | `decisions/2026-10-19-ft07-e02-tab-expectation-v021.md`，采用 v0.2.1 的五节点环、来源返回、两守卫、十包装静态透明、指定动态校准及 QC-Q0/H0；没有要求每个 job 都动态执行十种方法 |
| Stage C 业务源／补图 | 单售／详情 b165b9d7，输入／确认底色修正 22b796da；`docs/verification/FT08-Stage-C.md` §7 与 `evidence/ft08/run-20261019T095337Z-stage-c-screens/`。源 22b796da 的业务证据承接，不假称已在 728 上整轮重跑 |
| C1／C2a | C1 产品源 a7845327、交付 9ce854f9；C2a 测试 f1b638c1、交付 95589a3b。57 静态／check-only 与 47 静态／故障门分开；不是业务运行检查数 |
| QC／matrix／regression／popup | QC 源 87a7790b／交付 574b51a3；matrix 固定源 574b51a3／交付 0cf3dcb6；regression 固定源 0cf3dcb6／交付 71366bd4；popup 测试源 9738ab24／交付 1b98a38e。各自 source-binding 和新 run 为准，不把测试版本混成同一轮 |
| popup 定点独立复核 | `research/2026-10-19-FT07-E02-c2b-popup-review.md`，8,952B／`57903f59c045bb1da0996aab05c0721e04220a0147e8c749990676adcf5e82cb`，结论仅 F07MAT-01 闭合；原 matrix FAIL 保留 |

另读 `research/2026-10-19-FT07-E02-c1-review.md`、`…-c2b-qc-review.md`、`…-c2b-matrix-review.md`；它们是先前独立子项复核，不冒称已完成整批 Stage C 独立复核。提交索引中的“popup 待审”是 1b98 整理时的历史状态，由上述后续报告补足，不是当前新增未闭项；无需改写旧稿。

## 3. 需求符合性：本阶段通过线与 V08 边界

| 条款／对象 | 本轮核对与首验裁定 | 仍不得外推的部分 |
| --- | --- | --- |
| §2.1 运营，V08-03/04/05/07/08 的页面接入 | **本阶段通过**。`information_shell.gd:255–265,438–453` 调真实 observation_view／cash_events；`information_text.gd:38–74` 区分本场／全局、最近经营秒／在线近 n 秒／open_cash／恢复聚合，明确固定价与科研／储能支路，不造价格效率或机会成本收入。55/0 原始详情含 n=1、固定价和全局账户分栏；150% 运营原图实际可见链路、四网段合计与未满足请求 | 这不是 60/61 桶、六时段全部边界、完整科研反例、全部现金分类与恢复长批的运行验收；Stage A 事实按其固定对象继承，未由本稿重验或扩大 |
| §2.1 设备，V08-06/09/11 的详情接入 | **本阶段通过**。`information_shell.gd:360–429` 用稳定真实 ID、64 台分页、类型／状态过滤；清失效选择、不跳下一台，动作沿既有升级／维修协议。`information_text.gd:93–119` 分额定／实绩／当前配置，N 明示本场合计，C/G 不造逐边冷量，非 G 无虚构维修。原 55 条含 22 类目录、精确 S1 mE、删除清选、逐座升级及原目标 retry | 22 类目录断言不等于 22 类每种实绩都跑过；两 U／混 R／多 C-G／两 N、陈旧样本、密集分页及完整热维修矩阵需后续覆盖 |
| §4／§13.2–13.3 独立单售，V08-10 | **本阶段通过**。读 `single_sale.gd:12–40`、`session.gd:329–389,522–568`：完整场意图只减目标，qk／价格／保存复用原 Layout；共享 apply 与队列后置守卫仍在，L 只读重放先于目标／状态检查。`observations.gd:209–217` 单售分类与普通布局退款互斥。319 条逐项全真，含其它设备原列不变、正库存变化／正→零、双击／队列、L 窗口、金额边界、写／读回／rename 故障及 retry；55 条另有实际 UI 选择清理与升级不改占地等 | 未将零→正库存、S2/S3 实际出售、所有风险结构变体、延后成交成功的全部 UI 路径算已覆盖；见 §5 D-C02 |
| B1／确认，V08-10/13 | **本阶段通过**。`information_shell.gd:456–475` 冻结 summary 与实时库存分栏；原单售图“冻结488000 mE／实时476000 mE”与“执行时丢弃”可读，确认面板不透底、确认／返回可见。没有把运行更新写回冻结摘要 | 只目视本次列明样本；最长数字、多原因／超长风险及各档滚动到必需动作仍待 D |
| E02 C1／C2a 观察硬门 | **通过其子范围**。C1 仅 formal_main 为产品影响面；真实 Session 测试工厂、五节点环、来源 key、IDLE 两守卫与活动状态分流与采用稿一致。C2a 原始 healthy 4/0；四故障例原始结果分别 4/1、4/1、3/1、3/1，gate=false；外层“预期故障检出 PASS”没有把内层 NOT PASS 改绿 | 静态清单／编译不是运行；不把方法声明列表视为十种动态全覆盖 |
| E02 QC-Q0/H0，§6 分账 | **通过**。r2 389/0；实际 UI 接受 queue_id=1、自然8次 pump、异步根 layout_apply 关联 accepted_root_id=3。最终 NEEDS_RECONFIRM 与默认 Session 相同；关闭0新 UI 根，原 nonce／qk 没有重签，原_queue_id不增。H0 真保存失败，关闭前后 world/I/pending/layout_pending/queue/queue_id 逐值相同；trace 8→8 | 正确重校验拒绝不等于“排队出售成交成功”；Q1/H1 一根 drop 路径未证可达，按采用稿不要求伪造 |
| E02 regression：E01/E02＋K/NAV/GUARD | **通过固定 job**。重数 19383/0：E01 27/0、E02 39/0、K 3838/0、NAV-05 15270/0、GUARD 205/0，另 setup3＋gate1。176 required mount 实际绑定健康；3284 完整按键窗口 actual_roots=allowed_roots；53 entry／53 exit 配对，无丢失或错配 | 是指定五组，不是 legacy 全量。三次旧 move 的 origin=setup 保持；7种动态方法、Control focus-exit 的层次限制不得抹平 |
| V08-13 焦点12档＋F07MAT-01 | **通过有限输入／焦点子范围**。12档核心4673/0、120图身份成立；全轮仍5016/1。新 popup170/0及独立报告闭合旧 P2：真实 root embedder 路径，Down 0→1、Up 1→0、Esc仅关 popup，页仍开，5条真实 window_input，trace0→0 | 120图不等于四页全部正文／所有动作／最长内容验收；新 popup 测试 hash 未重跑全部矩阵，不能造一个“同源全量PASS” |

范围判断依据：任务把 C 列为“运营＋设备＋独立出售”，D 另承接整合／UI矩阵／故障／性能内存及完整回归；合同 §9 是 FT-08 完整验收表，不能把这次阶段首验当作全部15项关闭。区域／研究前批、FT-06 自然内容及 FT-10 教学仍按固定依赖核，不重复派工或重新调查。

## 4. 本轮直接核验与声明一致性

### 4.1 证据完整性与实际计数

对以下11个 run 的 `SHA256SUMS.json` **全量读取并重算1092个索引条目**，大小／SHA均一致，无缺件／重复路径／越界项：

| run 短名（均在 `docs/verification/evidence/ft08/`） | 索引条目 | 原 final.pass |
| --- | ---: | --- |
| `run-20261019T095337Z-stage-c-screens` | 64 | true |
| `run-20261019T104500Z-e02-c1` | 67 | false |
| `run-20261019T110135Z-e02-c1-r2` | 35 | true |
| `run-20261019T112336Z-e02-c2a` | 157 | true（预期负例门） |
| `run-20261019T113322Z-e02-c2b-qc` | 57 | false |
| `run-20261019T114313Z-e02-c2b-qc-r2` | 73 | true |
| `run-20261019T120525Z-e02-c2b-matrix` | 205 | false |
| `run-20261019T121926Z-e02-c2b-regression` | 247 | true |
| `run-20261019T123620Z-e02-c2b-popup` | 80 | true |
| `run-20261019T095000Z-input-c3` | 31 | false |
| `run-20261019T094500Z-details-c2` | 76 | false |

这是证据条目检查数，不是新增游戏检查数，也不代表索引排除的可再生成 source／cache 都被归档。各 final 的 input_unchanged／默认根元数据／watched OS元数据／HOME canary均真，**不抵消原 final=false**。抽查业务补图、QC、regression、popup 的真实 argv 均有独立 verification-dir、log-file 与 sandbox-exec；补图和 popup 的实际渲染进程并非 headless，但仍是合成／SubViewport证据，不能转称原生人工。

独立从原 `results[]` 重数得到：补图 sales319/0、details55/0、render61/0；QC首轮364/1、r2 389/0；matrix5016/1（核心4673/0）；regression19383/0；popup170/0；旧input469/1、details-c2回归469/10。计数与报告一致。不同源／job **不相加成整轮总数**。

此外：

- QC／regression／popup 的 source-binding 共14条文件记录与各自固定 Git blob 的 SHA 一致。产品 `src/content/assets/project.godot/formal_main.tscn` 从 C1 a7845327 到总提交728无差异，可继承分批产品行为证据；测试仍按各自版本分账。
- Stage B eb1f9291 至728，Stage C 产品改动为 formal_main、single_sale、Session／observations、information_shell／text／reasons；content、World/Tick/Commands/Layout、save主体均无diff。五JSON实际SHA与合同§1.2一致，未发现改schema／价格／经营算法或资产的范围扩张。不能把“经营规则不改”误说成“Session文件完全未动”——单售接口与共享守卫确实是本阶段授权改动。
- regression106行原始trace按 mount＋call_serial重配53对，method/root/depth/origin/queue关联相符；动态entry分布为submit5、两issue各18、两drop各4、两apply各2，retry/new_round/takeover各0。旧move三条setup、新NAV50条ui，与披露一致。
- 原matrix120张PNG逐一核SHA、签名、chunk CRC及尺寸：60张1280×720、60张1920×1080，共86个不同hash。它只验证文件与对应矩阵记录，不代完整视觉验收。

### 4.2 无旧FAIL改写

下列旧目录从首次相应归档commit到728的**tracked目录diff均为空**；原结果字节亦相同：input-c3 自204b0e33、matrix 自0cf3dcb6、QC首轮自4b842616、details-c2自22b796da。旧469/1 SHA仍 `ee9bd926…a2fc`，matrix5016/1仍 `a96319fd…8ebe`，QC364/1仍 `fc518d96…b6e`；原final=false均在。

新回归E02 39/0是采用新环后拆分的新断言，不是把旧35/1或整轮469/1回写为零失败；新popup170/0补的是另一测试源的输入路径，也不是matrix5016/0。C1解析失败、C2a故障负例、编排异常及引用身份漂移均仍有原记录；没有用保护通过或后续成功覆盖它们。popup报告所记引用身份检查失败后编排继续，属于需承接的编排问题，不因本轮功能通过而关闭。

### 4.3 本 PM 目视抽样（7张，非全量）

- `run-20261019T095337Z-stage-c-screens/details-render/screens/` 下运营、设备、单售三张 `*-1280-150.png`：实绩／配置分时点、精确mE、冻结／实时、丢弃文案可见；确认背景不透底、按钮可见。设备动作在滚动下方，不以这张图证明已逐个可达。
- matrix的 `1920x1080-100-day-page-operations.png` 与 `1280x720-150-night-page-devices.png`：设备页实际可见身份／寿命／散热语义；**运营图仅有页壳、少量控件与英文priority/paused/auto_maint，完整统计正文未呈现**。这是确定的“此图不能证明内容完成”的证据限制；仅凭静态图不能判其原因是捕获时机、刷新流程还是实际运行缺陷。不得直接宣称12档正文完整或仅凭非黑采样PASS，见D-C01。
- popup的 `popup-down-embedder.png`、`popup-esc-sv.png`：前者是root侧嵌入菜单及高亮，后者是关闭后仍在的设备页。root底图空不代表完整原生主窗口；不冒称逐张检查全部9图。

本轮内存读取脚本初次把不同结果schema统一当作含id／actual_snapshot_files，出现KeyError后改按实际字段读取再完成复算；无被验JSON、报告、证据或产品修改，不把这类只读审计脚本错误当游戏失败。

## 5. 保留项裁定与后续必补清单

以下是**Stage C送审可接受的分期边界，不是豁免FT-08最终要求**；由统筹归入对应阶段／验收清单，本 PM 不另派工。

| 编号／条款 | 裁定、责任及闭合判据 |
| --- | --- |
| D-C01／V08-13，P2级未证风险 | **Stage D必须补内容矩阵**。执行者在新固定源上，等待实际页面内容刷新完成后逐12档核四页关键中文正文／字段、长金额、多原因、六卡／16节点／密集列表及滚动后必需动作可达；记录source_t／控件实际text与geometry、截图及返回焦点。不以现120图替代；若正文持续缺失、只有英文初始键名或动作不可达则定点返修。1280/UI150已有正常正文可作为未变子项来源，不需重跑整轮P1–P4 |
| D-C02／§4.2、V08-10 | **D补单售未测变体**：至少库存零→正触发重确认、相关／不相关结构及目标等级／维修改变的qk分支；对M2可出售的S2/S3至少补一台代表；真实queued后成功成交分支与关闭查看／无重复退款。每案固定ID、nonce/qk、其它设备原列、现金事件与receipt；保留已有QC-Q0合法拒绝，不能为了凑成功放宽它。普通磨损／余额改变不应一概强迫重确认 |
| D-C03／V08-03..09/11/12/14 | **D承接完整业务、故障与预算**。按Stage A/B/C既有证据作固定源影响映射，只补未测／受影响项：网络／科研反例、逐座遥测、时段、60/61及恢复、零tick现金与发布故障／retry、查询只读、性能与内存。8ms同一预算域、512KiB/16MiB/64MiB等仍是待测目标；C的数量及合成导航不证明它们通过。V021-01沿已采用合法保存夹具，不能改SAVE_EVERY造成功 |
| L-C01／十入口动态未全覆盖 | **本阶段可接受**。采用稿要求十包装静态透明＋明确指定动态校准，并非每轮十种都调用。retry/new_round/takeover在本轮E02观察链未动态执行不能说全覆盖；同时319／55旧业务专项已经有真实retry，不能反向说“项目完全没测retry”。D作涉及加载／新轮／故障／只读的整合时补相应真实操作、请求边界与观察健康；不能在QC-H0冻结窗口为了覆盖而点retry |
| L-C02／QC-Q1/H1 | **可接受为未证明可达／不适用分支**。正常queued及非ready路径先清_sale，0根符合源；不要求伪造_sale以凑1根。将来出现真实保留同nonce的关闭路径，另测恰1根drop和原拒绝，不能放宽已有零根例 |
| L-C03／native、真人、Windows、OS失焦 | **本阶段可接受待验，归FT-11/12**。GUARD Control失焦不等于OS／应用失焦；恢复条件为统筹提供获准原生输入／设备或用户通道及互斥窗口，绑定届时新源／包、实际事件／焦点／地图与业务不变量。没有通道继续待验，不记失败或用合成结果冒充通过；后续门禁须验收或明确承接记录 |
| L-C04／popup原生／fallback | **可接受限定嵌入路径通过**。170/0只证当前真实嵌入模式；native／无法取得embedder等路径未运行，不同测试hash未整轮重跑不要求本轮补造。将来实际目标走fallback时，必须证明事件确达该窗口链、上下导航及Esc只关顶层；取不到证据不得降级后写PASS |
| L-C05／旧FAIL | **接受历史保留，不计新阻塞**。旧469/1是已采用的新旧预期分账，旧5016/1的F07MAT-01由新run闭合；原final仍false。后续发布材料必须分版列，不再把它们列为未裁定产品缺陷或改成成功 |
| L-C06／编排与固定身份 | **流程项保留**。popup引用身份静态断言失败后仍继续执行的编排问题，本轮不出修复通过结论；下批预检需锁定实际采用文件hash，硬前置失败应停手／单列更正后新预检再执行，不以说明文字把旧断言判绿。由统筹／执行者承接，不要求重跑已独立闭合的popup功能 |

FT-09旧35组合方案A、批D446/939、focus181／lifecycle300、夜地貌等沿既有台账，FT-08未获补图／改mask授权；本轮不将其变成新缺陷或宣称已全接。所有保留项没有被本稿关闭。

## 6. 独立链交接与本次结果

**可交独立Stage C复核。** 建议固定总提交728c2556、提交稿hash及上述分批源／run；重点独立核尚未被整批复核的运营／设备／单售符合性、regression19383/0原始trace与旧E01/E02承接，以及D-C01～03的范围分账。已有C1／QC／popup子项独立结论可按固定身份引用，不要求为了凑“同一新源全量”无差别重跑；若独立链发现实际未闭产品问题，按最小影响返修，不由PM预先保证独立通过。

产品结果：Stage C模块接入与输入定点门产品首验通过；FT-08完整矩阵／预算、后续内容、原生与用户体验仍待对应证据。协作结果：规格作者与独立测试角色分开，原FAIL／分版／合成与真实设备边界保留，未把提交索引过期状态当新增失败，也未把局部PASS冒充阶段全链完成。

本轮仅新增本研究报告；不改产品／测试／包／旧报告或证据，无commit／PR／分派／合并／任务关闭，无Stage D启动或M2放行。完成交统筹继续既定验收链；**本次为首验结果通知，无需用户回复。**
