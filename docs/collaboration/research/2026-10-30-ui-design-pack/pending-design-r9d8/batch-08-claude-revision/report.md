# R9d8 batch-08 小修订报告（R9d8-b08-20261108-v1）

状态：**review-candidate**。设计者不自批，也不宣称 32 项几何 FAIL 已解决。本轮落实用户 2026-11-08T22:33 的裁定（`decisions/2026-11-08-r9g14-followups-offscreen-render.md` §7(b) 第 1–8 项），并顺带处理 V7 独立审查提出的低级问题 R02–R05。下一步应由未参与设计的审查者复核，再由统筹做限定复核。在此之前不得交产品接入。

- **角色。** R9d8 接续设计执行者，在新 Claude 会话中接续 batch-07（c27b5afc）的工作，没有使用 --resume。不是产品实现者、审查者或统筹。session 以 `launch.json` 的 `session_requested`（0828ed89-81ba-410c-9abf-18db470cd4c7）为准，本文不自报模型名。
- **回执。** `acceptance.json`，接受时间 2026-11-08T14:37:40Z。
- **运行环境。**
  - 只用 Playwright headless Chromium：`chromium.launch({headless:true, ignoreDefaultArgs:['--hide-scrollbars']})`，浏览器 153.0.8010.12，deviceScaleFactor 1。
  - 没有可见浏览器、Godot/游戏、GUI 操作、联网、npm install、git，也没有杀进程。
  - 每次 node 运行前后都执行 `ps -axo pid,command | grep -i -E 'chrom|godot'`，结果写入 `ps-log.txt`；prepare 运行前后也记了，最后另有一次 final-check。
  - 进程记录中 chrom 只有用户自己的 Google Chrome 和 WPS 进程。本批的 headless Chromium（headless_shell / ms-playwright）在任何快照中都没有残留，命中 0 次。
  - **如实说明：** 后几次快照里出现 `Godot --headless` pid 61381，路径为 `product/energy-factory-art-p2-r2/.tools/godot-macos`，`--path /tmp/r9g14b4-rt`。它不是本会话启动的，**推断**属于同时进行的 R9g14 第四批任务。我没有启动、触碰或终止它。
- **写入范围。** 只写本目录（O）。临时脚本（`check-r02-b07rule.mjs`、`build_manifest.py`）都在 O 内。**本批没有写 /tmp，O 以外没有任何写入。** B7 未改动，复制前的 hash 记在 `b07-source-hashes.txt`。

标记：**[已验证]** 有本批文件、测量或 PNG 直接支撑；**[推断]** 由已验证事实推理，没有独立实测；**[待审]** 需要审查者、PM 或用户裁定。

---

## 0. 交付物

| 类 | 路径（相对本目录） |
|---|---|
| 设计源 | `scene.html`（由 prepare.py 生成）、`scene.js`、`scene.css`、`inputs.json`、`prepare.py`、`render.mjs` |
| 差异 | `CHANGES.md`；B7 基线副本 `b07-copy-baseline/`；`b07-source-hashes.txt` |
| 本批渲染 26 页 | LAY 16、DEV-ALERT 1280 共 4（每页另有 `scroll-<k>-top<y>.png`）、PENDING 2、**新增 A-01-ROUTE 4**。每页有 `pages/<id>/mockup.png` 和 `measurements.json` |
| 沿用 B7 的 6 页 | `pages/DEV-ALERT-FILTERSCROLL-{1280,1920}-{125,150}-night`（4）和 `pages/DEV-ALERT-1920-{125,150}-night`（2）；每页附 `carried-from-b07.json` |
| manifest | `render-manifest.json`（all22 + route4 + 沿用 6 页；含输入 hash、PNG hash、浏览器版本、字体身份和逐页字形统计）、`render-manifest-all22.json`、`render-manifest-route4.json`、`render-manifest-default3.json` |
| 负对照 | `selftest-negative-controls.json`（PASS 13/13）；`selftest-r02-b07rule-sensitivity.json`（B7 旧规则下预期 FAIL） |
| 运行记录 | `runs/`、`runs-*.stdout/stderr.txt`、`ps-log.txt`、`pslog.sh` |

