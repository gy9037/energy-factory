# R9d8 batch-07 修订轮报告（R9d8-b07-20261108-v1）

状态：**review-candidate**。设计者不自批，也不宣称 32 项几何 FAIL 已解决。本轮针对独立审查（session 09808f8d，结论 revise）的 R01–R06，并按用户授权落实待决项 B1–B7。下一步应由未参与设计的审查者复核，再由统筹做限定复核；在此之前不能交给产品接入。

- 角色：R9d8 修订轮设计执行者，接续 batch-06 设计会话 b9ed9c06。不是产品实现者、独立审查者或统筹。session 以 `launch.json` 的 `session_requested`（c27b5afc-28f2-4bfe-a18b-4cb58422749f）为准，本文不自报模型名。
- 回执：`acceptance.json`，接受时间 2026-11-08T09:47:18Z。
- 运行环境：只用 Playwright headless Chromium（`chromium.launch({headless:true, ignoreDefaultArgs:['--hide-scrollbars']})`），浏览器 153.0.8010.12，deviceScaleFactor 1。没有可见浏览器，没有 Godot/游戏，没有 GUI 操作，没有联网或 npm install，没有 git，没有杀进程。每次 node 前后的进程记录见 `ps-log.txt`（另有一次 final-check）。chrom 列表里只有用户自己的 Google Chrome、ChatGPT for Chrome 扩展宿主和 WPS 进程。本批的 headless Chromium（chrome-headless-shell / ms-playwright）在任何快照中都没有残留：在 ps-log 中搜索 `headless_shell|headless-shell|ms-playwright`，命中 0 次。**如实说明**：headless/godot 过滤结果中出现过若干 `Godot --headless` 进程（pid 24701、26345、27967、28724、44201，路径 `product/energy-factory-art-p2-r2/.tools/godot-macos`，工作目录 `/tmp/r9g14b3-scratch` 等）。它们不是本会话启动的，**推断**属于同时进行的 R9g14 第三批执行任务。我没有启动、也没有触碰或终止这些进程。
- 写入范围：本目录。**例外，如实报告**：调试一次检测器时，我把一个 1KB 的调试脚本写到了 `/tmp/dbg-b07.mjs`（O 以外）。它只读 O/scene.css、启动 headless 页面，不写任何文件。我没有删除它，副本已放到 `debug-narrow-button.mjs`。除此之外 O 以外没有写入；B6 未改（复制前 hash 见 `b06-source-hashes.txt`）。

标记：**[已验证]** 有本批文件、测量或 PNG 直接支撑；**[推断]** 由已验证事实推理，没有独立实测；**[待审]** 需要审查者、PM 或用户裁定。

---

## 1. 交付物

| 类 | 路径（相对本目录） |
|---|---|
| 设计源 | `scene.html`（prepare.py 生成）、`scene.js`、`scene.css`、`inputs.json`、`prepare.py`、`render.mjs` |
| 差异 | `CHANGES.md`；B6 基线副本 `b06-copy-baseline/`；`b06-source-hashes.txt` |
| 最终 28 张 | `pages/<id>/mockup.png` + `measurements.json`；DEV 另有 `scroll-<k>-top<y>.png` |
| manifest | `render-manifest.json`（all22 + compare6 合并，含输入 hash、PNG hash、浏览器版本、逐页字体身份）、`render-manifest-all22.json`、`render-manifest-compare6.json`、`render-manifest-default3.json` |
| 历史轮次 | `runs/run1-default3/`、`runs/run2-all22/`、`runs/run3-compare6/`、`runs-*.stdout/stderr.txt` |
| 负对照 | `selftest-negative-controls.json`（PASS，11/11） |
| 进程记录 | `ps-log.txt`、`pslog.sh` |

---

## 2. R01–R06

### R01 DEV 详情右列墨迹被裁 1.1–1.4px —— 已修几何 + 已改检测器

