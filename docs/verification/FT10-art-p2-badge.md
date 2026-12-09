# FT-10 ART-P2-badge：超温角标加强（执行报告，review）

状态：**review**（执行者不自我验收；交 PM→统筹复核；P2 NIGHT-LIGHT-vs-B04 在复核前不关闭）。

## 0. 身份与范围

- 执行者：Claude（Claude Code，模型 Opus 5.5 / `claude-opus-5-5`），session `336c91c2-abb8-46bf-9b40-862145761f85`；本片唯一执行者，产品源单写者。
- 依据：`R/tasks/ART-P2-badge-dispatch.md`；用户选择 `R/decisions/2026-10-22-art-p2-badge-enhancement.md`（②加强超温角标）；PM `R/research/2026-10-22-FT10-art-integration-review.md` §2.6；统筹 `R/research/2026-10-22-FT10-art-integration-coordinator-acceptance.md` §四 P2。
- 分支：`feature/ft10-art-p2-badge`，起点 `feature/ft10-t2-fix` @ `3c67d44a`（已核对 HEAD = `3c67d44ae839…`）。
- 提交：`62484322` feat（产品）、`046d51d0` test、docs 提交见交接。无 push/PR/merge。
- 时间：UTC 03:30 起，核心 04:11 绿（受保护 run 2 final PASS），未触 1h 检查点 WIP 条件。

## 1. 做法

`src/formal/ui/field_view.gd`（+32 行，唯一产品文件）：

| 位置 | 内容 |
| --- | --- |
| `:51–58` | 常量：`BADGE_PLATE_PAD := 2`（屏幕 px）、`BADGE_PLATE_RADIUS := 7`、背板色 夜 `Color(0.03,0.035,0.05,0.82)`／昼 `Color(0.1,0.08,0.06,0.62)`、1 px 亮边 夜 `Color(0.93,0.96,1.0,0.9)`（冷白）／昼 白 75% |
| `:324–329` | `static func badge_plate(g)`：主模式为 `overheat` 时返回 `g["badge"].grow(2)`（26×26），否则空 `Rect2()` |
| `:332–339` | `_plate_box()`：`StyleBoxFlat` 圆角 7、1 px 边、抗锯齿，按当前 `art_theme` |
| `:907–914` | `_draw` 角标循环：先画背板（有面积时），**再**画原 B04 角标贴图；其它代码不动 |

设计要点与等价说明：

- **只给超温主角标**：判据是组的主模式（`PRIORITY` 最严重者）。合并组若主模式是 heat-broken（更严重），按现规则显示 heat-broken 角标、无背板。
- **2 px 而非 3 px**：分组碰撞矩形本就是 `badge(+chip).grow(2)`，互不相交，所以 2 px 背板一定落在本组矩形里，绝不压到别组角标（测试断言）。3 px 背板会越过碰撞边距，要改分组几何才能保证不重叠，本片不碰。
- **固定屏幕尺寸**：背板由已固定 22 px 的 `g["badge"]` 外扩，不随地图缩放（测试在 75/100/125/150% 断言 26 px）。
- **冷白亮边**：背板深色与 B04 夜角标自身深底 `#382e22` 相近，视觉增量主要来自外圈 1 px 冷白边，与 v005 暖琥珀窗/屏/LED 色相不同。这是“深色背板 + 亮边”的等价实现，没有新增角标变体或 SVG。
- **未改**：`art_b04.gd`（`BADGE_PX`／`PRIORITY`／`badge()`）、`assets/formal/art-b04/` 冻结 SVG、v005 暖光、v004 冷光、其它角标、横幅、命中/占格/几何/分组、经济/价格/五 JSON/schema/合同、旧证据。`git diff 3c67d44a HEAD --stat` 只有 `field_view.gd` 与 `tests/formal/ft10_art_runner.gd`。
- 背板仍在名称标签之后、预览/光标/表头之前绘制；贴近地图边缘的角标（中心已被夹进地图）其背板外 2 px 可能伸进表头带，被随后绘制的表头盖住。

## 2. 测试

`tests/formal/ft10_art_runner.gd`（+197/−2）：