---

## 1. 用户裁定 1–8

### 1.1 DEV 视口保留现方案；FILTERSCROLL 作对比证据保留 [已验证]

- 源码不变，现方案就是 `variant=current`（筛选行固定在滚动区外）。
- FILTERSCROLL 4 页原样沿用 B7 的 PNG 和 measurements，没有重渲染，所以不属于本批的目视范围（按派单豁免）。
- 同属 B7 compare6 的 1920 现方案 2 页是 FILTERSCROLL 的并排基准，也一并原样沿用。这 2 页我用 Read 看过。
- 来源与 hash：每页的 `carried-from-b07.json`、`b07-source-hashes.txt`，以及 `render-manifest.json` 的 `carriedEntries`。复制后逐个比对，与 B7 一致。

| 页 | mockup.png sha256 | measurements.json sha256 |
|---|---|---|
| DEV-ALERT-FILTERSCROLL-1280-125-night | `6f1c1566ad2e3f4c6874ed294810ecac5cb2f9771111098baa93f5b632f2c8f7` | `c2f47415b712f95f973a5a8a7b7e8b3a763b9035d62ca16117925c24fd787195` |
| DEV-ALERT-FILTERSCROLL-1280-150-night | `cc2e7321dbaaf59e30e28717e55bbdfa23cb6da5f7107a2e9ff769ebe4eca166` | `1d76a420d73a54064cb8db8861b22ced741f36b60a6a8cd996a61398e49d162f` |
| DEV-ALERT-FILTERSCROLL-1920-125-night | `93dcf977928659e092e790cd4cf6b216aa39ef9bc0c71aaa2c287af60571468e` | `97547ace180fc357c83845505028e1cc221e9c2b40912c440723825336d6606a` |
| DEV-ALERT-FILTERSCROLL-1920-150-night | `e59c8690b3d88f185ab059dfe1c9329ccc50a114f017b401954f447f31c3c48c` | `e25f0e9e61c863a88c7daf7bffa2e3a7b6e06f88e66fa4ee38fb1e98d43468da` |
| DEV-ALERT-1920-125-night | `65dda5ccec8809f2a02229a7c41ad007a61b9f3826de00055111dc6b1d16b3a5` | `742bc78ab94f611984718e73adda953f34c5912d651564d3ef5724618c39dc05` |
| DEV-ALERT-1920-150-night | `033d0fa1d1a047fa23fe7825eb6d8c0c53fa8fce15cb945a14f6741a4f39a66f` | `602fa472c49636bcae7677418539862dc8d8a112f246317c9344e9036350803d` |

**注意。** 这 6 页是 b07 源码的产物，热修标签和余文仍是 17/15，“0.00”字级不涉及这些页。它们只用来比较筛选行放在哪里，不代表 b08 的字级。

### 1.2 接受 B7 箭头槽规则；对 R9d3.md:66“18px”的偏离与理由 [规则已获用户接受；应用已验证]

- 规则是 12px 水平箭头槽 + 矢量箭头（描边 2，色 `#9fcab8`），节点宽 `(W−16−24)/3`，适用于全部缩放和主界面/草稿两种路径卡。五个箭头始终全部画出。
- **偏离。** `sources/R9d3.md:66` 原文为“箭头18px/600，不省略箭头来省宽”。本规则在 100% 主界面卡中不再用 18px 文字箭头，改为在 12px 槽内画矢量箭头，所以不满足“18px”这个字面要求。
- **理由。**
  1. 三处锁定来源中有两处已经锁定 12 槽：`R9d4.md:51`（主界面 125/150，“水平箭头槽12”）；`R9d4.md:100` 和 `R9d.md:57`（草稿，“矢量箭头高度8，不用大字号文字挤入”）。只有 R9d3.md:66 的 100% 写了 18px。B7 实测 18px 字形墨迹宽 17.2px，放不进 12 槽。
  2. 600 字重不可用（以 400 显示），字形箭头还可能像 ✓ 一样回退到其他字体。矢量箭头不依赖字体。
  3. R9d3.md:66 要保护的是“不省略箭头来省宽”。五个箭头全部保留，这个意图得到满足。
