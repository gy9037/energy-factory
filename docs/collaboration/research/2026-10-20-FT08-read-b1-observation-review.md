# FT08-READ-R9-B1R：Codex PM 定点复核 B1 观测认证

2026-10-20；唯一任务 FT08-READ-R9-B1R。

**结论：通过，仅接受 B1 为“本机、本构建、当前 C fixture 与 Godot PRE/POST canary 的 libc 符号拦截诊断通道认证”。新增 P1/P2/P3＝0/0/0，无 B1 返修项。** 这不证明 libc 的所有调用入口均被覆盖，也不证明物理 IO、元数据或网络全覆盖，更不证明 READ 零 IO。原 **IR-READ-01/P2、READ INCOMPLETE、r9 NOT RUN、旧 FAIL** 全部保留；READ／Stage D／FT-08／M2 均不通过本审获得放行。

本审由非 B1 执行者的 Codex 产品经理完成，未补做 B1 实现或运行。此为 PM 第一道限定复核，交统筹终验及决定后续投入；**不得自我验收本审产物，不能声称统筹终验或第三方盲审已经完成。** 不启动整轮补测，不替执行者返修，完成本文件后停止。

## 身份、授权与复核方式

- 研究根 R：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；产品根 P：`R/product/energy-factory-formal-f1`。
- B1 证据根 E：`P/docs/verification/evidence/ft08/run-20261020T041017Z-read-io-diag-b1`；E3＝`E/attempt-03`。下文产品路径相对 P，research／decisions／tasks 路径相对 R。
- 固定起点 `b91191160070b54961b0e4fd7237c36eaee83a27`；交付／复核时 HEAD `5cd44bdd662a9a92a90491ef67a58fc5e785bb89`，恰有一条提交，父提交即起点；分支 `test/ft08-read-r9-b1-observation-diag`。
- 本审模型为系统标识 GPT-6 系列；未取得精确模型 ID／推理档位，不补造。`CODEX_THREAD_ID=01a15794-1322-7ac0-b371-73d76f49ba61`；统筹卡 L308 的外层 handle 为 `term_f10b7201-63c8-4b93-88a0-1b71035718e2`，未独立操控／枚举该终端。
- 授权依据为本次用户 A–F 任务单及 `tasks/coordinator-session-handoff.md:306–308`。已恢复 README、阶段页、唯一 Idea、协作试点／需求地图、两级 AGENTS、PROJECT、锁定规范 §3/7/19/20/21/23、上游三稿及一任务一会话政策。旧阶段摘要不能覆盖本次固定证据／授权。
- 应用 code-review 技能，以 `git diff b9119116...5cd44bdd` 固定比较；同任务内 Standards／Spec 两个只读辅助审查分别为 `/root/b1_standards`、`/root/b1_spec`，均未参与 B1 实现，均无写文件／运行。它们是本 PM 会话的辅助审查，不冒充外部第三方盲审。主审另行亲读源码、解析全部日志、核 SHA、独立计算后才给下列结论。
- **F／已验证**：固定字节、Git 对比、原始日志字段及算术；**I／推断**：由这些证据支持的有限通道可用性；**H／假设或待验证**：等速偏移模型的外推、绕过 hook 的调用、内核／物理 IO 和未来负载。不得以 H 判通过或判产品缺陷。
- 本审仅进行只读 shell／Python 计算；`python3 -B` 避免写 pycache。审读 verifier 后，仅在导入模块时调用纯读取 `certify(E3)` 并比较返回值；没有调用会写 certification 的 CLI。独立复算不依赖该 verifier 作为唯一 oracle。网络仅只读核 Godot 官方时钟源码；没有游戏／引擎／fixture／driver／编译／sudo／fs_usage 运行。

## 固定对象与 SHA256

以下全部由本审从当前原始 bytes 重算。正文引用代号时，同时绑定本表 SHA；JSONL 行号等于本次 trace 的 seq（已核无空行、连续编号）。

