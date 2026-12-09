# FT-10 ART-P2-badge r2：超温角标 28 px（执行报告，review）

状态：**review**。执行者不自我验收；交 PM→统筹复核，再由用户 1x 目视决定 P2 NIGHT-LIGHT-vs-B04 是否关闭。P2 在用户目视前保持打开；不宣称 M2／美术整体／Windows／物理 1920／性能通过。

## 0. 身份与范围

- 产品、测试、受保护 run：Claude（Claude Code，模型 Opus 5.5 / `claude-opus-5-5`）。session 沿用 22 px 交接记录的 `336c91c2-abb8-46bf-9b40-862145761f85`（推断同一会话；统筹接手卡对应 handle `term_4056de5d-6087-4216-b4d7-51897089d6fc`）。
- docs 收尾：OpenCode DeepSeek（本会话 `ses_e9dca0249fferi2Z2FbzP3p0oO`）。只读既有代码与证据，写本报告、交接、run `SHA256SUMS.json`、22 px→28 px 的 1x/2× 对比；**未改产品/测试/旧证据，未重跑引擎**。
- 依据：`decisions/2026-10-22-art-p2-badge-enhancement.md` 的 12:43 r2 决定（“不够，放大后还有些模糊”；28 px、仅 overheat、其它 22 px、1x 原生 + 2× 对比，不再用 6× 作判断图）；统筹接手卡 `tasks/coordinator-handoff-20261022-1320.md`；22 px 报告与交接 `docs/verification/FT10-art-p2-badge.md`、`docs/handoff/handoff-ft10-art-p2-badge-20261022.md`。
- 分支：`feature/ft10-art-p2-badge-r2`，起点 `feature/ft10-t2-fix` @ `5d611f55`。提交：`f87b6067` feat（`src/formal/ui/field_view.gd`）、`7fb2ff97` test（`tests/formal/ft10_art_runner.gd`、`tests/formal/ft09_b04_runner.gd`）；docs 提交为本次收尾（报告、交接、run 证据、分析、开发/变异证据）。无 push／PR／merge。
- 时间：受保护 run UTC `2026-10-22T05:30:31Z`–`05:54:52Z`；docs 收尾本地 14:06 起，未触 1h 检查点。

## 1. 做法

`src/formal/ui/field_view.gd`（`f87b6067`，+28/−16，唯一产品文件）：

| 位置 | 内容 |
| --- | --- |
| `:51–61` | `OVERHEAT_BADGE_PX := 28`；`BADGE_PLATE_PAD := 2`；`BADGE_PLATE_EDGE := 2`；`BADGE_PLATE_RADIUS := 9`；背板色夜 `Color(0.03, 0.035, 0.05, 0.82)`／昼 `Color(0.1, 0.08, 0.06, 0.62)`；亮边夜冷白 90%／昼白 75% |
| `:311–328` | `_shape`：按主模式取 `badge_px`；overheat 组中心按“半个 28 px + 2 px 背板”= 16 px 夹进地图；`+N`／`N座` 标签从背板右缘 +1 px 开始；组矩形仍是角标∪标签后 `grow(2)` |
| `:331–341` | `badge_px(mode)`：overheat 28，其它 `ArtB04.BADGE_PX`=22；`badge_plate(g)`：仅 overheat 返回 `badge.grow(2)`（32×32），其它空 `Rect2()` |
| `:344–351` | `_plate_box()`：`StyleBoxFlat`，2 px 边、圆角 9、抗锯齿，按 `art_theme` 取色 |
| `:919–930` | `_draw`：先画背板，**再**画 B04 角标贴图（图标在背板之上），然后标签；多选环半径改为 `badge_px(mode) * 0.5 + 3` |

设计要点：