- 用户已在 §7(b)2 接受这一偏离。本批没有改动规则，只把三种卡的参数整理到同一张表里。LAY 16 页与 B7 的 PNG 逐字节相同 [已验证]。

### 1.3 热修标签与余文改为正文角色 [已验证]

- 规范原文 `sources/R9d4.md:120`：“正文/数据标签 | 14/21 | 16/24 | 18/28 | 400”，列依次是 UI100/UI125/UI150。
- 落实为 UI150 **18/28**、UI125 **16/24**（`scene.js` `dev()` 中的 `bodyFs/bodyLh`）。只改“热修”和“/ 10 秒；修完暂停；维修不降温。”两处；金额仍是关键金额角色 20/28、18/28。
- 实测（`pages/DEV-ALERT-1280-*-night/measurements.json` `targets`）：

| 条件 | 热修 行盒 | 金额 行盒 | 余文 行盒 | 告警框 |
|---|---|---|---|---|
| UI150 | 18/28 [115,297.5,36,28] | 20/28 [179,298,32.03,28] | 18/28 [215.03,297.5,273.02,28] | [98,260,1148,84]，底 344 |
| UI125 | 16/24 [110,273,32,24] | 18/28 [168,270.5,28.83,28] | 16/24 [200.83,273,242.69,24] | [93,235,1158,76]，底 311 |

- **是否放得下。** 能放下。热修行底边在 UI150 为 325.5（告警框底 344），在 UI125 为 297（告警框底 311）。墨迹全部在行盒和父容器内（`inkInParent=true`）。余文宽 273/243，远小于告警框宽。8 张 DEV 1280 页（含 4 页 day/night 首屏）`gatingPass` 全部为 true，所以不需要启用现有的换行或增高规则。
- 目视：8 张 DEV 首屏和 12 张滚动帧中，热修行都完整清晰。

### 1.4 收入卡“0.00”改为关键金额/数值角色 [已验证]

- 规范原文 `sources/R9d4.md:124`：“关键金额/数值 | 16/24 | 18/28 | 20/28 | 600，等宽数字”，列依次是 UI100/UI125/UI150。A-INCOME-PENDING 页是 1280/UI100，所以取 UI100 列 **16/24**。600 字重仍以 400 显示（现存字体门槛）。
- 实测：`income-total` 行盒 [1221.97,169,33.03,24]，墨迹 [1222.77,175.35,31.42,11.87]，`inkInLine`、`inkInParent`、`inkVisible` 都为 true。
- 为放下 24 行高，第二行行框从 top34/h21 改为 top34/h24，状态行从 top58 移到 top60（h20），卡高仍是 88（`R9d3.md:46` 的 `[964,134,303,88]`），卡底留 8。
- 渐变像素核验最大偏差 1/255，y621 分隔线像素 (59,83,92) 与期望相等。
- 至此“—”和“0.00”都按关键金额角色显示 16/24，B7 遗留的“0.00 用哪个角色”待决项按用户裁定关闭。
- 新增的 A-01-ROUTE 125/150 页中，“0.00”按同一角色取 18/28、20/28。

### 1.5 整行规则保留；更正“首屏内容与 B6 相同”[已验证]

