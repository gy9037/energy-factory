# A3a R9g-2 实际视觉验收

日期：2026-11-03。**视觉结论：FAIL，0 PASS；156/156 已交实际图均已逐张目视，156 个变体有确定差异。** A3a 全范围覆盖仍为 **PARTIAL**：TERRAIN 高缩放24格、ZH-G1专属矩阵及特殊场景等未覆盖。COVER-1920 仍 **needs-user/blocked**，600字重来源仍 **needs-PM**。本次完成的是已交图片的独立审阅，不是最终 A3a 通过或任务关闭。

固定产品 SHA：`eefe8de3a53a08d3ef5720c0f93b6ceef2f095e6`。用户最新指令明确改为 R9g-2；任务/计划头部仍留R9c/等待R9b历史文本，本次以最新明确授权和本报告绑定为准，未混用旧图。独立验收者 Codex；用户指定 GPT-6-Astra，精确服务端模型/session ID未暴露。未参与实现、设计或资源制作。

## 1. 核源和边界

- 读取并核对 R9g-2 done、实现报告 §29、`E/r9g2/screenshots.csv`、`suite-r3r9g2f`、R9d4、R9c两份历史验收、A3任务/计划和设计索引/HANDOFF。历史结论只帮助定位，不用于当前打分。
- `P=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`；`E=P/docs/verification/evidence/ui-layout/r3s1`。144张普通图来自r9g2/shots-pages；12张地形来自r9g2/terrain/shots。实际哈希、CSV、runner记录逐一匹配；终检再次核156实际图及全部所用设计图/来源快照，0变化。
- suite final记录 FINAL=true、source_unchanged、固定HEAD、22 jobs/0 failures。source manifest 2472项，其中2444项与固定SHA的git archive匹配，0差异；28个未入archive的Godot UID辅助文件保留在provenance清单，未把它们说成Git逐字节验证通过。
- 执行者 pages 4627/0、terrain 3795/0 是执行者自动检查记录，不替代目视。此次实际产品运行0次，未启动可变工作树。
- 候选包位于 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-03_ui_r9g2_candidate/`；本轮未独立解包/重算包哈希/真实运行。报告§29与done所载包hash和smoke为执行者声明，**包/运行 not-covered**，不阻塞图片审阅。
- 所有截图按原尺寸读取，每批≤4图。曾在索引124–127遇到图片容量错误，失败返回不算已看；随后每批2图重试成功并完成124–155。此前124张检查点为历史进度，现由156张最终记录替代，当前无图片读取blocker。

证据：[逐图JSON](acceptance-final-evidence/a3a/r9g2/review-results.json)、[逐图CSV](acceptance-final-evidence/a3a/r9g2/review-results.csv)、[核源](acceptance-final-evidence/a3a/r9g2/provenance.json)、[终检](acceptance-final-evidence/a3a/r9g2/final-integrity.json)、[固定源码旁证](acceptance-final-evidence/a3a/r9g2/fixed-source-excerpts.txt)、[像素取样](acceptance-final-evidence/a3a/r9g2/pixel-samples.json)。源码只读取固定提交，不以实现自行定义的尺寸替代设计。

## 2. 有效设计及覆盖

设计顺序：用户明确决定 > R9d4具体修订 > R9d3/R9d2/R9d相应范围 > `_authoring/data.json` 索引的R3-income（A-01/A-05）或R3图。86张精确窗口/比例/主题索引图全部重新读图，另读2张R9d LAY-01修订图。R9d4没有交对应逐变体效果PNG，按定值明确判差异；不会用旧图已被替代的列宽/文案要求倒退。

| 范围 | 已看实际 / 已交 | 设计覆盖 | 结果 |
|---|---:|---|---|
| 12普通page ID，1280/1920 × 100/125/150 × day/night | 144/144 | 74精确索引变体；70附加实际变体无精确PNG | FAIL；缺设计部分not-covered |
| TERRAIN-F01/F05/F06，1280/1920 × 100 × day/night | 12/12 | 12匹配窗口主题提案图，但不是六标签主地图同状态 | FAIL；同状态设计not-covered |
| 三地形UI125/150 | 0/24 | 当前候选清单没有这些图 | not-verified / PARTIAL |
| ZH-G1专属朝向/动画/四边/悬停/徽章及选择框矩阵 | 仅主页面中的当前静帧 | 无本轮完整专属矩阵 | PARTIAL / not-covered |

简单15页×12格矩阵为180格，已交156格；其中86格有索引设计图，94格无精确索引图（已交70 + 未交地形24）。这不包含额外特殊状态/交互矩阵。TERRAIN提案缺“同状态”与LAY新结构缺修订效果图又是独立缺口，不能用86这个数量掩盖。

三地形艺术差异：F01为草地/林丘近景而非旧湖岸远景；F05为沙草与海岸边近景而非港湾全景；F06为草地/河道近景而非盆地水库远景。按允许生产v3艺术适配登记，不要求凭提案新增“场地特征/两种边界”卡或工程按钮；亦不认定艺术差异已获用户接受。当前静帧无明显矩形接缝，不证明pan/复位/全场/所有动画帧均无缝。地貌/G1最终批准仍false/待用户。

## 3. 六项评分方法

顺序为 **L布局 / E元素 / S样式 / O无裁切遮挡 / C中文与数据语义 / A关键动作同屏**。每项为PASS、FAIL或not-covered；缺精确设计/未显示状态不猜PASS。PASS只指这张已显示静态状态的对应项，不包括点击、保存、复位、hover全矩阵或用户造型批准。任一确定FAIL使该变体FAIL，不以其余项通过抵销。只有覆盖缺口而无确定失败才用PARTIAL/not-covered；本轮156张各有具体失败，因此不以PARTIAL替代其失败结论。

600缺face作为每行独立needs-PM标志，不伪称regular或描边等价600；没有其他样式差异且字重未决时S=not-covered。有实际字号/图标/填色错误的S=FAIL，同时保留600未决。COVER相关O不以待决灰边单独强判产品应采用哪个缩放，而标not-covered+needs-user；同页其他确定失败照常记FAIL。

## 4. 逐页结论

### A-01 — FAIL

12/12 已看。收入 10 秒/12.00、供电六节点与两动作可见，主卡渐变已有。1280@125/150 概况卡底框被固定操作区截；100 时间块宽192对188，高缩放x190/193对188；1920正文偏小。灰边另列 COVER。

### A-05 — FAIL

12/12 已看。空场景0设备/0收入、缺少供电、两列教程和两动作均可见。1280高缩放概况卡截底，150教程按钮约44高而规定36；时间块与1920字级仍有差异。未以按钮左右顺序臆造违规。

### A-02 — FAIL

12/12 已看。参数单位、风险中文、六路径、当前预览✓、确认/取消可见。首卡100/125/150约y146/154/159对144/152/152；列表说明缺失；高缩放路径外框截底，结束建造按钮高度/落位不符。科技代码伴随中文不单独判失败。

### A-03 — FAIL

12/12 已看。底座、三参数、六路径、移动/暂停/升级完整。100三按钮y636/h31符合专表，失败项为时间块宽192对188；高缩放时间块偏移，1920正文偏小。无依据宣称G1最终获批。

### A-11 — FAIL

12/12 已看。本轮结束原因、未知收入—、停止状态、救助未使用和保留项正确。1280@100状态卡208对202、新一轮y450附近对444；高缩放横条66/74对60、重开入口右推、地图y174/182对168。1920卡位/字号未按专表。

### STATE-BANKRUPT — FAIL

12/12 已看。与A-11分别核过救助已使用身份，未将未知收入写0。结束横条、卡位/字级差异同类但逐图记录；闭括号换行不当作像素裁切。

### EXP-01 — FAIL

12/12 已看。科技锁定、生产地貌+8设备+真实扩建轮廓、两行caption、数据表/研究入口均可见。研究主按钮144/160/176对240/264/288；预览右下灰余量；费用/余额摘要缺金币图标；模态阴影未落实。

### EXP-02 — FAIL

12/12 已看。41格/492、980→488、已研究、保存成功后清障说明及两按钮齐全。预览未填至所定比例画布，摘要缺金额图标，阴影缺失；1920正文偏小。不能因购买主按钮宽已正确签PASS。

### EXP-04 — FAIL

12/12 已看。金币400差92、已研究、未购买、禁用确认及返回可读；没有把旧图未研究误当当前fixture。预览灰余量、摘要图标/阴影、1920字号仍不符。双条件不足/失败重入未覆盖。

### REG-LIST — FAIL

12/12 已看。6张缩略图及新版caption已落实。返回/进入/条件按钮平涂#E7B45A，与规定渐变不符；1920字号偏小。1280高缩放后排需滚动，但缺精确该变体设计，未额外武断判六卡必须同屏。

### LAY-01 — FAIL

12/12 已看，另看2张R9d修订图。当前预览✓完整、三卡/金额/预测可读；路径名称与状态挤上部，未按26+26行框。125/150左下页签/操作行偏上；1280@150底栏至719超出708边界。当前建筑价格仍用金币文字。

### LAY-02 — FAIL

12/12 已看。冻结报价和实时经营分开，保留7/新增0/出售1、回收5、992→997及设备中文主清单正确。金额无正式图标，模态和主按钮仍平涂，首屏可见风险句仍#1/#2。高缩放长清单滚动被允许，未将滚动本身当FAIL。r0语义仍needs-PM。

### TERRAIN-F01 — FAIL

4/4 已看，均UI100。六标签、三卡、工具与动作同屏；1280静帧未见旧矩形拼缝/灰边。1920左右约19px灰边保持COVER needs-user；时间块/1920字号仍不符。设计是远景展示提案，实际为生产近景主地图。

### TERRAIN-F05 — FAIL

4/4 已看，均UI100。1280已显式“适配初始地块 · 75%”，六标签无横裁；当前静帧未见露灰/矩形接缝。生产沙草近景与海岸港湾提案差异登记，不能冒充同状态复刻或用户美术批准。时间块/1920字号仍不符。

### TERRAIN-F06 — FAIL

4/4 已看，均UI100。1280适配说明已见，空场0收入与缺少路径正确，六标签/右栏完整。生产草地及右侧河道近景与水库盆地提案不同，待同状态设计和最终视觉审核。时间块/1920字号仍不符。

## 5. 差异清单与有效条款

| ID | 具体差异 / 范围 | 有效标准 |
|---|---|---|
| G2-LAYOUT | 100时间块实宽192对188；1280高缩放x190/193对188。A-03@100三动作y636/h31符合专表，已排除误判。土地说明下距14对12。各项实际坐标或目视近似见逐图记录 | R9d3共享外壳；R9d4 §1 |
| G2-FONT-1920 | 主界面/结束/EXP/REG宽屏正文仍14/16/18，要求16/18/20；不将LAY紧凑字号套此表 | R9d4 §4，128行 |
| G2-CARD-EDGE | A-01/A-05 1280@125/150概况卡逻辑rect至636，底部固定区提前覆盖可见底框；正文仍可读，不误称正文被剪 | R9d4 §1卡位及同屏要求 |
| G2-BUILD | A-02首卡与退出按钮落位/高度不符，缺列表说明；高缩放路径框截底而节点文字可读 | R9d4 §1，60行 |
| G2-END | A-11/BANKRUPT 100状态卡208对202；高缩放横条66/74对60，重开右推而应mapLeft+404；1920卡高未按专表 | R9d4 §6，186–190行 |
| G2-EXP-PREVIEW | 各EXP真实生产预览已接入，但绘图区右/下留灰；1280@100约480×288填入484×291，125约500×300填入524×315；更大组合也有灰余量。不是不足1px取整边界 | R9d4 §5，156–167行；固定源码_fit_preview旁证 |
| G2-EXP-RESEARCH | EXP01唯一金色研究主按钮144/160/176宽，对规定240/264/288 | R9d4 §5动作表；固定源码354行附近 |
| G2-EXP-SHADOW | EXP已具渐变背景，但规定外阴影未绘；实现done/固定源码也明确承认缺失。实现者标needs-PM不覆盖已有设计定值，故按FAIL记录 | R9d4 §4 surface.modal |
| G2-MONEY-ICON | EXP费用/余额摘要，LAY-01当前建筑价格，LAY-02报价金额以金币文字代替正式图标；另处已显示图标不能补齐这些位置 | R9d4 §3/§4/§7，104/150/200–209行 |
| G2-REG-STYLE | 区域金色按钮平涂#E7B45A，未按#EDBA70→#D59A4B渐变；取样110号(1110,96)/(1110,122)均RGB231,180,90 | R9d4 §4 |
| G2-LAY-ROWS | 路径名称/状态挤节点上部而非26+26行框居中；125/150左下tabs/固定操作行偏上；150卡高度膨胀 | R9d4 §3，100–108行 |
| G2-LAY-FOOTER | LAY01 1280@150按钮行约632及原因行679–719；应固定620–708，底部12px安全余量丢失 | R9d4 §3 / R9d布局 |
| G2-LAY02-STYLE | LAY02模态空白处RGB24,36,44上下相同；主按钮RGB231,180,90上下相同，未采用规定渐变 | R9d4 §4；像素取样132号 |
| G2-LAY02-COPY | 可见风险句“发电机 #1…之前 #2”仍未中文化设备编号；r0另属待澄清，不擅自写0° | R9d4 §7 |

像素取样仅为已经目视发现的平涂/渐变差异补证，不使用自动相似度阈值。近似像素位置明确用“约”；runner矩形作为布局旁证，LAY截图中的metadata.rects是底层主界面，不拿它冒充模态实际几何。

## 6. 仍待闭合 / 未覆盖

- **COVER-1920 needs-user/blocked**：F01 1920@100灰边未关闭；A-01/A-03等125/150也见上下灰带，按R9d4 V/T/E要求保留，不把100的未决当其他组合豁免。未批准改75%、缩小地图、镜像/拉伸/补色。需要用户决定后固定候选重拍初次/复位/最大pan/全场。
- **FONT-600 needs-PM**：现有regular fallback不是600；未批准字体替代，未伪造face来源。即使其余缺陷修完，这两项未闭合仍不能A3最终PASS。
- R9d4已明确1920字级、EXP阴影、结束横条60px，它们不是新的设计空白；实现报告列needs-PM并不能自行放宽，仍按当前定值判FAIL。
- 12地形图已完整审阅，旧R9c未看的缺口不沿用到R9g-2；但地形UI125/150共24图及同状态修订设计未交。未审设计空白不伪造产品通过或设计批准。
- ZH-G1完整徽章/选框/朝向/逐帧及边缘保护矩阵未审；现有A-02/A-03/LAY01静帧看到当前✓完整和紧凑底座，不外推整个矩阵。
- EXP双条件不足、保存失败/重入，LAY实际报价变化/执行前再核对、大金额、滚动后全文、hover/focus/pressed全组合和地形pan/复位/全场未独立运行。已有静帧中焦点环不等于交互全测。
- LAY02 r0旋转语义仍needs-PM；没有把尚未显示的长报价末尾全文记PASS。A3b/A3c和包/真实macOS运行不在本轮完成范围。

## 7. 完成与交接

156实际图+86索引设计图+2修订图已目视；156张1:1并排板已保存，无裁剪/无缩放。每板只含一对源图，不用超大联系表代替逐图；无精确设计的板显式写FALLBACK，地形写NOT SAME UI STATE。板为复查载体，裁决依据包含文字修订，不能将旧图与新状态做裸像素相等要求。

只写本报告/done、独立验收证据目录及A3任务交接。未改产品、设计源、release或旧R9c/blocked证据；无commit/PR/push/merge。未批准地貌/G1，主任务不关闭。下一步：统筹按具体差异返修，补未覆盖的固定SHA图及修订设计；用户/PM分别闭合COVER与600事项后再次独立验收。协作问题：任务头候选仍过期、实现部分已定设计项列needs-PM；本次保留来源冲突说明，没有替统筹改写历史或给实现降标准。

## 8. 逐图记录（156条）

下列每条绑定相同完整产品SHA（见首段）。六项缩写顺序L/E/S/O/C/A。JSON/CSV另含CSV行号、runner记录/取样时点及每图完整候选SHA。所有原始文件保持原样。

### 000 · A-01 · 1280x720 @100 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-01-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-01-1280x720-100-day.png)；SHA256 `ad481c86b0ec3fa4ee707268db7bb2c36f27afe4b1b3af107b7fd5f08e9a8e62`。
- 设计variant：`A-01--1280-100-day--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-01/mockup.png)，SHA256 `ca3ab6bbbb144d6d0e620f7cca60bb8b84d34c6643e94f837d1f30caf4e5ae2c`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT。
- 实看：新SHA实看：无浮动通知盖图，收入10秒/12.00与场景一致；三卡/路径/动作完整。渐变已见，不沿用平涂旧结论。时间块仍192宽而定188、土地说明下距14而定12；600字体needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/000-A-01-1280x720-100-day.png)；SHA256 `27f05385e415e83aa72d893433818dee4b99ab9302ea5e5ba2b56ecbd72b2191`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 001 · A-01 · 1280x720 @100 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-01-1280x720-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-01-1280x720-100-night.png)；SHA256 `6494f9bc6daac1df34741430e3755d10830bc4d029fd945e70886b33035de965`。
- 设计variant：`A-01--1280-100-night--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-01/mockup-1280-100-night.png)，SHA256 `e7a6d612684b9697ed91556b45aabf541b8a23d51773d45456b8ed25d1e9ddef`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT。
- 实看：新SHA实看：无浮动通知盖图，收入10秒/12.00与场景一致；三卡/路径/动作完整。渐变已见，不沿用平涂旧结论。时间块仍192宽而定188、土地说明下距14而定12；600字体needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/001-A-01-1280x720-100-night.png)；SHA256 `bc31a07fac1cced37e6a618c0b31d576e9986459a1b2f509725f3de2143e5d30`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 002 · A-01 · 1280x720 @125 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-01-1280x720-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-01-1280x720-125-day.png)；SHA256 `eaa7e8ce5e7159e342c58e29eaa1f8c29362362170fd60da6a81d18721d9111b`。
- 设计variant：`A-01--1280-125-day--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-01/mockup-1280-125-day.png)，SHA256 `02342637e7dcf221b27f248b23f09e60478093956e16dcc035f693048a83d666`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/FAIL/PASS/PASS**；差异ID：G2-LAYOUT, G2-CARD-EDGE。
- 实看：R9d4新栏宽与三卡位置已落实，六段路径及策略/研究点都同屏，品牌/教程/设置保留，土地说明移工具第二行。概况卡下边被固定动作区横条截（正文仍完整）；时间块x190/193而指定188；600字体needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/002-A-01-1280x720-125-day.png)；SHA256 `f914dce8d9a5362aef90760c8134d32e4a40916483107fb3ef0f2a9b1ea9c74e`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 003 · A-01 · 1280x720 @125 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-01-1280x720-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-01-1280x720-125-night.png)；SHA256 `47476c5017c4907f5188f4db30b71a25ff33e42f915b334328cfdb9eb0f999e9`。
- 设计variant：`A-01--1280-125-night--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-01/mockup-1280-125-night.png)，SHA256 `53d569766837096d4a8e2beec8d44334559f84a8ad07132917cbc70dfd10f2d1`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/FAIL/PASS/PASS**；差异ID：G2-LAYOUT, G2-CARD-EDGE。
- 实看：R9d4新栏宽与三卡位置已落实，六段路径及策略/研究点都同屏，品牌/教程/设置保留，土地说明移工具第二行。概况卡下边被固定动作区横条截（正文仍完整）；时间块x190/193而指定188；600字体needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/003-A-01-1280x720-125-night.png)；SHA256 `2e4f71f74333a4143a9ea863fccb3296cc8901ff992c9df70543289cc1054efb`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 004 · A-01 · 1280x720 @150 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-01-1280x720-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-01-1280x720-150-day.png)；SHA256 `b2911c0328d889900082dbb6a4ce84bfa334deef0ce512af79f8d58f70637f31`。
- 设计variant：`A-01--1280-150-day--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-01/mockup-1280-150-day.png)，SHA256 `aac2b9761a81763a0829f99d6522dee41ba013a2c726f4c53600f21664ea36b4`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/FAIL/PASS/PASS**；差异ID：G2-LAYOUT, G2-CARD-EDGE。
- 实看：R9d4新栏宽与三卡位置已落实，六段路径及策略/研究点都同屏，品牌/教程/设置保留，土地说明移工具第二行。概况卡下边被固定动作区横条截（正文仍完整）；时间块x190/193而指定188；600字体needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/004-A-01-1280x720-150-day.png)；SHA256 `b0699fc8b9145ab3b49c5fdd60c8e0f1241fe414f2610aa1f614e75fc50746a1`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 005 · A-01 · 1280x720 @150 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-01-1280x720-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-01-1280x720-150-night.png)；SHA256 `986d8fd94ad543eb9ca6801d2545ed8583c2f3fa289be72dd854143bca89251e`。
- 设计variant：`A-01--1280-150-night--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-01/mockup-1280-150-night.png)，SHA256 `4a184d2f858c44b9b7cf57d53ab807d95d81c6f0fbc68094425a7f8f432cdafb`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/FAIL/PASS/PASS**；差异ID：G2-LAYOUT, G2-CARD-EDGE。
- 实看：R9d4新栏宽与三卡位置已落实，六段路径及策略/研究点都同屏，品牌/教程/设置保留，土地说明移工具第二行。概况卡下边被固定动作区横条截（正文仍完整）；时间块x190/193而指定188；600字体needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/005-A-01-1280x720-150-night.png)；SHA256 `2f3191fcd6dc745a5f0f17b34270c09f099e27a8d7d9e3391ee2fc089feaee4d`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 006 · A-01 · 1920x1080 @100 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-01-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-01-1920x1080-100-day.png)；SHA256 `82f16dbba24a07196f7b6bebdb9a170f054fdd492313b8107634f2c65bec5711`。
- 设计variant：`A-01--1920-100-day--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-01/mockup-1920-100-day.png)，SHA256 `44b13894915522ec19d24880e98928e47887a8349ca18bea8e22721bee12d627`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：三卡/六路径/两动作同屏；1920正文仍14而R9d4要求16，标题/数值层级偏小；时间块宽192对188。F01四边露底独立记COVER-1920 needs-user/blocked，不用它替代其他FAIL；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/006-A-01-1920x1080-100-day.png)；SHA256 `42d227709e07996a603170681e6c0faccdc3f3536b56461d45da572891811a6f`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 007 · A-01 · 1920x1080 @100 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-01-1920x1080-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-01-1920x1080-100-night.png)；SHA256 `7eae825917b4d7c30600b4f0077b849db312ddd0a45e7d47d7ca853d2fc1b2eb`。
- 设计variant：`A-01--1920-100-night--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-01/mockup-1920-100-night.png)，SHA256 `20dc202dec7e94e2859293ddee109d53876f114426d1d067f37a2aa2336673ab`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：三卡/六路径/两动作同屏；1920正文仍14而R9d4要求16，标题/数值层级偏小；时间块宽192对188。F01四边露底独立记COVER-1920 needs-user/blocked，不用它替代其他FAIL；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/007-A-01-1920x1080-100-night.png)；SHA256 `68a0b26ddf12954daa703c4c8951fd5468e0a99c01a42595612545708d5d61a0`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 008 · A-01 · 1920x1080 @125 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-01-1920x1080-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-01-1920x1080-125-day.png)；SHA256 `9cf9c0a44e4c0bbdf475c409f003fdebcee1ab45b80f3fe044d9113f4191b1e2`。
- 设计variant：`A-01--1920-125-day--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-01/mockup-1920-125-day.png)，SHA256 `bd7631d57b704a77ba46ee41f2dbdaf07b14d9df2e675a602362de8a899f5ddf`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：1920高缩放三卡及动作完整；字体正文16/18而指定18/20。工具/三卡尺寸较旧PNG变化按R9d4角色解释，不套1280表；地图@125上下约17px灰带、@150上下约5px细灰带可见（均须核V/T；不把100%的COVER待决扩大豁免）；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/008-A-01-1920x1080-125-day.png)；SHA256 `46d501b046ae2f5cfeaa884c27c6556e1389522d0b130a1f468546dab73a9372`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 009 · A-01 · 1920x1080 @125 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-01-1920x1080-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-01-1920x1080-125-night.png)；SHA256 `b37bcbb72efffbd75858289ff373f45776e6a071afe3bee2a7ac180e026d4bc6`。
- 设计variant：`A-01--1920-125-night--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-01/mockup-1920-125-night.png)，SHA256 `39afc27df87fc2814fb32d93bacf3053989ab77c0ae250f05323569941399892`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：1920高缩放三卡及动作完整；字体正文16/18而指定18/20。工具/三卡尺寸较旧PNG变化按R9d4角色解释，不套1280表；地图@125上下约17px灰带、@150上下约5px细灰带可见（均须核V/T；不把100%的COVER待决扩大豁免）；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/009-A-01-1920x1080-125-night.png)；SHA256 `d75a99febddbae3bb7898e9a87b7accf6ec64fe2eada50d1a25cf3c3b2094b0e`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 010 · A-01 · 1920x1080 @150 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-01-1920x1080-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-01-1920x1080-150-day.png)；SHA256 `c790884229c7b62458efbb446bb84eea247a2c70aa5aae729d4c08ee7f183cc8`。
- 设计variant：`A-01--1920-150-day--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-01/mockup-1920-150-day.png)，SHA256 `3fb894a025fa95e76de82f307ab23a424760b2c3656f17060410167d7792d7b1`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：1920高缩放三卡及动作完整；字体正文16/18而指定18/20。工具/三卡尺寸较旧PNG变化按R9d4角色解释，不套1280表；地图@125上下约17px灰带、@150上下约5px细灰带可见（均须核V/T；不把100%的COVER待决扩大豁免）；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/010-A-01-1920x1080-150-day.png)；SHA256 `e7b6a9e7cc7a79061b02d0a379210275f1d0007624a318292e093cf7638b882e`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 011 · A-01 · 1920x1080 @150 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-01-1920x1080-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-01-1920x1080-150-night.png)；SHA256 `865c3e298b7bf9d334cf4e256dbfef95fab4c72489d00c31eef45b6e0a10f786`。
- 设计variant：`A-01--1920-150-night--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-01/mockup-1920-150-night.png)，SHA256 `528c6da373d202cd4ec8a416ca7d6a264b9d4037a8ceed0fceb679571668319a`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：1920高缩放三卡及动作完整；字体正文16/18而指定18/20。工具/三卡尺寸较旧PNG变化按R9d4角色解释，不套1280表；地图@125上下约17px灰带、@150上下约5px细灰带可见（均须核V/T；不把100%的COVER待决扩大豁免）；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/011-A-01-1920x1080-150-night.png)；SHA256 `0c07d1de065863d43a7cc4d3ad2888f20e7adeffc508cafa4b1c5dfc17644a2e`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 012 · A-02 · 1280x720 @100 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-02-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-02-1280x720-100-day.png)；SHA256 `898d73deb849c334d6fba6cd9eaafd0af1ee9003691d1a86fefa249078fe2a6e`。
- 设计variant：`A-02--1280-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-02/mockup.png)，SHA256 `f9936a1076cd73f5744addbc1d1c3452de4d1c49ea56b3446706795c655818e9`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT, G2-BUILD。
- 实看：100建造栏首卡约y146对144，结束按钮位置/高度及列表说明不符；列表说明未见。中文风险完整、参数单位未拆、六路径与确认/取消同屏，✓位于预览右下且土地说明已移工具栏。时间块192对188；600 needs-PM。
- 保留：FONT-600: needs-PM；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/012-A-02-1280x720-100-day.png)；SHA256 `93f1f7806f0be19219ae04f6d3ead6a7d9699a5e1c621dccd51083c3a9007e1c`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 013 · A-02 · 1280x720 @100 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-02-1280x720-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-02-1280x720-100-night.png)；SHA256 `cc161dcd9edb0fab003c809299c56a348dc43a08a9a6b3c3a9b8139bb78ce29e`。
- 设计variant：`A-02--1280-100-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-02/mockup-1280-100-night.png)，SHA256 `c5b56ee2e1e1079db95a80e306bb6f619b4950a92b74266648a9b609ae9670a9`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT, G2-BUILD。
- 实看：100建造栏首卡约y146对144，结束按钮位置/高度及列表说明不符；列表说明未见。中文风险完整、参数单位未拆、六路径与确认/取消同屏，✓位于预览右下且土地说明已移工具栏。时间块192对188；600 needs-PM。
- 保留：FONT-600: needs-PM；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/013-A-02-1280x720-100-night.png)；SHA256 `b9929774dcb64622c0815a8bb27e3d23cd162557ba9a0156307cab463e9e8ec9`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 014 · A-02 · 1280x720 @125 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-02-1280x720-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-02-1280x720-125-day.png)；SHA256 `86a0a77c5c6e090b8050157c3636e63bfb8bafc6d4d6cd3705ec3e387ea4bf18`。
- 设计variant：`A-02--1280-125-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-02/mockup-1280-125-day.png)，SHA256 `4365af41b3af75465cc47aacfe2885a5c73f9d66b25008f485f18e391332fd44`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/not-covered/FAIL/PASS/PASS**；差异ID：G2-LAYOUT, G2-BUILD。
- 实看：125新建造宽240、纵向参数、风险摘要与6节点/两动作均同屏，5张完整短卡。首卡154对152，结束按钮约635/h36对636/h40，缺y604列表说明；风险详情链接未按末行24框落位，路径卡下边被固定操作区截去但节点可读；600 needs-PM。
- 保留：FONT-600: needs-PM；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/014-A-02-1280x720-125-day.png)；SHA256 `73a141501822cd6fb32ff0fd6986926abcb750668ec48e79b7923d4b9ae38346`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 015 · A-02 · 1280x720 @125 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-02-1280x720-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-02-1280x720-125-night.png)；SHA256 `9e8acff0601cc7c1d1ff097ccc4b809c911196c984df54f9bdb42ae78487310a`。
- 设计variant：`A-02--1280-125-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-02/mockup-1280-125-night.png)，SHA256 `d61a81e1f8adcf7493fd3b1a1805432e7433158fa5f43c0bb8454833619627b4`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/not-covered/FAIL/PASS/PASS**；差异ID：G2-LAYOUT, G2-BUILD。
- 实看：125新建造宽240、纵向参数、风险摘要与6节点/两动作均同屏，5张完整短卡。首卡154对152，结束按钮约635/h36对636/h40，缺y604列表说明；风险详情链接未按末行24框落位，路径卡下边被固定操作区截去但节点可读；600 needs-PM。
- 保留：FONT-600: needs-PM；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/015-A-02-1280x720-125-night.png)；SHA256 `a1d8964e7eeaaa49990e5456479d547cefe38a8f41f33d0a9b29f7f0cef21222`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 016 · A-02 · 1280x720 @150 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-02-1280x720-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-02-1280x720-150-day.png)；SHA256 `486e9ccfb076f970e22f4e0796a27de9f4df8282350ca68bed0b88455b437e12`。
- 设计variant：`A-02--1280-150-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-02/mockup-1280-150-day.png)，SHA256 `82e64f794c02a082bfe553f82a0c0ed25a37e7a4d57051d7a44be4dbab18fd6f`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/not-covered/FAIL/PASS/PASS**；差异ID：G2-LAYOUT, G2-BUILD。
- 实看：150新列宽248、地图624宽，品牌导航保留、单位不拆，当前✓/六路径/风险摘要/确认取消都同屏。首卡159对152，列表说明缺，结束按钮高度偏矮；路径外框下缘被固定操作区截；时间x193对188。风险换行是同卡展开摘要，未点详情不冒称功能通过；600 needs-PM。
- 保留：FONT-600: needs-PM；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/016-A-02-1280x720-150-day.png)；SHA256 `9aa155c75eb7f1f935bcb03a7de4327351e6be88eb101533c59fccf24733d49c`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 017 · A-02 · 1280x720 @150 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-02-1280x720-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-02-1280x720-150-night.png)；SHA256 `a201e5c67c22b2df7c5fd2713e7eb8e818a6d3bc7d744c976f2e683aa934f9f9`。
- 设计variant：`A-02--1280-150-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-02/mockup-1280-150-night.png)，SHA256 `00701d807f08b33e6ea063c59515cf27fe1a0e026bf81829bf64223ca3e58988`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/not-covered/FAIL/PASS/PASS**；差异ID：G2-LAYOUT, G2-BUILD。
- 实看：150新列宽248、地图624宽，品牌导航保留、单位不拆，当前✓/六路径/风险摘要/确认取消都同屏。首卡159对152，列表说明缺，结束按钮高度偏矮；路径外框下缘被固定操作区截；时间x193对188。风险换行是同卡展开摘要，未点详情不冒称功能通过；600 needs-PM。
- 保留：FONT-600: needs-PM；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/017-A-02-1280x720-150-night.png)；SHA256 `8023fc1b1e67f402477b11cd5a8faec81b041c12a3a822a960661114a10ef568`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 018 · A-02 · 1920x1080 @100 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-02-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-02-1920x1080-100-day.png)；SHA256 `ab2a1c27bfa5ad89235c6e3e9dc85f58fc6aebd5648bb5ca6d848f1dff024c8d`。
- 设计variant：`A-02--1920-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-02/mockup-1920-100-day.png)，SHA256 `9f93bbed06da9d3bd1746f52772c2153080fbb347edfc758532ac47caabb2ae1`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-BUILD。
- 实看：1920@100参数/风险全文/六路径/确认取消同屏；建造卡字号及正文仍14对宽屏16，列表说明缺。地图上下灰边记F01 COVER-1920 needs-user/blocked；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/018-A-02-1920x1080-100-day.png)；SHA256 `a1924cf83c11881a6125cbf43744420693edc9862e4b68daa91823ddc7ad0e6f`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 019 · A-02 · 1920x1080 @100 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-02-1920x1080-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-02-1920x1080-100-night.png)；SHA256 `0225ec558e070318d51f9af983783e005c22803373bae883b57b5a06e0bfe4ae`。
- 设计variant：`A-02--1920-100-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-02/mockup-1920-100-night.png)，SHA256 `a40e0490aefc8eb7eaae1007746b1e27d3aeab352bce7375a311dfab30df3ff2`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-BUILD。
- 实看：1920@100参数/风险全文/六路径/确认取消同屏；建造卡字号及正文仍14对宽屏16，列表说明缺。地图上下灰边记F01 COVER-1920 needs-user/blocked；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/019-A-02-1920x1080-100-night.png)；SHA256 `10e7f375aae030307086c90f034c3ed2de7e88c7436b9c9dcd5d15f76d56929a`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 020 · A-02 · 1920x1080 @125 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-02-1920x1080-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-02-1920x1080-125-day.png)；SHA256 `d901ed6ebc2171c9f15609f5701715053aa0a2edb4df3e1afbbaa9b88921e97d`。
- 设计variant：`A-02--1920-125-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-02/mockup-1920-125-day.png)，SHA256 `342457562da29bc9076d42ff8f6deab1a50eff33e16b7dcf685f54c318631bf4`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-BUILD。
- 实看：1920高缩放风险全文、参数、路径、当前✓及固定动作完整；正文16/18对指定18/20，列表说明缺。上下灰带（125约17、150约5）可见；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/020-A-02-1920x1080-125-day.png)；SHA256 `ff7800e0f2272321a691841bdde31675db34687728a7a39796b3b4584709b19d`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 021 · A-02 · 1920x1080 @125 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-02-1920x1080-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-02-1920x1080-125-night.png)；SHA256 `7ccecc7ea4f3b393f4d1e5a354a608ffd8ce4e6d598af151541db3ce5e362aaa`。
- 设计variant：`A-02--1920-125-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-02/mockup-1920-125-night.png)，SHA256 `5bad4ba80d8d4e5b8056eb541ac72d6f49046d7a7f99d9713b7322b2af316da1`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-BUILD。
- 实看：1920高缩放风险全文、参数、路径、当前✓及固定动作完整；正文16/18对指定18/20，列表说明缺。上下灰带（125约17、150约5）可见；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/021-A-02-1920x1080-125-night.png)；SHA256 `0673203f74e276a34a153e31ee581a0039da5cc4056309dbe7e1cff05e266b46`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 022 · A-02 · 1920x1080 @150 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-02-1920x1080-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-02-1920x1080-150-day.png)；SHA256 `016fc8fc14fa7b2cef10a1cfec0b2f7ed826692310361b5f9c38ce9587bde9cf`。
- 设计variant：`A-02--1920-150-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-02/mockup-1920-150-day.png)，SHA256 `75e7de9fe64b151703e10dd9e6d0bbd8c2127e375972502725d18186b294da29`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-BUILD。
- 实看：1920高缩放风险全文、参数、路径、当前✓及固定动作完整；正文16/18对指定18/20，列表说明缺。上下灰带（125约17、150约5）可见；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/022-A-02-1920x1080-150-day.png)；SHA256 `3aefaac2db9bcfa32d622439c98248af43d965621c8a83151f4493710bbd8139`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 023 · A-02 · 1920x1080 @150 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-02-1920x1080-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-02-1920x1080-150-night.png)；SHA256 `4af3b758eac1bff13abaa7b61d010f9f2fd24f58389bfcbae48fb959072baa45`。
- 设计variant：`A-02--1920-150-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-02/mockup-1920-150-night.png)，SHA256 `d36f97bb1c20f5b664b2d3c0367a501247a55da2c46dc6fc5ab065a847e4a7ad`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-BUILD。
- 实看：1920高缩放风险全文、参数、路径、当前✓及固定动作完整；正文16/18对指定18/20，列表说明缺。上下灰带（125约17、150约5）可见；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/023-A-02-1920x1080-150-night.png)；SHA256 `9583ce6e402458ef079e9a012ad635e3b0c2da75bd2feabb1aa8713f8c0fdd41`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 024 · A-03 · 1280x720 @100 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-03-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-03-1280x720-100-day.png)；SHA256 `260f72f3de0aaef2f813de759f114e1c4f695bcfce84d8700d0c19f861722905`。
- 设计variant：`A-03--1280-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-03/mockup.png)，SHA256 `6d99b015a8641bb11184d5841a8b5fcc6f3910508d67765d0774333042b6ba4b`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT。
- 实看：底座、三参数、六路径和移动/暂停/升级同屏，无单位断行；时间宽192而指定188；底部三按钮y636/h31符合R9d3 A-03专表，不作为失败；土地说明下距14对12。G1最终造型未代用户批准。
- 保留：FONT-600: needs-PM；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/024-A-03-1280x720-100-day.png)；SHA256 `3dd51942104f98042eaf48d495c6dcecf871498e68c133fbd1362ca3e6b2366f`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 025 · A-03 · 1280x720 @100 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-03-1280x720-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-03-1280x720-100-night.png)；SHA256 `3d2fe72d9dcf2f46d54a1de014bef23fc12885297e7b82e0f569a465c5240058`。
- 设计variant：`A-03--1280-100-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-03/mockup-1280-100-night.png)，SHA256 `8d214b4a1cdeb9a0f495be2c86f2e122e0b6648718be6e464705ccc693cfb7cb`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT。
- 实看：底座、三参数、六路径和移动/暂停/升级同屏，无单位断行；时间宽192而指定188；底部三按钮y636/h31符合R9d3 A-03专表，不作为失败；土地说明下距14对12。G1最终造型未代用户批准。
- 保留：FONT-600: needs-PM；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/025-A-03-1280x720-100-night.png)；SHA256 `6c966cf0b0be7faf4874bad666bb0f959a43040ba236982532fffa628784815d`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 026 · A-03 · 1280x720 @125 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-03-1280x720-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-03-1280x720-125-day.png)；SHA256 `820c008bf79677f3413a89d9b1d39aedd4aa277c27a2be545b45ceb35374adf5`。
- 设计variant：`A-03--1280-125-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-03/mockup-1280-125-day.png)，SHA256 `3cdf6905c87b6b57b78fc032d703db157b9f6399189409e2a35eb6424abf846f`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT。
- 实看：按R9d4高缩放新卡布局：三参数纵排、设备详情在参数标题、6节点和三动作完整；没有A01概况卡截边问题。时间块x190/193而指定188；600 needs-PM。
- 保留：FONT-600: needs-PM；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/026-A-03-1280x720-125-day.png)；SHA256 `b497af901c4d7229b5f28b3ed4fcecf731a11c4a891c0ce663280e48d1f9dc4a`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 027 · A-03 · 1280x720 @125 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-03-1280x720-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-03-1280x720-125-night.png)；SHA256 `7f1a4d0d02fcbe51bdf3b095beda6111d9b8af882877244899493fe67e1a4eb0`。
- 设计variant：`A-03--1280-125-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-03/mockup-1280-125-night.png)，SHA256 `3697cd809d17fb4037726ea72792da2a91e25e31fc868cbef69e9d3b8d89a3ab`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT。
- 实看：按R9d4高缩放新卡布局：三参数纵排、设备详情在参数标题、6节点和三动作完整；没有A01概况卡截边问题。时间块x190/193而指定188；600 needs-PM。
- 保留：FONT-600: needs-PM；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/027-A-03-1280x720-125-night.png)；SHA256 `e6b37cc7db945e6a2cf09fadf5a098be285e5fb7c1409d093135c383afbda163`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 028 · A-03 · 1280x720 @150 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-03-1280x720-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-03-1280x720-150-day.png)；SHA256 `aedec5d3cff1c3d5945c5eef504b4e09d44a17a9ec58ed8b01c1256358bed8bd`。
- 设计variant：`A-03--1280-150-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-03/mockup-1280-150-day.png)，SHA256 `edeea027513fd9c197943f313b7a9b172c0ac319874357bfd407708b733aef3e`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT。
- 实看：按R9d4高缩放新卡布局：三参数纵排、设备详情在参数标题、6节点和三动作完整；没有A01概况卡截边问题。时间块x190/193而指定188；600 needs-PM。
- 保留：FONT-600: needs-PM；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/028-A-03-1280x720-150-day.png)；SHA256 `15598ccd3c9b14eb6c3bd0b7cfdffa2b5f8e23d154ce7d6caaaac5abab29c224`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 029 · A-03 · 1280x720 @150 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-03-1280x720-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-03-1280x720-150-night.png)；SHA256 `5ea09536c2efc01611c222330a162dc6d7bcd231ca476178cd8f7ac9f2f1096b`。
- 设计variant：`A-03--1280-150-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-03/mockup-1280-150-night.png)，SHA256 `cee1c46312421e42c0e18d53a04994d9c7a807c5514d7f8e63c590eadd7b8763`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT。
- 实看：按R9d4高缩放新卡布局：三参数纵排、设备详情在参数标题、6节点和三动作完整；没有A01概况卡截边问题。时间块x190/193而指定188；600 needs-PM。
- 保留：FONT-600: needs-PM；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/029-A-03-1280x720-150-night.png)；SHA256 `5dd95f236d75f0cdd67b204f99539390c3a9233fe576dec3e8e6ad551221840f`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 030 · A-03 · 1920x1080 @100 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-03-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-03-1920x1080-100-day.png)；SHA256 `861a2f81521f97c7f7b61d4dabbad1a491018f3e4fe06e4bc69ecb8f94691196`。
- 设计variant：`A-03--1920-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-03/mockup-1920-100-day.png)，SHA256 `3fb6f9da612bc40e735d58bf06db405d0b29d95793ee5f7d9471bdb08ce8d0b6`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：底座/参数/6路径/三动作完整，但1920正文14/16/18对要求16/18/20；100灰边COVER needs-user，125/150仍有上下细灰带。G1最终造型未批准；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/030-A-03-1920x1080-100-day.png)；SHA256 `f9febe71b2d3d1f62c64737b72977b544fee9a9f2b686ad450d37161876df40f`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 031 · A-03 · 1920x1080 @100 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-03-1920x1080-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-03-1920x1080-100-night.png)；SHA256 `e7796d47b02276b16514cc4de0067be2ca58d7ab4811a896fbd363c9f51f910c`。
- 设计variant：`A-03--1920-100-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-03/mockup-1920-100-night.png)，SHA256 `b5be5b294fa5e134e884e07756b99c88494cc991aec541daab8f16d1077ab0cc`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：底座/参数/6路径/三动作完整，但1920正文14/16/18对要求16/18/20；100灰边COVER needs-user，125/150仍有上下细灰带。G1最终造型未批准；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/031-A-03-1920x1080-100-night.png)；SHA256 `9113b269e93d978f77a474cbb0c42ba326c3710a59fed15202fc25290df4be0d`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 032 · A-03 · 1920x1080 @125 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-03-1920x1080-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-03-1920x1080-125-day.png)；SHA256 `cc3cbf0382f5942c2442fadc2f64a4d1a8b5aa083a1a83f1a51b54c5dcccb8ad`。
- 设计variant：`A-03--1920-125-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-03/mockup-1920-125-day.png)，SHA256 `ff147238eb506612f12ecf06c7967ca0fca60583d6b281c362c26ebe739e739b`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：底座/参数/6路径/三动作完整，但1920正文14/16/18对要求16/18/20；100灰边COVER needs-user，125/150仍有上下细灰带。G1最终造型未批准；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/032-A-03-1920x1080-125-day.png)；SHA256 `f7c97bc258c7cc92d5332f8b62a19a70ad9198d2d92fa35f52d8deb9e51f84aa`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 033 · A-03 · 1920x1080 @125 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-03-1920x1080-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-03-1920x1080-125-night.png)；SHA256 `8cafed0af53cda627a788c285c80e229825ce68db52de75b4bf8b7735efdf461`。
- 设计variant：`A-03--1920-125-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-03/mockup-1920-125-night.png)，SHA256 `327da5f921582e87abe6d394c3c65c623f74077946076096eba062ac883dacfd`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：底座/参数/6路径/三动作完整，但1920正文14/16/18对要求16/18/20；100灰边COVER needs-user，125/150仍有上下细灰带。G1最终造型未批准；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/033-A-03-1920x1080-125-night.png)；SHA256 `88f7789e654b2b1838ca2c500c21b89d573992fbae50d95efb75e60f2f0b307d`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 034 · A-03 · 1920x1080 @150 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-03-1920x1080-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-03-1920x1080-150-day.png)；SHA256 `2b8dd423f6b43eacc7d784f1ac1fab56b76b82467dd4458de17a2ad47373bea0`。
- 设计variant：`A-03--1920-150-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-03/mockup-1920-150-day.png)，SHA256 `89306026de31937039e9fcea2be8f78cef030ae7d5a182b2c596c94fe5188162`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：底座/参数/6路径/三动作完整，但1920正文14/16/18对要求16/18/20；100灰边COVER needs-user，125/150仍有上下细灰带。G1最终造型未批准；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/034-A-03-1920x1080-150-day.png)；SHA256 `63f8912c21b8217551ca548d03250edb2636ba4f75f130dcd795a0e9db865e6c`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 035 · A-03 · 1920x1080 @150 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-03-1920x1080-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-03-1920x1080-150-night.png)；SHA256 `482c39638fb3cd245e662f45590c7b4fefcd749348ceed458812e9caa66ed7dd`。
- 设计variant：`A-03--1920-150-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-03/mockup-1920-150-night.png)，SHA256 `285ac2298ae339267ddc1f0f65fa40d1f261c14f4810aefd61873f92ef73b4b9`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：底座/参数/6路径/三动作完整，但1920正文14/16/18对要求16/18/20；100灰边COVER needs-user，125/150仍有上下细灰带。G1最终造型未批准；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/035-A-03-1920x1080-150-night.png)；SHA256 `88a72e5fafdfb15632b8810684e902d18c87376602291d32c5058cf0e543b869`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 036 · A-05 · 1280x720 @100 · day — FAIL

- 场景/存档身份：new save · empty; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-05-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-05-1280x720-100-day.png)；SHA256 `c35bccf9dd77db7d143c630c67f6893bf0c25f0057354ca8cd67bcc87ef60c31`。
- 设计variant：`A-05--1280-100-day--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-05/mockup.png)，SHA256 `021ef77e3ce1d4552f33ca1d40c48cd3d57556d8b04059d318a16e6ab8dbb27e`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT。
- 实看：空场景收入0/缺少路径/0台与fixture一致，教程三行及跳过/查看入门教程可见；时间192对188，土地chip底距14对12；600 needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/036-A-05-1280x720-100-day.png)；SHA256 `468899c817a5c6cd3926257589ca753197d9693eec42266cb6ca293f37d61cc9`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 037 · A-05 · 1280x720 @100 · night — FAIL