- **只给超温主角标 28 px**：判据是组的主模式（`PRIORITY` 最严重者，顺序 `heat-broken, overheat, normal-expired, repairing, paused`）。合并组若主模式是 heat-broken，仍显示 heat-broken 22 px、无背板；组内超温成员不单独放大。
- **32 px 背板 = 28 + 2×2**：2 px 既等于原分组碰撞边距，也是亮边宽度。因此背板恰好落在本组碰撞矩形内，不会伸到别组角标或组矩形；不改分组几何即可保证不重叠。
- **固定屏幕尺寸**：28/32 由视图像素给出，不随地图缩放（75/100/125/150% 均断言）；不是把 22 px 位图放大，而是同一 B04 64 px SVG 纹理按 28 px 绘制，1x 下不引入放大插值。
- **图标在背板之上**：先背板后角标；`R5` 负控证明像素层能抓住顺序反转。
- **地图边缘**：overheat 组中心按 16 px 夹取（其它模式 11 px；其中 2 px 是给背板的余量），32 px 背板完整留在地图内；“+1”标签从背板右缘 +1 px 开始，不再压背板。
- **未改**：`art_b04.gd`（`BADGE_PX`／`PRIORITY`／`badge()`）、`assets/formal/art-b04/` 冻结 SVG、v004/v005 灯光、其它角标、暂停横幅、命中/占格/几何/分组、经济/价格/五 JSON/schema/合同、旧证据。`git diff --stat 5d611f55..7fb2ff97` 只有 `field_view.gd`、`ft10_art_runner.gd`、`ft09_b04_runner.gd`。

## 2. 测试

`tests/formal/ft10_art_runner.gd`（`7fb2ff97`，+123/−32）：

- **ART-plate-day / -night（headless）** `:448–533`：同一五模式世界（3 个超温 + heat-broken / normal-expired / repairing / paused；G1 另有一台暂停用于 `+1`），缩放 100/75/125/150%。断言：
  - `badge_px` 映射为 `[22, 28, 22, 22, 22]`（按 `PRIORITY` 顺序），`ArtB04.BADGE_PX` 仍为 22；
  - 每组 overheat 角标 28、其它 22；overheat 背板恰为角标 `grow(2)`（32×32），其它模式空；背板在本组矩形内、在地图内，且不压本组标签、不交任何别组矩形或角标；组矩形互不相交；
  - 100% 时五种主模式都在图上；
  - 每个超温设备分别平移到地图四角内 3 px：中心被夹到距边 16 px，整块 32 px 背板仍在地图内；每主题角点样本 ≥12；
  - 超温 + 暂停 G1 的 `+1` 组：标签在背板右缘 +1 px、离开背板、在组矩形内；
  - 重绘前后世界 JSON（含 seq）、`occ`、全部格中心命中不变。
- **ART-plate-shot-*（窗口）** `:756–805`：同世界 1280×720@100／@150、1920×1080@150 × 昼/夜，离屏截图 `plate-*.png`。每张按角标真实尺寸（overheat 28、其它 22）测角标外第 1、2 px 带（2 px 亮边）、角标自身最外圈、外部第 3/5 px 与图标最亮像素；overheat 要求两道边带都高于主题下限（夜 0.45／昼 0.6）且比自身最外圈亮 0.2 以上，图标仍可见（夜 ≥0.35、昼 ≥0.7）；其它模式不得出现该带型；另记录每张图的 G1 转子矩形，供像素对比剔除时序相关帧。
- 原 ART-b04 与 artshot 旧断言一条未改；`ft09_b04_runner.gd:168` 的组尺寸断言改为 `FieldView.badge_px(g["mode"])`，以接受 overheat 28。**该 runner 不在受保护 42 job 集**，只做了开发期断言运行（见 §4）。

## 3. 验证

### 3.1 受保护全量 run（判据）：`docs/verification/evidence/ft10/run-20261022T053031Z-artp2b28`

快照 `7fb2ff97`（`tests_commit_is_head: true`），产品相对基线 `c231d27f` 的 106 个文件差异、无 overlay；153 个 source-equal、697 个纹理缓存、guard `9c969b4d…`。驱动由 artp2r2 `ft10_run.py` 复制，只改 docstring 与 canary 文案；prepare → 15 parse → 22 headless → 6 LIFE → 14 窗口 → final，一引擎串行，UTC 05:30:31–05:54:52。[已验证]