- 规则不变：首屏滚动视口的下沿不切文字行。由于滚动条已经画出，用户接受首屏下方的空带。
- **更正。** B7 report §2 R01 写的“首屏内容与 B6 实际‘完整可见’的内容相同”**只在 1280@150 成立，在 1280@125 不成立**：
  - 1280@150：B6、b07、b08 首屏完整可见的文字都是 13 项。
  - 1280@125：B6 首屏有 19 项，其中包括“剩余寿命”行的值“0 秒”（B6 `pages/DEV-ALERT-1280-125-night/measurements.json` 约 8484–8503 行，我已读过这几行；该行标签“剩余寿命”在 B6 中也不完整）。b07 和 b08 都只有 18 项，止于“120 热量（超温）”。整行规则先在第 4 台设备行收缩，收缩后下沿又切到“剩余寿命”行，于是再次收缩，整个“剩余寿命”行被移出首屏（V7 R9d8-B07-R01）。
  - 代价：首屏少一行详情，滚动区与 dock 之间多出约 34px 空带（UI125 滚动区 [93,375,1158,215]，比 B6 少 26）。滚动 151px 后，该行在第 2 帧完整可见（`scroll-1-top151.png`，已目视）。
- 本批的首屏统计改为“全部文本节点”口径（R05），1280 两种缩放下数值不变（13 / 18）。

### 1.6 B4 不可用原因与按钮的分组间距 [取值是设计决定，待审；几何已验证]

**取值：原因紧贴自身按钮 6px（`REASON_GAP`），原因与下一个按钮之间 16px（`GROUP_GAP`），普通按钮之间仍是 8px（`DOCK_GAP`）。**

理由：
1. **6** 采用规范已有的最小按钮间距 token：`R9d3.md:53` 中 A-03 三按钮“间距6”，`R9d4.md:42` 中 A-03“等分 (卡宽−12)/3、间距6”。原因和自己按钮的距离不大于相邻按钮的距离，读起来属于这个按钮。
2. **16** 是 dock 按钮间距 8（`R9d4.md:41/44`“间距8”）的 2 倍，也大于 `R9d4.md:32`“左信息到按钮组前留12”这个信息区到按钮组的间距。组间距 16 和组内 6 之比约 2.7:1，按邻近原则形成两组：“逐座升级 + 原因”一组，热修单独一组。
3. 不加底框或分隔线。dock 空间足够（UI150 整行占到 x719，dock 右端 1246），额外边框会让禁用说明看起来像可点击的控件。

实测（`measurements.json` `rects`）：
- UI150：逐座升级 [286,613,108,45]，止于 394 → 原因 [400,613,216,45]，间距 6 → 热修 [632,613,87,45]，间距 16。
- UI125：逐座升级 [261,624,96,40]，止于 357 → 原因 [363,624,190,40]，间距 6 → 热修 [569,624,78,40]，间距 16。

几何与 B7 相同，只是把字面量改成了命名常量，并把取值依据写入 `GEOMETRY.candidate.upgrade.spacing`。**[待审]** 这是我选定的值，规范没有专门针对“禁用原因”的 token。

### 1.7 主界面路径卡 UI125/150 补渲染 [已验证]

新增 4 页：`pages/A-01-ROUTE-1280-{125,150}-{day,night}/`。4 页 `gatingPass` 全部为 true，全部门槛项为 0；4 张 PNG 都已目视。

**路径卡（证据对象），依据 `R9d4.md:51` 和 `:38`：**

| 项 | UI125 | UI150 |
|---|---|---|
| 卡矩形（内卡 x/w，`R9d4.md:38`；路径 y266/h176，`R9d4.md:40`） | [954,266,316,176] | [946,266,324,176] |
| 节点宽 (W−16−24)/3 | 92 | 94.67 |
| 标题 y8/h28 | 18/28 | 20/28 |
| 上排 y40/h56，下排 y108/h56 | ✓ | ✓ |
| 名称 / 状态（各 28 行框） | 18 / 14 | 20 / 16 |
| 水平箭头 12×10（4 个） | 例如 [1055,330,12,10] | 例如 [1049.66,330,12,10] |
| 竖箭头，槽 y96/h12，两端各留 2 | [1211,365,12,8] | [1209.66,365,12,8] |
| 箭头与节点交叠 `nodeOverlaps` | 全空 | 全空 |
| 字体 | 258 个字形全部为 PingFangSC-Regular | 同左 |

