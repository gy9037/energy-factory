# FT-10 美术 v2 产品接入（执行报告，review）

状态：**review，执行者交付待审，未自我验收**。不 push／PR／merge；不关闭 FT-10/M2；不宣布美术整体/发行通过。

## 1. 身份与固定件

| 项 | 值 |
| --- | --- |
| 派工 | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/tasks/FT10-ART-V2-INTEGRATION-dispatch.md` |
| 产品根 | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2` |
| 分支 | `feature/ft10-art-v2-integration`，自 FT-07 save 终验 HEAD `30b63068` 新建 |
| 提交 | `b0e5378d` feat（资产/生成器/记录/UI）→ `0c1d829f` test → `fe12ec92` docs（README/COPYRIGHT）→ `11451350` test（S 250*s）→ `44be722b` test（1280@150 hot-cluster shots）→ `54e1a3fc` test（windowed shot 有界等待/600s watchdog）→ `46015ce5` docs（本报告/交接/受保护 run/负控；后续 docs 元数据修正以分支 HEAD 为准） |
| 执行者/模型 | OpenCode / `ollama-cloud/deepseek-v4.1-flash`；session ID 执行者侧不可见，记为未知；唯一执行者 |
| 时间 | 2026-10-22 20:24 起，额度中断后续做至 2026-10-26 16:xx CST；4h 上限内收口（中断前后合计工作时段） |
| 夜地貌封存 | `research/art-delivery-20261022-night/` manifest `952ba395ba9607e95cd7a5644ecf583df4a8204f14b27f765b08ce7ba4a2590c`，SHA256SUMS `75e7c462ea04b973855e66e7bf511c21e08b16067b7798f8468876b85e9d8062`（137/0） |
| 菜单 B 封存 | `research/art-delivery-20261022-menu-all/` manifest `c9135229e731ea7eb505d292c62adb85605106b95c6f0f76f65eda8bf19d1530`，SHA256SUMS `26eec8439a036d959469fe3349a691282d7e53ab978c634755d2e12be54053bd`（191/0） |
| 受保护 run | `docs/verification/evidence/ft10/run-20261026T0729Z-artv2`（代码/测试 HEAD `54e1a3fc`，快照 1,832 文件，隔离 HOME；报告/证据提交 `46015ce5`，分支 HEAD 见 git log） |
| 负控 | `docs/verification/evidence/ft10/run-20261026T0729Z-artv2-mutations`（8/8 killed） |

## 2. 范围与逐文件

### 2.1 夜地貌 F01/F02

- `assets/formal/fields/F01-v006/F01-whole-night.png`：v2 `N2/F01-whole-night.png`（`1a45786655cb82cad595dc564c9a7e9e5cab30aa95934698f92e73c8458e9900`，1600×900）替换旧 A2（`beb460036540bd8893e375c77447c1d7f528359fca01fdce83e23d6ca2a1cd76`）；同名同尺寸，`.import` 仍为 mipmap/无损。
- `assets/formal/fields/F02-v009/F02-whole-night.png`＋`.import`：v2 `N2/F02-whole-night.png`（`bfa5e27c67ad21582e3df5eba3f6d28fe0dcffdef6ee3bca49ca282985137564`，2000×1200）新增。
- `docs/formal-art/field_import.py`：pin N2 manifest/SHA256SUMS、固定 seed `ART-N3-20261022-1802-warm-v1`、0.45 概率；逐项校验源 PNG/SVG = manifest = SHA256SUMS、尺寸、day source = 产品昼图（PNG+SVG）、几何保持；逐窗按 `SHA256(seed|field|element_index)` 重算 draw/on，核对 lit/total/fully-dark；F01 记录并核对被替换旧 A2（manifest/output/role/SHA）。F03–F06 不接（无产品昼图整图/未启用场地）。
- `src/formal/ui/field_art.gd`：生成器重写，`WHOLE_NIGHT` = F01/F02；文件头注明 v2 manifest。未改 `field_view.gd`、`art_v005.gd`。
- 记录：`docs/formal-art/fields-import-record.json` 新增 `night_delivery`/pins、两条 night 逐项 seed/概率/点亮统计、F01 `superseded_old_a2`、rights/replacement；`not_imported` 明确 F03–F06、N2 SVG、N3 12 缩略图、旧 A2。

