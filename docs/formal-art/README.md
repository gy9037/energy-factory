# M1 B01/B02 v004 接入登记

本次临时执行者从 Claude 未提交工作接棒，保留其导入脚本、198 个 SVG 与映射；范围依据研究根 `decisions/2026-10-15-m1-scope-aplus.md`。B01/B02 v004 已获用户定版；源资源表内的 `status=review` 与 `use=Research draft, no product integration` 是生成时快照，不将其改写为用户或独立验收结论。

| 项 | 登记 |
| --- | --- |
| 作者/来源 | Codex PM 原创 SVG 几何，研究区 `research/RI-P5-formal-art-draft/2026-10-14-ft09-b01-early-eight-v004/` 与 `2026-10-14-ft09-b02-remaining-fourteen-v004/`；无原游戏代码/资源、无第三方位图、无字体载荷 |
| 版本/哈希 | `v004-import-record.json` 逐文件 SHA256、批次 resource-entries 与 SHA256SUMS 哈希；`v004_import.py --check` 同时核三者与实际文件 |
| 用途 | F1 内部测试：22 建筑四向昼夜图、五类静态状态图、F01 六类地形组件；实际玩家可建清单仍由科技合同决定 |
| 权利/限制 | 源表原文为 `No project LICENSE determination; no third-party bitmap used`。保留项目 LICENSE 尚未确定的事实；本次接入不构成发行权利审查。静态光照；没有 B04 动效 |
| 替换/发布检查 | 用户或非作者反馈后生成新的不可变版本，经几何/命中/来源复核再替换；发布前核定项目权利与全部资源许可；不将内部可用记为发行通过 |
| 导入/显示 | SVG 2×导入、mipmap；100×75 源格映射到 96×72 产品格，0.96×地图缩放；G1 源锚 [12,84]、其余 [12,30]；真实占格控制命中 |
| 未接入 | B03/B04；菜单图标、预览图、自动维护图标与未用地形组件，详见 JSON 清单（M1 时点的登记；B03 地表整图后由下文批A/B 接入，B04 状态/动效层由批D 接入） |

验证命令（从本工作树执行）：

```sh
python3 -B docs/formal-art/v004_import.py ../../research/RI-P5-formal-art-draft --check
```

接入者本轮自测与 PM 首验、独立复核、美术非作者验收分开；详见 `docs/verification/M1.md`。不修改研究原稿。

# FT09 美术接入批A：F01 v006 地表整图

依据 `research/2026-10-16-FT09-art-baseline-index.md`（取用组合 F01 = v006）与该批 INTEGRATION.md 门禁。接入者自测，未经验收。

| 项 | 登记 |
| --- | --- |
| 来源 | `research/RI-P5-formal-art-draft/deliveries/FT09-B03-redraw-v006-grassland.zip`（SHA256 `257144f3…612ecf`）内 `previews/fields/F01-whole-day.png`；运行选择 `FT09-art-baseline-20261016/runtime-selection.json`（`211edad7…0040d`）。逐项哈希见 `fields-import-record.json` |
| 产品文件 | `assets/formal/fields/F01-v006/F01-whole-day.png`（1600×900 RGB，SHA256 `e3e0abe2…af9f28`，与源逐字节相同）；`.import` 为引擎导入后写出的版本（`d74a1f07…`，mipmap 开、无损）；`src/formal/ui/field_art.gd` 由导入脚本生成 |
| 显示 | 整图锚在 (0,0) 格，按 100×75 美术格 × 0.96 × 地图缩放铺满地图矩形（100% 时 1536×864）；其上照旧叠购买罩、网格角标、放置标记与建筑。整图存在时不再画 B01 v004 逐格地表组件 |
| 未导入 | 切片 `tiles/`、整图 SVG 与 `tile-index.json`（只作来源，哈希登记在记录内）、占格叠层与候选 mask（只评审）、夜景（未交付；夜间主题照用昼景整图，不加滤镜） |
| 合同 | FT-01 v1.0.0 `fields.json` 未改；候选 mask 未采纳；显示名仍为“平原试验站”（美术包写“田野小镇”）。差异见 `F01-v006-mask-diff.md` |
| 回退 | 从生成器 `FIELDS` 删除该地图后重跑生成器，再删除其目录；该地图回到 B01 v004 逐格地表 |
| 证据 | `docs/verification/evidence/ft09/run-20261017T085133Z-artA/` |