- final **PASS**：57 个结果精确集合（15 `PASS (compile only)` + 42 `PASS`），无 startswith 放宽；`input_unchanged: true`、`defaults_identical_to_baseline: true`、`watched_os_paths_identical_to_baseline: true`、`home_canary_pass: true`；`declared_failures`／`superseded` 均 null。[已验证]
- 42 个 job 合计 **28,168 检查／0 失败**。art **210/0**、artshot **364/0**、h 652/0、t2 198/0、m1 766/0、t1a 267/0、t1b 224/0、ft07ui **19,824/0**、ft07s 280/0、ft07st 720/0、pubd 8 项 1,087/0。完整逐 job 见 `final-integrity.json` 与各 `*-result.json`。[已验证]
- 116 个 process gate 全 `games: []`。[已验证]
- 75 个 PNG：**72 张证据截图**（18 artshot + 19 d1g1 + 12 hshot + 3 k4fshot + 4 lifero + 2 pubd-p0 + 1 pubd-readers + 2 pubd-s0 + 1 pubd-s1 + 6 t1bshot + 4 t2shot）+ `source/` 内 3 张项目原图（F01/F02）；不计 source 的截图数与 22 px run 相同（72）。[已验证]
- `SHA256SUMS.json`：2,710 个文件，文件 SHA256 `59484a9c…44f46be9`；排除 `source/`、`inputs/`、`.godot`、`__pycache__`、`../run-20261022T053031Z-artp2b28-home-canary`、符号链接及自身。逐文件重算 **0 不符／0 缺失／0 未列**。[已验证]

与 22 px run（`run-20261022T040246Z-artp2r2`，27,901/0）的计数差：合计 +267——art 185→210（+25）、artshot 358→364（+6）为新增 r2 断言；ft07ui 19,604→19,824（+220），pubd s0/s1/default/boundary 各 +4（合计 +16）。ft07ui 仍落在 T2-fix 报告记录的 19,449–19,854 波动区间，pubd 为同组 ±4 波动；全部 0 失败。[计数已验证；波动原因沿用推断]

### 3.2 22 px→28 px 像素差与 1x / 2× 对比：`docs/verification/evidence/ft10/artp2b28-analysis/diff-artp2r2-vs-artp2b28`

输入两次受保护 run 的同名截图与 `shots.json`，未重跑引擎；工具 `artp2-r2-tools/badge_diff_r2.py`（仅标准库）。结果 **pass**，18 个同名截图（12 `art-*` + 6 `plate-*`）。[已验证]

- 每张有超温组的图：3 个超温背板，每个 **926–960** 个变化像素；所有变化都落在改后 32 px 背板 +1 px 抗锯齿边内，无 stray。
- 其它四种主模式：**0 变化像素**（`changed_px_in_other_badges` 全 0）。
- 世界 B（无超温）：除 G1 转子帧外 0 变化；转子帧单独计数 0–1,440 px，不判失败（原因同 22 px 报告：`reduced_motion` 冻结前帧数随启动时序）。
- 裁切 84 个 PNG：每个超温角标一张 1x 原生、一张 2× 最近邻（每像素 2×2 块），改前 | 改后并排，48 px 视窗；每张 `plate-*` 另有五模式同场景的 1x/2× 上下对比。**1x 是判断图**；2× 只用于看像素，不是画质结论。旧版 6× 硬放大已不再使用。
- 示例：`crops/art-1920x1080-150-wA-night-overheat0-1x.png`（100×48）、`…-2x.png`（196×96）、`crops/plate-1920x1080-150-night-scene-1x.png`（628×822）、`…-scene-2x.png`（1256×1640）。

### 3.3 2 px 亮边的机器测量（记录，不是审美判定）

来自 run 的 `artshot-01/shots.json` 的 42 条 plate 记录（6 张图 × 7 组）：[数值已验证；可读性结论需用户/复核者目视]

