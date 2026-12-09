# R9g14 Claude 产品第十批：落实 batch-12 设计方案 A1/B1/C1/D2/E2

状态：review（2026-11-10T23:25:29+0800 执行者交付，待统筹核对与独立复验；此前：in-progress（2026-11-10T21:07:54 派发，21:10 已验证接受；统筹创建，依据 decisions/2026-11-08-r9g14-followups-offscreen-render.md 第 15、16 节）
统筹：OpenCode 统筹会话（claude-opus-5-5），不实现、不自验收。
唯一主要执行者：新 Claude CLI 会话（以回执和 stream 为准），不得是此前任何 R9g14/R9d8/字体/复验会话。
R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle；P = R/product/energy-factory-art-p2-r2；O = R/research/2026-11-10-r9g14-claude-dev-batch10-design；B12 = R/research/2026-10-30-ui-design-pack/pending-design-r9d8/batch-12-claude-revision。

## 基线

P 分支 feature/ui-r9g14-batch9-exp04，HEAD a500c270176e2414e1c8fd4f5e6ada6932563469（**用户已批准**，第 15 节）。新建 feature/ui-r9g14-batch10-design。
P 工作区约 167398 个历史证据文件显示为已删除（既有状态），不得恢复、提交或清理；只 git add 本批文件。

## 依据（只读）

- 用户决定：第 16 节（a–e 方向 + 追加的 E2 作用范围与统筹更正），第 12 节（断行四条标准），第 15 节。
- 设计：B12/report.md 第 2 节（:93-205），B12/proposals/{a,b,c,d,e}/proposal.json 与示意图。**batch-12 候选整体未批准接入**，只按第 16 节落实 a–e 五项方向；示意图是局部示意，不是整页设计稿。
- 审查：R/research/2026-11-10-r9d8-batch12-independent-review-r9/summary.md（R03–R07）。
- 规则源：B12 上级 sources/R9d.md、R9d4.md（尤其 :15、:17-22、:100、:108、:120、:128）。
- 第八、九批：R/research/2026-11-09-r9g14-claude-dev-batch8-wrap/report.md（整行规则、W1–W3、探针、运行命令）、R/research/2026-11-10-r9g14-claude-dev-batch9-exp04/report.md（R1 墨迹带整行判定、R2 浮窗位置）。

## 范围

| # | 项 | 要求 |
|---|---|---|
| A1 | 差额表 1280@150 | 差额列表区维持 64（不改 R9d 定值、不压缩建筑列表）。差额列表行框改按 LAY 角色（R9d4.md:128：100/125/150 为 24/26/28），并把与页头重复的标题句“差额表（当前预览，实际经营继续；未应用）”（layout_dialog.gd:247）移出列表（删掉或并入页头/页签，写明选了哪种和依据）。目标：1280@150 首屏整行显示 2 行，首条金额仍不可见为已知结果（审查 R03，用户已知）。其他 5 个组合不得变差。 |
| B1 | 卡片只露上边框 | 按 B12/report.md:122-129 六条规则与断言口径实现于整行规则（r3_style.gd whole_lines 系）。审查 R04 四点在报告里写成数值/规则：①卡头高度 = 上边框 + 上内边距 + 标题行（按实测给出各组合数值）；②Godot 中“开口卡底”的画法（例如卡背景 StyleBox 截到最后可见单位下沿、不画下边框）；③非首屏滚动位置（滚动中途、滚到底）时同样成立或说明只管首屏的理由；④行内横向箭头归属其后的节点（同显同隐）。复核页：FLOW-CANCEL-REPAIR 1280@100、1920@150，以及第八批整行规则接入的全部滚动区。 |
| C1 | 1280@125/150 教程浮窗 | 按 B12/report.md:156-160：可放区 = 左导航右缘 +8 到右栏左缘 −8、地图工具条下缘 +8 到状态栏上缘 −8；宽 = min(现宽, 可放区宽)，高 = min(内容高, 可放区高)；不缩字；超出在正文内滚动并按整行规则；保持非模态。1280@100 与 1920 三档维持第九批位置不变。不得压右栏、工具条、顶栏、状态栏；第九批 R2（地图标题不出现残边）继续成立。 |
| D2 | W2/W3 文案 | 13 处保持产品现文（不改）。只改 H02：“列是 A–Z 和 AA–AJ”→“列依次是 A–Z、AA–AJ”（help_panel.gd 当前行）。用 Godot 探针在第八批 W3 的五个宽度/字号复测 H02：无 ≥2 em 行尾、无行首标点、无段末单字（审查 R06）。任一不满足就回退为产品现文，报告写明数据。 |
| E2 | 段末两字连排 | 作用范围：**全部经 R3.cjk 的文本**（用户决定，第 16 节追加）。规则：每一段（以换行分段）末尾若最后一个“字”是汉字（其后可跟中文标点/右引号/右括号），在它与前一个汉字之间加 U+2060；段末是数字、拉丁字母、引号以外的其他情况或前一个字不是汉字时不改，并在报告中列出遇到的这类段。不改任何文字、不恢复词表。复测判据：产品各宽度/字号下，帮助 14 页 × 六组合及其他 R3.cjk 调用点（overview_panel、selection_panel、information_shell、layout_dialog、help_panel 等，先 grep 列全）无段末单字（H04“赚。”、H05“整。”须消除），且不新增第 12 节四条中的任何失败；若某处因连排新增失败，停下写进报告，不自行改文案。 |