结论：B7 的 12 槽 + 矢量箭头规则在 UI100（A-INCOME-PENDING）、UI125、UI150（A-01-ROUTE）的主界面路径卡，以及 UI150 草稿卡（LAY）上都能放下，没有交叠，也没有裁字。

**上下文（不是新的设计提议）：**
- 外壳矩形取自 `R9d4.md:22-36`：顶栏 56、导航 64、状态栏 32（y688）、工具条 52、地图 [64,108,880/872,580]、右栏 [944/936,56,336/344,632]。
- 收入卡、概况卡、固定动作的行框取自 `R9d4.md:40/50/52`，字级取自 `R9d4.md:118-126`。文案全部沿用 A-INCOME-PENDING 页。
- 以下几点是为了能渲染而做的简化，不作为设计提议 **[待审]**：
  - 顶栏和导航内部仍是 100% 的字号与块宽，没有按 `R9d4.md:24` 的 125/150 最小块宽重排。
  - 工具条按钮用 14px 字和 4px 内边距，以便在锁定宽度 72 内放下“场地总览”。
- **[待审] 两处约定：**
  - 卡内子元素按 CSS 绝对定位相对卡的 padding box 定位，即在 1px 边框之内。因此路径节点的绝对 y 比“相对卡顶”多 1px。B7 的 LAY 草稿卡和 100% 主界面卡采用同一约定。
  - 主界面节点状态沿用 B6/B7 100% 卡的“正常”。`R9d4.md:51` 列出的主界面语义是“健康、缺少、风险”，状态词是否改为“健康”需要 PM 确认。本批不改文案。

### 1.8 1920 DEV 字级本轮不处理 [限制，保留]

`R9d4.md:128` 规定“1920@125/150 正文 18/26、20/28”。本批的 1920 页（沿用 B7 的 4 页）仍是 1280 信息页的字级，没有套用这一条，几何也是 B7 推导的，仅供对比。按用户裁定，正式提 1920 DEV 设计之前必须套用。done.json 的 `notDone` 同样保留了这一项。

---

## 2. V7 低级问题 R02–R05

### R02 blockParent 可能漏报 —— 改了实现，也补了负对照 [已验证]

- **实现。** 无边框、无背景的 flex/grid 子项，只有在“内容定宽”时才跳过：它的 content-box 宽度与自身内容范围（`Range.selectNodeContents` 的外接宽）相差不超过 1px。这正是 B6/B7 要规避的那类缺陷：子项被块化后随文字变宽，用它当参照容器永远报不出溢出。固定宽、被拉伸或被压缩的子项不再跳过，文字溢出它时会报 `inkOutsideParent`。
- **负对照**（`selftest-negative-controls.json`，PASS 13/13）：
  - `fixedFlexItem_overflow`：宽 500 的 flex 容器内放一个固定宽 60px 的子项，子项里放超宽文字，**被报出**。
  - `contentSizedFlexItem_noFalsePositive`：内容定宽的子项**不误报**。
  - 原有的 `parent_dataInk_逐座升级不可用`（按钮内块化 span）仍然报出。
