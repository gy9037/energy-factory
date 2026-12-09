# FT-10 美术 v2 产品接入（派工）

状态：**accepted-limited（2026-10-26 20:40 统筹终验：F1–F4/P2-01/P2-02 通过；记录 `research/2026-10-26-FT10-art-v2-integration-coordinator-acceptance.md`；等待用户当前 SHA 批准/合并；不关闭 FT-10/M2）**。产品源单写；一任务一会话；不自我验收。

## 2026-10-26 续派核查

- 2026-10-22 21:22 执行会话 `ses_e9c7172a4ffek9NuLsmbLFJfRK` 因周额度中断；工作树停在 `feature/ft10-art-v2-integration` @ `30b63068`，11 个 tracked 文件 +532/−91，另有未跟踪的 `assets/formal/art-v005/menu-b/`、`assets/formal/fields/F02-v009/`、`docs/formal-art/menu_b_import.py`、`menu-b-import-record.json`、`src/formal/ui/menu_art.gd`。
- 已续派同一会话（Orca 终端 `term_dab72882-13de-4e92-a60a-b69fdffacef2`），要求先修 `ft03_ui_runner` 的 `rot` SCRIPT ERROR 与 T-11 失败，再完成剩余范围；4h 上限/2h 检查点。
- 本文件原有范围、边界、验收链不变；续派不等于接受，交付仍需 review → PM 首验 → 统筹终验。

## 2026-10-26 17:10 交付（review）

- 分支 `feature/ft10-art-v2-integration`，代码/测试 HEAD `54e1a3fc`，报告/证据 commit `46015ce5`，当前 HEAD `a67eb898`（docs-only 修正自引用 hash）；工作树 tracked clean。
- 受保护 run `run-20261026T0729Z-artv2`：10 job **27,871/0**、final PASS；8 个 headless 复用同一产品代码的紧邻 run，2 个 windowed 实测 exit 0（artshot 366/0、ft10mshot 3,231/0）；102 PNG、163 条 SHA；imports 6/6、旧封存 seal 71/137/191、负控 8/8 killed。
- 报告 `P/docs/verification/FT10-art-v2-integration.md` 12,850B；交接 `P/docs/handoff/handoff-ft10-art-v2-integration-20261022.md` 3,290B。未 push/PR/merge，不关闭 FT-10/M2。
- PM 首验已派新会话 `term_709290f3-c696-4d7b-8955-4301d9b9dffd`，报告目标 `research/2026-10-26-FT10-art-v2-integration-pm-review.md`；之后统筹终验。

工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
起点：FT-07 save layer 终验 HEAD `30b63068`（产品 tracked clean；不得改 save 两文件）。
新分支：`feature/ft10-art-v2-integration`。
时限：**6h 硬上限；3h 检查点**；压缩/限额即停保留 WIP＋交接。

## 依据（必须读）

- `R/research/2026-10-22-art-integration-plan.md`（PM approved limited；F01/F02、缩略图、菜单；F03–F06 不接）。
- `R/research/2026-10-22-art-menu-all-review.md`（22 类菜单 B addendum，覆盖原 5 类）。
- `R/research/2026-10-22-art-n2-n3-coordinator-acceptance.md`、`R/research/2026-10-22-art-menu-all-review.md`、`R/decisions/2026-10-22-art-night-warm-random-lights.md`、`R/decisions/2026-10-22-art-rights-project-all-rights-reserved.md`。
- 美术源：`R/research/art-delivery-20261022-night/`（N2/N3）、`R/research/art-delivery-20261022-menu-all/`（22 类 B）；旧 A1/A2 只读。

## 范围

### A. 夜地貌 F01/F02（只这两场）

- F01：用 v2 `N2/F01-whole-night.png`（SHA `1a457866…`）替换产品 `assets/formal/fields/F01-v006/F01-whole-night.png`（旧 A2 `beb46003…`）；同名同尺寸 1600×900。
- F02：新增 `assets/formal/fields/F02-v009/F02-whole-night.png`（v2 `bfa5e27c…`，2000×1200）＋`.import`；`field_art.gd` 由生成器写入 `WHOLE_NIGHT["F02"]`。
- 修改 `docs/formal-art/field_import.py` 增加 v2 NIGHT 门禁：pin N2 manifest/SHA、逐项校验源/尺寸/day source=产品昼图、seed/概率/点亮统计、F01 superseded 旧 A2；重写 `fields-import-record.json`。**F03–F06 不接**（无昼图整图/场地启用）。
- 不改 `field_view.gd`（已按主题取 WHOLE_NIGHT）与 `art_v005.gd`。

