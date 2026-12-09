# UI-IMPL-R3 A3 视觉验收（Codex / 严格对照效果图）

> 最新续接（2026-11-04）：用户指定 **R9g-4 `8a55224317a16254942b328dba9b38382a94f29a`**。168要求图+24补充图已独立逐张审阅，192 FAIL / 0 PASS；全状态覆盖PARTIAL，COVER未批组合/r0/完整G1矩阵等保留待审。当前结果以末尾R9g-4交接与 `a3a-r9g4.md` 为准；以下候选文字为历史，不能用于新验收。

> 当前续接（2026-11-03）：用户最新明确最终候选为 **R9g-2 `eefe8de3a53a08d3ef5720c0f93b6ceef2f095e6`**。以下准备期的 R9b/R9c 候选文字保留历史；本次验收结果与边界以末尾 R9g-2 交接及 `a3a-r9g2.md` 为准。当前视觉 FAIL，整体覆盖 PARTIAL，未关闭。

- 状态：ready（准备阶段）；实际 A3a 等 `UI-IMPL-R3-R9b.done` 后开始
- 验收者：Codex GPT-6-Astra（独立，不参与实现/设计/资源制作；不改产品、设计、release）
- 用户要求：**必须和效果图一致才算通过**；不能用“有限 PASS”代替逐页一致。
- 设计权威：`research/2026-10-30-ui-design-pack/_authoring/data.json` 的 variants；A-01/A-05/A-06/A-INCOME-PENDING 用 `pages-r3-income`，其余用 `pages-r3`；不使用旧 `pages/`、`pages-r2/`。
- **最终候选：R9c 固定产品 SHA `a816c9b9d5541b61323c1d8a8cf785f5a42b7b8e`** + `E/r9c/screenshots.csv` / `suite-r3r9c` 截图；R9b 只作历史，不用于最终 A3a。不得审查可变工作树或 R8 旧图冒充。
- 候选包：R9c 未导出 macOS 包；A3a 的视觉布局验收可用固定 SHA 截图，包/真实运行另列 not-covered。若后续导出，再补包验收。

## 1. 通过标准（逐页）

PASS 必须同时满足：

1. 布局结构、分栏/卡片/工具条/底栏位置与设计一致；没有多出/缺失的必读区块。
2. 所有设计要求的元素存在且顺序/层级一致：标题、状态、收入、供电路径、预测、采购/余额、合法✓、按钮、空/错/锁状态、帮助/返回/定位等。
3. 视觉样式一致：主色/底色、字号层级、图标、圆角/边框、间距、选中/悬停/禁用态与效果图同一设计语言。
4. 无裁切、遮挡、溢出、错位、重复框、调试文字/内部代号；关键动作在要求的同屏范围内可见。
5. 文案与已批准中文一致；真实数值可不同，但不能把未知伪装成 0、不能残留 C/RP/ok/none/E·s/H·s/heat_broken 等玩家可见内部值。
6. 每个被判定 PASS 的 page ID 必须写明实际查看的 variants；只看部分变体只能记 PARTIAL，不能记 PASS。

允许差异：真实游戏数值/经营时间/设备状态、真实存档或 fixture 身份、v3 地貌资源与设计整图的合理艺术差异（需逐项说明）、OS 窗口装饰、字体栅格化。**不允许**：布局位置变化、组件缺失/多余、颜色/字号体系变化、裁切/遮挡、设计要求同屏却需滚动、占位/调试文本、错误状态词。

## 2. 分阶段范围

| 阶段 | 范围 | 通过条件 |
|---|---|---|
| A3a | R9c 已改/复验页：A-01、A-05、A-02、A-03、REG-LIST、LAY-01、A-11/STATE-BANKRUPT、EXP-01/02/04、LAY-02、F01/F05/F06 六场地标签、ZH-G1 徽章/选框 | 每页固定 R9c SHA 对照效果图；1280/1920 × 100/125/150 × day/night 中设计有图的变体逐一 PASS/FAIL；无 PARTIAL 代替。12 张六标签地形 R9c 证据未生成时标 not-verified，不阻塞其余 74 张先审 |
| A3b | A2 未看的 36 张补图 + A2 已看但 needs-fix/fail 的页面 | 补齐代表变体；仍按逐页 PASS/FAIL |
| A3c | 已实现中文页全矩阵收口 | 全部实现页有固定 SHA 证据；未实现/无图页单列 not covered；用户最终视觉审核另列 |

