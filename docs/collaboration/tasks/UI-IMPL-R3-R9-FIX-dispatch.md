# UI-IMPL-R3 R9 修正与续审分派

- 状态：review / needs-fix（2026-11-02 15:40）
- 输入：`research/2026-10-30-ui-design-pack/acceptance-final-visual.md`（Codex GPT-6，30 图 / 10 页；4 页有限 PASS、6 页 FAIL；2 类 P1、3 类 P2）
- 总报告：`research/2026-10-30-ui-design-pack/acceptance-final.md`
- 固定候选：`release/2026-11-02_ui_r3_final_cn/`（R8，`7c7a9d3f`）
- 产品：`product/energy-factory-art-p2-r2`，分支 `feature/ui-design-pack-r3` @ `c9dfde6b`
- 边界：不 push / PR / merge；不改经济、content、占地、存档契约；不把未批准地形/G1/用户视觉写成通过。

## 0. 用户决定（2026-11-02）

用户原话：“批准，都按照你的建议来。” 决定记录：[2026-11-02 R9 窄屏视口与 F01 文案](../decisions/2026-11-02-r9-f01-copy-and-1280-fields.md)。

- **B-LAY-WIDE 采用 A**：仅在 1280×720 下，F05/F06 初次/“回到初始地块”使用明确标注的“适配初始地块”缩放，显示实际百分比；F01–F04 与 1920 全部六图仍默认 75%；不改占地/命中/经济/存档。
- **B-F01-COPY 批准**：正式名称仍“平原试验站”；批准 F01 地貌说明短句“开阔草甸 · 林丘环绕”，用于区域总览卡片 caption、区域详情封面 caption、区域详情“地形与建设空间”首句；不改 content 的 name/mask_rows/地貌类型/数值；不全局替换 `^`。设计较长描述可作为可选详情文案，只有现有布局有自然位置时才用。
- R9b 队列提示已按上述决定更新；F05/F06 1280 不再按 blocked 处理。

## 1. 问题分诊与责任

| ID | 级别 | 本轮处理 | 主要责任 | 状态 |
|---|---|---|---|---|
| V-P1-01 地貌 v2 矩形拼接 / 灰底露边 | P1 | R9a 接入 terrain-production-v3 作候选；保留 v2 历史；用户视觉批准另列 | Claude 实现 | 已分派 |
| V-P1-02 LAY-01 1280 路径/预测/采购不同屏，保存动作不可见 | P1 | 先出 R9 设计同屏规格，再 R9b 实现；不得靠滚动可达替代同屏 | Codex 设计 → Claude | 设计中 |
| V-P2-01 F01“岩峡崖壁”与林丘草坪不符 | P2 | 设计给新文案建议；如属内容决定，标待用户确认 | Codex 设计 | 设计中 |
| V-P2-02 G1 徽章 / `+N` 压低塔上部 | P2 | 设计给四朝向锚点或规则；R9b 实现 | Codex 设计 → Claude | 设计中 |
| V-P2-03 A-02/A-03 选框包住低塔大部、留白 | P2 | 设计给底座紧致框视觉规则；R9b 只改绘制，不改逻辑 1×1 / 命中 | Codex 设计 → Claude | 设计中 |
| 1280@125/150 塔顶 | 既有开放项 | 设计给镜头/缩放/裁切策略；本轮未复现不关闭 | Codex 设计 | 设计中 |
| 8h 补算 ≤3s、切场景卡顿、纹理内存、图像工具发布条款、ft09_b04 三失败 | 既有开放项 | 不在 R9 UI 修复范围，单列项目/发布门禁 | 统筹另行立项 | 未处理 |
| G1 生成表接入方式 | 待 PM 确认 | 不影响 R9a 使用现有表 | PM | 未处理 |

## 2. 执行安排

| 任务 | 主要执行者 | 范围 | 完成标记 |
|---|---|---|---|
| R9a 地貌 v3 候选接入 + 选框（设计规则到位才做） | Claude `term_8a90357c` | `assets/formal/terrain-v3`、sha 门禁 importer、`terrain_v3.gd`、FieldView/Thumbnail；targeted + 全 suite；受影响页全矩阵截图；报告 §24 | `docs/verification/UI-IMPL-R3-R9a.done` |
| R9d 设计决策 | Codex 设计 `term_3bf3e085` | LAY-01 同屏规格、G1 徽章锚点、底座框规则、F01 文案、1280@125/150 策略；不改产品 | `research/2026-10-30-ui-design-pack/design-r9-decisions.done` |
| R9b LAY-01 / 徽章 / 文案 / 视口修复 | Claude（R9a 收口后） | 按 R9d 规格实现；不改契约；重跑 suite / 截图 | `docs/verification/UI-IMPL-R3-R9b.done` |
| 续审 A1：剩余 P0 代表页 + terrain v3 / G1 资源包 | Codex GPT-6 验收 `term_1e2c566c` | 19 个 P0 未审页各 1280@100 day 代表图；terrain v3 六图与 G1 四朝向；不替用户批准 | `research/2026-10-30-ui-design-pack/acceptance-continuation.done` |

