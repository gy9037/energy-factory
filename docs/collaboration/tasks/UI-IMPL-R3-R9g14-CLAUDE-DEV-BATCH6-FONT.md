# R9g14 Claude 产品第六批：接入思源黑体 CN（Regular + Medium）

状态：closed（限定接收，2026-11-09T14:30）。此前：review（执行者 12:02 交付；统筹工程核对 12:09；A3 复验进行中）。此前：review（2026-11-09T12:02:20+0800 执行者交接，见文末“执行者交接”；此前：in-progress 2026-11-09T10:26:05 启动，执行者已写回执；用户 10:24“批准，按推荐来”，见 decisions/2026-11-08-r9g14-followups-offscreen-render.md 第 9、10 节）
统筹：OpenCode 统筹会话（claude-opus-5-5），不实现、不自验收。
唯一主要执行者：新 Claude CLI 会话（以回执和 stream 为准），不得是此前任何 R9g14/R9d8/字体锁定会话。
R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle；P = R/product/energy-factory-art-p2-r2；FL = R/research/2026-11-09-font-lock-source-han-sans；O = R/research/2026-11-09-r9g14-claude-dev-batch6-font。

## 基线

P 分支 feature/ui-r9g14-batch5，HEAD 7beec04d9ac4f5015a390cca98b2065194e8ecdf（用户已批准 SHA；未 push/merge）。新建 feature/ui-r9g14-batch6-font。
P 工作区约 167398 个历史证据文件显示为已删除（既有状态），不得恢复、提交或清理；只 git add 本批文件。

## 范围

| # | 改动 | 要求 |
|---|---|---|
| 1 | 字体文件入库 | 从 FL/fonts/extracted/SubsetOTF/CN/ 原样复制 SourceHanSansCN-Regular.otf 与 SourceHanSansCN-Medium.otf 到 P 内合适的资源目录（例如 P/assets/formal/fonts/），不改名、不改内容；复制后重算 sha256，须与 FL/fonts-manifest.json 一致。不放 Bold。 |
| 2 | 许可与登记 | OFL 原文原样放到 P/licenses/SourceHanSans/LICENSE.txt（hash 与 FL 一致）；按 FL/resources-entry.md 起草的内容，在 P 现有资源登记文档中新增一条（先查清正式产品用哪个登记文件，P5-resources.md 只是格式参考）；P/COPYRIGHT.md 第三方说明同步更新（当前写“未使用第三方字体载荷”，需改为如实说明）。 |
| 3 | 全局默认字体 | 让正式产品所有文字默认使用思源 Regular（含拉丁字母和数字），不再依赖 Godot 内置 Open Sans SemiBold 和系统 PingFang 回退。方式由你查定（项目设置 gui/theme/custom_font、正式主题、或 ThemeDB），写明理由。保留一个系统字体作为极端缺字时的 fallback 可以，但须写明且不得是主字面。 |
| 4 | 600 角色 | R3.bold() 返回思源 Medium（不用合成粗体）；money_label.gd 的 body_text/BODY_FACES 系统字体路径改为使用思源 Regular（保持第四批“正文金额与正文同字重”的效果）；清理不再需要的 SystemFont 查找，或说明保留理由。 |
| 5 | 缺字 | formal_main.gd:2861 一带的“✗ ”改为“× ”（用户决定）；全局扫描玩家可见字符串，确认没有其他不在字体中的字符（可复用 FL/scripts 的方法）。 |
| 6 | 导出 | export_presets.cfg 的 include_filter 加入字体文件（及许可文件，若导出需要）；不实际执行导出，除非现有测试流程本来就会导出；说明导出包预计增加的体积。 |
| 7 | 字宽连带修复 | 换字体后字宽变化（含全角“·”“×”）导致的溢出、截断、按钮/卡片撑破、测试中的宽度断言失败：只做必要的最小修复，逐条列出原因与改法。不借机处理帮助页文案、底栏按钮堆叠、H05“→”行首、行尾空白等第七批事项（除非换字体直接使其恶化到溢出/截断）。 |
| 8 | 性能与首次显示 | 记录字体加载与首次显示中文时的卡顿：至少测一次冷启动到首帧时间、首次打开含大量中文页面（如帮助 H02）的帧时间，与基线 7beec04d 对比；只测量不优化（除非有明显卡顿，先报告）。现有 13–14 秒性能 FAIL 门槛不变。 |

