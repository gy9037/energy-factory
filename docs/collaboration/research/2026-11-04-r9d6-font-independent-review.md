# R9d6 字体候选独立第一道预审

**结论：候选研究在其声明范围内通过独立预审，可由统筹将 Noto 原始变量字体交同一产品执行者做最小隔离 Godot 实验。此结论不批准全局替换，也不关闭产品字体发布门槛。** IBM 保留备选，当前缺字符且600数字并非严格等宽，不可原样作为完整发布方案。未发现需要阻止 Noto 隔离实验的来源、文件完整性或研究度量错误。

接受时间 2026-11-04T21:58:06.228345+08:00；审查者 `/root/release_gate_audit`，实际模型 gpt-6-astra，thread `01a1a6c2-1b63-7810-80a4-d2f6fa780bb1`。模型依据本会话 rollout turn_context；未参与候选设计、字体制作或产品实现。此前工作仅为发布门槛/英文前置只读审计。非第三方盲审；本次自行编写的审计脚本仅复核证据，不是字体或产品实现。[接受记录](2026-11-04-r9d6-font-independent-review-acceptance.json)。

实际重读 R/P AGENTS、P PROJECT、[任务](../tasks/UI-IMPL-R3-R9d6-FONT-PREFLIGHT.md)、[字体决定](../decisions/2026-11-03-r9g2-cover-and-600font.md)、候选报告/done/verification、两份许可原文、manifest/metadata、三个测量脚本、固定源码/语料/原始结果和三张 proof。规范及协作补充按此前已读的锁定版本继续适用。没有运行 GUI/Godot、没有改候选或产品，没有安装字体/依赖、没有 commit/PR/push/发布。

## 1. 固定对象、原文与完整性

被审报告：[r9d6-font-preflight.md](2026-10-30-ui-design-pack/r9d6-font-preflight.md)，SHA256 `995812ee68ea21e6c97985526adc80c6bed9cbb42adca0c48a9d9b49d0f26ead`，与 done/verification 一致。源码固定 `9d8a3f207a517508455dbe0f59599f87ea39e5ba`，六份快照逐字节与 git 对象一致；R9g6 后续源码不在本次结论内。

| 原始候选 | 独立本地 SHA256 | 固定官方对象回核 |
|---|---|---|
| IBM Regular | fc42109cec4e0af7efd4d4d7f6de138d00e87b8b48987432808e43af33580530 | IBM/plex@48e8676114c04f29033b4b53da4ec579f8846297，blob 1154023e8b481c29709db6b82e66d5920d7bf0e6，一致 |
| IBM SemiBold | de742347a08883a5dc8328da496e45e7b661900204e307cfa4c07920a403b260 | 同 commit，blob 7a808849a3291075f096b66a8d2bc706c13cc98b，一致 |
| Noto variable | a3041811a78c361b1de50f953c805e0244951c21c5bd412f7232ef0d899af0da | google/fonts@a85815a42757630ce188fdad368c2dfc444d4773，blob fb0637bafbcd804fe32152370a1225990745b4bc，一致 |

通过 `gh api` 独立读取三个官方固定对象并重算 Git blob SHA1/大小，未只信候选提供的 tree。六份下载文件及两份研究 ZIP 的 SHA256/字节数均匹配；研究 ZIP 不代表 PCK/安装增量。官方对象原始摘要见 [official-objects.json](2026-11-04-r9d6-font-independent-evidence/official-objects.json)，计算结果见 [official-and-visual.json](2026-11-04-r9d6-font-independent-evidence/official-and-visual.json)。