| 代号／文件 | 行数／bytes | SHA256 |
| --- | ---: | --- |
| B：`docs/verification/FT08-READ-root-IO-observation-diagnostic-20261020.md` | 126／19052 | `5532220df1a3b48a3f4e04769dde2b9d73b61625a9be0b7b61b87e1a65b26fa5` |
| H：`docs/handoff/handoff-io-observation-diagnostic-20261020.md` | 34／5209 | `41250658883577adaf515724d162f8e84d63740f462760e8a3da7d941cdc56b5` |
| I：`tests/formal/read_io/diag_b1_interpose.c` | 146／6404 | `64b3b8ce93830e488327361f2913abcac22634afa410ee73ecaa99be61b12057` |
| D：`tests/formal/read_io/diag_b1_run.py` | 135／7857 | `d5e5bcc01ea05f41a18152281e592711927ca2f6162769f9f21e8c2701da370f` |
| V：`tests/formal/read_io/diag_b1_verify.py` | 146／8794 | `57a41129a687055b2a32bc0e248512fabd6b2456c586f455fedac2ab87493efb` |
| F：`tests/formal/read_io/diag_b1_fixture.c` | 39／1752 | `c424c4c1f6cef1eef6b5f0c849730f22defb6935eeca8f948b58368836e2370b` |
| K：`tests/formal/read_io/diag_b1_clock.c` | 20／1045 | `84ba91c16f4826c6e8afcfd538bbdbe15c6288de892b3fed55b8d24f62fa6dec` |
| G：`tests/formal/read_io/diag_b1_godot.gd` | 37／1526 | `588b83f052a97e0299082c1d6051fcc4753119ad96e0067eef678c43d32dbb3f` |
| X：`tests/formal/read_io/diag_b1_exec.c` | 14／648 | `1bed14ed984205a434cba5bb6b9df9dfef42c2eae1c9dde6d2acd196634dc533` |
| M：`E3/godot-markers.json` | 145／3026 | `1269071be20105aac73f7c00e3ae39b944112395756f8257236b5edc0257ea93` |
| C：`E3/certification.json` | 153／3904 | `7f4250b6ae1a7687dbc2164e7fd3de1895d43940639ce164e7111593ade88d83` |
| T：`E3/godot-trace.jsonl` | 78／26975 | `329e10e8687c5c531fc8728df850eff52c34e011fc053a3c5f630a18771fe8d5` |
| S：`E3/standalone-trace.jsonl` | 387／160340 | `13bcdb020c20a72acc37c88ec2bb3bfd62e33b642cb23df2e8287881c98b30f1` |
| U：`E3/unrelated-trace.jsonl` | 387／161620 | `0cbe2cbc12d53f091f3065e6c2159f5f8d8d2f83c79b07e1202f80c80585fe3a` |
| O：`E3/standalone-stdout.txt` | 64／7596 | `5cac15ea67676907d0c18e98bd9da78af045a4a5cc65c9ff1b62caf593472a7f` |
| O2：`E3/unrelated-stdout.txt` | 64／7596 | `0679fbd22ab6706e2e196bb623d13e8397395cd56750b0ce4cd671d1079368ea` |
| A：`E3/godot-control-audit.json` | 306／9106 | `eb755f504cffdb8d237df7c8120ed46cd036cd1fe958d58815424c456f071029` |
| E3 `manifest.json` | 43／3351 | `2b3c2f5060343f8d0773ff60afb496c9d166657619b568aa8c7494cbb2620e3b` |
| E `SHA256SUMS` | 211／20327 | `525b8a364358517088170761f94b7eec2e967c4a5d2fb3d477760bfc5ba14021` |
| E `old-evidence-before.json` | 11334／714353 | `8c38394bbbbfb157caae8aced65229fc39f03a7404ed2018ccda1a79376af6ae` |
| E `old-evidence-integrity.json` | 6／88 | `8c443d33ed80fbc935844f7d7ac7b93e136d259ef9b73a381294868e549d56e6` |
| E `README.md` | 15／1431 | `b4a492052ce6ea1de47fd166a8121241fc9d32c33d4527910f687d5d46b3a73b` |
| E `SOURCES.md` | 10／2478 | `9644432a864ab0866ba28b9e800507bf387829c20d226fadbeb74152bf9e8642` |
| 上游 A1：`docs/verification/FT08-READ-root-IO-r9-analysis-20261020.md` | 221／33459 | `4c768cf6d221658daf7700eebd7bfeb77870fe9b7d708e8f95b5d856cdba59e7` |
| 上游 A2：`research/2026-10-20-FT08-read-r9-analysis-review.md` | 201／29704 | `72adfdbcadf2ed3876af97deb2a1291ac0d64e196f39662e0b839e85e39cc7a0` |
| Q/U/C 裁定：`research/2026-10-20-FT08-read-first-shell-io-ruling.md` | 47／8366 | `b107f7c204ca3a17bc64cbc2d79ac4ad22d0d4c33c40295dc43d02acbf965852` |
| `decisions/2026-10-20-session-per-task-policy.md` | 15／1869 | `23904d5c64b280ff6697b07c0fd0cff1fbda2c1ef3b41b7c676b237abcdd8173` |

