# R9d8-b06-20261108-v1 相对 batch-05（R9d8-b05-20261106-v1）的逐条差异

状态：review-candidate，没有批准，不自批。B5 目录原样保留。复制前的 B5 七个文件 SHA256 记在 `b05-source-hashes.txt`，复制件放在 `b05-copy-baseline/`，可以直接 `diff` 对比。

锁定来源 SHA256（sources/ 目录）：R9d3.md `99dfb0e6…67c2`，R9d4.md `d9d72c51…bbd6`，R9d.md `95333140…ebe9c`；`_authoring/scene.js` `a65556ba…dbd6`。

## A. B05-F01：回到锁定 token

| # | 文件 | B5 | b06 | token 出处 |
|---|---|---|---|---|
| A1 | scene.css `.navitem.active` | 整圈 1px `#ecbd77`，r6，底 `#23363d`，字 `#edc37e` | `border:0; border-left:2px solid #E5B16D; border-radius:7px; background:#213039; color:#EFBD76` | R9d3.md §1.3 第 67 行：“活动导航 radius7、底 `#213039`、文字 `#EFBD76`，左2px金色边 `#E5B16D`” |
| A2 | scene.css `.income`，scene.js `incomeGradient()` | `linear-gradient(110deg,#223c38,#172b30)` | 按组件实际 rect 计算局部端点 P0=(0,0.32h)、P1=(w,0.68h)。303×88 时 CSS 角度 95.9688°，渐变线长 310.508，色标 `#223C38 2.928px` → `#172B30 307.580px`。`background-origin:border-box`，即局部坐标含边框。色标外由 CSS 自然钳制。边框 1 `#496B66`，r7 | R9d4.md §4 第 130 行（局部坐标、端点和方向固定、连续插值）；第 138 行 `surface.income`（“端点局部(0,0.32) `#223C38` → (1,0.68) `#172B30`，投影线性、区间外钳制”，1 `#496B66`，r7） |
| A3 | scene.js `route()` 状态字色 | `#abd7bb` | `#A8D6B4` | R9d3.md §1.3 第 66 行“状态字 `#A8D6B4`” |
| A4 | scene.css `.arrow`（100% 主界面路径卡） | 16px，行高 18 | 18px，行高/盒高 24，在槽内居中。字重仍是 Regular 400（见 D1） | R9d3.md §1.3 第 66 行“箭头18px/600，不省略箭头来省宽” |

## B. 渲染后发现并修正的问题（每次修正都有重渲染记录）

| # | 问题（实测证据） | b06 修正 | 依据 |
|---|---|---|---|
| B1 | run1 中 DEV 和 PENDING 的“建造”导航图标是破图。B5 写的是 `ic('build')`，但 inputs 里没有 `icon-build`，`missingImages=1`。B5 本身也有这个问题，只是从未渲染过 | 改为 `ic('land')` | `_authoring/scene.js` 第 22 行 `navs=[['land','建造'],…]`；R9d3.md §1.2 第 30 行“地图页‘建造’保留叠层地块图标” |
| B2 | run1 中 PENDING 路径卡的 18px “→/←” 字形墨迹宽 17.21px，B5 的水平槽只有 12px，墨迹压到两侧节点各 2.6px。“↓” 也压到节点 | 只改 100% 主界面路径卡：水平箭头槽 12→18，节点宽 `(303−16−36)/3=83.67`，“↓” 在两排之间居中。卡矩形 `[964,232,303,164]` 不变 | R9d3 §1.3 规定了箭头 18px，但没有锁定 100% 时的槽宽。改宽是设计推断，等待审查 |
| B3 | run1 中 LAY 草稿路径卡（UI150）箭头墨迹也压到节点（16→18px 文字箭头无法放进锁定的 12px 槽） | 只改 LAY 草稿路径：用矢量 SVG 箭头。水平箭头 12×10，与锁定槽 12 等宽；竖箭头 12×8，高度等于锁定的 8。描边 2px，颜色 `#9fcab8` 沿用 B5 | R9d4.md §3 第 100 行（“中间竖箭头y86/h8…水平箭头槽12”）；R9d.md 第 57 行“行间箭头8（矢量箭头高度8，不用大字号文字挤入）…两条水平箭头槽各12” |
| B4 | run7/run8 新加的“关键元素与父 .box 容器”检查发现：DEV 固定操作条有 1px 上边框，按钮从 y614/625 开始、高 45/40，底边 659/665 超出 dock 盒 1px。B5 声称的“最终底 664/658”因此少算 1px | `.dock` 的 `border-top` 改为 `box-shadow:0 -1px 0`，分隔线画在 dock 盒外上方 1px。按钮正好落在候选 dock 矩形 [98,613,1148,45] / [93,624,1158,40] 内，底边 658/664，与状态栏的净距 8 成立 | R9g11 几何请求和 B5 候选自身声明的数值 |
| B5 | 同一检查发现：LAY 底部“检查并应用”超出 `bottom-actions` 盒右侧 1px。B5 按外宽 1256 右对齐，忽略了 panel 的 1px 边框 | 三个按钮按内框 1254 右对齐，x 依次为 658/846/1078（实测外坐标 671/859/1091），整体左移 2px。宽度 180/224/176 和间距 8 不变 | R9d.md 第 26、30 行：固定底部动作区 `[12,620,1256,88]`，“右对齐…按钮间8px” |