- **ART-plate-day / -night（headless）** `:406–490`：`plate_world()` = 原 art 世界 A（G3/G2/G1 过热）＋ 2 座 G1 ＋ 4 台非过热发电机分别置 heat_broken / normal_expired / repairing / gen_on=false，合法性校验通过。真实 FormalMain/FieldView，缩放 100/75/125/150%：每组角标 22 px；`badge_plate` = overheat 时角标外扩恰 2 px，其它模式为空；背板在本组碰撞矩形内且不交任何别组角标；100% 时五种主模式都在图上。重绘前后世界 JSON（含 seq）、`occ`、全部格中心命中设备不变。
- **ART-plate-shot-*（窗口）** `:631–716`：同一世界，1280×720@100／@150、1920×1080@150 × 昼/夜，离屏截图 `plate-*.png`。每个主角标测角标外第 1 px 带（背板填充）、第 2 px 带（亮边）、第 5 px 带（外部）亮度与角标内最亮像素：overheat 须 `edge > fill + 0.2 且 fill < 0.15`，且图标仍可见（夜 ≥ 0.35，昼 ≥ 0.7，即图标画在背板之上）；其它模式**不得**出现该带型。另记录每张图的 G1 转子矩形（`rotor_px`），供像素对比剔除时序相关转子帧。
- 原 ART-b04 与 artshot 旧断言一条未改；artshot 旧对比记录新增 `badge_px` 字段（只加记录，不改判据）。

## 3. 验证

### 3.1 受保护全量 run（判据）：`docs/verification/evidence/ft10/run-20261022T040246Z-artp2r2`

快照 `046d51d0`（`tests_commit_is_head: true`），驱动由 t2fix `ft10_run.py` 复制，只改 docstring 与 canary 文案；jobs／parses／`P2_DELTA`（`field_view.gd` 已在列）／guard `9c969b4d…` 不变。prepare → 15 parse → 22 headless → 6 LIFE → 14 窗口 → final，一引擎串行，UTC 04:02:58–04:10:45。[已验证]

- final **PASS**：57 个结果精确集合（15 `PASS (compile only)` + 42 `PASS`）；输入未变、defaults/watched 与基线同、HOME canary 通过。
- 42 job 合计 **27,901 检查／0 失败**；art **185/0**、artshot **358/0**、h 652/0、t2 198/0、m1 766/0、ft07ui 19,604/0，其余见 `final-integrity.json`。
- 116 个 process gate 全 `games:[]`。
- `SHA256SUMS.json`：2,709 文件，文件 SHA256 `9acc1df8…a0c0e9f`（排除 source/、inputs/、.godot、__pycache__、canary 目录、符号链接，同 t2fix）。
- 与 t2fix 计数差：art 129→185、artshot 238→358 为新增断言；ft07ui 19,819→19,604、pubd-s0/s1/default/boundary 各 −4，属既有波动区间（T2-fix 报告 §3.2 已记 ft07ui 19,449–19,854、pubd 同组 ±4），均 0 失败。[计数已验证；波动原因沿用推断]

**run 1 中止说明**：`run-20261022T035609Z-artp2`（同快照）在 h job 后停止。h 引擎本身 652/0、exit 0，但 job 后 process gate 命中一个 Orca `terminal send` 进程：其命令行是统筹定时检查消息，正文含字面量 “EF-P5-TEST”，匹配 gate 模式。不是游戏/编辑器实例（`after-h-01-process-gate.json`）。驱动禁止覆盖已有结果，故 run 1 原样保留（SHA256SUMS 1,425 文件 `a50d8db5…`），另起 run 2，驱动仅改 docstring 一行。[已验证]

### 3.2 前后对比截图与像素差：`docs/verification/evidence/ft10/artp2r2-analysis/`

工具 `docs/verification/evidence/ft10/artp2-tools/badge_diff.py`（仅标准库）。

- **art2 受保护 run（改前）→ run 2（改后）**，同 runner 同夹具 12 张 `art-*`：`pass`。所有变化像素都在 overheat 背板矩形（+1 px 抗锯齿）内；每个 overheat 背板都有变化（每座 283–353 px；283 为 1280@150 被地图上缘夹住的 G3）；世界 B（无过热）除 G1 转子帧外 0 变化。
- **无背板对照（`artp2-dev…/before-oldview`，旧 `field_view.gd` + 新 runner）→ run 2**，18 张（含 6 张 `plate-*`）：`pass`。其它四种模式角标 **0 变化像素**；变化只在 overheat 背板与转子帧。
- 转子帧：`reduced_motion` 冻结前跑过的帧数随启动时序而变，两次无背板渲染之间也不同（1280@100 wA 昼在 oldview-vs-dev 900 px、在 art2-vs-dev 0 px），单独计数，不判失败。
- 对比裁切 `diff-*/cmp-*.png`：每个 overheat 角标 before | after 6× 放大（1280@100、1920@150，昼/夜，v005 G3/G2 与 v004 G1）。整图：`run-20261022T040246Z-artp2r2/artshot-01/screens/art-1920x1080-150-wA-night.png`（改后）对 `run-20261022T013048Z-art2/artshot-01/screens/` 同名图（改前）；五模式图 `plate-*.png`。

### 3.3 对比度／可读性记录（记录，不是审美判定）

`artp2r2-analysis/boundary.json`（`artp2-tools/boundary.py`；改前 = 无背板对照，改后 = run 2 `plate-*`）：

