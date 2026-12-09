# R9g7 字体隔离实验独立第一道审查

**结论：执行证据可信，三个失败均独立复核成立；不通过“可直接接入产品”的门槛。** 原93项嵌套tight轴丢失、96项plain最小高超框，以及显式600金额327>320均保留。可以将本审查作为统筹分派下一次最小隔离返修的依据；不能把实验执行完成、exit0或原始字体许可通过写成字体实现通过。

审查者 `/root/release_gate_audit`，实际模型 **gpt-6-astra/high**，thread `01a1a6c2-1b63-7810-80a4-d2f6fa780bb1`。本次自己的 rollout turn_context（2026-11-05T01:02:16.161Z）再次核实模型；接受时间及参与关系在 [acceptance](2026-11-05-r9g7-font-independent-review-acceptance.json)。我曾独立审R9d6前置候选并提出实验范围，**未参与R9g7实验实现、运行或产品实现，非盲审**。本轮仅读源、重算现有raw/图像、写独立报告；未运行Godot/GUI，不接管A3的运行窗口，不改实验/候选/产品，不spawn执行者，无commit/PR/push/发布。

## 1. 固定对象与审查覆盖

实际重读R/P AGENTS、[R9g7任务](../tasks/UI-IMPL-R3-R9g7-FONT-ISOLATION.md)、[执行报告](2026-10-30-ui-design-pack/r9g7-font-isolation.md)、inputs/findings/review-verification、原/补充main.gd、运行脚本、v1/v2分析脚本、原raw及导出/缓存/进程证据；P PROJECT与锁定协作规范沿此前实际读取版本继续适用。

| 对象 | 固定标识 / 独立结果 |
|---|---|
| 产品前置源码/tests | `9965ab3f0f3a61b4eb07b847989839e6e0b6dd6b`；执行交付HEAD `f1e1ae231a6a34832267f75011767ae89e5b4b4c` |
| 被审报告SHA256 | `1ede05b0882b1ecfa11021d3e6c81cfb4760ac5fa72212cab02ac4897c4c7a52`，与review-verification一致 |
| 原实验main.gd | `09d92d145808780983a0122affabc2e4d0c91541fcd5dd1ab67aa3f7a4f2de83` |
| plain LAY补充main.gd | `60ee42dd2cbe3cb995e997cc41ff21a3d009a1d95aa67c598f860a1513fd138d` |
| Noto原件 / OFL | `a3041811…9af0da` / `1c05c68c…73d7d9`，两项目均与前置候选/输入清单一致 |
| 原始证据manifest | 119项文件逐一核hash及大小，0差异；manifest本身hash与review-verification一致 |
| 输入/工具 | 原及补充各7份输入全部hash匹配；Godot二进制、macOS及Windows release模板hash匹配inputs |
| 原图 | **18/18逐张实际读取**并核hash，editor原8、PCK原8、plain LAY editor/PCK各1；未改图或用缩略拼图替代 |
| 导出 | 原PCK、Baseline、Windows exe/PCK及补充PCK核hash/大小；Windows有MZ头，未据此判运行通过 |

独立脚本 [recheck.py](2026-11-05-r9g7-font-independent-evidence/recheck.py)只读raw与原PNG，不导入/执行被审脚本，不调用Godot；结果 [recheck.json](2026-11-05-r9g7-font-independent-evidence/recheck.json)。源/图/manifest在审查结束前仍保持原hash。当前已跟踪的产品src/tests/assets/content及工程配置相对固定9965无diff；这只是限定路径复核，未宣称全工作树clean、未清理并行文件。

## 2. 三个失败的独立复核

### FONT-TIGHT-AXIS：确认93项失败

从 `actual_font_rids` 独立按OpenType tag `2003265652`读权重，结合此前已核原件默认100、embolden=0和原PNG，不使用面板标题/face name推定实际字重：

- 原每次raw共273条，其中**264控件 + 9预算行**；不能把stdout的rows=273都算控件。
- plain400/600实际RID分别含400/600；tight400/600的RID轴为空。字体名称仍可叫“Noto Sans SC Thin”，不否定plain实际轴值。
- 93项=7组×2个真实角色×6类控件的84项，加3个tight窄按钮与6个tight LAY控件。100负对照自身未误计失败。
- 按原PNG重新提取阈值墨迹并比较：plain的42组400/600均不同，100/400亦不同；tight的42组400/600、100/400全部相同。editor与PCK的264项RID权重、规范化像素mask逐项一致。
- 18px固定样本advance plain400/600=195/200，tight两者=188，与默认100一致；原图各字号下半三列也直观同细。不是只有metadata变化、实际渲染仍为600的情况。

