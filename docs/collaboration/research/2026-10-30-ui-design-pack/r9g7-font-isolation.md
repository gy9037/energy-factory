# R9g7 Noto 最小隔离 Godot 实验 — 执行交付 review

**结论：实验已执行，候选不能按现有 tight 直接接入。** 显式 plain 400/600 在本机 Godot 与隔离 PCK 中实际生效；现有嵌套 tight 丢失两者的 wght，回到默认100。plain 多个控件最小高超锁定行框，金额压力例超320预算。失败原样交设计/非参与者审查，不替换产品 fallback，不作独立验收或发布通过结论。

唯一执行者 Codex **gpt-6-astra/high**，session `01a1a071-9775-7920-99bb-616047351bf3`，term `term_566c9813-01ee-409c-8ac3-2c7a5a4106c4`。2026-11-04 22:14:49+08 接受排在R9g6检查点后；实际实验2026-11-05 08:43:49+08开始（审批等待后），各子进程自然结束，08:49:57+08本人核无Godot/Energy Factory及隔离home lock后明确释放GUI。没有冒认昨夜测试窗口持续有效。参与过R9g6及本实验实现，不是独立审查者，无子代理。

任务：[UI-IMPL-R3-R9g7-FONT-ISOLATION.md](../../tasks/UI-IMPL-R3-R9g7-FONT-ISOLATION.md)。前置R9g6固定源码/tests `9965ab3f0f3a61b4eb07b847989839e6e0b6dd6b`；文本证据提交 `f1e1ae231a6a34832267f75011767ae89e5b4b4c`。R9g6完整suite68479/0、新包及Windows/perf已先交review，详产品报告§35。本实验在研究目录独立保存，无新的产品commit/PR，无push/merge/发布；产品经济/content/占地/存档、fallback及候选release未改。

## 1. 固定输入与执行证据

根目录：[font-isolation-r9g7/](font-isolation-r9g7/)。原实验输入、引擎、模板及源码逐文件hash在[inputs.json](font-isolation-r9g7/inputs.json)，补图另有[plain-lay-supplement/inputs.json](font-isolation-r9g7/plain-lay-supplement/inputs.json)，没有覆盖原实验。

- 未改Noto变量原件17,772,300 bytes：`a3041811a78c361b1de50f953c805e0244951c21c5bd412f7232ef0d899af0da`；完整OFL hash `1c05c68c34f9708415aada51f17e1b0092d2cea709bf4a94cd38114f9e73d7d9`。未安装字体、未改二进制/静态化/子集化。
- 本地Godot实际版本4.7.2-stable官方，binary hash `c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf`。macOS模板`88df5e2e6fee99088699be66e6d42e4da4fb0c5619d054297d755a49558a4792`，Windows release模板`d34d36f3be1a6c49c56525ae86469b92e4f417ddf0b43cf00dd80c385c4b0562`。
- 原[project/main.gd](font-isolation-r9g7/project/main.gd) hash `09d92d145808780983a0122affabc2e4d0c91541fcd5dd1ab67aa3f7a4f2de83`，tight逐句沿用固定产品`src/formal/ui/r3_style.gd:164`算法：外层base_font=角色，top/bottom各−round(fs×0.2)，未给外层补wght、未加负spacing。
- 100是原文件默认Thin负对照，400/600显式FontVariation；embolden=0，FontFile.allow_system_fallback=false，fallbacks=[]。每项记录实际TextServer RID轴值，不凭文件名判权重。所有RID的face name仍可显示“Noto Sans SC Thin”，轴值与实际像素才是判据。
- 原最小矩阵7组字号/行框×3权重×2模式×6控件=252条，加6按钮/6金额控件共264条，另9预算度量；每次8张实际渲染PNG。editor与隔离PCK分别完整运行。控件为Label、Button、RichTextLabel、两行Label、紧邻两个Label；文本含“风力发电机 ✓ − 1,234.56”和“超温时每秒额外损失10秒寿命”。
- [r9g7-run.py](font-isolation-r9g7/r9g7-run.py)为原运行脚本归档；import/editor-run/export-pack/pack-run/baseline-import/baseline-export/baseline-run/export-windows各有argv/process/exit/stdout。均exit0、无脚本ERROR，只证明运行成功，**不证明布局/字体通过**。
- PCK从runtime-empty目录启动，不从项目目录加载字体；导出后实际FontFile.data hash与原字体一致、读取OFL逐字一致。旧固定语料861非空白码点各在100/400/600查glyph index均非0；这是该有限语料，不是所有Unicode或玩家输入覆盖。

