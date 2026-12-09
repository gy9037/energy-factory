# FT-10 S：会话级设置 UI（执行报告，review）

状态：**review**。执行者不自我验收；不关闭 FT-10/M2；不写 V10-06/V10-07、设置持久化、§7.3 或 M2 通过。本片只做会话级设置 UI／入口、UI 缩放 100/125/150、主题 auto/day/night，以及 H12/H13 已实现项的锚；设置文件不读不写，持久化留 FT-11（U2=A）。

## 1. 身份

| 项 | 值 |
| --- | --- |
| 派工 | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/tasks/FT10-S-session-settings-dispatch.md` |
| 用户决定 | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/decisions/2026-10-22-u2-settings-session-only.md`（U2=A） |
| 执行者 | OpenCode DeepSeek（`ollama-cloud/deepseek-v4.1-flash:1017`），Claude Code 429 时的临时替代；session ID 执行者侧不可见，记为未知；唯一主要执行者 |
| 分支／起点 | `feature/ft10-s-session-settings`，自 r2 验收 HEAD `2da69b1d` 新建 |
| 提交 | `4656101a` feat（面板／入口／应用／帮助锚）→ `550271d1` test（S runner、H 锚期望）→ docs 提交（本报告、交接、受保护 run、变异证据）。无 push／PR／merge |
| 时间 | 2026-10-22 15:26 CST 开工；16:00 CST 左右完成实现与回归；受保护 run UTC 07:52–08:01；约 40 分钟，未触 1.5h 检查点／3h 上限；无中断、无 WIP 提交 |
| 工作目录 | `P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2` |

## 2. 范围与语义

- **仅本会话**：设置面板可改当前会话的 UI 缩放与主题，立即生效，不写盘；重启回启动默认。面板逐字显示“本版本设置仅本次有效，未保存；持久化将在后续版本提供。”
- **优先级**：显式本会话选择 > 启动参数 `--ui-scale`/`--theme` > 默认。用户选“自动”会清掉本会话的启动主题 CLI 初值（合同 §7.4 的“恢复自动”语义）；重启不会保留该清除，CLI 仍按下次启动参数生效。
- **不读不写设置文件**：没有 `SettingsStore`、`settings-*.cfg`、pending、分代、损坏／future／跨 PID、`user://` 或默认根回退。设置面板源码与宿主设置代码不出现 `FileAccess`/`DirAccess`/`ConfigFile`/`user://`/`.cfg`/`settings-` 路径。
- **未实现项不伪造**：减弱动态、窗口模式、快捷键查看明示“本版本未接入”；`settings/display|motion|keys|save` 仍 `NOT_FOUND`。12 档主题、首次玩家、新窗口模式、reduced_motion 均未做。

## 3. 改动

### 3.1 产品（`4656101a`，3 文件）

| 文件 | 内容 |
| --- | --- |
| `src/formal/ui/settings_panel.gd`（新，184 行） | 模态面板：标题、会话提示、界面缩放 100/125/150、主题 自动（本地时钟）/白天/夜间、当前值与来源、恢复默认（本会话）、关闭（Esc）；无文件 IO、无命令、不碰 world |
| `src/formal/formal_main.gd`（+197/−?） | 状态栏“设置…”入口；`_open_settings` 只在有世界、无其它模态、地图输入 IDLE 时打开；`set_ui_scale` 立即覆盖主题字体／地图 HUD／建造菜单／选择面板／扩建框／布局草稿；主题优先级与 `_theme_mode_now`；`_settings_returned` 焦点返回；`_top_modal` 层叠；恢复卡在设置之上时先关恢复卡；settings 帮助锚解析与定位 |
| `src/formal/ui/help_panel.gd`（20 行） | H12/H13 正文改为“会话级设置；持久化尚未接入”；H13 增加 `settings/ui_scale` 锚；`settings/theme`/`ui_scale` 锚标签为“本版本会话内”，其余设置锚为“本版本未接入”；未接线原因文案改为“设置页本版本未接入该项” |

