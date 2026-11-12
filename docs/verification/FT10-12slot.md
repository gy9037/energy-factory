# FT-10 12 档 UI 矩阵（执行报告，review）

状态：**review**。执行者不自我验收；不 push／PR／merge；不关闭 FT-10/M2；不写 V10-01..10 通过。本报告只覆盖派工 `R/tasks/FT10-12slot-dispatch.md` 的 12 档矩阵（test-only 优先）；首次玩家、设置持久化、save layer、Windows、物理 1920／系统 DPI、性能、T1b 键盘入口、H P2-3/P2-4 均未做。

## 1. 身份

| 项 | 值 |
| --- | --- |
| 派工 | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/tasks/FT10-12slot-dispatch.md` |
| 执行者 | OpenCode／DeepSeek（`ollama-cloud/deepseek-v4.1-flash`）；session ID 执行者侧不可见，记为未知；唯一执行者 |
| 分支／起点 | `feature/ft10-12slot`，自 T2 P3＋H14 限定终验 HEAD `04db4176` 新建 |
| 测试提交 | `4f83a3c0` test（新增 `tests/formal/ft10_12slot_runner.gd`，576 行；无产品改动） |
| 受保护 run | `P/docs/verification/evidence/ft10/run-20261022T0942Z-12slot`（快照 `4f83a3c0`） |
| 时间 | 2026-10-22 17:42–17:55 CST（UTC 09:43:46–09:55:00）；引擎墙钟合计 589.2s；未触 2h 检查点／4h 上限；无中断、无 WIP 提交 |
| 产品基线 | `c231d27f`；`04db4176..4f83a3c0` 产品文件 0 diff，P2_DELTA 不变 |

## 2. 范围与实现

新增一个测试 runner，继承既有 S/H/T1b 测试链，只读真实 `FormalMain`／`Session`：

- `P/tests/formal/ft10_12slot_runner.gd:40`：1280×720／1920×1080 × UI 100／125／150 × day／night 共 12 档；每档做两段：
- `entry_case`（`:296`）：全新存档的教程入口卡；打开 S 设置面板，点 100／125／150、day／night、恢复默认，再回到目标档；按 Esc 关闭。缩放／主题都走 `SettingsPanel.scale_buttons/theme_buttons -> _on_settings_scale/_on_settings_theme` 的真实会话路径，不直接改主题常量。
- `tour_case`（`:341`）：TUT-08 完成档；教程面板复看、滚动到复看底部、六个“定位：区域页 · Fxx”全部在滚动视口与窗口内且可点；按 F06 定位到区域页并检查焦点。随后：
  - 帮助 H01–H14 逐篇（正文逐字与 `HelpPanel.BODIES` 比对、H14 另含已保存进度行、无裁切、正文在视口内、锚按钮在窗口内）；
  - H13 `settings/ui_scale`、H12 `settings/theme` 定位到设置面板并聚焦对应行；H06 `region.field/F01` 定位到区域页；
  - 模态仲裁：信息页／布局草稿／升级确认／恢复卡各一例，另加“帮助叠教程面板”“帮助叠设置面板”的 Esc 栈；
  - 顶栏与状态栏逐控件：在窗口内、文字不裁切、无横向溢出、同一行不重叠（`:155`／`:174`）。

runner 只写 `--scratch`、`--out` 与 `--screens`；截图仅在 windowed `--job=shots` 下写。没有 `SettingsStore`、设置文件、save layer 或产品谓词改动。

## 3. 12 档矩阵结果

`ft10m-01`（headless）**3,001 checks／0 failures**；`ft10mshot-01`（windowed）**3,063 checks／0 failures**。每档 5 张 PNG：settings、entry、tutorial、locate、help，共 **60 张**。

| 档位 | 设置面板 box | 教程滚动 bottom/max | 六定位 on-screen | 帮助 H01–H14 | 顶栏/状态栏 clipped·overflow·overlap | 图 |
| --- | --- | --- | --- | --- | --- | --- |
| 1280x720-100-day | 760×388，clip 0 | 375/829 | all | 14/14，clip 0 | 0·0·0 / 0·0·0 | 5 |
| 1280x720-100-night | 760×388，clip 0 | 375/829 | all | 14/14，clip 0 | 0·0·0 / 0·0·0 | 5 |
| 1280x720-125-day | 950×444，clip 0 | 423/973 | all | 14/14，clip 0 | 0·0·0 / 0·0·0 | 5 |
| 1280x720-125-night | 950×444，clip 0 | 423/973 | all | 14/14，clip 0 | 0·0·0 / 0·0·0 | 5 |
| 1280x720-150-day | 1140×510，clip 0 | 603/1135 | all | 14/14，clip 0 | 0·0·0 / 0·0·0 | 5 |
| 1280x720-150-night | 1140×510，clip 0 | 603/1135 | all | 14/14，clip 0 | 0·0·0 / 0·0·0 | 5 |
| 1920x1080-100-day | 760×388，clip 0 | 375/829 | all | 14/14，clip 0 | 0·0·0 / 0·0·0 | 5 |
| 1920x1080-100-night | 760×388，clip 0 | 375/829 | all | 14/14，clip 0 | 0·0·0 / 0·0·0 | 5 |
| 1920x1080-125-day | 950×444，clip 0 | 395/973 | all | 14/14，clip 0 | 0·0·0 / 0·0·0 | 5 |
| 1920x1080-125-night | 950×444，clip 0 | 395/973 | all | 14/14，clip 0 | 0·0·0 / 0·0·0 | 5 |
| 1920x1080-150-day | 1140×510，clip 0 | 435/1135 | all | 14/14，clip 0 | 0·0·0 / 0·0·0 | 5 |
| 1920x1080-150-night | 1140×510，clip 0 | 435/1135 | all | 14/14，clip 0 | 0·0·0 / 0·0·0 | 5 |

- “bottom”为滚动到底后的 `scroll_vertical`；“max”为 `get_v_scroll_bar().max_value`。1280 与 1920 的页面高度不同，故底部值不同。
- 每档 settings panel 的 8 个按钮（100/125/150、auto/day/night、恢复默认、关闭）全部在窗口内；教程面板的“跳过全部引导／关闭”在窗口内；帮助的“标记已阅读／关闭（Esc）”在窗口内。逐控件 rect、scroll clip、focus、裁切记录见 `ft10mshot-01/matrix.json`。
- 1280@150 重点：顶栏折行后仍在窗口内，状态栏四个入口（教程／帮助／设置／通知历史）不压字、不横向溢出；所有档位的 `clipped`／`overflow`／`overlap` 均为 0。

### 3.1 截图与几何

`ft10mshot-01/shots.json` 列出 60 条：tag、绝对路径、SHA256、尺寸、UI 百分比、面板 box、scroll clip、焦点前后、裁切列表。逐档几何另存于 `matrix.json`。人工目视抽样：1280@100/150、1920@100/150 day/night 的 settings、entry、tutorial、locate、help；面板完整、按钮可达、正文未被压字。此为主观目视，不是审美签字。

### 3.2 模态／焦点／Esc

每档都通过：

- 设置：打开时焦点在当前缩放行；切 125/150 与 day/night 后状态行显示“本会话设置”；恢复默认回 100%＋auto；Esc 只关设置并把焦点还给地图。
- 教程：入口卡在 F01，文本不裁切；面板打开时焦点在“关闭”；Esc 只关面板并回到地图。
- 复看：TUT-08 显示“导览已阅”、目标、导览说明与 22/16/6 导览；滚到底后六个定位按钮全部 on-screen 且可点；F06 定位后复看关闭、区域页打开、焦点 `page/region/F06`。
- 帮助：H01–H14 正文逐字；H13/H12 的设置锚打开设置并聚焦对应行；H06 锚打开区域页；Esc 关闭帮助并把焦点还给来源（地图／页面／布局／确认／教程／设置）。
- 仲裁：信息页、布局草稿、升级确认、恢复卡各一例；恢复卡在帮助之上时 Esc 先关卡再关帮助；帮助叠教程面板、帮助叠设置面板均只关最上层。

### 3.3 NOFILE／只读

每档前后均断言：

- `world` payload、`seq_hw`、cash events 数、`observations.publication_id`、tutorial view 全相等；
- 保存目录完整树（名字＋SHA256）不变；
- 保存目录与默认根无 settings／`.cfg` 名；
- `settings_panel.gd` 不含 `FileAccess`／`DirAccess`／`ConfigFile`／`user://`／`.cfg`／`settings-`；`formal_main.gd` 不含设置文件路径。

