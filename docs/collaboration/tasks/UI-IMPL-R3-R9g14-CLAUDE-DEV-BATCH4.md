# R9g14 Claude 产品返修第四批：第三批遗留项与残余内部代号

状态：closed（限定接收，2026-11-08T23:55）。此前：review（执行者已交付；统筹工程核对 23:37 完成，独立 A3 复验进行中，未终验）。此前：review（2026-11-08T23:35 执行者 Claude session 0e322469 交付，见文末“执行者交接”）。此前：in-progress（2026-11-08T22:34:45 启动，执行者已写回执；用户 22:33“按推荐来”，见 decisions/2026-11-08-r9g14-followups-offscreen-render.md 第 7 节）
统筹：OpenCode 统筹会话（claude-opus-5-5），不实现、不自验收。
唯一主要执行者：新 Claude CLI 会话（以回执和 stream 为准）。不得是 d53571e4、1e9105bc、5e0afa24、ce3fca11、2dbe0028、c43cc722、91e4ee4d、d887b2b0、ea402080、30353689、c50e869b、b9ed9c06、09808f8d、c27b5afc、b1dc695b。
R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle；P = R/product/energy-factory-art-p2-r2；V3 = R/research/2026-11-08-r9g14-batch3-a3-review；O = R/research/2026-11-08-r9g14-claude-dev-batch4。

## 基线

P 分支 feature/ui-r9g14-batch3，HEAD 6e997d4601a3b5f594d0f4f91b723d253e8cf710（第三批，限定接收，用户未批准 SHA，未合并）。从它新建 feature/ui-r9g14-batch4。

## 范围（只做这些）

| # | id | 改动 | 依据 |
|---|---|---|---|
| 1 | C2-R9g14B3-DEV-EMPTY-AMOUNT-BOLD | MoneyLabel（follow_label 模式）画出的金额数字与所在正文同字重（常规），不再加粗。先查清加粗来自哪里（字体覆盖、theme、绘制代码），只改正文跟随模式；列表/卡片里设计本就要求加粗的关键数值不受影响，逐处列出核对结果 | V3/g1 findings；pages-r3/DEV-EMPTY |
| 2 | C2-R9g14B3-GOLD-BTN-COIN-LOW-CONTRAST | price_button.gd：金色按钮上的金币要清楚可辨。可选做法：1px（按缩放）深色细描边、加深阴影不透明度，或二者结合；描边/阴影外径不得超过金币直径 +2px（按 100% 计），不得恢复成深色圆盘。在 100/125/150 × day/night 下都要可辨；禁用态继续用 COIN_DISABLED | V3/g3 findings |
| 3 | C2-R9g14B3-H05-LEVEL-CHAIN-RAGGED | H05 首行“…单独付费升级，”后不得因“等级 0→等级 1→等级 2”整串不可断而提前折行、留大段行尾空白。允许“→”之后断行（“→”后不用不可断字符），“等级 n”内部仍不得断。H02/H05 在 1280/1920×100/125/150 下核对，并检查 H02 150% 的“1 / 起。”孤立行能否一并改善（“从 1 起”内部不断）| V3/g2 findings |
| 4 | 残余内部代号 | (a) RES-LOCKED/RES-DETAIL 右卡解锁清单（information_shell.gd:1114 一带）只显示建筑名称，不显示 kind 代号（G4/C2/S1）；“启用资格 F02…”中的场地代号如设计图同时显示名称则保留名称。(b) 热修确认正文（formal_main.gd:3340 一带）“设备：#%d %s %s”去掉 kind 代号；“当前温度 … H”改为“… 热量”，与其他页面一致。只改玩家可见字符串，不改数据、计算和按钮 | V3/g2 RES-LOCKED-EFFECTS-COPY、V3/g3 观察；A3 第 1 节第 5 条 |
| 5 | 禁用态补证 | 增加一个能出现“金色主按钮禁用态带金币”的截图场景（例如资金不足时的启用确认或热修确认），或在测试中断言禁用态金币使用 COIN_DISABLED 且无深色圆盘；优先截图。不改业务规则 | V3/g3 4-(2) |