- 场景/存档身份：new save · empty; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-05-1280x720-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-05-1280x720-100-night.png)；SHA256 `401c14068f1a17a67165b0f45e7828b41324fd9ad3383691ff9cb8fc555a6dea`。
- 设计variant：`A-05--1280-100-night--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-05/mockup-1280-100-night.png)，SHA256 `e510118c3acc250871834fb8e4b752299dae4feec191b6b4d31674bc82f954b4`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT。
- 实看：空场景收入0/缺少路径/0台与fixture一致，教程三行及跳过/查看入门教程可见；时间192对188，土地chip底距14对12；600 needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/037-A-05-1280x720-100-night.png)；SHA256 `663f8c08317a545d8d5a2ed84c4b7317cf70b68c010ee5adc5df84782337a414`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 038 · A-05 · 1280x720 @125 · day — FAIL

- 场景/存档身份：new save · empty; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-05-1280x720-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-05-1280x720-125-day.png)；SHA256 `dd167094c8a34390abf744a29d4637283d3a7d3b344b0e6ccc05724795bd6d32`。
- 设计variant：`A-05--1280-125-day--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-05/mockup-1280-125-day.png)，SHA256 `3bca0cc0f0282bbbe4570dd75b7bf4b4e83547ddff7738b90a99dd54b189eadd`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/FAIL/PASS/PASS**；差异ID：G2-LAYOUT, G2-CARD-EDGE。
- 实看：教程两列、收入与全部路径、两项页操作均同屏。经营概况底边被固定操作区截；150按钮高约44而指定36、y636对640。时间x190/193对188；600 needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/038-A-05-1280x720-125-day.png)；SHA256 `4ab4ae4b28c937b02303e024f58a047cf96074e2a7df365285ff4560bf0102df`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 039 · A-05 · 1280x720 @125 · night — FAIL