## 不在本批

第七批帮助页事项；EXP-04 页面级差异；32 项几何 FAIL；COVER；经济/content/存档/Session/Commands；Windows 实机（门槛保留）。

## 约束

- 与第四、五批相同（见 tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH5.md“约束”节），suite 名 suite-r3r9g14b6；保留全部断言，旧断言只能改为新期望并逐条列出（字宽相关期望值变化要写出旧值、新值和原因）。
- 新增断言：运行时实际字体为思源 Regular/Medium（读字体名/文件路径）；R3.bold 返回 Medium；“✗”不再出现；导出过滤包含字体。
- 完整 suite 全量截图都列入 O/screenshots.json（page、window、scale、theme、path、sha256），不限于受影响页。
- GUI 登记与释放写入 R/tasks/GUI-RELAY-R9G6-A3-20261104.md；不碰 native-run-01/save/writer.lock；不运行 baseline-import-r1；不杀别人的进程。
- 不自我验收；完成后状态写 review。

## 交付

O/acceptance.json、O/report.md（含字体 hash 复核、改动 before/after、字宽修复清单、性能对比、导出体积、需设计决定）、O/screenshots.json、O/perf.json、O/done.json。

之后：统筹核产物 → 独立 Claude A3 复验（重点查缺字方块、溢出截断、字重层次）→ 统筹限定终验。

## 派发记录
- 2026-11-09T10:26:05+0800：launch_guarded.sh 启动，session f82cfeb4-f73b-4521-8cb7-26f6436ce000，PID 25782，Read/Edit/Write/Glob/Grep/Bash，$35。
- 实际接受（已验证 10:27）：stream init claude-opus-5-5，session 一致；acceptance.json 已写。

## 执行者交接（2026-11-09T12:02:20+0800，Claude claude-opus-5-5，session f82cfeb4-f73b-4521-8cb7-26f6436ce000）

- 状态：review。不自我验收，不宣称视觉通过。
- 基线 7beec04d（已核，分支 feature/ui-r9g14-batch5）→ 新分支 feature/ui-r9g14-batch6-font，commit 77731a32 → 1f290952 → **d14d6696（完整 suite 所测）** → **74df50d6（HEAD，仅 docs 措辞）**。只逐个 add 本批文件；无 push/PR/merge；工作树既有删除/未跟踪原样保留。
- 完成（详见 O/report.md）：
  - 1–2 思源黑体 CN 2.005R Regular/Medium 原样入库 assets/formal/fonts/（sha256 与 FL manifest 一致，无 Bold）；OFL 原文 licenses/SourceHanSans/LICENSE.txt（hash 一致）+ README；登记写入 docs/formal-art/README.md（正式资源接入登记）与 docs/dependencies.md；COPYRIGHT.md 如实说明第三方字体。
  - 3 全局默认字体：`R3.install_fonts()`（FormalMain._init）把默认主题默认字体、RichTextLabel 变体与 ThemeDB.fallback_font 设为思源。最初用 project.godot gui/theme/custom_font，但新运行时首次导入会先读设置报错，第一次 suite（suite-r3r9g14b6）因此在 import 门禁失败（目录保留）；改为运行时安装后 project.godot 与基线相同。系统字体只经引擎 allow_system_fallback 补缺字。
  - 4 R3.bold 返回 Medium（真实字面）；MoneyLabel 正文改用思源 Regular，删除 SystemFont/BODY_FACES。
  - 5 “✗ ”→“× ”；字符扫描（含 \u 转义）无可见缺字，U+200B/U+2060 实测零宽。
  - 6 两个导出预设 include_filter 加入字体与许可；未导出，预计包体 +约 15.5 MB（.fontdata 合计 15,469,539 B，推断）。
  - 7 字宽修复 6 处（1280@150 导航项行框、建造卡第二行 halt 半宽“·”、H09“判⁠断”、帮助主题行行框、100% 教程标题行框、草稿页签内边距），REG-LIST 1920@100 行位置 222/566→225/569 只改断言期望。
  - 8 性能：窗口内两组各 3 次，本批不慢于基线（最终组中位：启动→首帧 1944 vs 2112 ms；首次 H02 25 vs 40 ms），无卡顿。O/perf.json。
