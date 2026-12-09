# S5b 英文前置差异清单（只读准备，非验收）

状态：prepared。**英文产品尚未接入；本报告没有提前实现、翻译或运行英文。** 当前可推进文案/消费者差异收敛与执行准备；产品实现仍遵守中文批准门禁。字体候选由原设计 Agent 的 R9d6-FONT-PREFLIGHT 负责，本报告不另派或重复该工作。

接受：2026-11-04T21:42:55.650744+08:00；只读审计者 `/root/release_gate_audit`，thread `01a1a6c2-1b63-7810-80a4-d2f6fa780bb1`，实际模型 gpt-6-astra（自己的 rollout turn_context 核实）。未参与产品实现，不是本轮交付验收者；没有 GUI/产品运行、产品修改、commit/PR/push。接受原始记录见 [acceptance.json](2026-11-04-release-gates-readonly-evidence/preflight/acceptance.json)。

## 固定证据与中文前置门禁

- 产品逐文件通过 `git show 9d8a3f207a517508455dbe0f59599f87ea39e5ba:<path>` 读取；以下行号均指该固定源码。R9g6 正在由原执行者返修，本清单不能冒称覆盖尚未固定的新版本。设计文件为本次实际读取的现有交付，来源/哈希另记在证据目录。
- [S5b 任务](../tasks/UI-IMPL-R3-QUEUE.json)第 56–60 行为 pending，明确 requires `docs/verification/CHINESE-ACCEPTED.done`，不存在不得提前实现英文。实际检查该标记与 `UI-IMPL-R3-S5b.done` 均不存在。S5a 的执行 done 和旧设计视觉通过均不替代此标记，也不代表当前 SHA 已获用户批准。
- 当前仅做准备，不能自行创建中文接受标记。需要中文独立验收、统筹终验及用户对当前候选的批准记录后，按任务流程落标记，再派唯一产品执行者接 S5b。
- [逐消费者静态证据](2026-11-04-release-gates-readonly-evidence/preflight/english-source-audit.json)记录固定源 SHA、文件 SHA256、中文代码行示例及词条精确匹配。扫描 `src/formal`、content JSON 与 project.godot 中 `locale/language/TranslationServer/tr()` 的结果为 0；这只是静态搜索证据，下面的设置按钮禁用证据才直接说明现有入口未接通。

## 设计覆盖与产品实现分别计数

实际读 [HANDOFF](2026-10-30-ui-design-pack/HANDOFF.md)第 17–23、72–85、110–125 行、[coverage](2026-10-30-ui-design-pack/coverage-english.json)、[最终设计自检](2026-10-30-ui-design-pack/english/final-verification.json)、[词条](2026-10-30-ui-design-pack/english/strings.en.json)及[英文布局参考](2026-10-30-ui-design-pack/english/layout.en.css)。

已有 **155 个唯一 page ID / 431 变体**：149/419 加 START 六页/12 图；D7 修订既有八页/15 图，新增唯一页数为 0。最终自检状态 review、independentReview=false；455 次布局检查包含额外启动缩放检查，不是产品运行通过，也不是全部 155 页 × 12 档的矩阵。

分类为 134 existing page/state design、16 proposal、3 proposal / needs decision、1 direction、1 archived。155 条 integrated 均为 false，是设计交付的元数据声明，**不能拿来判断后来中文产品都未实现**。例如固定产品已有 terrain_v3、field_view、扩建和风险消费者；旧 HANDOFF 中地貌 productIntegrated=false 等历史项不作为当前缺消费者事实。

现有 `strings.en.json` 共 884 项，以中文字面文本为键；它与原型 DOM 替换不是产品本地化接口。动态拼接、占位符、代码 reason、内容 ID 的名字、后来新增中文文案还需要逐消费者映射。coverage 的 notCovered 为空仅表示已追踪页齐，并未覆盖 B 其他状态、原生文件选择器、未接入设置功能或实际英文产品运行。

## 消费者差异与长度风险

下表“已实现”仅指固定源码存在中文消费者；不宣称视觉、行为或英文验收通过。长度风险是静态推断，须以后真实运行验证。

