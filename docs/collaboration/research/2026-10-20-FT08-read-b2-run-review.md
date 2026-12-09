# FT08-READ-R9-B2R：Codex PM 定点复核

2026-10-20；本会话唯一任务，只评 B2，不替执行者返修。

**结论：保留。B2 的 G1–G3 有限认证及“本轮 libc 通道的 437 个 Q 窗未捕获事件”可以承接；新增 P1/P2/P3＝0/0/1。唯一 P3 是官方时钟源码引用定位不准确，不影响本审独立复算或要求重跑。** C 的字体事件不能自动获得首次壳资源豁免。原 **IR-READ-01/P2、READ INCOMPLETE、r9 NOT RUN、旧 FAIL** 保持；READ、Stage D、FT-08、M2 均未通过本审获得放行。

本审为非 B2 执行者的 Codex 产品经理，未参与 B2 实现或运行。此为 PM 第一道限定复核，**本审产物待统筹终验，不得自我验收，也不冒充第三方盲审**。当前资料足以供统筹终验“有限证据是否可承接”，不足以支持关闭 READ。若需补记 P3 或补采未覆盖项，由统筹另派新会话；本会话不返修、不接后续任务。

**身份与方法。** 研究根 R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；产品根 P＝`R/product/energy-factory-formal-f1`；证据根 E＝`P/docs/verification/evidence/ft08/run-20261020T044842Z-read-io-b2`。以下产品路径相对 P，research/decisions/tasks 相对 R；E 内路径明确标出。系统标识 Codex／GPT-6 系列，精确模型 ID、推理档位无独立字段，不补造；`CODEX_THREAD_ID=01a157bf-1406-7731-90fb-7fe56ab33018`。统筹卡所记本次外层 handle 为 `term_5cb136f9-3ddb-406b-a1d7-aeb70cc38ef3`，仅引用派工记录，未操控该终端。

已恢复 README、当前阶段、唯一 Idea、协作试点与需求地图、任务交接末尾 B1/B1R/B2、两级 AGENTS、PROJECT、锁定规范 §3/7/18–21/23、会话策略及所列上游。旧入口中的角色/阶段历史摘要不覆盖本次任务授权。**F／已验证**指固定字节、源码语义、原始记录及算术；**I／推断**指有限通道可用性、事件用途候选；**H／待验证**指因果调用栈、完整覆盖、长期成本和未来负载，不用 H 判通过或判产品缺陷。

本审用 `python3 -B` 自编只读计算，未导入执行者 verifier/analyzer 作为结果 oracle；未运行任何游戏、引擎、fixture、driver、编译或整轮，也未运行 sudo/root/fs_usage。独立按原始 ticks 配窗，再比较派生表；没有重跑会写输出的分析 CLI。只读下载官方时钟源码用于核对，临时计算及下载件在 `/private/tmp/ft08-b2r-*`；工作区只新增本 review。未访问真实默认存档内容，未操作 GUI、密码或权限。

**固定对象与 SHA256。** 以下均从原始 bytes 重算；正文代号和行号同时绑定本表。T/S/F/D 的事件行号等于 seq；末行 metrics 没有 seq。

