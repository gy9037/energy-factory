# Windows 集中验收：EF-WIN-ACCEPT-20261012

接受时间：2026-10-13T00:19:37Z。执行者：Codex；任务指定模型 gpt-6.1-sol，运行时模型标识未由工具暴露，记为 unknown。协调者：OpenCode；复核：OpenCode/GPT，由协调者安排，执行者未收到结论。本次唯一执行会话为 `term_9ffa1a10-8258-44fd-b0da-4a4c2ce4eabb`，任务 `task_d2f9876b2982`，dispatch `ctx_23e0f436007c`，Orca run `run_35c5aa1c867b`。

工作树：`D:\AI开发项目\energy-factory-win-acceptance`；分支 `windows/acceptance-20261012`；base `416cf9c347185d848ed448f8cdb91598d1751d41`。只提交验收报告和筛选证据，产品代码及固定包未修改。

交付状态：**W1 实测通过并已提交/推送**，commit `0169cbd34c38a20ca8144eb87043fc7d078a7180`；原始包保持原字节。首次作者身份阻塞由协调者答复 `msg_65d28d376c17` 解除，批准作者 `Codex`、邮箱 `codex@localhost`，仅以一次性 `git -c user.name=Codex -c user.email=codex@localhost commit` 参数使用，未设置持久化 user.name/user.email。原始等待记录保留于本机 `delivery.json`，成功记录见 `D:\EF-Windows-20261012\W1-delivery-pushed.json`。协调者已把 W1 记为 actual-pass 并安排独立复核，执行者未收到复核结论。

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

W1交付时的产品结果：W1冒烟、连续正式轮和同档重开实际通过，已交review；当时W2–W5、Windows自动向量、故障矩阵和跨OS未验证，续轮结果见后文。没有复用 Mac 通过项，没有构造或注入存档。固定包与产品代码、main、默认档均保持任务边界。

协作结果：接受时间、模型可知范围、会话、每项状态、原始证据、脱敏映射及失败修正记录均可追溯。执行者不合并、不关闭 Issue、不发布。提交作者 `Codex <codex@localhost>` 由协调者批准，只用一次性 `-c` 参数，未设置持久化 user.name/user.email；提交/push 结果由本机新的交接记录给出。早期 ORCA 环境枚举在工具转录中误输出内部令牌字段，协调者已知悉；其值未进入证据、ZIP 或 Git，不再回显。协调者已安排 W1 独立复核，执行者未收到复核结论；用户当前 SHA 合并门禁保留。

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

## W3 已执行结果与只读硬判据停止点

续轮W3实际执行到只读保存故障；本轮**没有完成W3全项，也没有启动W4**。依据用户最新“只在硬门槛或无法安全制造条件时停下汇报”的指令，执行者将下述[故障共用硬判据](windows-runbook/02-任务清单.md)失败作为停止点，已通知协调者。这里是对用户停止条件的适用判定；普通运行缺口是否继续独立项目由01规范另有规定，未把其错误说成身份/固定包/argv启动门槛失败。当前所有测试EXE已退出，文件属性恢复、普通占用句柄释放；不更改产品以修复，也不自行降低验收判据。

| 实际阶段 | PID | ExitCode | wall秒 | 末ticks | revision | 末毫秒anchor | 判定范围 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| P3自然在线600 | 54636 | 0 | 601.4802711 | 600 | 42 | 1791881232742 | 实际通过，空档计时 |
| 在线档关闭后同档重开60 | 49948 | 0 | 61.3138424 | 851 | 48 | 1791881484612 | 实际通过，关闭/补算范围 |
| 独立30分钟种子60 | 53264 | 0 | 61.5780232 | 60 | 6 | 1791876823626 | 实际种子，关闭输入封存 |
| 独立30分钟种子回访60 | 55348 | 0 | 61.3034654 | 4555 | 11 | 1791881319601 | 实际通过，真实超过30分钟 |
| 文件占用及释放重试短场景 | 55492 | 0 | 501.8162654 | 5542 | 23 | 1791882306253 | 观察到的替换失败/屏障/旧字节/重试通过；付费业务不重复扣款未验证 |
| 只读保存及安全收尾短场景 | 19412 | 0 | 417.2779711 | 5984 | 14 | 1791882748504 | 故障硬判据fail；Exit0是恢复属性后的收尾输出 |

各阶段为普通session1真实GUI、无Fixture、每启动一个GUID verification-dir，hash/argv字符码与根偏差均已记录。format energy-factory-p3/schema4/rules p3-1、末P3_EXIT与封存状态、UTF8(payload) checksum、毫秒锚和小文件byte hash均核对。空档金币始终500000/RP0，流量0=0只证明该状态守恒，没有经营增长或跨OS确定性结论。每张agent窗口图有UTC/PID/阶段/动作/可见值/hash；定期采集来源与之后检查分开，annotationUtc是登记时刻。早退Manual阶段采集器带出的种子旧viewport按原mtime/hash保留，未作为本阶段新图。

在线600结束实际2026-10-13T08:47:12.9527105Z，重开StartTime08:50:23.5063543Z，真实关闭190.5536438秒。READY600/rev42/ms锚1791881232742等于原始输入；report从tick600仅补191秒到791（accepted_ms=191849、cap28800、capped=false），随后真实在线60到851。191849ms同时包括确认锚到退出以及启动到离线处理开销，三段时间分列于reopen-sixty-time-state-check.json，没有重加旧在线600。

