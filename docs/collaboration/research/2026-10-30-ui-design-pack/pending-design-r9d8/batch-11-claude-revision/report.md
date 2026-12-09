# R9d8 batch-11 报告（R9d8-b11-20261109-v1）：600 角色同步 + EXP-04 整页设计对照

状态：**review-candidate**。设计者不自批，也不宣称 32 项几何 FAIL 已解决。下一步应由未参与本批设计的审查者复核，再由统筹限定复核；在此之前不得交给产品接入。

- **角色。** R9d8 接续设计执行者，在新 Claude 会话中接续 batch-10（4e785d1f）。不是产品实现者、复验者、审查者或统筹，也没有参与 R9g14 实现或任何复验。session 以 `launch.json` 的 `session_requested`（78f1af1c-21f5-4792-af27-9cf5e9c0e8ef）为准，会话内没有独立核对。模型：claude-opus-5-5。
- **回执。** `acceptance.json`。
- **运行环境。** 只用 Playwright headless Chromium 153.0.8010.12，deviceScaleFactor 1：
  - render.mjs：`chromium.launch({headless:true, ignoreDefaultArgs:['--hide-scrollbars']})`；
  - exp04/sheet.mjs：`chromium.launch({headless:true})`。
  
  没有使用可见浏览器、Godot/游戏、GUI、联网、npm install 或 git，也没有杀进程。临时脚本和临时 HTML 都在 O 内，没有写 /tmp。
- **ps 记录。** 共 15 对前后快照，记在 `ps-log.txt`：
  - 浏览器运行 10 次，见 §3；
  - 有快照的语法检查 4 次（check-render-scene、check2–check4）。
  
  快照中没有 headless_shell / ms-playwright 残留，也没有 Godot 进程。**如实说明：** 有 3 次 `node --check`（语法检查，不启动浏览器）在第一次快照之前运行，另有 1 次 `node -e` 路径检查在 sheet 第 2、3 次尝试之间运行，这 4 次都没有前后快照。`ps-log.txt` 中已用 NOTE 行记下，属于纪律疏漏。
- **写入范围。** 只写 O。B10 前后 hash 一致（§5）。

标记：**[已验证]** 有本批文件、测量或 PNG 直接支撑；**[推断]** 由已验证事实推出，没有独立实测；**[待审]** 需要审查者、PM 或用户裁定。

---

## 0. 交付物（相对 O）

| 类 | 路径 |
|---|---|
| 设计源 | `scene.html`（prepare.py 生成）、`scene.js`、`scene.css`、`inputs.json`、`prepare.py`、`render.mjs`、`selftest.html`、`fonts/`（与 B10 副本及 FL 字体锁 hash 一致） |
| 差异 | `CHANGES.md`；B10 基线副本 `b10-copy-baseline/`；`b10-source-hashes.txt` |
| 第 1 项 | `pages/A-INCOME-PENDING-1280-100-night-guide-{off,on}/`、对照页 `pages/A-01-ROUTE-1280-125-day/`；`weight-impact-b10-b11.json`（脚本 `compare_b10.py`）；`selftest-negative-controls.json`、`selftest-rule-sensitivity.json` |
| 第 2 项 | `pages/EXP-04-{1280,1920}-{100,125,150}-day/`（mockup.png + measurements.json）；`exp04/exp04-diff.json`；`exp04/candidate-*.png`（6 张，与 pages 下逐字节相同）；`exp04/sheet-1280-100-day.png`、`sheet-1920-100-day.png`、`sheet-125-150-day.png`（原设计 \| 产品 \| 候选 对照拼图）；`exp04/sheets.json`；`exp04/sheet.mjs` |
| manifest | `render-manifest.json`（最终运行 run6-final：输入 hash 与当前文件一致、PNG hash、浏览器版本、字体文件 hash 与 FL 对照、每页字体使用证明）；各次运行 `runs/*.json`、`render-manifest-*.json` |
| 运行记录 | `runs-*.stdout/stderr.txt`、`ps-log.txt`、`pslog.sh` |

---

