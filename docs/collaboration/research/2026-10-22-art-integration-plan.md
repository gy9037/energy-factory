# 美术剩余素材接入方案（PM 只读确认）

- 时间：2026-10-22（Asia/Shanghai），30 分钟时间盒内。
- 身份：Energy Factory / reactor-idle PM（产品经理），本会话只读核对；未参与 v2 生成，未改产品/测试/证据，未跑 Godot、未 sudo、未 push。
- 触发：用户 18:35 飞书“没啥问题了。风格我确定了。剩下的细节你可以直接和产品经理确认。集中把剩余素材全部处理掉”。
- 研究根 `R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；产品 `P=R/product/energy-factory-art-p2-r2`。
- 本报告只写 `R/research/2026-10-22-art-integration-plan.md`；不自我验收，不写产品，不关闭 M2。

## 结论

**approved (limited)：批准进入一个受控接入切片，不批准“美术整体完成/Ready”。**

- **硬门禁**：save-layer 并发写入未收口前，本切片为 **blocked（等待）**；收口后从新 HEAD 起分支再执行。
- 夜光/暖光按 v2；F01 新夜图替换旧 A2；菜单选 **B 角色符号版**；缩略图跟随昼夜主题。以上为推荐方案。
- 本切片建议只接 **F01（必做）＋ F02（建议同片，P2 可裁）**；F03–F06 夜地貌**不接**：产品没有它们的昼图整图与场地启用，单接夜图会与地图/合同不一致。若用户“全部”指六场全接，则本方案对该扩展范围标记 **needs-fix**，需另立昼图＋场地启用＋合同切片后再接。
- 菜单 B 只覆盖 C1/S1/C3/G2/G3 五类；其余 17 类保持纯文字，不自制图标。B 的 32px 实际观感仍需用户/PM 目视，模型不能替代。
- 权利/许可为 P3：作者归属、项目 LICENSE 均未定；仅内部测试，发布前另做权利审查。A 的 `<title>` 历史元数据与 README 旧快照不改封存件，只在产品登记中注明。

### 核对事实（只读）

| 项 | 实测 | 结论 |
| --- | --- | --- |
| 产品 HEAD | 计划开始时 `aa1b0570`，分支 `feature/ft07-save-special-node-guard`；当时 `git status` tracked clean，仅既有未跟踪 `.uid`。18:43:47 并发 save-layer 会话写入 `src/formal/save/blueprint_store.gd`、`src/formal/save/world_store.gd`、`tests/formal/ft07_store_runner.gd`（3 tracked，非本会话）；本会话只读，未写产品 | 与用户所说 save-layer 新分支一致；**接入必须等 save layer 收口 commit 后从新 HEAD 起分支，不得从 dirty 起点写** |
| v2 交付 | `R/research/art-delivery-20261022-night/`；138 文件，`SHA256SUMS` 137 项 `shasum -c` 全 OK；manifest SHA256 `952ba395…a2590c` | v2 封存可核对 |
| v2 数量 | 夜 SVG 6＋PNG 6、缩略图 12、菜单 A 10 SVG＋30 PNG、B 10 SVG＋30 PNG、暖冷表 1、HTML 1 | 与验收描述一致 |
| 旧 A1/A2 | `research/art-delivery-20261022/SHA256SUMS` 71 项全 OK；旧 seal `774f756a…94ea57` 未变 | 旧封存未动 |
| 产品 F01 夜图 | `P/assets/formal/fields/F01-v006/F01-whole-night.png` SHA256 `beb46003…a1cd76` = 旧 A2；1600×900 | 当前仍是旧 A2，需替换 |
| 产品昼图 | F01 `e3e0abe2…af9f28`，F02 `f41553e1…5ad333`；与 v2 manifest 的 day source 完全一致 | 昼图可冻结，不改 |
| 产品场地 | `field_art.gd` WHOLE 仅 F01/F02；WHOLE_NIGHT 仅 F01（旧 A2）；F03–F06 无整图 | 只能接 F01/F02 夜图 |
| 菜单现状 | 产品已有 A 版 100×100 菜单 10 SVG，登记但无 UI 读取；`build_menu.gd` 无图标位 | B 需新增资产与 UI 接线 |
| 缩略图现状 | `field_thumbnail.gd` 只用 `WHOLE` 昼图；非整图用 `-day-v004.svg` 硬编码；不随主题 | 需改主题选择 |
| 测试现状 | `ft10_art_runner.gd` 断言 WHOLE_NIGHT 仅 F01、菜单无 UI 读取 | 接入后必须更新，否则旧断言会失败 |

**接入起点硬门禁**：本报告只读期间观察到 save-layer 并发写入（3 tracked）。接入执行者必须等该会话提交/收口，确认 `git status` 无 save 相关 tracked 改动后，从新的 `aa1b0570`/save-layer commit 起分支；不得在 dirty 工作区上叠美术改动，也不得顺手修改 save 文件。若 save layer 未收口，本切片状态为 **blocked**（等待），不是 needs-fix。

## 1. 最终选择建议

### 1.1 夜光/暖光：按 v2

- v2 的暖光是最终交付；v2 的冷光只作研究区对照（`comparison_only`），**不导入产品**。
- F01 用 v2 新夜图 `N2/F01-whole-night.png`（SHA256 `1a457866…8e9900`，1600×900）替换产品旧 A2（`beb46003…a1cd76`）。尺寸/锚点/绘制矩形与昼图相同；`field_view._whole_for` 已支持，无需改代码。
- F02 夜图 `N2/F02-whole-night.png`（SHA256 `bfa5e27c…137564`，2000×1200）与产品 F02 昼图同源同尺寸；建议同片接入，属 P2 可裁项。F02 当前玩家不可见（启用归 FT-06），接入无 live 风险。
- F03–F06 夜图不接：产品没有它们的昼图整图，也没有对应场地启用；只接夜图会造成“地图仍是 v004 逐格、缩略图却是 N2”的不一致。留待昼图＋场地切片。

### 1.2 菜单：B 角色符号版，A 保留对照

建议 **B**，理由是可核对的结构/设计事实，不是审美裁决：

| 依据 | A 建筑缩略版 | B 角色符号版 |
| --- | --- | --- |
| 设计尺寸 | C1/S1/G2 是旧 100×100 的 0.32 等比适配；C3/G3 为独立子集 | 手写 32×32 SVG，`scripts/menu_b.py` 直接按 32px 画 |
| 语义 | 建筑缩略，细节多；32px 下易混 | 风扇/电池柜/冷却塔/光伏阵列/光伏电站，角色名明确 |
| 角色色 | 五类平均色相聚集在 162–198°（偏蓝绿） | C1 `#62b9bd`、S1 `#c6a255`、C3 `#80b499`、G2 `#659bd0`、G3 `#db9161`，色相分散 |
| 32px 边界 | alpha 边界均在画布内 | alpha 边界均在画布内，`outside_32px_alpha=0`；昼夜几何一致 |
| 产品文字 | — | 接入时与建筑名称/价格同排，不靠图标单独识别 |

