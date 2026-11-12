# 美术 A1-fix：G3 电缆 P2＋预览/文档收口（派工）

状态：**dispatched（2026-10-22）**。执行者：美术 Agent（Claude，Opus 5.5）；只改研究区交付，不改产品。
工作目录：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
交付目录：`R/research/art-delivery-20261022/`
时限：**1.5h 硬上限；45min 检查点**。

## 依据

- 独立复核 `R/research/2026-10-22-art-a1-a2-review.md`（P2：G3 r90/r180 电缆；P3：G3 阴影、v004/v005 混排预览、README 文档、A2 对比度）。
- 原交付 `R/research/art-delivery-20261022/README.md`、`manifest.json`、`scripts/a1_build.py`、`scripts/a1_preview.py`。

## 目标

1. **P2 G3 电缆**：修 `a1_build.py` 的 G3 四向地面电缆布线，使 r90/r180（复核者指出的方向）从“光伏块边缘 → 逆变器 → 控制房”连续相接，不悬空、不从屋顶后方穿过；r270 可保留或同法统一。不得改 G3 模块形状/占格/锚点；重跑 35 张并重新封存；`A1-contact-sheet`/`A1-scene` 预览更新；G3 四向 2× 放大对照图（可放 `previews/A1-G3-cables-4dir.png`）。
2. **P3 可选**：G3 r90/r270 软阴影跟随光伏块（若容易且不改其他类）；补一张 v004 夜景与 v005 夜景同屏混排预览（`previews/A1-night-v004-v005-mix.png`），供用户判断冷暖光是否统一。
3. **文档**：README 更正 `a1-build.json` 与 manifest `A1` 的差异（manifest 多 `clip_check`）、产品路径写法（`product/energy-factory-formal-f1/docs/formal-art/`）、作者归属待核说明；记录本次修复。
4. 重新 `seal.py`，`SHA256SUMS` 67/0（数量不变；若新增预览则更新总数），README/manifest SHA 更新；不接产品、不改 A2 两版、不改产品 src/assets/content。

## 不做

- 不接产品、不改 v004 冻结资源、不做其余 5 场夜地貌、不做 C3/G3 独立菜单构图、不使用生成模型、不改经济/五 JSON/schema/旧证据。
- 不把修复写成用户验收/M2；状态 review，交 PM/统筹复核＋用户目视。

## 交付

- 更新 `research/art-delivery-20261022/`（脚本/输出/预览/manifest/SHA/README），附 `FIX-NOTES.md` 说明 P2 修法、受影响文件、重封存结果。
- 完成后停，不自我验收。

## 执行者交接（Claude，2026-10-22 08:19）

状态：**review**（执行者不自我验收）。模型 `claude-opus-5-5`；session ID 不可见，记为未知。用时约 6 分钟，未到 45min 检查点。commit/PR：无。

- 完成：
  - P2：G3 r90/r180/r270 按"光伏块边缘 → 逆变器 → 控制房"手工布线（`a1_build.py` `LAYOUT["G3"]["ground_route"]`）
  - P3：G3 阴影跟随光伏块
  - P3：新增预览 `previews/A1-G3-cables-4dir.png`、`previews/A1-night-v004-v005-mix.png`
  - README 更正：a1-build/manifest 差异、产品路径 `product/energy-factory-formal-f1/`、作者归属改为待核
  - 重跑 35+10，重新封存
- 改动范围：只有 6 张 G3 SVG 变化，其余 39 张 SVG、A2 三件、A2 对比图逐字节未变。产品未写入（只读 v004 夜景 SVG 和 GEOM）
- 封存：`SHA256SUMS` 71/0，原 67 加 2 张预览、`a1_fix_previews.py`、`FIX-NOTES.md`
  - `manifest.json` `b56dc70b837f7ea28826c5fb11cab36d1c851943795a35fb6ebb5f590ce3573e`
  - `README.md` `b5f439f4350771a94098e2f3ff9bbd078f913dbca139191bc938e3930b7b7a00`
  - `FIX-NOTES.md` `97b3797b12e615f54685eb1addb831886072dd3d50754a9c2d261cd0383d773e`
- 验证（已验证）：
  - 几何对 v004 同向 35/35 通过
  - 裁切检查 50 个文件，0 处裁切
  - `/tmp` 重建与交付逐字节相同
- 产物：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/art-delivery-20261022/`，详见 `FIX-NOTES.md`
- 未做：引擎内验证；C3/G3 32px 菜单；A2 对比度；冷暖光统一（交用户选择）；作者归属核实
- 下一步：Codex PM 首验，复看 G3 四向图 → 统筹复核 → 用户目视