## C. B05-F02：取证升级（render.mjs 重写，scene.js 只加标记）

| # | 变更 |
|---|---|
| C1 | 关键元素完整 containment：元素必须完全落在视口 [0,0,1280,720] 内，并完全落在所有 overflow≠visible 祖先的可见 client 区内（滚动容器按当前 scrollTop）。run7 起还要求完全落在最近的父 `.box` 内。每页的关键 id 列表见 render.mjs 中的 `KEY` |
| C2 | 逐实际行盒：对文本节点逐字调用 `Range.getClientRects()`，按 top 分行，每行单独 `measureText`。每行输出 lineBox、inkBox（含横向 actualBoundingBoxLeft/Right）、advance，并检查：墨迹是否超出行盒、是否越过 advance 边界、是否超出父块容器内框、是否被裁剪或离屏 |
| C3 | 邻接交叠：检查可见文字墨迹与文字墨迹、文字墨迹与 icon 之间的两两相交（排除同一元素） |
| C4 | 平台字体：对**全部** `[data-ink]` 节点调用 `CSS.getPlatformFontsForNode`（不再只取前 16 个），按 `data-target` 单列目标字串：`lay-title`、`lay-footprint`、`lay-price`、`lay-legend`、`dev-alert-title`、`dev-repair-label`、`dev-repair-amount`、`dev-repair-rest`，以及所有 `action-*` 按钮文字 |
| C5 | DEV 热修金额：`money()` 新增可选参数 fs/lh，热修金额显式设为同行正文角色（UI150 为 17px/25px，UI125 为 15px/23px），computed style 实测见 measurements `targets`。B5 是 `font-size:inherit`，祖先没有显式字号（独立预审推断会落到 16px 默认值）。显式化**不改金额或文案** |
| C6 | DEV 滚动可达证据：滚动帧重叠 64px，从 0 到最大值逐帧截图（`scroll-<k>-top<y>.png`），统计每帧完全可见的文字（按索引去重），输出 `neverFullyVisibleInAnyFrame` |
| C7 | PENDING 收入卡渐变像素核验：取 12 个空白点，把 PNG 像素与按 token 公式算出的期望色比对 |
| C8 | 负对照自测 `--selftest`：构造视口外元素、被裁剪元素、窄按钮溢出、过小行高、两段互相重叠的文字、自动换行、斜体越过 advance 七种情形，所有检测器都必须报出，结果写入 `selftest-negative-controls.json` |
| C9 | 运行纪律：`page.setDefaultTimeout(30000)`，总超时 240 秒后 `process.exit(3)`。每次运行写入 `runs/<run>/`，最新结果复制到 `pages/<id>/`，所有轮次都保留 |
| C10 | prepare.py：版本号改为 `R9d8-b06-20261108-v1`，新增 `derivedFrom`，并由 inputs 生成 scene.html（B5 没有生成脚本）。除 version/status/derivedFrom 外，inputs 与 B5 逐键相同（146 个资产和 18 个源文件 hash 全部未变）。已验证方法：去掉这三个键后做 JSON 等值比较 |
| C11 | 新增 `diffbox.mjs`：用 headless Chromium 比较两轮渲染的像素差，输出变化包围盒 |

## D. 没有改动的内容（边界声明）

- D1 字体：没有改动。仍为 `PingFangSC-Regular` 400，`font-synthesis:none`。R9d3 规定的路径名称 600、箭头 600 和主数值 600 仍以 Regular 呈现，不伪造粗体（对应 11-03 决定下的 fallback 边界，发布字体门槛仍未关闭）。
- D2 几何候选：没有改动。LAY150 头 [308,76,616,68] 和地图 [308,152,616,460]；DEV dock 和滚动区 [93,375,1158,241] / [98,412,1148,193]；外框 top70/84、nav72/80、foot48/54。这些均沿用 B5，仍是**未批准的候选**。
- D3 内容：金额、文案、经济数据、8 设备演示链、待结算语义（—、0.00、等待首次结算）都没有改动；不涉及 COVER；没有使用产品截图。
