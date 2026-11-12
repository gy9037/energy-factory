# UI-IMPL-R3 Slice 1 验证报告（主界面 P0）

状态：**review**（执行者交付；未自我验收，未 push / PR / merge）。

- 任务：`R/tasks/UI-IMPL-R3-20261031.md`；设计基线：`R/research/2026-10-30-ui-design-pack/HANDOFF.md`（R3-income1）与 `_authoring/data.json` 各页 `notes` / `incomeExample` / `variants`（未打开 480MB 离线 HTML）。
- 执行者：Claude（Claude Code CLI，model `claude-opus-5-5`；CLI 未暴露 session id）。单一主要执行者。
- 分支：`feature/ui-design-pack-r3`，基线 `8dad8678f7e833936d4c05a84b4989c86da417b8`。工作树 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`。
- 提交：S1 代码与测试 `1f3cd975`、证据 `662105b8`；S1b 修复 `0a04d068` + 测试修正 `49fc3db6`（§8）；S1c `d299eb2b`（§9）；S1d `56e47c8f`（§10）；S2 `0d47093a` → `af592b09` → `58e14e0d`（§11）；**S3 `4e525fbb` → `f4230d8b`**（§12）。

## 1. 实现内容（按 page ID）

| Page | 实现 | 数据来源 |
|---|---|---|
| A-01 | 右栏“收入与供电”：当前收入卡（金币图标 + 两位小数 + `/秒`，“累计收入 · 近60秒”，“已记录 N 秒 · 售电 X 电量/秒”）、供电路径卡、经营概况卡（设备 N 台 / 经营策略 / 研究点）；底部固定“查看运营 / 扩建土地”；顶栏品牌副标题、`第 N 天 · HH:MM 时段` 时钟、金币图标+千分位数字（无 C）、`N 研究点`、通知/帮助/设置图标；左栏底部 教程 / 设置；状态栏左侧供电链摘要（彩色）+ 主题行 | `Session.observation_view(fid, 0)`：`latest_step.metrics.income_uC`、`window60.totals.income_uC`、`window60.n`；世界设备与场地 |
| A-INCOME-PENDING | 尚无已结算秒：当前收入 `—`（不显示金币图标），累计 `0.00`，“等待首次结算 · 尚无收入记录” | `latest_step == null`、`window60.n == 0` |
| A-02 | 建造时右栏“底座占地 N×M”卡（`✓ 标记可建空位`，G1 加“叶轮可超出底座”）+ 供电路径卡；建造时不淡化其他建筑 | content `size` |
| A-03 | 选中建筑：地图上金色框围其**逻辑占地**（G1 = 1×1 格）并标“G1 底座 · 1×1”，其他建筑 alpha 0.4 淡化；原 B04 精灵尺寸的选中外框改由此框代替（悬停外框保留）；右栏“底座占地 1×1 / 选中建筑高亮 / 其他建筑淡化” + 供电路径卡 | `World.placed_cells` |
| A-04 | 地图工具“场地总览”（窄窗 125/150% 建造或 150% 紧凑时显示“全场”，避免地图列溢出） | — |
| A-05 | 新档空场：当前 `0.00`（无设备=结构性 0，非未知），累计 `0.00`，“尚未产生收入 · 建造并接通供电路径”；六节点全部红色“! 缺少”；状态栏“等待建造”；顶栏 `2,000` | 世界 |
| A-06 | 自始缺输电塔：收入卡红色，`0.00 / 0.00`，“输电缺失 · 当前售电为 0”；“输电”节点红色“! 缺少”，输出箭头红色；状态栏“缺少输电塔” | 同上 |
| A-07 | 离线结果 toast 维持现有行为（真实补算后出现），外壳同 A-01 | 真实 600 秒离线补算 |
| A-08 | 只读条维持现有行为，外壳同 A-01 | 另一窗口持锁（真实 Session） |
| A-09 | blocked 改为居中卡片：锁图标、“暂时无法进入这份存档”、真实原因（原 `无法进入游戏：…` 文本保留）、`查看帮助`(H11) / `新开一局（保留旧档）`（金色主按钮）、备注“备份失败时保留原档并显示原因，不进入新局。”；无世界时隐藏顶栏时钟/金币/研究点空芯片，顶栏状态由原始 `blocked` 改为“无法进入存档” | session.message / notes |
| A-10 | 保存故障条维持；收入卡仍按契约显示最后已结算秒；“扩建土地”禁用 | 同 A-01 |
| A-11 | 破产：地图上方琥珀色“本轮已破产”条 + `开始新一轮…`；右栏标题“本轮已结束”、红色“资金不足以恢复经营”卡；底部“查看帮助 / 开始新一轮…” | session.state |
| SET-AUTO/DAY/NIGHT | 标题“设置 · 仅本次会话”+“Esc 返回”；界面缩放（含说明）；主题 `自动 · 跟经营时间 / 白天 / 夜晚` + 规则“自动：经营 06:00–18:00 白天，其余夜晚。无法读取经营时间时使用白天。”+“不读取电脑凌晨…”；语言 `简体中文`（选中）/`英语（待接入）`（禁用，诚实标未接入）；琥珀色“本版本设置仅本次有效，未保存。”提示框；未接入项；`恢复默认（本会话）` / `关闭`。窗口过矮（1280×720@150）时自动隐藏三条次要说明与分隔线，控件与规则行始终保留 | — |

### 1.1 收入契约（`src/formal/ui/income_summary.gd`，纯函数）

- 当前收入 = 本场最近一个已发布结算秒 `latest_step.metrics.income_uC`；累计 = `window60.totals.income_uC`（本场、近 60 个已记录经营秒的售电毛收入），标“累计收入 · 近60秒”；`n < 60` 时写“已记录 N 秒”，满 60 写“近 60 秒”。µC → 两位小数向零截断，千分位分组。
- 未知不伪装为 0：无可信世界/DTO 不可用 → `—` / `—`；本场尚无已结算秒 → 当前 `—`、累计 `0.00`（零条记录之和）。唯一例外：本场 0 台设备 → 结构性 `0.00`（A-05）。
- 断链（缺阶段或 `connected=false`）→ 红色，当前为最近秒的真实值，**窗口累计保留**；已接通但当期 0 售电 → `zero`（琥珀）；发布早于当前配置（completeness stale/gap）→ 追加“实绩早于当前配置，下一经营秒更新”。
- 收入不是钱包余额：顶栏金币 tooltip 写明“金币余额（钱包），不是收入”。
- 实测（非断言效果图）：demo 8 台布局在线 10 秒，产品自身给出 当前 `1.20`/秒、累计 `12.00`、售电 `24` 电量/秒（`latest_income_uC=1200000`、`window_total_uC=12000000`），与设计快照一致；测试只断言“显示值 == DTO 值”，不硬编码。

### 1.2 供电路径状态（`src/formal/ui/supply_path.gd`）

| 状态 | 条件（只读世界） | 显示 |
|---|---|---|
| 红 · 缺少 | 本场该阶段 0 台（发电机 / 升压站 / 输电塔 / 降压站 / 配电站 / 供电接入站或研究室） | `! 缺少`，该节点输出箭头红色 |
| 红 · 停机 | 发电阶段有发电机但没有一台在发电（含本场暂停发电、全部寿命耗尽/热坏/单机暂停） | `! 停机` |
| 橙 · 风险 | 发电阶段部分发电机未发电，或有超温 / 维修中等 B04 状态 | `! 风险` |
| 绿 · 正常 | 其余 | `✓ 正常` |

每个节点都有悬停说明（台数、原因、设备 # 与状态）。网络四段的容量瓶颈目前**不**映射为橙色（无既定契约，留待 PM 定义）。

### 1.3 主题

自动 = 经营时钟（`(offset_s + t) % cycle_s / 60`，06:00 ≤ h < 18:00 白天），读不到时白天，从不读电脑时钟；手动白天/夜晚与 `--theme=` 启动参数优先；每次会话变化与每秒检查一次。实测：电脑本地 19 时，新档 06:00 → 白天（旧实现会给夜晚）；在线 720 秒到 18:00 → 自动切夜晚。

## 2. 未改动声明

`git diff 8dad8678..1f3cd975 -- src/formal/model src/formal/save src/formal/session content` 为 **0 行**：经济算法、content 数值、占地合同、存档格式/迁移、observations/session 代码均未改。UI 只读 `Session.observation_view()` 与世界。

## 3. 测试

全部在隔离 runtime 中运行（`docs/formal-art/ui_layout_run.py`，源文件复制+manifest 固定，独立 HOME）。结果见第 6 节。

### 3.1 新增 `tests/formal/ui_r3_s1_runner.gd`

- `spec`（headless）：INCOME 纯函数 12 组 + 实机 pending/earning/paused/A-06/A-05；THEME（边界、不可读→白天、06:00 白天与电脑时钟无关、720 秒后 18:00 夜晚、手动/启动参数优先）；SELECT（1280/1920 × 100/125/150：G1 框 = 1×1 基座格、标签、其余全部淡化、N3 全占地、取消选中清空、建造中不淡化、右栏卡片在 inspector 内）；MONEY/PATH（无 C/RP 后缀、金币图标、六节点中文顺序、蛇形、互不重叠、悬停文字、超温→橙）；STATES（halted / readonly / bankrupt / blocked 外壳）。
- `shots`（窗口渲染）：15 页 × 1280×720/1920×1080 × 100/125/150%（A 页 × 白天自动/夜晚手动；SET-AUTO/DAY 仅白天、SET-NIGHT 仅夜晚）= **162 张**；每张做顶栏/状态栏/inspector 在窗口内、文字不截断（`text_audit`）、收入卡完整可见、R3 卡片与路径节点互不重叠、设置框与全部按钮在窗口内、无调试文本的检查，并记录 page/窗口/缩放/主题+来源/fixture/state/world_t/save_seq/收入/sha256。

### 3.2 断言变更台账（只改期望，不放宽）

| # | 文件 | 旧 | 新 | 原因 |
|---|---|---|---|---|
| 1 | `ft10_layout_a1_runner.gd` chain card | `chain_title == "全链未接通"`、`chain_detail` 含“降压” | 路径模型 `["","","","missing","missing",""]`、降压节点“! 缺少”、状态栏“缺少降压站、配电站” | 旧链卡被 R3 供电路径卡取代 |
| 2 | `ft03_ui_runner.gd` ×2 | `科研点 0 RP` / `科研点 1 RP` | `0 研究点` / `1 研究点` | R3 顶栏“N 研究点” |
| 3 | `ft10_s_runner.gd` `clock_theme()` | 电脑本地小时 | `R3Style.theme_for_operating(eco, world.t)` | 任务要求主题跟经营时间 |
| 4 | `ft10_s_runner.gd` 默认来源 | `自动（本地时钟）` | `自动（经营时间）` | 同上 |
| 5 | `m1_feedback_runner.gd` | `OperatingTime` 含“经营第” | 以“第 ”开头且含“ 天 · ” | R3 时钟文案 `第 1 天 · 06:00 早高峰` |
| 6 | `docs/formal-art/ui_layout_run.py` | 18 jobs | + `r3s1`（headless）+ `r3s1-shot`（窗口） | 新 runner |

## 4. 截图

- 运行目录（隔离 runtime，源 manifest 固定）：见第 6 节；PNG 不入库（同既往 suite 约定），清单 `shots-manifest.json` 入库，含每张的产品 SHA、窗口、缩放、主题/来源、场景身份、sha256。
- 场景身份：`demo-8 · 10 s online`（G1/C1/N1–N4/U1/R1 同 release demo 布局，由真实 `Commands.build` 生成，非 demo 存档冒充新档）；`demo-8 · t=0`；`new save · empty`；`demo-7 without N2 · 10 s online`；`demo-8 · 600 s offline`；`demo-8 · other window holds the lock`；`content 1.0.0 save (mismatch)`；`demo-8 · 10 s online · save fault`；`demo-8 · bankrupt round`。均为 `--verification-dir` 测试目录，顶栏会带“（验证目录）”标记（既有行为）。
- 夜晚变体使用手动 `--theme=night`（状态栏显示“主题：夜晚 · 启动参数”）；白天变体为自动（经营 06:00–06:10）。

## 5. 偏差、冲突与未完成（需协调/设计决定）

1. **【规格冲突，待决定】G1 选框位置。** 设计 A-03 要求“G1 逻辑 1×1，选框围底座”。现有 G1 精灵从逻辑格向下绘制约 2–3 格（G1 addendum §5：视觉外溢、占格 1×1），**画面上的塔基落在逻辑格下方一格多，逻辑 1×1 格内是轮毂**。当前实现框住逻辑 1×1 格（与命中/占地一致，诚实表达 1×1），但视觉上不是“围底座”。可选：(a) 维持框逻辑格；(b) 框画面塔基（与点击格不一致）；(c) 调整 G1 精灵投影使塔基落在逻辑格（属美术/投影改动，可能波及地形切片）。未擅自选择 (b)/(c)。
2. A-02/A-03/A-07/A-08/A-09/A-10/A-11 的 R3 效果图仍是旧“售电收入 · 待结算”样式，收入补充只更新了 A-01/A-05/A-06/A-INCOME-PENDING。本实现所有页统一按收入契约显示（例如 A-10 保存故障时显示故障前最后已结算秒 1.20），以满足“正常收入不能一直待结算”。请设计复核时按契约判断。
3. 地图仍为现有场地美术（地形/扩建分层 F01–F06 不在本切片），与效果图的连贯湖岸/林丘地貌不同；“已购 8×8 · 64 格 · 外围为永久地貌”角标未做（依赖地形切片语义）。
4. 建造菜单、扩建/维修/升级等弹窗与选中面板动作按钮仍为 `N C`（明确不做：建造菜单、弹窗流程）；本切片只去掉顶栏/收入卡/概况的 C。
5. 右栏三张卡之后仍保留原有 本场实绩 / 运营·扩建 / 设备 / 进度 / 更多 区（可滚动），因优先级切换、研究、暂停发电、自动维护、结束本轮等功能在效果图中没有其他入口；去掉会丢功能。
6. 选中时既有 A3 覆盖层（圆形节点 + “G1 风力发电机 · 运行中”标签 + 供电连线）仍显示；效果图 A-03 无圆点/连线。现有 a1 overlay 测试依赖该行为，未在本切片改。
7. 状态栏按钮保留“教程… / 帮助… / 离线结果… / 通知历史…”文案（效果图为无省略号的链接样式，且无“离线结果”）。左栏 教程/设置 在 1280×720@125/150 放不下时隐藏（顶栏/状态栏仍有入口）；主题行在窄窗 ≥125% 隐藏；状态栏通知最多两行，超出以省略号截断并在悬停显示全文。
8. A-11 右栏未做效果图中的“本轮状态（金币/收入/发电机/本轮救助）”与“新一轮”说明卡；救助状态没有现成只读字段，未猜。
9. 供电路径“风险”只来自发电机状态；网络容量瓶颈未定义为橙色。
10. 英文全套未做（明确不做）。
11. 测试夹具：窗口模式启动时 OS focus-in 会把下一秒当作恢复补算（既有 FT-02 行为），截图 harness 在挂载后清除 `resume_hint`，只影响测试，不改产品。

## 6. 隔离 suite 结果

| 运行 | head | 结果 |
|---|---|---|
| 基线 `docs/verification/evidence/ui-layout/r3s1/baseline/final-integrity.json` | `8dad8678`（改动前） | FINAL **True**，source_unchanged true；18 jobs 0 failures |
| **`docs/verification/evidence/ui-layout/r3s1/suite-r3s1/final-integrity.json`** | `1f3cd975` | FINAL **True**，source_unchanged true，source manifest `89304e94…`；**20 jobs / 0 failures**：spec 461 · a1 1056 · art 341 · matrix 3393 · ft03ui 199 · ft07ui 20365 · help 660 · settings 143 · tutorial 225 · notify 137 · pages 52 · details 56 · sale 319 · firstrun 44 · matrix-shot 3571 · a1-shot 995 · firstrun-shot 37 · **r3s1 250** · **r3s1-shot 4311** |

- 截图（162 张，未入库）：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s1/jobs/r3s1-shot/screens/<PAGE>-<W>x<H>-<pct>-<day|night>.png`；清单（入库）`docs/verification/evidence/ui-layout/r3s1/suite-r3s1/shots-manifest.json`，162 张 sha256 复核全部一致，每条带 product_sha `1f3cd975…`。
- suite 外补跑：`m1_feedback_runner` 71/0（断言 #5 所在文件，不在 suite 列表）。`ft05_v03` 需外部 mode 参数且 M1 归档本就未闭合，未运行。
- ft07ui 检查数随运行在 20205–20480 间浮动（基线 20205、hotfix2 20480），均 0 failures，非本次引入。

## 7. 证据标签

- 收入契约、主题、选中、货币、路径状态：**已验证**（新 runner spec 实机断言 + 纯函数断言）。
- 布局无重叠/裁切：**已验证（几何/文字度量）** + 执行者目视抽查若干 PNG；逐页视觉一致性**待 Codex 设计按 page ID 复核**。
- 经济/存档 0 diff：**已验证**（git diff）。
- 打包导出、Windows：**未做**（本切片未要求）。


## 8. S1b 修复（2026-10-31，依据自查 `docs/verification/UI-IMPL-R3-S1-selfcheck.md` 与协调采纳的 P1）

只改 UI；`git diff 8dad8678..49fc3db6 -- src/formal/model src/formal/save src/formal/session content` = **0 行**。没有改动契约。

| P1 | 实现 | 验证 |
|---|---|---|
| 1 右栏 | 只显示 标题“收入与供电”+场地名（可建格数移到 tooltip）/ 收入卡 / 供电路径卡 / 经营概况卡 + 底部“查看运营 / 扩建土地”。本场实绩、运营·扩建、设备、进度、更多 全部移入不可见的 `Offstage`（控件保留 handler；对应功能在 运营/研究/设备 信息页）。**“结束本轮…”放在运营页底部**：先关闭信息页，再打开原有的两步确认。主界面隐藏“本场目标”卡（文案仍计算）。 | r3s1 `R3S1b`：可见子项只有三卡；运营页按钮 → 确认框 tag `new_round`；取消后轮次不变；导出 probe 与首档走查改为真实点击运营页 |
| 2 教程 | TutorialEntry 改为 MapStack 中地图下方的整条停靠条（地图让位；建造/选中时也保留，避免地图尺寸跳动）；R3 样式（金色左边线、“跳过”+金色“开始引导”）；文案仍为真实的“开始引导 / 跳过”，不承诺 GUIDE 高亮 | 停靠条位于地图下方、与地图列同宽；firstrun / t1b 断言 |
| 3 建造 | 只在 `Commands.placement_reasons` 为空的锚点（当前种类与朝向下整块占地合法）画绿 ✓，按 (kind, rot, seq, t, 设备数) 缓存；去掉红 ✗；建造时不画供电连线和设备名牌；右栏为 标题“建造<名称>”+金币图标价格、底座占地 / 设备参数（额定出力·热量·寿命，中文单位）/ 供电路径 三卡；底部“取消 / 确认放置”，确认 = 对当前预览锚点提交与左键相同的 build 命令（无合法预览时禁用，tooltip 写原因）；拒绝原因与无散热告警仍显示（字号缩小） | 每个 ✓ 都合法，且可见范围内每个合法锚点都有 ✓（逐格比对）；确认放置后在预览锚点多出 1 台 C1 |
| 4 选中 | 覆盖层不再为选中设备画圆点、长标签和连线（只保留 FieldView 金框 +“<名称>底座 · W×H”）；连线只在“电网”开关打开时显示；设备名牌默认隐藏、仅悬停显示；G1 选框维持逻辑 1×1；右栏为 名称 /“已建设 · L0 · 状态”/ 三卡；底部“移动 / 暂停发电 / 升级”（升级按钮无 C，费用和原因在 tooltip，不可升级时显示“升级（不可用）”）；维修仅在可执行时出现；定位、取消选中、详细文字收在“更多 ▾” | a1 overlay 与 R3S1b 断言 |
| 5 状态栏 | 右侧为扁平文字链接“教程 / 帮助 / 通知历史”（无省略号；教程推荐移到 tooltip）；“离线结果”无记录时隐藏；通知为空时不画空胶囊，改显示“鼠标悬停查看 · M 移动 · R 旋转 · Esc 返回”；顶栏只显示“已保存”，代数和“验证目录”移到 tooltip；顶栏行垂直居中 | R3S1b；ft05_s1 期望同步 |
| 6 A-11 | 新增“本轮状态”卡：金币（钱包）、收入“— /秒”（破产后不再结算，不显示假 0）、发电机（运行中或 B04 状态）、本轮救助（`world.first_aid_used`，已有字段）；新增“新一轮”卡：“设备与土地将重置；科技、研究点、成就与图纸保留。”；红卡原因只用真实字段组合 | R3S1b |
| P2 | 顶栏行垂直居中已做；建造菜单卡片/筛选（S1c）、坐标栏默认隐藏、缩放百分比、胶囊细化**未做** | — |

### 8.1 断言变更台账（S1b，接 §3.2）

| # | 文件 | 变化 | 原因 |
|---|---|---|---|
| 7 | `ft10_layout_a1_runner.gd` a2_build_detail | 原：hero 图标、2×2 造价/占地/出力/热度、可见“放置规则”；新：标题“建造风力发电机”+价格 360 与金币图标、底座占地 1×1、设备参数（额定出力 24 电量/秒·+热量/秒·寿命）、放置规则保留在模型中但不显示、底部“取消 / 确认放置” | P1-3 |
| 8 | 同上 a2_selected_detail | 原：“#1 G1 风力发电机”、2×2、可见“电网连接”、6 个操作分组；新：名称、“已建设 · L0 ·”、设备参数、底部“移动 / 暂停发电 / 升级”、维修按需、定位/取消选中/文字在“更多”（展开后可见并在面板内） | P1-4 |
| 9 | 同上 a2_goal_and_tags | 原：目标卡可见且在地图内；新：目标卡隐藏、文案仍计算 | P1-1 |
| 10 | 同上 a1_hud_cards、`ft10_firstrun_runner.gd` | 原：教程卡在地图左下、建造时隐藏、位于目标卡之上；新：地图下方整条停靠、同宽、建造时保留（toast 仍隐藏） | P1-2 |
| 11 | 同上 a1_overlay_polish | 原：选中时画圆点和连线、建造时画连线；新：都不画，仅“电网”开关可显示连线；选中由 FieldView 金框表示 | P1-3/4 |
| 12 | `ft10_ui_notice_runner.gd` | 教程入口样式：原 notice-info SVG；新：R3 平面条 + 金色左边线（其余通知不变） | P1-2 |
| 13 | `ft10_firstrun_runner.gd` 截图像素取样 | 原：取第一个迷雾格（可能被教程条遮挡或在视野外）；新：只取可见格，E2 不可见时改用一帧“场地总览”取样 | 地图让位后的测试几何 |
| 14 | `ft10_t1b_runner.gd` | 原：按钮文字“教程…”/“教程：TUT-0x …”；新：按钮“教程”（flat），推荐写在 tooltip | P1-5 |
| 15 | `ft05_s1_ui_runner.gd`（不在 suite） | saved_text 原“已保存 · 第 N 代（验证目录）”，新“已保存” | P1-5 |
| 16 | `m1_package_probe.gd`、`firstrun_walkthrough.gd`（导出/走查驱动） | 优先级与结束本轮改为真实点击运营页 | P1-1 |

a1 检查数 1056→1028：减少的是被替换的旧断言（目标卡 3 项合为 1 项、A2 详情项合并），没有放宽保留项。

### 8.2 结果

- 隔离 suite `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s1b2/final-integrity.json`：**FINAL True，source_unchanged true，head `49fc3db6`，20 jobs / 0 failures**：spec 461 · a1 1028 · art 341 · matrix 3393 · ft03ui 199 · ft07ui 20215 · help 660 · settings 143 · tutorial 225 · notify 137 · pages 52 · details 56 · sale 319 · firstrun 44 · matrix-shot 3571 · a1-shot 965 · firstrun-shot 37 · **r3s1 296** · **r3s1-shot 4287**。
  - 中间一次运行 `suite-r3s1b`（head `0a04d068`）FINAL False：firstrun-shot 37/1，失败点是台账 #13 的像素取样落在教程条/视野外，修正后为本次。
- suite 外：首档走查（真实窗口）30/0；`ft10_ui_notice_runner` 窗口版 2055/0；`m1_package_probe` 在源码工程跑 22/23，唯一失败是“verification root selected”（该 probe 设计为打包运行，与 UI 无关）；`m1_feedback` 71/0（S1 时）。
- 162 张截图：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s1b2/jobs/r3s1-shot/screens/`，清单 `shots-manifest.json`（sha256 复核 162/162）。
- **给设计复核的四张对照**（左效果图、右实际，1280×720@100 白天，产品 `49fc3db6`）：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s1b2/compare/A-01-compare.png`、`A-05-compare.png`、`A-02-compare.png`、`A-03-compare.png`。

### 8.3 仍待决定 / 未做

- G1 选框按决定维持逻辑 1×1：画面上框在轮毂格，塔基在下一格。
- “本场目标”卡在主界面隐藏，但教程面板里的目标仍在。
- P2 未做：建造栏卡片/筛选重做（S1c）、坐标栏默认隐藏、缩放百分比、顶栏胶囊细化；地形/迷雾仍属地形切片。
- A-11 的“金币”行没有金币图标（纯数字）。截图夹具把破产标记设在健康世界上，所以“发电机”显示“运行中”，属夹具设定，不是破产原因演示。
- 工作树中有 Godot 生成、未跟踪的 `src/**/*.uid` 文件（来自一次在产品目录直接运行测试），未提交、未删除。


## 9. S1c（2026-10-31；依据 `R/research/2026-10-30-ui-design-pack/review-s1b-opencode.md` 与协调批准的决定 D1–D6）

只改 UI；`git diff 8dad8678..d299eb2b -- src/formal/model src/formal/save src/formal/session content` = **0 行**；没有改动契约。计划见 `docs/verification/UI-IMPL-R3-S1c-plan.md`。

| 项 | 实现 | 验证 |
|---|---|---|
| A-05 教程条（复核 P1） | 主按钮改为“查看入门教程”，补一句“打开入门教程，了解建造与供电步骤。”，保留“跳过”，不承诺高亮；金线只在左侧；标题和主句加粗（FontVariation），说明用次级色 | firstrun 断言（文案与说明）；走查 30/0（点击后仍打开 TUT-01 面板） |
| G1 底座（复核 P1，A-02/A-03 同一根因） | 根因：G1 的 v004/B04 美术是按旧 1×3 占地画的，塔基比放置锚点低约 1.8 格；B04 的 G1 悬停/选中外框资产也仍框 3 格。修法是**投影校准**，不是挪框：`FieldView.sprite_rect` 对 G1 按旋转（r0/r180 画布 124×321、r90/r270 画布 324×171）把塔基（桅杆脚 = 转子轴 x，落在底座平台/地面阴影上，取自 B04 rotorless SVG 实测：(62,219) / (162,144)）放到逻辑 1×1 格中心，塔身和叶轮向上外溢（D-04）。预览、选中框、命中格三者一致；占地合同不变（仍是 1×1）。过期的 3 格外框资产改为按真实格画的边框。**不需要美术拆层**；尚未处理 BUILD-MOVE 说明中“塔身遮挡底座时上部淡化”的效果，那一项需要独立叶轮层，仍属美术拆层后续（未闭合）。 | r3s1 R3S1c：r0–r270 塔基与格心距离 ≤ 1.5px；占地 = [(2,2)]；选中框包含画出的塔基；标签在框下方 |
| A-02 建造栏（S1c） | R3 模式（仅主界面建造栏，布局草稿的一行菜单不变）：“建造”+“22 类”（D3，始终为总数）；筛选“全部 / 发电 / 散热 / 电网”，严格按 A-02（D1，按 content role 归类，储能/接入/科研只在“全部”里）；两行卡片（圆底菜单图标、名称、金币图标 + 千分位价格 · W×H[ · N格] · 状态）；状态为 可建造 / 金币不足 / 只读 / 需 Tx（D2）；tooltip 说明“‘可建造’只表示科技与金币满足，落点以地图上的 ✓ 为准”（D6）；选中卡金色；“未解锁 · N”；列表可滚动；“结束建造（Esc）”常显（未在建造时点它会收起建造栏）；当前建造的种类被筛选隐藏时保留建造，并提示“正在建造：…（不在当前分类）”（D4）；不显示设计标注（D5） | R3S1c：每个筛选的集合 = content role、计数始终为 22、G4“1,400 · 2×2 · 3格 · 需 T2-00”、D4 提示、能滚到最后一张、结束建造的两种行为；art：22 张卡（主题图标 24×s、名称、第二行逐张现算、tooltip、FOCUS_NONE、不截断）+ 换主题 + 125% + 逐张选中金卡 |
| P2 | A-02 合法格标记改为深绿圆底 + 浅色勾；A-02/A-03 底部操作区加分隔线，面板内键鼠提示隐藏（状态栏已有）；禁用按钮文字提亮；A-03 标签改为“风机底座 · 1×1”，放在框下方 | 截图目视 + 断言 |
| 留给 S1d | 顶栏胶囊、坐标栏、缩放百分比、右栏宽度和间距；A-11 金币行图标 | — |

### 9.1 断言变更台账（接 #16）

| # | 文件 | 变化 |
|---|---|---|
| 17 | `ft10_art_runner.gd` 建造菜单两个用例、`ft10_layout_a1_runner.gd` 卡片、`ft10_12slot_runner.gd` menu_record | 原：读 Button.text（“[▶ ]G1 风力发电机\n360 C · 1x1 · 24 E/s”）与 Button.icon（32×s）。新：读卡片节点，图标是同一 MenuArt 资源（24×s），名称和第二行逐张由 catalog 与世界现算，选中改为金色样式（不再用 ▶）。布局草稿的一行菜单仍按原断言检查 |
| 18 | `ft10_layout_a1_runner.gd` a2_locked_cards | 原：禁用卡文字“G2 太阳能阵列\n需 T3-00 …”；新：卡片第二行以“需 T3-00”结尾，tooltip 含科技名（D2） |
| 19 | 同上 build / selected hint | 原：面板内键鼠提示在面板内；新：R3 模式隐藏（状态栏有），底部分隔线可见 |
| 20 | `ft10_firstrun_runner.gd`、`ui_r3_s1_runner.gd` | 教程按钮“开始引导”→“查看入门教程”+说明；选中标签“风力发电机底座”→“风机底座” |

a1 检查数 1028→1034（新增）；r3s1 296→329（新增 R3S1c）。

### 9.2 结果