验证命令（从本工作树执行，只读研究区，核对 ZIP、清单、PNG 与生成文件）：

```sh
python3 -B docs/formal-art/field_import.py ../../research --check
```

# FT09 美术接入批B：F02 v009 地表整图

依据同批A：`research/2026-10-16-FT09-art-baseline-index.md`（F02 = v009，用户 2026-10-16 14:04 确认外观）。接入方法、导入器和显示规则与批A相同，只是 `field_import.py` 的 `FIELDS` 多了 F02 一项。本节为接入者自测，未经验收。

| 项 | 登记 |
| --- | --- |
| 来源 | `research/RI-P5-formal-art-draft/deliveries/FT09-B03-F02-grassy-relief-v009.zip`（SHA256 `9760524a…5b85e7`，清单 `e51cbb81…2e150d`）内的 `previews/fields/F02-whole-day.png`。逐项哈希见 `fields-import-record.json` |
| 产品文件 | `assets/formal/fields/F02-v009/F02-whole-day.png`（2000×1200 RGB，SHA256 `f41553e1…5ad333`，与源逐字节相同）；`.import` 是引擎导入后写出的版本（`89784616…30ba84`，mipmap 开、无损）；`src/formal/ui/field_art.gd` 由导入脚本重新生成，`WHOLE` 表现有 F01、F02 两项 |
| 显示 | 同批A：整图锚在 (0,0) 格，铺满地图矩形（100% 时 1920×1152）；购买罩、网格角标、放置标记和建筑照旧叠在上面 |
| 玩家可见性 | **现在玩家看不到。**产品主场景固定打开 F01，F02 的启用归 FT-06。本批的 F02 画面只在测试驱动里出现（驱动把 F02 设为启用并切换过去）；产品代码没有为此改动 |
| 未导入 | 同批A：切片、整图 SVG 与 `tile-index.json`（只作来源，哈希登记）、占格叠层与候选 mask（只供评审）、夜景（未交付；夜间直接用昼景整图，不加滤镜） |
| 合同 | FT-01 v1.0.0 `fields.json` 未改；候选 mask 未采纳；显示名仍是“河湾工厂”（美术包写“草原牧地”）。画面里没有合同的 28 格河道。差异见 `F02-v009-mask-diff.md` |
| 回退 | 同批A：从 `FIELDS` 删掉 F02 后重跑生成器，再删除 `assets/formal/fields/F02-v009/`；F02 回到 B01 v004 逐格地表 |
| 证据 | `docs/verification/evidence/ft09/run-20261017T100308Z-artB/` |

验证命令与批A相同（`--check` 现在核 2 块场地）。

# FT09 美术接入批C：v005 建筑增量（C1/S1/C3/G2/G3，只 r0/昼）

依据 `research/2026-10-16-FT09-art-baseline-index.md` §4–§6 与运行选择 `runtime-selection.json`（“approved day/r0 only”）、批准记录 `FT09-art-baseline-20261016/approval-20261016T2025.json`。缺失组合按方案 A 显式回退 v004（默认，待统筹裁定）。本节为接入者自测，未经验收。

