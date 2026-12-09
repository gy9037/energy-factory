# FT-10 ART-P2-badge PM 首验（超温角标加强）

日期：2026-10-22（CST 12:30 前后完成）。角色：PM 首验（非执行者，只读）。本 session 模型：DeepSeek V4.1 Flash 1017；session ID 本会话不可见，记为未知。对象：`P=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`，分支 `feature/ft10-art-p2-badge` @ `5d611f55`（起点 `3c67d44a`）。执行者报告 `P/docs/verification/FT10-art-p2-badge.md`（11,845B／SHA `82006489…dc0e`）与交接 `P/docs/handoff/handoff-ft10-art-p2-badge-20261022.md`（4,332B／SHA `e52df252…48a8`）。

标记：**[已验证]**＝本轮独立读取/复算/只读命令实测；**[推断]**＝读源推理；**[待验证]**＝须后续实测。PM 未运行 Godot 引擎，未改产品/测试/证据/任务文件，只新增本报告；做了只读的 git 检查、四套 `SHA256SUMS` 复算和截图目视。读源后 `git status --porcelain --untracked-files=no` 仍为空。

## 结论

**PM 首验：P1=0，P2 无新增阻断；建议交统筹终验。** 本片在“ART-P2-badge 限定”范围内可接受，不关闭 FT-10/M2，不自我验收，不合并、不 push，不写 M2／美术整体／物理 1920／Windows／性能通过。

- **P2 NIGHT-LIGHT-vs-B04：建议可关闭（产品/证据层面），但关闭动作属于统筹终验 + 用户目视，不由 PM 执行。** 用户已选②“加强超温角标”；本片按 26px 固定背板 + 1px 冷白边实现，要求的 1280/1920 夜景前后对比、v005 G3/G2 与 v004 G1、其它模式 0 变化均成立。残余是“1px 亮边是否足够醒目”的审美判断；若用户 1x 目视仍嫌弱，保持 P2 打开，另立 pad 3 + 分组边距（动几何）的新切片，本分支不夹带。
- **P3（记录，不阻断）**：加强主要来自 1px 冷白边（深色填充仅 1px）；合并组主模式为 heat-broken 时无背板；合并组带 chip 时背板右缘与 chip 有 1px 叠接且无像素测试；G1 转子帧跨 run 时序差；run1 process gate 被 Orca 消息文本误判；`artp2-dev…/README.md` 仍把已中止的 run1 写成判据；报告“同 runner”措辞不精确；报告/dev README 把转子差 900/0 的归属写反。
- **接受范围**：只接受本片“只给 overheat 主角标加背板/亮边”的产品与证据；不接受为 M2、美术整体、FT-10 完成、Windows、物理 1920、性能或用户审美通过。

| # | 重点裁决 | 结论 |
| --- | --- | --- |
| 1 | 仅 overheat 主角标有背板，其它模式 0 变化 | **通过**；代码判据 + 五模式 headless + 前后像素 diff + M1/M5 负控 |
| 2 | 背板 26px=22+2、固定屏幕尺寸、画在角标之下、不遮图标、1px 冷白边 | **通过**；四档缩放、三尺寸×昼夜、图标最亮像素、M2/M3/M4 负控 |
| 3 | 不压别组角标/不越碰撞边距；命中/占格/几何/世界/seq 不变 | **通过**；分组矩形包含断言 + 世界/occ/命中重绘前后一致；残余 chip/选中态未像素测试 |
| 4 | 前后像素差只在 overheat 背板与转子帧 | **通过**；art2→run2 12 张、无背板对照 18 张，其它模式 0 变化，转子单列 |
| 5 | P2 NIGHT-LIGHT-vs-B04 是否可关闭 | **建议关闭**，条件：统筹终验 + 用户 1x 目视接受；不宣称暖冷并存问题被“消除” |
| 6 | P3 各件 | 记录，不阻断；详见 §6 |

## 1. 身份、边界与独立核对

