# UI-LAYOUT-A 视觉收敛：圆点默认隐藏 + 未购扩建迷雾

状态：**dispatched（2026-10-29 20:50 Asia/Shanghai）**。执行者：DeepSeek V4 Pro（披露备用；Claude provider 全部 `unknown provider`）。不自我验收、不 push/PR/merge。

`P=R/product/energy-factory-art-p2-r2`；基线 `feature/g1-footprint-1x1` @ `379a2c51`（content 1.0.1，G1 1×1，A2 UI 已完成且 A2 suite 在 G1 分支 15 jobs/0）。新分支：`feature/ui-layout-a-polish`。

## 目标

按用户 2026-10-29 反馈，做 A 布局的视觉收敛：

1. **圆形设备节点默认隐藏**：不再常驻画 G1/C1 等圆形节点。默认只显示建筑美术/地面轮廓；hover/选中显示名称/状态/选中环；电力连线只在建造/选中或明确的“电网”开关时显示；远景设备太小才显示小状态点。overlay 根仍 `MOUSE_FILTER_IGNORE`，不挡地图点击/滚轮/键盘。
2. **未购买扩建区改迷雾**：去掉当前 `field_view.gd` 的角括号/格子框/未购轮廓；未购买扩建格覆盖柔和迷雾/云层（可按 zone 分块），hover 显示 `E1 · 492 C` 等价格 chip，点击/既有扩建入口可购买；购买后迷雾淡出/去除、露出土地。不能把迷雾画成可建格或误挡已购土地；已购区域与 central mask 规则不变。
3. 顺手收敛：本场目标卡不遮地图首行（A2 已有部分）、远景标签重叠（抽稀/错位/阈值）、选中宽面板导致地图重居中（至少记录，能修则修）；不扩大范围到其他 UI 重做。
4. 保持 A2 的 selected/build 详情、D1/D3/D6/D7、75%/全场缩放、测试迁移不动。

## 迷雾实现

- 优先用**自绘/程序化柔和迷雾**（FieldView `_draw` 或独立 Control）避免新资产；若用新 SVG/PNG，必须登记来源/许可/替换节点，放 `assets/formal/...`，不得用外部版权素材。
- 迷雾只覆盖未购买 expansion zone 的 mask 格；不覆盖 owned/central mask；hover chip 可点击/可读；购买后该 zone 立即/淡出消失。不得用迷雾改变可建性判定。
- 保持 expansion dialog/购买路径可用；如点击迷雾打开对应扩建，需测试；否则保留“扩建”按钮入口并在 chip 提示。

## 测试/证据

- overlay：默认无圆形节点/连线；hover/选中出现；点击节点仍选设备；滚轮缩放不被挡；远景阈值。
- fog：未购 zone 有迷雾、无角括号/格子框；hover chip 价格；购买后迷雾消失；已购/中央 mask 不被覆盖；点击/命中不误触。
- A2 UI suite（`docs/formal-art/ui_layout_run.py ... --suite`）在新分支全绿；1280/1920 × default/build/selected/fit 截图；A 测试构建候选（若时间足够）：macOS universal 导出/冒烟/`m1_package_probe`，记录 SHA。
- 不改 content/经济/五 JSON/schema/save/blueprint/G1 数据；不改 A2 已接受布局；只 UI/视觉/测试/证据。
- 报告 `P/docs/verification/UI-LAYOUT-A-POLISH.md`、交接 `P/docs/handoff/handoff-ui-layout-a-polish-20261029.md`；commit 在 `feature/ui-layout-a-polish`，不 push。

## 边界

- 只做圆点/迷雾/相关视觉收敛；不做 B、不做 A/B 持久化、不改 G1 内容、不改地图美术大图、不改经济/存档。
- 一引擎串行；3h 硬上限/1h 检查点；发现范围外真实产品缺陷停并报 blocked。
- 不自我验收；PM/统筹另行验收。

## 交付回执

返回：commit SHA、圆点/迷雾行为、测试/截图结果、导出路径/SHA（若做）、未完成/风险、模型/耗时。
