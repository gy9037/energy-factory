# R9d8 batch-09 小修订报告（R9d8-b09-20261109-v1）

状态：**review-candidate**。设计者不自批，也不宣称 32 项几何 FAIL 已解决。本轮落实用户 2026-11-09T09:10 的裁定（`decisions/2026-11-08-r9g14-followups-offscreen-render.md` §8 第 3 条），对应派单第 1–6 项。下一步应由未参与设计的审查者复核，再由统筹做限定复核。在此之前不得交产品接入。

- **角色。** R9d8 接续设计执行者，在新 Claude 会话中接续 batch-08（0828ed89），没有用 --resume。不是产品实现者、审查者或统筹。session 以 `launch.json` 的 `session_requested`（6ad72355-d5a5-484d-bfea-dc7bde33718b）为准。
- **回执。** `acceptance.json`，接受时间 2026-11-09T01:14:17Z。
- **运行环境。**
  - 只用 Playwright headless Chromium：`chromium.launch({headless:true, ignoreDefaultArgs:['--hide-scrollbars']})`，浏览器 153.0.8010.12，deviceScaleFactor 1。
  - 没有使用可见浏览器、Godot/游戏、GUI、联网、npm install、git，也没有杀进程。
  - 每次 node 运行前后都把 `ps -axo pid,command | grep -i -E 'chrom|godot'` 写入 `ps-log.txt`（例外见 §2 的两次语法检查），最后另有一次 final-check。快照里 chrom 只有用户自己的 Google Chrome 和 WPS 进程，本批 headless Chromium（headless_shell / ms-playwright）的残留命中 0 次。
  - **如实说明：** final-check（2026-11-09T01:28:47Z，本批全部渲染结束后）出现 `Godot --headless` pid 84306，路径 `product/energy-factory-art-p2-r2/.tools/godot-macos`，`--path /tmp/r9g14b5-rt --script tests/formal/ft10_12slot_runner.gd`。它不是本会话启动的，**推断**属于同时进行的 R9g14 第五批任务（决定 §8 第 2 条）。我没有启动、触碰或终止它；之前所有快照中都没有它。
- **写入范围。** 只写 O。所有脚本都在 O 内，没有写 /tmp。B8 未改动，复制前后的 hash 都核对过，见 §5。

标记：**[已验证]** 有本批文件、测量或 PNG 直接支撑；**[推断]** 由已验证事实推出，没有独立实测；**[待审]** 需要审查者、PM 或用户裁定。

---

## 0. 交付物

| 类 | 路径（相对 O） |
|---|---|
| 设计源 | `scene.html`（由 prepare.py 生成）、`scene.js`、`scene.css`、`inputs.json`、`prepare.py`、`render.mjs` |
| 差异 | `CHANGES.md`；B8 基线副本 `b08-copy-baseline/`；`b08-source-hashes.txt` |
| 本批渲染 28 页 | LAY 16、DEV-ALERT 1280 共 4（每页另有 `scroll-<k>-top<y>.png`）、PENDING 2、A-01-ROUTE 4、**新增 LAY 样例页 2**（`LAY-01-1280-150-{night,day}-U3-fixture-long`）。每页有 `pages/<id>/mockup.png` 和 `measurements.json` |
| 沿用 6 页 | `pages/DEV-ALERT-FILTERSCROLL-{1280,1920}-{125,150}-night`（4 页）和 `pages/DEV-ALERT-1920-{125,150}-night`（2 页）。从 B8 复制，B8 原样沿用自 B7。每页附 `carried-from-b08.json`，B8 留下的 `carried-from-b07.json` 也一并保留 |
| manifest | `render-manifest.json`（all22 + route4+fixture2 + 沿用 6 页；含输入 hash、PNG hash、浏览器版本、字体身份），以及 `render-manifest-all22.json`、`render-manifest-route4+fixture2.json`、`render-manifest-default3.json` |
| 证据 | `inset-evidence.json`（第 2 项）；`selftest-negative-controls.json`（15/15）；`selftest-rule-sensitivity.json`（四规则矩阵，第 4、6 项） |
| 运行记录 | `runs/`、`runs-*.stdout/stderr.txt`、`ps-log.txt`、`pslog.sh` |

---

## 1. 派单第 1–6 项

### 1.1 主界面路径卡状态词改为“健康” [已验证]

