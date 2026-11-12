# R9d8 batch-10 字体修订报告（R9d8-b10-20261109-v1）

状态：**review-candidate**。设计者不自批，也不宣称 32 项几何 FAIL 已解决。本轮落实用户决定 `decisions/2026-11-08-r9g14-followups-offscreen-render.md` §9（批准打包思源黑体）和 §10（Medium 承担 600、“✗”改“×”、卡框约定保留 b09）。下一步应由未参与设计的审查者复核，再由统筹限定复核。之前不得交产品接入。

- **角色。** R9d8 接续设计执行者，在新 Claude 会话中接续 batch-09（6ad72355），没有用 --resume。不是产品实现者、审查者或统筹。session 以 `launch.json` 的 `session_requested`（4e785d1f-6653-4eeb-ba3f-d1295c3262d6）为准，会话内没有独立核对。模型：claude-opus-5-5。
- **回执。** `acceptance.json`，接受时间 2026-11-09T02:26:38Z。
- **运行环境。** 只用 Playwright headless Chromium 153.0.8010.12（`chromium.launch({headless:true, ignoreDefaultArgs:['--hide-scrollbars']})`；crop_sheet.mjs 用 `{headless:true}`），deviceScaleFactor 1。没有使用可见浏览器、Godot/游戏、GUI、联网、npm install、git，也没有杀进程。
- **ps 记录。** 每次 node 运行前后（包括一次只做 `node --check` 的语法检查）都把 `ps -axo pid,command | grep -i -E 'chrom|godot'` 写入 `ps-log.txt`，共 6 对快照，另有收尾 final-check。快照里没有 headless_shell / ms-playwright 残留。
- **如实说明。** 快照中出现多个 `Godot --headless` 进程（pid 32892、50857–50860），路径 `product/energy-factory-art-p2-r2/.tools/godot-macos`，`--path /tmp/r9g14b6-rt`。它们不是本会话启动的，**推断**属于同时进行的 R9g14 第六批（字体接入）任务。我没有启动、触碰或终止它们。
- **写入范围。** 只写 O。所有脚本都在 O 内，没有写 /tmp。B9 前后 hash 一致（§6）。

标记：**[已验证]** 有本批文件、测量或 PNG 直接支撑；**[推断]** 由已验证事实推出，没有独立实测；**[待审]** 需要审查者、PM 或用户裁定。

---

## 0. 交付物

| 类 | 路径（相对 O） |
|---|---|
| 设计源 | `scene.html`（prepare.py 生成）、`scene.js`、`scene.css`、`inputs.json`、`prepare.py`、`render.mjs`、`selftest.html` |
| 字体 | `fonts/SourceHanSansCN-Regular.otf`、`fonts/SourceHanSansCN-Medium.otf`、`fonts/LICENSE.txt`（OFL 1.1） |
| 差异 | `CHANGES.md`；B9 基线副本 `b09-copy-baseline/`；`b09-source-hashes.txt` |
| 渲染 34 页 | LAY 16、样例 2、A-01-ROUTE 4、PENDING 2、DEV 1280 共 4、DEV 1920 共 2、FILTERSCROLL 4。每页有 `pages/<id>/mockup.png` 和 `measurements.json`；DEV 页另有 `scroll-<k>-top<y>.png`。**没有沿用页**，全部重渲染 |
| manifest | `render-manifest.json`（合并；含输入 hash、PNG hash、浏览器版本、字体文件 hash 与 FL 对照、每页字体使用证明 `fontUseProof`），以及 `render-manifest-all22.json`、`render-manifest-route4+fixture2.json`、`render-manifest-compare6.json` |
| 字宽影响 | `font-width-impact.json`（逐页逐文字 b09↔b10）、`row-gap-changes.json`、`right-slack-min.json`，脚本 `compare_b09.py` |
| 600 观感 | `hierarchy-600/*.png`（7 张 b09/b10 并排 2 倍裁切）、`hierarchy-600/crops.json`，脚本 `crop_sheet.mjs` |
| 自检 | `selftest-negative-controls.json`（17/17）、`selftest-rule-sensitivity.json` |
| 运行记录 | `runs/`、`runs-*.stdout/stderr.txt`、`ps-log.txt`、`pslog.sh` |