| 项 | 登记 |
| --- | --- |
| 来源 | `research/RI-P5-formal-art-draft/deliveries/FT09-B03-redraw-v006-grassland.zip`（SHA256 `257144f3…612ecf`）内 `increments/v005-proposal/` 的 5 张 r0/昼地图 SVG；运行选择 `211edad7…0040d`。逐项哈希（ZIP、清单、包内 SHA256SUMS、resources.json、B04 v004 profile、各源文件）见 `v005-import-record.json` |
| 产品文件 | `assets/formal/art-v005/buildings/<K>-r0-day-v005-proposal.svg` 5 张：**不是逐字节拷贝**，做了唯一一处命名空间前缀规范化（去掉 `ns0:` 前缀与其声明；源用 `ns0:` 前缀时 Godot/ThorVG 导入出全透明纹理），门禁要求副本与源按命名空间解析后逐元素相等；记录同时登记源与副本哈希（C1 `78ea82fe…`→`840b7395…`、S1 `ea03c2b9…`→`50924e79…`、C3 `a454555b…`→`5d480037…`、G2 `536c8c77…`→`9eec34a0…`、G3 `45059ccc…`→`38d032c6…`）。`.import` 为引擎导入后写出的版本（svg/scale 2.0、mipmap）。`src/formal/ui/art_v005.gd` 由导入脚本生成（`MAP` 5 项） |
| 显示 | `field_view.gd` 的 `building_geom()`：组合 `<K>-r<rot>-<day/night>` 在 `ArtV005.MAP` 中则用 v005 纹理与几何，否则用 v004。v005 画布 C1/S1 124×135、G2 224×210、C3/G3 324×210，放置锚点 (12,30)、状态锚点 (20,37) 同 v004；比 v004 高 18 px，多出部分在下方，伸进足迹下方一格（100% 时约 29 px）。命中仍只按真实占格 |
| 回退 | 同五类的其余 35 个组合（r90/r180/r270 昼景与全部夜景）没有 v005 来源，显式画 v004，逐个列于记录 `missing_combinations`；不自制、不推导。撤回：从导入脚本 `KINDS` 删除该类（或清空）后重跑，再删除 `--check` 报告的多余文件；该类回到全部 v004 |
| 冻结资源 | `assets/formal/art-v004/` 与 `art_v004.gd` 未改 |
| 未导入 | 包内预览 PNG（只作栅格比对参照）、`lod/` 32/48/64 PNG 与 size-check SVG（建造菜单无图标）、未交付的 r90/r180/r270 与夜景、10 个未交付的菜单衍生图 |
| 待裁定 | ① SVG 前缀规范化是否接受（或请美术侧重交无前缀 SVG）；② 方案 A 显式回退；③ 下沿伸进下方一格而命中不跟画面 |
| 证据 | `docs/verification/evidence/ft09/run-20261017T212338Z-artC/`（作废运行 `run-20261017T211020Z-artC` 本地保留，关键文件复制在该目录 `void-run-20261017T211020Z/`） |

验证命令（从本工作树执行，只读研究区，核对 ZIP、清单、源文件、写入副本、`.import`、回退用 v004 文件、生成表与记录）：

```sh
python3 -B docs/formal-art/v005_import.py ../../research --check
```

# FT09 美术接入批D：B04 v004 状态/动效层

依据运行选择 `research/FT09-art-baseline-20261016/runtime-selection.json`（`211edad7…0040d`，`policy_user_approved=true`）、批准记录 `approval-20261016T2025.json` 与显示策略 `RI-P5-formal-art-draft/2026-10-16-ft09-b04-state-motion-v004/DISPLAY-STRATEGY.md`。包内 `display-policy.json` / `DISPLAY-STRATEGY.md` 的文字仍写“PM proposal”，以批准记录为准（记录 `policy_status_note`）。本节为接入者自测，未经验收。