- B 的 10 张 32×32 SVG 进产品；30 张 32/48/64 PNG 只作预览参照，不导入。A 的 v2 32px 10 SVG＋30 PNG 留在研究区对照，不导入；产品已有 A 100×100 继续保留但不显示。
- B 的外轮廓是统一的圆形徽章，区分主要靠内部符号＋角色色＋同排文字；若用户目视认为 32px 仍不够清楚，回退 A 或要求美术重画，不自动改选。
- **只覆盖五类**：建造菜单有 22 类，本切片只给 C1/S1/C3/G2/G3 图标；其余 17 类保持纯文字，不自制占位图。初始科技只解锁 C1 属于这五类，其余 7 个初始项仍无图标，会出现“部分有图标”的不对称；这是已知 P2 观感项，若不可接受则本切片先不接菜单图标。

### 1.3 缩略图：跟随主题，不导入 12 张交付缩略图

- 推荐运行时按主题取图：F01/F02 有 `WHOLE_NIGHT` 时用夜图；F03–F06 用现有 `art-v004` 的 `-night-v004.svg` 逐格组件。这样六场缩略图都能昼夜切换，且与地图当前实际画法一致。
- v2 的 12 张 300×225 缩略图**不导入**：它们是研究区预览；F03–F06 的缩略图会展示产品地图尚未采用的 N2 地貌，造成“图卡比地图新”的不一致。待 F03–F06 昼图/场地切片时再一并处理。
- 若用户明确要求“图卡先预览 N2 全六场”，可另开 P3 预览项；但那不是本接入切片的默认。