先读本地原文，再从固定官方 URL 重新获取 [IBM LICENSE](https://raw.githubusercontent.com/IBM/plex/48e8676114c04f29033b4b53da4ec579f8846297/packages/plex-sans-sc/LICENSE.txt) 与 [Noto OFL](https://raw.githubusercontent.com/google/fonts/a85815a42757630ce188fdad368c2dfc444d4773/ofl/notosanssc/OFL.txt)，均逐字节匹配候选。OFL 1.1 允许随商业软件打包分发，副本须保留版权及许可，字体不能单独售卖。IBM 保留名 Plex，Noto 原文保留名 Source；修改版的命名和作者背书限制不能忽略。此轮审的是未改写原文件；后续静态化、子集化或转格式不能自动继承“原件未改”的结论。现有报告对此没有遗漏或错误放行。

线上 IBM 页面读取曾 cache miss；后以官方 raw 成功取回原文。一次 Python 子进程 gh 请求被本地代理沙箱拒绝，已用获准 `gh api` 只读命令成功复核。没有向用户索取新远程权限、修改服务或触及凭据。

## 2. 独立重算结果

复算脚本 [recheck.py](2026-11-04-r9d6-font-independent-evidence/recheck.py)不 import 候选脚本，避免原脚本导入时重写候选证据。自行按固定 git 树重建语料、读取 SFNT 元数据/优先 Unicode cmap12、调用现有 Pillow/RAQM 明确轴值重算；输出只进本审查目录。结果 [recheck.json](2026-11-04-r9d6-font-independent-evidence/recheck.json)。

| 项目 | 独立结果 |
|---|---|
| 语料 | 2091 条含中文双引号片段、861 非空白码点，与原始列表含路径/行号完全一致；这不是2091个可见UI或Unicode全集 |
| 静态 IBM 字重 | OS/2 400/600，fsType=0；真实独立原文件，无需合成粗体 |
| Noto 字重 | OS/2默认100；fvar wght=100/100/900，命名实例包含400/600；两个显式轴值的同文 raster mask 不同，未以默认Thin冒充400 |
| 字符覆盖 | Noto覆盖上述861码点；IBM两face均缺 `§ ‹ − ▶ ✓`，与交付一致 |
| 20px数字 | Noto400每字11.09375px，600每字11.59375px，各自等宽；IBM400每字12.59375px，600的3为12.578125px、其余12.59375px；tnum结果一致 |
| 测量重算 | 1240条候选文本的宽度/墨迹bbox/度量和、12行框、9宽预算：0差异；未把PingFang基线当产品fallback复现 |
| 原始度量 | Noto hhea 1160/−288/0、typo880/−120/0；IBM hhea/typo880/−120/1000，原始lineGap确为1000 |
| 证据不变 | 审查前后候选目录全部文件hash一致；未覆盖历史结果 |

实际逐张读取 `same-text-14-16.png`、`same-text-18-20.png`、`noto/same-text.png`：可见400/600层级区别；IBM数学负号方框仍存在；Noto负号、勾号与英文数字样本可见。它们是宽列独立 proof，**不是产品控件截图或全页视觉通过**；没有批准字体最终视觉。

## 3. 必须随候选继续携带的风险

1. **Noto行距仍未验。** 18px默认度量和27，20px为30。固定 `r3_style.gd:164–170` 的 tight 每侧 −round(fs×0.2)，算术后分别19/22，而语料墨迹并集可到21–25。单行控件可能借原行框容纳，但连续文本是否重叠、基线是否越界、容器最小尺寸是否变化，不能由该减法证明。报告已经标为推断；本审查进一步要求两行相邻墨迹检查，不能新增负spacing掩盖。
2. **长金额失败保留。** 18px/600压力数 `123,456,789,012.34` 与标签、图标、间隔合计326.5，内宽320，超6.5px；不是产品金额上限。真实可达边界需从锁定格式化/数据范围选样。不能裁字、减精度、改经济或把压力样本删除后称全覆盖。
3. **文本度量不同引擎。** 重算在同一 macOS Pillow/FreeType/RAQM 环境验证可复现性，没有构成跨实现或跨平台一致性。cmap可映射与独立proof可显示，不证明 Godot 最终导出无fallback、所有动态/玩家输入均有字。
4. **同角色固定字重。** Noto400/600数字宽度不同；表格/金额使用约定角色，不能在同一数值内任意混字重。IBM的1/64px差异是真实测量，虽然很小，也不能声称严格等宽。
5. **运行与发布证据未产生。** 两实例并不等于两个静态文件。Godot实际轴、嵌套FontVariation、缓存、导入、导出、启动/内存、许可入包、Windows无开发机字体依赖都待测。当前合法Regular fallback不因本预审被替换；英文S5b中文门禁、用户SHA/地貌/G1批准均保持。

这些是候选转引擎验证的明确约束，不把报告已经披露的未执行事项重标为执行失败。未发现需设计者先改文件才能进行隔离实验的重大证据缺陷。

## 4. 交同一执行者的最小隔离 Godot 实验范围

由统筹实际派回原 `term_566c9813-01ee-409c-8ac3-2c7a5a4106c4`，不新建主要执行者；安排在其 R9g6 当前交付检查点之后，避免把两个改动混入未固定候选。此处仅是具体任务建议，未声称本人已接收。

- **隔离对象**：在独立新实验目录创建最小 Godot 项目，锁现用4.7.2二进制及模板hash，复制这份未经改写Noto原文件和OFL（前后核hash）；不打开/导入P、不换全局Theme、不改release或现行定值。记录实验源码hash、命令、退出码及raw。
- **资源证明**：从同一原文件显式创建400/600角色，记录实际字体资源/轴/字形查询和embolden=0；加入默认100对照以捕获漏配。再通过与固定源码相同的 `tight()` 包装分别测角色，确认外层包装没有丢失内层wght；不得仅凭资源文件写了600就记成功。
- **最小控件矩阵**：Label、Button、RichTextLabel及一个两行/相邻两行文本容器；字号13/14/16/18/20/24，适用行框21/24/26/28/32，plain和既有tight分别记录ascent/descent/height、字符串advance、combined minimum size、实际rect、baseline/墨迹边界。文本使用现有语料中的长名称、`✓ −`、逗号/小数金额、风险摘要和连续两行。图像需要真实渲染阶段才能签视觉，headless数值先做不抢GUI。
- **窄预算与负例**：72px“场地总览”、104px“暂停发电”、168px“查看入门教程”、LAY内宽320金额行；同时保留超6.5px压力例，区分预算复现与产品可达状态。禁止缩字/裁字/擅加负行距或改行框。
- **隔离导出核查**：小项目导入后再导出，验证字体/许可实际入包、运行不靠系统字体、400/600仍生效；原文件大小只作输入，记录实际PCK/缓存增量。Windows工作包可先准备，实机未跑仍待验。当前测试不需要完整游戏存档，也不应触碰默认用户档。
- **交付门槛**：若显式轴丢失、默认100被误用、glyph缺失、行框/两行冲突，交具体字符串/字体度量/rect/raw给设计/PM；不扩大任务改动。即使小项目通过，也只允许后续受控接入评估，全局接入仍需新固定SHA、产品矩阵和非执行者验收。

实验方案不需要先取得最终字体视觉批准才可做证据准备；但它也不替代产品字体层级/字距视觉批准。产品实际替换与发布门槛关闭另依职责和证据完成。本审查未执行上述实验。

## 5. 交付状态

本次候选第一道预审通过，交统筹终复核。未自行修改原任务状态/done、未替设计签最终视觉、未替原A3签产品验收。字体发布仍是 open：Godot真实400/600与布局、双平台、无系统依赖、包/缓存/性能及完整许可入包、产品同文视觉和当前固定版本批准均待验证。

证据目录：[2026-11-04-r9d6-font-independent-evidence](2026-11-04-r9d6-font-independent-evidence/)。可复算命令：`python3 research/2026-11-04-r9d6-font-independent-evidence/recheck.py`（从研究根运行，读候选/固定git，写本审查目录，不运行游戏）。本次没有产品commit/PR。
