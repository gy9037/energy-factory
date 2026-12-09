# FT-07 E02 Tab 预期变更 v0.2.1 采用记录

日期：2026-10-19。记录者：OpenCode2 统筹会话。依据：用户 C＋固定价、FT-08 v0.2.1 采用记录、PM v0.2.1 与 Codex 两次独立定点复核。**本记录采用“设计/测试变更与最小产品补修范围”，不是实现、运行或 Stage C 验收通过；不关闭任务、不合并、不放行 M2。**

## 固定对象

- 采用稿：`research/2026-10-19-FT07-E02-tab-expectation-delta-v0.2.1.md`，**38,854B／260行，SHA256 `ab21ef6114e7189e9d35d89fd70ceead403210a9f98fa11726197990d966d87d`**。
- 派工 v0.2（真正被首轮评的稿）：`research/2026-10-19-FT07-E02-tab-expectation-delta-v0.2.md` 的 **28,769B／SHA `357f44ef7f92de5fd3146cc1b102abbdc2f1de2e3265a1648db571b6453dd64f`**；首轮 Codex 报告 `research/2026-10-19-FT07-E02-v02-recheck.md` **11,834B／SHA `959f857b13d0dee739cb97ea4c5ec50964cd281b278637a2efbe8151386684c3`**。
- 审中观察稿（不自动采用）：同路径 v0.2 现件 **31,003B／SHA `628fd5bdb73f22988aa5a7a9b80caa06361672781ee319fbfa6d98dfdb9ea559`**；v0.2.1 明示以此为新版底稿，但采用身份以 v0.2.1 为准。
- 父提案：`research/2026-10-19-FT07-E02-tab-expectation-delta.md` **18,270B／SHA `8118ce425021fef3e5d228eb643aacdc9881a4f095f35b59862e6e3de1ef4359`**；原字节保留。
- 最终定点回核：`research/2026-10-19-FT07-E02-v021-recheck.md` **8,070B／SHA `3c085d09f1b482df4733672e4a390db472593bfd89f2caf839eb81f67c966371`**，结论 **通过**（仅队列分账 P2 设计层闭合；不代实现/运行）。
- 固定旧证据：`tests/formal/ft07_ui_runner.gd` **75,314B／SHA `9f9b450d8500e322028a07cf1ac9208ee4daf2084f72a74e054c003f41c1d895`**；`run-20261019T095000Z-input-c3/reg-original-ft07ui/result.json` **469检查/1失败，SHA `ee9bd9263c717b2083c056294163d4bc371154a725a675c4fcf1ce7ae1d3a2fc`**，原 FAIL 保留。
- 实施影响面参考：`product/energy-factory-formal-f1/docs/verification/FT08-E02-v02-impact.md` 固定参考版 **21,683B／SHA `d763ce2421ba3b259e94b6e53005c50802e64909204bfcc7d8654ecc7fdb7c8f`**（Git `fec87928`）；当前归档件 21,728B／SHA `753a6043…b2b` 仅文档。

## 采用范围

1. **只替换旧 IDLE 焦点假设**：将 `tests/formal/ft07_ui_runner.gd:1271–1281` 中“普通 IDLE 下每次 Tab/Shift-Tab 焦点仍等于地图”的 `stay` 合取替换为 v0.2.1 §3 的可逆五节点环 **M→A→O→R→D→M**；保留 `snap`／`IDLE`／原 selection／底层 cursor 的独立断言，不删除整个 E02，不改写旧 469/1。
2. **产品最小补修（仅 `src/formal/formal_main.gd` 为默认范围）**：
   - 可选、非 export、无 CLI 入口的 `session_factory` 测试缝；未设置时仍 `Session.new()`，保持 hook→changed→start 原顺序。
   - 主控记录信息页**本次来源入口 key**；Esc 关整页回来源入口，失效才回 M；嵌套确认仍先回页内控件。
   - 普通 IDLE、无顶层模态、可信世界/地图可见时，主控在 GUI 前管理五节点 Tab/Shift-Tab 环；地图保持 `FOCUS_CLICK`，不依赖引擎默认遍历。
   - 第一道：四主入口持焦、IDLE、无模态时，GUI 前拦截 M/R/Esc/四箭头/Space 按下，不落地图、不换焦点/清选/起预览；Enter 留给入口 Control 正常开页。
   - 第二道：`_unhandled_key_input` 最终 `input.key` 前，`input.st==IDLE && !view.has_focus()` 拒绝地图 fallback；保留活动 PRESS_DEVICE／MOVE_PREVIEW／KEY_MOVE／PAN、BUILD、模态原分支。
   - 不得改 Session 经营/保存/队列主体、MapInput 原动作、FieldView FOCUS_CLICK、InformationShell 经营语义；若实施必须扩大文件/行为影响面，先报具体证据再定。