**依据（原文）：**
- `R9d4.md:51`：“健康、缺少、风险是主界面真实语义；草稿另见§3。”
- `R9d3.md:59`（100%）：“缺少/健康/风险均来自实际状态。”
- 草稿另行核对 `R9d4.md:110`：“节点状态 **‘齐全’ / ‘缺少’**……不得在草稿中写‘可放置’‘正常’暗示即时建造资格/真实健康。真实已建设设备明细的健康状态仍可称正常，不能全库替换。”

**逐处改动（全部 2 处源码）：**

| # | 位置 | 改前 | 改后 | 影响页面 |
|---|---|---|---|---|
| 1 | `scene.js:69` `route()` 默认参数 `states`（主界面 100% 路径卡由 `pending()` 调用，未传参） | '正常' | '健康' | A-INCOME-PENDING guide-off / guide-on，每页 6 个节点 |
| 2 | `scene.js:146` `mainHi()` 调用 `route([cx,266,cw,176],false,…,'mainhi')` | '正常' | '健康' | A-01-ROUTE 125/150 × day/night，每页 6 个节点 |

**有意不改的地方：**
- 草稿卡 `layout()` 中 `route([932,76,336,152],true,'齐全')` 仍是“齐全”，即 LAY 16 页加样例 2 页。
- DEV 设备表的“已建 / 热损坏”是设备状态列，不是路径卡状态词。按 `R9d4.md:110`“设备明细……不能全库替换”，不改。
- LAY 预测卡的“非结算 · 零级健康估算”是固定文案，不是状态词，不改。

**实测：** 6 张主界面页 measurements 中的节点状态文本集合都是 {'健康'}，LAY 页是 {'齐全'}。6 张 PNG 已目视，节点下排的字都是“健康”，字宽与“正常”相同（2 字），没有裁切。

### 1.2 1px 卡片边框坐标约定，修正左 8 / 右 6 不对称 [实现与数值已验证；约定的选取 待审]

**约定（写入 `scene.js:2-6` 注释和 `GEOMETRY.cardConvention`）：**
- 卡矩形 `[x,y,W,H]` 是**外框**，含 1px 边框。
- 规范中以“相对卡顶/卡左”给出的偏移和内距，都**从外框边量起**，1px 边框计入该偏移。
- 节点宽公式 `(W−16−24)/3` 中的 **W 是外框宽**。
- CSS 绝对定位相对 padding box，所以实现中 **CSS 值 = 规范值 − 1**（`CARD_BORDER=1`、`bb(v)=v−1`）。

**为什么用外框口径，而不是 padding box 口径（W−2）：** 规范给出的几组合计只有在外框口径下才闭合。
1. `R9d.md:57`：“节点每行52……行间箭头8……上下padding各5与上下边框各1，合计152”。28+52+8+52+5+5+1+1=152，标题 y = 边框 1 + padding 5 = 6，与 `R9d4.md:100`“标题y6”一致，说明 y 从外框顶量起。
2. `R9d4.md:100`：“标题y6 … 下排y94/h52；上下余6”。94+52=146，152−146=6，上下各余 6，只有外框口径才对称。若改为 padding box 口径，上余 6、下余 4。
3. `R9d4.md:101/102`：预测“…y134/h24；底余2”，134+24+2=160；采购“撤销新增y174/h24；底余2”，174+24+2=200。两张卡的外框高正好是 160 和 200。
4. `R9d.md:59`：“上下padding各1、上下边框各1，合计160”，同样把边框算在合计内。
5. 横向：`R9d4.md:100`“左右padding8 … 三列宽 (W−40)/3”与 `R9d4.md:51`“padding8 … (卡宽−16−24)/3”中，只有把 8 从外框边量起，8+3·cw+24+8=W 才成立。外框口径可以原样保留规范公式，不用改成 W−2。
6. 旁证：B7/B8 `GEOMETRY.candidate` 记录的 LAY 草稿头第一行就是 `[316,80,600,31]`，即外框 x308+8、y76+4。B8 实际渲染在 [317,81]，b09 实测为 **[316,80]**，与记录一致（`pages/LAY-01-1280-150-night-U3/measurements.json` ink `lay-title`）。

**适用范围：** 设计包内所有按规范行框排布的卡，即路径（草稿 / 主界面 100% / 主界面 125·150）、预测、采购、收入（100% / 125·150）、概况（100% / 125·150），以及草稿头两行。

**不适用：**
- 无偏移的贴边布局：`bottom-actions` 右对齐（R9d.md:30 只写“右对齐”）、palette/draft-list 流式列表。这些仍贴在边框内侧。
- DEV 页：内部是 B6 authoring 的 CSS padding，不是规范行框，本轮没有改。

