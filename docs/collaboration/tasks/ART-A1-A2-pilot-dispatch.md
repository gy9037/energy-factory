# 美术 A1/A2 pilot：v005 35+10＋F01 夜地貌（派工）

状态：**A1/A2 pilot 统筹复核通过（限定；2026-10-22 08:42；未接产品）**。执行者：美术 Agent（Claude，Opus 5.5）；只做美术交付，不改产品。产物 `research/art-delivery-20261022/`：A1 35 SVG＋10 菜单、A2 3 文件两版 1600×900、10 预览；seal **71/0**（目录 72 文件），README 12,540B/SHA `b5f439f4…`、manifest 87,109B/SHA `b56dc70b…`；A1-fix 仅 6 张 G3 SVG 变、其余 39 张与 A2 未变。PM 形式首验 `research/2026-10-22-art-a1-a2-pm-review.md`（10,233B/SHA `8a2e4607…b35e`）、非作者复核 `research/2026-10-22-art-a1-a2-review.md`（12,512B/SHA `a6b3bbe4…7f03`）、G3 定向复核 `research/2026-10-22-art-a1-fix-review.md`（8,325B/SHA `b3cec1b4…ee2f`）、PM 关闭确认 `research/2026-10-22-art-a1-fix-pm-confirm.md`（4,901B/SHA `e1962c99…ca14`）、统筹复核 `research/2026-10-22-art-a1-a2-coordinator-acceptance.md`（6,442B/SHA `8e9ee289…511e`）。**用户 08:55 飞书“根据你的建议来”已定：A2 选 A、A1 固定镜头重排接受、菜单 100×100 昼/夜矢量、v005 暖光/v004 冷光先并存（接入实测 B04 超温角标后再定统一暖光）。** `decisions/2026-10-22-art-a1-a2-user-choice.md`；飞书确认 `om_x100b62a1bf139ca8cf0e2a94d6b388b`。**接入切片已派** `term_d1216ae3-a16b-4ed3-8d6e-ab4a7922835d`（`feature/ft10-art-integration`，起点 `7f389e4e`；派工 `tasks/ART-INTEGRATION-dispatch.md`）：A1 35→art_v005 40 项、A2 F01 夜地貌+夜主题、10 菜单资产登记（不接 UI）；5h 上限/2.5h 检查点；不改 v004/五 JSON/经济/schema/旧证据；不自我验收。不宣称 M2。
工作目录：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`（研究根；不要改 `P/src` 产品源）
产品只读参考：`P = R/product/energy-factory-formal-f1`

决定：`R/decisions/2026-10-22-art-a1-a2-pilot.md`（用户 07:27 飞书“根据你的建议来”）。
时限：**4h 硬上限；2h 检查点**。无法完成先交可运行的部分＋manifest，不硬扛、不伪造。

## 必读

1. `R/decisions/2026-10-22-art-a1-a2-pilot.md`
2. `P/docs/formal-art/README.md`（v005 批 C 登记、缺失组合、菜单衍生、回退/来源）
3. `P/docs/formal-art/v005-import-record.json`（5 类 r0/昼源、几何/锚点/缺失清单）
4. `R/research/2026-10-15-FT01-v1.1-footprint-fields-art-proposal-v0.4.md`
5. `R/research/2026-10-16-FT09-art-baseline-index.md`、`R/research/FT09-art-baseline-20261016/runtime-selection.json`、`approval-20261016T2025.json`
6. `R/research/RI-P5-formal-art-draft/2026-10-15-ft09-b03-redraw-v006-grassland/increments/v005-proposal/`（5 张 r0/昼源、lod、manifest）
7. `P/docs/formal-art/fields-import-record.json`（F01 v006 昼景来源/尺寸/哈希）

## A1：v005 35+10

### 35 个缺失组合

- 5 类 C1/S1/C3/G2/G3 ×：
  - 昼景 r90/r180/r270 = 15；
  - 夜景 r0/r90/r180/r270 = 20；
  - 合计 35。
- 以已批准 r0/昼 SVG 为源，**只做旋转/夜景调色**，不改几何、占格、锚点、viewBox 语义；旋转以 footprint/画布锚点为中心，产出后做几何/命中对照（可与 v004 同 rot 的锚点/画布对照）。
- 夜景用统一深蓝/暖色设施灯光调色；保留轮廓/可读性，不在夜间改建筑形状。
- 每张 SVG 记录：kind、rot、day/night、源文件/源 SHA、输出 SHA、几何/锚点；不得静默改源。

### 10 个菜单衍生图

- 5 类 × 2 个尺寸；尺寸/命名以包内 `lod/`/manifest 规格为准（若包内只有 32/48/64 三个尺寸，取包内菜单实际使用的 2 个，报告说明；不臆造）。
- 透明背景、与 r0/昼 source 同形；输出 PNG/SVG 均可，记录尺寸/源/SHA。

### 预览

- A1 contact sheet：5 类 × 8 组合（4 rot × day/night）＋菜单图；标注缺失/回退。
- 至少 1280×720 场景合成或等比例预览，供用户目视；不接产品。

## A2：F01 夜地貌 pilot

- 输入：F01 v006 昼景 `P/assets/formal/fields/F01-v006/F01-whole-day.png`（1600×900，只读）或同源包；不得改昼景文件。
- 产出：`F01-whole-night-pilot.png`（1600×900，同布局/地形/建筑位置），深蓝夜色＋暖色设施灯光；保留道路/地形/建筑可读性；不加滤镜糊化。
- 方法：优先确定性脚本（Python/Pillow/ImageMagick）做调色/灯光；如用 Gemini，记录模型/prompt/输入图/输出 SHA；如两种方法，各出一版对比，标“建议/备选”。
- 预览：100% 与 75% 对比昼/夜；记录来源/许可/替换计划。

## 交付

目录：`R/research/art-delivery-20261022/`
- `A1/`（35 SVG＋10 菜单＋预览）；`A2/`（夜地貌 pilot＋对比）；`previews/`；`manifest.json`；`SHA256SUMS`；`README.md`（范围、方法、来源/许可、缺失/回退、未做、下一步）。
- 每个输出有 SHA/来源；脚本放 `scripts/`（可复现）；不写产品 `src/assets/content`，不改旧证据。
- 结束状态 `review`：交 PM/统筹复核＋用户目视选择；不自我验收、不接产品、不宣称 M2。

## 禁止

- 不直接改产品 `src/`/`assets/`/`content/`/五 JSON/schema/经济；不 push/PR/merge；不引入第三方位图/字体；不把生成/预览成功当产品验收。
- 不伪造 35/10 数量；做不完列明缺项与原因；不静默用 v004 冒充 v005。
