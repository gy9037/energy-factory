# R9d8-b08-20261108-v1 相对 batch-07（R9d8-b07-20261108-v1）的逐条差异

状态：review-candidate。设计者不自批，也不宣称 32 项几何 FAIL 已解决。B7 目录原样保留，本批没有写入 B7。复制前 B7 源文件和沿用页面文件的 SHA256 记在 `b07-source-hashes.txt`；源文件副本在 `b07-copy-baseline/`，可以直接 `diff -u b07-copy-baseline/scene.js scene.js` 对比。

依据：
- 用户决定：`R/decisions/2026-11-08-r9g14-followups-offscreen-render.md` §7(b) 第 1–8 项。
- 审查问题：`R/research/2026-11-08-r9d8-batch07-independent-review/review.json` 中的 `new_issues` R9d8-B07-R02 至 R05。
- 锁定规范（只读）：`sources/R9d4.md`、`sources/R9d3.md`、`sources/R9d.md`，行号见各条。

## A. 用户裁定项（决定 §7(b)）

| # | 文件/位置 | b07 | b08 | 依据 |
|---|---|---|---|---|
| 1 DEV 视口 | 无源码改动；`pages/DEV-ALERT-FILTERSCROLL-*`（4 页）和 `pages/DEV-ALERT-1920-*`（2 页） | FILTERSCROLL 是待选方案 | 保留现方案（筛选行在滚动区外）。B7 的 compare6 共 6 页原样复制，没有重渲染。每页目录里加了 `carried-from-b07.json`，写明来源路径、PNG/measurements hash 和 b07 输入 hash。复制后逐个比对 hash，与 B7 一致（`b07-source-hashes.txt`） | §7(b)1 |
| 2 箭头槽 | scene.js `route()` | 12 槽 + 矢量箭头 | 规则不变，只把三种卡（草稿、主界面 100%、主界面 125/150）的参数整理成同一个表，供第 7 项复用。LAY 16 页与 B7 的 PNG 逐字节相同 | §7(b)2；偏离说明见 report §1.2 |
| 3 热修标签与余文 | scene.js `dev()` 告警行 `dev-repair-label`、`dev-repair-rest` | `small` 变量：UI150 17px、UI125 15px，行高 28 | 正文/数据标签角色：**UI150 18/28，UI125 16/24**（新增变量 `bodyFs/bodyLh`）。只改这两处；筛选按钮和详情段落仍用 `small` | R9d4.md:120 “正文/数据标签 \| 14/21 \| 16/24 \| 18/28 \| 400” |
| 4 收入卡“0.00” | scene.js `pending()` 收入卡第二行 | 基础中文 14/21；行框 top34/h21；状态行 top58 | 关键金额/数值角色，UI100 列 **16/24**。行框改为 top34/h24，状态行移到 top60/h20，卡高仍是 88。600 字重仍以 400 显示 | R9d4.md:124 “关键金额/数值 \| 16/24 \| 18/28 \| 20/28 \| 600，等宽数字”。本页是 1280/UI100，取 UI100 列 |
| 5 整行规则 | 无源码改动 | 规则如 B7 | 规则保留。只更正 report 中的说法，见 report §1.5 | §7(b)5；V7 R9d8-B07-R01 |
| 6 B4 分组间距 | scene.js `dev()` dock | 字面量：按钮→原因 6（`bx-=2`）、原因→热修 16 | 改成命名常量 `DOCK_GAP=8`、`REASON_GAP=6`、`GROUP_GAP=16`，几何不变，并写入 `GEOMETRY.candidate.upgrade.spacing`。取值理由见 report §1.6 | R9d3.md:53、R9d4.md:42（间距 6）；R9d4.md:41/44（间距 8）；R9d4.md:32（12） |
| 7 主界面路径卡 125/150 | scene.js 新增 `mainHi()`，`route()` 新增 `mode='mainhi'`；`chrome('mainhi')` 状态栏 32；scene.css 新增 `.tools.hi`、`.toolinfo`、`button.tight`、`.aside-title.hi`；render.mjs 新增 `--route`（`page=MAIN`，4 例） | 无此页 | A-01 主界面，1280 × UI125/150 × day/night，共 4 页（`pages/A-01-ROUTE-1280-*`）。证据对象只是路径卡，位置 [954,266,316,176] / [946,266,324,176]。卡内参数：标题 y8/h28；上排 y40/h56，下排 y108/h56；竖槽 y96/h12；名称 18/20、状态 14/16，各占 28 行框；节点宽 (W−40)/3 = 92 / 94.67；水平槽 12。外壳和其余卡只作上下文，详见 report §1.7 | R9d4.md:22-36（外壳、右栏）、:38-52（卡位与行框）、:51（路径） |
| 8 1920 DEV 字级 | 无改动 | 1920 页沿用 1280 字级 | 不处理，在 report 和 done.json 中作为限制保留 | §7(b)8；R9d4.md:128 |