- 隔离 suite `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s1c/final-integrity.json`：**FINAL True，source_unchanged true，head `d299eb2b`，20 jobs / 0 failures**：spec 461 · a1 1034 · art 341 · matrix 3393 · ft03ui 199 · ft07ui 20565 · help 660 · settings 143 · tutorial 225 · notify 137 · pages 52 · details 56 · sale 319 · firstrun 44 · matrix-shot 3571 · a1-shot 971 · firstrun-shot 37 · r3s1 329 · r3s1-shot 4287。
- 提交前的 targeted 运行：a1、art、ft03ui（真实点击）、ft07ui 20285/0、matrix、tutorial、settings、r3s1 全绿。
- suite 外：首档走查（真实窗口，`d299eb2b`）30/0。
- 162 张截图：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s1c/jobs/r3s1-shot/screens/`，清单 `shots-manifest.json`（sha256 复核 162/162）。
- **四页对照（复核用）**：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s1c/compare/A-01-compare.png`、`A-05-compare.png`、`A-02-compare.png`、`A-03-compare.png`。

### 9.3 未闭合 / 注意

- 塔身遮挡底座时上部淡化（BUILD-MOVE 说明）未做，需要美术拆出独立叶轮层：拆层任务为 G1 rotorless 塔身 + 叶轮分层并带遮挡淡化规则，r0–r270 × 昼/夜。当前投影已让底座与逻辑格一致，此项是视觉增强。
- 储能、接入、科研只能从“全部”找到（D1 严格按 A-02）。
- 动态事实（合法锚点逐格一致、确认放置、移动后的位置）已由 R3S1b/R3S1c 断言覆盖；“点选 → 移动 → 位置一致”的 G1 端到端点击验证可由 PM 功能验收补做。


## 10. S1d（2026-10-31；P2 外观收口，协调指定范围）

只改 UI；`git diff 8dad8678..56e47c8f -- src/formal/model src/formal/save src/formal/session content` = **0 行**。布局草稿功能、经济、content、占地、存档都没动。

| 项 | 实现 |
|---|---|
| 顶栏 | 深色条加底边线；时间、金币、研究点做成 R3 细边胶囊（18×s 图标，垂直居中，金币加粗）；品牌改为图标 + 两行（能源工厂 / 经营与建设）；保存状态为灰色纯文字 + 小状态图标（代数和验证目录在 tooltip，S1b 已做） |
| 左栏 | 扁平项；只有当前项（打开建造栏时的“建造”）带金色框 |
| 地图工具栏 | 只启用一个场地时显示加粗纯标题“F01 平原试验站”，两个及以上才显示切换标签；不再重复显示 75%，缩放按钮的 tooltip 写“当前 N%”；左侧留白 |
| 坐标栏 | `FieldView.coords`：主地图默认隐藏，放置（建造 / 移动预览）或键盘光标时显示；隐藏时不占空间，出现时不重排地图（格子不动，坐标条盖在地图上缘和左缘）；布局草稿视图保持常显 |
| 右栏 | 宽度按 R3 效果图实测：1280 为 330，1920 为 370（`LayoutSpec` 的 insp / insp_sel，原 README 值为 300/320、340/360；地图最小 400 和 D6 收窄规则不变）；标题加粗，卡片间距 12×s，底部操作区加分隔线 |
| A-05 | 金线在左、字重、说明（S1c 已做，本轮复核过截图） |
| A-02 | 深绿圆底勾、底部操作区分隔（S1c 已做） |
| A-03 | “风机底座 · 1×1”在框下方、底部按钮对比度（S1c 已做） |
| A-11 | 金币行补金币图标；破产提示条改用 R3 深琥珀样式 |

### 10.1 断言变更台账（接 #20）

| # | 文件 | 变化 |
|---|---|---|
| 21 | `ft10_layout_spec_runner.gd` | inspector 期望 300/320、340/360 → 330/330、370/370（R3 效果图实测） |
| 22 | `ft03_ui_runner.gd` T-10、`ft07_ui_runner.gd` e01_cancels | 新增断言：坐标条默认隐藏（hdr 0）。这两段专门测坐标条机制（随缩放变化、点在坐标条上不命中格子、拖到坐标条上），所以在段内把坐标条设为常显后再测；T-10 的“初始居中”改为对照放置时的整视图矩形（坐标条后出现时不重排地图，这是有意设计） |
| — | `ui_r3_s1_runner.gd` | 新增 R3S1d（宽度、品牌、胶囊、纯文字保存态、单场地标题、缩放百分比、坐标条默认隐藏/建造时显示且地图不动/结束后隐藏、底部分隔、左栏仅当前项加框、A-11 金币图标）；主题用例加 `settle_t`：等世界时间真正到达目标秒再断言（S1d 期间一次运行出现 t 落后，复跑通过，见 10.3） |

### 10.2 结果

- 隔离 suite `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s1d/final-integrity.json`：**FINAL True，source_unchanged true，head `56e47c8f`，20 jobs / 0 failures**：spec 461 · a1 1034 · art 341 · matrix 3393 · ft03ui 205 · ft07ui 20390 · help 660 · settings 143 · tutorial 225 · notify 137 · pages 52 · details 56 · sale 319 · firstrun 44 · matrix-shot 3571 · a1-shot 971 · firstrun-shot 37 · r3s1 379 · r3s1-shot 4287。
- 提交前 targeted（同源码）：a1、art、matrix、ft03ui 205/0、ft07ui 20245/0、settings、tutorial、help、firstrun、r3s1 全绿。
- suite 外：首档走查（真实窗口，`56e47c8f`）30/0。
- 162 张截图重拍：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s1d/jobs/r3s1-shot/screens/`，清单 `shots-manifest.json`（sha256 复核 162/162）；四页对照 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s1d/compare/A-01-compare.png`、`A-05-compare.png`、`A-02-compare.png`、`A-03-compare.png`。

### 10.3 注意

- 不稳定一次：本地 r3spec 跑过一次 `R3S1-theme` 失败（在线 720 帧后世界只到 09 时）；连续两次复跑都通过。原因判断为机器忙时 Session 把已入账的秒分到之后几帧补算，测试在补完之前就断言了（**推断，未定位到具体代码行**）。测试已改为等世界时间到达目标再断言；产品逻辑未改。
- 仍有差异（不属 S1d 范围）：地图仍是现有场地美术（地形切片）；右栏宽度改了 LayoutSpec 数值，这影响所有使用 A 布局的页面（信息页、设置等不受影响，它们是全屏模态）。


## 11. S2（2026-11-01；新档/异常页面 + S1c 复核修复）

依据：任务 S2 指令、`R/research/2026-10-30-ui-design-pack/review-s1c-design.md`（P1 遮挡 + 3 个 P2）、`review-s1c-opencode.md`、设计 `pages-r3/{T-*,STATE-*}` 与 data.json notes。只改 UI；`git diff 8dad8678..58e14e0d -- src/formal/model src/formal/save src/formal/session content` = **0 行**；没有改动契约。

### 11.1 S1c 复核修复

| 项 | 实现 | 验证 |
|---|---|---|
| **P1 G1 遮挡**（选中/移动时塔身或叶轮挡住底座） | 用**现有** rotorless 塔身 + 叶轮帧两层，无新美术：塔身贴图在底座平台上沿切成上下两段（`G1_SPLIT` 200 / 125，取自 B04 SVG），各自设透明度。任何 G1 的塔身/叶轮压到选中框或建造/移动预览的占地时，只淡化上段（0.35），底座保持原样。选中建筑本身从不整体淡化。G1 预览底座 0.9 实体、上段 0.45。选框改在名牌和徽章之后绘制，成为地图最上层 | R3S2-fixes：选中 G1 的 base/upper 都为 1.0、不算遮挡；前排 G1 盖住选中格时 occluding 为真且 upper < base；被淡化的矩形覆盖选中框、不含其底座；建造预览同样只淡化前排塔身、其底座为 1.0 |
| P2 远景重复选中圈 | 远景分支在 `r3_quiet` 下不再画 selected 光晕/圆环，状态点保留，金框仍是唯一选中标记 | 远景：dots 存在、`far_selected_ring` 为 false、selection_model 非空 |
| P2 A-03 常驻“更多”行 | 删除“更多 ▾”；名称右侧加“设备详情…”，打开“设备”页并定位到这台设备（长详情、维修、定位都在该页）；维修仍仅在可修时出现在面板 | a1：无常驻长详情/定位/取消选中；设备详情按钮打开 devices 页且 device_id 一致 |
| P2 建造成功通知残留 C/代号 | 建造/扩建/维修通知改为中文名 + 格 + 朝向 + “花费 N 金币”（状态栏是纯文字，放不了图标，以“金币”文字代替） | “已建造散热风扇（E5，朝向 ↑），花费 50 金币”；无“ C”、无“C1” |

### 11.2 S2 页面

| Page | 结果 | 说明 |
|---|---|---|
| T-01 / STATE-EMPTY | 已实现（= A-05 状态） | 文案按已批准临时替代（查看入门教程），不用“开始操作引导 / 跟随高亮” |
| **T-02** | **blocked** | 效果图是 GUIDE 式操作引导（展开建造栏、高亮卡片、右栏“选择风力发电机”），依赖 GUIDE-1–5 行为契约；现有入口只打开 TUT-01 面板。未猜 |
| T-06 | 已实现 | ConfirmDialog 改为 R3 外观（图标 + 标题 + Esc 返回、正文按文字高度、先“返回”后金色主按钮）；文案按设计；备份目录只显示目录名，不显示个人完整路径 |
| T-07 / STATE-OFFLINE | 已实现（视觉） | 离线摘要卡：标题、真实数字、“结果已计入存档，无需领取。”、“查看离线报告”、×；与新手教程条并存。**未改**“离线 ≥ 60 秒自动弹完整结果卡”的旧 D1 行为：设计注明与 D1 有行为差异、需集中确认（**决定待定**） |
| T-08 | 已实现 | 接管改为先确认（保持只读 / 已关闭其他窗口，接管）；确认后走原有接管流程 |
| STATE-BLOCKED | 已实现（内容不符） | “存档兼容性”+ 设计文案只用于内容/规则不符；未来版本、全部无效的专用文案设计未补（HANDOFF §3），仍显示真实原因 |
| STATE-READONLY / STALE-LOCK | 已实现（合并） | 产品无法区分“另一窗口在用”和“异常退出留下的锁”（无锁陈旧检测），所以用一个如实的标题和说明（“另一窗口可能正在使用这份存档 … 若是上次异常退出留下的锁 …”），session 原文放 tooltip。**分开显示需要锁陈旧检测契约**，未做 |
| STATE-HALT | 已实现 | 标题“保存失败，经营已暂停” + 真实故障文字；顶栏“保存失败” |
| STATE-BANKRUPT | 已实现 | 顶栏“本轮结束”，副标题“F01 · 第 N 轮”，本轮状态 / 新一轮卡（S1b） |
| **STATE-ERROR** | **blocked** | 设计稿标题是占位（“error · 状态与恢复入口”），正文是设计说明而不是用户文案；产品里对应的 session `error` 是启动失败（内容校验 / 存档目录无效），其专用文案与无地图背景尚未出图（HANDOFF §3）。未猜 |
| **GUIDE-1–5** | **blocked** | proposal，未建立行为契约 |

### 11.3 断言变更台账（接 #22）

| # | 文件 | 变化 |
|---|---|---|
| 23 | `ft05_s1_ui_runner.gd`（不在 suite） | 建造通知期望改为“已建造<名称>（格，朝向 ↑），花费 N 金币” |
| 24 | `ft10_layout_a1_runner.gd` a2_selected_detail | 原：“更多 ▾”展开定位/取消选中/长详情；新：面板内无这些项，“设备详情…”打开设备页并定位到该设备 |
| 25 | `ft10_firstrun_runner.gd` | 确认框标题“新开一局（保留旧档）”→“旧档 · 保留备份开新局”；新增“不含完整个人路径” |
| 26 | `ft10_ui_s2_runner.gd`（不在 suite） | 顶栏期望去掉代数/验证目录标记（S1b 起已移到 tooltip），并改为 保存失败 / 只读 / 本轮结束 |
| — | `ui_r3_s1_runner.gd` | 新增 R3S2-fixes、R3S2-pages；截图页加入 T-01/T-06/T-07/T-08/STATE-×7（共 26 页，294 张）；测试辅助 `ticks()` 等世界时间真正推进且 session 空闲后再断言（机器负载约 30 时，钉住的时钟秒会分多帧补算）；主题用例从 t=719 的世界开始，不再连跑 719 帧 |

### 11.4 运行记录（含失败尝试，未当作通过）

| 尝试 | head | 结果 | 原因 |
|---|---|---|---|
| `suite-r3s2` | `0d47093a` | FINAL False：ft03ui 超时 + 写入失败 | 共享磁盘满（“无法写入 pending（12）”、“Could not create directory（20）”）；同代码本地 ft03ui 205/0 |
| `suite-r3s2b` | `0d47093a` | 中止 | 截图发现确认框高度问题，修复后中止，目录已删（无结果） |
| `suite-r3s2c` | `af592b09` | FINAL False：ft07ui 25 失败 | 同样是“无法创建验证目录（20）”，失败点在 D04/E01 |
| `suite-r3s2d` | `af592b09` | FINAL False：ft07ui 96、r3s1-shot 4 | “Could not create directory”、“Can't save PNG（12）”；失败点换成 NAV-05（锁/目录建不出 → readonly/error）。同代码在隔离 runtime 本地 ft07ui **20265/0**、无引擎错误 → 判定为磁盘满，**不是回归** |
| **`suite-r3s2e`** | **`58e14e0d`** | **FINAL True，source_unchanged true，20 jobs / 0 failures** | spec 461 · a1 1028 · art 341 · matrix 3393 · ft03ui 205 · ft07ui 20215 · help 660 · settings 143 · tutorial 225 · notify 137 · pages 52 · details 56 · sale 319 · firstrun 44 · matrix-shot 3571 · a1-shot 965 · firstrun-shot 37 · r3s1 452 · r3s1-shot 7323 |

- 磁盘：卷整体 100%（约 2–3 GiB 可用，随其他进程浮动）。只清理了本任务可再生的 runtime/home/scratch 和 /tmp 临时日志；结果 JSON、截图和清单都保留。
- 截图：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s2e/jobs/r3s1-shot/screens/`，294 张（26 页 × 1280/1920 × 100/125/150 × 昼/夜，SET 页按自身主题），清单 `suite-r3s2e/shots-manifest.json`（sha256 复核 294/294）。效果图只有 1280/1920@100 白天；125/150 与夜晚按比例实现，由几何断言兜底。
- 对照（左效果图、右实际，1280@100 白天）：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s2e/compare/` 下 15 张，包括 A-01/A-05/A-02/A-03、T-01/T-06/T-07/T-08 和 7 个 STATE 页。
- suite 外：首档走查（真实窗口，`58e14e0d`）30/0。

### 11.5 未闭合 / 待决定

1. T-07：离线 ≥ 60 秒仍自动弹完整结果卡（旧 D1）；设计提案改为引导期间只显示非模态摘要，**需集中确认**后再改。
2. STATE-STALE-LOCK 单独显示需要锁陈旧检测（契约）；当前与 READONLY 合并为如实文案。
3. T-02、STATE-ERROR、GUIDE-1–5：blocked（见 11.2）。
4. 地图初始视野不为 G1 向上外溢留边（opencode A-01 P2：叶片在顶边被截），本轮未做。


## 12. S3（2026-11-01；场地与建造：EXP-*、BUILD-*；地貌 blocked）

依据：任务 S3 指令、HANDOFF（23:12 版，新增 terrain-layers1）、`terrain-layers-spec.json`、`terrain-layers/F01/*`、`F01-production-checklist.json`、设计 `pages-r3/{EXP-*,BUILD-*}`。S1c 两份复核之后没有新复核；S1c 的 P1（G1 遮挡）已在 S2 修复，尚未复验。只改 UI；`git diff 8dad8678..f4230d8b -- src/formal/model src/formal/save src/formal/session content` = **0 行**；没有改动契约。

### 12.1 地貌：blocked（含 F01 白天）

- terrain-layers1 规格把 `F01-landscape.png`、`F01-cleared.png`、`F01-night.png` 标为 `direction-reference-only`、`productionLayer: false`、`collisionSource: false`；总状态为 “specification-delivered; production-art-not-delivered”。F01 生产清单 16 项全部 “not-tested-production-missing”（2000×1200 公共画布、base/permanent/E1/E2 分层、R8 掩码、昼夜配准都不存在）。
- 整图 1672×941，与逻辑 16×12（地图 rect [200,150,1600,900]）没有配准。按逻辑图，外圈是永久 `^`、8×8 外一圈是 E1、右侧是 E2；而整图在这些位置画了湖和河。F01-cleared 与 landscape 只差左上几丛灌木，不是按 E1/E2 分段清除。直接接入就等于用整图猜配准和清除，HANDOFF §4 与规格都明确禁止。
- 因此 **TERRAIN-F01（昼/夜）、F02–F06、TERRAIN-FOG、TERRAIN-CLEAR = blocked**，保留现有已配准的场地美术。解除条件：F01 按 terrain-layers1 交付生产分层，并通过清单 F01-01…F01-16。逻辑 8×8 与扩建格数（E1 41、E2 23）没动。

### 12.2 已实现

| Page | 实现 | 验证（r3s1 R3S3） |
|---|---|---|
| EXP-01 科技锁定 / EXP-02 购买确认 / EXP-04 资金不足 | 扩建对话框改为 R3 布局：标题按状态（购买确认 / 科技锁定 / 资金不足 / 前置未满足）+ Esc 返回；左侧逻辑轮廓缩略图 + 说明（缩略图按逻辑格画，不是插画）；右侧保留 FT-03 §4.2 五项（轮廓、格数、费用、前置、购买后余额），改用金币、去 C，余额行改为“当前金币 980 → 购买后 488”或“还差 92；未执行购买，土地保持未购”；表格（土地包 / 新增格数 / 总价带金币图标 / 科技）；说明“购买只去除本段迷雾；永久地形保持。”；原因列表；底部 取消/返回 + 前往研究（缺科技时，打开研究页并定位到该科技）+ “确认购买 · 492”（带金币图标）或“确认购买（不可用）” | 三种状态的标题、按钮、五项保留、无 C、表格值；前往研究打开 research 页 |
| EXP-03 扩建完成 | 原有迷雾淡出 + 通知；地图左下新增土地角标：未扩建时“已购 8×8 · 64 格”（由 content 的 0 区包围框计算），扩建后“扩建开放 · 105 格”（World.land_cells）。不写“外围为永久地貌”（属地貌切片） | 购买后 105 格与角标 |
| BUILD-PLACE / BUILD-INVALID | 预览框下方一个占地标签“风机底座 · 1×1”；非法时追加短原因（该格已占用 / 永久地形不可建 / 土地未购 …），确认按钮变为“确认放置（不可用）” | 标签与按钮状态 |
| BUILD-MOVE | 移动时同样只在合法锚点画 ✓（被移动的种类和朝向，排除自身）；只画移动预览框，不再保留旧位置的选中框；标签“风机底座 · 1×1 移动预览”；右栏改为 A-03 卡片 + 副标题（可以放下 / 不能放下 / 未变）+ 底部“取消 / 放下”（分别等于 Esc / Enter，“放下”只在键盘移动时出现） | ✓ 集合逐格对 `placement_reasons(…, self)`；单框；放下后 G1 下移一格 |
| BUILD-HOVER | 悬停只有一个名称提示“风力发电机 · 运行中”（FieldView 画在占地下方）；覆盖层不再画悬停圆点或长标签 | 单提示，无覆盖层节点/标签 |
| BUILD-REMOTE | 远景（低于状态点阈值）时右下角显示汇总：“8 台设备 · 1 发电 · 4 电网 · 全链已接通”（由世界与供电路径计算） | 文本 |
| BUILD-LOCKED | 未解锁卡可点开（仍淡化、不会建造），右栏“未解锁设施”：图标 + “S1 储能电池柜 · 300 · 1×1”、琥珀卡“需要研究 T2-00 …”、全部条件（科技 未满足 / 价格 / 当前资金）、“前往研究”、“放置到场地（不可用）” | 面板内容；前往研究打开研究页，未建造任何设备 |

### 12.3 blocked（未做，未猜）

- **BUILD-ALL / GENERATOR / COOLER / STORAGE / CONSUMER / RESEARCH / NETWORK**：是独立的整页“建造目录”（七分类卡片网格、“返回地图”），不是建造栏。data.json 注明“分类为待确认提案”，与已定 D1（建造栏严格四类）冲突，设计也没有给出入口。需要先确定入口和分类。
- TERRAIN-*（12.1）。

### 12.4 断言变更台账（接 #26）

| # | 文件 | 变化 |
|---|---|---|
| 27 | `ft03_ui_runner.gd` §4.2 | 费用行“492 C = 41 格 × 12 C”→“492 金币 = 41 格 × 12 金币”；余额行“当前金币 N C，购买后剩余 M C”→“当前金币 N → 购买后 M”（千分位）；五项数量不变 |
| 28 | `ft10_layout_a1_runner.gd` a2_locked_cards | 未解锁卡改为可点开（不再 disabled），仍淡化、不建造 |
| 29 | `ft10_layout_a1_runner.gd` a1_overlay_polish | 悬停：原为覆盖层圆点 + 标签；现为 FieldView 一个名称提示，覆盖层不画 |
| 30 | `ft03_ui_runner.gd` T-11 | 移动面板标题“移动 #1 G1”→“移动 · 风力发电机（#1）”；起止文字保留 |

### 12.5 结果

- 隔离 suite `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s3b/final-integrity.json`：**FINAL True，source_unchanged true，head `f4230d8b`，20 jobs / 0 failures**：spec 461 · a1 1028 · art 341 · matrix 3393 · ft03ui 205 · ft07ui 20410 · help 660 · settings 143 · tutorial 225 · notify 137 · pages 52 · details 56 · sale 319 · firstrun 44 · matrix-shot 3571 · a1-shot 965 · firstrun-shot 37 · r3s1 515 · r3s1-shot 10455。
- 中间一次 `suite-r3s3`（head `4e525fbb`）同样全绿；随后在截图中发现 BUILD-MOVE 的双框和旧面板，修复后得到本次结果。
- 截图：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s3b/jobs/r3s1-shot/screens/`，**414 张**（36 页 × 1280/1920 × 100/125/150 × 昼/夜，SET 页按自身主题），清单 `shots-manifest.json`（sha256 复核 414/414）；S3 对照 10 张 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s3b/compare/`（EXP-01…04、BUILD-PLACE/INVALID/MOVE/HOVER/REMOTE/LOCKED）。效果图只有 1280/1920@100 白天。
- suite 外：首档走查（真实窗口，`f4230d8b`）30/0。
- 磁盘：开工时数据卷曾为 0 字节导致中断；恢复后只清理了本任务可再生的 runtime/home/scratch 和临时日志，结果 JSON、截图和清单都保留。

### 12.6 待决定 / 未闭合

1. 地貌：等 F01 生产分层（terrain-layers1）交付后再接入；F02–F06 同。
2. 建造目录整页（BUILD-ALL 等七页）：入口与分类（七类还是与 D1 一致）。
3. 已知 P2：地图初始视野未给 G1 向上外溢留边。

## 13. S4（2026-11-01；信息页 REG/OPS/RES/DEV、帮助 H01–H14、进度 SYS、流程 FLOW、布局 LAY）

依据：任务 S4 指令、HANDOFF（2026-11-01 11:31 版，验收行 4）、review-s1c-opencode.md / review-s1c-design.md（之后没有新复核；S1c 唯一 P1（G1 遮挡）已在 S2 修复，仍待复验，本轮没有新的未闭合 P1）、`_authoring/data.json` 各页 notes/body/actions、`pages-r3/<ID>/mockup.png`。开工前 `df -h /System/Volumes/Data` = **42 GiB 可用**（≥ 20 GB，不需要清理）。只改 UI；`git diff 8dad8678..b4b58158 -- src/formal/model src/formal/save src/formal/session content` = **0 行**；没有改契约。

工作树注意：开工时工作树已有约 16.7 万个**已跟踪证据文件处于删除状态**（`docs/verification/evidence/{ft05,ft06,ft07,ft09,ft10,ui-remainder}/…` 的旧 scratch 等），早于本轮、不属于本任务；本轮没有恢复也没有提交这些删除（提交只按明确路径 add）。需要统筹确认来源后决定恢复（`git checkout -- <路径>`）还是保留。

### 13.1 信息页（`information_shell.gd` 重写外观，命令/确认/节点名不变）

公共：页面改为嵌在主框架里（顶栏下、左栏右、状态栏上；左栏四个入口直接切页，“建造/教程/通知历史”会先关闭信息页再打开对应层）；R3 页头（大标题 + 副标题 “F01 平原试验站 · 信息与操作”）、右上金色“返回地图（Esc）”、分隔线、四个标签（当前页金色描边；再点当前标签从详情回到列表）；状态异常时（保存故障/只读/恢复中/破产）页头下是红色告警条（标题=状态，正文=Session 消息），“重试保存”在页头；卡片、键值行（细分隔线）、金色主按钮/深色次按钮。场地名称取 catalog `fields.json` 的 name（平原试验站、河湾工厂…），地形说明由掩码图例推出（河道水域 / 岩峡崖壁 / 林地），金额全部“N 金币”，研究点“N 研究点”。

| Page | 实现 | 验证（r3s1-shot info_checks） |
|---|---|---|
| REG-LIST | 3 列（窄屏/大字号自动 2 列）地图卡：场地图（铺满裁切）+ 地形说明条 + 名称 + “经营中 · 已启用 · 可建 N 格”/“待启用 · 初始 N 格 · 启用费 N 金币”+ 金色“进入区域”（已启用）/“查看条件”；点地图区域打开详情 | 6 卡、按钮文案 |
| REG-DETAIL | 左：大图 + 名称卡 +“地形与建设空间”（初始格数、扩建段数、永久地形格数）；右：“下一步可做什么”（已购土地 / 下一扩建 E1 · 增加 41 格 / 扩建费用 492 金币 · 需 T1-01）+“进入场地”+金色“查看扩建条件”（打开现有扩建对话框）；“区域经营”（该场供电路径摘要 + 实绩行） | 标题、扩建入口可用 |
| REG-LOCKED | 标题“河湾工厂 · 启用条件”；“还差什么才能进入”：科技条件 需完成 T2-00、启用资金、当前资金 · 缺 N 金币，下方列出 Session 给出的**全部**未满足原因；“查看研究条件”（打开研究页该科技详情）+“启用（不可用）”/“启用…”（现有启用确认）；“启用之后”说明（只给初始地块，不赠送设备，不搬设备） | 原因与缺额可见、启用不可用 |
| OPS-LIST / OPS-LOCKED | 左：“实时流向”（六节点供电路径，与右栏同一模型）+ 摘要；“经营时段”（经营时间、时段、下一时段与剩余经营秒、居民/商业/工业电价、日照系数，取自已发布市场快照）；右：“本场策略”（优先级 / 自动维护 / 本场发电 + 切换优先、自动维护（未研究 T2-01 时“自动维护（不可用）”）、金色暂停/恢复本场发电、定位风险设备）；“现金与研究点明细”（资金、研究点、最新在前的已结算明细与翻页）；全宽“经营明细”（原 OperationsFlow 全文，已结算，非预测）；“本轮”卡（结束本轮…） | 六节点、自动维护不可用 |
| OPS-DETAIL | 同一页，滚动到“经营明细” | 同上 |
| OPS-ALERT | 有风险设备时红色告警“发现 N 台风险设备 / 定位设备查看热量、寿命与散热；不把估计值当成实绩。”+“查看风险设备”（设备页 + 风险筛选） | 仅在有风险时出现 |
| RES-LIST | 4 列（窄 3/2 列）科技卡：“T1 阶段 · T1-00”、名称、已研究（绿）/“120 研究点”（金）、前置、“当前 N 研究点 · 尚未满足/可研究/已生效”；点卡打开详情（卡本身不再禁用，可随时查看） | 16 卡 |
| RES-DETAIL / RES-LOCKED | 左：需要/当前研究点、缺额、全部前置（逐项已完成/未完成）、全部未满足原因；“定位前置 Txx”（回到列表并聚焦）、金色“研究 · N 研究点…”/“研究（不可用）”/“已研究”（现有研究确认）；右“研究说明”：效果清单 + 一次扣点、无倒计时、保存成功才显示完成；“‹ 全部科技”返回 | 详情、原因、研究不可用 |
| RES-ALERT | 保存故障时“研究结果尚未保存 / 保存故障期间禁用研究，重试成功前不显示已解锁”（重试在页头） | 告警标题、halted |
| DEV-LIST | 筛选行：金色“全部 22 类”、状态筛选（含“风险设备”）、清除筛选、“1–8 / 8 台”、>64 台时翻页；表格（图标 + “#1 风力发电机 · L0”、占地 1×1、状态 运行中/已建/热损坏/寿命耗尽/超温/维修中/已暂停） | 8 行 |
| DEV-DETAIL / DEV-LOCKED | 右侧详情卡：“#1 风力发电机”、大图标 + 占地、等级 / 状态 / 热量 / 剩余寿命 / 库存（按类型显示）/ 升级资格（第一条原因）；地图定位（关页并居中选中设备）、移动、“逐座升级（不可用）”/“逐座升级…”、发电开关、维修…/热修…、取消维修…（仅维修中）、出售…（金色；可维修时维修为金色）；下方“完整详情”保留原 DeviceDetails 全文 | 卡片、升级不可用 |
| DEV-ALERT | 选中风险设备时“热损坏 · 需要热修”等 + “维修前确认费用与时长；维修不降温，热修完成后该台暂停发电。”+“只看风险设备”；未选中但本场有风险时“本场有 N 台风险设备” | 告警、“热修…” |
| DEV-EMPTY | 本场无设备：“本场还没有设备 / 这是本场的设备页。可去建造 风力发电机（360 金币，1×1）。”（取第一个已解锁发电机的 catalog 价格与尺寸）+ 金色“去建造”（关页并展开建造栏）；有设备但筛选为空：“没有符合筛选的设备 / 本场共有 N 台设备；清除筛选可看到全部。”+“清除筛选” | 空态文案与按钮 |

**blocked / 不做**：
- **REG-EMPTY**、**RES-EMPTY**：空态要“清除筛选”，但 REG-LIST / RES-LIST 设计里没有区域筛选或“可研究”筛选入口；不猜筛选项，未做。
- **OPS-EMPTY**：运营页没有筛选，设计却有“清除筛选”；且 OPS-LIST 已在页内显示“暂无已结算秒”。触发条件与按钮目标不明确，未做。
- **REG-ALERT**：proposal，不做。

