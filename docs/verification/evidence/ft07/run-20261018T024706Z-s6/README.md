# FT-07 S6：差额表、明确再确认、应用与失败文案（D03 / D04 / D05）

- **执行：** Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-18（UTC）。
- **依据：**
  - `docs/FT-07-kickoff-checklist.md` v0.2 @ b697872：§5.2 风险数据；§6.2 状态表及「即时刷新」段；§7.1 最后两条（UI 显示 B / R / net / 预计余额和动态退款旁注；确认签发的 qk 固定）；§8 第 3 项（差额表各列）；§9 D03、D04、D05；§11 L-04、L-09、L-12；§12 S6 行。
  - S2 / S3 的会话接口 `src/formal/session/session.gd`：`layout_quote`、`layout_issue_nonce`、`layout_apply`、`layout_drop_nonce`、`retry`（本批未改）。
  - S5 的布局弹框 `src/formal/ui/layout_dialog.gd`（c392354）。
  - 统筹指令：S5 收到，继续 S6 及后续批次，每批小批提交，附证据。
- **性质：** 执行者自测证据，不是验收结论。不自验收、不合入、不关任务。
- **快照：** c3923543bfbe01a26c025aad163e1067b79f8a17（S5），叠加本批 4 个文件，只有叠加 v1（§4）。
- **结论：**

  | 项 | 结果 |
  |---|---|
  | UI runner `ft07ui-v1` | **394/0 PASS**：准备 2、D01 50、D01 READ_ONLY 14、D01 BANKRUPT 15、D02 44、D03 28、D03 COINS_SHORT 21、D04 28、D05 窗口适配 191、阶段完整性 1 |
  | 受影响回归（同一快照） | ft07b 720/0、ft07s 266/0、ft07 205/0（A01 参考用例 v1）、ft04s 176/0、ft03m 397/0（只有声明过的一行 stderr）、ft05 2629/0、m1 754/0、m1fb 71/0、ft04m 258/0（1 分钟负载降到 20 以下后才启动，§4.4），均 PASS。**ft03ui 199/1**：与 S5 相同的既有失败，驱动预先声明；`reg-ft03ui-base` 把 4 个叠加文件都换回 HEAD 版，失败列表相同（§4.3） |
  | 反例对照：25 个故意改错的 layout_dialog.gd / formal_main.gd | **25/25 被检出**（S5 的 12 个在 S6 叠加上重跑，S6 新增 13 个，§3） |
  | 隔离与完整性 | 进程门禁记录共 78 份（prepare、cases 各 1 份，38 次引擎运行前后各 1 份），全部为零实例。38 次运行的默认根元数据前后相同，快照输入不变。HOME canary 的读、写都被拒绝 |
  | 产品代码 | `src/formal/ui/layout_dialog.gd` +428 / −15（680 → 1093 行）；`src/formal/ui/reasons.gd` +42（风险和 ID 文字）；`src/formal/formal_main.gd` +1 / −1（只改布局按钮的 tooltip）。session / model / save 未改 |
  | **待统筹裁定** | §1 出入第 1–15 条。重点：第 4 条（变化说明在主面板，新摘要里没有重复）、第 5 条（没有收据列表，D01「查已有收据仍只读可达」）、第 6 条（储能风险不显示实际库存量）、第 7 条（状态条仍无设备级告警，S5 第 4 条未裁定）、第 12 条（S6 解锁条件「S2–S5 与 U-05 已采用」的采用记录仍未找到） |

## 1. 本批范围

**`src/formal/ui/layout_dialog.gd`：差额表、两步应用、缺钱保留确认、pending 与收据。**

- **右栏分两部分。**
  - 固定部分（不滚动）：合计（`DiffTotals`）、「应用到游戏…」按钮、应用消息（`ApplyMsg`，没有消息时隐藏，不占行）。
  - 滚动部分（`DraftSideScroll`）：设备信息、移除按钮、差额表、图纸栏。1280×720@150 % 时右栏放不下全部内容，所以只让这部分滚动，合计和应用按钮始终可见。
- **差额表（§8 第 3 项、§5.2）。** 内容是 `Session.layout_quote(fid, items)`，即草稿在当前已发布世界上的报价：
  - 首行「合计：出售 a · 移动 b · 购买 c · 保留 d」。
  - 逐行：操作、真实 ID（新设备写「新设备」）、种类和名称、等级；发电机另写状况（正常 / 寿命耗尽 / 热损坏）和维修类别（普通维修中 / 热修中）；保留写位置，移动写「源 → 目标」，购买写目标和采购价，出售写位置和退款。健康发电机的退款后注「（按执行时寿命）」。
  - 然后是「问题：…」（结构 / 资格问题）和「风险：…」。风险按 §5.2 的六种代码写成中文，附受影响 ID（`Reasons.risk`）。
- **合计（§7.1）。** 「购买 B · 退款 R」，「净额」（负值写成「净收入」），「余额 → 预计」或「余额：金币不足，还差 x C」，再加旁注「退款按执行时寿命结算；当前预览，实际经营继续」。不能应用时多一行「不能应用：原因」。
- **报价时机（§6.2）。** 只在已发布世界换了一个新字典（每个在线秒、每次提交）或草稿重建时重新报价，刷新和帧都不报价（出入第 1 条）。
- **两步应用（D03）。**
  1. 「应用到游戏…」打开确认摘要。摘要冻结当时的报价及其 `quote_key`，此时不签发。之后世界变化只更新背后的差额表，摘要和它携带的 key 不变。
  2. 「确认应用」用摘要自己的 key：先 `layout_issue_nonce`，再 `layout_apply`。若确认前报价已变，签发或应用返回 NEEDS_RECONFIRM，不执行，旧的点击不会套用新 key。
  - 确认框关闭后再按「确认应用」不起作用，`applying` 也挡住重入，所以双击只应用一次。
  - 成功：应用消息「已应用到游戏并保存（第 n 代）；回执见差额表上方」，差额表上方显示回执（t、场地、出售 / 移动 / 新建的 ID、净额）。草稿按新的当前布局重新初始化。
  - NEEDS_RECONFIRM：应用消息写原因；差额表上方列出「与你确认的报价相比：」B / R / 净额的变化和「现在：… / 原来：…」的行差别。草稿保留，可以重新打开摘要确认。