**修后数值（`inset-evidence.json`，来自 measurements `cardInsets`，DOM 实测）：**

| 页（缩放） | 卡外框 | 节点宽 | 上排 左/右（外框） | 下排 左/右（外框） | padding box 左/右 |
|---|---|---|---|---|---|
| A-01-ROUTE UI125（day、night） | [954,266,316,176] | 92 | 8 / 8 | 8 / 8 | 7 / 7 |
| A-01-ROUTE UI150（day、night） | [946,266,324,176] | 94.656 | 8 / 8.016 | 8 / 8.016 | 7 / 7.016 |
| A-INCOME-PENDING UI100（off、on） | [964,232,303,164] | 87.656 | 8 / 8.016 | 8 / 8.016 | 7 / 7.016 |
| LAY 草稿 UI150（16 页 + 样例 2 页） | [932,76,336,152] | 98.656 | 8 / 8.016 | 8 / 8.016 | 7 / 7.016 |
| *对照 B8（按 B8 公式计算）* | 同上 | (W−40)/3 | **9 / 7** | **9 / 7** | **8 / 6** |

- 24 张页的 `maxAbsLeftMinusRight` ≤ **0.016px**，B8 是 2px。0.016 是 1/64px（Chromium LayoutUnit），小数节点宽（如 94.667）在布局时量化后留下的残差。
- **如实说明：** measurements 里页面内的旗标 `route.leftEqualsRight` 用 0.01px 容差，所以小数宽的 20 页为 false，只有 125 的 4 页为 true。该旗标原样保留，没有改；`inset-evidence.json` 另用 1/64px（按 3 位小数取 0.016+0.0005）判定，24/24 为 true。
- 其他卡的内距也按同一口径实测：
  - LAY：预测、采购行左右 8/8，h3 y=2；草稿头第一行 8/8、y=4，第二行 y=35。
  - ROUTE：收入、概况行左右 8/8，y 分别为 8/36/72 和 40/72/104，与 R9d4.md:50/52 原值相同。
  - PENDING：收入行左右 **11/11**（R9d3.md:64 padding 11）、y 9/35/61；概况 h3 12/12（R9d3.md:64 普通卡 padding 12）。
- **几何影响 [已验证]：** LAY 16 页、PENDING 2 页、ROUTE 4 页的卡内子元素整体左上移 1px，路径节点宽按外框口径重排。卡矩形本身没有动。22 页 PNG 都有变化，全部目视通过。
- **[待审]** 选外框口径是我的设计判断。它与规范合计一致，并保留了规范公式原文。如果 PM 倾向 padding box 口径（W−2，左右 8/8 落在边框内），需要另行裁定；那样 LAY 纵向会变成上余 6、下余 4。

### 1.3 长建筑名 + 大金额样例 [已验证]

- **样例（测试数据，不是产品文案或经济数值）：** 名称“样例：超长建筑名称换行测试用高压直流换流站”（21 字），金额 `12345678901234`（14 位），占地“L 形 · 3 格”，状态“未解锁”。
- 页面：`pages/LAY-01-1280-150-night-U3-fixture-long/` 和 `…-day-U3-fixture-long/`，在真实 LAY palette 几何 [12,76,288,400] 中渲染。
- 为了不让滚动区下沿切到半行而污染证据，列表只保留选中卡和样例卡。
- 实测（night，day 相同）：

| 对象 | 矩形 | 行数 | inkInParent / inkVisible / inkInLine |
|---|---|---|---|
| 样例卡 `#fixture-card` | [21,261,255,150]，`contained=true`，相对 palette 溢出 0 | – | – |
| 名称（`.cardrow1` 第一项） | [78,268,133,84] | **3**（“样例：超长建筑 / 名称换行测试用 / 高压直流换流站”） | 3 行全部 true |
| 右端状态“未解锁” | [227,296,42,28] | 1，不折行（`flex:none`） | true |
| 金额组（`.cardrow2`） | [102,352,143.09,24]，右端 245 < 卡内右沿 269 | 1，金额组不拆开 | true |
| 占地（`.cardrow2` 换到第二行） | [78,376,90.38,28] | 1 | true |