代码 `project/main.gd` 的 `tight()` 外层只有base_font与既有上下负spacing，未指定外层轴；与固定产品既有算法一致。产品 `r3_style.gd` 从9d8到9965无diff。**结论仅为这份Noto角色与现有嵌套构造在固定4.7.2实测下丢轴**；未验证修复，不扩大为所有FontVariation/所有引擎版本通病。当前产品尚用合法Regular fallback，没有这次Noto替换，故不是当前候选已发生93个产品回归。

### FONT-LOCKED-HEIGHT：确认96项原失败及6项补充失败

直接比较raw `minimum[1]` 与 `requested[3]`，editor/PCK各得到96项，全部plain：TwoLine21，其余Label/Button/RichTextLabel/AdjacentA/AdjacentB各15。**96包含默认100负对照32项；真实400和600各32项，共64项**，不得将96都称为400/600失败，更不能跨editor/PCK累计成192个不同案例。

典型plain单行fs14/21→22，fs18/24或26→27，fs20/28→30，fs24/32→35。18px/600两行请求48，实际57；原图可见底行超请求框。单行墨迹偶尔仍在框内，也不能消除实际最小高改变造成的容器排版风险。实验custom_minimum_size是**下限而非硬裁剪上限**，所以让引擎长高并记录是有意义的失败证据，不能把长高后的rect当批准新定值。

plain LAY补充只替换6个caption/amount的字体传入为直接400/600，文字、字号和请求rect未改。六项RID均正确，但均高27>请求26。补图仍保留6个按钮，因此总计12控件；其中3个tight按钮仍丢轴。**“六个LAY真字重”不等于补图全部控件通过。**

### FONT-LAY-PRESSURE：确认327>320，原压力例不删除

原预算图的LAY控件用tight，实际为100；原预算数却按plain600求advance。报告正确补做独立plain LAY图/PCK，未覆盖旧图；本审查使用补图/raw确认：

- 标签126 + gap8 + 图标20 + gap4 =158；数值预算162。
- `123,456,789,012.34` 的实际600 advance169，总327，超7。金额请求 `[558,650,162,26]`，实际 `[558,650,169,27]`，右727超过总框右720；原PNG可见末尾越界。
- `1,234,567.89` advance111，总269；`9,223,372,036,854` advance159，总317。两者仅横向在预算内，仍有27>26高失败，不能签整行通过。
- R9d6 Pillow预审326.5/超6.5保持历史结论；Godot327/超7是不同引擎的实测，不应强制凑回6.5。
- 实际读取R9g6 M07记录：int64 microcoins `9223372036854775807` 对应格式化文本 `9,223,372,036,854`。这是schema边界fixture出处，并不证明玩家自然积累。压力长小数不是产品余额上限；本审查不据压力数修改经济、精度或存档。

## 3. 分析修正没有消除失败，仍有测量限制

v1保留于analysis.json；v2仅将像素ROI上边从控件y−12改为y，排除其上方白色标题，并新增局限说明。原PNG/raw及两版源码/分析均在manifest中，独立核hash通过。

| 每次原运行的统计 | v1 | v2 | 解释 |
|---|---:|---:|---|
| 字重失败 | 93 | 93 | 失败ID集不变 |
| minimum高失败 | 96 | 96 | 失败ID集不变 |
| 阈值墨迹超请求框 | 57 | 16 | 去掉标题污染；不能把减少41当实现修复 |
| 相邻Label墨迹重叠 | 0 | 0 | 仅此有限语料/阈值/矩形 |

我从18张原图中的对应控件重新计算，原264项v2 bbox和mask均0差异；42对Adjacent间隙5–11px，与报告相符。v2从y开始，**不能测上方越界**；阈值也不覆盖所有抗锯齿边缘。不能用该mask签任意Unicode、多行或真实400/600 tight都安全。以后需要在无标题污染的隔离区域保留上下边界，不能直接以此次v2没报上越界结项。