| 代号／文件 | 行数／bytes | SHA256 |
| --- | ---: | --- |
| B：`docs/verification/FT08-READ-root-IO-r9-b2-run-20261020.md` | 92／15061 | `8b3e3aa932fc61f9359f8621e4ff1eb475d20df3898dd3b6b8cd3da2e62afce0` |
| H：`docs/handoff/handoff-io-r9-b2-20261020.md` | 23／4414 | `e22b65f70cfd8abb89b125ae48144a065f4fda6415d948bd607dd0ed64ec6907` |
| I：`E/drivers/diag_b2_interpose.c` | 165／7608 | `05127b01274ccec69ce407972481656813a167676c669b4478f87d23971edc23` |
| V：`E/drivers/diag_b2_verify.py` | 96／7821 | `e93aad47b0e4151eb896413cdad2fbbbe469d746e18bd1288c60ef58e60b50de` |
| A：`E/drivers/analyze_b2.py` | 69／7002 | `8a3417e92c44d88dfdc0dce52c5425a1d17af3168e370cf3351c5b03c22bef3f` |
| R2：`E/drivers/runner_b2.gd` | 47／1782 | `dee16fcede9514551d0d47666ffe20d6112f310e04d32f00667526544148719a` |
| M2：`E/drivers/markers_b2.gd` | 9／488 | `a882844a32104637b538ed7fd5460eb1e7f4f8ab472980ee651b81c20efe292d` |
| C2：`E/drivers/diag_b2_fixture.c` | 40／1701 | `c8965fb761b5d32ca20607eb973562582ca3dbcf9f85ff9694c7ad09456a047e` |
| S：`E/certification/standalone-trace.jsonl` | 388／162608 | `1fdeb5f908069746f4033b191bec64ec39fdefc7e4e0a2a3df757a36b122253b` |
| SO：`E/certification/standalone-stdout.txt` | 64／7724 | `5e64337db711655a262420e918668b3555e8a9648c22a7084ce0482c5f8a4faa` |
| F：`E/certification/unrelated-trace.jsonl` | 388／163888 | `fb8e448fbcec3f8eb878b8e16649be4b51f0192d5d2f5f5cb6280674ddd1226b` |
| FO：`E/certification/unrelated-stdout.txt` | 64／7724 | `d0039546adda445997942126dc3759471b98a322a537c7b13f125f382f82d64c` |
| D：`E/certification/godot-trace.jsonl` | 79／27693 | `20380759f3807f75b1710f1d582da224b9608747f9b477c8e974fc4e7bd35f7a` |
| DM：`E/certification/godot-markers.json` | 12395／255620 | `0e7f0f164f5c53044156b1e50bfdddf56225f1ea7cec8cb296c55cfc5095466f` |
| G：`E/gates.json` | 178／4834 | `d5fce61402a8a68009cce6e35dddae5317ab0add00f51d6ecd4fdee5ce5a0d5b` |
| T：`E/full/trace.jsonl` | 5114／1540474 | `a116e6fd40df31fa533033c4630be4ca42ec0df44af35c5629775a992780cb79` |
| M：`E/full/markers.json` | 29259／739024 | `03f5eb83545ec7773c5510f6855a936c9bd59f6d788ba3b3c02f2de790f648a2` |
| K：`E/full/calibrations.json` | 12290／230915 | `76e3d5b37c1473dd181e343dca356fc2b3b26972d9c3b375f7a54a07283c2f75` |
| W：`E/full/window-analysis.json` | 15256／404027 | `559d330a7dd87bd2c4689d3e8e063c0d8eada7c477651c4898eb8a2d23446f06` |
| SYS：`E/full/system-counters.json` | 23／696 | `43d590436bc03e10cbab1c3dd5181047db25418252ffd3482f886447ae8c4dc0` |
| RT：`E/full/runtime/result.json` | 1128／756780 | `d4a65007421c1b795916132acb68a8c2270184eb6e7056007976470fd81a6a43` |
| SUM：`E/SHA256SUMS` | 146／13980 | `af69ce0448350d1446ace85cbd7e5921819274f4340cecccb40d82283d1d16c9` |
| LIST：`E/delivery-paths.txt` | 147／13763 | `20fcd1295b6e2535145fec0a8a9db32a51aca18b0823c99032787f664b65a074` |
| OLD：`E/old-evidence-before.json` | 12185／759370 | `ed35c5b5ba7458ba38d62493ed1555af96720a6375861b9c8df0b61e452e1a25` |
| ARC：`E/ARCHIVED-INPUTS.json` | 11036／544703 | `a669bbca9fa0dedd85b61930a5abfb839e296e6aeb310addc9eb6a8b4109a9c4` |
| `E/README.md` | 12／2290 | `89173e236446f1130578477fa3dea5ce12ae462be1fbbf91d6eccafcdbfc24ad` |
| `E/SOURCES.md` | 9／1885 | `42f82fba9eeaf2e5ed8e6582bdc032cdb5247a7fdc2bc25934fc037ec261a519` |

