# R9g14 Claude 产品返修第一批：交付报告

- 任务：`R/tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH1.md`
- 执行者：Claude CLI，模型 claude-opus-5-5（启动参数 `--model opus`），session `d53571e4-a9bc-4e79-96c8-8f95dbeb0652`；接受回执 `acceptance.json`（2026-11-07T08:39:01.810702+08:00）。
- 状态：**review**（执行者不自我验收，不宣称视觉通过或发布）。
- 仓库：`P = R/product/energy-factory-art-p2-r2`。基线 `95fbad8f8618e8faf484a84250953a2674208abe`（feature/ui-design-pack-r9）→ 新分支 `feature/ui-r9g14-c2-locked-copy`，**commit `8345166fc6d6463d4af6dfeb9092939bdf897ad1`**。无 push、无 PR、无 merge。
- 只 `git add` 了 9 个本批文件（7 个 src + 2 个 tests），未用 `git add -A`/`.`，未 reset/checkout/清理；工作树原有的历史删除/未跟踪状态（含旧 `.uid`）原样保留。

标记：**已验证** = 本人运行测试或实测得到的结果；**推断** = 本人的解释，未单独验证；**需设计决定** = 留给设计/PM/统筹。

## 1. 逐项 before / after（行号：before 为 95fb，after 为 8345166f）

### C2-A03-LEVEL-TEXT：玩家可见的 `L{n}` 改为 `等级 {n}`，显示真实 level，不加 1

| 文件:行 (before→after) | before | after |
|---|---|---|
| formal_main.gd:2569→2572 | `价格 %d 金币（L0）`（建造预览） | `价格 %d 金币（等级 0）` |
| formal_main.gd:2618→2621 | `等级 L%d · 已付 %d 金币` | `等级 %d · 已付 %d 金币` |
| formal_main.gd:2645→2648 | 升级 tooltip `升级到 L%d · 费用…` | `升级到 等级 %d · 费用…` |
| formal_main.gd:2661→2664 | `价格 %d 金币（L0）`（建造信息） | `价格 %d 金币（等级 0）` |
| formal_main.gd:2729→2732 | 参数行 `["等级","L%d"]` | `["等级","%d"]`（标签已经是“等级”，见 §4-2） |
| formal_main.gd:2736→2739 | A-03 副标题 `已建设 · L%d · 状态` | `已建设 · 等级 %d · 状态` |
| formal_main.gd:2803→2806 | stats `["等级","L%d"]` | `["等级","%d"]` |
| formal_main.gd:2823→2826 | sub `L%d · 状态` | `等级 %d · 状态` |
| formal_main.gd:2910→2913 | 维修行 `…金币（L%d）…` | `…金币（等级 %d）…` |
| formal_main.gd:3322→3325 | 升级确认 `L%d→L%d` | `等级 %d→等级 %d` |
| formal_main.gd:3336→3339 | 热修确认 `设备：…（L%d）` | `设备：…（等级 %d）` |
| information_shell.gd:1323→1347 | DEV 列表行 `#id 名称 · L%d` | `#id 名称 · 等级 %d` |
| information_shell.gd:1329→1353 | 列表行 tooltip `· L%d ·` | `· 等级 %d ·` |
| information_shell.gd:1370→1394 | DEV-DETAIL“等级”行的值 `L%d` | `%d` |
| information_shell.gd:1381→1405 | `可升到 L%d` | `可升到 等级 %d` |
| information_shell.gd:1414→1438 | 目录 `（L0）` | `（等级 0）` |
| information_text.gd:129 | 设备详情文本 `· L%d ·` | `· 等级 %d ·` |
| information_text.gd:160 | 出售快照 `L%d ·` | `等级 %d ·` |
| reasons.gd:163 | `出售已升级设备 %s（L%d）` | `（等级 %d）` |

未改（见 §4）：information_shell.gd:1075→1099 RES 研究效果文案 `逐座等级上限 L%d`；econ.gd:202 内容校验诊断串（推断不是玩家可见文本）。