| 主题 / 模式 | 第 1 px 边带亮度 | 第 2 px 边带亮度 | 角标自身最外圈 | 图标最亮 |
| --- | --- | --- | --- | --- |
| 夜 overheat（9 组） | 0.555–0.820 | 0.637–0.828 | 0.286–0.335 | 0.494–0.507 |
| 夜 其它四模式（各 3 组） | 0.127–0.299 | 0.127–0.305 | 0.292–0.428 | 0.355–0.534 |
| 昼 overheat（9 组） | 0.638–0.827 | 0.769–0.859 | 0.096–0.137 | 0.906 |
| 昼 其它四模式（各 3 组） | 0.341–0.515 | 0.391–0.515 | 0.165–0.226 | 0.872–0.955 |

判据下限：夜 0.45、昼 0.6；overheat 两道边带的最小值还须比自身最外圈亮 0.2（实测最小余量 0.224）。余量最小的是昼景：overheat 最低 0.638，对 0.6 下限只有 0.038；夜最低 0.555，对 0.45 有 0.105。其它模式最高 0.515（昼）／0.305（夜），与下限有间隔。图标上限均达标，说明背板没有遮住角标。

### 3.4 分组碰撞与中心

- 背板 32 px 恰好等于“28 px 角标 + 2 px 碰撞边距”，且组矩形仍为角标∪标签后 `grow(2)`；测试在 4 档缩放 × 2 主题逐组断言背板在组矩形内、不压本组标签、不与任何别组矩形/角标相交，组矩形之间也不相交。
- overheat 中心夹到距地图边 16 px（其它模式 11 px）；四角各 3 px 内平移下，32 px 背板完整留在地图内，且仍通过不重叠检查。
- `+1`/`N座` 标签从背板右缘 +1 px 开始；标签与背板不相交，并仍在组矩形内。
- 合并组遵循“一个主角标”：主模式 heat-broken 时，组内超温成员不显示 28 px/背板。

### 3.5 旧证据 0 diff

- `git diff --name-only 5d611f55..HEAD -- docs/verification/evidence` 在 docs 提交前为空。[已验证]
- 按各自 `SHA256SUMS.json` 逐文件复核 22 px run artp2r2（2,709）、t2fix（2,695）、t2r2（2,695）、art2（2,578）：均 0 不符、0 缺失。[已验证]
- 工作区 `src/`、`tests/`、旧 run 中的未跟踪 `.uid` 与 scratch 链接为既有生成物，未动、未提交。

## 4. 变异负控（开发期，非受保护）：`docs/verification/evidence/ft10/artp2b28-mutations-20261022T0511Z/`

工具 `artp2-r2-tools/mutate_r2.py`；每个变异各跑 headless + shots，跑完 `git checkout` 恢复，`field_view.gd` SHA256 前后同为 `7de465cf…`（= `f87b6067`）。基线（正版）headless 210/0、shots 364/0。[已验证]