### 2.2 22 类菜单 B

- `docs/formal-art/menu_b_import.py`（新）：pin menu-all manifest/SHA256SUMS；只读 44 SVG；校验 22 个 id/name/role 与 `buildings.json`、32×32/viewBox、昼夜几何（忽略颜色/title）、alpha 边界（32px PNG 与交付 verification 一致，`outside_32px_alpha=0`）、无外部 URL/href/字体/图像；逐字节复制；生成 44 `.import`（`svg/scale=2.0`、mipmap、lossless）、`src/formal/ui/menu_art.gd`（44 项）、`docs/formal-art/menu-b-import-record.json`（逐项 source/dest SHA、alpha、rights/replacement）。
- `assets/formal/art-v005/menu-b/`：44 SVG＋44 `.import`。旧 A `assets/formal/art-v005/menu/` 10 张 100×100 保留、未读；A 的 132 PNG/7 联系表/12 缩略图不导入。
- `src/formal/ui/build_menu.gd`：`MenuArt` preload、`_art_theme/_ui_scale`、`set_art_theme/set_ui_scale`；22 类全部设当前主题 icon（`icon_max_width=roundi(32*s)`）；`b.text`/价格/`tooltip_text` 逐字不变；按钮仍 `FOCUS_NONE`。
- `src/formal/formal_main.gd`：`_apply_theme` 同步 `menu.set_art_theme`/`information.set_art_theme`；`set_ui_scale` 同步 `menu.set_ui_scale`；菜单最小宽度 `210→250*s`。
- `src/formal/ui/layout_dialog.gd`：主题/scale 传给 `dmenu`，宽度 250*s；`dmenu.refresh` 不变。

### 2.3 缩略图主题

- `src/formal/ui/field_thumbnail.gd`：`art_theme/set_art_theme`；整图场夜主题且有 `WHOLE_NIGHT` 用夜图，否则昼图；非整图场 `-day-v004.svg` → `-<theme>-v004.svg`；主题变化重载并重绘。
- `src/formal/ui/information_shell.gd`：保存 `region_thumbs[f]`；`set_art_theme` 遍历；`open` 用 `host.view.art_theme` 同步；不重建页面、不改状态。
- 12 张研究缩略图未导入。

### 2.4 文档/权利

- `docs/formal-art/README.md` 新增 v2 夜地貌/22 类 B/缩略图/权利/回退说明；A2 pilot 标注历史；A `<title>`/封存 README 旧快照标历史。
- 产品根新增 `COPYRIGHT.md`（docs-only，项目署名 + All rights reserved + 内部使用限制）。
- 新/更新记录的 `rights` 统一为 `Energy Factory（reactor-idle）项目 / All rights reserved / internal use only / no third-party assets`；`a1-import-record.json` 的 rights 同步（`a1_import.py` 更新）。`v004/v005/b04` 记录无 rights 字段，未伪造。
- 顺带修两个导入器 `--check` 的多余文件扫描：`a1_import.py` 只扫 `buildings/` 与 `menu/`，`v005_import.py` 只扫 `buildings/`，避免把新 `menu-b/` 误报为 extra；资产/生成表未改。

## 3. 验证

### 3.1 静态/导入门禁

