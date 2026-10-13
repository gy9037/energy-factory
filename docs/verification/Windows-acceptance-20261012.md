# Windows 集中验收：EF-WIN-ACCEPT-20261012

接受时间：2026-10-13T00:19:37Z。执行者：Codex；任务指定模型 gpt-6.1-sol，运行时模型标识未由工具暴露，记为 unknown。协调者：OpenCode；复核：OpenCode/GPT，尚未开展。本次唯一执行会话为 `term_9ffa1a10-8258-44fd-b0da-4a4c2ce4eabb`，任务 `task_d2f9876b2982`，dispatch `ctx_23e0f436007c`，Orca run `run_35c5aa1c867b`。

工作树：`D:\AI开发项目\energy-factory-win-acceptance`；分支 `windows/acceptance-20261012`；base `416cf9c347185d848ed448f8cdb91598d1751d41`。只提交验收报告和筛选证据，产品代码及固定包未修改。

交付状态：**W1 实测通过并已提交/推送**，commit `0169cbd34c38a20ca8144eb87043fc7d078a7180`；原始包保持原字节。首次作者身份阻塞由协调者答复 `msg_65d28d376c17` 解除，批准作者 `Codex`、邮箱 `codex@localhost`，仅以一次性 `git -c user.name=Codex -c user.email=codex@localhost commit` 参数使用，未改全局或仓库持久配置。原始等待记录保留于本机 `delivery.json`，成功记录见 `D:\EF-Windows-20261012\W1-delivery-pushed.json`。协调者已把 W1 记为 actual-pass 并安排独立复核，执行者未收到复核结论。

## 现场与偏差