### 13.2 帮助 H01–H14（`help_panel.gd`）

R3 对话框：页头（帮助图标、“帮助”、只读说明、Esc 返回）/ 左侧主题列表（当前主题金色底）/ 右侧金色标题 + 正文（段距）+ 阅读状态 / 页脚“返回来源页面”、“定位：…”（现有锚点）、金色“标记已阅读”。窗口矮于整框时（1280×720 @125/150）紧凑排版，一个主题不用滚动即可读完（原有 H-geom 断言）。打开或定位都不会自动标记已读（行为未变）。
- **H12** 正文改为经营时钟主题说明（S1 已按经营时钟切换主题，旧正文“按电脑本地时间”与现行行为不符）；保留“设置页 / 06:00–18:00 / 持久化尚未接入”。
- **H11** 设计新增的“首次指导期间离线摘要先以非模态提示显示…”一句**未加**：data.json 注明与 D02 联动、等待确认（与 S2 记录的 T-07 自动打开行为待决定是同一件事）。

### 13.3 进度 SYS（通知历史 / 完成卡）

- **SYS-PROGRESS**：现有“通知历史”就是已保存的成就/教程完成记录。改为 R3：标题“通知历史 · 成就与教程进度”，顶部两张统计卡（本地成就（已保存）x / 6、经营教程（已保存完成）y / 8），下方保留原清单文本，单个“关闭”。
- **SYS-PROGRESS-DONE**：现有非模态完成卡（地图提示区）改为 R3 外观（金色描边、金色“知道了”）；不改为模态（设计是对话框，改模态属于行为变化）。
- **SYS-NOTICE / SYS-NOTICE-EMPTY：blocked**。设计是“事件通知”列表（时间、未读/已读、展开/收起、定位、全部标为已读）。产品没有事件通知记录：没有时间戳、没有已读状态，“通知历史”只读已保存的成就/教程。做已读/未读需要新的通知数据与持久化约定（产品契约），先停下报告，没有猜。空态文案“完成教程、研究或出现经营风险后，通知会保存在这里”也与现有记录范围不符。

### 13.4 流程 FLOW（现有确认框，R3 已在 S2 统一外观；本轮对齐标题/按钮）

| Page | 实现 |
|---|---|
| FLOW-END | 标题“结束本轮 · 明确清除与保留”（破产时“开始新一轮 · …”）；返回 / 确认结束本轮；正文仍逐项列清除与保留（金币重置值读 catalog） |
| FLOW-UPGRADE | “G1 · 单座升级确认”；未研究 T1-01 时确认不可用 |
| FLOW-REPAIR | “热损坏 · 热修确认（#1）”；确认按钮带价格“确认热修 · 120 金币”（`Commands.repair_quote`） |
| FLOW-CANCEL-REPAIR | “取消维修确认（#1）”；返回按钮“继续维修” |
| FLOW-SELL | 信息页单座出售确认“出售设备确认 · #1”（冻结摘要 + 实时预览不变） |
| FLOW-ACTIVATE | “场地启用确认 · F02 河湾工厂”；“确认启用 · 2,000 金币”。不满足条件时仍不打开确认（原规则；条件在 REG-LOCKED 页列出） |
| FLOW-RECOVERY | 现有离线结果卡（≥ 60 秒自动打开），外观同 S2 |

不做/不适用：FLOW-IMPORT / EXPORT / IMPORT-ERROR（proposal）。**FLOW-SAVE**（保存成功对话框）与 **FLOW-SAVE-FAIL**（保存失败对话框）：产品是自动保存，状态在顶栏，失败用红色故障条 + 重试（A-10 / STATE-HALT，S2 已做）；每次保存弹框或把故障条改成对话框属于行为变化，未做，需决定。**FLOW-RECOVERING**（补算进度对话框）：恢复中目前是状态条/顶栏；改为带进度的模态需要确定进度来源与展示时机，未做。

### 13.5 布局 LAY（`layout_dialog.gd`）

- **LAY-01**：R3 外观（深色框、标题“布局草稿”同一行附“草稿预览 · 未应用 · 不扣款 · 经营继续”、深色次按钮、金色“应用到游戏…”）；右栏滚动区顶部新增“供电路径（草稿）”六节点（放在滚动区，固定的合计/应用区不变，1280×720@125/150 的 D05 布局断言仍满足）（按草稿设备判断环节是否齐全，标明不是经营结果）；差额/合计（保留设备、购买、出售、净差额、预计余额）沿用原文本。
  - **blocked**：设计的“预计发电 / 预计售电 / 预计收入”（与已结算分开）需要一个预测约定（取哪个时段、设备健康/等级/优先级假设、科研用电与弃电怎么列）；产品没有草稿预测函数，自己用流量模型拼会成为新的产品数字，未做。草稿里的常驻 ✓ 也未做：现有 ✓ 用 `Commands.placement_reasons`（含金币），与草稿规则（净结算、不扣款）不同，需要草稿合法性口径。
- **LAY-02**：“布局报价 · 二次确认（场地 F01）”，返回按钮“返回草稿”；**LAY-07** “载入图纸到草稿”；**LAY-08** “删除图纸确认”，“保留图纸 / 确认删除图纸”；**LAY-04** 保存成功沿用侧栏提示“图纸已保存…；游戏未改变”。
- 未做：LAY-03 / 05 / 09 / 10 / 11 在产品里是侧栏/状态条的内联提示（重新确认、保存失败、资金不足保留确认、排队/待保存、空列表/读取失败），设计改成对话框属于行为变化；LAY-06（关闭时丢弃确认）同理（现为按钮文案“取消并关闭（丢弃未保存的草稿）”）。LAY-BROKEN 为 proposal。

### 13.6 断言变更台账（接 #30）

| # | 文件 | 变化 |
|---|---|---|
| 31 | `ft08_pages_runner.gd` 非 ready 状态 | 原“科技卡按钮禁用”→ 卡片可看（不禁用），研究动作在详情 `research_go` 上禁用 |
| 32 | `ft10_h_runner.gd` H-anchor-pages | 原“T1-01 按钮禁用且聚焦”→“T1-01 卡片聚焦且显示尚未满足” |
| 33 | `ft10_art_runner.gd` 区域缩略图 | 卡片不再列“扩建顺序”和每段扩建按钮；改为详情页：F02 启用条件无扩建入口且启用不可用，F01 详情扩建入口可用 |
| 34 | `ft07_ui_runner.gd` 布局 | 标题“布局（草稿预览，未应用）”→ 标题“布局草稿”+ 副标题含“未应用”；确认框标题“确认把草稿应用到游戏（场地 F01）”→“布局报价 · 二次确认（场地 F01）”，“载入图纸会覆盖草稿”→“载入图纸到草稿” |
| 35 | `ft10_ui_s2_runner.gd`（不在 suite） | F02 卡片不再含“扩建顺序” |
| 36 | `ft07_ui_runner.gd` E02 NAV-05 | 键盘研究流程：科技卡 Enter 先打开详情（新断言），再到“研究…”按钮 Enter 打开真实确认框；其余按键与世界不变断言照旧 |
| 37 | `ui_r3_s1_runner.gd` / `ui_layout_run.py` | 新增 S4 页截图与 info_checks / flow_checks / 对话框边界与文字适配检查；S4 页单独成 job `r3s4-shot`（`--pageset=s4`），每个 job 仍受 600 秒上限 |

suite 外、未重跑的旧 runner（ft08_d1/d2/d3a1、ft10_ui_s2/s4 等）仍引用旧结构（如 `market_text` 可见、`expansion_buttons`），本轮未更新，不当作通过。

### 13.7 运行记录（含失败尝试，未当作通过）

| 运行 | head | 结果 |
|---|---|---|
| 本地定向（隔离副本 /tmp） | 工作区 | pages 52/0、details 56/0、sale 319/0、help 660/0、art 341/0、ft03ui 205/0、notify 137/0、settings 143/0、tutorial 225/0、a1 1028/0、spec 461/0、firstrun 44/0、r3s1 515/0；ft07ui 首次 **58 失败**（草稿右栏的供电路径占掉固定区高度 → D05 滚动区 < 60 px；键盘研究流程 Enter 现在先开详情），修复后 20726/0 |
| `suite-r3s4` | `4d642359` | **中止，不计**：matrix **2 失败**（1280×720@150 草稿地图宽 378 < 400，草稿框内边距所致），修复后主动停止；停止前 spec/a1/art/ft03ui 全绿 |
| `suite-r3s4b` | `e39b62e3` | **FINAL False，不计**：19 个非截图 job 全 0 失败（ft07ui 20701/0、matrix 3393/0），但 `r3s1-shot` 在 600 秒单 job 上限处被杀（-9，已拍 830 张、无失败行）。原因：截图页由 36 增至 80。处理：S4 页拆成独立 job `r3s4-shot`，未放宽单 job 上限 |
| **`suite-r3s4c`** | **`b4b58158`** | **FINAL True，source_unchanged true，21 jobs / 0 failures** |

`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s4c/final-integrity.json`：spec 461 · a1 1028 · art 341 · matrix 3393 · ft03ui 205 · ft07ui 20751 · help 660 · settings 143 · tutorial 225 · notify 137 · pages 52 · details 56 · sale 319 · firstrun 44 · matrix-shot 3571 · a1-shot 965 · firstrun-shot 37 · r3s1 515 · r3s1-shot 10587 · **r3s4-shot 18135**（全部 0 失败）。

- 截图：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s4c/jobs/r3s1-shot/screens/`（S1–S3 共 414 张，回归）+ `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s4c/jobs/r3s4-shot/screens/`（S4 共 **528 张** = 44 页 × 1280/1920 × 100/125/150 × 昼/夜；OPS-LOCKED、DEV-LOCKED 与 OPS-LIST、DEV-DETAIL 是同一产品状态，复用同一套布景拍摄）。清单 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s4c/shots-manifest.json`：942 张，sha256 复核 942/942。
- 对照 15 张（效果图 vs 实际 1280×720@100 白天）：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s4c/compare/`（REG-LIST/DETAIL/LOCKED、OPS-LIST/ALERT、RES-LIST/DETAIL/ALERT、DEV-DETAIL/ALERT/EMPTY、H01、SYS-PROGRESS、LAY-01、FLOW-END）。
- suite 外：首档走查（真实窗口，`b4b58158`）30/0。
- 磁盘：开工 42 GiB、结束 39 GiB 可用；没有清理任何东西。

### 13.8 待决定 / 未闭合

1. SYS-NOTICE / SYS-NOTICE-EMPTY：需要事件通知的数据与已读状态约定（是否持久化、哪些事件、保留多少条）。
2. LAY-01 预测（预计发电/售电/收入）与草稿常驻 ✓：需要预测口径和草稿合法性口径。
3. 对话框化的行为变化是否采纳：FLOW-SAVE / SAVE-FAIL / RECOVERING、LAY-03/05/06/09/10/11、SYS-PROGRESS-DONE 改模态。
4. REG-EMPTY / RES-EMPTY / OPS-EMPTY：筛选入口（或改为无筛选的空态）。
5. H11 新增句子与 T-07 自动打开（D02）一并决定。
6. 区域卡/详情的地貌说明来自掩码图例（河道水域 / 岩峡崖壁 / 林地）；设计里的“湖岸草甸 · 连绵林丘”等名称不在 content 里，未写死。
7. 工作树中约 16.7 万个旧证据文件处于删除状态（非本轮），请统筹确认来源。
8. 沿用：S1c P1（G1 遮挡）待复验；地貌生产分层；建造目录整页；地图初始视野 P2。


## 14. S5a（2026-11-01；中文最终验收切片：复核与候选，不改产品）

完整内容见 `docs/verification/UI-IMPL-R3-S5a.md`。要点：
- 产品代码 SHA `b4b58158`；S5a 只加测试探针（`b22504f9`），src/content 0 行改动。
- suite `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3s5a/final-integrity.json`：**FINAL True，22 jobs / 0 failures**（新增 `r3s5-zh` 481/0）。候选 80 个 page ID / 942 张，`candidates/<PageID>.png` + `candidates-index.json`；对照 80 张 `compare/`。
- 探针：C-02 复现；C-03 量化（1280 宽裁 118–178 px / 231）；C-05（T-06 滚动条）通过；G1 四朝向布局/模型通过，视觉待验。
- 新发现：N-01“稳”字没有字形（DEV-LIST）；N-02 设备详情动作两行；N-03 破产候选布景不代表设计状态。
- 断言台账（接 #37）：#38 `ui_r3_s1_runner.gd` 新增 `--job=zh` 探针（已知问题只记录、不断言；不变量为检查）；#39 `ui_layout_run.py` 新增 suite job `r3s5-zh`。

## 15. R1（2026-11-01；中文候选打包）

- 来源 `0680f26e`（产品代码等同 `b4b58158`）；`docs/formal-art/ui_layout_export.py` 先 `git archive` 再导出，没有使用工作树里的脏文件。**EXPORT PASS True**：macOS universal（x86_64 + arm64），ad-hoc 签名，未公证。
- 启动冒烟 exit 0（world-1/2）；`m1_package_probe` 23/0；打包首档走查（导出的 pck，真实窗口）30/0，没有 ERROR 行；release 目录里的 app 副本再冒烟一次 exit 0。
- 候选目录：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-01_ui_r3_candidate/`（app、ZIP、demo-save、README、KNOWN-ISSUES、SHA256SUMS）。ZIP sha256 `0801c8d9…4977`，PCK `ce9a1b84…30f8`，可执行文件 `1e687b1e…eee1`，演示档 `a76e2634…e243`。
- 演示档：用导出的 pck 生成（8 台设备、980 金币），打包 app 能读入，2 秒后金币到 982.4（正在售电）。
- 证据：`docs/verification/evidence/ui-layout/r3-r1-export/`（`export-result.json`、`release-record.json`、smoke、probe、walk、demo）。已知问题同 S5a §5，未修。

## 16. R2（2026-11-01；发布质量：性能 / 首次玩家 / 存档迁移 / 全 UI 矩阵 / 异常路径）

最终产品 SHA `5bcfdfdd52a82c9b7bf4f91c5a10b5de4def370a`。只改了必要的 UI 代码；`git diff 8dad8678..5bcfdfdd -- src/formal/model src/formal/save src/formal/session content` = 0 行，经济、content、占地、存档契约都没改。开工磁盘 33 GiB，结束 29 GiB，没有清理。

### 16.1 修复（发现即修，已重跑）

| # | 问题 | 修复 | 验证 |
|---|---|---|---|
| C-01 | 归档失败一律说“旧档未动” | `archive_failure_notice`：按真实结果说明旧档在原位置还是在备份目录，只显示文件夹名；确认框不再承诺“失败时恢复原目录” | r3s1 R3R2：改名失败 / 新目录失败已回滚 / 回滚失败 三种结果 |
| C-02 | 合并徽章多画一圈选中环 | 去掉这圈环，底座金框是唯一选中标记 | r3s1 R3R2 + r3s5-zh |
| N-01 | “稳”缺字形 | 换文案；重新扫描源码与 content 的 783 个字符，0 缺 | 字形扫描 + r3s1 |
| N-02 | 设备详情主操作在第二行 | 金色主操作排在第一个 | 截图 |
| T-08 | 标题过于肯定 | “存档占用 · 接管确认” | r3s1 S2 页断言 |
| R2-1 | 打包走查截图里，研究页残留“本场设置已保存”（信息页提示跨次打开不清空） | 打开信息页时清空提示 | r3s1 R3R2 + 打包走查 |

测试侧：`m1_runner` 的 G1 锚点断言和 `ft05_s1_ui` 的顶栏断言是 R3 S1b/S1c 之前的旧口径，改成现行口径（G1 底座点落在格心；验证目录标记移到 tooltip），之后 766/0、60/0。

### 16.2 性能（目标 ≤3 秒：**未达到**，如实记录）

导出包、真实时钟、每个场景单独一个进程（`tests/formal/r3_release_perf_probe.gd`），共 4 次（`b54c853a` 3 次 + `5bcfdfdd` 1 次），Apple M1 Max，测量时机器负载约 19–27（其他进程占用）：

| 场景 | 挂载→可操作（最小 / 中位 / 最大） | 最长单帧 | ≤3 秒 |
|---|---|---|---|
| 新档 | 0.40 / 0.45 / 0.52 s | 51 ms | 是 |
| 演示档（不离线） | 0.45 / 0.47 / 0.53 s | 69 ms | 是 |
| 离线 1 小时 | 7.4 / 7.5 / 8.1 s | 127 ms | **否** |
| 离线 8 小时 | 50.5 / 52.5 / 54.7 s | 129 ms | **否** |
| 离线 24 小时（按 8 小时上限截断） | 50.5 / 51.5 / 54.6 s | 132 ms | **否** |

剖析（`r3_release_perf_profile.gd`，源码态，引擎空闲时）：每补算 1 个经营秒约 1.04 ms，其中 `observations.capture_step` 0.79 ms（76%），模拟 `Tick.step` 0.15 ms，复制世界 0.05 ms，进度推进 0.05 ms。即使只算模拟，8 小时也要约 4 秒。要达标，必须改逐秒补算或观测记录方式，涉及会话 / 观测契约，需要单独立项并独立审查；本轮没有改。证据：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3-r2-final-export/perf/`、`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3-r2-export/perf/`、`profile/`。

### 16.3 首次玩家（真实新档，导出包，真实窗口）

`firstrun_walkthrough.gd` 改为全程点击：从左栏打开建造栏、点卡片、在地图上点格子建全链；首次售电；从左栏打开区域、运营、设备页，用“返回地图”关闭；顶栏打开帮助；在研究页点 T1-01 卡 → “研究…” → 确认；点迷雾格买 E1；保存、退出、重开。结果 **47/0**，stdout 和 godot.log 0 个 ERROR，截图 13 张：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3-r2-final-export/walk/out/`。研究点积累披露约 60 倍时钟加速；这是脚本模拟输入，不是真人操作。

### 16.4 存档迁移（导出包打开旧档副本，`r3_release_open_probe.gd`）

| 旧档 | 结果 |
|---|---|
| 上一版 hotfix 演示档（10-30） | ready；补算 8 小时（t=28853）；8 台设备 |
| R1 演示档 | ready；8 台设备 |
| 上一版 hotfix 打包走查档（已买 E1，已研究 T1-01） | ready；E1、T1-01、设备都保留 |
| R1 打包走查档 | ready；同上 |
| content 1.0.0 档 | blocked（“无法进入存档”页），文件 sha256 前后一致 |

均为 0 个 ERROR。证据：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3-r2-final-export/migration/`。

### 16.5 全 UI 矩阵与异常路径

- `suite-r3r2`（`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r2/final-integrity.json`）：**FINAL True，source_unchanged，head `5bcfdfdd`，22 jobs / 0 failures**：ft07ui 20506、r3s1 532、r3s1-shot 10587、r3s4-shot 18135、r3s5-zh 481 等。
- suite 外 44 个 runner（存档、恢复、保存失败、只读、进度、教程、经营）全部跑了一遍：ft03_model 400/0、ft04_model 258/0、ft04_session 176/0、ft05 2642/0、ft05_s1_session 247/0、ft06_k4a–e 和 ft06_progress 全 0 失败、ft07_stock 101/0、ft07_store 855/0、ft08_enable 133/0、ft08_observation 74/0、ft10_t1a 267/0、ft10_t2 218/0、m1_feedback 71/0。
- 与 R3 基线 `8dad8678` 同样失败（**早于 R3，不是本轮引入**）：ft07_model 13、ft07_session 25、ft09_b04 3、ft10_ui_s4 588。
- 需要 `--job / --mode` 参数的多进程驱动，直接运行只报参数缺失：ft05_s1_job、ft05_s2、ft05_v03、ft05_v09、ft07_e02（超时）、ft08_d1/d2/d3a1/d3a1_ir01/d3a2_cash/d3a2_pub/life/pub_d/pub_d_packed/read/rec/rec_ir01/rec_ir01_r1。本轮未按各自参数运行。
- R3 有意改了 UI 导致的旧 runner 失败（基线通过）：ft10_ui_s2 603（+27 脚本错误）、ft10_ui_s3 18。它们断言旧 UI-REMAINDER 皮肤（信息页按钮图标、页头切片、设置图标），已被 R3 S1/S4 设计取代；本轮没有重写这两个旧 runner，不当作通过。
- 原始记录：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3-r2-final-export/regression.json`、`regression-raw.txt`。

### 16.6 候选包

`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-01_ui_r3_candidate_r2/`（app、ZIP、demo-save、README、KNOWN-ISSUES、SHA256SUMS）。ZIP 68,146,099 B，sha256 `0faad2844f2365f6b2f79a7d1e57a9f8fd26874047b5c6eec063494606bb4587`；PCK `79195c109fc25dd90785bf40891b2b3437f6cc432b20034a4eb80b05715d4886`；可执行文件 `2dd7543d64f02589ac5f1ae6a7f2eed6b1b904ef7dccbad8646efac9578e653d`（universal，ad-hoc 签名，codesign -v 通过）；演示档 `f436055afc017f3add091f76c61bf290010cef97777847bf5e72f123f25a252f`。导出 PASS，冒烟 exit 0，m1_package_probe 23/0。R1 目录保留不动。

### 16.7 未闭合

性能 ≤3 秒（16.2）；C-03 塔顶裁切；C/RP 单位残留；S4/S5a 的 blocked 与待决定项；ft10_ui_s2/s3 旧 runner 未重写；参数型驱动未按参数重跑。

## 17. R3（2026-11-01；发布质量修复：补算性能、塔顶裁切、C/RP 文案、其它可修项）

最终产品 SHA `e00d360488a1c007d38abb560484023aa26c8256`。`git diff 8dad8678..e00d3604 -- src/formal/model src/formal/save content` = 0 行，经济模型、存档、content 都没改。本轮改了 `src/formal/session/observations.gd`（只读的观测侧车）和 `session.gd`（补算每帧预算）。这两处都不改变存档和经济结果，下面有逐字节对照证据。开工磁盘 28 GiB，结束 25 GiB，没有清理。

### 17.1 补算性能（目标 ≤3 秒）

**定位**（`tests/formal/r3_release_perf_profile.gd`，每个经营秒）：R2 时约 1.04 ms，其中观测侧车 `capture_step` 占 0.79 ms，后来补测出 `batch_add` 约 0.11 ms。两者都在 7 个范围 × 14 个类别的十进制字符串上逐项加法（对账、合并），而绝大多数格子是 "0"。另一部分是补算每帧只用 8 ms 预算，其余时间在渲染，补算全程按帧拉长。

**改动**（不改变经济 / 存档语义）：
1. `observations._add`：任一操作数是 "0" 时直接返回另一项（另一项不合法时仍返回 ""）。这与 `Big.add` 的结果逐位相同（`add(x,"0")==x`，非法操作数仍失败）。`reconciles` 只加非零格；起始值不合法时，结果仍为 ""（与原实现一样恒不相等）。`merge_cash` 跳过 b 中为 "0" 的格：现金表的格子只会被写入合法值，所以跳过后结果不变。`zeros()` 改为复制预建表。
2. `session`：RECOVERING 每帧预算改为 3 × `budget_us`（生产 24 ms），并做溢出保护（`_recover_deadline`）。补算期间本来就暂停操作，只显示进度；分批和提交点不变，只是每帧多算一些。测试把 `budget_us` 设为 0 时仍是最小步。起初没有溢出保护，ft05_s1_session 的“预算设为最大值”用例因乘法溢出失败，加上保护后 247/0。

**等价证据**（`tests/formal/r3_recovery_equivalence.gd`，固定时钟）：R2 代码（`5bcfdfdd`）与新代码各跑 5 个场景——离线 2 小时、8 小时、8 小时且有即将损坏的发电机（会走维修 / 救助 / 预测分支）、26 小时（被截到 8 小时）、预算设为 0。比对最终世界数据、全部存档文件的 sha256、补算结果、现金明细、最近一秒与近 60 秒。**5/5 逐字节相同**。证据：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3-r3-export/equivalence/`。另外 `ft05_s1_session` J7（三种预算结果与模型链一致）247/0，`ft05` 2642/0，`ft06_progress` 351/0，`ft04_session` 176/0，`ft08_observation` 74/0。

**实测**（导出包 `e00d3604`、真实时钟、每个场景单独一个进程、3 次；测量时机器负载约 30–56）：

| 场景 | R2（`5bcfdfdd`） | R3（`e00d3604`） | ≤3 秒 |
|---|---|---|---|
| 冷启动（新档 / 演示档） | 0.40–0.53 s | 0.40–0.46 s | 是 |
| 离线 1 小时 | 7.4–8.1 s | **2.27–2.30 s** | **是** |
| 离线 8 小时 | 50.5–54.7 s | **13.7–14.4 s** | 否 |
| 离线 24 小时（按 8 小时截断） | 50.5–54.6 s | 13.9–14.2 s | 否 |

补算期间最长单帧 89–139 ms（R2 为 93–132 ms）。纯 CPU（无头模式，一帧算完离线 8 小时）：R2 56–69 s → R3 14–17 s。

**为什么仍达不到（有界证据）**：剩余每秒约 0.4 ms，其中经济模拟 `Tick.step` 0.14 ms，复制世界（供 `Progress.advance_candidate` 用）0.06 ms，进度推进 0.05 ms，观测 0.13 ms。前三项是模型和进度链路的下限，合计约 0.25 ms，8 小时至少约 7 秒 CPU。不改逐秒模拟就到不了 3 秒。达标路径（每条都要单独立项并独立审查）：①`Tick.step` 提速（类型化数组或原生扩展），结果须逐位等价；②进度判断增量化，免去每秒深拷贝；③稳态区段一次推进多秒，属于补算契约变更，需要决定；④后台线程补算，墙钟时间不变，只改善流畅度。

### 17.2 C-03 塔顶裁切：需要决定（未改）

试过“初始视图下移，让出塔顶空间”：1280×720 下初始已购地已占满地图高度，100% 只剩约 14 px 可移，125% / 150% 没有余量，塔顶仍被裁 104–178 px（231 px 高）。而且违反已定规则 D7（初始 75%、初始地块居中；ft03 T-10 失败）。已撤回，代码保持不变。可选方案：1280 窗口初始缩放低于 75%（改 D7）；降低风机在地图上的塔高（美术）；接受现状并保留“场地总览”。

### 17.3 C/RP 文案

单座升级、热修、取消维修、结束本轮这几个确认框的正文，选中面板的维修按钮“热修…（120 金币 · 10 秒）”，信息页单座出售确认（预计退款、全局余额、已付维修费），都改为“金币”和“研究点”。保留未改：布局草稿的报价和合计（侧栏与二次确认共用同一段文本，ft07ui 约 10 处逐字核对；留待单独处理）。

### 17.4 其它可修项

设置页当前选项改为金色高亮（SET-AUTO / DAY / NIGHT）；完成提示改为按词换行，不再把 TUT-01 拆开；区域锁定页的卡片按钮在不能启用时变为“查看研究条件”（打开该科技详情）。仍未修：警告图标的竖条压住换行文字、帮助页左侧列表在锚点按钮分两行时出现滚动条（都是 P3 外观问题）。

### 17.5 回归与结果

- 定向测试（隔离副本）：r3s1 532、settings 143、ft03ui 205、pages 52、details 56、sale 319、help 660、notify 137、tutorial 225、a1 1028、spec 461、firstrun 44、art 341、matrix 3393、ft05 2642、ft05_s1_session 247（修复后）、ft05_s1_ui 60、ft06_progress 351、ft04_session 176、ft08_observation 74、ft08_enable 133、ft07_store 855、m1_feedback 71、m1 766、ft06_k4a–e、ft10_t1a 267、ft10_t2 218、ft07_stock 101、ft07ui 20426，全部 0 失败。
- `suite-r3r3`（`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r3/final-integrity.json`）：**FINAL True，source_unchanged，head `e00d3604`，22 jobs / 0 failures**（ft07ui 20456、r3s1-shot 10587、r3s4-shot 18135、r3s5-zh 481 等）。
- 导出 PASS（universal），冒烟 exit 0，m1_package_probe 23/0；打包首档走查 47/0，0 个 ERROR；存档迁移：hotfix 演示档、R2 演示档和走查档 ready，1.0.0 档 blocked 且文件不变。
- 候选：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-01_ui_r3_candidate_r3/`。ZIP 68,147,257 B，sha256 `5916595ab4a0a1439ad0493d25c64dfd0f850955a04ed856a8955c5978b1cc90`；可执行文件 `eedfc501fca4389f560e2d43427b52eecb7765d5b742ecffa369e09c870ebb1f`；PCK `58750444a4ba42904c5b42dcfb5ece3070f16230b395d3b64baac5534756ddbb`；演示档 `ba49316404ef1dfaa901e843ee96c8e2a770c78249c51598e5b62785915fb70f`。R1、R2 目录保留不动。

### 17.6 未闭合

离线 8 小时补算 ≤3 秒（17.1，附方案）；C-03 待决定；布局草稿的 C 文案；两个 P3 外观问题；之前登记的 blocked 与待决定项。

## 18. R4（2026-11-01；补算性能续、单位文案、P3 外观，以及 acceptance-r3 的两项 P2）

最终产品 SHA `5878a4cf58f5223a4e6c5cfebae2f2643a7c4ddf`。`git diff e00d3604..5878a4cf -- src/formal/session src/formal/model src/formal/save content` = 0 行：补算、模型、存档和 content 都与 R3 相同，本轮只改 UI 文案和外观。独立验收 `research/2026-10-30-ui-design-pack/acceptance-r3.md` 指出的两项 P2（离线结果卡写“C / RP”、建造警告竖条压字）已修；LAY-01 结构（AC-R3-02）和地貌生产层（AC-R3-01）按要求不在本轮范围，没有改动。

### 18.1 补算性能：继续定位，结论是“需要立项”

细分剖析（`tests/formal/r3_release_perf_profile2.gd`，每个经营秒，机器负载很高，数值会有波动）：`Tick.step` 0.12–0.15 ms，其中 gather 0.019、route 0.020、check 0.017、_heat 0.031（含散热邻接 0.0085）、发电机拆分复制 0.017、rates / 解析 0.01；`operating.advance` 比 `Tick.step` 多出 0.04（collect / assess）；会话层深拷贝 0.05–0.07；`Progress.advance_candidate` 0.05–0.07；观测侧车约 0.1（指标 0.037、zeros 0.023 等）。合计约 0.4 ms。没有单一热点，也没有能直接删掉的重复计算。