| 项 | 核对 | 结果 |
| --- | --- | --- |
| HEAD／分支 | `git rev-parse HEAD`、`git branch --show-current` | `5d611f55d738a3de65cb7e3014e8f2f0aef507d9`；`feature/ft10-art-p2-badge`；无 upstream [已验证] |
| 提交序列 | `git log 3c67d44a..HEAD` | `62484322` feat（产品）→ `046d51d0` test → `5d611f55` docs；父链逐级正确 [已验证] |
| 产品 diff | `git diff --numstat 3c67d44a..HEAD -- src tests` | `src/formal/ui/field_view.gd` **+32/−0**；`tests/formal/ft10_art_runner.gd` **+197/−2**；非 docs 仅这两个文件 [已验证] |
| 提交隔离 | `git show --name-only 62484322`／`046d51d0`；`git diff --name-only 046d51d0..5d611f55 -- . ':!docs'` | feat 只 `field_view.gd`；test 只 `ft10_art_runner.gd`；docs 提交 0 个非 docs 文件 [已验证] |
| 0 diff 集 | 逐路径 `git diff --name-only` | `art_b04.gd`、`assets/formal/art-b04`、`assets/formal/art-v004`、`assets/formal/art-v005`、`art_v004.gd`、`art_v005.gd`、`field_art.gd`、`content/formal-f1-content-1.0.0` 五 JSON、`project.godot` 均 0；`git diff --diff-filter=MDR 3c67d44a..HEAD -- docs/verification/evidence` 为空 [已验证] |
| 锚 | `git diff --name-only e6bfa1bb..HEAD -- src/formal` | 仍为 16 个声明 src：`formal_main`、`model/layout`、`model/progress`、`model/single_sale`、`model/world`、`save/blueprint_store`、`save/codec`、`session/session`、`ui/art_v005`、`ui/field_art`、`ui/field_view`、`ui/help_panel`、`ui/information_shell`、`ui/layout_dialog`、`ui/reasons`、`ui/tutorial_panel`；本片只改其中 `field_view` [已验证] |
| 工作树 | `git status --porcelain --untracked-files=no` | 空（tracked clean）；另有既有未跟踪 `.gd.uid`，未入提交、非本片 diff [已验证] |
| 报告/交接哈希 | 复算字节与 SHA256 | 报告 11,845B／`82006489c8edd3ca38b294e316544c0b4e7e3f2f77f81ab3a19fea0aa722dc0e`；交接 4,332B／`e52df25254cc7f05a2900b35bcbb4abc8e8070327bc3e119fccd104c7eff48a8`，均与派工给的前缀一致 [已验证] |
| 身份口径 | 报告/交接自述 | 执行者 Claude Opus 5.5（`claude-opus-5-5`），session `336c91c2-…` 由执行者自报并标注“取自后台任务输出路径，推断”；PM 无法独立验证模型/session [已验证为自述；session 为推断] |

### 1.1 受保护 run（判据）：`docs/verification/evidence/ft10/run-20261022T040246Z-artp2r2`

快照 `046d51d0`（`source-identity.json` 的 `tests_commit_is_head=true`；产品基线 `c231d27f`）；驱动由 t2fix `ft10_run.py` 复制，diff 仅 docstring 与 canary 文案两处，`launch_guard.py` SHA `9c969b4d…` 与 t2fix 相同 [已验证]。