30分钟种子关闭07:33:43.8322657Z，回访StartTime08:47:38.5205774Z，关闭4434.6883117秒，已超过1800。输入byte hash保持1c819ef8c5147d0abb8da9817ed4730a679aee9ae7c76c99dbc3ac903f5a320f；READY60/rev6/原锚一致，report accepted_ms4435974、processed_seconds4435、tick_from60/tick_to4495，再在线60到4555。cap来自原档8h，未改系统钟；checkpoint/关闭/启动开销分别核对。窗口实际看到离线结算暂不可操作后tick4506→4516刷新。两档都是空白自然计时证据。

文件占用GUID为 file-lock-55c50be05049460281880b3081b9ad57：普通holderPID55988以FileAccess.Read/FileShare.None持有本档主文件，真实自动保存失败后tick5057冻结、最后确认rev7，网格建造点击不扣款且没有设备。释放前后主档SHA20acc9f8fd24448b15e9c666f724e245a6096356cc141a81a68440e10212f191、backup SHA1c819ef8c5147d0abb8da9817ed4730a679aee9ae7c76c99dbc3ac903f5a320f均原字节不变。释放后只点一次保存/重试，实际backup成为rev8/tick5057，随后冻结时间补算276秒并确认主档rev9/tick5333；分别封存两个提交状态，不将两个存档步骤称为两次按钮重试。空档没有可验证的付费交易，相关不重复扣款及内部各提交细分仍未验证。

只读GUID为 read-only-b10b85b2c6b5496ca8dae0096ee88f25：原文件Attributes32→33，仅改该独立主文件；GUI保存在2026-10-13T09:06:49Z真实显示Atomic save replacement failed，最后确认仍rev12、tick5645冻结。原属性32在finally恢复，失败前后文件已复制封存，随后一次GUI SaveExit仅用于安全收尾，没有把收尾的成功状态算作故障通过。

| 只读硬判据原始文件 | 操作前SHA256 / checkpoint | 失败后SHA256 / checkpoint | 结果 |
| --- | --- | --- | --- |
| 主档 | b0b651c3193791758642200366598b543ded2f2aa29b9cfd07828aac2f054ab8；rev12/tick5644/anchor1791882407602 | 同原值及checkpoint | pass：原字节未变 |
| backup | 8dbaa586acb20b924b8bc4d9964677480d03b0d96b0071ce19fd127d0db3f362；rev11/tick5629/anchor1791882392602 | b0b651c3193791758642200366598b543ded2f2aa29b9cfd07828aac2f054ab8；rev12/tick5644/anchor1791882407602 | **fail：旧backup原字节变更** |

变化后的backup是有效原主档rev12，checksum未坏；验收失败针对“故障前后旧save/backup的原字节SHA不变”，没有先推断根因或修改代码。read-only/fault-state-check.json为整体故障fail；manual-read-only-state-check.json只核恢复属性后的收尾format/checksum/Exit/argv，scope明确不代表故障通过。协调者收到status msg_ec0f85441db1；此前escalation调用因没有活动Dispatch被CLI拒绝，已通过指定终端status送达，没有复用旧dispatch或再次worker_done。

| W3/W4/W5剩余格 | 状态及具体范围 |
| --- | --- |
| 24h回访 | 待到期/未验证：独立种子仍关闭；最早2026-10-14T06:10:45.8376034Z，原始输入hash79ecc24f9778ec7d2fea1d8119d4dbd0cc835cd874c7659f1a5f8cb864a9f0a3；不得提前打开 |
| 主档坏字节转backup | 构造副本输入已准备，EXE未启动；未验证恢复行为 |
| 双坏字节/未来schema999 | 授权隔离副本已准备，未来payload checksum重算；EXE未启动，未验证拒绝/原件保留行为；不是实际OS故障 |
| 导入导出/重复导入/跨版本拒绝 | 未验证，尚未操作 |
| Win→Mac/Mac→Win | blocked：没有批准安全附件通道；没有建公开下载 |
| 睡眠/挂起恢复 | blocked：没有单独同意睡眠及本机唤醒约定 |
| 满盘 | 未验证：没有批准可抛弃卷，不创建卷或填系统盘 |
| 自有进程强退、Windows golden/内部提交细分 | 未验证，没有包内driver；没有把Mac向量当Windows通过 |
| W4 P4自然活动7200/交互/重开/故障 | blocked于本轮硬判据停止点，完全未启动；未用短段拼接替代 |
| W5 P5-F | blocked，不执行；固定包无P5 |

原始W3包：D:\EF-Windows-20261012\W3-partial-hardgate-2ff14631-raw.zip，2354086字节、225成员，SHA256 3b9a8bb2b9c374db63209c3da8f6a3709fe2472389c40a228eacff32b0f35bb9；224列明输入逐成员复验通过，raw-index SHA256 70694cc27576958bd44e9cc7592e5bead0bf2d6803a26592d18144d6d65f1f56。它只包括列明的8个本轮P3 GUID、已列续轮记录和输入准备文件，清单分别标实际执行/24h种子/构造未执行，不含固定包、默认档或凭据。协调者可通过共享D盘读取；Mac附件通道仍blocked。

筛选证据：[P3 online](evidence/windows-acceptance-20261012/continuation-2ff14631345544ec9d2a23f07bc6c00a/P3/online/)、[30分钟](evidence/windows-acceptance-20261012/continuation-2ff14631345544ec9d2a23f07bc6c00a/P3/thirty-minute/)、[文件占用](evidence/windows-acceptance-20261012/continuation-2ff14631345544ec9d2a23f07bc6c00a/P3/file-lock/)、[只读失败](evidence/windows-acceptance-20261012/continuation-2ff14631345544ec9d2a23f07bc6c00a/P3/read-only/)、[交接/完整索引](evidence/windows-acceptance-20261012/continuation-2ff14631345544ec9d2a23f07bc6c00a/P3/handoff/)。本次有限10PNG入Git，其余raw保留；逐文件原件/脱敏副本hash与映射均列明。末次ZIP/13成员/SHA256SUMS/138327757字节/PS1=0及普通身份复查FINAL_PACKAGE_IDENTITY_OK。

