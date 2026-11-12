# R9d8-b07-20261108-v1 相对 batch-06（R9d8-b06-20261108-v1）的逐条差异

状态：review-candidate，没有批准，不自批。B6 目录原样保留，本批没有写入 B6。复制前 B6 的源文件和 done/report/CHANGES 的 SHA256 记在 `b06-source-hashes.txt`，复制件放在 `b06-copy-baseline/`，可以直接 `diff` 对比。

锁定来源（只读）：`sources/R9d3.md`、`sources/R9d4.md`、`sources/R9d.md`，行号见各条。审查出处：`R/research/2026-11-08-r9d8-batch06-independent-review/summary.md`、`review.json`。决定出处：`R/decisions/2026-11-08-r9g14-followups-offscreen-render.md` §4、§5。

## A. 审查问题 R01–R06

| # | 文件/位置 | B6 | b07 | 依据 |
|---|---|---|---|---|
| A1 R01 几何 | scene.js `dev()`；scene.css `.devcolumns/.devlist/.device-detail` | 两列用固定像素宽 `listW=floor((w−18)·.57)`、`detailW=w−listW−18`，再加 `padding-right:16`，合计等于滚动容器**外宽**（1148/1158）。滚动条槽占 15px 后，scrollWidth 比 clientWidth 大 15，右对齐数值墨迹被裁掉 1.10–1.41px | 两列改为滚动区 client 宽内的 flex 份额（57:43，`min-width:0`），`padding-right:8`。实测 scrollWidth = clientWidth = 1133/1143，`horizontalScrollOverflow=0`，三个右对齐数值没有被部分裁剪 | review.json `new_issues.R9d8-B06-R01`；fix_hint |
| A2 R01 滚动区整行规则 | scene.js `snapScroll()` | 首屏滚动区下沿切在文字行中间（UI150“热量 120（超温）”半截） | 新规则：首屏滚动视口下沿不切文字行。按候选高度渲染后，若下沿穿过某行文字，就把视口高度收到该行顶部，多出的空间并入滚动区与 dock 之间。实测收缩：1280@125 241→215（−26），1280@150 193→169（−24）；1920 不收缩。dock 位置不变 | 新检测器把部分裁剪计为失败（A3）；这是设计取舍，见 report §B1 |
| A3 R01 检测器 | render.mjs `measure()` | 部分被裁剪的行（`inkVisible=false`）只进入裸计数 `inkClippedOrOffscreen`，不算失败 | 每行计算“墨迹 ∩（视口 ∩ 所有裁剪祖先可见区）”：不完全可见但相交 → `inkPartiallyClipped`（**失败**，记录轴向 horizontal/vertical 和溢出量）；完全不相交 → `inkFullyHidden`（报告计数，DEV 另由滚动帧证明可达）。行盒、父容器、advance、交叠四项检查也扩到部分可见的行 | review.json F02 gaps ② |
| A4 R02 | scene.js `layout()` 建筑卡；scene.css `.cardrow1/.cardrow2` | 状态 `span.lock` 单独占第三行 | 第一行：名称 + 弹性空白 + 右端短状态（14/28，色 `#b9b497` 沿 B6）；第二行：金币+数值、占地。删除 `.lock` 规则 | R9d.md:45“‘可规划/未解锁’用第一行右端短状态” |
| A5 R03 | scene.js `footprintLabel()`，用于 LAY 头部、建筑卡、DEV 设备表“占地”列、DEV 详情“占地 …” | 一律取包围盒 `W×H`，G4（L3）显示“2×2” | 格数等于 W×H 时写“W×H”；否则写“形状 · N 格”：L3 → **“L 形 · 3 格”**（G4、R2），T4 → **“T 形 · 4 格”**（C3），其余未知形状兜底“异形 · N 格”（本数据里没有用到） | 用户决定（统筹建议“L 形 · 3 格”）；R2、C3 同样处理 |
| A6 R05 | render.mjs 启动参数 | Playwright 默认 `--hide-scrollbars`，PNG 中没有滚动条 | `chromium.launch({headless:true, ignoreDefaultArgs:['--hide-scrollbars']})`，仍是 headless。滚动条按 scene.css 已有的 `scrollbar-color`（DEV `#7c959e/#172b34`，LAY 列表 `#76939e/#14252d`）绘制。每页对滚动条槽取样拇指和轨道像素，写入 measurements `scrollbarPaint` | review.json R05 |
| A7 R06 分隔线 | scene.js `pending()` | 没有 y621 上分隔线 | 新增 `aside-action-divider` [964,621,303,1]，色 `#3B535C`（沿 `.divider`），像素取样 (1100,621) = (59,83,92) 与期望一致 | R9d3.md:49“上分隔线 y621” |
| A8 R06 收入卡字级 | scene.js `pending()` 收入卡 | 当前收入 12、累计标签 11、0.00 14、状态 12；左右 8 | 卡标题“当前收入”14/24；主数值“—”16/24（600 以 400 显示）；单位“/秒”12/18；“累计收入 · 近60秒”12/18；累计值“0.00”14/21（基础中文）；状态说明 12/18；左右 padding 11。货币图标 16（R9d4.md:104 UI100） | R9d3.md:63（基础 14/21、卡标题 14/600、普通说明 12/18、主数值 16/600）；R9d3.md:64（收入 padding 9/11） |
| A9 R04 + 负对照 | render.mjs `measure()`、`--selftest` | 只测每个 `[data-ink]` 的首个文本节点；负对照 7 种，PASS 不检查 advance 和行数 | 用 TreeWalker 测 `#canvas` 下**全部**非空文本节点（data-ink 与否都测，记录 `dataInk`），平台字体身份也对全部文本节点的父元素取（`data-tx` 标记）。负对照扩到 11 项：新增“部分裁剪-水平”“部分裁剪-纵向滚动区”“非 data-ink 文字溢出父容器”“遮挡”“✓ 字形回退检测”。PASS = 11 项全部为真，其中包括 advance（斜体 fff）和多行**恰好 4 行且拼回原文** | review.json F02 gaps ①、selftest gaps |
| A10 检测器参照容器 | render.mjs `blockParent()` | 从 data-ink 元素的父元素起找第一个非 inline 祖先 | 从文本所在元素起向上，跳过 inline 盒以及“flex/grid 子项且自身没有边框/背景”的盒，停在第一个有视觉边界的容器（button/input/有边框或背景）或非 flex 子项的块。原因：selftest1 实测中，按钮里的 data-ink span 是 flex 子项，被块化后宽度随文字增长，拿它当父容器永远不会报溢出（selftest1 FAIL，见 `runs-selftest1.stdout.txt`；调试脚本 `debug-narrow-button.mjs`） | 本批发现 |
| A11 新增检测 | render.mjs | 无 | 遮挡检查 `occludedText`（墨迹可见中心点 `elementFromPoint` 命中的必须是该文字元素、其祖先或后代）；`horizontalScrollOverflow`；报告项 `inkOutsideParentContentBox`（content box，非门槛）、`canvasDomAdvanceMismatchOver1px`（非门槛）、`notMeasurable.inputPlaceholders`；交叠障碍物（图标、矢量图标、矢量箭头）先裁剪到自身可见区，滚出列表的图标不再参与 | review.json F02 gaps |