试过一项、已撤回：补算时每秒 `_batch_before = _batch.duplicate(true)` 只是为了把“上一秒世界”交给 `Progress.advance_candidate`，而 tick 事实（以及收尾的 `_a06_clean` / `_tut07` / `_tut_t2`）并不读它。去掉后等价测试 5/5 逐字节相同，但 `ft06_progress` 的 normalize-paths 用例明确断言了这一行为（`before is pre-begin t`、首步为旧档分类），属于 FT06 进度契约，所以撤回。撤回前的那一版跑过一次 `ft05`，出现 16 个 V06 救助路径失败；撤回后连跑 3 次都是 2642/0。是否与这项改动有关没能分离（该路径以前登记过间歇失败），如实记录。

R4 打包实测（`5878a4cf`，3 次，机器负载 43–90）：冷启动 0.44–0.50 s；离线 1 小时 2.33–2.44 s（≤3 s）；**离线 8 小时 13.5–14.2 s、24 小时（按 8 小时截断）13.5–14.1 s（未达 ≤3 s）**；最长单帧 87–118 ms。与 R3 一致。

有界结论与需要立项的变更：在逐秒语义、FT06 进度契约和观测数据包结构都不改的前提下，补算每秒的成本下限约 0.3–0.4 ms，8 小时约 9–12 秒 CPU，加上渲染约 14 秒，到不了 3 秒。可选路径：
1. 整段补算循环（模拟 + 进度 + 观测）改成原生扩展，并逐位等价验证。只把 `Tick.step` 改成原生，剩余 GDScript 部分仍约 5–6 秒。
2. 稳态区段一次推进多秒：发电机寿命和热量每秒都在变，需要定义闭式推进规则，属于补算契约变更。
3. FT06 进度契约允许 tick 事实不带上一秒世界（省约 0.06 ms/秒，约 15%）。
4. 观测数据包改为延迟生成或稀疏表（省约 0.06 ms/秒）。
5. 后台线程补算：墙钟时间不变，只改善流畅度。
6. 调整目标，例如 8 小时 ≤15 秒并显示进度。

### 18.2 单位文案（“C / RP”→“金币 / 研究点”）

- 离线结果卡：“金币净变 +597.6 金币；研究点净变 0 研究点”（打包截图 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3-r4-export/migration/hotfix-demo/screen.png`）。
- 布局草稿：报价、合计、明细、回执、资金不足提示、二次确认都改为“金币”。草稿建造列表改为紧凑的“360金币·1格”，1280×720@150 下草稿地图仍满足 400 px 下限（第一版加空格后掉到 368，12slot 测试抓到后修正）。
- 运营明细、设备详情、现金明细、原因文案（“金币不足，还差 N 金币”“研究点不足，还差 N 研究点”）、救助提示、主界面面板（价格、已付、维修）、地图扩建价格标签“E1 · 492 金币”、内容导览、研究菜单与“已研究”提示。
- 测试同步更新（断言台账接 #37）：#40 ft07_ui 9 处，#41 ft10_12slot 草稿卡文本，#42 ft10_layout_a1 价格与扩建标签，#43 ft10_t2 导览，#44 m1_feedback 离线报告，#45 ft03_ui 原因文案，#46 ft08_d1 原因文案（不在 suite），#47 ft10_ui_notice 选中警告的内边距（不在 suite）。

### 18.3 P3 外观

- 警告 / 问题提示（`notice-warning` / `notice-error`）的文字内边距改为左 14、上下 4、右 8，不再压住左侧强调竖条；r3s1 新增断言。
- 帮助页主题按钮行高收紧（行距 1，上下内边距 4），在下方有两行定位按钮时也不出现滚动条；r3s1 在 100% 下对 H01–H14 逐页断言。

### 18.4 验证

- 定向测试（隔离副本）：r3s1 533、ft03ui 205、a1 1028（更新后）、matrix 3393、t2 218（更新后）、t1a 267、tutorial 225、art 341、help 660、notify 137、m1 766、m1_feedback 71（更新后）、firstrun 44、pages 52、details 56、sale 319、settings 143、spec 461、ft05_s1_ui 60、ft07_stock 101、ft07ui 20496，以及会话相关的 ft05 2642（3 次）、ft05_s1_session 247、ft06_progress 351、ft04_session 176、ft08_observation 74、ft06_k4d 59，全部 0 失败。`ft10_ui_notice`（窗口版，不在 suite）剩余失败都在只读条和锁冲突条：R3 S2 已有意改成 R3 外观，与本轮无关。
- **`suite-r3r4`**（`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r4/final-integrity.json`）：**FINAL True，source_unchanged，head `5878a4cf`，22 jobs / 0 failures**（r3s1 533、ft07ui 20456、r3s4-shot 18191、r3s5-zh 481 等）。
- 导出 PASS（universal），冒烟 exit 0，`m1_package_probe` 23/0；打包首档走查 47/0，0 个 ERROR；存档迁移：hotfix 演示档、R3 演示档和走查档 ready，1.0.0 档 blocked 且文件不变。
- 候选：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-01_ui_r3_candidate_r4/`。ZIP 68,147,233 B，sha256 `cace4c1a8b39383ba092ee55e0e8e468a15b5fb3dbd55d627983604d7124bb2f`；可执行文件 `b320135f256ed0cb42f3dae72ecadbd3b6c5f013cc756ceb6f7fb8048246b270`；PCK `5735d9f3c9a472151b397460d2f93b9a0c7d80c404e9797864c1214bf649a1bb`；演示档 `81547e9022b1e5a9fc2df36c6c31cfe13c4abeb895072b3c497cc6b0e1848ec8`。R1–R3 目录保留不动。
- 磁盘：开工 23 GiB，suite 后 18 GiB（低于 20 GB）。已清理本任务可再生的 suite runtime/home/scratch、未发布的中间构建 `builds/formal-f1/b54c853a` 和 /tmp 临时目录，约 0.6 GB；剩余占用不属于本任务，未动。

### 18.5 未闭合

离线 8 小时补算 ≤3 秒（18.1，需要立项）；C-03 待决定；LAY-01 结构与地貌生产层（另排 R5 / 美术任务）；之前登记的 blocked 与待决定项。

## 19. R5（2026-11-01；验收返修：AC-R3-02 LAY-01，AC-R3-03 / 04 复核，C-03）

依据：`research/2026-10-30-ui-design-pack/acceptance-r3.md`（AC-R3-01…06）、R4 报告 §18、LAY-01 设计（`pages-r3/LAY-01/mockup.png`、data.json 注释“预测基于当前时段与健康设备；不写存档、不模拟未来停机；仅零级、售电优先；科研用电与弃电分列”）。最终产品 SHA `690a0ffda9414d96ae59ddcc0cf4b6646720c5fb`。只改 UI：`git diff 8dad8678..690a0ffd -- src/formal/model src/formal/save content` = 0 行，`src/formal/session` 与 R4 相同，补算未改。

### 19.1 AC-R3-02（P1）LAY-01 布局草稿

| 设计要求 | 实现 | 验证 |
|---|---|---|
| 两行建筑卡，替换旧的单行“代号 / C”按钮 | 草稿左栏改用主界面同款 R3 建造栏（`build_menu.r3`），并增加 `draft` 模式：两行卡（图标、名称 / 价格 · 尺寸 · 状态），四类筛选，草稿放置不按金币判断，tooltip 说明“草稿放置不扣款，应用时按报价结算” | r3s1 LAY-01：卡片模型已选中、状态“可建造”；12slot 草稿审计改为 R3 卡（价格行、tooltip、图标、无截断） |
| 常驻合法 ✓ | FieldView 新增可替换的合法性判断 `legal_fn` 与 `marks_version`；草稿用 `Layout.normalize_intent`（与草稿放置同一规则）。选中建筑后，所有合法落点常驻 ✓；草稿每次改动后缓存失效 | r3s1 LAY-01：每个 ✓ 都经草稿规则复核为合法；截图 |
| 采购与余额 | 右栏“采购与余额”卡：保留设备、新增设备、出售设备（有出售时才显示）、采购支出、预计余额（资金不足时显示“不足，还差 N 金币”），数据来自同一份报价；“撤销新增”从草稿移除报价中所有购买项，不影响已应用的游戏 | r3s1：演示档 8 台 / 0 台 / 0 金币 |
| 预测发电 / 售电 / 收入，与已结算分开 | 只读调用 `Flow.gather` / `Flow.route`（不写存档、不走 tick）：草稿设备零级且健康，当前经营时段、当前科技、本场真实的优先级与暂停状态。显示预计发电、预计售电（电量/秒）、预计收入（金币/秒），以及“预计科研用电 · 弃电”和“时段 · 居民电价 · 售电/科研优先”，并注明“预测不等于结算”。1920 下放在地图下方，1280 下放在右侧滚动区顶部（保证地图能放下整块初始地块，D05） | r3s1：演示档预测 24 E/s 发电、24 E/s 售电、1.20 金币/s，与设计稿演示数值一致 |
| 应用按钮 | “检查并应用…”（保留确认时仍为“再次确认应用…”），tooltip 写明应用前重新核对 | ft07ui 断言更新 |

未完全按设计实现的部分：
- 草稿地图仍是 100% 缩放（D7），不是设计稿的整场缩略视图；
- 左栏带四类筛选（与 A-02 一致）；
- 侧栏保留原有的差额表、图纸管理和合计文本（功能所需，ft07 有完整断言）。

### 19.2 AC-R3-03 / 04（R4 已修，本轮复核）

- 离线结果卡：“金币净变 +597.6 金币；研究点净变 0 研究点”（R4 打包截图；本轮 FLOW-RECOVERY 1280 / 1920 对照图）。
- 警告竖条：提示文字左内边距 14，不再压字；A-02 已在 1280 / 1920 下复拍（`compare/A-02-*`）。

### 19.3 C-03：blocked（等新造型审核，不猜）

用户已决定降低塔高，设计交付了 `research/.../g1-lower-v1`（塔身 98→31、机舱和叶片 45%、转子中心改到 (62,190) / (162,115)、单格框高 188）。但它的状态是“设计资产 review / 未接入”，`design-g1-lower.done` 的未闭合项写明“新造型用户审核”“1280 UI125/150 视口问题”。新造型未经审核，本轮不接入产品美术；审核通过后按交接规格接入，并单独验证 1280@125 / 150。

### 19.4 验证

- 定向测试（隔离副本）：r3s1 533、ft03ui 205、a1 1028、matrix 3381（草稿审计改为 R3 卡）、t2 218、t1a 267、tutorial 225、art 341、help 660、notify 137、m1 766、m1_feedback 71、firstrun 44、pages 52、details 56、sale 319、settings 143、spec 461、ft05_s1_ui 60、ft07_stock 101、ft07ui 20456，全部 0 失败。
- 过程中的问题（已修）：①地图上下加了标题行和预测卡后，1280 下草稿地图放不下 8 行初始地块，ft07ui 41 个“草稿测试点不在屏幕上 / 打开时设备不全可见”失败。改为预测卡按地图所需高度放置，提示文字并入标题行，右栏里的预测卡改为单列，之后 20456/0。②1280@150 下提示文字被截断，文字适配审计失败，改为按宽度选择长短文案（必要时隐藏，完整内容在 tooltip）。
- 断言台账（接 #47）：#48 ft07_ui 应用按钮文字；#49 ft10_12slot 草稿已选状态审计改为 R3 卡；#50 ui_r3_s1 LAY-01 新检查（卡片、✓、预测、采购与余额）。
- **`suite-r3r5`**（`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r5/final-integrity.json`）：**FINAL True，source_unchanged，head `690a0ffd`，22 jobs / 0 failures**（ft07ui 20456、matrix 3381、r3s4-shot 18551 等）。对照图：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r5/compare/`（LAY-01、A-02、FLOW-RECOVERY，1280 / 1920）。
- 本轮没有重新打包候选（任务未要求）；最新候选仍是 R4 `release/2026-11-01_ui_r3_candidate_r4/`，不含 LAY-01 改版。
- 磁盘：开工 18 GiB（低于 20 GB）。已清理本任务可再生的 R1–R3 导出构建（release 目录里有 app 和 ZIP 副本）、/tmp 临时目录和 suite runtime/home/scratch，约 0.8 GB。其他进程同时在占用空间，suite 前为 16 GiB，结束时 14 GiB。suite 峰值不到 1 GB，并有磁盘满检测，运行正常。剩余占用不属于本任务，未动。

### 19.5 未闭合

C-03（等新造型审核）；AC-R3-01 地貌生产层（另排美术任务）；AC-R3-06 离线 8 小时补算 ≤3 秒（需要立项）；LAY-01 的 100% 草稿视图与设计稿整场视图的差异（D7）。

## 20. R6（2026-11-01；中文候选打包）

- 来源 `7dabbddee9305fcdbabf34248fd05f381ff0ca28`（产品代码同 R5 `690a0ffd`），用 `ui_layout_export.py` 先 `git archive` 再导出，没有使用工作树里的脏文件。`git diff 8dad8678..HEAD -- assets` = 0 个文件：没有接入未批准的 G1-lower 造型或地貌生产层。经济、存档、content 都没改。
- **EXPORT PASS**，macOS universal（x86_64 + arm64），ad-hoc 签名（codesign -v 通过），未公证；启动冒烟 exit 0（world-1/2）；`m1_package_probe` 23/0；release 副本冒烟 exit 0。
- **打包首档走查** 47/0，stdout 和 godot.log 0 个 ERROR，截图 13 张（`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3-r6-export/walk/out/`）。
- 演示档：用导出包生成（8 台设备、980 金币），打包 app 读入后能正常经营，0 个 ERROR。存档迁移：R4 演示档和走查档 ready，1.0.0 档 blocked。
- 候选：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-01_ui_r3_candidate_r6/`（app、ZIP、demo-save、README、KNOWN-ISSUES、SHA256SUMS）。ZIP 68,152,774 B，sha256 `d3e86114142aabb06ceae2ba76880a38962bcfafa4e166cf2d9ef75415a3953d`；可执行文件 `57f7368347bf12defe09f77fc586c58bf04fd2d53e90269268c3d09824f9d4ce`；PCK 9,142,348 B，`0b2561a3dde16b1ae831632274fc5ebe4a51971565c7fc83aaeb7ce3eea623be`；演示档 `b6f68e768c68c735b8b04f59fe88a819d226cf8c8b48bc98ee49af0232417f47`。R1–R4 目录保留不动。
- 全 UI 矩阵沿用同一份产品代码的 `suite-r3r5`（FINAL True，22 jobs / 0 failures），本轮没有重跑。
- 磁盘：开工 18 GiB（低于 20 GB）。打包后删除了本任务可再生的 R4 导出构建 `builds/formal-f1/5878a4cf`（release r4 目录有副本）。
- 已知问题同 R5 §19.5，并写在包内 KNOWN-ISSUES.md。

## 21. R7a（2026-11-01；C-03 G1 降塔高接入，审查候选；实现提交 3ec3524e）

来源：用户已决定降低塔高；D10 设计交付 `research/2026-10-30-ui-design-pack/g1-lower-v1/`（manifest `G1-lower-v1`，56 项）。本轮只接入 G1 资产，不接地貌，不 push / merge。经济、content、占地、存档都没改（`git status -- content src/formal/model src/formal/save src/formal/session` 无改动）。

### 21.1 接入方式

- **资产**：`docs/formal-art/g1_lower_import.py` 逐项校验 manifest 的 sha256，以及每项替换的产品源文件的 `sourceSha256`（设计基于当前产品美术，全部一致，无路径或锚点冲突）。56 个 SVG 原名复制到新的版本目录 `assets/formal/art-g1-lower-v1/{buildings 8, wind-body 8, overlays 16, motion 24}/`，旧 v004 / B04 源资产没有覆盖。`.import` 沿用被替换源的设置（svg/scale 2.0、mipmaps）。提交的是引擎生成的完整 `.import`（含 uid 和 remap）；导入脚本再运行时不会覆盖它们，`--check` 会检查设置和 remap。来源、hash、许可（产品自有 v004 / B04 SVG 的原生几何修改，无外部或生成图像）、用途和替换节点登记在 `docs/formal-art/g1-lower-import-record.json`。
- **映射表**：`src/formal/ui/art_g1_lower.gd` 由上面的脚本从 manifest 生成，不手改。内容：8 项 ROTOR（rotorless 塔身路径、新转子中心、相位偏移 0/3/6/9）、24 帧路径、8 张静态图、16 张 overlay、overlay 画布、上部可见包围盒 + 0.5 外扩。
  - **与交接 §3 的差异（请审查）**：交接写的是“通过 B04 生成输入更新 ROTOR”。`b04_import.py` 的输入是已批准的 B04 交付 ZIP（ZIP / manifest / 显示策略的 sha 门禁），改它的输入就要改这些已批准包的门禁。所以本轮另建一个同样由脚本生成的版本表，`art_b04.gd` 保持原样（没有手改，也没有重新生成）。产品里所有 G1 转子消费点已改为读新表，`ArtB04.ROTOR` 在 src 里已无引用（ft09_b04 测试改为读新表）。如果 PM 要求必须走 B04 生成器，需要另行决定是否改动 B04 包的门禁。
- **FieldView**（`src/formal/ui/field_view.gd`，+16/−9）：
  - G1 静态图取 `ArtG1.BUILDING`；rotorless 塔身、转子帧、转子中心（`rotor_rect`）、相位（`rotor_index`）和放置预览都取 `ArtG1.ROTOR`。
  - `rotor_rect` 仍是 100×100 帧、中心 (50,50)、运行时缩放 1（45% 已烘焙进 SVG）。
  - **G1_BASE (62,219)/(162,144)、G1_SPLIT 200/125、画布 124×321 / 324×171、逻辑 1×1、`cell_at` 命中、World 占地都不变**；导入脚本也会检查 manifest 的 base / split / 缩放没变。
  - `g1_upper_rect`（遮挡判定）改用 manifest 的上部可见包围盒 [44,172,36,36] / [144,97,36,36] 外扩 0.5，不再用 split 以上的整块透明画布，避免远处目标被误淡化。
  - 选中框仍只画原生单格框；设计包里的 overlay 已接入映射表，但 G1 不叠画（按交接 §3）。

### 21.2 实测（隔离副本运行，产品源：本节所述工作树改动）

- **C-03 默认视图**（`zh-records.json`，“C-03 initial G1 clip”；可见塔顶 = 上部可见包围盒顶，含 0.5 外扩）：

  | 窗口 / UI | 画布顶裁切（旧口径） | 可见塔顶距地图顶 | 结论 |
  |---|---|---|---|
  | 1280×720 / 100% | 117.7 px | **+5.8 px** | 完整，与设计推导 5.80 px 一致 |
  | 1280×720 / 125% | 148.7 px | **−25.2 px** | 未闭合（视口空间不足，降塔无法解决；设计推导 −24.84） |
  | 1280×720 / 150% | 177.7 px | **−54.2 px** | 未闭合（底座已出视口；设计推导 −53.84） |
  | 1920×1080 / 100% | 0 | +179.8 px | 完整 |
  | 1920×1080 / 125% | 0 | +147.8 px | 完整 |
  | 1920×1080 / 150% | 6.7 px | +116.8 px | 完整 |

  旧口径“画布顶裁切”还在，是因为画布是透明的、尺寸不变；可见裁切以第 3 列为准（交接 §4）。
- **四朝向 / 遮挡**（ZH-G1-R0..R3，1280@100/150、1920@100，昼夜，共 24 张）：
  - 选中的 G1 完整高亮（底座和上部 alpha 都是 1.0），选框是该 G1 的 1×1 底座格；
  - 前排非选中 G1 遮挡焦点时上部淡化（0.35），底座 0.4；
  - 不跳位，没有旧塔高残留（截图 `compare-g1-select-crop.png`）。
- **页面**：A-01、A-02、A-03、BUILD-MOVE、BUILD-HOVER、BUILD-PLACE、STATE-OFFLINE，在 1280 / 1920 × 100 / 125 / 150 × 昼 / 夜下各 12 张，共 84 张，2055 项检查 0 失败。目视抽查：
  - A-01 默认视图的低塔完整；
  - BUILD-MOVE 预览只有一个底座框，并带 “风机底座 · 1×1 移动预览” 标签；
  - A-02 仅合法绿勾；
  - A-03 只有一个框和既有的短标签。
- **状态徽章（新发现，未闭合）**：新增记录型探针 ZH-G1BADGE（热损坏 G1，四朝向，1280@100 昼、1920@100 夜）。
  - 徽章锚点仍是 B04 的状态锚点（art_v004 GEOM [20,166]，交接 §3 写明没有随美术移动）。
  - 结果：主徽章和 “+2” 现在**压在低塔的机舱 / 叶片上**；徽章矩形与可见上部重叠约 548 px²，约占可见上部（26.6×26.6 px）的 77%，八组都一样（`compare-g1-badge-crop.png`）。徽章仍在 sprite 内、可读。
  - 交接把“徽章策略”排除在本轮授权之外，所以**本轮不改徽章锚点，标 blocked，等设计给出 G1 新状态锚点**，不猜。
- **定向测试**（`logs/targeted-r7a.out`）：r3s1 533、ft03ui 205、a1 1028、matrix 3381、t2 218、t1a 267、tutorial 225、art 341、help 660、notify 137、m1 766、m1fb 71、firstrun 44、pages 52、details 56、sale 319、settings 143、spec 461、s1ui 60、stock 101、ft07ui 20506，**全部 0 失败**。zh 作业 569 / 0，页面截图作业 2055 / 0。`g1_lower_import.py --check` PASS。
- **ft09_b04**：214 项，3 个失败，**与改动前 HEAD `40739b9` 的同一组 3 个失败完全相同**，属既有问题，与 G1 无关，本轮未处理（它们不在 suite 作业里）。这 3 个失败是：
  - C1 / C3 / G2 / G3 / S1 的 overlay 画布与 v005 静态图尺寸不一致；
  - “hover over a building” 期望 1、实际 0；
  - “field pause adds no per-device badge”。

  R7a 改动最初在此新增了 4 个“转子帧中心在 pivot 上”失败，原因是测试仍读旧 B04 表；已改为读新表，并断言 manifest 的 pivot (62,190) / (162,115)。HEAD 对照摘要见 `logs/b04-head-40739b9.summary`。
- 断言台账（接 #50）：
  - #51 ft10_art “G1 stays art_v004” → “G1 draws G1-lower-v1”（精确比对新表路径）；
  - #52 ft09_b04 rotorless 画布 / pivot 改读新表，新增 pivot 值断言；
  - #53 ui_r3_s1 zh C-03 记录改为可见塔顶口径（保留旧画布口径字段），新增 G1 徽章记录型探针。
- **全 suite**：本轮没有跑（任务要求先跑 targeted 和截图出审查候选）。审查通过后，若要打包，需要跑全 suite。
- 证据目录：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r7a/`，包括：
  - `shots-pages/` 84 张，`shots-zh/` 46 张；
  - `zh-records.json`、`pages-records.json`、`*-checks.json`；
  - `logs/`；
  - 两张对照裁切图。
- 磁盘：开工 40 GiB（不低于 20 GB），收尾 27 GiB。期间有其他进程占用空间；本任务的证据约 36 MB。

### 21.3 未闭合 / 待审

1. **用户造型审核**：G1-lower-v1 仍是“设计 review”状态。本轮是审查候选，不代表造型已确认。
2. **1280@125 / 150 视口**：分别差 −25.2 / −54.2 px，降塔美术无法闭合，需要另定不改变 1×1 占地的视口方案（交接 §4）。
3. **G1 状态徽章压塔**：blocked，等设计给新的 G1 状态锚点。
4. **接入机制差异**：另建生成表，没有改 B04 生成器（见 21.1），请 PM 确认。
5. 既有的 ft09_b04 3 个失败（与本轮无关）；以及 R5 / R6 已列的 AC-R3-01 地貌、AC-R3-06 补算 ≤3 秒、LAY-01 D7。

## 22. R7（2026-11-02；G1 降塔 + 地貌 v2 接入，审查候选包）

**前置检查**
- `design-g1-lower.done`（G1-lower-v1）和 `design-terrain-production-v2.done` 都存在，所以不标 blocked。
- 两套都是设计 review 状态。地貌 v2 是 visualResult needs-fix、userVisualApproved false、未独立审查。本轮按用户指令接入，产出审查候选，不代表美术验收。
- G1 的 manifest sha 与 R7a 导入时一致，G1 部分沿用 §21。经济、content、占地（逻辑 1×1、初始 8×8）、存档都没改。

### 22.1 G1（沿用 R7a，§21）

静态图、rotorless 塔身、24 帧转子、转子中心 (62,190) / (162,115)、可见上部遮挡、原生单格选框。G1_BASE 和 G1_SPLIT 按 manifest 不变（导入脚本会检查）。C-03 实测（本轮 zh 作业 569/0）与 §21.2 相同：1280@100 为 +5.8 px；1280@125 为 −25.2 px，@150 为 −54.2 px，未闭合；1920 三档都有余量。徽章压塔仍是 blocked（§21.2）。

### 22.2 地貌 v2 接入

- **导入**：`docs/formal-art/terrain_v2_import.py` 有以下门禁：
  - manifest 的版本和 schema；
  - `sourceFieldsSha256` 与产品 `content/formal-f1-content-1.0.1/fields.json` 一致；
  - 70 个运行时图层（base 12、permanent 24、removable-obstacle 34）逐项 sha256 一致；
  - 每个场地的画布等于加 2 格外沿后的网格，原点 (200,150)，单格 100×75；
  - 每个 content 扩建包在每个主题下恰好有一个障碍层。

  图层原名复制到新版本目录 `assets/formal/terrain-v2/<F>/<theme>/`，旧的 F01-v006 / F02-v009 整图没动。`.import` 与现有整图相同：无损、mipmaps，提交的是引擎补全的完整文件。

  另生成 12 张缩略图：初始状态合成，裁到地图矩形，宽 480 px。每张都与设计包自带的 stage-0 预览比对，平均差 ≤0.006/255，这同时证明了图层顺序正确。

  映射表 `src/formal/ui/terrain_v2.gd` 由脚本生成。来源、hash、用途、替换节点登记在 `terrain-v2-import-record.json`。**来源说明**：区域绘画和地面材质由设计任务用图像生成工具制作（提示词见设计包 `_authoring/`）；公开发布前须确认使用条款，发布未授权。
- **FieldView**：
  - 绘制顺序：base → 永久外围 → 永久内区 → 未购包的障碍层。
  - 画布原点 = cell_pos(0,0) − (200,150)×(实际单格 / 100×75)，两轴分别按实际单格尺寸缩放，不叠乘 UI 比例。
  - 未购扩建区画该包的障碍层，不再画 A3 雾（设计 HANDOFF.md 写明 TERRAIN-FOG 不采用）。雾的数据模型、悬停价格标签、点击购买入口保持不变，只是条目标注 render = obstacle-v2。
  - 存档提交、已购记录发布后，对应包的障碍层用原来的淡出时长（0.6 s）淡出。购买失败不清除；重开或切场景时按已购记录直接重建，没有淡出。
  - 可建、点击、购买都只看 World.land 和 fields.json。
  - 区域页缩略图改用 v2。
  - 共享纹理缓存：保留最近用过的场地 / 主题图层，总量上限 6400 万像素，至少保留一组，避免重开、主题切换、布局草稿重复解码。
- **G1 选框、合法 ✓、底座**：都在地貌之上，截图里没有被树冠挡住。

### 22.3 验证

- **地貌专项作业**（`ui_r3_s1_runner.gd --job=terrain`）：**841 项 0 失败**，截图 81 张。覆盖内容：
  - 六个场地 × 1280/1920 × UI 100/125/150 × 昼夜，共 72 组。每组检查：图层是本场地、本主题的；没有画整图；画布原点公式；每个未购包的障碍层 alpha 都是 1；没有画雾；可建格数等于初始地块。
  - F01 / F02 购买：提交后障碍层开始淡出 → 淡出中 → 清除（0）；其他包不受影响。
  - 拒绝购买（缺前置）和金币不足：都不清除。
  - 重开：直接是清除状态，没有淡出，金币不变。
  - 区域页缩略图是 v2。
  - 购买序列在整场视图下拍摄，见 `r7/compare-F01-F02-purchase-fit.png`。
- **外沿露底**（`terrain-records.json`）：
  - 默认视图下只有 F01 在 1920@100 时左右各露出 19 px 底色（共 30,666 px²）；
  - “场地总览”整场视图在多数场地有单轴留边，最多每边 350 px（1280@150）；
  - 150% 下拖到四个角都不露底。
  - 设计只给了 2 格外沿。要闭合，需要设计扩大公共外沿，或另定镜头规则，**本轮未改镜头**。
- **性能**：
  - 解码耗时：F01 一套约 0.26 s，F06 约 0.9 s。
  - 切换场地：F02 0.36 s，F06 0.85 s，会卡顿。
  - 纹理内存（1920 昼）：160–320 MB（含缓存）。
  - 包体：ZIP 从 68 MB 增加到 182 MB，PCK 126 MB。
  - 可选方案：后台线程预加载、VRAM 压缩（会改像素，需美术确认）、图层降采样。
- **页面截图**：A-01、A-02、A-03、BUILD-MOVE、BUILD-HOVER、BUILD-PLACE、STATE-OFFLINE、REG-LIST、LAY-01，各 1280 / 1920 × 100 / 125 / 150 × 昼 / 夜，共 108 张，3015/0。zh 作业 46 张，569/0。
- **全 suite**：
  - 第一次 `suite-r3r7`（head `500dae0b`）为 **FINAL False**，有两个失败：
    1. firstrun-shot 2 项失败：旧的“雾是浅色薄纱”像素断言，不适用于障碍层；
    2. r3s4-shot 超过 600 s 超时：每次挂载都重新解码大图层。
  
    修复：断言改为障碍层契约，并保留“中央比未购区更亮、无蓝色偏色”两项；加了共享缓存，r3s4-shot 回到 499 s。这次失败的输出保留在 `r7/logs/suite-r3r7-first-run-FINAL-False.out`，失败运行的目录已移出仓库。
  - **`suite-r3r7b`（head `cd3868a8`）：FINAL True，source_unchanged，22 个 job、0 失败**：ft07ui 20506、r3s1-shot 10587、r3s4-shot 18551、matrix-shot 3559、firstrun-shot 39 等。
- **定向测试**：
  - art 337（旧整图断言改为 v2）、r3s1 533；
  - t2 218、t1a 267、m1 766、m1fb 71、s1ui 60、stock 101，都是 0 失败；
  - 其余定向 runner 都包含在 suite 里，0 失败；
  - ft09_b04 仍是 R7a 之前就有的同一组 3 个失败（与地貌和 G1 无关）。
  - 导入脚本 `--check`：两套都 PASS。
- **断言台账**（接 #53）：
  - #54 ft10_art 夜间 / 缩略图断言改为 v2 图层和缩略图；
  - #55 ft10_firstrun 雾纱像素断言改为障碍层契约；
  - #56 firstrun_walkthrough 新增 E1 障碍层清除、重开后重建两项；
  - #57 ui_r3_s1 新增 terrain 作业。
- **候选包**：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-02_ui_r3_candidate_r7/`。
  - 来源 `cd3868a8aa2c6a787c5adbf1f5b21b454b9a8866`，用 `git archive` 导出，**EXPORT PASS**；universal（x86_64 + arm64），ad-hoc 签名（codesign 通过），未公证。
  - 启动冒烟 exit 0；m1_package_probe 23/0；release 副本冒烟 exit 0。
  - **打包首档走查 49/0**，0 个 ERROR。买 E1 后右侧林带清除，重开后保持清除。
  - 演示档 `f5bc90ba…` 能读入并正常经营。
  - 迁移：R6 演示档和走查档 ready；1.0.0 档 blocked。
  - 哈希：ZIP 182,351,345 B，`6e9b1552f4f3139b03868e161d9aef6961060512bd5cbed4b75f697a5f1ee515`；可执行文件 `5fa36d6b90cb256ca0c1398ab2f8273c20bbc08fabb70ddf5bc6a3ba2f09aa2e`；PCK 126,410,848 B，`d16cae8fd5be948823a202328432232652a4b9b10e7f42a3c4465b664ef28188`；完整列表见包内 SHA256SUMS.txt。
  - 证据：`docs/verification/evidence/ui-layout/r3-r7-export/`。