## 不在本批

FLOW-UPGRADE 措辞；DEV-EMPTY 多出的筛选行；DEV-DETAIL 状态行、按钮组、“升级资格”写法、完整详情卡其余技术措辞（“逐座实绩…有效”“总受冷/残热”等）；帮助弹窗结构；A-03/A-02 样式；OPS 问题；32 项 LAY/DEV 几何 FAIL；R9d8 设计候选（未批准接入）；COVER、600 字体、经济/content/存档/Session/Commands。遇冲突写进报告“需设计决定”，不改。

## 约束

与第二、三批相同（tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH2.md“约束”节）：
- 只改与上表直接相关的 P/src、P/tests；保留全部断言，旧断言只能改为新期望并逐条列出；每项新增针对真实可见文本或绘制的断言（第 4 项断言不含 G4/C2/S1/G1 代号和“ H；”写法）。
- 只 git add 本批文件；禁止 git add -A / . / reset / checkout 覆盖 / stash / clean；无 push/PR/merge。
- GUI 登记与释放写入 R/tasks/GUI-RELAY-R9G6-A3-20261104.md；不运行 baseline-import-r1，不碰 native-run-01/save/writer.lock；不杀进程。
- 完整 suite：`python3 docs/formal-art/ui_layout_run.py suite-r3r9g14b4 --suite --split-r3-shots --run-root docs/verification/evidence/ui-layout/r3s1`，要求 final-integrity pass、source_unchanged=true。受影响页（DEV-EMPTY、FLOW-ACTIVATE、FLOW-REPAIR、H02、H05、RES-LOCKED、RES-DETAIL，以及第 5 项新增场景；另抽 DEV-DETAIL、A-02、A-03 核对第 1 项无副作用）1280/1920×100/125/150×day/night 列入 screenshots.json。不覆盖旧证据。
- 不自我验收；完成后状态写 review。

## 交付

O/acceptance.json（开工前）、O/report.md、O/screenshots.json（page、window、scale、theme、path、sha256）、O/done.json。

之后：统筹核产物 → 独立 Claude A3 静态复验 → 统筹限定终验。

## 派发记录
- 2026-11-08T22:34:45+0800：统筹用 research/launch_guarded.sh 启动，session 0e322469-a75b-40a0-9dd2-903b530a26f7，PID 42178，工具 Read/Edit/Write/Glob/Grep/Bash，预算 $30。
- 实际接受（已验证 22:36）：stream init model claude-opus-5-5，session 一致；acceptance.json 已写。

## 执行者交接（2026-11-08T23:35:18+0800，Claude claude-opus-5-5，session 0e322469-a75b-40a0-9dd2-903b530a26f7）

- 状态：review。不自我验收，不宣称视觉通过。
- 基线 6e997d46（已核，分支 feature/ui-r9g14-batch3）→ 新分支 feature/ui-r9g14-batch4，commit 57d43e6291624c0862fced9f66f108b4b435a73e。只 add 本批 7 个文件（6 src、1 test）。无 push/PR/merge。工作树原有删除/未跟踪原样保留。
- 完成（详见 O/report.md）：
  - 1 MoneyLabel 新增 body_text：正文类跟随标签改用系统常规中文字面（PingFang 等）。根因是 Godot 内置 Open Sans SemiBold 的拉丁/数字为 600。值行和 A-03 参数格不变，已逐处断言。
  - 2 金色按钮金币：深色 1px（按 coin_size/16 缩放）外描边，阴影 alpha 0.55，外径 ≤ 金币直径 +2px（100%）；截图像素断言描边比金底暗约 0.49；禁用态继续使用 COIN_DISABLED。
  - 3 实测“→”后本来可断，空白来自“等级 0→”单元放不下。帮助正文改为两端对齐（每段末行、单行段不拉伸）；H02 “从 1 起”改为不断行。
  - 4 研究解锁清单与热修确认去掉 kind 代号，“ H”改为“热量”。
  - 5 新增演示态截图页 FLOW-REPAIR-DISABLED：产品中没有带金币的金色禁用按钮，由测试置为禁用，已写明。