| 项 | 登记 |
| --- | --- |
| 来源 | `research/RI-P5-formal-art-draft/deliveries/FT09-B04-state-motion-v004.zip`（SHA256 `6d939cbe…3468`，`manifest.json` `89c4772e…`）；包目录的 `SHA256SUMS`、`asset-list.json`、`profiles.json`、`motion-contract.json`、`display-policy.json`、`checks/rotorless-derivatives.json` 哈希与逐文件源路径/SHA256/字节数见 `b04-import-record.json` |
| 产品文件 | `assets/formal/art-b04/` 下 446 张 SVG（`common/` 12、`overlays/` 352、`wind-body/` 8、`motion/` 74），**逐字节拷贝，无写入变换**；门禁要求拷贝的 SVG 没有命名空间前缀（即批C 那类 `ns0:`）。`.import` 为引擎导入后写出的版本（svg/scale 2.0、mipmap）。`src/formal/ui/art_b04.gd` 由导入脚本生成 |
| 显示 | 地图上每座异常建筑一个固定 22 px 通用角标，取最严重状态（热损坏 > 超温 > 寿命耗尽 > 维修中 > 本设备已暂停），其余记“+N”，详情面板逐条列出；场地暂停改为地图顶部横幅“本场地已暂停发电”；自动维护只在详情面板列为设置。选中/悬停在建筑**之下**画地面轮廓（批C 的 5 个 v005 组合用对应的 v005 轮廓）。G1 机身与转子分画，转子只在发电中按 12 fps 转，停转保持朝向姿态偏移，`reduced_motion` 时冻结。储能流（8 fps，最近已发布经营秒的真实净充放）与维修进度（9 档，按模型 `repair.end_t`）只在详情面板。改动在 `field_view.gd`、`selection_panel.gd`、`formal_main.gd` |
| 行为变化 | 选中原为建筑之上 4 px 蓝色格线框，现为建筑之下的地面轮廓（高建筑会盖住部分）；悬停在建筑上不再画白色格框（空地与建造/移动模式照旧）；v004 `states/` 图标由 B04 角标代替 |
| 回退 | 删除 `assets/formal/art-b04/`、`src/formal/ui/art_b04.gd` 与记录，还原 `field_view.gd`、`selection_panel.gd`、`formal_main.gd`；`art-v004/states/` 原样在，回到 v004 状态图标 |
| 冻结资源 | `assets/formal/art-v004/`、`art_v004.gd`、`assets/formal/art-v005/`、`art_v005.gd` 未改；`art-v004/states/*` 不再被画，文件保留 |
| 未导入 | 493 对，逐 id 列于记录 `not_imported`：disabled 2（产品无停用机制）、focus 181（产品尚无键盘设备焦点，S7 网格光标引入后在导入器 `OVERLAY_MODES` 加 `focus` 重跑）、lifecycle 300（批准策略为每座一个通用角标）、superseded 10（批C 5 个 v005 组合的 v004 轮廓） |
| 待裁定 | ① 紧凑/总览级在产品缩放 75–150% 下到不了，只能由测试强制；② focus 181 张随 S7 还是另开小批；③ `reduced_motion` 无玩家设置入口；④ 选中/悬停画法变化的观感；⑤ draw calls 最多 +31.8（crowd）。详见证据 README §8 |
| 证据 | `docs/verification/evidence/ft09/run-20261018T042954Z-artD/` |

验证命令（从本工作树执行，只读研究区，核对 ZIP、清单、包内文件、写入副本、`.import`、生成表与记录）：

```sh
python3 -B docs/formal-art/b04_import.py ../../research --check
```

# 美术接入 A1：v005 建筑 35 组合与 10 菜单（2026-10-22）

依据研究根 `decisions/2026-10-22-art-a1-a2-user-choice.md`（用户 08:55 采纳：A1 固定镜头重排、菜单 100×100 昼/夜矢量只登记、v005 暖光与 v004 冷光先并存）与 `tasks/ART-INTEGRATION-dispatch.md`。本节为接入者自测，未经验收。

