# FT08-READ-R9-B3R2R：Codex PM 联读复核 B3／B3R1／B3R2

2026-10-20；唯一任务 FT08-READ-R9-B3R2R；状态：review，交统筹终验。

**结论：保留。可以承接“固定版本、负载及已认证的 libc 入口下，437 个 Q 窗五类均未捕获相交事件”的有限证据；不能据此验收 Q 无 IO 合同、C/U 资源豁免或整个 READ。B3R2 的 INCOMPLETE 恰当。新增 P1/P2/P3＝0/0/0。** 已披露的 focus 父窗关联瑕疵已有独立补记且不影响主结果，不重复计新增缺陷；原 IR-READ-01/P2、r9 NOT RUN、B3/B3R1 not certified、旧 FAIL、READ／Stage D／FT-08／M2 全部保持开放或原状态。

本审未参与三轮实现或采集；仅离线读取、哈希、源码比较、纯认证函数重放及独立算术复核。没有运行游戏、引擎、整轮、构建、采集 driver、sudo/root；没有替执行者返修。**本报告自身不得自我验收，统筹仍须独立读取本报告与原件终验；不冒充第三方盲审。** 若后续补证，由统筹安排新会话，本会话完成后停止。

## 恢复、范围与固定身份

根 R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；产品 P＝`R/product/energy-factory-formal-f1`。E0／E1／E2 分别为 P 下 `docs/verification/evidence/ft08/run-20261020T060244Z-read-io-b3`、`run-20261020T062804Z-read-io-b3r1`、`run-20261020T064403Z-read-io-b3r2`。以下产品路径相对 P，research／tasks／decisions 路径相对 R；E2 文件简称同时绑定下表 SHA256。T 为 E2 `full/trace.jsonl`，其事件行号等于 seq，末行 metrics 无 seq；W 为 `full/window-analysis.json`，M 为 `full/markers.json`，V 为 `drivers/diag_b3_verify.py`。

已恢复根 README、current-stage、唯一 Ready Idea、协作试点与需求地图、两级 AGENTS／PROJECT、规范 §3/7/18–21/23、三份报告及交接、统筹卡 L317–323、B1/B1R/B2/B2R、Q/U/C 裁定及 runbook、session-per-task 政策。历史入口的旧角色／阶段摘要不覆盖实际任务授权；本次没有阶段迁移、需求改动或另开执行任务。

固定分支 `test/ft08-read-r9-b3r2`；比较 `git diff ec024949...bd72be26`。提交链已核：

| 对象 | 完整 commit |
| --- | --- |
| B3 | `991ac7bfcc6f88b9b7ed196306613ecf42655a86` |
| B3R1／B3R2 起点／fresh 产品源 | `ec024949d666cf73e5c5cda8c75b37c686657c8c` |
| B3R2 证据 | `eb4de98a6ccc6b1b03c7c417f181355d470ca077` |
| B3R2 最终交付／本审固定 HEAD | `bd72be2604347cd71bb17c8aca4bfa8748f2227c` |

本审 Codex／系统标识 GPT-6 系列；精确模型 ID／推理档无独立字段，不补造。线程 `01a15821-d649-79c2-b328-4755f97a4733`；统筹所给外层 handle `term_5206b855-03f5-4ca3-b290-d8a0c3fc3581` 仅引用派工卡。应用本地 code-review 技能（`/Users/guoyong/.agents/skills/code-review/SKILL.md`）；按其要求由 `/root/standards_review` 与 `/root/spec_review` 做两个只读辅助轴。两者均未参与实现、未写文件或运行目标；主审另行亲读源码、逐字节核对并从原始 M/T 独立重建所有窗口，未用作者 analyze/check 程序的运行输出冒称独立复算。

### 原始字节身份（本审重新计算）