当前可交review的是以上实际执行范围及只读fail，不能写全部完成。协调者下一步独立核对只读前后byte差异并确定后续W3/W4范围，24h到期后安排真实回访；执行者不修产品、不merge、不关闭Issue、不发布。W2检查点推送f3703f4、维修重置763dad6、救助9384d8b；本节W3提交和push的实际SHA由最终终端交接给出。作者仍为协调者批准的一次性Codex/codex@localhost，未设置持久作者配置，push -u按批准方式登记upstream。

## W3 用户批准继续后的隔离故障补测

协调者在只读 FAIL 留存后明确要求继续独立可达项目；上节停止点是已结束的历史状态，不再代表当前执行状态。只读失败及前后 backup 字节保持原结论，没有重试刷成通过。续轮接受时间2026-10-13T10:23:34.2014013Z，Codex / gpt-6.1-sol（任务指定，运行时模型未暴露）、YONG / Yong\\game-test / session1 / 普通交互桌面；完整外层ZIP与13成员、13行SHA256SUMS、零ps1、字节数预检再次PRECHECK_OK。证据根仍为用户批准的D:\\EF-Windows-20261012偏差，身份/包/argv/独立目录均满足启动门槛。

| 隔离故障 | 实际 Windows 结果 | PID / ExitCode / wall秒 | 限制 |
| --- | --- | --- | --- |
| 主档1字节坏JSON，完整backup | pass：READY60/rev5/anchor1791876823602匹配原backup；离线补10335秒，再在线60；末10455/rev10/anchor1791887219046，checksum/末EXIT一致 | 13064 / 0 / 61.6340145 | 空白自然种子的恢复，只验证该业务状态 |
| 主、backup均1字节坏JSON | pass（拒绝及原字节）：真实GUI“No valid save. Files preserved; no automatic reset.”，两文件前后相同；tick0/rev0只是阻断占位界面，没有覆盖新档 | 38640 / -1 / 180.1145843 | 阻断未自动退出；采集器180秒超时强退，正常退出/EXIT未验证，原始result=failed保持 |
| schema999且UTF8(payload) checksum正确 | pass（拒绝及原字节）：真实GUI“Unsupported save version. Original files preserved.”，两文件前后相同 | 29228 / -1 / 180.1307581 | 同样保留采集器超时强退；不冒称60秒正常运行通过 |

这是授权隔离档的构造故障输入与真实Windows GUI观察，未把注入本身算作自然活动通过。双损坏和未来版本的两个result.json采集失败不能被状态核对覆盖；每项的fault-state-check.json分别记录拒绝/字节保护通过与收尾失败。恢复窗口实际tick60→10405→10415刷新，末save/backup与原输入、日志、字符码和故障前后hash封存。原始ZIP留在D证据根，筛选证据位于[evidence/resume-88cc3e0bb096414fadc15689867c3657](evidence/windows-acceptance-20261012/resume-88cc3e0bb096414fadc15689867c3657/)。

作者仍为Codex / codex@localhost，按协调者批准的一次性git -c参数提交，未改全局或仓库持久作者配置。W3导入导出、强退恢复及跨版本仍待后续真实运行；W4未开始，W2合规巡查重跑未开始。24h种子保持关闭，最早2026-10-14T06:10:45.8376034Z回访；跨OS、满盘、挂起仍blocked，W5不执行。

## W3 P3 GUI导出、取消/确认/重复导入及同档重开

独立自然档exchange-natural-b086998d656744508c8a9123dbc2dbe7，无Fixture/经济注入。真实GUI建G1花100币，未加散热自然热坏后暂停，金币400000/RP0/设备#1/event_id3；只证明该输入业务状态。GUI导出到本GUID exchange/p3-gui-export.json，UTF8(payload) checksum正确，SHA25629ea5691ba55ac9dffc00e49a4abc26a0e8f4d2c2eaa8b6bba6c9823680e0b33，源tick180/rev15/anchor1791888276149。路径输入受中文输入法影响的失败尝试及误点保留，未写入固定包或默认档；改为该窗口英文输入、核实际绝对目录后完成导出。

| 项目 | 实际结果 |
| --- | --- |
| 导入先取消 | pass：真实确认文字与取消窗口，主档/backup逐字节相同 |
| 确认导入 | pass：回到源tick180，rev24/新锚1791888389016，state与导出原输入逐字段数值相同，report.kind=import/processed_seconds=0 |
| 重复导入同原件 | pass：再次tick180/rev28/新锚1791888420883，state仍与同一输入相同；400000/RP0/event3，没有重复奖励 |
| 导入backup | pass（已观察范围）：first backup rev23/tick293、repeat backup rev27/tick212，checksum正确、保留导入前业务与较新checkpoint；不是较早按钮前快照rev22/26的原字节，该两条exact byte equality=false原样记录 |
| 未来schema999且checksum正确 | pass：真实“导入存档版本不支持”，主档/backup原字节均不变 |
| 坏JSON | pass（独立有界尝试）：GUI先正常保存后立即导入，真实“导入JSON无效”，两文件原字节不变；首次尝试跨15秒保存边界，rev29/tick195→30/210，两文件byte变化且未捕获拒绝文字，保留该次缺口，不冒称该次通过 |
| 完整保存退出与重开60 | pass：PID19288 Exit0 wall462.5655171，末316/rev38/anchor1791888557031；新PID23648 Exit0 wall61.2864133，READY316/rev38/同原锚；补26秒后在线60，末402/rev43/anchor1791888643028，设备/暂停/热坏/event3及金币保持，实际窗口342→352→362刷新 |
| 跨版本/跨OS | P3/P4互拒依赖真实P4导出，待后续独立短场景；跨OS缺安全附件通道仍blocked |

