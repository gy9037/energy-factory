# 美术 P2-badge-r2：28px 超温角标加强（派工）

状态：**统筹限定终验通过（2026-10-22 14:35；P2 待用户 1x 目视关闭）**。分支 `feature/ft10-art-p2-badge-r2` @ `2da69b1d`（f87b6067 feat / 7fb2ff97 test / 2da69b1d docs）；产品仅 field_view +28/−16（overheat 28px/32 plate/2px edge，其它 22）；run `run-20261022T053031Z-artp2b28` 57 结果/42 job **28,168/0**、SHA 2,710/`59484a9c…`；报告 16,689B/SHA `098543e9…40af2`、交接 6,289B/SHA `19aa01bf…c69`；PM `2026-10-22-FT10-art-p2-badge-r2-review.md` 29,644B/SHA `e435bdca…1417`、统筹 `2026-10-22-FT10-art-p2-badge-r2-coordinator-acceptance.md` 5,864B/SHA `8d0f236c…198e`；P1=0；P2 待用户 1x；P3 记录。不关闭 FT-10/M2。
工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`

起点：`feature/ft10-art-p2-badge` @ `5d611f55`（22px 背板版已限定复核；P2 未关闭）。
新分支：`feature/ft10-art-p2-badge-r2`（从 `5d611f55` 新建）。
时限：**2h 硬上限；1h 检查点**。

## 依据

- 用户 12:43 飞书“不够，放大后还有些模糊”；`decisions/2026-10-22-art-p2-badge-enhancement.md` 的 r2 段。
- 现有 22px overheat 背板/1px 冷白边保留思路，但尺寸/强度不足；6× 对比图硬放大导致插值糊，不作为判断图。

## 目标

- 把 **overheat 主角标**从 22px 增大到 **28px**（仅 overheat）；其它四种角标保持 22px。
- 2px 冷白边（外圈）＋深色背板/底环；确保图标仍清晰、不被遮；角标源仍用 B04 冻结 SVG（64×64 纹理缩放到 28），不改 `art_b04.gd`/B04 SVG/v005/v004 灯光。
- 同步调整分组/碰撞边距：28px 角标 + 2px pad = 32px；`_shape` 的 clamp/中心、`status_groups` 的碰撞与组间距、`badge_plate` 尺寸按 overheat 取 28/其他 22；不得压别组/越边距/改命中。
- 提供 **1x 原生裁切**（不是 6×）与 **2× 对比**：1280×720@100/150、1920×1080@150 夜/昼，v005 G3/G2 + v004 G1；同场景显示其它四模式仍 22px。
- 如 28px 导致分组重叠/布局不可接受，退 26px 并在报告说明；不要静默保留 22px。
- 不改经济/价格/五 JSON/schema/合同/其他角标/旧证据；不 push/PR/merge；不自我验收。

## 测试与证据

- 扩展 `tests/formal/ft10_art_runner.gd`：overheat 28px、其它 22px；plate 32px；分组不交叠/不越边距；图标最亮像素/不遮；世界/occ/命中/seq 不变；1x/2x 裁切与 2× 对比；全量回归 0 failures/final PASS；旧 artp2r2 0 diff。
- 至少 4 个变异负控：28 只加到 overheat、plate 32、分组不调、图标被遮；等价说明。
- 1h 检查点：核心未绿则 WIP＋交接，不硬扛；2h 上限。

## 交付

- 提交 feat/test/docs；报告 `P/docs/verification/FT10-art-p2-badge-r2.md`；交接 `P/docs/handoff/handoff-ft10-art-p2-badge-r2-20261022.md`。
- PM→统筹复核后交用户 1x 目视；P2 关闭由用户确认；不关闭 FT-10/M2。
