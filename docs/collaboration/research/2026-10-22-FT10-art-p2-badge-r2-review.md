# FT-10 ART-P2-badge r2 PM 首验（28 px 超温角标）

日期：2026-10-22（CST）。角色：PM 首验（非执行者，只读）。本 session 模型：DeepSeek V4.1 Flash 1017；session ID 本会话未由环境提供，记为未知。对象：`P=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`，分支 `feature/ft10-art-p2-badge-r2` @ `2da69b1d`（起点 `5d611f55`；`f87b6067` feat → `7fb2ff97` test → `2da69b1d` docs）。研究根 `R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`。

标记：**[已验证]**＝本轮独立读取/复算/只读命令或截图目视实测；**[推断]**＝读源推理；**[待验证]**＝须后续实测。PM 未运行 Godot 引擎，未改产品/测试/证据/任务文件，只新增本报告；做了只读 git 核对、run 结果与 SHA 复算、JSON 数值复算、1x/2× 裁切与整图目视。

## 结论

**PM 首验：P1=0，无新增 P2 阻断；建议交统筹终验。** 本片在“ART-P2-badge r2 限定”范围内可接受：只把超温主角标从 22 px 增到 28 px，其它四种角标仍 22 px；32 px 背板＝28＋2×2、固定屏幕尺寸、图标在背板之上；分组中心 16 px 夹取、背板/标签/别组不重叠；命中/占格/几何/世界/seq 不变；受保护 run final PASS、42 job **28,168/0**、SHA 2,710、旧证据 0 diff。

**P2 NIGHT-LIGHT-vs-B04：产品/证据层面满足用户②，PM 建议可提交用户做关闭判断；程序上保持打开，待用户 1x 目视接受 + 统筹终验，PM 不关闭。** 28 px 相对 22 px 是明确的尺寸/边界增强，1x 夜景裁切可见冷白 2 px 环；但角标内部仍是暖琥珀，本方案是“边界线索”加强，不是消除暖冷并存。若用户 1x 仍嫌小，30/32 px 或矢量绘制需另立切片（会动 2 px 碰撞边距/分组几何），不在本分支夹带。

| # | 重点裁决 | 结论 |
| --- | --- | --- |
| 1 | 只 overheat 主角标 28 px、其它 22 px；32 plate＝28＋2×2；固定屏幕尺寸；图标在背板之上 | **通过**；代码判据唯一、headless 四档缩放、窗口 6 张 plate、R1/R2/R5 负控 |
| 2 | 分组中心 16 px clamp；组矩形/标签/别组不重叠；地图边缘/`+1` chip；命中/占格/几何/世界/seq 不变 | **通过（边界 chip 仍有 P3）**；四角 100% 夹取、`+1` 不压背板、world/occ/hit 前后一致；右缘 chip 未断言进地图 |
| 3 | 1x 原生＋2× 对比（非 6×）；前后变化只在 overheat 背板/转子；其它模式 0 变化 | **通过（证据范围需注明）**；18 图 pass、36 个超温背板 926–960 px、24 个其它模式角标 0、转子单列、84 个 1x/2× 裁切 |
| 4 | 受保护 run：57 结果/42 job **28,168/0**；final PASS；SHA 2,710/`59484a9c…`；75 PNG；116 gate | **通过**；逐项复算一致 |
| 5 | 无 art_b04/v005 暖光/v004 冷光/其它角标/经济/五 JSON/schema/旧证据改动；锚 16 | **通过**；分支 diff 仅 `field_view.gd`＋两个测试；受保护路径 0；锚 16 |
| 6 | P2 NIGHT-LIGHT-vs-B04 是否可关闭 | **产品/证据层面可关闭；程序上待用户 1x 目视 + 统筹终验**；不宣称暖冷并存消除 |

## 1. 身份、边界与独立核对