- **[已验证] 几何。** 原因是 B6 两列用固定像素宽，合计等于滚动容器外宽，滚动条槽的 15px 被挤出。现在两列改成 client 宽内的 flex 份额（CHANGES A1）。实测：
  - UI150：scrollWidth 1133 = clientWidth 1133；UI125：1143 = 1143（`pages/DEV-ALERT-1280-*-night/measurements.json` 的 `scrolls`）。
  - `horizontalScrollOverflow` 在 8 张 DEV 页都为 0。
  - “等级 0”“0 秒”“科技未解锁：单座一级改良”的 `clipOverflow.right` 都是 0。其中后两者在首屏位于下方，属于完全隐藏，在滚动帧中完整可见；帧可达检查本批已加入横向条件。
- **[已验证] 检测器。** 部分被裁剪的行现在计为失败 `inkPartiallyClipped`（含轴向），完全隐藏的行单列 `inkFullyHidden`（CHANGES A3）。负对照中“部分裁剪-水平”和“部分裁剪-纵向滚动区”两项都被报出。
- **[已验证] 新增的整行规则（设计取舍）。** 检测器变严以后，B6 首屏滚动区下沿切在文字中间（UI150“热量 120（超温）”半截），会被判为失败。本批的处理是：首屏滚动视口下沿不切文字行，按真实排版把视口高度收到被切那一行的顶部（CHANGES A2）。代价如下：

  | 条件 | B6 滚动区 | b07 滚动区 | 收缩 |
  |---|---|---|---|
  | 1280@125 | [93,375,1158,241] | [93,375,1158,215] | −26 |
  | 1280@150 | [98,412,1148,193] | [98,412,1148,169] | −24 |

  首屏内容与 B6 实际“完整可见”的内容相同：被收掉的正是原来半截显示的那一行。dock 位置不变，空出的高度留在滚动区与 dock 之间（PNG 中可见 32/34px 间隙）。**[待审]** 另一种做法是保留原高度，让半截行充当“下面还有”的提示，但那样新检测器会报失败。现在“还有内容”的提示由滚动条承担（R05）。

### R02 LAY 建筑卡状态放第一行右端 —— 已修 [已验证]

第一行改为“名称 …… 未解锁/可规划”，第二行为金币+数值、占地（R9d.md:45）。16 张 LAY PNG 都已目视确认。副作用：卡片文字只占两行，列表第三张卡被视口截断的部分只剩卡底留白，文字完整可见，所以 LAY 的 `inkPartiallyClipped=0`。

### R03 非矩形占地 —— 已修 [已验证]

`footprintLabel()` 的规则：格数等于 W×H 时写“W×H”，否则写“形状 · N 格”。
- G4 在头部和卡片都显示 **“L 形 · 3 格”**（`pages/LAY-01-1280-150-*-G4/mockup.png` 已目视）。
- R2 → “L 形 · 3 格”，C3 → “T 形 · 4 格”。这两项在列表 DOM 里，本批测量的文字节点中查到了这两个字串（LAY measurements `ink`），但它们不在首屏，PNG 上看不到。
- DEV 设备表和详情也用同一函数。演示 8 台都是矩形，显示不变。

### R04 F02 覆盖范围与限制 —— 已如实写出，并补测

**B6 的实际覆盖 [已验证，取自 B6 `render-manifest.json`]：** `inkClippedOrOffscreen` 为 LAY 每页 57、DEV125 23、DEV150 26、PENDING 0，B6 的 report 和 done.json 都没有报告这些数。非 data-ink 文字完全未测。selftest 的 PASS 不检查 advance 和行数。“父容器内框”实为 padding box。

**b07 的覆盖 [已验证]：**

