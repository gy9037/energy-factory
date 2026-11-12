# FT-09 B04 v004 · 第十轮反馈定点修订交接

2026-10-16，Codex PM按美术执行例外制作；本接口未提供可核的精确模型/provider/session，均未知。状态 **review（作者交付）**；不独立自验、不关闭FT-09、不commit/PR/merge。未运行游戏、未改产品/包/规则/存档，旧v003及定版建筑地貌保留。

## 可直接转用户的答复

1. 自动维护已改成**三箭头循环**样式，表示“自动维护开启”，不与“维修中”的扳手混用；其余徽标保持。
2. 建议默认**正常无图标，每座最多一个主状态标**；自动维护设置、维修进度和储能流向在选中/焦点/悬停详情展开。整场暂停只提示一次，避免给每座重复挂暂停标。
3. 密集/缩远时聚合，显示**最严重状态＋建筑数量**；并存状态保留在详情，所有设备仍可追溯。示例同25建筑、10座状态设备，远景变为4个标记（2＋4＋2＋2），没有漏计或重复计数。
4. 充放电仅S1/S2/S3；上下画法已改。推荐**充电↓入库、放电↑出库**，不随建筑旋转；真实库存不变则停。该语义映射与密度阈值是本轮PM建议，供用户看图后确认，未默认为已批准实施。

## 三张重点图与说明（绝对路径）

- 循环标对照：
  `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-16-ft09-b04-state-motion-v004/sheets/B04-auto-maintenance-cycle-compare-day.png`
- 密度四视图：
  `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-16-ft09-b04-state-motion-v004/sheets/B04-density-display-policy-day.png`
- S1/S2/S3上下流向：
  `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-16-ft09-b04-state-motion-v004/sheets/B04-storage-only-up-down-day.png`
- 策略全文：
  `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-16-ft09-b04-state-motion-v004/DISPLAY-STRATEGY.md`

三图均有同名**可编辑、自包含SVG**。包内另保留更新后的状态总览、22类四向、六场组合、分镜与v005最终过目图，共16组展示图（按用户规则只呈白天）。`display-policy.json`为机器可读方案，`INTEGRATION.md`同步绑定/方向/默认显示边界。

## 定点差异与原件保护

共939对SVG/PNG、181组几何配置，与v003资源ID一一对应：

| 变化 | 数量 | 内容 |
|---|---:|---|
| 循环维护图形 | 52对 | 通用昼夜2＋G1–G6四向昼夜48＋G2/G3提案day/r0兼容2 |
| 储能上下流向 | 32对 | 充/放×8帧×昼夜；画布100×44→44×100；只绑定S1/S2/S3 |
| 未改资源 | 855对 | 其余徽标/状态/轮廓/风机/维修等字节相同 |

`checks/diff-v003.json`逐项列差异；作者重算v003原manifest、1969载荷及ZIP，均未变。B01/B02 v004、六场定版源和v005建筑提案均未动。G1仍仅对旧三格源提供兼容，未来一格源重绑定的边界不变；不借状态修订改占格。v005仍提案，不用本轮“其余图标基本没问题”推定建筑定版。

## 作者检查与包完整性

- `checks/author-validation.json`：**19382项0失败**。包括939资源hash/尺寸/适用性、几何/透明缺口/冻件、上下箭头与粒子方向、非S类拒绝流向、四视图聚合唯一ID/无漏无重/最高严重级别/碰撞、25建筑实际占地合法且不重叠。
- 四视图使用相同静态夹具：25座、10座状态设备；近景10/交互10/中倍率10/远景4个标记都覆盖同一10个ID。中倍率没有碰撞则无需强制合并；远景聚合后最高严重标仍保留，完整分类摘要继续显示。
- 八组风机首帧实际2x像素重组仍0差异。14组徽标前景/底板解析对比度检查沿案通过，非引擎画面全量对比度声明。
- `checks/document-check.json`：**994项0失败**；逐项来源/继承版本登记、脚本语法与最终输入身份等。
- 作者实际打开全部16张最终PNG；见`checks/visual-review.md`。放大循环对照改用SVG直接重渲染，避免放大32px位图发糊；原尺寸检查仍保留。作者记录不替代独立验收。
- ZIP CRC通过；**1995/1995成员逐字节核对一致**，1993载荷＋manifest＋SHA256SUMS。

包绝对路径：

`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/deliveries/FT09-B04-state-motion-v004.zip`

- 大小：15,371,309B。
- ZIP SHA256：`6d939cbef5035328dc0451c0b1e23a4b83d6059796ade4ad95c6ed27db3f3468`。
- manifest SHA256：`89c4772e305afb2d9d67b7b615b01ce6e3cca2e5d8809b997de760366758714f`。
- 完整性JSON：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-16-FT09-B04-new-style-v004-integrity.json`。
- 资源清单/来源：批内`asset-list.json`、`resources.json`、`coverage.csv`、`resources.md`；每项指回v003源及其hash，注明是新修订还是原字节继承。

## 策略的验证边界与下一步

显示优先级建议为热损坏→超温→已耗尽→维修中→单机暂停；温度告警不自动停机、热坏手动确认、自动维护不等于正在维修等经营规则不变。正常不挂标，也不将夜间光伏零出力误报为暂停。首轮格宽72/48px分层与64/96px聚合桶、22px主标和滞回均为提案；真实DPI、密集布局、键盘/鼠标展开、可访问性、滚轮抖动和帧耗仍待执行者接入后实际验证。

本轮脚本中的选择/聚合是**静态研究排版与方案检查**，不是产品UI实现，更不是库存/温度/时间运行证据；没有新增经营内容、第三方素材、字体或采购。常态地貌不烘图标，可建/禁建仅建造时显示的已确认规则保持。

下一步：统筹核对差异/完整性与三张重点图后呈用户，确认密度策略及方向映射；正式接入仍由执行者按既定门禁安排，作者不作为本批后续独立验收者。

产品结果：三项反馈均形成可核研究交付。协作结果：定点修订、原件保护、来源/未知/提案分开、完整交付路径与作者检查齐全；没有借反馈自行扩大为玩法改动或产品实施批准。