## 1. 第 1 项：600 角色同步（决定 §11.3）

### 1.1 改动 [已验证]

- **唯一的设计改动**在 scene.js `pending()` 第 126 行：100% 经营概况的三个数值（“8 台 / 售电优先 / 0”）从 400 改为 600（`class="w6"`，即思源 Medium）。标签“设备 / 经营策略 / 研究点”仍是 400。
  - 125/150 的 `mainHi()` 在 b10 已经是 600（R9d4.md:52），现在 100% 与 125/150 一致。
- **钱包金额与游戏名保持 400。**
  - 顶栏 `.wallet` 用 `money(BAL,18)`，没有 w6；
  - `.brand` 的“能源工厂”用 `line('能源工厂',18,24)`，也没有 w6。
  - 字体证明里，这两处文字节点的计算字重都是 400，实际字面是 SourceHanSansCN-Regular。
- **其他 600 角色不动。**
- **与决定冲突的其他位置：没有发现。** 列出来供审查者确认，都没有改：
  - 顶栏研究点“0”是 400，与钱包同在顶栏资源块，决定没有点名。
  - LAY 采购卡“当前余额 980”等是卡内关键金额（R9d4.md:124），用 600。它们不是顶栏钱包。

### 1.2 重渲染范围 [已验证]

- 只有 `pending()` 一行发生变化，因此只重渲染两张 PENDING 页（1280@100 night，guide off/on）。
- 另外重渲染 A-01-ROUTE-1280-125-day 作为未改动对照：结果与 b10 **逐字节相同**（render-manifest `b10SamePage.byteIdentical=true`）。这说明同一渲染器、同一字体下没有意外漂移，也说明 `BAL` 改写对非 EXP 页的输出没有影响。
- 其他 31 张 b10 页没有重渲染，理由见 CHANGES §D。

### 1.3 selftest 与 V10 R03 [已验证]

- 共 20/20 PASS（b10 17 项 + 新增 3 项），敏感性矩阵 6/6 吻合，otherSame=true，exit 0。第一次就通过。新增三项：
  - `w6_fixture_600_uses_Medium`（正对照）：w6 夹具的 6 个字形全部是 SourceHanSansCN-Medium，没有被报出。
  - `w6_negative_wrongFace_reported`（负对照，必须报错）：weight 600 指向 Regular 文件时，fontFaceMismatch 报出“六百错面对照”，`expected=SourceHanSansCN-Medium`，`postScriptName=SourceHanSansCN-Regular`，6 个字形。
  - `loadedCheck_negative_missingFace_fails`（负对照，必须失败）：600 的文件不存在时，face 状态是 `error`，共享函数 `facesLoaded()` 返回 false。页面门槛 `sourceHanFacesNotLoaded` 用的就是这个函数，因此负对照覆盖了实际门槛代码，不是另写一份。

### 1.4 字体证明（照 B10 方法）[已验证]

方法与 B10 相同：
- 每页 `document.fonts` 中 SHSCN 400/600 两个 face 都是 loaded；
- `check('400/600 16px SHSCN')` 都为 true；
- 再用 CDP `CSS.getPlatformFontsForNode` 逐节点核对：计算字重 600 的节点只能是 Medium，400 的只能是 Regular。

9 页结果（render-manifest `pages[].fontUseProof`）：

| 页 | 400 → Regular 字形 | 600 → Medium 字形 | mismatch | 非思源 |
|---|---:|---:|---:|---:|
| A-INCOME-PENDING guide-off | 212 | 46 | 0 | 0 |
| A-INCOME-PENDING guide-on | 248 | 56 | 0 | 0 |
| A-01-ROUTE-1280-125-day（对照） | 210 | 46 | 0 | 0 |
| EXP-04 1280@100 | 422 | 107 | 0 | 0 |
| EXP-04 1280@125 / @150 | 386 | 97 | 0 | 0 |
| EXP-04 1920@100 / 125 / 150 | 176 | 51 | 0 | 0 |