- **缺钱（§6.2「缺钱」行）。** 报价只差金币（COINS_SHORT）时，应用按钮仍可用，摘要写明「确认后不会执行，这次确认会保留；收入到账后可再次确认，不会自动执行」。
  - 确认后：不执行，nonce 留在 I（`held`），按钮变为「再次确认应用…」。
  - 再次确认时，若新摘要的 key 与保留的相同且 nonce 仍在 I，就用这个 nonce；仍然缺钱则继续保留，不签第二个。key 变了则放弃旧的，按新摘要签发。
  - 以下情况放弃保留的确认（`layout_drop_nonce`）：再次确认框上的「返回」或 Esc、草稿编辑（建造 / 移动 / 移除）、载入图纸、关闭视图、离开 READY 时的确认。Session 自己结束它时（只读、破产、模型故障、新轮），应用消息写「保留的确认已结束（原因），未执行」。
  - 没有任何路径会自动执行。
- **游戏保存失败（§6.2「世界应用保存失败 / 存在 pending」行，D04）。**
  - `layout_apply` 返回 SAVE_FAILED 且 Session 留下这笔 pending 时：应用消息「游戏未保存：布局交易未应用；重试保存会保存本次交易，关闭视图不会撤销它」。状态条写「未应用：保存失败；重试将保存本次交易。」加存储给出的原因，以及「请重试保存，或关闭视图（待保存交易仍保留，不会撤销）」。
  - 编辑、图纸保存和应用都锁住；关闭按钮为「关闭视图（待保存交易仍保留）」；Esc 和关闭都不撤销 pending（Session 也拒绝撤销，PENDING_TXN）。
  - 重新打开视图时，应用消息为「游戏未保存：上次的布局交易等待重试保存；关闭视图不会撤销它」。
  - pending 消失后，用 nonce 在世界日志中找回执：找到就显示「重试成功：布局交易已应用并保存」和回执，随后的 RECOVERING 不清除它；找不到就显示「布局交易没有保存，未应用」。
- **图纸保存失败** 只写在图纸栏（`bp_msg`），不碰应用消息和游戏状态，与游戏保存失败分开。
- **非 READY 时（D04「明确下一步」）。** 应用按钮禁用，合计的「不能应用：」写下一步：

  | 状态 | 文字 |
  |---|---|
  | HALTED（无 pending） | 保存故障中，请先重试保存 |
  | HALTED（有 pending） | 交易待重试保存 |
  | RECOVERING | 正在补算，完成后可以应用 |
  | READ_ONLY | 只读，关闭视图后可在主界面接管 |
  | BANKRUPT | 已破产，关闭视图后可确认开始新一轮 |

  READY 时的其他原因：草稿无法报价；先解决差额表里列出的问题；其他资金原因；草稿与当前布局相同，无需应用。

**`src/formal/ui/reasons.gd`（+42）。** 新增 `risk(r)`：§5.2 的 STOCK_LOSS、UPGRADE_LOSS、REPAIR_LOSS、CHAIN_BREAK、RESEARCH_STOP、COOLING_CHANGE 各一句中文，附受影响 ID；新增 `ids_text(ids)`、`CHAIN_TEXT`、`REPAIR_TEXT`。其余函数未改。

**`src/formal/formal_main.gd`（+1 / −1）。** 布局按钮的 tooltip 改为「在草稿里规划本场布局、保存图纸；草稿是预览，查看差额并确认后才应用到游戏，游戏照常经营」。S5 的挂载、转发和按键路由不变。

**与检查单的出入，请统筹裁定（实现已按下列方式做）：**
1. **报价按「新的已发布世界」更新。**
   - §6.2：「报价只在相关已发布世界 / 草稿变化时更新，不每帧全量计算」。实现以已发布世界的字典身份判断（`is_same`），Session 每个在线秒和每次提交都换新字典，所以 READY 时大约每个在线秒报价一次，不区分这次变化是否涉及本场。
   - D03 测了：无变化的刷新和帧不报价，一个在线秒恰好一次，选中设备不报价，一次草稿编辑恰好一次。
   - 若「相关」要求只在本场变化时更新，需要再比较世界内容，代价接近一次报价。请确认现口径。
2. **签发在「确认应用」时。** 打开摘要不签发，确认时签发并立即应用，所以 I 只在缺钱保留时才留下来。这是按 §6.2「只有玩家确认动作签发新 I」理解的。请确认。
3. **缺钱保留确认的结束条件。**
   - 缺钱时应用按钮不禁用：玩家确认一次才产生保留的 I，之后用「再次确认应用…」。
   - 再次确认框上的「返回」和 Esc 会放弃保留的 I（当作取消）。也可以改成只关框、保留 I。
   - 编辑、载入、关闭视图都放弃它（§6.2「取消 / 关闭……清未提交 I」）。
   - 请确认「返回」的口径。
4. **NEEDS_RECONFIRM 的变化说明在主面板，新摘要里没有重复。**
   - §6.2：「新摘要显式说明变化」。实现在旧摘要确认失败后，把变化列在差额表上方。玩家再点「应用到游戏…」看到的是完整的新报价，但新摘要本身没有再列一遍变化。
   - 变化只比较金额和逐行文字。文字相同时（例如只有状况或退款依据变了，而行文字没变）只写「设备状态或退款依据已变化」。
   - 若要求新摘要里也列变化，改动很小（打开摘要时带上这几行）。请裁定。