## 2. 接入范围（逐文件）

### 2.1 修改/生成的产品文件

| 文件 | 动作 | 具体内容 |
| --- | --- | --- |
| `P/docs/formal-art/field_import.py` | 修改生成器 | 新增 v2 NIGHT 门禁：pin manifest `952ba395…a2590c`；逐项校验 `SHA256SUMS`、manifest file SHA、member 尺寸、day source SHA = 产品昼图 SHA；记录 seed/概率/点亮统计；F01 记录被替换的旧 A2 SHA。不要手改生成表。 |
| `P/src/formal/ui/field_art.gd` | 由生成器重写 | `WHOLE` 不变；`WHOLE_NIGHT` 变为 F01 v2＋F02（若采纳）；F01 路径不变，F02 新增。文件头注明生成器与 v2 来源。 |
| `P/assets/formal/fields/F01-v006/F01-whole-night.png` | 覆盖 | 用 v2 `1a457866…` 替换旧 A2；同名同尺寸；`.import` 保持 mipmap/无损。 |
| `P/assets/formal/fields/F02-v009/F02-whole-night.png` | 新增（建议） | v2 `bfa5e27c…`；2000×1200；新 `.import`。 |
| `P/docs/formal-art/fields-import-record.json` | 由生成器重写 | 新增 v2 night 记录：source、manifest SHA、seed、概率、点亮/池/晕计数、derived day SHA、superseded old A2、rights、replacement plan。 |
| `P/src/formal/ui/art_v005.gd` | **不改** | v2 没有建筑资产；A1 暖光夜景已在 40 行 MAP 中。改它会越过本切片并破坏冻结。 |
| `P/src/formal/ui/field_view.gd` | **不改** | 已在 `130–133` 行按主题选 `WHOLE_NIGHT`，`123–127` 行切换重绘；本切片只改生成表。保持冻结可降低几何/命中风险。 |
| `P/docs/formal-art/menu_b_import.py` | 新增生成器 | 只读 v2 `menu/<K>-menu-B-32-<theme>.svg` 10 张；pin manifest；校验 32×32、viewBox、昼夜几何、`outside_32px_alpha=0`、SHA；逐字节复制；写 `.import`（svg scale 2.0、mipmap）；生成 `menu_art.gd` 与记录。 |
| `P/assets/formal/art-v005/menu-b/<K>-menu-B-32-<theme>.svg` | 新增 10 张 | 逐字节；不放 A 的 30 PNG、不放 B 的 30 PNG。 |
| `P/src/formal/ui/menu_art.gd` | 新增（生成） | `MAP["<kind>-<theme>"] = "res://assets/formal/art-v005/menu-b/…svg"`；只含五类×昼夜。 |
| `P/docs/formal-art/menu-b-import-record.json` | 新增 | 逐项 kind/theme/name/role_color/source SHA/dest SHA/size/alpha bounds/outside alpha/UI 用途；rights/replacement plan；A 对照说明。 |
| `P/src/formal/ui/build_menu.gd` | 修改 | 加 `MenuArt` preload、`art_theme`/`ui_scale`、`set_art_theme`/`set_ui_scale`；主题/scale 先存字段，`setup`/`refresh` 时应用（boot 的 `_apply_theme` 早于 `setup`）；`setup` 给五类设置 icon，其他类不设；`refresh` 只改 icon/theme，不改变现有 `b.text`/`b.tooltip_text`；图标 `icon_max_width = roundi(32*s)`、`icon_separation` 适当；按钮仍 `FOCUS_NONE`。 |
| `P/src/formal/ui/formal_main.gd` | 修改 | `_apply_theme`（412–422）增加 `menu.set_art_theme(t)`、`information.set_art_theme(t)`；`set_ui_scale`（434–443）调用 `menu.set_ui_scale(s)`；菜单最小宽度 210→建议 250（按测试定，至少不减少文字区）；`_refresh`（886）的 `menu.refresh` 不变。 |
| `P/src/formal/ui/layout_dialog.gd` | 修改 | `set_art_theme`（277–278）把主题传给 `dmenu`；`set_ui_scale`（270–274）把 scale 传给 `dmenu`，宽度同步；`dmenu.refresh`（444）不变。 |
| `P/src/formal/ui/field_thumbnail.gd` | 修改 | 加 `art_theme`/`set_art_theme`；整图场：夜主题且 `WHOLE_NIGHT` 有则取夜图，否则昼图；非整图场：地形路径从硬编码 `-day-v004.svg` 改为 `-<theme>-v004.svg`；主题变化重载并 `queue_redraw`。 |
| `P/src/formal/ui/information_shell.gd` | 修改 | `_build`（112–124）保存 `region_thumbs[f]`；新增 `set_art_theme(t)`（先存字段，`_build` 后遍历已建缩略图）遍历缩略图；`open`（181–185）用 `host.view.art_theme` 同步；不重建页面、不改变状态。 |
| `P/tests/formal/ft10_art_runner.gd` | 修改 | 更新 NIGHT/MENU 断言；新增 B 图标、菜单文字/价格/tooltip、缩略图主题、F02 夜图、F03 fallback、图标 32/48/64 与 100/125/150 用例；保留几何/命中/B04 既有断言。 |
| `P/tests/formal/ft10_12slot_runner.gd` | 可能修改 | 若菜单宽度/图标改变布局，增加菜单与图卡的 12 slot 截图/边界检查；不改变现有 12 slot 语义。 |
| `P/docs/formal-art/README.md` | 修改 | 新增“N3 菜单 B 接入”“A2 v2 夜地貌替换”节；引用 v2 manifest、seed、限制、替换计划；说明 A title/README 旧快照为历史。 |
| `P/docs/verification/FT10-art-v2-integration.md` | 新增 | 接入报告：身份、固定件、逐文件、测试、截图、负控、旧 run 0 diff、未验、P1/P2/P3。 |
| `P/docs/handoff/handoff-ft10-art-v2-integration-20261022.md` | 新增 | review 状态、绝对路径、run、SHA、模型/session、已做/未做/下一步。 |
| `P/docs/verification/evidence/ft10/run-<UTC>-artv2/` | 新增 | 受保护 run：source/inputs/outputs/logs/SHA256SUMS/screens；不改旧 run。 |