- 场景/存档身份：new save · empty; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-05-1280x720-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-05-1280x720-125-night.png)；SHA256 `338f8b07541792d3cc5d170c884ee58492905e10cae059153fabc481355b2b28`。
- 设计variant：`A-05--1280-125-night--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-05/mockup-1280-125-night.png)，SHA256 `0b0ccda77ab8a6ce2b963927b1c5342348df17daf3858db7bd7aa647387a9137`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/FAIL/PASS/PASS**；差异ID：G2-LAYOUT, G2-CARD-EDGE。
- 实看：教程两列、收入与全部路径、两项页操作均同屏。经营概况底边被固定操作区截；150按钮高约44而指定36、y636对640。时间x190/193对188；600 needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/039-A-05-1280x720-125-night.png)；SHA256 `eb1f2356bdb88951f4ccb717ae22e4f17a202f00d961c798a29701add9644684`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 040 · A-05 · 1280x720 @150 · day — FAIL

- 场景/存档身份：new save · empty; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-05-1280x720-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-05-1280x720-150-day.png)；SHA256 `140e66814d9107c60b85a8eef5025ec6c6f67a04b1c9a9f2bd28d7f10a267670`。
- 设计variant：`A-05--1280-150-day--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-05/mockup-1280-150-day.png)，SHA256 `b16f2c5a3ab0f00ae44eee249a7409d4e8cc9c835ac5bff21489ac2d95d3028e`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/FAIL/PASS/PASS**；差异ID：G2-LAYOUT, G2-CARD-EDGE。
- 实看：教程两列、收入与全部路径、两项页操作均同屏。经营概况底边被固定操作区截；150按钮高约44而指定36、y636对640。时间x190/193对188；600 needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/040-A-05-1280x720-150-day.png)；SHA256 `cf7765a4d371cf4ccb484021b35163f8e487d60b36b23b51856b850d7bc3cd0c`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 041 · A-05 · 1280x720 @150 · night — FAIL

- 场景/存档身份：new save · empty; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-05-1280x720-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-05-1280x720-150-night.png)；SHA256 `80012e85933b8b0b36d0dc4ab612eed4ef8663fd608178a1c6172ad6816e7b10`。
- 设计variant：`A-05--1280-150-night--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-05/mockup-1280-150-night.png)，SHA256 `14902601c04c4642c7755dfd18c85e929afe5df448d353473f96144beca897b0`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/FAIL/PASS/PASS**；差异ID：G2-LAYOUT, G2-CARD-EDGE。
- 实看：教程两列、收入与全部路径、两项页操作均同屏。经营概况底边被固定操作区截；150按钮高约44而指定36、y636对640。时间x190/193对188；600 needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/041-A-05-1280x720-150-night.png)；SHA256 `133ecb7c30efc342cc58a53a53692aca2d2394530bc5dd64659df64760d9866c`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 042 · A-05 · 1920x1080 @100 · day — FAIL

- 场景/存档身份：new save · empty; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-05-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-05-1920x1080-100-day.png)；SHA256 `4cfd81fa833d47f8b2b413031f40baf71b521daadcfc153672e14340425fd188`。
- 设计variant：`A-05--1920-100-day--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-05/mockup-1920-100-day.png)，SHA256 `32fd2f5677b51e6f027a39d1be62791885801860bb874d3d28c5b398b5ff3367`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：空场景/教程/三卡/动作无文字裁切；1920正文字号14/16/18而要求16/18/20。100左右灰边COVER needs-user；125/150地图边未见同A01上下灰带（教程使净视口减高），不套用A01差异；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/042-A-05-1920x1080-100-day.png)；SHA256 `347302ed898bb8f1ef0188b5cf33956df491c758864eef730ca2f28c0606dc58`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 043 · A-05 · 1920x1080 @100 · night — FAIL

- 场景/存档身份：new save · empty; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-05-1920x1080-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-05-1920x1080-100-night.png)；SHA256 `f0abe6bbe8a521792e3786d74e3f6913d51aa97707b00a78ae0bb68a49458a7d`。
- 设计variant：`A-05--1920-100-night--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-05/mockup-1920-100-night.png)，SHA256 `1dbd258126e72e04674656c63df1a2575cc355e15da271a2005b4cfc5dbde4c0`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：空场景/教程/三卡/动作无文字裁切；1920正文字号14/16/18而要求16/18/20。100左右灰边COVER needs-user；125/150地图边未见同A01上下灰带（教程使净视口减高），不套用A01差异；600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/043-A-05-1920x1080-100-night.png)；SHA256 `6fc127412d0a7896c6aef3e6ffcdaf1dfbe817212de9102c392ba588f34255b5`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 044 · A-05 · 1920x1080 @125 · day — FAIL

- 场景/存档身份：new save · empty; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-05-1920x1080-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-05-1920x1080-125-day.png)；SHA256 `7f201c2b3c237ebfbddfec410cb4f0f86e4a9c4e8c282869638fc6f824d76563`。
- 设计variant：`A-05--1920-125-day--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-05/mockup-1920-125-day.png)，SHA256 `de0f3c9b8e2098e5dbcea33fdc2555b6de5fc7c15ae689b1e101cf6e20a40312`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/PASS/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：空场景/教程/三卡/动作无文字裁切；1920正文字号14/16/18而要求16/18/20。100左右灰边COVER needs-user；125/150地图边未见同A01上下灰带（教程使净视口减高），不套用A01差异；600 needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/044-A-05-1920x1080-125-day.png)；SHA256 `38e1b0e5c573d2b2dfa35fb9009928529c117bd5ecfb419c0d7c74c3c51a98d0`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 045 · A-05 · 1920x1080 @125 · night — FAIL

- 场景/存档身份：new save · empty; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-05-1920x1080-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-05-1920x1080-125-night.png)；SHA256 `4eeaf5860f4dd12daccfe6c061ad70d35b9cd56625acf8dab6b7ca2a6bbef4c9`。
- 设计variant：`A-05--1920-125-night--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-05/mockup-1920-125-night.png)，SHA256 `42ca57a9da43af3c520b05124c6b6159324a71937d970bbc50083660dc21a343`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/PASS/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：空场景/教程/三卡/动作无文字裁切；1920正文字号14/16/18而要求16/18/20。100左右灰边COVER needs-user；125/150地图边未见同A01上下灰带（教程使净视口减高），不套用A01差异；600 needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/045-A-05-1920x1080-125-night.png)；SHA256 `bbe8336473bdb8d76a09973e8b4736bb61abcd897476e89d9ab56dd4d36c0fba`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 046 · A-05 · 1920x1080 @150 · day — FAIL

- 场景/存档身份：new save · empty; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-05-1920x1080-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-05-1920x1080-150-day.png)；SHA256 `4b3f07c1c78d73d49b4d92a5329a017c2191f75c8e52228c60b69931fc75115d`。
- 设计variant：`A-05--1920-150-day--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-05/mockup-1920-150-day.png)，SHA256 `03b7eb3baa11eb755577fb2a7e96285ca0187511e2dfe20532651cb6d17401a3`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/PASS/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：空场景/教程/三卡/动作无文字裁切；1920正文字号14/16/18而要求16/18/20。100左右灰边COVER needs-user；125/150地图边未见同A01上下灰带（教程使净视口减高），不套用A01差异；600 needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/046-A-05-1920x1080-150-day.png)；SHA256 `ed700ea93026ca39a07633a0ad58c0a67aff5639908c68d5f92487cf09e7cb17`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 047 · A-05 · 1920x1080 @150 · night — FAIL

- 场景/存档身份：new save · empty; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-05-1920x1080-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-05-1920x1080-150-night.png)；SHA256 `267f12a256323948a097725c9fef35a03e5e2318d796e718bc7fcfde6ee1cc21`。
- 设计variant：`A-05--1920-150-night--income1`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-05/mockup-1920-150-night.png)，SHA256 `d4b60c41cf53db700dd66f3bfd9c827888339e7c5e210e0a110d856f95bad480`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/PASS/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：空场景/教程/三卡/动作无文字裁切；1920正文字号14/16/18而要求16/18/20。100左右灰边COVER needs-user；125/150地图边未见同A01上下灰带（教程使净视口减高），不套用A01差异；600 needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/047-A-05-1920x1080-150-night.png)；SHA256 `5606c499ce3dbec5b936056a9a1d98e0fb3de2528934229d7687abbf83d4b8cd`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 048 · A-11 · 1280x720 @100 · day — FAIL

- 场景/存档身份：demo-8 · bankrupt round; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-11-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-11-1280x720-100-day.png)；SHA256 `b6e8ef2c8cee165d99ae518de3ff177f6cb60ef597af801773b393808e685993`。
- 设计variant：`A-11--1280-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-11/mockup.png)，SHA256 `4d8cb69837fe2890dfa6b1e6d1f43507227bd8bb033f3214a40b5881246bed50`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT, G2-END。
- 实看：结束原因、未知收入—、设备本轮已停止、救助未使用(A11)/已使用(BANKRUPT)、保留项、上下重开入口同屏。100状态卡实高208对202，下一轮卡y450/451对444；时间宽192对188。600 needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/048-A-11-1280x720-100-day.png)；SHA256 `7f0c706f31d12462104ade60e0f9d2d3d5b3d9fea6e6149277cf53746441c41f`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 049 · A-11 · 1280x720 @100 · night — FAIL

- 场景/存档身份：demo-8 · bankrupt round; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-11-1280x720-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-11-1280x720-100-night.png)；SHA256 `73bc92d919f2bcd12cb0d84a0adb4a129c71708d733cdc0ffaf1058a8d251bbe`。
- 设计variant：`A-11--1280-100-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-11/mockup-1280-100-night.png)，SHA256 `d262cb9acad38caa7c9e8b4ee5e735b2f21658c5567086bfbad9addd07a665a8`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT, G2-END。
- 实看：结束原因、未知收入—、设备本轮已停止、救助未使用(A11)/已使用(BANKRUPT)、保留项、上下重开入口同屏。100状态卡实高208对202，下一轮卡y450/451对444；时间宽192对188。600 needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/049-A-11-1280x720-100-night.png)；SHA256 `cbd021dedeac9f5381a50e65376cb3e2803d4bebbce53bb29b4fe0facbf1b535`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 050 · A-11 · 1280x720 @125 · day — FAIL

- 场景/存档身份：demo-8 · bankrupt round; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-11-1280x720-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-11-1280x720-125-day.png)；SHA256 `a9a07adfbd21cbbad95e26bd89223a0d9ef0f13b463017a3620fa74a927dcc82`。
- 设计variant：`A-11--1280-125-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-11/mockup-1280-125-day.png)，SHA256 `20d6902141cdbbc06ff6e802eec7a9418f7b3a5a69aac2d1b28c5544e77b3cd6`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT, G2-END。
- 实看：三卡正文和全部操作可读，救助身份正确；结束横条高66/74对固定60，重开按钮被推到右端而规定mapLeft+404；地图起点174/182对168；600 needs-PM。150 BANKRUPT出现闭括号行首，非裁切。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/050-A-11-1280x720-125-day.png)；SHA256 `666ef430c9b6aaf94f3a52277ece8ea512d43cb698455bba6f031d268ee6baad`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 051 · A-11 · 1280x720 @125 · night — FAIL

- 场景/存档身份：demo-8 · bankrupt round; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-11-1280x720-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-11-1280x720-125-night.png)；SHA256 `e982171dc50abfc4bf5886b7fbae9c87f044b33d81146c7cfb527e95dcd3a7a9`。
- 设计variant：`A-11--1280-125-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-11/mockup-1280-125-night.png)，SHA256 `a1d2c3dc916e9ae4f9fc76b294c8d67dd88a93c5313f14ca39ceb0c0267cc717`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT, G2-END。
- 实看：三卡正文和全部操作可读，救助身份正确；结束横条高66/74对固定60，重开按钮被推到右端而规定mapLeft+404；地图起点174/182对168；600 needs-PM。150 BANKRUPT出现闭括号行首，非裁切。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/051-A-11-1280x720-125-night.png)；SHA256 `a53746e953be68817aca291cda181842429adcdacacbf450bd580864a080e348`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 052 · A-11 · 1280x720 @150 · day — FAIL

- 场景/存档身份：demo-8 · bankrupt round; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-11-1280x720-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-11-1280x720-150-day.png)；SHA256 `812ff9cad553436036387f0f8085815de382317ea6593f7c2dd2d97cfd9057a2`。
- 设计variant：`A-11--1280-150-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-11/mockup-1280-150-day.png)，SHA256 `8224c7640623e49be933d1138ab629c7e72ac1aeb27997b455404a3b0d6c6319`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT, G2-END。
- 实看：三卡正文和全部操作可读，救助身份正确；结束横条高66/74对固定60，重开按钮被推到右端而规定mapLeft+404；地图起点174/182对168；600 needs-PM。150 BANKRUPT出现闭括号行首，非裁切。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/052-A-11-1280x720-150-day.png)；SHA256 `243eaf80795abd25f74b8348c6e78926d633692528dda5886cfaa4b7403b7a96`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 053 · A-11 · 1280x720 @150 · night — FAIL

- 场景/存档身份：demo-8 · bankrupt round; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-11-1280x720-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-11-1280x720-150-night.png)；SHA256 `824b9c55cee4ee1dd4df71d371b476e1d459f8109c0adfbdd1cc7f1a124257b7`。
- 设计variant：`A-11--1280-150-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-11/mockup-1280-150-night.png)，SHA256 `95f6436b77d66b95a061ebe18a0421087d48e8d328d4e6a3d3bb529e00730244`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT, G2-END。
- 实看：三卡正文和全部操作可读，救助身份正确；结束横条高66/74对固定60，重开按钮被推到右端而规定mapLeft+404；地图起点174/182对168；600 needs-PM。150 BANKRUPT出现闭括号行首，非裁切。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/053-A-11-1280x720-150-night.png)；SHA256 `2a0289d15099222ff7830205a9386ed53e2f39910ec971a92cba56584d2070ec`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 054 · A-11 · 1920x1080 @100 · day — FAIL

- 场景/存档身份：demo-8 · bankrupt round; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-11-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-11-1920x1080-100-day.png)；SHA256 `0f9a3829f6a606c3ff0c7aab76210bc523932c5d066b31fa776a4b806b122d10`。
- 设计variant：`A-11--1920-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-11/mockup-1920-100-day.png)，SHA256 `bbb6edb8f3937451dc50aa281b587c681869c90fcc74502003cacd017cec3bc1`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-END。
- 实看：结束信息/救助状态/保留项及两处重开同屏；1920正文14/16/18对16/18/20；状态/新一轮卡高未按1920专表，125/150结束横条66/74对60且重开右推；100左右灰边COVER needs-user。600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/054-A-11-1920x1080-100-day.png)；SHA256 `e58ee64d917c568d1038e7282822e7a1653e8c807c8c4cd095177a710fa6a350`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 055 · A-11 · 1920x1080 @100 · night — FAIL

- 场景/存档身份：demo-8 · bankrupt round; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-11-1920x1080-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-11-1920x1080-100-night.png)；SHA256 `716d494128fab241ad8ac317b1cd51dd7fe98ba3d6713ace6b66557347d76e8a`。
- 设计variant：`A-11--1920-100-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-11/mockup-1920-100-night.png)，SHA256 `a5bc892c4d2bba1f623cabcb42dd88f7155f3123e86e0f60fff9233154ac8006`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-END。
- 实看：结束信息/救助状态/保留项及两处重开同屏；1920正文14/16/18对16/18/20；状态/新一轮卡高未按1920专表，125/150结束横条66/74对60且重开右推；100左右灰边COVER needs-user。600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/055-A-11-1920x1080-100-night.png)；SHA256 `738cced2b4ac5ea1b5f30ae9cc5fbb189e627fa310a78053276ca5cf719bfec9`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 056 · A-11 · 1920x1080 @125 · day — FAIL

- 场景/存档身份：demo-8 · bankrupt round; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-11-1920x1080-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-11-1920x1080-125-day.png)；SHA256 `88de3bc270ac0c9dfcfc4ffbf179348333c41de5b338384558bb5c36af52d95e`。
- 设计variant：`A-11--1920-125-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-11/mockup-1920-125-day.png)，SHA256 `ad61f89253611985c7c4edbe06b4cae3f3dc508c50f4b0cabec9d1f85c0ea74a`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/PASS/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-END。
- 实看：结束信息/救助状态/保留项及两处重开同屏；1920正文14/16/18对16/18/20；状态/新一轮卡高未按1920专表，125/150结束横条66/74对60且重开右推；100左右灰边COVER needs-user。600 needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/056-A-11-1920x1080-125-day.png)；SHA256 `8826023d66ea16e4933f51133d59b288628a63e75d8766bc612f047fe9a93cd5`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 057 · A-11 · 1920x1080 @125 · night — FAIL

- 场景/存档身份：demo-8 · bankrupt round; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-11-1920x1080-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-11-1920x1080-125-night.png)；SHA256 `2765c040c66d00acee60ee23ca43b781824181e5f857a104c93e897cbc79f968`。
- 设计variant：`A-11--1920-125-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-11/mockup-1920-125-night.png)，SHA256 `a0aa8babf42b306fb2c3336497d0fd3296adbf66116cb29bb12356cd090bca14`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/PASS/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-END。
- 实看：结束信息/救助状态/保留项及两处重开同屏；1920正文14/16/18对16/18/20；状态/新一轮卡高未按1920专表，125/150结束横条66/74对60且重开右推；100左右灰边COVER needs-user。600 needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/057-A-11-1920x1080-125-night.png)；SHA256 `fb505b637195673a4fbfc691b43a61fabe458f1af219f368f0a1cb1bffb807f9`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 058 · A-11 · 1920x1080 @150 · day — FAIL