| 项 | b07 |
|---|---|
| 测量对象 | `#canvas` 下**全部**非空文本节点（TreeWalker）。LAY 151 个（data-ink 146 + 非 data-ink 5：差额/图纸/详情/载入/删除）；DEV 80 个（79 + 1：`<small>经营与建设</small>`）；PENDING 60 个（59 + 1） |
| 门槛（任何一项非 0 即 gatingPass=false） | `keyNotContained`、`inkPartiallyClipped`、`inkOutsideLineBox`、`inkOutsideParent`（参照容器的 padding box）、`inkPastAdvance`、`neighbourInkOverlaps`、`occludedText`、`horizontalScrollOverflow`、`missingImages`、`nonPingFangRegularGlyphRuns`、DEV 的 `neverFullyVisibleInAnyFrame` |
| 最终 28 页门槛结果 | **全部为 0**，28/28 gatingPass（`render-manifest.json`） |
| 报告项（非门槛） | `inkFullyHidden`：LAY 76/页，DEV1280@125 23，DEV1280@150 28，DEV1920 0，FILTERSCROLL 1280 23/28，PENDING 0。`inkOutsideParentContentBox`（content box）：28 页全 0。`canvasDomAdvanceMismatchOver1px`：28 页全 0 |
| 字体身份 | 对全部文本节点的父元素逐个取 `CSS.getPlatformFontsForNode`。28 页 `nonPingFangRegular=0`，✓ 字形已不存在 |

**仍有的限制 [已验证为未覆盖]：**
- `<input>` 的 placeholder“图纸名称（1–40字）”不是文本节点，没有测（measurements `reported.notMeasurable` 已列出）。
- 墨迹来自 canvas `measureText` 的字体度量包围盒，不是逐像素扫描。
- 遮挡检查只在每行墨迹可见中心取一点做 `elementFromPoint`，`pointer-events:none` 的元素（地图 sprite、地貌）不参与命中。所以“被 sprite 盖住”测不出来；本批页面上没有文字压在 sprite 上（目视）。
- 父容器门槛按 padding box；content box 只报告，不作门槛。
- 关键元素 containment 仍只针对 `KEY` 列表中的元素盒。其余文字的可见性由逐行墨迹和部分裁剪检查覆盖。
- 负对照跑在合成 DOM 上。它证明检测器会报错，不证明真实页面每个元素都被覆盖。
- 尚未做负对照的类型：多重嵌套裁剪、sprite 遮挡、placeholder。

### R05 DEV 滚动条 —— 已画出 [已验证]

- 去掉 Playwright 默认的 `--hide-scrollbars`，仍是 headless（CHANGES A6）。
- 8 张 DEV 1280 PNG 和全部滚动帧中，滚动区右侧都能看到 15px 滚动条，拇指位置随帧下移（目视）。
- 像素取样：拇指 RGB (124,149,158)，轨道 (23,43,52)，与 `scrollbar-color #7c959e/#172b34` 一致，`distinct=true`（measurements `scrollbarPaint`）。
- LAY 建筑列表同样显示滚动条，`distinct=true`。
- 1920 页内容不溢出，不出现滚动条，`scrollMax=0`。
- **[推断]** 产品端（Godot）的滚动条外观要由实现自行保证。这里只证明设计要求“可见滚动条”可以画出来，并已经画出。

### R06 PENDING 分隔线与收入字级 —— 已修 [已验证]

- y621 上分隔线 [964,621,303,1]，像素 (1100,621) 为 (59,83,92)，与期望一致（R9d3.md:49）。
- 收入卡按 R9d3.md:63 的角色设字级：“当前收入”卡标题 14/24，“—”主数值 16/24，“/秒”12/18，“累计收入 · 近60秒”12/18，“0.00”基础 14/21，状态 12/18；左右 padding 11（R9d3.md:64）。600 以 400 显示。
- 渐变像素核验仍为最大偏差 1/255。
- **[待审]** “0.00”用基础 14 而不是主数值 16，理由是主数值留给当前收入。规范没有区分这两个数的角色。

### 负对照（A7 要求）[已验证]

