# R9d8-b11-20261109-v1：相对 batch-10（R9d8-b10-20261109-v1）的逐条差异

状态：review-candidate。设计者不自批，也不宣称 32 项几何 FAIL 已解决。

- B10 目录原样保留，本批没有写入 B10。复制前，B10 全部文件（不含 claude-output.jsonl，共 255 个）的 SHA256 记在 `b10-source-hashes.txt`；收尾时重新计算并 diff，结果完全一致（`B10-UNCHANGED`）。
- B10 源文件副本在 `b10-copy-baseline/`（scene.html、scene.js、scene.css、inputs.json、prepare.py、render.mjs、selftest.html、build_manifest.py、build_done.py、compare_b09.py、pslog.sh），可以直接 `diff -u b10-copy-baseline/scene.js scene.js` 对比。
- 依据：用户决定 `R/decisions/2026-11-08-r9g14-followups-offscreen-render.md` §10、§11；B10 审查 `R/research/2026-11-09-r9d8-batch10-independent-review/`（R01、R03、R04）；EXP-04 规则 `D/pending-design-r9d8/sources/R9d4.md` §4/§5、`R9d2.md` §2。

## A. 第 1 项：600 角色同步（§11.3，R9d8-B10-R04 已决）

| # | 文件:位置 | b10 | b11 | 依据 |
|---|---|---|---|---|
| A1 | scene.js `pending()` 第 126 行（经营概况三行） | 数值 `line(v,14,21)`，400 | `line(v,14,21,'','',true)`，600 = 思源 Medium；标签仍是 400 | 决定 §11.3；R9d4.md:52（125/150 已是“数值同字号600”） |
| A2 | scene.js 第 127 行 | — | 新增注释 | — |
| A3 | 钱包金额（scene.js `chrome()` `.wallet`）、游戏名“能源工厂”（`.brand`） | 400 | **不变，仍 400** | 决定 §11.3 |
| A4 | 其他 600 角色 | — | **不变** | 决定 §11.3 |

与决定冲突的其他位置：**没有发现**。复核过的相关位置（都没有改）：
- 顶栏研究点“0”是 400，与钱包同属顶栏资源块，决定没有点名，保持现状。
- LAY 采购卡“当前余额 980”等金额是 600。它们是卡内关键金额（R9d4.md:124），不是顶栏钱包，不在决定范围内。
- A-01 125/150 的概况数值在 b10 已经是 600（scene.js `mainHi()`），与本次统一后的 100% 一致。

## B. 第 1 项：selftest 夹具（V10 R03）

| # | 文件 | 变更 |
|---|---|---|
| B1 | render.mjs | 新增共享函数 `facesLoaded(faces, family)`。页面门槛 `sourceHanFacesNotLoaded` 与 selftest 用同一函数，避免“自检对、门槛另写”的偏差 |
| B2 | render.mjs selftest | 正对照 `w6_fixture_600_uses_Medium`：`class="w6"` 文字（“六百字重夹具”）的计算字重必须是 600，实际字面全部是 SourceHanSansCN-Medium，且不被 fontFaceMismatch 报出 |
| B3 | render.mjs selftest | 负对照 `w6_negative_wrongFace_reported`：另设 `@font-face SHSCNWRONG`，把 weight 600 指向 Regular 文件。600 文字（“六百错面对照”）必须被 fontFaceMismatch 报出（期望 Medium，实际 Regular）。实测报出 6 个字形 |
| B4 | render.mjs selftest | 负对照 `loadedCheck_negative_missingFace_fails`：`@font-face SHSCNMISSING` 的 600 指向不存在的文件。`facesLoaded(...,'SHSCNMISSING')` 必须为 false，且该 face 的状态必须是 `error`。实测状态为 error，检查返回 false |
| B5 | render.mjs selftest | `font_control_text_uses_SourceHan` 排除上面两条 600 夹具文字（它们单独检查），其他文字仍必须全部是 Regular |

结果：selftest 共 20 项（b10 17 项 + 3 项），20/20 PASS；敏感性矩阵 6/6 吻合。

