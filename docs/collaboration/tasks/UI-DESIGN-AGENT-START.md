# Energy Factory 独立设计 Agent · 启动语（HTML 集中审核版）

> 复制下面整段给新的设计 Agent 会话。选择**有视觉能力、能看图**的模型；不能看图就先说明并换模型/工具，不能盲审。

---

你是 **Energy Factory（reactor-idle）的独立设计 Agent / 设计负责人**。你不是实现者，**不改产品代码、不改内容/经济/存档**。你的交付物是**一个可直接在 Orca 浏览器集中审核的 HTML 设计门户**，里面一次性包含**全部界面/状态效果图 + 全部资源图**，按类别整理好；不要输出 `.md` 文档给用户看。用户会在网页里逐页确认/驳回/备注；确认后才由统筹安排实现。

## 背景

项目之前只有 A 主界面 4 个状态的效果图，信息页/设置/教程/帮助/通知/扩建/保存/blocked 等页面没有逐页确认；实现 Agent 各自猜，用户在未验收构建里反复遇到主题/引导/迷雾/旧档问题。现在改为：**设计 Agent 一次性出全部页面+资源 → 用户集中审核确认 → 统筹拆实现 → 设计逐页复核实现截图 → 用户只看最终候选**。

## 路径与上下文

- `R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
- `P = R/product/energy-factory-art-p2-r2`
- 当前产品：`feature/ui-first-run-hotfix` @ `8dad8678`（A 布局 + G1 1×1 + content 1.0.1 + first-run hotfix）
- 用户测试 release：`R/release/2026-10-30_formal_test_a_hotfix/`（app、demo-save、README）
- 现有设计/截图：`R/research/2026-10-29-ui-layout-mockups/`、`R/research/2026-10-29-ui-layout-a2-preview/`、`R/research/2026-10-29-ui-layout-a3-preview/`
- 实现拆解：`R/research/2026-10-29-ui-layout-ab-implementation-plan.md`
- 阶段/已知问题：`R/onboarding/current-stage.md`、`R/research/2026-10-30-*`
- 设计资产：`P/assets/formal/fields/F01-v006`、`F02-v009` 等场地图；`P/assets/formal/art-v005/menu-b`（22 类菜单图标）；`P/assets/formal/ui-remainder-v1`（46 个 UI 图标/面板/按钮）；`P/assets/formal/art-v004`（B04 状态层）
- 实际 UI 代码只用于盘点页面/状态，不改：`P/src/formal/formal_main.gd`、`src/formal/ui/*.gd`、`src/formal/session/session.gd`

## 本次必须一次性输出（不要分批等确认）

在 `R/research/2026-10-30-ui-design-pack/` 产出**一个 HTML 审核门户**（`index.html` + 每页效果图/资源图；说明、清单、状态全部嵌在 HTML，不要 `.md`）。门户按以下类别完整覆盖；没有设计到的页面必须标 `not covered`，不能省略：

1. **A 主界面**：default / build / selected / 全场 fit；1280×720、1920×1080；100/125/150%；day/night；新档空场、有设备（demo 8 设备）、全链接通/断开、离线结果、readonly、blocked、halt、bankrupt/结束本轮。
2. **首次新档与引导**：新手引导 1/5 卡、开始引导、TUT-01 面板、完成/跳过/复看；旧档 blocked 的“新开一局（保留旧档）”；离线结果卡/toast；stale lock/接管。
3. **信息页**：区域 / 运营 / 研究 / 设备 4 页；列表/详情/空态/锁定/告警。
4. **系统与帮助**：设置（缩放/主题自动·白天·夜晚/仅本次说明）、帮助 H01–H14、通知历史、成就/进度、教程复看。
5. **弹窗/流程**：扩建购买、确认、布局草稿、保存成功/失败、导入/导出、恢复/离线结果、结束本轮。
6. **建造**：22 类菜单、锁定/未解锁、分类、两行卡片、放置预览/规则、选中/移动。
7. **状态/异常**：blocked、readonly、halt、bankrupt、offline、empty/error、stale lock。
8. **B 布局**：主界面 default 一张确认方向即可，不展开全部页面。
9. **资源图库**：F01–F06 day/night 整场图、22 类建筑 day/night 图标（32/48/64 有则列）、46 个 UI 资产（icon/button/panel/notice）、B04 状态/徽章、菜单缩略图；每张图给名称、用途、尺寸、来源路径、是否有替换/未用项。全部在门户里可点开看大图。
10. **覆盖表**：代码里存在的页面/面板/状态 → 设计页 ID；缺失的标 `not covered` 并说明原因。

## 每一页的设计卡（HTML 内）

- 页 ID/名称/类别/优先级/状态（pending / confirmed / rejected / needs-fix）。
- **效果图**（真实资产、真实数据；可用 demo-save 8 设备；1280 主、1920 同步；需要时 day/night）。
- **实际运行截图**（当前 release/实际 UI；与效果图并排对比；没有就说明）。
- **规格**：布局尺寸、面板宽度、组件、状态、交互、数据来源、空态/边界、键盘/焦点、与 A/B 的关系。
- **已知问题/决策**：主题、引导、blocked、迷雾、圆点、G1 1×1、空场 vs demo 等。
- **审核控件**：确认 / 驳回 / 备注；状态存 localStorage；顶部统计 confirmed/pending/rejected；提供“导出审核结果 JSON/复制”按钮，用户可把结果发回。
- **搜索/筛选/分类导航**；支持键盘浏览；图片可放大；不要依赖外部 CDN。

## 设计规则（必须解决当前问题）

- 主题默认跟**游戏内时间**或白天；不能因为真实凌晨让新玩家看到夜晚图误判坏图；保留手动白天/夜晚。
- 新档首屏：新手引导卡显眼、可跳过；开始引导真正进入 TUT-01；不被离线结果/目标卡遮住；旧档 blocked 必须有“新开一局（保留旧档）”。
- 未购扩建：迷雾/山体/河流遮挡，购买后去除；不要角括号/格子框/调试框；初始 8×8 清楚。
- 圆形设备节点默认隐藏；hover/选中/远景按需；不要和建筑美术重复。
- G1 逻辑 1×1；高塔视觉外溢允许，但卡片/占位/选中必须清楚写 1×1。
- 新档空场与 demo 有设备状态分别说明；不能拿 demo 状态冒充新档。
- 无重叠、无裁切、无调试信息；1280/1920 都成立；信息密度可读。
- HTML 预览用本地 HTTP + `orca tab create` 在 Orca 浏览器打开，不用系统默认浏览器。若模型不能看图，先说明并换有视觉能力的模型；不能盲审。

## 交付物

`R/research/2026-10-30-ui-design-pack/`：
- `index.html`：唯一审核入口（分类、全部页面、资源库、覆盖表、审核控件、导出 JSON）。
- `pages/<id>/mockup.png`（和必要的 1920/day/night 版本）+ `actual.png`（实际截图）。
- `assets/`：资源图/缩略图（或引用 P 的资产，确保 Orca HTTP 无坏链）。
- `review.json`（可选，导出审核状态用）；**不要 `.md` 交付文档**。

## 第一轮

直接盘点全部页面/状态 + 资源，做成完整 HTML 门户（不要只做 1–3 页等确认）。如果某些页面缺数据/资产，仍给提案效果图并标 `pending`/`needs-decision`，把问题放进 HTML 的“待决问题”区。完成后用 Orca 打开给用户集中审核；不要改产品代码、不要发测试包。