- 每页 glyph 统计只有 `400:SourceHanSansCN-Regular` 和 `600:SourceHanSansCN-Medium` 两类。
- PENDING 页的 600 字形比 b10 多 7 个，正好是“8 台”（2）+“售电优先”（4）+“0”（1）。

### 1.5 字重变化的宽度、换行与溢出（按 V10 R01：左右余量分开比较）[已验证]

脚本 `compare_b10.py` → `weight-impact-b10-b11.json`。方法：
- 按（文字，出现序号）配对；
- 左余量与右余量分别取各自的最小值，不再取两侧中的较小者；
- 同时列出只在 B10 中有、或只在 B11 中有的文字（两个方向都查）。

| 文字（14px，400 → 600） | 宽 b10 → b11 | 左余量 b10 → b11 | 右余量 b10 → b11 | 参照框 |
|---|---|---|---|---|
| 8 台 | 24.906 → 25.141（+0.235） | 254.74 → 254.50 | 1.050 → 0.963 | metric [976,450,279,32] |
| 售电优先 | 56.000 → 56.000（0） | 223.45 → 223.38 | 0.644 → 0.630 | metric [976,486,279,32] |
| 0 | 7.781 → 7.984（+0.203） | 271.92 → 271.67 | 0.697 → 0.662 | metric [976,522,279,32] |

- **换行变化：0。行盒矩形变化：0。只在一侧出现的文字：0。** 两张 PENDING 页结果相同。
- **右余量小于 1px 是右对齐的结果，不是贴边。** 数值放在 `justify-content:space-between` 行的右端，墨迹右缘到内容框右缘只隔字形侧边距，b10 中本来就是 0.64–1.05px。Medium 让右余量减少不超过 0.09px，墨迹仍在框内。
- **门槛与 reported 计数与 b10 完全相同**：inkOutsideParentContentBox 0、canvasDomAdvanceMismatchOver1px 0、inkFullyHidden 0；gating 全 0。
- **同行间距：** 标签到数值的最小间距是 167.6px（“经营策略 | 售电优先”），远大于 8（R9d4.md:104）。脚本列出的最小值 4.9px 是“— | /秒”，这是金额和单位的组内间距，不是标签与数值，b10 中也一样。
- **结论：需修正：无。**

---

## 2. 第 2 项：EXP-04 整页设计对照

对照表：`exp04/exp04-diff.json`，共 17 条。每条包括 id、原设计、产品现状、图据、建议走向、理由、依据文件:行。

图据：
- 原设计 `pages-r3/EXP-04/mockup.png`（1280/100/day）、`mockup-1920-100-day.png`；
- 产品 P7 day 六张（`.../suite-r3r9g14b7-r2/jobs/r3s1-shot-{1280,1920}-day/screens/EXP-04-*-{100,125,150}-day.png`，sha256 记在 exp04/sheets.json）。

8 张图都实际看过；night 不需要，没有看。产品截图只用来列差异，**不是设计来源**：候选的文案、尺寸和色值来自 R9d4 §4/§5、R9d2 §2、用户决定和内容合同。候选与产品一致的地方，是因为产品实现的也是这些规则。

**V5E (a)–(h) 在 P7（第七批）中全部仍然存在。** [已验证：逐张目视]