| 项 | 登记 |
| --- | --- |
| 来源 | `research/art-delivery-20261022/`（封存交付，状态 review→PM/统筹限定收口；`manifest.json` SHA256 `b56dc70b…3573e` 写死在导入器，交付 `SHA256SUMS` 列出每个文件）。35 张 `A1/svg/<K>-r<rot>-<day\|night>-v005-a1.svg` 与 10 张 `A1/menu/<K>-menu-<day\|night>-v005-a1.svg`；全部由批C 已导入的 5 张 r0/昼源确定性派生，逐项 `source_sha256` 与 `v005-import-record.json` 同类源一致。逐文件哈希、几何、派生方法见 `a1-import-record.json` |
| 产品文件 | `assets/formal/art-v005/buildings/` 35 张 + `assets/formal/art-v005/menu/` 10 张，**逐字节拷贝**（A1 已用默认命名空间、无 `ns0:`，无写入变换）；`.import` 为引擎导入后写出的版本（svg/scale 2.0、mipmap）。批C 的 5 张 `…-r0-day-v005-proposal.svg` 未改（导入器核对其记录哈希）。`src/formal/ui/art_v005.gd` 改由 `a1_import.py` 生成，`MAP` 40 项（5 批C r0/昼 + 35 A1） |
| 几何门禁 | 每张：根 width/height = viewBox = manifest canvas；viewBox 原点 = −放置锚点；manifest 占格 = FT-01 `footprint_r0` 按 `Shapes.rot90` 旋转；与 `art_v004.gd` 同向 GEOM：宽相同、高 +18、放置锚点与状态锚点相同。35/35 通过 |
| 显示 | 与批C 相同：精灵左上 = 占格左上格 − 放置锚点 × 0.96 × 缩放；v005 画布在同一锚点下比 v004 高 18；命中只按真实占格。C1/S1/C3/G2/G3 的 40 个组合**不再回退 v004**。B04 选中/悬停轮廓：包内只有批C 5 个 r0/昼的 v005 轮廓，其余 35 组合继续用 v004 轮廓，按 v004 画布尺寸从同一左上角绘制（`field_view._outline_rect`，与 v005 画布共用放置锚点，因此与地面占格精确对齐） |
| 固定镜头重排 | 旋转不是转画面：直立模块按转后占格平移，G2/C1/S1 四向近似，G3 光伏统一朝南（用户已接受）。G3 r90/r180/r270 电缆为 A1-fix 手工布线 |
| 夜景灯光 | v005 夜景为暖光（窗/屏 `#f0b45a`、LED `#ffcf6e`），v004 夜景仍冷光；本片不改 v004、不统一。B04 超温角标辨识度记录见 `docs/verification/FT10-art-integration.md` |
| 菜单（只登记） | 10 张 100×100（viewBox `0 0 100 100`）昼/夜矢量，整组等比适配，无独立构图；**未接 UI**：`build_menu.gd` 无图标位，`src/` 无任何代码读取它们（测试 ART-menu 断言）。C3/G3 32px 偏小（复核 P3），接图标 UI 时按真实尺寸复核 |
| 权利/限制 | 项目原创矢量的确定性变换；无原游戏代码/资源、无第三方位图、无字体载荷、未用生成模型。作者归属待核（交付 manifest `rights.source_authorship`）；项目 LICENSE 未定，仅内部测试；发布前另做权利审查 |
| 替换计划 | 新封存交付（改 `a1_build.py` 表或美术重绘）经复核后重跑本导入器；统一 v004 灯光需另立切片并批准 |
| 历史记录 | `v005-import-record.json` 保留为批C 历史，其中 `missing_combinations`（35 个显式 v004 回退）不再是当前缺口。`v005_import.py --check` 现要求批C 5 行原样出现在 A1 生成表中，并接受 A1 记录列出的文件；写入模式不再改写该表 |
| 回退 | `a1_import.py` 的 `A1_KINDS = []` 后重跑，删除 `--check` 报告的多余文件；五类回到批C r0/昼 + 其余 v004 |
| 连带调整 | `b04_import.py`：轮廓族按 MAP 中批C 行判定（A1 行核对“v004 画布 +18、锚点相同”），`art_b04.gd` 逐字节未变，`b04-import-record.json` 的 `drawn_building` 等字段随之更新 |

验证命令（从本工作树执行，只读研究区）：

```sh
python3 -B docs/formal-art/a1_import.py ../../research --check
python3 -B docs/formal-art/v005_import.py ../../research --check
python3 -B docs/formal-art/b04_import.py ../../research --check
```

# 美术接入 A2：F01 夜地貌 pilot（2026-10-22；历史，已被下文 v2 取代）