## B. 待决项 B1–B7（用户授权按统筹建议执行）

| # | 文件/位置 | b07 处理 | 依据 |
|---|---|---|---|
| B1 DEV 视口对比方案 | scene.js `dev()` 参数 `variant=filterscroll`；render.mjs `--compare` | 新增“筛选行放进滚动区”方案：告警仍固定，筛选行成为滚动内容第一行（下边距 16），滚动区从 y327/360 开始。现方案原样保留。对比渲染 1280/1920 × 125/150 night 共 4 张，另渲染现方案 1920 × 125/150 night 2 张作为并排基准。1920 是本批按同一外框 token 推导的（x 与右边距不变、正文加宽、dock = 状态栏顶 −8 − 按钮高），没有 R9g11 实测几何 | 统筹建议；审查 pending_items |
| B2 占地标注 | 同 A5 | — | 同 A5 |
| B3 ✓ 矢量化 | scene.js `checkIcon()`；scene.css `.legal`、`.chk` | 图例 ✓ 改为 20px 内联 SVG 勾（描边 2.2，色 `#b3e3be` 沿图例字色），后接原文“可规划；应用时核对资金、科技与土地。”；地图合法标记改为 CSS 画的 16px 圆章（底 `#a6e8b1`、边 `#34774b` 沿 B6）+ 14px SVG 勾（色 `#163c27` 沿 B6）。不再有 ✓ 字形：最终 28 页 `nonPingFangRegular=0`。路线卡同样不依赖字形，见 B7 | 统筹建议；审查 pending_items.check_glyph |
| B4 逐座升级 | scene.js `dev()` dock | 按钮文字改为“逐座升级”，禁用（`disabled` + `aria-disabled` + 禁用样式），宽 108/96。真实原因放在同一行、紧挨按钮右侧：锁图标（`icon-lock`）+“科技未解锁：单座一级改良”，次要说明角色 16/24（UI150）、14/20（UI125），色 `#c4b28e`；原因与热修按钮之间留 16px。按钮 `aria-describedby="upgrade-reason"`。详情中的“升级资格”行保持不变 | R9d3.md:55（A-03“升级禁用时用 tooltip/焦点说明真实原因，不强行把‘（不可用）’塞进按钮”）；次要说明字级 R9d4.md:121 |
| B5 热修金额字级 | scene.js `dev()` | 金额从 17/25（UI150）、15/23（UI125）改为关键金额/数值角色 **20/28（UI150）、18/28（UI125）**，等宽数字沿 `.money`；600 仍以 400 显示。热修行高随之改为 28，行顶 37/35。“热修”标签与“/ 10 秒；…”仍为 17/15（B5 info 页 small 变量，**没有锁定出处**，未改，见 report） | R9d4.md:124“关键金额/数值 \| 16/24 \| 18/28 \| 20/28 \| 600，等宽数字” |
| B6 未解锁建筑入草稿 | — | 语义不变（草稿可规划，应用时核对科技）；GEOMETRY.candidate 写入决定出处 | decisions/2026-11-08-r9g14-followups-offscreen-render.md §4 |
| B7 箭头槽 | scene.js `route()` | 统一规则：所有缩放、主界面和草稿路径卡都用 **12px 水平槽 + 矢量箭头**；节点宽 `(W−16−24)/3`；水平箭头 12×10，竖箭头填满锁定的行间隙（草稿 8；主界面 100% 为 20，两端各留 2，箭头长 16）；描边 2，色 `#9fcab8` 沿 B6。100% 主界面卡节点宽 83.67 → 87.67。100% 不再用 18px 文字箭头 | R9d4.md:51、R9d4.md:100、R9d.md:57；理由见 report §B7 |