| 代号／路径 | 行数／bytes | SHA256 |
| --- | --- | --- |
| B3 报告 `docs/verification/FT08-READ-root-IO-r9-b3-run-20261020.md` | 90／13637 | `a8940e72fac7e43b3699a1277f9f80fe7d7979d1326cdd14c05d23df9715cdf9` |
| B3 交接 `docs/handoff/handoff-io-r9-b3-20261020.md` | 23／4672 | `17b887a0264365ecae7502323c873bf969bdc40f82034d134aec47905a1fdf5b` |
| B3R1 报告 `docs/verification/FT08-READ-root-IO-r9-b3r1-run-20261020.md` | 98／12955 | `8294b1de0e1c5fb5b0eadb532bd0943b916a2ebbb47d3b2890983d1f43c5401b` |
| B3R1 交接 `docs/handoff/handoff-io-r9-b3r1-20261020.md` | 25／5118 | `6a9456c702451bdd8a2fd3e813abaa148333c5dd2232c0d27577ad43b6617da9` |
| B3R2 报告 `docs/verification/FT08-READ-root-IO-r9-b3r2-run-20261020.md` | 130／18161 | `a52691f8974a620b4ff607c33929ad8a63048288295fbbce6c3dfad4cef8db1e` |
| B3R2 交接 `docs/handoff/handoff-io-r9-b3r2-20261020.md` | 27／5554 | `c2085d2483a5c04c27e1e4c5b9a4506443098154b640d385a380f975aebe1fa2` |
| V：E2 `drivers/diag_b3_verify.py` | 144／12278 | `7f2bd5f1eaa4aa974a0ed914f9771fe85f14794e1ee5e51a66ea13b7a7720ea6` |
| E2 `provenance/numeric-normalization-only.patch` | 25／1759 | `573c3a0e0cdbc01aec9301edb685df9f6756c33612fca8a3ce2c2082badc989c` |
| E2 `failures/original-b3r1-replay.json` | 7／2028 | `4bfdbbfc01347abb31e1008a09f5762cc49c953e2766c6d44580a7a3cfe7c68b` |
| E2 `six-group-results.json` | 921／18768 | `cd6eb91909b4d2e37f3f416b5376d7758a5dfa492e382ef410a06b2a65393052` |
| T：E2 `full/trace.jsonl` | 12912／5288418 | `6bc56a0c7b23d2d12916a2b0c8014a36cf73e9fe7ed2b6379162f8aa947601ae` |
| M：E2 `full/markers.json` | 29291／741346 | `58412333f0b4b7b210fd1feadf26989d1a7ca69356c7190a69c800cbde433deb` |
| E2 `full/calibrations.json` | 12290／232963 | `954b723dc1c24afcb44c4fe9ed87110d1f43d8b4b473b360b8af316b744f8510` |
| W：E2 `full/window-analysis.json` | 35413／918856 | `c4fa7f65e167fa063e39b58b41187e924b57be43d458e8dd5c33c30b67dc2748` |
| E2 `full/window-cross-check.json` | 11／342 | `5cc055a9fc5561757fd0ef611f17b9a74974601fb83f3485b74e86f8dbe6612f` |
| E2 `full/window-classes.csv` | 2276／147528 | `9cfbdb0ad32d6263080c52e1238219fb1a108c2c5c942bbf00737c30a7249a3b` |
| E2 `full/event-ledger.json` | 95019／3235012 | `e8d84500d9ad95eaa02d0e16572e16628c94cfa479d5216178f01c34d3d5884a` |
| E2 `full/focus-events.json` | 3235／102759 | `bf9fc58ae9f43c426a4ba85267067eed3a0150afe4a88552201fa928458ef1d3` |
| E2 `full/focus-parent-link-note.json` | 20／390 | `8c3b902de83b1f0b9c10bad9313e34e6421b50a8a0df8394f5106f7d24f91f91` |
| E2 `SHA256SUMS` | 128／11934 | `340ee38df1a68a1747518c04a4e34514a9b6d3a5aa1b07e121a4da4eb9209297` |