### 2.2 不应改的冻结资源

| 冻结项 | 原因 |
| --- | --- |
| `assets/formal/fields/F01-v006/F01-whole-day.png`（`e3e0abe2…`）、`F02-v009/F02-whole-day.png`（`f41553e1…`） | v006/v009 昼图已批准；夜图必须由同一昼图派生，不能改昼图 |
| `assets/formal/art-v004/**`、`src/formal/ui/art_v004.gd` | v004 已冻；不统一冷暖光 |
| 批 C 五张 `…-r0-day-v005-proposal.svg` | 已批准；A1 生成器只核对，不重写 |
| `assets/formal/art-v005/buildings/**`、`src/formal/ui/art_v005.gd` | A1 35＋批C 5 已接入；v2 无建筑资产，不动 |
| `assets/formal/art-b04/**`、`src/formal/ui/art_b04.gd` | B04 状态/动效层已冻；不改徽章/轮廓 |
| `assets/formal/art-v005/menu/**`（A 100×100） | 已登记；A 只作对照，不删不改 |
| `docs/verification/evidence/**`（既有） | 旧证据只读；新 run 单独目录 |
| `research/art-delivery-20261022/**`、`research/art-delivery-20261022-night/**` | 旧/新封存交付；只读，不改封存件 |
| `content/formal-f1-content-1.0.0/*.json`、`project.godot`、`src/formal/model/**`、`src/formal/session/**`、`src/formal/save/**`、`tests/formal/ft07_store_runner.gd` | 合同/存档/模型/设置持久化均不在本切片；save-layer 并发改动不碰 |
| 命中/几何/占格/价格/经济/合同 | 只换视觉纹理与图标；不改变占格、命中、价格、tooltip 数据 |

## 3. 资源与许可登记

### 3.1 必登记字段

每个导入项至少记录：