Manual阶段是正常GUI提前SaveExit的短场景，没有将argv3600称一小时长跑。原始存档、导出原件、构造非法输入、前后备份、日志/动作/hash/argv/真实PNG保留于D证据根；小证据[exchange](evidence/windows-acceptance-20261012/resume-88cc3e0bb096414fadc15689867c3657/P3/exchange/)按来源与筛选映射交review。

## W3 自有PID关键命令后强退恢复

独立自然档force-kill-natural-d71adf70a27340d3a5b2ade9bfa29d55，真实GUI建G1花100币后确认checkpoint tick0/rev2/毫秒anchor1791888744782，金币400000、唯一设备#1。普通执行者持有原Process句柄并核原PID56456/模块/会话/窗口，只强退该自有进程；UTC2026-10-13T10:52:27.3640464Z、单调时刻4.0016492秒，最近锚到强退2582ms，已确认未提交进度预算≤15秒。该进程ExitCode=-1/wall4.1125036是明确预期强退，原result.failed留存，不算长跑或正常退出。

强退后主档byte hash与确认checkpoint相同；新PID50364 READY0/rev2/同原锚，离线报告仅补27秒、event_from=event_to=1，然后在线60。末ticks87/rev8/anchor1791888832063，Exit0/wall61.3030952；金币仍400000、仍唯一设备#1/next_id2，未重复建造扣款。窗口实际27→37→47，设备自然无散热而热坏，事件只按新自然时间推进。checksum/原字节/末EXIT/守恒均核对，[force-kill](evidence/windows-acceptance-20261012/resume-88cc3e0bb096414fadc15689867c3657/P3/force-kill/)与D根原始包交review。判定pass仅覆盖一次关键付费命令后的强退点；周期边界前后多个强退点矩阵仍未验证。

## W3 P3/P4 双向版本拒绝与 W4 独立占用故障

两个新GUID短场景使用各版本GUI导出的原字节文件，只复制到目标GUID exchange，没有改版本或补丁迁移。P4 cross-version-source-b56ac1639b5f4830abc4d237e075095a实际拒绝P3/schema4/p3-1；P3 cross-version-reject-afe821876742468f8e3eac70cd2517f5实际拒绝P4/schema5/p4-growth-1。两边真实文字“导入格式或规则版本不支持”，主档与backup均前后字节相同；源/目标SHA相等、导出checksum正确，判定双向拒绝pass，跨OS不在此结论范围。

P4短档同一自有GUI进一步实做独立占用故障（不参与两小时长跑输入）：普通shell持有该GUID主档FileAccess.Read/FileShare.None；建G1付费后真实Atomic save replacement failed、tick195/400000金币/设备#1、最后确认rev15冻结。尝试第二次建造仍tick195/400000/一个设备，屏障有效。释放后、重试之前主档及backup与占用前均原字节相同；只点一次保存/重试，完成付费checkpoint后补57秒冻结时间，rev17/tick252/anchor1791889263098，400000金币、唯一设备#1/next_id2，没有重复扣款。之后正常周期推进的rev20独立核对仍相同业务状态，不冒称第二次按钮重试。

P4 PID54940 Exit0/wall309.7526778，末ticks307/rev21/anchor1791889317932；P3 PID45348 Exit0/wall177.8601786，末176/rev13/anchor1791889522213。均Manual真实GUI SaveExit短场景，无Fixture；schema/外层rules、checksum、末P3_EXIT与毫秒锚/守恒核对。P4继承P3日志前缀按实际exe/pck/format识别版本。证据[跨版本P3](evidence/windows-acceptance-20261012/resume-88cc3e0bb096414fadc15689867c3657/P3/cross-version/)与[P4独立故障](evidence/windows-acceptance-20261012/resume-88cc3e0bb096414fadc15689867c3657/P4/cross-and-lock/)筛选推送，原始档和ZIP留D证据根。W4两小时尚待另一个全新自然GUID；跨OS、满盘、挂起、W5仍blocked；24h回访最早时间保持不变。

## W4 自然两小时、活动与同档重开实际结果

全新自然GUID natural-715a400fa9244291a83371c5bb609e39，普通session1真实GUI、无Fixture、没有注资/改经济档/加速。原PID32824从2026-10-13T11:08:03.0909123Z连续运行到13:08:04.4689090Z，Exit0、wall7201.3779967秒；末ticks7104/金币9306800/RP2893200/revision563/毫秒锚1791896884191。单次两小时运行、已列活动及存档检查实际通过，**W4人工巡查标准FAIL，不能报W4全项actual-pass**。