统筹卡读取时为 308 行／86658B，SHA256 `1f1338495688be7c739295a980bc4694aca9540872b85865bcbead2cdcb3145b`；L306 为 B1 原任务，L307 为交付声明，L308 为本次复核分派。它是可继续追加的协调记录，本审不修改它。

## Standards 与 Spec 分列

| 项目 | Standards：规范与执行边界 | Spec：本次 A–F |
| --- | --- | --- |
| 新增发现 | 硬违规 0，判断性代码味道 0；P1/P2/P3＝0/0/0 | 范围内缺失／越界／当前认证实现错误 0；P1/P2/P3＝0/0/0 |
| 独立结论 | F/I/H、固定版本／原件、失败保留、交审后停止符合 §19/21/23 及会话政策；没有可证的授权越界 | 提交隔离、双正控、负控、有限日志健康、条件性时钟区间与限定 certified 均由证据支持 |
| 关键依据 | B L7–13、49–56、69–84、111–124；H L3、24–34；下列 A/F | F L19–37；V L17–59、73–139；S/O 全量与 T L58–78；下列 B–E |
| 不外推 | 未取得 B1 完整工具调用审计，不能以 Git diff 证明其所有历史动作；未宣称第三方盲审／统筹终验 | 仅当前 fixture/canary 的已观测符号通道；不是通用全覆盖 certifier，不关闭既有运行 P2 |

两轴辅助审查各自报告零新增问题；本审没有用一轴的通过抵销另一轴的缺口。既有 IR-READ-01/P2 是上游开放的运行证据缺口，不重复计为本 B1 新增缺陷。

## A. 提交、隔离、白名单与原始字节

**已验证：** `git diff --name-status b9119116...5cd44bdd` 全部 **221 项 A**，无 M/D/R；路径集合精确等于 **7 个新增 `tests/formal/read_io/diag_b1_*`＋2 份新增报告／交接＋E 下 212 个普通文件**。其中 212＝211 个 SHA 成员＋SHA256SUMS 自身。按这三个允许集合独立重建 221 项白名单，与提交无遗漏／额外项。没有夹带原有未跟踪产物。

相对 b9119116，`src/content/assets/project.godot/formal_main.tscn/export_presets.cfg` diff 为 **0 bytes**；相对产品基准 `88eb781128dbb8a40ae64426c79bc59883eee646` 同组也为 **0 bytes**。`tests/` 仅上述七个 A；当前 tracked worktree diff 也是 0。全部 E 成员的当前 bytes 与 5cd44bdd Git blob 一致；211 行 SHA 清单无重复名、普通文件集合精确相等、哈希错误 0。E3 manifest L12–35 的 **9 份诊断源码／既有 canary/markers 快照、12 个构建／扩展描述成员** 均逐项重算相符；9 份源也与交付 tests 源同 bytes。

**旧证据全量复核：** 读取 `E/old-evidence-before.json:L1–11334`，逐个比较其 2833 个普通文件的 bytes/SHA，差异 **0**；目录当前普通文件集合也无增减。它们是 r9 **2794**＋preflight **39**，合计 **25,356,447B**，包含后来新增的 810,216B 完整索引。与 A2 的“2832 普通文件＋1 符号链接＝2833 项”不矛盾：A2 排除了完整索引自身；B1 普通文件数加入该索引、未将符号链接计为普通文件。唯一 `shader_cache` 链接仍指向同 r9 的 engine-cache/shader_cache，未跟随重复遍历。B L71、120 的 2833 普通文件口径成立。

关键抽核如下；旧测试 bytes 同时与 b9119116 blob 一致，旧 FAIL 封套亦相同。对未跟踪旧证据的“历史从未改变”不作超出前置快照／既有外置 SHA 的保证。