| 项 | 核对 | 结果 |
| --- | --- | --- |
| HEAD／分支 | `git rev-parse HEAD`、`git branch -vv` | `2da69b1d7f1e5c5fdaf602daddb31ac34190570f`；`feature/ft10-art-p2-badge-r2`；无 upstream [已验证] |
| 起点／提交链 | `git merge-base 5d611f55 HEAD`、逐提交 | 起点 `5d611f55d738a3de65cb7e3014e8f2f0aef507d9`；`f87b6067c0490cbd0cdf80e33e9b653399c836c9` feat → `7fb2ff97707343b8c48b6c7f0e9fa9bd79923ed7` test → `2da69b1d7f1e5c5fdaf602daddb31ac34190570f` docs；父链正确 [已验证] |
| 产品 diff | `git diff --numstat 5d611f55..7fb2ff97 -- src tests` | `src/formal/ui/field_view.gd` **+28/−16**；`tests/formal/ft09_b04_runner.gd` **+1/−1**；`tests/formal/ft10_art_runner.gd` **+122/−31**；非 docs 仅这三个文件 [已验证] |
| 提交隔离 | `git diff --name-only 7fb2ff97..2da69b1d -- src tests`、`-- . ':!docs'` | 均为空；docs 提交只加 docs/证据，非 docs 0 文件 [已验证] |
| 0 diff 集 | 逐路径 `git diff --name-only 5d611f55..HEAD` | `art_b04.gd`、`assets/formal/art-b04`、`assets/formal/art-v004`、`assets/formal/art-v005`、`art_v004.gd`、`art_v005.gd`、`field_art.gd`、`content`、`project.godot` 全 0；无经济/价格/五 JSON/schema/合同改动 [已验证] |
| 锚 | `git diff --name-only e6bfa1bb..HEAD -- src/formal` | 仍为 16 个声明 src（`formal_main`、`model/layout`、`model/progress`、`model/single_sale`、`model/world`、`save/blueprint_store`、`save/codec`、`session/session`、`ui/art_v005`、`ui/field_art`、`ui/field_view`、`ui/help_panel`、`ui/information_shell`、`ui/layout_dialog`、`ui/reasons`、`ui/tutorial_panel`）；本片只改 `field_view` [已验证] |
| 工作树 | `git status --porcelain --untracked-files=no` | 空（tracked clean）；既有未跟踪 `.gd.uid` 未入提交、非本片 diff [已验证] |
| 报告／交接 | 复算字节与 SHA256 | 报告 16,689 B／`098543e9c71fba2e957a03edab079f13a94c8ab0a3eb79383cdd86e8ac640af2`；交接 6,289 B／`19aa01bf46c866e3b7aa1a844e537acaf3e36724275478f84fc6767d0ce06c69`，均与派工前缀一致 [已验证] |
| 外部动作 | 分支/远端 | 无 upstream；无 push／PR／merge 记录 [已验证] |
| 身份口径 | 报告/交接自述 | 产品/测试/受保护 run：Claude Opus 5.5（`claude-opus-5-5`），session 沿用 `336c91c2-…`（推断）；docs 收尾 OpenCode DeepSeek `ses_e9dca0249fferi2Z2FbzP3p0oO`。PM 无法独立验证模型/session [自述；session 为推断] |

### 1.1 受保护 run 的身份

- `source-identity.json`：`snapshot_commit=7fb2ff97…`、`tests_commit_is_head=true`、`product_baseline=c231d27f…`、`product_diff` 106 项且全在 `product_diff_allowed`、无 overlay。[已验证]
- run 内 `source/src/formal/ui/field_view.gd` SHA256 `7de465cf98e886b524114f22656c8a56d98d7c57a8cebf1d98f3438e6023ce63`，与 `7fb2ff97` 的 blob 一致；`source/tests/formal/ft10_art_runner.gd` SHA256 `0cd2e52e29e52b6a2f22631ced863b469e02c85a28f5f90eb8e61e2cc6f59b4f`，与 `7fb2ff97` 的 blob 一致。[已验证]
- `fixed-input.json`：`equal_to_source` **153** 项；`import-cache-binding.json`：`count=697` 纹理缓存，`engine_sha256=c7cccbf8…`；`guard_sha256=9c969b4d8b3f…`。[已验证]
- 与 22 px run 的计数差：合计 +267；`art` 185→210（+25）、`artshot` 358→364（+6）、`ft07ui` 19,604→19,824（+220）、`pubd-s0/s1/default/boundary` 各 +4（+16）；全部 0 failures。[已验证]

## 2. 受保护全量 run（判据）

路径：`P/docs/verification/evidence/ft10/run-20261022T053031Z-artp2b28`。