- **磁盘**：开工 38 GiB（高于 20 GB）。清理了本任务可再生的 R6 导出构建（261 MB，release r6 有副本）、两次 suite 的 runtime / home / scratch 和 /tmp 探针目录；收尾 32 GiB。本轮提交的证据较大（suite 约 760 MB，r7 约 240 MB，地貌资产 160 MB），全部只在本地。

### 22.4 未闭合 / 待审

1. 用户审核地貌 v2 视觉（设计自评 needs-fix：包边界色带、窄林缘、临河阶梯）和 G1 造型。还需要独立审查。
2. G1 徽章压低塔（blocked，等设计给新锚点）。
3. 1280@125 / 150 塔顶视口问题。
4. 外沿露底：F01 1920@100 默认视图，以及整场视图。需要设计扩外沿或另定镜头规则。
5. 切场景卡顿和纹理内存。
6. 地貌图像生成工具输出的发布条款确认。
7. §21 的接入机制差异（另建 G1 生成表）。
8. 以前的 AC-R3-06（补算 ≤3 秒）、LAY-01 D7、ft09_b04 的 3 个既有失败。

## 23. R8（2026-11-02；中文最终候选：完整矩阵与打包）

> **这是待独立验收的中文最终候选，不是已验收正式版。** 执行者没有自我验收。验收顺序：Codex 首验 → OpenCode 统筹复核 → 用户确认。G1 降塔和地貌 v2 都没有通过用户视觉审核；地貌的设计自评仍是 needs-fix。

### 23.1 范围

- 基于 R7 美术接入候选。本轮**没有改产品代码**：`git diff cd3868a8 7c7a9d3f -- src content assets project.godot export_presets.cfg formal_main.tscn tests` 为空。经济、存档、content 都没动。
- 新增一个只测试用的探针 `tests/formal/r8_terrain_perf_probe.gd`，在最终 SHA 之后提交；`tests/*` 不进导出包。
- 打包来源：`7c7a9d3f968be4f7c4a30fde3efbeea03e65ee5d`，先 `git archive` 再导出。

### 23.2 结果

- **完整中文 UI 矩阵**：`suite-r3r8` 为 **FINAL True**，source_unchanged，head `7c7a9d3f`，22 个 job、0 失败（ft07ui 20481、r3s1-shot 10587、r3s4-shot 18551（498 s）、matrix-shot 3559、firstrun-shot 39、r3s5-zh 569 等）。地貌专项作业 841/0。
- **导出**：EXPORT PASS；universal（x86_64 + arm64）；codesign 通过；未公证。启动冒烟 exit 0；m1_package_probe 23/0；release 副本冒烟 exit 0。
- **首次玩家走查**（导出包）：昼 **49/0**、夜 **49/0**，0 个 ERROR。走查内完成了保存、退出、重开，设备、E1 购买和地貌清除状态都保留。
- **旧档**：R7 演示档、R7 走查档（含 E1）、R6 演示档都能读入（ready，离线补算后继续写档）。1.0.0 内容档 **blocked**，显示“无法进入存档”，原文件哈希不变。
- **性能**（导出包，M1 Max，真实时钟，每项 3 次）：
  - 新档 0.61 s；演示档 0.63 s；
  - 离线 1 小时 2.47 s（达标）；离线 8 小时 13.73 s、24 小时 14.17 s（未达 ≤3 s，同 R4）；
  - 切换场地 0.43–1.27 s；稳定后约 60 fps；纹理内存 79–367 MB。
  - 明细见包内 PERFORMANCE.md 和 `r3-r8-export/perf-summary.json`。
