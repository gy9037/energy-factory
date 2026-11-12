# UI-LAYOUT-A：正式界面 A 全量实现

状态：**dispatched（2026-10-29 11:30 Asia/Shanghai）**。执行者：Claude（单主执行者）；PM 首验/统筹终验另行。不自我验收、不 push/PR/merge。

`R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；`P=R/product/energy-factory-art-p2-r2`。
基线：`fix/export-include-ui-svg` @ `3efd9d9f`（含 packaging fix；父 `ba0d867c`）。新分支：`feature/ui-layout-a`。

## 用户已确认

- 先把 **A 全部完成**，B 后置；A 阶段不做 B 切换。
- 按效果图实现；新增**地图 overlay**（设备圆形节点、名称/状态标签、电力连线、“未接通”标记），由真实设备数据驱动，不硬编码效果图位置/数值。
- 新增**“全场/适应场地”缩放档**，保证 1280×720 与 1920×1080 都能看到当前场地完整边界；保留 75/100/125/150。
- 默认：A 工作台、建造面板收起、右侧本场概览、地图 75%、教程左下卡片、离线右上 toast；常规 UI 不再用全宽横条。
- D1 离线：保留 ≥60 秒自动结果卡＋toast（不改 FT-02 契约）。
- D2 切换入口：设置面板“界面布局（仅本次）”+ `--ui-layout`；A 阶段只实现 A，B 选项后续。
- D3 保存故障/只读：地图顶部横幅（只占中央列，不可关闭），不作为全宽横条。
- D4/D5：优先级/自动维护/暂停/扩建/结束本轮迁到概览“运营/扩建”段；左导航增加“运营”。
- D6 1280@150 建造态：右侧 inspector 收窄，给地图留宽；建造面板卡片化。
- D7 布局草稿初始缩放保持 100%；主地图默认 75%。
- D8 两尺寸都做：1280×720 主验收，1920×1080 同步适配。
- D9 跨启动记忆并入 FT-11；本次只运行内生效，不写设置文件。
- D10 建造搜索推迟；分类页签 A2 可选。
- D11 先复用现有 ui-remainder-v1/art-v005 资产；新图标另开美术片。
- 估算：原 A 52–82h ＋ overlay/全场缩放约 10–20h；B 后置 +30–48h。

## 依据

- 效果图/规格：`R/research/2026-10-29-ui-layout-mockups/README.md`、`mockup.html`、4 张 PNG。
- 只读拆解：`R/research/2026-10-29-ui-layout-ab-implementation-plan.md`（含节点树、LayoutSpec、测试分层、D1–D11、风险）。
- 当前 UI：`P/src/formal/formal_main.gd`（约 2383 行）、`src/formal/ui/*.gd`、`tests/formal/*`。
- 产品边界：`P/AGENTS.md`、`P/PROJECT.md`、`R/onboarding/current-stage.md`。

## 执行阶段

### A0 基线（test-only，先做）

- 不改产品；记录当前 UI 的几何/状态断言基线：初始 100%、建造菜单宽度、toast/教程位置、状态栏/顶栏/body 路径、1280/1920/125/150 关键矩表。
- 产出 `P/docs/verification/evidence/ui-layout/a0-baseline/`（或现有 run 根）＋一份 baseline 记录；为后续几何断言修改建立逐条台账。
- 只改 tests/evidence；不动产品。

### A1 外壳与默认态

- 重构 `formal_main.gd` 的 `_build_ui()`：TopBar（品牌/天时/资源 chip/存档/设置）、Body（左导航 64/72、可展开建造面板 0/208/240、中央 MapStack、右侧 OverviewPanel 300/340）、StatusBar 40/44。
- 默认：建造面板收起；右侧“本场概览”（全链状态、能量流、设备、进度）；地图 75%，以初始地块居中；教程左下卡片、离线右上 toast；常规 UI 无全宽横条；halt/RO 顶部横幅。
- MapStack：场地 tabs、缩放控件（含“全场”）、本场目标卡；设备 overlay（圆形节点、名称/状态、电力连线、未接通标记）由真实 world/step 数据驱动；overlay 根 `MOUSE_FILTER_IGNORE`，不挡地图点击/滚轮。
- 全场缩放：新增“全场/适应场地”档，按当前场地边界计算 scale，保证 1280/1920 完整可见；保留 75/100/125/150；记录算法与测试。
- 迁移顶栏/状态栏控件；保留 `top_coins/top_rp/top_save/operating_time/hover_label/notice_label` 实例与 `Root/TopBar`、`Root/Body`、`Root/StatusBar` 三条测试路径（或在 A0 台账中明确替代路径）。

### A2 建造/选中/尺寸

- 建造态：建造面板展开，卡片两行（名称/价格·占格·产能）；右侧建造详情；地图 overlay 保留；1280@150 右侧收窄；分类页签可选，搜索推迟。
- 选中态：右侧 320/360 设备详情（状态、出力/热度/寿命/维护、电网连接、升级/维修/暂停/定位）；选中高亮 overlay。
- 1920/125/150 适配；LayoutSpec 纯函数表；地图 ≥400×300（1280@150 建造态按 D6）。
- 完成 A 测试构建：导出 macOS universal，跑导出冒烟；非 M2/正式发行。

## 边界

- 只改 UI/layout/overlay/zoom 与对应 tests/docs/evidence；**不改**经济、五 JSON、schema、save/world_store、content、project.godot、settings 持久化。
- 不改地图美术（F01/F02 等仍是现有资产）；overlay 是 UI 层，不是新地图图。
- A 阶段不做 B；不做 A/B 切换持久化；不 push/PR/merge；不关闭 FT-10/M2。
- 发现范围外真实产品缺陷立即停并报 blocked，不扩范围。
- 3h 硬上限/1h 检查点；到点先交当前产物与 handoff，下一会话按 handoff 续。

## 验证/证据

- A0 baseline；A1/A2 新 run（1280/1920 × 100/125/150 × default/build/selected）；几何断言与 LayoutSpec 一致；浮层不挡地图点击；现有 UI/12 档回归（几何断言修改逐条登记，功能断言不放过）。
- 截图：A 默认/建造/选中 × 1280/1920；overlay 真实数据；全场缩放完整边界；导出冒烟。
- 报告 `P/docs/verification/UI-LAYOUT-A.md`、交接 `P/docs/handoff/handoff-ui-layout-a-20261029.md`；commit 不 push。
- 执行者交 review → PM 首验（GPT 不可用则 Claude 代理，披露）→ 统筹终验。

## 交付回执

返回：阶段（A0/A1/A2）、commit SHA、run/证据路径、测试结果、未完成/风险、报告/交接路径、模型/耗时。不要自称验收通过。