## 不在本批

R06 标题包号（待产品经理确认）；EXP-03 底栏通知条；FLOW-CANCEL-REPAIR 弹窗“G1”“120 H”；SYS-PROGRESS 图标重叠与 SYS-PROGRESS-DONE 1920@150 night 无弹窗；LAY-01 网格标记；A-10；建造列表末卡被裁（若 B1 顺带改善，照实写，不扩大）；第九批复验 2 条推断既有 minor（1920@150 教程卡字小、设置浮窗标题条偏下）；32 项几何 FAIL；COVER；经济/content/存档/Session/Commands；Windows 实机。看到只列出，不改。

## 约束

- suite 名 suite-r3r9g14b10；保留全部断言，旧断言只能改为新期望并逐条列出旧/新。
- 新增断言：A1 1280@150 差额列表首屏 2 整行且无被切行、标题句不在列表内；B1 每张卡要么卡头矩形完整在可见区内、要么整卡不可见，任一可见箭头所属的排可见，被裁卡不画假下边框；C1 两组合盒子在可放区内、不压右栏/工具条/顶栏/状态栏、正文无被切行；D2 H02 文本（或回退）与五宽度断行数据；E2 cjk() 单元用例（汉字段末、数字/拉丁/引号段末、多段）与全部调用点无段末单字。断言须与截图一致，并在截图上复核（写明方法）。参照第七批“断言通过、截图仍半行”的教训：先用探针查清再改，不要只调参数让断言变绿。
- 完整 suite 全量截图列入 O/screenshots.json（page、window、scale、theme、path、sha256）。
- 启动非 headless 截图或完整 suite 前完整 ps 确认没有 Godot/Energy Factory，GUI 登记与释放写入 R/tasks/GUI-RELAY-R9G6-A3-20261104.md；不碰 native-run-01/save/writer.lock；不运行 baseline-import-r1；不杀别人的进程。
- 只 git add 本批文件；禁止 git add -A / git add . / reset / checkout 覆盖 / stash / clean。无 push、PR、merge。不自我验收；完成后状态写 review。

## 交付

O/acceptance.json、O/progress.md（每完成一步追加，供中断后续做）、O/report.md（逐项 before/after 文件:行、R04 四点数值、E2 规则与例外清单、D2 探针数据、旧断言变更、需设计决定）、O/screenshots.json、O/done.json。

之后：统筹核产物 → 独立 Claude A3 复验（只看与第九批 hash 不同的图，分组）→ 统筹限定终验 → 请用户批准 SHA。

## 派发记录
- 2026-11-10T21:07:54+0800：launch_guarded.sh（setsid 脱离统筹进程组）启动，session 7b628107-3048-4225-a426-9a4b049fe62f，wrapper PID 57096，Read/Edit/Write/Glob/Grep/Bash，$35。prompt 由第九批 prompt 改写（批次、目录、任务文件、基线 a500c270、suite 名、依据文件、补充 3 改写、新增补充 4 接口限制与 progress.md）。
- 实际接受（已验证 21:10）：stream init claude-opus-5-5，session 一致；acceptance.json、progress.md 已写，已开始读 r3_style.gd 与探针。
- 21:12 自动续做 O/relay.sh：无 done.json 即退出时等无 Godot 进程 + 10 分钟，派续做会话 O/cont1…cont3（模板 O/cont-template.txt，$30），日志 O/relay.log。

## 执行者交接（2026-11-10T23:25:29+0800）