- **全 UI 截图清单**：1207 张，141 个页面 / 标签；其中 90 个有完整的 1280/1920 × 100/125/150 × 昼 / 夜组合。每张有路径、窗口、比例、主题、sha256，见 `r3s1/r8/inventory/` 和包内 `screenshots/`。截图本身在 suite-r3r8 的作业目录、`r8/shots-terrain` 和走查输出里。
- **抽查**：FLOW-REPAIR、REG-DETAIL、A-04、DEV-ALERT 等页面正常。发现一处既有文案与新地貌不一致：F01 区域标签“岩峡崖壁”，来自 content 图例，而新地貌画的是林丘。已列入 KNOWN-ISSUES，没有改 content。
- **最终候选包**：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-02_ui_r3_final_cn/`，内容为 app、ZIP、demo-save、README、KNOWN-ISSUES、PERFORMANCE、screenshots、SHA256SUMS。
  - ZIP 182,351,342 B，sha256 `55c948a994a207bba52d9a46998a40190e391ab0622d61d87ff8a5cf1e08ad0c`；
  - 可执行文件 `9e80f20c656070d61b6871d37da84237342827a93e3d69d46013f4a79e583797`；
  - PCK 126,410,848 B，`bec49e3e54e11a487cd5ac70ec9853b6d6c8958fc3793fcc1ebb33ecab06359c`；
  - 演示档 `a33278b9cbfcc4aa05e9613c99a788656fbf2821eccb9b15864ce0257cce8ee6`。
- **磁盘**：开工 32 GiB（高于 20 GB）。清理了本任务可再生的 suite runtime / home / scratch，以及 R7 导出构建 `cd3868a8`（release r7 有副本）。命令里有一处删除路径被安全检查拦下，改成带 `${var:?}` 保护的写法后重跑。

### 23.3 未闭合（不因“最终候选”而关闭）

1. 用户视觉审核和独立验收：地貌 v2 needs-fix、G1 新造型。
2. G1 徽章压塔（blocked）。
3. 1280@125 / 150 塔顶裁切。
4. 地貌外沿露底：F01 1920@100 默认视图；整场视图。
5. 切换场地卡顿和纹理内存；包体 182 MB。
6. 离线 8 小时补算 ≤3 s 未达标，需要立项。
7. 地貌图像生成工具输出的发布条款。
8. F01“岩峡崖壁”文案与新地貌不一致。
9. G1 另建生成表待 PM 确认。
10. LAY-01 D7 差异；ft09_b04 的 3 个既有失败。
11. 英文、Windows、真人验收、公证都未做。

## 24. R9a（2026-11-02；地貌 v3 候选接入 + G1 紧致底座框）

> 状态：review，执行者不自我验收。地貌 v3 和 G1 都**未经用户视觉批准**。本节结果只说明产品接入已完成、自动化检查通过，不代表视觉验收通过。

- 分支 `feature/ui-design-pack-r9`，从 `c9dfde6b` 新建。只在本地，没有 push / PR / merge，没改 R8 候选 release。
- 读取的输入：分派单 `tasks/UI-IMPL-R3-R9-FIX-dispatch.md`、`acceptance-final-visual.md` / `acceptance-final.md`、terrain-production-v3（manifest、HANDOFF、registration、verification）、v2 导入脚本和导入记录、本报告 §23。开工时还没有 `design-r9-decisions.*`，所以选框一项原本按 blocked 处理；实现过程中 R9d（`design-r9-decisions.done`，11:01 UTC）和补充说明 `design-r9-addendum.done` 到达，其中 §3 给出精确规则并指定由 R9a 执行，因此本轮一并实现。
- 契约：`git diff c9dfde6b..HEAD -- content src/formal/model src/formal/save src/formal/session project.godot export_presets.cfg` 为空。经济、content、占地、存档格式和迁移都没改；逻辑 8×8、初始地块、扩建格数不变。

### 24.1 地貌 v3（V-P1-01）

- **新导入脚本** `docs/formal-art/terrain_v3_import.py`，以 v2 脚本为模板，按 v3 实际格式（schema ef-terrain-production/2）适配。门禁：
  - manifest 的版本、schema，且 `userVisualApproved` 必须为 false；
  - `sourceFieldsSha256` 与 `content/formal-f1-content-1.0.1/fields.json` 一致；
  - 70 个运行时图层逐项核对 sha256、角色（`clearable-ground` 12、`permanent` 24、`removable-obstacle` 34，障碍层的 owner 必须等于扩建包 ID）、画布、原点 (200,150)、单格 100×75、RGBA、像素尺寸；
  - 每个场地的扩建包与障碍层一一对应；
  - **base + 永久外围 + 永久内区合成后每个像素 alpha 都是 255**（12 组都通过）；
  - 12 张缩略图与设计包 stage-0 预览比对，平均差 0.004–0.030/255，沿用 v2 门限 ≤2.0。
- **资产**：放在新目录 `assets/formal/terrain-v3/`（115 MB），映射表 `src/formal/ui/terrain_v3.gd` 由脚本生成。v2 的目录、导入脚本、映射表、导入记录全部保留，作为历史，不再绘制；导入脚本 `--check` 仍然 PASS。
- **导入记录** `terrain-v3-import-record.json`：
  - `userVisualApproved=false`；design status 为 review；visualResult 为 pass（.done 写的是 pass-scoped）；
  - `productIntegrated` 记为“R9a 本地分支候选，替换 v2 作为绘制层，未验收、未发布”；
  - 来源：图像生成工具，发布前须确认使用条款；
  - 替换计划：用户若否决 v3，导入新版本目录或回退映射表；发布前检查使用条款和包体。
- **接缝问题（实现中发现并修复）**：最初按契约把三层 RGBA 地面分别绘制。地图缩放后，各层在共同边界上分别做纹理过滤，两层 alpha 之和不足 1，沿分区边界露出约 2 px 的暗线（实测比周围暗约 30 级，见 `r9a/seam-before-ground-composite.png`）。

  修复方法：导入脚本另生成 12 张 `ground-composite.png`。它是 base、outer、inner 三层的精确合成（原尺寸逐像素相同，不透明），sha 记在导入记录里，`--check` 会逐像素复核。产品先画这张合成地面，再叠障碍层；三张原始图层仍然导入并接受门禁检查。修复后接缝消失（`seam-after-ground-composite.png`）。附带效果：每个场地少解码两张大图。
- **产品消费**：
  - FieldView 改读 `terrain_v3`：合成地面 → 未购包的障碍层；购买成功后只淡出对应障碍层，失败不清除，重开按已购记录重建；
  - FieldThumbnail 改用 v3 缩略图；
  - 可建、点击、购买仍只看 World.land 和 fields.json；
  - 雾数据模型的 render 标记从 `obstacle-v2` 改为 `obstacle-layer`。
- **仍然存在**：
  - 外沿只有 2 格、镜头规则没改，所以 F01 在 1920@100 默认视图左右各露出 19 px（30,666 px²），整场视图单轴留边最多 350 px；150% 下拖到边缘不露底。V-P1-01 里的“露边”部分没有关闭。
  - **新观察**：v3 的扩建区以草地为主，只有零星树丛，已购 8×8 和未购 E1 的界线在默认视图里很难分辨（`firstrun-1920x1080-default`）。这符合 v3 manifest 的说法（自然间隙，草地不代表可建；合法性靠建造 ✓ 和价格标签），但玩家能否看出哪里可以扩建，要由设计 / 用户判断。
  - addendum 把地貌融合列为 needs-fix P2，并说明还会交 v3.1，本轮不涉及。

### 24.2 G1 紧致底座框（V-P2-03，按 R9d §3）

- 唯一绘制框 S 取 `S_art=[38,210,55,15]`（r0/r180）/ `[138,135,55,15]`（r90/r270），与 sprite 同一变换，等价于 L + (0.26, 0.38)×L 尺寸、大小为 (0.55, 0.20)×L 尺寸。100% 地图缩放时实测与公式相差 ≤1 px（四档地图缩放都检查）。
- 描边宽 round(2×UI 缩放)，向内绘制；整个逻辑格保留低透明填充（alpha 0.08），不画第二条格边。
- 放置 / 移动预览只在 S 上用合法绿、不合法红；该目标上不再出现格子描边、悬停白格、键盘焦点框。键盘焦点在 S 上时，S 改用光标色。
- 选中时 `selection_model` 的 box / logical_box / cells 仍是完整逻辑格，用于遮挡、键盘和命中；新增 `frame`（S）。占地、`placed_cells`、`cell_at`、G1_BASE、sprite_rect 都没改。其他建筑保持原有逻辑框。
- 标签 T 按 §3 的三个位置依次尝试：S 下方 4 px 居中 → L 右侧 8 px → L 左侧 8 px。每个候选都要求在地图内缩 4 px 范围内，并与所有可见 G1 的上部可见区（外扩 4 px）以及 S 保持距离。**三处都放不下时的“工具条当前对象位”在产品里不存在**：此时不画浮动标签，只在模型里标 `tag_fallback`，作为设计缺口待补。
- 徽章避让（§2）按分派属于 R9b，本轮只交付 S 的几何。
- 已知细节：A-02 预览格自身的合法 ✓ 圆点仍画在底座下方（截图 `frame-A03-A02-crop.png`）。§3 没有涉及，本轮未改。

### 24.3 验证（产品 SHA `f27b728992706a86b86df5b47b97b227bf44e652`）

- **全 suite `suite-r3r9a3`：FINAL True，source_unchanged，head `f27b7289`，22 个 job、0 失败**（ft07ui 20431、r3s1 549、r3s1-shot 10587、r3s4-shot 18551（465 s）、firstrun-shot 39 等）。之前两次运行：
  - `suite-r3r9a`（head `658e22bc`）FINAL False：firstrun-shot 4 项失败，是 v2 时期的像素启发式断言；
  - `suite-r3r9a2`（head `7d4a8146`）FINAL True，但之后又加了选框改动，该 head 已被取代。
  
  两次的日志都在 `r9a/logs/`，运行目录已删除。
- **定向测试**：22 个 runner 中，除 ft09_b04 外全部 0 失败；ft09_b04 仍是既有的 3 个失败。
- **地貌专项**：991/0。新增断言：绘制 v3 而不是 v2 历史表；加载的图层恰好是合成地面加每包一个障碍层；地面不透明（抽样）。
- **页面截图**：1539/0。
- **导入脚本 `--check`**：v3 / v2 / G1 三个都 PASS。
- **受影响页面全矩阵截图**：A-01、A-05、A-02、A-03、REG-LIST、TERRAIN-F01–F06，各 1280/1920 × 100/125/150 × 昼 / 夜，共 132 张；另有 F01/F02 购买序列 8 张、地貌作业区域页 1 张，合计 141 张。`r9a/screenshots.csv` / `screenshots.json` 每张记录产品 SHA、页面、窗口、比例、主题、场景 / 存档身份（夹具、state、world_t、save_seq）、绝对路径和 sha256，与 runner 记录全部一致。
- **断言台账**（接 #57）：
  - #58 terrain 作业 / ft10_art / firstrun 改为检查 v3 映射表和合成地面；
  - #59 ft10_firstrun 两个像素启发式改为“蓝色不占主导”和“未购包障碍层 alpha 为 1”，原断言基于 v2 / 雾的假设；
  - #60 r3s1 R3S1c 标签位置改按 §3，新增 S 几何、逻辑格不变、标签净距、描边宽检查。
- **磁盘**：开工时 284 GiB 可用。`/tmp/r3s1` 在 R8 之后被清空，辅助脚本和隔离运行目录按原内容重建，并完整重新导入。

### 24.4 未闭合

1. 地貌 v3 和 G1 的用户视觉批准，以及未参与实现者的复验。
2. 外沿露底（F01 1920@100 默认视图、整场视图），需要设计扩大外沿或另定镜头规则。
3. v3 下扩建区的可读性（新观察）。
4. 地貌 v3.1（addendum 中的 P2）。
5. §3 兜底位置的工具条槽位不存在。
6. A-02 预览格上的 ✓ 圆点。
7. R9b 范围：LAY-01 同屏、G1 徽章锚点（§2，要用到本轮交付的 S）、F01 文案、1280@125/150 视口。
8. 既有项：离线 8 小时补算 ≤3 s、切场景卡顿（本轮地貌作业实测已降到 0.04–0.48 s，但不是导出包测量）、图像生成工具条款、ft09_b04 的 3 个失败、英文 / Windows / 公证。

## 25. R9b（2026-11-02；按 R9d / R9d2 修 LAY-01、徽章、文案、视口与 A1/A2 问题）

> 状态：review，执行者没有自我验收。地貌 v3 和 G1 仍未经用户视觉批准。下文“通过”只指自动化检查和执行者抽看截图。

- 分支 `feature/ui-design-pack-r9`。产品 SHA `d3cf50495136f962aeb6e02972fe3308705cedba`，提交链 `1d3506a1 … d3cf5049`，接在 R9a 的 `36bfb8df` 之后。只在本地，没有 push / PR / merge。
- 契约：`git diff c9dfde6b..HEAD -- content src/formal/model src/formal/save src/formal/session project.godot export_presets.cfg` 为 0 个文件，经济、content、占地、存档都没改。三个导入脚本 `--check` 都 PASS（terrain-v3 / v2 / G1）。
- 依据：分派单、R9d `r9-design-decisions.md`（§1–§5）、R9d2 `r9-design-addendum.md`（§1–§3）、用户决定 `decisions/2026-11-02-r9-f01-copy-and-1280-fields.md`、A1 / A2 续审报告。

### 25.1 已实现

1. **LAY-01（§1）**
   - **三栏布局**，宽度按 §1 表（1280 / 1920 × 100 / 125 / 150）：
     - 左栏：两行建筑卡 + 结束建造，下方是“差额 / 图纸”页签。差额页签放差额表和合计，图纸页签放列表、载入、删除。
     - 中栏：工具条 + 草稿地图。地图初始 75%，不画坐标条（与 §1 参考图一致）。
     - 右栏：三块固定核心卡——供电路径（紧凑六节点）、预测产出（发电 / 售电 / 收入、科研 / 弃电、“零级健康估算 · 非结算”、假设详情）、草稿最新预览 · 未应用（计划 / 当前余额 / 采购支出 / 出售回收 / 净支出 / 应用后预计余额 / 撤销新增）。
     - 固定底部：图纸名 320、另存为新图纸 180、保存图纸 224、检查并应用 176；下一行是反馈与“查看完整原因”。
   - **实测**：
     - 1280@100 / 125：模态 696 px，路径 152、预测 160、采购 200，地图净区 680×496 / 648×488，与 §1 表完全一致。
     - 1920 三档：全部在 1056 内。
     - 首屏检查（12 组页面截图 + 72 组地貌作业草稿）：关闭、路径、预测、非结算标签、采购、撤销新增、页签、图纸名、保存、另存、应用、结束建造、地图全部可见；保存 / 应用 / 图纸名不在任何滚动容器内；至少 2 张完整建筑卡；初始地块完整。
   - **键盘（§1.3）**：固定动作和页签可以用 Tab 到达；图纸名输入框获得焦点时，R / Delete / 方向键不会传到地图；`layout/save` / `layout/apply` 焦点锚点保留。
   - **反馈行**：显示最重要的一条消息（非 ready 状态 → 应用 → 图纸 → 提示），取能完整放下的首句或首个分句，不截字；全文在“查看完整原因”里。原来的四个消息标签保留为全文载体。
   - **与 §1 规格的冲突（请设计复核）**：Godot 实际的中文行高约为字号的 1.5 倍（系统 CJK 回退字体的行高不受 FontVariation 间距影响）。UI150 时行高约 29 px，而 §1 的行包络是 26 / 24 px。在不缩字、不滚动核心卡的前提下，1280@150 做了两处最小适配，只在实测行高超出包络时生效：
     1. 撤销新增移到采购卡标题行；
     2. 路径卡行距 8→4、内边距 5→2、节点描边固定 1 px。
     
     结果：1280@150 模态 707 px（规格 696），比底部 12 px 外边距少 11 px，仍在窗口内；路径卡 162（规格 152）。1920@150 的采购卡为 222（窗口足够，没有触发适配）。
2. **F05 / F06 窄屏例外（用户决定）**：
   - 仅 F05 / F06，在 75% 放不下初始地块时，用能放下的最大整数百分比，并在已有控件里标注“适配初始地块 · N%”：草稿在工具条，主地图在土地标签。
   - 实测：草稿 1280@100 / 125 / 150 为 F05 69 / 66 / 63%、F06 68 / 66 / 63%；主地图只有 1280@150 需要，F05 / F06 都是 70%。
   - 1920 六图全部 75%。玩家手动缩放后标签消失，显示真实缩放值；手动平移 / 缩放不会被拉回。
3. **G1 徽章（§2）**：
   - 以主徽章所属设备的逻辑底座格为锚点，依次尝试右侧（L.end.x+8）、左侧、下方（max(L, S, T)+8）。组合完整在 map_rect 内缩 4 px 的范围内，与所有可见 G1 的 U、当前选中的 S / T 重叠 0 px²、净距 ≥4 px。T 先于徽章排定。
   - 都放不下时进入地图右上角停靠区（短名或“N座”），停靠区放满后显示一行“异常 N”。
   - 非 G1 分组保持原锚点，只有碰到保护区时才走同样的候选规则。
   - 测试：zh 作业覆盖单一状态 / 热损坏 / 过热 +2 × 四朝向 × 昼夜、3 台聚合（远景，“3座”）、右 / 左 / 下边缘、选中标签相邻，结果右侧 30、左侧 2、下方 2，全部满足净距与面积约束；ft09_b04 的分组不变式新增停靠区语义和净距检查。
   - **观察**：右侧徽章可能压在相邻的非 G1 建筑上（例如 C1）。§2 只保护 G1 的 U / S / T，本轮按规格执行，记录待设计判断。
4. **紧致底座框（§3）**：R9a 已实现，本轮复核，并补了“T 先于徽章排定”。r3s1 的 §3 几何检查（四档地图缩放 S 误差 ≤1 px、逻辑格不变、标签净距、描边宽）保持通过。
5. **F01 文案（§4）**：只对 F01 做 UI 覆盖，“开阔草甸 · 林丘环绕”用于区域卡 caption、详情封面 caption 和“地形与建设空间”首句（`开阔草甸 · 林丘环绕。初始可建 64 格；…`，N 取模型值）。content 的名称、mask、`^`、数值都没改。可选长文案没有自然位置，未加。
6. **1280@125 / 150 塔顶（§5）**：
   - 初始构图在居中之后做一次最小平移，使 E（初始地块 ∪ G1 可见上部）进入地图内缩 8 px 的范围。只平移 basis.origin；初次打开、换场、布局变化时重算；玩家操作镜头后不再拉回。
   - 实测：A-01（演示档，首次售电后）在 1280 / 1920 × 100 / 125 / 150 全部完整，C-03 的 A-01 状态闭合。
   - **B-CAMERA-FIT（blocked，已提交测量，未签通过）**：新玩家首次售电前，教程条停靠在地图下方时，1280@125 / 150 的主地图净区只有 787×397 / 689×338，需要至少 592×456。涉及 A-05、TERRAIN-F01 主地图、zh C-03 探针（−25.2 / −54.2 px）。占空间的控件：顶栏 70 / 84、地图工具条 39 / 47、教程条 164 / 191、状态栏 50 / 60 px。V / I / U 见 `terrain-records.json` 的 `camera_blocked` 条目和 `zh-records.json`。这需要设计对教程条做局部排版返工，或由用户变更 D7，本轮不猜。
   - 另记一项（不算失败）：A-02 打开建造栏后，1280@150 净区 467×496，放不下初始地块。§5 明确允许建造时离开初始构图。
7. **A1-P2-01**：回合结束（破产）时，概况“发电机”行、设备表、地图标签、选中副标题都不再说“运行中”，改为“本轮已停止”；如有记录的异常，显示“本轮已停止 · 最后记录：热损坏”。只改显示，模拟不变；破产和“破产 + 热损坏”两个夹具都有断言。
8. **A1-P2-02（只记录，不改美术）**：F04 左上细岩条、右侧大岩壁；F02 / F03 / F06 孤立树团偏锐。已交 R9d2 §4（v3.1 局部返修范围），本轮不改资源、不拼贴、不缩放掩盖。
9. **A2-P1-01**：场地页签放进最小宽度为 0 的横向滚动容器，标签宽度自适应（全名 → 当前全名其余代号 → 全部代号；tooltip 是全名）。六个场地时，右栏收入、路径末列、扩建按钮和顶栏都不再被挤出 1280 窗口。地貌作业对 72 个场地视图都跑了窗口内检查。
10. **A2-P2-02**：把玩家可见的内部值和缩写改成中文——单位统一为金币 / 研究点 / 电量 / 电量每秒 / 热量 / 热量每秒 / 秒（代码中写作“电量/秒”等），状态值 ok / heat_broken / normal_expired / none 改为正常 / 热损坏 / 寿命耗尽 / 无，启用提示里的 1020C 改为 1,020 金币，帮助定位里的 keys 改为快捷键，散热相关的 C / G 代号改为散热设施 / 发电机。范围：设备 / 运营详情、运行反馈、升级确认、现金日志、区域卡。内部字段没改；H04 / H07 专门解释单位的帮助页保留原样。
11. **A2-P2-03（LAY-02）**：
    - **查出的真实原因**：背景采购卡在 `_refresh_side` 里先于 `_quote_now()` 刷新，总是落后一次报价。所以同一草稿会显示“保留 8 / 992”，而合计和确认显示“保留 7 / 992→997”。这是显示时序问题，不涉及计算。已改为先报价、再刷新卡片。
    - 同时按 addendum §3 替换标签：确认首行“本次报价（打开确认时冻结；实际经营继续）”；金额行“报价时余额 X → 应用后预计余额 Y”；计数行“本次报价计划：保留 K · 新增 B · 出售 S”（移动单列）；背景卡标题“草稿最新预览 · 未应用”，计数用“计划”，余额用“应用后预计余额”。
    - ft07ui 断言：背景卡与冻结报价来自同一份报价。
12. **A2-P2-01（扩建用词）**：
    - 购买前共同说明改为 addendum §2 的原句。
    - 成功：保存成功后先显示“正在清理…”，地图障碍层淡出完成后（新增 `obstacles_cleared` 信号）才改为完成句。
    - 拒绝：显示“本次扩建未生效，土地与障碍保持购买前状态。”
    - 保存失败：显示“扩建结果尚未确认…”加原错误。
    - 重入时没有现成的提示位置，不新增。产品里没有“扩建完成 · 迷雾消散”标题，无需替换。
    - 地貌作业断言了这四种情况。

### 25.2 验证

- **全 suite `suite-r3r9b`：FINAL True，source_unchanged，head `d3cf5049`，22 个 job、0 失败**（ft07ui 20027、r3s1 561、r3s1-shot 10587、r3s4-shot 18995（471 s）、r3s5-zh 1017、matrix-shot 3559、firstrun-shot 39 等）。
- 定向测试：22 个 runner 中，除 ft09_b04 外全部 0 失败；ft09_b04 仍是 3 个既有失败（外观画布 / 悬停 / 暂停徽章），R9b 新增的分组不变式在其中通过。
- 证据作业（同一 SHA）：页面 2259/0；地貌 3795/0（72 个主地图视图 + 72 个草稿视图 + 购买序列 + 区域页）；zh 1017/0。
- **截图清单** `r9b/screenshots.csv` / `.json`：共 285 张，每张记录产品 SHA、页面、窗口、比例、主题、场景 / 存档身份（夹具、state、t、save_seq）、绝对路径和 sha256，与 runner 记录全部一致。以下 18 个页面 / 视图各有完整的 12 种组合：
  - 页面：A-01、A-05、A-02、A-03、REG-LIST、LAY-01；
  - TERRAIN-F01–F06（主地图）；
  - TERRAIN-LAY-F01–F06（草稿，含 F05 / F06 的适配例外）。
  
  另有四朝向徽章 34 张、C-03 和 T-06 图。
- **断言台账**（接 #60）：
  - #61 A-11 / 破产的“本轮已停止”；
  - #62 单位中文化：m1_feedback、ft09_b04 储能行；
  - #63 LAY-02 标签和背景卡一致性；
  - #64 扩建反馈；
  - #65 TERRAIN 页签窗口内检查；
  - #66 徽章：b04 不变式 + zh 矩阵；
  - #67 ft07ui fit_check 按 §1 结构重写；
  - #68 12slot 草稿列宽改按 §1 表；
  - #69 ft03ui T-10 居中扣除 §5 平移；
  - #70 帮助定位后 layout/save 保持 FOCUS_ALL；
  - #71 r3s1 / 地貌作业新增 LAY-01 首屏、§5 镜头、适配标签检查。
- 磁盘：开工时 375 GiB 可用。suite 的 runtime / home / scratch 已删除；本轮证据：suite 约 809 MB，r9b 约 283 MB。

### 25.3 未闭合 / 待审

1. **B-CAMERA-FIT**：首次售电前，1280@125 / 150 主地图有教程条时塔顶仍被裁（已测量、已提交）。需要设计返工教程条排版，或由用户变更 D7。
2. **§1 行包络与实际字体的冲突**：1280@150 的两处适配，以及模态高 707 vs 696，请设计复核。
3. 徽章可能压在相邻的非 G1 建筑上（§2 没有覆盖）。
4. 地貌 v3.1（R9d2 §4）、v3 / G1 的用户视觉批准、未参与实现者的复验（A3）。
5. 既有项：A2 有 36 张补图未验；离线 8 小时补算、切场景卡顿、图像生成工具条款、ft09_b04 的 3 个既有失败、英文 / Windows / 公证。

## 26. R9c（2026-11-03；按 A3a 预检和 R9d3 修 UI 差异）

> 状态：review，执行者没有自我验收。本节的“一致 / 通过”只指自动化检查、窗口内实测的矩形和执行者抽看截图，不是 A3a 结论，也不是用户的美术批准。**A3 最终验收必须重新锁定 R9c 产品 SHA `a816c9b9d5541b61323c1d8a8cf785f5a42b7b8e`**，A3a 预检结论不能直接当作通过。

- 分支 `feature/ui-design-pack-r9`。产品 SHA `a816c9b9d5541b61323c1d8a8cf785f5a42b7b8e`，提交链 `3627bd73 → a816c9b9`，接在 R9b 证据提交 `3e730414` 之后。只在本地，没有 push / PR / merge。
- 依据：
  - 分派单 `tasks/UI-IMPL-R3-R9c-A3-PRECHECK.md`；
  - `a3a-precheck-r9a.md` 及其 evidence（5 页代表图对比）；
  - R9d3 设计补充 `r9-design-precheck-response.md`。
- 契约：`git diff c9dfde6b..HEAD -- content src/formal/model src/formal/save src/formal/session project.godot export_presets.cfg` 为 0 个文件，经济、content、占地、命中、存档都没改。三个导入脚本 `--check` 都 PASS（terrain-v3 / v2 / G1）。
- **提交卫生说明**：WIP 提交 `3627bd73` 用了 `git add -- src tests`，误把 28 个本来未跟踪的 Godot `.uid` 文件加进了提交，其中 9 个在契约路径下（model / save / session）。`a816c9b9` 把它们移出跟踪，磁盘上的文件保留。因此在最终 SHA 上，契约路径相对 `c9dfde6b` 仍是 0 差异。

### 26.1 逐项（R9c-01 … R9c-11）

实测值来自 `r9c/screenshots.json` 中每张截图的 `rects`，即 runner 在截图那一帧读到的全局矩形，单位是窗口像素。以下数字均为 1280×720@100。

| 编号 | 处理 | 实测（vs 设计） | 状态 |
|---|---|---|---|
| R9c-01 工具条 | 高 52。顺序：左侧区域名、真实百分比，右侧 − / 场地总览 / + / 布局…，按钮宽 30 / 72 / 30 / 58，高 28，间距 8，右距 12。地图逻辑未改 | 工具条 [64,56,886,52]；按钮 x 724 / 762 / 842 / 880，y68，高 28：一致 | 已修 |
| R9c-02 建造选中态 | 建造用叠层地块图标。选中态：圆角 7、底 #213039、左侧 2 px #E5B16D、字 #EFBD76。按设计图，信息页上建造仍保持选中，建造栏开关行为不变 | nav_build [4,64,56,63] | 已修 |
| R9c-03 顶栏 | 品牌区 160；时间块起点 x188，高 38；金币最小宽 84、研究点 102；间距 12 | 时间 [188,9,192,38]，宽度随真实文字，比设计 188 多 4；金币 x392 宽 84；研究点 x488 宽 104 | 已修（宽度随真实值） |
| R9c-04 右栏 | 去掉整栏圆角外框：平铺底、左侧 1 px 分隔线，内容 x964、宽 303；底部按钮固定 | 栏 [950,56,330,624]。A-01 / A-05：收入 [964,134,303,88]、路径 [964,232,303,164]、概况 [964,406,303,164]、底部按钮 y632 高 35、宽 147 / 148：全部一致。A-03：卡 134 / 238 / 340，按钮 y636 高 31、宽 97 ×3：一致。A-02：卡 134 / 238 / 451、警告 [973,330,285,104]、按钮 y636：参数卡 205（设计 206），警告 x 差 1 | 已修（A-02 有 1 px 误差） |
| R9c-05 样式 | 卡片圆角 9、#344C56；收入卡圆角 7、#496B66；按钮圆角 6、#3C535B、字 #D8E6E9；主按钮金色，禁用时暗金 #665139 / #81704F / 字 #C4B28E，禁用仍不可执行；节点圆角 6，正常 / 缺失 / 风险三色；标题 16 粗、卡题 14、数值粗 | 渐变底按两端颜色的中点平涂（Godot StyleBoxFlat 无渐变），见 26.3 | 已修（渐变近似） |
| R9c-06 地貌说明 | 未扩建显示“已购 8×8 · 64 格 · 外围为永久地貌”，扩建后显示“已购 {N} 格 · 外围为永久地貌”。11 px，底 #1B312B，透明度 86%，字 #EDF5DD；适配提示不再拼在这条里 | 左边 x78（地图左边 +14）；底边距 14（设计 12，共用地图覆盖层边距，未单独改）。A-05 时位于教程条上方 14 px，不重叠 | 已修（底边差 2 px） |
| R9c-07 A-05 教程 | 标题“新手教程”。正文“先建造风力发电机，再补齐供电路径。”，说明“打开入门教程，了解建造与供电步骤。”。按钮：跳过 64、查看入门教程 156，高 28。条带：金色左边 3 px #EFB864、顶部 1 px #52666D。没有 GUIDE，按钮打开真实的入门教程入口，没有恢复虚假的“开始操作引导”高亮承诺 | 教程条 [64,563,886,117]（设计 [64,564,886,116]） | 已修 |
| R9c-08 A-02 | 建造栏 230（1920 为 260）；卡片最小高 63、间距 7、圆角 7、内边距 9 / 7、图标 38；主地图不画坐标标尺，建造时也不画。热风险框按 R9d3 §2.3 保留，移到参数卡内部 | 建造栏 [64,56,230,624] / 1920 [72,64,260,972] | 已修 |
| R9c-09 文案与 ✓ | “100 H”改为设计原句（没有相邻散热设施… / 超温（高于 100 热量）…），不再出现内部单位 H；警告按词换行，“100”不再被拆开。✓ 绘制顺序：地貌 → 设备 / 预览 → 底座框 → ✓ → 标签 / 徽章。✓ 外径 16、环 1.5、勾 2；预览格的 ✓ 圆心在 (右 −10, 下 −10)；标签和徽章避开 ✓ +4。合法集合未改 | 截图中 ✓ 完整可见 | 已修 |
| R9c-10 REG-LIST | caption 沿用 R9b 的 `_terrain_text`：F01“开阔草甸 · 林丘环绕”，F02–F06 按 R9d3 §3，没有全局替换。卡片：圆角 10、1 px #35515C、底 #162831；图片裁到圆角顶部，高 154（1920 为 260）；文字区 60（1920 为 68），内边距 12 / 10；标题 14 粗；状态行 11 px 单行；按钮 74×29、12 px 粗、右距 12；网格间距 14。页头：分隔线 y144、页签 y161 高 37、返回按钮高 35 | 1280：卡 [90,214,379,216] / [90,444,…]，图 154，文字区 60，按钮 [382,384,74,29]，页签 y161 高 37：一致；返回按钮 y84（设计 86）。1920：行 y222 / 566，卡高 330，图 260，文字区 68：一致 | 已修（返回按钮差 2 px） |
| R9c-11 地貌 v3 | 未改美术。草纹、树丛、镜头构图的差异和 F02 / F03 / F04 / F06 的融合问题记录为 v3.1 待办，交设计，不当作字体或数据豁免 | — | 未修（交 v3.1） |

### 26.2 验证

- **全 suite `suite-r3r9c`：FINAL True，source_unchanged，head `a816c9b9`，22 个 job 全部 0 失败**。主要 job 的检查数：
  - ft07ui 20432、r3s4-shot 18995（501 s）、r3s1-shot 10587；
  - matrix 3381、matrix-shot 3559；
  - a1 1028、r3s5-zh 1017、help 660、r3s1 561、spec 461。
- **定向测试**（`targeted-r9c.out`）：22 个 runner 中 21 个 0 失败；ft09_b04 仍是 R9b 已记录的 3 个既有失败（外观画布 / 悬停 / 暂停徽章），没有新增。
- **全矩阵截图**（证据目录 `r9c/`）：A-01、A-05、A-02、A-03、REG-LIST，每页 1280 / 1920 × 100 / 125 / 150 × 昼 / 夜 共 12 种组合，合计 60 张，页面作业 1539 / 0。
  - 清单 `r9c/screenshots.csv` / `.json` 每张记录产品 SHA、页面、窗口、比例、主题、场景 / 存档身份（夹具、state、t、save_seq）、绝对路径和 sha256，与 runner 记录全部一致（0 不符）。
  - `.json` 另含每张图的外壳矩形 `rects`。
- **断言台账**（接 #71）：
  - #72 r3s1 R3S1d 按 R9d3 更新：百分比显示一次、在工具条左侧，主地图永不显示坐标条、建造时也不显示，导航选中色 #E5B16D；
  - #73 ft03ui T-10 坐标条预期改为 "never"（坐标条机制本身仍按 "always" 测）；
  - #74 ft10_layout_spec 建造栏改为 230 / 260；
  - #75 EXP-01–04 的地貌说明文案；
  - #76 R4 警告的左边距改为测量警告框的内边距；
  - #77 首玩 / 教程相关 runner 的教程文案；
  - #78 r3s1 每张截图记录外壳矩形，信息页另记 REG 卡矩形。
- 磁盘：开工时 377 GiB 可用。suite 的 runtime / home / scratch 已删除，剩余约 806 MB。

### 26.3 needs-design / needs-PM（未猜值）

1. **125 / 150 几何**：R9d3 只给 1280 / 1920 @100 的数值；作者 CSS 只能作为复核起点，因此按比例缩放，没有自行设计。实际表现：
   - 1280@125 / 150 时右栏出现滚动；
   - A-02@125 参数值换行（“24 电量 / 秒”）；
   - 1280@125 / 150 时工具条“场地总览”沿用原有的紧凑文案“全场”。

   需要 PM / 设计给出这两档的几何。
2. **B-CAMERA-FIT**（沿自 R9b）：A-05 在 1280@125 / 150 有教程条时主地图净区很小，需要设计返工教程条排版，或由用户变更 D7。
3. 渐变底（卡片、收入卡、按钮、主按钮）按中点平涂；如果要真渐变，需要设计确认能否接受贴图或着色器方案。
4. “确认放置（不可用）”“放下（不可用）”的写法未改，R9d3 只裁定了“升级”。
5. “设备详情…”仍留在标题行（设计写的是“可选”）。
6. 帮助页 H03 中的“100 H”未改，不在 A-02 范围内，请 PM 确认是否一并中文化。
7. 1–2 px 残差：
   - A-02 参数卡高 205（设计 206）；
   - 地貌说明底边距 14（设计 12）；
   - 时间块宽度随真实文字（192 vs 188）；
   - REG 返回按钮 y84（设计 86）。
8. R9c-11 地貌差异交 v3.1；v3 / G1 仍未经用户视觉批准；A3 需要由未参与实现的人复验。

### 26.4 R9e 补充证据：六标签地形图（2026-11-03，只补测试证据）

- 产品 SHA 仍是 R9c 的 `a816c9b9`。拍摄时工作树 HEAD 是 `e7812541`，产品路径（src / tests / content / assets / project.godot / export_presets.cfg）与 `a816c9b9` 无差异。本轮没有改产品或测试代码，以上结论不变。
- 命令：`/tmp/r3s1/shots.sh r9e-terrain --job=terrain`，即用现有的 `ui_r3_s1_runner.gd --job=terrain` 在窗口模式下运行，runner 未改。作业结果 3791 项检查、0 失败，共 153 张截图。
- 选取其中 12 张：TERRAIN-F01 / F05 / F06 × 1280×720 / 1920×1080 × UI 100% × 昼 / 夜，均为主地图。
  - 夹具：`terrain_world()`，六个场地全部启用，所以显示六个场地标签。逐张核对了标签条：当前场地显示全名，1280 下其他标签用短名。
  - 图片全部在本轮从 R9c 代码树重新渲染，没有使用 R9b 的图。
- 证据目录 `r3s1/r9c-terrain/`：
  - `shots/` 12 张截图；
  - `screenshots.csv` 记录页面、窗口、比例、主题、场景身份、路径和 sha256；
  - `manifest.json` 记录产品 SHA、HEAD、命令、runner 的 sha256、夹具和检查数；
  - 另有完整的 `terrain-records.json` / `terrain-checks.json` 和运行日志。
- 截图 sha256 与 runner 记录 0 不符。
- 地形作业不写 save_seq，场景身份按夹具和挂载标签记录；新建世界，没有读取既往存档。
- 状态：review，等 A3 补审这 12 张。

## 27. R9f（2026-11-03；R9c 审查候选包，macOS universal）

> **这是审查候选，不是最终发布。** 执行者没有自我验收。A3 最终验收（按 `a816c9b9`）和用户视觉审核都还没有做。本轮没有改产品代码，§26 的结论不变。

- **来源**：R9c 产品 SHA `a816c9b9d5541b61323c1d8a8cf785f5a42b7b8e`。由 `docs/formal-art/ui_layout_export.py` 先 `git archive` 再导出，流程与 R8 相同。经济、content、占地、存档相对 `c9dfde6b` 都没改。只在本地，没有 push / PR / merge。
- **导出**：EXPORT PASS；universal（x86_64 + arm64）；ad-hoc 签名，`codesign -v` 通过；未公证。
  - ZIP 329,841,726 B，sha256 `4792d0e7c9573137481a9f22307d3a6c38d06036e6d26847f8daee58430657c6`；
  - 可执行文件 `bec6d0dadad56e4ce409c10f651e0d85762c2e5ee51bdbd7667e61dc81516ff7`；
  - PCK 275,523,544 B，`245091fed59154484bc4b88c8c9b5607ff209a77cb311527f9b826cc1b619330`。
  - 包体比 R8 大，因为同时带了地貌 v3 和保留作历史的 v2。
- **启动冒烟**：exit 0（world-1 / 2）。release 目录副本再冒烟一次 exit 0，没有 ERROR，可执行文件和 PCK 的哈希与导出一致。
- **m1_package_probe**（打包 pck，真实窗口）：
  - 1280×720 **23/0**；
  - 1920×1080 **23/0**（加 `--resolution 1920x1080` 运行，用 probe 自己的截图实测为 1920×1080）。
- **打包首次玩家走查**（驱动取自 `a816c9b9`）：昼 **49/0**、夜 **49/0**，0 个 ERROR。走查包含保存、退出、重开。
- **演示档**：由 `a816c9b9` 的 `firstrun_demo_save.gd` 生成，8 台设备，sha256 `0081e1ee…280b`。打包 app 读入后继续写档（第 4–6 代，设备都在），没有 ERROR。
- **本轮未做**：性能、旧档迁移、全 UI 截图清单。最近一次是 R8，已写进包内的 README / KNOWN-ISSUES。
- **候选包** `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-03_ui_r9c_candidate/`：
  - 内容：app、ZIP、demo-save（含 README）、README、KNOWN-ISSUES、SHA256SUMS；
  - SHA256SUMS 共 7 项，`shasum -c` 全部 OK。
- **证据**：`r3-r9f-export/`。
  - 包括 export-result.json、r9f-summary.json、smoke、probe、probe-1920、walk-day / walk-night、demo、release-smoke 和 release-SHA256SUMS.txt。
  - 隔离用的 home（编辑器缓存）可以再生，已删除。构建目录 `builds/formal-f1/a816c9b9/` 不入库。
- **未闭合**：见包内 KNOWN-ISSUES，即 §26.3 的全部条目，加上 A3、用户审核、v3.1、包体与离线补算性能、ft09_b04 的 3 个既有失败，以及英文 / Windows / 公证。

## 28. R9g（2026-11-03；按 A3a-R9c 与 R9d4 修 UI 差异：部分完成）

> 状态：review，执行者没有自我验收。**本轮只完成了部分范围。** R9d4 的 1280@125/150 同屏重排（§1）、EXP 模态重做（§5）和全局字号角色表（§4 字体表）没有实现，见 28.3，A3 不能据此判 P1-01 / P2-03 通过。COVER-1920 为 needs-user。**A3 最终验收必须锁定 R9g 产品 SHA `0d95d100391151f409a264049902e9369f72d50b`**，R9c / A3a 的结论不能沿用。R9f 包是 R9c 的包，R9g 需要另外出新包（本轮未出）。

- 分支 `feature/ui-design-pack-r9`。提交链：
  - `4270cc1f`：WIP 1；
  - `13a5320e`：WIP 2（已 amend，移出误加的 21 个 `.uid`）；
  - `8ae3414c`：WIP 3；
  - `0d95d100`：A-11 高缩放横条修正，**为最终产品 SHA**；
  - 之后只有测试和证据提交。
  - 只在本地，没有 push / PR / merge。
- 契约：`git diff c9dfde6b..0d95d100 -- content src/formal/model src/formal/save src/formal/session project.godot export_presets.cfg` 为 0 个文件。经济、content、占地、存档、地貌 v3、G1 美术都没改。
- 依据：任务 `tasks/UI-IMPL-R3-R9g-A3-FIX.md`；`a3a-partial-r9c.md`（74/74 FAIL）；`a3a-terrain-r9c.md`（12/12 FAIL）；R9d3；**R9d4 `r9-design-a3-response.md`**（开工时还没有，08:38 交付后改按其定值）。

### 28.1 已完成

1. **P2-01 渐变与按钮 token（R9d4 §4）**：新增 `src/formal/ui/grad_box.gd`（StyleBox：圆角、连续顶→底或任意方向渐变、单边线、外侧焦点环、叠加层），不再中点平涂。
   - 已按 token 实现：surface.card、surface.income（局部 (0,0.32)→(1,0.68) 斜向）、income-error、button.normal / primary、shell.top、shell.aside、surface.guide（水平）、caption.scrim（顶 #0A1A1B00 → 底 D9，带高 48/56/64）。
   - 按钮状态：hover 白 6% 加边框 #A1B9BC（主按钮 #FFD99A）；pressed 黑 10%；focus 外侧 2 px #F4D99F；普通按钮禁用 #18262C / #36484E / #81979D；主按钮禁用为暗金。
   - 路径节点名称 12/600。
2. **P2-02 建造栏与详情入口（R9d3 §4.1 / §1.3）**：
   - A-02：首卡 [73,145,212,63]（定值 y144）；结束建造 [73,633,212,35]；内边距 9/12；筛选行 28 高、间距 5；不显示滚动条。
   - A-03：“设备详情…”移到参数卡标题行右端；参数卡仍 [964,238,303,94]。
3. **P1-03 LAY-01（R9d §1、R9d4 §3）**：
   - 行框：预测 28 / 26×4 / 24（卡高回到 160），采购 28 / 24×6 / 24（200）。
   - 金额用金币图标加数字，图标 16/18/20、与数字间距 4，不再写“金币”。
   - 左下改为一个块：页签 32、列表、固定“详情 / 载入 / 删除”行 32，合计 128/224，三按钮等宽、行内边距 8。“详情”打开完整差额或所选图纸。
   - 文案：“草稿供电路径”；节点“齐全 / 缺少 / 风险”；草稿卡“可规划 / 未解锁”；图例“✓ 可规划；应用时核对资金、科技与土地。”；无选择时“先选建筑，查看可规划位置。”。
   - ✓ 按 Q = 格 ∩ V.inset(2) 规则排布：放不下完整圆的狭缝格不画半圈，合法集合不变。
4. **P2-05 代号中文化（R9d4 §7）**：
   - 差额 / 确认 / 回执行改为“出售 · 设备编号 N · 散热风扇 · 等级 0 · 位置 D3 r0 · 出售回收 X 金币”；
   - “采购支出 / 出售回收 / 净支出·净收入”；
   - 储能行为“库存 N 千分之一电量”（保留整数精度）；
   - 草稿提示用中文设备名；未知种类写“未知设备类型（kind）”。
5. **P2-04 A-11 / STATE-BANKRUPT（R9d4 §6，100%）**：
   - 右栏三卡：风险 88、状态 202（标题 28，4 行各 36，“发电设备状态”），新一轮 112。
   - 结束横条：高 60，#483A22，下边线 1 px #A68B57，标题“本轮已结束”。重开按钮为 132×32 普通深色按钮，距地图列左边 404。
   - 125/150 时横条文字在按钮左侧换行，按钮 160×36。
6. **REG-LIST**：
   - 启用费用金币图标加数字；
   - 1920 下卡标题 16、页标题 26；
   - caption 字重 400 加 scrim 渐变；
   - 返回按钮 y86（定值 86，R9c 为 84）。
7. **地形 T-P2-01**：F05/F06 在 1280 的初始视图总是显示“适配初始地块 · {实际百分比}%”（75% 已能容纳时也显示，adapted 仍为 false，不伪造更小值）。1920 和其他场地不显示。

### 28.2 验证

- **完整 suite `suite-r3r9g2`：FINAL True，source_unchanged，head `0d95d100`，22 个 job 全部 0 失败。** 主要 job 的检查数：
  - ft07ui 20432、r3s4-shot 19175、r3s1-shot 10587；
  - matrix 3381、matrix-shot 3559；
  - a1 1028、r3s5-zh 1017、r3s1 561。
- **首次 suite 失败记录**：第一次 suite `suite-r3r9g`（head `8ae3414c`）为 FINAL False。r3s1-shot 有 12 项失败：A-11 / STATE-BANKRUPT 在 1280@150 时横条把窗口撑到 1418 宽。`0d95d100` 修复后重跑通过。失败记录保留在 `suite-r3r9g-failed/`（已删可再生的 runtime / home / scratch）。
- **定向测试**（`8ae3414c`）：22 个 runner 中 21 个 0 失败。ft09_b04 在 `0d95d100` 上重跑仍是 3 个既有失败。
- **截图**（`r3s1/r9g/`，产品 `0d95d100`）：
  - 页面作业 4623/0；12 个页面 ID × 1280/1920 × 100/125/150 × 昼 / 夜，共 144 张，包含 A3a 的 74 个变体；
  - 地形作业 3791/0，选取 TERRAIN-F01/F05/F06 六标签 12 张；
  - 清单 `r9g/screenshots.csv/.json` 与 `r9g/terrain/screenshots.csv`、`manifest.json`：每张记录产品 SHA、页面、窗口、比例、主题、场景身份、路径和 sha256，0 不符；页面图另含外壳矩形。
- **测试改动**：均为按 R9d3/R9d4 定值更新预期，包括：
  - 草稿“可规划”；
  - 金额去掉“金币”字样；
  - R9d4 §7 的中文行；
  - 左下固定行；
  - 地形 F05/F06 1280 标签预期——这一项在产品 SHA 之后单独提交，只改测试。
- **磁盘**：开工时 400 GiB 可用；suite 的 runtime / home / scratch 已删除。

### 28.3 未完成 / 待决（未猜值）

1. **P1-01 1280@125/150 同屏（R9d4 §1）——未实现。**
   - 内容：外壳（顶栏 56 / 导航 64 / 状态栏 32 / 工具条按钮 36）、右栏 336/344 与卡位 128/266/452 等、A-02 左栏 240/248、教程双列、土地说明移入工具条第二行、参数改纵向三行加风险摘要、A-11 高缩放卡位。
   - 依赖：需要先实现 §4 字号角色表（正文 16/18，不再整体乘 1.25/1.5）。这会改动全部高缩放布局和 22 个 job 的断言，本轮未能在可验证的前提下完成。
   - 现状：125/150 截图仍有右栏滚动、地图下移裁切等问题，**不能判通过**。
2. **P2-03 EXP 模态（R9d4 §5）——未实现。** 六组合尺寸、大场景生产地貌预览、双列表格、主次按钮仍是旧版 820×440 加逻辑格图。
3. **§4 全局字号角色表、600 字重字体族核查——未做。** 渐变 token 已完成；600 face 的来源确认为 needs-PM。
4. **COVER-1920（R9d4 §2）——needs-user，经 PM 提交。** F01 在 1920@100 的地图净区 V 为 1478×920（A-01）/ 1218×920（A-02），生产画布 T 为 1440×864，地形作业实测露底 30,514 px。其他场地和 125/150 为 0。没有用纯色、拉伸或改 75% 冒充修复。
5. **其他**：
   - A-01 通知不遮地图（R9d4 §1.3）——未做。
   - A-02 列表说明文字——R9d3/R9d4 只给了位置，没有给文案（needs-design）。
   - 风险事实行“发电机 #1 … #2”仍有编号符号（由共享原因文本生成）。
   - 旋转“r0”的角度换算为 needs-PM（R9d4 §7）。
   - A-11 的寿命耗尽 / 已救助分支、EXP 双条件不足仍缺 fixture。
6. 地貌 v3.1、G1 / 地貌的用户视觉批准仍未取得；R9g 的新包和 A3 复验另行安排。

## 29. R9g-2（2026-11-03；高缩放同屏、EXP 模态、字号角色、通知位置）

> 状态：review，执行者没有自我验收。**A3 最终验收必须锁定 R9g-2 产品 SHA `eefe8de3a53a08d3ef5720c0f93b6ceef2f095e6`**，R9c / R9g / A3a 的结论不能沿用。COVER-1920 为 needs-user，地貌 v3 / G1 的用户视觉批准都还没有取得。

- 分支 `feature/ui-design-pack-r9`。提交链：
  - `2d5d3e6b` / `8a5971da` / `3d3ee417`：WIP；
  - `90f4a943`：通知停靠（作废）；
  - `e0dbfbc1`：通知改为未读点；
  - `eefe8de3`：建造卡高度修正，**为最终产品 SHA**；
  - 之后只有证据提交。
  - 只在本地，没有 push / PR / merge。
- 契约：`git diff c9dfde6b..eefe8de3 -- content src/formal/model src/formal/save src/formal/session project.godot export_presets.cfg` 为 0 个文件。经济、content、占地、存档、地貌 v3、G1 美术都没改。
- 依据：任务 `tasks/UI-IMPL-R3-R9g-2-HIGHZOOM-EXP-FONT.md`；R9d4 §1 / §4 / §5；A3a 部分验收与地形报告；本报告 §28.3。

### 29.1 实现

1. **§4 字号角色（R9g2-01）**：
   - 主窗口改用字号缩放 100 / 125 / 150% → 1、8/7、9/7，正文为 14 / 16 / 18，不再整体乘 1.25 / 1.5。
   - LAY-01 草稿按 R9d §1 的分档表，仍用原始百分比。
   - 高缩放按角色定值：页标题 22 / 24，卡标题 18 / 20，关键数值 18 / 20，次要文字 14 / 16，路径名称 18 / 20、状态 14 / 16，按钮 16 / 18。
   - **600 字重：needs-PM。** 包内没有 600 中文字体。Godot 的 SystemFont 在 macOS 上对 PingFang 只能解析出 Regular（探针记录：请求 600 返回 PingFang HK Regular）；Heiti SC Medium 缺字、字距混杂；按字面加载约 78 MB 的系统 PingFang.ttc 会卡住。因此去掉了原来的伪粗体（`variation_embolden`），600 角色暂用常规字重（合法回退），层级靠字号和颜色区分。需要 PM 确定字体来源（含 Windows）。
   - **1920 字号**：R9d4 要求 1920 正文 16 / 18 / 20，未实现。R9d3 规定 1920 的控件不放大，所以需要按角色单独设字号，现在 1920 仍按 14 / 16 / 18。
2. **P1-01 1280@125/150（R9g2-02，R9d4 §1）**：`LayoutSpec.HZ_NARROW` 加上各组件的高缩放模式。
   - 外壳：顶栏 56、导航 64、状态栏 32、右栏 336 / 344、建造栏 240 / 248；工具条按钮 30 / 72 / 30 / 58 × 36。
   - 顶栏块：时间 220 / 244、金币 104 / 120、研究点 128 / 144，各高 40。
   - 土地说明移到工具条第二行（高 20；建造态也是）。
   - 实测（与 R9d4 定值一致）：
     - 右栏内容 x954 / w316（125），x946 / w324（150）；
     - A-01 / A-05：卡位 128 / 266 / 452，高 128 / 176 / 184；底部按钮 y644 / h36；
     - A-02：卡位 128 / 222 / 456，参数含风险时 224（150 为 225），风险摘要框 80（首句 + “查看风险详情”，展开后显示全文）；
     - A-03：卡位 128 / 222 / 376，参数 144，按纵向三行排；
     - A-11：卡位 128 / 250 / 444，高 112 / 184 / 184；
     - A-05：教程条 [64,572,880 / 872,116]，分两列（主按钮 168 × 36，跳过 72 × 36）；
     - 建造栏：首卡 y154 / 159、卡高 80 / 88、结束按钮高 40。
   - 残差：
     - A-11 横条 66 / 74（定值 60）——高缩放时说明文字的行高；
     - 时间块 x190 / 193（定值 188）——品牌区内边距。
3. **P2-03 EXP（R9g2-03，R9d4 §5）**：
   - 六种组合的模态尺寸与定值一致：1280 为 [120,80,1040,560]、[80,40,1120,640]、[40,24,1200,672]；1920 为 [340,180,1240,720]、[280,140,1360,800]、[220,100,1480,880]。
   - 预览：本场真实生产地貌加设备和已购状态，整张画布等比缩放，土地包为 2 px 金色轮廓、填充 alpha 0.08；尺寸 484 × 291 至 704 × 423；相对偏移 (24, 88 / 96 / 104)。
   - 右列：状态摘要、两行金额、四行表格（行间 1 px #344D58）、说明。
   - 按钮：
     - 科技锁定：返回 + 金色“前往研究”，没有第三个按钮；
     - 可购买：取消 + 金色“确认购买 · 金币图标 + 价格”；
     - 资金不足：返回 + 暗金禁用的确认购买；
     - 科技和资金同时不足：返回 + 普通“前往研究” + 禁用确认。
   - 去掉了“（不可用）”后缀。FT-03 的五项内容都可见，同时保留为 `items` 数据。
   - 模态阴影没有画（needs-PM）。
4. **A-01 通知（R9g2-04，R9d4 §1.3）**：
   - 先试过把通知停靠在工具条与地图之间（`90f4a943`）。打包走查暴露问题：两条通知加上建造栏时，地图只剩 656 × 376，初始地块和 E1 都看不到，违反 R9d §5，因此作废。
   - 最终方案（`e0dbfbc1`）：地图上不再弹通知卡片；顶栏“通知”入口显示金色未读点，提示里有待读文字；数据、通知历史、“离线结果”入口都不变；打开“通知历史”视为已读（相当于原来的“知道了”）。
   - SYS-PROGRESS-DONE 原效果图里的卡片是否由此作废，请设计确认。
5. **状态栏**：1280@150 的长提示会把 32 px 状态栏撑高，改为单行次要字号，完整文字在悬停提示和历史里。
6. **COVER-1920（needs-user，只测量）**：`r9g2/terrain/manifest.json` 的 `cover_1920_vte` 记录了每个场地 × 窗口 × 比例的 V / T / E。只有 F01 1920@100 露底：V 1478 × 803（地形作业，含教程条），生产画布 T 1440 × 864，露底 30,514 px。其他组合为 0。没有纯色填充、拉伸或改 75%。

### 29.2 验证

- **完整 suite `suite-r3r9g2f`：FINAL True，source_unchanged，head `eefe8de3`，22 个 job 全部 0 失败。** 主要 job 的检查数：
  - ft07ui 20457、r3s4-shot 19175、r3s1-shot 10587；
  - matrix 3381、matrix-shot 3559；
  - a1 1025、r3s5-zh 1017、help 660、r3s1 567、spec 461。
- **之前的失败运行**（均保留记录，只提交 integrity / exit / stdout）：
  - `suite-r3r9g2b-failed`：EXP-03 / FLOW-CANCEL-REPAIR 在 1280@150 状态栏被撑高；
  - `suite-r3r9g2c`：在 `90f4a943` 上通过，但该 SHA 因停靠通知作废；
  - `suite-r3r9g2d-failed`：SYS-PROGRESS-DONE 的旧预期；
  - `suite-r3r9g2e`：在 `041651bb` 上通过，但其后发现建造卡高度问题（221 / 251 px），已在 `eefe8de3` 修正，并在截图作业里新增卡高检查。
- **定向测试**：22 个 runner 中 21 个 0 失败；ft09_b04 仍是 3 个既有失败。
- **截图**（`r3s1/r9g2/`，产品 `eefe8de3`）：
  - 页面作业 4627/0；12 个 A3a 页面 × 1280/1920 × 100/125/150 × 昼 / 夜，共 144 张（含 74 个变体）；
  - 地形作业 3795/0，六标签 12 张；
  - 清单 sha 0 不符，页面图含外壳矩形。
  - 中途有一次地形作业被 macOS 输入法错误中断，只拍了 34 张；已整次重跑，没有使用中断那次的结果。
- **测试改动**：按 R9d4 更新预期，包括：
  - 字号缩放；
  - 高缩放外壳和 D6；
  - EXP 的 `items` 和状态按钮；
  - 通知未读点（ft06_k4f / a1 / t1b / h / r3s1）；
  - 走查改为点击地图内可见的 E1 格；
  - 截图作业新增 `--scales / --wins / --themes` 筛选。

### 29.3 审查候选包

- `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-03_ui_r9g2_candidate/`：app、ZIP、demo-save、README、KNOWN-ISSUES、SHA256SUMS（7/7 OK）。
- 由 `eefe8de3` 先 `git archive` 再导出：
  - universal，ad-hoc 签名（codesign -v 通过），未公证；
  - ZIP 329,870,309 B，sha256 `3e41c4839d1bc83d182139b53dec58f880b86fa8e02153b58195456603a8a274`；
  - 可执行文件 `c671c7a9096cbbdd1050694a950acf99ebb049de1a80d7746c542a6ffb974eb3`；
  - PCK 275,552,628 B，`f6e24bc00b37886088992de469595610f205fa731687faab75fcae552c0590e1`；
  - 演示档 `e7476079…d7ad57`。
- 检查结果：
  - 冒烟 exit 0；
  - m1_package_probe：1280 为 23/0，1920 为 23/0（截图实测 1920 × 1080 / 1280 × 720）；
  - 打包走查：昼 49/0、夜 49/0，0 个 ERROR；
  - 演示档能读入；release 副本冒烟 exit 0，哈希一致。
- 证据在 `r3-r9g2-export/`。作废 SHA 的导出保留在 `r3-r9g2-export-superseded*`；作废的包已移出 release 目录。

### 29.4 未闭合

1. COVER-1920（needs-user）。
2. 600 字体来源（needs-PM）。
3. 1920 字号角色。
4. SYS-PROGRESS-DONE 通知卡片是否作废，请设计确认。
5. EXP 阴影。
6. A-11 横条 66 / 74。
7. A-02 列表说明文案、旋转角度。
8. A3 最终复验、地貌 v3.1、地貌和 G1 的用户视觉批准。
9. 离线补算性能、ft09_b04 的 3 个既有失败、Windows / 英文 / 公证。


## 30. R9g-3（2026-11-03；COVER-1920 限定适配视口）

> 执行交付 review，非自我验收；独立审查/最终视觉验收未做。最终产品 SHA **b368754f3ec7583b22db98df567f1c6ff5b12ddb**，分支 feature/ui-design-pack-r9。执行者 Codex / GPT-6 fallback（用户指定接替 Claude Opus 5.5 429 冷却），会话入口 term_566c9813；工具未提供独立 session UUID。无 push / PR / merge。

### 30.1 WIP 审查与修正

- 保留 a5c21b78：实际 V/T/E 求共同可行平移，按整数百分比搜索最小支持缩放的方法继续使用；不纯色、不拉伸、不改地貌像素。
- 源码定位（固定b368754f3）：`src/formal/ui/field_view.gd:1055` 允许集合，`:1111` 求共同平移，`:1134` 最小缩放搜索，`:1218` 手动平移清标签。
- 907af9959：原 WIP 对所有主地图启用 COVER，超过已测批准集合。现在 `cover_fit_allowed()` 仅允许 F01 / 1920×1080 / UI100，其他组合保持原规则（含 F05/F06 原适配初始地块例外）。手动平移/定位/跟随造成的移动清除自动标签；缩放原逻辑也清除标签，显示真实百分比。600 字重保持原合法 fallback。
- fc643e631 / dbb1bc8f9 / b368754f3 为测试修正：A1、FT03 原始75%断言增加明确批准分支，其他组合继续原 D7；增加更低支持百分比不足以覆盖的断言、F01/F02 手动平移/缩放清标签、真实值显示和复位恢复测试。
- 相对 eefe8de3 仅 formal_main.gd、ui/field_view.gd 和三个测试文件变化。`git diff c9dfde6b..b368754f3 -- content src/formal/model src/formal/save src/formal/session project.godot export_presets.cfg` **0 文件**；经济、content、占地、存档不改。

### 30.2 实测与验证

证据根（绝对路径）：
`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/`

- `r3s1/suite-r3r9g3d/final-integrity.json`：**FINAL True，22 jobs / 0 failures，source_unchanged=true，head=b368754f3**。主要检查：A1 1026/0、FT03 206/0、R3功能567/0、第一组截图10603/0、第二组截图19175/0、中文1017/0。
- 定向 `r3s1/r9g3/`：target-camera 567/0，target-a1 1026/0，target-art 337/0；target-b04 214/3，仍为原三项失败，不关闭。
- pages：4975/0，13页×两窗口×三比例×昼夜=**156图**（增加A-INCOME-PENDING，原12页全保留）。terrain：3975/0，**153图**含六场地/布局矩阵、购买阶段及区域总览。
- `review-156-plus-12.json`：156页面图 + 12张1280@100昼夜六标签图。`cover-comparison-24.json`：F01/F02 × 两窗口 × 三比例 × 昼夜24图。两清单引用相同原图，不伪造独立运行。总309张专用图SHA256重核，**0 mismatch**。
- 每图包含固定产品SHA、page/tag、窗口、UI比例、主题、fixture/存档时点、绝对路径与哈希；地形比较还含实际地图百分比、V/T/E/I、初始/全场/最大平移测量。原始records与结果保留在各job下。
- 获批 F01 1920@100：六标签/教程场景 **79%**，V=[0,0,1478,803]，T=[-11,-47,1500,896]，E=[289,169.416,600,455.584]，I=[289,177,600,448]；覆盖V.grow(2)，E在安全区，露底0。所有更低支持百分比尺寸不足断言通过。无教程条A1/A-01/A-03为 **81%**（不同净视口），不是写死产品百分比。
- F01其余窗口/比例和F02全部对照仍75%，地形初始露底0；F05/F06继续原批准规则。手动平移/缩放、复位检查通过；每次复位依据实际净区重新计算。
- 执行者目视抽查：最终SHA A-03 1920@100 night、TERRAIN-F01 1920@100 day、TERRAIN-F02 1920@100 night；先前907af9959的A-01仅中途诊断。没有冒充全量视觉审查或与效果图完全一致。

**明确 blocked 的组合（不能被 suite PASS 掩盖）**：

F01/1280×720/UI100、UI150 的教程场景，day/night，初始及复位均为B-CAMERA-FIT。UI100 V=886×455，UI150 V=872×454；E高439.2，安全需求455.2，E顶y=3.799995。完整E可见、露底0，但未满足8px安全边距。原R9g-2已存在同四个昼夜组合；本轮新增复位记录后共8条，详见 `blocked-combinations.json`。本轮不改它们75%，不签该组合通过；后续布局处理。全场/最大pan记录也保留，不宣称全场无灰边。

历史失败/环境诊断：

- suite-r3r9g3：系统证书沙箱访问错误，导入错误门禁FINAL False；不当产品失败。
- suite-r3r9g3b：A1两条旧75%预期、FT03一条旧75%/居中预期失败，显式中止；快照907af9959，不使用运行结束HEAD代替。
- suite-r3r9g3c：FT03旧预期仍失败，显式中止；快照dbb1bc8f9，不计完成。两轮final-integrity注明aborted，未完成source_unchanged核验。
- 初次1920 probe/昼夜walk虽然检查数为23/49且failures=0，但从工作树cwd读到旧GDExtension缓存，各42行ERROR；移入 `diagnostic-stale-cache/`，不采纳为干净包验证。改为导出目录cwd、同一PCK、独立存档重跑，原日志不删除。

### 30.3 候选包

`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-03_ui_r9g3_candidate/`

从固定b368754f3 git archive导出，macOS universal，ad-hoc签名验证通过，未公证。app + ZIP + demo-save + README + KNOWN-ISSUES + SHA256SUMS.txt；7/7哈希匹配。demo-save复制R9g-2同字节八设备演示档（e7476079…d7ad57），release独立副本冒烟使用该档并成功。

ZIP：329872701字节，SHA256 `11135ff2862d3779559a4fa98c6364d493b1e366f74cbe339e66b07eca42eda5`。
PCK：275554708字节，SHA256 `959aba1c7a5005fa795faf36d25c51949f16ea56bb85b13d245dbbfdb14ac3fb`。
二进制SHA256 `f38925526f9ef42d7e724b33fada7bbc3c90a6d6bf775e2678d408c79b0787a8`。

导出/冒烟/probe证据：`r3-r9g3-export/`；额外probe/walk/release-smoke证据：`r3s1/r9g3/`。最终干净验证：导出冒烟exit0；probe1280 23/0，probe1920 23/0（实图1920×1080）；昼/夜walk各49/0，重跑日志均0 ERROR；release副本冒烟exit0、0 ERROR；codesign验证exit0。walk使用合成输入、披露的科研时间加速，不等于真人首次玩家验收。

### 30.4 未关闭与交接

600 Regular fallback按用户决定记P2，发布前须可商用CJK 400/600 face及双OS重验。A3遗留1920字号、EXP、LAY、REG、金额图标、A-11、A-02等交R9g-4；本轮不关闭。UI125/150新露边不得自动扩COVER。地貌/G1用户视觉批准、性能、Windows、英文、真人首玩、公证均未取得。独立验收须重新锁后续最终SHA。

工作树既有大量证据删除/未跟踪文件未清理、不纳入本轮。执行者交review，不自行验收；没有push/PR/merge。R9g-4等待本任务done，后续由统筹/独立审查接续。

本轮PNG与release二进制为保留的本地交付产物；Git证据提交包含报告、manifest/哈希、原始测试结果、命令和日志，未把生成runtime/home/scratch纳入提交。


## 31. R9g-4（2026-11-03 任务；A3a R9g-2 已定值剩余修正）

> **执行交付 review，非自我验收。** 固定产品 SHA **8a55224317a16254942b328dba9b38382a94f29a**，分支 feature/ui-design-pack-r9。实际执行者 Codex / GPT-6 fallback，本会话唯一主要执行者；用户分派文字中的“Claude”不是实际模型身份。无子代理或独立审查参与；会话入口沿用 term_566c9813，独立 session UUID 不可得。交付记录时间 UTC `2026-11-03T16:20:20.259883+00:00`。

已先核实 `docs/verification/UI-IMPL-R3-R9g-3.done`，读取 R9g-4 任务、A3a R9g-2 的 G2 差异表、§29.4、R9d4 定值与 COVER/600 用户决定。基线产品 b368754f3，文档 head efedfa03d；本轮产品提交5b8c11726及31c99978c，8a5522431为精确文案测试修正，保留所有既有提交。未改经济/content/占地/存档；无 push/PR/merge。

### 31.1 实现与作用域

| 差异 | 实现及固定源码定位 | 执行验证 |
|---|---|---|
| G2-LAYOUT | formal_main.gd:647、:1789；时间块UI100宽188、高缩放x188及宽220/244。概况固定底区4+4+36+8，保留分隔线；教程按钮36。selection_panel.gd:850移除空操作行占位，真实操作保留 | 高缩放概况卡452–636、动作644–680；建造路径456–632完整可见；真实矩形在g2-measurements |
| G2-FONT-1920 | overview_panel.gd:392、selection_panel.gd:set_ui_scale、information_shell.gd:_skin、expansion_dialog.gd:_skin；宽屏正文/数据16/18/20，卡标题对应角色。LAY用独立紧凑角色 | 两窗口三比例昼夜截图；字体值记录。600仍为合法Regular fallback，未换字体 |
| G2-BUILD | build_menu.gd:632固定标题/筛选/列表/说明/退出位置；列表独立滚动，分类外当前建造提示仍保留 | 1280首卡y144/152/152；说明y608/604/604；退出633h35或636h40；高缩放完整路径卡 |
| G2-END | formal_main.gd:745及overview_panel.gd；横条60，重开mapLeft+404，低缩放132×32、高缩放160×36；宽屏aside内距13及专用卡高 | UI100状态卡202；高缩放112/184/184；1920为104/112/120、224/232/240、128/144/160 |
| G2-EXP-* | expansion_dialog.gd:361、:371；整个真实生产预览使用同一等比变换，消除整数格取整余量；研究主按钮240/264/288；双不足状态仍研究次要/购买禁用。grad_box.gd:76绘制原生阴影(0,24)、70、黑60% | 预览投影包围预览框断言；因高度向上取整，以等比覆盖裁掉左右各不足1px的外围，未非等比拉伸/改地貌像素；金色轮廓保持屏幕2px；EXP01/02/04实图 |
| G2-MONEY-ICON | 新money_label.gd用于EXP概要、LAY当前价格及确认金额。保留原文本及数据值，RichTextLabel直接使用正式金币Texture，无资源路径猜测、不重算金额 | 图标+原数值；原始文本契约检查；包内资源probe/走查 |
| G2-REG-STYLE / G2-LAY02-STYLE | information_shell.gd、layout_dialog.gd调用R3.primary渐变；confirm_dialog.gd使用surface.modal渐变和按钮状态token | 关键截图保留正常/禁用/次要动作，未改行为 |
| G2-LAY-ROWS/FOOTER | supply_path.gd名称/状态各26；layout_dialog.gd:803独立字号及紧行框、预测/采购卡内padding2。页签根据实际字体高度留出32行框，列表64/160，操作行32 | 三卡152/160/200；1280 tabs484/ops580/footer620–708；1920 tabs748/ops940/footer980–1068；均留底12 |
| G2-LAY02-COPY | layout_dialog.gd:1500将风险句#编号显示为设备编号；报价来源、冻结时点、金额精度不变 | LAY02截图；r0仍needs-PM，未猜为角度 |

### 31.2 最终验证与截图

证据绝对根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g4`；完整 suite：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g4c`。

- 完整suite **FINAL True，22 jobs，0 failures，source_unchanged=true**，source manifest固定最终SHA；a1 1026/0；art 337/0；ft03ui 206/0；ft07ui 20432/0；r3s1 567/0；r3s1-shot 10815/0；r3s4-shot 19283/0；r3s5-zh 1017/0。
- 隔离导入有两条既有formal_main.tscn缺省场景提示，门禁按known_import分类；运行job无未解释ERROR或脚本错误。
- targeted：target-camera 567/0；target-a1 1026/0；target-art 337/0；target-b04 214/3。B04的3项为既有失败，不关闭、不藏入完整suite结论。
- pages **5295/0，156图**；terrain **3975/0，153图**。所有309张专用图哈希重核0 mismatch。
- `review-156-plus-12.json` = 13页面×两窗口×三比例×昼夜156 + 六场地1280@100昼夜12；`cover-comparison-24.json`保留F01/F02对照。清单引用同一真实原图，不冒充另一次运行。
- `key-differences.json`及`key-differences.html`提供15组关键差异，关联R9g-2原图和本轮最终原图/哈希。`g2-measurements.json`保存实际控件矩形、字体、EXP预览/研究按钮、LAY逐行框及V/T/E。
- `fixed-source.json`另将runtime输入逐文件对照固定Git blob：0 mismatch；28个既有未跟踪输入均为UID文件，逐项披露，不冒称来自Git archive。最终导出使用Git archive，不依赖这些本地UID。
- `executor-visual-check.json`记录执行者实际看过的8张最终版本抽查图及范围、哈希：A1建造、A-01、A-05、A-11、EXP01、REG、LAY01/02；不是156图逐图验收或独立审查。
- 原始PNG、runner记录、fixture/world_t/save_seq、argv、日志及SHA均保留。此为执行验证，不替代全量独立A3评分或用户视觉验收。
- `integrity.json`及`fixed-source.json`：相对c9dfde6b及本轮基线b368754f3的content、src/formal/model、save、session、project.godot、export_presets.cfg **0契约diff**。未修改field_view COVER策略、地貌资源或字体文件。

### 31.3 灰带与未授权项

A-01/A-03宽屏UI125/150共8个昼夜实测，完整V/T/E、覆盖和平移内容区间见 `gray-band-vte.json`。UI125：V1438×898，T1440×864，约48,892px²露底；UI150：V1397×874，T1440×864，约13,970px²露底。均维持75%，自动标签为空。这里只提交测量，**不扩COVER、不纯色填边、不拉伸**。UI100仍沿用R9g-3获批范围及实际79/81%计算。

本轮terrain仍检测的安全边距记录共8条：TERRAIN-F01-1280x720-100-day main、TERRAIN-F01-1280x720-100-day reset、TERRAIN-F01-1280x720-100-night main、TERRAIN-F01-1280x720-100-night reset、TERRAIN-F01-1280x720-150-day main、TERRAIN-F01-1280x720-150-day reset、TERRAIN-F01-1280x720-150-night main、TERRAIN-F01-1280x720-150-night reset。详见`blocked-combinations.json`；保留blocked，不因suite通过签该组合PASS。与R9g-3对照仅描述实际记录，不将未复验视角当通过。

600 fallback保留P2；LAY r0旋转语义needs-PM。地貌/G1最终视觉批准、独立A3、离线补算性能、Windows、英文、真人首玩和公证仍未完成。

### 31.4 候选包与交接

`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-03_ui_r9g4_candidate/`

从固定8a55224317a16254942b328dba9b38382a94f29a git archive导出；macOS universal、ad-hoc签名，未公证。app、ZIP、同字节demo-save、README、KNOWN-ISSUES、SHA256SUMS齐全。ZIP SHA256 `db930746c20513cc61b128de0f175bfc455b8fbe6a1bfb22f4731cf1a3da68ec`；PCK SHA256 `eb63816bd64c16aba56bd15751c122859fa86d48b475b1e631ebdb04be08bf8f`。7/7交付哈希匹配，codesign验证exit0。

导出冒烟exit0、1280及1920 probe各23/0、昼夜walkthrough各49/0，最终probe/walk日志无ERROR。release demo副本冒烟exit0/无ERROR。walk使用合成输入和披露的科研时钟加速，不等同真人首次玩家验收。包验证从导出目录运行，避免工作树旧扩展缓存混入。

首次suite-r3r9g4a（5b8c11726）已完整运行但FINAL False：A1/headless及A1-shot各4个高缩放footer分隔线失败，以及FT07一条旧#8文案预期失败，source_unchanged=true。31c99978c恢复分隔线并去除空行占位，补完整路径卡边界断言；定向1026/0后重跑完整suite。suite-r3r9g4b在FT07旧文案失败后主动中止，原始副本source_unchanged=true，明确记aborted。最终测试提交仅把#8风险句精确预期改为设备编号8，保留数量、退款和科研停止检查；生产代码仍为31c99978c。旧断言未削弱。q1–q11迭代诊断记录保留在diagnostics（资源引用、行框和裁切失败均非最终证据）。

任务置review，交非主要执行者独立源码/证据审查与A3复验，随后统筹终验；执行者不自我验收、不宣布Ready。唯一执行者身份如实记录；原“Claude”分派文字未被当作模型运行事实。原工作树的大量历史证据删除/未跟踪文件不清理、不纳入本轮；PNG与二进制为本地交付，提交包含报告、索引、哈希、原始结果和日志，不纳入runtime/home/scratch。


## 32. R9g-5：A3 R9g-4 确定差异返修（2026-11-04）

> **执行交付 review，非自我验收，未宣布上线/Ready。** 产品固定 SHA `c0b33543893c15a4f29e82ba5790f33eaa27b26f`；分支 feature/ui-design-pack-r9。实际执行者 **Codex / GPT-6**，终端 `term_566c9813-01ee-409c-8ac3-2c7a5a4106c4`，独立服务端 session UUID 不可得。接受时间 `2026-11-04T08:51:55.233886+08:00`；本记录时间 `2026-11-04T11:36:08.513977+08:00`。本会话唯一产品执行者，未派子代理，不代统筹。OpenCode GPT-6 统筹接管事实由用户确认，当前任务不再负责模型切换。

任务：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/tasks/UI-IMPL-R3-R9g-5-A3-RESIDUAL.md`。基线产品 `8a55224317a16254942b328dba9b38382a94f29a`，开工文档 HEAD `29580c05a70624e87451ca5437ccb7b26d4239de`。已读取 A3 R9g-4 findings、逐图差异、固定源码片段、§31、R9d3/R9d4，并实看旧版原像素对照板；没有将旧轮 FAIL 数当作本轮结论。