| 原件／行号 | SHA256／核对结果 |
| --- | --- |
| `tests/formal/read_io/canary.c:L71–88` | `151b8ddaac261ca37c49bb06b20015c7408434542668973b5203919554d30ebf`；未改 |
| `tests/formal/read_io/markers.gd:L9–25` | `9e5fc29d50154b1afd9b396179912e5d389e1186f1be5a94121dbf9fcad68491`；未改 |
| `tests/formal/read_io/parser.py:L123–126` | `fde99f141ff5d2944641e38da654d297d7d663447ccebde02648a6cc40139547`；旧方向问题未被本轮回写 |
| `tests/formal/read_io/runner.gd:L1–165` | `dc8b786aeafe18915a6e73aded5edca381a8b7d07bd7a791eca35c185a828a21`；未改 |
| `tests/formal/read_io/driver.py:L1–415` | `903147c3d13d1a8c785f3e92e9df93e6de83ffcda9922cf3d975f8e9d1e4cd3b`；未改 |
| `docs/ft02/ft02_launch_guard.py:L1–364` | `9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330` |
| r9 `trace.txt:L1–11992` | `75ac46cfdaa8a33cd1f98f5206013080331b8994817c501b7b06465d9dd292ad`；2986008B 原字节保留 |
| r9 `analysis.json` | `343282642f37cff6d5c2a8b99f4055b99634ee0da78147b3d86e497a3880249f` |
| r9 `markers.json` | `56ac38a50ead16003eda34aee0082c541656587d1d67d726fc97319892b299b4` |
| r9 `final.json:L1–7` | `baedc555341d90f2ad4c74e25a5c05988640c14e23d451cb647c0ac16e847324`；仍 NOT RUN |
| preflight `archive-index.json:L1–149` | `e99d249c3be182998eabeacf5e8affc1eb00866996520f24a4bd795ca3c78309` |
| preflight `archive-index-full.json:L1–14279` | `53aea94d5c709e1a45c82fc1ed9cc4ea90d9de68e617ad00b0eac40113076829` |
| `run-20261019T205100Z-read/final-integrity.json:L2–6` | `02153fa658b867c46f6b664ba5efa63ff309c6d6ffcdd1e8aef571731f51fff5`；pass=false、FAIL; STOP |
| `run-20261019T205800Z-read-notify-r2/final-integrity.json:L2–4` | `8f1c35affee8a1b75f57389070e94b7aa99bba9b4378655279ee9b1008fd1d21`；pass=false、INCOMPLETE |

上表最后两 run 均位于 `docs/verification/evidence/ft08/`。B1 根空 trace、attempt-02 的失败 stdout/stderr、E3 原始输出均已在 211 成员中逐字节校验，未为消除末尾空行／格式告警清洗日志。S/U/T 分别为 160340/161620/26975B，均保留最后 LF，全部 JSONL 行可解析；“日志可解析”只证明这些字节的格式，不证明所有 IO 都被记录。

## B. 符号边界、C fixture 与 Godot 双正控

**源码覆盖核实：** I L144–146 确实只注册十个符号：open、openat、read、pread、write、pwrite、fsync、mmap、munmap、close。I L96–138 保存参数、返回值及错误；F_GETPATH 在 L34–36，顺序 read/write 的 offset 在 L118/120 明写 -1，mmap／pread／pwrite 有给定 offset。munmap 的 fd=-1/path 空，由地址、长度、同 PID/TID 与生命周期配对。B L39–41、73、112–115 和 H L25–26 对这些边界披露准确。

**独立 C oracle 全量复算：** F L19–29 两线程各 32 次；每轮执行 open 或 openat→read16→pread16@4096→mmap65536→16 次 volatile touch→munmap→close。65536/4096＝16，16×0x5a＝1440。输入三个 bin 均实际为 65536 个 0x5a。主 fixture PID **78018**，TID **258401457／258401503**；O L1–64 的每条记录在 S 中恰有一个、互不重复的六事件序列，逐项检查同 fd、精确绝对路径、返回值、参数、时间包含与映射地址／unmap 配对，**64/64 成立**。成功路径 errno 均0。S L386 是独立坏 FD 映射：fd=-1、4096B、result=-1、errno=9；L1/L387 为首尾。

独立计数 **64×6＋1 次失败 mmap＋2 首尾＝387**。其中 open32/openat32/read64/pread64/mmap65/munmap64/close64，所有计数相符。触碰动作由独立 fixture stdout 与固定 volatile 源码证明；hook 记录的是 mmap/munmap 调用，不是逐个 CPU 内存读取事件。没有把 touch 写成发生物理读盘的证明。