- 卡由最小高 96 增高到 150，卡底 411，列表视口底 437，没有被切。
- 两页的 `gatingPass` 都为 true；`neighbourInkOverlaps`=0、`occludedText`=0、`inkFullyHidden`=0。
- 名称所在 span 是固定宽（被压缩）的 flex 子项。新规则下它的参照链为 `SPAN > cardrow1`，两级都包含墨迹。
- 2 张 PNG 已目视：名称三行、状态在右端、金额一行、占地另起一行，没有溢出或遮挡。
- **限制：** 只覆盖 UI150 草稿 palette。没有覆盖主界面卡和 LAY 草稿头第一行（`draft-first`，`white-space:nowrap`）的超长名称。后者按 `R9d4.md:106` 属于“大整数……needs-PM”一类，本批没有处理。

### 1.4 R9d8-B08-R01：检测器盲区“固定子项宽于容器” [已验证]

- **修实现（`render.mjs:72-82`）。** b09 参照链 = b08 reference，再逐级加入外层容器（外层同样按 b08 规则查找），直到当前参照不再是无边框、无背景的 flex/grid 子项为止。墨迹必须落在链上**每一个**成员的 client 框内。
  - 链的终点就是 b07 规则停下的位置，所以 b09 检查的是 b08 reference ∪ b07 reference 的超集。
  - 其他检查（行盒、advance、裁剪、遮挡、重叠、key 包含）都没有改。
- **负对照（`selftest-negative-controls.json`，b09 下 PASS 15/15）。** 新增 `fixedItemWiderThanContainer`：宽 100 的 flex 容器内放一个固定宽 300px 的子项，子项内放 160px 文字。文字在子项内，但超出容器。b09 能报出。
- **敏感性（`selftest-rule-sensitivity.json`，同一 DOM 依次用四种规则测量）：**

| 对照 | b09 | b08 | b07 | noskip | 能区分 |
|---|---|---|---|---|---|
| `fixedItemWiderThanContainer`（R01） | **T** | F | T | F | b08、noskip |
| `fixedFlexItem_overflow`（B7-R02） | **T** | T | F | T | b07 |
| `contentSizedFlexItem_overflowContainer`（R04，新增） | **T** | T | T | F | noskip |
| `parent_dataInk_逐座升级不可用` | **T** | T | T | F | noskip（B6 缺陷类） |
| `parent_nonDataInk_非标注文字溢出` | T | T | T | T | 不区分 |
| `contentSizedFlexItem_noFalsePositive` | T | T | T | T | 不区分，只防误报 |

  - `allExpectationsMet=true`。
  - `nonParentDetectorCountsIdenticalAcrossRules=true`：其他检测器的计数在四种规则下完全相同（行盒 1、advance 1、部分裁剪 3、遮挡 2、重叠 1），说明这次修改没有影响其他检查。
- **真实页面。** 28 页 `inkOutsideParent` 全部为 0。链实际生效的位置（参照链长度 > 1 的文本节点数）：DEV 1280 每页 21 个（设备表 `SPAN > device-row`、`brand > top`、`navitem > nav`），PENDING/ROUTE 每页 5 个（`brand`、`navitem`），样例页 1 个（`SPAN > cardrow1`）。
- **重试如实记录。** selftest 第 1 次 exit 4。b09 本身 15/15 PASS，但我写的期望表把“noskip 下 `逐座升级不可用` 应为 true”写错了。按钮内的 span 被块化后是内容定宽的 flex 子项，从不跳过的规则会停在 span 上，因此报不出，这正是 B6 缺陷类。我只更正了期望值（加注说明），检测器代码没有改，第 2 次 exit 0。第 1 次的输出保存在 `runs/selftest1-*.json`。

### 1.5 R9d8-B08-R03：上下文引用行号 [已验证]

以下逐条对照 `sources/R9d4.md` 原文复核：