不改经济、五 JSON、schema、合同、`project.godot`/场景、旧证据；`git diff --stat 2da69b1d..550271d1` 只有上述 3 个产品文件 + 2 个测试文件。

### 3.2 帮助锚

- `settings/ui_scale`：解析为 `{page: settings, key: settings/ui_scale}`；从地图或 H13 定位时打开设置面板并聚焦当前缩放档按钮。
- `settings/theme`：同上，聚焦当前主题按钮（H12 第一个锚）。
- `settings/display|motion|keys|save`：仍 `NOT_FOUND` + `SETTINGS_NOT_WIRED`，不打开面板、不选邻机；H13 同时保留 `settings/keys` 作为“未接入”示例。
- H12/H13 正文保留 `06:00–18:00`、`1440`、`尚未接入` 等既有事实关键词，H 的旧正文断言仍通过。

### 3.3 测试（`550271d1`，2 文件）

`tests/formal/ft10_s_runner.gd`（新，526 行，140 checks）覆盖：

- OPEN：入口、顶层、焦点、会话提示、未接入项、只读（world 字节／seq／选择／输入／cash／observations／tutorial 不变）、Esc 返回。
- SCALE：100/125/150 对主题字体、地图 HUD、菜单／面板宽度、扩建框、布局草稿同时生效；面板值与来源；世界不变；面板在窗口内、标签不裁切。
- THEME：启动 `--theme=night` → 面板白天 → 自动（清 CLI、随本地时钟）→ 夜间；`05/06/17/18` 边界；地图／布局／B04 主题同步；世界不变。
- DEFAULT：150%/night → 恢复默认 → 100%/auto，来源标注，世界不变。
- NOFILE：完整 save root 文件树（名字+SHA256）前后相同；save root 与默认根无 settings／`.cfg` 名；面板源码无文件 API／设置路径；world/seq 不变。
- MODAL：设置不在确认、扩建框、布局草稿、恢复卡、教程面板、信息页之上打开；建造／移动中拒绝；设置打开后弹出的恢复卡画在其上，Esc 先关恢复卡再关设置。
- FOCUS：Tab/Shift+Tab/方向键留在设置内；T 不穿透；F1 在设置上开 H13 帮助，Esc 先关帮助再关设置。
- ANCHOR：H12 `settings/theme`、地图 `settings/ui_scale`、H13 `settings/ui_scale` 均打开并聚焦；四个未接线锚 NOT_FOUND；标签与正文措辞。
- GEOM：1280×720@100、1280×720@150、1920×1080@150 离屏 SubViewport；面板／按钮在窗口内，标签不裁切；`--job=shots` 3 张 PNG。

`tests/formal/ft10_h_runner.gd`：H-bodies 改用 `resolve_anchor` 断言 `settings/ui_scale`/`theme` 已接线、其余四个仍 `NOT_FOUND`（不再请求锚以免侧开面板）；H-anchor 在离开设备页后定位 `settings/ui_scale`/`theme`，确认焦点键、只读与 Esc 关闭；`not_found` 状态快照加入设置面板可见性。原非设置锚断言未动。

## 4. 验证

### 4.1 受保护全量 run（判据）：`docs/verification/evidence/ft10/run-20261022T0752Z-s`

快照 `550271d14f54e82a877b14c93b59706ab8761fea`（`tests_commit_is_head: true`）；驱动由 artp2b28 `ft10_run.py` 复制，只改 docstring 首行、canary 文案、`P2_DELTA` 加 `ui/settings_panel.gd`、新增 S／parse-s／sshot 三项；guard `9c969b4d…`、155 source-equal 与 697 纹理缓存沿用。prepare → 16 parse → 23 headless → 6 LIFE → 15 窗口 → final，一引擎串行，UTC 07:52–08:01。[已验证]