上游固定：B1 报告 SHA `5532220df1a3b48a3f4e04769dde2b9d73b61625a9be0b7b61b87e1a65b26fa5`；B1R `research/2026-10-20-FT08-read-b1-observation-review.md` SHA `4d3cccc513b461c9b87faefc53c0f185139d03ca289d4ebbf27afd72063b9481`；B2 报告 SHA `8b3e3aa932fc61f9359f8621e4ff1eb475d20df3898dd3b6b8cd3da2e62afce0`；B2R `research/2026-10-20-FT08-read-b2-run-review.md` SHA `22e62c5e3ef502863b155601ac13dad37e43dc9372bd57da00eb5fc7aae8a6ba`。Q/U/C 裁定 `research/2026-10-20-FT08-read-first-shell-io-ruling.md:L24–37` SHA `b107f7c204ca3a17bc64cbc2d79ac4ad22d0d4c33c40295dc43d02acbf965852`；runbook L46–53/139–145 SHA `f56f1132af34aacf2e0641004a600c4a4419b9d1d918cc431a86ad5b73a8465a`；会话政策 `decisions/2026-10-20-session-per-task-policy.md:L3–9` SHA `23904d5c64b280ff6697b07c0fd0cff1fbda2c1ef3b41b7c676b237abcdd8173`。上游仅用于约束本次审查，不重新验收 B1/B2。

## Standards 与 Spec 分列

| 项目 | Standards 独立轴 | Spec 独立轴 |
| --- | --- | --- |
| 对照 | AGENTS、规范 §7/19/20/21/23、协作试点、会话政策 | 本轮用户任务、统筹卡 L317–323、Q/U/C 裁定及 B1/B2 前置 |
| 结果 | 新增硬违规 0；影响本次交付的判断性代码味道 0；P1/P2/P3＝0/0/0 | 新增缺失／越界／实现错误 0；P1/P2/P3＝0/0/0 |
| 证据 | 仅新增文件；32,229 基线与128清单项逐项吻合；三报告/交接保留原失败、F/I/H、模型/session、限制和交审边界 | 端口唯一差异不删断言；原红测可复现，六组及 fresh PRE/POST各36符号通过；437 Q无相交与C/U计数吻合 |
| 已知瑕疵 | focus 的空 query_ids 已明确披露并另加 note，未回写；不重复计新缺陷 | 主分析依据 marker parent标签与时窗，不依赖该数组；C425–430/U443–445重建与note一致 |
| 边界 | 本 PM 第一道复核结束仍待统筹终验；不自行关闭任务／阶段或本审产物 | 仅承接固定通道的观测结果，完整READ与C/U豁免没有被证明 |

两轴原结论均为新增0/0/0；不以一轴的合规替代另一轴的充分性。主审 A–G 的证据核对如下。

## A．提交、隔离、失败原件

**F／已验证：** `ec024949→eb4de98a` 124项A；`eb4de98a→bd72be26` 7项A；合计131项，M/D/R均0，精确落在 E2 与新增报告/交接范围。逐项与最终 Git blob 对账，当前字节全部相同。src/content/assets/project.godot/formal_main.tscn、五 JSON、公共 DTO、保存、全部既有 tests 均无 diff；不是只检查了产品源码子目录。当前 tracked 工作树 diff＝0 bytes。B3/B3R1 的报告、交接、失败和证据也包含在起点基线，未被新轮覆盖。

E2 `provenance/tracked-baseline.json.gz` SHA `0a66db8cec0ad86ece8702cd49d2d84f4349d4b2bf69a73a25d49b25e16854c4` 解压为32,229项，集合精确等于 ec024949 的 Git tree。主审对每项重新读当前文件，核SHA256/链接文本，并另按 `SHA1("blob "+len+NUL+bytes)` 与该 commit 的blob对账：**32,229／32,229相同，两种差异均0，读取成员合计1,499,171,911B（含链接目标文本）**。不将此快照结论夸大为执行者全部历史命令的审计。