3. **测试观察器**：新增测试专用 `RecordingSession extends Session`，透明覆盖 `submit`、`layout_issue_nonce`、`layout_drop_nonce`、`layout_apply`、`sell_issue_nonce`、`sell_drop_nonce`、`sell_apply`、`new_round`、`retry`、`takeover` 十个公开入口；首行记录尝试后原参 `super`，保留原返回/拒绝/错误；`takeover` 保持 void。测试子类另透明覆盖 `_run_queued`：只读 peek 队首、记录 `origin=queue/queue_id/accepted_root_id` 后立即一次 `super`，不代 pop/暂停/清队列/抢 take；同步子调用与异步 drain 分账。
4. **硬验收**：
   - 零请求 NAV 基线必须无既有 queue/pending/layout_pending/online/batch job/恢复批次，记录 `_queue_id`；不能清队列造空。
   - QC-Q0 必须由真实多帧 S1 作业＋真实单售确认取得 QUEUED，绑定基线原 `queue_id/nonce/qk/目标`，关闭按真实可达路径为 UI 根 0（正常 `_sale` 已清）或仅实际保留同 nonce 时 1 次被拒 `sell_drop_nonce`；队列可自然 drain，但不得新增 UI apply/队列项；HALTED pending 冻结（QC-H0）。
   - 请求 trace 缺 exit/溢出/观察器未绑定/来源不明→NOT PASS；被拒请求也算 attempt；world 不变不能替代请求证据，请求有记录也不能替代 UI/MapInput 状态断言。
   - 新 run 至少 1280×720 UI100＋最窄 UI150、受影响 12 档逐项覆盖/继承；K-F/K-B/K-PAIR/四页往返/K-SOURCE/K-RESUME、NAV-05 真实已选 #id × 四入口 × M/R/Esc/Enter/四箭头、GUARD-01/02、研究/单售确认正反例；保留原 E01/E02 活动/模态/布局/确认守护。
   - 旧 469/1、旧 details-c2/input-c3 FAIL、补图 run `a1432e13` 均保留；新测试/新源/新 run 单列对应与检查数，不能写 469/0。

## 条件、责任与未采用

- **实施顺序**：先最小源＋观察器＋runner 注入与编译/静态自测（C1），再新 run 全量 K/NAV/GUARD/QC/Q0/H0（C2），再更新 `FT08-Stage-C.md` 交 review（C3）。C1 不直接跳 C2 全量；每阶段固定源/测试/观察器 hash、argv、隔离/HOME/默认根保护、原始结果/SHA。
- **验收链**：执行者交 review → PM 首验 → Codex 独立复核 → DeepSeek 复核 → 统筹终验；不自行关闭/合并/放行 M2。Stage D 在 Stage C 通过后才启动。
- **未采用**：原生/真人/Windows 证据、181 份 focus 资产、全部旧 FOCUS_NONE 按钮改造、动态电价/U-05、M2 包、Steam/云/音频；popup/真实窗口失焦未跑须单列待验。
- 本记录只采用设计、测试变更与最小补修范围；实际运行是否通过、观察器是否透明、队列分账是否成立，均由 C1/C2 新证据与验收链判定。
