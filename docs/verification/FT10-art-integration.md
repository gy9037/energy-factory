# 美术接入切片：A1 v005 35 组合＋A2 F01 夜地貌＋10 菜单登记（交 review）

日期：2026-10-22（UTC 00:57 起）。执行者：Claude Opus 5.5（`claude-opus-5-5`），Claude Code CLI；session ID 执行者侧不可见，记为未知；唯一主要执行者。派工：`R/tasks/ART-INTEGRATION-dispatch.md`；用户选择：`R/decisions/2026-10-22-art-a1-a2-user-choice.md`。**状态 review：执行者不自我验收；不关闭 FT-10/M2；不写 M2／美术整体／物理 1920／Windows／性能通过。**

标记：**[已验证]**＝本轮命令/运行实测；**[推断]**＝读源推理未运行；**[待验证]**＝须后续实测。R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`。

## 1. 身份

| 项 | 值 |
| --- | --- |
| 起点 | `feature/ft10-h-fix` @ `7f389e4e`（H＋H-fix 限定终验通过） |
| 分支 | `feature/ft10-art-integration`（`git checkout -b feature/ft10-art-integration 7f389e4e`） |
| 提交 | `9511cbff` feat（导入器/生成表/资源/夜图切换）→ `af4f36a5` test（`ft10_art_runner.gd`）→ `ede1bdb1` test（视图用例缺项计回退，见 §5.3）→ docs（README、本报告、交接、run 与负控证据） |
| 产品源 diff（相对 `7f389e4e`） | `src/formal/ui/art_v005.gd`（生成，40 行 MAP；4,791B／`e6739de5…`）、`src/formal/ui/field_art.gd`（生成，+`WHOLE_NIGHT`；708B／`7d787bdc…`）、`src/formal/ui/field_view.gd` +23/−5（34,973B／`5191a725…`） |
| 新资源 | `assets/formal/art-v005/buildings/` 35 SVG＋`.import`；`assets/formal/art-v005/menu/` 10 SVG＋`.import`；`assets/formal/fields/F01-v006/F01-whole-night.png`＋`.import`（共 92 文件） |
| 导入器/记录 | 新 `docs/formal-art/a1_import.py`（17,919B／`b305e9bf…`）、`a1-import-record.json`（60,685B／`6457993b…`）；改 `field_import.py`（NIGHT）、`fields-import-record.json`、`v005_import.py`（表归 A1）、`b04_import.py`（轮廓族判定）、`b04-import-record.json` |
| 测试 | 新 `tests/formal/ft10_art_runner.gd`（`ede1bdb1` 版） |
| 不变（已验证） | `git diff --stat 7f389e4e..ede1bdb1 -- content project.godot src/formal/model src/formal/session src/formal/save assets/formal/art-v004 src/formal/ui/art_v004.gd src/formal/ui/build_menu.gd src/formal/ui/art_b04.gd assets/formal/art-b04 assets/formal/fields/F01-v006/F01-whole-day.png assets/formal/fields/F02-v009` 为空；批C 5 张 `…-v005-proposal.svg` 0 diff；五 JSON／schema／经济／价格／经营规则 0 diff |
| 旧证据 | `git diff --name-only 7f389e4e -- docs/verification/evidence` 为空（已跟踪证据 0 diff）；新增只在 `run-20261022T011721Z-art`、`run-20261022T013048Z-art2`、`art-mutations-20261022T0129Z`、`art-mutations-20261022T0141Z-r2` |
| 外部动作 | 无 push／PR／merge |

## 2. 导入表

### 2.1 A1：`a1_import.py` → `art_v005.gd` MAP 40 项 [已验证]

- 来源：`R/research/art-delivery-20261022/`，`manifest.json` SHA256 `b56dc70b…3573e` 写死在导入器，交付 `SHA256SUMS` 核 manifest 与每个文件。
- 每张地图门禁：文件 sha = manifest sha = SHA256SUMS、字节数一致；源 `source_sha256` = `v005-import-record.json` 同类 r0/昼源；无命名空间前缀、声明默认 SVG 命名空间；根 width/height = viewBox = manifest canvas；viewBox 原点 = −放置锚点；manifest 占格 = FT-01 `footprint_r0` 按 `Shapes.rot90` 转 rot/90 次；与 `art_v004.gd` 同向 GEOM：宽相同、高 +18、放置/状态锚点相同（且 manifest 自带的四项核对全 true）。35 组合集合必须正好等于“5 类 × 4 向 × 昼夜 − 5 个 r0/昼”。
- 复制：**逐字节**（无变换）。批C 5 张不重写，导入器核其产品副本 = 记录 `dest_sha256`。
- 生成表：40 行（5 批C r0/昼＋35 A1），几何来自 manifest/批C 记录，非手写。

| 类 | 四向画布（宽×高，r0/r90/r180/r270） | 放置锚点 | 状态锚点（r0/r90/r180/r270） |
| --- | --- | --- | --- |
| C1、S1 | 124×135 ×4 | (12,30) | (20,37) ×4 |
| G2 | 224×210 ×4 | (12,30) | (20,37)/(120,37)/(120,112)/(20,112) |
| C3、G3 | 324×210 / 224×285 / 324×210 / 224×285 | (12,30) | (20,37)/(120,37)/(220,112)/(20,187) |

昼夜同几何。全部等于 v004 同向 GEOM 高 +18。

### 2.2 菜单 10 张（只登记）[已验证]

`assets/formal/art-v005/menu/<K>-menu-<day|night>-v005-a1.svg`，100×100（viewBox `0 0 100 100`），逐字节；源 sha = 同类 r0/昼源。`a1-import-record.json` `menus` 逐项登记。**未接 UI**：`build_menu.gd` 0 diff；`src/` 下无任何 `.gd/.tscn` 引用菜单 SVG（测试 ART-menu）。引擎仍会为它们生成导入缓存（项目内 SVG 均被导入），不被读取。

### 2.3 A2：`field_import.py` NIGHT → `field_art.gd` `WHOLE_NIGHT` [已验证]

- `A2/F01-whole-night-pilot.png`（1600×900 RGB，`beb46003…a1cd76`）= 交付 SHA256SUMS = manifest `A2.outputs` 且 role 为 “A recommended”；manifest `A2.inputs.day_png_sha256` = 产品 F01 昼图 `e3e0abe2…`；尺寸 = 昼图。
- 复制到 `assets/formal/fields/F01-v006/F01-whole-night.png`（逐字节），`F01-whole-day.png` 0 diff。`WHOLE_NIGHT = {"F01": …}`，只有 F01。

### 2.4 导入器 `--check`（从 P 执行，只读研究区）[已验证]

| 命令 | 结果 |
| --- | --- |
| `a1_import.py ../../research --check` | `40 MAP rows (5 batch C r0/day + 35 A1), 10 menus, 0 problems` |
| `field_import.py ../../research --check` | `2 field(s), 1 night, 0 problems` |
| `v005_import.py ../../research --check` | `5 kind(s) x r0/day, 35 explicit v004 fallbacks (batch C history; table owned by a1_import.py), 0 problems` |
| `b04_import.py ../../research --check` | `446 imported, 493 not imported (…superseded 10), 0 problems` |
| `v004_import.py ../../research/RI-P5-formal-art-draft --check` | `198 files, 22 kinds x 4 rotations, 0 problems` |

## 3. 实现

### 3.1 夜主题切换（`field_view.gd`）

- 新 `_whole_for(f)`：`art_theme == "night"` 且 `FieldArt.WHOLE_NIGHT` 有该场→夜图；否则 `WHOLE` 昼图；都没有→null（逐格 v004）。纹理经 `_texture` 缓存。
- `setup()` 用 `_whole_for(fid)`；`set_art_theme(t)` 在主题变化时重新取 `_whole` 并 `queue_redraw()`。
- 绘制不变：整图锚 (0,0) 格、铺满地图矩形；夜图与昼图同尺寸，所以同布局（交付已证 rsvg 昼渲染与已批准昼图逐像素差 0）。其余 5 场夜主题：F02 仍画昼图；F03–F06 无整图仍逐格 v004；不加滤镜。
- `field_thumbnail.gd` 未改，缩略图仍用昼图 [推断：缩略图不随主题]。

### 3.2 B04 轮廓的连带修正（必要偏差，交复核）

- 发现 [已验证]：`b04_import.py` 用 `art_v005.gd MAP` 决定每个组合用 v004 还是 v005 轮廓。MAP 扩到 40 后，`--check` 报 `overlay table does not cover every drawn kind/rotation/theme`。原因是 B04 包只为批C 5 个 r0/昼源提供了 v005 轮廓。运行时还有一个问题：`_ground_outline` 用 sprite rect 画轮廓，35 个 A1 组合的 v004 轮廓画布比 v005 矮 18，会被纵向拉伸约 7–15%，与地面占格错位。
- 修法：
  - `field_view._outline_rect`：对“v005 建筑＋非 `-v005-proposal` 轮廓”的组合，轮廓按 v004 GEOM 画布尺寸、从 sprite 左上角绘制。两者共用放置锚点，v005 只在下方多出 18，所以轮廓与占格精确对齐。批C r0/昼与所有 v004 组合仍用 sprite rect。
  - `b04_import.py`：轮廓族改按 MAP 中批C 行（`-v005-proposal.svg`）判定，A1 行另核“v004 画布 +18、锚点相同”。`art_b04.gd` **逐字节未变**（`cmp` 已验证），`b04-import-record.json` 的 `drawn_building` 与 `drawn_building_art` 更新。
- 未选：自制 35 组合的 v005 轮廓。这属于新美术，超出派工范围。`art_b04.gd` 的 OVERLAY 注释“same sprite rect”对 35 组合已不精确（P3，见 §7）。

### 3.3 旧导入器适配

- `v005_import.py`：生成表若由 `a1_import.py` 生成（首个注释行判定），`--check` 改为要求批C 5 行原样在表内，并接受 A1 记录列出的文件；写入模式不再改写该表。`v005-import-record.json` 字节不变，保留为批C 历史（其 35 个 `missing_combinations` 不再是当前缺口）。
- `field_import.py`：新增 `NIGHT` 白名单与门禁（§2.3）；`fields-import-record.json` 新增 `night`，F01 `themes` 改为 `["day","night"]`，`not_imported` 更新。

## 4. 测试（`tests/formal/ft10_art_runner.gd`，真实 FormalMain/FieldView）

| 组 | 内容 |
| --- | --- |
| ART-table | MAP 键集合 = 40（5 类 × 4 向 × 昼夜）；每行 = 同向 v004 GEOM（h+18、锚点同）；路径为预期文件名（r0/昼 `-v005-proposal`、其余 `-v005-a1`），能加载，纹理 = 2× 画布；无 `ns0`；其余 17 类无 v005 行 |
| ART-menu | 10 张菜单文件名集合精确，均为 100×100；`src/` 下无引用菜单 SVG；`build_menu.gd` 无 art-v005／`-menu-`／TextureRect |
| ART-art-view-{0,2}-{day,night} | 两个世界（rot 0/1、rot 2/3 的五类各两座，加 v004 G1 参照），`--theme=` 固定：每座 `building_art` = MAP 路径（无一回退 v004；缺 MAP 行即计为回退）；`building_geom` = MAP；sprite 左上 = v004 计算值；宽 = v004；高 = v004+18；`badge_center` = v004 计算值；`_outline_rect` 左上 = sprite 左上、尺寸 = v004 画布（A1）或 sprite（批C r0/昼）；轮廓族正确；命中 `occ_at` 精确等于独立计算的旋转占格；G1 仍为 v004 |
| ART-night | `WHOLE_NIGHT` = 仅 F01；昼图路径不变；夜/昼图均 1600×900；`--theme=night` 启动即夜图；`set_art_theme("day")` 换昼图且触发重绘（draw 信号计数）；两主题绘制矩形相同；再切回夜图；F02 夜主题 = F02 昼图；无整图场夜主题仍 null；主机主题仍为固定值 |
| ART-b04-{day,night} | 过热 G3（v005）、G2（v005）、G1（v004）都有 overheat 角标；该主题角标资源存在 |
| ART-shot-*（`--job=shots`，窗口） | 1280×720@100、1280×720@150、1920×1080@150 × 昼/夜 × 世界 A/B，共 12 张 PNG。地图主题与整图正确。布局能放入视图时，全部测试建筑完整在地图视图内；1280×720@150 视图（545×317）在最小缩放 75% 下也放不下整个布局，改为逐座居中后断言“完整在视图内”。所有配置都逐座居中检查 0 裁切；可见文字无裁切；夜景空地块比昼景暗（亮度 < 0.6×）且更蓝；B04 对比度记录 ≥18 条 |

## 5. 证据

### 5.1 受保护 run 2（判据）：`docs/verification/evidence/ft10/run-20261022T013048Z-art2`

快照 `ede1bdb1`。驱动 = run 1 驱动复制，只改 docstring 首行。run 1 驱动由 H-fix `ft10_run.py` 复制，改动为：新增 `art` job、`parse-art`、窗口 `artshot`；`P2_DELTA` 加 `art_v005.gd`、`field_art.gd`、`field_view.gd`，以及从已提交记录读取的 92 个资源文件（不手写）；canary 文案。guard 不变（`9c969b4d…`）。执行顺序为 prepare → 14 parse → 21 headless → 6 LIFE → 13 窗口 → final，同一时间只跑一个引擎，UTC 01:30:54–01:38:29。[已验证]

| 项 | 结果 |
| --- | --- |
| final | **PASS**；54 结果 = expected 精确集合（14 `PASS (compile only)`、40 `PASS`）；`declared_failures:null`、`superseded:null`；`changed_files:[]`；HOME canary 通过 |
| 合计 | 40 job **27,457 checks／0 failures** |
| 新 job | **art 129/0**、**artshot 238/0**（12 PNG＋`shots.json`） |
| 回归 | h 650/0、hshot 93/0、t1b 224/0、t1bshot 30/0、t1a 267/0、k4a–k4f 全 0 失败、k4fshot 23/0、ft07ui 19,539/0、ft08en 133/0、ft08sale 319/0、m1 766/0、d1g1 373/0、pubd×8 与 LIFE×6 全 0 失败、ft03mb/ft04s/ft05s1s/ft06/ft07m/ft07s/ft07st 全 0 失败 |
| 保护 | 产品 diff 相对 c231d27f = `P2_DELTA` 精确（106 文件）；纹理缓存绑定 697 个（source_md5 一致）；110 个 process gate 全 `games:[]` |
| 负载 | loadavg 23.82 → 28.73（prepare → final），高负载，只作功能结论 |
| SHA256SUMS | 2,578 文件（排除 source/、inputs/、.godot、__pycache__、canary 目录、符号链接）／`SHA256SUMS.json` 422,106B／`eddf4a7e…455b6` |

检查数：相对 H-fix（27,140）增加 art 129 和 artshot 238；ft07ui 19,589 → 19,539，该 runner 的循环数随运行时状态浮动（H 报告已记），以 0 failures 为判据。

### 5.2 受保护 run 1（被 run 2 取代，保留）：`run-20261022T011721Z-art`

快照 `af4f36a5`，UTC 01:17:31–01:28:19，final **PASS**，54/54，27,463/0（art 129/0、artshot 238/0）。SHA256SUMS 2,578 文件／`a168193f…4455a`。被取代的原因是负控 MA 暴露测试健壮性问题（§5.3）：视图用例遇到缺失的 MAP 行时触发脚本错误，而不是记录为回退。修正只动测试（`ede1bdb1`），产品文件与 run 1 相同。

### 5.3 变异负控（工作树就地变异，非受保护）

`art-mutations-20261022T0141Z-r2/`（判据，HEAD `ede1bdb1`）包含 `mutations.py`、`mutations.json`、每个变异的 result/stdout/stderr 和未变异的 `prerun/`（art 129/0、shots 238/0）。每个变异执行后都用 `git checkout --` 恢复，并核对与 HEAD 一致（7/7 `restored_to_head:true`）。运行时没有其他引擎。**7/7 被杀，0 个脚本错误**：

| 变异 | 改动 | 失败数 | 失败组 |
| --- | --- | --- | --- |
| MA MAP 少项回退 | 删除 `G3-r90-night` 行 | 2 | ART-table、ART-art-view-0-night（“无回退”断言） |
| MB 夜图未切换 | `set_art_theme` 不更新 `_whole` | 1 | ART-night |
| MC 夜图从不选用 | `_whole_for` 忽略夜主题 | headless 2；shots 12 | ART-night；6 张夜景截图组（主题整图） |
| MD geometry 错 | C3 r90 day 画布高 285 → 267（去掉 +18） | 3 | ART-table（GEOM、2× 纹理尺寸）、ART-art-view-0-day |
| ME 轮廓拉伸 | `_outline_rect` 恒等于 sprite rect | 4 | ART-art-view-{0,2}-{day,night} |
| MF 菜单误接 | `build_menu.gd` 加菜单 SVG 常量引用 | 2 | ART-menu |
| MG 伪造其他场夜图 | `WHOLE_NIGHT` 加 F02 → F01 夜图 | 2 | ART-night |

等价说明：
- `_ground_outline` 调用点若改回 `sprite_rect`，不会被 ME 这类断言捕获。测试直接核 `_outline_rect`，调用点只有一处 [推断]；像素级轮廓检查未做。
- 第一轮 `art-mutations-20261022T0129Z/`（HEAD `af4f36a5`）同样 7/7 被杀，但 MA 是靠视图用例的脚本错误（checks 94）被杀的，因此修正测试并重跑 run 2 与 r2。第一轮保留作记录。

### 5.4 截图（`run-20261022T013048Z-art2/artshot-01/screens/`）

- 12 张：`art-<W>x<H>-<ui%>-w<A|B>-<day|night>.png`。世界 A 为 rot 0/1 并含过热 G3/G2/G1，世界 B 为 rot 2/3。
- 地图缩放：1280×720@100 为 75%；1920×1080@150 为 100%；1280×720@150 为 75%，且布局放不下视图（`layout_fits_view:false`，逐座居中检查通过）。
- 夜景截图：F01 夜地貌（深蓝）上，v005 暖光窗/屏与 v004 冷光同屏，G1 仍为 v004。
- 空地块均色：昼 `#bac79f`（亮度 0.538），夜 `#506886`（亮度 0.133）。三个配置一致，夜图与昼图同位置取样。