### 32.1 已实施修正、定值与证据

| 差异 | 实现与预期 | 执行验证 |
|---|---|---|
| G4-RISK/P1 | selection_panel.gd `_hz_warn`：高缩放无邻接散热摘要为“无相邻散热：超温加速寿命损失／超温耗尽寿命将发生热损坏。”；超温类型说明每秒额外损失10秒寿命、暂停仍扣寿命。依据 formal_main 的原警告及 model/thermal.gd 权威阈值/耗损规则，不改规则 | 80px框、2×24摘要、底行y52/h24。A-02高缩放昼夜实图及精确断言；详情全文保留100热量、10秒寿命、热损坏/修后暂停 |
| G4-RISK 详情交互 | 采用现有可滚动 ConfirmDialog 显示完整原警告；只读 risk_details 分支，关闭/Esc返回原详情入口；保持固定动作及核心卡布局 | 断言完整原文相等、关闭/Esc、焦点返回、world不变、路径卡rect不变。不是新经济确认，也不扩展80px框挤压路径卡 |
| G4-TOOL | formal_main.gd：起始spacer4+HBox间距8=左12；按钮间距固定8 | 两窗口×三比例×昼夜、六场地工具条及建造态跟随地图列；精确实际rect断言 |
| G4-CHIP | map_hud margin左14、底12 | 主地图及六场地实际净地图/说明rect差值；保留地图适配margin及COVER逻辑 |
| G4-GUIDE | 1280高缩放教程content左12、底12；按钮条顶+68=640、h36 | A-05高缩放昼夜及共享教程出现页面，原行框与动作保留 |
| G4-EXP-CAPTION | expansion_dialog.gd：实际Label中文成形行高配合line_spacing（排版后更新），行步长24/26/28，总框48/52/56，垂直居中 | EXP01/02/04全部12组合逐rect/步长断言；原像素文字行带补测见caption-pixels.json |
| G4-MONEY-BUTTON | 新price_button.gd继承原生Button，只绘制成组前景；“确认购买 · [正式金币]真实金额”，图标距数字4，整体居中；按钮text、信号、背景、焦点和disabled保留 | 精确组宽/居中/间距断言；headless行为测试原生click购买成功、focus及资金不足disabled click不买；金额仍从既有报价读取，不重算 |
| G4-REG-ICON | information_shell.gd：启用费图标16/18/20 | 全12组合实际TextureRect尺寸断言；批准的卡片纯底未改 |
| G4-REG-Y | 1920@100页签bar44→42 | 首排y222、次排y566精确断言；昼夜实图 |
| G4-LAY-SURFACE | layout_dialog.gd采购卡改surface.card：#1A2A32→#13222A，边#344C56/r9；重复skin兼容渐变StyleBox | token断言与12组合实图；已修行框、固定底栏保留 |
| G4-LAY02-SHADOW | confirm_dialog.gd启用既有GradBox modal_shadow | 沿用原生(0,24)/70/黑60%；12组合与确认消费者完整suite回归，不以遮罩替代投影 |

固定源码行号、十类原审查差异和新旧截图关联见 `source-locations.json`、`key-differences.json/html`；实际数值见 `g4-measurements.json`。此表是实现与执行证据，不替独立 A3 评分。

### 32.2 固定版本验证

证据根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g5`；完整suite：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g5b`。