`selftest-negative-controls.json`：11 项全部为 true，PASS。PASS 条件就是 11 项都为真，其中包括：
- `advance_italic_fff`；
- `multiLine_exactly4_and_text_preserved`：多行文字恰好 4 行，拼回后与原文一致；
- 新增的 `partial_horizontal`、`partial_vertical_scroll`、`parent_nonDataInk_非标注文字溢出`、`occlusion`、`fontFallback_check_glyph`（✓ 被识别为非 PingFang 字形）。

第一次 selftest 是 FAIL：按钮内 data-ink span 的溢出没有报出。原因是 flex 子项被块化后宽度随文字增长，拿它当参照容器就测不出溢出。修正参照容器规则后（CHANGES A10），第二次 PASS。

---

## 3. 待决项 B1–B7

### B1 DEV 视口：筛选行进滚动区的对比方案 [已验证数据；推荐为推断/待审]

两种方案都保留。数据取自 `pages/DEV-ALERT[-FILTERSCROLL]-<w>-<ui>-night/measurements.json`。

| 条件 | 方案 | 滚动区（整行规则后） | 首屏完整可见的文字（不含筛选 4 项） | 滚动最大值 | 帧数（重叠 64） |
|---|---|---|---|---|---|
| 1280@125 | 现方案（筛选固定） | [93,375,1158,215] | 18 | 291 | 3 |
| 1280@125 | 筛选入滚动 | [93,327,1158,263] | 18 | 291 | 3 |
| 1280@150 | 现方案 | [98,412,1148,169] | 13 | 337 | 5 |
| 1280@150 | 筛选入滚动 | [98,360,1148,221] | 13 | 337 | 4 |
| 1920@125 | 现方案 | [93,375,1798,601] | 41/41（全部） | 0 | 1 |
| 1920@125 | 筛选入滚动 | [93,327,1798,649] | 41/41 | 0 | 1 |
| 1920@150 | 现方案 | [98,412,1788,553] | 41/41 | 0 | 1 |
| 1920@150 | 筛选入滚动 | [98,360,1788,605] | 41/41 | 0 | 1 |

结论：
- **首屏内容完全相同。** 1280 两个缩放下首屏完整可见的设备/详情文字逐项一致，清单见 measurements `scrollEvidence.firstScreenFullyVisible`。滚动区虽然高出 48/52px，但这段高度正好被筛选行自身占用。
- 筛选入滚动的收益只在滚动之后出现：筛选滚走以后每帧多 48/52px，UI150 少 1 帧。代价是滚动后筛选不可见，改筛选要先滚回顶部。
- 告警和四个主动作在两个方案中都始终在首屏。
- 1920 两个方案都无需滚动，差别只在筛选行的位置。
- 可达性：两个方案的 `neverFullyVisibleInAnyFrame` 都为空。

**推荐 [推断，待 PM/用户裁定]：保留现方案（筛选固定）。** 筛选入滚动不增加首屏信息，还让筛选在滚动后不可达。如果更看重滚动后的阅读高度，可以选筛选入滚动，两套源码都在。
- 本批对 1920 的几何是我按同一外框 token 推导的（x 与右边距不变、正文加宽、dock = 状态栏顶 − 8 − 按钮高），没有 R9g11 实测几何作依据，顶栏元素也沿用 1280 的绝对位置。1920 页只用于方案对比，不是 1920 设计定稿 **[待审]**。
- R9d4.md:128 规定 1920@125/150 正文为 18/26，本批 1920 页沿用了 1280 信息页的字级，没有套用这条 **[待审]**。

### B2 占地标注 —— 同 R03 [已验证]

### B3 ✓ 矢量化 [已验证]

- 图例中的 ✓ 改为 20px 内联 SVG 勾，后面的文字“可规划；应用时核对资金、科技与土地。”不变（R9d4.md:110 的文案除 ✓ 字形外原样保留）。
- 地图合法标记改为 CSS 圆章 + 14px SVG 勾。
- 28 页的平台字体中都不再有 LucidaGrande（`nonPingFangRegular=0`）。16 张 LAY PNG 都已目视，勾清晰。
- 路线卡同样不依赖字形，见 B7。

