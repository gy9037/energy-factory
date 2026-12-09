# 美术接入切片：A1 v005 35 组合＋A2 F01 夜地貌（派工）

状态：**统筹限定终验通过（2026-10-22 10:15；未接 M2/美术整体）**。分支 `feature/ft10-art-integration` @ `59946374`（9511cbff feat / af4f36a5 test / ede1bdb1 test / 59946374 docs）；产品 3 src +66/−9＋92 assets；run `run-20261022T013048Z-art2` 54 结果/40 job 27,457/0、art 129/0、artshot 238/0＋12 PNG、SHA 2,578/`eddf4a7e…455b6`；报告 19,098B/SHA `d1d9073c…9b14`、交接 5,403B/SHA `68c969a1…d185`；PM `2026-10-22-FT10-art-integration-review.md` 23,753B/SHA `035c32f5…f4ff`、统筹 `2026-10-22-FT10-art-integration-coordinator-acceptance.md` 7,212B/SHA `9b5244e1…0dff`；P1=0，B04 轮廓必要适配接受。P2 NIGHT-LIGHT-vs-B04：用户 10:27 选 **② 加强超温角标**（不降 v005 暖光、不改 v004 冷光）；`decisions/2026-10-22-art-p2-badge-enhancement.md`；T2 已释放产品源；`ART-P2-badge` 小片已派 `term_d948dca1`（`feature/ft10-art-p2-badge`，起点 `3c67d44a`），只加强 overheat 角标，不改 v005 暖光/v004 冷光/其它角标。后续 T2/S/其余 5 场/菜单 UI。执行者：Claude（Claude Code，Opus 5.5）；产品源单写者。
工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`

起点：`feature/ft10-h-fix` @ `7f389e4e`（H+H-fix 限定终验通过）。
新分支：`feature/ft10-art-integration`（从 `7f389e4e` 新建）。
时限：**5h 硬上限；2.5h 检查点**。导入/显示核心未绿先保 WIP commit＋交接。

## 必读

1. 用户选择 `R/decisions/2026-10-22-art-a1-a2-user-choice.md`
2. 美术交付 `R/research/art-delivery-20261022/README.md`、`manifest.json`、`FIX-NOTES.md`、`A1/a1-build.json`
3. 复核 `R/research/2026-10-22-art-a1-a2-coordinator-acceptance.md`、`…art-a1-fix-review.md`、`…art-a1-a2-pm-review.md`
4. 产品登记 `P/docs/formal-art/README.md`、`v005-import-record.json`、`fields-import-record.json`、`v005_import.py`、`field_import.py`
5. `P/src/formal/ui/art_v005.gd`、`field_art.gd`、`field_view.gd`、`build_menu.gd`；`P/AGENTS.md`

## 目标

### 1. A1 v005 35 组合接入

- 复制 A1 35 张 SVG 到 `P/assets/formal/art-v005/buildings/`，命名 `<K>-r<rot>-<day|night>-v005-a1.svg`；保留现有 5 张 r0-day `…-v005-proposal.svg`。
- 用新导入器 `P/docs/formal-art/a1_import.py`（可复用 `v005_import.py` 的结构与 `--check` 习惯）：
  - 从 `R/research/art-delivery-20261022/manifest.json` 读 35 条 kind/rot/theme/source SHA/output SHA/geometry；源 SHA 必须与交付一致；目标副本逐字节或仅命名空间规范化（A1 已是默认命名空间，预期逐字节）；
  - 生成 `art_v005.gd` 的 `MAP` 为 **40 项**（5 既有 r0-day＋35 A1），几何用 A1 manifest 的 canvas/placement/status anchors；与 `art_v004.gd` 同向 GEOM 核对（宽=同向、高=+18、viewBox −12/−30、锚点相同）；
  - 生成 `P/docs/formal-art/a1-import-record.json`：源/目标 SHA、源 package、A1 manifest SHA、逐项 kind/rot/theme/geometry、`--check` 结果；README 新增“A1 接入”节，保留旧 `v005-import-record.json` 为历史（旧“35 missing”不再作为当前缺口）。
- 不改 `art-v004/`、不改 v005 既有 5 张、不改内容/五 JSON/经济/价格/占格/合同。

### 2. A2 F01 夜地貌 pilot 接入

- 复制 `A1/../A2/F01-whole-night-pilot.png`（1600×900）到 `P/assets/formal/fields/F01-v006/F01-whole-night.png`；保留 `F01-whole-day.png` 不动。
- 更新 `field_art.gd`：`WHOLE` 仍昼图，新增 `WHOLE_NIGHT = {"F01": ".../F01-whole-night.png"}`（只 F01）；`field_view.gd` 的 `_whole` 按 `art_theme` 选夜图（若存在），否则昼图；`set_art_theme` 切换时重新取纹理并 redraw；其他 5 场夜主题仍用昼图，不伪造。
- 不改 F01 昼图/地形/占格；不做其余 5 场、不加滤镜。
- 截图：F01 昼/夜、100%、150%、1920@150 离屏；B04 超温/暂停角标在 v005 暖光建筑旁的辨识度记录（不改 v004 冷光，不统一暖光；如对比不足记 P2，交后续决定）。

### 3. 菜单资产登记（不接 UI）

- 复制 10 张菜单 SVG 到 `P/assets/formal/art-v005/menu/`，在 `a1-import-record.json`/README 登记 100×100、day/night、源 SHA；**本片不改 `build_menu.gd`/不显示图标**（当前无图标位；图标 UI 另立，32px 可读性按复核 P3）。

### 4. 测试与证据

- 新/复用 `tests/formal/ft10_art_runner.gd`（真实 FormalMain/FieldView）：
  - `art_v005.gd` MAP 40/40、无 `ns0:`、路径存在；C1/S1/C3/G2/G3 所有 8 组合不再回退 v004（未知组合除外）；
  - 几何/锚点/命中不变；日夜切换、F01 夜图生效、其他场夜主题仍昼图；B04 角标仍绘制；
  - 1280×720@100/150、1920@150 离屏截图；文字/建筑不裁切；F01 夜图与昼图同布局；
  - B04 超温角标对比度记录（截图/说明），不改 v004；
  - 导入器 `--check`、SHA/字节、旧证据 0 diff。
- 全量回归 0 failures、final 精确 PASS；新 run 目录；`P2_DELTA` 加实际产品文件（`art_v005.gd`/`field_art.gd`/`field_view.gd`，如已有则更新）。
- 至少 4 个变异负控：MAP 少项回退、夜图未切换、geometry 错、菜单误接；等价说明。
- 2.5h 检查点：MAP/夜图核心未绿则 WIP＋交接，不硬扛。

## 不做

- 不改 `assets/formal/art-v004/`、不统一 v004 冷光、不做其余 5 场夜地貌、不做 C3/G3 独立菜单构图、不改 `build_menu.gd` 图标、不改经济/价格/五 JSON/schema/经营规则/合同/旧证据；不 push/PR/merge；不自我验收。
- 不把接入写成 M2/美术整体/物理 1920/Windows/性能通过；用户选择已定 A2 A、A1 重排、暖冷并存，接入后仍需 PM→统筹复核。

## 交付

- 提交：feat（导入器/生成表/夜图切换/测试）→ test → docs（README/record/报告/交接/证据）。
- 报告：`P/docs/verification/FT10-art-integration.md`（身份、导入表、实现、测试、截图、B04 对比、负控、未验证、P1/P2/P3）。
- 交接：`P/docs/handoff/handoff-ft10-art-integration-20261022.md`（review、绝对路径、run、SHA、模型/session、已做/未做/下一步）。
- 完成后交 PM→统筹复核；不关闭 FT-10/M2。