## 3. 续审队列

- A1（本轮）：`A-04`、`A-06`、`A-07`、`A-08`、`A-10`、`A-11`、`A-INCOME-PENDING`、`T-01`、`T-07`、`T-08`、`SET-DAY`、`SET-NIGHT`、`STATE-BLOCKED`、`STATE-READONLY`、`STATE-HALT`、`STATE-BANKRUPT`、`STATE-OFFLINE`、`STATE-EMPTY`、`STATE-STALE-LOCK`；外加 terrain v3 / G1-lower-v1 资源包。`STATE-ERROR` 无 R8 截图，单列 not covered。
- A2（下一批）：P1 代表页 `EXP-*`、`BUILD-*`、`FLOW-*`、`H02–H14`、`REG/OPS/RES/DEV` 详情与锁定、`SYS-PROGRESS*`、`LAY-02/04/07/08`、`TERRAIN-*`，每页先 1280@100 day，重点页补 1920 与 night。
- A3（R9b 后）：A-01/A-05/A-02/A-03/REG-LIST/LAY-01 六页返修复验 + 全矩阵抽验；仍不把未看矩阵外推。

## 4. A1 续审结果（2026-11-02 18:48）

- 报告：`research/2026-10-30-ui-design-pack/acceptance-final-visual-continuation.md`；51 张 PNG / 67 个逻辑视图，29/29 产品截图 SHA 匹配，14/14 地貌图与 24/24 G1 SVG SHA 匹配；本会话产品运行 0 次。
- 19 个 P0 有图页面：4 个有限 PASS（T-08、SET-DAY、SET-NIGHT、STATE-BLOCKED）、14 个 needs-fix（多数继承 R8 地貌 v2）、1 个 not-verified（STATE-STALE-LOCK 专属陈旧锁）；STATE-ERROR 无 R8 截图，not covered。未新增经证实的 P1。
- terrain v3：矩形拼接专项有限通过，运行时灰底露边仍 not-verified；新增 A1-P2-02（F04 左上细岩条/右侧大岩壁锐度尺度、F02/F03/F06 孤立树团偏锐），交设计/资源作者评估。
- G1：四朝向徽章仍遮低塔上部（V-P2-02 未解决）；hover/selected 框仍包住低塔大部（V-P2-03 未解决）。
- 新增 A1-P2-01：A-11 与 STATE-BANKRUPT 同屏出现“经营停止”和“发电机 运行中”，需消除当前状态歧义；纳入 R9b，不改模拟/经济。

## 4b. A2 续审结果（2026-11-02 19:19，部分交付）

- 报告：`research/2026-10-30-ui-design-pack/acceptance-final-visual-continuation-a2.md`；100 张实际目视、76 个页面/阶段 ID：29 有限 pass、29 needs-fix、17 fail、1 not-verified；36 张补图因模型上下文容量未验；产品运行 0 次。
- 新 P1 **A2-P1-01**：TERRAIN-F01…F06 在 1280@100 day 的六场地标签态右栏收入/供电路径末列/扩建按钮横向裁切；购买八阶段同现；1920 正常。已并入 R9b，要求 1280×100/125/150 与 1920 全六图复验。
- P2：A2-P2-01 EXP-01/02/04 仍称购买去除“迷雾”（实际树障碍，HANDOFF 不采用暗雾）→ R9d2 给替换文案；A2-P2-02 1020C/ok/none/设置·keys/C 日志/E·s/H·s/heat_broken 等玩家可见内部值 → R9b 中文化；A2-P2-03 LAY-02 当前/应用后时点不清 → R9b 最小标签 + R9d2 规则。
- A2 未完成部分交 A3（R9b 固定候选后补 36 张补图 + 六页复验 + 全矩阵抽验）；不把 A2 的 pass 数当整体通过。

## 5. R9d 设计决策交付状态

- `research/2026-10-30-ui-design-pack/r9-design-decisions.md` 已于 18:41 落盘，含 LAY-01 两尺寸三栏/固定底部动作、G1 徽章避让、A-02/A-03 底座框四朝向、F01 文案建议、1280@125/150 视口规则；参考图 `r9-design/index.html` 与 1280/1920 HTML 已生成，节点/页面溢出检查为 0。
- `design-r9-decisions.done` 尚未落盘：设计终端在最后收尾时遇到 “Selected model is at capacity”，处于重连；文件与参考图已可用于 R9b，不把缺 done 标记写成设计未交付。
- 设计明确保留两项未决：B-LAY-WIDE（1280 下 F05/F06 初始 10 格宽与 75% 三栏冲突）与 B-F01-COPY（新描述内容批准）。R9b 不自行选择 fit/改 D7/改 content。