---

## 1. 换字体 [已验证]

### 1.1 文件与加载

| 文件 | 字节 | sha256 | 与 FL fonts-manifest |
|---|---:|---|---|
| fonts/SourceHanSansCN-Regular.otf | 8,429,224 | e2bc8a2e7f37474b774fff8db758681ece40bb6947a90d571bce9dd60671a8e4 | 一致 |
| fonts/SourceHanSansCN-Medium.otf | 8,406,556 | a94e558a2fe972bee4f46bce0843abff37063fd68c33f1e7d9058f6f09432b01 | 一致 |
| fonts/LICENSE.txt | 4,463 | fcac737e761ec63dbfbdce11030a1780161920d80315edba9c8beff1c2bac5a2 | 一致 |

- 复制方式是 `cp`，没有改名、裁剪或转换。build_manifest.py 对照 FL 清单做了断言。
- **加载**（scene.css 第 1 行）：
  - `@font-face{font-family:SHSCN;src:url('fonts/SourceHanSansCN-Regular.otf');font-weight:400}`
  - `@font-face{font-family:SHSCN;src:url('fonts/SourceHanSansCN-Medium.otf');font-weight:600}`
  - body `font-family:SHSCN;font-synthesis:none`。不再列 PingFang 或任何系统字体。
- **字重映射：** CSS 400 → Regular（usWeightClass 400）；CSS 600 → Medium（usWeightClass 500）。Medium 的 descriptor 写 600，让 600 角色精确命中这个文件，不依赖浏览器的字重近似匹配。`font-synthesis:none`，所以不会出现合成粗体。

### 1.2 600 角色清单

实现方式：在 `line()` / `money()` 上加 `w6` 标记，主按钮自动加。

| 角色 | 元素 | 依据 | 标记 |
|---|---|---|---|
| 卡标题 | 路径卡标题（草稿/100%/125·150）、预测产出、采购与余额、选择建筑、当前收入、经营概况 | R9d4.md:122；R9d3.md:63 | 已验证（出处） |
| 页/右栏标题 | 布局草稿、设备 · 告警、收入与供电 | R9d4.md:123；R9d3.md:63（右栏页标题 16/600）、:107 | 已验证 |
| 新手教程标题 | “新手教程” | R9d3.md:86（标题 14px/600） | 已验证 |
| 路径节点名 | 六个节点名（三种模式） | R9d3.md:63（路径名称 12px/600）。125/150 与 LAY 沿用同一角色 | 100% 已验证；125/150/LAY **推断** |
| 关键金额/数值 | 当前收入“—”、累计“0.00”、DEV 热修金额 120、LAY 头部报价、LAY 预测“预计收入”金额、LAY 采购五个金额 | R9d4.md:124 | 主界面与 DEV 已验证；LAY 行内金额**推断**（LAY §3 只给行框，没写字重；这些金额已经按关键金额字号 20 排） |
| 概况数值（125/150） | 8 台 / 售电优先 / 0 | R9d4.md:52“数值同字号600” | 已验证 |
| 主按钮文字 | 检查并应用、扩建土地、查看入门教程、返回地图（Esc）、热修… | R9d3.md:65；R9d4.md:125 | 已验证 |
| 建筑卡名称 | LAY palette 各卡第一行名称（含样例卡） | R9d3.md:119（首行建筑名 13px/600） | **推断**（原文针对 A-02 建造栏，LAY palette 是同类卡） |
| 选中建筑标题 | LAY 头部第一行 `lay-title` | B7 起作为 titleFont 21 | **推断** |
| DEV 告警首句 | “热损坏 · 需要热修” | R9d3.md:129“首句600”（原文是另一处内告警） | **推断，待审** |
| DEV 详情卡标题 | “设备编号 1 · 风力发电机” | R9d4.md:122 卡标题 | **推断，待审**（DEV 页仍是 B6 authoring） |

**保持 400：**
- 正文、标签、说明、状态词、普通按钮和禁用按钮文字。
- 建筑卡次行金额与占地（R9d3.md:119 次行没有写 600）。
- 顶栏钱包 980、品牌名（只是上下文，规范没有给字重，**待审**）。
- 100% PENDING 的概况数值（R9d3.md 没有写 600，R9d4.md:52 只针对 125/150，**待审**，这会让 100% 与 125/150 不一致）。

