# FT-10 G0：教学／设置／帮助盘点与第一片实施计划（派工）

状态：**dispatched（2026-10-22）**。执行者：Claude（Claude Code，Opus）；一个主要执行者。**docs-only，不改产品/测试/旧证据、不跑引擎。**
工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`

起点：`feature/ft06-k4f-notification-ui` @ `33074937`（K4f 已限定终验通过；包含通知 UI/历史、TUT-07 completed_delta、图纸桥 UI 门）。
新分支：`docs/ft10-kickoff`（从 `33074937` 新建；只允许 docs/ 与交接文件）。
时限：75 分钟；API 限额/压缩/退化即停，先保 WIP commit + 交接。

## 必读

1. `R/tasks/FT-10-tutorial-settings-help.md`
2. `R/research/2026-10-19-FT06-FT10-outline-v0.2.1.md` §5（TUT/HELP）、§6（帮助/模态/焦点）、§7（设置/分代/优先级）、§8（V10 验收）
3. `R/research/2026-10-14-FT01-formal-content-contract-v1.0.0.md` §1–§3、§6、§8
4. `R/decisions/2026-10-19-ft06-ft10-v021-adoption.md`、`R/decisions/2026-10-21-ft06-k3a-progress-hook.md`
5. `R/research/2026-10-22-FT06-k4f-coordinator-acceptance.md`、`R/research/2026-10-22-FT06-k4e-coordinator-acceptance.md`
6. `P/AGENTS.md`、`P/PROJECT.md`

## 目标（只做盘点与计划，不实施）

产出 `P/docs/verification/FT10-G0-inventory.md`（与 FT-06 G0 同风格），至少覆盖：

### 1. 现状与能力盘点

- **Tutorial**：`world.tutorial` 现有字段（v/completed/skipped/seen_help/guided/resume_id/facts）；`tutorial_view()`、query/submit/readonly 复看、resume/skip、recommended 的现状（有/无/部分）；TUT-01..08 中哪些完成逻辑已存在（K4e TUT-07、K4d 通知、K3a 容器），哪些缺；§5.1 R1–R4 唯一规则与当前实现的差距。
- **Help**：H01–H14 的稳定锚、当前信息页/选中面板/研究/设备/布局/设置的锚是否可用；帮助模态、Esc 只关最上层、焦点返回、只读查看、与恢复结果卡/布局确认/交易确认的优先级。
- **Settings**：`settings-<gen>.cfg`/pending 分代、SaveRoot/writer token、原子/损坏/future/并发；UI 缩放 100/125/150、主题 auto/day/night、减弱动态；CLI/已存/会话覆盖优先级；世界保存失败与设置保存失败的区分；设置失败不得伪造世界 HALTED。
- **12 档/新玩家**：12 档矩阵（与 FT-08 共同）、默认档保护、启动/首次玩家流程、V10-01..10 的现状与缺口。
- **依赖**：FT-06 剩余（TUT-01..06/08、22/16/6/17/6 全量、自然 F01/F02）、FT-08 四页/稳定锚/观测、K4f 通知/历史；哪些是 FT-10 实施前置，哪些可并行。

### 2. 影响面与风险

- 预计改动文件/接口（Session、formal_main、information_shell、recovery_results、layout_dialog、confirm_dialog、settings store 等）；是否新增文件；与 FT-06 产品源单写的串行点。
- 数据/持久化风险：设置文件与世界文件不同原子域；保存失败/只读/跨 PID；默认根/链接/非普通节点保护；12 档容量。
- UI 风险：1280×720@150、1920×1080、模态/焦点/快捷键、帮助返回不选邻机、恢复/布局/交易/结果卡仲裁。
- 验收风险：3 名首次玩家、原生/合成/Windows 分列、物理 1920/DPI、性能/24h。

### 3. 第一片实施建议（必须给一个）

- 在“教程状态/query/submit/readonly + TUT-01/02”“设置分代/12 档”“帮助 H01–H14”中选一个**最小可验收切片**，给出：范围、不做什么、合同依据、预计文件/测试/证据、时间盒、依赖、P1/P2 风险。
- 首片必须能在不改经济/五 JSON/价格/经营规则的前提下独立验收；不得把 FT-10 整体写成可完成。
- 明确首片与 K4f 通知/历史的复用点，不另造第二套队列/通知/状态。

### 4. 待裁定问题

- 需要用户/PM 决定的问题（如 12 档具体 UI、设置项最终清单、真人试玩安排）；区分“必须用户决定”与“PM/统筹可裁定”。

## 边界（硬约束）

- 只允许新增/修改 `P/docs/` 下的盘点、计划、交接；不改 `src/`、`tests/`、`content/`、`project.godot`、旧证据；不跑 Godot/引擎；不 push/PR/merge。
- 不把盘点写成验收通过；不声称 FT-10/FT-06/M2 完成；不重复已验收切片。
- 交付：`P/docs/verification/FT10-G0-inventory.md`＋`P/docs/handoff/handoff-ft10-g0-20261022.md`；状态 review；含绝对路径、commit、SHA、已做/未做、下一步、模型/session。
- 完成后交 PM 复核→统筹确认，再开第一片实施。