5. **收据只显示本次视图中最近的一笔，没有收据列表。**
   - 应用成功或重试提交后，回执显示在差额表上方，直到下一次应用、编辑结果覆盖或关闭视图。关闭再打开后不再显示（仍在世界日志中）。
   - D01 写「非 ready 立即禁签发 / 新应用，查已有收据仍只读可达」，§6.2 READ_ONLY 等行写「已可信 L 仍可读」。本批没有浏览世界日志（最多 32 笔）的界面。
   - 请裁定是否需要，以及放在哪一批（可以与 S8 的「新轮保留图纸、旧收据可查」一起做）。
6. **储能出售风险只写零 / 非零，不写实际库存量。**
   - §7.1：「卖出 S 库存只含零 / 非零，实际库存量最新显示并在执行时丢弃」。qk 只含零 / 非零，这一点已按做。
   - 风险文字是「现有库存会随出售清空（数量以执行时为准）」，没有显示当前库存量。若「最新显示」指要在差额表里显示当前数量，需要补。请裁定。
7. **状态条仍没有设备级告警（S5 出入第 4 条，尚未裁定）。**
   - 差额表的保留 / 出售行写出了每台发电机的状况（寿命耗尽 / 热损坏）和维修类别，所以本场设备的损坏和维修在弹框里可读。
   - 本场暂停发电、缺链、超温这些实时状态仍看不到。
   - 请一并裁定。
8. **D05 窗口适配：全部组合都跑，没有抽样。**
   - 检查单允许按最窄 / 最大 / 边界抽样。本批把 1280×720、1920×1080 × UI 100 / 125 / 150 % × 草稿地图 75 / 100 / 125 / 150 % 的 24 种组合都跑了，状态是最长的「HALTED、有 pending」。READY 的两种状态（干净、三笔出售）只跑 6 种窗口 / UI 组合，因为地图缩放不改变右栏（24 组的高度记录证实了这一点）。
   - 最窄的 1280×720@150 % HALTED pending：右栏 525 px，其中合计 225、应用按钮 43、应用消息 111，滚动部分 134 px（`metrics.side_heights_*`）。滚动部分不小于 60 px 是本批自定的门槛。
   - 最长的文字：三笔出售带风险时差额表 344 字、确认摘要 467 字。金额是这份存档里的真实值（三四位数），没有用最长的金额串。标签都按任意位置换行，但最长金额串下的版面没有测。
   - 「按钮可达」测的是：所有固定控件都在窗口内，每个滚动控件都能滚到完全可见，确认框的按钮在窗口内。没有测 Tab 焦点遍历。
   - S5 出入第 5 条（1280×720@125 / 150 % 打开时 C3 在视图外）不变；24 组都检查了平移后每台设备可达。
9. **游戏保存失败的文字分工。**
   - 存储的原因写在状态条（重试时随之更新），应用消息不再重复；有 pending 时「不能应用」的原因缩短为「交易待重试保存」，完整的下一步写在状态条。
   - 这是为了让 1280×720@150 % 时滚动部分不小于 60 px（§2 的最后一段）。D04 检查状态条含存储原因（含「写入失败」）。
10. **世界保存失败留下的 `.pending`。**
    - 写故障下应用，存储留下 `world-2.json.pending`。这是 FT-03 世界存储原有的行为（与 S5 第 9 条的图纸 pending 同理），不是本批引入的。
    - D04 只比较已提交的代（去掉 `.pending`），完整文件列表记在 `metrics.d04_world_files_after_failed_save`：`['world-1.json', 'world-2.json.pending']`。重试成功后残留是否清除，本批没有检查。
11. **UI 层没有测试的分支。** 以下代码已写，runner 没有走到：
    - 差额表有问题（未购地、缺科技）时的「先解决差额表里列出的问题」；报价失败时的「草稿无法报价」；COINS_SHORT 以外的资金原因；
    - 应用返回 `replayed` 时的文字；
    - Session 结束保留的确认（只读、破产、新轮）时的文字；
    - pending 没有提交就消失（例如接管重载）时的「布局交易没有保存，未应用」；
    - 视图关闭期间从主场景停机条重试，之后再打开视图时显示回执（代码路径是打开时的 `refresh_status` → `_check_pending`）；
    - 签发成功后 `layout_apply` 才返回 NEEDS_RECONFIRM（同一调用中不会发生）；
    - 风险文字只断言了「科研停止」一种。D05 的三笔出售还带出别的风险，只检查出现了「风险：」和版面。各风险的数据由 ft07（S1b）的模型 runner 覆盖。
12. **采用记录仍未找到（同 S2 第 10 条、S3 第 11 条、S4 第 16 条、S5 第 11 条）。**
    - §12 中 S6 的解锁条件是「S2–S5 与 U-05 已采用」。§7.1 末段写明：U-05 的版本由统筹采用之前，旧规则仍是生效源。
    - 本批的动态退款旁注和「按执行时寿命」都依赖 U-05。没有找到采用记录，本批依据「继续 S6」的指令和 v0.2 基线实现。请统筹确认，并决定记录是否需要补写、由谁补写。
13. **ft03ui 的既有失败（S5 出入第 12 条）仍待指示。** 本批没有改 `tests/formal/ft03_ui_runner.gd`，失败项与 S5 相同（§4.3）。
14. **合成输入（R-18）。** 同 S5 第 13 条：SubViewport 合成事件、注入时钟、固定会话时钟；窗口矩阵是 SubViewport 尺寸加 UI 缩放，没有截图。真实鼠标和窗口留给 S9 / F 组。
15. **reg-ft04m 按负载门槛运行（§4.4，同 S4 第 14 条、S5 第 14 条）。** reg-ft05 结束后负载在 40 以上，批处理脚本等 1 分钟负载降到 20 以下再启动。只跑了这一次，258 / 0 PASS。驱动、快照和参数都没有改。