## 6. B04 超温角标辨识度（记录，不改 v004）

- 颜色 [已验证，按 sRGB→Lab 计算]：B04 夜景超温角标主色 `#edbc75`（另有深边 `#382e22`、图标 `#8c4d08`、高光 `#fff3dd`）。
  - 与 v005 暖光：ΔE76 窗/屏 `#f0b45a` **11.6**、LED `#ffcf6e` **13.5**；与 A2 房屋窗 `#ffd27a` 10.6、门 `#e2a04e` 14.4。亮度对比都在 1.06–1.29。
  - 与 v004 冷光 `#91b7ed`（也是暂停角标色）：ΔE76 74.1。
- 实测 [已验证，artshot `shots.json` `art.contrast`]：
  - 角标内核与外圈 14px 的亮度对比，夜景 v005 G3 1.61–1.69、G2 1.56–1.69，v004 G1 1.24–1.37；昼景 1.16–1.47。1280@150 下 G3 角标被夹在地图上缘，外圈含表头，数值 3.24/1.08 不具可比性。
  - 角标外的建筑像素中近琥珀色（与 `#edbc75` RGB 距离 < 0.16）占比：v005 G3 夜 0.54–0.55%，v004 G1 夜 0.28–0.33%，昼 0。
- 观察 [推断，目视截图]：角标是 22px 带深色描边的三角图标，比 v005 窗灯（约 4–6px）大得多、形状不同，仍可分辨。但颜色几乎同色相，**仅凭颜色无法把超温与暖光分开**。角标与地表的亮度对比本身也偏低（v004 邻域同样如此，属 B04 既有设计）。
- **记为 P2（NIGHT-LIGHT-vs-B04），交后续决定**。可选方向：压低 v005 窗/屏暖光饱和度或面积、只保留 LED 亮暖；或给角标加强描边/底色；统一改 v004 需另立切片并批准。本片未改 v004 冷光，也未统一暖光。