| id | 主题 | 建议走向 | 一句话理由（依据见 json） | 标记 |
|---|---|---|---|---|
| EXP-a | 标题“扩建 E1 · 资金不足”、字重 | 改设计向产品靠 | 带包号是真实标题格式，有测试锁定（expansion_dialog.gd:480；ui_r3_s1_runner.gd:1752）；600 = Medium（R9d4.md:123，§10.2，r3_style.gd:239-245）；原图粗体来自旧字体 | 已验证 |
| EXP-b | 右栏结构（状态、费用公式、余额、红色原因） | 改设计向产品靠 | 就是 R9d4.md:169 的右列顺序；R9d4.md:177 要求显示余额、费用和差额；41 × 12 = 492 来自 fields.json:43-49，设计只照写 | 已验证 |
| EXP-b2 | 只缺钱时“还差 92”重复 | **需用户决定** | 见 §2.2 | 待审 |
| EXP-c | 科技行“科技条件 · 已研究（单座一级改良）” | 改设计向产品靠 | 规则项，不由设计认定，只列依据：R9d4.md:177 把 EXP-04 定义为“资金不足且科技已满足”；:169 规定标签“科技条件”；:175 要求中文科技名；fixture 已研究 T1-01（ui_r3_s1_runner.gd:1736-1745）；名称见 technology.json:27-30。原图“尚未满足”对应的是 :178 的双条件状态 | 已验证（依据） |
| EXP-d | 底注 | 改设计向产品靠 | R9d2.md:39 已批文案，不恢复“迷雾”（:31-39、:52） | 已验证 |
| EXP-d2 | 1920 次要文字字号 | **需用户决定** | 见 §2.2 | 待审 |
| EXP-e | 预览（真实地貌 + 金色轮廓 + 两行说明） | 改设计向产品靠 | R9d4.md:165、:167 明确要求 | 已验证 |
| EXP-f | 按钮宽、暗金禁用、焦点环、字重 | 改设计向产品靠 | R9d4.md:171 规定宽 240/264/288，并要求不因“不可用”超宽；:146 给出禁用/焦点色值；:177 规定暗金禁用；§10.5 规定“（不可用）”写法；默认焦点在“返回”（expansion_dialog.gd:439）。产品文字观感轻是禁用字色对比低，字面已是 Medium | 已验证；观感原因推断 |
| EXP-g | 弹窗尺寸 / 1920 空白 / 1280@125·150 压顶栏 | 改设计向产品靠（维持 R9d4 §5 定值） | 产品六组合与 R9d4.md:158-163 一字不差（expansion_dialog.gd:50-53）；:7 写明 EXP 按本稿覆盖旧图尺寸。压顶栏 16/32px 发生在遮罩下，属于模态正常覆盖 | 已验证 |
| EXP-g2 | 按内容收高、不压顶栏的备选 | **需用户决定** | 见 §2.2 | 待审 |
| EXP-h | 背景（收入卡写法、教程条） | 改设计向产品靠 | R9d4.md:180 要求按真实调用现场，不为效果图补假背景 | 已验证（规则） |
| EXP-i（新增） | “Esc 返回”字号与颜色 | 改设计向产品靠 | 次要说明角色（R9d4.md:121）；:171 只定位置 | 推断 |
| EXP-j（新增） | 表格标签颜色 | **改产品向设计靠**（低） | R9d4.md:120“正文/数据标签”属于正文角色，没有规定弱化；本体系其他数据行标签都用正文色；产品用 muted（expansion_dialog.gd:341） | 推断 |
| EXP-k（新增） | 红色原因行金额写“92 金币”文字 | **改产品向设计靠** | R9d4.md:150 要求 EXP 金额用金币图标 + 数值；同一弹窗余额行已经是图标；Problems 是普通 Label（expansion_dialog.gd:185-189）。只改显示，不改语义。颜色 #ff8a7a → #efb5a6 为低优先级推断 | 已验证；颜色推断 |
| EXP-m（新增） | 状态行字号 | **改产品向设计靠**（低） | 产品用“正文 + 2”，R9d4 §4 没有这个角色；改用卡标题角色（R9d4.md:122、:128） | 推断 |
| EXP-n（新增，信息） | 125/150 状态栏缺“主题”段 | 只记录 | 已登记为 C2-R9g14S-STATUSBAR-THEME-MISSING-125-150，不属于本页 | 只记录 |
| EXP-o（新增，信息） | 产品测试注释过时 | 只记录 | ui_r3_s1_runner.gd:1749 写“no （不可用）”，实现在 price_button.gd:39-41 实际绘制；实现符合 §10.5 | 已验证 |

### 2.1 候选渲染 [已验证]

- **变体：** 1280/100、1280/125、1280/150、1920/100、1920/125、1920/150，均为 day。
  - R9d4 §5 本来就规定了这 6 个模态组合，所以没有越出体系。
  - COVER125/150 管的是地图覆盖缩放；背景地图仍是 b10 的 75%，没有扩大。