**S5 出入第 1 条在本批落实的部分：** 关闭按钮的「关闭视图（待保存交易仍保留）」和 halted 时的「未应用：保存失败；重试将保存本次交易」两段文字，S5 写入但无法测试，本批由 D04 测到；签发、应用和回执已接入。

**不在本批：**
- S7：草稿的格光标、拖动加固、缩放 / 焦点。
- S8：A03 pending、新轮保留图纸。
- 真实窗口、真实鼠标和截图（S9）。
- 第 5 条的收据列表、第 6 条的库存量、第 7 条的设备级告警，等裁定。

## 2. runner `tests/formal/ft07_ui_runner.gd`（+419 / −32，703 → 1090 行，394 项）

**参数和做法与 S5 相同**（`++ --scratch=<绝对路径> --out=<绝对路径>`；真实 formal_main 场景挂在 SubViewport 里；会话时钟固定；合成输入；只写 scratch 和 `--out`）。存档由 `tests/formal/ft03_make_save.gd` 的 `layout` 预设写出，每个阶段一份。真实 ID：C1 #2、R1 #8。

**锁定检查（8 项，S5 为 6 项）。** 在 S5 的 6 项之外加 2 项：
7. 应用按钮禁用，合计的「不能应用：」写出该状态的下一步（§1 的表）；
8. 直接调用应用入口不打开确认框，也不签发。

用于 HALTED、RECOVERING、READ_ONLY、BANKRUPT 和「HALTED pending」五处。

| 组 | 项数 | 内容 |
|---|---|---|
| 准备 | 2 | catalog 加载；scratch 为绝对路径 |
| D01 | 50 | S5 的 46 项，HALTED 和 RECOVERING 的锁定检查各多 2 项 |
| D01 READ_ONLY | 14 | S5 的 12 项，锁定检查多 2 项 |
| D01 BANKRUPT | 15 | S5 的 13 项，锁定检查多 2 项 |
| D02 | 44 | 与 S5 相同 |
| D03 | 28 | **干净草稿 3。** 差额表全是保留（合计 0 / 0 / 0 / 8），应用关闭，原因「无需应用」；合计「购买 B 0 C · 退款 R 0 C / 净额 0 C / 余额 980 C → 预计 980 C」加旁注；没有应用消息时这一行隐藏。**报价时机 4。** 3 次刷新加帧不报价；一个在线秒恰好一次；单击选中 R1（槽位 7）不报价；Delete 删掉 R1 恰好一次。**差额表 4。** R > 0、B = 0、净额为 −R；合计写「净收入」和「余额 → 预计」；差额表「合计：出售 1 · 移动 0 · 购买 0 · 保留 7」、出售行「出售 #8 R1 … H6 r0 · 退款 x C」和风险「科研停止：研究设备 #8 全部移除」；应用可用。**冻结摘要 4。** 打开摘要，标题和按钮正确，I 为空；摘要含先确认的说明、金额、旁注、合计、出售行和风险；一个在线秒后摘要不变；世界中 C1 #2 由真实命令移到 J10 后，背后的差额表换了新 key，摘要不变。**NEEDS_RECONFIRM 3。** 确认旧摘要：不执行，日志和世界不变，I 为空，仍 READY；应用消息写原因，差额表上方写「与你确认的报价相比」及「现在：移动 #2 C1」「原来：保留 #2 C1」；R1 仍在世界中，草稿保留，应用可用。**新确认与双击 6。** 新摘要携带新 key，列出把 C1 移回 D4；连按两次「确认应用」只记一笔日志；应用的是所确认的 key（R1 出售、C1 回到 D4、已保存）；应用消息带代号，差额表上方是回执「出售 #8；移动 #2；净额 −x C」；草稿重新初始化，无需应用；I 为空。**关闭 1。** 视图隐藏，日志仍是 1 笔。加上预设存档、存档就绪各 1 项 |
| D03 COINS_SHORT | 21 | **准备 2。** 存档就绪；草稿中加 3 台 G1（3 × 360 C）超出余额。**合计 1。** 「购买 B 1080 C · 退款 R 0 C / 净额 1080 C（支出）/ 余额 x C：金币不足，还差 y C」，应用仍可用。**确认 3。** 摘要写明不会执行、会保留、不会自动执行；确认后不执行，I 恰好是这个 nonce，按钮变为「再次确认应用…」；应用消息原文。**结束条件 7。** 再次确认框能打开；「返回」放弃保留的 I，并有消息；Esc 同样，弹框仍在，且新 nonce 与前一个不同；草稿编辑放弃它，并有消息；关闭视图放弃它。**缺钱时再确认 1。** 用同一个 nonce，仍保留，不签第二个。**收入到账 6。** 在线收入 84 秒后够钱（`metrics.coins_short_ticks_to_funded`）；够钱后再跑 10 秒，没有自动执行，I 仍是那个 nonce；合计变为「余额 → 预计」；新摘要有预计余额、没有缺钱提示；明确再次确认后，用保留的 nonce 执行；3 台 G1 建成，显示回执「新建 #9、#10、#11」。加上预设存档 1 项 |
| D04 | 28 | **准备 2。** 存档就绪；草稿删掉 R1，应用可用。**图纸保存失败 1。** 只在图纸栏提示，应用消息为空，游戏照常，应用仍可用。**游戏保存失败 5。** 写故障下应用：HALTED，留下 pending，`pending_nonce` 相同；应用消息原文、可见，图纸栏不变；世界、已提交的代和日志都不变（§1 第 10 条）；状态条含「未应用：保存失败；重试将保存本次交易。」、存储原因（含「写入失败」）和「关闭视图（待保存交易仍保留，不会撤销）」；关闭按钮警示、重试按钮可见。**锁定 10。** 锁定检查 8 项；Esc 和锁定路径之后 pending 不变；Session 拒绝撤销（PENDING_TXN）。**关闭与重开 2。** 关闭后 pending 仍在、仍 HALTED；重开时应用消息写「上次的布局交易等待重试保存」，编辑和应用锁住。**重试 7。** 故障未除时重试，仍 HALTED、仍 pending、没有提交；除去故障后重试，提交这笔（日志中有它的 nonce，R1 已出售）；随后进入 RECOVERING；补算期间显示「重试成功」和回执；草稿重新初始化；补算完成后仍显示回执，没有 pending，关闭按钮为「关闭」；日志恰好 1 笔。加上预设存档 1 项 |
| D05 窗口适配 | 191 | 1280×720、1920×1080 × UI 100 / 125 / 150 %，每档 31 项：存档就绪；草稿视图不小于 200×200；READY 干净、三笔出售两种状态各 3 项（`fit_check`：固定控件都在窗口内；滚动部分不小于 60 px；每个滚动控件都能完全滚入视图，横向不被截断）；三笔出售的准备 1 项；确认摘要及其按钮在窗口内 1 项；HALTED pending 的准备 1 项；草稿地图 75 / 100 / 125 / 150 % 各 5 项（缩放到位、`fit_check` 3 项、平移后每台设备可达）。另有 4 档检查「打开时全部在视图内」（同 S5）。加上预设存档 1 项 |
| 阶段完整性 | 1 | 8 个阶段都跑到末尾 |