- 场景/存档身份：demo-8 · bankrupt round; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-11-1920x1080-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-11-1920x1080-150-day.png)；SHA256 `6195b17ed694d74cf4f31826268df191d561225c5a4d77e62b1314c23730161b`。
- 设计variant：`A-11--1920-150-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-11/mockup-1920-150-day.png)，SHA256 `96e6b97babde7744617e54f7422c2d3ebd39f626647c6f6184f072872d275629`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/PASS/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-END。
- 实看：结束信息/救助状态/保留项及两处重开同屏；1920正文14/16/18对16/18/20；状态/新一轮卡高未按1920专表，125/150结束横条66/74对60且重开右推；100左右灰边COVER needs-user。600 needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/058-A-11-1920x1080-150-day.png)；SHA256 `1f5971be03da026c992bbdf20620e82ef09c0942426e4bb25acd406f8169d9cc`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 059 · A-11 · 1920x1080 @150 · night — FAIL

- 场景/存档身份：demo-8 · bankrupt round; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[A-11-1920x1080-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/A-11-1920x1080-150-night.png)；SHA256 `7adc4e29b703285f9cf4fe1a0bedd2acd010b89485652e34c9ec8125ca64c03b`。
- 设计variant：`A-11--1920-150-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-11/mockup-1920-150-night.png)，SHA256 `c709e87cc0997b8db380df2259b20fe976e222fa62c841c24e57acd2b1ad0fea`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/PASS/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-END。
- 实看：结束信息/救助状态/保留项及两处重开同屏；1920正文14/16/18对16/18/20；状态/新一轮卡高未按1920专表，125/150结束横条66/74对60且重开右推；100左右灰边COVER needs-user。600 needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/059-A-11-1920x1080-150-night.png)；SHA256 `3c1134bcd879e0050be19fdd4194f715dd9a05f8e4777e4868172d52fe689025`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 060 · STATE-BANKRUPT · 1280x720 @100 · day — FAIL

- 场景/存档身份：demo-8 · bankrupt round · aid used; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[STATE-BANKRUPT-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/STATE-BANKRUPT-1280x720-100-day.png)；SHA256 `b03e6197b187aee83aafb5e975ade15a4a16e817b2646f1117845f6a2a3724de`。
- 设计variant：`STATE-BANKRUPT--1280-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/STATE-BANKRUPT/mockup.png)，SHA256 `0e4a546f2da5369805e724e005ed42b7312c0385324dadd3e9fe6bceb6ff91fd`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/not-covered/PASS/PASS/PASS**；差异ID：G2-LAYOUT, G2-END。
- 实看：结束原因、未知收入—、设备本轮已停止、救助未使用(A11)/已使用(BANKRUPT)、保留项、上下重开入口同屏。100状态卡实高208对202，下一轮卡y450/451对444；时间宽192对188。600 needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/060-STATE-BANKRUPT-1280x720-100-day.png)；SHA256 `6f8861d3a9b826dc5d90a2afab49fe824f7ed8462989bc4d935631c90345db04`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 061 · STATE-BANKRUPT · 1280x720 @100 · night — FAIL

- 场景/存档身份：demo-8 · bankrupt round · aid used; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[STATE-BANKRUPT-1280x720-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/STATE-BANKRUPT-1280x720-100-night.png)；SHA256 `8065a95c9fe4081f934287a3314412567222c302b23b6a37a0f247ec7a4fc723`。
- 设计variant：`STATE-BANKRUPT--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/STATE-BANKRUPT/mockup.png)，SHA256 `0e4a546f2da5369805e724e005ed42b7312c0385324dadd3e9fe6bceb6ff91fd`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/not-covered/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT, G2-END。
- 实看：结束原因、未知收入—、设备本轮已停止、救助未使用(A11)/已使用(BANKRUPT)、保留项、上下重开入口同屏。100状态卡实高208对202，下一轮卡y450/451对444；时间宽192对188。600 needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/061-STATE-BANKRUPT-1280x720-100-night.png)；SHA256 `ed66d684e12ad1d1367b1f34958d44a15ca4394ee640e8d15bbc70b9da5c467d`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 062 · STATE-BANKRUPT · 1280x720 @125 · day — FAIL

- 场景/存档身份：demo-8 · bankrupt round · aid used; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[STATE-BANKRUPT-1280x720-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/STATE-BANKRUPT-1280x720-125-day.png)；SHA256 `63971a8d7e93d2b5cc53130d5f0b6a4bc5329224f055f30be967a87b785bb4b3`。
- 设计variant：`STATE-BANKRUPT--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/STATE-BANKRUPT/mockup.png)，SHA256 `0e4a546f2da5369805e724e005ed42b7312c0385324dadd3e9fe6bceb6ff91fd`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/not-covered/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT, G2-END。
- 实看：三卡正文和全部操作可读，救助身份正确；结束横条高66/74对固定60，重开按钮被推到右端而规定mapLeft+404；地图起点174/182对168；600 needs-PM。150 BANKRUPT出现闭括号行首，非裁切。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/062-STATE-BANKRUPT-1280x720-125-day.png)；SHA256 `aa436581f044b9ea510f2b2f0dd764dcfa6c3cfc9fd25895382b257b30bc3520`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 063 · STATE-BANKRUPT · 1280x720 @125 · night — FAIL

- 场景/存档身份：demo-8 · bankrupt round · aid used; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[STATE-BANKRUPT-1280x720-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/STATE-BANKRUPT-1280x720-125-night.png)；SHA256 `f3d4efddd11c84d8ea2df1edfe773795d5b40ff403e6fefab238dbca80e77976`。
- 设计variant：`STATE-BANKRUPT--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/STATE-BANKRUPT/mockup.png)，SHA256 `0e4a546f2da5369805e724e005ed42b7312c0385324dadd3e9fe6bceb6ff91fd`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/not-covered/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT, G2-END。
- 实看：三卡正文和全部操作可读，救助身份正确；结束横条高66/74对固定60，重开按钮被推到右端而规定mapLeft+404；地图起点174/182对168；600 needs-PM。150 BANKRUPT出现闭括号行首，非裁切。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/063-STATE-BANKRUPT-1280x720-125-night.png)；SHA256 `e0a40da3a82c6c64dd423eed8c6a0b807619c9cf73004f78c9038b9936e9d9aa`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 064 · STATE-BANKRUPT · 1280x720 @150 · day — FAIL

- 场景/存档身份：demo-8 · bankrupt round · aid used; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[STATE-BANKRUPT-1280x720-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/STATE-BANKRUPT-1280x720-150-day.png)；SHA256 `50c7d80111d9f34c34abde63b7e992339fda4c912c3031e027632560562b1e4e`。
- 设计variant：`STATE-BANKRUPT--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/STATE-BANKRUPT/mockup.png)，SHA256 `0e4a546f2da5369805e724e005ed42b7312c0385324dadd3e9fe6bceb6ff91fd`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/not-covered/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT, G2-END。
- 实看：三卡正文和全部操作可读，救助身份正确；结束横条高66/74对固定60，重开按钮被推到右端而规定mapLeft+404；地图起点174/182对168；600 needs-PM。150 BANKRUPT出现闭括号行首，非裁切。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/064-STATE-BANKRUPT-1280x720-150-day.png)；SHA256 `2c147e3ea981cd7c2060287b40aa9723878ebd6b39f62d98c05732317e22f153`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 065 · STATE-BANKRUPT · 1280x720 @150 · night — FAIL

- 场景/存档身份：demo-8 · bankrupt round · aid used; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[STATE-BANKRUPT-1280x720-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/STATE-BANKRUPT-1280x720-150-night.png)；SHA256 `2e36a1f624fe2a2749211680afdb007bd6df3b66f32d6f62104bf97b48f498c8`。
- 设计variant：`STATE-BANKRUPT--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/STATE-BANKRUPT/mockup.png)，SHA256 `0e4a546f2da5369805e724e005ed42b7312c0385324dadd3e9fe6bceb6ff91fd`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/not-covered/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT, G2-END。
- 实看：三卡正文和全部操作可读，救助身份正确；结束横条高66/74对固定60，重开按钮被推到右端而规定mapLeft+404；地图起点174/182对168；600 needs-PM。150 BANKRUPT出现闭括号行首，非裁切。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/065-STATE-BANKRUPT-1280x720-150-night.png)；SHA256 `3b5bd8f4409608c55c0ca952d489512a6e96df042bffbbefb4294434dfb98335`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 066 · STATE-BANKRUPT · 1920x1080 @100 · day — FAIL

- 场景/存档身份：demo-8 · bankrupt round · aid used; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[STATE-BANKRUPT-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/STATE-BANKRUPT-1920x1080-100-day.png)；SHA256 `ea32112b247085e008a9f0e2b05a2126182b1a346585b2cb07a843f7918e7408`。
- 设计variant：`STATE-BANKRUPT--1920-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/STATE-BANKRUPT/mockup-1920-100-day.png)，SHA256 `bbb6edb8f3937451dc50aa281b587c681869c90fcc74502003cacd017cec3bc1`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/not-covered/PASS/PASS**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-END。
- 实看：结束信息/救助状态/保留项及两处重开同屏；1920正文14/16/18对16/18/20；状态/新一轮卡高未按1920专表，125/150结束横条66/74对60且重开右推；100左右灰边COVER needs-user。600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/066-STATE-BANKRUPT-1920x1080-100-day.png)；SHA256 `ea7ce3e3033ef96dff796282082474a1384699e0a3820fa60a9dc19567474067`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 067 · STATE-BANKRUPT · 1920x1080 @100 · night — FAIL

- 场景/存档身份：demo-8 · bankrupt round · aid used; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[STATE-BANKRUPT-1920x1080-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/STATE-BANKRUPT-1920x1080-100-night.png)；SHA256 `d8c54585be9ade71f9bbd4fef8f905261c287dcc32b4379617bca91caa7b2fdf`。
- 设计variant：`STATE-BANKRUPT--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/STATE-BANKRUPT/mockup-1920-100-day.png)，SHA256 `bbb6edb8f3937451dc50aa281b587c681869c90fcc74502003cacd017cec3bc1`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-END。
- 实看：结束信息/救助状态/保留项及两处重开同屏；1920正文14/16/18对16/18/20；状态/新一轮卡高未按1920专表，125/150结束横条66/74对60且重开右推；100左右灰边COVER needs-user。600 needs-PM。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/067-STATE-BANKRUPT-1920x1080-100-night.png)；SHA256 `b302974cf9e1b0d27bf6524aa4ecda2af38e5649978e00adc58d833b96cbcaa3`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 068 · STATE-BANKRUPT · 1920x1080 @125 · day — FAIL

- 场景/存档身份：demo-8 · bankrupt round · aid used; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[STATE-BANKRUPT-1920x1080-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/STATE-BANKRUPT-1920x1080-125-day.png)；SHA256 `ba69fcb7153c8c519da6614845e33a5f673145aab5560ed907c860d1ddc08dc7`。
- 设计variant：`STATE-BANKRUPT--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/STATE-BANKRUPT/mockup-1920-100-day.png)，SHA256 `bbb6edb8f3937451dc50aa281b587c681869c90fcc74502003cacd017cec3bc1`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-END。
- 实看：结束信息/救助状态/保留项及两处重开同屏；1920正文14/16/18对16/18/20；状态/新一轮卡高未按1920专表，125/150结束横条66/74对60且重开右推；100左右灰边COVER needs-user。600 needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/068-STATE-BANKRUPT-1920x1080-125-day.png)；SHA256 `b5ffcc431c34a3c01696ff2fe622e384d2ab4da98126ad3bac29a578f9d7574a`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 069 · STATE-BANKRUPT · 1920x1080 @125 · night — FAIL

- 场景/存档身份：demo-8 · bankrupt round · aid used; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[STATE-BANKRUPT-1920x1080-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/STATE-BANKRUPT-1920x1080-125-night.png)；SHA256 `e8b7c85098ac8807422221f21f2e5e6f2442dfd877b839345295167054d15166`。
- 设计variant：`STATE-BANKRUPT--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/STATE-BANKRUPT/mockup-1920-100-day.png)，SHA256 `bbb6edb8f3937451dc50aa281b587c681869c90fcc74502003cacd017cec3bc1`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-END。
- 实看：结束信息/救助状态/保留项及两处重开同屏；1920正文14/16/18对16/18/20；状态/新一轮卡高未按1920专表，125/150结束横条66/74对60且重开右推；100左右灰边COVER needs-user。600 needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/069-STATE-BANKRUPT-1920x1080-125-night.png)；SHA256 `49798c98baefde734a4bd51d972dc1aa471c5e4fc49f7b715764b815cab80968`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 070 · STATE-BANKRUPT · 1920x1080 @150 · day — FAIL