### 页标题（C2-RES-PAGE-TITLE / C2-CL-RES-LIST-TITLE / C2-CL-RES-LOCKED-TITLE / C2-DEV-LIST-TITLE）

information_shell.gd:914→921–925，917→928–930；新增 `_tech_locked()`（after 1043–1049）。

| 页 | before | after | 条件 |
|---|---|---|---|
| RES-ALERT | 研究 | **研究 · 告警** | `session.state=="halted"`（与运营页一样，告警优先） |
| RES-LIST | 研究 | **研究 · 列表** | 没有打开详情 |
| RES-LOCKED | 研究 · 详情 | **研究 · 锁定** | 未研究，且至少一项前置未完成（推断的判定口径，见 §4-4） |
| RES-DETAIL | 研究 · 详情 | 研究 · 详情（不变） | 其他详情 |
| DEV-LIST | 设备 | **设备 · 列表** | 没选设备、且不是空态 |
| DEV-EMPTY | 设备 | 设备（不变） | 空态不在本批，见 §4-3 |

页名依据：`pending-design-r9d8/sources/AUTHORING.json` pages[38–43] 的 name 字段。

### C2-CL-RES-CARD-STATUS-TEXT

information_shell.gd:1042→1064–1066：已研究、并且 catalog `effects.initial==true` 的科技（只有 T1-00）卡片末行由“已生效”改为“初始科技”。其他已研究科技仍是“已生效”，可研究、尚未满足的状态不变。没有硬编码 T1-00。

### 金额显示为金币图标+数值（C2-FLOW-REPAIR-MONEY 及 FLOW-ACTIVATE 扩展 / C2-REG-DETAIL-MONEY / C2-OPS-MONEY-VISIBILITY 的图标部分）

- `money_label.gd`（+follow_label）：新增可选开关 `follow_label`，打开后沿用标签自己的皮肤颜色和水平对齐（key/value 行是右对齐）。默认关闭，原有调用方（alert_body、确认框正文、LAY center_meta、扩建框）的表现不变。
- `price_button.gd`：把写死的前缀“确认购买 · ”改成 `prefix` 变量，默认值不变，扩建框行为不变。
- `confirm_dialog.gd`：ok_btn 改为 PriceButton。`open()` 只在 ok 文本以 `数字 金币` 结尾时拆成“前缀 + 金币图标 + 数额”，按钮的 `text` 仍是原来的权威明文。其他确认按钮（确认结束本轮、确认升级、确认删除图纸等）照原文字绘制。按扫描结果，只有“确认热修 · N 金币”和“确认启用 · N 金币”两处会走图标分支。
- `information_shell.gd`：`_row(…, money)` 和新增的 `_money_label`。改为 MoneyLabel 的有：REG 详情三行 rd_rows a/b/c（扩建费用、启用资金、当前资金 · 缺额）、REG 卡片副行 rd_sub（启用费）、OPS 三档电价 p0/p1/p2（显示“[图标] 0.050/电量”，与 OPS-DETAIL 效果图一致）、OPS 资金 cash_rows.coins。
- OPS 1280@150 首屏布局（P1 layout 部分）没有改动。

### C2-SHELL-125-Y

- 原因（已验证，实测）：1280@125 时品牌块自然高度为 45，TopRow 位于 y5、高 45，40 高的时间/金币/研究点块居中后落在 y7.5，取整为 7。150 时品牌高 50，块落在 y8。
- 修改：formal_main.gd:1806 后新增 `brand_box.custom_minimum_size.y = 48`（只在 125/150 的 `_apply_hz_shell` 中设置）。724 行重设皮肤时一并清零 y（`Vector2(roundi(160*s),0)`），避免离开 hz 外壳后残留。
- 实测 after（已验证，r9g14 记录）：1280@125 time [188,8,220,40]、coins [420,8,104,40]、rp [536,8,128,40]；1280@150 不变，分别为 [188,8,244,40] / [444,8,120,40] / [576,8,144,40]。副作用：125 时品牌块由 [16,5,160,45] 变为 [16,4,160,48]，品牌内容中心下移 0.5px（推断，肉眼不可辨）。