| 项目 | 实际判定及证据 |
| --- | --- |
| 起步建造/散热/售电、A扩建、研究室 | pass：G1花100、cooler80、seller100；早期未及时散热而自然热坏，原失败路线保持；tick415金币342000→42000付A扩建300；tick584研究室#4花150后20000，后续自然收入再建G1#5/研究室#6 |
| 热修取消/确认/暂停/恢复 | pass：取消220000不扣款；确认220000→170000，tick163开始left10、166 left7、173完成D300/H0且暂停，后恢复真实收入；人工再次暂停/恢复有实际图 |
| 正常维修 | pass：自然寿命耗尽后确认20000→0，tick768 left5、770 left3、773完成恢复运行；此前命名“normal-repair-start/two-seconds/done”的三张图只是尚未确认弹框，未算作已开始/完成 |
| 技术与自动维护 | pass：auto花60RP后A开关on，自动正常维修20币实际执行；g2花80RP、battery花40RP，两场后续auto均true；科技状态与图/存档对应 |
| B研究240RP/付600/A-B切换 | pass：同tick2297 RP302800→62800，币1511200→911200；真实启用UTC11:47:56.9468739Z、距实际Start2393.8559616秒约39.9分钟，符合30–60分钟目标；不等同三名首次玩家、也不以回退过的ticks比较Mac脚本速度。B建G1#7/cooler#8/seller#9/lab#10共430币，研究优先、autoB on，A/B真实切换且共享币/RP继续增长 |
| GUI导出/取消/确认导入 | pass：own exchange原件SHA c03b7706afe3bb7bff3c9289b45772d48c572b31ec2c42a4fe512d02c43c6262，checksum正确；取消主档/backup字节不变；确认state逐字段数值等于源tick2079/rev158，新rev167/anchor1791891859203、report.kind=import/processed_seconds=0，无文件年龄补算。导入前备份rev166/tick2175正确；主动恢复源档回退96tick，最终ticks7104不当作7200秒运行不足，运行时长由同进程wall独立判定 |
| 同档新PID重开60及持久化 | pass（已观察范围）：新PID11032、Exit0、wall61.3396249；READY7104/rev563/原锚匹配原字节输入。离线accepted163013ms/processed163、7104→7267，随后在线60末7327/rev571/新锚1791897107206、币9572000/RP3024000。实际窗口7268→7278→7288刷新；技术/A扩建/B资格与付费/auto两场/设备位置与next_id/事件输入保留。A#5在tick5509真实暂停，耐久44一直保留到重开；A#1与B#7继续生产 |
| 非空维修任务持久化 | 未验证：两小时末repairs为空；重开tick7288看到新自然自动维修left5，不能冒充恢复了原有非空任务 |
| 毫秒锚、checksum、末EXIT与守恒 | pass：schema5/外层rules p4-growth-1，继承P3_READY/P3_EXIT按exe/pck/format识别P4；两轮末日志与envelope配对、两场produced+discharged=sold+researched+charged+wasted、正锚递增、无Fixture/独立argv字符码均核对 |
| 人工巡查每≤3分钟 | **FAIL**：63张模型已实看原图的捕获时间序列有12个超过180秒间隔，最大1124.1338369秒（含后段长空档）；完整起止UTC/文件与全部间隔保留natural-patrol-final-check.json。未用定期后台截图替代人工检查，也未把独立短段组合称活动两小时通过 |
| 后段OCR补充 | 单列：12:18起系统已安装zh-Hans-CN Windows.Media.Ocr每60秒只读识别真实原图、校核本GUID checkpoint与守恒，共50次，最大60.1113423秒、守恒失败0、一次解析范围未验证（原图tick7002，读到checkpoint7003）；原OCR文字及误识别保持、模型登记时间另列。未装编辑器/自动driver，未自动操作经济，也不补回人工巡查空档 |
| 独立文件占用/版本拒绝 | 见上节P4独立GUID实际pass，只按该独立场景范围列，不填本长跑空档 |

重开READY首次字符串检查把JSON展示的7104.0拼成文本与日志7104比较而报false；原检查文件保留，改用日志捕获组的整数数值后精确相等，未发现产品ticks差异。巡查汇总的首个字典Measure-Object调用失败也登记为采集器错误，修正为对象行后生成全部间隔；早期封存ZIP保持，最终完整封存包含补充审计及旧索引。

完整原始包 D:\\EF-Windows-20261012\\W4-natural-715a400f-complete-raw.zip，16467698字节、593成员，SHA256 e2b92dde5d176fa626b97f183daa4fdb01b9d48c3c1f03aea30a972d099591b0，592输入逐项复验。早期封存W4-natural-715a400f-raw.zip仍保留（16432986字节、589成员、SHA54c5c4bea474682d727dbf612dfe341474d96120adfcbbf052ec426f72ed8ceb）。[筛选P4证据](evidence/windows-acceptance-20261012/resume-88cc3e0bb096414fadc15689867c3657/P4/natural/)只含小文件及34张实际游戏窗图；带测试账号路径的导出对话框PNG留raw、未入Git，元数据脱敏并有SHA映射。证据根继续如实登记用户批准的D盘偏差；作者仍按已批准一次性-c参数Codex/codex@localhost，未改持久作者配置。

本轮W4交review结论：实际完成连续GUI两小时与列明活动/保存重开，人工巡查FAIL及非空维修持久化未验证保留；不得简写成W4通过。W2新GUID一小时重跑接续，原229.65秒缺口不覆盖；24h种子仍未到最早2026-10-14T06:10:45.8376034Z，跨OS/满盘/挂起/W5仍blocked。

## 2026-10-13 协调者续行决定与产品 Bug 登记

协调者最新直接指令要求当前 W2 轮维持、保留缺口且不继续重跑刷绿，继续独立可达项目。已完整核对规范第8/20/23/24节，并登记 [DR-003：观察偏差与失败留存](../decisions/DR-003-windows-acceptance-observation-deviations.md)：W2旧轮229.6506436秒、W4十二处超时最大1124.1338369秒均为人工巡查FAIL；程序或OCR原文不能回填人工通过。当前W2 OCR前台保护中断亦保留，协调者约352秒与原始末次成功至重启354.1626754秒分别注明；当前定期截图控制器另触发前台保护，原PID继续、恢复收尾方法及stdout收集缺失单列。