## 3. 证据与交付

- 每页对照表：page ID、候选 SHA、release/截图路径、窗口、UI 缩放、主题、场景/存档身份、设计 variant 路径、实际图 SHA、PASS/FAIL/PARTIAL、差异清单（位置/尺寸/颜色/文案/遮挡）。
- 对照板：实际图与效果图并排，注明裁剪与缩放；不得用文件名或自动化记录代替图片目视。
- A3a 报告：`research/2026-10-30-ui-design-pack/a3-visual-acceptance-a3a.md` + `a3a.done`；A3b/A3c 同目录。
- 结论只能是 PASS / FAIL / PARTIAL / not-covered；不写“基本一致”“有限通过”代替。
- 不 commit / PR / push / merge；不改产品、设计、release、旧证据；不替用户批准地貌 v3/G1 最终造型。

## 4. 当前准备任务

先写 `a3-visual-acceptance-plan.md`：逐页设计引用、变体矩阵、对照板模板、A3a 页面清单、证据路径规则。等 `UI-IMPL-R3-R9b.done` 后由统筹发送 A3a 实际验收提示。

## 2026-11-02 A3a 预检交接（非最终 A3a）

- 用户明确授权R9a五页1280×720@100 day代表图预检，已完成。固定SHA `f27b728992706a86b86df5b47b97b227bf44e652`；R9a.done存在。
- 报告绝对路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/a3a-precheck-r9a.md`；done为同目录`a3a-precheck-r9a.done`；证据目录为同目录`a3a-precheck-r9a-evidence/`。
- 结论FAIL，覆盖PARTIAL：5个代表变体均有布局/样式等明确差异，0页PASS；其余45张对应设计变体not-verified。A-02预览✓被底座压住、警告仍有100 H；REG-LIST F01仍为岩峡崖壁。1280样本未见旧矩形接缝/灰底不代表其他视口关闭。
- 已看10张源图及1张G1局部双裁剪板；5/5实际哈希与清单及runner记录匹配，产品运行0次。2471项source manifest与固定提交核对2443匹配、28 UID缺失、0差异，边界见报告。
- 验收者Codex GPT-6，用户指定GPT-6-Astra；精确服务端模型/session ID未暴露。独立于实现与设计。未改产品/设计/release，无commit/PR/push/merge，未批准地貌/G1；主任务不关闭。
- 下一步等待R9b.done和统筹watcher正式A3a提示，重新锁定R9b完整SHA和截图逐变体验收；不能沿用预检签通过。

## 2026-11-03 A3a 启动核对：blocked（非验收完成）

- 本次启动语要求读R9c.done但仍指定固定R9b SHA；两版分别a816c9b9/d3cf5049，已经异步请求明确对象，尚无答复。未混用候选。
- 已核86个设计变体：R9b 86有图；R9c 74有图、TERRAIN-F01/F05/F06对应12格未定位；160个匹配PNG哈希一致。目视0图，0 PASS/0新FAIL；R9a预检不移植。候选包未定位。
- 报告：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/a3-visual-acceptance-a3a.md`；证据：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/a3a/candidate-inventory.json`；`a3a.done`明确status=blocked、acceptance_complete=false，不能因done存在关闭任务。
- 下一步待明确对象后逐图实际验收；若选R9c须补同SHA六标签证据。独立Codex，用户指定GPT-6-Astra，精确模型/session未暴露；未改产品/设计/release，无commit/PR/push/merge。

## 2026-11-03 A3a R9c 部分验收交接（74 张已审；非最终通过）

- 用户已确认最终对象为 R9c 固定产品 SHA `a816c9b9d5541b61323c1d8a8cf785f5a42b7b8e`；此前 R9b/R9c 歧义已解除。本节按后续明确指令执行，准备期“等待R9b”不再作为当前阻塞。
- 已逐张目视74张实际图、74张索引设计图及2张LAY-01 R9d替换图，每批≤4；74个已审变体全部FAIL，0 PASS，A3a整体覆盖PARTIAL。已复核74实际图/86设计图SHA；50张来自R9c CSV、24张来自suite-r3r9c，没有混用R9b/R8。
- 主要差异：1280高缩放必读信息滚出/设备与路径裁切、1920灰底露边、卡片字重与渐变、建造栏落位、LAY-01行距/固定操作行/可规划语义、EXP预览与弹窗结构、LAY-02代号。新版F01及六caption、教程/风险/障碍/报价时点文案已单独记录为已落实；不据真实数字差异判经济错误。
- 报告绝对路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/a3a-partial-r9c.md`；完成标记同目录 `a3a-partial-r9c.done`，status=partial、visual_result=FAIL、acceptance_complete=false。证据目录：同目录 `acceptance-final-evidence/a3a/r9c-partial/`，含86条清单、逐变体六项评分、74张原像素并排板、SHA快照及校验。
- 未审：TERRAIN-F01/F05/F06的12张、ZH-G1完整朝向/徽章/边缘矩阵及特殊fixture分支。收尾已发现R9e.done和报告§26.4补交声明；12图仍not-verified，等待独立核源和目视，不算本次通过。macOS包/真实运行not-covered，本轮产品运行0次；无包未阻塞图片审阅。
- 保留原 `a3-visual-acceptance-a3a.md` / `a3a.done` blocked快照，哈希未变；本次没有图片容量阻塞。主任务不关闭。
- 验收者：独立Codex；用户指定GPT-6-Astra，精确服务端模型/session ID未暴露。只写验收产物及本交接；未改产品/设计源/release，无commit/PR/push/merge，未替用户批准地貌/G1。下一步由统筹安排差异返修、固定候选复验及R9e补审。

