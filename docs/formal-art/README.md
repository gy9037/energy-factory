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
