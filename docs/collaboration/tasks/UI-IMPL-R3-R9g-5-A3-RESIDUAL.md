# R9g-5：A3 R9g-4 确定差异返修

- 状态：review；2026-11-04 执行交付，待独立A3、PM及统筹验收。原分派统筹 OpenCode `concertcalendar/gpt-6-astra`；用户明确授权恢复并实际分派。
- 唯一执行者：现有 Codex GPT `term_566c9813-01ee-409c-8ac3-2c7a5a4106c4`；结束模型切换交接后恢复执行职责，不并行统筹。
- 工作树：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`，现有 `feature/ui-design-pack-r9`；基线产品 `8a55224317a16254942b328dba9b38382a94f29a`，分派前 HEAD `29580c05a70624e87451ca5437ccb7b26d4239de`。
- 输入：`research/2026-10-30-ui-design-pack/a3a-r9g4.md` §3–5；同目录 `acceptance-final-evidence/a3a/r9g4/findings.json`、`review-results.json`、`fixed-source-excerpts.txt`、原像素对照板；R9d4 `r9-design-a3-response.md` 及所引 R9d3；报告 §31。逐项核固定源码/设计/实际图，不沿用旧轮 FAIL 数代替分析。

## 已授权修正（按优先级）
| ID | 交付标准 |
|---|---|
| G4-RISK / P1 | A-02 1280@125/150 摘要包含真实风险类型和直接后果（热损坏/寿命损失以权威规则为准）；80px风险框首两行各24、底部24详情入口；全文与固定动作保留，不只截首句。 |
| G4-TOOL | 消除 spacer/HBox 双重间距；工具条左padding12，建造态随地图列；按钮固定间距8；验证100/125/150及六标签，不随字号误放大。 |
| G4-CHIP | 100%土地说明净地图下距12、宽屏左距14，按R9d3实际控件rect核对。 |
| G4-GUIDE | 1280高缩放教程按钮条顶+68=640、高36；文本左padding12，消除额外3px。 |
| G4-EXP-CAPTION | 两行分别落实24/26/28行框、垂直居中；不能仅把整Label高设两倍；核原像素文字行带与rect。 |
| G4-MONEY-BUTTON | EXP-02“确认购买 · [正式金币图标]真实报价”成组居中，图标与数字间4；完整点击/焦点/禁用行为保留。 |
| G4-REG-ICON/Y | 启用费图标16/18/20；1920@100卡行y222/566；不误改已批准纯底卡片。 |
| G4-LAY-SURFACE | 采购卡surface.card渐变#1A2A32→#13222A，边#344C56/r9；保持已修行框/底栏。 |
| G4-LAY02-SHADOW | LAY-02启用surface.modal外阴影(0,24)/70/黑60%，遮罩不替代阴影；其他确认消费者回归。 |

## 验证与交付
- 先逐差异定向修复/截图实看/测量，记录预期→实际→源码→截图；保留精确断言，不以放宽测试获得通过。一次小批核实后再完整suite，避免仅8张spot-check漏掉共享组件。
- 固定新产品SHA；完整suite/source_unchanged、0经济/content/占地/存档契约diff；新SHA重拍156普通+12六场地=168要求图及原24补图，清单去重、完整路径/SHA/场景元数据；不复用旧图证明新实现。
- 输出报告 `P/docs/verification/UI-IMPL-R3-S1.md` §32、证据 `P/docs/verification/evidence/ui-layout/r3s1/r9g5/`、独立suite目录、候选 `R/release/2026-11-04_ui_r9g5_candidate/` 与SHA256SUMS、导出冒烟/probe/走查。
- `P/docs/verification/UI-IMPL-R3-R9g-5.done` 仅在交付齐全后标review，列产品/证据SHA、实际覆盖、未验证和blocked；中断则任务写blocked，不伪造完成。P/R含义为上方绝对工作树/研究根。
- 交付后由原独立A3 `term_4a40a9ff` 锁新SHA复验，统筹核源后实际派发；旧watcher已退出，不能假称自动接力已武装。

## 边界与待决
- COVER仅F01/1920@100已批准；125/150灰带、8条E安全边距、r0映射继续未决，由设计/PM独立补充证据；不擅改缩放/安全边距/旋转语义，也不因此停可独立修正项。
- 600 Regular fallback仅本轮P2许可，发布前合法400/600字体与跨平台复验门禁保留；地貌/G1用户最终批准、特殊状态/真实运行未覆盖仍公开。
- 不改经济/content/占地/存档，不push/PR/merge/发布、不自验、不清理历史未跟踪/删除证据。精确模型/session、接受时间、开工证据和问题回写此任务。

## 执行接受与开工

- 接受时间：2026-11-04T08:51:55.233886+08:00。实际模型 Codex / GPT-6（当前会话）；终端 term_566c9813-01ee-409c-8ac3-2c7a5a4106c4，服务端独立session UUID不可得。唯一产品执行者，模型切换交接已结束，不代统筹。
- 已实际读取本任务与产品AGENTS.md；git log核实HEAD29580c05a、固定基线8a5522431。开始逐项读取A3 findings、固定源码片段/R9d4与原图，先处理G4-RISK；不等待既定修正再批准。

### 执行进展 2026-11-04T10:04:18.942658+08:00

- 已核固定源码/权威热量规则、R9d4及6张旧版原像素对照板；完成G4-RISK与共享组件定值修正。风险80px摘要保留风险及后果，完整原文通过既有只读确认弹窗展示，Esc/关闭返回详情入口，无命令/存档变更。
- 产品固定提交 `6eae982d134e82879882cc9f3df3ac3378c7ee49`；8个UI/测试文件，未改COVER/field_view、经济/content/占地/存档或字体资源。
- 小批q3：2391/0、60图；q5：1771/0、48图，含风险详情关闭/Esc/焦点；q7规定headless行为570/0，含原生购买按钮点击/焦点/禁用。q6额外window行为模式有2个经营计时失败，保留诊断，不改断言；q7正常规定模式复验通过。
- 已实际启动 `/private/tmp/r3s1/r9g5-pipeline.py`，完整suite独立目录 `P/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g5a/`；该命令已获沙箱外Godot运行批准。完成后继续固定版本截图/导出/probe/walkthrough，当前尚未交付review或自验。

### 固定版本修正 2026-11-04T10:38:26.430643+08:00

- 原像素补测发现 EXP caption 100/150 行步长为25/29而非24/28：Font.get_height与Label实际中文成形行高差1。旧 `suite-r3r9g5a`主动中止，`aborted.json`保留原因/进程/原始source_unchanged；不冒充FINAL PASS。
- 改用Label实际行高并在排版后更新spacing；风险摘要同样按真实行高。q9强化断言曾报24处失败，修后q10六组合原像素同字形位移24/26/28；q11昼夜48图1687/0。未降低断言。
- 新产品固定SHA `c0b33543893c15a4f29e82ba5790f33eaa27b26f`（保留6eae982d1），完整 `suite-r3r9g5b`已启动；后续新图/包均锁此SHA。

- 对上段“suite中止”的精确更正：核磁盘证据发现旧6eae982d1的suite-r3r9g5a已完成22 jobs / FINAL true；当时中止的是后续专用pages生成流水线。suite未覆盖中文真实行高，故不据此交付通过。`r9g5-attempt-a/`保留其targeted及未完成pages；`aborted.json`记录实际停止命令，新的r9g5目录严格新建，避免混用旧SHA证据。

- 新SHA suite-r3r9g5b的R3S1截图job在600s被终止：已生成325/414，stdout无FAIL、无SCRIPT ERROR，结果未完成，准确记timeout/exit -9，不记通过。已只读确认仅一个Godot验证进程。后续普通suite继续完成；超时大截图job将按窗口×昼夜四段补跑，仍每段600s、同一固定runtime/源码/全部断言，核场景标签集合无遗漏。原始FINAL/失败保留，恢复结果另写recovered-integrity.json，不覆盖原证据、不降低断言。实际命令 `/private/tmp/r3s1/r9g5-recover-suite.py`，已请求并获得运行批准后执行。

- 原suite已结束：21/22 jobs通过，R3S1-shot单项timeout；S4-shot20775/0、ZH1017/0，source_unchanged=true。原始FINAL false保留。恢复脚本已实际启动R3S1按窗口/昼夜四段完整补跑；不会重标原超时为通过，另以完整标签集合及最终recovered-integrity交证据。候选整理等待器原因原FINAL false退出，已按恢复证据门禁重新启动，尚未写done。

- 补跑已完成：1280-day3321/0、1280-night3193/0、1920-day3273/0、1920-night3141/0；105+102+105+102=414个唯一场景，与完整base索引一致，无遗漏/额外/重复。`recovered-integrity.json`=pass true、22逻辑jobs、67331checks、source_unchanged=true；原timeout/FINAL false不覆盖。已实际进入新SHA专用targeted/截图/导出流水线。

## 执行交付 review — 2026-11-04T11:40:10.322794+08:00

- 实际执行模型：Codex / GPT-6，唯一产品执行者；term_566c9813-01ee-409c-8ac3-2c7a5a4106c4；接受时间2026-11-04T08:51:55.233886+08:00。无子代理，不代统筹，非自我验收。
- 产品SHA：`c0b33543893c15a4f29e82ba5790f33eaa27b26f`；证据SHA：`75d3e7cd5f1f9c63dc3d8733a572c98879e70af0`；done提交：`9e9e05498e6f0739fab6f7f5f40cf1408c50f118`。保留6eae982d1及原WIP/历史提交；之后两提交只含证据/文档，产品源码无新增diff。无push、无PR、无merge、无发布。
- 完成G4-RISK及其余9类确定差异；600 Regular fallback不变。详情为既有只读弹窗，全文/关闭/Esc/返回焦点/world不变均验证；原生购买按钮真实点击/焦点/禁用保留。
- 完整22逻辑jobs67331项检查完成、0最终断言失败、source_unchanged=true。原R3S1-shot600s超时/FINALfalse保留，四分段仍每段600s与全部断言，合并414唯一场景完整。定向camera570/0、A11026/0、art337/0；B04保留214/3，失败名称与基线一致。
- 新SHA专用pages6087/0、156图；terrain4371/0、153图；309图哈希0差异。审查清单156+12+与原A3相同24补图=192唯一场景/路径；原生像素caption36组合与采购渐变12组合补测；17张整屏+21对照板148区域（132唯一原图）执行者实看，明确不是192张全屏独立验收。
- 固定runtime对Git blob0mismatch，28既有UID输入披露；相对基线/c9dfde6b经济/content/占地/存档契约0diff；field_view/地貌/G1/字体资源无改动。
- 报告：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/UI-IMPL-R3-S1.md` §32（1475行起）。证据：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g5/`；完整suite恢复入口：同级`suite-r3r9g5b/recovered-integrity.json`。
- 候选：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-04_ui_r9g5_candidate/`；固定SHA git archive导出。smoke及demo副本smoke exit0；1280/1920 probe各23/0、昼夜walk各49/0；运行日志无ERROR，codesign exit0、7/7交付哈希一致，demo与R9g-4同字节。
- done：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/UI-IMPL-R3-R9g-5.done`，明确review/未Ready/未发布。
- 仍保留：125/150灰带8条仅V/T/E；E安全边距8条blocked；r0；600 fallback及发布字体门禁；地貌/G1用户批准、独立A3/PM/统筹验收、Windows/英文/离线性能/真人首玩/公证。原B04三项不关闭。
- 下一步由统筹核源后实际派原独立A3复验；本执行者未代派、未宣称旧watcher已武装。无新增用户决策请求。执行交付通知，无需回复；不等同项目上线交付。

## 用户要求持续推进后的后续修正

2026-11-04T13:05:53.945798+08:00: R9g-5原交付仍review，原done/包保留。用户已直接要求持续推进验收缺口，唯一原执行者已接受并实际修复R9d5既有定值E8/r0、诊断并补强B04；后续任务见 `tasks/UI-IMPL-R3-R9g-5-CONTINUATION.md`。新产品固定 `0ad4c1de9d3462ee2bd36e51d8dce9372a194519`，suite-r3r9g5c实际运行中；待新证据/包交review，不以原done签新版本，未代统筹或自行验收。COVER范围问题异步待用户答复，guard未扩。

2026-11-04T14:42:06.831236+08:00：续跑交review，最终源码 `8af91255edcef82969acde08a391890f90889cce`、证据 `ffdde95abc2f02f36ef298df7357264b799b0754`，新候选 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-04_ui_r9g5c_candidate`；§33及`UI-IMPL-R3-R9g-5-CONTINUATION.done`已写。原本任务/§32交付保留，未独立验收。

## 2026-11-04 新统筹验收接力

用户授权新唯一统筹Codex openai/gpt-6-astra/thread01a1a640-708b-7523-b70d-ee432f591134。已核旧统筹空闲、HEAD f8ea99d5、固定源码9d8a3f20和新包/图hash；本任务review不关闭。原独立A3于19:16:54实际接受新固定版本任务，thread01a19c3e-52f7-7951-b3a7-f4fc51a728ed并读源回写；见tasks/UI-IMPL-R3-R9g5d-INDEPENDENT-ACCEPTANCE.md及acceptance-start.json。唯一产品执行者不变，后续确定差异仅返原term_566c9813。原生鼠标和完整逐图/特殊矩阵尚未验收，所有发布门槛保留。