**prepare 之前对代码和 runner 的修改。** 正式运行前，在工作树上试跑过 runner（不在本目录，不是证据），暴露了两处问题：
- **D04 的「没有提交」失败。** 写故障留下 `world-2.json.pending`，runner 原来比较全部文件。改为只比较已提交的代，并把完整列表记进 `metrics`（§1 第 10 条）。
- **D05 在 1280×720@150 % HALTED pending 时，滚动部分只有 58 px，低于 60 px。** 原因是固定部分的文字太长。代码做了三处修改：有 pending 时「不能应用」的原因缩短为「交易待重试保存」；应用消息不再重复存储原因（状态条已有）；没有应用消息时隐藏这一行。修改后为 134 px。runner 相应做了三处修改：D04 改为检查状态条含存储原因；D03 加「没有应用消息时这一行隐藏」；`fit_check` 把各部分高度记进 `metrics`。

修改后 runner 为 394 项。本目录的所有运行都用修改后的版本。

## 3. 反例对照（`mutant <name>`）

**做法与 S5 相同。**
- 每个反例只对当前叠加的 layout_dialog.gd 或 formal_main.gd 做一处文本替换。
- 替换锚点在文件中只出现一次。`anchors` 模式在任何引擎运行前核对了全部 25 个锚点；每个反例运行时，在创建任何目录之前再核对一次。
- 改后的文件保存在 `drivers/mutants/<文件名>-<反例名>.gd`，替换的原文和新文记录在 `mutant-*-mutation.json`。
- 默认运行 UI runner（ft07ui）。
- 通过条件：runner 退出 1，failures > 0，没有解析错误或脚本错误。
- 运行后恢复叠加副本，再核对完整性，结果都是 unchanged。25 个反例的 stderr 都为空。
- S5 的 12 个反例锚点在 S6 叠加上仍各出现一次，原样重跑；失败项数比 S5 多，是因为 runner 加了 S6 的阶段，连带失败也更多。

所有反例都只在叠加 v1 上跑过一次，没有重跑。