承接 B2 `old-evidence-before.json` 的**3,046项＝3,045普通文件＋1链接**逐项重新核尺寸/SHA或链接目标，差异0；普通文件合计28,848,451B。另 E0/E1/E2 的 SHA256SUMS 分别118/109/128条全部通过；加各自清单自身分别119/110/129项。E2 `provenance/replay-inputs.json:L1–82` 的16组源/副本逐字节相同；`full-reuse-identity.json` 七组来源身份相符。E2清单外另有两份报告/交接，因此129＋2＝131，无历史未跟踪物混入这些提交。

E0 `gates-failure.json:L1–5` SHA `6d6d0f248c75c47752fd8649d3af5965077f7f41cf0717ffcd6d79a2eae589c6` 仍 shutdown 失败；`postmortem-audit.json:L1–1110` SHA `45b2f0d7781a7af7f68a595ac30e593b71d14b2dc51c5466a13ae1d4b137f809` 是事后分账，不取代原失败。E1 `gates-failure.json:L1–6` SHA `b1c7d84e2aed5e4990bddc1d7ab4fe2cdac01ad4c11144b45da6739a464fd862` 仍 bind 失败。B3报告L3/63–88与B3R1报告L3/76–96仍 not certified、实际产品query0、Q/U/C NOT RUN。

旧 r9 `final.json:L1–7` SHA `baedc555341d90f2ad4c74e25a5c05988640c14e23d451cb647c0ac16e847324` 仍 NOT RUN。旧 READ `run-20261019T205100Z-read/final-integrity.json:L2–6` SHA `02153fa658b867c46f6b664ba5efa63ff309c6d6ffcdd1e8aef571731f51fff5` 仍 pass=false／FAIL; STOP；notify-r2同名文件L2–4 SHA `8f1c35affee8a1b75f57389070e94b7aa99bba9b4378655279ee9b1008fd1d21` 仍 INCOMPLETE。新认证没有将任何旧FAIL改绿。

## B．唯一认证修复、红测与六组

E1 `provenance/shutdown-timing-only.patch:L1–52` SHA `6e663987d1d5d2b2d8ed254ed50f6278a758df812790b7aab9aa03a8fb16c450` 与实际B3→B3R1源差异相同：仅 shutdown 在调用前对真实socket取peer/local栈快照，保存/恢复errno；其它emit经原wrapper，不建持久FD表、不回填其它socket端点。E2 `provenance/native-source/diag_b3_interpose.c:L279–283` 是相同修后源码，SHA `4a51e8fb24e8bc431d756cbed671cbb6f41f79e2439899a0afec8fc29d80eab1`；实际库SHA **`165b8ee1dbc51afca1db4b30b220135b01e79756ebda1788f21852f49d84e51c`** 在B3R1认证与B3R2 fresh整轮一致。

原certifier SHA **`12ef2944c7a7c49d484e79f70ef987e2a79479e46c872d22bfad0c49ad200592`**。B3R2实际diff逐字等所存25行patch：仅V L78–81新增 `type(value) in (int,float) and value==int(value)`，L102–103格式化port/client_port/udp_port。没有修改pid/tid/fd原处理、marker、原日志或时窗。V L86仍同PID/TID且完整hook区间在控制窗内；L107仍同listener FD、local等真实完整server端点、result0；L109–115仍精确peer/local/requested endpoint/FD/返回；L121仍要求网络path空，防复用旧文件路径。新SHA与报告、gates、full-controls一致。

独立离线结果：原B3数据配原函数仍在shutdown红；原B3R1配原函数仍四组C绿、Godot PRE/POST bind红。Godot port=59197.0/59199.0被原f-string加`.0`，与原trace的整数端点不等，未把这一失败解释为产品问题。新函数对59197／59197.0等价；非整值59197.5、字符串、bool、NaN、正负Inf均拒绝（异常也属拒绝），没有截断非整值。独立重做六组×错bind local／shutdown peer／connect peer／bind FD／mmap path，**30／30拒绝**。这里只改变内存副本，没有改原件或运行采集。

