# ART-N2：F02–F06 夜地貌（研究区，派工）

状态：**dispatched（2026-10-22 17:15；执行者 Astra）**。研究区 only，不写产品源；不自我验收。

工作根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
输出根：`R/research/art-delivery-20261022-night/`（新目录，**不要改** `research/art-delivery-20261022/` 的 A1/A2 封存；旧 seal 必须保持 71/0 可检）
产品只读参考：`R/product/energy-factory-art-p2-r2/` 与 `R/product/energy-factory-formal-f1/`（仅读取，不写）

## 依据

- A2 F01 pilot `R/research/art-delivery-20261022/A2/`：方法 A（SVG 逐色夜色化＋窗/门暖光＋光池，不改形状）；用户 08:55 选择 A 版。
- A2 README / `scripts/a2_build.py` / `a2-build.json`：夜色函数、暖光色、输出 1600×900、rsvg 渲染与像素一致性校验。
- 用户 2026-10-22 17:08 授权安排后续美术；本片只做 F02–F06 夜地貌源与预览，不接产品。

## 目标

1. 对 `R/research/RI-P5-formal-art-draft/2026-10-15-ft09-b03-redraw-v006-grassland/sources/fields/F02-whole-day.svg` … `F06-whole-day.svg` 五张，按 A2 方法 A 生成：
   - `N2/F02-whole-night.svg` … `F06-whole-night.svg`（可编辑矢量源）；
   - `N2/F02-whole-night.png` … `F06-whole-night.png`（1600×900 RGB）。
2. 每场输出必须与对应昼图布局/地形/建筑位置一致；用 rsvg 从昼 SVG 渲染与已批准昼 PNG 逐像素对齐（允许 0 差异；若源/PNG 不一致，停下报告）。
3. 生成预览：
   - `previews/N2-F02-F06-contact-sheet.png`（五场夜图 100% 或统一缩放联系表）；
   - 每场 `previews/N2-Fxx-day-vs-night.png`（昼/夜 100% 并排）；
   - 夜景局部 100% 一张（村落/灯光细节）。
4. 新目录自带 `README.md`、`manifest.json`（逐文件 kind/field/source SHA/output SHA/尺寸/夜色参数）、`SHA256SUMS`；提供可复现脚本 `scripts/n2_build.py`（确定性、仅标准库/Pillow/numpy/rsvg，不安装新依赖）。
5. 不修改 A1/A2 任何文件；不改产品 `assets/`、`src/`、五 JSON、旧证据；不跑 Godot。

## 风格与默认

- 沿用 F01 A 版：深蓝夜色、去饱和 0.40、月光乘色、暖色窗/门/灯、光池；不改形状、不加模糊、不引入外部位图/字体。
- 若某场源含 F01 没有的元素/颜色，按同一映射扩展并在 manifest 记录；不确定时保留可读性优先，报告标注。
- 输出文件命名、尺寸、目录与上述一致；不要覆盖旧 A2。

## 验证

- 五场各：SVG 可解析、PNG 1600×900、昼/夜布局像素对齐（允许仅颜色变化；用现有 A2 校验脚本同法）。
- 联系表/并排图可打开、无裁切；记录 SHA。
- `SHA256SUMS` 逐文件重算 0 不符；`manifest.json` 与磁盘一致。
- 不自我验收；报告注明“研究区候选，未接产品，未过引擎/性能/用户审美”。

## 交付

- `R/research/art-delivery-20261022-night/`（README、N2 五场 SVG/PNG、previews、scripts、manifest、SHA256SUMS）。
- 回报：生成数量、五场尺寸/哈希、预览路径、未做/未验、模型/session、绝对路径。
- 2h 上限/1h 检查点；若源缺失/渲染不一致/依赖不可用，停下写 blocked，不伪造。

## 修订（2026-10-22 17:33，统筹裁定，解除 blocked）

Astra 的阻塞诊断成立：五场原生尺寸不是 1600×900，且 F02 指定 v006 与产品批准 v009 冲突。批准如下，按此恢复 N2→N3：

1. **F02 使用 v009**：源 `research/RI-P5-formal-art-draft/2026-10-16-ft09-b03-f02-grassy-relief-v009/sources/fields/F02-whole-day.svg`（2000×1200）；输出夜图 2000×1200；以同包 `previews/fields/F02-whole-day.png`（SHA `f41553e1…`，与产品 F02-v009 昼图同哈希）做逐像素对齐。
2. **F03–F06 使用 v006**：源 `research/RI-P5-formal-art-draft/2026-10-15-ft09-b03-redraw-v006-grassland/sources/fields/F0x-whole-day.svg`，各自原生尺寸：F03 2400×1350、F04 2800×1200、F05 2800×1650、F06 3600×1950；输出同尺寸；以同包 `previews/fields/F0x-whole-day.png` 做逐像素对齐。
3. **不再要求 1600×900**；不缩放/不裁切夜景源。缩略图 300×225 用 contain（保持原比例、居中、不裁切），记录原比例。
4. 其余 N2/N3 约束不变；旧 A1/A2 封存不改，不写产品。