- **敏感性证明。** 用 B7 的旧规则跑同一组夹具（`check-r02-b07rule.mjs` → `selftest-r02-b07rule-sensitivity.json`，exit 4），结果 `fixedFlexItem_overflow=false`，其余项不变。这说明旧规则确实会漏报，新负对照能区分新旧规则。
- **对真实页面的影响。** 参照容器变得更近。例如 DEV 设备表中固定宽 48/80 的占地、状态 `span` 现在直接作为参照，顶栏 `.brand`、导航项也成为参照。最终 26 页 `inkOutsideParent` 仍全部为 0。
- **残余。** 判据只看水平方向的“内容定宽”。被 `align-items:stretch` 拉高的子项，纵向仍以它自身为参照。纵向溢出另由行盒检查（`inkOutsideLineBox`）和部分裁剪检查覆盖。

### R03 console 的 file: URL 提示 —— 归为已知噪声，不进门槛 [已验证]

- 每次用 `file://` 打开 scene.html，Chromium 会输出 1 条 console error：“Unsafe attempt to load URL file:///…scene.html… 'file:' URLs are treated as unique security origins.”。B6 和 B7 也有这条（V7 已核对）。
- 本批把它匹配到 `knownNoise`，`errors` 中只保留非噪声条目。最终 26 页 `errors=0`，`knownNoise=1`（`render-manifest.json` `counts`）。原始全集保留在每页 measurements 的 `errorsAll` 中。
- 它**不进门槛**。我认为这条提示只与本地 file: 源的同源策略有关，与布局无关 [推断]。

### R04 `.cardrow1/.cardrow2` nowrap —— 改为可换行 [已验证]

- 第一行：名称可以在行内折行，右端短状态保持不折行（`flex:none`），不会被挤小。
- 第二行：`flex-wrap:wrap`，金额组（图标 + 数值，自身仍 nowrap、不拆开）和占地放不下时，占地换到下一行。
- 行高改为 `min-height:28px`，卡改为 `min-height:96px`，内容多时卡增高。全部不缩字、不省略，符合 `R9d.md:45`。
- 现有数据都放得下，LAY 16 页 PNG 与 B7 **逐字节相同**（逐个比对 sha256）。
- **[推断]** 超长名称的换行效果本批没有用夹具渲染验证，只做了样式层面的修改。是否需要补一个“长名称”夹具，交审查判断。

### R05 覆盖限制 —— 两项都补了，残余限制如下 [已验证]

- **遮挡取样点。** 原来取墨迹 ∩ 视口的中心，现在取墨迹真正可见部分（墨迹 ∩ 视口 ∩ 所有裁剪祖先，`visInk`）的中心。部分可见的行不会再取到裁剪区外的点。
- **帧可达。** 原来只看 `[data-ink]` 元素盒，现在看滚动区内全部非空文本节点，按每个文本节点的逐行 range 矩形判断是否完全落在滚动区 client 框内（`scrollEvidence.method`）。8 张 DEV 1280 页 `neverFullyVisibleInAnyFrame` 都为空。
- **仍有的限制：**
  - 帧可达用的是行矩形（advance × 行盒），不是墨迹。墨迹在行盒内、墨迹不超过 advance 0.5px 由门槛 `inkOutsideLineBox`、`inkPastAdvance` 另行保证（均为 0），所以“行矩形可见”可以推出“墨迹可见”，误差不超过 0.5px [推断]。
  - 遮挡仍只取 1 个点，`pointer-events:none` 的元素（sprite、地貌）不参与命中。“文字被 sprite 遮住”仍然测不出来；本批页面没有文字压在 sprite 上（目视）。
  - 帧可达只针对 DEV 的 `#device-scroll`。LAY 建筑列表、草稿列表的滚动可达性没有做逐帧证明，它们的首屏外内容计入 `inkFullyHidden`（LAY 每页 76，与 B7 相同）。
  - 交集小于等于 0.5px 的细缝仍会被归为“完全隐藏”（V7 已指出）。
  - `<input>` 的 placeholder 仍无法测量（`reported.notMeasurable`）。
  - 墨迹来自 canvas `measureText` 的字体度量，不是逐像素扫描。
  - 负对照跑在合成 DOM 上，只证明检测器会报错，不证明真实页面每个元素都被覆盖。尚未做负对照的类型：多重嵌套裁剪、sprite 遮挡、placeholder。

