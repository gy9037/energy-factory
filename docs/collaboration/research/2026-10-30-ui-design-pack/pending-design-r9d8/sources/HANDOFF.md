# Energy Factory 中文设计交接 — R3-income1

## 1) 基线

- 设计基线：**R3-income1**（R3 中文整包 + 收入补充）；内部门户版本键仍为 `EF-DESIGN-20261031-R3`。
- 产品参考基线：`8dad8678`，完整 SHA `8dad8678f7e833936d4c05a84b4989c86da417b8`，content `1.0.1`。这是设计依据，不声称当前产品工作树仍未前进。
- 产品目录：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`。
- 在线门户：[R3-income1 / A-01](http://127.0.0.1:8795/?revision=R3-income1#page=A-01)；本地入口 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/index.html`。
- 离线文件：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/energy-factory-review-r3.html`（图片内嵌；当前文件大小与导出记录见 `_authoring/standalone-export-r3.json`；英文另见 `english/verification.json`）。
- 页面/资源权威清单：`_authoring/data.json`；155 个设计卡、431 个尺寸/主题变体、893 个资源条目，含历史、替换和未用项，不能把全部条目都当成待接入资源。
- 收入补充四页 `A-01`、`A-05`、`A-06`、`A-INCOME-PENDING` 使用 `pages-r3-income/<ID>/`，共38个变体；其余当前设计使用 `pages-r3/<ID>/`。准确文件名、尺寸、主题和旧实际截图路径以各页 `variants` 为准，禁止误用旧 `pages/` 或 `pages-r2/` 的效果图。
- 数据/排版参考：`_authoring/scene.js`、`revision.js`、`revision3.js` 及同名 CSS；只作为原型和规格参考，不把其中固定演示数值作为产品实现。
- 本交接仅落盘，不代表已向统筹发送、对方已接收或任务已分派。

- 补充版本：**startup-errors1**，六种启动异常设计（pending），不追认用户对新稿已确认。入口 `index.html#page=START-CONTENT`；文件 `pages-startup-errors/<ID>/design.html` 与两尺寸效果图；完整状态/恢复规则 `_authoring/startup-errors.json`。原有收入四页保持原路径与数值。