**Godot 原始证据：** M L42–86 的两控制均 loaded=true、ok=true、step=complete、errno0、mmap_sum1440，PID **78056**、main_tid **258401535**、file_fd **5**；T 同字段与路径严格一致：

| 正控 | 原始链／行号 | 映射参数与地址 |
| --- | --- | --- |
| PRE | T L58–64：open→write→fsync→read→mmap→munmap→close | L62：`rpc_b1diag202610_pre.bin`，65536B/offset0/prot1/flags2/result4512940032；L63 地址4512940032/size65536/result0 |
| POST | T L68–74，同样七步 | L72：`rpc_b1diag202610_post.bin`，65536B/offset0/prot1/flags2/result4512989184；L73 地址4512989184/size65536/result0 |

两次 file read/write 的 size/result 都为65536，fsync/close/unmap result0。FD5 在文件 close 后被 socket 复用（T L65–67、75–77），路径为空的后继 close 未被算成旧文件访问。A L1–153／154–306 的审计与原始 T 一致；不以派生 A 代替 T。Godot 总78行、9条 mmap，仅上述2条为本次路径明确的认证正控，未将另外7条写成产品事件。

**界线可接受：** B L3、41、73、112、114 反复拒绝物理 IO／网络／元数据全覆盖和“映射长度＝物理读盘字节”。原 canary 有 loopback 交互，不表示本 interposer 已覆盖 socket/connect/send/recv；这些没有注册 hook，也没有获网络全覆盖认证。当前 certified 指“本次观察到的这些符号调用链可用”，不能泛写成“所有 libc 调用均完整可见”。

## C. 负控、日志完整性与失败保留

**真实负控：** D L94–96 由父进程准备 unused.bin，L111–114 只传 fixed.bin／unrelated.bin 给两个 fixture；S/U/T 全部 path 字段对 unused.bin 零命中。它支持未访问文件未被误记，不证明未被 hook 的入口没有 IO。无关 PID **78045** 的 U/O2 也逐轮重算64成功＋1失败、387行，与 Godot PID78056 分开。

**实际顺序与离线变体分明：** D L111–117 明确先 standalone、后 unrelated、再 Godot；U 最后事件 end_ns=15693770104767000，T 首事件 start_ns=15693770152676000，相隔 **47909µs**，并非并发负控。V L115–130 的 PID 过滤与复制记录改时戳是离线单元负控；B L69 与 H L17 明确“不是运行时并发证据”。实际 foreign 归属0和合成时间重叠仍拒绝的结论均成立，没有把两类证据混淆。

**日志健康充分性限于本次：** I L50–84 的锁内 seq、短写/EINTR处理、失败计数与 TLS 递归计数，L87–94 的 begin/end，与 V L17–23 健康条件一致。三日志分别连续 **1–387、1–387、1–78**，同文件单 PID、tid>0、0<start≤end、log_failures=recursions=0、首尾均在；两份 C oracle 独立覆盖了384个成功路径事件。主审另对三份日志的内存副本删一行／重一行／置 recursion=1，9个变体全部被 healthy 拒绝，原件未写。纯读 `certify(E3)` 返回对象与 C 原 JSON 结构全等、errors=[]。

本 logger 是同步写入，无 RAM 延迟导出／环形缓冲；没有把未测试的 buffer overflow 当作已通过。原始 write 自排除使日志自身写入不被递归记载，**这些写入仍真实存在**；I L77、B L41、73、115 和 H L26 已披露时序／IO扰动，不能据它验产品性能。健康计数不能发现完全绕过 hook 的调用，也不保证未来任意负载不丢。B L115 明确“不能无日志即无IO”，V L134–139 也没有输出此结论。

**失败没有漂白：** E `attempt-status.json:L1–5` 仍 not certified（SHA `980ace1a48a5777e93dc83fa374a194d5fc495b011100fc63d0f659e8f642e53`），根 standalone stderr L2–3 仍 dyld sandbox 拒绝；attempt-02 `attempt-status.json:L1–5` 仍 not certified（SHA `fdee09765ab802f695dcc300e6e21d2a27f7cc33e967c6c864eea19b36e05f6a`），其 Godot stderr L2–5 仍 SCRIPT ERROR／root 重名（SHA `bbf2821946e72bf03cd8da2f7a2af5735b3aad3d0fb69108838bf77258b89f63`）。exit0 未被当作成功；D L124–125 的 marker/stderr 门禁为新 attempt 增加，旧目录原字节未改。外层 ps 被拒只记“构建前未执行”，未称产品失败；B L49–56 对此准确。