## 4. 受保护全量 run

`P/docs/verification/evidence/ft10/run-20261022T0942Z-12slot`

- 快照 `4f83a3c009e4e6caf70ad7db1ece4deed59a38dd`；`tests_commit_is_head: true`；base `04db4176`；产品基线 `c231d27f`，无 overlay。prepare PASS：156 源文件等于快照、697 texture cache、guard `9c969b4d…`、HOME canary。
- 顺序 prepare → 17 parse → 24 headless（含 `ft10m`）→ 6 LIFE → 16 windowed（含 `ft10mshot`）→ final；同一时间一个引擎；UTC 09:43:46–09:55:00。
- **final PASS**：63 个结果精确集合（17 `PASS (compile only)` ＋ 46 `PASS`）；`declared_failures`／`superseded` 均 null；输入未变、defaults／watched OS 路径与基线相同、HOME canary 通过。
- 46 个实跑 job 合计 **34,462 checks／0 failures**。本片：`ft10m` **3,001/0**、`ft10mshot` **3,063/0**；相邻：`s` 140/0、`h` 660/0、`t2` 218/0、`art` 210/0、`ft07ui` 19,844/0、`m1` 766/0。逐 job 见各 `*-result.json` 与 `final-integrity.json`。
- 135 张 PNG（本片 60＋既有 job 75；另有 `source/` 内 3 张项目原图）。
- `SHA256SUMS.json`：**2,947 条目／140,749,802 文件字节／manifest SHA256 `4890300dbc543925c4ae19833f03f7a13046b4fe806a955b633bec0c9b63df8a`**；逐文件重算 **0 missing／0 mismatch／0 extra**。排除 `source/`、`inputs/`、`.godot`、`__pycache__`、symlink 及自身。
- 引擎：Godot 4.7.2.stable.official.ed1daf0bf。