| 项 | 复核值 |
| --- | --- |
| final | `pass=true`；`input_unchanged=true`；`changed_files=[]`；`defaults_identical_to_baseline=true`；`watched_os_paths_identical_to_baseline=true`；`home_canary_pass=true`；`declared_failures=null`；`superseded=null` [已验证] |
| 结果集 | **57** 个结果精确集合：15 `PASS (compile only)` + 42 `PASS`；无 startswith 放宽 [已验证] |
| 42 job | 逐 `*-result.json` 求和 **27,901 checks／0 failures** [已验证] |
| 新 job | `art` **185/0**；`artshot` **358/0** [已验证] |
| 其它 | `h` 652/0；`t2` 198/0；`m1` 766/0；`ft07ui` 19,604/0；其余逐项 0 failures [已验证] |
| 保护 | 116 个 `*process-gate.json` 的 `games` 全为 `[]` [已验证] |
| SHA256SUMS | 2,709 文件；`SHA256SUMS.json` 自身 SHA256 `9acc1df8b785538b3dfcb3052da6efdc978714f31d21d109b8c467bb708c0e9f`；我用 stdlib 逐文件重算 2,709 条，0 missing／0 mismatch [已验证] |
| 与 t2fix 计数差 | 仅 `art` 129→185、`artshot` 238→358（新增断言），`ft07ui` 19,819→19,604、`pubd-s0/s1/default/boundary` 各 −4；其它 job 计数不变，均 0 failures [已验证；波动原因沿用既有推断] |
| 旧证据 | t2fix 2,695、t2r2 2,695、art2 2,578 文件按各自 `SHA256SUMS.json` 逐条重算，0 missing／0 mismatch；git MDR 为空 [已验证] |

### 1.2 run 1 与负控