- final **PASS**：60 个结果精确集合（16 `PASS (compile only)` + 44 `PASS`）；`input_unchanged`、`defaults_identical_to_baseline`、`watched_os_paths_identical_to_baseline`、`home_canary_pass` 全 true；`declared_failures`／`superseded` 均 null。
- 44 个运行 job 合计 **28,273 检查／0 失败**。本片：`s` 140/0、`sshot` 27/0；相邻：`h` 660/0、`t2` 198/0、`art` 210/0、`artshot` 364/0、`ft07ui` 19,779/0、`m1` 766/0；完整逐 job 见 `final-integrity.json` 与各 `*-result.json`。
- 122 个 process gate 全 `games: []`（prepare + 60 个 before + 60 个 after + final；无并发引擎）。
- 78 张 PNG：75 张证据截图（含本片 3 张 S）+ `source/` 内 3 张项目原图；S 三张为 1280×720@100、1280×720@150、1920×1080@150。
- `SHA256SUMS.json`：2,773 个文件，逐文件重算 0 不符／0 缺失；manifest SHA256 `97c877d0ba09e0da4eabc21063e26b042ec1428ec9c5762f3c155dff3d9d0c78`；排除 `source/`、`inputs/`、`.godot`、`__pycache__`、符号链接及自身。
- 引擎：Godot 4.7.2.stable.official.ed1daf0bf（二进制 SHA `c7cccbf8…`）；主机 MacBookPro18,2 / macOS 15.7.4。

与 artp2b28（28,168/0、57 结果）差异：+3 结果（S headless、S shots、parse-s）、净 +105 检查；其中 S +167、H +8 为新增断言，`ft07ui` 19,909→19,779（历史波动区间 19,449–19,854 内），其余 job 的计数随既有波动；全部 0 失败。

### 4.2 开发期复核（非判据）