API签名参考官方[FontVariation](https://docs.godotengine.org/en/latest/classes/class_fontvariation.html)、[TextServer](https://docs.godotengine.org/en/latest/classes/class_textserver.html)、[Label](https://docs.godotengine.org/en/latest/classes/class_label.html)；latest文档不是固定引擎行为证明，本报告结论来自上述本地binary/raw。

## 2. 确定失败：嵌套 tight 丢失真实字重

原始[pack-result/result.json](font-isolation-r9g7/pack-result/result.json)、[analysis-v2.json](font-isolation-r9g7/pack-result/analysis-v2.json)及[comparison-v2.json](font-isolation-r9g7/comparison-v2.json)。editor与PCK的264项实际字体轴及相同文本mask全部一致。

| 模式 | 期望 | 实际轴 | 栅格对照 |
|---|---:|---|---|
| plain | 400/600 | 分别`2003265652:400/600` | 42组400对600均不同；100对400也均不同 |
| 既有tight | 400/600 | `{}`，对应原件默认100 | 42组400对600均相同，且与100相同 |

原矩阵/预算中93控件不保留期望权重：84矩阵控件+3窄按钮+6金额行控件。此为测量得到的真实失败，不把退出码0写成93项通过。18px样本plain400/600字符串advance分别195/200；tight两者都188，与默认100相同。默认100本身保留作为正确负对照。

已实际目视[18px/24框](font-isolation-r9g7/pack-result/matrix-fs18-row24.png)及[24px/32框](font-isolation-r9g7/pack-result/matrix-fs24-row32.png)：上半plain字重有别，下半tight三列同为细体。原[预算图](font-isolation-r9g7/pack-result/budgets.png)的tight按钮/金额同样是100，不能用其“放得下”证明400/600布局。

## 3. 最小高、基线与墨迹

所有控件保留完整文本，不clip、不缩字、不扩大请求行框；Godot实际minimum使部分rect自行长高，这正是失败证据。以下为600角色单行Label，400的行高度量相同；tight列实际字重已丢失，仅作诊断，不能签600适配。

| fs/请求高 | plain ascent/descent/height | plain实际最小高 | tight ascent/descent/height | tight实际最小高 |
|---|---|---:|---|---:|
| 13/21 | 16/4/20 | 21 | 13/1/14 | 21 |
| 14/21 | 17/5/22 | **22** | 14/2/16 | 21 |
| 16/24 | 19/5/24 | 24 | 16/2/18 | 24 |
| 18/24 | 21/6/27 | **27** | 17/2/19 | 24 |
| 18/26 | 21/6/27 | **27** | 17/2/19 | 26 |
| 20/28 | 24/6/30 | **30** | 20/2/22 | 28 |
| 24/32 | 28/7/35 | **35** | 23/2/25 | 32 |

264项中96项minimum高于请求，均plain：21个TwoLine，另外五类各15。两行原默认行分隔未改。例18px/600 TwoLine请求`[1000,285,460,48]`，实际`[1000,285,460,57]`；样本文字像素bbox`[1001,291,235,47]`到y338，超过请求底333。单行同字号请求`[1000,90,460,24]`，实际高27，墨迹`[1001,96,198,18]`尚在框内；不能因可见墨迹未越界忽略容器最小高改变。

raw包含font ascent/descent、advance、Label.get_character_bounds、line_height、第二行首字框、RichText内容尺寸及逐glyph offset/size。`baseline_layout_prediction`明确是top/居中+ascent推导：例如上述单行111，两行首行306；**不是引擎隐藏baseline API的实测返回值**。真实字符框和PNG分开保留，不能把推导标成独立基线复验。

42对相邻Label样本的阈值墨迹间隙5–11px，未见相互重叠。这个有限结果不替代已失败的minimum/字重检查，也不证明所有语料、真实400/600 tight、任意多行均安全。analysis-v1的ROI曾包含控件上方白色说明标题；保留原analysis.json，新增v2从控件y开始排除标题。v2不测控件上方越界，原PNG/字符框/glyph offset仍是原始证据。没有用ROI修正清掉字重失败或minimum失败。

## 4. 窄预算及金额负例

按钮显式plain实际轴确认，水平预算包括指定padding：

| 文本 | fs/字重 | advance+padding | 预算 | 结果 |
|---|---|---:|---:|---|
| 场地总览 | 14/400 | 56+12=68 | 72 | 有限横向符合 |
| 暂停发电 | 18/400 | 72+24=96 | 104 | 有限横向符合 |
| 查看入门教程 | 18/600 | 108+24=132 | 168 | 有限横向符合 |

tight对应三例的CJK advance也相同，但实际权重100，不能记字重合格。按钮外框32只用于该宽预算实验，不代替前节各锁定高的结果。

原LAY图使用tight，预算数字却按plain600计算，故补了独立[plain-lay-supplement](font-isolation-r9g7/plain-lay-supplement/)：只将LAY标签/金额传入角色改为直接400/600，不改请求矩形/文字/字号/预算；原项目、图、数据全部保留。补图在editor与新PCK均实跑，六个LAY控件实际轴均正确。其源码/argv/hash独立；未将此附图添加到原Windows实验包。

[显式600实际PCK补图](font-isolation-r9g7/plain-lay-supplement/pack-result/budgets-plain-lay.png)已目视，左标签126+gap8+icon20+gap4=158，金额剩162：

| 18px/600金额 | advance | 总宽 | 320预算结果 |
|---|---:|---:|---|
| 1,234,567.89 | 111 | 269 | 横向符合 |
| 123,456,789,012.34 | 169 | **327** | **超7px，保留压力失败** |
| 9,223,372,036,854 | 159 | 317 | 有限横向符合 |

研究预审压力结果326.5/超6.5保持原文与raw；Godot这里327/超7为不同引擎真实结果，不强行舍入成6.5。压力金额实际控件`[558,650,169,27]`，请求`[558,650,162,26]`，右边727超过总框720。六个plain LAY控件最小高均27，**高于26**；横向符合也不是整行适配通过。

合法边界字符串来自R9g6 M07实际schema合法int64 microcoins `9223372036854775807`经产品格式化的整数金币。证据在产品`docs/verification/evidence/ui-layout/r3s1/r9g6/bounded/M07/r3s1.json`，World.validate/Dec.parse接受；不是已证明玩家可自然积累到的金额。压力例不是产品余额上限，不改金额精度或经济范围。

## 5. 导出、缓存和加载成本

[delivery.json](font-isolation-r9g7/delivery.json)、[costs.json](font-isolation-r9g7/costs.json)、[import-cache.json](font-isolation-r9g7/import-cache.json)保存原始值。字体PCK实际运行后资源hash/OFL一致、禁系统fallback且有限语料glyph齐全，plain400/600生效、tight失败同样复现。

| 测量 | 结果 |
|---|---:|
| Noto实验PCK | 13,310,364 bytes |
| 无字体最小基线PCK | 2,760 bytes |
| PCK差值 | 13,307,604 bytes |
| 字体实验导入缓存/无字体缓存 | 13,290,736 / 0 bytes |
| PCK运行FontFile加载 | 36.584ms |
| PCK运行8张渲染/测量总用时 | 894.000ms |
| static memory开始/结束 | 31,279,375 / 155,730,023 bytes |
| 结束video/texture memory | 21,907,409 / 15,479,329 bytes |
| 无字体基线4帧用时/static | 38.195ms / 31,190,455 bytes |

以上是单次隔离项目测量，不是全产品增量、强制冷缓存基准或纯字体成本；差值含脚本/语料/许可，多字号/权重图集及控制节点。没有优化模型或修改产品性能目标。

Windows隔离exe/PCK已交叉导出、MZ头与hash已核，**未在Windows运行**，不能声称Windows字形/缓存/性能或系统无依赖已通过。macOS PCK验证也不构成最终安装包/公证/双平台发布验收。完整字体许可实际在PCK内可读，未改授权文本。

## 6. 交接与下一步边界

状态review，交未参与者独立审查，再由统筹终复核。本执行者仅对执行证据负责。原失败、默认100负对照、压力字符串、旧分析及全部原图保留。

交原设计的具体问题是：**现有外层FontVariation必须保留显式角色轴才有资格再测真实400/600 tight**；当前实验并未实施“外层复制轴”等修复，不能声称该建议已经验证。即使后续轴保持修好，仍须重新核本报告给出的行高、多行、窄金额失败及实际墨迹，不可继续增加负spacing掩盖。任何产品全局接入另需新任务/固定SHA/完整矩阵与独立验收，不因本研究完成自动获准。

未完成/待外部：真实400/600 tight有效后的布局适配、Windows原生、产品同文视觉与完整语料/动态输入、最终字体批准及发布门槛。现用合法Regular fallback不动，COVER125/150等既有未决不关闭。GUI已本人交回，证据[gui-released.json](font-isolation-r9g7/gui-released.json)。本轮没有待审批命令。

协作回检：R9g6固定交付后才启动隔离任务；原图不覆盖，临时补图与原实验分开；审批等待和实际运行时间分别记录。发现并修正了后处理ROI包含标题的问题，修正仅分析，不改变失败断言或渲染证据。未自行改变需求地图/阶段、未代统筹分派或验收。本次为执行完成通知，无需回复；review及最终产品验收保持开放。