依据同上（用户选择 A2 方法 A：保留窗棂/图层/矢量源；B 仅作对照，不导入）。本节为接入者自测，未经验收。

| 项 | 登记 |
| --- | --- |
| 来源 | `research/art-delivery-20261022/A2/F01-whole-night-pilot.png`（1600×900 RGB，SHA256 `beb46003…a1cd76`，= 交付 `SHA256SUMS` = manifest `A2.outputs` 且 role 为 “A recommended”）；manifest `A2.inputs.day_png_sha256` = 产品 F01 昼图 `e3e0abe2…af9f28`，即由同一昼图派生 |
| 产品文件 | `assets/formal/fields/F01-v006/F01-whole-night.png`（逐字节）；`.import` 为引擎导入后写出的版本（mipmap、无损）。`F01-whole-day.png` 未改。`field_art.gd` 由 `field_import.py` 生成，新增 `WHOLE_NIGHT = {"F01": …}` |
| 显示 | `field_view._whole_for`：夜主题且该场有 `WHOLE_NIGHT` 时用夜图，否则用昼图；`set_art_theme` 切换时重新取纹理并重绘。夜图与昼图同尺寸、同锚点、同绘制矩形；其余 5 场夜主题仍画昼图（F02 昼图、其余逐格 v004），不加滤镜、不伪造 |
| 未导入 | `F01-whole-night-pilot.svg`（矢量源，只记哈希）、`-alt-raster.png`（方法 B，未选）；其余 5 场夜地貌（未交付）；`field_thumbnail.gd` 缩略图仍用昼图 |
| 权利/限制 | 同 A1；夜景田块/道路对比度约为昼景一半（复核 P3，交用户目视） |
| 回退 | 从 `field_import.py` 的 `NIGHT` 删除 F01 后重跑，删除夜图；F01 夜主题回到昼图 |

验证命令：`python3 -B docs/formal-art/field_import.py ../../research --check`（现核 2 块场地 + 1 张夜图）。

# 美术接入 v2：N2/N3 夜地貌 F01/F02、22 类菜单 B、缩略图主题（2026-10-22）

依据研究根 `research/2026-10-22-art-integration-plan.md`（PM approved limited）、`research/2026-10-22-art-menu-all-review.md`（22 类 B addendum）、`research/2026-10-22-art-n2-n3-coordinator-acceptance.md` 与 `decisions/2026-10-22-art-night-warm-random-lights.md`、`decisions/2026-10-22-art-rights-project-all-rights-reserved.md`。本节为接入者自测，未经验收；不关闭 FT-10/M2。