上游绑定：B1 报告 `docs/verification/FT08-READ-root-IO-observation-diagnostic-20261020.md`，SHA `5532220df1a3b48a3f4e04769dde2b9d73b61625a9be0b7b61b87e1a65b26fa5`；B1R `research/2026-10-20-FT08-read-b1-observation-review.md`，183行／SHA `4d3cccc513b461c9b87faefc53c0f185139d03ca289d4ebbf27afd72063b9481`；A1 `docs/verification/FT08-READ-root-IO-r9-analysis-20261020.md`，SHA `4c768cf6d221658daf7700eebd7bfeb77870fe9b7d708e8f95b5d856cdba59e7`；A2 `research/2026-10-20-FT08-read-r9-analysis-review.md`，201行／SHA `72adfdbcadf2ed3876af97deb2a1291ac0d64e196f39662e0b839e85e39cc7a0`。Q/U/C 裁定47行／SHA `b107f7c204ca3a17bc64cbc2d79ac4ad22d0d4c33c40295dc43d02acbf965852`；runbook153行／SHA `f56f1132af34aacf2e0641004a600c4a4419b9d1d918cc431a86ad5b73a8465a`；会话策略15行／SHA `23904d5c64b280ff6697b07c0fd0cff1fbda2c1ef3b41b7c676b237abcdd8173`。这些上游没有被本审修改。

**Standards 与 Spec 分列。**

| 轴 | Standards：规范、事实分级与执行边界 | Spec：本次 A–F 要求 |
| --- | --- | --- |
| 发现 | 交付层面无产品/既有测试/旧证据改写；P3 引用定位问题见下，不把事实正确与定位正确混为一谈 | G1–G3、提交隔离及逐窗数字成立；有限结论成立；完整 READ 证据仍缺 |
| 关键依据 | B L3、8–13、25–29、53、68、72–92；H L3、19–23；下列 A/E/F | I L31–40、59–110、139–165；V L15–68；T/M/K/W 全量复算；下列 B/C/D |
| 判定 | F/I/H、失败保留、固定版本及交审后停止基本符合 §19/21/23；唯一非阻塞 P3 不影响主结论 | 只可承接本轮十个 libc 符号通道的阴性观察；不能据此判 Q/READ 合同通过或 C 资源豁免 |
| 计数 | 与 Spec 共用 R9-B2R-01，不重复计数 | 本 B2 新增 P1/P2/P3＝0/0/1；上游开放 P2 另列，不被“新增 P2=0”掩盖 |