## 7. 未验证／推断／限制

- 不写 M2／美术整体／物理 1920／Windows／性能通过。1920×1080@150 只在离屏 SubViewport 中测试。高负载 run 只作功能结论；未做帧时间或纹理内存的性能测量（新增 45 张 SVG 按 2× 导入）。
- 轮廓：35 组合用 v004 轮廓、按 v004 画布绘制，与 v005 画面下沿多出的 18px 不完全贴合，属观感层面 [推断]；只做了几何断言，未做像素级轮廓比对。
- `art_b04.gd` OVERLAY 注释“same sprite rect”对 35 组合不再精确（P3；为保持该生成文件逐字节不变，未改）。
- 菜单 32px 可读性（P3）、A2 夜景对比度约减半（P3）、G3 r180 汇流线开放端点（P3）均沿用，未处理。
- 作者归属仍待核；项目 LICENSE 未定，仅内部测试；发布前须做权利审查。
- `field_thumbnail.gd` 未随主题切换（不在派工内）。
- 玩家可见：主场景固定 F01，夜主题跟随本地时钟（18:00–06:00）或 `--theme=night`。

## 8. 自查 P1／P2／P3（供复核）

- **P1**：无已知。
- **P2**：NIGHT-LIGHT-vs-B04（§6），交后续决定。
- **P3**：`art_b04.gd` 注释；A1 组合 v004 轮廓未覆盖下沿 18px；1280×720@150 地图视图放不下整个测试布局（产品视图本身较小，属既有布局特性）；沿用的 A1-menu-32、A2-contrast、G3-r180-stub。

## 9. 时间与检查点

UTC 00:57:47 开工；约 01:16 核心（MAP 40、夜图切换、导入器 `--check`）通过，提交 `9511cbff`／`af4f36a5`；01:17–01:28 run 1 final PASS；01:29 负控 r1；01:30–01:38 run 2 final PASS；01:41 负控 r2 7/7；随后写文档。总计约 1 小时，未触 2.5h 检查点和 5h 上限，无 WIP 提交。（会话中途给出的几次耗时估计偏大，以本节时间戳为准。）

## 10. 下一步

1. PM（Codex）首验：独立读 `9511cbff`／`af4f36a5`／`ede1bdb1` 与 run 2 证据。重点核：40 行 MAP 与 v004 几何、B04 轮廓连带修正（§3.2，本片的必要偏差）、旧导入器适配、夜图切换、B04 对比度 P2。
2. 统筹终验。
3. 后续另立：NIGHT-LIGHT-vs-B04 方案、v004 灯光统一（须批准）、其余 5 场夜地貌、菜单图标 UI（32px）、作者归属与许可。
4. 本分支不合并、不 push。用户对当前 SHA 的批准与协调者合并仍为必需。