| 项 | 登记 |
| --- | --- |
| 夜地貌来源 | `research/art-delivery-20261022-night/`（v2 封存：manifest SHA256 `952ba395…a2590c`，SHA256SUMS `75e7c462…9d8062`，137/0）。F01 `N2/F01-whole-night.png` SHA256 `1a457866…8e9900`（1600×900）替换旧 A2 `beb46003…a1cd76`；F02 `N2/F02-whole-night.png` SHA256 `bfa5e27c…137564`（2000×1200）新增。两者均由产品已导入的同场昼图派生，尺寸/锚点/绘制矩形与昼图相同 |
| 夜光门禁 | 固定 seed `ART-N3-20261022-1802-warm-v1`、逐窗/门独立概率 0.45；导入器按 `SHA256(seed\|field\|element_index)` 首 64 bit 重算每个 `draw`/`on`，并核对 `lit/total/fully_dark_buildings`。逐场记录点亮/暗窗/光池/光晕计数（一池一晕仅跟随点亮开口）。F01 记录被替换的旧 A2 manifest/output/role/SHA |
| 产品文件 | `assets/formal/fields/F01-v006/F01-whole-night.png` 覆盖；`assets/formal/fields/F02-v009/F02-whole-night.png`＋`.import` 新增；`src/formal/ui/field_art.gd` 由 `field_import.py` 重写，`WHOLE_NIGHT` 为 F01/F02 两项。`F03–F06` 不接（无产品昼图整图/未启用场地），夜主题仍按各场现状回退，不伪造 |
| 菜单 B 来源 | `research/art-delivery-20261022-menu-all/`（manifest `c9135229…1530`，SHA256SUMS `26eec843…53bd`，191/0）。22 类 × 昼/夜 = 44 张 `<K>-menu-B-32-<day\|night>.svg`，32×32 / viewBox `0 0 32 32`；逐字节复制到 `assets/formal/art-v005/menu-b/`，按 `svg/scale=2.0`、mipmap 导入为 64×64 纹理 |
| 菜单 B 门禁 | 22 个正式 id/name/role 与 `buildings.json` 完全一致；逐张源 SHA = manifest = SHA256SUMS；昼夜几何（忽略颜色/title）与 alpha 边界一致；32px PNG 的 alpha 边界与交付 verification 一致（`outside_32px_alpha=0`）；无外部 URL/href/字体/图像引用。`menu_art.gd` 生成 44 项，`menu-b-import-record.json` 逐项登记来源/目标/SHA/alpha/rights/replacement |
| 菜单 UI | `build_menu.gd` 为全部 22 类设置当前主题图标（`MenuArt.MAP["<kind>-<theme>"]`），`icon_max_width=roundi(32*ui_scale)`，按钮仍 `FOCUS_NONE`；`b.text`/价格/`tooltip_text` 逐字不变。菜单最小宽度 `210→250*s` 为下限；125/150% 按 22 类真实字形测量加宽（1280@150 为 433 px），保证图标与整行文字不裁、面板不越界；100% 保留历史 250*s。1280@150/1920@150 由 12 档矩阵的字形/最小尺寸/边界断言核验。`formal_main._apply_theme/set_ui_scale` 与 `layout_dialog` 同步菜单主题/缩放 |
| 旧 A 菜单 | `assets/formal/art-v005/menu/` 10 张 100×100 保留不动、仅作登记对照；`src/` 不读取。A 的 `<title>` 仍写旧“32px independent menu”，属历史元数据；封存件不改，未来若选 A 需重生成并另封存。v2 的 132 张 PNG/7 张联系表不导入 |
| 缩略图 | `field_thumbnail.gd` 跟随主题：F01/F02 夜主题取对应 `WHOLE_NIGHT` 整图，否则昼图；F03–F06 地形组件按 `-day/-night-v004.svg` 取。`information_shell.gd` 保存 `region_thumbs`，主题变化原地重载并重绘，`open` 用 `host.view.art_theme` 同步；不重建页面、不写世界/存档。12 张 300×225 研究缩略图不导入 |
| 权利/限制 | `rights` 字段统一为 `Energy Factory（reactor-idle）项目 / All rights reserved / internal use only / no third-party assets`。产品根新增 `COPYRIGHT.md`（docs-only）。作者归属/项目权利已由用户 2026-10-22 19:42 裁定；发布/Steam 前仍需项目所有者最终权利审查。无第三方图片/字体/生成模型 |
| 替换/回退 | 新封存交付经复核后重跑 `field_import.py` / `menu_b_import.py`；不要手改生成表或封存件。F01/F02 夜图：从 `NIGHT` 删除后重跑并删除对应文件，夜主题回昼图；菜单 B：删除 `BUILDINGS` 项后重跑并删除多余文件，该类无图标（不自制 fallback）。旧 A/A1 资产不改 |
| 历史说明 | 上文“美术接入 A2：F01 夜地貌 pilot”已被本节 v2 取代，保留为历史；其 `.import`/SHA 仍可核。研究区封存 README 顶部 18:02 修订为权威，17:53 快照为历史，产品侧不把旧快照当现状，也不改封存件 |
| 验证 | `field_import.py --check`（2 场 + 2 夜图）、`menu_b_import.py --check`（44 SVG）、`a1/v004/v005/b04 --check` 均 0；旧封存 71/137/191 0 改；`ft10_art`/`ft10_12slot`/`ft03_ui`/`ft07_ui` 与受保护全量 run 见 `docs/verification/FT10-art-v2-integration.md` |