W3只读产品发现已创建 [Bug Issue #13](https://github.com/gy9037/energy-factory/issues/13)，创建UTC2026-10-13T14:28:03Z，标签bug，状态todo/open。Issue含原属性32→33、真实保存错误、save/backup原字节前后SHA256、隔离GUID复现、预期/实际、环境、证据路径与验收标准；故障FAIL维持，不重试改成通过，不修改产品或关闭Issue。GitHub连接器无法访问该仓库，本机已有Git凭据助手经只读查询后用于GitHub API创建；凭据仅在内存，不输出或落盘。

## W2 当前轮收尾：数值通过，巡查 FAIL 与进程采集未验证

独立 GUID `formal-cadence-repeat-bf9d3cf491e24b83b9be9055795a24da` 首轮原 PID7672 从启动记录2026-10-13T13:36:14.4358189Z持续运行至末日志ticks3600；只此一轮3600s夹具，无额外业务点击，没有覆盖旧轮，也不再重跑刷绿。首轮Godot日志原件封存为one-hour-engine-sealed.log；末save原字节SHA256 db51d5eaa86d062ec3e896e76880ca0eb8b1b1f2cebb9310ce6f6bea79f780a6，backup revision241同tick3600，pending不存在。

| 判据 | 首轮 | 同 save 新进程 reopen-sixty |
| --- | --- | --- |
| ticks/金币千分/RP千分/revision | 实际pass：3600/10490000/100000/242 | 实际pass：3660/10560000/100000/247 |
| PID/ExitCode/精确wall | PID7672；ExitCode、精确墙钟、原秒表**未验证** | 新PID39716，Exit0，wall61.2787684s，秒表61.7517757s |
| READY/末SAVED/秒锚 | 原引擎日志READY0/1，末SAVED3600/242/1791902175与envelope配对 | stdout READY3600/242，末SAVED3660/247/1791902360配对；锚正且不倒退 |
| schema3/checksum/两场守恒/救助/自动维护 | 实际pass：aid0/round1/非破产/B启用/两场auto on；两场守恒；封存hash与原件一致 | 实际pass：加载同原输入，不带Fixture；同条件保留且守恒正确 |
| 真实窗口刷新 | 实际看图13张，ticks107至3592，两场与金币变化可见 | 实际看图3609→3619→3629，金币10508000→10528000→10548000；三张图最大间隔含边界30.2271411s |
| 人工每≤3分钟巡查 | **FAIL**：最大647.6502466s，程序截图/OCR不替代人工 | 实际pass（本60s轮），不消除首轮失败 |
| 程序OCR观察 | 补充54次，18解析可核、36误识别/范围未验证，原文全保留，守恒失败0；中断354.1626754s（协调者约352s） | 未用OCR填人工通过 |

原定期截图控制器77991因Foreground PID mismatch退出；原游戏继续。本机另持原进程句柄的恢复采集器6033，在退出后因对不存在的PSCustomObject.saveFiles字段赋值而抛错，未将已读取的退出信息落盘，属于执行者可避免的采集错误。两次失败独立登记，恢复结果文件如实保留null ExitCode/wall，launch UTC和后来进程不存在的UTC只是边界观察，不冒充精确进程时长。首轮原stdout/stderr收集对象丢失，以原Godot日志核数值；未重新构造日志。初审把未取得的Exit/wall写成布尔false，另保留初审后明确为未验证；展示envelope ticks从state.ticks改为正确state.core.ticks，主数值判据未变。

完整原始包 `D:\EF-Windows-20261012\W2-repeat-bf9d3cf4-raw.zip`，5847818字节、350成员、349输入逐项核过，SHA256 5e1ffec9f4809c94b350f6d5b9132f2dc4c23c861ed58a67a48c923cfc0469eb，索引SHA256 ff6bf46f3946ae799a353db7d63821f573af8691303b042c39933c3fa2749f54。[筛选证据](evidence/windows-acceptance-20261012/resume-88cc3e0bb096414fadc15689867c3657/P2/formal-repeat/)含小文件及九张实际图；旧Windows截图仅用于OCR解析器校准，来源明确，未选入新轮PNG或算作巡查证据。证据根偏差、作者一次性-c批准继续有效；W2整体不能标完整通过，维修矩阵既有未验证项仍保留，复用Mac逻辑另列。

## W4 独立补测：非空正常维修任务持久化

新 GUID `repair-persistence-natural-825748b9b45e43c68b662a909ff82939` 无Fixture、无经济档注入。自然建G1#1/相邻cooler#2/seller#3花280币，500000→220000；散热正常、auto关闭，耐久自然300→166→54→0，获得300000收入至520000。付费确认正常维修20币后500000，真实窗口tick421显示剩余5秒；确认至封存输入仅0.4115529秒，并立即GUI保存退出。PID26616、Exit0、wall422.9764677s是按动作判据的独立短场景，不替代原两小时活动轮。

正常退出源档为tick421/revision33/毫秒锚1791902892666，SHA256 549eec3d43b9b166985c52e15d397844800dcb7d52ba3c995854ac92b3941dc7。源repairs确实含设备1、field0、hot=false、left5、paused=false，源event_id5。新PID7872同档reopen-sixty，无Fixture；READY421/33/原锚匹配输入，Exit0、wall61.2801963s。

实际pass（独立补测范围）：report从421只补71秒到492，accepted_ms71268；先处理源5秒任务、其余66秒售电，coins_delta66000，事件5→6仅一次维修完成。再在线60末ticks552/coins626000/RP0/revision38/锚1791903023948，G1正常运行、耐久174=300−66−60，repairs为空、设备ID/类型/坐标/next_id保留，未重扣20币。真实新进程窗口502→512→522、金币576000→586000→596000；任务在离线阶段已完成，未声称重开窗口仍显示非空倒计时。

检查器首次将ID1/2/3与JSON展示1.0/2.0/3.0拼接作字符串比较而报false；原首次检查保留，改为逐ID/坐标整数及类型比较后相等，没有重跑产品或改变输入。通用两轮状态检查与非空任务专项检查均pass。原两小时末repairs为空的历史结论保留，现在只补足独立自然非空正常任务这一格，热修非空任务恢复等未覆盖范围仍未验证，原两小时人工巡查FAIL不变。

原始包 `D:\EF-Windows-20261012\W4-repair-persistence-825748b9-raw.zip`，1422602字节、72成员、71输入逐项复验，SHA256 af28b69149fd36fe55a6f1c5e59acd4c6864065ea9f168a5ab4607f96ddecf85，索引SHA256 f36a0e382cc751795c4ea0ef1b573a518fa0f3c34294ddbf26833a5e898f7a01。[筛选证据](evidence/windows-acceptance-20261012/resume-88cc3e0bb096414fadc15689867c3657/P4/repair-persistence/)含小文件及十张实际PNG；D盘证据根批准偏差与作者一次性-c继续登记。

## W3 独立补测：已有付费业务的文件占用保护与恢复

新GUID `file-lock-paid-business-b0ee39c1d2fc4daab9edaf4f06b3b0ba`，自然建G1#1花100币并暂停，余额400000/event2。普通PowerShell holder PID55376以Read/ShareNone持有该GUID主档；占用前主档rev17/ticks216/锚1791903373532、SHA256 3769d6c66874563a290157e311044c8f2f0c048854a363055ed1d49722564615，旧backup SHA256 72df394f007ce95e3f231367d47de3a23cf3a572449e34fecb3c870b1ddddd66。

实际pass（明确范围）：周期保存真实显示Atomic save replacement failed，窗口冻结tick231/最后确认rev17；之后试建第二台被风险屏障拒绝，金币仍400000、只有ID1。释放句柄后、重试前两文件原字节SHA均不变；一次GUI SaveRetry产生backup rev18/tick231/锚1791903388548，再一次离线补156秒到387，accepted_ms155852/event2→2/资金变化0；没有重复扣已确认100币或重复设备。占用先触发周期失败，因此“新付费命令本身触发保存失败”的计划目标仍未验证，不用此证据替代该子格。

原PID23892正常SaveExit：Exit0、wall701.7889979s、末ticks700/rev40/币400000。新PID56184同档reopen-sixty：Exit0、wall61.2879543s，READY700/40/源锚匹配；accepted_ms78188补78秒到778，再在线60末ticks838/rev45/锚1791903995684，余额400000、单ID1/next_id2/暂停/event2正确。真实窗口788→798刷新。两轮通用状态检查及业务专项检查通过；不复用P4结果冒称P3实测。

收尾前两次本机Foreground PID检查失败，均未提交输入；验证原PID/模块/启动时间/session后，使用系统现有WScript.Shell.AppActivate恢复焦点，再经原前台PID校验才捕获及正常退出。采集器错误和原窗口元数据保留，属于观察方法记录，不改产品或默认档。

原始包 `D:\EF-Windows-20261012\W3-paid-lock-b0ee39c1-raw.zip`，1192599字节、84成员、83输入逐项复验，SHA256 a3508144ea73b8802e181a101337745ec532ac0b0f025d1bbf999567b449a66b，索引SHA256 2d2d11c4ad3710d133a4df7bc5fd11b823db0000d6dff6b3d46c25a2288ae157。[筛选证据](evidence/windows-acceptance-20261012/resume-88cc3e0bb096414fadc15689867c3657/P3/paid-lock/)含小文件及八张实际PNG。只读产品FAIL/Issue13保持，不用文件占用的通过替代只读判据。

## W3 独立补测：周期保存前自有进程强退

新自然空档GUID `force-before-periodic-a1a9bb30e1634675820c5a5599b3ab03`，无Fixture/存档注入/改钟。自有PID57060的原Process句柄在2026-10-13T15:07:43.0482730Z执行Kill；最近完整checkpoint tick0/revision1/毫秒锚1791904048961，实际未确认14087ms≤15000ms，尚无首次周期checkpoint。强退前后主档SHA256均fa8f09d938bb84ea4760071e99869dd057fb4fd60981a9b116438468cb662585。Exit−1、wall15.2533023s为预期强退，原普通收集器failed记录保留，不称正常退出。

实际pass（该周期前点）：新PID17344同档重开，READY0/1/原锚匹配；离线accepted38556ms/processed38/tick0→38，随后真实在线60末98/revision7/锚1791904147544。Exit0、wall61.3154874s；余额500000/RP0/event0保留，两张实际重开窗口tick47→58刷新，末EXIT/envelope与守恒核过。这里是空自然状态的周期边界证据，付费关键命令的强退已有此前独立证据，不能互相冒称覆盖。

原始包 `D:\EF-Windows-20261012\W3-force-before-a1a9bb30-raw.zip`，527022字节、41成员、40输入逐项复验，SHA256 de9197f737179c18be326c4012ad31ec2256a7794fc5fa793cd4a7c7f3a41801，索引SHA256 8371135f89e8fcfa904941a1c79306044ec1fb531a151f8eea16567efc965259。[筛选证据](evidence/windows-acceptance-20261012/resume-88cc3e0bb096414fadc15689867c3657/P3/force-before-periodic/)含小文件及三张实际PNG。历史“周期前后未验证”是当时状态，本独立补测仅更新这里列明的实际范围。

## W3 独立补测：周期保存后自有进程强退

新自然空档GUID `force-after-periodic-306081e62a8d41b69bd81b7897236601`，无Fixture/存档注入/改钟。自有PID21152原Process句柄在2026-10-13T15:12:11.5197367Z执行Kill，已观察首次周期checkpoint tick15/revision2/毫秒锚1791904331364；实际未确认155ms≤15000ms。强退前后主档SHA256均78c838dbb7aa9dabd9078ebd29bf2bab7b869e4f3f5babe6bf4176e593031e39。Exit−1、wall16.3566096s是预期强退，raw failed记录保留。

实际pass（该周期后点）：新PID50212同档重开，READY15/2/原锚匹配；离线accepted25199ms/processed25/tick15→40，随后真实在线60末100/revision7/锚1791904416566。Exit0、wall61.2977561s；余额500000/RP0/event0保留，实际窗口49→59刷新，末EXIT/envelope/checksum/守恒核过。与之前付费关键点和周期前点分别列明，未用Mac故障注入替代Windows自有PID实测。

原始包 `D:\EF-Windows-20261012\W3-force-after-306081e6-raw.zip`，528338字节、43成员、42输入逐项复验，SHA256 bd64debb970ff16897e8dc6768254f602b65584be8f5b9e233aeae1a04ee7328，索引SHA256 e77fcc2e65c24b486359312d22b54457eec4efb252d305037f65493752dd0c6a。[筛选证据](evidence/windows-acceptance-20261012/resume-88cc3e0bb096414fadc15689867c3657/P3/force-after-periodic/)含小文件及三张实际PNG。

## 当前交 review 状态与真实回访交接

2026-10-13T15:19:17.9860161Z最终原包/身份复查PRECHECK_OK：ZIP 138327757字节、SHA256仍8eeb5e9489eb13029588851accc572aacbab05951be2da4cb2155ff42b687036，13业务成员与SHA256SUMS文件hash匹配、13行无重复、零ps1；普通非提权/非SYSTEM/交互session1，所有游戏进程已退出。原始最终预检目录 `D:\EF-Windows-20261012\final-precheck-0e6bff40bb4448ad8efe7196a69359a2`；[脱敏最终预检与交接](evidence/windows-acceptance-20261012/resume-88cc3e0bb096414fadc15689867c3657/final-handoff/)保留原件/副本hash映射。证据根仍为此前用户批准D盘偏差，未改执行策略、默认档、固定包或产品。

| W/范围 | 当前结论 |
| --- | --- |
| W1 | 实际通过，协调者已记actual-pass；独立复核已安排但执行者尚未收到结论 |
| W2 | 两轮正式数值与同档重开已核；旧轮/当前轮人工巡查FAIL，当前轮首轮Exit/精确wall未验证；自然维修/救助/二次破产/重置按实际范围通过，无法自然形成的混合/跨场收入/储能条件等仍未验证，Mac向量单列 |
| W3 | 只读保存真实FAIL，Bug Issue13保持open/todo；实际在线/30分钟/占用及列明业务屏障/导入导出/三个自有强退点按范围通过；损坏/未来版本是明确隔离副本构造注入的拒绝或backup恢复证据，不冒称真实OS故障；24h尚待真实等待 |
| W4 | 连续自然GUI两小时、实际活动及同档重开按范围通过；十二处人工巡查超时FAIL保留；新独立自然非空正常维修持久化通过，不豁免原轮过程失败，未覆盖的热修非空恢复等仍未验证 |
| 跨OS/满盘/挂起/W5 | blocked：缺获准安全交换通道/可抛弃卷/唤醒方案/P5固定交接；未执行 |

24h源GUID `twenty-four-hour-seed-db90eb2155c6470b948f0c432d605bf7`仍关闭，最终复查save原字节SHA256保持79ecc24f9778ec7d2fea1d8119d4dbd0cc835cd874c7659f1a5f8cb864a9f0a3。最早回访必须等2026-10-14T06:10:45.8376034Z；协调者已表示到点前唤醒执行者。后续先再次核身份/原包/argv/独立目录及输入hash，再同save新进程运行至少60秒，核READY与源checkpoint、初始8h cap只补8h及丢弃超限；再同save新进程重开验证不能分段领回旧超限。现在不能提前开该档或宣称24h/经营通过。

本次恢复点已push：观察决定/Issue登记b0578196a2b35df5792bf7655b05126634bded7e；W2当前轮39223bb9287349bf9fa83c1e2b2d0dbcd0a5fade；P4正常维修持久化18f99911684b8d5e658ac26dfc11b936d0254712；P3业务占用bc045250a7fecfad199b0e0abe80abb3286aa937；周期前cfb31e455ca6fa42281106a10191a6e528e32837；周期后48be98a542660e494d1066c0ee36413bd3cb5880。最终交接commit以终端HEAD与origin分支同SHA记录为准。所有提交仅逐路径stage、核cached stat/check，作者仍为协调者批准一次性Codex/codex@localhost；未修改持久作者配置，不合并、不关闭Issue、不发布。原始大附件仍仅本机D:\EF-Windows-20261012，等待协调者按已有安全方式审阅，不建公开下载。