- 测试：headless 16 个 runner 全 0 失败（r3s1 1243、r9g14 550）；窗口自检最终 q3 3552/0、q4 433/0；**suite-r3r9g14b6-r2 FINAL True，28 子运行 72,315 checks 0 failures，source_unchanged=true，head d14d6696**，final-integrity /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b6-r2/final-integrity.json，sha256 4c22dba3234f5ab23cdc00b0a42f95227f2d5f63807a36d7cdfc7fdd348919f0。旧断言 8 条改为新期望（报告 §3 逐条列旧值/新值/原因）。
- 截图：O/screenshots.json 1147 行（该 suite 全部 PNG）。
- 需设计决定：全角“·”“×”整体变宽（仅建造卡用 halt）；建造卡“·”与别处宽度不一致；REG-LIST 下移 3px；行高普遍 +1~2px；H05 首行空白 2.06–2.27 em；Medium 与 Regular 在 13–15px 层次偏弱。
- GUI：窗口一 11:02:31–11:11:45，窗口二 11:25:36–11:59:31，均已在 GUI-RELAY-R9G6-A3-20261104.md 登记/释放，完整 ps 存 O/gui-*-full-ps.txt。未终止他人进程；窗口外停止过两个本人 headless 探针（报告 §9）。未碰 native-run-01/save/writer.lock，未运行 baseline-import-r1。
- 未做：Windows 实机；实际导出与包体；游戏内第三方致谢入口；ft10_ui_s3/ft08_d1/ft08_pub_d。
- 产物：/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-09-r9g14-claude-dev-batch6-font/（acceptance.json、report.md、screenshots.json、perf.json、done.json 等）。
- 下一步：统筹核产物 → 独立 Claude A3 复验（缺字方块、溢出截断、字重层次）→ 统筹限定终验。

## 统筹工程核对（2026-11-09T12:09，限定，不是视觉验收）

- stream claude-opus-5-5，session f82cfeb4 一致，$17.04，exit 0；写入无越界；两次 TaskStop 为本人 headless 探针；/tmp 仅作运行副本。
- 4 个 commit，HEAD 74df50d6（最后一个只改文档），suite 在 d14d6696：suite-r3r9g14b6-r2 pass，28 job，72315 checks，0 failures；第一次 suite-r3r9g14b6 失败保留。
- 仓库内字体与许可 hash 与字体锁定一致；1147 张截图 0 缺失 0 不符。
- 性能（中位数）：启动到首帧 2111.9→1944.1ms，首次打开 H02 39.7→25.1ms，未见卡顿；包体约 +15.5MB（推断）。
- 需设计决定 6 项见 report.md 第 5 节。
- 统筹延误：batch-10 10:40、本批 12:02 已结束，等待脚本未唤醒统筹，用户 12:05 提醒后接上。

## 统筹限定终验（2026-11-09T14:30）

见 R/logs/coordinator-r9g14-batch6-font-a3-final-20261109.json。g01–g14 中 12 组因 API 499 中断，补看组 r01–r12 全部完成；1147/1147 实际看过：1052 font-ok / 95 font-issue（全部 minor，0 blocker，0 major）。无缺字、无按钮/卡片溢出。问题两类：换字体后的拆词、数字与单位拆开、行首标点或运算符（约 15 处）；行高 +1~2px 使滚动区末行半行被遮（5 处）；另 LAY-01 悬浮标签贴边。字重层次可分辨但 1280@100 偏弱。统筹抽看 3 张一致。4 个复验会话用了无害 Bash（echo skip / true），已记录。限定接收；HEAD 74df50d6 本地，用户未批准 SHA；门槛不变。
- 2026-11-09T16:42 用户批准 SHA 74df50d62698684740a24228083df0a1f861d6bb（决定第 11 节）；push/PR/merge 仍未授权。
