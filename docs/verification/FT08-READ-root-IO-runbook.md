# FT-08 READ / IR-READ-01：受控 root IO harness 与操作手册

状态：**实施准备交 review；未运行 root tracer，READ 的 IO P2 仍未关闭。** 2026-10-20 非 root 门禁发现执行环境与隔离 HOME 目录准备问题，已保留失败；修订后必须固定新提交、新 run 复核，不能继续以 683b809e 冒充修订源。

执行者：开发-Codex（临时）；登记模型 GPT-6.1-Sol / xhigh，运行时档位无独立核验字段；session `term_0facade5-de10-4e10-928c-00c1d2e35a05`。本会话只交付此 harness，交接后停止。后续新会话只承接受控追踪，不串入 V021 / D3b / D4。

## 1. 授权、事实源与本次交付边界

- 用户已选 A；统筹授权准备 test-only runner/driver/parser/runbook，**先交审，由用户执行 sudo**。本次没有执行 sudo、fs_usage 或任何 root 追踪，也没有运行游戏。
- Q/U/C 依据研究根 `research/2026-10-20-FT08-read-first-shell-io-ruling.md`，8,366B / `b107f7c204ca3a17bc64cbc2d79ac4ad22d0d4c33c40295dc43d02acbf965852`。
- READ 功能 4075/0、原 notify 29/2、R2 INCOMPLETE 保持；旧报告/旧证据字节不改。READ 复核实际对象为 17,247B / `690c8ea6900b5838d80ac930a526e687e328a1d4117cc4dcc6c563bc13efd68a`，不可再引旧的 17,235B 身份。
- 产品基准 `88eb781128dbb8a40ae64426c79bc59883eee646`；本补交只增加 `tests/formal/read_io/` 与文档。产品、公共 DTO、五 JSON、保存/经营规则均不修改。
- 本机 `/usr/share/man/man1/fs_usage.1` 已只读核对：可重复 `-f`，`-w` 有微秒 TOD，`-t` 有界；PROCESS 后缀是 **线程 ID**。PID 依靠独立核对的“唯一目标 PID root tracer argv + 实际游戏 PID/启动时间/完整 argv”，不能把线程后缀冒充 PID。

## 2. 文件与构建

测试目录 `tests/formal/read_io/`：

| 文件 | 用途 |
|---|---|
| `runner.gd` | 真实合法保存 boot / Session / frames；boot 前等待；Q/U/C 与首尾正控；窗口后输出 |
| `markers.gd` | 8192 条上限的 RAM 标记，wall 前后夹取 + monotonic；无文件/网络/进程操作 |
| `observations_probe.gd` | 原 Observations 查询透明 once-super；原 Session wrapper 原样调用，记录 UI 内嵌查询 |
| `canary.c` | 同一 Godot PID 的文件与自有 loopback 正控；不注册产品类 |
| `driver.py` | 非 root 固定源、构建、原守卫/sandbox、互斥、握手/超时/abort、归因汇总 |
| `parser.py` | 纯离线解析，按窗口/PID/线程/路径/FD 归因，未知不判零 IO |
| `test_parser.py` / `test_driver.py` | 合成格式/归因负例与进程身份门禁；不是真实追踪证据 |

GDScript 没有直接 fsync/mmap API，子进程正控又不能证明游戏 PID 的覆盖。因此将最小 C 入口作为 **test-only runner 组件**：由 `/usr/bin/clang -std=c11 -Wall -Wextra -Werror -dynamiclib -O0` 构建，两份外部 `.gdextension` 仅在 PC_PRE / PC_POST 显式加载。`prepare` 不加载它们。C 源/编译器 argv/版本/输出、dylib 与配置 SHA 均入新 run。