## C. 渲染器与运行

| # | 变更 |
|---|---|
| C1 | `--compare`（DEV 对比 6 张），`--all`（22 张），默认 3 张；每种模式写 `render-manifest-<mode>.json`，最终 `render-manifest.json` 由 all22 + compare6 合并，合并时逐个重算 PNG hash 与 manifest 比对（0 不一致） |
| C2 | 视口按条件设置（1280×720 或 1920×1080）；scene.js 读 `w` 参数，#canvas 尺寸随之设置 |
| C3 | 总超时 240 → 300 秒；页面默认超时 30 秒不变 |
| C4 | scene.js 在 `document.fonts.ready` 之后才执行 `snapScroll()` 并设 `data-ready`，保证整行规则按真实字体排版计算 |
| C5 | prepare.py：版本 `R9d8-b07-20261108-v1`，`derivedFrom` 指向 b06；inputs.json 除 version/status/derivedFrom 外与 B6 逐键相同（已用 JSON 等值比较验证） |
| C6 | `pslog.sh`：每次 node 前后把 `ps -axo pid,command \| grep -i -E 'chrom\|godot'` 和 headless/playwright/godot 过滤结果追加到 `ps-log.txt` |
| C7 | `diffbox.mjs` 从 B6 原样复制，本批未使用 |

## D. 没有改动的内容

- 字体：仍是 `PingFangSC-Regular` 400、`font-synthesis:none`。600 角色（卡标题、主数值、关键金额、主按钮）都以 400 显示，是现存字体门槛，未关闭。
- 几何候选：LAY150 头 [308,76,616,68] / 地图 [308,152,616,460]；DEV dock [93,624,1158,40] / [98,613,1148,45]；外框 top70/84、nav72/80、foot48/54，全部沿用，仍未批准。DEV 滚动区按 A2 整行规则收缩，是本批新增的可见变化。
- 金额、经济、8 设备演示、待结算语义（—、0.00、等待首次结算）不变；文案只改了“逐座升级（不可用）”→“逐座升级”+ 同行原因（B4，原因文字来自 B6 详情行原文），以及 ✓ 字形改为矢量图标（图例文字其余不变）。
- 不涉及 COVER125/150；没有使用产品截图。
