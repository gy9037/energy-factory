# R9d6 发布字体候选预审

状态：**review / 候选交付，字体发布门禁未关闭**。2026-11-04。本项仅设计准备；未实现、未独立验收、未统筹、未发布。

建议先验证 **Noto Sans SC 的真实 wght=400 / 600 实例**，IBM Plex Sans SC 静态400/600保留为备选。Noto 在本次字符集覆盖和等宽数字上更合适；它仍有默认行高与 Godot 接入待验问题，不是“直接替换即可上线”。未等待 COVER，未变更其决定。

## 1. 身份、固定基线与现用缺口

- 实际执行：Codex（系统指示基于 GPT-6）；精确服务模型后缀未暴露，`CODEX_MODEL` 为空，不能编造。
- 实际 thread/session：`01a18ba8-2388-7d23-89b5-46df2a28e41b`，本次由环境中 `CODEX_THREAD_ID` / `CODEX_SESSION_ID` 核实，见 [身份证据](font-preflight-r9d6/runtime-identity.json)。任务登记的 `term_3bf3e085-0458-4e54-989c-b678c5b2dd36` 仅为分派终端映射，未当作运行 session。没有查询协调会话或 orchestration。
- 13:39:45 UTC 实际接受并写入任务；初始记录“session 未暴露”是当时状态，此后由上述环境键补证。唯一统筹仍为用户指定 `thread01a1a640-708b-7523-b70d-ee432f591134`。本执行者不自签验收。
- 产品只读固定 `9d8a3f207a517508455dbe0f59599f87ea39e5ba`。源码快照在 [fixed-source](font-preflight-r9d6/fixed-source/)；完整读取路径/hash见 [inventory](font-preflight-r9d6/fixed-source-inventory.json)。未拿并行 R9g6 可变工作树充当此基线。
- **已验证（源码）**：`src/formal/ui/r3_style.gd:207–214` 的 `bold(base)` 实际返回 `base`。其说明登记 macOS/Godot 的 PingFang Regular 回退和缺少随包600；`formal_main.gd:629–632` 创建 Theme/默认字号，没有指定一个随包中文字体。固定树没有 `.ttf/.otf/.ttc/.woff/.woff2` 文件。未找到独立随包字体来源登记；11-03 决定与该段注释是现有缺口记录，不是可再分发授权。
- `r3_style.gd:164–170` 的 `tight()` 和 `layout_dialog.gd:797–810` 已有上下各 `−round(fs×0.2)` 的字体行距调整，**不是字形缩放或假粗体**。换字体后要复核这些调整，不能直接推断仍正确。
- 权威约束沿 [11-03决定](../../decisions/2026-11-03-r9g2-cover-and-600font.md) 与 [R9d4 §4](r9-design-a3-response.md#4-a3-r9c-p2-01全局字体渐变按钮和图标token)。当前合法 Regular fallback 保持原样；R9g6/A3的实现及验收归原负责者。

## 2. 官方来源、许可与不可变候选

2026-11-04 实际浏览 IBM、Google 官方仓库/许可页面，并从固定 commit 下载原文件到本研究目录。没有执行 npm 包、安装系统字体、抽取/分发 PingFang，也没有裁剪、改名或改写字体二进制。

| 项目 | A：IBM Plex Sans SC | B：Noto Sans SC（建议先验证） |
|---|---|---|
| 官方入口 | [IBM仓库](https://github.com/IBM/plex)、[IBM字体页](https://www.ibm.com/design/language/typography/typeface/) | [Google Fonts目录](https://github.com/google/fonts/tree/main/ofl/notosanssc) |
| 下载固定commit | `48e8676114c04f29033b4b53da4ec579f8846297` | `a85815a42757630ce188fdad368c2dfc444d4773` |
| 版本 | 包 `@ibm/plex-sans-sc 1.1.0`；字体内部 `Version 1.000`，两者不混称 | 字体内部 `2.004-H2`；METADATA的上游源码commit `523d033d6cb47f4a80c58a35753646f5c3608a78` |
| 原文件 | complete/otf/hinted 的 Regular、SemiBold | `NotoSansSC[wght].ttf` 原始可变字体 |
| 400/600真实性 | OS/2 weightClass分别400/600，无fvar；两个独立原生静态face，非描边 | fvar `wght 100–900`，named instances含400 Regular/600 SemiBold；实测明确设置轴400与600，非embolden |
| 注意 | SemiBold内部名称为 `IBM Plex Sans SC SmBld`，不能只按相同family字符串猜face | 默认OS/2及轴值为100/Thin，**不能直接加载默认值当400**；不是两个静态字体文件 |
| 原字体总量 | 14,052,852 bytes（13.40 MiB） | 17,772,300 bytes（16.95 MiB） |
| 原字体+许可研究ZIP | 11,614,721 bytes（11.08 MiB） | 11,278,713 bytes（10.76 MiB） |
| 许可 | OFL 1.1；Reserved Font Name `Plex` | OFL 1.1；Reserved Font Name `Source` |

许可预审依据为 [IBM许可原文](https://github.com/IBM/plex/blob/master/LICENSE.txt) 与 [Noto许可原文](https://github.com/google/fonts/blob/main/ofl/notosanssc/OFL.txt)：两者允许字体随商业软件嵌入/再分发，须随副本保留版权与许可；不可将字体本身单独售卖。字体继续受OFL约束，不要求游戏代码改为OFL。修改版受保留字体名限制，不得以作者名义背书。此次建议分发**未改写原件**；后续若生成静态实例、子集或改格式，应重新登记衍生物与命名/许可审查，不能把本轮结论直接套用。

原文已随候选保存：[IBM LICENSE](font-preflight-r9d6/LICENSE.txt)、[Noto OFL](font-preflight-r9d6/noto/OFL.txt)。这次只是来源/授权条件预审，不替PM关闭发布门禁。

完整URL、原始字节数、SHA256、元数据：[IBM清单](font-preflight-r9d6/download-manifest.json)、[IBM face](font-preflight-r9d6/font-metadata.json)、[Noto清单](font-preflight-r9d6/noto/download-manifest.json)、[Noto face/轴实例](font-preflight-r9d6/noto/font-metadata.json)。IBM两个字体还与官方git tree blob SHA1逐一一致。

| 文件 | SHA256 |
|---|---|
| IBM Regular | `fc42109cec4e0af7efd4d4d7f6de138d00e87b8b48987432808e43af33580530` |
| IBM SemiBold | `de742347a08883a5dc8328da496e45e7b661900204e307cfa4c07920a403b260` |
| Noto variable | `a3041811a78c361b1de50f953c805e0244951c21c5bd412f7232ef0d899af0da` |

ZIP为研究目录本地Deflate重压缩，**不是 Godot PCK、最终安装包增量或内存占用**。导入缓存、两个轴实例的缓存成本、加载时间、导出压缩及Windows字体回退均待实际产品任务验证。本轮未使用网络字体CDN。

## 3. 同文样本与可复核结果

实测平台：macOS 15.7.4 arm64；Python 3.13.15 / Pillow 13.0.0 / FreeType 2.14.3 / RAQM 0.11.0 / HarfBuzz 14.5.0。**独立字体实验，不是 Godot/CoreText 或产品运行结果**。[环境](font-preflight-r9d6/environment.json)、[重跑脚本](font-preflight-r9d6/measure.py)、[第二候选脚本](font-preflight-r9d6/measure_noto.py)、[布局检查脚本](font-preflight-r9d6/layout_checks.py)。

对照本机 PingFang SC Regular 的TTC face 3，仅本机读取、不复制分发。它是系统face同引擎对照，不冒充产品当前Latin/CJK混合fallback的完整复现；产品实际fallback仍需Godot记录。

扫描固定版 `src/formal/*.gd`（递归）与 `content/*.json` 中含中文的双引号片段，共2091条、861个不同非空白码点。这是保守源码字符串集合，包含注释/内部说明，不是2091个可见界面。另有关键同文样本147码点，含长中文建筑名、金额、教程/保存/放置按钮、六段路径、风险摘要、英文/数字、标点与✓。[语料及来源行号](font-preflight-r9d6/quoted-chinese-corpus.json)；任意玩家输入/Unicode全集不在覆盖保证内。

| 检查 | IBM | Noto |
|---|---|---|
| 扫描到的中文字符、ASCII英文/数字样本 | 覆盖 | 覆盖 |
| 861码点源码集合 | 缺 `§ ‹ − ▶ ✓` | 全覆盖 |
| 关键同文样本 | 缺 `− ⚠ ✓` | 全覆盖 |
| 20px数字0–9，400 | 每个12.59375px | 每个11.09375px |
| 20px数字0–9，600 | “3”为12.578125，其余12.59375；非严格等宽 | 每个11.59375px |
| 显式tnum | 未修复上述差异 | 结果仍等宽；不同weight本身宽度不同，不在同一金额中混字重 |
| 真实字重视觉层级 | 已逐张查看独立14/16、18/20 proof，600明显区别于400 | 已查看独立16/20 proof，600明显区别于400；✓、负号正常 |

缺字符不是搜索推断：依据cmap非0 glyph检查，Pillow没有自动补入其他字体；IBM proof中数学负号方框有意保留，不能把它当合格图。固定源码例：`formal_main.gd:1171`减号按钮、`:2516`绿勾说明，`build_menu.gd:500`放置说明、`information_shell.gd:390`返回符号。缺符号关系到真实交互，不能删字或换emoji掩盖；若坚持IBM，需另提符号来源/许可及其字体回退验证，当前备选不能原样交付发布。

证据：[IBM缺字](font-preflight-r9d6/coverage.json)、[Noto缺字](font-preflight-r9d6/noto/coverage.json)、[IBM数字](font-preflight-r9d6/digits.json)、[Noto数字](font-preflight-r9d6/noto/digits.json)。字体本身具备⚠等符号不代表批准用它替代已有正式UI图标。

## 4. 布局影响：不能靠缩字/裁字关闭

所有测试使用现有字号与行框，未改设计。独立HTML的列是对照列，**不是1280/1920产品同屏验收**。自动换行只方便查看样本，不能作为产品按钮允许换行的依据。HTML未启动浏览器验证；三张proof PNG已分别实际目视。

### 4.1 横向宽度

中文全角文字在两个候选中基本保持1em；字重变化主要影响字形而非中文advance。数字/英文/标点并不等同于当前系统face。

Noto同文测量（px；显式字号，未改变值）：

| 文本/用途 | 字号/字重 | 实测宽 | 对既有布局的预审 |
|---|---|---:|---|
| 场地总览 | 14/400 | 56 | 高缩放72px按钮、预留水平12后余4。来源 `formal_main.gd:766–770,1809–1813`；窄但可进入引擎复验 |
| 查看入门教程 | 18/600 | 108 | 168px按钮、预留24后余36 |
| 暂停发电 | 18/400 | 72 | A-03@150的104px按钮、预留24后余8 |
| 应用后预计余额 | 18/400 | 126 | LAY@150右卡336，左右8后内宽320，保留标签/数值间8与20px货币图标+4间隔 |
| 1,234,567.89 | 18/600 | 110.71875 | 与上一标签同行总268.71875，尚余51.28125；不能据此推所有金额均合格 |
| 123,456,789,012.34（压力样本） | 18/600 | 168.5 | 同行总326.5，**超6.5**。不是产品余额上限；须以真实数值边界决定重排，不允许缩字/省略数值/擅改格式 |
| 超温时每秒额外损失10秒寿命 | 14/400、16/400 | 183.53125、209.75 | G4-RISK现有284/292px短摘要预算分别余100.46875/82.25；只是字体宽度检查，不是再次验收风险状态 |

`1,234,567.89` 在20px时：PingFang Regular 118.796875，Noto400 116.53125，Noto600 123.0，IBM600 132.171875。金额改为真实600会增长，需复验顶栏金币/研究点、收入行、EXP报价、LAY采购/预测及历史金额，不能拿纯中文等宽推断金额也无影响。[全部宽度与预算](font-preflight-r9d6/layout-width-checks.json)。预算中padding逐项明示，是设计尺寸分析，未伪造实际控件rect。

### 4.2 24/26/28行框与已有tight调整

Noto hhea为1160/−288/lineGap0、typo为880/−120/0（UPM1000）。IBM hhea/typo为880/−120/**lineGap1000**；不能只看ascent+descent便推多行自然行距合格。字体元数据中包含这些原值，未修改。

Noto FreeType `ceil(ascent)+ceil(descent)`预审如下（不是Godot已测最小高度）：

| 现有角色 | 字号/行框 | 度量和 | 本次语料最大墨迹高度 | 影响 |
|---|---|---:|---:|---|
| 主正文100 | 14/21 | 22 | 17 | 度量比行框大1；检查实际Label最小高度 |
| LAY正文125 | 16/24 | 24 | 20 | 无默认度量余量 |
| LAY正文150 | 18/24 | 27 | 21 | 度量超3，不能全局直换后签通过 |
| LAY预测150 | 18/26 | 27 | 22（600） | 度量超1 |
| 卡/路径标题150 | 20/28 | 30 | 25（600） | 度量超2 |
| 模态标题150 | 24/32 | 35 | 29（600） | 度量超3 |

固定实现已有tight行距。按其算式，Noto18px的上下各−4使度量和由27变19；20px由30变22。**仅算术推断**：有机会保持既定行框而不缩字；必须由原执行者在字体实际导入后证明baseline、最小高度、墨迹边界、两行相邻行距均成立。不能把所有Label盲目套tight，不能为了关门禁再加负行距或放宽24/26/28。本轮不批准新的spacing值；若现有规则仍放不下，提交具体字符串/rect/字体度量交设计/PM定点处理。

重点验收：LAY三卡固定行、底部保存/应用、左下详情/载入/删除；主右栏两排路径、风险两行、三卡与底部操作；A-05标题/正文/说明；建造卡长名增高及未解锁条件；REG标题；通知/帮助滚动多行。1280/1920 ×100/125/150及day/night均需产品复验，色值保持现有token；地图/逻辑格、经济/报价/存档均不随字体改变。[行框测量](font-preflight-r9d6/layout-row-checks.json)。

## 5. 有限接入建议与尚未关闭门槛

1. **建议PM先审Noto原始variable方案**：用同一原文件创建明确400与600两个角色实例；保留真实轴轮廓，synthetic embolden为0。不是默认Thin，也不是把500或700冒充600。如果交付要求必须两个静态文件，当前Noto交付不满足这一文件形态，须另派官方静态来源或合规实例化准备；本轮未擅自生成衍生字体。
2. 未来原唯一产品执行者经分派接入时，先在独立字体/最小控件试验中核Godot实际字体资源名、wght、glyph lookup、行高、字体缓存/加载，再落全局角色。显式绑定两个角色，不按系统family模糊查找；不要移除既有fallback直到已验证缺字处理。对Windows不得假设本机PingFang存在，验证离线、无开发机字体的干净环境。
3. 使用本报告字体hash及完整OFL/版权登记进入未来产品资产清单；最终导出验证字体/许可实际入包、双平台可找到face。不得只验证研究目录或编辑器可显示。
4. 附件同文对照为输入；产品截图/真实状态测试须由原执行者产生，独立A3/PM按职责复核。长金额失败样本保留，不修改经济数值、精度或把样本当真实收入。
5. 最终PM/设计关闭来源、许可、包体、Windows回退、同文样本及400/600层级门槛后，才能说发布字体达标。**此报告无用户字体视觉批准、地貌/G1批准、产品验收或发布批准**。英文内容仅字体字形测试，不推进S5b；`CHINESE-ACCEPTED.done`依赖保持。

| 门槛 | 本轮状态 | 后续责任 |
|---|---|---|
| 两候选官方来源/许可原文/不可变hash | 已验证，供复核 | PM审条件，未来执行者随包登记 |
| 真400/600、简中样本覆盖、数字宽度 | 已测；IBM存在缺口，Noto通过本次有限字符/数字检查 | PM确定文件形态；原执行者确认实际Godotface |
| 原始文件与研究ZIP大小 | 已测 | 原执行者测实际PCK/安装/缓存/内存/启动增量 |
| macOS独立同文proof | 已生成并逐张目视；非产品 | 原执行者产品运行，独立A3复核 |
| Godot紧凑行框、全页面/缩放、真实数据边界 | 未运行产品，未关闭 | 原执行者接入测量，设计/PM处理新增冲突 |
| Windows实际字体/无系统依赖 | 未验证 | 原执行者双平台矩阵；独立验收 |
| 精确服务模型后缀 | 当前环境未暴露，保留未知 | 有权核身份者补证，不阻塞研究准备 |

## 6. 交付与范围核对

- [独立样本入口](font-preflight-r9d6/index.html)；不依赖CDN。三张PNG分别查看，无产品运行图，未抢GUI。
- 已完成：固定读源、官方来源/许可、两候选原文件及hash、face/轴/覆盖/数字/大小检查、同文proof、宽度与行框预审、任务检查点及交接。
- 未做：产品改码/替换fallback、字体导入/产品运行、release、Windows、完整浏览器渲染、独立验收、最终批准。字体安装包/导出性能尚无结果，不能填PASS。
- 仅新写本报告、`font-preflight-r9d6/`证据、done及本任务记录。无产品/release修改，无commit/PR/push/merge。环境核身份、源文件hash和本轮验证结果已落盘；不借其他Agent并行变化声称全工作区clean。
- 任务交 **review**，不是accepted/Ready；后续由唯一统筹安排PM审核候选及产品执行/独立验收。本次为候选准备完成通知，无需用户立即回复。