## 2. 测试与断言

### 原断言变更（只改与锁定规范冲突的；没有删除任何断言）

| 文件:行 | 原断言 | 新断言 | 依据 |
|---|---|---|---|
| tests/formal/ft10_layout_a1_runner.gd:293→294 | `hero_sub.text.begins_with("已建设 · L0 · ")` | `begins_with("已建设 · 等级 0 · ")` | r9-design-a3-response.md §7 第205行 `L0/L{n} → 等级 {n}`；finding-C2-A03-LEVEL-TEXT test_gap |
| tests/formal/ft10_layout_a1_runner.gd:306→307 | `body.text.contains("等级 L0")` | `body.text.contains("等级 0 · 已付")` | 同上 |

### 新增断言（都针对真实可见的消费者）

- `tests/formal/ui_r3_s1_runner.gd` 新增 `case_r9g14()`，在 spec 任务里调用，可用 `--case=r9g14` 单独运行。共 126 checks，覆盖：
  - G1 在等级 0 时的副标题、正文、升级 tooltip。真实 `submit("upgrade")` 之后显示“等级 1”，证明不加 1。
  - C1 参数行显示 ["等级","0"]。
  - 设备列表行显示“· 等级 n”，DEV-DETAIL 等级行的值为 1。
  - 地图和设备页所有可见 Label/Button 都不含 `L\d`。
  - 五个页标题，以及 halted 时的 RES-ALERT 标题。
  - T1-00 显示“初始科技”，T1-01 仍为“已生效”，所有未研究科技都不显示这两个词。
  - OPS 和 REG 的 MoneyLabel：明文透明，绘制文本不含“金币”。
  - FLOW-ACTIVATE 和 FLOW-REPAIR 按钮的 prefix/amount 正确、图标位于按钮内；FLOW-END 按钮保持原样。
  - 1280@125/150 三个块的 y8/h40。
- 截图矩阵逐变体检查：`_r9g14_info_checks()` 接入 `info_checks`，覆盖 RES-* 和 DEV-LIST 标题、初始科技、REG/OPS 金币绘制；`flow_checks` 新增 FLOW-REPAIR/FLOW-ACTIVATE 按钮的图标断言。r3s4 每个截图任务新增 63 checks。

### 运行结果（已验证）

本批开发期间在临时 runtime `/tmp/r9g14-scratch` 做了 headless 运行（结果副本见 `headless-presuite/`）：

| runner | checks | failures |
|---|---|---|
| ui_r3_s1 `--case=r9g14`（修 125 之前） | 126 | 3（125 y7，已修） |
| ui_r3_s1 `--case=r9g14`（修复后） | 126 | 0 |
| ui_r3_s1 spec | 819 | 0 |
| ft10_layout_a1 | 1026 | 0 |
| ft05_runner（含“仅升级 #1”确认） | 2642 | 0 |

完整 suite 命令：`python3 docs/formal-art/ui_layout_run.py suite-r3r9g14 --suite --split-r3-shots --run-root docs/verification/evidence/ui-layout/r3s1`

- 目录：`P/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14/`（新建目录，没有覆盖旧证据）
- `final-integrity.json`：sha256 `fc993c44ff54108d7ce9c3f0d1c94b6d2acf74112897859bc2bd6e578d509639`。结果 **pass=true，source_unchanged=true**，head=8345166f。
- 28 个子运行全部 exit 0、failures 0、error gate pass，合计 69,232 checks。`no_settings_files=false` 仅因为隔离的 Godot editor_settings-4.7.tres，与 r9g11-capture2 基线相同。
- 与基线 suite-r3r9g11-capture2 对比：
  - r3s1：695→819（+124 新增）。
  - r3s4-shot 各 +63（5301→5364，5357→5420）。
  - ft07ui：20272→20347（+75）。增量全部来自 `NAV-confirm-research` 轮询类检查的次数（328→343 次 × 5 个名称），都通过。推断与运行时序有关，与断言改动无关。
  - 其余子运行计数相同。