## C. 第 2 项：EXP-04 设计候选

| # | 文件 | 变更 |
|---|---|---|
| C1 | scene.js | 新增 `EXP_G`（R9d4.md:158-163 六组合定值）、`expPreview()`、`drawExpPreview()`、`exp04()`；`kind==='EXP'` 分派 |
| C2 | scene.js | `BAL` 常量：顶栏钱包值在 EXP 页取 fixture 余额 400，其他页仍是 980（输出不变，对照页逐字节相同可证）。钱包字重仍是 400 |
| C3 | scene.js | 预览地貌：terrain-production-v3 F01 day 五层先在原生 2000×1200 画布合成，再一次性高质量缩放到预览尺寸。逐层分别缩放时，互补的硬边层在拼接处会露出底色，形成暗色接缝（run3/run4 实际出现过） |
| C4 | scene.css | 新增 `.exp-modal`（surface.modal R9d4.md:137）、`.expline`、`.exp-preview`、`.exprow/.expcap/.expval`、禁用主按钮（R9d4.md:146）、`.focusring`（R9d4.md:146） |
| C5 | prepare.py | 从只读内容合同 `product/energy-factory-art-p2-r2/content/formal-f1-content-1.0.1/fields.json`、`technology.json` 读取 F01-E1（41 格、unit_C 12、cost_C 492、technology_requires T1-01）、T1-01 名称和 mask zone 1 的 41 个格子，写入 `inputs.json.exp04`，并断言 `cost = unit × cells`。sources 增加这两个文件以及 R9d4.md、R9d2.md、PR3 两张原图的 hash。版本号改为 b11 |
| C6 | render.mjs | `--exp`：6 个变体（1280/1920 × 100/125/150，day），其中 1280@100 带 guide=on 背景。KEY.EXP 有 16 个关键矩形 |
| C7 | render.mjs | EXP 页截图后，删除背景，只保留 `#exp-mask` 和 `#exp-modal`，再跑一遍同一检测器（b09 规则）。EXP 页的 `occludedText` 和 `neighbourInkOverlaps` 两个门槛用这一遍的结果。原因：背景文字被遮罩盖住是设计本意，会被计为“遮挡”，也会与弹窗文字“重叠”。全页数值保留在 measurements 和 `reported.backgroundUnderMask` 中（1280 页为 55–60 / 3–9，1920 页为 0 / 0）。另增 modalOnly 的 keyNotContained、inkOutsideParent、inkPartiallyClipped 三项门槛 |
| C8 | render.mjs | `--pending`：两张 PENDING 页，加上 A-01-ROUTE-1280-125-day 作为未改动对照 |
| C9 | 新增 `exp04/` | `exp04-diff.json`（17 条）、6 张候选副本、3 张对照拼图、`sheet.mjs`、`sheets.json`、`_sheet-*.html`（拼图输入页） |
| C10 | 新增 | `compare_b10.py` → `weight-impact-b10-b11.json`；`build_manifest.py`、`build_done.py` 按 b11 重写；删除复制来的 `compare_b09.py`（本批不用，原件仍在 `b10-copy-baseline/`） |

## D. 没有改动的内容

- 其他 31 张 b10 页面（LAY 16、样例 2、A-01-ROUTE 另 3 张、DEV 6、FILTERSCROLL 4）没有重渲染：它们用到的场景代码没有变。对照页 A-01-ROUTE-1280-125-day 重渲染后与 b10 逐字节相同。
- 几何：所有 b10 页面的卡矩形、行框和节点宽度都不变；PENDING 两页的 `[data-rect]` 没有变化（weight-impact-b10-b11.json `rectChanges` 为空）。
- 文案、金额、经济值、规则语义不变。EXP-04 的数值全部来自内容合同，没有改。
- COVER125/150 没有扩大：背景地图仍沿用 b10 的 75%，没有改缩放。
- 没有用产品截图做设计来源，产品截图只用来列差异。
- 卡框约定（b09）不变。