- `kind/theme/name/role_color`、`source_path`、`source_sha256`、`delivery_manifest_sha256`、`delivery_sha256sums_sha256`、`dest`、`dest_sha256`、`bytes`、`size`、`viewBox`、`alpha_bounds_32`、`outside_32px_alpha`、`ui_usage`。
- 夜地貌另记：`seed`（`ART-N3-20261022-1802-warm-v1`）、`probability`（0.45）、逐场点亮/开口/暗栋/池/晕计数、`derived_from_day_sha256`、`superseded_old_a2_sha256`。
- `rights`：`origin`（项目原创矢量/确定性变换）、`source_authorship`（待核）、`license`（项目 LICENSE 未定，仅内部测试）、`limits`（B 只五类、32px 设计、A 仅对照、无第三方/字体/生成模型）、`replacement_plan`（新封存交付经复核后重跑导入器；发布前权利审查）。

### 3.2 逐项来源/限制/替换计划

| 资源 | 来源 | 限制 | 替换计划 |
| --- | --- | --- | --- |
| F01 v2 night PNG | `art-delivery-20261022-night/N2/F01-whole-night.png`；由 v006 昼图派生 | 内部测试；暖光/暗窗密度已由用户风格确认，但仍需目视；田块/道路对比度偏低（P3） | 新封存交付重跑 `field_import.py`；不改昼图 |
| F02 v2 night PNG | 同上 `N2/F02-whole-night.png`；由 v009 昼图派生 | F02 玩家暂不可见；内部测试 | 同上；若不采纳可删除 NIGHT 项 |
| B 菜单 10 SVG | `art-delivery-20261022-night/menu/*-menu-B-32-*.svg`；`scripts/menu_b.py` 手写几何 | 只五类；32px 观感待目视；无第三方/字体/生成模型 | 新封存交付或美术重绘后重跑 `menu_b_import.py` |
| A 菜单 v2 32px 10 SVG＋30 PNG | 同上；A 为旧 100×100 适配/独立子集 | 仅对照，不进产品；`<title>` 仍写“32px independent menu”，属历史元数据 | 不改封存；若未来选 A，重生成并修正 title，再另封存 |
| 12 张 300×225 缩略图 | 同上 `thumbs/` | 仅研究预览；F03–F06 与产品地图不一致 | F03–F06 昼图/场地切片时再评估 |
| B 30 PNG、A 30 PNG | 同上 | 仅预览，不作运行时纹理 | 不导入；保留研究区 |

### 3.3 P3 处理

- **A 的 `<title>`**：封存件不改；A 不进产品，运行时无影响。在 `menu-b-import-record.json` 的 `known_metadata` 注明“A 的 title 为历史元数据；若未来选 A，需重生成并另封存，不手改”。
- **README 旧快照**：封存交付 README 顶部的 18:02 修订为权威，17:53 快照为历史；产品 `docs/formal-art/README.md` 引用时注明，不把旧快照当现状。不要改研究区封存件。
- **`N2/n2-build.json.light_note` 旧措辞**：研究区记录，产品不引用；不阻断。
- **文档链接无运行时坏链标记**：研究区 HTML 的 P3，不影响产品接入；不处理。
- **项目 LICENSE/作者归属**：产品根无 LICENSE 文件；登记写“未定/待核”，不伪造。发布前必须完成权利审查；内部测试不构成发行许可。

## 4. 测试与证据

### 4.1 静态/导入门禁（无引擎）

1. `shasum -a 256 -c SHA256SUMS`：v2 137/0；旧 A1/A2 71/0。
2. `python3 -B docs/formal-art/field_import.py ../../research --check`：2 场地＋2 夜图（或 1 夜图），0 problems；校验 v2 manifest、SHA、day source、尺寸、记录/生成表。
3. `python3 -B docs/formal-art/menu_b_import.py ../../research --check`：10 SVG，0 problems；32×32、viewBox、昼夜几何、alpha、SHA。
4. `a1_import.py --check`、`v005_import.py --check`、`b04_import.py --check`：均 0 problems；A/批C/B04 未改。
5. `git diff --stat` 冻结清单为空；旧 `docs/verification/evidence` 0 diff；产品 `content`/`project.godot`/model/session/save 0 diff。
6. `rg` 检查：`src/` 只通过 `menu_art.gd` 读 B；无 A 菜单运行时引用；`build_menu.gd` 不再被旧测试断言为“无图标”。