| B3R1原始组 | PID／TID | 原认证器 | 固定新V |
| --- | --- | --- | --- |
| 独立C PRE／POST | 57311／259100369 | 各36符号通过 | 各36通过 |
| 无关C PRE／POST | 57527／259100585 | 各36符号通过 | 各36通过 |
| Godot PRE／POST | 57551／259100648 | 各在bind失败，后续未执行不补判 | 各36通过 |

E2 `six-group-results.json:L25–920` 六组、`coverage.csv` **216条PASS＝6×(10＋7＋4＋4＋11)**，另6条dup3 NOT COVERED。整轮 `full/full-controls.json:L2–4/96–388`（SHA `5ffb04c4960760c688de60012f0e97fd6a703907d3bbdc6658ff6debe440a033`）的fresh PRE/POST也独立调用纯函数验证，各36通过；file FD10，TCP PRE54259/54260、POST54275/54276，非“native成功就认证”。无关进程实为顺序运行，合成重叠只认证PID过滤；坏FD非loopback返回EBADF不能冒充真实外网正控。限制与报告L51/64–78一致。

## C．fresh源、时钟与437个Q窗的独立复算

`full/fixed-input.json:L1–6065` SHA `3cd9be289c9d2c8fd808ccd6f7d70ae353d8ebb2f102cc6aa9c50648871a55e4`：源固定ec024949，overlay=[]。`runtime-snapshot.tar.gz` SHA `b5bebf11ac85f86f66faf145c7b839c1b310bb8c4136d087587ae3d1971b4c67`；主审只在包内读取，不解包覆盖，**2,753文件/链接**均与index尺寸/SHA/目标相同；其中**1,449源文件**另与ec024949 Git blob全部相同，651组source SHA／MD5与ctex SHA全部一致。外部test-only runner/marker/canary另列于argv，不冒充产品overlay。

实际PID85279、UID502；910个marker进出均TID259167436，trace另有5个后台TID，复算**包含所有6个线程全部12,911事件**，未仅筛主线程。`prepare-mutex.json`、`launch-mutex.json`、`mutex-after.json`均空；`protection-result.json:L2–4`为metadata identical／contents_read=false／changed_input=[]。前后default快照同SHA `efda08faa359eba05ffe3a567335f06cdbbf94e9033f8b1929ebf44d8087c513`；本审只读这些记录，未访问真实默认档内容。guard SHA `9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330`、native输入和argv重新对账相同。外层ps拒绝发生在prepare前门，未把拒绝写成互斥为空。

原runner `tests/formal/read_io/runner.gd:L50–119`与外部 `runner_b3.gd:L1–47`：真实Catalog/新Session/33经营步在BOOT，C前未建壳；Q方法未改，先不同selected ID再重复ID；C从 `_open_information` 前至完整可见；U四页/分页/设备选择过滤保留。M L147–173记录BOOT t33/checkpoint30/budget8000/shell_built=false，L13215 selected_cache_empty_before=true，L19130–19427记录首次C/built/complete_visible。**只证DTO选中缓存冷，不证资源／引擎／OS全冷。** 185 checks／0 failures和observer_final_gate仅是既有runtime门，不作READ验收。

从1024常规夹取＋910 marker夹取＝**1934样本**独立求交。timebase125/3ns，`A=ticks/24 µs`；本轮最大sample tick326388009632726＜2^53，16ULP＝1/32µs；double系数误差在该tick约0.000754924µs，加半ULP0.000976563µs仍小于该保护。对每样本 `B∈[A−after−1−1/32,A−before+1/32]`，交集：