- S 开发期 140/0；S shots 27/0；H 660/0；t2 198/0；art 210/0；ft09_b04 210/**1** 为既有 `outline and rotorless canvas = building canvas`（r2 报告已记录，非本片），ft09 不在受保护 42/44 job 集。
- 目视 1280×720@100/@150、1920×1080@150 三张 S 截图：面板完整、按钮可达、正文不裁切；150% 下状态分三行显示，无横向压字。[目视，非审美签字]

### 4.3 边界与旧证据

- `git diff --name-only 2da69b1d..550271d1 -- docs/verification/evidence` 为空（docs 提交前）；旧 r2/T2/art run 文件未改。
- `git diff --name-only 2da69b1d..550271d1 -- content project.godot export_presets.cfg formal_main.tscn` 为空；五 JSON／schema／场景／合同 0 改动。
- 运行前后 save root 全树 hash 相同；默认根无 settings／`.cfg` 名；设置面板源码无文件 API／路径 token。方法为“目录快照 + 源码 token 扫描”，不是 syscall 级 open trace（见 §6）。

## 5. 变异负控

`docs/verification/evidence/ft10/run-20261022T0752Z-s-mutations/`；每个变异是受保护快照 source 的一份拷贝 + 单点补丁，跑 S runner headless；基线 `s` 140/0。四个变异均 exit 1，失败由断言而非仅 SCRIPT ERROR 捕获。

| 变异 | 补丁 | 结果 | 被谁抓住 |
| --- | --- | --- | --- |
| M1 settings 写盘 | `settings_panel.refresh` 写 `user://settings-1.cfg` | 140/**6** | 默认根 settings 名前后断言、`FileAccess`/`user://`/`.cfg`/`settings-` 源码断言 |
| M2 settings 路径 open | `_ready` 调 `DirAccess.open(user root)` | 140/**2** | `DirAccess`/`user://` 源码断言 |
| M3 UI scale 不生效 | `set_ui_scale` 在 `ui_scale = s` 后提前 `return` | 140/**4** | 125/150/100 应用断言、恢复默认断言 |
| M4 H12/H13 锚仍 NOT_FOUND | `resolve_anchor` 的设置分支恒 false | 140/**4** | H12 主题锚、地图 scale 锚、H13 scale 锚、焦点断言 |

说明：M3 第一次尝试在旧 runner 中因 `fm.theme` 为 null 触发 SCRIPT ERROR，只跑出 121 checks/0 failures；据此把测试改为安全读取 `font_size()`（null → -1），并重做快照 `550271d1` 与受保护 run；早期 `b95175f9` 准备目录已删除，未作为判据。SCRIPT ERROR 本身不算“干净抓住”。

## 6. 未做／未验证

- 按派工不做：`SettingsStore`／持久化／`settings-*.cfg`／pending／分代／损坏／future／跨 PID／12 档主题／reduced_motion／新窗口模式／首次玩家；不改经济、五 JSON、schema、合同、旧证据；不 push/PR/merge。
- 未做：`settings/display`（显示相关未实现）、`settings/motion`、`settings/keys`、`settings/save`；设置面板无专用键盘快捷键（只有状态栏入口；F1 帮助可在设置上打开）。
- 未验证：Windows；物理 1920 显示器与系统 DPI（截图均为离屏 SubViewport）；真实跨小时自动主题切换（只测 `theme_for_hour` 边界与每秒 `_apply_theme` 路径）；运行时改缩放后再打开帮助／教程／确认框／信息页的逐一几何（设置不与这些模态共存；启动 150% 的这些面板由既有 H/T1b/FT-08 run 覆盖）；用户 1x 目视与审美签字。
- 方法限制：无 syscall 级 open 追踪；以完整 save-root 树 hash、默认根名字扫描、面板/宿主源码 token 扫描三者合并为“无设置文件/路径”的工程证据。

## 7. P1／P2／P3

- **P1：0（本片范围）。**
- **P2（跟踪，不阻塞本片接受）**：
  1. **H14 仍写“已知限制：设置页尚未接入。”** 与 S 已接入的设置面板矛盾。派工只要求更新 H12/H13；该句是 T2-fix 的精确断言（h/t2 各一处），本片未改以免越界推翻已验收文案。建议 PM 在 T2-fix 后续小片改为“设置仅本次会话有效，持久化未接入”，同步两处精确断言。
  2. **“无 settings 路径 open”只有静态/快照证据**，不是内核级 open trace；若 PM 要求更强证明，可在后续安全测试片加 syscall 探针，不在本片伪造。
- **P3（记录）**：
  1. 设置面板只在 idle 地图打开，打开期间游戏不暂停（只挡 UI 输入）；这是本片选择，未写“暂停”承诺。
  2. 面板“来源”文案（启动参数／本会话设置／默认）是 UI 文案，不持久化、不作为合同字段。
  3. 主题自动每秒重查一次（既有 `_process`），未测真实整点跳变。
  4. 状态栏新增入口后，1280@150 状态栏仍显示四个按钮；未单独锁状态栏不换行/不裁切的断言（S 几何只锁面板）。
  5. H runner 的 settings 锚测试从 `request_anchor` 改为 `resolve_anchor`（body 阶段避免侧开面板）；成功路径由 S runner 的 `request_anchor` 覆盖。

## 8. 声明与下一步

- 本报告只声明 **FT-10 S 会话级设置 UI** 的实现与回归；**不**声明设置持久化、`SettingsStore`、`V10-07`、§7.3 分代/损坏/并发、12 档主题、首次玩家、Windows、物理 1920、性能、M2 或 FT-10 完成。
- 下一步：PM（Codex）首验 → 统筹复核；随后 12 档＋首次玩家。P2-1 的 H14 文案由 PM 决定是否另立小片；本分支不 push、不合并，用户对当前 SHA 的批准与协调者合并仍必需。