### 1.3 每页都用上思源的证明

方法：
- 每页的 `document.fonts` 中，SHSCN 400 与 600 两个 face 都是 `loaded`，`document.fonts.check('400 16px SHSCN')` 和 `check('600 16px SHSCN')` 都为 true；body 计算字体族是 `SHSCN`，font-synthesis 是 `none`。
- 逐个文字节点用 CDP `CSS.getPlatformFontsForNode` 取实际字面：计算字重 400 的节点只能是 `SourceHanSansCN-Regular`，600 的节点只能是 `SourceHanSansCN-Medium`。

结果见 `render-manifest.json` 的 `fontUseProof` 和每页 measurements 的 `platformFonts` / `fontLoadEvidence`：
- 34/34 页 `fontFaceMismatchRuns` = 0，`nonSourceHanRuns` = 0，PingFang 字形数 = 0。
- 每页的 glyph 统计只有两类：`400:SourceHanSansCN-Regular` 和 `600:SourceHanSansCN-Medium`。例如 LAY-night-U3 是 478 / 169，DEV 是 392 / 46，ROUTE 是 212 / 46。
- 这两个条件是门槛项（`fontFaceMismatchGlyphRuns`、`sourceHanFacesNotLoaded`），34 页全部为 0。
- 检测器能报出回退：selftest 中 U+2717 实际落到 ZapfDingbatsITC，被 `fontFaceMismatch` 报出（`fontFallback_missingGlyph_U2717`）。

## 2. “✗”改“×” [已验证]

- 设计源（scene.js、scene.css、scene.html、inputs.json、render.mjs）中，“✗”（U+2717）出现 0 次，不需要改。
- 设计中已有的“×”（U+00D7）用在：占地“3×2”等、“8×8”、“关闭　×”。思源中“×”是全角（FL §8），见 §4。
- render.mjs selftest 的回退负对照从“✓”改为“✗”，因为思源里有“✓”，原对照已经不能触发回退。这是检测器夹具，不是设计文案。

## 3. 重渲染 [已验证]

| # | 命令 | 结果 |
|---|---|---|
| 0 | `python3 -I prepare.py` | 146 个资产，20 个固定输入 |
| – | `node --check render.mjs`（前后有 ps 快照） | 语法通过，不启动浏览器 |
| 1 | `node render.mjs --selftest` | **17/17 PASS**，敏感性矩阵 6/6 吻合，非父级检测器计数在四种规则下相同，exit 0。第一次就通过，没有重试 |
| 2 | `--all --run run1-all22` | 22/22 gatingPass |
| 3 | `--route --fixture --run run2-route4-fixture2` | 6/6 gatingPass |
| 4 | `--compare --run run3-compare6` | 6/6 gatingPass（FILTERSCROLL 4 页 + DEV-1920 2 页） |
| 5 | `node crop_sheet.mjs` | 7 张裁切 |

- 共 5 次浏览器运行（另有 1 次不启动浏览器的语法检查），没有失败或重试。
- 三次渲染的 `inputHashes` 相同，build_manifest.py 有断言。
- `render-manifest.json` counts：
  - 34 页渲染，34 页 gatingPass；
  - 34 页都与 b09 不同（字体变了），没有逐字节相同的页；
  - 非首帧滚动帧 17 张；
  - 非噪声 console error 0，每页有 1 条 knownNoise（file: URL 提示，与 b09 相同）；
  - hash 不一致 0。
- selftest 中 `advance_italic_fff` 仍然触发：思源没有斜体字面，`font-synthesis:none` 下 “fff” 按正体渲染，但 30px 下墨迹仍超出 advance。这是实测结果，原因没有深究。
- **目视 [已验证]：** 用 Read 实际看过本批全部新 PNG：
  - 34 张 mockup.png；
  - 17 张 DEV 非首帧滚动帧（1280@150 day/night 各 4，1280@125 day/night 各 2，FILTERSCROLL 1280@125 共 2、1280@150 共 3）；
  - 7 张 hierarchy-600 裁切。
  - DEV 首帧 `scroll-0-top0.png` 是 mockup 的复制件。
  - 目视没有发现裁切、重叠、换行变化或回退字形。中间滚动帧有半截行，这是滚动中的正常状态，规则只约束首屏。