| 反例 | 文件 | 改动 | 失败项 / 检查项 | 代表性失败项 |
|---|---|---|---|---|
| l1-edit-outside-ready | ld | `can_edit` 不看状态 | 17 / 394 | HALTED 时建造模式应立即结束；HALTED 下菜单、保存、名称、移除应禁用；建造模式应被拒 |
| l2-build-kept-on-halt | ld | 状态变化时不关确认框、不结束输入 | 2 / 394 | HALTED 时建造模式应立即结束；建造模式应被拒 |
| l3-esc-closes | ld | 确认框未开时 Esc 关闭弹框 | 5 / 394 | 没有焦点控件时 Esc 不应关弹框；之后连带失败 |
| l4-initial-not-normalised | ld | 初值不规范化 | 13 / 394 | 草稿初值应为规范化的当前布局；t=3 时草稿不变；草稿经故障和重试不变 |
| l5-load-no-confirm | ld | 有未保存编辑时载入不确认 | 2 / 394 | 载入前应先确认；Esc 只关确认框，草稿保留 |
| l6-load-keeps-dirty | ld | 载入后仍标为未保存 | 1 / 394 | 确认后图纸载入草稿，未应用 |
| l7-failed-save-clears-dirty | ld | 保存失败也清掉未保存标记 | 2 / 394 | 保存失败应提示未保存、草稿保留；关闭按钮应写明丢弃 |
| l8-close-autosaves | ld | 关闭时把未保存的草稿存成图纸 | 1 / 394 | 纯取消后图纸文件应不变 |
| l9-move-unchecked | ld | 草稿移动不检查合法性 | 19 / 394 | 拖到 N1 上应不变并提示原因；R 旋转的预览和结果；后续连带失败 |
| l10-build-unchecked | ld | 草稿建造不检查合法性 | 5 / 394 | 已占用的格上放置应被拒；单击应选中新的 C1；Delete 应移除它 |
| f1-no-status-on-refresh | fm | `_refresh` 末尾不调用 `refresh_status` | 13 / 394 | t 不变时弹框状态应在同一帧改变；HALTED 时应显示重试和停机条；建造模式应立即结束 |
| f2-keys-not-routed | fm | 弹框开着时不把按键交给弹框 | 38 / 394 | Delete 应从草稿移除。D03 / D04 也用 Delete 删 R1，所以连带失败很多 |
| a1-auto-apply-when-funded | ld | 保留确认后，够钱时在 `refresh_status` 中自动执行 | 3 / 394 | 够钱后再跑 10 秒应没有自动执行、I 仍保留；之后的合计和再确认摘要（连带） |
| a2-close-forgets-pending | ld | 关闭视图时清掉 `pending_nonce` | 5 / 394 | 重开时应写「等待重试保存」；故障未除的重试中 `pending_nonce` 应不变；补算期间应显示回执 |
| a3-edit-keeps-held | ld | 草稿编辑不放弃保留的确认 | 2 / 394 | 草稿编辑应放弃保留的确认；消息 |
| a4-confirm-live-quote | ld | 确认时用实时报价，不用冻结的摘要 | 5 / 394 | 确认旧摘要应为 NEEDS_RECONFIRM、不执行；应写原因和变化；R1 应仍在世界中 |
| a5-quote-every-refresh | ld | 去掉「世界未换就不报价」 | 4 / 394 | 无变化的刷新不应报价；一个在线秒应恰好一次；选中不应报价 |
| a6-no-next-step | ld | 非 READY 的原因一律写「当前不能应用」 | 4 / 394 | HALTED、RECOVERING、READ_ONLY、BANKRUPT 的「不能应用」应写下一步 |
| a7-retry-no-receipt | ld | 重试提交后不显示回执 | 2 / 394 | 补算期间和补算后都应显示回执 |
| a8-short-drops-confirmation | ld | 缺钱时放弃 nonce，不保留 | 9 / 394 | 确认后 I 应保留这个 nonce；之后「返回」、Esc 等各步连带失败 |
| a9-reconfirm-new-nonce | ld | 再次确认从不使用保留的 nonce | 3 / 394 | 缺钱时再确认应用同一个 nonce、不签第二个；够钱后应用保留的 nonce 执行 |
| a10-back-keeps-held | ld | 「返回」/ Esc 不放弃保留的确认 | 3 / 394 | 「返回」后 I 应为空；消息；Esc 同样 |
| a11-empty-msg-shown | ld | 应用消息为空时仍显示这一行 | 1 / 394 | 没有应用消息时这一行应隐藏 |
| a12-no-receipt | ld | 应用成功后不显示回执 | 2 / 394 | D03 应用消息和回执；COINS_SHORT 建成后的回执 |
| a13-reconfirm-no-changes | ld | NEEDS_RECONFIRM 时不列变化 | 1 / 394 | 应写原因和变化（「现在：… / 原来：…」） |

（ld = layout_dialog.gd，fm = formal_main.gd。）

## 4. 运行清单

### 4.1 输入

- 快照 `source/` 取自 HEAD c392354 的已跟踪文件，范围与 S5 相同（`project.godot`、`formal_main.tscn`、`src/formal`、`content`、`assets/formal`、`tests/formal`），共 492 个文件，清单见 `fixed-input.json`。
- 只叠加下面 4 个文件，4 个都在 HEAD 中已跟踪，本批没有新文件。其余 76 个 `src/formal` / `tests/formal` / `content` 已跟踪文件逐字节等于 HEAD（准备时断言）。
- 叠加副本在 `drivers/under-test-v1/`。只有 v1 这一版，没有 reoverlay。

| 文件 | HEAD sha256 | 叠加 v1 sha256 |
|---|---|---|
| `src/formal/ui/layout_dialog.gd` | `a98e9582839406c3…` | `375ade05e2b30eec…` |
| `src/formal/ui/reasons.gd` | `4044ebd7a04bd6ea…` | `62dcc7cf13228605…` |
| `src/formal/formal_main.gd` | `3ed53c32e94be98f…` | `505a1361f9534c95…` |
| `tests/formal/ft07_ui_runner.gd` | `15ebba6f8b1325bd…` | `7c8d6e55654baacd…` |

完整 sha 见 `fixed-input.json` 和各 `*-argv.json` 的 `overlay_sha256`。HEAD 列等于 S5 证据中的叠加 v1（S5 已提交）。

- **纹理缓存。** prepare 按 `*.svg.import` 和 `*.png.import` 绑定了 205 项（SVG 203、PNG 2），都按 `.md5` 的 `source_md5` 与快照中的源文件核对，都取自工作树的 `.godot/imported`。见 `import-cache-binding.json`。
- **A01 参考用例。** `a01-cases-v1.json` sha `e50308151c488107…`（refund 3550、funding 3678、sum 212），与 S3–S5 相同。

### 4.2 结果

所有 38 个标签都用同一份驱动 `c02acaaa…`（§4.5）。