原始证据根为 `D:\EF-Windows-20261012\`，替代 runbook 的 `%TEMP%\EF-Windows-20261012`。此偏差在任务派发前已获用户批准，已登记于原始 `environment.json`、`result.json` 及各阶段记录。当前为 Windows 11 家庭版中文版 10.0.26200，普通非提权、非 SYSTEM、交互 session 1；机器与账号在提交副本中使用 WIN-TEST / acceptance-user 脱敏映射。五个执行策略作用域实际均为 Undefined，前后只读查询，没有改策略。

接手时发现旧 TEMP 场景的 PID 32824。协调者确认其为已取消执行者遗留进程并终止，明确本次 Codex 是唯一执行者；当前执行者没有终止或接管该 PID，没有复用旧轮作为通过证据。原始协调说明见 `coordination-resolution.json`。

没有运行 PS1、Bypass、Invoke-Expression、headless，没有修改执行策略或系统设置。每次启动将 tokens、Arguments、全部字符码落盘，复读核对与 StartInfo 一致后启动；每轮仅一个本 GUID save 的 `--verification-dir`，选项前缀为两个 ASCII 45。

## 预检

实际通过 `PRECHECK_OK`：ZIP 字节数 138327757，SHA256 `8eeb5e9489eb13029588851accc572aacbab05951be2da4cb2155ff42b687036`；13 个业务成员逐项 SHA256 一致；SHA256SUMS.txt 字节 hash 一致、13 行覆盖全部成员；解压目录共 14 个文件，PS1=0。OS/GPU 来自实际 CIM 查询；GUI 截图为 1720×1440 桌面的真实窗口捕获，窗口 DPI 96。OpenGL 日志使用 NVIDIA GeForce RTX 3070 Laptop GPU，Godot 4.7.2。

## W1 判据

| 阶段 | 状态 | PID | ExitCode | wall 秒 | ticks | 金币千分 | RP千分 | revision | anchor 秒 | G1替换 |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 冒烟 60 秒 | 实际通过 | 18216 | 0 | 61.3849437 | 60 | 3960000 | 100000 | 6 | 1791851028 | 0 |
| 正式 1800 秒 | 实际通过 | 53880 | 0 | 1801.3594691 | 1800 | 5752000 | 388000 | 164 | 1791852918 | 7 |
| 同档新进程重开 60 秒 | 实际通过 | 5900 | 0 | 61.4415947 | 1860 | 5872000 | 388000 | 169 | 1791853075 | 0 |

冒烟实际 READY=0/1，checksum、format/schema、两场地守恒及最后 SAVED 与 envelope 的 ticks/revision/anchor 均通过。tick 36、51 的窗口截图显示金币、耐久及 revision 刷新；冒烟实际观察场地 A，场地 B 的存在及流量由 envelope 核对。正式轮实际观察了自动切换的 A/B，两场地同时推进。截图是运行期间值，不能当作结束终值。

| W1 正式/重开判据 | 首轮 | 重开 | 证据 |
| --- | --- | --- | --- |
| 单次连续 GUI、非拼接、Exit0、wall 达标 | pass：00:25:17.7236407Z→00:55:19.0831098Z | pass：00:56:54.2252374Z→00:57:55.6668321Z | 各 phase result，实际 Process 起止 UTC 与 Stopwatch 分列 |
| 初始 READY | pass：ticks=0/revision=1 | pass：1800/164 | stdout/engine 日志 |
| 表中 ticks/金币/RP/revision/替换次数 | pass：全部等于期望 | pass：全部等于期望 | state-check 与原始 envelope |
| 新 PID、同 save、无 Fixture 重开 | 首轮 PID 53880，原件完整封存后退出 | pass：PID 5900，与首轮不同；启动输入 hash 等于首轮保存 hash | reopen-input、argv、result、persistence-value-check |
| format/schema、两场地及 checksum | pass：energy-factory-p1/schema2；save/backup checksum 与封存 hash 一致 | pass：同格式；save/backup checksum 与封存 hash 一致 | 两轮 save/backup；pending 均未残留，按 absent 记录 |
| 每场 produced+discharged=sold+researched+charged+wasted | pass：A/B 均 10000=10000 | pass：A/B 均 10000=10000 | state-check flow；科研优先中间截图另见 tick519/1074 |
| 末 SAVED 与 envelope ticks/revision/anchor 配对 | pass：1800/164/1791852918 | pass：1860/169/1791853075 | stdout 与 save.json |
| 秒级 anchor 正且不倒退 | pass：全 SAVED 序列正且不倒退 | pass：全序列正且不倒退，末锚大于首轮末锚 | state-check；persistence-value-check |
| 技术、设备 ID/类型/坐标/priority 保留 | 封存首轮输入 | pass：63 项逐字段比较，失败 0；热/耐久允许正常推进 | reopen-persistence-value-check |
| 真实 GUI 截图刷新及 ≤3 分钟巡查 | pass：18 张操作者窗口图，含 A/B；最大间隔 138.3953213 秒；程序 viewport tick1795 | pass：真实操作者窗口 tick1827 + 程序 viewport tick1855；画面、金币、耐久、revision 均继续变化 | screenshots.json、actions.jsonl、PNG 的 UTC/PID/hash |

首轮七条 `P1_FIXTURE_REPLACEMENT` 分别在 ticks 240/480/720/960/1200/1440/1680；重开 0 条。首轮 save SHA256 `239ebe68b7728bcabcc1e71c50dc2e2dc53779fd23b23f200ab175a616acc3c1`，重开 save SHA256 `35bd5104430d4e2fb7709b2e369174ed9d4f6478d4dff5c3f957a0fc302963b7`。两轮 stderr 都为 0 字节。

重开的额外第二次操作者捕获晚于自然退出，未产生 PNG，见 `reopen-capture-late.json`；没有伪造该图或另起进程补时长。重开刷新证据明确由 1 张真实操作者图和 1 张真实程序 viewport 组成。自动 viewport 是退出前图（首轮 tick1795、重开 tick1855），没有冒充终值或人工操作。

初版持久化审计将整个身份对象序列化成 JSON 后按文本比较，因 `23`/`23.0` 等表示差异产生 false。失败记录 `reopen-persistence-check.json` 保留不变；改用无容差的逐字段数值相等及精确文本/布尔比较后，63 项实际值均通过，结论见独立文件 `reopen-persistence-value-check.json`。这是一处验收脚本比较方式纠正，没有经济数值差异，没有修改原始 envelope。

本轮 W1 使用固定包授权的合成夹具，属于实际 Windows GUI 执行；不是自然成长，不是手改经济档，没有复用 Mac 结果。Windows 自动向量未执行。W1 结果不覆盖 W2–W5；协调者在解除提交阻塞后另行明确授权继续 W2，并安排 W1 独立复核。

## 原始证据与交付

- 预检：`D:\EF-Windows-20261012\environment.json`、`hashes.json`、`result.json`。
- 冒烟：`D:\EF-Windows-20261012\P1\smoke-7a716d1d61d0453aa400ef65f63892cb\`。
- 正式及重开：`D:\EF-Windows-20261012\P1\formal-2623a05b7bb3441b99cb6a822a156ba1\`。
- 筛选证据：[run_35c5aa1c867b](evidence/windows-acceptance-20261012/run_35c5aa1c867b/)；其中 precheck、smoke、formal 按范围组织。7 张有限 PNG 入 Git，其余完整图保存在 raw；所有图均有索引。原件→副本字节数/hash/脱敏方法见 [evidence-mapping.json](evidence/windows-acceptance-20261012/run_35c5aa1c867b/evidence-mapping.json)。本轮证据目录的 `.gitattributes` 禁止自动换行转换，并在保留空白检查的同时将原始 Windows CRLF 的 CR 视为行尾；提交前核暂存 blob 与各提交副本字节一致。
- 完整原始包：`D:\EF-Windows-20261012\W1-raw-run_35c5aa1c867b.zip`，2318052 字节，SHA256 `5d3682198c6564907dcfa4c5157a1185e8ad3e872ad5714d8b816120cc138934`。包有 110 成员（109 证据输入 + raw-index.json）；raw-index 的独立 SHA256 为 `4360c9a55da09a3d37cfe8ce4c3c7813e48acf2455b54a53cb97d85be2be39f2`，见 [raw-seal.json](evidence/windows-acceptance-20261012/run_35c5aa1c867b/raw-seal.json)。只封存本轮两 GUID 与列明的预检文件，不含旧 TEMP、固定包、默认档或协调者目录。
- 访问方式：协调者通过本机共享工作区读取上述绝对路径；跨 OS 大附件传输未进行，若后续 Mac 复核需要，协调者另行安排既有安全通道。没有创建公开下载或云服务。

产品结果：本次 W1 冒烟、连续正式轮和同档重开实际通过，已交 review；W2–W5、Windows 自动向量、故障矩阵、跨 OS 等未验证。没有复用 Mac 通过项，没有构造或注入存档。固定包与产品代码、main、默认档均保持任务边界。

协作结果：接受时间、模型可知范围、会话、每项状态、原始证据、脱敏映射及失败修正记录均可追溯。执行者不合并、不关闭 Issue、不发布。提交作者 `Codex <codex@localhost>` 由协调者批准，只用一次性 `-c` 参数，未改全局或仓库配置；提交/push 结果由本机新的交接记录给出。早期 ORCA 环境枚举在工具转录中误输出内部令牌字段，协调者已知悉；其值未进入证据、ZIP 或 Git，不再回显。协调者已安排 W1 独立复核，执行者未收到复核结论；用户当前 SHA 合并门禁保留。

## W2–W4 连续验收接手与 W3 24h 种子

协调者随后直接指令转述用户已批准连续 W2→W3→W4，不逐阶段等待批准；先建 W3 独立 24h 种子，等待与后续阶段并行。旧 dispatch 已结束，新的工作是直接指令继续，未复用旧 ID 发送 worker_done/heartbeat；通过指定协调者终端的 status 消息报告。续轮记录为 `continuation-2ff14631345544ec9d2a23f07bc6c00a`，证据根仍为已批准 D 盘偏差，模型可知范围与原会话相同。重新实际核了普通 session1 身份、Win11、ZIP/13成员/清单/字节数和 PS1=0，得到 PRECHECK_OK；产品代码与固定包保持任务边界。

P3 24h 种子阶段已通过创建与正常退出，**24h 回访未验证，等待到期**。独立空白自然新档，无 Fixture、无经营输入，format `energy-factory-p3`、schema4、rules `p3-1`；ticks=60/revision=6，毫秒锚 `1791871845597`，初始 cap8h。PID52564、Exit0、wall62.283755 秒；实际关闭 `2026-10-13T06:10:45.8376034Z`，最早回访 `2026-10-14T06:10:45.8376034Z`（北京时间 2026-10-14 14:10:45）。空档只证明计时/cap，不证明24h经营；不得提前启动该档或改系统时钟。

种子绝对路径：`D:\EF-Windows-20261012\P3\twenty-four-hour-seed-db90eb2155c6470b948f0c432d605bf7\`。关闭输入的 SHA256 `79ecc24f9778ec7d2fea1d8119d4dbd0cc835cd874c7659f1a5f8cb864a9f0a3`，save/backup/viewport 与输入 UTC 已封存；筛选证据见 [P3 seed](evidence/windows-acceptance-20261012/continuation-2ff14631345544ec9d2a23f07bc6c00a/P3/seed/)。W2、W3其余及 W4 尚未完成；W5(P5-F)保持 blocked 不执行。

## W2 固定夹具长跑与重开检查点

首轮及同 save 新进程重开的运行、数值、存档和日志实际吻合；**本轮整体保留观察不满足项，不标全项通过**。两轮均普通交互 GUI，首轮授权 Fixture、重开无 Fixture，未点击经济按钮、未修改存档；不是自然经营或 Mac 复用。

| 检查点 | PID | ExitCode | wall 秒 | ticks | 金币千分 | RP千分 | revision | anchor 秒 | 数值及存档 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| 连续 3600 秒 | 53744 | 0 | 3602.6217788 | 3600 | 10490000 | 100000 | 242 | 1791875887 | 实际通过 |
| 同档新进程 60 秒 | 44560 | 0 | 61.5553598 | 3660 | 10560000 | 100000 | 247 | 1791876267 | 实际通过 |

首轮 UTC 06:18:04.8200825Z→07:18:07.4418613Z，重开 07:23:26.2512366Z→07:24:28.1157563Z（均 2026-10-13）。READY 分别0/1、3600/242；两轮 aid0/round1/非破产、两场自动维护on及活跃B均通过。format energy-factory-p2/schema3、save/backup checksum和封存hash、末P2_SAVED ticks/revision/anchor、正且不倒退秒锚、各场流量守恒均实际通过。身份字段逐值比较、技术/设备ID/类型/坐标/priority及自动开关一致；维修两轮终点都为空，重开中间viewport实际显示G1#1 left5。

观察判据独立保留：首轮42张真实桌面窗口图+程序viewport，实际看到了 A/B 变化及正常自动维修。最大截图间隔 **229.6506436秒**（06:33:06.8823316Z→06:36:56.5329752Z），超过180秒，见 one-hour-observation-gap.json；后半段定期截图的采集与图像检查 UTC 分开，不冒充当时人工即时检查。重开实时捕获辅助调用未产出桌面 PNG，仅保留真实程序 viewport tick3655，故本轮窗口刷新证据未验证；没有补启动或拼短测覆盖原轮。state-check 的 fail 对应上述观察行，数值没有差异。

原件：D:\EF-Windows-20261012\P2\formal-a88645004bbb4115b20e67187b37491d\。首轮 save SHA256 43cd547dccfb319c348cf8e5f1c0844e7f0df2a5e5eba5f6b2c82769be97a9e9；重开 874e3e2a1781444756f54b7383baf393452376058632b82bc6c492bcf5d9e954。原始包 D:\EF-Windows-20261012\W2-formal-a8864500-raw.zip，2553211字节、119成员，SHA256 ee462162a42d6aefd0c003862c098a2c288a94af765d993f7ec56a2b877329fd；118输入逐项复验通过。筛选副本与映射在 [P2 formal](evidence/windows-acceptance-20261012/continuation-2ff14631345544ec9d2a23f07bc6c00a/P2/formal/)；有限7PNG、原始日志/argv/envelope及失败观察记录入Git，完整图留本机，维修/恢复矩阵正在独立自然档执行。

W3 30分钟种子独立空档已正常退出，PID53264、Exit0、wall61.5780232、ticks60/rev6/ms锚1791876823626。实际关闭2026-10-13T07:33:43.8322657Z，最早回访08:03:43.8322657Z；输入hash 1c819ef8c5147d0abb8da9817ed4730a679aee9ae7c76c99dbc3ac903f5a320f，原件 D:\EF-Windows-20261012\P3\thirty-minute-seed-2fe056f7f2554bf9977e1ee0df31f858\。当前仅种子，未提前称回访通过。续轮同样登记批准的证据根偏差；提交作者只用一次性user.name/user.email，不设置持久作者配置。

## W2 自然维修、残热、拆除与重置短场景

独立自然档 D:\EF-Windows-20261012\P2\natural-repair-b27e068bfb6b4712afbac158369017d1\，无Fixture、没有修改经济存档。首进程PID49016、Exit0、wall1801.3164863秒；重置续场PID54892、Exit0、wall268.8515822秒（900秒Manual场景以GUI保存退出提前完成）；重置后同档PID29516、Exit0、wall61.2772099秒。它们是操作矩阵，未用于拼接或替代W2一小时夹具。实际包hash/身份/argv/根偏差逐phase登记；21份原始存档快照checksum均通过。

| 矩阵行 | Windows实际结果与范围 |
| --- | --- |
| 正常维修及重复点击 | pass：G1#1自然normal_expired；tick430金币260000→240000，left5；tick431重复点击仍240000、left4，中文不可维修提示；tick437同ID D298、金币242000，产能恢复 |
| 热坏确认取消与手动支付 | pass：G1#4自然热坏H164；tick617取消前后金币422000相同；tick618支付后373000，含正常机组在线收入1000，实际扣50000；left10→tick622 left6→628到期 |
| 维修后暂停及残热 | pass：tick630存档同ID paused=true、D280/H164，已修复却继续残热磨损；tick726 D0/H164，仍paused；tick727补建相邻cooler#5后H154，随后实际冷却到0。没有将剩余6秒当作总10秒 |
| 维修中拆除/无幽灵回调 | pass：tick1411 G1#1维修left4时拆除；tick1417设备ID及维修job仍不存在；已过原剩余期限 |
| 正常维修中转热坏、到期不复活 | 未验证：本自然输入未形成该精确热/寿命/维修交叠，未注入寿命或热 |
| 重置取消 | pass：同tick1879、430200金币/59800RP前后相同，弹框关闭，未执行经济重置 |
| 重置确认与A重新付费 | pass：自然研究auto花60RP后A自动维护on，先付A扩建300；tick1948存档coins160600/RP12400/expanded=true。确认瞬间新轮tick0、coins500000/RP12600，差200RP为确认前1tick正常科研；设备空、auto两场off、扩建清空、auto资格保留；再次A扩建实际500000→200000 |
| 保存退出同档恢复 | pass：READY118/166，同档新PID29516终ticks178/rev171/coins200000/RP12600/round2，已付A土地/自动off/auto资格/事件保留；三张真实窗口tick118/128/138刷新 |
| B资格、600重新付费、已升级类型重置 | 未验证：本场景没有取得B资格或类型升级的输入，不能以空状态比较当作已覆盖 |
| 一次救助/二次困境、混合故障及收入抑制 | 独立自然救助档仍执行；不把夹具aid0或本档资金充足当作已触发救助 |

第一次置后点击安排晚于原1800秒退出，未实际发出，失败尝试保留 reset-late-attempt.json；新进程进行真实补测，没有覆盖旧尝试。自然建售电设备时数次点击因网格尺寸及程序每分钟切场没有建成，真实画面保留；tick244才确认seller#3与资金扣款，所有动作的input submitted不等同功能成功。第二Manual阶段提前退出时没有生成新viewport，采集器复制了上一阶段现存PNG，viewport-reuse-note.json明确标旧图，未将它当作新阶段证据。

原始包 D:\EF-Windows-20261012\W2-repair-b27e068b-raw.zip，2554800字节、141成员，SHA256 987bf810ca7f3823a5a5f43821ed989dd443ddf335269c0ade0bc68bbfa294d1；140输入逐项复验。筛选证据 [P2 repair](evidence/windows-acceptance-20261012/continuation-2ff14631345544ec9d2a23f07bc6c00a/P2/repair/) 含有限12PNG及索引/动作/存档/阶段结果、未验证行。Mac复用范围单列：p2-mac-checkpoints.json仅提供固定合成长跑的历史数值对照；本机没有提供维修/救助向量原件，未将手册对Mac逻辑的引用升级成独立复核通过，更未替代Windows未验证格。

## W2 自然救助持久化与第二次困境

独立自然新档 D:\EF-Windows-20261012\P2\natural-aid-3a344c8082994a0182d21dece3d4b539\，无Fixture、无经济存档注入。实际通过一次补差、立即保存退出、同档新进程救助/维修任务保留及本轮第二次破产。首进程PID47708、Exit0、wall449.8047854秒；新PID29356、Exit0、wall448.6402639秒，两次均是Manual场景的正常GUI保存退出，不冒充900/1800秒长跑。

自然建造G1/相邻散热/售电链，自动维护off；G1自然在tick355耗尽，保存时金币519000。tick441起七次真实拆散热返8000再建扣80000，每次净支出72000，共504000，截图依次447000/375000/303000/231000/159000/87000/15000，设备cooler ID逐次更新。tick448游戏只补5000、付正常维修20000，金币0、aid1、G1#1维修left5；当场SaveExit，原始save SHA256 3d4a43f32d1cc0b6a905a66bbab0391aebce0ae9ed6dcd6685bd30970da2d850。新PID早期窗口仍tick448/aid1/left5，READY448/rev48；tick458已恢复D295并收入5000，没有重复救助。

同轮再真实生产300tick并自然耗尽，金币300000；四次同类真实拆建净支出288000，余额12000，tick894显示bankrupt=true、aid仍1、没有修理任务，中文事件“第二次正常维护资金困境：本轮破产，等待手动确认重开”。SaveExit保存ticks894/rev87/秒锚1791880515，save SHA256 eaf637e39f1956c707b9cc93fbdee108311dbd66fb1d0ac6d977a90dd795d90e。所有输入/动作/设备ID/资金去向/真实图及checksum留档；没有改钱、寿命、热或系统钟。

原始包 D:\EF-Windows-20261012\W2-aid-3a344c80-raw.zip，1170163字节、71成员，SHA256 730b47232663e13155528d96be123cc4a47b3be114e2f08cba6598571ba82a68；70输入逐项复验。筛选证据 [P2 aid](evidence/windows-acceptance-20261012/continuation-2ff14631345544ec9d2a23f07bc6c00a/P2/aid/) 含有限6PNG及存档/动作/各行状态。此前repair快照中aid的pending行由本独立档实际证据补足，旧快照保持不变。

W2交review时严格分开：数值/存档与已列自然动作实际通过；一小时巡查间隔不达标、夹具重开实时窗口图缺失保留失败/未验证。混合热坏救助条件、储电/其他场收入抑制救助、正常修理途中热坏、B资格与重付、已升级类型重置没有形成对应自然输入，保留Windows未验证；Mac逻辑引用仍只按已提供固定长跑检查点范围单列，没有Windows自动向量通过。W3可达项目继续，W4尚未启动，W5保持blocked。