### B. 22 类菜单 B

- 新增 `docs/formal-art/menu_b_import.py`：pin menu-all manifest `c9135229…` / SHA `26eec843…`；只读 44 SVG；校验 22 id/name/role、32×32/viewBox、昼夜几何、alpha、无外部引用；逐字节复制到 `assets/formal/art-v005/menu-b/`；生成 44 `.import`、`src/formal/ui/menu_art.gd`（44 项）、`menu-b-import-record.json`。
- `src/formal/ui/build_menu.gd`：加 `MenuArt` preload、`_art_theme/_ui_scale`、`set_art_theme/set_ui_scale`；22 类全部设 icon；`b.text`/`tooltip_text` 逐字不变；`icon_max_width=roundi(32*s)`；按钮仍 `FOCUS_NONE`。
- `formal_main.gd`：`_apply_theme` 同步 `menu.set_art_theme`；`set_ui_scale` 同步 `menu.set_ui_scale`；菜单最小宽度 `210→250*s`（按测试定，不得减少文字区）。
- `layout_dialog.gd`：主题/scale 传给 `dmenu`；宽度同步；`dmenu.refresh` 不变。
- 旧 A 100×100 保留不动；不导入 A 的 32px/PNG。

### C. 缩略图主题

- `field_thumbnail.gd`：加 `art_theme/set_art_theme`；整图场夜主题且有 `WHOLE_NIGHT` 用夜图，否则昼图；非整图场地形 `-day-v004.svg` → `-<theme>-v004.svg`；主题变化重载/重绘。
- `information_shell.gd`：保存 `region_thumbs[f]`，新增 `set_art_theme` 遍历；`open` 用 `host.view.art_theme` 同步；不重建页面/不改状态。
- 12 张研究缩略图不导入。

### D. 文档/权利

- `docs/formal-art/README.md` 加 N3 v2/22 类菜单 B 接入说明、A title/旧 README 为历史、来源/限制/替换。
- 所有 `rights` 字段：`Energy Factory（reactor-idle）项目 / All rights reserved / internal use only / no third-party assets`。
- 产品根新增 `COPYRIGHT.md`（docs-only，项目署名＋All rights reserved＋内部使用限制）。
- 不修改已封存研究区 README/manifest。

## 测试与证据

- `tests/formal/ft10_art_runner.gd`：更新 NIGHT/MENU 断言；B 44/map 44、22 类 day/night icon、文字/价格/tooltip 逐字、32*s、FOCUS_NONE；F02 夜图、F03 fallback、缩略图主题、F01 新图；保留几何/命中/B04 断言。
- `tests/formal/ft10_12slot_runner.gd`：12 档语义不变；加 1280@150/1920@150 菜单与草稿 22 图标/250*s/不裁/不越界截图。
- `ft03_ui_runner`/`ft07_ui_runner`：G1/C1 建造、C1 草稿/READY、图标不抢焦点、保存/应用流程不变。
- 导入器 `--check` 44/0、field/menu record 一致；旧封存 71/137/191 0 改；旧 run 0 diff；新受保护全量 run 0 failures/final PASS；负控：缺 SVG、夜间指 day、改 text、图标抢焦点至少各一。
- 不改经济/五 JSON/schema/合同/save store/设置持久化；不 push/PR/merge；不自我验收。

## 交付

- commit feat/test/docs；报告 `P/docs/verification/FT10-art-v2-integration.md`；交接 `P/docs/handoff/handoff-ft10-art-v2-integration-20261022.md`；证据 `P/docs/verification/evidence/ft10/run-<UTC>-artv2/`。
- 报告分列：逐文件/资产、F01/F02、22 类菜单、缩略图、权利/许可、run 计数、截图、旧证据 0 diff、未做/未验、P1/P2/P3、模型/session、绝对路径。
- 状态 review；PM 首验→统筹终验；不关闭 FT-10/M2。

## 2026-10-26 18:21 PM 首验退回与修复