## D. 时钟独立复算与前置条件

K L15–19 在 G L14–18 的 script before/after 内读 CLOCK_MONOTONIC；M L2–40 保存两组原生样本。本审使用十进制精确计算，避免将 JSON 的浮点表示误当额外精度。条件模型为 `native_us=script_us+offset`，则 offset∈[native_us−after,native_us−before]：

| 样本 | script before／after µs | native ns | offset 区间 µs |
| --- | --- | --- | --- |
| pre | 282413／546429 | 15693770725324000 | [15693770178895,15693770442911] |
| post | 940614／1081172 | 15693771260083000 | [15693770178911,15693770319469] |

交集 **[15693770178911,15693770319469]**，宽 **140558µs**，中点 **15693770249190µs**；半宽70279，加1µs量化／数值余量＝**±70280µs＝±70.28ms**。与 B L77–84、C L39–56 完全一致。这里的“最大误差”只在本次等速固定偏移假设下成立，不是两次夹取已经证明任意长跑漂移上界。

对事件 native 区间 [s,e]，取全 offset 交集的 script 外包 `[s/1000−hi,e/1000−lo]`；不只代中点：

| 正控／T行 | native [s,e] µs | script 外包 µs | M 对应 PC 窗 µs | 再向外留1µs后的前／后余量 |
| --- | --- | --- | --- | --- |
| PRE／L62 | [15693770965965,15693770965973] | [646496,787062] | [546493,787538]，M L90–115 | 100002／475µs |
| POST／L72 | [15693771118220,15693771118241] | [798751,939330] | [787647,940284]，M L116–141 | 11103／953µs |

因此两条 mmap 在整个偏移交集及额外1µs余量下仍包含于各自 PC 窗，并另有同步 load 的源级次序／路径／PID/TID支持。B 没有为归属移动窗口。该误差为2µs的 **35140倍**，不能裁定 r9 7304 那类名义仅碰窗2µs的 Q 归因；B L84 的拒绝正确。原 r9 的2µs也不是已校准精度标准（上游 A1 L53–55、A2 时间语义段），本审不把它改成新判据。