### B4 “逐座升级”禁用 + 同行可见原因 [已验证]

- 按钮文字“逐座升级”，禁用。紧挨按钮右侧放锁图标 +“科技未解锁：单座一级改良”，与按钮同在 dock 行，不在滚动区里。
- 1280@125 和 1280@150 首屏都能看到：UI150 原因框 [400,613,216,45]，UI125 [363,624,190,40]，containment 通过。
- 原因文字取自 B6 详情“升级资格”行原文，没有新增文案。
- 依据：R9d3.md:55（A-03 禁用升级用就近说明真实原因，不把“（不可用）”塞进按钮）；字级用次要说明角色 R9d4.md:121。
- **[待审]** 原因位于升级按钮和热修按钮之间，两侧留距不同（6 / 16）以示归属。是否需要再加分组视觉（如底框），请审查判断。

### B5 热修金额字级 [已验证]

关键金额/数值角色出自 `sources/R9d4.md:124`：“关键金额/数值 | 16/24 | 18/28 | 20/28 | 600，等宽数字”，列依次是 UI100/UI125/UI150。实测 `dev-repair-amount`：
- UI150：20px/28px，行盒 [177,298,32.03,28]；
- UI125：18px/28px，行盒 [166,270.5,28.83,28]。

金币图标 20/18。600 以 400 显示，属现存字体门槛。

说明：派单原文写的是“1280 为 20/28、1920 为 18/28”。规范原文的列是**按 UI 缩放**分的，不是按窗口宽度。按“以规范原文为准”，本批按 UI150 → 20/28、UI125 → 18/28 执行，1280 和 1920 页都一样。

**[待审]** 同一行的“热修”标签和“/ 10 秒；修完暂停；维修不降温。”仍是 17/15。这个值来自 B5 信息页的 small 变量，没有锁定出处；派单只要求改金额，所以没有动。

### B6 未解锁建筑入草稿 [已验证]

保持 B6 语义：草稿可规划未解锁建筑，应用时核对科技。依据是用户 2026-11-08T12:40 的决定（`decisions/2026-11-08-r9g14-followups-offscreen-render.md` §4，“R9d8-B06 审查待决项 6 关闭”）。

我做了只读核对。决定中写的路径是 `product/energy-factory/src/formal/model/layout.gd`，该路径在本机不存在。同名文件位于 `product/energy-factory-art-p2-r2/src/formal/model/layout.gd` 和 `product/energy-factory-formal-f1/src/formal/model/layout.gd`，两份 SHA256 相同（`70beaad7…bfee`）。第 543–548 行只对 `bought` 项在应用时报 `TECH_MISSING`，与该语义一致。路径差异请统筹知悉 **[待审]**。

### B7 箭头槽的跨缩放统一规则 [规则为设计提议/待审；应用已验证]

**规则：** 所有缩放（100/125/150）、主界面和草稿两种路径卡，都用 **12px 水平箭头槽 + 矢量箭头**。
- 节点宽 `(W−16−24)/3`。
- 水平箭头 12×10；竖箭头填满锁定的行间隙（草稿 8；主界面 100% 为 20，两端各留 2）。
- 描边 2，色 `#9fcab8`。
- 不用文字字形，五个箭头始终全部画出。

**理由：**
1. 三处锁定来源中有两处已锁 12 槽：R9d4.md:51（主界面 125/150，节点宽公式减 24 = 2×12）、R9d4.md:100 和 R9d.md:57（草稿，并写明“矢量箭头，不用大字号文字挤入”）。只有 R9d3.md:66 的 100% 写了“箭头 18px/600”，而 18px 字形墨迹实测 17.2px，放不进 12 槽。统一到 12 槽只改动一处，冲突最少。
2. 不依赖字体：600 字重本来就不可用（以 400 显示），箭头字形还可能像 ✓ 一样被系统回退。矢量箭头在产品端可以直接实现成图形。
3. R9d3.md:66 真正要保护的是“不省略箭头来省宽”。矢量箭头在 12 槽内五个全保留，这个意图得到满足。