| 标签 | runner | 结果 | 检查 / 失败 | 用时 s |
|---|---|---|---|---|
| parse-ft07ui | ft07_ui_runner `--check-only` | PASS | — | 0.7 |
| ft07ui-v1 | ft07_ui_runner | PASS | 394 / 0 | 7.9 |
| 25 个反例 | ft07_ui_runner | 全部 DETECTED | 见 §3 | 每个约 8–9 |
| reg-ft03ui-base | ft03_ui_runner，4 个叠加文件为 HEAD 版（`base` 模式） | PASS（只有声明过的既有失败） | 199 / 1 | 3.1 |
| reg-ft03ui | ft03_ui_runner | PASS（只有声明过的既有失败） | 199 / 1 | 2.5 |
| reg-ft07b | ft07_store_runner | PASS | 720 / 0 | 3.9 |
| reg-ft07s | ft07_session_runner | PASS | 266 / 0 | 1.8 |
| reg-ft07 | ft07_model_runner（`--cases=a01-cases-v1.json`） | PASS | 205 / 0 | 1.7 |
| reg-ft04s | ft04_session_runner | PASS | 176 / 0 | 11.8 |
| reg-ft03m | ft03_model_runner | PASS | 397 / 0 | 14.4 |
| reg-m1 | m1_runner | PASS | 754 / 0 | 4.8 |
| reg-m1fb | m1_feedback_runner | PASS | 71 / 0 | 2.3 |
| reg-ft05 | ft05_runner | PASS | 2629 / 0 | 84.1 |
| reg-ft04m | ft04_model_runner | PASS | 258 / 0 | 16.5 |

- reg-ft03m 的 stderr 有一行预先声明的允许错误：`ERROR: Parse JSON failed. Error at line 0: Expected 'true', 'false', or 'null', got 'not'`，来自 t09 故意喂入的非 JSON 存档，与 S3–S5 的声明相同。驱动只对 ft03m 放行这一行。
- 其余标签的 stderr 都为空。
- 回归范围与 S5 相同：本批改了 reasons.gd（FT-03 / FT-04 / M1 / FT-05 界面都用它）和 formal_main.gd；FT-07 S1–S4 的 runner 与新代码同在一个快照里，一并再跑。S9 仍按检查单在最终版本上做一次。

### 4.3 ft03ui 的既有失败与 `base` 模式

- **失败项。** 「FT-04 R2 UI catch-up done: ready, t=203, report notice」，与 S5 §4.3 相同：`tests/formal/ft03_ui_runner.gd` 期望的 notice 文字早于 6a6f80c（M1），其余 198 项都通过。
- **预先声明。** 驱动的 `KNOWN_FAIL` 与 S5 相同，只对 ft03ui 有效，失败列表必须恰好等于声明的那一项。
- **`base` 模式。** 本批 4 个叠加文件在 HEAD 中都已跟踪，所以运行期间 4 个都换回 c392354 的字节，运行后恢复叠加副本，再核对完整性。`reg-ft03ui-base-base.json` 记录了每个文件换回的 sha 和恢复用的叠加副本。
  - `reg-ft03ui-base`（HEAD 版）：199 / 1，失败的是同一项。
  - `reg-ft03ui`（S6 版）：199 / 1，失败的是同一项。
- **没有修改。** `ft03_ui_runner.gd` 不在本批范围，见出入第 13 条。

### 4.4 reg-ft04m 与负载门槛

- **为什么要等。** M-17 检查稠密世界（6 个场、174 台设备）每步平均不超过 4 ms，是计时项，受主机负载影响（S4 第 14 条）。本批 reg-ft05 结束后，1 分钟负载为 42.79。
- **怎么等。**
  - 门槛与 S4、S5 相同：1 分钟负载 < 20，启动前定好。
  - 批处理脚本从 02:55:48 UTC 起每 30 s 读一次 `vm.loadavg`，共读 7 次。负载从 42.79 降到 17.96（02:58:48 UTC）后，启动 reg-ft04m。
  - 等待日志原样复制为 `ft04m-load-wait.log`，末行是脚本对结果的摘要。
- **结果。**
  - 258 / 0 PASS，用时 16.5 s，stderr 为空。
  - M-17 为 1816.4 µs/步，自举阶段为 102.0 µs/步，见 `reg-ft04m/result.json` 的 `timing`。S5 为 1718.5 µs/步。
- **门禁记录的负载（1 / 5 / 15 分钟）。**
  - 运行前 17.96 / 26.59 / 24.59，见 `reg-ft04m-process-gate.json`；
  - 运行后 18.43 / 26.30 / 24.52，见 `after-reg-ft04m-process-gate.json`。
- **没有改动。** 驱动、快照和参数与其他标签相同。只跑了这一次，没有重跑，也没有换标签。

### 4.5 驱动版本

- `drivers/ft07_run.py` 只有一版：`c02acaaa481ded322ba21b7542ed46ee94fd941bb82450e309ca2e83beb40649`。
  - 写于 prepare 之前（02:47:26 UTC），之后没有修改。
  - 38 个 `*-argv.json` 的 `wrapper_sha256` 都是这个值。
- 它由 S5 的驱动 `1e0a12dd…` 改来，差别如下：
  - 文件头说明换成 S6；快照提交为 c392354。
  - `OVERLAYS` 换成本批的 4 个文件（加 `reasons.gd`）；`NEW` 为空。
  - `base` 模式换回全部 4 个叠加文件（S5 只换 formal_main.gd，两个新文件留在快照里）。
  - `MUTANTS` 为 S5 的 12 个加 S6 的 13 个。
  - `KNOWN_FAIL` 的注释更新；canary 文字改为 S6。
  - 签发、运行、门禁、比较和判定的其余逻辑没有变化。
- `drivers/launch_guard.py` 的 sha 为 `9c969b4d…`，与 S3–S5 相同，取自 3dc7983，未改。

## 5. 隔离与完整性

- **沙箱。** 每次引擎运行都经 `sandbox-exec -f home-and-default-protection.sb`，规则说明见 `isolation.json`：
  - 子进程不能读写 HOME，只有两个例外：本运行目录，以及只读的固定引擎 app。
  - 快照内只有 `.godot` 可写。
  - 两个默认存档根（`EnergyFactoryFormalF1`、`EnergyFactoryP4`）不可写。