- `field_import.py --check`：2 场 + 2 夜图，**0 problems**。
- `menu_b_import.py --check`：44 SVG，**0 problems**。
- `a1/v005/b04 --check`：均 **0 problems**；`v004_import.py ../../research/RI-P5-formal-art-draft --check`：198 files/22 kinds，**0 problems**。
- 旧封存 `shasum -c`：`art-delivery-20261022` **71/0**、`...-night` **137/0**、`...-menu-all` **191/0**。
- run 时（docs commit 前）`git diff 30b63068..HEAD -- docs/verification/evidence` **0**；docs commit 只新增本 run 与负控目录；冻结路径（`content` 五 JSON、`project.godot`、model/session/save、`ft07_store_runner`、art-v004/art-b04/art-v005-buildings、旧 A menu、F01/F02 昼图、art_v004/art_v005/art_b04）**0**；`git status --porcelain --untracked-files=no` 为空。

### 3.2 受保护 run

`P/docs/verification/evidence/ft10/run-20261026T0729Z-artv2`；`final-integrity.json` **PASS**；快照 `54e1a3fc`；隔离 HOME 的 canary 前后不变；前后无遗留 Godot 进程；`SHA256SUMS.json` **163 条目**，manifest SHA256 `7589dda132c305b24f5c6e1789e92c63c5e9c4e902fc3f4f2d5ec998710c447c`；截图 **102 PNG**（12 档 84＝7/档，art/plate 18）。

| job | mode | checks | failures |
| --- | --- | ---: | ---: |
| art（ft10_art_runner） | headless | 275 | 0 |
| ft10m（ft10_12slot_runner） | headless | 3,145 | 0 |
| ft03ui（ft03_ui_runner） | headless | 199 | 0 |
| ft07ui（ft07_ui_runner） | headless | 19,494 | 0 |
| h（ft10_h_runner） | headless | 660 | 0 |
| s（ft10_s_runner） | headless | 140 | 0 |
| t1b（ft10_t1b_runner） | headless | 224 | 0 |
| k4f（ft06_k4f_runner） | headless | 137 | 0 |
| artshot | windowed shots | 366 | 0 |
| ft10mshot | windowed shots | 3,231 | 0 |
| **合计** | | **27,871** | **0** |

- **windowed 退出问题（test-only）**：首次 windowed `ft10mshot` 在 74/84 截图后主线程停在 NSApplication run loop、未退出；两个 `-15` 尝试**未计为通过**。已在共享 `shot()`（`tests/formal/ft06_k4f_runner.gd`）改为最多等 300 个 process frame 的 `frame_post_draw`，并在两个 shots 分支加 600 s watchdog（超时 `quit(2)`，保留截图/日志标 FAIL）；`ft10_12slot_runner.gd`/`ft10_art_runner.gd` 增加 slot/tag 进度日志。修复后 windowed `ft10mshot` **3,231/0 exit 0**（约 5 分 10 秒）、`artshot` **366/0 exit 0**（约 1 分 11 秒），watchdog 未触发。
- **headless 复用**：8 个 headless job 从紧邻的同产品代码 run 复用（`run.py --reuse-headless`）；后续 `54e1a3fc` 只改 windowed shot helper/watchdog 与测试日志，不改产品/headless 路径；复用结果 JSON 保留在 `results/`，其 stdout 日志未重建（见 `logs/README-reused-headless.txt`）。这不是把旧 run 当新证据，而是同一受保护 run 内对已绿功能 job 的有意复用。
- **1280@150 可见性**：全布局在 75% 仍宽于地图视图，hot-cluster 取景 `Rect2i(2,2,6,6)` 让 G3/G2/G1 三个超温角标进入 overview；全布局逐座居中裁切检查保留；不降低 18 条 contrast 记录断言（负控 M2/M8 可杀）。
- `ft03_ui_runner` 既有 T-11 夹具修正：初始 100% 视图把 8×8 初始地皮居中，顶行在地图 header 下 1 px，`cpt()` 现在按最小 pan 把测试格移入 map rect 后再点击，guard 仍要求 `hit_cell == c`；另把 FT-04 R2 的过期文案期望改为当前“离线经营结果已保存：有效 200 秒”。两处均为 test-only 夹具/期望修正，不放宽断言。
- `ft10_s_runner` 期望改为菜单 250*s（100 → 250、125 → 313、150 → 375），对应派工宽度变更。