`baseline_layout_prediction`是按控件顶点/居中与font ascent推导，代码与报告均明示；它不是独立测得的引擎baseline返回值。实际字符框、第二行首字框、glyph offset/size、PNG存在，可以继续核对；本审查不把推导升级为独立引擎基线测量。

## 4. 导出与成本证据能证明什么

12个子作业（原8、补充4）的argv/PID/start/end/stdout/exit均存在且exit0、errors为空；本轮没有重跑。plainPCK在`runtime-empty`用`--main-pack`运行；raw报告FontFile.data hash/OFL原文匹配，`allow_system_fallback=false`、fallbacks=0，100/400/600各861个glyph index非0。源码明确禁止系统fallback并加载`res://`资源，plain实际RID与图像一致。这支持**隔离PCK中的有限语料真400/600与资源/许可可读**，不证明当前产品包已接入。

Windows exe/PCK只有交叉导出，无Windows运行进程/raw；补充plain LAY也未进入原Windows包。保留not-tested，不能让原WindowsAgent拿旧实验包宣称已验证最新补充或未来修复。

独立核PCK 13,310,364、baseline2,760、差值13,307,604字节；cache13,290,736字节。PCK原raw load36,584µs、total894,000µs等成本值可追溯，但都是一次隔离实验，包含脚本/语料/控件及多个字体图集，不是纯字体内存增量、强制冷缓存或全产品性能验收。此处不借成本数字放宽已有性能门槛。

## 5. 交原设计与原唯一执行者的最小后续

**先消除实验构造丢轴，再判断真400/600的tight布局；不要现在就改行框或全局换字。** 下面为可派任务范围，仍由统筹实际分派、接收后记录，不冒称已开工。

1. 原执行者 `term_566c9813-01ee-409c-8ac3-2c7a5a4106c4` 在新隔离续版目录，只处理FontVariation最终角色轴保持。可验证“外层显式保留wght”或“同一层同时指定原FontFile、wght及既有spacing”这一最小构造；两者都是待实测假设，不是本报告实现/批准过的修复。不得改原字体字节、字号、既有spacing数值、26等行框、金额格式/语料；保留原默认100和旧失轴tight为负对照。
2. 第一停止点：新400/600 wrapper的实际RID必须含对应轴、embolden0，400/600及100对照的像素须有相应区别，editor/PCK一致。若仍不成立，交raw，不推进产品。不要求为了此实验先生成静态字体或重做字体候选。
3. 轴成立后才复测原7组×3权重×2模式×6控件、原窄预算和plain LAY三金额；逐ID对照旧93/96，分别报告轴问题消失和还存在的min-height/墨迹/相邻两行问题。阈值ROI要能检查上方且不混标题；持续保留`baseline_layout_prediction`的推断标签。新实验完整导出PCK，真实运行，保留原失败目录。
4. 原设计 `term_3bf3e085-0458-4e54-989c-b678c5b2dd36` 可立即收下确定数值作设计输入：plain18/26为27、20/28为30、24/32为35；LAY320压力327、合法边界样本317。**先维护已锁字号/行框，不因plain失败提前认定真600 tight必然失败。** 待轴保持后的测量到齐，只对仍失败的具体角色/控件出定点方案；不得追加负行距、缩字、裁字、改价格/精度或把压力例删掉。现有压力例保留为负对照；产品必须覆盖的是实际批准格式/数据域，需明确两者区别。
5. 新隔离续版仍由未实施者独立审查，再统筹复核。实际Godot/GUI窗口交原A3/统筹安排，不与其运行冲突。Windows若要补运行，接收**新固定实验包及manifest**；原包不能代替。即使隔离续版通过，产品全局接入另立受控任务，固定源码/包、完整页面状态/缩放/双平台与用户字体视觉批准仍需完成。

## 6. 结案边界

本次第一道结论是**“失败证据核实，可以交返修”**，不是“字体实验验收通过”。任务与原报告保持review/needs-fix语义；我未改其状态。来源许可预审有效，但发布字体门槛、当前产品fallback、COVER125/150、地貌/G1、用户当前SHA批准及其他发布项均未被关闭。

本报告和[独立证据目录](2026-11-05-r9g7-font-independent-evidence/)是本次新增产物；原119项文件与18图未变。无需用户额外视觉批准才能做这次只读审查；下一步是统筹将确定失败按上述最小范围交回原设计/原执行者，持续验证而非停在“等待字体批准”。