- 英文补充：**EN-R3-income1-1**，入口 [英文审核](english/index.html#page=A-01)，149个原R3-income1 page ID / 419个相同尺寸、UI缩放、主题变体；文件 `pages-en/<ID>/`，完整对应见 `english/manifest.json`。英文全部pending，审核独立于中文；无产品英文运行截图，未接入、未产品验收。后补6种START-*英文已由 **EN-startup-errors1** 补齐：同ID、1280×720/1920×1080共12图，合计155页/431变体；[英文启动规格](english/startup-errors.html)。英文均pending，未接入。


英文定向修订：**EN-remaining1**，入口 [B及proposal英文审核](english/index.html#page=B-01)、[八页专属规格](english/remaining.html)。修订已有8页/15变体，英文总数仍为155页/431变体，不重复计为新增页；保持原page ID、尺寸、缩放与主题。B-01按中文只交1280×720/100%/day一张，其余七页各交1280×720及1920×1080/100%/day。版本化英文审核ID重新pending，旧审核记录不删除、不继承。离线以本目录的english、pages-en及相关assets/authoring一起保留；中文内嵌大文件仍为先前快照，本次未重打包。


英文最终自检 **EN-final1**：原149页/419变体＋D5六页/12变体＝**155个唯一page ID、431变体**；D7的B-01及7个proposal页为其中8页/15图修订，不重复加总。当前英文交接见 [English HANDOFF](english/HANDOFF.html)，当前核验索引 `english/final-verification.json`。本轮核对同ID/尺寸、完整图片及哈希、最新设计DOM长文本排版、页面/资源链接、coverage和审核JSON下载/复制；逐页加载，抽样目视，不冒称431张全部目视。英文自检交付为review，英文用户审核/产品接入/真实运行/独立验收仍未完成。旧基线verification中的未补START-*记录为历史，现以D5与final索引为准。

## 2) 用户已确认

> “效果图没啥问题了”

用户在本会话随后要求“开始进行交接吧”。据此记录：**当前 R3-income1 中文效果图整体通过，可以作为中文视觉实现基准**。这是整体视觉确认；没有伪造419个变体各自点击确认的记录，也不把它等同于英文排版、生产级地形分层、产品行为、经济/存档契约或最终运行验收通过。

用户已自行抽查 A-01：当前收入1.20/秒、累计12.00可见。收入补充最终轮按用户要求仅做四页数据、文案、38个文件路径、在线HTML和离线内嵌索引的文本核对；没有再次打开/上传38张图。此前R3的52项交互/几何检查、全量机器检查和独立抽样审查保留各自时间与范围，不扩称为补充版全量目视。证据：`_authoring/qa-summary.json`、`independent-review-r3.json`、`income-text-verification.json`。

## 3) 页面清单

优先级沿用门户 P0/P1。`covered` 表示已有页面/状态已有对应设计，不表示产品已按新设计实现；`proposal` 表示新增行为或仅给出方向稿，仍须建立真实消费者和契约。整体视觉确认不自动将 proposal 变成已实现。一个现有页可以覆盖通用状态，同时有局部子状态 not covered；后表明确列出。

| 优先级 | 分类 | 类别 | Page ID |
|---|---|---|---|
| P0 | covered（中/英文设计） | 启动与新档异常 · startup-errors1 / EN-startup-errors1 | `START-CONTENT`、`START-DIRECTORY`、`START-FIRST-SAVE`、`START-NEW-LOCK`、`START-FUTURE`、`START-ALL-INVALID`；均为 pending，非实现通过 |
| P0 | covered | A 主界面 | `A-01`、`A-INCOME-PENDING`、`A-02`、`A-03`、`A-04`、`A-05`、`A-06`、`A-07`、`A-08`、`A-09`、`A-10`、`A-11` |
| P0 | covered | 首次新档与引导 | `T-01`、`T-02`、`T-06`、`T-07`、`T-08` |
| P0 | covered | 系统与帮助 | `SET-AUTO`、`SET-DAY`、`SET-NIGHT` |
| P0 | covered | 状态与异常 | `STATE-BLOCKED`、`STATE-READONLY`、`STATE-HALT`、`STATE-BANKRUPT`、`STATE-OFFLINE`、`STATE-EMPTY`、`STATE-ERROR`、`STATE-STALE-LOCK` |
| P0 | proposal | 本轮重点 | `TERRAIN-F01`、`TERRAIN-F02`、`TERRAIN-F03`、`TERRAIN-F04`、`TERRAIN-F05`、`TERRAIN-F06`、`TERRAIN-FOG`、`TERRAIN-CLEAR` |
| P0 | proposal | 首次新档与引导 | `GUIDE-1`、`GUIDE-2`、`GUIDE-3`、`GUIDE-4`、`GUIDE-5` |
| P0 | proposal | 信息页 | `CONTROL-LOCKED` |
| P0 | proposal | 弹窗与流程 | `LAY-BROKEN` |
| P0 | proposal | A 主界面 | `A-RISK` |
| P1 | covered | 首次新档与引导 | `TUT-01`、`TUT-02`、`TUT-03`、`TUT-04`、`TUT-05`、`TUT-06`、`TUT-07`、`TUT-08`、`T-03`、`T-04`、`T-05` |
| P1 | covered | 信息页 | `REG-LIST`、`REG-DETAIL`、`REG-EMPTY`、`REG-LOCKED`、`OPS-LIST`、`OPS-DETAIL`、`OPS-EMPTY`、`OPS-LOCKED`、`OPS-ALERT`、`RES-LIST`、`RES-DETAIL`、`RES-EMPTY`、`RES-LOCKED`、`RES-ALERT`、`DEV-LIST`、`DEV-DETAIL`、`DEV-EMPTY`、`DEV-LOCKED`、`DEV-ALERT` |
| P1 | covered | 系统与帮助 | `H01`、`H02`、`H03`、`H04`、`H05`、`H06`、`H07`、`H08`、`H09`、`H10`、`H11`、`H12`、`H13`、`H14`、`SYS-NOTICE`、`SYS-NOTICE-EMPTY`、`SYS-PROGRESS`、`SYS-PROGRESS-DONE` |
| P1 | covered | 弹窗与流程 | `EXP-01`、`EXP-02`、`EXP-03`、`EXP-04`、`FLOW-SAVE`、`FLOW-SAVE-FAIL`、`FLOW-RECOVERY`、`FLOW-RECOVERING`、`FLOW-END`、`FLOW-UPGRADE`、`FLOW-REPAIR`、`FLOW-CANCEL-REPAIR`、`FLOW-SELL`、`FLOW-ACTIVATE`、`LAY-01`、`LAY-02`、`LAY-03`、`LAY-04`、`LAY-05`、`LAY-06`、`LAY-07`、`LAY-08`、`LAY-09`、`LAY-10`、`LAY-11` |
| P1 | covered | 建造 | `BUILD-ALL`、`BUILD-GENERATOR`、`BUILD-COOLER`、`BUILD-STORAGE`、`BUILD-CONSUMER`、`BUILD-RESEARCH`、`BUILD-NETWORK`、`BUILD-LOCKED`、`BUILD-PLACE`、`BUILD-INVALID`、`BUILD-MOVE`、`BUILD-HOVER`、`BUILD-REMOTE` |
| P1 | covered | 状态与异常 | `DEVICE-EXPIRED`、`DEVICE-OVERHEAT`、`DEVICE-PAUSED`、`DEVICE-FIELD-PAUSED`、`DEVICE-REPAIRING`、`DEVICE-HEAT-REPAIRING`、`DEVICE-AUTO-MAINT`、`DEVICE-STORAGE-CHARGE`、`DEVICE-STORAGE-DISCHARGE`、`DEVICE-STORAGE-IDLE`、`DEVICE-STORAGE-PENDING`、`DEVICE-NETWORK-CAPACITY`、`DEVICE-NORMAL-REPAIR-READY`、`DEVICE-SELECTION-GONE` |
| P1 | proposal | 信息页 | `REG-ALERT` |
| P1 | proposal | 弹窗与流程 | `FLOW-IMPORT`、`FLOW-EXPORT`、`FLOW-IMPORT-ERROR` |
| P1 | proposal | B 布局 | `B-01` |

`REG-ALERT` 在旧覆盖映射中属于区域告警页，本交接按其最终“多区域中控台”新行为归为 proposal；`TERRAIN-FOG` 仅存档保留、**暂不采用，不进入主方案实现**。设置页本身 covered，语言切换仍是未接入需求。地形覆盖表旧“碎石/灌丛”标题是历史文本，以当前 R3 连贯湖泊/山林/峡谷图片及本交接为准，禁止恢复散石平铺。

| 优先级 | 分类 | 缺口 / 关联 Page ID | 边界 |
|---|---|---|---|
| P1 | not covered | B 其余页面/状态；无独立 page ID | 用户本轮只要求 B 默认方向；不展开。 |
| P1 | not covered | 系统原生文件选择器细节；无独立 page ID | 导入导出无 formal 消费者；本轮只给选择前后流程，不伪造 macOS/Windows 原生截图。 |
| P1 | not covered | 减弱动态 / 窗口模式 / 快捷键配置；无独立 page ID | 当前设置标未接入，本轮禁用说明保留；没有主动新增功能设计。 |
| P0 | covered-assets / review | F01–F06 day/night 精确扩建清除层；`TERRAIN-F01`–`TERRAIN-F06`、`TERRAIN-CLEAR` | terrain-production-v3 已交70层PNG、71掩码、46状态图、2944格映射；技术pass，20图视觉抽样pass，6张白天初始独立复核pass。review；用户视觉批准及产品接入/真实运行未闭合。v1/v2为失败历史，旧整图仅方向参考。 |

本轮从 not covered 移出的三组缺口已拆为上列六个独立 page ID；covered 仅表示设计已有。六页不显示可信地图/余额/收入；恢复动作成功必须依据实际提交、锁与备份结果。归档失败若回滚失败，须显示旧档真实备份位置，不能声称“旧档未动”。现有叶轮/地形等其他缺口不因本补充关闭。

生产规格补充：**terrain-layers1**，见 [可执行分层规格](terrain-layers-spec.html)、[机器可读规格](terrain-layers-spec.json)、[生产manifest模板](terrain-layers/production-manifest.template.json)及[F01清单](terrain-layers/F01-production-checklist.json)。terrain-layers1为历史规格/几何模板快照；现由terrain-production-v3补交连续地貌候选层（v1/v2失败历史保留）。100×75源像素单元与两格外延已用于本批资产，产品消费者回贴和最大pan/fit验收仍待完成。

英文设计覆盖：P0/P1核心主界面与关键状态优先，并已扩展到原R3-income1全部149页/419变体（含帮助、教程、信息页、建造、草稿、弹窗、设备状态和B方向）。这只补齐英文设计，不替代中文产品验收。长文本采用加宽栏、换行、重排网格、正文滚动及固定动作；不缩字/裁字。可直接交开发参考的文案为 `english/strings.en.json`、排版为 `english/layout.en.css`；它们不是产品本地化实现，原型中的DOM替换不允许原样当产品翻译架构。

英文启动异常补充：`START-CONTENT`、`START-DIRECTORY`、`START-FIRST-SAVE`、`START-NEW-LOCK`、`START-FUTURE`、`START-ALL-INVALID` 已从英文 not covered 移为 covered-design / pending。每页 `pages-en/<ID>/design.html`、`mockup.png`、`mockup-1920.png`；完整英文文案与成功/失败/恢复边界为 `english/startup-errors.en.json`，可读规格为 `english/startup-errors.html`。沿中文中性启动壳，不套用供电路径/地图规格。加宽卡片与按钮换行，100/125/150%正文滚动、底部操作固定；接管须明确勾选确认，归档/首存/回滚结果按真实数据分开。验证见 `english/startup-verification.json`；设计交付不构成独立验收。旧中文内嵌离线大文件保留上一版快照，本补充以整个english与pages-en文件夹本地打开，在线主门户coverage已更新。


EN-remaining1 覆盖修订（英文设计covered不等于产品实现）：

| 优先级 | 设计分类 | Page ID | 英文交付/未闭合 |
|---|---|---|---|
| P0 | proposal | `CONTROL-LOCKED`、`A-RISK`、`LAY-BROKEN` | 同ID两尺寸；英文covered-design / pending；解锁、风险来源、草稿应用契约待实现与验收 |
| P1 | proposal | `REG-ALERT`、`FLOW-IMPORT`、`FLOW-EXPORT`、`FLOW-IMPORT-ERROR` | 同ID两尺寸；英文covered-design / pending；中控台与文件操作未接入 |
| P1 | 方向proposal | `B-01` | 中文同规格一张；底栏与三卡完整，其他B状态仍not covered |

专属规格明示合成场景而非运行证据：B-01/A-RISK为无结算记录（当前—、累计0）；REG-ALERT为两区域独立示例；LAY-BROKEN为断链预测24发电/0售电/0收入。导入错误只承诺“验证拒绝、替换前未动现有进度”，不能套用于写入/回滚失败。原生文件选择器、英文产品运行与B其他状态的not covered边界不变。15张本轮检查见 `english/remaining-layout-qa.json` 和 `english/remaining-verification.json`；原419张旧检查为历史快照，不替代本次修订检查。

## 4) 资源就绪

**可立即交给开发的文件和规格**（可交付不等于已完成产品接入）：

- F01白天连续地貌：`assets/revision-r3/F01-landscape.png`；工程后图：`assets/revision-r3/F01-cleared.png`；对应 `TERRAIN-F01`、`TERRAIN-CLEAR` 和主界面。两张整图及F01白天工程演示可供开发搭场景、校准表现。它们不是已经精确配准、可逐格清除的生产分层；开发不可直接从整图猜碰撞或删地规则。
- 46类UI资产：`assets/UI组件/`；正式源 `product/energy-factory-art-p2-r2/assets/formal/ui-remainder-v1/`。包含 icon/button/panel/notice；逐项按清单用途、尺寸、source与replacement取用，chevron等未用项不强行接入。
- 22类建筑昼夜菜单图标：`assets/建筑菜单/`（44条目），源 `assets/formal/art-v005/menu-b/`；现有32/48/64尺寸衍生见 `assets/菜单尺寸衍生/`，只取清单实际存在尺寸，不声称每种尺寸均齐。金币图标沿用 `D.icons["icon-coins"]`。
- 建筑场景和B04状态/徽章：`assets/建筑场景/`、`assets/B04状态/`；按 `_authoring/data.json` 的 `sprites`、`menus`、`icons` 及资产 `source` 映射给开发。场地图、场地缩略图与既有正式资源亦保留来源；旧版图不自动成为R3有效视觉。
- R3共13张新地貌文件（六地图昼夜整图＋F01白天工程后图）已在 `assets/revision-r3/`；生成来源见 `_authoring/generation-r3.json`。F02–F06及夜晚整图可交作已确认方向参考，不能冒称精确扩建分层就绪。

- EN-remaining1的八页英文图：`pages-en/<ID>/`；专属文案/数据与边界 `english/remaining-spec.json`，可读卡 `english/remaining.html`，排版参考 `english/remaining.css`、`remaining.js`及 `_authoring/scene-remaining-en.html`。长文重排、不缩字裁字；仅作设计参考，不将原型DOM改写当成产品本地化实现。

**C-03 风机降塔补充 · G1-lower-v1（设计资产 review / 未接入）**：用户已决定降低风机塔高；具体新造型待审。交付 [前后对比](g1-lower-v1/index.html)、[美术交接](g1-lower-v1/HANDOFF.html)、[56项资源映射](g1-lower-v1/manifest.json)、[验证](g1-lower-v1/verification.json)。包含day/night×四朝向的完整SVG 8份、rotorless塔身8份、hover/selected单格框16份及配套转子24帧。塔身98→31源单位，机舱/叶片45%；底座、地影、机箱及G1_BASE不动，逻辑仍1×1。实现必须同步转子中心至(62,190)/(162,115)，45%已烘焙进SVG不能再缩一次。旧r90/r270 overlay画布为171高，新单格框需要188高；不可拉伸回171，也不可与产品原生单格框重复叠加。新版位于research独立目录，没有覆盖产品资产。历史S5a几何下1280×720/UI100/地图75的全帧塔顶净空6.16px；UI125/150视口问题未闭合，不得靠美术交付关闭产品C-03。10张截图均为设计投影，不是新产品运行证据。

**terrain-production-v1 正式版地貌生产候选（资产交付 / review，未接产品）**： **视觉自检 needs-fix，正式美术未闭合**：狭长地块重复/比例、河岸融合及F05海侧林带承托需返工；技术通过不能替代此门槛。见[逐图审核门户](terrain-production-v1/index.html)、[美术交接](terrain-production-v1/HANDOFF.html)、[完整资产清单](terrain-production-v1/manifest.json)、[96项验收清单](terrain-production-v1/acceptance-checklist.json)、[技术验证](terrain-production-v1/verification.json)与[视觉记录](terrain-production-v1/visual-review.json)。6图×昼夜70个PNG消费层、71个二值/逐格ID/单格掩码、46张合法状态合成图、14份绘画源素材；每图独立清理地面、永久外围/内部、17扩建包对应障碍。公共原点(200,150)、单格100×75，2944格逐项校对；白天/夜晚alpha相同，34次清除转换无包外像素变化。映射依据固定fields.json SHA，不按整图猜碰撞或删地。源SVG、objects.json、mapping.json和CSV可交开发核对；旧R3整图/失败实验不列为可消费资产。新布置为生产适配，不冒称旧中文效果图批准涵盖本次全部美术；视觉和产品待验边界以交接为准。

**terrain-production-v3 当前候选（review）**：已完成边缘返工及内部检查；统一连续地面，移除矩形底色拼接、等距树串和硬切树冠，F05海侧林带有连续陆地承托。70层/71掩码/46状态/23源稿，210项资产。技术pass；20张最终缩略图自检pass，非参与制作的设计复核者另看六张白天初始均pass。用户视觉批准=false、产品接入=false；产品真实矩阵未执行。**基础层契约：base-cleared是RGBA，需与永久内外层共同绘制成为完整不透明地面；购买只删独立障碍层。** 在线 [v3单图门户](http://127.0.0.1:8795/terrain-production-v3/)；离线完整目录 `terrain-production-v3/index.html`；[交接](terrain-production-v3/HANDOFF.html)、[资产清单](terrain-production-v3/manifest.json)、[90项验收表](terrain-production-v3/acceptance-checklist.json)、[验证](terrain-production-v3/verification.json)。原 R3 中文单文件离线包保持历史 UI 快照，不含本批地貌。

**terrain-production-v2 历史失败候选（已由 v3 替代）**：替代v1作为本轮待审候选；v1的needs-fix记录保留为历史，未回写为通过。23个地域整幅重画替代小山簇/林簇平铺，统一笔触与尺度，补河岸浅水/沙土融合和F05海侧林带连续陆地承托；修复源稿暗底边缘细线，保留暗色植被。交付70昼夜PNG消费层、71掩码、46状态图、23区域源稿、3地面材质（213项）、70源SVG及2944格映射。71掩码和6份mapping与v1逐字节相同，34次静态扩建转换无包外变化；技术pass，逐图抽样needs-fix（包边界规则色带、窄林缘比例及临河阶梯衔接仍未闭合），**仍为review，用户视觉批准=false、独立审查=false、productIntegrated=false、productionReady=false**。见[新版门户及v1对照](terrain-production-v2/index.html)、[美术交接](terrain-production-v2/HANDOFF.html)、[资产清单](terrain-production-v2/manifest.json)、[96项验收表](terrain-production-v2/acceptance-checklist.json)、[像素验证](terrain-production-v2/verification.json)、[视觉证据](terrain-production-v2/visual-review.json)。消费按manifest取层，旧整图/技术guide/实验不供猜碰撞或删地；真实产品矩阵、购买失败/重入、外围镜头、建筑遮挡和性能仍待验。

**尚未完成 / 不得当作现成产品交付**：

- F01–F06昼夜生产层已由terrain-production-v3交付返工候选；尚未完成用户视觉批准、产品接入及真实工程清除/失败/重入/镜头验收。永久外围及内部~／^／t不能被扩建删除；F01/F02初始8×8，F03/F04为8×6、F05为10×8、F06为10×10，均按fields.json。设计done不关闭这些验收门槛。
- 原R3-income1英文149页/419变体与启动异常六页/12变体均已交设计稿（合计155页/431变体）；英文产品接入、真实运行及用户英文审核仍未完成。
- 启动异常六种独立中文设计已在 startup-errors1 补齐（第3块）；英文版已由EN-startup-errors1补齐；产品UI接入、真实恢复行为及实际运行截图仍未完成，不能按设计 covered 声称产品已完成。
- B除默认方向外的页面、系统原生文件选择器细节，以及减弱动态/窗口模式/快捷键配置稿。
- R2散石障碍已被驳回，`assets/revision-r2/` 不得接入；暗雾仅留备选；`旧版及地形`、`替换菜单` 等历史资源须核对usage/replacement，不得批量覆盖当前资产。

## 5) 实现顺序建议与验收标准

由统筹根据依赖拆分任务并明确主要执行者；本文件仅给顺序建议，没有代替统筹分派。

| 顺序 / 类别 | 建议范围 | 必须满足的验收标准 |
|---|---|---|
| 1. 基础外壳、主题与收入（P0） | A主界面、SET-AUTO/DAY/NIGHT、四页收入补充 | 采用当前A布局；主题默认跟经营时间，读取不到时白天，禁止电脑凌晨决定新档夜景。金币图标+数字，无C后缀；中文六功能节点有连续箭头，红色缺失/停机、橙色风险并配文字。正常收入不能一直待结算。 |
| 2. 新档引导与异常（P0） | T-01/02/06/07/08、GUIDE-1–5、STATE-*；采用 startup-errors1 六种启动前设计 | 引导指向真实建筑选择区和合法落点，不在地图伪造独立选择图标；完成条件绑定真实操作/结算。可跳过、复看；不被离线结果遮挡。readonly禁止写操作，halt正确暂停；blocked新开一局保留旧档。涉及备份/接管的行为须按现有契约核对，缺契约单独明确后再做，不猜存档策略。 |
| 3. 场地与建造 | F01白天代表接入→回贴检查→其余地图/昼夜分层；BUILD-*、EXP-* | 连贯湖岸/森林/山峰等，不铺散石；边缘自然延伸，无纯色填边/调试框。扩建只清除已购包内可移除层，保留永久地形。G1逻辑1×1，选框围底座；选中建筑高亮，其他建筑淡化；默认隐藏圆点。建造显示真实完整占地合法的✓，不能把占用或未购格标为可建。 |
| 4. 信息、草稿、系统与流程（P1为主） | REG/OPS/RES/DEV、LAY-*、H01–H14、SYS-*、FLOW-* | 区域卡呈现地图特征；空/锁/告警原因可理解。中控台须至少两区域启用且各自完整供电。通知显示真实事件、可折叠、区分已读未读。草稿建筑列表/常驻✓/链路/采购差额/预计发电售电收入同屏，预测与已结算收入明确分开，新增/撤销及时更新。导入导出是proposal，不借UI任务改存档格式。 |
| 5. 英文、B方向及最终逐页复核 | 英文设计已交，待中英文产品逐页接入验收；B只按现有B-01方向，扩展页面另补设计 | 语言切换不改数值、存档或经营时间；英文长文本重新排版核对，不能依赖缩小字体/裁字。B未覆盖页不得由实现者猜。各类实际运行截图由设计按page ID逐页复核，用户只看最终候选。 |

**共同验收矩阵**：1280×720、1920×1080 × UI 100%/125%/150% × day/night。每个已实现页面/状态均核对相应组合；设计尚无某组合图时先补规格/图，不把已有419图数量等同于全交叉覆盖。主操作、收入与路径可读且无重叠/裁切；允许滚动的长列表要有明确滚动/焦点，关键动作可达。F01初始8×8及设备保持可见（其他地图按实际initial_rect），外围景观可随比例裁切；检查键盘、焦点、取消/返回和空/错误状态。实际截图要记录产品SHA、窗口、缩放、主题、存档/场景身份，不能用demo冒充新档。

**收入与预测数据契约**：当前收入取最近一个已保存的结算秒 `latest_step.income_uC`；累计为本场 `window60.totals.income_uC`，换算µC后显示金币数值，界面标“累计收入·近60秒”。它是售电毛收入，不是钱包余额、净利润或全档累计；不足60秒注明已记录长度，数据缺失不可伪装成已验证的0。A-01设计例：健康零级风机24电量/秒×早高峰0.050，10秒得到当前1.20、累计12.00、余额992；A-05新档0/0，A-06自始断链0/0，A-INCOME-PENDING无记录时当前“—”、累计0。断链不会抹除窗口内已有收入。示例是设计快照，不是新增经济规则。草稿估计要区分售电、科研用电、弃电，并显示时段/价格/健康假设；开发须绑定真实模型，禁止硬编码这些示例值。

**范围与交付门槛**：本轮实现建议保持经济算法、content数值、占地合同、存档格式与迁移规则不变。不得用改经济或存档掩盖界面问题。确有新增行为契约依赖时由统筹独立拆出，不作为已授权UI改动隐含实施。每类提交实际截图、数据来源与必要回归证据；设计复核后再做产品验收，不以HTML效果图确认代替运行验收。

## 6) 产品改动声明

**本设计负责人未修改产品代码、内容、经济或存档；未发测试包，未 commit / PR / push / merge。** 原始交接轮仅写本 `HANDOFF.md` 并更新 `tasks/UI-DESIGN-PACK-20261030.json` 的 `handoff` 字段；未继续查协调会话/orchestration，未发送交接消息或分派实现，未重新打开或上传效果图。

本轮 EN-startup-errors1 仅补英文设计页、效果图、HTML规格、门户/coverage及交接/任务记录；未改产品，未执行文件锁或保存操作，未 commit / PR。

本轮 EN-remaining1 仅修改八页英文设计、排版和规格、英文/主门户coverage、交接与设计验证记录；未改产品代码、内容、经济或存档，未运行产品，未发测试包、未 commit / PR，未声称英文接入。

本轮 EN-final1 仅更新英文最终自检、coverage分类/边界、审核导出元数据、英文交接及任务记录；未修改产品代码/内容/经济/存档，未运行产品，未声称英文接入。

本轮 G1-lower-v1 仅新增研究目录美术资产、设计投影截图、HTML规格与验证，并更新设计交接/任务记录；未改产品代码或原资产、内容、经济、存档，未运行产品，未 commit / PR。design-g1-lower.done仅标识设计交付完成，产品接入与真实运行验收未完成。

本轮 terrain-production-v1 仅写研究目录的生产候选资产、HTML/JSON清单、验收记录与任务交接；未修改产品代码、产品原资产、内容、经济、存档，未运行产品，无commit/PR。共享工作区观察到build_menu.gd、field_view.gd、layout_dialog.gd另有变化，未由本任务写入或回退；fields.json SHA一致。设计文件交付与独立审查、用户视觉批准和产品运行验收分开记录。

本轮 terrain-production-v2 仅写研究目录的新版本美术、原生SVG合成与验证脚本、HTML/JSON清单、门户和任务交接；未改产品代码或原资产、内容、经济、存档，未运行产品，无commit/PR。快照观察到产品src/formal/ui/field_view.gd有并发变化，本任务未写入或回退；fields.json SHA一致；design-terrain-production-v2.done仅标记本轮v2候选交付结束、返工项未闭合，仍review，不等于用户视觉批准或产品验收。

本轮 v3 只写研究设计资产与任务交接；未改产品代码、经济、内容、存档，149个src/content文件快照无变化；未运行产品，无commit/PR。v3 done只标记自检完成的设计交付，不表示用户批准或产品已可测试。