| job | exit | checks | failures |
|---|---|---|---|
| import | 0 | – | – |
| spec | 0 | 461 | 0 |
| a1 | 0 | 1026 | 0 |
| art | 0 | 337 | 0 |
| matrix | 0 | 3381 | 0 |
| ft03ui | 0 | 206 | 0 |
| ft07ui | 0 | 20347 | 0 |
| help | 0 | 660 | 0 |
| settings | 0 | 143 | 0 |
| tutorial | 0 | 225 | 0 |
| notify | 0 | 137 | 0 |
| pages | 0 | 52 | 0 |
| details | 0 | 56 | 0 |
| sale | 0 | 319 | 0 |
| firstrun | 0 | 44 | 0 |
| matrix-shot | 0 | 3559 | 0 |
| a1-shot | 0 | 964 | 0 |
| firstrun-shot | 0 | 39 | 0 |
| r3s1 | 0 | 819 | 0 |
| r3s1-shot-1280-day/night | 0 | 3578 / 3447 | 0 |
| r3s1-shot-1920-day/night | 0 | 3432 / 3297 | 0 |
| r3s4-shot-1280-day/night | 0 | 5364 / 5364 | 0 |
| r3s4-shot-1920-day/night | 0 | 5420 / 5420 | 0 |
| r3s5-zh | 0 | 1135 | 0 |

## 3. 新截图

- 受影响的 15 页（A-02/A-03/A-05、RES-LIST/DETAIL/LOCKED/ALERT、DEV-LIST、FLOW-REPAIR/ACTIVATE、REG-DETAIL/LOCKED、OPS-LIST/DETAIL/ALERT），每页 1280/1920 × 100/125/150 × day/night 共 12 张，合计 180 张。
- 完整路径和 sha256 清单：`R/research/2026-11-07-r9g14-claude-dev-batch1/screenshots.json`（sha256 `3af138d9d84bfc53b2e949fb4a24bdb8334edc5b3e87b2be4b8cb9bb3d9fdf33`）。
- 代表图如下：

| 路径 | sha256 |
|---|---|
| P/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14/jobs/r3s1-shot-1280-day/screens/A-03-1280x720-125-day.png | a3dff4d083e6ccaf45743f66575b0ed11be570f400bf36e7439a6da6ba1b278d |
| …/r3s1-shot-1280-day/screens/A-05-1280x720-125-day.png | 33477612bc4581c1fb67743c17d70a4a7583c3b65b6b73b9764fe6185ad44522 |
| …/r3s4-shot-1280-day/screens/RES-LOCKED-1280x720-100-day.png | cfff92ad096821fb79661501210842604872838d88e8279e778ddb8089533c86 |
| …/r3s4-shot-1280-day/screens/RES-ALERT-1280x720-100-day.png | fb3b6c2116d34c292bb3d22d725ecd8f8c853fc1b1206b1b120a59e282ff4917 |
| …/r3s4-shot-1280-day/screens/DEV-LIST-1280x720-100-day.png | db33ca31a73acf11181a7f443fe429cb0dababf77e67a0cf3570e2c6399f2417 |
| …/r3s4-shot-1920-day/screens/FLOW-ACTIVATE-1920x1080-100-day.png | 2d8ddb302b1a6f6c80c80b6eb43a84fce4e3e6f98889d12cec5e3fb3f8f0c54e |
| …/r3s4-shot-1920-day/screens/REG-DETAIL-1920x1080-100-day.png | c0224a44b2922754032401f40838d753519aefb9ed05c197af5653802593b1d8 |
| …/r3s4-shot-1280-night/screens/OPS-DETAIL-1280x720-150-night.png | 2d1debd36130abcf32962f78f1aa1f88f9d75c2f14bc7d6d90d8ce84633f811f |

