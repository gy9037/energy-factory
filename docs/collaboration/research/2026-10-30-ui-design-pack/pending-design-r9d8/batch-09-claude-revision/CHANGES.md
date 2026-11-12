# R9d8-b09-20261109-v1 相对 batch-08（R9d8-b08-20261108-v1）的逐条差异

状态：review-candidate。设计者不自批，也不宣称 32 项几何 FAIL 已解决。

- B8 目录原样保留，本批没有写入 B8。
- 复制前，B8 源文件和全部 `pages/` 文件的 SHA256 记在 `b08-source-hashes.txt`（107 行）。收尾时重新计算并与该文件 diff，结果完全一致（`B8-UNCHANGED`，见 report §5）。
- 源文件副本在 `b08-copy-baseline/`，可直接 `diff -u b08-copy-baseline/scene.js scene.js` 对比。

依据：
- 用户决定：`R/decisions/2026-11-08-r9g14-followups-offscreen-render.md` §8 第 3 条。
- 审查：`R/research/2026-11-08-r9d8-batch08-independent-review/review.json` 中的 `new_issues` R9d8-B08-R01–R04，以及 `notDone_opinions`。
- 锁定规范（只读）：`sources/R9d4.md`、`sources/R9d3.md`、`sources/R9d.md`。

## A. 用户裁定项（决定 §8 第 3 条 / 派单 1–6）

| # | 文件/位置 | b08 | b09 | 依据 |
|---|---|---|---|---|
| 1 状态词 | scene.js `route()` 默认参数（主界面 100% 路径卡，即 PENDING 2 页）；`mainHi()` 中 `route(...,'正常','mainhi')`（ROUTE 4 页） | 主界面节点状态“正常” | 改为“健康”，共 2 处源码改动，影响 6 页、每页 6 个节点。草稿卡 `layout()` 的 `route(...,'齐全')` **不变**。DEV 设备表“已建 / 热损坏”不变（不是路径卡状态词）。LAY 预测卡文案“零级健康估算”是固定文案，不是状态词，不变 | R9d4.md:51“健康、缺少、风险是主界面真实语义；草稿另见§3”；R9d3.md:59（100%）“缺少/健康/风险均来自实际状态”；R9d4.md:110 草稿“节点状态‘齐全’/‘缺少’……不得在草稿中写……‘正常’” |
| 2 1px 坐标约定 | scene.js 新增 `CARD_BORDER=1`、`bb(v)=v−1`；用于 `route()`（三种卡：节点、标题、箭头）、LAY 预测/采购卡（h3 与行）、PENDING 收入/概况卡、mainHi 收入/概况卡、mainHi 右栏标题 x。scene.css 改 `.metric` left/right 8→7，`.draft-first` 8/4→7/3，`.draft-second` 8/35→7/34 | 卡内 CSS 偏移相对 padding box（边框内）。节点宽用外框 W，导致路径节点 padding box 左 8 / 右 6，即外框左 9 / 右 7（V8 R9d8-B08-R02） | **约定：** 卡矩形 [x,y,W,H] 是外框，含 1px 边框。规范中“相对卡顶/卡左”的偏移和内距从外框边量起，边框计入偏移。节点宽公式 `(W−16−24)/3` 中的 W 是外框宽。CSS 值 = 规范值 − 1。实测各缩放路径节点外框左 8 / 右 8（padding box 7 / 7），残差 ≤ 0.016px（1/64px LayoutUnit），见 `inset-evidence.json` | R9d4.md:48“所有行坐标均相对卡顶”；R9d4.md:100“上下余6”；R9d4.md:101/102“底余2”；R9d.md:57“上下padding各5与上下边框各1，合计152”；R9d.md:59“上下padding各1、上下边框各1，合计160”。这些合计只有在外框口径下才闭合，理由见 report §1.2 |
| 3 长名称/大金额样例 | scene.js 新增 `FIXTURE`、`buildCard()`，URL `fixture=long`；render.mjs 新增 `--fixture`（LAY 150 U3 昼/夜，共 2 页）和 `KEY.LAY_FIXTURE`（含 `fixture-card`） | 无 | 样例卡放在选中卡之后，列表只留这两张，避免滚动区切行。名称“样例：超长建筑名称换行测试用高压直流换流站”，金额 12345678901234，占地“L 形 · 3 格”，状态“未解锁”。**这是测试样例，不是产品文案或经济数值** | V8 notDone“add a long-name/large-amount fixture”；R9d.md:45“允许该卡增高/第二行自然换行，不缩字或省略” |
| 4 检测器盲区 R01 | render.mjs `measure()`：新增 `refChain()`、`blockParentB07/NoSkip`（只用于敏感性对照）、`inkVsContainers`、`parentChain` | 参照只有 b08 reference（固定宽子项本身溢出容器时漏报） | b09 规则：参照链 = b08 reference，加上逐级外层容器，直到第一个“非无边界 flex/grid 子项”为止（也就是 b07 停下的位置）。墨迹必须在链上每一个成员之内，所以检查范围是 b08 ∪ b07 的超集，没有放宽任何检查。新增负对照 `fixedItemWiderThanContainer` | review.json R9d8-B08-R01 |
| 5 引用行号 R03 | scene.js:35（原 :30）注释 `:24`→`:15`；mainHi 头注释和 `GEOMETRY.condition.source` 中的 `:22-36`/`:38-52` 改为 :15、:19-20、:32、:36、:40、:50-52 | 错误行号 | 已逐条对照规范原文复核，复核表见 report §1.5。B8 report/CHANGES 是只读的，更正记录在本批 report 中 | review.json R9d8-B08-R03 |
| 6 R04 对照 | render.mjs selftest：新增 `contentSizedFlexItem_overflowContainer`；同一组夹具分别跑 b09/b08/b07/noskip 四种规则，生成 `selftest-rule-sensitivity.json` | `contentSizedFlexItem_noFalsePositive` 在新旧规则下都为 true | 保留该项，并明确标注“只防误报”（expected 中四种规则都为 true）。新增项能区分“跳过内容定宽子项”这一条款是否存在：noskip 规则下为 false，b07/b08/b09 下为 true | review.json R9d8-B08-R04 |