## 4. 字宽影响清单（与 B9 measurements 对比）[已验证]

方法：`compare_b09.py` 逐页按（文字，出现序号）配对，比较行数、`rangeWidth` 合计、`[data-rect]` 盒子和 DEV 首屏。
- B9 中 FILTERSCROLL 4 页和 DEV-1920 2 页是 B7 产物，测量用的是 b07 检测器，参照容器不同。这 6 页的 slack 对比不可比，只比宽度、行数和首屏。

| 检查 | 结果 | 结论 |
|---|---|---|
| 换行变化 | 34 页 **0 处**（行数都与 b09 相同） | 规则成立 |
| 样例卡长名称 | 断行位置相同：“样例：超长建筑 / 名称换行测试用 / 高压直流换流站”，3 行，每行 126px；金额 139.875 → 143.094px，仍一行；占地 89.9 → 90.4px，仍单独一行；样例卡盒子仍是 [21,261,255,150] | 规则成立（R9d.md:45） |
| 宽度变化 | 共 1366 处文字宽度变化超过 0.5px，范围 −9.36 ～ +14.75px | 见下 |
| 变宽最多 | 含“×”的占地：“1×1” +12.7～+14.75（LAY 头部 21px、DEV 表格）、“占地 1×1” +14.3；含“·”的文字：“草稿最新预览 · 未应用 · 经营继续” +10.2，“F01 初始 8×8 · 地图 75% · UI 150%” +8.1，“计划保留8 · 新增0 · 出售0” +7.7，“已购 8×8 · 64 格 · 外围为永久地貌” +6.2/+7.9；DEV 热修余文 +11.7 | 原因是思源中“×”“·”为全角（FL §8）。全部仍在容器内，规则成立 |
| 变窄最多 | “1–8 / 8台” −9.4、“24 电量/秒” −5.5、“−” −3.8、“#4 输电塔” −3.6 | 规则成立 |
| 盒子移动 | 34 页 `[data-rect]` 全部没有变化（>0.5px 的 0 处） | 几何候选不变 |
| 溢出/截断 | gating 中 keyNotContained、inkPartiallyClipped、inkOutsideParent、inkOutsideLineBox、inkPastAdvance、occludedText、horizontalScrollOverflow 全部为 0；reported 中 inkOutsideParentContentBox、canvasDomAdvanceMismatchOver1px 都是 0（与 b09 相同） | 没有新溢出 |
| 同行间距 | 标签与数值的同行间距，变化最大的是 LAY“非结算 · 零级健康估算 / 假设详情” 93.3 → 88.8px；所有变化后的间距都远大于 8（R9d4.md:104 至少 8） | 规则成立 |
| DEV 首屏 | 1280@125 18 → 18、1280@150 13 → 13、1920 41 → 41、FILTERSCROLL 1280@125 22 → 22、1280@150 17 → 17、1920 45 → 45。首屏没有丢失或新增文字；scrollMax、clientHeight、snap 收缩值（24 / 26 / 0）与 b09 相同 | 首屏整行规则成立 |
| 紧贴边缘 | `compare_b09.py` 的 “tightSlackUnder4px” 列出的项都是左侧字形边距（文字从内容定宽元素左边开始），或者 b07 检测器参照不同造成的不可比项，不是新的贴边。同一检测器下（DEV 1280）的“热损坏”左边距 0.63 → 0.77、右边距 26.7 → 26.5；“2×2” 在 48px 列中右余 20.1 → 15.0（@125） | 规则成立；DEV 占地列余量变小，见“需留意” |

- **需修正：无。** 没有出现新溢出、截断或首屏丢行，所以本批没有做任何几何修正。
- **需设计决定：无新增。**
- **需留意（推断，非 FAIL）：**
  - 全角“×”让 DEV 占地列（固定 48px）的余量变小，1920@150 下“2×2”右余约 10.9px。如果将来出现“10×10”这类两位数占地，可能需要加宽该列。现有数据中没有。
  - 全角“·”让 LAY 底栏第二行（“草稿预览 · 未应用 / F01 初始 8×8 · … / 选择未落位，报价未变化”）整体变宽约 20px，现在在 1256 宽的底栏内仍有大量余地。