验证命令（从本工作树执行，只读研究区）：

```sh
python3 -B docs/formal-art/field_import.py ../../research --check
python3 -B docs/formal-art/menu_b_import.py ../../research --check
python3 -B docs/formal-art/a1_import.py ../../research --check
python3 -B docs/formal-art/v005_import.py ../../research --check
python3 -B docs/formal-art/b04_import.py ../../research --check
python3 -B docs/formal-art/v004_import.py ../../research/RI-P5-formal-art-draft --check
```

# 第三方字体接入：思源黑体 CN 2.005R（R9g14 第六批，2026-11-09）

依据用户决定 `research/decisions/2026-11-08-r9g14-followups-offscreen-render.md` 第 9、10 节（静态常规体 + Medium）与字体锁定 `research/2026-11-09-font-lock-source-han-sans/`（fonts-manifest.json、resources-entry.md）。接入者自测，未经验收。**这是本产品第一项第三方字体载荷**（非项目原创）。

| 项 | 登记 |
| --- | --- |
| 字体 | 思源黑体 CN（Source Han Sans CN），区域子集静态 OTF（CFF，`OTTO`），Adobe 官方仓库 `adobe-fonts/source-han-sans` |
| 来源/版本 | release tag `2.005R`，commit `6c709ca72d3d7c46ab42ebecc1a26e7d69595a37`；资产 `19_SourceHanSansCN.zip`（50,700,226 B，SHA256 `3a769d1b…ce48edcc8e61976b78ca28e6236`，等于 GitHub API digest）内 `SubsetOTF/CN/` |
| 产品文件 | `assets/formal/fonts/SourceHanSansCN-Regular.otf`（8,429,224 B，SHA256 `e2bc8a2e7f37474b774fff8db758681ece40bb6947a90d571bce9dd60671a8e4`）；`assets/formal/fonts/SourceHanSansCN-Medium.otf`（8,406,556 B，SHA256 `a94e558a2fe972bee4f46bce0843abff37063fd68c33f1e7d9058f6f09432b01`）。与锁定件逐字节相同，未改名、未裁剪、未转换；不含 Bold。`.import` 为 Godot 4.7.2 默认动态字体导入（`font_data_dynamic`，compress=true，allow_system_fallback=true） |
| 许可 | SIL Open Font License 1.1（保留字体名 "Source"）。原文 `licenses/SourceHanSans/LICENSE.txt`（4,463 B，SHA256 `fcac737e761ec63dbfbdce11030a1780161920d80315edba9c8beff1c2bac5a2`，与仓库 tag 处及 zip 内一致）。允许随商业游戏分发，不得单独售卖字体；未修改文件 |
| 用途 | Regular：全部文字的默认字体（中文、拉丁、数字），由 `R3.install_fonts()`（`FormalMain._init`）设为默认主题默认字体与 `ThemeDB.fallback_font`；未用 `project.godot` `gui/theme/custom_font`（新检出首次导入时会先读该设置而报“Error loading custom project font”）；Medium：600 角色（`R3.bold()`）。`money_label.gd` 正文字体改用 Regular，删除 SystemFont/BODY_FACES 回退 |
| 回退 | 字体内缺字时仅由引擎 `allow_system_fallback` 取系统字体（非主字面）。产品字符串扫描：可见字符全部覆盖；`✗` 已改为 `×`（用户决定）；U+200B/U+2060 为不可见格式字符，实测零宽 |
| 导出 | 两个预设 `include_filter` 增加 `assets/formal/fonts/*.otf,licenses/SourceHanSans/LICENSE.txt`。导入后 `.fontdata` 合计约 15.5 MB（7,720,771 + 7,748,768 B），预计包体增量约 15.5 MB（推断，未实际导出） |
| 替换节点 | 非临时资源。许可变化或改选其他字体时替换；升级字体版本须重新锁定 tag/hash 并重做覆盖核对。发行前在游戏内或随包提供第三方致谢与许可文本（未做） |
| 未做 | Windows 实机渲染；实际导出包体积；游戏内致谢入口 |