## B. 渲染器、生成与运行

| # | 变更 |
|---|---|
| C1 | render.mjs：`VERSION='R9d8-b09-20261109-v1'`；`measure(opts)` 改为接收 `{keyIds, rule}`，真实页面一律用 `rule:'b09'`；新增 `cardInsets` 测量（卡子元素左右内距，按外框和 padding box 两种口径）、`detectorRule`；`caseId` 增加 `-fixture-long` 后缀；manifest 增加 `fixture2` 模式 |
| C2 | prepare.py：`version` 改为 b09，`derivedFrom` 指向 b08，页面标题改为 b09。inputs.json 除这两个键外与 B8 相同（JSON 等值比较） |
| C3 | build_manifest.py 重写：合并 all22 和 route4+fixture2；从 **B8** 复制沿用的 6 页（B8 原样沿用自 B7），每页写 `carried-from-b08.json`；逐个重算 hash（0 不一致）；生成 `inset-evidence.json` |
| C4 | B8 的 `check-r02-b07rule.mjs` 没有复制。敏感性对照改由 render.mjs `--selftest` 内置的四规则矩阵完成 |
| C5 | `pslog.sh` 原样复制。没有写 /tmp，所有脚本都在 O 内 |

## C. 没有改动的内容

- 字体：`PingFangSC-Regular` 400，`font-synthesis:none`。600 角色仍以 400 显示，属于现存字体门槛。
- DEV 页源码不变。DEV 1280 的 4 张首屏和 12 张滚动帧与 B8 **逐字节相同**；measurements 有变化，因为检测器规则（b09）变了，并新增了 cardInsets 字段。
- 几何候选（LAY 头部/地图、DEV dock/滚动区、外框 token）不变。LAY 的变化只有：卡内子元素整体 −1px，路径节点按外框口径排布。
- 金额、经济、文案语义不变，第 1 项状态词除外。样例卡只出现在 `fixture=long` 页。
- 不涉及 COVER125/150，没有使用产品截图，不改字体 fallback，没有引入字体文件。
- 1920 DEV 字级（R9d4.md:128）、600→400、32 项几何 FAIL、C2-DEV-SHARED-ACTION、C2-OPS-MONEY-VISIBILITY：按派单保留为限制，没有处理。