- **背景**（R9d4.md:180）：
  - 1280@100：A-INCOME-PENDING，带教程条；
  - 1280@125/150：b08 起的 A-01 高缩放外壳；
  - 钱包按 fixture 显示 400，字重 400。
  - **1920：本设计体系没有 1920 主界面设计**，所以遮罩下留空，不补假背景。这是限制，不是设计提议。
- **门槛：** 6/6 gatingPass。EXP 页的遮挡和重叠门槛用 modalOnly 那一遍的结果（CHANGES C7）。全页数值记在 `reported.backgroundUnderMask`，即背景被遮罩盖住的部分：1280 页 occluded 55–60、overlap 3–9；1920 页 0/0。
- **几何实测**（measurements `geometry.exp`）：

| 组合 | 可用高 | 右栏内容 | 左栏内容 | 压住顶栏 |
|---|---:|---:|---:|---:|
| 1280@100 | 380 | 316 | 347 | 0 |
| 1280@125 | 444 | 344 | 375 | 16px |
| 1280@150 | 460 | 372 | 403 | 32px |
| 1920@100 | 540 | 316 | 407 | 0 |
| 1920@125 | 604 | 344 | 441 | 0 |
| 1920@150 | 668 | 372 | 487 | 0 |

  右栏内容 316/344/372 与 R9d4.md:169 的“常规总高”一致。
- **修过的两处缺陷**（都在最终版之前）：
  - head/foot 条用了 `bb(0) = -1`，伸进了边框（run2 报 keyNotContained 2）。
  - 地貌层逐层缩放时出现暗色拼接线。原因是互补硬边层的 alpha 叠加，run3/run4 目视发现。现在先合成、再缩放一次。
- **目视：** 候选 6 张、PENDING 2 张、对照 1 张、拼图 3 张，共 12 张新 PNG，都用 Read 实际看过。
  - run2–run5 的中间版本也看过；最终 run6 的 PNG 与看过的版本逐字节相同。
  - exp04/candidate-*.png 是 pages 下的副本（hash 相同）。
  - 没有发现裁切、重叠、回退字形或换行异常。

### 2.2 弹窗尺寸建议（g）[已验证 / 推断]

- **建议：维持 R9d4 §5 六组合定值**，产品现状已经符合。
  - 1280@125/150 的弹窗上沿在 56px 顶栏之内（16/32px），但处在 `#030C12B8` 遮罩之下；模态打开时顶栏不可交互，这属于正常覆盖。
  - 1920 内容下方的空白，是定值为长科技名、双条件原因和滚动预留的高度（R9d4.md:169）。EXP-01/02/04 共用这一布局（R9d4.md:154）。
- **备选（EXP-g2，需用户决定）：** 按实测内容高收高。
  - 最小高度：1280 为 527/571/615。
  - 不压顶栏、也不压状态栏（y56–688）的写法可以是 1280@125 [80,72,1120,600]、1280@150 [40,60,1200,624]。
  - 代价：150% 的正文只余 9px；要改已批定值，并同步 EXP-01/02。这些数值是推算，没有渲染。

---

## 3. 运行记录 [已验证]

| # | 命令 | 结果 |
|---|---|---|
| 0 | `python3 -I prepare.py` | 146 个资产，26 个固定输入（新增内容合同 2 个、R9d4/R9d2、PR3 两张图） |
| 1 | `node render.mjs --selftest` | 20/20 PASS，exit 0 |
| 2 | `--pending --run run1-pending3` | 3/3 gatingPass |
| 3 | `--exp --run run2-exp6` | 0/6：head/foot 伸进边框，另有背景遮挡/重叠计入门槛。已修 |
| 4 | `--exp --run run3-exp6` | 6/6，但目视发现地貌接缝、1280@100 缺教程条。已修 |
| 5 | `--exp --run run4-exp6` | 6/6，接缝仍在（单次缩放不够）。已修 |
| 6 | `--exp --run run5-exp6` | 6/6，目视通过 |
| 7 | `node exp04/sheet.mjs` | 失败：about:blank 无法加载 file: 图片（重试 1） |
| 8 | 同上 | 失败：根目录层级多了一层，找不到图片（重试 2） |
| 9 | 同上 | 成功（重试 3，没有超过上限） |
| 10 | `--pending --exp --run run6-final` | 9/9；PNG 与 run1/run5 逐字节相同，作为最终 manifest 来源（只改了注释后重跑，以保证输入 hash 一致） |