| 变异 | 内容 | headless | shots | 被谁抓住 |
| --- | --- | --- | --- | --- |
| R1 | 28 px 加到所有主角标 | 210/**13** | 364/**6**（重试） | 每模式尺寸、四档缩放、角落；屏幕尺寸 {overheat 28, 其它 22} |
| R2 | 超温仍 22 px（背板 26） | 210/**13** | 364/**6** | 28／32 断言、边带型 |
| R3 | 背板 34 px（pad 3，越过 2 px 碰撞边距） | 210/**11** | 364/**6** | 32 px／背板在组矩形内；像素带型 |
| R4 | 分组不调（中心只按 14 夹、标签紧贴角标） | 210/**4** | 364/**2** | 地图四角背板越界；`+1` 压背板；1280@150 上缘 G3 背板被表头盖住 |
| R5 | 背板画在角标之上（遮图标） | 210/0 | 364/**6** | 图标最亮像素下限（夜 0.02、昼 0.14 < 0.35／0.7；只有像素层能抓） |
| R6 | 1 px 边（22 px 版）而非 2 px | 210/0 | 364/**6** | 第 1 道边带变暗（夜 0.01、昼 0.05–0.11） |

补充记录：

- **判据校准**：`artp2b28-dev-20261022T0500Z/calibration-dev2-shots` 曾按“角标四角 2×2 px 为深色背板”判据跑到 364/**6**；实测圆角 9 的 32 px 背板在角标四角处是亮边，B04 角标本体缩到 28 px 后几乎填满方框。据此改为“两道边带均高于主题下限且比角标最外圈亮 0.2”，最终 run 364/0。该 6 条是判据迭代，不是产品失败。
- `b04-at-5d611f55-assert` 与 `b04-r2-assert` 分别用起点断言和 r2 断言跑 r2 产品：均 210/**1**，唯一失败为既有的 `outline and rotorless canvas = building canvas`（G2 v005 画布高 +36，美术接入 A1 遗留，与角标无关）；尺寸断言在两者均通过。[已验证]
- R1 shots 首次运行 18 张截图写完后引擎挂起 12 min（CPU≈2%，stderr 无 SCRIPT ERROR），手动 kill（exit 143）；同变异重试 5.6 s 正常结束 364/6。未复现，原因未查明（推断为窗口进程被系统节流等环境因素，未验证）。

## 5. 未做／未验证

- 未做（按派工）：v005 暖光调整、v004 冷光统一、其它角标、新 SVG 变体、30/32 px 变体、其余 5 场、菜单 UI、12 档、首次玩家；push／PR／merge。
- 未验证：Windows；物理 1920 显示器（截图均为离屏 SubViewport）；系统 DPI 缩放；性能/帧时（`StyleBoxFlat` 每帧最多新建一个，仅在有超温主角标时；未测）；截图人工审美与用户 1x 目视。
- `ft09_b04_runner.gd` 的尺寸断言改动不在受保护 42 job 集内，只有开发期断言运行；不能据此宣称该 runner 已在受保护全量中通过。
- 地图右缘的超温 `+N` 标签：测试只断言背板在地图内、标签在组矩形内且不压背板，**未断言标签本身是否伸出地图/被裁切**（与旧版同类的边缘风险）。
- 1x/2× 对比是机器裁切与像素计数，不等于用户对“够不够大/清不清楚”的判断；P2 是否关闭仍由用户目视决定。

## 6. P1／P2／P3

- P1：无。
- P2：无新增。原 P2 NIGHT-LIGHT-vs-B04 仍打开：22 px 版被用户判“不够”，r2 改为 28 px；**是否关闭由 PM→统筹复核 + 用户 1x 目视决定**。
- P3：
  1. 28 px 仍可能被嫌小/不够清楚；若用户目视仍不满意，可选 30/32 px，或改为矢量绘制角标（后者需另批，可能动 `art_b04` 资产）。不建议再用 6× 插值图判断。
  2. 合并组主模式是 heat-broken 时，组内超温成员不显示 28 px/背板（遵循“一组一个主角标”）。
  3. 昼景 2 px 边带判据余量仅 0.038；若后续改色/抗锯齿/截图管线，可能变临界，建议复核时留意并考虑提高昼间亮边对比。
  4. 地图边缘 `+N` 标签的裁切未断言（见 §5）。
  5. G1 转子冻结帧随启动时序变化，跨 run 像素对比必须剔除转子；如需完全确定，可在测试首帧前设 `reduced_motion`（改夹具，另议）。
  6. `ft09_b04_runner` 未纳入受保护 job 集（见 §5）。

## 7. 下一步

PM（Codex）首验：独立读 `field_view.gd:51–61, 311–351, 919–930`、`ft10_art_runner.gd:448–560, 750–805` 与 run 证据；目视 `artp2b28-analysis/diff-artp2r2-vs-artp2b28/crops/` 的 1x 图与 `plate-1920x1080-150-night-scene-1x.png`，再看整图 `run-20261022T053031Z-artp2b28/artshot-01/screens/plate-1920x1080-150-night.png` 与 `art-1920x1080-150-wA-night.png`。随后统筹复核、用户 1x 目视决定 P2 关闭。本分支不 push、不合并；用户对当前 SHA 的批准与协调者合并仍必需。