| 类别 / 设计范围 | 当前中文消费者与证据 | 缺口 / 英文前置待办 | 长度或状态风险 |
|---|---|---|---|
| SET / 语言入口 | `src/formal/ui/settings_panel.gd:122–136` 建 zh/en 按钮，回调 `pass`，英文 disabled，提示中文确认后另做；10–13 行信号无语言事件 | 缺语言切换及全 UI 更新消费者；界面设置仍仅本次有效，不借 S5b 增加持久化/修改存档 | 语言变化应刷新已打开面板、tooltip、确认框与动态状态；不能触发经营命令或重置时钟 |
| A / FLOW / BUILD / 地图壳 | `formal_main.gd`、`build_menu.gd:20,97`、`overview_panel.gd`、`supply_path.gd`、`field_view.gd`、`map_overlay.gd` 已有中文标题、筛选、动态卡片/状态 | 每个显示位置绑定词条与动态参数，统一长名/短名/单位；不是只换主导航 | 顶栏余额/保存状态、建造卡片、供电节点、地图工具条、页脚会竞争宽度；当前 R9d 后修正的单行/命中规则需与旧英文参考逐项协调 |
| REG / OPS / RES / DEV | `information_shell.gd`、`information_text.gd:8–14`、`information_projection.gd` 存在中文页、别名及状态字典 | 缺英文展示层；建立稳定 ID → 展示名、reason/status → 文本、数据 → 格式化的映射 | 长场地名、科技卡/设备卡、明细列、不可用/过期/断档说明；不把缺数据改为 0 |
| 内容名称 | `content/catalog.gd:103,130,155` 从建筑/场地/科技内容读取 name；建造等消费者直接显示 | 用 UI 展示映射覆盖名称；内容 ID、content JSON 及其哈希保持锁定 | 词典中有名称不等于所有动态入口会使用；锁定/未解锁状态也需完整名称 |
| EXP / LAY / 确认动作 | `expansion_dialog.gd:246,251,260,480–500`；`layout_dialog.gd`；`confirm_dialog.gd:156` 由宿主传入标题、正文、动作 | 英文化动态报价、拒绝原因、冻结报价和 live inventory 的分别展示；固定动作和正文滚动继续保留 | 双重资源不足、长研究前置、价格/购买后余额、布局风险列表会撑高；不得缩字、裁字或遗漏否决原因 |
| 钱与状态格式化 | `money_label.gd:36–41` 依赖中文前缀 regex；`price_button.gd:29,45` 写死“确认购买”；`information_text.gd`、`income_summary.gd`、`operating_feedback.gd` 拼中文 | 这是功能性文字消费者，不能只换字典。明确格式化参数与样式职责，再按固定数字证据比对 | regex 不匹配会丢币值样式/行间语义；当前、近60秒、预计、待统计、陈旧数据不能混淆；保存数值不变 |
| START / STATE / CONTROL / 通知 | `formal_main.gd` 启动/阻塞壳、`reasons.gd`、`recovery_results.gd`、各面板的错误/结果文本已存在 | 六类启动设计逐一映射真实分支；reason code 保持，收集全部原因和动态路径/坐标；不得把 proposal 直接当新增恢复逻辑授权 | 长诊断、首存/归档/回滚结果、只读、未保存、破产状态；操作确认不因重排消失，不丢多条失败原因 |
| H01–H14 / TUT / GUIDE | `help_panel.gd:23–28` 及正文、`tutorial_panel.gd:33` 起已有大段中文 | 文案与锚点/教程 ID 分离；教程结果仍取真实模型，已有设置仅本次有效说明须保留 | 导航长标题、正文滚动、教程操作栏；翻译不能改变教程完成条件、H14 版本边界或两个时钟的含义 |
| B / proposal 的边界 | HANDOFF 第77–85、125行：B 仅 B-01 方向，原生选择器、其他 B 状态等未覆盖 | S5b 虽写“英文/B”，不等于全部 proposal 获准实现。先对照当前消费者和批准范围逐页确认；B 未设计页不能自行扩画或补功能 | CONTROL-LOCKED、A-RISK、LAY-BROKEN 等设计分类可能已被后续中文实现覆盖，不能按旧标签重复造功能；文件导入/导出等缺完整契约时留待明确范围 |