| 出处 | 内容 | B8 引用 | 实际行 | b09 处理 |
|---|---|---|---|---|
| 状态栏 32（y688）、顶栏 56、导航 64、工具条 52；125/150 时间块/金币块/研究点块最小宽 | “两种UI比例均：顶栏56、左导航64、底部状态栏32（y688）、地图工具条52。……125/150时间块最小宽220/244……” | `:24`（B8 report.md:134、scene.js:30） | **:15** | scene.js:35 注释改为 :15；mainHi 头注释改为 :15 |
| 内卡 x954/w316、x946/w324 | “125内卡x954/w316；150内卡x946/w324（左右各10，分隔线包含在外壳）” | `:38`（B8 report.md:114/118） | **:36**（:38 是 §1.2 表头） | mainHi 注释、`GEOMETRY.condition.source` 改为 :36 |
| 外壳矩形（地图 / 右栏） | A-01 125 行“[944,56,336,632] … [64,108,880,580]”，150 行“[936,56,344,632] … [64,108,872,580]” | `:22-36`（B8 report.md:131） | **:19-20**（:22-28 是 A-05/A-02/A-03/A-11 行） | 改为 :19-20 |
| 工具条内部布局 | “工具条左信息区padding12，第一行24高……宽30/72/30/58、间距8，高36” | :32 | :32 ✓ | 不变 |
| 三卡卡位 | “A-01/A-05（两比例同）| 收入 y128/h128 | 路径 y266/h176 | 概况 y452/h184 |” | :40 | :40 ✓ | 不变 |
| 行框 | 收入 :50、路径 :51、概况 :52 | :50/:51/:52 | ✓ | 不变 |
| 字级表 | “正文/数据标签 14/21 16/24 18/28” … “地图注记” | :118-126 | :118-126 ✓（表头 :118，数据 :120-126） | 不变 |
| §1.1 / §1.2 范围 | – | `:22-36 (§1.1), :38-52 (§1.2)`（B8 scene.js:133） | §1.1 = :11-32，§1.2 = :34-56 | `GEOMETRY.condition.source` 改为逐项行号 |

- B8 的 report.md 和 CHANGES.md 是只读的，没有修改。以上更正以本表为准。
- 本批 scene.js 中其余引用也抽查过：R9d3.md:49/53/55/59/63/64、R9d4.md:32/41/42/48-54/98-102/110/120/121/124、R9d.md:45/57/59，都与原文相符。

### 1.6 R9d8-B08-R04：contentSizedFlexItem_noFalsePositive [已验证]

两件事都做了：
1. **写明它只防误报。** 它在 b09/b08/b07/noskip 四种规则下都为 true，不能作为新旧规则不同的证据（`selftest-rule-sensitivity.json` `expected.contentSizedFlexItem_noFalsePositive.note`，`selftest-negative-controls.json` `passRule`）。
2. **补一个能区分的对照。** 新增 `contentSizedFlexItem_overflowContainer`：内容定宽的 flex 子项（`flex:none`，宽度等于文字）放在宽 80 的容器内，文字宽 160。“跳过内容定宽子项”这一条款让参照落到容器上，所以能报出（b07/b08/b09 为 T）；从不跳过的规则以子项自身为参照，报不出（noskip 为 F）。
   - **说明：** 在 b07 与 b08 之间，这一条款是共有的，所以本对照区分的是“有没有这条”，不区分 b07 与 b08。b07 与 b08 的差异由 `fixedFlexItem_overflow` 区分，b08 与 b09 的差异由 `fixedItemWiderThanContainer` 区分。

---

## 2. 渲染与目视

| # | 命令 | 结果 |
|---|---|---|
| – | `node --check render.mjs`；`node -e new Function(scene.js)` | 只做语法检查，不启动浏览器。**这两次运行前漏记 ps 快照**，事后补记了说明和运行后快照（ps-log.txt 中 “NOTE: two node syntax checks”） |
| 0 | `python3 -I prepare.py` | inputs.json 与 B8 只差 `version` 和 `derivedFrom` |
| 1 | `node render.mjs --selftest` | b09 检查 15/15 PASS；敏感性期望表有 1 项写错，exit 4（见 §1.4） |
| 2 | `node render.mjs --selftest`（只更正期望值） | PASS 15/15，矩阵全部吻合，exit 0 |
| 3 | `--run run1-default3` | 3/3 gatingPass |
| 4 | `--all --run run2-all22` | 22/22 gatingPass |
| 5 | `--route --fixture --run run3-route4-fixture2` | 6/6 gatingPass |

- 共 5 次浏览器运行，渲染本身没有失败或重试。run1 与最终同 id 页的 hash 相同。run2 与 run3 的 `inputHashes` 相同（build_manifest.py 有断言）。
- `render-manifest.json` counts：rendered 28、gatingPass 28、与 B8 **逐字节相同 4 页**（DEV 1280 四页，滚动帧 12 张也相同）、有变化 22 页、新增 2 页。每页非噪声 console error 为 0；每页有 1 条 knownNoise（file: URL 提示，与 B8 相同）。
- 字体：28 页全部字形都是 PingFangSC-Regular（manifest `faceGlyphTally`），`nonPingFangRegularGlyphRuns` 为 0。
- **目视 [已验证]：** 本批渲染的 28 张 mockup.png 和 12 张 DEV 非首帧滚动帧（1280@150 day/night 各 4 张，1280@125 day/night 各 2 张）都用 Read 实际看过。DEV 首帧 `scroll-0-top0.png` 是 mockup 的复制件。DEV 的 16 张虽然与 B8 逐字节相同，但属于本批新渲染，所以也全部看过。
- **沿用的 6 页：** 没有重渲染，也没有重看。hash 与 B8 记录一致，见 §4。

