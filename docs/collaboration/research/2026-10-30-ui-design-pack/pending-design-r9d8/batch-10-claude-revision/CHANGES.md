# R9d8-b10-20261109-v1 相对 batch-09（R9d8-b09-20261109-v1）的逐条差异

状态：review-candidate。设计者不自批，也不宣称 32 项几何 FAIL 已解决。

- B9 目录原样保留，本批没有写入 B9。复制前，B9 全部文件（不含 claude-output.jsonl，共 240 个）的 SHA256 记在 `b09-source-hashes.txt`；收尾时重新计算并 diff，结果完全一致（`B9-UNCHANGED`）。
- B9 源文件副本在 `b09-copy-baseline/`，可直接 `diff -u b09-copy-baseline/scene.js scene.js` 对比。
- 依据：用户决定 `R/decisions/2026-11-08-r9g14-followups-offscreen-render.md` §9、§10；字体锁定 `R/research/2026-11-09-font-lock-source-han-sans/fonts-manifest.json`；审查 `R/research/2026-11-09-r9d8-batch09-independent-review/`。

## A. 派单项

| # | 文件/位置 | b09 | b10 | 依据 |
|---|---|---|---|---|
| 1 字体 | 新增 `fonts/SourceHanSansCN-Regular.otf`、`fonts/SourceHanSansCN-Medium.otf`、`fonts/LICENSE.txt`（从 FL 原样复制，sha256 与 FL fonts-manifest 一致） | 无字体文件；`@font-face DesignRegular src:local('PingFangSC-Regular')`，body `DesignRegular,'PingFang SC',sans-serif` | scene.css：`@font-face SHSCN` 两条——CSS 400 → Regular.otf，CSS 600 → Medium.otf（Medium 的 usWeightClass 是 500，按决定 §10.2 承担 600 角色，所以 descriptor 写 600 以精确匹配）；body `font-family:SHSCN`，不再列 PingFang 或任何系统字体；`font-synthesis:none` 保留 | 决定 §9、§10.2 |
| 1 600 角色 | scene.js：`line()`/`money()` 增加第 6 个参数 `w6`，输出 `class="w6"`；`button()` 对 `primary` 类自动加 w6；scene.css 新增 `span[data-ink].w6{font-weight:600}` | 全部以 400 显示（“600 shown as 400”） | 600 角色清单见 report §1.2（卡标题、页/右栏标题、路径节点名、关键金额/数值、主按钮文字、建筑卡名称，以及两处推断项）。其余全部 400 | R9d4.md:122-125、:52；R9d3.md:63/65/86/119/129 |
| 1 注释 | scene.js 三处 “(600 shown as 400)” → “(600 = Medium face since b10)”；DEV repair 注释同步 | — | 只改注释 | — |
| 2 “✗”→“×” | — | 设计源（scene.js/css/html、inputs.json、render.mjs）中 “✗” 出现 0 次 | 无需改动。selftest 负对照的回退字形由 “✓” 改为 “✗”（U+2717，思源缺字，FL §6），那是检测器夹具，不是设计文案 | 决定 §10.3 |
| 3 重渲染 | render.mjs | — | 34 页全部重渲染（all22 + route4 + fixture2 + compare6），**没有沿用页**。FILTERSCROLL 4 页和 DEV-1920 2 页首次在 b09 检测器下重测 | 派单第 3 项 |
| 4 字宽影响 | 新增 `compare_b09.py` → `font-width-impact.json`；`row-gap-changes.json`、`right-slack-min.json` | — | 见 report §4 | 派单第 4 项 |
| 5 600 观感 | 新增 `crop_sheet.mjs` → `hierarchy-600/*.png`、`crops.json` | — | b09/b10 并排 2 倍裁切 7 张 | 派单第 5 项 |
| 6 卡框约定 | — | W = 外框宽，CSS = 规范值 − 1 | **不变** | 决定 §10.4（R9d8-B09-R01 已关闭） |

## B. 渲染器、生成与运行

| # | 变更 |
|---|---|
| C1 | render.mjs：`VERSION='R9d8-b10-20261109-v1'`。`fontIdentity()` 按每个文字节点的计算字重给出期望字面（600 → SourceHanSansCN-Medium，其他 → SourceHanSansCN-Regular），输出 `fontFaceMismatch`、`nonSourceHan`、`glyphTallyByCssWeight`；取代 b09 的 `nonPingFangRegular` |
| C2 | render.mjs 门槛：`nonPingFangRegularGlyphRuns` 换成 `fontFaceMismatchGlyphRuns`，并新增 `sourceHanFacesNotLoaded`（document.fonts 中 SHSCN 400 与 600 两个 face 都必须是 loaded）。每页记录 `fontLoadEvidence`（faces、`document.fonts.check('400/600 16px SHSCN')`、body 字体族、font-synthesis） |
| C3 | render.mjs selftest：先打开 O 内的 `selftest.html`（file: 基址，让 scene.css 的相对字体 URL 能解析）再 setContent；新增 `fontFaces_loaded_SHSCN_400_600`、`font_control_text_uses_SourceHan`；回退对照改名为 `fontFallback_missingGlyph_U2717`。共 17 项。其他检测器（包括 b09 的参照链规则）没有改 |
| C4 | render.mjs `srcHashes` 增加两个字体文件 |
| C5 | prepare.py：`version`→b10，`derivedFrom`→b09，页面标题 b10；`inputs.json.font` 改为思源两字面记录（文件、sha256、usWeightClass、角色）、许可文件与 FL 路径；sources 中原 PingFang.ttc 换成三个 O/fonts 文件。inputs.json 其余键不变 |
| C6 | build_manifest.py 重写：合并三次运行；对照 FL 校验字体 hash；每页汇总字体使用证明（`fontUseProof`）；没有沿用页 |
| C7 | build_done.py 重写，生成 done.json |
| C8 | `pslog.sh` 原样复制。没有写 /tmp，所有脚本都在 O 内 |

## C. 没有改动的内容

- 几何：卡矩形、行框、节点宽公式、DEV dock / 滚动区、LAY 头部 / 地图候选，均不变。实测 34 页中 `[data-rect]` 的盒子没有一个比 b09 移动超过 0.5px（font-width-impact.json `rectChanges` 全为空）。
- 文案、金额、经济值、状态词不变。样例卡只出现在 `fixture=long` 页。
- COVER125/150 没有扩大，没有使用产品截图。
- 1920 DEV 字级（R9d4.md:128）、32 项几何 FAIL、C2-DEV-SHARED-ACTION、C2-OPS-MONEY-VISIBILITY 按派单保留为限制。