ABI 只使用本地命名的最小入口布局（get-proc、library、initialization、bool 返回），参照 [Godot 4.3 官方入口声明](https://github.com/godotengine/godot/blob/4.3/core/extension/gdextension_interface.h#L624-L679)。没有下载或引入 SDK/第三方实现，也没有产品依赖、签名/权限/entitlement/SIP 变更。扩展只调用自身 POSIX 正控，不调用引擎 API、不增公开 setter/argv/DTO。

本会话静态检查见 `FT08-READ-root-IO-harness-checks.json`：Python AST、parser 15 项、driver 身份 5 项、C `-fsyntax-only`。**尚未完成 Godot check-only、dylib 实际加载、原生正控执行或 fs_usage 真格式适配**。这些是新会话先行门禁，不能据静态绿灯直接宣布可验收。

## 3. 测量流及无污染边界

```
引擎载入测试脚本 → WAIT_BOOT_GO（无 Session、catalog、信息壳）
外部 root tracer attach → 非 root go
PC_PRE → BOOT/合法种子保存/真实 Session boot/33 真实经营步
→ Q_COLD_IDS → Q_REPEAT_ID → C_FIRST_SHELL
→ U_OPERATIONS → U_RESEARCH → U_DEVICES → U_REGION → PC_POST
→ 输出 RAM markers → WAIT_TRACER_END → tracer 退出 → release → shutdown/最终观察器硬门
```

- boot 前的脚本 preload/引擎启动不声称被覆盖。**C 从首次 `_open_information` 前开始，至 region 可见、卡片/状态完整刷新后结束**；没有先建壳后缩窗。
- BOOT 使用合法 `d3_seed`、真实 Commands 建 S1、真实 WorldStore commit、原 Main / Session boot 与经营步。原预算 8000µs，固定的原测试时钟；UI/查询期间不推进经营。33 步用于构造实际 66 条账目和真实 UI32 分页，不手填账目/queue/job。
- 保留真实 `RecordingSession extends Session` 原身份/10 方法及最终 health/trace binding 门禁。boot 后把原 Observations 的状态透明承接给查询探针，查询仅调用一次原 super 并原样返回；不会用替身提供预期 DTO。
- Q：首次不同 selected ID 的冷投影查询 + 重复 ID 查询，两读者同值与经营/观测核心内存快照不变。`selected_cache` 的冷性单列，**不宣称资源/OS/预测缓存冷**。
- U：已建壳四页、运营 older/latest 分页、设备单选/类型过滤/清除；原 UI 刷新/settle。每次原 DTO/cash 查询在 U/C 内仍有独立 query enter/exit，受 Q 零 IO 门禁。
- C：首次壳本地美术 load 可单列；固定源/纹理 cache 源 MD5 与 SHA 绑定。只预列 first-shell 的 F01/F02 whole-day 与三种 terrain 源/`.import`/匹配 `.ctex` 路径，不允许整个目录/PCK 的笼统豁免。不删 load、不预热后冒称首次 open 全程零 IO。
- RAM marker 只读系统时间/单调钟并追加有界字典。被测窗口不落日志/截图/JSON、不取文件哈希/目录快照、不运行子进程、不发控制 socket。`ok/eq` 只累积 RAM；主控/引擎若自己输出 IO，仍计入捕获。
- go/ready 轮询发生在 WAIT，证据 dump/release 轮询/原关闭写发生在 TAIL。两者全部保留原 trace，不能用它们证明 Q/U/C 零 IO；解析按原时间范围分账。
- PC_PRE / PC_POST 在 **Godot 自身 PID/主线程** 执行新建 canary 的 open/write/fsync/read/mmap-touch/munmap/close；自建 `127.0.0.1:临时端口` TCP listener/client/accept 双向 send/recv。正控结果只写进进程环境再入 RAM，无第二个 Python PID 冒充。端口、FD、TID、文件名、PID 均入原始 manifest。

## 4. 运行前必须通过的非 root 门禁（新会话执行）

统筹先审核本 runbook/harness；新会话先读研究根 AGENTS、任务/交接与本手册。原生输入、真人窗口、其他性能任务不在本次范围。

以下命令均在**普通 Orca shell 终端**（或统筹/用户的普通本机 shell），不在 sudo shell 中运行，也不在 Codex 工具执行沙箱中运行 prepare/check。Codex 沙箱可能拒绝互斥检查所需的 `ps`，报 `PermissionError: Operation not permitted: 'ps'`；这是观测/执行环境失败，不是产品失败。保留该次 FAIL/partial，不删 mutex、不跳过保护、不把拒绝当作无活跃实例；改在普通 shell 用新目录执行，无法访问该环境时把精确命令交统筹/用户。

先确认用户没有 EF-P5-TEST/试玩/其他 Godot 实例；driver 会再次互斥检查。不要为了放行而结束用户游戏。

终端 A：

```sh
cd '/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1'
IO_SOURCE="$(git log -1 --format=%H -- tests/formal/read_io)"
IO_RUN="$PWD/docs/verification/evidence/ft08/run-$(date -u +%Y%m%dT%H%M%SZ)-read-root-io"
printf 'source=%s\nrun=%s\n' "$IO_SOURCE" "$IO_RUN"
python3 -B tests/formal/read_io/test_parser.py
python3 -B tests/formal/read_io/test_driver.py
python3 -B tests/formal/read_io/driver.py prepare --source "$IO_SOURCE" --run "$IO_RUN"
python3 -B tests/formal/read_io/driver.py check --run "$IO_RUN"
```

打印的 full SHA 必须与最新交接记录中审核的 harness 源一致；683b809e 是初始源，修订隔离 HOME 准备后必须使用新的 full SHA。如测试文件后续被改动，停止并重新固定审核，不能以变量自动跟随冒充已批准源。`prepare` 要求新目录、精确已提交源码、无 overlay、产品相对基准零 diff；复制仅源 MD5 对应的纹理导入缓存，不复制脚本缓存。`check` 只编译、原守卫/隔离 HOME/默认目录前后元数据核对，**不执行 runner/native/tracer**。

HOME 为 run/home；原 launch guard 同时保护真实账号默认档。Godot 在 `--check-only` 时也会确保 user data dir 存在，因此 prepare 先在新建的 run/home 内预建 `Library/Application Support/EnergyFactoryFormalF1` 与 `EnergyFactoryP4` 两套空目录及父目录，再生成原样的保护规则并取元数据基线。只预建本次自有隔离目录，不创建/修改真实 HOME 中的默认档目录；两套隔离默认目录也继续禁止写入。缺目录时可出现 Godot exit=0 但 stderr 为 `ensure_user_data_dir` ERROR，check 必须仍判 FAIL，不能删 stderr 门禁。

sandbox 拒绝真实 HOME 读取（仅 run 与实际引擎 App 例外）/写入（仅 run 例外），snapshot 只允许 `.godot` 写；allow/deny 规则与原 launch guard 不放宽。另有自有 HOME 边界 canary 读写拒绝正控。真实默认档只 lstat/目录项元数据核对，绝不读内容。运行前/后记录 mode/size/mtime/inode/nlink；任何异常停止。

2026-10-20 r3 compile-only PASS 后的首次 launch 在 WAIT_BOOT_GO 前因 GLES3 创建 `user://shader_cache` 被拒而 FAIL（exit -15，driver 错误门终止）；原件保留。修订仅在新隔离 HOME 的 `EnergyFactoryFormalF1/shader_cache` 建符号链接，目标为本 run 的 `engine-cache/shader_cache`，不改产品或 project.godot，不更改 sandbox 拒绝规则、原 guard、真实 HOME/默认档保护。固定版本依据：[Godot 4.7.2 GLES3 缓存初始化](https://raw.githubusercontent.com/godotengine/godot/4.7.2-stable/drivers/gles3/rasterizer_gles3.cpp)。日志仍由原 guard 定向到本 run，未另放行 user://logs。

prepare 的实际 sandbox 探针必须证明该缓存入口可写、其隔离默认目录中的存档兄弟路径仍拒写；真实 HOME 边界读写拒绝正控继续保留。元数据比较记录缓存链接本身并不跟随目标；新增回归验证缓存变化不掩盖默认目录的其它变化。manifest 绑定链接和目标，integrity 逐次核对；缓存文件作为独立运行输入/输出保留，不能当作默认存档，更不能从未来 Q/U/C trace 中笼统排除。shader-cache 同 PID 事件仍按原 parser 归因，未知事件仍 INCONCLUSIVE。

r5 已由用户启动单 PID tracer、普通用户 go 一次成功；PC_PRE 的扩展已加载但返回 `ok=false/step=validate/errno=1`，没有 canary，Q/U/C 未开始。旧 FAIL 与随后 analyze 的 UTF-8 解码错误原样保留。修订 canary 不再对 HOME 父目录调用 realpath/lstat：只验绝对无控制字符/无点段路径、nonce/phase，随后原 O_CREAT|O_EXCL|O_NOFOLLOW open，并 fstat 确认新文件类型/单链接/当前 UID；其余正控保留，sandbox 不放宽。driver 已在非 root 阶段绑定真实 run/PID/nonce。

analyze 以 bytes 读原 trace，parser 用 UTF-8/surrogateescape 可逆解析，按原 bytes 计算 trace SHA。不可解码行显式记录未归因错误，JSON 用 ASCII 转义保留代理码点；不丢字节/行、不以替换解码掩盖问题，未知仍不得 PASS，缺正控仍 NOT RUN。原始 trace 永不重写；修订源必须新提交、新 run，通过非 root 门禁后再由用户执行新单 PID sudo。

本次非 root prepare/check 全绿后仍须停止并交统筹确认；不得自动进入第 5 节 launch 或用户 sudo 步骤。已保留的首轮 `ps` 拒绝与后续 `ensure_user_data_dir` FAIL 不因修订而改写。

本机真实 App 从 `.tools/godot-macos/Godot.app/Contents/MacOS/Godot` resolve，不走旧 sandbox 别名；guard SHA 固定 `9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330`。若构建/check/保护失败，保留目录，不进入用户 sudo 步骤，不自动重复。

## 5. 用户密码、attach、go：A → C先轮询 → B 的精确顺序

1. 终端 A（普通用户，前置绿灯后）：

   ```sh
   python3 -B tests/formal/read_io/driver.py launch --run "$IO_RUN"
   ```

   A 保持前台运行，不按 Ctrl-C。测试runner最多 **1800秒（30分钟）**等待 go，driver外层总watchdog **2000秒**，为等待后的30秒测量/原tracer退出/release留余量。这里只延长测试等待，不改经营时钟、8000µs业务budget、测量30秒、release75秒或tracer60秒。出现 `WAIT_BOOT_GO` 才可继续；此时显示实际游戏 PID 和完整 `sudo` 命令。助手在 Orca 内准备 B/C，不要求用户另开外部终端或复制长命令。C 的 `IO_RUN` 设置为本次绝对路径（普通 shell 变量，不导出密码）。如需重看，在普通 shell 执行 `driver.py status --run "$IO_RUN"`。

2. **先新建普通 Orca 终端 C，不复用 exited handle**，运行固定源 `python3 -B tests/formal/read_io/wait_go.py --run "$IO_RUN"`。C 最长轮询 **1800秒**且不超过A剩余等待窗口，采用A截止前1秒的保守边界；启动时须余下>100秒，打印 `POLLING C ACTIVE` 并保存 `operator-C-start.json`。确认 C 持续轮询超过90秒、`operator-C-90s.json` 的 PID/nonce 与A相同，且其 deadline 尚有效后，才可准备B。用户可在本次30分钟有效窗口内选择提交B，实际剩余时间以A/C记录为准；C检测到精确唯一tracer后自动只go一次，不再等待跨会话转发。不得再先让用户输密码、后启动C；r6 的2.2MB trace/FAIL_TIMEOUT_NO_GO保留，不能当作有效测量。

   r8的旧A/PID24610与B密码提示属于已过期运行，FAIL与原始证据保留，不重试当前trace。用户2026-10-20批准仅延长测试等待；新源/r9先提交并执行非root校验，**不自动launch/打开B**，须等待统筹安排用户操作。未来只留一个醒目B标签，标题为 `★ READ B 按回车输密码`。

3. 终端 B（**助手在 Orca 准备，sudo 仅由用户本人提交**）：确认上一步C仍在轮询后，助手新建干净的普通 shell 标签，预设 `umask 077` 和 `set -C` 防止覆盖旧 trace；再只粘贴 A 打印的精确 sudo 单行命令，**不按 Enter、不自动提交**。粘贴文本不得包含解释、Markdown 反引号、未闭合引号或续行。向用户报告 Orca 标签名与实际 PID、C剩余轮询时间，用户切到该标签后亲自按 Enter 并在密码提示时输入密码。助手不读取密码输入，不代按 Enter，不再让用户复制长命令。实际命令形态为：

   ```sh
   sudo /usr/bin/fs_usage -w -f filesys -f network -t 60 实际游戏PID > '/新run的绝对路径/trace.txt' 2>&1
   ```

   上行的 PID/路径是结构展示，**不要原样执行中文占位符**；可执行的完整值由 `status` 按活跃 Popen PID/启动时间/完整 argv 生成。密码不回传、不进聊天/脚本/环境/文件。shell 重定向由普通用户创建 trace，sudo 仅执行这一条 `/usr/bin/fs_usage`。不使用 sudo -v/-S、sudo Python、root shell、`-e`、进程名筛选或全系统捕获。若误粘贴出现 `bquote` 等续行提示，记为终端输入失败并保留，不归为产品失败；不得补 Enter 猜测修复，须重新准备干净 B 并核对本次 A/PID 仍有效。

4. 终端 C已先行持续轮询；B出现trace且唯一UID0 tracer的PID/argv精确匹配后，C自动只执行一次下列普通用户go，无需再临时创建C或等待转发：

   ```sh
   cd '/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1'
   python3 -B tests/formal/read_io/driver.py go --run "$IO_RUN"
   ```

   `go` 要求唯一 UID=0 的活跃 fs_usage，argv 精确为 `-w -f filesys -f network -t 60 单个PID`；sudo wrapper 不算 attach。再次核对游戏 PID、lstart、完整 argv、ready nonce；留 1 秒 attach 宽限后再核对并原子写 go。**宽限本身不是 attach 成功证据，首尾正控仍必须在 trace 中可见。**若 kernel/root/TCC 问题导致 tracer 即退，go 拒绝，不降门禁、不提新权限。

5. 测量预计少于 30 秒；超时即终止自有游戏并保留 partial。PC_POST 后先写 RAM markers，保持该游戏 PID 等 tracer 退出（防 PID 复用）；tracer 在 60 秒自动停止。A 看到原 tracer PID+lstart 消失才写 release，游戏再原关闭/输出最终观察器硬门。等待 release 上限 75 秒。A/B 都结束后，检查终端输出及原日志。

6. C控制器等待A结束/保护结果落盘后执行一次离线analyze；driver还会拒绝在原tracer存活时分析。等价命令为（不得手工重复覆盖）：

   ```sh
   python3 -B tests/formal/read_io/driver.py analyze --run "$IO_RUN"
   ```

   原始 trace、markers、实际 argv/进程/保护记录、解析事件、最终状态与 SHA 索引均留在同一新 run。缺文件时只生成 NOT RUN 说明，不制造空 markers/空 trace。不要重复执行覆盖既有 analysis/final，也不要改旧 READ run。

## 6. 停止、失败与归因规则

- 用户想停：先由用户在 B 对 fs_usage 按 Ctrl-C；C 可运行 `python3 -B tests/formal/read_io/driver.py abort --run "$IO_RUN"`，只 SIGTERM 已核对身份的自有普通用户游戏，绝不 kill root tracer 或其他游戏。A 被中断也只清理自身 child。若身份检查失败，不猜 PID，交用户/新会话核对。
- 首次失败即停、partial 与旧红绿全部保留；不自动重试、不删断言、不改预算/产品以适配工具。再次尝试需新目录与新的明确派工。本会话不执行上述步骤。
- PC_PRE、PC_POST **各自**必须观察到 open/read/write/fsync/mmap/connect/accept/send/recv 九类。native 返回成功不等于工具捕获成功；任何一类缺失或空 trace => NOT RUN。线程后缀不当 PID；同一文件 FD 关闭后失效，跨线程 FD 属同进程，socket FD 复用不能继承旧路径。
- 以 RAM wall 夹取 + monotonic 核时；使用 operator 记录的本地 UTC offset，跨午夜取最近日期。因手册没有证明 TOD 是 syscall 入口还是出口，保守使用 TOD±duration 的事件区间；标记边界跨越、钟跳、丢事件、未知格式/owner => INCONCLUSIVE，不挪窗消错。
- Q 顶层和 C/U 内的每次查询：任何捕获的文件/网络操作都不能计成零 IO；等待类或模糊边界仍需归因。首建必要资源 load 只可在 C 的非 query 区间单列，不能遮蔽查询 IO。
- C 只自动识别完整的已绑定路径，或同进程已确认 open→FD→read/mmap→close 生命周期。`fs_usage` 可能截路径，无法唯一证明时保留原行/FD/TID、记未归因；**不因后缀像 .ctex 就放行**。其他后台线程、字体/系统 cache、目录扫描、保存写、U 非 query IO 等需逐项真实来源说明，不能笼统称引擎行为。解析结果可能因此保持 INCONCLUSIVE。
- 网络只允许 PC 控制窗的同 PID/主线程/已记录 FD、自有 127.0.0.1 socket。其他窗口或 BOOT/TAIL 的 connect/send/recv 等全部单列异常；不能把 filesys 输出外推为网络零 IO。
- `analyze` 还核原观察器最终硬门、正常退出、默认档元数据相同、源码/native/engine/沙箱未改、无 operator abort。输出的 PASS 只是候选证据状态；**执行者不自行关闭 IR-READ-01 / READ / Stage D / FT-08 / M2**。

## 7. 明确未验与交接入口

本轮已验证的仅为静态/合成自测；初版合成自测两次 15/1 原因均是测试误把“破坏 PC_PRE 出口导致正控缺失”的 NOT RUN 要求为 INCONCLUSIVE，已拆成查询缺 exit、overflow、坏时钟三种精确期望。未放宽 parser：缺正控依然 NOT RUN，未知依然不可 PASS。完整记录见 checks JSON。

待新会话：先核固定源/文件 SHA → 非 root prepare/check → 如 GDScript/扩展构建或身份门失败先报，不让用户白输密码 → 审核后按第5节用户 sudo → 首尾正控/实际格式审读 → Q/U/C 原始行与来源核对 → 新补测报告交独立复核。动态 native 加载、工具版本/路径截断、root/kernel权限、真实首壳完整刷新和 trace 格式仍是风险，不能拿本轮静态结果代替。

交接文档位于研究根 `tasks/handoff-io-root-trace-20261020.md`，记录本次固定 commit/每文件 SHA、旧证据索引和下一会话边界。此次为 harness 准备交付通知；等待统筹审查与用户执行窗口，无需重新选择 A/B/C。