| 配置 | 亮边 vs 填充带（改前→改后） | 亮边 vs 外部第 5 px（改前→改后） |
| --- | --- | --- |
| 1280@100 夜 v005 G3/G2 | 1.00/1.01 → 4.43/4.95 | 1.15/1.02 → 1.62/1.55 |
| 1280@100 夜 v004 G1 | 1.00 → 4.45 | 1.03 → 2.38 |
| 1920@150 夜 v005 G3/G2 | 1.02/1.02 → 12.91/12.25 | 1.06/1.04 → 2.42/2.28 |
| 1920@150 夜 v004 G1 | 1.00 → 12.88 | 1.00 → 4.17 |
| 昼（三配置） | 1.00–1.13 → 3.88–8.33 | 1.00–1.49 → 1.15–1.93 |

原 art 接入的“角标内均值 vs 14 px 环均值”指标几乎不变：夜 v005 G3 1.61–1.69→1.66–1.73，G2 1.56–1.69→1.59–1.75，v004 G1 1.24–1.37→1.35–1.45；昼 1.16–1.47→1.17–1.48（不含 1280@150，沿原报告口径）。因为 2 px 背板只占环面积很小一部分。加强体现在**角标边界**（冷白外圈 + 深色内圈），不在区域均值；色相仍同为暖琥珀，区分靠新增外圈形状/亮度，不靠改色。[数值已验证；可读性结论需用户/复核者目视]

## 4. 变异负控（开发期，非受保护）：`docs/verification/evidence/ft10/artp2-mutations-20261022T0352Z/`

工具 `artp2-tools/mutate.py`，每个变异各跑 headless + shots，跑完恢复，sha256 回到 `f00507ca…`（`restored-sha256.txt`）。

| 变异 | headless | shots | 被谁抓住 |
| --- | --- | --- | --- |
| M1 背板加到所有角标 | 185/**8** | 358/**6** | `badge_plate` 每模式断言；“其它模式无背板带型” |
| M2 背板画在角标之上（遮图标） | 185/0 | 358/**6** | 图标最亮像素下限（只有像素层能抓） |
| M3 背板 = 角标自身 22 px（pad 0） | 185/**8** | 358/**6** | 26 px 断言；填充/亮边带型 |
| M4 背板随地图缩放（pad × zoom%） | 185/**6** | 358/**4** | 75/125/150% 尺寸断言；带型 |
| M5 heat-broken 也加背板 | 185/**4** | 358/**6** | 每模式断言；其它模式无带型 |

另：无背板对照（旧 `field_view.gd`）shots 358/**6**，6 条恰为 6 个 `plate-*` 的 overheat 背板断言（`artp2-dev…/before-oldview`）。开发期正版 headless 185/0、shots 358/0（`artp2-dev…/dev`）。

## 5. 旧证据 0 diff

- `git diff --name-only 3c67d44a HEAD -- docs/verification/evidence` 在 docs 提交前为空；按各自 `SHA256SUMS.json` 复核 t2fix 2,695、t2r2 2,695、art2 2,578 文件，均 0 不符。[已验证]
- 工作区里 ft05 等旧 run 的未跟踪 scratch 链接/`source/`、各处 `.uid` 为既有生成物，未动、未提交。

## 6. 未做／未验证

- 未做（按派工）：v005 暖光调整、v004 冷光统一、其它角标、新 SVG 变体、其余 5 场、菜单 UI、12 档、首次玩家；push/PR/merge。
- 未验证：Windows；物理 1920（均为离屏 SubViewport）；性能（`StyleBoxFlat` 每帧最多新建一个，仅在有超温主角标时；未测帧时）；截图人工审美与用户目视。
- 未做 3 px 背板与“新角标变体”对照，理由见 §1。

## 7. P1／P2／P3

- P1：无。
- P2：无新增。原 P2 NIGHT-LIGHT-vs-B04 已按用户选择②实现，**是否关闭由 PM→统筹复核 + 用户目视决定**。
- P3：
  1. 加强幅度偏克制（2 px，增量主要是外圈冷白边）。若用户目视仍嫌弱，可选：pad 3 + 同步调分组边距（动几何，需另批）、加粗亮边到 1.5–2 px，或改用暖色系之外的描边色。
  2. 合并组主模式为 heat-broken 时，组内超温成员不显示背板（遵循“一组一个主角标”现规则）。
  3. G1 转子冻结帧随启动时序变化，使跨 run 像素对比必须剔除转子；如需完全确定，可在测试中于首帧前设 `reduced_motion`（改测试夹具，另议）。

## 8. 下一步

PM 首验（独立读 `field_view.gd` 与证据，目视 `cmp-*.png` 与 1920@150 夜景整图）→ 统筹复核 → 用户目视，决定 P2 关闭；用户对当前 SHA 的批准与协调者合并仍必需。