- PM 首验 `research/2026-10-26-FT10-art-v2-integration-pm-review.md`（15,970B/SHA `e461f41f…`）＝ **needs-fix＋视觉 blocked**。
- **F1**：`ft06_k4f_runner.gd:147–168` 的 `drawn` 标量按值捕获，102 张截图 metadata 全 false/300；改共享状态/实例属性，超时 FAIL。
- **F2**：复用 headless 结果缺原 run 身份链；要求全新有界十 job，绑定 HEAD/argv/测试 hash/exit。
- **F3**：`run.py` 封存先纳入后改写、不可复现；要求版本化 driver＋无循环依赖 seal。
- **F4=A（用户 18:21 决定）**：修 1280@150 day-menu 右侧选择面板/底部状态栏、night-draft 布局弹窗右侧/底部教程行的实际裁切/越界；补字形/最小宽度/溢出断言与截图，不改经济/五 JSON/schema/save/B04。
- 已派同一执行者 `term_dab72882`，新 run 不覆盖 `run-20261026T0729Z-artv2` 与 mutations；3h/1.5h；交付 review 后 Codex 视觉＋PM 复验，再统筹终验。

## 2026-10-26 19:13 修复交付（review）

- 代码/测试 HEAD `733d9a20`；README/实测宽度 docs `f19a7807`；修复报告/交接 docs `ffc091f8`；tracked clean。
- clean run `run-20261026T1042Z-artv2-fix`：10 job **28,434/0**、final PASS、start/end tracked 空、104 PNG、179 条 SHA（含 final）、无 timeout/-15；SEAL `c88c6db1…6022`。
- F1 20/20 art＋84/84 12slot 截图 `arrived/synced=true`、waited=0；F2 全新十 job 来源链 `jobs/*/argv|exit|result`；F3 `run.py` 后接 `seal.py`，seal 不改 final；F4=A 菜单实测 1280@150 433px、状态栏 8px 边距、长提示出滚动区、12slot 3,273/0。
- 证据缺口已披露：18:49/18:56 两次 extension_list 中止日志未另存；dirty/limited 旧 fix run 被 clean rerun 覆盖未保留。新 run stderr 0 ERROR/0 SCRIPT ERROR；旧 run/mutations 保留。
- 报告 `docs/verification/FT10-art-v2-integration-fix.md` 9,136B；交接 3,645B。Codex 复审/视觉已派 `term_58805477`，目标 `research/2026-10-26-FT10-art-v2-integration-pm-recheck.md`；之后统筹终验。

## 2026-10-26 19:36 Codex 复审（needs-fix）

- 报告：`research/2026-10-26-FT10-art-v2-integration-pm-recheck.md`（19:39 附录后 35,300B/SHA `c9dd4167…9419`；初稿 34,563B/`a693b3fe…6a64`）。结论 **needs-fix**：F1 截图同步、F2 全新十 job 来源链、F3 179 项封存均通过；P1=0；F4 已看 44 图，常态/entry/status/draft/教程/F01-F02/32px 联系表/artshot/12slot 抽核可有限签认。
- **P2-01**：`build_menu.required_width()` 未计选中态 `▶ ` 前缀；实际选中 U3 在 125/150 可能裁（未目击，强推断）。需主/草稿菜单按最坏选中行测宽，补 125/150 选中态断言与 1280@150 day/night 截图。
- **P2-02**：新 run 104 PNG 无区域页缩略图截图；需补 day/night 同一节点切换前后、F01/F02 与 F03–F06 fallback 的真实产品截图，供非作者目视。
- **P3**：draft bounds 断言未在可见时调用；M2 40 条为累计记录；source manifest 应为 `2d77199b…`；SEAL 自身 SHA `0ba6b2d0…` 与 SHA256SUMS `c88c6db1…` 被写反；“U1/U2/U3 不再 clip_text”应改为“已测常态无裁切”；负控 48 条扩展 ERROR 需分类；“无中断”需限定；seal 返回码应参与最终状态。
- 已让同一执行者按复审 §10 只返两项 P2＋同步 P3 文档修正；新增增量证据/新 run，保留当前 clean run 与 mutations；不重跑无关全量。复审通过后再统筹终验。

## 2026-10-26 20:06 P2 补证交付（review）