## 5. 600 角色观感（判断，不做最终批准）[推断 / 待审]

截图位置（左 b09 PingFang 全部 400，右 b10 思源 Regular + Medium，2 倍放大）：
- `hierarchy-600/lay-right-cards.png`：LAY 路径、预测、采购卡
- `hierarchy-600/lay-head-palette.png`：LAY 页标题、选中标题、建筑卡名称
- `hierarchy-600/main150-aside.png`、`main125-aside.png`：A-01 右栏
- `hierarchy-600/pending100-aside.png`、`pending100-guide.png`：100% 右栏、新手教程
- `hierarchy-600/dev150-alert-detail.png`：DEV 标题、告警、详情卡

判断：
1. **卡标题与正文：可分辨，比 b09 清楚。** 卡标题同时有字号差（20 对 18、18 对 16、14 对 12）和字重差。Medium 让标题在卡顶更稳，b09 的 400 标题显得偏轻。
2. **关键金额与标签：可分辨。** 金额有 +2px 字号、Medium 和等宽数字三重差异，例如 LAY 采购卡“980 / 0”、A-01“0.00”、DEV“120”。
3. **路径节点名与状态：可分辨。** 节点名 Medium 加大一号，状态是 Regular 加绿色。100% 下 12 对 11px，字重差在 1 倍下不明显，主要靠颜色和字号区分。
4. **同字号的标签与数值（A-01 125/150 概况，R9d4.md:52）：只靠字重区分，差异偏弱。** 1 倍下 Medium 与 Regular 的差别能看出但不强（FL §8 也观察到 14px 下 Medium 与 Regular 差别较小）。这是用户 §10.2 选 Medium 的已知代价，我不重开这个决定，只记录为观察。
5. **主按钮：** 金底深字的 Medium 比 400 更饱满，与普通按钮（400）的层次更明显。
6. **整体：** 600 没有被滥用，正文仍是 Regular，没有“全体改粗”（R9d3.md:63）。

## 6. B9 未改动核对 [已验证]

- 开工复制前，把 B9 全部文件（不含 claude-output.jsonl，共 240 个）的 sha256 写入 `b09-source-hashes.txt`。
- 收尾时重新计算并 diff，输出为空（`B9-UNCHANGED`）。
- FL、V9、sources 只读，没有写入。

## 7. 已验证 / 推断 / 待审 汇总

- **已验证**
  - 字体文件 hash 与 FL 一致；@font-face 本地加载；400/600 映射。
  - 34 页逐节点字体归属，没有 PingFang 或回退。
  - 设计源中没有“✗”。
  - 34 页渲染 gatingPass；selftest 17/17。
  - 字宽影响：无换行变化、无盒子移动、无溢出、首屏不变。
  - 全部新 PNG 都看过（34 + 17 + 7）。
  - B9 未改动。
- **推断**
  - 部分 600 角色的归属：LAY/125/150 路径名、LAY 行内金额、建筑卡名、选中标题、DEV 告警首句、DEV 详情标题（§1.2）。
  - DEV 占地列余量的风险。
  - 600 观感判断（§5）。
  - 并发 Godot 进程属于 R9g14 第六批。
- **待审**
  - §1.2 中标为推断或待审的 600 角色归属。
  - 顶栏钱包、100% 概况数值保持 400。
  - §5 第 4 点：同字号标签与数值只靠 Medium 区分，偏弱。
- **限制（按派单保留）**
  - 1920 DEV 字级（R9d4.md:128）。
  - 32 项几何 FAIL、C2-DEV-SHARED-ACTION、C2-OPS-MONEY-VISIBILITY。
  - 这是 HTML/CSS 在 Chromium 中的合成图，不是 Godot 输出。产品中 Godot 4.7.2 对 CFF OTF 的栅格化、hinting、字距和行高可能与这里不同，字宽结论需要在产品接入批次实测。
  - b09 审查遗留的信息项（R9d8-B09-R02–R04）不在本批范围，没有处理。