本人只抽看了 REG-LOCKED 100、OPS-DETAIL 100、FLOW-REPAIR 125、RES-LIST 100 四张，作为工程自检：标题、“初始科技”、金币图标、“等级 0”都按预期显示。**这不是 A3 视觉验收**，A3 复验由独立会话进行。

## 4. 未做项 / 需设计决定

1. **需设计决定**：RES-DETAIL 的研究效果文案 `逐座等级上限 L%d…`（information_shell.gd:1099）仍显示“L1”。它属于 C2-CL-RES-DETAIL-COPY（文案扩写待设计确认），直接替换会得到“逐座等级上限 等级 1”，所以没有改。
2. **需设计确认（推断口径）**：在已有“等级”标签的 key/value 行（选中参数卡、selected_detail stats、DEV-DETAIL 等级行），值显示为 `{n}`，整行读作“等级 0”，以免出现“等级 等级 0”。其余行内文本都用“等级 {n}”。
3. **需设计决定**：DEV-EMPTY 的标题仍是“设备”。AUTHORING 页名是“设备 · 空态”，但本批只授权了 DEV-LIST，所以没有改。
4. **需设计确认（推断口径）**：“研究 · 锁定”的判定为“未研究且有前置未完成”。T1-01 这类前置已完成、只差研究点的科技仍算“研究 · 详情”。halted 时无论是否打开详情都显示“研究 · 告警”，这与运营页“告警优先”的规则一致。
5. **未纳入本批（需设计决定是否全局图标化）**：以下文本仍是“N 金币”文字形式：
   - REG-LOCKED 原因行“还差 1008 金币”（Reasons 文案）
   - OPS 明细事件行“售电收入 1.2 金币”
   - 选中面板按钮“热修…（120 金币 · 10 秒）”
   - 建造面板“价格 N 金币（等级 0）”
   - 区域卡“实绩 … 收入 … 金币”

   对应 finding 没有点名这些位置，所以没有扩大范围。
6. 任务明确排除的项目都没有改动：
   - 32 项 LAY/DEV 首屏几何
   - C2-CL-RES-DETAIL-SPLIT、BACKCHIP、CARD-WEIGHT
   - FLOW-END-MODAL-STYLE、STATE-BANNER-GEOMETRY、FIT-BUILD-GRAY、A03-RISK-PATH-CLIP、DEV-SHARED-ACTION
   - OPS 1280@150 首屏布局、OPS-CLOCK-SPLIT
   - RES-ALERT 重试按钮（保留）
   - RES/FLOW-END 文案扩写
   - COVER125/150、600 字体、地貌/G1
7. 风险说明（推断）：所有 ConfirmDialog 的 ok_btn 现在都由 PriceButton 自绘前景文字，颜色取 primary 的 #241C12，禁用态取 #C4B28E，与 R3.primary 的 C_PRIMARY[2] 和 C_PRIMARY_OFF[2] 相同。完整 suite 通过，但原生交互（真实焦点、悬停）没有验证。
8. 没有做原生/固定包运行，所有原生门槛仍然保留。

## 5. GUI 窗口登记与释放

- 登记：2026-11-07T08:50:41+08:00，截止 09:50:41（≤60 分钟）。已追加到 `R/tasks/GUI-RELAY-R9G6-A3-20261104.md` 末尾。登记前完整 ps 1137 行，Godot/Energy Factory matches=0（`gui-window-start-full-ps.txt`）。开工时另有一次预检（`gui-preflight-full-ps.txt`，1120 行，matches=0）。
- 释放：2026-11-07T09:17:37+08:00。suite 正常结束后，完整 ps 1023 行，matches=0（`gui-release-full-ps.txt`），并已在 relay 追加释放记录。
- 没有中途终止任何子运行。没有运行或复用 baseline-import-r1，没有触碰 native-run-01、save 或 writer.lock，没有启动固定包原生窗口。

## 6. 下一步

统筹核对产物 → 独立 Claude 会话（未参与实现）对受影响页做 A3 静态复验 → 统筹做限定终验。§4 中的 1–5 项由设计/PM 决定。