`[435183414010643/32, 1305550242031975/96]µs`；ceil/floor后唯一整数 **B＝13599481687833µs**。marker脚本读数s的精确外包为 `[s+B−7/96,s+B+103/96]µs`，其中guard＝1/32＋1/24＝7/96，半宽 **55/96＝0.5729166667µs**。最短Q为id27的42µs，误差比 **1.3640873016%＜10%**；437个Q均precision eligible，ineligible＝0。与W L8–27/348–356一致，未借canary反推／移动时窗。

独立按marker id配对进出，保留kind/label/parent与原始script_us。对每个窗口边界 `[a0,a1]、[b0,b1]` 与每个完整hook区间 `[lo,hi]=ticks/24`：可能相交当 `hi≥a0 && lo≤b1`；其中确定相交当 `hi≥a1 && lo≤b0`，其余保留boundary。对**455窗＝437query＋18phase**逐一扫描所有事件，确定/边界集合与W逐项相同，差异0；再独立按10/7/4/4/11符号分类，逐类集合、计数、最终verdict全部一致；CSV的**2275数据行＝455×5**也全部对账。437个Q各五类均not hit，确定候选0、边界候选0；未过滤失败metadata调用。

| 父phase／id／W起始行 | phase时长µs | query数／最短µs | 独立观测结果 |
| --- | ---: | --- | --- |
| Q_COLD_IDS／4／L23852 | 37152 | 288／42 | phase及Q均无事件 |
| Q_REPEAT_ID／294／L32514 | 11987 | 128／52 | phase及Q均无事件 |
| C_FIRST_SHELL／424／L33042 | 302961 | 6／77 | phase116事件；6个Q均无事件 |
| U_OPERATIONS／432／L33824 | 621086 | 6／84 | phase及Q均无事件 |
| U_RESEARCH／440／L33956 | 133250 | 0／不适用 | phase无事件；不能冒称正数API覆盖 |
| U_DEVICES／442／L34286 | 469515 | 3／108 | phase17事件；3个Q均无事件 |
| U_REGION／447／L34862 | 170580 | 6／78 | phase及Q均无事件 |

**288＋128＋6＋6＋0＋3＋6＝437**，五类各437/437 not hit。最近者为C内query429，script_us=[16532876,16532953]（W L32910），与T L12646的stat区间；精确复算：

`326387957308582/24 − (13599481687833+16532953+103/96) = 12923/32 = 403.84375µs`。

该stat访问`wind-rotor-day-04.svg.remap`，result-1／errno2，仍参与最近距离与命中检查；没有把失败访问当无IO或漏掉边界候选。E2 `window-cross-check.json:L2–10`的exact rational结果由本审独立得到相同数字，未仅信其status字符串。

## D．C／U事件、归属与最终不可判

**F：** C完整phase有116条，均主TID259167436、boundary0；其中file3、metadata87、fcntl_other26。U_DEVICES完整phase有17条，同主TID、boundary0；metadata13、fcntl_other4。原始事件与focus复制逐条相同。两phase内嵌query全部无相交，不把phase事件写成Q命中。

| C字体事件／T行 | start_ticks→end_ticks | 核对结果 |
| --- | --- | --- |
| 12632／open | 326387956164778→326387956204412 | FD10／result10／errno0 |
| 12634／mmap | 326387956205236→326387956205527 | FD10／size3202372／offset0／prot1／flags16386／address=result5631393792／errno0 |
| 12635／close | 326387956205651→326387956205723 | FD10／result0／errno0 |

同一路径 `/System/Library/Fonts/LucidaGrande.ttc`，生命周期在C内且与所有Q外包窗不相交。3,202,372B是映射请求长度，非实测物理读字节；至trace末未见匹配地址/长度的munmap，不据此断言泄漏或长期持有有界。C的metadata独立计数 **stat37＋access6＋getattrlist28＋fstat16＝87**；路径涵盖导入/ctex、缺失remap、祖先与字体。U_DEVICES **stat6＋access1＋getattrlist4＋fstat2＝13**；路径对应设备overlay `g1-r0-day-selected.svg`、import/remap/cache及祖先。其余指定U phase无相交事件。