| 项 | 复核值 |
| --- | --- |
| final | `pass=true`；`input_unchanged=true`；`changed_files=[]`；`defaults_identical_to_baseline=true`；`watched_os_paths_identical_to_baseline=true`；`home_canary_pass=true`；`declared_failures=null`；`superseded=null`；gate 文案“exact result set and exact statuses…no startswith; 0 failures” [已验证] |
| 结果集 | **57** 个结果精确集合：15 `PASS (compile only)` + 42 `PASS`；`expected` 与 `results` 键集合完全相同，无 startswith 放宽 [已验证] |
| 42 job | 逐 `*-result.json` 求和 **28,168 checks／0 failures**；art **210/0**；artshot **364/0**；ft07ui **19,824/0**；h 652/0；t2 198/0；m1 766/0；其余逐项 0 [已验证] |
| 保护 | **116** 个 `*process-gate.json` 的 `games` 全为 `[]`；无 22 px run1 的 Orca `EF-P5-TEST` 误判 [已验证] |
| PNG | **75** 个 PNG：72 张证据截图（18 artshot + 19 d1g1 + 12 hshot + 3 k4fshot + 4 lifero + 2 pubd-p0 + 1 pubd-readers + 2 pubd-s0 + 1 pubd-s1 + 6 t1bshot + 4 t2shot）+ `source/` 内 3 张项目原图（F01/F02）；不计 source 为 72，与 22 px run 相同 [已验证] |
| SHA256SUMS | **2,710** 个文件；`SHA256SUMS.json` 自身 SHA256 `59484a9c682b91f3b89d601ba834b645a3c5e4ab5efa1a8273f7490b44f46be9`；排除 `source/`、`inputs/`、`.godot`、`__pycache__`、home-canary、符号链接及自身；逐文件重算 **0 missing／0 mismatch／0 字节不符** [已验证] |
| 旧证据 | 按各自 `SHA256SUMS.json` 重算：artp2r2 **2,709**、t2fix **2,695**、t2r2 **2,695**、art2 **2,578**，均 0 missing／0 mismatch；`git diff --diff-filter=MDR 5d611f55..HEAD -- docs/verification/evidence` 为空 [已验证] |
| 与 22 px run | 27,901→28,168（+267）；art 185→210；artshot 358→364；ft07ui 19,604→19,824；pubd 四项各 +4；全部 0 failures [已验证；波动原因沿用报告推断] |

## 3. 重点核查

### 3.1 只 overheat 28 px、其它 22 px；32＝28＋2×2；固定屏幕尺寸；图标在背板之上

**通过。**