## 2026-11-03 A3a R9e 六标签补审交接（12张已看；FAIL）

- 用户授权补审R9e的12张R9c六标签图，已完成。候选固定 a816c9b9d5541b61323c1d8a8cf785f5a42b7b8e；与拍摄HEAD e78125415a33b03d7ea7ba451dfba39079ee171f 的 src/tests/content/assets/project.godot/export_presets.cfg 无差异，固定runner blob hash与manifest一致。12张PNG与CSV/manifest/runner记录全匹配，无R9b库存同hash，未发现候选不符。
- 12实际+12设计逐张目视，分6批，每批4图。12 FAIL / 0 PASS；不是继承前74图结论。六标签、右栏、六段路径、底部动作均同屏，这12个UI100组合未复现A2-P1-01横裁；F01 1920昼夜仍左右19px灰边，F05/F06 1280昼夜缺显式适配说明，全体有时间块宽192对188、字重/渐变等差异。
- TERRAIN索引图为连贯地貌展示提案，实际图为六标签主地图；明确登记同状态设计缺口，未擅自要求新增地形卡/工程动作。按R9d3共享外壳和R9d2已批准语义判具体FAIL。F01 1280未见像素截塔，但原记录fits=false，安全包络未关闭。
- 报告绝对路径：/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/a3a-terrain-r9c.md；完成标记同目录a3a-terrain-r9c.done，work_complete=true、visual_result=FAIL、acceptance_complete=false。
- 当前覆盖：同目录a3a-coverage-r9c.md；原74+补12=86/86已有条目已读图，86 FAIL / 0 PASS；本12项原not-verified读图缺口解除，视觉问题不关闭。整体仍FAIL、状态覆盖PARTIAL；ZH-G1完整矩阵、同状态设计和原特殊分支/运行等缺口保留。
- 新证据：同目录acceptance-final-evidence/a3a/r9c-terrain/，含12条六项评分/场景/源SHA、12张1:1并排板及核验记录。旧blocked报告、74张partial报告及done哈希均未变。
- 独立Codex，用户指定GPT-6-Astra，精确服务端模型/session ID未暴露；本轮运行产品0次，未改产品/设计源/release，无commit/PR/push/merge；未替用户批准地貌/G1。下一步返修具体差异并固定候选复验，统筹另安排剩余覆盖；主任务不关闭。



## 2026-11-03 A3a R9g-2 实际验收交接（156张已看；FAIL）