- 浏览器运行共 10 次：失败 2 次（都是 sheet），另有 1 次门槛失败的渲染（run2）。
- 每次运行都有自设超时：render.mjs 300s，sheet.mjs 120s。
- 两次失败的 sheet 尝试，stderr 中有 EncodingError 记录（`runs-sheet.stderr.txt`、`runs-sheet-retry2.stderr.txt`）；其余运行的 stderr 为空。
- 钱包与游戏名的字体证明：例如 EXP-04-1280-100-day 中顶栏“400”和“能源工厂”的计算字重都是 400，字面是 SourceHanSansCN-Regular；PENDING 页的“980”同样如此。

## 4. 已验证 / 推断 / 待审

- **已验证：**
  - §1 全部：改动、钱包和游戏名保持 400、selftest 20/20 含 3 个新对照、9 页字体证明、宽度与左右余量对比、无换行/盒子/门槛变化、对照页逐字节相同。
  - EXP-04 (a)–(h) 在 P7 中仍然存在。
  - EXP-a/b/c/d/e/f/g/h/k 的规则行与源码行。
  - 6 张候选门槛通过、几何实测。
  - 12 张新 PNG 都看过。
  - B10 未改动。
- **推断：**
  - EXP-i/j/m 的角色归属。
  - EXP-k 的颜色。
  - EXP-f 中“观感轻是字色对比所致”。
  - EXP-h 中“首轮世界带教程条”。
  - EXP-g2 的备选数值（未渲染）。
  - 600 观感（本批没有再做并排图）。
- **待审：**
  - 三条需用户决定的项（见下）。
  - 对 PM/审查者：EXP-j/k/m 这三条“改产品向设计靠”是否采纳；1920 背景留空是否可以接受。
- **限制：**
  - 这是 Chromium 中的 HTML/CSS 合成图，不是 Godot 输出；字宽和观感要在产品接入时实测。
  - 1920 主界面背景不在本体系内。
  - 本批不处理：EXP-04 双条件状态（R9d4.md:178，需另补 fixture）、night 变体、32 项几何 FAIL、C2-DEV-SHARED-ACTION、C2-OPS-MONEY-VISIBILITY、1920 DEV 字级。
  - 字体证明没有覆盖 input placeholder（V10 R02，本批页面中没有 input）。

## 5. B10 未改动核对 [已验证]

开工前，把 B10 全部 255 个文件（不含 claude-output.jsonl）的 sha256 写入 `b10-source-hashes.txt`。收尾时重新计算并 diff，输出为空（`B10-UNCHANGED`）。PR3、_authoring、产品源码与证据、内容合同、sources 都只读。

---

## 需用户决定（候选按推荐一侧画）

1. **EXP-b2 只缺钱时，红色“无法购买：· 金币不足，还差 92”是否保留。** 它与余额行的“还差 92”重复。保留：与 EXP-01/双条件状态写法一致，缺什么一眼可见；去掉：右栏少两行。**推荐保留。**
2. **EXP-d2 1920 的次要文字（底注、预览说明、Esc 返回）用 12/14/16 还是 14/16/18。** 规则只定了 1920 的正文与卡标题。保持 12 时，1920@100 底注明显偏小；改为正文 − 2，与 1280 的比例一致，现有列宽容得下。**推荐 14/16/18。**
3. **EXP-g2 是否把 1280@125/150 弹窗按内容收高、不再压住顶栏（例如 [80,72,1120,600]、[40,60,1200,624]），1920 是否同步收高。** 收高的好处是不压顶栏、1920 空白少；代价是 150% 只余 9px，需要改已批 R9d4 §5 定值并同步 EXP-01/02。**推荐维持 R9d4 定值，不改。**