- 场景/存档身份：demo-8 · bankrupt round · aid used; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[STATE-BANKRUPT-1920x1080-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/STATE-BANKRUPT-1920x1080-150-day.png)；SHA256 `9eb145067236e22b03cb32ad3ed2b077293528284f824c4fdefaf21fc520de50`。
- 设计variant：`STATE-BANKRUPT--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/STATE-BANKRUPT/mockup-1920-100-day.png)，SHA256 `bbb6edb8f3937451dc50aa281b587c681869c90fcc74502003cacd017cec3bc1`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-END。
- 实看：结束信息/救助状态/保留项及两处重开同屏；1920正文14/16/18对16/18/20；状态/新一轮卡高未按1920专表，125/150结束横条66/74对60且重开右推；100左右灰边COVER needs-user。600 needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/070-STATE-BANKRUPT-1920x1080-150-day.png)；SHA256 `c2e9a32290094b0e04743f9fd321f496f5a418731e82971996d45486eabde6ae`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 071 · STATE-BANKRUPT · 1920x1080 @150 · night — FAIL

- 场景/存档身份：demo-8 · bankrupt round · aid used; state bankrupt t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[STATE-BANKRUPT-1920x1080-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/STATE-BANKRUPT-1920x1080-150-night.png)；SHA256 `ed35b6feee40600b87b3d16fdb76a80aac90e0b5943fc327584b3521dff9f6be`。
- 设计variant：`STATE-BANKRUPT--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/STATE-BANKRUPT/mockup-1920-100-day.png)，SHA256 `bbb6edb8f3937451dc50aa281b587c681869c90fcc74502003cacd017cec3bc1`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT, G2-FONT-1920, G2-END。
- 实看：结束信息/救助状态/保留项及两处重开同屏；1920正文14/16/18对16/18/20；状态/新一轮卡高未按1920专表，125/150结束横条66/74对60且重开右推；100左右灰边COVER needs-user。600 needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/071-STATE-BANKRUPT-1920x1080-150-night.png)；SHA256 `b5e7c63a1ab882942f20042f398275aed2a005420c3103e14f8890a2b93e6592`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 072 · EXP-01 · 1280x720 @100 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 not researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-01-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-01-1280x720-100-day.png)；SHA256 `258cc7c6549ebcc192cad8ffbabf9c3caf850cbdb03fa357e41bb01efc65a6f6`。
- 设计variant：`EXP-01--1280-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-01/mockup.png)，SHA256 `e069b14d696f4f75b53164a96679dbf72889190ef6a71dab16c6436fced8de75`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/PASS/PASS**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-EXP-RESEARCH。
- 实看：EXP01科技锁定、完整生产层+8设备+金色扩建轮廓、两行caption、四行表/保存成功后清除说明/返回研究入口同屏。主研究按钮宽144/160/176而R9d4要求240/264/288；预览实际绘图在125/150及1920右/下露灰，未填满指定等比组件（约少24宽），1001280也少数像素。无规定模态外阴影；600 needs-PM。1920另有正文偏小。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/072-EXP-01-1280x720-100-day.png)；SHA256 `b81dd99f2c9b3559f9692bac35d0e3061064432ae12685b5737213680ddfdbb6`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 073 · EXP-01 · 1280x720 @100 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 not researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-01-1280x720-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-01-1280x720-100-night.png)；SHA256 `fe552e7be4de86e6f19737a91e5bc34801a6606236bd6f2d0c0c585a942f60bc`。
- 设计variant：`EXP-01--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-01/mockup.png)，SHA256 `e069b14d696f4f75b53164a96679dbf72889190ef6a71dab16c6436fced8de75`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-EXP-RESEARCH。
- 实看：EXP01科技锁定、完整生产层+8设备+金色扩建轮廓、两行caption、四行表/保存成功后清除说明/返回研究入口同屏。主研究按钮宽144/160/176而R9d4要求240/264/288；预览实际绘图在125/150及1920右/下露灰，未填满指定等比组件（约少24宽），1001280也少数像素。无规定模态外阴影；600 needs-PM。1920另有正文偏小。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/073-EXP-01-1280x720-100-night.png)；SHA256 `e899623a8b5fb280ad71ce0e4d8a8759c19276baa70ae46d5183df9118420cce`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 074 · EXP-01 · 1280x720 @125 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 not researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-01-1280x720-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-01-1280x720-125-day.png)；SHA256 `1815767072b0f4d08ad0c738cd4e423019fcae143bc51cbc55c42d2cc5ddb8be`。
- 设计variant：`EXP-01--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-01/mockup.png)，SHA256 `e069b14d696f4f75b53164a96679dbf72889190ef6a71dab16c6436fced8de75`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-EXP-RESEARCH。
- 实看：EXP01科技锁定、完整生产层+8设备+金色扩建轮廓、两行caption、四行表/保存成功后清除说明/返回研究入口同屏。主研究按钮宽144/160/176而R9d4要求240/264/288；预览实际绘图在125/150及1920右/下露灰，未填满指定等比组件（约少24宽），1001280也少数像素。无规定模态外阴影；600 needs-PM。1920另有正文偏小。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/074-EXP-01-1280x720-125-day.png)；SHA256 `c4914b3900b338c4a03cc3d21f0f087c8d52df60eec323cabb4e845cd4575051`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 075 · EXP-01 · 1280x720 @125 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 not researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-01-1280x720-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-01-1280x720-125-night.png)；SHA256 `58c64ac28ff8b216ee847d40333eff0b9f8c970bdd2b4de0b9ab44d69c500522`。
- 设计variant：`EXP-01--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-01/mockup.png)，SHA256 `e069b14d696f4f75b53164a96679dbf72889190ef6a71dab16c6436fced8de75`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-EXP-RESEARCH。
- 实看：EXP01科技锁定、完整生产层+8设备+金色扩建轮廓、两行caption、四行表/保存成功后清除说明/返回研究入口同屏。主研究按钮宽144/160/176而R9d4要求240/264/288；预览实际绘图在125/150及1920右/下露灰，未填满指定等比组件（约少24宽），1001280也少数像素。无规定模态外阴影；600 needs-PM。1920另有正文偏小。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/075-EXP-01-1280x720-125-night.png)；SHA256 `36832bb116fa5588a292e760049bb3e22a014590bdd31680e8ca1b520ff9abe4`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 076 · EXP-01 · 1280x720 @150 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 not researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-01-1280x720-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-01-1280x720-150-day.png)；SHA256 `08595e331f7aef5a956e5c36fb77dfd8c5fd6af0a5edc69b3f3345921fdbf5f2`。
- 设计variant：`EXP-01--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-01/mockup.png)，SHA256 `e069b14d696f4f75b53164a96679dbf72889190ef6a71dab16c6436fced8de75`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-EXP-RESEARCH。
- 实看：EXP01科技锁定、完整生产层+8设备+金色扩建轮廓、两行caption、四行表/保存成功后清除说明/返回研究入口同屏。主研究按钮宽144/160/176而R9d4要求240/264/288；预览实际绘图在125/150及1920右/下露灰，未填满指定等比组件（约少24宽），1001280也少数像素。无规定模态外阴影；600 needs-PM。1920另有正文偏小。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/076-EXP-01-1280x720-150-day.png)；SHA256 `ba0d5a57c1897ec1bd93df475eeafabc05deb9a1213dc90790147a9ffd818d22`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 077 · EXP-01 · 1280x720 @150 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 not researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-01-1280x720-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-01-1280x720-150-night.png)；SHA256 `42a027b7a2ba65e0e10691c689fee2d7c8cb01e087922f52e6814a001343c1d5`。
- 设计variant：`EXP-01--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-01/mockup.png)，SHA256 `e069b14d696f4f75b53164a96679dbf72889190ef6a71dab16c6436fced8de75`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-EXP-RESEARCH。
- 实看：EXP01科技锁定、完整生产层+8设备+金色扩建轮廓、两行caption、四行表/保存成功后清除说明/返回研究入口同屏。主研究按钮宽144/160/176而R9d4要求240/264/288；预览实际绘图在125/150及1920右/下露灰，未填满指定等比组件（约少24宽），1001280也少数像素。无规定模态外阴影；600 needs-PM。1920另有正文偏小。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/077-EXP-01-1280x720-150-night.png)；SHA256 `e1f10b63ce961c942bbf80fa807db35a4c5645ac2673d7827cfaa658c799edaa`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 078 · EXP-01 · 1920x1080 @100 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 not researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-01-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-01-1920x1080-100-day.png)；SHA256 `ae65469b9780bac72b871dc2a19541facb64270f854334c5a63a2aa117e35455`。
- 设计variant：`EXP-01--1920-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-01/mockup-1920-100-day.png)，SHA256 `fc434d1f105a922f05edcf6f96c23d9b6fef0efb39123ae48d3296a0d3493945`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/PASS/PASS**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-EXP-RESEARCH, G2-FONT-1920。
- 实看：EXP01科技锁定、完整生产层+8设备+金色扩建轮廓、两行caption、四行表/保存成功后清除说明/返回研究入口同屏。主研究按钮宽144/160/176而R9d4要求240/264/288；预览实际绘图在125/150及1920右/下露灰，未填满指定等比组件（约少24宽），1001280也少数像素。无规定模态外阴影；600 needs-PM。1920另有正文偏小。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/078-EXP-01-1920x1080-100-day.png)；SHA256 `c483e9c8630fd73d89cd54a15b88854f31d0f50374ee641432fc5091e8a84d78`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 079 · EXP-01 · 1920x1080 @100 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 not researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-01-1920x1080-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-01-1920x1080-100-night.png)；SHA256 `aff8a9f89ae1e26dfcecd8386bb6480cf8dfa3204983ad4b81f58e391c98acd4`。
- 设计variant：`EXP-01--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-01/mockup-1920-100-day.png)，SHA256 `fc434d1f105a922f05edcf6f96c23d9b6fef0efb39123ae48d3296a0d3493945`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-EXP-RESEARCH, G2-FONT-1920。
- 实看：EXP01科技锁定、完整生产层+8设备+金色扩建轮廓、两行caption、四行表/保存成功后清除说明/返回研究入口同屏。主研究按钮宽144/160/176而R9d4要求240/264/288；预览实际绘图在125/150及1920右/下露灰，未填满指定等比组件（约少24宽），1001280也少数像素。无规定模态外阴影；600 needs-PM。1920另有正文偏小。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/079-EXP-01-1920x1080-100-night.png)；SHA256 `3a52ec45f5b509d69a449826cbafbcda38dd3f388ecad3b517ca39e574f21376`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 080 · EXP-01 · 1920x1080 @125 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 not researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-01-1920x1080-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-01-1920x1080-125-day.png)；SHA256 `93a7d3e9ef2d4b7e55b2d135f09d0c892bbc456a69ac7241ed2a1cea840bc783`。
- 设计variant：`EXP-01--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-01/mockup-1920-100-day.png)，SHA256 `fc434d1f105a922f05edcf6f96c23d9b6fef0efb39123ae48d3296a0d3493945`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-EXP-RESEARCH, G2-FONT-1920。
- 实看：EXP01科技锁定、完整生产层+8设备+金色扩建轮廓、两行caption、四行表/保存成功后清除说明/返回研究入口同屏。主研究按钮宽144/160/176而R9d4要求240/264/288；预览实际绘图在125/150及1920右/下露灰，未填满指定等比组件（约少24宽），1001280也少数像素。无规定模态外阴影；600 needs-PM。1920另有正文偏小。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/080-EXP-01-1920x1080-125-day.png)；SHA256 `d3b34babac3e6436a9a0d99d36ff1d1bf7a4a0eaaf7c1ad192a753a4d2136b91`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 081 · EXP-01 · 1920x1080 @125 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 not researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-01-1920x1080-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-01-1920x1080-125-night.png)；SHA256 `0dd6d30465f21ef7e2a86b85059520ab612558e0c94d657c2532bf3749387d22`。
- 设计variant：`EXP-01--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-01/mockup-1920-100-day.png)，SHA256 `fc434d1f105a922f05edcf6f96c23d9b6fef0efb39123ae48d3296a0d3493945`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-EXP-RESEARCH, G2-FONT-1920。
- 实看：EXP01科技锁定、完整生产层+8设备+金色扩建轮廓、两行caption、四行表/保存成功后清除说明/返回研究入口同屏。主研究按钮宽144/160/176而R9d4要求240/264/288；预览实际绘图在125/150及1920右/下露灰，未填满指定等比组件（约少24宽），1001280也少数像素。无规定模态外阴影；600 needs-PM。1920另有正文偏小。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/081-EXP-01-1920x1080-125-night.png)；SHA256 `f2af21b9d34c7d759f010ee326125e6827149aa525e46ca1962f0e13737dc661`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 082 · EXP-01 · 1920x1080 @150 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 not researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-01-1920x1080-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-01-1920x1080-150-day.png)；SHA256 `65dd94f21f96303b9cb153428dcab327caf376806c1a997f2f8575b1f7f9fc2e`。
- 设计variant：`EXP-01--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-01/mockup-1920-100-day.png)，SHA256 `fc434d1f105a922f05edcf6f96c23d9b6fef0efb39123ae48d3296a0d3493945`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-EXP-RESEARCH, G2-FONT-1920。
- 实看：EXP01科技锁定、完整生产层+8设备+金色扩建轮廓、两行caption、四行表/保存成功后清除说明/返回研究入口同屏。主研究按钮宽144/160/176而R9d4要求240/264/288；预览实际绘图在125/150及1920右/下露灰，未填满指定等比组件（约少24宽），1001280也少数像素。无规定模态外阴影；600 needs-PM。1920另有正文偏小。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/082-EXP-01-1920x1080-150-day.png)；SHA256 `5074257eac24f05c1c507fc74cdbe64d8c304371dede405c93c699fcdf0df955`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 083 · EXP-01 · 1920x1080 @150 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 not researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-01-1920x1080-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-01-1920x1080-150-night.png)；SHA256 `a7093b7529917189eba33c4cc6f24b8f736fd0b886979a6ab4770f2c58663be4`。
- 设计variant：`EXP-01--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-01/mockup-1920-100-day.png)，SHA256 `fc434d1f105a922f05edcf6f96c23d9b6fef0efb39123ae48d3296a0d3493945`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-EXP-RESEARCH, G2-FONT-1920。
- 实看：EXP01科技锁定、完整生产层+8设备+金色扩建轮廓、两行caption、四行表/保存成功后清除说明/返回研究入口同屏。主研究按钮宽144/160/176而R9d4要求240/264/288；预览实际绘图在125/150及1920右/下露灰，未填满指定等比组件（约少24宽），1001280也少数像素。无规定模态外阴影；600 needs-PM。1920另有正文偏小。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/083-EXP-01-1920x1080-150-night.png)；SHA256 `8fd3eba9e1382c424242f87f9473e83e4dbc6608acfff21a1ded70d7e714bb56`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 084 · EXP-02 · 1280x720 @100 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-02-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-02-1280x720-100-day.png)；SHA256 `fc5a05fd00d4322383ab1e166907a0e883c8c26a463705f298d4334a7351fd9f`。
- 设计variant：`EXP-02--1280-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-02/mockup.png)，SHA256 `7b8c15e6bd593930261eb9fb14278e2498aa59468ba0fc590a98cb238d6ad318`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/PASS/PASS**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW。
- 实看：EXP02确认/取消两按钮、费用492/41格/当前980与购买后488、已研究及障碍清除说明全部同屏，按钮主宽240/264/288已落实。预览生产图右/下露灰（高缩放/1920明显），未达R9d4列宽对应完整画布；模态外阴影未呈现；600 needs-PM。1920正文14/16/18对16/18/20。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/084-EXP-02-1280x720-100-day.png)；SHA256 `8735c826cd9f9e3efe0d0b6dbefc294c99fe21535e32ebdf9489bfe7222db91b`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 085 · EXP-02 · 1280x720 @100 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-02-1280x720-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-02-1280x720-100-night.png)；SHA256 `0cdaed85140e09361f1d792cd07f6e80bbb0c0c315408d6e48390838e6b78388`。
- 设计variant：`EXP-02--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-02/mockup.png)，SHA256 `7b8c15e6bd593930261eb9fb14278e2498aa59468ba0fc590a98cb238d6ad318`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW。
- 实看：EXP02确认/取消两按钮、费用492/41格/当前980与购买后488、已研究及障碍清除说明全部同屏，按钮主宽240/264/288已落实。预览生产图右/下露灰（高缩放/1920明显），未达R9d4列宽对应完整画布；模态外阴影未呈现；600 needs-PM。1920正文14/16/18对16/18/20。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/085-EXP-02-1280x720-100-night.png)；SHA256 `ed7b71695cb5bfea0b804221207dcd789361f11039a4ea1a9643a2baf44dce68`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 086 · EXP-02 · 1280x720 @125 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-02-1280x720-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-02-1280x720-125-day.png)；SHA256 `d5332f9172b0862ac73e1e4618ef022269d8e60119f45340e79d7cf833ab53d5`。
- 设计variant：`EXP-02--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-02/mockup.png)，SHA256 `7b8c15e6bd593930261eb9fb14278e2498aa59468ba0fc590a98cb238d6ad318`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW。
- 实看：EXP02确认/取消两按钮、费用492/41格/当前980与购买后488、已研究及障碍清除说明全部同屏，按钮主宽240/264/288已落实。预览生产图右/下露灰（高缩放/1920明显），未达R9d4列宽对应完整画布；模态外阴影未呈现；600 needs-PM。1920正文14/16/18对16/18/20。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/086-EXP-02-1280x720-125-day.png)；SHA256 `cfdb91978a7671676dc8eb6bbdce778aa6aac93aa535b245587a2b170c793607`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 087 · EXP-02 · 1280x720 @125 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-02-1280x720-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-02-1280x720-125-night.png)；SHA256 `ba5674bfda18ddf2e452da9210eb7c6d66432c370028aa4b7ab494805b710898`。
- 设计variant：`EXP-02--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-02/mockup.png)，SHA256 `7b8c15e6bd593930261eb9fb14278e2498aa59468ba0fc590a98cb238d6ad318`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW。
- 实看：EXP02确认/取消两按钮、费用492/41格/当前980与购买后488、已研究及障碍清除说明全部同屏，按钮主宽240/264/288已落实。预览生产图右/下露灰（高缩放/1920明显），未达R9d4列宽对应完整画布；模态外阴影未呈现；600 needs-PM。1920正文14/16/18对16/18/20。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/087-EXP-02-1280x720-125-night.png)；SHA256 `3d95711778e3aa75b908b5e73d713133e11189adde76b99362383d89b2fe79b6`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 088 · EXP-02 · 1280x720 @150 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-02-1280x720-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-02-1280x720-150-day.png)；SHA256 `fff5e9c4c8725e10a39d69dcf2868d878874e31809d38cb35862f719ca890fa6`。
- 设计variant：`EXP-02--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-02/mockup.png)，SHA256 `7b8c15e6bd593930261eb9fb14278e2498aa59468ba0fc590a98cb238d6ad318`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW。
- 实看：EXP02确认/取消两按钮、费用492/41格/当前980与购买后488、已研究及障碍清除说明全部同屏，按钮主宽240/264/288已落实。预览生产图右/下露灰（高缩放/1920明显），未达R9d4列宽对应完整画布；模态外阴影未呈现；600 needs-PM。1920正文14/16/18对16/18/20。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/088-EXP-02-1280x720-150-day.png)；SHA256 `adbe5b74ab5898bc526c3f650f3200f5fe1ac11c86d31600dbdf5d9c54d55cc2`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 089 · EXP-02 · 1280x720 @150 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-02-1280x720-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-02-1280x720-150-night.png)；SHA256 `194a2f027edf27d15595f2ddf7b1d167518302b18202d84706af69669ca6815e`。
- 设计variant：`EXP-02--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-02/mockup.png)，SHA256 `7b8c15e6bd593930261eb9fb14278e2498aa59468ba0fc590a98cb238d6ad318`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW。
- 实看：EXP02确认/取消两按钮、费用492/41格/当前980与购买后488、已研究及障碍清除说明全部同屏，按钮主宽240/264/288已落实。预览生产图右/下露灰（高缩放/1920明显），未达R9d4列宽对应完整画布；模态外阴影未呈现；600 needs-PM。1920正文14/16/18对16/18/20。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/089-EXP-02-1280x720-150-night.png)；SHA256 `c6124611d04012a4f41d38f1962b06753ec6db9d9c99d76675405a9c7bf3eaef`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 090 · EXP-02 · 1920x1080 @100 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-02-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-02-1920x1080-100-day.png)；SHA256 `b77b79909483c096937a4f7cd68a6e6e619620d3cbfc5f433e3427295a95cba6`。
- 设计variant：`EXP-02--1920-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-02/mockup-1920-100-day.png)，SHA256 `0309a54f289e47a4926601827d5635a57319e2c36448b52c91e24f8b5e4ff050`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/PASS/PASS**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-FONT-1920。
- 实看：EXP02确认/取消两按钮、费用492/41格/当前980与购买后488、已研究及障碍清除说明全部同屏，按钮主宽240/264/288已落实。预览生产图右/下露灰（高缩放/1920明显），未达R9d4列宽对应完整画布；模态外阴影未呈现；600 needs-PM。1920正文14/16/18对16/18/20。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/090-EXP-02-1920x1080-100-day.png)；SHA256 `a2509acca38dead210b84e2bfa1fca4a2a2fbc1a50490bd8c2801c17db86865b`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 091 · EXP-02 · 1920x1080 @100 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-02-1920x1080-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-02-1920x1080-100-night.png)；SHA256 `c72c715da337c0dbbe358a9960c34ac28e5fed2f5f983b26ffa9e6cb2e709b00`。
- 设计variant：`EXP-02--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-02/mockup-1920-100-day.png)，SHA256 `0309a54f289e47a4926601827d5635a57319e2c36448b52c91e24f8b5e4ff050`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-FONT-1920。
- 实看：EXP02确认/取消两按钮、费用492/41格/当前980与购买后488、已研究及障碍清除说明全部同屏，按钮主宽240/264/288已落实。预览生产图右/下露灰（高缩放/1920明显），未达R9d4列宽对应完整画布；模态外阴影未呈现；600 needs-PM。1920正文14/16/18对16/18/20。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/091-EXP-02-1920x1080-100-night.png)；SHA256 `8b1abc0f72894cc9cbc398e5dd42a56721ca369402f24682956b95d6fc0ca89a`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 092 · EXP-02 · 1920x1080 @125 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-02-1920x1080-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-02-1920x1080-125-day.png)；SHA256 `55465c6b778f15c477e171af82a7d1c86c06f4569d35d73f944d56b04c615536`。
- 设计variant：`EXP-02--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-02/mockup-1920-100-day.png)，SHA256 `0309a54f289e47a4926601827d5635a57319e2c36448b52c91e24f8b5e4ff050`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-FONT-1920。
- 实看：EXP02确认/取消两按钮、费用492/41格/当前980与购买后488、已研究及障碍清除说明全部同屏，按钮主宽240/264/288已落实。预览生产图右/下露灰（高缩放/1920明显），未达R9d4列宽对应完整画布；模态外阴影未呈现；600 needs-PM。1920正文14/16/18对16/18/20。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/092-EXP-02-1920x1080-125-day.png)；SHA256 `1ec2e95d16fea351af45c8e91991461ee18c03f6529a8f546f172f34971ebf0f`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 093 · EXP-02 · 1920x1080 @125 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-02-1920x1080-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-02-1920x1080-125-night.png)；SHA256 `767482a608ac2e47c830bc934f028cf96250bf435a7ebc22c0dd39204957b85d`。
- 设计variant：`EXP-02--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-02/mockup-1920-100-day.png)，SHA256 `0309a54f289e47a4926601827d5635a57319e2c36448b52c91e24f8b5e4ff050`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-FONT-1920。
- 实看：EXP02确认/取消两按钮、费用492/41格/当前980与购买后488、已研究及障碍清除说明全部同屏，按钮主宽240/264/288已落实。预览生产图右/下露灰（高缩放/1920明显），未达R9d4列宽对应完整画布；模态外阴影未呈现；600 needs-PM。1920正文14/16/18对16/18/20。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/093-EXP-02-1920x1080-125-night.png)；SHA256 `54f2d9ae5924f6ee0db7c1f29a068b6d1fafb21140ea2141700446957e45577b`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 094 · EXP-02 · 1920x1080 @150 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-02-1920x1080-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-02-1920x1080-150-day.png)；SHA256 `6045f90e52a37801fcf8c68d3cc43955bec82412e68e9e638f1f598975280713`。
- 设计variant：`EXP-02--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-02/mockup-1920-100-day.png)，SHA256 `0309a54f289e47a4926601827d5635a57319e2c36448b52c91e24f8b5e4ff050`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-FONT-1920。
- 实看：EXP02确认/取消两按钮、费用492/41格/当前980与购买后488、已研究及障碍清除说明全部同屏，按钮主宽240/264/288已落实。预览生产图右/下露灰（高缩放/1920明显），未达R9d4列宽对应完整画布；模态外阴影未呈现；600 needs-PM。1920正文14/16/18对16/18/20。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/094-EXP-02-1920x1080-150-day.png)；SHA256 `ac3b1e3362b42b0262460883cd7326136233d69e1484b471a20d745c1ca4d39f`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 095 · EXP-02 · 1920x1080 @150 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 researched; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-02-1920x1080-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-02-1920x1080-150-night.png)；SHA256 `b07c291d0a576da8fbc2033e6c8a50bf912c4ab75bd9edb63bfec56ac4d2c483`。
- 设计variant：`EXP-02--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-02/mockup-1920-100-day.png)，SHA256 `0309a54f289e47a4926601827d5635a57319e2c36448b52c91e24f8b5e4ff050`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-FONT-1920。
- 实看：EXP02确认/取消两按钮、费用492/41格/当前980与购买后488、已研究及障碍清除说明全部同屏，按钮主宽240/264/288已落实。预览生产图右/下露灰（高缩放/1920明显），未达R9d4列宽对应完整画布；模态外阴影未呈现；600 needs-PM。1920正文14/16/18对16/18/20。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/095-EXP-02-1920x1080-150-night.png)；SHA256 `dfb9b503b8650de51e1cafc58c364982c49aa765d1c9b8c3ad8f03d4dafdadb1`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 096 · EXP-04 · 1280x720 @100 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 researched · 400 金币; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-04-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-04-1280x720-100-day.png)；SHA256 `cc45c7a36884f0ed77cd7aeb51a4e5f039486710da9c658945692b77c5da15d9`。
- 设计variant：`EXP-04--1280-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-04/mockup.png)，SHA256 `aff95e0b2d8d2766ef59e0910c7814b29b0d59c55ea1e97f3ecc0ebc0f189726`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/PASS/PASS**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW。
- 实看：EXP04已研究但400差92，未购买/土地保持未购、暗金禁用确认及返回均可见，无负购买余额或错误科技锁定；预览右下灰余量、模态外阴影同EXP02差异；600 needs-PM。1920字号偏小。双条件不足/失败重入等未覆盖。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/096-EXP-04-1280x720-100-day.png)；SHA256 `a365132b3504b2e91d12f18a318607014b236e6ede1d7be6ab8b15b2e04c17bc`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 097 · EXP-04 · 1280x720 @100 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 researched · 400 金币; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-04-1280x720-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-04-1280x720-100-night.png)；SHA256 `0f0946becd0dfa0d09fec2dac5d1bc2d58a59330b14aa1a4237e394b8004eac1`。
- 设计variant：`EXP-04--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-04/mockup.png)，SHA256 `aff95e0b2d8d2766ef59e0910c7814b29b0d59c55ea1e97f3ecc0ebc0f189726`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW。
- 实看：EXP04已研究但400差92，未购买/土地保持未购、暗金禁用确认及返回均可见，无负购买余额或错误科技锁定；预览右下灰余量、模态外阴影同EXP02差异；600 needs-PM。1920字号偏小。双条件不足/失败重入等未覆盖。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/097-EXP-04-1280x720-100-night.png)；SHA256 `808f4ce3a1bf68902a409184e6f65c5ace74f96bc48ef7547b8763a572e830c2`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 098 · EXP-04 · 1280x720 @125 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 researched · 400 金币; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-04-1280x720-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-04-1280x720-125-day.png)；SHA256 `c0b6638e583f487536c0be0bed5da7f1197c89f9a5d767e0eaf4947a1dd11a78`。
- 设计variant：`EXP-04--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-04/mockup.png)，SHA256 `aff95e0b2d8d2766ef59e0910c7814b29b0d59c55ea1e97f3ecc0ebc0f189726`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW。
- 实看：EXP04已研究但400差92，未购买/土地保持未购、暗金禁用确认及返回均可见，无负购买余额或错误科技锁定；预览右下灰余量、模态外阴影同EXP02差异；600 needs-PM。1920字号偏小。双条件不足/失败重入等未覆盖。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/098-EXP-04-1280x720-125-day.png)；SHA256 `20a4652a2f45067d16e9c72e956e92abfbda6434b0c4a624928ca369755762d5`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 099 · EXP-04 · 1280x720 @125 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 researched · 400 金币; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-04-1280x720-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-04-1280x720-125-night.png)；SHA256 `d8c64bf72aab96d8ce516759c6aa2f67c7992356acf9ba7f290a02cad09ead11`。
- 设计variant：`EXP-04--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-04/mockup.png)，SHA256 `aff95e0b2d8d2766ef59e0910c7814b29b0d59c55ea1e97f3ecc0ebc0f189726`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW。
- 实看：EXP04已研究但400差92，未购买/土地保持未购、暗金禁用确认及返回均可见，无负购买余额或错误科技锁定；预览右下灰余量、模态外阴影同EXP02差异；600 needs-PM。1920字号偏小。双条件不足/失败重入等未覆盖。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/099-EXP-04-1280x720-125-night.png)；SHA256 `f2bc09d6042e459543ebdbe32d2a0240515f7b61155262bf9d7397d1a853a435`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 100 · EXP-04 · 1280x720 @150 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 researched · 400 金币; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-04-1280x720-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-04-1280x720-150-day.png)；SHA256 `ad1f11b0e7e33af84c2fba43c5b0e8b2bff6791261c7ec0f474fdf9a2fb1ce96`。
- 设计variant：`EXP-04--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-04/mockup.png)，SHA256 `aff95e0b2d8d2766ef59e0910c7814b29b0d59c55ea1e97f3ecc0ebc0f189726`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW。
- 实看：EXP04已研究但400差92，未购买/土地保持未购、暗金禁用确认及返回均可见，无负购买余额或错误科技锁定；预览右下灰余量、模态外阴影同EXP02差异；600 needs-PM。1920字号偏小。双条件不足/失败重入等未覆盖。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/100-EXP-04-1280x720-150-day.png)；SHA256 `854573d8857e28ab94992bfd4460c012183c768212f8ffc8e1ebaafef8916bf2`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 101 · EXP-04 · 1280x720 @150 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 researched · 400 金币; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-04-1280x720-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-04-1280x720-150-night.png)；SHA256 `5a8e1a6d1ad86eea06d8eb9389d02cff37a7b9e0241567f376d0f9f4e920c1fc`。
- 设计variant：`EXP-04--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-04/mockup.png)，SHA256 `aff95e0b2d8d2766ef59e0910c7814b29b0d59c55ea1e97f3ecc0ebc0f189726`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW。
- 实看：EXP04已研究但400差92，未购买/土地保持未购、暗金禁用确认及返回均可见，无负购买余额或错误科技锁定；预览右下灰余量、模态外阴影同EXP02差异；600 needs-PM。1920字号偏小。双条件不足/失败重入等未覆盖。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/101-EXP-04-1280x720-150-night.png)；SHA256 `6c3bbf24830a265d0e3bc8a536b068a4001302e52d3dff4d86d8064ffaf8c9af`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 102 · EXP-04 · 1920x1080 @100 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 researched · 400 金币; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-04-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-04-1920x1080-100-day.png)；SHA256 `b80469c4036c26e36c501e83fa0b293b81ef80ab6f31c0311ea15e2016962cc4`。
- 设计variant：`EXP-04--1920-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-04/mockup-1920-100-day.png)，SHA256 `82740d0c845e2907a6a26fbc1f0049ff2bfade77e26a8edd4034415d2eb0a174`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/PASS/PASS**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-FONT-1920。
- 实看：EXP04已研究但400差92，未购买/土地保持未购、暗金禁用确认及返回均可见，无负购买余额或错误科技锁定；预览右下灰余量、模态外阴影同EXP02差异；600 needs-PM。1920字号偏小。双条件不足/失败重入等未覆盖。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/102-EXP-04-1920x1080-100-day.png)；SHA256 `3b6db478126a4e4744acf3a3c59fbe2cea437879655f61cee6212f0f05ddd533`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 103 · EXP-04 · 1920x1080 @100 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 researched · 400 金币; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-04-1920x1080-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-04-1920x1080-100-night.png)；SHA256 `07ab56968e85f758d238d165d1075fdb0d191fc3205a992e551a351f6bb9c4b6`。
- 设计variant：`EXP-04--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-04/mockup-1920-100-day.png)，SHA256 `82740d0c845e2907a6a26fbc1f0049ff2bfade77e26a8edd4034415d2eb0a174`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-FONT-1920。
- 实看：EXP04已研究但400差92，未购买/土地保持未购、暗金禁用确认及返回均可见，无负购买余额或错误科技锁定；预览右下灰余量、模态外阴影同EXP02差异；600 needs-PM。1920字号偏小。双条件不足/失败重入等未覆盖。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/103-EXP-04-1920x1080-100-night.png)；SHA256 `3f1723072fcfbc3f7de11e9cd0d377c16af6ea0b81395a7956e6e5b60beee6ef`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 104 · EXP-04 · 1920x1080 @125 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 researched · 400 金币; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-04-1920x1080-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-04-1920x1080-125-day.png)；SHA256 `4a55afcdc617939fe5660c3601ce0f464978ee4e6432e7db0d3edaf6860dcbbb`。
- 设计variant：`EXP-04--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-04/mockup-1920-100-day.png)，SHA256 `82740d0c845e2907a6a26fbc1f0049ff2bfade77e26a8edd4034415d2eb0a174`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-FONT-1920。
- 实看：EXP04已研究但400差92，未购买/土地保持未购、暗金禁用确认及返回均可见，无负购买余额或错误科技锁定；预览右下灰余量、模态外阴影同EXP02差异；600 needs-PM。1920字号偏小。双条件不足/失败重入等未覆盖。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/104-EXP-04-1920x1080-125-day.png)；SHA256 `07d4914d3fb05b3668c5ddebf6bbfc08e1df30e1b7faffff8a9a31051a0e0f35`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 105 · EXP-04 · 1920x1080 @125 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 researched · 400 金币; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-04-1920x1080-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-04-1920x1080-125-night.png)；SHA256 `adb30152c63eeeabf979d9c4035ce9cdb68c8176acc9e2a40111a89dc14dd301`。
- 设计variant：`EXP-04--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-04/mockup-1920-100-day.png)，SHA256 `82740d0c845e2907a6a26fbc1f0049ff2bfade77e26a8edd4034415d2eb0a174`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-FONT-1920。
- 实看：EXP04已研究但400差92，未购买/土地保持未购、暗金禁用确认及返回均可见，无负购买余额或错误科技锁定；预览右下灰余量、模态外阴影同EXP02差异；600 needs-PM。1920字号偏小。双条件不足/失败重入等未覆盖。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/105-EXP-04-1920x1080-125-night.png)；SHA256 `2cc7ee7886144c1cdc91aba33bd2af60fb54aec70d47d7b6d52ddcb6fb031e5c`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 106 · EXP-04 · 1920x1080 @150 · day — FAIL