- 用户最新指定固定产品 SHA `eefe8de3a53a08d3ef5720c0f93b6ceef2f095e6`，R9c/R9g只作历史。本轮重新核源并目视，不沿用旧结论；读取R9g-2 done/报告§29、suite-r3r9g2f、R9d4、A3计划与历史验收。
- 已看144张普通图+12张六标签地形图，以及86张索引设计图+2张LAY-01修订图，每批≤4。156实际图逐张哈希匹配CSV/runner；source manifest 2444个Git内文件与固定SHA匹配、0差异，28个UID辅助文件单列。中途图片容量错误已按2张/批重试解除，未成功返回的读取不计数。
- 结论：156个变体FAIL、0 PASS；15个页面组均有确定差异。整体A3a覆盖仍PARTIAL：地形UI125/150的24图、ZH-G1完整矩阵、特殊状态/交互、同状态/缺失变体设计及包/真实运行等not-covered。600来源needs-PM；COVER-1920 needs-user/blocked；两项未闭合不能最终PASS。
- 已落实内容与缺陷分开记录：高缩放收入/六路径/当前✓/中文报价主清单可读，仍有卡底截边、时间块位置、1920字号、结束横条、LAY行框/底栏、EXP预览余灰/研究按钮/图标/阴影和REG/LAY02平涂等差异。A-03@100按钮y636/h31核对专表后确认合规，未保留错误返修项。
- 报告绝对路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/a3a-r9g2.md`；完成标记同目录`a3a-r9g2.done`，work_complete=true仅指已交156图审阅完成，visual_result=FAIL、status=partial、acceptance_complete=false。
- 证据绝对目录：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/a3a/r9g2/`，含逐图JSON/CSV六项评分、完整SHA/路径/fixture/设计variant、156张1:1无裁剪并排板、核源/终检/交付校验。无精确设计的对照板明确标FALLBACK，不冒充同变体；地形标非同UI状态。
- 独立Codex验收，用户指定GPT-6-Astra，精确服务端模型/session ID未暴露。本轮产品运行0次，只写验收报告/证据和本交接；未改产品/设计源/release/旧报告，无commit/PR/push/merge，未批准地貌/G1。主任务不关闭。
- 下一步由统筹按具体差异返修、补缺图与设计参照，分别闭合COVER/600决定，再对新的固定候选独立复验；本次为审阅结果通知，无需重复批准已有验收工作。

## 2026-11-04 A3a R9g-4 实际验收交接（168+24张；FAIL）

- 最新用户授权锁定R9g-4产品SHA `8a55224317a16254942b328dba9b38382a94f29a`，与done/报告§31一致；R9g-2/3和R9c只作历史。固定源码只读，未用可变工作树运行或旧图替代。
- 已逐张目视156普通+12六标签要求图，另看24补充图；96原设计PNG+2张LAY修订图重新对照，每批≤4。图片输出容量截断后的重试已解决，无遗留要求图未看。192图全部有确定差异，192 FAIL、0 PASS；完整状态覆盖仍PARTIAL。
- 309个suite PNG全部独立哈希匹配；2445个Git内运行输入匹配固定SHA，28个UID辅助文件单列。指定screenshots.csv缺失，实际采用两个manifest/review-156-plus-12.json与runner记录，并生成独立CSV，没有伪称CSV存在。
- R9g-2的1920字号、卡底、EXP生产预览/研究按钮/阴影、LAY行框/150底栏、REG caption渐变、A-11横条、A-02列表说明等修复已分别记录；仍有工具条/土地说明边距、教程按钮y、A-02直接后果摘要、EXP caption行距/购买按钮金币位置、REG费用图标尺寸/宽屏100卡位、LAY采购卡平涂/报价模态投影等差异。不用已修多数项替代PASS。
- COVER仅F01/1920@100批准的实测适配已核；125/150灰边与F01窄屏教程8px安全边距仍blocked/needs-decision。600 Regular fallback按用户决定P2，不阻塞布局，但发布前须替换；r0枚举中文仍needs-PM。地貌/G1未批准，完整专属矩阵/特殊状态/117张其余suite图/真实运行未覆盖。
- 包目录 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-03_ui_r9g4_candidate/`；7项哈希独立匹配，ZIP `db930746c20513cc61b128de0f175bfc455b8fbe6a1bfb22f4731cf1a3da68ec`。本轮产品启动0次，包真实运行not-covered，不冒称执行者probe/walk为本轮操作。
- 报告绝对路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/a3a-r9g4.md`；done同目录 `a3a-r9g4.done`。证据目录：同目录 `acceptance-final-evidence/a3a/r9g4/`，含192条完整JSON/CSV六项评分、192原像素并排板、309哈希清单、固定源码/像素旁证与完整性记录。
- 独立Codex，用户指定GPT-6-Astra，精确服务端模型/session UUID未暴露；仅写验收产物和本交接，未改产品/设计源/release/旧验收，无commit/PR/push/merge。work_complete仅指本轮已交图片审阅完成，acceptance_complete=false，主任务不关闭。下一步统筹安排返修及未闭合范围，固定新SHA复验；本次为结果通知，无需重复授权。