## B. V7 低级问题

| # | 文件/位置 | b07 | b08 | 依据 |
|---|---|---|---|---|
| R02 | render.mjs `blockParent()`，新增 `contentSized()` | 无边框/背景的 flex/grid 子项一律跳过 | **改实现，同时补负对照。** 这类子项只有在“内容定宽”时才跳过：content-box 宽度与自身内容范围宽度相差不超过 1px。固定宽、被拉伸或被压缩的子项保留为参照容器。selftest 新增两项：`fixedFlexItem_overflow`（固定宽 60px 的 flex 子项内放超宽文字，必须报出）和 `contentSizedFlexItem_noFalsePositive`（内容定宽子项不得误报），两项都为 true。另用 B7 旧规则跑同一组夹具（`check-r02-b07rule.mjs` → `selftest-r02-b07rule-sensitivity.json`），`fixedFlexItem_overflow=false`，说明旧规则确实会漏报，新负对照能区分新旧规则 | review.json R9d8-B07-R02 |
| R03 | render.mjs `isNoise()`；manifest `knownNoise` | console 报错计入 `errors`（每页 1 条），既不报告也不进门槛 | 匹配 “Unsafe attempt to load URL file:… unique security origins” 的条目移到 `knownNoise`（measurements 中有 `errorsAll`、`knownNoise`、`errors` 三份）。`errors` 只剩非噪声条目，最终 26 页都是 0；`knownNoise` 每页 1 条。仍不进门槛，已写入 report 的已知噪声 | review.json R9d8-B07-R03 |
| R04 | scene.css `.cardrow1/.cardrow2/.buildcard` | 两行都 `white-space:nowrap`，`height:28px`；卡 `height:96px` | **改为允许换行。** 行改为 `min-height:28px`。第一行名称可以在行内折行（`min-width:0; overflow-wrap:anywhere`），右端状态 `flex:none` 且不折行。第二行 `flex-wrap:wrap`，金额组和占地放不下时换到新行（金额组自身仍不拆开）。卡改为 `min-height:96px`，内容多时卡增高，不缩字、不省略。现有数据下 LAY 16 页 PNG 与 B7 逐字节相同 | R9d.md:45 “允许该卡增高/第二行自然换行，不缩字或省略”；review.json R9d8-B07-R04 |
| R05 | render.mjs 遮挡检查、DEV 帧可达 | 遮挡取样点 = 墨迹 ∩ 视口的中心；帧可达只看 `[data-ink]` 元素盒 | **两项都补了。** 遮挡取样点改为墨迹真正可见部分（墨迹 ∩ 视口 ∩ 所有裁剪祖先，新字段 `visInk`）的中心。帧可达改为滚动区内**全部**非空文本节点，按每个文本节点的逐行 range 矩形判断是否完全在滚动区 client 框内（`scrollEvidence.method`）。残余限制见 report §2 R05 | review.json R9d8-B07-R05 |

## C. 渲染器、生成与运行

| # | 变更 |
|---|---|
| C1 | render.mjs：`VERSION='R9d8-b08-20261108-v1'`；新增 `--route` 模式和 `KEY.MAIN`；manifest 的 mode 名增加 `route4` |
| C2 | prepare.py：`version` 改为 b08，`derivedFrom` 改为指向 b07，页面标题改为 b08。inputs.json 除 `version`、`derivedFrom` 外与 B7 逐键相等（JSON 等值比较） |
| C3 | 新增 `build_manifest.py`：合并 all22 和 route4，加入沿用的 6 页，生成 `render-manifest.json`，并逐个重算 PNG、measurements 和滚动帧的 hash（0 不一致） |
| C4 | 新增 `check-r02-b07rule.mjs`：临时敏感性检查脚本，放在 O 内，是 render.mjs 换回 B7 blockParent 规则后的副本，只写 `selftest-r02-b07rule-sensitivity.json` |
| C5 | `pslog.sh` 原样复制。本批没有写 /tmp，所有临时脚本都在 O 内 |
| C6 | B7 的 `diffbox.mjs`、`debug-narrow-button.mjs` 没有复制，本批用不到 |

## D. 没有改动的内容

- 字体：仍为 `PingFangSC-Regular` 400、`font-synthesis:none`。600 角色都以 400 显示，属于现存字体门槛，未关闭。
- 几何候选：LAY 头部/地图、DEV dock/滚动区、外框 token 都与 B7 相同。DEV 页的 PNG 变化只来自热修行的字号；PENDING 页的 PNG 变化只来自“0.00”行。
- 金额、经济、8 设备演示、待结算语义（—、0.00、等待首次结算）都不变。没有改动任何文案。新页面的文案全部取自 B7 已有页面（A-INCOME-PENDING、chrome、路径卡）。
- 不涉及 COVER125/150，没有使用产品截图。