## 3. 不变与边界

- 字体 fallback 不变，没有引入字体文件。600→400 仍是开放门槛。
- 不涉及 COVER125/150，没有使用产品截图，不改经济或金额。除第 1 项状态词外，不改文案语义。样例数据只出现在 `fixture=long` 页，并已标明是样例。
- LAY、DEV、PENDING 的几何候选仍**未批准**。32 项几何 FAIL、C2-DEV-SHARED-ACTION、C2-OPS-MONEY-VISIBILITY 本批**都没有处理**。
- 1920 DEV 字级（R9d4.md:128）、600 按 400 显示：按派单保留为限制。
- 这是 HTML/CSS 合成图，不是 Godot 运行画面。ROUTE 页的外壳上下文区（顶栏内部 100% 尺寸、工具按钮 14px）仍只是上下文，不是设计提议。

## 4. 沿用页清单（未重渲染，从 B8 复制）

| 页 | mockup.png sha256（与 B8 相同） | 原始来源 |
|---|---|---|
| DEV-ALERT-FILTERSCROLL-1280-125-night | `6f1c1566ad2e3f4c6874ed294810ecac5cb2f9771111098baa93f5b632f2c8f7` | B7 |
| DEV-ALERT-FILTERSCROLL-1280-150-night | `cc2e7321dbaaf59e30e28717e55bbdfa23cb6da5f7107a2e9ff769ebe4eca166` | B7 |
| DEV-ALERT-FILTERSCROLL-1920-125-night | `93dcf977928659e092e790cd4cf6b216aa39ef9bc0c71aaa2c287af60571468e` | B7 |
| DEV-ALERT-FILTERSCROLL-1920-150-night | `e59c8690b3d88f185ab059dfe1c9329ccc50a114f017b401954f447f31c3c48c` | B7 |
| DEV-ALERT-1920-125-night | `65dda5ccec8809f2a02229a7c41ad007a61b9f3826de00055111dc6b1d16b3a5` | B7 |
| DEV-ALERT-1920-150-night | `033d0fa1d1a047fa23fe7825eb6d8c0c53fa8fce15cb945a14f6741a4f39a66f` | B7 |

这 6 页仍是 b07 源码的产物，热修标签和余文仍是 17/15，测量用的是 b07 检测器，**b09 的 R01 参照链没有在这几页上运行**。它们只用来比较筛选行的位置。

## 5. B8 未改动核对 [已验证]

开工复制前，把 B8 的 10 个源文件和 `pages/` 下全部文件的 sha256 写入 `b08-source-hashes.txt`。收尾时重新计算并 diff，输出为空（`B8-UNCHANGED`）。

## 6. 已验证 / 推断 / 待审 汇总

- **已验证**
  - 1.1 两处改动与 6 页状态词。
  - 1.2 实现，以及 24 页左右内距（≤0.016px）。
  - 1.3 样例的换行、包含和门槛。
  - 1.4 实现、负对照、四规则矩阵、真实页 0 报。
  - 1.5 行号逐条复核。
  - 1.6 区分对照和标注。
  - 28 + 12 张 PNG 的目视。
  - B8 hash 未变。
- **推断**
  - 0.016px 残差来自 LayoutUnit 量化。依据是数值等于 1/64 的 3 位小数取整，没有读 Chromium 源码。
  - b09 参照链是 b07 与 b08 的超集。这是由代码结构推出的，四规则矩阵只在合成夹具上验证。
- **待审**
  - 1.2 选外框口径而不是 padding box 口径（设计判断，理由见 §1.2）。
  - 1.3 样例只覆盖草稿 palette，草稿头和主界面卡的超长名称属于 R9d4.md:106 的 needs-PM 范围。
  - 检测器仍未做的负对照类型：sprite 遮挡、多重嵌套裁剪、placeholder。
- **限制（按派单保留）**
  - 1920 DEV 字级。
  - 600→400。
  - 32 项几何 FAIL、C2-DEV-SHARED-ACTION、C2-OPS-MONEY-VISIBILITY。