V认证集合不含fcntl_other的具体命令语义；E2 `drivers/analyze_b3r2.py:L41–59`（SHA `8285298f6b87c1594b82279dd55197dbcc8681801ca1b3f090ccd7384da04764`）将此类unknown保留，保守令各类最终verdict unjudgeable，同时保留各类已知确定命中。**“最终不可判”不等于没有已知事件；file3/metadata87、metadata13不能被unknown覆盖掉，也不能因4种FD复制符号绿灯而认证全部fcntl。** 该处理未降低判据，不是误把C/U事件归Q。

**I／受限推断：** 字体访问与首次壳准备、overlay访问与设备选择/筛选绘制在时序和路径上相符。**H／待验证：** 唯一调用栈、必要性、重复加载/长期持有与成本是否有界、是否满足Q/U/C裁定L26–37。系统字体并非登记产品美术白名单；不能按“本地／像资源／引擎活动”自动豁免；本轮也不足以判DTO查询缺陷。B3R2报告L86–102/116/124–126正确保留这些区分。

## E．覆盖上限、全局账与观察器成本

E2事件账逐seq重新计算phase_membership，全部12,911条均保留；**10,593条phase外**，其余2,318条＝PRE95＋BOOT1927＋SETTLE_01 35＋SETTLE_02 34＋C116＋U_DEVICES17＋POST94。其它phase0。启动、TAIL、窗口间隙、匿名映射、失败调用均未因Q阴性被删除。报告L98与event-ledger的outside_count一致；phase外不能全称启动成本，仍包含TAIL和间隙。

T seq1–12911连续，首尾observer_begin/end及L12912 metrics齐，全行recursions/log_failures、metrics recursions/failures均0。logger **12911次write／5,288,215B＋summary一次203B＝trace5,288,418B**；2,137,546ticks／24＝1,068,773/12µs＝**89.064416667ms**。原始write与F_GETPATH/端点查询自观察排除不消除真实IO；该区段也不包含全部探针／marker／summary成本，不能拿query时长或进程20.913847s当产品性能通过。send/recv可能嵌套sendto/recvfrom，不能相加成独立payload总量。

从vm-before/after原件相减：**Pageins30377、Swapins708018、Pageouts482、Swapouts695468、Compressions3027379、Decompressions3004645**，与W/system一致。wait4整进程major748／minor50807／inblock0／outblock0，exit0；默认iostat仅四设备累计快照。均不能归因某Q窗或推出零物理IO，逐窗PgIn／物理逐事件仍NOT COLLECTED（W L35334起；报告L108–116）。

报告L68–72/110–116与V L72–77/144的边界相符：仅本次可interpose的36个libc入口及正控负载；**dup3、直接syscall、不可interpose内部／别名绑定、其它运行时、未单独认证的fcntl_other、内核PgIn/物理逐事件、跨OS/Windows、未来负载**未认证。绕过hook的FD复用/映射、部分munmap、未知路径与无调用栈亦限制归因。前后样本和健康计数不能保证任意未来压力下不丢；**not hit≠零IO**在三报告、交接及本审均保持。

## F．结论边界、辅助瑕疵与未解项

仅接受固定ec024949产品源、已绑定引擎/库、当前fresh负载、观察器扰动及同域时间模型下的libc通道结果。六组认证和runtime185/0不能外推全进程/全部syscall/物理零IO，不能使READ通过；C/U有实际访问且必要性/有界性尚未证明，因此**INCOMPLETE而非READ PASS**。IR-READ-01/P2、READ、Stage D/FT-08/M2保留开放，不修改任何合同或门槛。