---

## 3. 渲染与目视

| # | 命令 | 结果 |
|---|---|---|
| 0 | `python3 -I prepare.py` ×2 | 第 1 次 prepare.py 的修改被我自己的断言拦下，没有写入，所以仍按 b07 版本号生成；第 2 次修改后重新生成。最终 inputs.json 与 B7 只差 `version` 和 `derivedFrom`（JSON 等值比较） |
| – | `timeout 200 node … --selftest` | **未启动 node**：zsh 没有 `timeout` 命令，exit 127。已记入 ps-log。之后依靠脚本内置的 300s 总超时 |
| 1 | `node render.mjs --selftest` | PASS 13/13，exit 0 |
| 2 | `node check-r02-b07rule.mjs --selftest` | 敏感性检查：预期 FAIL（`fixedFlexItem_overflow=false`），exit 4 |
| 3 | `--run run1-default3` | 3 页，3/3 gatingPass |
| 4 | `--all --run run2-all22` | 22 页，22/22 gatingPass。LAY 16 页与 B7 逐字节相同，DEV 4 页和 PENDING 2 页有变化 |
| 5 | `--route --run run3-route4` | 4 页，4/4 gatingPass |

- 共 5 次 node 运行，没有因失败而重试渲染。run1 的 3 页与 run2 同 id 页 hash 完全相同。run2 与 run3 的 `inputHashes` 相同（`build_manifest.py` 有断言）。
- **目视 [已验证]：**
  - 本批渲染的 26 张 mockup.png 都用 Read 实际看过。其中 LAY night U3、DEV 1280@150 night、PENDING guide-on 看的是 run1 版本，与最终文件 hash 相同（cmp 一致）；其余 23 张看的是最终文件。
  - DEV 滚动帧：12 张非首帧全部直接看过（1280@125 day/night 各 2 张，1280@150 day/night 各 4 张）。首帧 top0 是 mockup 的复制件。
  - 沿用的 1920 现方案 2 页已看过。沿用的 FILTERSCROLL 4 页及其滚动帧没有看，按派单豁免。

## 4. 不变与边界

- 字体 fallback 不变；600 → 400 仍是开放门槛。
- 不涉及 COVER125/150，没有使用产品截图，不改经济、金额或文案语义。
- LAY、DEV、PENDING 的几何候选沿用 B7，仍**未批准**。32 项几何 FAIL、C2-DEV-SHARED-ACTION、C2-OPS-MONEY-VISIBILITY 本批**都未处理**。
- 这是 HTML/CSS 合成图，不是 Godot 运行画面。字体只代表 macOS PingFang SC Regular 下的布局，不关闭许可、Windows、发布字体门槛。地图、地貌、G1 美术沿用研究资产，未获用户批准。

## 5. 已验证 / 推断 / 待审 汇总

- **已验证**
  - 1.1 沿用页的 hash。
  - 1.3 和 1.4 的字级与行盒，热修行能放下。
  - 1.5 的首屏计数与更正。
  - 1.6 的几何。
  - 1.7 的 4 页门槛、箭头与节点几何。
  - R02 的实现、负对照和敏感性。
  - R03 的分类。
  - R04 下 LAY 与 B7 逐字节相同。
  - R05 的两项实现。
  - 26 + 12 + 2 张 PNG 的目视。
- **推断**
  - R03 的噪声与布局无关。
  - R04 超长名称的换行效果（未用夹具验证）。
  - R05 行矩形与墨迹之间不超过 0.5px 的误差推理。
- **待审**
  - 1.6 的 6/16 取值。
  - 1.7 的“正常”与“健康”用词、1px 边框坐标约定，以及上下文区的简化（顶栏 100% 内部、工具按钮 14px）。
  - 1.8 的 1920 字级（已定为后续必做）。