### 4.2 引擎内（一引擎串行）

| 用例 | 覆盖 | 判据 |
| --- | --- | --- |
| `ft10_art_runner.gd` TABLE | A1/v005/v004/批C/B04 不变 | MAP 40、路径/几何/轮廓/角标、负控通过 |
| `ft10_art_runner.gd` NIGHT | F01 v2、F02（若接）、F03 fallback | `WHOLE_NIGHT` 精确；F01/F02 夜图 SHA 固定；昼图 SHA 不变；同尺寸/同矩形；启动 night、双向切换、重绘；F03 夜主题回昼/逐格 |
| `ft10_art_runner.gd` MENU | B 10 SVG、五类图标、文字/价格/tooltip | 五类 icon 路径 day/night；其他类无 icon；`b.text` 与旧格式完全一致；`tooltip_text` 完全一致；`icon_max_width=32*s`；图标纹理 64×64（2×导入）；不抢键盘焦点 |
| `ft10_art_runner.gd` THUMB | 信息页图卡 | F01/F02 昼/夜取对应整图；F03–F06 取 `-day/-night-v004.svg`；主题切换后 held texture 路径改变并重绘；不重建页面、不改世界/存档 |
| 菜单 32px / 缩放 | 1280×720、1920×1080 × 100/125/150 × day/night | 12 slot 全部打开菜单+图卡；图标不裁切；菜单文字/价格/tooltip 数据不变；按钮高度/菜单宽度不溢出；截图留证据 |
| 命中/几何 | 既有 `case_art_view` | `sprite_rect`、`badge_center`、`_outline_rect`、`occ_at`、每格中心命中不变 |
| `ft03_ui_runner.gd` | 建造菜单交互 | G1/C1 进入 BUILD、只读禁用、滚轮不缩放、焦点不抢 |
| `ft07_ui_runner.gd` | 布局草稿菜单 | `dmenu.button("C1")` 可用/禁用/READY 恢复；应用/保存流程不变 |
| `ft08_read_runner.gd` | 信息页/缩略图记录 | 页面打开、缩略图 instance/路径记录、世界/存档 seq 不变 |
| `ft10_12slot_runner.gd` | 12 slot UI 矩阵 | 12/12 slot 通过；无溢出/裁切回归；设置/教程/帮助/模态不变 |

### 4.3 旧 run 0 diff

- 不复用旧 run 作为新证据；新 run 单独目录。
- 旧证据目录 0 新增/0 修改；旧 A1/A2 seal 71/0；旧 v2 交付 137/0。
- 冻结资源 SHA 逐一比对 0 diff：F01/F02 昼图、v004、批C 5 张、A1 35 张、A 菜单 10 张、B04。
- 旧 `ft10_art_runner` 的既有断言中，只有“WHOLE_NIGHT 仅 F01”“菜单无 UI 读取”按本次预期更新；其余 TABLE/VIEW/B04/PLATE 断言保持。

### 4.4 负控（每条独立、串行）

1. `WHOLE_NIGHT` F01 指回旧 A2 或昼图 → NIGHT 用例必须失败。
2. F02 夜图缺失但表里有项 → 导入 `--check`/加载必须失败。
3. `menu_art.gd` 把夜间指到 day SVG → 菜单主题用例失败。
4. 缩略图忽略 `art_theme` → THUMB 用例失败。
5. 给按钮加图标但改 `b.text`/tooltip → 文字/tooltip 用例失败。
6. 改 F01 占格/几何或把 v005 几何用于整图 → 命中/几何用例失败。
7. 导入器放宽 manifest/day SHA → 门禁用例失败。
8. 菜单宽度不足导致文字区小于基线 → 布局断言/截图标记失败（P2）。

### 4.5 证据与未验

- 新受保护 run：`docs/verification/evidence/ft10/run-<UTC>-artv2/`，含 `source/`、`inputs/`、`logs/`、`screens/`、`SHA256SUMS`；所有命令、结果、engine 版本、模型/session 记录。
- 截图：1280×720/1920×1080 × 100/125/150 × day/night，菜单五图标、图卡六场、F01 昼夜、F02 夜（若接）；另存 32px 图标原尺寸裁剪供用户目视。
- **未验**：真实浏览器/真机 DPI、用户 32px 审美、F01 暗窗密度观感、F02–F06 未接场地的实际观感、性能/纹理内存/帧时、Windows/物理 1920。模型不能读图，不声称目视通过。