**发现 R9-B2R-01／P3：时钟官方源码的引用行号不对应本审取得的固定版本。** B L23 写 `_setup_clock` 为 L106–115、`get_ticks_usec` 为 L368–380；`E/SOURCES.md:L4` 沿用该范围。本审分别从官方 `4.7.2-stable` 和引擎 build id `ed1daf0bf` 取得 `drivers/unix/os_unix.cpp`，两个文件均1297行，SHA256 **`436fc84af57395c212cb3f616244fb049de7127902faa61aa77ddf8a61ffef6b`**；实际 `_setup_clock` 在 L113–123，`get_ticks_usec` 在 L391–404。后一个旧范围是时区代码，无法按该定位重做时钟核对。[官方引擎版本源码](https://github.com/godotengine/godot/blob/ed1daf0bf/drivers/unix/os_unix.cpp#L113)

影响仅为来源定位和可复核性。正确位置仍支持 B 的缩放、截断、减整数启动基点模型，下面已独立重算，不需要重跑或改时窗。**需补：** 由统筹在新文档任务中补记官方源码版本、文件 SHA 与正确行号；保留本次被复核稿及原证据，不回写旧稿，不更换引擎或判据。本审不代做补记。无本 B2 新增 P1/P2，无已证产品缺陷。

**A．提交、隔离、清单与原始字节（F）。**

固定交付 `1ea48be076f3bbce3192db21b4999b39f7eaea31`，父提交恰为 `5cd44bdd662a9a92a90491ef67a58fc5e785bb89`。`git diff --name-status` 共149项，全部 A，精确等于 LIST 的147项加 B/H；M/D/R均0。SUM的146个名字无重复，每项 SHA 正确，加 SUM 自身后精确等于 LIST。149个交付文件的当前字节均等于交付 Git blob，不夹带其它历史未跟踪文件。B L72、84–86 和 H L8、19 的数量成立。

相对起点，`src/content/assets/project.godot/formal_main.tscn/export_presets.cfg/tests` diff＝0 bytes；当前全部 tracked worktree diff＝0 bytes。不是仅检查产品目录后推称既有测试未改。`E/full/fixed-input.json:L1–6065`（SHA `3f21f159aa75bd921374135d3287b203df95c1a3363b4652821f02ef53a2d8e2`）的1449个源文件，均逐项与当前固定副本 SHA 相符，再独立按 Git blob SHA1 头格式与 `5cd44bdd:path` 对账，1449/1449一致；overlay=[]。651组源/ctex SHA和源MD5均一致；实际引擎 SHA `c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf`，与记录一致。

OLD逐项复核 **3046项＝3045普通文件＋1符号链接，普通文件合计28,848,451B，差异0**。按根分为 r9 2795项（含该链接）、preflight39项、B1交付212普通文件；各根当前文件/链接集合也与快照精确相等。另独立读取 B1 的 `old-evidence-before.json:L1–11334`（SHA `8c38394bbbbfb157caae8aced65229fc39f03a7404ed2018ccda1a79376af6ae`），其 **2833普通文件**全部尺寸/SHA相符。2833是 r9 2794普通文件＋preflight39；B2再加入1链接及B1的212文件，得到3046，口径无冲突。链接仅核目标文本，不跟随重复遍历。

`capture-inputs.tar.gz` SHA `3c436d477029126cd14b49589a160dbf519d8a11a62f17b251d95570ce15dbfa`。本审只从包中读取，不解包覆盖：与 ARC 的2756个普通文件/链接逐项比名称、类型、尺寸/SHA或链接目标，全部相符。展开副本是本地留存，不把它们算作额外交付或第二次运行。

location-only driver新副本415行／SHA `1a11e49e2e3df54f187562aea4566adff14da3de44648e4d459d0ae97475837f`；从原 driver 按 `E/drivers/full_b2_run.py:L17–28` 的五类替换独立重建，与该副本逐字一致，只适配根/输出位置及原 driver 身份核对。R2只编排、校准、命名既有 gap；原 runner `io_prepare_session/io_queries/io_first_shell/io_browse` 未改，原Q/U/C方法仍由继承调用。

实际新沙箱 `E/full/b2-game-sandbox.sb:L3–9`（SHA `ba8bfefb49a29513109102dce311ab485062ff2626269a02c251d06ab1e21703`）对 HOME 的读取例外是 full、drivers、certification/build、固定引擎 App 子树；这两个新增测试子树只获得读例外，未开放产品工作树。`launch-argv.json:L1–49`（SHA `fe88a38bf5536100c7162d33b8cdadfbc61d497248f383257c38a62ca03fd3e0`）绑定外部测试输入及dylib，product_overlay=[]。guard/前后元数据/输入完整性与普通UID记录支持限定隔离声明；没有以元数据不变推称窗口零IO。

S/F/D/T全部按bytes核大小、行末LF、JSON解析、逐行序号、SUM及Git blob；未清洗原日志。旧 r9 原始 trace仍11,992行／2,986,008B／SHA `75ac46cfdaa8a33cd1f98f5206013080331b8994817c501b7b06465d9dd292ad`。这些证据证明当前字节及快照范围不变，不证明未纳入快照的所有历史未跟踪物绝无变化，也不能由Git差异证明执行者全部历史命令。

**B．G1–G3、时钟和正负控（F，结论仅限本机本构建）。**

G1：I L31直接返回 `mach_absolute_time()`，L36为RAM桥接取同域tick，L99–110记录timebase/metrics；所有IO hook均通过同一主钟打原始整数tick。L161–165注册十个IO符号和一个保留键getenv桥接，未使用B1的CLOCK_MONOTONIC。固定interposer SHA **`ba0e3c8d1ce5155e762dba96bae7d37358536cf88196519ff942f2f40a6b04d4`** 与认证manifest及整轮argv一致。M2 L5–9记录脚本双读/native tick字符串，PID/TID是可精确表示的整数；未另采CLOCK_MONOTONIC不妨碍本次同域模型，但不提供跨钟认证。

G2独立C：C2 L20–30每次open/openat→read→pread→mmap→逐页touch→munmap→close，65536B、16×0x5a＝1440；L36–38两线程及坏FD负例。SO/FO各64行均独立匹配同PID/TID、oracle首尾内的6个事件，共384个正常调用，不复用同一事件。mmap的FD/路径/offset0/size65536/prot1/flags2/返回值及对应munmap地址/长度逐项相符。

| 认证对象 | 独立复算 |
| --- | --- |
| standalone PID47257 | TID258553646、258553630，各32轮；64成功映射sum1440；S L386坏FD mmap失败，errno非0；seq1–387＋L388 metrics |
| foreign PID47289 | TID258553661、258553662，各32轮；同样64成功及1坏FD；F seq1–387＋L388 metrics |
| 诊断Godot PID47291／TID258553677 | PRE：D L58 open／62 mmap／63 munmap／64 close；POST：L68／72／73／74；各sum1440，FD5路径各自唯一 |
| 整轮Godot PID56487／TID258572097 | PRE：T L4150 open／4154 mmap／4155 munmap／4156 close；POST：L5090／5094／5095／5096；各sum1440，FD10路径各自唯一 |

DM L12292–12338及 M L2–53保存canary native结果；原canary `E/drivers/canary.c:L71–88`，SHA `151b8ddaac261ca37c49bb06b20015c7408434542668973b5203919554d30ebf`，touch以volatile取值，成功才返回sum1440/complete/errno0。独立验证各mmap完整区间位于enter最晚界之后、exit最早界之前；open→mmap→munmap→close及write/fsync/read也对账。close后的socket FD复用不继承文件归属。touch本身没有libc事件，证明touch来自native oracle和绑定源码，不把它伪造为观察器事件。

**校准独立复算。** 官方Apple实现先将mach ticks缩放为double微秒、转uint64，随后减整数启动基点。令 `A=ticks/24 µs`、整数基点B、脚本整数读数s，则在已绑定实现/数值保护下使用 `A=s+B+[0,1)±ε`。本次全部native ticks低于2^53，整数到double可精确转换；`125/3/1000`的浮点系数误差乘本轮最大tick约0.000754587µs，乘法舍入半ULP为0.0009765625µs，均小于 ε＝16ULP＝1/32＝0.03125µs。不是靠canary命中反推误差。

每个夹取给出 `B∈[A−after−1−ε, A−before+ε]`；对全部样本取交集，再ceil/floor得到整数候选：

| 样本 | 原始交集µs（精确有理数） | 唯一整数B |
| --- | --- | ---: |
| 诊断1024（DM L2–12290；G L141–159） | `[434975932045971/32, 1304927796137959/96]` | 13592997876437 |
| 整轮1934＝K的1024＋M的910逐marker样本（W L7–27） | `[434989140855219/32, 1304967422565703/96]` | 13593410651726 |

对marker读数s的外包边界，独立保留精确tick，不经过作者的float字符串：`[s+B−7/96, s+B+103/96]µs`，中心为s+B+0.5、半宽 **55/96＝0.5729166667µs**，向上报±0.573µs正确。前置0.573<40×10%＝4µs；整轮最短43µs，55/96除以43＝**1.33236434%**，437/437满足<10%。B L25–29的适用范围成立：只绑定当前引擎Apple实现、timebase和本进程样本，既不是任意机器/未来负载漂移证明，也没有沿用B1的±70.28ms。数字精度不等于因果归属。

G3：fixed/unused/unrelated均核为65536个0x5a；unused在全部认证trace及整轮trace无路径命中。foreign真实PID47289不同于Godot；F末事件到D首事件相隔 **2746349/24＝114431.208333µs**，确为顺序运行。保留PID而把副本时间移入Godot窗后仍拒绝，只证明离线PID过滤；不是并发运行、调度压力或所有FD复用的认证。B L21和H L13正确限定。

四份trace均首尾observer_begin/end、单PID、合法TID、start≤end、连续seq；全行log_failures/recursions及metrics failures/recursions均0。各metrics log_bytes与原始非summary行字节和相等；write次数分别387/387/78/5113。对每份日志独立制作内存删行、重复行、改递归计数副本，12项都被健康规则拒绝；原件没改。I L63–96和V L15–22支持这些有限检查。日志无RAM环形缓存；栈行长度/写失败计数、终记及原始字节对账可检测本次记录损坏，不能发现完全绕过hook的调用或保证未来任意负载无丢失。summary单次write的原生返回值未计入metrics；本次实际完整202B终行可核，未把这一点外推成通用退出可靠性。

**C．整轮逐窗独立复算（F）。**

M的910条marker按id、kind、label配成 **455窗＝18 phase＋437 query**，无缺对；所有query进出native均PID56487/TID258572097。对T所有5113事件的完整start/end区间，使用上述精确有理数外包：若`event.end≥enter.lo && event.start≤exit.hi`则列候选；若同时`event.end≥enter.hi && event.start≤exit.lo`才列确定相交，其余列边界候选。没有按结束时间单点判断、移窗或预先过滤匿名/其它线程事件。独立455窗的id/父phase/时长/事件seq/边界seq/verdict逐项与W一致。

| 窗／id | 时长µs | query数／最短µs（最短id） | 独立结果／W定位 |
| --- | ---: | --- | --- |
| Q_COLD_IDS／4 | 33923 | 288／43（27） | phase与288个query均未命中；W L10100起 |
| Q_REPEAT_ID／294 | 12425 | 128／53（416） | phase与128个query均未命中；W L14134起 |
| C_FIRST_SHELL／424 | 285693 | 6／71（429） | phase命中T5087–5089；6个query未命中；W L14382起 |
| U_OPERATIONS／432 | 433348 | 6／78（434） | phase/query均未命中；W L14638起 |
| U_RESEARCH／440 | 149774 | 0／不适用 | phase未命中；无被探测API调用，不能冒充正数query覆盖；W L14700起 |
| U_DEVICES／442 | 466619 | 3／95（443） | phase/query均未命中；W L14855起 |
| U_REGION／447 | 171862 | 6／80（452） | phase/query均未命中；W L15103起 |

**288＋128＋6＋6＋0＋3＋6＝437；未命中437，确定相交0，边界候选0，不可判0（仅指已注册libc通道）。** 全部query外包与任一事件区间的最小距离为 **207709/96＝2163.635417µs**，发生于query292附近的T5086，不存在被几微秒量化漏掉的相交；原始marker定位 M L13141、13162，W L10067起。用精确tick外包比作者float近似复算，结论不变。

冷暖/范围未偷换：原runner L50–118与R2 L28–40保留原业务方法；M的BOOT退出记录t33、checkpoint30、budget8000、shell_built=false，Q_COLD退出selected_cache_empty_before=true，C退出built/complete_visible=true。Q_COLD按原定义是选中ID/DTO投影冷路径，不是所有资源或OS cache冷。启动/自然gap保留；不能因SETTLE中资源已经读取就称整轮所有资源冷，B L33及C marker也未作这种保证。RT checks185、failures0、observer_final_gate.ok=true，且目标正常退出0/UID502；这些只是运行/保护事实，不是IO合同结果。

**C字体三事件。** C原始脚本区间 `[6636114,6921807]µs`（M L19098、19395附近完整记录）。T L5087–5089同PID/TID/FD10、路径 `/System/Library/Fonts/LucidaGrande.ttc`：

| T行／op | 原始start_ticks→end_ticks | 扣唯一B后的区间µs | 结果 |
| --- | --- | --- | --- |
| 5087／open | 326242019564163→326242019568410 | 6830114.125→6830291.083333 | FD10／errno0 |
| 5088／mmap | 326242019569172→326242019569477 | 6830322.833333→6830335.541667 | size3202372、offset0、prot1、flags16386、address/result5229051904、errno0 |
| 5089／close | 326242019569665→326242019569730 | 6830343.375→6830346.083333 | result0／errno0 |

三者完整区间都在C最保守内界内，open到close间无同FD重开；未进入C内6个Q窗。3202372是**请求映射长度**，不是物理读盘字节；关闭FD也不等于解除映射。至T结束未找到匹配该地址/长度的成功munmap，不能据此判断泄漏，也不能证明长期持有有界。

I：时间、路径与首次壳字体准备相符；H：唯一调用栈、字体必要性和长期成本仍未证。Q/U/C裁定 L20–34及runbook L140–143要求必要/本地/有界/充分归因；系统字体并非已登记产品美术白名单。**所以只能接受“C窗发生这三条字体事件”，不能判这三条已满足C允许范围，更不能判C资源验收通过。** B L53已保留这些限制，没有把字体当Q命中或自动豁免；这不是本审新增产品缺陷，也不借本轮给旧r9事件补造归因。

成本账独立总数：启动PC_PRE前T1–4148；PRE 11、BOOT 910（4160–5069）、SETTLE_01 16（5070–5085）、SETTLE_02 1（5086）、C 3、POST 10、TAIL 14（5100–5113）。**4148＋11＋910＋16＋1＋3＋10＋14＝5113**，其它settle/Q/U窗0，没有剩余事件被账本漏掉。`outside-ledger.json:L1–4191` SHA `d429d1d5949c5b00977e9ecb6d0df445f08534d24cfd6109874f0d1be5841ead`保留启动/尾部；不能只看Q阴性就抹去启动资源成本。

**D．覆盖、系统计数与logger扰动。**

I L113–163、B L63–68与W覆盖表一致：只观察open/openat/read/pread/write/pwrite/fsync/mmap/munmap/close的可拦截libc绑定。直接syscall、其它运行时/内部绑定、metadata、readv、dup完整生命周期、网络socket/send/recv以及内核物理逐事件未覆盖。FD代次和munmap关联是有限的；绕过hook或并发FD复用、部分/未知munmap仍可能无法归属。顺序read/write offset=-1为未知；mmap2438、munmap2318中大量匿名映射，不算文件读或字节总量。canary native loopback成功没有升级为网络观测认证。U四个phase“未命中”也严格只指此通道，不能推出页面无网络、无元数据或无物理换页。

T L5114 metrics独立核得 **5113次日志write／1,540,272B＋summary一次202B＝原件1,540,474B**。logger聚合1813247ticks÷24＝75551.958333µs＝**75.551958ms**，B报75.552ms正确。S/F/D相应为4.230792ms／4.200500ms／0.730417ms，报告舍入正确。I L66–95包括格式化、锁等待和write，跨线程可重叠；F_GETPATH、桥接、JSON/marker成本及summary耗时没有全包。原始write自排除并不消除真实写盘；没有fsync/物理落盘测量。B L51、59和H L16明确这是观察器扰动，未拿43µs或进程9.863s宣称原产品性能、缓存保证或CPU门通过。

`vm-before.txt`／`vm-after.txt`各23行，SHA分别 `ccfe03138c077a9b7fe021388e44ee2cbfe41fbeed1bdb1931ff0c6a366eda85`／`a33179576769620334b8e22f2426ffbe4487be61a1a157b29896fbd964f9d6a1`。从原计数独立相减：Pageins22669、Swapins373902，另Pageouts190、Swapouts390188、Compressions1289241、Decompressions1273666，与SYS完全一致；这些是全机前后差，不可归因到某PID/query。wait4为整进程major1844、minor47952、inblock/outblock各0，不是逐窗PgIn或物理零IO证明。iostat两份原件同SHA `dd20a7968632040c92542bb68aa0d9ea69bbc9da6fc52307d6002c06c3d136c9`，仅disk13/14/16/17默认四设备累计值；未从相等推出其它磁盘或所有物理IO为零。系统PgIn/物理逐事件仍NOT COLLECTED，B L64–68披露正确。

**E．结论边界与失败保留。**

B L3、39、51、53、59、63–68、86–92，H L3、15–23，E README L3、6–12与W.status/acceptance相互一致：“未命中本通道”没有升级成“查询零IO/READ通过”。B1的certified、B2的G1–G3“程序检查通过”、runtime_pass和185/0均限定其各自对象，不是Q/READ合同的PASS。

本审另读原件抽核：r9 `final.json:L1–7`仍NOT RUN，SHA `baedc555341d90f2ad4c74e25a5c05988640c14e23d451cb647c0ac16e847324`；B1根attempt-status仍not certified／SHA `980ace1a48a5777e93dc83fa374a194d5fc495b011100fc63d0f659e8f642e53`，attempt-02仍not certified／SHA `fdee09765ab802f695dcc300e6e21d2a27f7cc33e967c6c864eea19b36e05f6a`。旧READ `run-20261019T205100Z-read/final-integrity.json` 的FAIL; STOP与notify-r2的INCOMPLETE保留；分别SHA `02153fa658b867c46f6b664ba5efa63ff309c6d6ffcdd1e8aef571731f51fff5`、`8f1c35affee8a1b75f57389070e94b7aa99bba9b4378655279ee9b1008fd1d21`。4075/0只是上游分源功能证据，B2没有重写或替代该范围。

B L74及execution-notes把外层ps拒绝记为目标启动前未执行，把离线Fraction类型探索错误记为计算错误，没有称为产品FAIL或将旧FAIL改绿。提交及记录支持一次认证运行和一次整轮；未取得B2完整工具调用审计，不能把“历史绝无其它动作”的作者声明提升成独立证明。无发现与已授权边界冲突的运行/改动证据。

因此 **INCOMPLETE恰当**。本审接受的有限事实是：在这个固定版本、进程、负载和观测器扰动下，已注册libc通道在437个query窗及四个U phase窗未捕获相交事件；C有上述三事件。r9旧事件的唯一根因、系统物理/网络/metadata覆盖和C用途/成本仍不可由B2补足。B L90对R9-A2-01正确沿用“字体物理读仅7665–7674、7675来源未定”；不修改A1，也不代统筹关闭旧P3。

**F．未解项、需补内容与交接。**

| 等级 | 本 B2 新增计数／处理 |
| --- | --- |
| P1 | 0 |
| P2 | 0；原IR-READ-01/P2继续开放，不等于无阻塞项 |
| P3 | 1；R9-B2R-01仅需新文档补记来源版本/SHA/正确行号，不需产品返修或重跑 |

本轮libc阴性观察无需为复算再跑整轮。尚未解决、不得靠本审关闭的内容：直接syscall/其它运行时/metadata/网络/内核物理逐事件覆盖，原r9正控缺失与旧候选事件因果来源，C字体必要性/调用栈/有界持有，未知FD生命周期、未来负载及跨机器/引擎版本适用性，原产品性能与D3b成本、Windows/其它OS。若将来要求READ收口，需由统筹另设新会话补足有效覆盖和正控及C归因/成本，或保留INCOMPLETE；本审不改合同、不预先授权运行/root，也不替统筹作投入决定。

**产品结果：** B2有限libc证据可承接，整体仍INCOMPLETE。**协作结果：** 一任务一交付、固定版本、失败原件及独立只读复算链可追溯；引用定位P3留新会话补记，统筹终验未完成。本review不能自我验收；统筹须亲读本文件与固定原件后终验，不能据结论首句直接关闭READ。

本审正式交付仅新增 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-20-FT08-read-b2-run-review.md`。无commit/PR/push/merge/发布；未改产品、既有测试、五JSON、公共DTO、保存、被复核报告或旧证据；未运行游戏/引擎/整轮/sudo/root；未接V021/D3b/D4或其它任务。完成通知，无需用户回复；本会话交付后停止，由统筹安排后续。