### 4.1 旧证据 0 diff

`git diff --name-only 04db4176 -- docs/verification/evidence` 为空（受保护 run 与 docs 提交前）；旧 run／旧截图／旧 SHA256SUMS 无 tracked 修改；本 run 只新增 `run-20261022T0942Z-12slot/`。产品 diff：`git diff --name-only 04db4176..4f83a3c0 -- src/formal content project.godot export_presets.cfg formal_main.tscn` 为空。

### 4.2 测试夹具修正（未改产品）

开发期首次 runner 把布局草稿的 Esc 误当作“可关闭”，得到 3,001/108；产品按既有 D02 语义“Esc 在布局空闲态不关闭草稿”，改用“关闭”按钮后 3,001/0。该失败全部来自同一夹具误判级联，不是产品缺陷；失败发生在受保护 run 之前，未作为正式证据保留。runner 只做 test-only 修正，产品代码 0 改动。

## 5. 未做／未验证

- 按派工不做：首次玩家（U1/U3 未定）、设置持久化／SettingsStore、save layer、Windows、物理 1920／系统 DPI、性能／24h、T1b 键盘入口、H P2-3/P2-4、`help/progress`、信息页 toast、经济／五 JSON／schema／合同改动。
- 截图是离屏 SubViewport／windowed 引擎的真实渲染与 `push_input` 合成的焦点路径，不是物理显示器、真实鼠标或人工审美审查；主题 day/night 为面板真实切换，未验证真实整点跳变。
- 12 档的“主题”在每档开始时经设置面板切换；未覆盖“先开面板再缩放时所有其他模态同时重排”的组合（设置面板不能与这些模态共存，S 已记录）。
- 未做 Windows、物理 1920、系统 DPI、长时间经营、恢复批、save layer；未重跑 S/H/T2/T1b 的变异全集。
- 未自我验收；不宣布 FT-10／M2 或任何 V10 项通过。

## 6. P1／P2／P3

- **P1：0。**
- **P2：0。**
- **P3（记录，不阻断）**：
  1. 12 档矩阵以 5 张代表图/档记录；H01–H14 的逐篇正文断言在 `matrix.json`，未对 14 篇各出一张 PNG（控制证据体积）。
  2. 焦点“可见”以窗口矩形与 `is_visible_in_tree()` 判定；不是物理焦点高亮像素断言。
  3. `ft07ui` 等既有 job 的检查数随运行时长波动；比较历史 run 时按同组区间看，本片不把波动当行为差异。
  4. 开发期夹具误判（布局 Esc）已记录在 §4.2；正式 run 的 runner 为修正后版本。

## 7. 下一步

1. PM（Codex）首验：读 `tests/formal/ft10_12slot_runner.gd` 的 `apply_settings`／`entry_case`／`tour_case`，以及 `ft10mshot-01/matrix.json`、`shots.json`、`ft10m-01-result.json`、`ft10mshot-01-result.json`、`final-integrity.json`、`SHA256SUMS.json`。
2. 统筹终验；通过后再由用户批准当前 SHA 与协调者合并。本分支不 push、不合并；不关闭 FT-10/M2。