英文 CSS 第 7–19 行给出建造栏 274/320、工具条换行、正文滚动、弹窗上限、信息卡列数和草稿三栏；第 22–25 行又覆盖侧栏及高缩放参数。这些是旧设计参考，不是当前 Godot 的批准定值。需要与当前 R9d/R9g 中文锁定尺寸、单行规格、点击区域重新对照，不能机械套 CSS、全局缩放字体或扩大已批准 COVER 范围。字体测量依赖原设计的字体候选结果；本报告不决定字族或替换现有合法 Regular fallback。

## 可立即收敛的有限词条差异

按固定产品实际出现且在 `strings.en.json` **没有精确键**的候选：

| 中文原文 | 实际消费者 | 下一步 |
|---|---|---|
| 开阔草甸 · 林丘环绕 | information_shell | 核后来 F01 定值是否已有另处批准译文，加入明确映射清单 |
| 适配视口 / 适配初始地块 | field_view / layout_dialog | 核两个动作的范围区别，不合并为一个功能名 |
| 风险详情 | formal_main / selection_panel | 对照当前风险弹窗而非旧 proposal 的示例数据 |
| 普通维修 | formal_main / help_panel / information_text / reasons | 跨帮助、命令原因、实绩明细统一术语，仍与热修区分 |
| 确认购买 | expansion_dialog / price_button | 拆清静态动作与动态币值；同步自绘按钮与普通按钮 |

精确键缺失只说明需要核对映射，**不证明其他设计位置没有译文**。本次没有新增翻译。已存在的“热损坏”“研究点”“前往研究”“布局草稿”等也必须检查各动态消费者，不能只统计字典命中就结项。

## 有限执行准备清单

1. **EN-P01 / 门禁**：统筹在新中文固定 SHA 上完成原 A3 接力、终验和用户批准；核批准对象后落 `CHINESE-ACCEPTED.done`。当前未通过，不开英文实现。
2. **EN-P02 / 键与设计差异**：先以本表及词条缺口准备“page ID → 当前中文消费者 → 批准英文来源 → 动态参数 → 缺口”清单。R9g6 固定交付后仅补源码差异；不要把整套旧设计重做。原设计字体任务完成后的文案/尺寸衔接由统筹排程，本报告未另派人。
3. **EN-P03 / 有限接入方案**：中文门禁通过后，由唯一产品执行者明确语言事件、已有面板更新、静态词条/动态 reason/内容名称展示映射；列出钱值 regex、自绘 price_button 等特殊消费者。保留 content/save/model 数据边界，不做 SettingsStore 或经济改造。
4. **EN-P04 / 长文本对象**：先锁顶栏/建造/供电、EXP 双不足、LAY 报价与风险、启动诊断、信息明细、帮助/教程这七组；为长字符串、空值、多原因、已打开弹窗定义真实运行样本及批准的尺寸处理，不缩字裁字。
5. **EN-P05 / B 范围**：把 B-01 方向与任何新增功能/未设计状态分开列出；现有中文已实现项只补英文，不扩展导入导出、窗口模式、键位、权限控制等产品契约。
6. **EN-P06 / 有效验证**：接入后逐 page ID 对实际消费者配截图与行为断言，覆盖任务规定的 1280/1920 × 100/125/150 × day/night 适用状态；保留有限页设计范围区别。语言切换前后按同一快照/停钟条件核数值、存档和时钟，不把自然经营推进误判为语言副作用。重放 money/status/错误/动态开放面板、targeted 与 full suite，记录固定 SHA 和失败。独立 A3 及统筹验收后仍需用户英文视觉批准，不能用设计自检或中文旧证据替代。

这些都是待执行对象和准备依据，并非已派发、已接受或已通过。与之并行的 Windows 原 Agent 恢复说明见 [WINDOWS-FORMAL-RECEIVE](../tasks/WINDOWS-FORMAL-RECEIVE-20261104.md)；其新 Formal SHA/包/通道同样仍待实际交付，未启动旧包冒认新验证。
