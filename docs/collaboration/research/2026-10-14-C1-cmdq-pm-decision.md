# C1 Cmd+Q 产品裁定与二轮有限归并

2026-10-14，Codex PM。**裁定：健康、可保存且输入确已送达时，Cmd+Q 无反应不属于预期，属于应修的 Mac 退出兼容性缺陷；但本次归档证据尚不能确认满足这些前提。当前登记为 C1-Q“退出观察、待定位”，不派代码返修，不认定平台通道正常、不豁免或关闭。**先补退出请求是否送达及保存状态，再按已定位的入口最小修复。

本轮只读产品、包、报告、归档证据及官方资料，新增本记录并追加 `research/2026-10-13-iteration-fix-list.md` 的有限增补；未运行游戏/GUI、未改产品/包/证据、未派工、commit、merge 或关闭。完整两路合入仍等统筹在 Codex 二轮恢复后的结果与 DeepSeek 三轮齐备后另派。本 PM 非后续独立测试角色；实际模型/provider/session 工具未暴露，未知。

相对路径前缀：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/`。

## 1. 本次对象与证据核对

- **D2**：`research/2026-10-14-playtest-recheck2-deepseek.md`；源 `9b67fd8`，包 `product/energy-factory/builds/macos/EnergyFactoryP5-9b67fd8.zip`，本轮只读重算 SHA256 `5d50783827a2a6f47e897b5d74a65e5dd337454e32b80e2ce08bbd6c777886b5`。报告 SHA256 `e0385c9c4da89807ef1f9486c04fe72cf46d7f9b962a7d02b114a041c0030574`。
- **ED2**：`research/2026-10-14-playtest-recheck2-deepseek-evidence/`。索引190条独立重算0不一致；亲读 verification、keys/keysb、四段引擎日志；最终 save/backup payload checksum 通过，revision501/500。未以索引通过代替动作真实性判断。
- **C2**：`research/2026-10-13-playtest-recheck-codex-round2.md`；同源包9b67fd8，当前为 **blocked/准备交review，GUI实际0秒，未启动**。报告 SHA256 `c716e05ac2d30cfb9aa1f2186fb610c30c006270e57e294f599cf21cf681ebdb`。对应 `…-round2-evidence/INDEX-SHA256.json` 41条大小/hash核对0不一致；已读 valid-gate-checks，不把21份未加载配置当游戏证据。
- 历史对照实际读取：`2026-10-13-playtest-deepseek.md`（351e7fc）、`2026-10-13-playtest-recheck-deepseek.md`（f54e9fd）、`2026-10-13-playtest-codex.md`及其 `…-codex-evidence/raw/engine-reopen.log`。
- 源码使用 `git show <固定提交>:<路径>` 对照351e7fc/f54e9fd/9b67fd8/7d7278b；未拿运行中的工作树当旧包源码。当前产品HEAD仍d116856，本轮无源码修改。

## 2. 需求、平台与实现三面裁定

**需求面：** `product/energy-factory-p5/docs/requirements.md:13` 定 Steam Windows/macOS 首发；`docs/P3-contract.md:29` 明确正常退出是保存边界，失败保留未保存事件，退出等待成功或明确取消/风险退出。原需求没有把“禁用Cmd+Q”设成规则，也没有规定单独加一套快捷键保存协议。故健康态应走统一保存退出；保存失败导致暂不退出且明确反馈，是保护数据的预期行为，不能把这种有原因的拒绝算快捷键失效。

**平台面：** Cmd+Q 是 Mac 退出当前应用的标准操作，不能以“网页版/游戏/有别的退出按钮”为由默认豁免。[Apple 官方快捷键说明](https://support.apple.com/guide/mac-help/keyboard-shortcuts-mchlgtd_kbd01/mac)。Godot 的 `auto_accept_quit=false` 是把退出请求交给应用处理，仍需接 `NOTIFICATION_WM_CLOSE_REQUEST`，不是屏蔽全部退出；直接强制 `SceneTree.quit()` 不会自动替应用完成保存。[Godot 官方退出请求说明](https://docs.godotengine.org/en/stable/tutorials/inputs/handling_quit_requests.html)。

另亲读交付引擎所标 commit `ed1daf0bf` 的官方 macOS delegate：`applicationShouldTerminate` 将正常系统退出转为主窗口 CLOSE_REQUEST，然后由应用决定结束。[固定引擎提交的官方源码，293–302行](https://github.com/godotengine/godot/blob/ed1daf0bf/platform/macos/godot_application_delegate.mm#L293)。这是源码协议核查，不等于本 PM 已追踪运行包的原生事件，也不证明 System Events 按键实际到达此方法。

**实现面（已验证）：** `src/p3_main.gd:127–132` 的 `quit_saved()` 调 save_now，非 halted 才打印 `P3_EXIT` 并退出；通知处理接 CLOSE_REQUEST。`save_now()`（80行）沿既有 advance/checkpoint/retry。P5 页脚按钮接同一 quit_saved（317行），自身 notification 处理前后台主题，没有另写 Meta+Q；project.godot 未配置禁用此快捷键。四固定提交的 p3_main.gd 文本SHA均为 `a5a0b264786e270503d43a051f4c091fd697b2878b4a68f1cacb597e843cd8af`，project.godot亦相同。**没有自写 Meta+Q 分支不构成缺陷证明**，原生 Quit 已有通知路线；不得先叠加重复监听导致重复提交。

**已知正证：** ED2 四段日志实际有 `P3_EXIT` revision359/392/423/501；其中后两段由报告记为系统关窗AXPress。旧Codex351e7fc报告记 Cmd+Q 成功，原始重开日志确有 `P3_EXIT ticks=1903 revision=105`。这些支持保存退出路径可工作，但日志自身不证明哪种按键触发，也不能把关窗成功当 Cmd+Q 已通过。

## 3. 为什么当前不直接判代码缺陷或平台正常

| 版本/来源 | 实际能支持什么 |
| --- | --- |
| 351e7fc：初轮DeepSeek/Codex | DeepSeek记Cmd+Q两次无效、关窗有效；Codex记原生CUA Cmd+Q成功并有退出日志。结果冲突保留，不取任一方作为全部通道结论。 |
| f54e9fd：DeepSeek上一轮 | `research/2026-10-13-playtest-recheck-deepseek.md:54/71` **明确“Cmd+Q本轮未测”**，只引用第1路两次无效。当前未见另一个f54e9fd按次投递/结果闭环，不能独立确认“三代包一致复现”。本轮不是推翻执行者观察，而是收窄其版本支持范围。 |
| 9b67fd8：DeepSeek二轮 | `verification.json.c1_exit_channels.Cmd_Q_via_SystemEvents`记录无效果。helper按目标PID激活/AXRaise，但随后只比前台**应用名**，不是前台PID；helper文本与返回sent本身不证明原生退出请求已到目标。缺Cmd+Q按次时刻/参数/返回值、精确前台PID、保存/结算状态与退出请求配对，不能排除未送达或有原因拒绝。 |
| 9b67fd8：Codex二轮 | 当前未启动，无Cmd+Q、鼠标或关窗产品行为证据；不能作为复现或反证。 |

C2 的 `valid-gate-checks.json` 在本地04:01:00同时记录9b67fd8与7d7278b两个 P4 进程（另有P1），两P4应用名相同；与helper的名核对不足构成确定的取证限制。**Cmd+Q发生时刻未知，不能据此断言是该并发导致、bundle id导致或模型问题。**按代码需进一步区分未收到系统Quit、收到但保存失败/结算状态阻止，以及收到且健康仍未退。

因此产品预期已经裁定；**实际故障归因仍未知，C1-Q暂属观察，不新增已确定缺陷工单/代码返修，也不将其记通过。**可先保留可用的保存并退出/系统关窗入口供测试，但替代入口不豁免Mac标准退出的待验项。

## 4. 最小补证与条件修复判据（供统筹后续安排，非本轮派发）

1. 使用当前指定固定包的新隔离HOME/verification-dir；同一测试目标独占，先核PID、argv、前台PID/窗口与应用菜单“退出”状态。不得操作他方实例或默认档。首例健康、无结算、无模态；记录时间/保存状态。
2. 分开验证原生实际 Cmd+Q、应用菜单Quit、系统关窗、页脚保存并退出。按次保留输入参数/工具结果与前台PID，配对退出请求、保存revision/UTC、`P3_EXIT`和进程消失；不在已退出的CUA对象上再取窗口，避免再次启动。若需临时事件日志，由执行者另在新源/新包中披露，不追改旧证据。
3. 健康态通过：正常请求到达→按既有协议提交成功→正常退出；隔离档checksum正确、重开恢复最后确认进度，无重复经营命令。保存失败分支：保留进程与未保存事件，明确原因/技术详情和重试路径；重试成功后的退出正确。不能开启auto_accept_quit或直接强退绕过存档屏障。
4. 请求未到/工具拒绝：记通道未能测，补真实本机输入；**不修产品**。请求已到但有保存故障：核反馈是否符合既有规范，拒绝退出本身可为预期。健康且请求已到仍未退出：升级 **C1 Mac退出缺陷（中）**，由Claude仅修Mac退出入口/通知转接或已定位的显示反馈，让它复用既有quit_saved；不改模型/经济/schema/存档频率、不换bundle id或引擎、不扩大P1–P4重跑。输入重复/原生通知双到时不得双保存/双业务操作。
5. 如原生入口正常，仅System Events这一路无效，可按输入投递记录归通道限制；关闭只能针对该观察的原因，不冒称所有设备/输入测试通过。是否保留模态期间额外确认依现有退出纪律，不在本轮新增交互规则。

## 5. 二轮发现的有限归并

已追加迭代清单的 **R-09～R-14**，不覆盖旧版本记录，不宣布完整二路闭环。**本次未发现证据充分而尚未归并的新确定代码缺陷。**

- R-09：上述C1-Q及“三代一致”证据纠正，待定位不修。
- R-10：两次长Tab链/Return误触保存并退出，归B7可用性风险；实际日志为干净退出，不能判丢档或按钮自动触发，不预批新增确认框/热键。
- R-11：未损坏超温暂停后仍热损耗，归G-01/A4已知机制正证；实际目视62/63，耐久86/300、温度220、已暂停无散热，随后热坏，图中实际对象是**场地A C1机组#4**，不记成A1格。9b67fd8 `p1_model.gd:191–193` 超温扣耐久不以暂停为豁免。符合原机制，不新增维修/散热改法。普通维修32/33为20币/5秒且恢复运行的有限键盘正证，33实际已296/300，不能写成截图仍300。
- R-12：88秒结果卡/短离线免弹与A7保存时间是旧9b67fd8的补充正证。实际目视25图为88秒、金币/研究0；不关闭A6完整异常矩阵或A7失败/tooltip，更不将旧包观察迁移为7d7278b实测。
- R-13：未测变体与证据污染继续登记：A3储能/正科研flow、A4有散热高温/60边界/G2反例、A5缺钱/全满/tooltip/紧凑价格、A6异常与A7失败；`raw/shots/06-t19.png`串窗图不用作游戏证据，窗口大小880×600不冒称1280×720的150%缩放。
- R-14：C2未启动与两个同名P4并发属于协调/通道事实；准备配置不是执行、不是游戏失败。本轮不清场或续派，交统筹处理后另测。

本 PM 实际目视 ED2 原始 `62-pause-test / 63-seller-nopower / 32-normal-repair-dialog / 33-normal-repaired / 25-offline-card.png` 5图；其余未全看。早期默认档影响未知及真人E2/V6、M项、Windows继续保留。

本次产品结果：退出预期明确，故障证据未闭合；发现去重和最小补证条件落稿。协作结果：未把三代引用当三次实测、未把blocked当失败、未将AI键盘/原始截图变成人工全覆盖；无自行关闭。交付入口为本报告及迭代清单最新有限增补。无需用户重新决定已确认的保存/超温机制。

交付前读回：两份输入报告、两份证据索引与9b67fd8 ZIP共5个摘要未变；迭代清单原文前缀保留。本轮产品HEAD仍d116856，git status仅此前 `.tools` 与两个 probe `.gd.uid` 未跟踪项，未处理无关内容。