### 3.3 负控（临时副本，产品树未改）

`docs/verification/evidence/ft10/run-20261026T0729Z-artv2-mutations`：**8/8 killed**，均由断言/导入门禁而非仅脚本错误：M1 缺 B SVG（art + menu --check）、M2 F01 夜指昼、M3 菜单文字少一空格、M4 图标按钮抢焦点、M5 缩略图忽略主题、M6 缺 F02 夜图（field --check）、M7 N2 manifest pin 放宽、M8 菜单夜间指 day。逐项 diff/stdout/stderr/result 见该目录；`mutations.json` 记录 `all_killed=true`。

## 4. 权利/许可

- 用户 2026-10-22 19:42 裁定：署名 `Energy Factory（reactor-idle）项目`，**All rights reserved**，仅项目内部使用；不采用开源许可证；不写“可自由使用”。
- 本片新/更新记录 rights 已统一；产品根 `COPYRIGHT.md` 为 docs-only。第三方：当前交付无第三方图片/音乐/字体载荷/生成模型；AI 工具列为辅助而非作者/权利人。
- 发布/Steam 前仍须项目所有者权利审查与最终署名确认；本报告不构成法律意见或发行许可。

## 5. P1/P2/P3

- **P1：0。**
- **P2**：
  1. 22 类 32px B 图标的真人目视未签；模型不能读图，截图仅证明渲染/几何，不证明审美。若用户认为 32px 仍不清，需回退 A 或美术重画，本片不自动改选。
  2. 菜单在 1280@150 仍是 250*s，长名称/价格沿用既有 `clip_text`（图标+文字预算 ≥ 原 210*s）；未改两行布局。图标不裁、按钮不越界已断言；完整文字在窄档仍可能被裁，属既有行为，未在本片扩大。
  3. F03–F06 夜地貌/缩略图不接：无产品昼图整图/未启用场地；夜主题按现状回退，未伪造 N2 图卡。
  4. F02 玩家仍不可见（启用归 FT-06）；夜图仅在测试/未来启用时出现。
  5. windowed 退出修复为 test-only；真实显示器/系统 DPI/Windows 未验，不能把离屏截图当物理窗口验收。
- **P3**：
  1. A 菜单 `<title>` 仍写旧“32px independent menu”，封存件不改；A 仅对照、不进产品。
  2. 封存 README 17:53 快照为历史，顶部 18:02 修订为准；产品 README 已注明。
  3. 作者归属/许可已由用户裁定，但法律审查仍待发布前。
  4. 性能/纹理内存/帧时、24h、真实 1920、Windows、移动/DOM、首次玩家、设置持久化、save layer 均未验。
  5. 研究区 `N2/n2-build.json.light_note` 旧措辞与 HTML 运行时坏链提示未处理（不影响产品接入）。

## 6. 未做/未验

- 按派工不做：F03–F06 夜地貌/昼图/场地启用；12 张研究缩略图；A 图标 UI；A 100×100 改动；B 132 PNG/联系表；经济/五 JSON/schema/合同/save store/设置持久化改动。
- 未跑：真实用户目视 32px、物理 1920/Windows、系统 DPI、性能/内存/帧时、24h、首次玩家、云/发布；未重跑 FT-06/07/08 的全 46-job 历史矩阵（只跑本片触及面与相邻消费者；历史全量报告另在 `FT10-12slot.md`）。
- 未自我验收；不关闭 FT-10/M2；不 push/PR/merge。

## 7. 交付

- 报告：本文件 `P/docs/verification/FT10-art-v2-integration.md`。
- 交接：`P/docs/handoff/handoff-ft10-art-v2-integration-20261022.md`。
- 证据：`P/docs/verification/evidence/ft10/run-20261026T0729Z-artv2/` 与 `...-mutations/`。
- 状态：review；PM 首验 → 统筹终验；用户对当前 SHA 的批准与协调者合并仍必需。