- 代码判据：`field_view.gd:56` `OVERHEAT_BADGE_PX := 28`；`:57–59` `BADGE_PLATE_PAD := 2`、`BADGE_PLATE_EDGE := 2`、`BADGE_PLATE_RADIUS := 9`；`:331–333` `badge_px(mode)` 仅 `overheat` 返回 28，其余返回 `ArtB04.BADGE_PX`=22；`:338–341` `badge_plate(g)` 仅 `g["mode"]=="overheat"` 返回 `g["badge"].grow(2)`（28→32），其它空 `Rect2()`；`:344–351` `_plate_box()` 2 px 边、圆角 9、抗锯齿。[已验证：源码]
- 组主模式由 `ArtB04.PRIORITY` 最严重者决定（`field_view.gd:307–310`）。合并组主模式为 heat-broken 时仍 22/无背板；组内超温成员不单独放大。符合“一组一个主角标”。[已验证：源码]
- 固定屏幕尺寸：28/32 是 view px 常量，不随 `basis.zoom_pct()` 缩放；headless 在 100/75/125/150% 断言 `badge_px` 映射 `[22,28,22,22,22]`、每组 overheat 28、其它 22、plate 32，且 `ArtB04.BADGE_PX` 仍 22；窗口 6 张 plate 的 42 条记录 `badge_size` 全为 overheat 28、其它 22。[已验证：art 210/0、shots 42 行]
- 图标在背板之上：`_draw()` 先 `draw_style_box(plate_box, pr)`，再 `draw_texture_rect(badge_texture, g["badge"], false)`（`field_view.gd:919–926`）；R5（背板画在角标之上）headless 210/0、shots 364/**6**，仅像素层图标下限抓住（夜 0.02、昼 0.14 < 0.35/0.7）。[已验证]
- R1（28 加到所有主角标）headless 210/**13**、shots 364/**6**；R2（超温仍 22/背板 26）210/**13**、364/**6**；说明“只 overheat 28”和 28/32 尺寸断言有区分力。[已验证]
- 视觉：1x 裁切 `art-1920x1080-150-wA-night-overheat0-1x.png`（100×48）与 2×（196×96）显示改后角标明显大于改前，白色环清楚；整图 `plate-1920x1080-150-night.png` 中 G3/G2/G1 三个超温角标均为 28，其它 heat-broken/expired/repairing/paused 仍 22。[PM 目视，非用户审美验收]
- 视觉事实：32 px plate 的 2 px 带全部是冷白边；深色填充在 28 px 角标下方，主要在角标圆角/透明边露出。因此成品是“深色 B04 角标＋2 px 冷白环”，不是“2 px 深色底环＋2 px 白边”。这与 28＋2×2/碰撞边距约束一致；若要更厚的深色底环，需更大 plate/改资产，另批。[已验证：代码绘制顺序 + 1x 目视]

### 3.2 分组中心 16 px clamp；组矩形/标签/别组不重叠；地图边缘/`+1` chip；命中/占格/几何/世界/seq 不变

**通过（边界 chip 仍有 P3）。**

- `_shape()`（`field_view.gd:311–315`）：overheat `bp=28`、`h=14`、`hk=14+2=16`，中心夹到距地图边 16 px；其它模式 `hk=11`。因此 32 px 背板完整留在地图内。[已验证：源码 + 四角 headless]
- 组矩形：`e["badge"]` 28/22；overheat 有 chip 时 `bx = badge.end.x + 2`，`chip.position.x = bx + 1`（即背板右缘 +1）；`e["rect"] = badge.merge(chip).grow(2)`（`:320–328`）。无 chip 时 overheat rect 恰为 32×32；有 chip 时 plate 是 rect 子集。[已验证：源码]
- headless `ART-plate-day/night` 在四档缩放断言：plate 32 在组矩形内、在地图内、不压本组 chip、不与任何别组 rect/badge 相交、组矩形互不相交；`ART-plate-chip` 断言 `+1` chip 从 plate 右缘 +1 开始、不与 plate 相交、在组矩形内。[已验证：art 210/0]
- 四角：三个超温设备分别平移到地图四角内 3 px，overheat 中心被夹到距边 16 px，32 px 背板完整留在地图内；每主题角点样本 ≥12，`plate_bad` 无失败。[已验证]
- 世界/占格/命中：重绘、四档缩放、恢复原视口前后，`JSON.stringify(world)`（含 seq）、`occ`、全部格中心 `hit_map` 相同。[已验证]
- 残余（P3）：右缘 `+N`/`N座` chip 只断言“在组矩形内、不压 plate”，**未断言 chip 本身在地图内**。overheat 中心夹到 `mr.end-16` 时，plate 右缘＝`mr.end`，chip 左缘＝`mr.end+1`；`clip_contents=true` 且 `map_rect.end.x=size.x`，chip 会完全落在 FieldView 外被裁切。22 px 版的 chip 也在 `map.end+1`（clamp 11＋badge 11），所以不是 r2 新引入；28 px 只在未到边缘时让 chip 相对右移 2 px。见 §5 P3-3。
- 残余（P3）：选中态环半径改为 `badge_px(mode)*0.5+3`（`field_view.gd:929–930`），overheat 为 17；plate 半宽 16，chip 左缘 17，环在半径 16–18 间绘制且画在 chip 之后，可能贴/压 chip 左缘 1 px；无该组合像素测试。见 §5 P3-4。

### 3.3 1x 原生＋2× 对比（不是 6×）；前后变化只在 overheat 背板/转子；其它模式 0 变化

**通过（证据范围需注明，见 P3）。**

- `badge_diff_r2.py`：输入两次受保护 run 的同名截图与 `shots.json`；plate 矩形取改后 28 px 角标外扩 2 px（32），加 1 px 抗锯齿余量；转子矩形单列；1x 原生、2× 最近邻（每像素 2×2 块），无 6×。[已验证：工具源 + 84 个裁切]
- `diff.json`：**pass**，18 个同名截图（12 `art-*` + 6 `plate-*`）。有超温组的 12 张图各有 3 个超温 plate，每个 **926–960** 个变化像素；`changed_outside_plates_first20` 全空；所有变化在 32 px plate +1 px 内（除单列转子帧）。[已验证]
- 其它四种主模式：6 张 `plate-*` 每张 4 个角标，`changed_px_in_other_badges` 全为 **0**；共 24 个其它模式角标 0 变化。12 张 `art-*` 的夹具本身没有其它模式角标（`other_mode_badges=0`），其 `cold=[]` 不是“其它模式 0 变化”的像素证明；产品结论另由 headless 五模式 + R1/R2 支持。[已验证：diff.json + 夹具]
- 世界 B（无超温）：除 G1 转子帧外 0 变化；转子帧单列 **0–1,440** px，不判失败（`reduced_motion` 冻结前帧数随启动时序）。[已验证]
- 裁切 **84** 个 PNG：36 个超温角标 ×（1x+2x）＝72 + 6 张 `plate-*` 五模式场景 ×（1x+2x）＝12；示例尺寸 `art-...-1x` 100×48、`-2x` 196×96；`plate-1920...-scene-1x` 628×822、`-2x` 1256×1640。[已验证]
- 视觉：1x 是判断图；2× 只用于看像素。改后 28 px 角标在 1x 下比 22 px 明显大，2 px 冷白环清楚；改前/改后其它四模式保持原样。[PM 目视]

### 3.4 2 px 亮边的机器测量（记录，不是审美判定）

来自 `artshot-01/shots.json` 的 42 条 plate 记录（6 张图 × 7 组）：[数值已验证]

| 主题 / 模式 | 第 1 px 边带 | 第 2 px 边带 | 角标自身最外圈 | 图标最亮 |
| --- | --- | --- | --- | --- |
| 夜 overheat（9 组） | 0.555–0.820 | 0.637–0.828 | 0.286–0.335 | 0.494–0.507 |
| 夜 其它四模式（各 3 组） | 0.127–0.299 | 0.127–0.305 | 0.292–0.428 | 0.355–0.534 |
| 昼 overheat（9 组） | 0.638–0.827 | 0.769–0.859 | 0.096–0.137 | 0.906 |
| 昼 其它四模式（各 3 组） | 0.341–0.515 | 0.391–0.515 | 0.165–0.226 | 0.872–0.955 |

判据下限：夜 0.45、昼 0.6；overheat 两道边带最小值还须比自身最外圈亮 0.2。实测最小余量 **0.22395**（夜 `plate-1280x720-100-night`）；夜最低 0.555 对 0.45 余 0.105；昼最低 0.638 对 0.6 仅余 **0.038**；其它模式最高 0.515（昼）/0.305（夜），无带型。[已验证]

### 3.5 变异负控（开发期，非受保护）

`artp2b28-mutations-20261022T0511Z`：每变异 headless+shots，跑后 `git checkout` 恢复；`field_view.gd` 前后 SHA 同为 `7de465cf…`（= `f87b6067`）。

| 变异 | headless | shots | 被谁抓 |
| --- | --- | --- | --- |
| R1 28 加到所有主角标 | 210/**13** | 364/**6**（retry） | 每模式尺寸、四档缩放、角落 |
| R2 超温仍 22/背板 26 | 210/**13** | 364/**6** | 28/32 断言、边带型 |
| R3 背板 34（pad 3） | 210/**11** | 364/**6** | 32/plate 在组矩形内、像素带型 |
| R4 分组不调（中心只按 14 夹、chip 紧贴） | 210/**4** | 364/**2** | 四角越界、`+1` 压 plate、1280@150 上缘被表头盖 |
| R5 背板画在角标之上 | 210/0 | 364/**6** | 图标最亮像素（夜 0.02/昼 0.14） |
| R6 1 px 边（22 px 版） | 210/0 | 364/**6** | 第 1 道边带变暗 |

R1 shots 首次运行 18 张截图后引擎挂起约 12 min（CPU≈2%，stderr 无 SCRIPT ERROR），手动 kill（exit 143）；同变异重试 5.6 s 正常 364/6。未复现，原因未查明（推断环境/窗口进程节流，未验证）。[已验证为记录；原因为推断]

## 4. P2 NIGHT-LIGHT-vs-B04：是否可关闭

**PM 判断：产品/证据层面可以关闭；程序上不由 PM 关闭，保持打开，待用户 1x 目视接受 + 统筹终验。**

理由：

1. **用户已选②**：`R/decisions/2026-10-22-art-p2-badge-enhancement.md` 明确“加强超温角标；不降低 v005 暖光、不统一/修改 v004 冷光、不改其它 B04 角标”。本片逐项一致，没有夹带暖光/冷光/其它角标改动。[已验证]
2. **增强是明确的**：22→28 px（线性 +27%、面积 +62%），亮边 1→2 px；1x 夜景裁切可见清晰的冷白环；夜边带 0.555–0.828 对自身最外圈 0.286–0.335，最小余量 0.224。昼夜、1280/1920、v005 G3/G2 + v004 G1 均有前后对比。[已验证数值；审美为用户判断]
3. **证据闭环**：other-mode 0 变化、world B 仅转子、旧证据 0 diff、受保护 run 0 失败、R1–R6 负控。没有发现会阻断 P2 判断的产品/证据缺陷。[已验证]
4. **不能宣称“消除”**：角标内部仍是暖琥珀；`contrast` 记录中夜 badge inner 0.131–0.135、14 px 环 0.207–0.259，主要改善在**边界**而非内部色相。若用户原始不适是“整体色相相同”，本方案只是缓解；关闭记录应写“用户接受②的缓解”，不是“NIGHT-LIGHT-vs-B04 已从美术上消除”。[已验证数值；结论依赖用户]
5. **PM 1x 目视**：28 px 比 22 px 明显更清楚，白环在夜景可辨；PM 不因“仍可能嫌小”阻断交付，但也不替用户做审美验收。28 px 仍由 64 px 导入纹理（32 px SVG×2）缩小绘制，1x 无放大插值但可能有轻微缩小滤波（P3-11）；若用户仍嫌小或仍觉得模糊，30/32 px 或矢量绘制需另立切片；30 px 需 34 px plate、32 px 需 36 px plate，都会超过当前 2 px 碰撞边距，必须同步调分组几何/测试，不是改一个常量。[推断：按当前 pad/碰撞公式]

## 5. P1／P2／P3

**P1：0。**

**P2：无新增阻断。** 原 P2 NIGHT-LIGHT-vs-B04 仍为决策项：产品/证据层面满足用户②，关闭动作待用户 1x 目视 + 统筹终验；不由 PM 关闭。

**P3（记录，不阻断）：**

| # | 项 | 判断 | 建议 |
| --- | --- | --- | --- |
| P3-1 | 报告 §3.2 `/ README` 写“所有变化都落在 32 px 背板 +1 px 内”；但世界 A 图还有 **851–900** 个转子像素（1280@100 wA day 900、1280@150 wA night 851；`plate-1920x1080-150-day` 1,440），工具把转子单列，`changed_outside_plates_first20` 为空不等于“所有变化”都在背板内 | docs 口径不精确；不影响 pass（转子已单列） | docs-only 改为“除单列的 G1 转子帧外，所有变化都在背板 +1 px 内” |
| P3-2 | “其它四种主模式 0 变化”的像素证据只来自 6 张 `plate-*`（24 个角标）；12 张 `art-*` 夹具没有其它模式角标，`cold=[]` 不是像素证明 | 产品结论仍由 headless 五模式 + 6 张 plate + R1/R2 支持；证据范围需注明 | docs-only 注明“other-mode 像素证据仅 plate-*”；若要 art-* 覆盖需改夹具/另立五模式 shot |
| P3-3 | 右缘 `+N`/`N座` chip 未断言在地图内：clamp 只预留 plate（16），overheat 在右缘时 plate 右缘＝map.end、chip 左缘＝map.end+1；`clip_contents=true` 且 `map_rect.end.x=size.x`，chip 会完全落在 FieldView 外被裁切。22 px 版的 chip 也在 map.end+1（clamp 11＋badge 11），不是 r2 新引入；28 px 只在未到边缘时相对右移 2 px | 旧版同类边缘风险；非本片新增；右缘多条件组会丢 chip 文本 | 补“overheat + chip 在地图右缘”的 headless/像素断言，或把 chip 宽度纳入 clamp/预留；不改本分支结论 |
| P3-4 | 选中态环（overheat 半径 17，宽 2）与 chip 左缘（plate.end+1=17）相切/可能压 1 px；环画在 chip 之后；无“选中 overheat 组 + chip”像素测试 | 22 px 版已有类似 P3；r2 调整半径/chip 后仍未测 | 补一张选中态 + chip 的 1x 截图/断言，或接受为维护性记录 |
| P3-5 | heat-broken 合并组：主模式 heat-broken 时仍 22/无 plate，组内 overheat 不放大；符合“一组一个主角标”，但 ft10 plate_world 没有“heat-broken+overheat”合并组，像素层未测；ft09 `state_world` #10 有该组合（headless，非受保护） | 设计一致；保护集/像素覆盖不足 | 若产品要求“组内超温也提示”，另立信息设计切片；否则 docs 记录即可 |
| P3-6 | 32 px plate 恰等于碰撞矩形；`status_groups` 只在真重叠（`Rect2.intersects`）时合并，两个组矩形**仅接触**（组中心距恰为 32 px）时不会合并，plate 会零间距相接，形成双白边/无间隙；正常 cell step 为 96×72@100%（72×54@75%），相邻设备不会触发，只有组中心均值恰好接近时才可能；当前夹具未构造 | 不是“重叠”；风险低，但测试只断言不重叠、未断言最小间隙 | 若要保证间隙，需把 plate 缩到碰撞矩形内或调分组间距；本片不改，记录即可 |
| P3-7 | `ft09_b04_runner.gd:168` 改为 `FieldView.badge_px(mode)`，但 `state_world` #10 是 heat-broken+overheat+paused（主模式 heat-broken=22）；crowd 的 heat-broken 组也含 overheat 成员（heat 200000），主模式仍是 heat-broken=22；**没有纯 overheat 主模式组**，所以该断言并未实际覆盖 28；且该 runner 不在受保护 42 job 集 | 报告“尺寸断言在两者均通过”偏宽；28 的真实覆盖在 ft10 210/0 | docs 注明；如要 ft09 覆盖 28，加一个纯 overheat 组或把 ft09 纳入保护集 |
| P3-8 | 昼景 2 px 边带最低 0.638 对 0.6 下限仅余 0.038；夜 0.555 对 0.45 余 0.105 | 判据临界；当前 pass | 若后续改色/抗锯齿/截图管线，复核昼间亮边对比或调整下限并重跑 |
| P3-9 | G1 转子冻结帧随启动时序变；跨 run 像素 diff 必须剔除 `rotor_px`；本片已单列 0–1,440 | 已知；工具已处理 | 如需完全确定，测试首帧前设 `reduced_motion`（改夹具，另议） |
| P3-10 | `R/tasks/ART-P2-badge-r2-dispatch.md:4` 仍写 `P=.../energy-factory-formal-f1`，实际 worktree 是 `energy-factory-art-p2-r2`；报告/交接路径正确 | 协调 docs 陈旧，不影响产物 | docs-only 修正派工工作目录，避免后续误用 |
| P3-11 | 28 px 仍由同一 64 px 导入纹理（32 px SVG ×2，`svg/scale=2.0`）缩小绘制（约 0.4375×），不是原生 28 px 位图；1x 无放大插值，但仍有缩小滤波，图标边缘可能轻微软 | 当前 1x 目视可辨；用户原始“模糊”主要来自 6× 硬放大，已消除 | 若用户仍觉得模糊，考虑矢量绘制/专用 28 px 资产（另批，可能动 art_b04/资产登记） |

**其它限制（不写通过）：**

- run gate 本次 116 个全空，未复现 22 px run1 的 Orca 消息误判；但 gate 正则仍含 `EF-P5-TEST`，建议工具切片只匹配真实游戏/编辑器进程或排除 Orca 终端（22 px P3-5 未修）。R1 shots 12 min 挂起是开发期窗口进程问题，不是 gate；受保护 run 未复现。
- 性能/帧时未测：`StyleBoxFlat` 每帧最多新建一个（仅在有超温主角标时），plate 逐组 `draw_style_box`；未测帧时/纹理内存。
- 未测 Windows、物理 1920 显示器、系统 DPI 缩放；截图均为离屏 SubViewport。
- 未测其它 5 场、菜单 UI、12 档、首次玩家。
- 未测 `ft09_b04_runner` 在受保护全量中的通过；它不在 42 job 集，只有开发期 210/1（唯一失败为既有 G2 v005 画布高 +36）。
- 1x/2× 是机器裁切与像素计数，不等于用户对“够不够大/清不清楚”的判断；P2 关闭仍由用户 1x 目视决定。

## 6. 接受范围（ART-P2-badge r2 限定）

**接受（PM 首验层面，交统筹终验）：**

- 仅 `mode=="overheat"` 的主角标 28 px；32 px plate＝28＋2×2；2 px 冷白边、圆角 9；其它四种主模式仍 22 px / 无 plate；`ArtB04.BADGE_PX`、B04 冻结 SVG、v004/v005 灯光、其它角标 0 改动。
- 固定屏幕尺寸（四档缩放）；图标在背板之上；R5/R6 像素负控有效。
- overheat 中心 16 px clamp；plate 在组矩形/地图内；不压本组 chip；不与别组 rect/badge 相交；`+1` chip 在 plate 右缘 +1；world/occ/hit/seq 不变。
- 受保护 run final PASS、57 结果/42 job **28,168/0**、art **210/0**、artshot **364/0**、116 gate 全空、75 PNG（72+3）、SHA **2,710/`59484a9c…44f46be9`**、旧证据 4 套 0 mismatch。
- 22 px→28 px 像素差 18 图 pass、36 个超温 plate 926–960、24 个其它模式角标 0、world B 仅转子、84 个 1x/2× 裁切（非 6×）。
- R1–R6 负控；恢复 SHA `7de465cf…`。

**不接受为已完成／不覆盖：**

- M2、美术整体、FT-10 完成、Windows、物理 1920、系统 DPI、性能/帧时/纹理内存、用户审美/1x 目视。
- 30/32 px、矢量绘制、更粗/不同色亮边等变体；合并组 heat-broken+overheat 的像素证据；选中态+chip 像素；地图右缘 chip 裁切；相邻超温组零间距；overview/compact 地图层级的 28 px 密度。
- 任何“已合并/可发布”结论；本分支无 push/PR/merge，用户对当前 SHA 的批准与协调者合并仍必需。

## 7. 下一步

1. **统筹终验**：独立复核本报告、`2da69b1d` 当前 SHA、run `run-20261022T053031Z-artp2b28`、diff/裁切、R1–R6 与旧证据 SHA；不要只依赖 PM 首验。
2. **用户 1x 目视**：先看
   - `P/docs/verification/evidence/ft10/artp2b28-analysis/diff-artp2r2-vs-artp2b28/crops/plate-1920x1080-150-night-scene-1x.png`
   - `…/art-1920x1080-150-wA-night-overheat0-1x.png`
   - `P/docs/verification/evidence/ft10/run-20261022T053031Z-artp2b28/artshot-01/screens/plate-1280x720-100-night.png`
   - `…/art-1280x720-100-wA-night.png`
   再决定：接受 28 px 并关闭 P2（记录为“用户接受②的缓解”），或要求 30/32 px/矢量（另立切片，需同步改分组几何/碰撞边距）。
3. **docs-only 清理（可选）**：§5 P3-1/P3-2/P3-7/P3-10 的措辞/范围/派工路径；不改产品、不重跑。
4. **可选补测**：右缘 chip、选中态+chip、heat-broken+overheat 合并组像素；是否把 `ft09_b04_runner` 纳入受保护 job 集。均另列，不夹带本分支。
5. **不关闭 FT-10/M2；不合并、不 push；不把本报告当用户批准或最终验收。**

## 8. 独立性与限制

- PM 未参与实现，未运行 Godot 引擎；结论基于源码、diff、测试源、run/final/SHA 复算、JSON 数值复算、1x/2× 裁切与整图目视。不是第三方盲审；统筹终验仍需独立进行。
- 独立复算了 run 2,710 个文件与 4 套旧证据（2,709/2,695/2,695/2,578），0 missing／0 mismatch；这是只读复算，不替代引擎运行。
- 未做 Windows、物理 1920、系统 DPI、帧时间/纹理内存、选中态/chip 像素、heat-broken+overheat 合并组像素、右缘 chip 裁切、相邻超温组零间距、overview/compact 层级、用户审美。
- 工作树存在既有未跟踪 `.gd.uid`（引擎生成，未入提交）；tracked clean，未由本报告改动。
- 执行者模型/session 为自述；PM 未独立验证。本报告只新增 `R/research/2026-10-22-FT10-art-p2-badge-r2-review.md`，未改产品/测试/证据/任务文件。

## 附：关键证据路径

- 报告：`P/docs/verification/FT10-art-p2-badge-r2.md`（16,689 B／`098543e9…640af2`）
- 交接：`P/docs/handoff/handoff-ft10-art-p2-badge-r2-20261022.md`（6,289 B／`19aa01bf…0ce06c69`）
- 判据 run：`P/docs/verification/evidence/ft10/run-20261022T053031Z-artp2b28/`（`final-integrity.json`、`art-01-result.json`、`artshot-01-result.json`、`artshot-01/shots.json`、`SHA256SUMS.json`、`*process-gate.json`）
- 22→28 对比：`P/docs/verification/evidence/ft10/artp2b28-analysis/diff-artp2r2-vs-artp2b28/`（`diff.json`、84 个 `crops/*-1x.png`/`*-2x.png`）
- 开发期/变异：`P/docs/verification/evidence/ft10/artp2b28-dev-20261022T0500Z/`、`…/artp2b28-mutations-20261022T0511Z/`
- 工具：`P/docs/verification/evidence/ft10/artp2-r2-tools/`（`badge_diff_r2.py`、`mutate_r2.py`、`seq.sh`、`waitidle.sh`）
- 派工/决定：`R/tasks/ART-P2-badge-r2-dispatch.md`、`R/decisions/2026-10-22-art-p2-badge-enhancement.md`；22 px PM/统筹：`R/research/2026-10-22-FT10-art-p2-badge-review.md`、`R/research/2026-10-22-FT10-art-p2-badge-coordinator-acceptance.md`