- 场景/存档身份：demo-8 · T1-01 researched · 400 金币; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-04-1920x1080-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-04-1920x1080-150-day.png)；SHA256 `e110af79059af281d1fbb5afe4630a9b8451a87291e78491ffa544a763a7b518`。
- 设计variant：`EXP-04--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-04/mockup-1920-100-day.png)，SHA256 `82740d0c845e2907a6a26fbc1f0049ff2bfade77e26a8edd4034415d2eb0a174`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-FONT-1920。
- 实看：EXP04已研究但400差92，未购买/土地保持未购、暗金禁用确认及返回均可见，无负购买余额或错误科技锁定；预览右下灰余量、模态外阴影同EXP02差异；600 needs-PM。1920字号偏小。双条件不足/失败重入等未覆盖。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/106-EXP-04-1920x1080-150-day.png)；SHA256 `29b8ff7b72cde1be21e927e6d161e07f173efd4df434512aa6c509a4451681ec`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 107 · EXP-04 · 1920x1080 @150 · night — FAIL

- 场景/存档身份：demo-8 · T1-01 researched · 400 金币; state ready t=0 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[EXP-04-1920x1080-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/EXP-04-1920x1080-150-night.png)；SHA256 `a75bc864589e908c7a32196fb855afd86c18dd85704358ab03cdfa588bdf5d51`。
- 设计variant：`EXP-04--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/EXP-04/mockup-1920-100-day.png)，SHA256 `82740d0c845e2907a6a26fbc1f0049ff2bfade77e26a8edd4034415d2eb0a174`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-EXP-PREVIEW, G2-MONEY-ICON, G2-EXP-SHADOW, G2-FONT-1920。
- 实看：EXP04已研究但400差92，未购买/土地保持未购、暗金禁用确认及返回均可见，无负购买余额或错误科技锁定；预览右下灰余量、模态外阴影同EXP02差异；600 needs-PM。1920字号偏小。双条件不足/失败重入等未覆盖。 费用/当前金币/差额摘要以文字显示，缺R9d4 §4要求的正式金额图标；总价表格图标存在，不能替代摘要图标。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/107-EXP-04-1920x1080-150-night.png)；SHA256 `77c9ac7d4dad644e5cdf82c2ca9dc5b1fa5bd0cce149aad36162db9476a95567`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 108 · REG-LIST · 1280x720 @100 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[REG-LIST-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/REG-LIST-1280x720-100-day.png)；SHA256 `7d2c999e782525f9480c4a91e3a3e51650b7f40d745a29aa6967d48e293a5ce9`。
- 设计variant：`REG-LIST--1280-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/REG-LIST/mockup.png)，SHA256 `9d28587c09380f2496d4b9d4ecc69dc9753f57a5b2fffeeb48beb4765b024fd3`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/PASS/FAIL/PASS/PASS/PASS**；差异ID：G2-REG-STYLE。
- 实看：区域页六张生产地貌缩略图及已批准caption已呈现；当前首屏六场地名称、状态及入口均可读。金色返回/进入/查看条件按钮仍为平涂#E7B45A，未采用#EDBA70→#D59A4B渐变。时间块宽192对188。600来源needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/108-REG-LIST-1280x720-100-day.png)；SHA256 `fd00eabdc07a3f21910a35dbf768cab087e118a772eae3962506ed990c8e3c74`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 109 · REG-LIST · 1280x720 @100 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[REG-LIST-1280x720-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/REG-LIST-1280x720-100-night.png)；SHA256 `f60639310f18ec585b69cefc3e9566a609e5b6d8aafe06940c59d560ed457c1e`。
- 设计variant：`REG-LIST--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/REG-LIST/mockup.png)，SHA256 `9d28587c09380f2496d4b9d4ecc69dc9753f57a5b2fffeeb48beb4765b024fd3`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-REG-STYLE。
- 实看：区域页六张生产地貌缩略图及已批准caption已呈现；当前首屏六场地名称、状态及入口均可读。金色返回/进入/查看条件按钮仍为平涂#E7B45A，未采用#EDBA70→#D59A4B渐变。时间块宽192对188。600来源needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/109-REG-LIST-1280x720-100-night.png)；SHA256 `6492d6100a069dfbab1f090e272f531d89a7417487d03e00070107a73a281e77`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 110 · REG-LIST · 1280x720 @125 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[REG-LIST-1280x720-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/REG-LIST-1280x720-125-day.png)；SHA256 `8fff32c47e2ae30423806552495588e950888326b29097a8a73cb1cbed851e94`。
- 设计variant：`REG-LIST--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/REG-LIST/mockup.png)，SHA256 `9d28587c09380f2496d4b9d4ecc69dc9753f57a5b2fffeeb48beb4765b024fd3`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-REG-STYLE。
- 实看：区域页六张生产地貌缩略图及已批准caption已呈现；125下排名称/入口在滚动区下方。金色返回/进入/查看条件按钮仍为平涂#E7B45A，未采用#EDBA70→#D59A4B渐变。时间块x190/193对规定188。缺此缩放精确设计PNG；不凭首屏卡数差直接判“必须六卡同屏”违规，对这部分保留not-covered。600来源needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/110-REG-LIST-1280x720-125-day.png)；SHA256 `a5774098d02fd4ea92633362883225755b92a50508f9d3b45f4b86c813dc8a90`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 111 · REG-LIST · 1280x720 @125 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[REG-LIST-1280x720-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/REG-LIST-1280x720-125-night.png)；SHA256 `69d76d540842141e449ec94b2c9af35bad93600b86eca58a6c8ad4457738ddce`。
- 设计variant：`REG-LIST--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/REG-LIST/mockup.png)，SHA256 `9d28587c09380f2496d4b9d4ecc69dc9753f57a5b2fffeeb48beb4765b024fd3`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-REG-STYLE。
- 实看：区域页六张生产地貌缩略图及已批准caption已呈现；125下排名称/入口在滚动区下方。金色返回/进入/查看条件按钮仍为平涂#E7B45A，未采用#EDBA70→#D59A4B渐变。时间块x190/193对规定188。缺此缩放精确设计PNG；不凭首屏卡数差直接判“必须六卡同屏”违规，对这部分保留not-covered。600来源needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/111-REG-LIST-1280x720-125-night.png)；SHA256 `cf616cd3557ee93dc14984595a79982ba41439ae45b9272fbe3f674a83c3a72f`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 112 · REG-LIST · 1280x720 @150 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[REG-LIST-1280x720-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/REG-LIST-1280x720-150-day.png)；SHA256 `6e198ecd6d0e03ea44d799567f031ba03389ad9824a269ad08eb94092407d9dc`。
- 设计variant：`REG-LIST--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/REG-LIST/mockup.png)，SHA256 `9d28587c09380f2496d4b9d4ecc69dc9753f57a5b2fffeeb48beb4765b024fd3`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-REG-STYLE。
- 实看：区域页六张生产地貌缩略图及已批准caption已呈现；150为两列，首屏仅第一排完整，其余在滚动区下方。金色返回/进入/查看条件按钮仍为平涂#E7B45A，未采用#EDBA70→#D59A4B渐变。时间块x190/193对规定188。缺此缩放精确设计PNG；不凭首屏卡数差直接判“必须六卡同屏”违规，对这部分保留not-covered。600来源needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/112-REG-LIST-1280x720-150-day.png)；SHA256 `2b2f7dff6e0d6d34a6b18176d878b93886ed7cb174622b669a21eafb4bdd1741`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 113 · REG-LIST · 1280x720 @150 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[REG-LIST-1280x720-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/REG-LIST-1280x720-150-night.png)；SHA256 `72c45f59b36161e4956d4368c8fe1745ff96e3ed9864bbf130a4625d60450e86`。
- 设计variant：`REG-LIST--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/REG-LIST/mockup.png)，SHA256 `9d28587c09380f2496d4b9d4ecc69dc9753f57a5b2fffeeb48beb4765b024fd3`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-REG-STYLE。
- 实看：区域页六张生产地貌缩略图及已批准caption已呈现；150为两列，首屏仅第一排完整，其余在滚动区下方。金色返回/进入/查看条件按钮仍为平涂#E7B45A，未采用#EDBA70→#D59A4B渐变。时间块x190/193对规定188。缺此缩放精确设计PNG；不凭首屏卡数差直接判“必须六卡同屏”违规，对这部分保留not-covered。600来源needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/113-REG-LIST-1280x720-150-night.png)；SHA256 `6e6ed5d63bcef2868755dee3eebec48579657e1b7dad319b8565ce71558873df`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 114 · REG-LIST · 1920x1080 @100 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[REG-LIST-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/REG-LIST-1920x1080-100-day.png)；SHA256 `aad6e3b1ab184d957a49b7dbdfd21f4b4f73f4284e7fd6d9fb1672e29a9d463c`。
- 设计variant：`REG-LIST--1920-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/REG-LIST/mockup-1920-100-day.png)，SHA256 `b188a98aec752f76cec8d9adc9b80e7e9085f0a66ff2ec30e332e3d61b5f0031`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**PASS/PASS/FAIL/PASS/PASS/PASS**；差异ID：G2-REG-STYLE, G2-FONT-1920。
- 实看：区域页六张生产地貌缩略图及已批准caption已呈现；当前首屏六场地名称、状态及入口均可读。金色返回/进入/查看条件按钮仍为平涂#E7B45A，未采用#EDBA70→#D59A4B渐变。1920正文14/16/18对规定16/18/20。600来源needs-PM。
- 保留：FONT-600: needs-PM。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/114-REG-LIST-1920x1080-100-day.png)；SHA256 `fa0fc81c9a6d6ec185ad43e17897c4e9a0d71ac29fd3ff388c531e092a27b397`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 115 · REG-LIST · 1920x1080 @100 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[REG-LIST-1920x1080-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/REG-LIST-1920x1080-100-night.png)；SHA256 `af448812a81cc24559e38a452f4ae82a2e0e2b3d882a727bdf9d0fba752a6961`。
- 设计variant：`REG-LIST--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/REG-LIST/mockup-1920-100-day.png)，SHA256 `b188a98aec752f76cec8d9adc9b80e7e9085f0a66ff2ec30e332e3d61b5f0031`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**not-covered/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-REG-STYLE, G2-FONT-1920。
- 实看：区域页六张生产地貌缩略图及已批准caption已呈现；当前首屏六场地名称、状态及入口均可读。金色返回/进入/查看条件按钮仍为平涂#E7B45A，未采用#EDBA70→#D59A4B渐变。1920正文14/16/18对规定16/18/20。600来源needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/115-REG-LIST-1920x1080-100-night.png)；SHA256 `bebbe1ceececbc36f1907064a0dca67252c05ca53b95a20e6e30cd7c05e8cc30`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 116 · REG-LIST · 1920x1080 @125 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[REG-LIST-1920x1080-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/REG-LIST-1920x1080-125-day.png)；SHA256 `d05a02dbb5adc0ae3e0f4965ad752ad4c2a61d82d625d50e0bf2924743a8ea38`。
- 设计variant：`REG-LIST--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/REG-LIST/mockup-1920-100-day.png)，SHA256 `b188a98aec752f76cec8d9adc9b80e7e9085f0a66ff2ec30e332e3d61b5f0031`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**not-covered/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-REG-STYLE, G2-FONT-1920。
- 实看：区域页六张生产地貌缩略图及已批准caption已呈现；当前首屏六场地名称、状态及入口均可读。金色返回/进入/查看条件按钮仍为平涂#E7B45A，未采用#EDBA70→#D59A4B渐变。1920正文14/16/18对规定16/18/20。缺此缩放精确设计PNG；不凭首屏卡数差直接判“必须六卡同屏”违规，对这部分保留not-covered。600来源needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/116-REG-LIST-1920x1080-125-day.png)；SHA256 `7379b8e04cb7815feea69ffe0055b7617deab1a0ae5c7779d58b800e724f1224`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 117 · REG-LIST · 1920x1080 @125 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[REG-LIST-1920x1080-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/REG-LIST-1920x1080-125-night.png)；SHA256 `d9ff36927f2482cf7e2a0470019a1deb7c6f32e110ea69ece17b8c066dfa852f`。
- 设计variant：`REG-LIST--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/REG-LIST/mockup-1920-100-day.png)，SHA256 `b188a98aec752f76cec8d9adc9b80e7e9085f0a66ff2ec30e332e3d61b5f0031`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**not-covered/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-REG-STYLE, G2-FONT-1920。
- 实看：区域页六张生产地貌缩略图及已批准caption已呈现；当前首屏六场地名称、状态及入口均可读。金色返回/进入/查看条件按钮仍为平涂#E7B45A，未采用#EDBA70→#D59A4B渐变。1920正文14/16/18对规定16/18/20。缺此缩放精确设计PNG；不凭首屏卡数差直接判“必须六卡同屏”违规，对这部分保留not-covered。600来源needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/117-REG-LIST-1920x1080-125-night.png)；SHA256 `6228e236e0a6b759e185783ddc329cf83b0c394493683950d5119071fb4968cc`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 118 · REG-LIST · 1920x1080 @150 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[REG-LIST-1920x1080-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/REG-LIST-1920x1080-150-day.png)；SHA256 `f74f94f8d4a1e2f350b8245665e5bd57381f4a1117241aa7deaebc3073f14322`。
- 设计variant：`REG-LIST--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/REG-LIST/mockup-1920-100-day.png)，SHA256 `b188a98aec752f76cec8d9adc9b80e7e9085f0a66ff2ec30e332e3d61b5f0031`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**not-covered/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-REG-STYLE, G2-FONT-1920。
- 实看：区域页六张生产地貌缩略图及已批准caption已呈现；当前首屏六场地名称、状态及入口均可读。金色返回/进入/查看条件按钮仍为平涂#E7B45A，未采用#EDBA70→#D59A4B渐变。1920正文14/16/18对规定16/18/20。缺此缩放精确设计PNG；不凭首屏卡数差直接判“必须六卡同屏”违规，对这部分保留not-covered。600来源needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/118-REG-LIST-1920x1080-150-day.png)；SHA256 `daaf7ba95b72f02ecc13a051fdc5fed5356e678394b47c563719eeda222ad9a8`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 119 · REG-LIST · 1920x1080 @150 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[REG-LIST-1920x1080-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/REG-LIST-1920x1080-150-night.png)；SHA256 `e58f34590ddc753655b15190d367b39e7cfb963c43e00aae1070c861c4153619`。
- 设计variant：`REG-LIST--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/REG-LIST/mockup-1920-100-day.png)，SHA256 `b188a98aec752f76cec8d9adc9b80e7e9085f0a66ff2ec30e332e3d61b5f0031`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**not-covered/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-REG-STYLE, G2-FONT-1920。
- 实看：区域页六张生产地貌缩略图及已批准caption已呈现；当前首屏六场地名称、状态及入口均可读。金色返回/进入/查看条件按钮仍为平涂#E7B45A，未采用#EDBA70→#D59A4B渐变。1920正文14/16/18对规定16/18/20。缺此缩放精确设计PNG；不凭首屏卡数差直接判“必须六卡同屏”违规，对这部分保留not-covered。600来源needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/119-REG-LIST-1920x1080-150-night.png)；SHA256 `3e458ed68f7166a2345e838cc3fc6437edf1e975e6ca43d9158d2d82c880407a`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 120 · LAY-01 · 1280x720 @100 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft placing G1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-01-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-01-1280x720-100-day.png)；SHA256 `dfd7b3fdb25282b95968edce6c47d57060b6b1a0380af0534aa1cdd0475c6464`。
- 设计variant：`LAY-01--1280-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-01/mockup.png)，SHA256 `df53286995b4c4f6cfbf2a7fe5dbec3f6bba758dffa49c4bfb9c0150296aa5da`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAY-ROWS, G2-MONEY-ICON。
- 实看：三栏、当前预览✓、右侧路径/预测/采购三卡、图标金额及固定动作均可见。路径节点名称和状态挤在上部，未按R9d4规定的26+26行框垂直居中；例如100上排节点y109至161，文字约y110/123。顶部当前建筑价格仍为“360 金币”而非正式图标；600 needs-PM。
- 保留：FONT-600: needs-PM；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/120-LAY-01-1280x720-100-day.png)；SHA256 `0a14319752f0ac7765c6e071c6d21084c30faf37ad8dec6c1b3045eed9cab058`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 121 · LAY-01 · 1280x720 @100 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft placing G1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-01-1280x720-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-01-1280x720-100-night.png)；SHA256 `4ea0356f10e18b26443c520a5c08e9a1bbca78ccd7d0699bc8422aeb89cc9a94`。
- 设计variant：`LAY-01--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-01/mockup.png)，SHA256 `df53286995b4c4f6cfbf2a7fe5dbec3f6bba758dffa49c4bfb9c0150296aa5da`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAY-ROWS, G2-MONEY-ICON。
- 实看：三栏、当前预览✓、右侧路径/预测/采购三卡、图标金额及固定动作均可见。路径节点名称和状态挤在上部，未按R9d4规定的26+26行框垂直居中；例如100上排节点y109至161，文字约y110/123。顶部当前建筑价格仍为“360 金币”而非正式图标；600 needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/121-LAY-01-1280x720-100-night.png)；SHA256 `ea3eb53b861062fc446a81d9072d0a75e4dd448b506dca683db087929a33fe14`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 122 · LAY-01 · 1280x720 @125 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft placing G1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-01-1280x720-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-01-1280x720-125-day.png)；SHA256 `b1d7db6b70869ec02a45f630d1a82577bd47f9ae961693806c6f9259a9b90d93`。
- 设计variant：`LAY-01--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-01/mockup.png)，SHA256 `df53286995b4c4f6cfbf2a7fe5dbec3f6bba758dffa49c4bfb9c0150296aa5da`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAY-ROWS, G2-MONEY-ICON。
- 实看：三栏、当前预览✓、右侧路径/预测/采购三卡、图标金额及固定动作均可见。路径节点名称和状态挤在上部，未按R9d4规定的26+26行框垂直居中；例如100上排节点y109至161，文字约y110/123。125左下页签约480、固定操作576，对规定484/580；上排约106、下排163，对110/170。顶部当前建筑价格仍为“360 金币”而非正式图标；600 needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/122-LAY-01-1280x720-125-day.png)；SHA256 `2f8a80cc97c2e853c1e1fada5c6c767622ca5c03dd61a906cd8b653210bf4cda`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 123 · LAY-01 · 1280x720 @125 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft placing G1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-01-1280x720-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-01-1280x720-125-night.png)；SHA256 `f7bae1f02e2b107f4749bfc1465d2e944e753fa599c030173078aa8ad8206452`。
- 设计variant：`LAY-01--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-01/mockup.png)，SHA256 `df53286995b4c4f6cfbf2a7fe5dbec3f6bba758dffa49c4bfb9c0150296aa5da`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAY-ROWS, G2-MONEY-ICON。
- 实看：三栏、当前预览✓、右侧路径/预测/采购三卡、图标金额及固定动作均可见。路径节点名称和状态挤在上部，未按R9d4规定的26+26行框垂直居中；例如100上排节点y109至161，文字约y110/123。125左下页签约480、固定操作576，对规定484/580；上排约106、下排163，对110/170。顶部当前建筑价格仍为“360 金币”而非正式图标；600 needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/123-LAY-01-1280x720-125-night.png)；SHA256 `59df58ce5a3e658b700b0d061527165820a38c872e533effcee20cfd091e46d5`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 124 · LAY-01 · 1280x720 @150 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft placing G1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-01-1280x720-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-01-1280x720-150-day.png)；SHA256 `a66a1a159fb149ec5730f33cfbe69cd18e70dcd93e094e374cc4df67983a534e`。
- 设计variant：`LAY-01--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-01/mockup.png)，SHA256 `df53286995b4c4f6cfbf2a7fe5dbec3f6bba758dffa49c4bfb9c0150296aa5da`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-LAY-ROWS, G2-MONEY-ICON, G2-LAY-FOOTER。
- 实看：1280@150三栏与六路径、预览✓可见；底部按钮行约y632、原因行679至719，超出应有y620至708的88px底栏（窗口底无12px余量）。右路径第一卡约162高对152，采购卡约200高但撤销新增挤入标题行；节点名称/状态堆上部、未按26+26行框；左tabs480、操作578附近对484/580。字体600待定。 当前建筑价格仍以“金币”文字替代正式图标；600 needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/124-LAY-01-1280x720-150-day.png)；SHA256 `9cb792cff66f81f0bf38d5ae37f9acf3116da098ccda2136c80c6e1acb207748`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 125 · LAY-01 · 1280x720 @150 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft placing G1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-01-1280x720-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-01-1280x720-150-night.png)；SHA256 `be51cd365995ef13050063328804569a0b1417f83dde2f6273a96efc61388469`。
- 设计variant：`LAY-01--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-01/mockup.png)，SHA256 `df53286995b4c4f6cfbf2a7fe5dbec3f6bba758dffa49c4bfb9c0150296aa5da`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/FAIL/not-covered/not-covered**；差异ID：G2-LAY-ROWS, G2-MONEY-ICON, G2-LAY-FOOTER。
- 实看：1280@150三栏与六路径、预览✓可见；底部按钮行约y632、原因行679至719，超出应有y620至708的88px底栏（窗口底无12px余量）。右路径第一卡约162高对152，采购卡约200高但撤销新增挤入标题行；节点名称/状态堆上部、未按26+26行框；左tabs480、操作578附近对484/580。字体600待定。 当前建筑价格仍以“金币”文字替代正式图标；600 needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/125-LAY-01-1280x720-150-night.png)；SHA256 `972147ac1ad5f0aab107735f7076e0dc884b502e36eddb80d0ac9c986687e479`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 126 · LAY-01 · 1920x1080 @100 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft placing G1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-01-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-01-1920x1080-100-day.png)；SHA256 `c3c764cd24cdf264cdf84028883526741c6f9d2a71602d2593320d843728afc1`。
- 设计variant：`LAY-01--1920-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-01/mockup-1920-100-day.png)，SHA256 `441b29aeb94a5e0a6300d395fd2adf1e354633e44fc4fb68ec24856e682e7ac7`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAY-ROWS, G2-MONEY-ICON。
- 实看：1920六变体当前预览✓完整、左右三卡/金额图标/全部固定动作可见；路径节点名称/状态集中在上部，未各占26px行框；150路径卡高约162对152、采购卡高约224对200，后续说明下推。125/150左下tabs/操作行向上偏（约744/936、736/928对748/940）。未把允许的列表滚动当整页裁切。 当前建筑价格仍以“金币”文字替代正式图标；600 needs-PM。
- 保留：FONT-600: needs-PM；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/126-LAY-01-1920x1080-100-day.png)；SHA256 `28a6117624f93e83493d542e242b8b01742d94ee0bee36f92b6bbf00a8d88b7c`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 127 · LAY-01 · 1920x1080 @100 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft placing G1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-01-1920x1080-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-01-1920x1080-100-night.png)；SHA256 `15850d2568a8173224761f3360b1afb87297c3cbc4fce813bc568469324dd84d`。
- 设计variant：`LAY-01--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-01/mockup-1920-100-day.png)，SHA256 `441b29aeb94a5e0a6300d395fd2adf1e354633e44fc4fb68ec24856e682e7ac7`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAY-ROWS, G2-MONEY-ICON。
- 实看：1920六变体当前预览✓完整、左右三卡/金额图标/全部固定动作可见；路径节点名称/状态集中在上部，未各占26px行框；150路径卡高约162对152、采购卡高约224对200，后续说明下推。125/150左下tabs/操作行向上偏（约744/936、736/928对748/940）。未把允许的列表滚动当整页裁切。 当前建筑价格仍以“金币”文字替代正式图标；600 needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/127-LAY-01-1920x1080-100-night.png)；SHA256 `cc3306170f266852208640899116a1bb737e77718df6766f21fa33589fe4452e`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 128 · LAY-01 · 1920x1080 @125 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft placing G1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-01-1920x1080-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-01-1920x1080-125-day.png)；SHA256 `6ada391937903ef6b579f2a87eaf87e43e6ffbea7af569d9a747e232c0d309c3`。
- 设计variant：`LAY-01--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-01/mockup-1920-100-day.png)，SHA256 `441b29aeb94a5e0a6300d395fd2adf1e354633e44fc4fb68ec24856e682e7ac7`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAY-ROWS, G2-MONEY-ICON。
- 实看：1920六变体当前预览✓完整、左右三卡/金额图标/全部固定动作可见；路径节点名称/状态集中在上部，未各占26px行框；150路径卡高约162对152、采购卡高约224对200，后续说明下推。125/150左下tabs/操作行向上偏（约744/936、736/928对748/940）。未把允许的列表滚动当整页裁切。 当前建筑价格仍以“金币”文字替代正式图标；600 needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/128-LAY-01-1920x1080-125-day.png)；SHA256 `3e68653034c173d06b5e7a41082688e34f1d8e58279b04f1ec477fee630d4941`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 129 · LAY-01 · 1920x1080 @125 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft placing G1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-01-1920x1080-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-01-1920x1080-125-night.png)；SHA256 `cbce75536e4e4c3e8e10d825025bd8908023dfd05cf2f7481c3f9f17207fdb7c`。
- 设计variant：`LAY-01--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-01/mockup-1920-100-day.png)，SHA256 `441b29aeb94a5e0a6300d395fd2adf1e354633e44fc4fb68ec24856e682e7ac7`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAY-ROWS, G2-MONEY-ICON。
- 实看：1920六变体当前预览✓完整、左右三卡/金额图标/全部固定动作可见；路径节点名称/状态集中在上部，未各占26px行框；150路径卡高约162对152、采购卡高约224对200，后续说明下推。125/150左下tabs/操作行向上偏（约744/936、736/928对748/940）。未把允许的列表滚动当整页裁切。 当前建筑价格仍以“金币”文字替代正式图标；600 needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/129-LAY-01-1920x1080-125-night.png)；SHA256 `62068d8aa912b8b4dc4f658093a50f1d4d799a36073c6d0c0c1bbc71d3ef7d8b`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 130 · LAY-01 · 1920x1080 @150 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft placing G1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-01-1920x1080-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-01-1920x1080-150-day.png)；SHA256 `e84e27a6f81ed5d02f72fdc20319fa2f98f4af4bf4be4c94dadfe43e8d204c75`。
- 设计variant：`LAY-01--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-01/mockup-1920-100-day.png)，SHA256 `441b29aeb94a5e0a6300d395fd2adf1e354633e44fc4fb68ec24856e682e7ac7`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAY-ROWS, G2-MONEY-ICON。
- 实看：1920六变体当前预览✓完整、左右三卡/金额图标/全部固定动作可见；路径节点名称/状态集中在上部，未各占26px行框；150路径卡高约162对152、采购卡高约224对200，后续说明下推。125/150左下tabs/操作行向上偏（约744/936、736/928对748/940）。未把允许的列表滚动当整页裁切。 当前建筑价格仍以“金币”文字替代正式图标；600 needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/130-LAY-01-1920x1080-150-day.png)；SHA256 `7f2a11cb678aa329fadceabf3ac602910b2550121e8f11895c4b55c828d89bda`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 131 · LAY-01 · 1920x1080 @150 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft placing G1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-01-1920x1080-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-01-1920x1080-150-night.png)；SHA256 `06520292e9407d9acc153805a7263c0435cace14f8b3a5675cee2e16f6741bfd`。
- 设计variant：`LAY-01--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-01/mockup-1920-100-day.png)，SHA256 `441b29aeb94a5e0a6300d395fd2adf1e354633e44fc4fb68ec24856e682e7ac7`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/FAIL/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAY-ROWS, G2-MONEY-ICON。
- 实看：1920六变体当前预览✓完整、左右三卡/金额图标/全部固定动作可见；路径节点名称/状态集中在上部，未各占26px行框；150路径卡高约162对152、采购卡高约224对200，后续说明下推。125/150左下tabs/操作行向上偏（约744/936、736/928对748/940）。未把允许的列表滚动当整页裁切。 当前建筑价格仍以“金币”文字替代正式图标；600 needs-PM。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/131-LAY-01-1920x1080-150-night.png)；SHA256 `ba22a24b8bea7170b1ae73443e8dd0684c45ed62264a027af11ff5bbd843336a`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 132 · LAY-02 · 1280x720 @100 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft without C1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-02-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-02-1280x720-100-day.png)；SHA256 `0fda2fe1758a09475f3222409c5edf852ca2341ee475c650e42fd611cdbf2c17`。
- 设计variant：`LAY-02--1280-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-02/mockup.png)，SHA256 `9a1424175269fda547617522f60c8fa5f69f98cccdb7b2dac8fbef29e755617b`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**not-covered/FAIL/FAIL/not-covered/FAIL/not-covered**；差异ID：G2-MONEY-ICON, G2-LAY02-STYLE, G2-LAY02-COPY。
- 实看：LAY02冻结报价/报价时余额/执行前再核对和中文风机/风扇/等级/设备编号主清单已落实，返回/确认固定可见；金额仍为‘金币’文字缺正式图标，风险句仍用#1/#2。模态与金色按钮目视平涂，未达到R9d4渐变token。1280高缩放长清单可滚动不作为失败本身；尚未滚动目视底部风险全文。r0按设计保留needs-PM，未擅自换成0°。本张风险句“发电机 #1…之前 #2”可见，未完全采用设备编号中文模板。
- 保留：FONT-600: needs-PM；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/132-LAY-02-1280x720-100-day.png)；SHA256 `bbc744091610f00a11ba8262385d1c87e56732ab9f5a808be683cb96be1744b7`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 133 · LAY-02 · 1280x720 @100 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft without C1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-02-1280x720-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-02-1280x720-100-night.png)；SHA256 `34e97509f3a51c3343dc7364b0bb78867d67715e1299abb80f80f57b59af3102`。
- 设计variant：`LAY-02--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-02/mockup.png)，SHA256 `9a1424175269fda547617522f60c8fa5f69f98cccdb7b2dac8fbef29e755617b`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**not-covered/FAIL/FAIL/not-covered/FAIL/not-covered**；差异ID：G2-MONEY-ICON, G2-LAY02-STYLE, G2-LAY02-COPY。
- 实看：LAY02冻结报价/报价时余额/执行前再核对和中文风机/风扇/等级/设备编号主清单已落实，返回/确认固定可见；金额仍为‘金币’文字缺正式图标，风险句仍用#1/#2。模态与金色按钮目视平涂，未达到R9d4渐变token。1280高缩放长清单可滚动不作为失败本身；尚未滚动目视底部风险全文。r0按设计保留needs-PM，未擅自换成0°。本张风险句“发电机 #1…之前 #2”可见，未完全采用设备编号中文模板。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/133-LAY-02-1280x720-100-night.png)；SHA256 `a7c5e490deb96592d8d02ed2356b48301b962d3e1cd269e9a71509605a6e0172`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 134 · LAY-02 · 1280x720 @125 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft without C1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-02-1280x720-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-02-1280x720-125-day.png)；SHA256 `c488fd72b70ce9d53048ee8f5ff2db0cbd5270503bad1ecd766cfdc9568d2236`。
- 设计variant：`LAY-02--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-02/mockup.png)，SHA256 `9a1424175269fda547617522f60c8fa5f69f98cccdb7b2dac8fbef29e755617b`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**not-covered/FAIL/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-MONEY-ICON, G2-LAY02-STYLE。
- 实看：LAY02冻结报价/报价时余额/执行前再核对和中文风机/风扇/等级/设备编号主清单已落实，返回/确认固定可见；金额仍为‘金币’文字缺正式图标，风险句仍用#1/#2。模态与金色按钮目视平涂，未达到R9d4渐变token。1280高缩放长清单可滚动不作为失败本身；尚未滚动目视底部风险全文。r0按设计保留needs-PM，未擅自换成0°。本张底部风险句未在首屏显示，不能将其他变体已见的#残留当作本张目视全文；本张文案全文not-covered。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/134-LAY-02-1280x720-125-day.png)；SHA256 `f92a4c7b07750bce9c5df43beb2d60c9d062da952fa7eca310ab5e146a270e06`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 135 · LAY-02 · 1280x720 @125 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft without C1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-02-1280x720-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-02-1280x720-125-night.png)；SHA256 `abd23ee9cc0b01cd5806fd5a0dde1a956a2d23c68d95969fac9602f5dc0a46f5`。
- 设计variant：`LAY-02--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-02/mockup.png)，SHA256 `9a1424175269fda547617522f60c8fa5f69f98cccdb7b2dac8fbef29e755617b`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**not-covered/FAIL/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-MONEY-ICON, G2-LAY02-STYLE。
- 实看：LAY02冻结报价/报价时余额/执行前再核对和中文风机/风扇/等级/设备编号主清单已落实，返回/确认固定可见；金额仍为‘金币’文字缺正式图标，风险句仍用#1/#2。模态与金色按钮目视平涂，未达到R9d4渐变token。1280高缩放长清单可滚动不作为失败本身；尚未滚动目视底部风险全文。r0按设计保留needs-PM，未擅自换成0°。本张底部风险句未在首屏显示，不能将其他变体已见的#残留当作本张目视全文；本张文案全文not-covered。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/135-LAY-02-1280x720-125-night.png)；SHA256 `85626a2f1c9717dfa5ee9b672c18e1f2512825d53346d66edc6c19a24fc683ca`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 136 · LAY-02 · 1280x720 @150 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft without C1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-02-1280x720-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-02-1280x720-150-day.png)；SHA256 `47fd1bf9b44fcf0dc68c92531812e28601418dd8f69b7ae8a1cab30a695e46cd`。
- 设计variant：`LAY-02--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-02/mockup.png)，SHA256 `9a1424175269fda547617522f60c8fa5f69f98cccdb7b2dac8fbef29e755617b`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**not-covered/FAIL/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-MONEY-ICON, G2-LAY02-STYLE。
- 实看：LAY02冻结报价/报价时余额/执行前再核对和中文风机/风扇/等级/设备编号主清单已落实，返回/确认固定可见；金额仍为‘金币’文字缺正式图标，风险句仍用#1/#2。模态与金色按钮目视平涂，未达到R9d4渐变token。1280高缩放长清单可滚动不作为失败本身；尚未滚动目视底部风险全文。r0按设计保留needs-PM，未擅自换成0°。本张底部风险句未在首屏显示，不能将其他变体已见的#残留当作本张目视全文；本张文案全文not-covered。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/136-LAY-02-1280x720-150-day.png)；SHA256 `1648be1508eee484b7b66d1107121d0a9a71f0fa1fb27f2cbe5755c2e3a7431b`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 137 · LAY-02 · 1280x720 @150 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft without C1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-02-1280x720-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-02-1280x720-150-night.png)；SHA256 `50a9761959f06f08340512cc38ae6f8798f3cf37b70a6bddc4f5e4000f35cef0`。
- 设计variant：`LAY-02--1280-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-02/mockup.png)，SHA256 `9a1424175269fda547617522f60c8fa5f69f98cccdb7b2dac8fbef29e755617b`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**not-covered/FAIL/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-MONEY-ICON, G2-LAY02-STYLE。
- 实看：LAY02冻结报价/报价时余额/执行前再核对和中文风机/风扇/等级/设备编号主清单已落实，返回/确认固定可见；金额仍为‘金币’文字缺正式图标，风险句仍用#1/#2。模态与金色按钮目视平涂，未达到R9d4渐变token。1280高缩放长清单可滚动不作为失败本身；尚未滚动目视底部风险全文。r0按设计保留needs-PM，未擅自换成0°。本张底部风险句未在首屏显示，不能将其他变体已见的#残留当作本张目视全文；本张文案全文not-covered。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/137-LAY-02-1280x720-150-night.png)；SHA256 `558b526edc9f6e9472fc7c9d5e8b8a999b1a34817437cb838ab73f0fab2ec2c3`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 138 · LAY-02 · 1920x1080 @100 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft without C1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-02-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-02-1920x1080-100-day.png)；SHA256 `0f9c42a84211c729b72f51e97ce13424e508f12e0504533a7e322085badf6a15`。
- 设计variant：`LAY-02--1920-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-02/mockup-1920-100-day.png)，SHA256 `10c57a8c06047ea893771e714c12712f9e8db104c1ac3133f0b3cfaaf60b33e8`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**not-covered/FAIL/FAIL/not-covered/FAIL/not-covered**；差异ID：G2-MONEY-ICON, G2-LAY02-STYLE, G2-LAY02-COPY。
- 实看：LAY02冻结报价/报价时余额/执行前再核对和中文风机/风扇/等级/设备编号主清单已落实，返回/确认固定可见；金额仍为‘金币’文字缺正式图标，风险句仍用#1/#2。模态与金色按钮目视平涂，未达到R9d4渐变token。1280高缩放长清单可滚动不作为失败本身；尚未滚动目视底部风险全文。r0按设计保留needs-PM，未擅自换成0°。本张风险句“发电机 #1…之前 #2”可见，未完全采用设备编号中文模板。
- 保留：FONT-600: needs-PM；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/138-LAY-02-1920x1080-100-day.png)；SHA256 `b6077c6efd5bfd80cc33fa038a5fe662716f817d2c1956ebf655738daf77f7e7`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 139 · LAY-02 · 1920x1080 @100 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft without C1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-02-1920x1080-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-02-1920x1080-100-night.png)；SHA256 `7207814fdc1dfc5075f2f029013ca619d58517a5f1e5e2c70f835b2070535b54`。
- 设计variant：`LAY-02--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-02/mockup-1920-100-day.png)，SHA256 `10c57a8c06047ea893771e714c12712f9e8db104c1ac3133f0b3cfaaf60b33e8`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**not-covered/FAIL/FAIL/not-covered/FAIL/not-covered**；差异ID：G2-MONEY-ICON, G2-LAY02-STYLE, G2-LAY02-COPY。
- 实看：LAY02冻结报价/报价时余额/执行前再核对和中文风机/风扇/等级/设备编号主清单已落实，返回/确认固定可见；金额仍为‘金币’文字缺正式图标，风险句仍用#1/#2。模态与金色按钮目视平涂，未达到R9d4渐变token。1280高缩放长清单可滚动不作为失败本身；尚未滚动目视底部风险全文。r0按设计保留needs-PM，未擅自换成0°。本张风险句“发电机 #1…之前 #2”可见，未完全采用设备编号中文模板。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/139-LAY-02-1920x1080-100-night.png)；SHA256 `726a87667af7a80eebfaad4bf2fc08e46526310a86ddb7e2ba64d01bfcc61080`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 140 · LAY-02 · 1920x1080 @125 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft without C1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-02-1920x1080-125-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-02-1920x1080-125-day.png)；SHA256 `cd2ed278b81c8631c8364f108dc97d9af9949f2148ec7c98c0e37fefebe3108c`。
- 设计variant：`LAY-02--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-02/mockup-1920-100-day.png)，SHA256 `10c57a8c06047ea893771e714c12712f9e8db104c1ac3133f0b3cfaaf60b33e8`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**not-covered/FAIL/FAIL/not-covered/FAIL/not-covered**；差异ID：G2-MONEY-ICON, G2-LAY02-STYLE, G2-LAY02-COPY。
- 实看：LAY02冻结报价/报价时余额/执行前再核对和中文风机/风扇/等级/设备编号主清单已落实，返回/确认固定可见；金额仍为‘金币’文字缺正式图标，风险句仍用#1/#2。模态与金色按钮目视平涂，未达到R9d4渐变token。1280高缩放长清单可滚动不作为失败本身；尚未滚动目视底部风险全文。r0按设计保留needs-PM，未擅自换成0°。本张风险句“发电机 #1…之前 #2”可见，未完全采用设备编号中文模板。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/140-LAY-02-1920x1080-125-day.png)；SHA256 `c0197abc16068051e9cba611f3d347ce19fcc9a2604e10dc3db2dd4987a8be65`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 141 · LAY-02 · 1920x1080 @125 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft without C1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-02-1920x1080-125-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-02-1920x1080-125-night.png)；SHA256 `812172bc161045d329c628533c7a54a8371ea4ca95321ba6847449bd61423f73`。
- 设计variant：`LAY-02--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-02/mockup-1920-100-day.png)，SHA256 `10c57a8c06047ea893771e714c12712f9e8db104c1ac3133f0b3cfaaf60b33e8`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**not-covered/FAIL/FAIL/not-covered/FAIL/not-covered**；差异ID：G2-MONEY-ICON, G2-LAY02-STYLE, G2-LAY02-COPY。
- 实看：LAY02冻结报价/报价时余额/执行前再核对和中文风机/风扇/等级/设备编号主清单已落实，返回/确认固定可见；金额仍为‘金币’文字缺正式图标，风险句仍用#1/#2。模态与金色按钮目视平涂，未达到R9d4渐变token。1280高缩放长清单可滚动不作为失败本身；尚未滚动目视底部风险全文。r0按设计保留needs-PM，未擅自换成0°。本张风险句“发电机 #1…之前 #2”可见，未完全采用设备编号中文模板。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/141-LAY-02-1920x1080-125-night.png)；SHA256 `388799ff74bfaecf41e6428c380561cc336bd0a92eddc34cebdf9168ed321e42`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 142 · LAY-02 · 1920x1080 @150 · day — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft without C1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-02-1920x1080-150-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-02-1920x1080-150-day.png)；SHA256 `40c64fc2d25799169b4b66cbd53e9be60c3018ef32d8ca23623ba8c2db8518c6`。
- 设计variant：`LAY-02--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-02/mockup-1920-100-day.png)，SHA256 `10c57a8c06047ea893771e714c12712f9e8db104c1ac3133f0b3cfaaf60b33e8`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**not-covered/FAIL/FAIL/not-covered/FAIL/not-covered**；差异ID：G2-MONEY-ICON, G2-LAY02-STYLE, G2-LAY02-COPY。
- 实看：LAY02冻结报价/报价时余额/执行前再核对和中文风机/风扇/等级/设备编号主清单已落实，返回/确认固定可见；金额仍为‘金币’文字缺正式图标，风险句仍用#1/#2。模态与金色按钮目视平涂，未达到R9d4渐变token。1280高缩放长清单可滚动不作为失败本身；尚未滚动目视底部风险全文。r0按设计保留needs-PM，未擅自换成0°。本张风险句“发电机 #1…之前 #2”可见，未完全采用设备编号中文模板。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/142-LAY-02-1920x1080-150-day.png)；SHA256 `6fa02217639d8ec02cce8ac57969e42680ad920fc3d9506c772ae2c908ba05ca`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 143 · LAY-02 · 1920x1080 @150 · night — FAIL

- 场景/存档身份：demo-8 · 10 s online · draft without C1; state ready t=10 save_seq=1。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[LAY-02-1920x1080-150-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/shots-pages/LAY-02-1920x1080-150-night.png)；SHA256 `bc923cade8277303ab5edc1cf3f18f5c43e80eac69813c9c884f8df0d607e8fa`。
- 设计variant：`LAY-02--1920-100-day`；精确窗口/比例/主题：否，仅回退参照；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/LAY-02/mockup-1920-100-day.png)，SHA256 `10c57a8c06047ea893771e714c12712f9e8db104c1ac3133f0b3cfaaf60b33e8`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**not-covered/FAIL/FAIL/not-covered/FAIL/not-covered**；差异ID：G2-MONEY-ICON, G2-LAY02-STYLE, G2-LAY02-COPY。
- 实看：LAY02冻结报价/报价时余额/执行前再核对和中文风机/风扇/等级/设备编号主清单已落实，返回/确认固定可见；金额仍为‘金币’文字缺正式图标，风险句仍用#1/#2。模态与金色按钮目视平涂，未达到R9d4渐变token。1280高缩放长清单可滚动不作为失败本身；尚未滚动目视底部风险全文。r0按设计保留needs-PM，未擅自换成0°。本张风险句“发电机 #1…之前 #2”可见，未完全采用设备编号中文模板。
- 保留：FONT-600: needs-PM；NO-EXACT-DESIGN: not-covered；REVISED-STATE/DESIGN: R9d4定值已用，精确同状态效果图不足。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/143-LAY-02-1920x1080-150-night.png)；SHA256 `6bab84ead2e69dcb1e53567f58777955fd1ce17c9e72f25bff08a1a1b9345ec7`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 144 · TERRAIN-F01 · 1280x720 @100 · day — FAIL

- 场景/存档身份：terrain_world() fixture (demo_world + research closure, F02–F06 enabled, no expansion bought, coins 100000); six field tabs; field F01, default view, mount t-TERRAIN-F01-1280x720-100-day; new world, no prior save。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[TERRAIN-F01-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/terrain/shots/TERRAIN-F01-1280x720-100-day.png)；SHA256 `508e257305233f647a2c7d3ae46dd83e78317adf53b2118a77cb4b31d96397c7`。
- 设计variant：`TERRAIN-F01--1280-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/TERRAIN-F01/mockup.png)，SHA256 `550c7c13cdfe438705bb6600343c97f1b681d9b0404602c143a07ec887f89452`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/not-covered/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT。
- 实看：六标签主地图已实际对照对应TERRAIN提案。标签/当前场地/百分比/四工具/三卡六路径及两动作同屏，未见这张的横裁；地貌是生产v3近景而非提案远景，同状态设计缺口not-covered，不要求新增提案卡或工程按钮。时间块宽192对188，600 needs-PM。当前静帧未见灰边/互补层矩形接缝，不推断pan/复位全过。生产资源具体风格与用户地貌批准另待审。
- 保留：FONT-600: needs-PM；NO-SAME-STATE-DESIGN: not-covered；TERRAIN-ART: user approval pending；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/144-TERRAIN-F01-1280x720-100-day.png)；SHA256 `b54b07d3d9029ba682971d6b22f1c655027d38ba1a2063c1017b49efd3bb0488`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 145 · TERRAIN-F01 · 1280x720 @100 · night — FAIL