完整 **22个逻辑jobs已全部完成，recovered-integrity.pass=true / source_unchanged=true**。原始suite-r3r9g5b的截图job出现600秒超时，原FINAL false及日志不改；超时job按两窗口×昼夜四段完整补跑，每段仍600秒，保留全部断言，合并标签集合精确匹配原完整场景索引（无遗漏/额外/重复）。未用旧图证明新实现。未放宽断言；原生Button行为检查取代原来仅发pressed信号，另补禁用点击。每项日志和argv均保留；原始suite记录engine/test/source哈希，分段补跑锁同一runtime及source manifest。分段补跑详情及原始结果见recovered-integrity.json与recovery/*-union.json；逻辑job行内checks为完整分段之和，公共初始化检查可能重复。

| Job | checks | failures | exit |
|---|---:|---:|---:|
| import | None | None | 0 |
| spec | 461 | 0 | 0 |
| a1 | 1026 | 0 | 0 |
| art | 337 | 0 | 0 |
| matrix | 3381 | 0 | 0 |
| ft03ui | 206 | 0 | 0 |
| ft07ui | 20432 | 0 | 0 |
| help | 660 | 0 | 0 |
| settings | 143 | 0 | 0 |
| tutorial | 225 | 0 | 0 |
| notify | 137 | 0 | 0 |
| pages | 52 | 0 | 0 |
| details | 56 | 0 | 0 |
| sale | 319 | 0 | 0 |
| firstrun | 44 | 0 | 0 |
| matrix-shot | 3559 | 0 | 0 |
| a1-shot | 964 | 0 | 0 |
| firstrun-shot | 39 | 0 | 0 |
| r3s1 | 570 | 0 | 0 |
| r3s1-shot | 12928 | 0 | 0 |
| r3s4-shot | 20775 | 0 | 0 |
| r3s5-zh | 1017 | 0 | 0 |

隔离import有两条既有formal_main.tscn缺省场景提示，原error gate分类known_import；运行job无未解释ERROR/脚本错误。定向：target-camera 570/0；target-a1 1026/0；target-art 337/0；target-b04 214/3。B04的3项既有失败仍公开保留，未并入“完整suite 0 failures”冒充已修。

专用pages **6087/0、156张**；terrain **4371/0、153张**，合计309张新图。`review-156-plus-12.json`列168要求图；`supplemental-24.json`精确匹配原A3的24补图；`review-192.json`合并去重192路径/标签，与旧A3场景集合相同。全部新图同一固定产品SHA，0哈希不符；未以旧图证明新实现。专用 `capture.gd` 继承固定SHA runner，完整执行所有断言后恢复原fixture焦点，避免风险详情测试留下的焦点框混入默认态对照；驱动源码/哈希/argv单列披露，未改runtime输入。完整suite原图仍保留交互后的状态。`cover-comparison-24.json`是F01/F02测量子集，与192索引部分重合，不当作额外24独立图数。

执行者可视检查明细在 `executor-visual-check.json`：17张整屏图（含3张导出包画面）及21组1:1原像素区域对照板、148个区域、132个唯一原图来源，逐项记录哈希/范围；不声称192张全屏逐图独立验收。caption原像素行带测量与实际rect互证；purchase-gradient-pixels.json另保留12组合采购卡空白内缘上下RGB，验证真实渲染为渐变而非只改token。A3仍须由非主要执行者锁新SHA独立复验。

`fixed-source.json`将runtime逐文件对照固定Git blob：0 mismatch；28个既有未跟踪输入均为UID文件，逐项披露；导出采用Git archive不依赖这些本地UID。`integrity.json`及fixed-source对c9dfde6b、本轮基线8a55224317的content、model、save、session、project.godot、export_presets.cfg均 **0契约diff**；未改field_view、地貌/G1资源或字体。

### 32.3 仍未决、诊断与限制

- COVER仍仅F01/1920@100授权组合；A-01/A-03宽屏125/150昼夜8条灰带记录见 `gray-band-vte.json`，保持75、仅V/T/E测量，未纯色填边/拉伸/扩COVER。
- E安全边距仍8条blocked记录，见 `blocked-combinations.json`；包含initial/reset身份，未签PASS。r0仍needs-PM，未猜为0°。
- 600合法Regular fallback保留P2；发布前合法400/600及跨平台复验、地貌/G1用户视觉批准、独立A3、Windows、英文、离线补算性能、真人首玩、公证仍未完成。
- 保留诊断q1–q12：q1/q4为沙箱内窗口引擎中止；q2新Button局部变量类型及重复skin类型问题已修；q3 2391/0、60图，q5 1771/0、48图；q6额外窗口模式行为测试有两项经营计时失败（10秒中只记录5秒），未改断言，规定headless模式q7为570/0。q8原像素/实际Label行高补测发现100/150行步长多1px，6eae982d1对应suite-r3r9g5a已完成22jobs/FINALtrue，但未捕获真实中文行高偏差；后续pages流水线主动中止、source_unchanged=true，旧定向/未完成截图保存在r9g5-attempt-a，未与新图混用；q9强化真实行高断言暴露24处差异；改为排版后按实际Label行高更新，q10六组合像素同字形位移24/26/28，q11昼夜48图1687/0；q12专用截图驱动44/0并实看恢复原fixture焦点（额外驱动只影响截图状态，不改生产代码/断言）。c0b335438修复并保留此前提交；最终suite-r3r9g5b与target-camera再次复验。诊断不作最终产品证据。
- 历史证据大量删除/未跟踪内容未清理、未混入本轮提交；PNG及app/zip本地交付，Git提交索引/哈希/原始结果/日志，不打包runtime/home/scratch。

### 32.4 候选包与交接

候选：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-04_ui_r9g5_candidate`。

由固定 `c0b33543893c15a4f29e82ba5790f33eaa27b26f` git archive导出；macOS universal/ad-hoc签名，未公证。app、ZIP、与R9g-4同字节demo-save、README、KNOWN-ISSUES、SHA256SUMS齐全，7/7哈希匹配、codesign exit0。ZIP SHA256 `27396f5316856483bd2b982053db5bc0ea78b076a783d543459b2a76b857249e`；PCK SHA256 `d78b916e6c79b5dc377ae5efd62c51eab8d0435d314a9266afb6d88f9b6c9356`。

导出smoke、1280及1920 probe、昼夜walkthrough与release demo副本冒烟均exit0，最终运行日志无ERROR；probe各23/0、walk各49/0，实际结果见 `package-validation.json`。walk采用合成输入及披露的科研时钟加速，不等同真人首玩验收。

任务交review，下一步由统筹核源后派原独立A3，再按既定双道验收流程审查；执行者不冒称已派发或旧watcher仍自动接力。不push/PR/merge、不发布、不自验。产品结果与模型/接受/执行证据已回写任务；协作范围保持唯一产品执行者，无新的用户决策请求。


## 33. R9g-5 后续：E8安全边距、中文朝向及B04回归迁移（review）

2026-11-04T14:38:19.153506+08:00。用户在R9g-5交review后要求持续推进验收缺口，唯一原执行者Codex / GPT-6接受并继续；原终端记录`term_566c9813-01ee-409c-8ac3-2c7a5a4106c4`，精确服务session UUID未暴露，不冒充统筹或独立验收者。任务/接受与过程：[后续执行任务](../../../../tasks/UI-IMPL-R3-R9g-5-CONTINUATION.md)。R9g-5原§32、done、候选均保留；本节为新执行交付，**review，未验收、未Ready、未发布**。

### 33.1 固定版本与范围

- 起点产品`c0b33543893c15a4f29e82ba5790f33eaa27b26f`，文档HEAD`9e9e05498e6f0739fab6f7f5f40cf1408c50f118`。
- UI实现`0ad4c1de9d3462ee2bd36e51d8dce9372a194519`；最终源码/测试/工具SHA **`8af91255edcef82969acde08a391890f90889cce`**。后者仅补一条旧朝向字符串断言与S4截图分段，产品src/content/assets无差异。
- 来源：研究根`research/2026-10-30-ui-design-pack/r9d5-decision-evidence.md` §4/5以及既有R9d4定值。COVER125/150异步范围决定尚未答复；本轮guard未扩大，600合法Regular fallback不变。不改经济/content/占地/存档，不push/PR/merge/发布。

### 33.2 实际修正与反馈环

1. **E8布局**：100%教程标题回到既定14px（旧relayout覆写成15），主按钮上下padding2使28px按钮成立；实际教程高116，未隐藏正文/按钮。1280高缩放六标签使用规定16/18px字形和紧凑行框，去普通按钮纵向内边距；标签首行24、土地说明行20、整条52，六场地都可见。动态150→100→125→150→100及world不变已加入正式runner。
2. **E8整数相机**：`_shift_into`先求ceil(lo)/floor(hi)，取最近0的可行整数平移；平移后重测E是否真正位于V内缩8。保留原75%、逻辑格/地貌/设备共同basis，未单独移动风机。E8八条昼夜main/reset实测全部四边≥8；`e8-validation.json`列V/I/U/E/T、真实边距和百分比。
3. **r0显示**：依据现有模型/资源消费者顺时针0/90/180/270，布局差额/冻结报价、预览/已选详情与建造/移动通知统一显示中文角度。原rot枚举0..3、报价冻结`_shown`、命令和存档不变。提示明确从原始朝向顺时针计算，不猜地理北。正式四值格式化断言与原生报价事务回归保留；16张真实冻结报价补图不执行交易。
4. **B04迁移，不改产品渲染/占地**：原画布等尺寸断言未覆盖源码早已支持的v005新增18源像素下边、v004轮廓保留原画布。新断言逐纹理核旧/新画布、共用anchor及实际draw rect比例。旧hover(2,3)对应早期1×3，当前G1为1×1；断言真实(2,2)命中，并新增(2,3)为空。旧暂停徽章断言硬列视野外id；改为同视口暂停前后组不变，且逐设备（包含视野外）模式不变及可见覆盖完整。原三失败日志保留，新**230/0**；独立审查者仍须评估迁移充分性，不由执行者自行关闭历史验收项。

反馈环原始日志在`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g5c/diagnostics/`：E8红103/16→只修布局103/4（真实7.799995但fits=true）→整数修复103/0；四角度红107/4→绿107/0。B04原214/3→230/0；首次迁移局部bool类型推断解析失败已修并保留。一次沙箱启动exit-6无产品断言结论，批准同一隔离命令后才取得真实红/绿。定向spec1/spec2各一条旧↑文案失败，精确更新后spec3为664/0；没有放宽断言容差。

### 33.3 最终完整验证

首轮`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g5c`已完整跑完25物理jobs，67,020 checks/1失败，source_unchanged=true；唯一失败ft07ui D03仍要求`位置 H6 r0`。停止命令获准时进程已自行结束，guard拒绝空目标，**未发任何停止信号**；原FINAL false/失败保持。之后仅精确更新中文角度期望，新SHA完整重跑，不携带旧通过结果。

最终`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g5c2`：**28物理jobs = 22逻辑jobs，67,029 checks / 0断言失败，FINAL true，source_unchanged=true**。R3和S4各按窗口×昼夜四分段，仍600s/段；全部原断言保留。R3 **414**唯一场景与R9g-5完整集合一致；S4 **528**唯一场景与本轮首跑未分段集合一致，0缺/0额外/0重复。入口`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g5c/suite-matrix.json`，原日志/argv/退出/错误分类均保存。仅既有import缺formal_main.tscn两条按原门禁分类；没有降低错误门禁。

| 定向任务 | checks / failures |
|---|---:|
| target-camera | 664 / 0 |
| target-a1 | 1026 / 0 |
| target-art | 337 / 0 |
| target-b04 | 230 / 0 |
| pages | 6087 / 0 |
| terrain | 4567 / 0 |
| E8/EXP双缺/四朝向补证 | 1391 / 0 |

专用页面156 PNG + 地形153 PNG = **309张**；审查清单仍为156+12+原A3相同24补图，**192唯一tag/path**。附36张新专项图：E8八张、EXP科技+资金双缺12张、四朝向冻结报价16张。EXP双缺使用真实400金币/未研究条件，检查差额92、三个真实动作、禁用原生点击不购买、前往研究与world/save_seq不变。不得把额外36张混入192要求图计数。

独立审查入口：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g5c/review-192.csv`、`review-192.json`、`all-new-scenes.csv`（345张专用/专项图）、`key-differences.html/json`（R9g-5旧图/新图/原设计及定值引用）、`extra-scenes.json`、`source-locations.json`。原A3报告/旧图/设计未改。

固定runtime相对Git blob **0 mismatch**；既有未跟踪UID输入28个逐名披露（非包输入），archive导出不依赖它们。相对c9dfde6b、R9g-4固定基线经济/content/占地/存档契约**0 diff**。证据完整性：`fixed-source.json`、`integrity.json`。

### 33.4 执行者看图与候选包

执行者实际看图范围在`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g5c/executor-visual-check.json`：15张全屏、12张原像素对照板，所有所列来源哈希已核。只代表执行者检查；不声称192张已独立验收，也不代A3b/A3c/G1最终造型签PASS。原图crop位置/scale1及局限逐项记录。

候选 **`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-04_ui_r9g5c_candidate`**：从最终SHA `8af91255edcef82969acde08a391890f90889cce` git archive导出，macOS universal/ad-hoc、未公证。smoke、复跑1280与1920 probe、昼夜walkthrough、release demo smoke及codesign通过，7/7交付哈希一致。demo与R9g-5同字节。probe各23/0、walk各49/0；walk使用合成输入及披露的科研时钟加速，不是首次玩家验收。准确命令、日志与SHA见`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g5c/package-validation.json`及candidate/SHA256SUMS.txt。

**首轮包probe问题未关闭**：首轮1280 probe的G1首次点击未建造，后续售电/科研/选择检查级联失败，G1缺失使编号1实际为C1；resume断言读取其gen_on=null触发Nil→bool类型错误，随后达到300s超时。原`export-result.json`为false，原日志与存档保留。隔离首击追踪12/0，随后使用与固定SHA逐字节相同的原probe、全新存档连续两次23/0（第二次复用原HOME环境），未改产品、pack或probe。`recovered-export.json`只记录复验通过，不将原失败覆盖；**首轮原因未确定，需独立复现/判断是否阻塞验收**。不声称这是已修复的产品bug或确定的测试时序问题。

### 33.5 仍需完成的验收工作

- 首轮包probe偶发首击失败的根因与独立复核仍待完成；复跑通过不自动关闭。
- COVER：1920/UI125/150/F01 A-01/A-02/A-03及复位的限定显式适配尚待用户范围决定，本轮保持75%与实测灰带；`gray-band-vte.json`保留。600合法Regular fallback按已批P2保留，正式发布前400/600对应face与跨OS复验未完成。
- 本轮E8/r0和B04迁移已实现/验证，**待非执行者独立复核**，不再写成未实现，也不由执行者宣布验收关闭。
- 独立A3a最终SHA逐图/实际包运行复验；A3b的A2未看36图及needs-fix页、A3c全中文矩阵；完整G1朝向/动画/四边/悬停/徽章/选框、hover/pressed/focus、故障/重入/极值等缺口仍需按覆盖表逐项确认。执行者新增EXP双缺/四朝向报价证据，不冒充这些全覆盖。
- 非执行者PM第一道验收与OpenCode统筹最终复核；用户地貌/G1最终造型及当前SHA批准。没有委派新统筹或自我验收。
- 正式发布仍欠Windows实机、英文、离线补算/切场景/纹理内存、真人首玩、公证等门槛；本轮macOS审查候选不等于上线版本。

本次是继续推进后的执行交付，保持review。主执行会话没有等待统筹批准既定修正；只对尚未批准的COVER范围保留决定，不降低标准换通过。

### 33.6 交付后持续追踪首击（未关闭问题）

2026-11-04T14:47:29.321789+08:00：在相同固定pack和原HOME环境增加外部只读事件追踪，再连续三个全新存档冷启动，三次各23/0。记录窗口/地图焦点、session可编辑状态、输入BUILD、地图矩形、basis和合成点击前后接收控件；三个首击均位于FieldView、窗口已获焦点、ready/BUILD、布局稳定。外部诊断只增加trace并在建造断言失败时保存快照立即退出，避免后续空值级联；不改产品或原正式probe，不能冒充逐字节原probe复跑。

证据为`r9g5c/package-diagnostics/trace-cold-01…03/`及`package-probe-finding.json`。首轮没有这些事件记录，后续成功不能反推初次根因；**首击问题保持未决**，未把焦点/布局时序假设写成事实。产品/候选SHA及7项交付文件未变，无必要重复完整suite；独立复现仍是验收缺口。


## 34. R9g-5d：包探针首次获焦点竞态诊断与启动前置条件（review）

2026-11-04T18:34:40.429583+08:00。用户要求“未达到上线标准，就继续推进。不要中断。确认脚本还有在跟进吗？”。唯一原产品执行者Codex / GPT-6继续执行，原终端记录`term_566c9813-01ee-409c-8ac3-2c7a5a4106c4`；精确服务session未暴露。不代统筹、不自验、无子代理。任务/接受/执行证据在研究根`tasks/UI-IMPL-R3-R9g-5-CONTINUATION.md`。本节为执行交付，**review，不是已验收、Ready或上线**；原§32/33、候选、done、失败日志均保留。

### 34.1 固定版本与根因证据

固定源码/测试SHA **`9d8a3f207a517508455dbe0f59599f87ea39e5ba`**；基线`8af91255edcef82969acde08a391890f90889cce`。本轮仅改`tests/formal/m1_package_probe.gd`并新增`m1_package_startup_runner.gd`，相对基线src/content/assets/project **0 diff**。UI实现仍`0ad4c1de9d3462ee2bd36e51d8dce9372a194519`。COVER125/150未决未扩，600合法Regular fallback不改。经济/content/占地/存档契约不变。

前轮三次冷启动全绿不能解释偶发失败。本轮缩小到原probe初始化+首次G1建造，仍用固定8af导出PCK、真实macOS窗口、独立新存档、原HOME及原输入时序：

| 证据 | 实际结果 | 说明 |
|---|---|---|
| `first-01..07` | 第7次首击失败 | menu发出时window_focus=false，获焦点后BUILD变IDLE |
| `events-01..04` | 第4次自然失败 | 增加只读Session.changed记录，捕获BUILD→focus-in→recovering/IDLE→ready/IDLE→点击 |
| `forced-01` | 5项/1失败 | 外部驱动重放Main APPLICATION_FOCUS_IN通知，复现相同首击失败 |
| `replay-green-01` | 26/0 | 修复启动等待后，真实恢复路径与原完整probe通过 |
| `fixed-01..30` | 30个新窗口，180/0 | 每次在原生focus、ready、resume_hint已消费后开始建造，首次G1成功 |
| `gate-mutant-01` | 8项/2失败 | 仅去掉等待，恢复前置检查及G1首击再次失败；不是只会通过的回归 |

执行者已验证的链路：旧probe固定等待8帧并不保证原生窗口已获焦点，直接发menu信号进入BUILD；首次focus-in让`formal_main._notification`设置resume_hint，Session._online进入recovering，`_on_session`按现有规则end_build。恢复虽在点击前结束，BUILD已清除，点击因此不建造。成功/失败的地图rect与点击坐标相同，捕获例不支持点击重排假设。见`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g5d/diagnosis.json`、`startup-validation.json`和逐运行`input-trace.json`；固定源码行号/hash见`startup-source-locations.json`。

**结论边界**：原§33首轮export失败没有事件trace，不能补造其因果记录；本轮解释的是两次自然复现及重放的同症状机制。所有输入仍是合成Viewport事件/menu信号，不是原生鼠标首次点击体验证明；30次通过不等于证明所有时序。独立审查者需复核根因归类及实际窗口输入体验。

### 34.2 修复与断言保留

probe在首次menu指令之前等待原生窗口focus、Session ready、resume_hint已消费且可编辑连续两帧，最多10秒；不清resume_hint、不重试失败建造、不加经济/科研时钟捷径。未满足前置条件则记录失败退出。首次建造失败保存`failed-build.json`并写result退出，防止缺G1后访问C1的gen_on=null造成Nil级联及300秒超时。

原完整probe的23项检查名称全部保留（`startup-validation.json/original_23_checks_retained`）；正常probe新增启动条件为24项。新增startup runner重放真实Main通知入口，并要求确实经过recovering且hint被消费，合计26项。删除等待负对照仍检测到同一首击失败。产品恢复/保存/命令规则没有为测试改动。

### 34.3 固定新SHA完整验证与新图

`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g5d`：**28物理/22逻辑任务，67,004 checks / 0 failures，FINAL true，source_unchanged=true**。窗口/昼夜分段仍每段600秒；R3 414、S4 528唯一tag与原完整集合相同，0遗漏/额外。旧失败和旧FINAL false原样保留。

| 定向/截图任务 | checks / failures |
|---|---:|
| target-camera | 664 / 0 |
| target-a1 | 1026 / 0 |
| target-art | 337 / 0 |
| target-b04 | 230 / 0 |
| pages | 6087 / 0 |
| terrain | 4567 / 0 |
| extra | 1391 / 0 |

本轮67,004较§33的67,029少25项，唯一差异ft07ui：研究150/Enter确认同一用例通过目标前少走5次Tab，每步5检查；旧路径曾focus=none后绕回标签，新路径经FieldChoice直接到研究卡。规范化去事件序号后的唯一断言名称集合完全一致，目标可达/真实确认断言均通过，测试文件逐字节未改。见` suite-count-comparison.json`及两轮nav-key-events.json；该焦点路径差异仍供独立复核，不用总计数掩盖。

固定新runtime重拍156普通+153地形，共309张；review清单156+12六场地+24原A3补图=192唯一tag/path，另有36张E8/EXP双缺/角度报价图。没有以旧图证明本次运行。入口`review-192.csv/json`、`review-156-plus-12.json`、`all-new-scenes.csv`、`cover-comparison-24.json`、`extra-scenes.json`。新旧差异对照`key-differences.html/json`引用8af图与原设计，设计定值覆盖不改。执行者实看范围`executor-visual-check.json`；只代表执行者核实，不代192图独立验收。

固定runtime相对Git blob 0 mismatch，28个既有未跟踪UID输入逐项披露；archive包不依赖未跟踪输入。相对c9dfde6b及R9g-4基线经济/content/占地/存档契约0 diff。详见`fixed-source.json`、`integrity.json`、`suite-matrix.json`。

### 34.4 新候选包与执行监测

候选 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-04_ui_r9g5d_candidate` 从最终SHA `9d8a3f207a517508455dbe0f59599f87ea39e5ba` git archive导出；macOS universal/ad-hoc、未公证。新导出首次smoke/probe通过，1280/1920 probe各24/0，包内startup replay26/0，昼夜walkthrough各49/0，demo smoke/codesign通过、7/7交付哈希一致。demo与旧候选同字节；walkthrough的合成输入/科研时钟加速不等于真人首玩。准确argv/退出/日志/hash在`package-validation.json`及`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3-r9g5d-export/export-result.json`；旧8af首次false不覆盖。

脚本跟进事实分开记录：恢复开始时没有活动Godot/r9g5脚本，旧A3 watcher已完成退出；Orca15分钟巡查虽enabled并有completed记录，最近结果只有DeepSeek/Ollama启动画面，不能视作有效巡查。根`logs/patrol-live-audit-20261104.json`保存实时检查，本执行者没有改变统筹职责或假称已派独立A3。

本轮实际运行`python3 /private/tmp/r3s1/r9g5d-pipeline.py`，串行suite→定向→新图→archive导出/probe/walkthrough；`pipeline-status.json`每5秒记录实际PID/阶段/heartbeat/退出，最终completed表示该执行流水线已结束，不表示仍有后台循环或审查已完成。诊断循环遇首个失败即保存现场停下，之后由执行者分析/修复继续，不把停止取证误报为无人执行。

另用computer-use尝试原生鼠标首击补测，已启动本候选隔离存档并取得2张实窗图，但第一次点击被window_not_focused拒绝，按工具指导恢复一次后第二次被window_not_found拒绝；窗口清单出现不同PID，随后原目标消失。未操作身份不确定的窗口，未把调用失败记作成功。`native-firstclick/result.json`记录**unverified**、原始错误ID、截图哈希与存档；这不是产品断言失败，也不是原生输入验收通过。

第二次新存档补测固定PID87195/window13699，合并`click --restore-window`仍被window_not_focused拒绝，关闭按钮同样被拒绝。受保护的清理脚本获准运行时该进程已不存在，未发送信号。未找到该时段对应崩溃报告，但不能据此认定不存在崩溃；窗口消失原因未定。第二次也记unverified，见`native-second/result.json`，不继续盲目操作窗口。

### 34.5 未完成、交接边界

- 本轮根因与探针等待/负对照充分性，以及真实原生窗口首击体验，待非执行者复核。旧§33“根因未定”保留历史时点，本节提供新证据，不自行签关闭。
- §32 G4确定修正、§33 E8/r0/B04迁移、最终192图/包仍需独立A3a/A3b/A3c及特殊矩阵复验；原独立A3需由统筹核源后实际派发，文件存在不代表派发已成功。
- COVER125/150用户范围决定未答复；600 fallback、地貌/G1视觉批准、PM第一道验收、OpenCode终验与用户当前SHA批准仍欠。
- 正式发布另欠Windows实机、英文、合法400/600字体及双OS复验、离线补算/切场景/纹理内存、真人首玩、公证等。保持既有边界，不以本轮macOS候选宣布上线。
- 无push/PR/merge/发布，无经济/content/占地/存档修改；执行者不承担独立验收角色。


## 35. R9g6 A3 确定差异返修与当前 Formal 发布验证（review）

固定源码/测试 `9965ab3f0f3a61b4eb07b847989839e6e0b6dd6b`；基线HEAD `f8ea99d544912b4164d75b973533e6efcae7d366`、先前源码 `9d8a3f207a517508455dbe0f59599f87ea39e5ba`。唯一执行者 Codex gpt-6-astra/high、session `01a1a071-9775-7920-99bb-616047351bf3`；参与实现，不能独立验收本轮。证据根 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g6/`。本节为执行交付事实，状态review；未独立验收，不是Ready。实际完成时间 2026-11-05T07:46:39.950558+08:00。

### 35.1 已固定修正与红绿

工具栏在自身HBox消费者画#17272D，未向地形补色；UI100教程标题最小21、内部gap4，使实际按钮y643/h28，说明y621在规定y620±1内，外条仍116。高缩放单场地标题使用既有tight与实际定值14/16/18字号，解决24+20行框；另修动态缩放150→100→125→150→100时未更新标题字号的问题，低缩放恢复原字体包装，工具条仍52。当前600 Regular fallback未替换。

三修原始red240/18、最终target246/0，动态spec最终695/0；初轮spec695/3曾把字级错写成raw14/18/21，已依据原LayoutSpec.TYPE_SCALE改为锁定14/16/18，错误原始记录保留，不把修正断言误称产品改字号。源码确实存在动态标题停在14的缺陷，已同消费者修复。

G5C-LAND-EDGE分离旧直接origin夹具、C3受限平移对照、合法Commands.move到C8后的真实Godot输入处理器路径。只有UI100默认土地chip矩形与G1主底座相交时转用现有工具栏土地行，非碰撞常态仍左14/底12；不改相机origin/zoom、世界或占地。land-red4为245/12，land-green305/0、24张昼夜idle/hover/selected图。此为合成输入路径可达性，不冒称OS原生鼠标复现。早期land-red为脚本解析失败、land-red3探针错误尝试产品不存在的200%导致循环；仅停止该本人PID，原始日志全留，最终回归使用75/100/125/150且有界4步。

G5C-SHOT-META共享shot的ui_percent改记录fm.ui_pct；独立记录requested_ui_percent、actual_ui_percent、typography_scale与map_zoom_percent，修三个mount入口及独立ft08 page_record，16继承消费者静态核查。字级比例129与UI150不再混写，旧raw不改。ZH预检1134/0，三张1920夜间异常+N徽章记录rot/status/ids/U/S/T/combo；滚动预检2320/0、129张，包含逐段实际offset/max/page及只读world/冻结报价。最终SHA全量新图仍以本轮正式输出为准。

### 35.2 新固定源验证与图证（逐阶段实际记录）

完整suite已实际完成：28物理子运行、68,479检查/0失败，FINAL pass=true、source_unchanged=true；证据suite-r3r9g6/final-integrity.json。较上一轮67,004增加1,475：R3单独回归+31，四组主图+774，四组S4各+132，ZH+117；ft07ui另+25。ft07测试文件同字节，规范化事件序号后的唯一断言集合相同、无删除，研究150/R确认场景此次经none后绕回标签，多走5次Tab，每步5条中性/业务不变检查；这与旧§34披露的焦点路径差异同类，不能据此代原生M04验收。详ft07-count-comparison.json及新旧nav-key-events.json。

运行 `python3 /private/tmp/r3s1/r9g6-pipeline.py`，pipeline-status.json每5秒记录PID/阶段/heartbeat。使用独立suite-r3r9g6 runtime，原样保留旧运行；不在当前子运行旁启动另一Godot。A3 bounded-matrix M01/M02/M03/M05/M06/M07/M08/M09追加证据将独立锁脚本hash，M04及M01/M09原生部分仍归A3。旧三缺图/滚动通过场景映射关联，不重复冒充新增覆盖。

### 35.3 包/Windows/性能与未完成门槛

已从上述SHA独立git archive导出macOS与Windows，候选 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-04_ui_r9g6_candidate/`（目录沿任务日期，实际跨日完成，未倒填时间）。macOS universal/ad-hoc、未公证：1280/1920 probe各24/0，启动恢复重放26/0，昼夜walkthrough各49/0，导出smoke、候选demo smoke和codesign均成功。walkthrough仍为既有合成输入/科研时钟加速，不代真人首玩。demo与旧候选逐字节相同；最终交付哈希逐项复核，见package-validation.json和候选SHA256SUMS.txt。

Windows x86_64模板/引擎/导出配置/输入文件hash与完整argv/exit已记录；隔离archive导入98.625秒、导出8.544秒，均exit0/0错误；exe实际MZ、外置PCK、ZIP及source_unchanged有原始记录。**Windows仅交叉导出准备，未在Windows运行，不当Windows验收通过**。见windows-input/manifest.json、windows-export-result.json，不借旧P1–P4结果签当前Formal。

| 既有发布探针 | 第一组 mount→ready ms | 补记录实际1280×720组 ms | ≤3000ms离线目标 |
|---|---:|---:|---|
| new | 541.906 | 602.239 | 非离线项 |
| demo | 554.519 | 592.271 | 非离线项 |
| off1 | 2406.462 | 2426.656 | 本次样本达标 |
| off8 | 14131.095 | 14075.736 | **未达标** |
| off24 | 14299.742 | 13952.140 | **未达标** |

探针基础文件均来自固定SHA，未改模型/时钟/存档规则。off24夹具是离开24小时，但默认科研仅有效补算8小时（最终world_t约28813），不能称24小时有效补算。既有R8地形探针的window字段在_initialize提前取值100×100；补充继承层仅记录测量时视口，逐场实际1280×720/UI100。两个主题各F01..F06再返回F01/F06的切换/帧p95/纹理缓存原始结果均在performance-result.json和performance-viewport-confirmed.json。第一组最高纹理349.7MiB、最长切换499.8ms，不能据此称全部性能门槛通过；不放宽3秒、不在UI任务擅改业务优化。

### 35.4 新图、补证映射与验证边界

新主图156+地形153=309张，review-192.json为同旧192标签的156主图+12六场地+24补图；key-differences.html/json引用旧图和原设计，全部输入hash校验。另有extra36（E8/EXP双缺/r0）、coverage2的129张与land-edge24张。R3 414/S4 528完整tag集合与旧版一致。固定runtime与Git blob逐项一致，28个既有未跟踪UID输入披露；archive包不依赖未跟踪输入。相对c9dfde6b、8a552243、9d8a3f20的content/model/save/session/project/export_presets契约diff均0。

| A3有限项 | 本执行者新SHA实际补证 | 边界 |
|---|---|---|
| M01 | 371/0，四朝向×昼夜×12帧=96图，逐帧rotor index/几何/world不变 | 显式视觉帧夹具；两完整原生周期仍交A3 |
| M02 | 60/0，同G1运行/减弱/恢复12帧，实际消费者与world不变 | 直接既有reduced_motion属性，无玩家入口不伪造 |
| M03 | 指定1920夜间R1/R2/R3异常+N三图在coverage2，LAND昼夜24图 | 记录真实ids/status/U/S/T/combo；非OS原生重现 |
| M04 | 归原A3 | 本人未以静态图代原生hover/pressed/focus/disabled |
| M05 | D04故障/重试35/0、5屏；实际落盘文件新进程重开11/0、1屏 | 固定D04主体完全保留，仅加5截图；临时档，不改存档逻辑 |
| M06 | 49/0，F01明确科技拒绝/资金不足2屏，真实文件新进程重开F01/F02各1屏 | 原terrain四帧含内存重挂；本批另以退出后真实文件字节副本验证磁盘重开，不混称 |
| M07 | 74/0夹具/取证检查，0/980/INT64_MAX微金币三档9屏及真实长中文详情4屏 | 金额边界来源World.validate→Dec.parse；不是自然累积可达声明，预测来自合法8设备布局，不假造预测收入上限 |
| M08 | 129/0，新增8旋转报价底部+2选中右栏路径；已有coverage映射其余10屏 | M08-required-20.json逐场景→PNG/hash/滚动/动作；不重复造三缺图/已覆盖滚动 |
| M09 | 原23项在新包24/0和重放26/0内全部保留；移除门禁负控确实首建失败 | 负控原始7/1保留；不搬旧30次冷启动为新版，原生首击仍交A3 |

M07最大余额在顶部为完整9,223,372,036,854；LAY两个金额value实际宽154、行内宽320、右边界1260；当前字体可显示完整数值。EXP最大余额与购买后金额、真实T5-02长名称/缺额详情已实际目视。全部候选几何（含滚动区外节点）保留在M07-overflow-candidates.json，不能把非可见滚动节点一概判错，也不将有限金额样本当全动态内容验收。executor-visual-check.json仅列本人确实打开的样本，未声称逐张独立A3通过。

1920 A-01/A-03 UI125/150仍只输出V/T/E：保持75%；125露底约48891.875px²，150约13969.875px²，昼夜同几何。COVER尚未批准，不自行铺色/拉伸/扩适配。E8共同相机/实际百分比/8px、r0角度/冻结报价/B04原回归全部保留，独立结论仍待A3。

### 35.5 失败保留、协作与交接

旧pipeline在coverage metadata wrapper返回签名不匹配时停止，完整suite/已完成图证和包不回滚。原coverage/原脚本保留，v2继承Dictionary返回值后coverage2通过。M05原取证脚本混用空格/Tab解析失败保留，v2只统一缩进；D04主体对照已核。静态汇总最初对spec的rows/schema误用results导致KeyError，按实际schema修正；spec只比较几何case名，未冒称有逐断言名称。D04比较初次误包含下一函数的注释标题导致false，原记录也保留，按函数实际边界重算一致。这些均为执行取证脚本问题，不降产品断言或冒称产品回归失败。

续跑命令审批跨日实际于11-05 07:33:54开始；重读GUI本人回执并核完整ps仅本人Godot，明确登记续跑07:33–08:15，不把昨晚23:30预约冒称持续有效。正常子运行未为交接中止，失败日志和各次resume-status均保存；最终resume3已completed，追加视口补测完成。任务交review，原A3先独立复验、统筹再终验，本人不自验收。R9g7字体仅在本轮新源码/交付检查点之后，于独立研究目录运行，当前产品Regular fallback不变。

未完成/未验证：A3新SHA逐图与原生矩阵、统筹终验/用户当前SHA与地貌G1批准、COVER125/150、发布字体实际接入与双OS复验、Windows原生运行、英文、性能未达3秒、真人首玩/公证等。无push/PR/merge/发布，无经济/content/占地/存档改动。本次是执行交付通知，无需回复；不代表上线或整体阶段关闭。