- **run 1 `run-20261022T035609Z-artp2`**：同快照，26 个结果文件（15 parse + 11 个非 parse job），11 job 合计 22,597/0；`h` 引擎 stdout `checks=652 failures=0`、`h-01-exit.json` `exit=0`，但 `after-h-01-process-gate.json` 命中一个 Orca `terminal send` 进程：其命令行正文含字面量 `EF-P5-TEST`（统筹定时检查消息），匹配 gate 的 `/Contents/MacOS/(Godot|Energy)|EF-P5-TEST`。不是游戏/编辑器实例；驱动禁止覆盖已有结果，run 1 原样保留，SHA256SUMS 1,425 文件／`a50d8db5…`。**run 1 不是判据，run 2 才是。** [已验证]
- **变异负控 M1–M5**（开发期，非受保护）：M1 headless 185/**8**、shots 358/**6**；M2 185/**0**、358/**6**；M3 185/**8**、358/**6**；M4 185/**6**、358/**4**；M5 185/**4**、358/**6**。`restored-sha256.txt` = `f00507ca…` = 当前 `field_view.gd`；git tracked clean [已验证]。
- **无背板对照**（旧 `field_view.gd` = `3c67d44a` 版 SHA `5191a725…` + 新 runner）：shots **358/6**，6 条恰为 6 个 `plate-*` 的 overheat 背板断言；开发期正版 headless 185/0、shots 358/0 [已验证]。

## 2. 重点裁决

### 2.1 仅 overheat 主角标有背板，其它模式 0 变化

**通过。** 代码判据只有一处：`field_view.gd:326–329` 的 `badge_plate()` 在 `g["mode"] != "overheat"` 时返回空 `Rect2()`；`g["mode"]` 由 `_shape()` 按 `ArtB04.PRIORITY = ["heat-broken","overheat","normal-expired","repairing","paused"]` 取组内最严重者。`field_view.gd:909–914` 只在该矩形有面积时画背板，随后画原 B04 角标。`art_b04.gd` 逐字节未改 [已验证]。

证据链：

- `ART-plate-day/night` 在 100/75/125/150% 四档断言：每个组角标 22px；`badge_plate` 对 overheat 恰为 `badge.grow(2)`（26px），其它模式为空；100% 时五种主模式都在图上 [已验证：art 185/0 中的 8 条 per-theme 断言]。
- 窗口 `plate-*` 的 42 条记录 = 6 张图 × 7 组（3 overheat + 4 其它）；其它四种模式每组 `plate_px` 为空、`fill/edge` 带型不成立；overheat 全部 `edge > fill + 0.2` 且 `fill < 0.15` [已验证]。
- 无背板对照（旧 `field_view.gd` + 新 runner）→ run 2：6 张 `plate-*` 的 `other_mode_badges` 为 0、`changed_px_in_other_badges` 为 `[0,0,0,0]`；12 张 `art-*` 夹具本身没有其它模式角标（cold 为空，§2.4/P3-9）；其它模式角标的产品结论仍成立 [已验证：6 张像素记录 + headless 五模式]。
- 负控 M1（背板加到所有角标）8+6 被抓；M5（heat-broken 也加背板）4+6 被抓；M2 只有像素层 6 条抓到“背板在角标之上” [已验证]。

**合并组例外（P3，不是缺陷）**：若合并组的主模式是 heat-broken（比 overheat 更严重），该组显示 heat-broken 角标、无背板，即使组内有超温成员；这遵循“一组一个主角标、按 PRIORITY 取最严重”的现规则。代码判据明确；`plate_world` 只覆盖单模式组，未单独构造“heat-broken 主模式 + 组内 overheat”合并组做像素测试 [已验证：代码/单模式；合并组合未测]。

### 2.2 26px=22+2、固定屏幕尺寸、画在角标之下、1px 冷白边

**通过。**

- `BADGE_PLATE_PAD := 2`（`field_view.gd:55`），`badge_plate()` 返回 `g["badge"].grow(2)`；`g["badge"]` 是固定 `ArtB04.BADGE_PX = 22` 的 view-px 矩形（`art_b04.gd:9`），不随地图缩放。四档缩放断言角标 22px、背板 26px；窗口 1280@100/150、1920@150 × 昼夜的 `badge_px` 全为 22×22、`plate_px` 全为 26×26 [已验证]。
- 绘制顺序：`_draw()` 先 `draw_style_box(plate_box, pr)`，再 `draw_texture_rect(badge_texture, g["badge"])`；背板在角标之下。窗口测试取角标内缩 3px 的最亮像素，夜 ≥ 0.35、昼 ≥ 0.7 全部通过；M2（把背板画到角标之上）只被 6 条像素断言抓住，headless 0 失败，说明该断言确实覆盖“不遮图标” [已验证]。
- 1px 亮边：`_plate_box()` 设 `set_border_width_all(1)`；夜 `Color(0.93,0.96,1.0,0.9)` 冷白、昼白 75%；`band_lum(off=2)` 取角标外第 2px 带，overheat 夜 0.392–0.757、昼 0.478–0.817，均高于外第 5px；其它模式该带不成立 [已验证]。
- 视觉事实：26px 的 2px 增量是 **外圈 1px 亮边 + 内圈 1px 深色填充**，不是“2px 深色底再另加 1px 边”。夜景色差主要来自冷白外圈；深色填充只有 1px，这是 §6 P3-1 的审美强度问题，不是尺寸/顺序错误 [已验证：代码 + 6× 裁切目视]。
- 我目视了 `art-1920x1080-150-wA-night.png`（改前/改后）、`plate-1280x720-100-day/night.png`、`plate-1920x1080-150-night.png` 及 `cmp-*.png`：overheat 三座（v005 G3/G2、v004 G1）都有清晰的冷白圆角外圈，图标仍可见；其它四种模式保持原样。昼景外圈较夜景弱，但可辨 [PM 目视；非用户审美验收]。

### 2.3 不压别组角标、不越碰撞边距；命中/占格/几何/世界/seq 不变

**通过。**

- 分组碰撞矩形在 `_shape()` 末尾为 `(badge ∪ chip).grow(2)`；背板为 `badge.grow(2)`，因此对无 chip 组背板恰等于碰撞矩形，对有 chip 组背板是该矩形的子集——不会越过 2px 碰撞边距。组间在 `status_groups()` 中合并到 `rect` 互不相交；测试进一步断言 `g["rect"].encloses(p)` 且 `p` 不与任何别组 `badge` 相交，四档缩放、昼夜均通过 [已验证]。
- 世界/占格/命中：`ART-plate-day/night` 在重绘、四档缩放和恢复原视口后断言 `JSON.stringify(world)`（含 `seq`）、`occ`、全部格中心 `hit_map` 与重绘前相同 [已验证]。产品 diff 不涉及 `model/world`、`session`、`grid_basis`、`layout` 或命中函数，只有 `field_view.gd` 的绘制路径新增 [已验证]。
- 边缘：角标中心被 `_shape()` 夹在地图矩形内（半宽 11px），背板外扩 2px 可能伸进地图上缘的表头带，随后绘制的表头会盖住；报告已注明。`clip_contents` 为 true，绘制不会越出 FieldView 矩形 [已验证：代码；未做边缘像素专项]。
- **残余（P3）**：合并组有 chip 时 `chip.position.x = badge.end.x + 1`，而背板右缘到 `badge.end.x + 2`，两者有 1px 叠接；chip 在背板之后绘制，文字不受影响，但左缘可能出现 1px 亮线。`plate_world` 没有“overheat 主模式 + chip”的合并组，未做该组合的像素测试；选中态的 `draw_arc` 半径 14、宽 2，可能贴着背板外缘，也未做叠加截图 [推断：按矩形/半径计算；未渲染验证]。

### 2.4 前后像素差只在 overheat 背板与转子帧

**通过。**

- **art2 受保护 run（改前）→ run 2（改后）**，12 张 `art-*`：`diff.json` `pass=true`；所有变化像素都在 overheat 背板矩形（角标外扩 2px + 1px 抗锯齿余量）内；每个 overheat 背板都有变化：1280@100 每座 351–353px、1280@150 G3 283px（上缘夹住）/G2、G1 352–353px、1920@150 每座 340px；世界 B（无过热）除 G1 转子帧外 0 变化（1280@150 wB 昼/夜 908/831px 全在转子，1280@100 wB 0）[已验证]。
- **无背板对照（旧 `field_view.gd` + 新 runner）→ run 2**，18 张（12 art-* + 6 plate-*）：`pass=true`；6 张 `plate-*` 的其它四种模式 `changed_px_in_other_badges` 全 0；12 张 `art-*` 夹具本身没有其它模式角标（cold 为空，见下）；变化只在 overheat 背板与转子帧；6 张 `plate-*` 每张 3 个 overheat 背板都有变化（283–353px）[已验证]。
- **口径说明**：`badge_diff.py` 的 `cold` 记录只来自 6 张 `plate-*`（每张 4 个其它模式）；12 张 `art-*` 的夹具 `art_world()` 只给 G1/G3/G2 过热、没有其它模式角标，其 `cold=[]` 不等于这 12 张逐像素证明了其它模式 0 变化。其它模式 0 的产品结论由“headless 五模式断言 + 6 张 plate-* 像素带型 + M1/M5 负控”共同支持，仍成立 [已验证：读 diff 工具、shots.json 与 art_world]。
- 转子：`reduced_motion` 冻结前跑过的帧数随启动时序变化；同一 `art-1280x720-100-wA-day` 在 **art2-vs-dev 为 900px、oldview-vs-dev 为 0px**（我读两份 `diff.json` 的实际值），说明两次无背板渲染的转子帧本身不同。**执行者报告 §3.2 与 `artp2-dev…/README.md` 把这两个标签写反了**；不影响 run2 的 `diff-art2-vs-artp2r2`／`diff-oldview-vs-artp2r2` 结论（后者分别为 900／0，与上述一致），属 docs 口径错误。`badge_diff.py` 把落在 `rotor_px` 矩形内的变化单列为 `changed_px_rotor_only`，不判失败；`changed_outside_plates_first20` 全空 [已验证：两份 dev diff.json；报告文字有误]。
- 对比度记录（`boundary.json`，改前=无背板对照，改后=run2）：夜 1280@100 v005 G3/G2 的 edge/fill 1.00/1.01→4.43/4.95，edge/outside 1.15/1.02→1.62/1.55；v004 G1 1.00→4.45、1.03→2.38；1920@150 v005 G3/G2 12.91/12.25、v004 G1 12.88，edge/outside 2.42/2.28/4.17；昼 3.88–8.33。与报告 §3.3 表一致 [已验证]。
- 但“角标内均值 vs 14px 环均值”几乎不变：夜 v005 G3 1.61–1.69→1.66–1.73、G2 1.56–1.69→1.59–1.75、v004 G1 1.24–1.37→1.35–1.45；昼 1.16–1.47→1.17–1.48。加强体现在**角标边界**（冷白圈 + 深色内圈），不在区域均值；色相仍是暖琥珀，未改 v005/v004 [已验证]。

## 3. P2 NIGHT-LIGHT-vs-B04：是否可关闭

**建议：可关闭（产品/证据层面），但不由 PM 关闭。** 关闭条件与理由：

1. **用户已选②**：`R/decisions/2026-10-22-art-p2-badge-enhancement.md` 明确“选②加强超温角标；不降低 v005 暖光、不统一/修改 v004 冷光、不改其它 B04 角标”；本片实现与该决定逐项一致，没有夹带暖光/冷光/其它角标改动 [已验证]。
2. **要求的对比证据齐**：1280/1920 夜景、v005 G3/G2 + v004 G1、昼/夜、前后裁切、整图；其它模式 0 变化；before/after 像素差只在背板与转子 [已验证]。
3. **可读性改善是“边界线索”**：edge/fill 4.4–12.9、edge/outside 1.55–4.17；但区域均值对比几乎不变（1.6→1.7 一类）。因此它解决的是“同色相下角标边界不清”，不是“暖色不再相似”。如果用户的原始不适是“整体色相相同”，本方案只是缓解；用户当时选择的就是缓解方案，故以用户目视为准 [已验证数值；结论依赖用户审美]。
4. **不宣称消除暖冷并存**：P2 的关闭应记为“用户接受②的缓解”，不是“NIGHT-LIGHT-vs-B04 已从美术上消除”。后续 M2/美术整体仍可重新提出。

**如果用户 1x 目视仍嫌弱**：保持 P2 打开；另立切片做 pad 3（28px）并同步调分组边距/几何（本片不碰），或把亮边加粗到 1.5–2px（不改几何，但仍需新证据）；不要在本分支直接改 26px 或改 `art_b04.gd`。

## 4. 测试与负控的独立评价

- 新增 headless 用例是真实的 `FormalMain`/`FieldView`，不是纯函数模拟；`plate_world()` 含五种主模式并过 `World.validate`；四档缩放、世界/occ/命中重绘前后一致 [已验证：读测试源 + art 185/0]。
- 新增窗口用例测的是像素带型而非“看起来有”：1px fill、1px edge、第 5px 外部、图标最亮像素；M2 只有像素层能抓，说明该层不是重复断言 [已验证：测试源 + 变异结果]。
- 五个变异均按预期被杀，且恢复 SHA 与当前文件一致；无背板对照恰好 6 条背板断言失败。负控是开发期、非受保护，但足以证明新断言有区分力 [已验证]。
- 旧断言未被改写：`ft10_art_runner.gd` 的 diff 只新增 `plate` 记录/用例与 `badge_px`/`rotor_px` 记录字段；原 `ART-b04`/`artshot` 判据未动 [已验证：diff]。
- 限制：没有 Windows、物理 1920、性能（每帧最多新建一个 `StyleBoxFlat`，未测帧时）、选中态/合并 chip 像素、用户审美；这些都不在本片派工内，不能写成通过 [已验证为未做]。

## 5. P1／P2／P3

| 级别 | 项 | 判断 | 建议 |
| --- | --- | --- | --- |
| **P1** | 无 | 0 | 无需阻断 |
| **P2（决策项）** | NIGHT-LIGHT-vs-B04 是否关闭 | **建议关闭**，条件：统筹终验 + 用户 1x 目视接受 | 关闭记为“用户接受②缓解”；不宣称暖冷并存消除 |
| **P3-1** | 加强幅度偏克制：26px 中只有 1px 深色填充，视觉增量主要是 1px 冷白边；区域均值对比几乎不变；夜填充 alpha 0.82 在示例 70–85% 内，昼 0.62 属“昼景略低强度” | 非缺陷；符合本片 22+2/碰撞边距约束 | 若用户嫌弱，另立 pad 3 + 分组边距（动几何）或 1.5–2px 亮边；本分支不改 |
| **P3-2** | 合并组主模式 heat-broken 时无背板，即使组内有 overheat | 符合“一组一个主角标、PRIORITY 最严重”现规则；单模式测过，合并组合未测 | 记录；若产品要求“组内超温也要提示”，另立信息设计切片 |
| **P3-3** | 合并组带 chip 时背板右缘与 chip 有 1px 叠接；chip 后画、文字不受影响；无该组合像素测试 | 低风险视觉缝；选中态 `draw_arc` 也可能贴背板外缘 | 补一条“overheat 合并组 + chip”和选中态截图/断言，或接受为维护性记录 |
| **P3-4** | G1 转子帧随启动时序变，跨 run 像素 diff 必须剔除 `rotor_px` | 已由 `badge_diff.py` 单列，不判失败；两次无背板渲染之间也不同 | 若要完全确定，测试首帧前设 `reduced_motion`（改夹具，另议）；当前证据足够支持本片结论 |
| **P3-5** | run1 process gate 被 Orca `terminal send` 消息文本 `EF-P5-TEST` 误判，run1 中止保留 | 不是游戏/编辑器实例；run2 判据完整；gate 过匹配而非漏匹配 | 另立工具切片：gate 只匹配真实游戏进程路径/argv，或排除 Orca 终端命令；不改历史证据 |
| **P3-6** | `artp2-dev-20261022T0341Z/README.md` 仍写“判据是受保护 run `run-20261022T035609Z-artp2`”，而该 run 已中止 | 文档口径错误；报告/交接/派工均正确写 run2 | docs-only 改为 `run-20261022T040246Z-artp2r2`，并注 run1 因 gate 误判中止；不需重跑 |
| **P3-7** | 报告 §3.2 “art2 受保护 run → run 2，同 runner 同夹具”措辞不精确：art2 用旧 runner，新增仅记录字段 | 实际 shot 绘制路径/夹具相同，像素 diff 也证明对齐；不影响结论 | docs-only 改为“同夹具、同 shot 绘制路径；runner 仅新增记录字段” |
| **P3-8** | 报告 §3.2 与 `artp2-dev…/README.md` 把转子差 900/0 的归属写反：实际 `art2-vs-dev` 900px、`oldview-vs-dev` 0px | 只影响两处文字；run2 的两份 diff 仍自洽，结论不变 | docs-only 改正两处归属；不需重跑 |
| **P3-9** | `badge_diff.py` 的 other-mode 像素记录只覆盖 6 张 `plate-*`；12 张 `art-*` 夹具本身没有其它模式角标，`cold=[]` 不是“其它模式 0 变化”的像素证明 | 产品结论仍由 headless 五模式 + 6 张 plate-* + M1/M5 支持；只是证据范围表述需精确 | 报告注明“other-mode 像素证据仅 plate-*”；若要 art-* 也覆盖，需改夹具/另立五模式 shot，本片不需 |

## 6. 接受范围（ART-P2-badge 限定）

**接受（PM 首验层面，交统筹终验）：**

- 仅 `mode == "overheat"` 的主角标加 26px 固定背板（22+2）＋1px 冷白边；背板在角标之下，图标可见；其它四种模式、`art_b04.gd`、B04 冻结 SVG、v004/v005 灯光、其它角标 0 改动。
- 2px pad 等于分组碰撞边距；背板在本组矩形内、不压别组角标；命中/占格/几何/世界/seq 不变。
- 测试/证据：受保护 run final PASS、57 结果、42 job 27,901/0、art 185/0、artshot 358/0、116 gate 全空、SHA 2,709/`9acc1df8…`、5 变异负控、旧证据三套 0 mismatch。
- P2 NIGHT-LIGHT-vs-B04：建议关闭，条件见 §3。

**不接受为已完成／不覆盖：**

- M2、美术整体、FT-10 完成、Windows、物理 1920、性能（帧时/纹理内存）、用户审美/1x 目视、3px/更粗亮边变体、合并 chip/选中态像素、其余 5 场、菜单 UI、12 档、首次玩家。
- 任何“已合并/可发布”结论；本分支无 push/PR/merge，用户对当前 SHA 的批准与协调者合并仍必需。

## 7. 下一步

1. **统筹终验**：独立复核本报告、run2、5 变异、旧证据 SHA 与范围；不要只依赖 PM 首验。
2. **用户目视**：看 `run-20261022T040246Z-artp2r2/artshot-01/screens/art-1920x1080-150-wA-night.png`、`plate-1280x720-100-night.png` 与 `artp2r2-analysis/diff-*/cmp-*.png` 的 1x/6×；决定接受②并关闭 P2，还是保留 P2、另立 pad 3/更粗亮边切片。
3. **docs-only（若采纳）**：修正 `artp2-dev…/README.md` 判据行（P3-6）、报告“同 runner”措辞（P3-7）与转子差 900/0 的归属（P3-8）；不改产品、不重跑。P3-9（art-* 夹具无其它模式，属证据范围说明）可在报告中注明，不必为本片重跑。
4. **不关闭 FT-10/M2；不合并、不 push；不把本报告当用户批准或最终验收。**

## 8. 独立性与限制

- PM 未参与实现，未运行 Godot 引擎；结论基于源码、`field_view.gd` diff、测试源、run2/final/SHA、5 变异、旧证据复算与关键截图目视。不是第三方盲审；统筹终验仍需独立进行。
- 我独立重算了 t2fix／t2r2／art2／artp2r2 四套 `SHA256SUMS` 共 10,677 条，0 missing／0 mismatch；这是只读复算，不替代引擎运行。
- 未做 Windows、物理 1920、帧时间/纹理内存、选中态与“overheat 合并组 + chip”像素、所有 40 组合选中态、用户审美；1920×1080@150 均为离屏 SubViewport。
- 工作树存在既有未跟踪 `.gd.uid`（引擎生成，未入提交）；tracked clean，未由本报告改动。
- 执行者模型/session 为自述；session 由执行者标注推断，PM 未独立验证。
- 本报告只新增 `R/research/2026-10-22-FT10-art-p2-badge-review.md`，未改产品/测试/证据/任务文件。

## 附：关键证据路径

- 报告：`P/docs/verification/FT10-art-p2-badge.md`；交接：`P/docs/handoff/handoff-ft10-art-p2-badge-20261022.md`
- 判据 run：`P/docs/verification/evidence/ft10/run-20261022T040246Z-artp2r2/`（`final-integrity.json`、`art-01-result.json`、`artshot-01-result.json`、`artshot-01/shots.json`、`SHA256SUMS.json`、`*process-gate.json`）
- 中止 run1：`P/docs/verification/evidence/ft10/run-20261022T035609Z-artp2/`（`after-h-01-process-gate.json`、`h-01-stdout.txt`、`SHA256SUMS.json`）
- 前后对比：`P/docs/verification/evidence/ft10/artp2r2-analysis/`（`diff-art2-vs-artp2r2/diff.json`、`diff-oldview-vs-artp2r2/diff.json`、`cmp-*.png`、`boundary.json`）
- 开发期/无背板对照：`P/docs/verification/evidence/ft10/artp2-dev-20261022T0341Z/`
- 变异：`P/docs/verification/evidence/ft10/artp2-mutations-20261022T0352Z/`
- 工具：`P/docs/verification/evidence/ft10/artp2-tools/`
- 派工/选择：`R/tasks/ART-P2-badge-dispatch.md`、`R/decisions/2026-10-22-art-p2-badge-enhancement.md`；PM 美术接入 §2.6：`R/research/2026-10-22-FT10-art-integration-review.md`