## 5. 分片、顺序、时间盒、P1/P2/P3

### 5.1 分片建议

| 片 | 内容 | 优先级 | 时间盒 | 检查点 |
| --- | --- | --- | --- | --- |
| S1 菜单图标 | B 10 SVG 导入、`menu_art.gd`、`build_menu.gd`、`formal_main`/`layout_dialog` 主题+缩放、菜单测试/截图 | P1 | 90 min | 60 min：五类 icon day/night、文字/tooltip 断言绿 |
| S2 夜地貌＋缩略图 | `field_import.py` v2 门禁、F01 替换、F02（可选）、`field_art.gd`、`field_thumbnail.gd`、`information_shell.gd`、NIGHT/THUMB 测试/截图 | P1（F01）/P2（F02） | 90 min | 60 min：F01 夜图/主题切换/缩略图绿 |
| S3 文档/许可/P3 | 记录、README、报告、交接、A title/README 旧快照说明、冻结审计 | P3 | 45 min | 完成记录与 0 diff 审计 |

**能否一片完成**：可以，但建议**同一分支、三个 commit、一个执行者、一个引擎串行**，总 3.5–4h，硬上限 4h。不要并行两个引擎或两个写者。若只有 2h，只做 S1；不要为了“全部”牺牲测试。顺序建议 S1→S2→S3：菜单先给用户可见结果，夜图随后，文档最后；若夜图阻塞，S1 仍可独立交付。

### 5.2 P1/P2/P3

- **P1**：F01 v2 夜图替换；B 菜单五类图标（含文字/价格/tooltip 不变）；缩略图主题切换；导入记录/测试/证据。
- **P2**：F02 夜图；菜单宽度/32px 观感；其余 17 类无图标的不对称；F03–F06 是否要全六场（需用户决定）。
- **P3**：A `<title>`/README 旧快照说明；作者归属/LICENSE；A/B PNG 与 12 缩略图的归档说明；文档链接运行时提示（研究区）。

### 5.3 最小交付

- 产品：B 五类图标 + F01 v2 夜图 + 六场缩略图主题 + 生成器/记录；F02 夜图可裁。
- 用户可见：建造菜单五类图标；F01 夜间地貌；区域图卡昼夜切换。
- 证据：一个受保护 run＋报告＋交接；旧 run 0 diff；负控全杀。
- 不做：F03–F06 夜地貌、A 图标 UI、设置持久化、save layer、首次玩家、Windows、物理 1920、性能结论。

## 6. 明确不做

- 不接设置持久化、save layer、首次玩家/引导、Windows、物理 1920、性能验收。
- 不做 F03–F06 夜地貌/昼图/场地启用；不导入 12 张交付缩略图作为产品资源。
- 不接 A 菜单 UI；不改 A 100×100 已登记资产；不手改封存交付。
- 不改 v004、批C、A1 建筑、B04、F01/F02 昼图、content 五 JSON、经济/价格/合同/占格/命中。
- 不统一 v004 冷光/暖光；不把 v2 冷光对照导入产品。
- 不关闭 M2、不宣称美术整体/FT-10 完成、不自我验收、不 push/PR/merge。

## 7. 风险与开放项