已披露辅助瑕疵：E2 `drivers/check_windows_b3r2.py:L31`（SHA `08200f137637f1ca53d3179eb9b8b12542e1bf2eb7906d5931207b6b8c8a4fc9`）将query的label型parent与数字phase id比较，导致focus L2795/3222的query_ids=[]。报告L104、交接L21已主动披露；新note L4–15只补记C425–430／U_DEVICES443–445。主审从原始marker parent_phase和嵌套边界独立重建，恰为6／3；W主分析保留label parent，其事件求交不依赖focus query_ids，因此455窗/437Q主结果不受影响。**只按已补记辅助瑕疵保留，不要求回写旧台账，也不以此要求重跑或增加本轮返修。** 若后续另建消费者需要该关联，应读取note/原markers或由统筹另派新版本修复，不能消费空数组推断无内嵌查询。

未解项及需补证方向（不是本会话授权）：全进程／直接syscall／内部绑定和物理逐事件覆盖；fcntl_other语义认证；C字体与U设备访问的真实调用栈、用途/必要性、重复加载及长期持有/成本；旧r9观测链唯一根因和候选事件归因；未来负载/压力/长跑/其它OS及产品性能。欲据此关闭READ，须由统筹另定新任务提供足够覆盖/正控与逐源归因/成本证据，或继续保留INCOMPLETE；不能仅重命名现有not hit为零IO。

## G．事实分级、旧P3补记、交接与停止

**F／已验证：** 固定bytes/提交范围、32,229/3,046项对账、唯一源diff、原失败与六组重放、精确时钟和455窗求交、五类计数、C/U原始事件、全局VM差及logger算术。**I／推断：** 该固定通道在本负载可用、C字体/UI设备资源的候选用途；没有把路径/时序等于唯一因果。**H／待验证：** 全部IO/系统物理/未来负载、资源必要性和有界成本、完整合同与阶段通过。与三报告F/I/H以及规范§7/19/23一致。

B3顺带提交的两笔旧P3补记 `docs/verification/FT08-READ-r9-r2-p3-corrections-20261020.md` SHA `1bcac065ddbd131f4d042ea7fbaddc76ca772db5a0ab81232725a1cb3cedb504`，本审核其对应原件：r9 trace SHA `75ac46cfdaa8a33cd1f98f5206013080331b8994817c501b7b06465d9dd292ad` 的L7665–7674确为十条字体RdData，L7675为/dev/disk3 RdMeta来源未定，未并回字体；固定Godot源码 `E0/provenance/godot-os_unix-ed1daf0bf.cpp` 1297行、SHA `436fc84af57395c212cb3f616244fb049de7127902faa61aa77ddf8a61ffef6b`，setup L113–123／get_ticks_usec L391–404确对应所述实现。两笔补记内容可承接，不回写旧稿、不代统筹关闭旧问题；旧trace有非UTF-8字节，核行使用原bytes，不清洗或覆盖原件。

| 等级 | 本次新增／处理 |
| --- | --- |
| P1 | 0 |
| P2 | 0；原IR-READ-01/P2继续开放，不等于没有未完成门禁 |
| P3 | 0；focus为已披露且已有note的辅助瑕疵，不重复新增；两笔历史补记不由本审自动关闭 |

**产品结果：** B3/B3R1原失败和B3R2有限正负证据可追溯，437Q五类阴性观察可以承接；C/U与READ仍不可据此收口。**协作结果：** 分会话授权、失败即停、原件保留、固定提交与只读独立复核链成立；未取得执行者完整工具调用审计，不用当前哈希证明其历史上绝无其它动作。统筹终验尚未完成。

正式交付仅新增 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-20-FT08-read-b3r2-review.md`。无commit／PR／push／merge；未改产品、既有tests、五JSON、公共DTO、保存、被复核报告、旧证据或旧FAIL；未运行游戏/引擎/整轮/sudo/root，未补采/返修，未接V021/D3b/D4或其它任务，未关闭任何门禁。只读离线复核与报告编写完成；本审产物待统筹终验，不自我验收。完成通知，无需用户回复；本会话到此停止。