**应用：**
- PENDING 100% 卡：节点宽 83.67 → 87.67，竖箭头 [card-local 245.2,89,12,16]。
- LAY 150 草稿卡沿用 12×10 / 12×8。
- 两处 `nodeOverlaps` 都为空（measurements `vectorArrows`），PNG 已目视。
- 主界面 125/150 本批没有页面，规则对其适用但未渲染。

**[待审]** 这条规则在 100% 偏离了 R9d3.md:66 的“18px”字面要求，需要审查或 PM 确认。

---

## 4. 渲染与目视

**运行（全部 exit 0，除 selftest1 以设计上的 FAIL 退出码 4 结束）：**

| # | 命令 | 结果 |
|---|---|---|
| 1 | `--selftest`（selftest1） | FAIL 10/11，暴露检测器参照容器缺陷，exit 4 |
| 2 | 调试脚本（`/tmp/dbg-b07.mjs`，副本 `debug-narrow-button.mjs`） | exit 0，定位到 flex 子项块化 |
| 3 | `--selftest`（selftest2） | PASS 11/11 |
| 4 | run1-default3 | 3 张，LAY 有 2 处假阳性交叠：滚出列表的图标未按可见区裁剪；修正障碍物裁剪 |
| 5 | run2-all22 | 22 张，22/22 gatingPass |
| 6 | run3-compare6 | 6 张，6/6 gatingPass |

- 共 6 次 node 运行：渲染 3 轮（default3、all22、compare6），selftest 2 次，调试 1 次。没有因失败重试渲染。run1 → run2 之间只改了 render.mjs 的障碍物裁剪，run1 三张 PNG 与 run2 同 id 的 PNG hash 完全相同 **[已验证]**。
- run2 与 run3 使用同一份源码（manifest `inputHashes` 相同）。

**目视 [已验证]：** 最终 28 张 mockup.png 全部用 Read 实际看过。
- 其中 LAY night U3、DEV 1280@150 night、PENDING guide-on 三张看的是 run1 版本，与最终版 hash 相同。其余 25 张直接看的是最终文件。
- DEV 滚动帧：17 张非首帧全部直接看过，即 1280@150 day/night 各 4 张、1280@125 day/night 各 2 张、FILTERSCROLL 1280@125 2 张、1280@150 3 张。
- 首帧（top0）是 mockup 的复制件，hash 相同。1920 页只有首帧。

---

## 5. 不变与边界

- 字体 fallback 不变；600 → 400 仍是开放门槛。
- LAY 头/地图、DEV dock、外框 token 等几何候选沿用 B6，仍**未批准**。DEV 滚动区因整行规则缩短，是本批的可见变化。
- 金额、经济、待结算语义不变。文案改动只有 B4（去掉“（不可用）”，原因用既有原文）和 B3（✓ 改为图标）。
- 不涉及 COVER125/150。没有使用产品截图。
- 32 项几何 FAIL、C2-DEV-SHARED-ACTION、C2-OPS-MONEY-VISIBILITY 本批**都未处理**，状态与 B6 report §5 相同。

## 6. 局限

- 这是 HTML/CSS 合成图，不是 Godot 运行画面。Chromium 的栅格化、行高和滚动条外观与产品端可能不同。
- 1920 DEV 几何是本批推导的对比用几何，没有实测依据。
- 字体只代表 macOS PingFang SC Regular 下的布局，不关闭许可、Windows、发布字体门槛。
- 检测器限制见 R04。
- 地图、地貌、G1 美术沿用研究资产，未获用户批准（`userApprovedTerrain/G1=false`）。