| 风险 | 级别 | 缓解 |
| --- | --- | --- |
| B 32px 实际观感未目视，可能仍混 | 中 | 用户看 32px 裁剪；不行回退 A 或重画；不自动改选 |
| 五类有图标、17 类纯文字，菜单不对称 | 中 | 先接受为 P2；若要全量图标，另立美术切片；不自制占位 |
| 加图标后 1280@150 文字/价格被挤 | 中 | 菜单 210→250 起测；必要时两行布局或缩小图标；截图/断言 |
| 用户“全部”指 F03–F06 六场 | 中高 | 明确本切片只 F01/F02；六场需昼图＋场地启用＋合同，另立项；否则本方案对该范围 needs-fix |
| F02 夜图无 live 玩家路径 | 低 | 仅测试/未来 FT-06；可裁 |
| 主题切换时信息页缩略图不刷新 | 低中 | `information.set_art_theme` + 测试；不重建页面 |
| A title/README 旧快照被误引 | 低 | 产品登记注明历史；不改封存；报告引用顶部修订 |
| 作者归属/LICENSE 未定 | 高（发布） | 仅内部测试；记录 pending；发布前权利审查；不声称可发行 |
| `.import`/UID 抖动或手改表 | 低中 | 只用生成器；`--check` 核 `.import`；不手改生成表 |
| save-layer 并发写入未收口 | 高（起点） | 等 save commit/clean 后从新 HEAD 起分支；不碰 `src/formal/save/**`/`ft07_store_runner`；未收口则 blocked |
| 性能/纹理内存未测 | 低 | 本切片新增 12 个小资源；不声称性能通过；需要时另测 |

**开放项（需用户/PM 确认）**：

1. B 32px 是否目视通过；不通过是否回退 A。
2. F02 夜图是否纳入本片（建议纳入）。
3. F03–F06 是否必须本片全接（建议否；若必须，另立切片）。
4. 菜单是否接受“仅五类有图标”。
5. 作者归属/项目 LICENSE 的负责人与时点。

## 8. 交付与下一步

1. 用户确认上述开放项，尤其是 B 32px 目视与 F03–F06 范围。
2. 等 save-layer 并发会话提交/收口，确认 `git status` 无 save tracked 改动；未收口则本切片 blocked。
3. 另立产品接入任务（从 save 收口后的新 HEAD 起新分支/单写者），按 S1→S2→S3 执行；执行者先交 review，不自行验收。
4. Codex PM 首验 → 统筹复核；验收读取源码/证据，检查需求符合性与验证充分性；本报告不替代任何验收。
5. 完成后更新 `docs/formal-art/README.md`、记录、`docs/verification/FT10-art-v2-integration.md`、交接；不关闭 M2。

## 附录：固定值与命令

- v2 manifest：`952ba395ba9607e95cd7a5644ecf583df4a8204f14b27f765b08ce7ba4a2590c`
- v2 SHA256SUMS：137 项，0 mismatch（本次 `shasum -c`）
- 旧 A1/A2 SHA256SUMS：71 项，0 mismatch；seal `774f756a79d95811feb19435f31c4e17f01ef0423b4929bd444c49e97494ea57`
- F01 昼：`e3e0abe25e6c9e044f08bd47aafec06ba1e78b3201f980aee6ae08d054af9f28`
- F01 旧夜（当前产品）：`beb460036540bd8893e375c77447c1d7f528359fca01fdce83e23d6ca2a1cd76`
- F01 v2 夜：`1a45786655cb82cad595dc564c9a7e9e5cab30aa95934698f92e73c8458e9900`
- F02 昼：`f41553e1c400199003275c95600898410df02d1c31aea0f211c1383c765ad333`
- F02 v2 夜：`bfa5e27c67ad21582e3df5eba3f6d28fe0dcffdef6ee3bca49ca282985137564`
- 菜单 B 源脚本：`180e4ab44fe8dd892a132d24a82a4b3e7a27f5671ea45e41c65752a5bdda9e05`
- 推荐命令（执行阶段，串行）：
  ```sh
  shasum -a 256 -c SHA256SUMS   # 在 v2 交付目录
  /usr/bin/python3 -B docs/formal-art/field_import.py ../../research --check
  /usr/bin/python3 -B docs/formal-art/menu_b_import.py ../../research --check
  /usr/bin/python3 -B docs/formal-art/a1_import.py ../../research --check
  /usr/bin/python3 -B docs/formal-art/v005_import.py ../../research --check
  /usr/bin/python3 -B docs/formal-art/b04_import.py ../../research --check
  .tools/godot-macos/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/formal/ft10_art_runner.gd ++ --scratch=<abs> --out=<abs>
  # 然后串行 ft10_12slot_runner / ft03_ui_runner / ft07_ui_runner / ft08_read_runner
  ```
- 本报告由 PM 只读会话编写；未运行以上 Godot 命令，未改产品/测试/证据，未自我验收。报告自身字节数/SHA256 见交付消息。