- 测试：没有删改任何旧断言。case_r9g14b4 120/0。suite-r3r9g14b4：FINAL True，28 个子运行，70545 checks，0 failures。final-integrity pass=true、source_unchanged=true，sha256 2d49a42239829cadccc78b1709116a9b62ebd2ed80af6429b7d8008429e8c26d。ft07ui +25 项 NAV-confirm-research 检查，原因为推断，未核实。
- 产物：O/acceptance.json、O/report.md、O/screenshots.json（132 行，11 页 × 12）、O/done.json、O/suite-stdout.log、O/headless-presuite/、O/gui-selfcheck/、O/gui-*-full-ps.txt、O/gui-window.txt。
- GUI：登记 2026-11-08T23:00:10+0800，释放 23:30:06，均已写入 tasks/GUI-RELAY-R9G6-A3-20261104.md。没有终止任何 Godot/产品进程；没有碰 native-run-01/save/writer.lock，没有运行 baseline-import-r1。
- 需设计决定：全局拉丁 600 字重；两端对齐造成的松字距与 H02 150% 的孤立“行”；禁用态只能演示；RES-LOCKED 右卡与设计图不同（保留 F02 代号）。另发现取消维修确认仍含代号和“ H”（formal_main.gd:3356/3358，本批范围外，未改）。
- 未做：ft08_d1 / ft08_pub_d 未运行；未做原生/Windows 验证。
- 下一步：统筹核产物 → 独立 Claude A3 静态复验 → 统筹限定终验。

## 统筹工程核对（2026-11-08T23:37，限定，不是视觉验收）

- stream：model claude-opus-5-5，session 0e322469 一致，$11.84，exit 0；Write/Edit 无越界。
- commit 57d43e6291624c0862fced9f66f108b4b435a73e，父 6e997d46，分支 feature/ui-r9g14-batch4，7 个文件，工作区干净；本地提交，无 push，用户未批准 SHA。
- suite-r3r9g14b4：final-integrity sha256 2d49a422…c26d，pass，source_unchanged=true，28 job，70545 checks，0 failures。
- screenshots.json 132 行（含新场景 FLOW-REPAIR-DISABLED 12 张），0 缺失，0 哈希不符。
- 进程：执行者用 TaskStop 停掉了自己启动的一个卡住的 headless Godot 探针和一个 sleep 循环（report §7 自报），未动其他进程；结束后无残留进程。
- 待复验关注：正文金额改用系统常规字体（PingFang/YaHei/Noto；Windows/Linux 未实测，Windows 门槛保留）；帮助正文改为两端对齐；金币描边与阴影。
- 23:38:24 派三组独立 A3 复验，见 tasks/UI-IMPL-R3-R9g14-BATCH4-A3-REVIEW.md。

## 统筹限定终验（2026-11-08T23:55）

见 R/logs/coordinator-r9g14-batch4-a3-and-b08-review-final-20261108.json。三组复验 132/132 实际看过：0 PASS / 132 FAIL（页面级旧差异仍在）。第四批 5 项：1、2、4(a)、4(b) resolved；3、5 partial。本批引起新差异 HELP-JUSTIFY-LOOSE-LINE、H02-150-ORPHAN-HANG 等（minor）。统筹抽看 3 张，与复验一致。限定接收；commit 57d43e62 本地，未 push，用户未批准 SHA；全部门槛不变。
- 2026-11-09T09:10 用户批准 SHA 57d43e6291624c0862fced9f66f108b4b435a73e（决定第 8 节）；push/PR/merge 仍未授权。
