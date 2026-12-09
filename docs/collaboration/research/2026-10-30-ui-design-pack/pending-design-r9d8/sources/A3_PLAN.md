# UI-IMPL-R3 A3 严格视觉验收准备计划

准备快照：2026-11-02T20:24:28+08:00（UTC+08:00）。状态：prepared / waiting-for-R9b-and-A3a-dispatch。

本文件只规定后续验收，不对任何候选作新的图片判定。用户标准：**必须和效果图一致才算通过**。不以“可读”“基本一致”或“有限 PASS”代替一致性。原十页、A1、A2为历史事实，不回写、不追认为满足本次严格门槛。

准备者：Codex / GPT-6，用户上下文标识 GPT-6-Astra；精确服务端模型ID未暴露。独立于产品实现、设计及资源制作。此次图片目视0张、产品运行0次；仅读取文档/JSON/CSV、核对设计文件存在性、PNG头尺寸与SHA。

## 1. 权威来源、候选与开始条件

- R = `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；D = `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack`。以下D相对路径均以此绝对目录展开。
- 主设计索引为 D/_authoring/data.json 的 pages[].variants；门户版本键 EF-DESIGN-20261031-R3，中文基线 R3-income1。只用 variants.file，绝不把 variants.actual / actualSource / actualHash 指向的 hotfix2 旧截图当新候选。
- A-01/A-05/A-06/A-INCOME-PENDING 一律 pages-r3-income；其余当前中文页 pages-r3。禁止 pages/、pages-r2/、pages-en/ 充当本轮中文效果图。
- R9补充：r9-design-decisions.md（R9d）、r9-design-addendum.md（R9d2）、decisions/2026-11-02-r9-f01-copy-and-1280-fields.md。它们不应被旧PNG中的已废文案抵销，也不能默默改成“只按文字、无需效果图”的验收。明确修订差异必须关联具体条款、有效参考图和来源。
- 检查时未发现 product/**/UI-IMPL-R3-R9b.done 或 tasks/**/UI-IMPL-R3-R9b.done；预期位置 `R/product/energy-factory-art-p2-r2/docs/verification/UI-IMPL-R3-R9b.done`。R9b完整候选SHA、候选包绝对路径、固定截图目录与CSV：**尚未取得，不猜测路径/版本**。
- R8 `7c7a9d3f968be4f7c4a30fde3efbeea03e65ee5d` 与 `R/release/2026-11-02_ui_r3_final_cn` 只作历史缺陷定位，不能作为A3修复证据。当前R9工作树/分支头也不能代替交付SHA。

A3a开始须同时满足：

1. 统筹另发A3a实际验收提示；准备完成或done出现均不自动启动。
2. 已读R9b.done，取得完整产品SHA、构建/候选路径、对应截图manifest/CSV、导出来源和产品版本。核对包、截图和报告指向同一固定版本；只有done文件名或分支名不够。若无包则如实记候选未交，不能假称包验收。
3. 实际图片先核CSV SHA、像素尺寸、UI比例/主题、场景fixture/存档身份。来源不明、哈希不符、混用旧图时停在证据阻塞；不凭此判产品视觉FAIL。
4. 固定本计划附录中的设计索引/PNG SHA；任何修订或补图另记录revision、图SHA、替换范围和授权依据。设计冲突、缺少对应效果图/特殊状态不得由验收者画图补设计或自选豁免。
5. 先用一对匹配的R9b实际图与设计图做图像能力探针，描述实际可见布局确认输入；每批至多4张（建议两组实际/设计对）。工具/容量阻塞时立即落盘已看范围后停，不将未看记通过。

## 2. 逐页设计引用与变体矩阵

矩阵列：每格D/N分别代表day/night；“—”表示authoring未提供该组合的效果图，记not-covered而非通过。100/125/150为UI缩放，绝不混作地图缩放；1280/1920分别为1280×720/1920×1080。

| A3a page ID | revision / 目录 | 1280@100 | @125 | @150 | 1920@100 | @125 | @150 | 图数 | 定点要求 |
|---|---|---|---|---|---|---|---|---:|---|
| A-01 | R3-income1 / `pages-r3-income/A-01/` | D/N | D/N | D/N | D/N | D/N | D/N | 12 | 正常售电；收入/近60秒、六段路径、地图/侧栏/底部动作。 |
| A-05 | R3-income1 / `pages-r3-income/A-05/` | D/N | D/N | D/N | D/N | D/N | D/N | 12 | 真实新档空场；不能用8设备demo代替；空态/引导/收入语义。 |
| A-02 | R3 / `pages-r3/A-02/` | D/N | D/N | D/N | D/N | D/N | D/N | 12 | 建造态；完整占地合法✓、取消/确认、紧致底座框；补R9d §3。 |
| A-03 | R3 / `pages-r3/A-03/` | D/N | D/N | D/N | D/N | D/N | D/N | 12 | 选中态；高亮/其他淡化、底座框/标签/徽章；补R9d §2–3。 |
| REG-LIST | R3 / `pages-r3/REG-LIST/` | D | — | — | D | — | — | 2 | 六卡与入口；F01短句用用户已批准“开阔草甸 · 林丘环绕”，原图旧句登记差异。 |
| LAY-01 | R3 / `pages-r3/LAY-01/` | D | — | — | D | — | — | 2 | 原R3效果图为基准；R9d三栏/固定保存动作有新参考PNG，须绑定修订后再判一致。 |
| A-11 | R3 / `pages-r3/A-11/` | D/N | D/N | D/N | D/N | D/N | D/N | 12 | 破产、本轮停止与设备当前状态不得语义冲突；独立于STATE-BANKRUPT。 |
| STATE-BANKRUPT | R3 / `pages-r3/STATE-BANKRUPT/` | D | — | — | D | — | — | 2 | 单列状态页；不能借用A-11的12张设计或相似夹具冒充自己的变体。 |
| EXP-01 | R3 / `pages-r3/EXP-01/` | D | — | — | D | — | — | 2 | 科技锁定；用R9d2 §2已授权购买前纠错句，不恢复旧迷雾词。 |
| EXP-02 | R3 / `pages-r3/EXP-02/` | D | — | — | D | — | — | 2 | 购买确认；金额/前置/确认返回；用R9d2 §2文案。 |
| EXP-04 | R3 / `pages-r3/EXP-04/` | D | — | — | D | — | — | 2 | 资金不足；缺额/禁用态/返回；用R9d2 §2文案。 |
| LAY-02 | R3 / `pages-r3/LAY-02/` | D | — | — | D | — | — | 2 | 冻结报价/最新草稿/实时库存区分；R9d2 §3；不能改标签掩盖相同来源不一致。 |
| TERRAIN-F01 | R3 / `pages-r3/TERRAIN-F01/` | D/N | — | — | D/N | — | — | 4 | 六场地标签全部启用状态，F01选中；资源方向图不保证已有六标签完整UI设计。 |
| TERRAIN-F05 | R3 / `pages-r3/TERRAIN-F05/` | D/N | — | — | D/N | — | — | 4 | 六标签F05选中；1280适配初始地块并显示实际百分比；非静默fit。 |
| TERRAIN-F06 | R3 / `pages-r3/TERRAIN-F06/` | D/N | — | — | D/N | — | — | 4 | 六标签F06选中；1280适配初始地块并显示实际百分比；初始10×10不可裁。 |

以上15个正式设计ID共86张已有设计图，12格全交叉共180格，其中94格尚无对应PNG。本轮未目视，矩阵只确认文件存在/尺寸，不能称设计本身已复验。已有图组合必须逐张对照，86图不得用代表图折算全过。没有图的格先补设计规格及效果图，由统筹/设计版本化交付；不得自行把100%放大当125/150设计，也不得将day变暗当night设计。

| 补充/探针 ID | 应用的设计引用 | 缺口与覆盖要求 |
|---|---|---|
| A-06（后续） | R3-income1，`pages-r3-income/A-06/`，12图 | 收入四页路由锁定；A3b/c如涉及必须用此版本。 |
| A-INCOME-PENDING（后续） | R3-income1，`pages-r3-income/A-INCOME-PENDING/`，两尺寸100/day共2图 | 其他10格缺图，不借A-01正常收入图冒充未知状态。 |
| ZH-G1-R0/R1/R2/R3 | 无同名authoring页；选中外壳映射 `pages-r3/A-03/` 同尺寸/比例/主题；建造/hover分别参考 `pages-r3/A-02/`、`pages-r3/BUILD-HOVER/` 的真实variants | 这些是父页参考，不是四朝向专图。四朝向分别0°/90°/180°/270°，selected/hover必须分开；以R9d §3和G1 manifest核源，补状态匹配效果图后才能判对应探针PASS。 |
| ZH-G1BADGE-R0/R1/R2/R3 | 无同名authoring页；外壳用 `pages-r3/A-03/`；徽章位置规则 `r9-design-decisions.md` §2，低塔资产 `g1-lower-v1/manifest.json` | 四朝向普通状态/过热+N/聚合及边缘避让需匹配图。A-03无相同徽章时不能证明徽章一致。八个ZH探针ID各12格共96个目标组合当前无同名专图；不得把父页96次重复引用计为96张专用设计。 |
| TERRAIN-F01/F05/F06 六标签态 | 本表相应 `pages-r3/TERRAIN-F*/` + 主A布局参考；F05/F06窄屏适配用用户决定与R9d2 §1 | 原设计属于proposal/方向参考；是否包含六标签激活及目标视口须A3a打开效果图核实。若状态不匹配则补同状态效果图，不能仅地貌相似判完整UI通过。 |

执行顺序：先A-01/A-05 → A-02/A-03及ZH四朝向 → LAY-01/LAY-02 → 六标签F01/F05/F06 → REG-LIST → A-11/STATE-BANKRUPT → EXP-01/02/04。每页可先看1280@100/day和1920@100/day快速发现FAIL；这只改变顺序。A3a所有有图格最终均须逐张，任何代表图均不外推。高风险的LAY、六标签、G1优先补125/150、night及边缘状态；缺图在开始前交统筹补齐，不默许缺口。

## 3. 设计修订与尚缺效果图

| 对象 | 已有依据 | A3严格对照处理 |
|---|---|---|
| LAY-01新三栏 | R9d §1；`r9-design/LAY-01-1280.png`、`LAY-01-1920.png`及同名HTML | 这两PNG不在authoring variants内，不静默冒称R3原图。统筹须明确绑定R9d修订；原图保留追溯。125/150与night只有文字/HTML切换不能计已存在PNG，须设计交匹配效果图。 |
| F01 caption / F05/F06窄屏适配 | 用户决定及R9d2 §1，原B-F01-COPY/B-LAY-WIDE已决定 | 不重复请求用户授权。用“开阔草甸 · 林丘环绕”；适配需“适配初始地块 · {实际百分比}%”。登记旧图差异及来源，补版本化效果图，不恢复被替换词、不虚报75%。 |
| EXP-01/02/04与LAY-02 | R9d2 §2/3明确纠错，无需新增方向批准 | 旧PNG/authoring保留迷雾词、旧报价标签，不据此要求倒退；精确新句对条款核，布局/样式仍逐图对照。修改导致换行/高度变化而无匹配图时，待设计交修订效果图，不仅凭“可读”签PASS。 |
| 破产当前状态 | A1-P2-01与对应pages-r3图 | 需按真实状态区分经营停止与设备状态；若效果图本身词义矛盾，列设计冲突，不能自拟词当已批准基准。 |
| G1新造型、框与徽章 | R9d §2/3 + g1-lower-v1 manifest/HANDOFF；旧R3部分图仍高塔 | 原图负责UI结构，专属修订图负责新框/徽章位置；不能靠“降塔合理”豁免遮挡或留白。最终造型用户批准独立保留false/待审核。 |
| 地貌v3及可能v3.1 | R3方向图 + 对应候选manifest；R9d2 §4融合返修 | 逐项说明资源艺术差异、版本及范围；不把“合理艺术差异”扩成灰边、拼接、锐度/尺度不一致的通用豁免。无依据接受的差异不得PASS，用户批准不由验收者填写true。 |

本计划不新设方向批准流程，不替设计产出补图。修订版图与原图的覆盖关系由统筹/设计明确；当前缺图/版本绑定属于not-covered或证据阻塞，不凭空判产品FAIL，也不记“有限PASS”。

## 4. 严格评分表与结论计算

六项采用逐项PASS/FAIL，不计算加权平均、容错总分或“多数通过”。P1/P2仅表示修复优先级，P2仍阻止相应变体PASS。每项必须有同状态、同窗口/比例/主题的实际图与效果图证据。

| 评分项 | PASS必要条件 | 可核证据 | 不可接受差异（FAIL） |
|---|---|---|---|
| 布局结构 | 分栏、卡片、工具条、底栏、模态位置及排列顺序与有效效果图一致 | 全视口并排、对应区域rect(x,y,w,h)、边距/对齐差异列表 | 挪位、改列数、挤压区域、改成滚动布局、未经版本化的重排；不能只因能看懂而通过 |
| 元素完整性 | 标题/状态、收入、六段连续路径、合法✓、预测/采购/余额、帮助/返回/定位及空错锁元素存在，层级一致 | 按设计逐元素编号勾对；记录缺失/额外项位置 | 必读块缺失、多余新区块、缺箭头/禁用原因、错用demo代新档、调试控件；状态不同不得硬配图 |
| 视觉样式 | 主色/底色、字体大小层级、图标、圆角/边框/间距、selected/hover/disabled样式一致 | 1:1局部+全图，字体/色值/rect旁证；栅格差异单列 | 换色系、字号层级变化、图标/描边/圆角体系不同、靠缩字塞内容；不凭自动相似度阈值盖过目视差异 |
| 无裁切/遮挡 | 初始地块与设备、G1叶轮/机舱、标签、状态/按钮完整；无重复框/溢出/灰填边 | 四边及控件交界原尺寸局部；徽章/保护区rect与重叠面积，搭配原图 | 右侧收入/链/扩建被切、塔顶被截、徽章压塔、底座大空框、纯色补边；R9d要求保护区重叠0、净距≥4px须复核 |
| 中文文案与数据语义 | 已批准中文或明确授权纠错逐字对应，数值/状态来源说明充分；未知与0分开 | 文案对照表、修订条款、fixture/保存状态、收入数据时窗 | C/RP/ok/none/heat_broken/E·s/H·s等玩家可见内部值、迷雾旧词、停止/运行矛盾、预测冒实绩；不因历史曾可读而通过 |
| 关键动作与必读信息同屏 | 设计要求的收入/路径及草稿列表、常驻✓、预测、采购/余额、图纸名/保存/应用同一未经滚动首屏可见 | 一张完整首屏同时编号；固定底栏局部；后续交互实测另列 | 依靠滚动才能看到设计要求同屏的区块/按钮，折叠隐藏核心；不得用“滚动后可达”代替同屏 |

允许差异仅按任务明确范围逐项举证：真实金币/时间/设备状态与fixture身份、OS窗口装饰、字体栅格化，以及有依据的生产地貌艺术适配。数值不同不能改变状态含义、关键元素或布局；字体栅格化不包括字号/行距/字重体系变化。不得新造“5px以内”“相似度95%”等宽松门槛；有明确R9d几何容差的只用于该条（如投影取整≤1px），不能全局套用。需要对齐截图时只裁掉可确认OS装饰并记录原始区域，不扭曲缩放或裁掉缺陷。

结论算法：

- 变体PASS：图像确已看见，候选与设计证据有效，六项全部PASS，允许差异有逐项依据，无待解释的视觉偏差。不是产品功能验收或用户造型批准。
- 变体FAIL：至少一项确定不一致；保留位置、差异及证据，不因其他项通过抵销。即使该页矩阵未看完，也保留已证实FAIL及覆盖缺口。
- 页PASS：该页本阶段要求的全部变体均逐张PASS，且无应补的对应效果图/状态缺口。图少的页面不能声称12格全过。
- PARTIAL只用于尚未看全已定义变体的覆盖状态；不得作为样式接近、证据不可信、设计未定或P2未修的折中结论。已看FAIL时页结论FAIL，同时另列未看范围。
- not-covered用于设计没有对应变体/特殊状态、页面未实现等明确缺口；候选身份/工具问题另列blocker。缺图页若已有某格FAIL仍记FAIL并保留not-covered格；无FAIL但缺设计时页不能PASS。
- A3a只有全部范围满足上述门槛才可整体PASS；任何FAIL为不通过，未完覆盖为PARTIAL/not-covered。禁止“有限PASS”；原A1/A2的措辞留在历史，不作为A3结果继承。

## 5. 对照板与证据模板

对照板布局（模板，本轮不生成/打开图片）：

```text
[候选完整SHA | page | fixture | window | UI% | theme | 设计revision/variant]
┌──────────── 同比例全视口 ────────────┬──────────── 同比例全视口 ────────────┐
│ 左：有效设计效果图，标原始尺寸/SHA   │ 右：固定R9b运行截图，标原始尺寸/SHA │
└────────────────────────────────────┴────────────────────────────────────┘
[差异1：区域名称与rect；设计→实际；标准条款；PASS/FAIL；证据定位]
[可选1:1局部：设计/实际成对；注明crop x,y,w,h及展示倍率，不替代全图]
[六项评分 | variant结论 | 未看/缺图变体 | 允许差异依据 | 功能未测边界]
```

每批最多4张源图/局部（通常两对）；不拼超大联系表规避上限或压小到无法读字。SHA/PNG尺寸/自动化检查只作证据校验，不代替实际看图。对照板和诊断局部只能存验收证据新目录，不改原设计或实际截图。

```json
{
  "review_phase": "A3a",
  "candidate_sha": "<R9b完整固定SHA>",
  "candidate_artifact_path": "<候选包绝对路径>",
  "candidate_artifact_sha256": "<哈希>",
  "screenshot_manifest_path": "<R9b CSV/manifest绝对路径>",
  "page_id": "<产品证据ID>",
  "design_page_id": "<精确映射，不冒充同名>",
  "window": [1280, 720],
  "ui_percent": 100,
  "theme": "day",
  "scene_identity": {"fixture": "<真实记录>", "save_id": "<记录或unknown>", "save_seq": null, "world_t": null, "state": "<真实状态>", "field_id": "F01", "camera_zoom_percent": null, "initial_rect": null},
  "actual_path": "<原图绝对路径>",
  "actual_sha256": "<重算值>",
  "csv_expected_sha256": "<清单值>",
  "csv_line": null,
  "design_revision": "R3-income1 / R3 / 明确绑定的R9修订",
  "design_variant_id": "<variants.id>",
  "design_path": "<variants.file绝对展开>",
  "design_sha256": "<重算值>",
  "design_amendments": [{"source": "<文件及条款>", "sha256": "<哈希>", "affected_region": "<区域>", "authority": "<已有决定/授权>"}],
  "board_path": "<新对照板绝对路径>",
  "presentation": {"actual_crop": null, "design_crop": null, "display_scale": 1, "raw_images_preserved": true},
  "scores": {"layout": null, "elements": null, "style": null, "occlusion": null, "copy": null, "same_screen_actions": null},
  "visual_result": null,
  "result_allowed": ["PASS", "FAIL", "PARTIAL", "not-covered"],
  "differences": [{"region": "<位置及rect>", "expected": "<设计要求>", "observed": "<实际可见>", "severity": "P1/P2", "evidence": "<图/局部ID>", "allowed_basis": null}],
  "visually_read": false,
  "product_run_this_review": false,
  "functional_behavior": "not-tested",
  "reviewer_model": "<可确认身份及精确ID可得性>",
  "user_visual_approval_terrain": false,
  "user_visual_approval_g1": false
}
```

实际填写时删去模板占位符；未知保持unknown/null并解释。不将未测的动作填PASS。只看截图写“已有截图的独立目视”；若A3后续授权并实际运行，另记运行版本、步骤/日志/存档来源，不能追溯修改历史为亲自运行。

A3a新产物：`D/a3-visual-acceptance-a3a.md`、`D/a3a.done`，建议证据新目录 `D/acceptance-final-evidence/a3a/`。历史manifest现有181条（原30+A1 51+A2 100）保留；未来A3实际读图才追加，原字段/原结论不覆盖。本轮计划不追加任何视觉记录。

## 6. A3b / A3c 后续范围

A3b承接A2容量阻塞的36个补图组合，按下表在R9b或统筹另指定的**固定新候选**重新取得截图。下表的CSV主题空项仍需新证据明确；R8旧图可以帮助找场景，不能关闭新候选修复。与A3a相同SHA、fixture、variant且已严格对照的重复项可交叉引用，不重复计成新的唯一覆盖；任一版本/状态不同必须重看。

| 序号 | A2未看ID | 窗口 | UI% | 原CSV主题 |
|---:|---|---|---:|---|
| 1 | LAY-04 | 1280x720 | 100 | night |
| 2 | LAY-04 | 1280x720 | 125 | day |
| 3 | LAY-04 | 1280x720 | 150 | day |
| 4 | TERRAIN-F01 | 1280x720 | 100 | night |
| 5 | TERRAIN-F01 | 1280x720 | 125 | day |
| 6 | TERRAIN-F01 | 1280x720 | 150 | day |
| 7 | TERRAIN-F02 | 1280x720 | 100 | night |
| 8 | TERRAIN-F02 | 1280x720 | 125 | day |
| 9 | TERRAIN-F02 | 1280x720 | 150 | day |
| 10 | TERRAIN-F03 | 1280x720 | 100 | night |
| 11 | TERRAIN-F03 | 1280x720 | 125 | day |
| 12 | TERRAIN-F03 | 1280x720 | 150 | day |
| 13 | TERRAIN-F04 | 1280x720 | 100 | night |
| 14 | TERRAIN-F04 | 1280x720 | 125 | day |
| 15 | TERRAIN-F04 | 1280x720 | 150 | day |
| 16 | TERRAIN-F05 | 1280x720 | 100 | night |
| 17 | TERRAIN-F05 | 1280x720 | 125 | day |
| 18 | TERRAIN-F05 | 1280x720 | 150 | day |
| 19 | TERRAIN-F06 | 1280x720 | 100 | night |
| 20 | TERRAIN-F06 | 1280x720 | 125 | day |
| 21 | TERRAIN-F06 | 1280x720 | 150 | day |
| 22 | EXP-02 | 1280x720 | 150 | day |
| 23 | BUILD-INVALID | 1280x720 | 150 | day |
| 24 | BUILD-PLACE | 1280x720 | 150 | day |
| 25 | FLOW-ACTIVATE | 1280x720 | 150 | day |
| 26 | FLOW-SELL | 1280x720 | 150 | day |
| 27 | FLOW-UPGRADE | 1280x720 | 150 | day |
| 28 | H13 | 1280x720 | 150 | day |
| 29 | OPS-DETAIL | 1280x720 | 150 | day |
| 30 | DEV-ALERT | 1280x720 | 150 | day |
| 31 | LAY-02 | 1280x720 | 150 | day |
| 32 | ZH-AGG | 1280x720 | 100 | night |
| 33 | ZH-G1BADGE-R1 | 1920x1080 | 100 | night |
| 34 | ZH-G1BADGE-R2 | 1920x1080 | 100 | night |
| 35 | ZH-G1BADGE-R3 | 1920x1080 | 100 | night |
| 36 | ZH-T06-long | 1280x720 | 150 | not-recorded-in-CSV |

A3b修复页（A2的29 needs-fix + 17 fail，共46个ID；有重叠用A3a证据关联）：

EXP-01, EXP-02, EXP-04, EXP-03, BUILD-HOVER, BUILD-INVALID, BUILD-LOCKED, BUILD-MOVE, BUILD-PLACE, BUILD-REMOTE, FLOW-ACTIVATE, FLOW-SELL, FLOW-UPGRADE, H13, REG-DETAIL, REG-LOCKED, OPS-ALERT, OPS-DETAIL, OPS-LIST, OPS-LOCKED, DEV-ALERT, SYS-PROGRESS-DONE, LAY-02, LAY-04, TERRAIN-F01, TERRAIN-F02, TERRAIN-F03, TERRAIN-F04, TERRAIN-F05, TERRAIN-F06, TERRAIN-BUY-F01-0-before, TERRAIN-BUY-F01-1-fading, TERRAIN-BUY-F01-2-cleared, TERRAIN-BUY-F01-3-reentered, TERRAIN-BUY-F02-0-before, TERRAIN-BUY-F02-1-fading, TERRAIN-BUY-F02-2-cleared, TERRAIN-BUY-F02-3-reentered, ZH-AGG, ZH-G1-R0, ZH-G1-R1, ZH-G1-R2, ZH-G1-R3, ZH-G1BADGE-R1, ZH-G1BADGE-R2, ZH-G1BADGE-R3。

A3b先以代表图定位剩余差异，随后补齐该页有图变体；只看代表图的页保持PARTIAL，不称PASS。TERRAIN-REG-LIST此前not-verified还须真实完整区域页证据，不能用无文字资源探针替代。同步跟踪V-P1-01/02、V-P2-01/02/03、A1-P2-01/02、A2-P1-01、A2-P2-01/02/03。地貌融合若仍未修，保留FAIL，不用R9a接入/技术通过关闭。

A3c覆盖固定候选所有已实现中文页：逐一将产品page/state清单与authoring覆盖表、真实消费者及截图清单对账；完整两尺寸×三UI比例×day/night。设计有图逐张看，无图先列not-covered并由设计补齐；未实现proposal、STATE-ERROR等无图状态单列，不伪造。原十页（包括此前有限通过的A-09/SET-AUTO/T-06/H01）、A1已看页与A1未看矩阵均按新严格标准处理；本轮准备不重判旧报告。A-06/A-INCOME-PENDING沿收入新版。

G1还需四朝向×day/night的hover/selected/徽章及边缘/聚合状态；动画关键帧、真实操作和功能测试另记，不由静态图外推。地貌全矩阵包括初始、购买过渡/完成、失败、重入及镜头边界，需要固定版本真实证据；若v3.1进入候选，另核资源版本及受影响页面，不用v3自检沿用。全部通过仍不替代用户最终造型批准、发布/Windows/英文/性能等独立门禁。

## 7. 准备交付与停止点

本轮只写本计划及 `a3-visual-acceptance-plan.done`；不改产品、设计、release、历史报告或manifest，不commit/push/merge/PR。未打开图片，未给新PASS/FAIL，没有自行进入A3a。计划完成后停止，等待统筹提示；R9b.done后到也不自动开始。缺图/版本绑定事项为准备发现，不能冒充产品失败。

本次为准备完成通知，无需回复。下一步由统筹提供R9b固定候选与A3a提示，协调设计补足对应效果图及修订映射。

## 附录A：准确variant文件（读取authoring，非猜文件名）

本表路径相对D。前86条为A3a正式ID，最后14条为A-06/A-INCOME-PENDING后续路由预留。每行检查文件存在、PNG头尺寸匹配并计算SHA；这不是图片目视。

| page | variant ID | 窗口 / UI / 主题 | 精确文件路径 | SHA256 |
|---|---|---|---|---|
| A-01 | A-01--1280-100-day--income1 | 1280×720 / 100 / day | `pages-r3-income/A-01/mockup.png` | `ca3ab6bbbb144d6d0e620f7cca60bb8b84d34c6643e94f837d1f30caf4e5ae2c` |
| A-01 | A-01--1280-100-night--income1 | 1280×720 / 100 / night | `pages-r3-income/A-01/mockup-1280-100-night.png` | `e7a6d612684b9697ed91556b45aabf541b8a23d51773d45456b8ed25d1e9ddef` |
| A-01 | A-01--1280-125-day--income1 | 1280×720 / 125 / day | `pages-r3-income/A-01/mockup-1280-125-day.png` | `02342637e7dcf221b27f248b23f09e60478093956e16dcc035f693048a83d666` |
| A-01 | A-01--1280-125-night--income1 | 1280×720 / 125 / night | `pages-r3-income/A-01/mockup-1280-125-night.png` | `53d569766837096d4a8e2beec8d44334559f84a8ad07132917cbc70dfd10f2d1` |
| A-01 | A-01--1280-150-day--income1 | 1280×720 / 150 / day | `pages-r3-income/A-01/mockup-1280-150-day.png` | `aac2b9761a81763a0829f99d6522dee41ba013a2c726f4c53600f21664ea36b4` |
| A-01 | A-01--1280-150-night--income1 | 1280×720 / 150 / night | `pages-r3-income/A-01/mockup-1280-150-night.png` | `4a184d2f858c44b9b7cf57d53ab807d95d81c6f0fbc68094425a7f8f432cdafb` |
| A-01 | A-01--1920-100-day--income1 | 1920×1080 / 100 / day | `pages-r3-income/A-01/mockup-1920-100-day.png` | `44b13894915522ec19d24880e98928e47887a8349ca18bea8e22721bee12d627` |
| A-01 | A-01--1920-100-night--income1 | 1920×1080 / 100 / night | `pages-r3-income/A-01/mockup-1920-100-night.png` | `20dc202dec7e94e2859293ddee109d53876f114426d1d067f37a2aa2336673ab` |
| A-01 | A-01--1920-125-day--income1 | 1920×1080 / 125 / day | `pages-r3-income/A-01/mockup-1920-125-day.png` | `bd7631d57b704a77ba46ee41f2dbdaf07b14d9df2e675a602362de8a899f5ddf` |
| A-01 | A-01--1920-125-night--income1 | 1920×1080 / 125 / night | `pages-r3-income/A-01/mockup-1920-125-night.png` | `39afc27df87fc2814fb32d93bacf3053989ab77c0ae250f05323569941399892` |
| A-01 | A-01--1920-150-day--income1 | 1920×1080 / 150 / day | `pages-r3-income/A-01/mockup-1920-150-day.png` | `3fb894a025fa95e76de82f307ab23a424760b2c3656f17060410167d7792d7b1` |
| A-01 | A-01--1920-150-night--income1 | 1920×1080 / 150 / night | `pages-r3-income/A-01/mockup-1920-150-night.png` | `528c6da373d202cd4ec8a416ca7d6a264b9d4037a8ceed0fceb679571668319a` |
| A-05 | A-05--1280-100-day--income1 | 1280×720 / 100 / day | `pages-r3-income/A-05/mockup.png` | `021ef77e3ce1d4552f33ca1d40c48cd3d57556d8b04059d318a16e6ab8dbb27e` |
| A-05 | A-05--1280-100-night--income1 | 1280×720 / 100 / night | `pages-r3-income/A-05/mockup-1280-100-night.png` | `e510118c3acc250871834fb8e4b752299dae4feec191b6b4d31674bc82f954b4` |
| A-05 | A-05--1280-125-day--income1 | 1280×720 / 125 / day | `pages-r3-income/A-05/mockup-1280-125-day.png` | `3bca0cc0f0282bbbe4570dd75b7bf4b4e83547ddff7738b90a99dd54b189eadd` |
| A-05 | A-05--1280-125-night--income1 | 1280×720 / 125 / night | `pages-r3-income/A-05/mockup-1280-125-night.png` | `0b0ccda77ab8a6ce2b963927b1c5342348df17daf3858db7bd7aa647387a9137` |
| A-05 | A-05--1280-150-day--income1 | 1280×720 / 150 / day | `pages-r3-income/A-05/mockup-1280-150-day.png` | `b16f2c5a3ab0f00ae44eee249a7409d4e8cc9c835ac5bff21489ac2d95d3028e` |
| A-05 | A-05--1280-150-night--income1 | 1280×720 / 150 / night | `pages-r3-income/A-05/mockup-1280-150-night.png` | `14902601c04c4642c7755dfd18c85e929afe5df448d353473f96144beca897b0` |
| A-05 | A-05--1920-100-day--income1 | 1920×1080 / 100 / day | `pages-r3-income/A-05/mockup-1920-100-day.png` | `32fd2f5677b51e6f027a39d1be62791885801860bb874d3d28c5b398b5ff3367` |
| A-05 | A-05--1920-100-night--income1 | 1920×1080 / 100 / night | `pages-r3-income/A-05/mockup-1920-100-night.png` | `1dbd258126e72e04674656c63df1a2575cc355e15da271a2005b4cfc5dbde4c0` |
| A-05 | A-05--1920-125-day--income1 | 1920×1080 / 125 / day | `pages-r3-income/A-05/mockup-1920-125-day.png` | `de0f3c9b8e2098e5dbcea33fdc2555b6de5fc7c15ae689b1e101cf6e20a40312` |
| A-05 | A-05--1920-125-night--income1 | 1920×1080 / 125 / night | `pages-r3-income/A-05/mockup-1920-125-night.png` | `42ca57a9da43af3c520b05124c6b6159324a71937d970bbc50083660dc21a343` |
| A-05 | A-05--1920-150-day--income1 | 1920×1080 / 150 / day | `pages-r3-income/A-05/mockup-1920-150-day.png` | `03b7eb3baa11eb755577fb2a7e96285ca0187511e2dfe20532651cb6d17401a3` |
| A-05 | A-05--1920-150-night--income1 | 1920×1080 / 150 / night | `pages-r3-income/A-05/mockup-1920-150-night.png` | `d4b60c41cf53db700dd66f3bfd9c827888339e7c5e210e0a110d856f95bad480` |
| A-02 | A-02--1280-100-day | 1280×720 / 100 / day | `pages-r3/A-02/mockup.png` | `f9936a1076cd73f5744addbc1d1c3452de4d1c49ea56b3446706795c655818e9` |
| A-02 | A-02--1280-100-night | 1280×720 / 100 / night | `pages-r3/A-02/mockup-1280-100-night.png` | `c5b56ee2e1e1079db95a80e306bb6f619b4950a92b74266648a9b609ae9670a9` |
| A-02 | A-02--1280-125-day | 1280×720 / 125 / day | `pages-r3/A-02/mockup-1280-125-day.png` | `4365af41b3af75465cc47aacfe2885a5c73f9d66b25008f485f18e391332fd44` |
| A-02 | A-02--1280-125-night | 1280×720 / 125 / night | `pages-r3/A-02/mockup-1280-125-night.png` | `d61a81e1f8adcf7493fd3b1a1805432e7433158fa5f43c0bb8454833619627b4` |
| A-02 | A-02--1280-150-day | 1280×720 / 150 / day | `pages-r3/A-02/mockup-1280-150-day.png` | `82e64f794c02a082bfe553f82a0c0ed25a37e7a4d57051d7a44be4dbab18fd6f` |
| A-02 | A-02--1280-150-night | 1280×720 / 150 / night | `pages-r3/A-02/mockup-1280-150-night.png` | `00701d807f08b33e6ea063c59515cf27fe1a0e026bf81829bf64223ca3e58988` |
| A-02 | A-02--1920-100-day | 1920×1080 / 100 / day | `pages-r3/A-02/mockup-1920-100-day.png` | `9f93bbed06da9d3bd1746f52772c2153080fbb347edfc758532ac47caabb2ae1` |
| A-02 | A-02--1920-100-night | 1920×1080 / 100 / night | `pages-r3/A-02/mockup-1920-100-night.png` | `a40e0490aefc8eb7eaae1007746b1e27d3aeab352bce7375a311dfab30df3ff2` |
| A-02 | A-02--1920-125-day | 1920×1080 / 125 / day | `pages-r3/A-02/mockup-1920-125-day.png` | `342457562da29bc9076d42ff8f6deab1a50eff33e16b7dcf685f54c318631bf4` |
| A-02 | A-02--1920-125-night | 1920×1080 / 125 / night | `pages-r3/A-02/mockup-1920-125-night.png` | `5bad4ba80d8d4e5b8056eb541ac72d6f49046d7a7f99d9713b7322b2af316da1` |
| A-02 | A-02--1920-150-day | 1920×1080 / 150 / day | `pages-r3/A-02/mockup-1920-150-day.png` | `75e7de9fe64b151703e10dd9e6d0bbd8c2127e375972502725d18186b294da29` |
| A-02 | A-02--1920-150-night | 1920×1080 / 150 / night | `pages-r3/A-02/mockup-1920-150-night.png` | `d36f97bb1c20f5b664b2d3c0367a501247a55da2c46dc6fc5ab065a847e4a7ad` |
| A-03 | A-03--1280-100-day | 1280×720 / 100 / day | `pages-r3/A-03/mockup.png` | `6d99b015a8641bb11184d5841a8b5fcc6f3910508d67765d0774333042b6ba4b` |
| A-03 | A-03--1280-100-night | 1280×720 / 100 / night | `pages-r3/A-03/mockup-1280-100-night.png` | `8d214b4a1cdeb9a0f495be2c86f2e122e0b6648718be6e464705ccc693cfb7cb` |
| A-03 | A-03--1280-125-day | 1280×720 / 125 / day | `pages-r3/A-03/mockup-1280-125-day.png` | `3cdf6905c87b6b57b78fc032d703db157b9f6399189409e2a35eb6424abf846f` |
| A-03 | A-03--1280-125-night | 1280×720 / 125 / night | `pages-r3/A-03/mockup-1280-125-night.png` | `3697cd809d17fb4037726ea72792da2a91e25e31fc868cbef69e9d3b8d89a3ab` |
| A-03 | A-03--1280-150-day | 1280×720 / 150 / day | `pages-r3/A-03/mockup-1280-150-day.png` | `edeea027513fd9c197943f313b7a9b172c0ac319874357bfd407708b733aef3e` |
| A-03 | A-03--1280-150-night | 1280×720 / 150 / night | `pages-r3/A-03/mockup-1280-150-night.png` | `cee1c46312421e42c0e18d53a04994d9c7a807c5514d7f8e63c590eadd7b8763` |
| A-03 | A-03--1920-100-day | 1920×1080 / 100 / day | `pages-r3/A-03/mockup-1920-100-day.png` | `3fb6f9da612bc40e735d58bf06db405d0b29d95793ee5f7d9471bdb08ce8d0b6` |
| A-03 | A-03--1920-100-night | 1920×1080 / 100 / night | `pages-r3/A-03/mockup-1920-100-night.png` | `b5be5b294fa5e134e884e07756b99c88494cc991aec541daab8f16d1077ab0cc` |
| A-03 | A-03--1920-125-day | 1920×1080 / 125 / day | `pages-r3/A-03/mockup-1920-125-day.png` | `ff147238eb506612f12ecf06c7967ca0fca60583d6b281c362c26ebe739e739b` |
| A-03 | A-03--1920-125-night | 1920×1080 / 125 / night | `pages-r3/A-03/mockup-1920-125-night.png` | `327da5f921582e87abe6d394c3c65c623f74077946076096eba062ac883dacfd` |
| A-03 | A-03--1920-150-day | 1920×1080 / 150 / day | `pages-r3/A-03/mockup-1920-150-day.png` | `89306026de31937039e9fcea2be8f78cef030ae7d5a182b2c596c94fe5188162` |
| A-03 | A-03--1920-150-night | 1920×1080 / 150 / night | `pages-r3/A-03/mockup-1920-150-night.png` | `285ac2298ae339267ddc1f0f65fa40d1f261c14f4810aefd61873f92ef73b4b9` |
| REG-LIST | REG-LIST--1280-100-day | 1280×720 / 100 / day | `pages-r3/REG-LIST/mockup.png` | `9d28587c09380f2496d4b9d4ecc69dc9753f57a5b2fffeeb48beb4765b024fd3` |
| REG-LIST | REG-LIST--1920-100-day | 1920×1080 / 100 / day | `pages-r3/REG-LIST/mockup-1920-100-day.png` | `b188a98aec752f76cec8d9adc9b80e7e9085f0a66ff2ec30e332e3d61b5f0031` |
| LAY-01 | LAY-01--1280-100-day | 1280×720 / 100 / day | `pages-r3/LAY-01/mockup.png` | `df53286995b4c4f6cfbf2a7fe5dbec3f6bba758dffa49c4bfb9c0150296aa5da` |
| LAY-01 | LAY-01--1920-100-day | 1920×1080 / 100 / day | `pages-r3/LAY-01/mockup-1920-100-day.png` | `441b29aeb94a5e0a6300d395fd2adf1e354633e44fc4fb68ec24856e682e7ac7` |
| A-11 | A-11--1280-100-day | 1280×720 / 100 / day | `pages-r3/A-11/mockup.png` | `4d8cb69837fe2890dfa6b1e6d1f43507227bd8bb033f3214a40b5881246bed50` |
| A-11 | A-11--1280-100-night | 1280×720 / 100 / night | `pages-r3/A-11/mockup-1280-100-night.png` | `d262cb9acad38caa7c9e8b4ee5e735b2f21658c5567086bfbad9addd07a665a8` |
| A-11 | A-11--1280-125-day | 1280×720 / 125 / day | `pages-r3/A-11/mockup-1280-125-day.png` | `20d6902141cdbbc06ff6e802eec7a9418f7b3a5a69aac2d1b28c5544e77b3cd6` |
| A-11 | A-11--1280-125-night | 1280×720 / 125 / night | `pages-r3/A-11/mockup-1280-125-night.png` | `a1d2c3dc916e9ae4f9fc76b294c8d67dd88a93c5313f14ca39ceb0c0267cc717` |
| A-11 | A-11--1280-150-day | 1280×720 / 150 / day | `pages-r3/A-11/mockup-1280-150-day.png` | `8224c7640623e49be933d1138ab629c7e72ac1aeb27997b455404a3b0d6c6319` |
| A-11 | A-11--1280-150-night | 1280×720 / 150 / night | `pages-r3/A-11/mockup-1280-150-night.png` | `95f6436b77d66b95a061ebe18a0421087d48e8d328d4e6a3d3bb529e00730244` |
| A-11 | A-11--1920-100-day | 1920×1080 / 100 / day | `pages-r3/A-11/mockup-1920-100-day.png` | `bbb6edb8f3937451dc50aa281b587c681869c90fcc74502003cacd017cec3bc1` |
| A-11 | A-11--1920-100-night | 1920×1080 / 100 / night | `pages-r3/A-11/mockup-1920-100-night.png` | `a5bc892c4d2bba1f623cabcb42dd88f7155f3123e86e0f60fff9233154ac8006` |
| A-11 | A-11--1920-125-day | 1920×1080 / 125 / day | `pages-r3/A-11/mockup-1920-125-day.png` | `ad61f89253611985c7c4edbe06b4cae3f3dc508c50f4b0cabec9d1f85c0ea74a` |
| A-11 | A-11--1920-125-night | 1920×1080 / 125 / night | `pages-r3/A-11/mockup-1920-125-night.png` | `a0aa8babf42b306fb2c3336497d0fd3296adbf66116cb29bb12356cd090bca14` |
| A-11 | A-11--1920-150-day | 1920×1080 / 150 / day | `pages-r3/A-11/mockup-1920-150-day.png` | `96e6b97babde7744617e54f7422c2d3ebd39f626647c6f6184f072872d275629` |
| A-11 | A-11--1920-150-night | 1920×1080 / 150 / night | `pages-r3/A-11/mockup-1920-150-night.png` | `c709e87cc0997b8db380df2259b20fe976e222fa62c841c24e57acd2b1ad0fea` |
| STATE-BANKRUPT | STATE-BANKRUPT--1280-100-day | 1280×720 / 100 / day | `pages-r3/STATE-BANKRUPT/mockup.png` | `0e4a546f2da5369805e724e005ed42b7312c0385324dadd3e9fe6bceb6ff91fd` |
| STATE-BANKRUPT | STATE-BANKRUPT--1920-100-day | 1920×1080 / 100 / day | `pages-r3/STATE-BANKRUPT/mockup-1920-100-day.png` | `bbb6edb8f3937451dc50aa281b587c681869c90fcc74502003cacd017cec3bc1` |
| EXP-01 | EXP-01--1280-100-day | 1280×720 / 100 / day | `pages-r3/EXP-01/mockup.png` | `e069b14d696f4f75b53164a96679dbf72889190ef6a71dab16c6436fced8de75` |
| EXP-01 | EXP-01--1920-100-day | 1920×1080 / 100 / day | `pages-r3/EXP-01/mockup-1920-100-day.png` | `fc434d1f105a922f05edcf6f96c23d9b6fef0efb39123ae48d3296a0d3493945` |
| EXP-02 | EXP-02--1280-100-day | 1280×720 / 100 / day | `pages-r3/EXP-02/mockup.png` | `7b8c15e6bd593930261eb9fb14278e2498aa59468ba0fc590a98cb238d6ad318` |
| EXP-02 | EXP-02--1920-100-day | 1920×1080 / 100 / day | `pages-r3/EXP-02/mockup-1920-100-day.png` | `0309a54f289e47a4926601827d5635a57319e2c36448b52c91e24f8b5e4ff050` |
| EXP-04 | EXP-04--1280-100-day | 1280×720 / 100 / day | `pages-r3/EXP-04/mockup.png` | `aff95e0b2d8d2766ef59e0910c7814b29b0d59c55ea1e97f3ecc0ebc0f189726` |
| EXP-04 | EXP-04--1920-100-day | 1920×1080 / 100 / day | `pages-r3/EXP-04/mockup-1920-100-day.png` | `82740d0c845e2907a6a26fbc1f0049ff2bfade77e26a8edd4034415d2eb0a174` |
| LAY-02 | LAY-02--1280-100-day | 1280×720 / 100 / day | `pages-r3/LAY-02/mockup.png` | `9a1424175269fda547617522f60c8fa5f69f98cccdb7b2dac8fbef29e755617b` |
| LAY-02 | LAY-02--1920-100-day | 1920×1080 / 100 / day | `pages-r3/LAY-02/mockup-1920-100-day.png` | `10c57a8c06047ea893771e714c12712f9e8db104c1ac3133f0b3cfaaf60b33e8` |
| TERRAIN-F01 | TERRAIN-F01--1280-100-day | 1280×720 / 100 / day | `pages-r3/TERRAIN-F01/mockup.png` | `550c7c13cdfe438705bb6600343c97f1b681d9b0404602c143a07ec887f89452` |
| TERRAIN-F01 | TERRAIN-F01--1920-100-day | 1920×1080 / 100 / day | `pages-r3/TERRAIN-F01/mockup-1920-100-day.png` | `a4f6491df4e1c8727f82eb0f70b2bbd8111c87c40c85179ab7cf4717f96d862b` |
| TERRAIN-F01 | TERRAIN-F01--1280-100-night | 1280×720 / 100 / night | `pages-r3/TERRAIN-F01/mockup-1280-100-night.png` | `8e4996af5c6ae34ea4b3936766511253ff481dd58f193a1c4e90e1e0a0631490` |
| TERRAIN-F01 | TERRAIN-F01--1920-100-night | 1920×1080 / 100 / night | `pages-r3/TERRAIN-F01/mockup-1920-100-night.png` | `fea06d7abe46250cadcca6d8a2cca442cc0961af675e46db8bfa829f2f09294a` |
| TERRAIN-F05 | TERRAIN-F05--1280-100-day | 1280×720 / 100 / day | `pages-r3/TERRAIN-F05/mockup.png` | `327875e1bcb6e77f8e0cfe616d9c5d6c52d9069ed45fe7b9af5e75cbfc3ef274` |
| TERRAIN-F05 | TERRAIN-F05--1920-100-day | 1920×1080 / 100 / day | `pages-r3/TERRAIN-F05/mockup-1920-100-day.png` | `55046d47c473ac7a67543f13da8e1d503b795ffa26b40c269dae8403fdd82aaa` |
| TERRAIN-F05 | TERRAIN-F05--1280-100-night | 1280×720 / 100 / night | `pages-r3/TERRAIN-F05/mockup-1280-100-night.png` | `48c2abefe5af8a393f24040b1e4740dbaaf5d72faf47644582e8bc7d18a4e0dc` |
| TERRAIN-F05 | TERRAIN-F05--1920-100-night | 1920×1080 / 100 / night | `pages-r3/TERRAIN-F05/mockup-1920-100-night.png` | `cbfab4076d61e4320b8cfc002ac5939c527b740cb63aa3764fc0ea10cf6dde27` |
| TERRAIN-F06 | TERRAIN-F06--1280-100-day | 1280×720 / 100 / day | `pages-r3/TERRAIN-F06/mockup.png` | `a302e913c831b0a36c74ffc80eb0561b4d81e52164f020f1398a92dd16cd4654` |
| TERRAIN-F06 | TERRAIN-F06--1920-100-day | 1920×1080 / 100 / day | `pages-r3/TERRAIN-F06/mockup-1920-100-day.png` | `61c53973dc9cad5c49a15cf7effb0866b3198a5c79dc52f962bdcfa6d423f0d0` |
| TERRAIN-F06 | TERRAIN-F06--1280-100-night | 1280×720 / 100 / night | `pages-r3/TERRAIN-F06/mockup-1280-100-night.png` | `a7458affa20585546cf7efd6c51916f3e26810af134465dd9bfe41c8a23304a9` |
| TERRAIN-F06 | TERRAIN-F06--1920-100-night | 1920×1080 / 100 / night | `pages-r3/TERRAIN-F06/mockup-1920-100-night.png` | `77e1707447177fe9437e62363d061f178b6eb7facfe0223907bf7a100d4696ad` |
| A-06 | A-06--1280-100-day--income1 | 1280×720 / 100 / day | `pages-r3-income/A-06/mockup.png` | `c455392600d4edd249fad7cb79ab74d1b5c3f38e314a39d7876d6d72d3d36354` |
| A-06 | A-06--1280-100-night--income1 | 1280×720 / 100 / night | `pages-r3-income/A-06/mockup-1280-100-night.png` | `81a6f93f966a1bf2037fd6c42f702c99e731656fa5d52aba252ccdbd75e153a2` |
| A-06 | A-06--1280-125-day--income1 | 1280×720 / 125 / day | `pages-r3-income/A-06/mockup-1280-125-day.png` | `3371106cd4bd2f7a1001f5a01b64992eb5f69ec30385f2e1bc1796fc4d026196` |
| A-06 | A-06--1280-125-night--income1 | 1280×720 / 125 / night | `pages-r3-income/A-06/mockup-1280-125-night.png` | `6da1cda4ac70f010a790628ea981690fac49ee3b1e2fb18ba3188571712e0294` |
| A-06 | A-06--1280-150-day--income1 | 1280×720 / 150 / day | `pages-r3-income/A-06/mockup-1280-150-day.png` | `93236231f5ac80c9aa4a9df91645155ac7672b9e72ce36fb3f435f69c72cea9b` |
| A-06 | A-06--1280-150-night--income1 | 1280×720 / 150 / night | `pages-r3-income/A-06/mockup-1280-150-night.png` | `79edabb511540e462e4e83416ac4e62173ce70ec4d6a3b4a0ef2c33433a93678` |
| A-06 | A-06--1920-100-day--income1 | 1920×1080 / 100 / day | `pages-r3-income/A-06/mockup-1920-100-day.png` | `0f24ff2efa7f4c9bbbb84838fa910c56faf1c29aaf80148af6e551ba6aa1b209` |
| A-06 | A-06--1920-100-night--income1 | 1920×1080 / 100 / night | `pages-r3-income/A-06/mockup-1920-100-night.png` | `d725fd8610804e7870dfcfd92b0f82ced9d380aacae6ef7e88e91b9322a52463` |
| A-06 | A-06--1920-125-day--income1 | 1920×1080 / 125 / day | `pages-r3-income/A-06/mockup-1920-125-day.png` | `495f8e81af4583fb796a622450c159e919e5480dfedf2c6f96eecb92142a8bb4` |
| A-06 | A-06--1920-125-night--income1 | 1920×1080 / 125 / night | `pages-r3-income/A-06/mockup-1920-125-night.png` | `8ecffb8e6baba1bd81f827e6afbcb9e3f267964c5ed03e275269529e762ec187` |
| A-06 | A-06--1920-150-day--income1 | 1920×1080 / 150 / day | `pages-r3-income/A-06/mockup-1920-150-day.png` | `9425722bc864b533266d3e494096da7c3f4e8165c3c02c4e0ad50e76e9e0a040` |
| A-06 | A-06--1920-150-night--income1 | 1920×1080 / 150 / night | `pages-r3-income/A-06/mockup-1920-150-night.png` | `110e69ac8079dde311b5ac71f0bbfaa2c2a02f3c1de45379a74331b44874f654` |
| A-INCOME-PENDING | A-INCOME-PENDING--1280-100-day--income1 | 1280×720 / 100 / day | `pages-r3-income/A-INCOME-PENDING/mockup.png` | `9b71dbaef2f078bf21be58c7bf228dcfc90b9475054c605152752f426273611d` |
| A-INCOME-PENDING | A-INCOME-PENDING--1920-100-day--income1 | 1920×1080 / 100 / day | `pages-r3-income/A-INCOME-PENDING/mockup-1920-100-day.png` | `677a2247e2a567727629c1e641b61f1a30218832e7100f93469caf8cca215203` |

## 附录B：来源快照

SHA用于版本追踪，不代表本轮重验其中历史结论。

| 来源绝对路径 | 本次读取SHA256 |
|---|---|
| `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/tasks/UI-IMPL-R3-A3-VISUAL-ACCEPTANCE.md` | `87c1601a169886f053d5fc9a48c5359d430a7ccd8ac7bd4ea19fe935b063209d` |
| `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-visual.md` | `50866416015d398f0802163203769ffc735c144c5810efafe328ec74153b5fc3` |
| `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-visual-continuation.md` | `426016536b6889e3f6e50e1dd1b22cbd26f30a05c19b4eafe9198af725601a1e` |
| `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-visual-continuation-a2.md` | `94fb351fe12cc42ef96746ad22cbdcdd0e278d0a1a12aff414babce19e8fa65e` |
| `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/HANDOFF.md` | `8e3d79e2dd4e2c1fccf2a1ef7ab8e113a6839a1fdc97c95ddadeafb82f172437` |
| `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/_authoring/data.json` | `76a06d5d67ff18e0a9584f2ebdc41877b55a55b61a4bc1f6def0b7067eb596a1` |
| `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/visual-review-manifest.json` | `04ddbeb5f5b0d6011aeec63232ec06dd87bb139f8b97a11511536be17566765c` |
| `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/continuation-a2-progress.json` | `3a19189eaa1decc39f6fac7c489f8c651d6c92a173e30e5564ec2677f1618c30` |
| `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-02_ui_r3_final_cn/screenshots/screenshots.csv` | `8c71cee634f098510a7113b2511f8973105ba3696e101311e13cfe7efe28cc02` |
| `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/r9-design-decisions.md` | `95333140bd5b5f9415c65003ff1b76e2de4a922be3a5b5574b0af8632eebaeb6` |
| `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/r9-design-addendum.md` | `c9f238846572512fe29d655074be938aee6944864587845e26c4f182ef03ceb3` |
| `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/decisions/2026-11-02-r9-f01-copy-and-1280-fields.md` | `6c412cac28e2e3c6d9a915a2d9524414c4ad6d4948d3e5c0aeaea2b482bee475` |