- 场景/存档身份：terrain_world() fixture (demo_world + research closure, F02–F06 enabled, no expansion bought, coins 100000); six field tabs; field F01, default view, mount t-TERRAIN-F01-1280x720-100-night; new world, no prior save。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[TERRAIN-F01-1280x720-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/terrain/shots/TERRAIN-F01-1280x720-100-night.png)；SHA256 `5a22327b23ec4d07d19cb4ab9376c058ff59b5df8603c8bcaf9eef1fa3e9b107`。
- 设计variant：`TERRAIN-F01--1280-100-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/TERRAIN-F01/mockup-1280-100-night.png)，SHA256 `8e4996af5c6ae34ea4b3936766511253ff481dd58f193a1c4e90e1e0a0631490`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/not-covered/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT。
- 实看：六标签主地图已实际对照对应TERRAIN提案。标签/当前场地/百分比/四工具/三卡六路径及两动作同屏，未见这张的横裁；地貌是生产v3近景而非提案远景，同状态设计缺口not-covered，不要求新增提案卡或工程按钮。时间块宽192对188，600 needs-PM。当前静帧未见灰边/互补层矩形接缝，不推断pan/复位全过。生产资源具体风格与用户地貌批准另待审。
- 保留：FONT-600: needs-PM；NO-SAME-STATE-DESIGN: not-covered；TERRAIN-ART: user approval pending；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/145-TERRAIN-F01-1280x720-100-night.png)；SHA256 `4c7e1b08804e53cf405553533ff7b0f19d87da47f2ae4ac6fc08d10f3a551ecb`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 146 · TERRAIN-F01 · 1920x1080 @100 · day — FAIL

- 场景/存档身份：terrain_world() fixture (demo_world + research closure, F02–F06 enabled, no expansion bought, coins 100000); six field tabs; field F01, default view, mount t-TERRAIN-F01-1920x1080-100-day; new world, no prior save。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[TERRAIN-F01-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/terrain/shots/TERRAIN-F01-1920x1080-100-day.png)；SHA256 `974e40df7f643e63d08e886be0d65729ff0e446b1c72047c03c8433765b17eb7`。
- 设计variant：`TERRAIN-F01--1920-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/TERRAIN-F01/mockup-1920-100-day.png)，SHA256 `a4f6491df4e1c8727f82eb0f70b2bbd8111c87c40c85179ab7cf4717f96d862b`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：六标签主地图已实际对照对应TERRAIN提案。标签/当前场地/百分比/四工具/三卡六路径及两动作同屏，未见这张的横裁；地貌是生产v3近景而非提案远景，同状态设计缺口not-covered，不要求新增提案卡或工程按钮。时间块宽192对188，600 needs-PM。F01左右约19px灰边，COVER-1920 needs-user/blocked。1920正文仍14对16。生产资源具体风格与用户地貌批准另待审。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭；NO-SAME-STATE-DESIGN: not-covered；TERRAIN-ART: user approval pending；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/146-TERRAIN-F01-1920x1080-100-day.png)；SHA256 `5b9759fc4e4093296d80d277c9eea850bcf207ffe9df7164947c4e7b7c86a7e5`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 147 · TERRAIN-F01 · 1920x1080 @100 · night — FAIL