本审只读核 [Godot 4.7.2 官方 os_unix.cpp](https://github.com/godotengine/godot/blob/4.7.2-stable/drivers/unix/os_unix.cpp#L106)：L110–115 通过 mach_timebase_info/mach_absolute_time 建立基点，L368–380 缩放并减基点。与 I L28–31、K L16 的 CLOCK_MONOTONIC 不同原点；B L84 对此准确，没有把二者冒称同域或证明系统调频／长跑误差界。

**前置的必要性与充分性：** B L84、112、114–115 要求“统一 mach_absolute 域并收窄校准，或将受误差影响边界保留不可判”，作为禁止用当前宽误差硬判微秒 Q 的约束是必要且充分的；后一路允许证据仍不可判，不强迫得出通过。但它**不是完整 READ 的充分条件**，同域名称本身也不证明精度。若另派整轮，仍须实际记录有效校准范围／误差、逐 query 进出原生TID／同域时间，按事件外包相交处理未知／跨界；同时履行 B §5 的入口／网络／FD覆盖和日志健康前置。现稿已写这些约束，无需本审修改判据。

## E. certified 能承接什么、不能越过什么

接受的是“已观察到并对账的 fixture/canary libc 诊断通道”。C L3–4／142–153、B L3、109–124、H L24–34 共同限定该结论。该诊断没有加载 Session/UI/DTO／业务保存；G L20–35 只做时钟、PRE/POST 与 marker 导出；不能用最小 headless 项目代替真实产品首壳／渲染／冷DTO整轮。

若统筹另行安排新任务，以下仍是不可越过的前置，并非本审自动授权：

1. 新会话、新固定源／run；原 r9、parser、analysis、NOT RUN、所有失败与对照索引保留，工具／架构／签名变化重认证。
2. 时间按 D 节处理；不依当前±70.28ms、中点或未经校准的2µs余量硬判 Q。
3. 补实际 metadata/readv/FD dup等入口及网络 socket/自有 loopback 正控覆盖表；直接syscall／非 interposable 绑定等盲区继续披露。达不到现行合同所需证据则保持 INCOMPLETE，不以“libc certified”代替全覆盖。
4. 先PRE、后完整 Q冷ID／重复／C首次可见／U四页及内嵌query、再POST；BOOT/settle/TAIL单列，不隐藏启动成本或预热DTO。依 Q/U/C裁定 L24–37 逐源归因，不扩白名单或排掉整个Godot PID的未知事件。
5. 日志需有界RAM及overflow正控，或严格单列日志写入并量化扰动；时钟／身份／丢行／终记／正控／默认档保护任一无效，保持not certified或NOT RUN/INCOMPLETE。映射长度不与read字节相加充作物理IO总量。

原 READ 4075/0 仍只是两源功能结果；旧 notify29/2／FAIL、R2 INCOMPLETE、r9 NOT RUN 的身份已在 A 节核原件，未被认证程序或本审改绿。上游 A2 的唯一 P3 字体物理读范围问题，B L33 已在后续稿正确补记为7665–7674、7675来源未定；本审不因此修改A1或自行宣称其独立收口任务关闭。

## F. Standards、协作结果、未解项与交接

B L12 定义 F/I/H，L17–31 将 fs_usage 同版能力、实际零捕获与未解根因分开；L69/73/82–84 限定负控、健康和时钟；L111–116 保留后续门槛。当前 Apple 缓存源 SHA仍为 `48223e578b9ecb3497bde8010a25af507555a985abc2591192cef5d4908ebbd6`，与上游绑定一致；B1 没有凭新通道回写 r9 的内核事件根因。证据可复核性、失败保留与范围符合锁定规范 §19/23。

D L43 与 X L9 拒绝 root；实际 command JSON 的目标运行 UID502、launcher stderr EUID502，E3 `godot-command.json:L18–21` 为 exit0/UID502/隔离cwd（SHA `ac946d680f0d0b7a0ccb249dd6b98659f927bacf8c3a68e09f3e22e569ec115f`）。D L81–92 的独立 project/HOME/目标沙箱、L115–125 守卫与前后metadata一致，支持限定隔离声明。E3 before/after原件实际比对相同，after 的 identical=true／contents_read=false；本审没有访问真实默认目录或存档内容。

**过程证明的上限：** 记录支持本次交付的诊断运行是非root、独立fixture与最小Godot脚本；Git与SHA证明当前产品／测试／原件状态。没有B1完整工具调用审计，不能用这些材料独立证明其历史上绝无任何其它命令；未见与声明冲突的新整轮、sudo或产品修改证据。B1的外层执行许可只按 `execution-attempt-00.json` 与任务记录承接，本审未索要或变更权限。本审自身未运行游戏／引擎／整轮／sudo，不修改产品、既有测试、五JSON、公共DTO、保存或旧证据，也不自行宣布阶段通过。

| 问题等级 | 本 B1 新增计数／处理 |
| --- | --- |
| P1 | 0；无 B1 需补证项 |
| P2 | 0；既有 IR-READ-01/P2 另行开放，不能被零新增计数掩盖 |
| P3 | 0；无 B1 措辞返修项；上游R9-A2-01的后续补记见 E，非本审关闭 |

未解项均保留，且不作为本 B1 范围内新增缺陷：r9内核事件未发出／未捕获／未配对的唯一根因；物理／网络／metadata／绕过hook覆盖；逐query同域时钟、原生TID和归因证据；任意负载的丢日志／buffer保证；长跑漂移；真实产品Q/U/C及首壳／渲染；U/C资源用途、有界成本与原运行P2。现有证据不足时只能继续不可判，不能用本审通过抹去它们。

**产品结果：** B1有限诊断认证可承接；READ仍INCOMPLETE。**协作结果：** 任务／固定交付／只读独立复核链可追溯，失败原字节与范围守住；尚待统筹终验及是否另派任务的决定，不能宣称整个协作生命周期或后续补测已经通过。

**交接：** 唯一新增文件为 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-20-FT08-read-b1-observation-review.md`；无产品／被复核稿／既有测试／旧证据修改，无commit／PR／push／merge／发布。已完成A–F复核与独立数字重算；未完成和未授权的整轮补测及其它任务均未接。请统筹独立读取本报告与固定原件后终验，再决定是否新会话补证；如发现问题，由统筹安排新会话，不回本会话替执行者返修。本审产物自身待复核，不自我验收。完成通知，无需用户回复；本会话到此停止。