- 执行 session：原会话 7b628107-3048-4225-a426-9a4b049fe62f（Claude CLI，claude-opus-5-5；21:07–22:14:53，API 499 中断，未再继续）；续做 cont1 a2920e8b-9a09-4877-b63f-73a2dd44579f（claude-opus-5-5；22:25 起，本节作者）。唯一主要执行者先后为这两个会话，续做未重做已 commit 步骤。
- 状态：review。未自我验收，未宣称视觉通过。
- 完成：A1 cac665bbd08f20e1e0e92bf4a9b772196e99bf37；B1 a50822c49c780f6213b12650cfee333212d481f2；C1 faa24e733d9cc884a712972645c14af78b0b5587；D2 b01bf23a271bfc2436ead99b1b6ac804c5056e9c；测试 a465e3821f379bdcde70cd33309fad60231fdbd9（HEAD，分支 feature/ui-r9g14-batch10-design，基线 a500c270）。无 push/PR/merge。src/tests 无未提交改动。
- 未完成：E2 停止（规则连排新增 7 处 ≥2 em 行尾，按任务表停下，未提交；diff /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-10-r9g14-claude-dev-batch10-design/e2-stopped/e2-r3_style.diff），需设计决定；E2 相关新增断言未加入。
- 验证：suite-r3r9g14b10 FINAL False（r3s1-shot-1920-night 在 STATE-BANKRUPT 处 harness 600 s 超时，其余 0 failures；限定复现 352/0 未复现，原因未查明）；suite-r3r9g14b10-r2 FINAL True，exit 0，28 子运行，77453 checks / 0 failures，final-integrity sha256 24a80271da4031a7bfc938089f6a274c8441c99a8e478e41b838869f6c6e1378。旧断言变更 2 条（ft10_12slot_runner.gd:608 C1、ui_r3_s1_runner.gd:4014 D2），见报告第 3 节。
- 问题 / 需决定：E2；首次 suite 卡住原因；LAY-04 差额“0 金币”拆行（既有）；教程 1280@150 行首“：”（既有）；B1 只管首屏与末位。
- GUI：原会话 22:04:16 领取窗口由续做者 22:26:27 代记中断后结束；续做领取 22:26:27 / 释放 23:00:13，领取 23:00:13 / 释放 23:23:34（GUI-RELAY-R9G6-A3-20261104.md）。未终止任何进程，未碰 native-run-01/save/writer.lock，未运行 baseline-import-r1。
- 产物：/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-10-r9g14-claude-dev-batch10-design/report.md、/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-10-r9g14-claude-dev-batch10-design/screenshots.json（1147 行）、/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-10-r9g14-claude-dev-batch10-design/screenshots-changed-vs-b9.json（261 张）、/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-10-r9g14-claude-dev-batch10-design/done.json、/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-10-r9g14-claude-dev-batch10-design/progress.md、/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-10-r9g14-claude-dev-batch10-design/acceptance.json、/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-10-r9g14-claude-dev-batch10-design/cont1/acceptance.json；/tmp 本批目录见报告第 8 节。
- 下一步：统筹核产物 → 独立 Claude A3 复验（按 screenshots-changed-vs-b9.json 分组）→ 统筹限定终验 → 用户决定 E2 与 SHA。

## 统筹工程核对（2026-11-11，已验证）

- 两个执行会话：7b628107（API 499 中断，exit 1，$5.95）与续做 cont1 a2920e8b（done.json status review，$4.08）；stream 模型均为 claude-opus-5-5，session 与请求一致；Write/Edit 路径只在 P/src/formal、P/tests/formal、O 内；Bash 未见 push/merge/reset/clean/stash/kill/add -A。relay.log：cont1 后 done.json 出现，未派 cont2。
- 5 个 commit cac665bb → a465e382（作者本机账户），git diff a500c270..HEAD 除证据目录外只有 src/formal 6 个文件、tests/formal 2 个文件（+334/−19）；指定路径工作区无未提交改动；无 push/PR/merge。
- suite-r3r9g14b10-r2：final-integrity sha256 24a80271…，pass=true、source_unchanged=true、head=a465e382。首次 suite-r3r9g14b10 FINAL False（1920-night 600 s 超时，限定复现未复现），原因未查明，记为风险，复验与终验需知悉。
- screenshots.json（sha256 f1011faf…）1147 行，统筹逐个重算 sha256：0 缺失、0 不符。与第九批按位置比：261 张变化（256 个不同 hash），886 张字节相同；261 张中 168 张在第九批复验看过，49 张沿用第八批复验，44 张沿用第七批或更早。
- E2 停止（7 处新增 ≥2 em 行尾），符合任务表“停下报告”边界；src 不含 E2。需用户决定。
- 无 Godot 进程；GUI 窗口已由续做者释放（23:23:34）。
- 下一步：独立 A3 复验 261 张（R/research/2026-11-11-r9g14-batch10-a3-review），单并发 + 自动续派。