## 6. 验收要求

- 每张证据记录产品 SHA、page ID、窗口、UI 缩放、主题、场景/存档身份、绝对路径、SHA256；release 图先与 `screenshots.csv` 核对。
- R9a/R9b 必须 `source_unchanged`，经济/content/占地/存档路径 0 diff；terrain v3 导入记录写明 `userVisualApproved=false`、`productIntegrated` 新状态和替换计划。
- 设计决策缺精确规格时标 blocked，不由实现者猜；视觉验收者不参与实现、不改产品/设计/release。
- 任务保持 review；用户当前 SHA 批准、正式发布、Windows、英文、真人首玩、公证均不因本轮自动通过。

## 5. A1 独立视觉续审交付（2026-11-02）

- 角色：独立验收 Codex / GPT-6；用户提供上下文标识 GPT-6-Astra，精确 serving ID 未暴露；分派角色标识沿用本文件 `term_1e2c566c`，不是工具确认的 session ID。未参与产品实现或设计。
- A1 已完成：19 页 / 25 张代表截图，terrain v3 14 图，G1 四朝向昼夜静态及 hover/selected 的 8 张三视图排图，四朝向产品徽章 4 图；合计 51 张文件 / 67 个逻辑视图。每批不超过 4 张。产品截图 29/29、地貌 14/14、G1 源 SVG 24/24 SHA 匹配。
- 结果：4 页有限 pass、14 页 needs-fix、1 页陈旧锁身份 not-verified；STATE-ERROR 无图，not covered。SET-NIGHT 实际看 night，day 未覆盖。产品行为本轮未运行，未把既有会话运行记录冒作本轮实测。
- V-P1-01 在 v3 资源的矩形拼接子项明显改善，运行视口灰边未验证，整项不关闭；v3 相对 R8 未接入且用户未批准，不对并行 R9a 进度作断言。G1 V-P2-02 / V-P2-03 保持开放，仍需设计规则。新增 A1-P2-01 破产页“经营停止 / 发电机运行中”语义冲突，A1-P2-02 地貌障碍群落与底图锐度/尺度不一致。
- 未完成边界：STATE-ERROR、真实陈旧锁夹具、矩阵外缩放/主题/窗口、地貌运行集成及灰边、G1 夜间产品徽章/高缩放/动画、A2、R9b 后原十页复验、用户视觉批准。上述不写成通过。
- 产物绝对路径：
  - `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-visual-continuation.md`
  - `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/visual-review-manifest.json`（保留原 30 条，追加 51 条；原顶层历史字段保留）
  - `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/continuation-g1-renders/`（仅验收诊断渲染）
  - `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-continuation.done`
- 验证：追加清单旧前缀逐项相等、旧顶层字段相等、51 条新记录与报告路径/哈希及文件重新核对通过。研究根没有 Git 仓库，根目录 `git status` 不可用；这不是产品验证失败。无 commit/PR/push/merge；未修改产品、设计、release，未宣布发布。
- 下一步：统筹接收 A1 并分诊新增 P2；R9d/R9b 后安排固定版本复验。A1 标记只表示交付已落盘，整体任务仍 review / needs-fix，不替统筹终验或用户批准。


## A2 独立续审部分交付 / 容量阻塞（2026-11-02）

- Codex / GPT-6（用户上下文标识 GPT-6-Astra；精确 serving ID 不可核实），未参与实现/设计，角色来源 term_1e2c566c。固定 R8 `7c7a9d3f`，不是 R9 工作区证据。
- 实际目视100图：76个代表页/阶段ID + 24张补图，100/100与release CSV SHA匹配；3张为A1徽章图按A2显式范围重看。页面计数：{"needs-fix": 29, "fail": 17, "pass": 29, "not-verified": 1}。功能行为未测，产品实际运行0次。
- 新P1：1280六场地标签态右栏收入/供电路径/扩建横向裁切，1920同类图完整。新P2：扩建迷雾用词与交接要求冲突（authoring也留旧词）、中文原始字段漏译、LAY-02前后台摘要时点歧义。既有V-P1/V-P2保持，未推翻A1。
- 下一批4图工具输出因模型上下文容量截断，未获可视内容，已剔除已读计数；计划剩余36张补图全部not-verified。本轮按用户要求落盘并停止；不把工具阻塞写成产品失败。任务保持review / needs-fix；A2补图子项blocked，done文件只表示部分交付已落盘。
- 报告：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-visual-continuation-a2.md`
- 索引：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/visual-review-manifest.json`（保留原81条，追加100条，共181）；进度/未读矩阵：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/continuation-a2-progress.json`；标记：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-continuation-a2.done`。
- A1报告、原视觉报告、acceptance-final.md和release CSV哈希保持；未改产品/设计/release，无commit/PR/push/merge，不替统筹终验或用户批准。下一步恢复图像容量后按未读清单续补，A3等R9b固定版本。