- 场景/存档身份：terrain_world() fixture (demo_world + research closure, F02–F06 enabled, no expansion bought, coins 100000); six field tabs; field F01, default view, mount t-TERRAIN-F01-1920x1080-100-night; new world, no prior save。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[TERRAIN-F01-1920x1080-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/terrain/shots/TERRAIN-F01-1920x1080-100-night.png)；SHA256 `bc3011a47002a071ab608c312dcf0bb670f4d1cc24a7030746d5092dcaed8b86`。
- 设计variant：`TERRAIN-F01--1920-100-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/TERRAIN-F01/mockup-1920-100-night.png)，SHA256 `fea06d7abe46250cadcca6d8a2cca442cc0961af675e46db8bfa829f2f09294a`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：六标签主地图已实际对照对应TERRAIN提案。标签/当前场地/百分比/四工具/三卡六路径及两动作同屏，未见这张的横裁；地貌是生产v3近景而非提案远景，同状态设计缺口not-covered，不要求新增提案卡或工程按钮。时间块宽192对188，600 needs-PM。F01左右约19px灰边，COVER-1920 needs-user/blocked。1920正文仍14对16。生产资源具体风格与用户地貌批准另待审。
- 保留：FONT-600: needs-PM；COVER-1920: needs-user/blocked; 当前灰边未关闭；NO-SAME-STATE-DESIGN: not-covered；TERRAIN-ART: user approval pending；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/147-TERRAIN-F01-1920x1080-100-night.png)；SHA256 `1c7f7445a137d7afd1336bd005cf676b386d42690e5b7273c8fdca3091da19a2`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 148 · TERRAIN-F05 · 1280x720 @100 · day — FAIL

- 场景/存档身份：terrain_world() fixture (demo_world + research closure, F02–F06 enabled, no expansion bought, coins 100000); six field tabs; field F05, default view, mount t-TERRAIN-F05-1280x720-100-day; new world, no prior save。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[TERRAIN-F05-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/terrain/shots/TERRAIN-F05-1280x720-100-day.png)；SHA256 `29c8811fe367cb62fe59bba1a21629cd1d5b956c5257247aa1a1637979061040`。
- 设计variant：`TERRAIN-F05--1280-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/TERRAIN-F05/mockup.png)，SHA256 `327875e1bcb6e77f8e0cfe616d9c5d6c52d9069ed45fe7b9af5e75cbfc3ef274`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/not-covered/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT。
- 实看：六标签主地图已实际对照对应TERRAIN提案。标签/当前场地/百分比/四工具/三卡六路径及两动作同屏，未见这张的横裁；地貌是生产v3近景而非提案远景，同状态设计缺口not-covered，不要求新增提案卡或工程按钮。时间块宽192对188，600 needs-PM。当前静帧未见灰边/互补层矩形接缝，不推断pan/复位全过。适配初始地块·75%已明确显示，旧缺说明项在该样本已落实。生产资源具体风格与用户地貌批准另待审。
- 保留：FONT-600: needs-PM；NO-SAME-STATE-DESIGN: not-covered；TERRAIN-ART: user approval pending；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/148-TERRAIN-F05-1280x720-100-day.png)；SHA256 `56666d407f08923ad33f17e7e008c751d68bfdefbf1625b1fcdf0d15abf89d62`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 149 · TERRAIN-F05 · 1280x720 @100 · night — FAIL

- 场景/存档身份：terrain_world() fixture (demo_world + research closure, F02–F06 enabled, no expansion bought, coins 100000); six field tabs; field F05, default view, mount t-TERRAIN-F05-1280x720-100-night; new world, no prior save。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[TERRAIN-F05-1280x720-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/terrain/shots/TERRAIN-F05-1280x720-100-night.png)；SHA256 `1324373c53c0269f1fc62c54cecbf0bde067ba76c3e2fe8910a9b4b6b8f4dac7`。
- 设计variant：`TERRAIN-F05--1280-100-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/TERRAIN-F05/mockup-1280-100-night.png)，SHA256 `48c2abefe5af8a393f24040b1e4740dbaaf5d72faf47644582e8bc7d18a4e0dc`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/not-covered/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT。
- 实看：六标签主地图已实际对照对应TERRAIN提案。标签/当前场地/百分比/四工具/三卡六路径及两动作同屏，未见这张的横裁；地貌是生产v3近景而非提案远景，同状态设计缺口not-covered，不要求新增提案卡或工程按钮。时间块宽192对188，600 needs-PM。当前静帧未见灰边/互补层矩形接缝，不推断pan/复位全过。适配初始地块·75%已明确显示，旧缺说明项在该样本已落实。生产资源具体风格与用户地貌批准另待审。
- 保留：FONT-600: needs-PM；NO-SAME-STATE-DESIGN: not-covered；TERRAIN-ART: user approval pending；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/149-TERRAIN-F05-1280x720-100-night.png)；SHA256 `9f31e05e787189990f8f44942ee02cb906fe86c541e1742f1fae4638ccf9f3bb`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 150 · TERRAIN-F05 · 1920x1080 @100 · day — FAIL

- 场景/存档身份：terrain_world() fixture (demo_world + research closure, F02–F06 enabled, no expansion bought, coins 100000); six field tabs; field F05, default view, mount t-TERRAIN-F05-1920x1080-100-day; new world, no prior save。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[TERRAIN-F05-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/terrain/shots/TERRAIN-F05-1920x1080-100-day.png)；SHA256 `d8d721489a682aa5cc98e21dd17abe47686c542dfb3adceff63012bae909d85c`。
- 设计variant：`TERRAIN-F05--1920-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/TERRAIN-F05/mockup-1920-100-day.png)，SHA256 `55046d47c473ac7a67543f13da8e1d503b795ffa26b40c269dae8403fdd82aaa`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：六标签主地图已实际对照对应TERRAIN提案。标签/当前场地/百分比/四工具/三卡六路径及两动作同屏，未见这张的横裁；地貌是生产v3近景而非提案远景，同状态设计缺口not-covered，不要求新增提案卡或工程按钮。时间块宽192对188，600 needs-PM。当前静帧未见灰边/互补层矩形接缝，不推断pan/复位全过。1920正文仍14对16。生产资源具体风格与用户地貌批准另待审。
- 保留：FONT-600: needs-PM；NO-SAME-STATE-DESIGN: not-covered；TERRAIN-ART: user approval pending；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/150-TERRAIN-F05-1920x1080-100-day.png)；SHA256 `bf27ce277c6d82ce3e3dde5fabac27ca3f4a3856bca30f47005da930bd25273f`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 151 · TERRAIN-F05 · 1920x1080 @100 · night — FAIL

- 场景/存档身份：terrain_world() fixture (demo_world + research closure, F02–F06 enabled, no expansion bought, coins 100000); six field tabs; field F05, default view, mount t-TERRAIN-F05-1920x1080-100-night; new world, no prior save。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[TERRAIN-F05-1920x1080-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/terrain/shots/TERRAIN-F05-1920x1080-100-night.png)；SHA256 `5cae3631c89de92ff41dc5bc21636a53c6fe0955f6ad90a40b0aa81d600f3cae`。
- 设计variant：`TERRAIN-F05--1920-100-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/TERRAIN-F05/mockup-1920-100-night.png)，SHA256 `cbfab4076d61e4320b8cfc002ac5939c527b740cb63aa3764fc0ea10cf6dde27`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：六标签主地图已实际对照对应TERRAIN提案。标签/当前场地/百分比/四工具/三卡六路径及两动作同屏，未见这张的横裁；地貌是生产v3近景而非提案远景，同状态设计缺口not-covered，不要求新增提案卡或工程按钮。时间块宽192对188，600 needs-PM。当前静帧未见灰边/互补层矩形接缝，不推断pan/复位全过。1920正文仍14对16。生产资源具体风格与用户地貌批准另待审。
- 保留：FONT-600: needs-PM；NO-SAME-STATE-DESIGN: not-covered；TERRAIN-ART: user approval pending；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/151-TERRAIN-F05-1920x1080-100-night.png)；SHA256 `d5ec5131d185473121e77b2769cdffc31d106fabec1a88308f09a25ad817ef1a`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 152 · TERRAIN-F06 · 1280x720 @100 · day — FAIL

- 场景/存档身份：terrain_world() fixture (demo_world + research closure, F02–F06 enabled, no expansion bought, coins 100000); six field tabs; field F06, default view, mount t-TERRAIN-F06-1280x720-100-day; new world, no prior save。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[TERRAIN-F06-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/terrain/shots/TERRAIN-F06-1280x720-100-day.png)；SHA256 `1f59976ca866645face685edd61cbdd85ad0692df122351171f706e634f06696`。
- 设计variant：`TERRAIN-F06--1280-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/TERRAIN-F06/mockup.png)，SHA256 `a302e913c831b0a36c74ffc80eb0561b4d81e52164f020f1398a92dd16cd4654`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/not-covered/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT。
- 实看：六标签主地图已实际对照对应TERRAIN提案。标签/当前场地/百分比/四工具/三卡六路径及两动作同屏，未见这张的横裁；地貌是生产v3近景而非提案远景，同状态设计缺口not-covered，不要求新增提案卡或工程按钮。时间块宽192对188，600 needs-PM。当前静帧未见灰边/互补层矩形接缝，不推断pan/复位全过。适配初始地块·75%已明确显示，旧缺说明项在该样本已落实。生产资源具体风格与用户地貌批准另待审。
- 保留：FONT-600: needs-PM；NO-SAME-STATE-DESIGN: not-covered；TERRAIN-ART: user approval pending；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/152-TERRAIN-F06-1280x720-100-day.png)；SHA256 `7ef2878c8a7ab65466b1cf89de7992c2cae62ef70b90fb6b3bc791219ed7e0f4`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 153 · TERRAIN-F06 · 1280x720 @100 · night — FAIL

- 场景/存档身份：terrain_world() fixture (demo_world + research closure, F02–F06 enabled, no expansion bought, coins 100000); six field tabs; field F06, default view, mount t-TERRAIN-F06-1280x720-100-night; new world, no prior save。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[TERRAIN-F06-1280x720-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/terrain/shots/TERRAIN-F06-1280x720-100-night.png)；SHA256 `e9fa24313016540115548657635d473e4a957a176dd46b34985fad58d2c05b1a`。
- 设计variant：`TERRAIN-F06--1280-100-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/TERRAIN-F06/mockup-1280-100-night.png)，SHA256 `a7458affa20585546cf7efd6c51916f3e26810af134465dd9bfe41c8a23304a9`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/not-covered/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT。
- 实看：六标签主地图已实际对照对应TERRAIN提案。标签/当前场地/百分比/四工具/三卡六路径及两动作同屏，未见这张的横裁；地貌是生产v3近景而非提案远景，同状态设计缺口not-covered，不要求新增提案卡或工程按钮。时间块宽192对188，600 needs-PM。当前静帧未见灰边/互补层矩形接缝，不推断pan/复位全过。适配初始地块·75%已明确显示，旧缺说明项在该样本已落实。生产资源具体风格与用户地貌批准另待审。
- 保留：FONT-600: needs-PM；NO-SAME-STATE-DESIGN: not-covered；TERRAIN-ART: user approval pending；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/153-TERRAIN-F06-1280x720-100-night.png)；SHA256 `ddcf5a47092aed47269c84713020a8f2f2a4f3d0fb67704887dd2429b9e70e14`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 154 · TERRAIN-F06 · 1920x1080 @100 · day — FAIL

- 场景/存档身份：terrain_world() fixture (demo_world + research closure, F02–F06 enabled, no expansion bought, coins 100000); six field tabs; field F06, default view, mount t-TERRAIN-F06-1920x1080-100-day; new world, no prior save。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[TERRAIN-F06-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/terrain/shots/TERRAIN-F06-1920x1080-100-day.png)；SHA256 `1e36f0b11fca9dfd8458cc0d7c302a896e652f15b5ed4f485f608439427ceb6a`。
- 设计variant：`TERRAIN-F06--1920-100-day`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/TERRAIN-F06/mockup-1920-100-day.png)，SHA256 `61c53973dc9cad5c49a15cf7effb0866b3198a5c79dc52f962bdcfa6d423f0d0`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：六标签主地图已实际对照对应TERRAIN提案。标签/当前场地/百分比/四工具/三卡六路径及两动作同屏，未见这张的横裁；地貌是生产v3近景而非提案远景，同状态设计缺口not-covered，不要求新增提案卡或工程按钮。时间块宽192对188，600 needs-PM。当前静帧未见灰边/互补层矩形接缝，不推断pan/复位全过。1920正文仍14对16。生产资源具体风格与用户地貌批准另待审。
- 保留：FONT-600: needs-PM；NO-SAME-STATE-DESIGN: not-covered；TERRAIN-ART: user approval pending；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/154-TERRAIN-F06-1920x1080-100-day.png)；SHA256 `5e7173fa229f5633fdbf8e58a223507a82622ad3b64ce815545126770271852d`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

### 155 · TERRAIN-F06 · 1920x1080 @100 · night — FAIL

- 场景/存档身份：terrain_world() fixture (demo_world + research closure, F02–F06 enabled, no expansion bought, coins 100000); six field tabs; field F06, default view, mount t-TERRAIN-F06-1920x1080-100-night; new world, no prior save。永久存档ID未提供；不虚构，以fixture、save_seq/world_t（如有）和runner记录追溯。
- 实际图：[TERRAIN-F06-1920x1080-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g2/terrain/shots/TERRAIN-F06-1920x1080-100-night.png)；SHA256 `62460480574ac3461f5005346db0cd33afa2c9aec754ca33dcd32fa7261ebf03`。
- 设计variant：`TERRAIN-F06--1920-100-night`；精确窗口/比例/主题：是；[源图](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/TERRAIN-F06/mockup-1920-100-night.png)，SHA256 `77e1707447177fe9437e62363d061f178b6eb7facfe0223907bf7a100d4696ad`。另适用R9d4具体替代条款。
- 六项 L/E/S/O/C/A：**FAIL/not-covered/FAIL/not-covered/not-covered/not-covered**；差异ID：G2-LAYOUT, G2-FONT-1920。
- 实看：六标签主地图已实际对照对应TERRAIN提案。标签/当前场地/百分比/四工具/三卡六路径及两动作同屏，未见这张的横裁；地貌是生产v3近景而非提案远景，同状态设计缺口not-covered，不要求新增提案卡或工程按钮。时间块宽192对188，600 needs-PM。当前静帧未见灰边/互补层矩形接缝，不推断pan/复位全过。1920正文仍14对16。生产资源具体风格与用户地貌批准另待审。
- 保留：FONT-600: needs-PM；NO-SAME-STATE-DESIGN: not-covered；TERRAIN-ART: user approval pending；G1全朝向/动画/边缘/徽章矩阵 not-covered；不代用户批准。
- [1:1并排板](acceptance-final-evidence/a3a/r9g2/boards/155-TERRAIN-F06-1920x1080-100-night.png)；SHA256 `7ad8dfd46c034d94b235d2c4d7c31fb1321f9a6210c3103087b2625d817221ed`。若板采用LAY修订图，具体路径/hash见JSON，不冒用旧索引hash。