- **HOME canary。** 自有标记文件 `../run-20261018T024706Z-s6-home-canary/own-marker.txt`（内容为 `FT07 S6 self-owned HOME boundary canary`）。在沙箱内读、写都被拒绝，结果为 `['r','w']`，见 `home-canary.json`。
- **进程门禁。** prepare、cases 各 1 份，38 次引擎运行前后各 1 份，共 78 份 `*-process-gate.json`，全部为 `clear: true`，没有其他 Godot 实例或游戏实例。门禁也记录了负载和占用 CPU 最多的进程。门禁本身不按负载拦截，reg-ft04m 的负载门槛由批处理脚本在启动前判断（§4.4）。
- **默认根。** 38 次运行前后，默认根的元数据（mode / size / mtime / inode / nlink）全部相同。只比元数据，不读内容。见 `*-default-comparison.json`。
- **输入完整性。** 38 次运行后，快照输入都与 `fixed-input.json` 一致，见 `*-input-integrity.json`。25 个反例和 `reg-ft03ui-base` 的叠加副本都已还原并重新核对。
- **未提交的内容：**
  - `source/` 快照（11 MB）；
  - 各标签下的 `scratch/` 存档（1752 个文件）；
  - `screens/`（本批为空）；
  - `drivers/__pycache__`。

## 6. 复现

在工作树根目录执行。路径含空格，必须加引号。

```bash
E="docs/verification/evidence/ft07/run-20261018T024706Z-s6"
python3 "$E/drivers/ft07_run.py" prepare            # 快照 + 叠加 v1 + 纹理缓存 + 沙箱 + canary，不启动引擎
python3 "$E/drivers/ft07_run.py" cases              # A01 参考用例（默认种子 20261017），只供 reg-ft07 使用
python3 "$E/drivers/ft07_run.py" anchors            # 25 个锚点各出现一次；不启动引擎，不写文件
python3 "$E/drivers/ft07_run.py" parse ft07ui
python3 "$E/drivers/ft07_run.py" run ft07ui-v1 ft07ui
python3 "$E/drivers/ft07_run.py" mutant a1-auto-apply-when-funded   # 同理：§3 表中其余 24 个
python3 "$E/drivers/ft07_run.py" base reg-ft03ui-base ft03ui    # 4 个叠加文件换回 HEAD 版
python3 "$E/drivers/ft07_run.py" run reg-ft03ui ft03ui
python3 "$E/drivers/ft07_run.py" run reg-ft07b ft07b            # 同理：ft07s
python3 "$E/drivers/ft07_run.py" run reg-ft07 ft07 "--cases=$(pwd)/$E/a01-cases-v1.json"
python3 "$E/drivers/ft07_run.py" run reg-ft04s ft04s            # 同理：ft03m、m1、m1fb、ft05
python3 "$E/drivers/ft07_run.py" run reg-ft04m ft04m            # 等 1 分钟负载 < 20 后
```

- **本目录的实际次序：**
  1. prepare → cases → anchors → parse-ft07ui → ft07ui-v1；
  2. 25 个反例（l1…l10、f1、f2、a1…a13）；
  3. reg-ft03ui-base → reg-ft03ui → reg-ft07b → reg-ft07s → reg-ft07；
  4. reg-ft04s → reg-ft03m → reg-m1 → reg-m1fb → reg-ft05；
  5. 等负载降下来 → reg-ft04m。

  第一次引擎运行（parse）在 02:47:51 UTC，最后一次（reg-ft04m）在 02:58:48 UTC。
- **驱动不覆盖已有结果。** 同名标签已存在时直接中止，所以复现要在新目录中进行，或换标签名。驱动按自己所在的位置确定运行目录。
- **快照的来源。** prepare 用 `git archive HEAD`。本目录的快照取自 c392354。在本批提交之后的 HEAD 上重做时，快照里已经包含这 4 个文件的新版本，输入与本目录不同。要逐字节复现，需先检出 c392354，再按 `fixed-input.json` 中的叠加 sha 放入 `drivers/under-test-v1/` 的 4 个副本。
- **引擎。** `../energy-factory/.tools/godot-macos/` 下的固定版本 4.7.2-stable，sha256 `c7cccbf8…`。

## 7. 文件

- `README.md`：本文件。
- `SHA256SUMS`：除 `source/` 和它自身之外，所有提交文件的 sha256，格式为 `sha  ./路径`。
- `fixed-input.json`：快照清单、叠加记录、与 HEAD 相等的文件。
- `import-cache-binding.json`：纹理缓存的绑定。
- 隔离：`isolation.json`、`home-and-default-protection.sb`、`home-canary.json`、`default-baseline.json`。
- A01 参考用例：`a01-cases-v1.json`、`a01-cases-v1-meta.json`。
- 门禁：`prepare-process-gate.json`、`cases-v1-process-gate.json`、`after-*-process-gate.json`。
- `ft04m-load-wait.log`：reg-ft04m 启动前的负载等待日志（§4.4），由批处理脚本写出，不是驱动的输出。
- 每个标签的记录：
  - `<label>-{argv,exit,process,process-gate,default-before,default-after,default-comparison,input-integrity,result}.json`；
  - `<label>-stdout.txt`、`<label>-stderr.txt`；
  - 反例另有 `<label>-mutation.json`；`reg-ft03ui-base` 另有 `reg-ft03ui-base-base.json`。
- `<label>/result.json`（runner 自身的输出，parse 标签没有）和 `<label>/save/godot.log`（38 个标签都有）。
- 驱动：
  - `drivers/ft07_run.py`、`drivers/launch_guard.py`；
  - `drivers/under-test-v1/`：4 个叠加副本；
  - `drivers/mutants/`：25 个反例文件。
- 同级目录中的 `../run-20261018T024706Z-s6-home-canary/own-marker.txt`。