- 代码/测试 `512a3c28`：`required_width()` 计入 `▶ ` 前缀；125/150 day/night 选中 22 类 exact text/tooltip/price/FOCUS_NONE/theme icon/字形/容器断言；1280/1920@150 selected 截图；区域页 day→night 同节点缩略图截图，F01/F02 whole、F03–F06 fallback。
- 增量 run `run-20261026T1143Z-artv2-fix-p2`：7 job **27,357/0**、final PASS、116 PNG、171/171 SHA、run/seal exit 0；M4 负控 343 checks/4 failures killed。
- docs `81365ec4`：修复报告 10,672B、交接 4,571B、P2 报告 6,800B；P3 修正 draft bounds/M2 累计/source manifest `2d77199b…`/SEAL `0ba6b2d0…`/`clip_text` 表述/负控 48 ERROR/`无中断`限定/seal 返回码。
- 旧 clean run、旧 mutations、旧封存保留；Codex P2 定点复验已派 `term_58805477`，目标 `research/2026-10-26-FT10-art-v2-integration-pm-p2-recheck.md`；通过后统筹终验。

## 2026-10-26 20:17 Codex P2 复验（needs-fix，仅证据）

- 报告：`research/2026-10-26-FT10-art-v2-integration-pm-p2-recheck.md` 22,564B/SHA `06727ee9…1f26`。主审亲自看 10 图。
- **通过**：`required_width` 前缀修复；主菜单 125/150 day/night 选中 22 类断言、1280/1920@150 selected 截图、M4 343/4 killed；区域页路径/六节点 ID/F01/F02 whole/F03–F06 fallback；增量 run 27,357/0、171/171、run/seal exit 0；旧 clean run/mutations 未覆盖；P3 文档口径已修。
- **P2-01 剩**：草稿菜单未实际选中 U3/U1/U2；需草稿 125/150 day/night 选中态字形/容器断言与 1280@150 day/night 截图。
- **P2-02 剩**：区域页 day 截图早于 0.2s 动态刷新（出现“重试保存”、无 F01 已启用/F02 费用），且 F05 夜、F06 昼夜未入镜；需等待 state/details/disabled 稳定后同节点/同 save 重拍，滚动补齐六卡昼夜，F02 启用规则不改。
- 已让同一执行者只补测试/证据、新增增量目录、不覆盖当前 P2 run/mutations；完成后 Codex 再复验，通过后统筹终验。
- 20:25 补证提交 `2dc634a8`（test-only）：草稿菜单实际选中 U1/U2/U3，125/150 day/night 校验 `▶`/text/tooltip/price/FOCUS_NONE/theme icon/glyph；区域页等待 0.25s+`_region_left` 稳定，断 state/details/disabled/F01/F02 启用费与 F02 按钮 disabled，day/night top/mid/bottom 六卡截图。新定向 run `run-20261026T1224Z-artv2-fix-p2b`（art/ft10m/artshot/ft10mshot 四 job）已起跑；不改产品，不覆盖旧 run/mutations。
- 20:28 P2b 交付：docs `1c472438`；P2b run 4 job **7,667/0**、final PASS、163/163 SHA、128 PNG（124 运行截图＝artshot 36＋12slot 88；另 4 source）、start/end tracked 空、run/seal exit 0；选中态 4 张、区域页 top/mid/bottom×day/night 12 张（覆盖 F01–F06，含 F05 夜/F06 昼夜）。产品仍仅 tests 改动，保护区 0 diff，旧 clean/P2 run 与 mutations 未覆盖。Codex 最后一轮 P2b 定点复验已派 `term_58805477`，目标 `research/2026-10-26-FT10-art-v2-integration-pm-p2b-review.md`。

## 2026-10-26 20:37 统筹终验（accepted-limited）

- Codex P2b 复验 `research/2026-10-26-FT10-art-v2-integration-pm-p2b-review.md` 19,425B/SHA `7c44fb16…5537` = **pass（仅 P2-01/P2-02 定点范围）**；主审实际看 16 张图。
- 统筹记录：`research/2026-10-26-FT10-art-v2-integration-coordinator-acceptance.md`。接受美术 v2 接入限定收口：F1–F4、P2-01/P2-02、clean/P2/P2b 三组证据、保护区 0 diff、旧 run/mutations 保全。
- P1=0、P2=0；P3 保留旧 process-exit 来源说明、dirty/中止日志未归档、100% 历史裁切、F03–F06/F02 玩家路径、物理 1920/Windows/DPI/性能/24h/首次玩家/发行权利。
- 不关闭 FT-10/M2；用户当前 SHA 批准与合并仍另需。下一步 UI 产品接入从 HEAD `cb81ee87`（代码/测试 `2dc634a8`）起 `feature/ui-remainder-integration`。
