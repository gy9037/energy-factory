# FT-10 美术 v2 修复 P2 补证（Codex 复审返修，review）

状态：**review，执行者未自我验收**。输入：`research/2026-10-26-FT10-art-v2-integration-pm-recheck.md`（needs-fix；F1–F3 通过；P2-01 选中前缀、P2-02 区域页缩略图；另有 P3 记录口径）。本片只返这两项 P2 与 P3 更正，不重跑无关全量，不关闭 FT-10/M2，不 push/PR/merge。

## 1. 固定件

| 项 | 值 |
| --- | --- |
| 产品根 | `P=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2` |
| 分支 | `feature/ft10-art-v2-integration` |
| 代码/测试 HEAD | `512a3c28`（`▶ ` 计入 required_width、选中态/缩略图补证、draft bounds） |
| 旧 clean run | `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix`（**未改、未覆盖**） |
| 旧 clean mutations | `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix-mutations`（未改） |
| 本次增量 run | `P/docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2` |
| 本次增量负控 | `P/docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2-mutations` |
| 执行者/模型 | OpenCode / `ollama-cloud/deepseek-v4.1-flash`；session unknown |
| 旧报告/交接 | `FT10-art-v2-integration-fix.md` / `handoff-...-fix-20261026.md` 已按 P3 更正更新；本文件为 P2 补证与 P3 更正详情 |

## 2. P2-01：BUILD 选中前缀（已修）

- `build_menu.required_width()` 现在把 `▶ ` 的真实字形宽度计入最坏行；主菜单与草稿菜单共用该测量。125/150% 不再只测无前缀文本；100% 仍按旧 PM P2-F4 范围保留历史 250*s。
- 新增 `case_art_menu_selected`：在 1280×720、125% 与 150%、day/night 下实际按 22 类逐一进入 BUILD，断言：
  - 每行文本 = `▶ <K> <name>  <price> C · <cells> 格`；tooltip/价格/格数逐字不变；图标为当前主题；`FOCUS_NONE`；
  - 用真实字体字形宽度与按钮可用宽度比较；菜单宽度 = `required_width()`；地图视图仍 ≥400 px。
- 150% 实测菜单宽 = **460 px**（含前缀；旧常态 433、旧旧 375），地图视图仍 ≥400。
- 截图（真实 Godot，1280×150 与 1920×150，day/night）：`jobs/artshot/screens/menu-selected-*.png`，共 4 张；U3 最长行被滚动到可见位置后截图。记录 `menu_width=460`、`frame_post_draw_waited=0/synced=true`。
- 负控 M4（`required_width` 忽略前缀）被 **4 条** 125/150 day/night 选中态断言杀死（不是进程异常）。M4 首次相对 out 路径超时未计入，最终绝对路径结果见 mutations。

## 3. P2-02：区域页主题缩略图（已补）

- 新增 `case_art_thumb_shots`：每个尺寸只挂载一次，day 状态打开区域页截图，再在同一挂载上切 night，用 **相同节点 ID** 复截；F01/F02 使用整图昼夜，F03–F06 使用 `-day/-night-v004.svg` fallback；未改场地启用/F02 锁定规则、未写世界/存档。
- 证据：1280×720@150 与 1920×1080@150 的 day/night 共 4 张 `thumb-region-*.png`；每张 `shots.json` 记录 `theme`、`scale`、`save`、F01–F06 节点 ID、`thumbs` 路径、PNG path/SHA/size；day/night 节点 ID 相同，世界 JSON/seq 不变。
- 该 4 张供 Codex 目视；程序化路径/节点断言不等于审美签字。

## 4. 本次增量 run（targeted，不冒充十 job 全量）

- `run-20261026T1143Z-artv2-fix-p2`：7 个目标 job（art/ft10m/ft03ui/ft07ui/s + artshot/ft10mshot），fresh、隔离 runtime/source、每 job argv/exit/test SHA/600s timeout；**27,357 checks / 0 failures**，`final-integrity.pass=true`，start/end tracked clean。
- 计数：art 343、ft10m 3,285、ft03ui 199、ft07ui 19,434、s 143、artshot 498、ft10mshot 3,455；**116 PNG 总计**（112 张产品截图：art 28 含选中/区域，12slot 84；另 4 张 source 内原图）；所有 shots `frame_post_draw_waited=0/arrived/synced=true`；本片 7 份 stderr 均 **0 ERROR/0 SCRIPT ERROR**。
- 身份：source/runtime manifest `d567b79436f1317bb2fb59f28c0d865e778e662b1a25c521603a74574d652b9c`；`final-integrity` SHA256 `33a944fa680a139b6a5f06a36e2f1f2f38f4889d75c18e3d5d0c96fcaf6e5888`；`SHA256SUMS.json` `70e31259c545ddc87f07ae19bc137f5cf0ae02ed8028094b89378fb0167f0347`；`SEAL.json` 自身 SHA256 `b451b245a9284c866f4d0fe629b80500998eeee9d10712788887a5202de832e1`，171 条。`process-exit.json` 记录 `run_exit=0`、`seal_returncode=0`（按设计不计入 171 项 manifest）。
- 未跑无关的 h/t1b/k4f 等；不把本片 27,357 替代旧 clean 十 job 的 28,434，也不把二者混合计数。

## 5. P3 更正（不修改旧封存）

- 旧 clean run 身份按实际：source manifest `2d77199b7392709bd96d677cc79e7b390b8f753347155943ca73572a6ef60585`；`SHA256SUMS.json` `c88c6db1bad27598b61f9821c1e9720378afc50fd4aef6ca823f4e506bef6022`；`SEAL.json` 自身 `0ba6b2d07c2f0b08ad08b9cc8eb4dedc89459aa3721764b4831c57dbdcc81f69`；final `bd4e744cba162da3340986f2c676d2cd5136b903da66fd71ee2917a08553b47f`。旧报告/交接把 SUMS 写成 SEAL 自身，现以本表为准。
- “U1/U2/U3 不再 clip_text”更正为“**已测常态无裁切**”；`clip_text=true` 属性未改。
- M2 的 40 条是跨 root 累计的失败记录（含重复标签），不是 40 处独立裁切；M2 仍成立。
- `draft` 边界断言此前未在可见时执行；本片在 `layout_dlg` 打开后显式 `bounds_audit(..., true)` 并写入 matrix；12slot 3,285/0。
- 旧 M1–M3 各 48 条旧 GDExtension ERROR / 0 SCRIPT ERROR 是其 runtime 未清 extension_list 的环境残留；最终 clean run 与本次 targeted run 均为 0/0；M4 在清空后的 runtime 运行，0 ERROR。负控由目标断言杀死，不是引擎异常。
- “无中断”按最终交付轮定义：最终 targeted run 无额度/压缩中断；18:49/18:56 的两次 extension_list 中止与 dirty clean 前尝试已删除/覆盖、无归档，不能读成全程无中断。
- `seal` 返回码：本片 `process-exit.json` 记录 run_exit/seal_returncode；`run.py` 若 seal 非 0 返回非 0。`process-exit.json` 为状态文件，按设计不在 171 项 manifest 内。

## 6. 视觉/边界

- F4=A 的常态菜单、选择面板、状态栏、草稿、教程已在 Codex 复审中获有限签认；本片新增选中态/区域页图待 Codex 目视。
- 100% 历史长行裁切、F03–F06 未接、F02 玩家不可见、物理 1920/Windows/DPI/性能/24h/首次玩家/权利审查仍未验；不宣布视觉全部通过或 FT-10/M2 Ready。
- 不自我验收；不关闭 FT-10/M2；不 push/PR/merge。

## 7. 交付

- 本报告：`P/docs/verification/FT10-art-v2-integration-fix-p2.md`。
- 交接：`P/docs/handoff/handoff-ft10-art-v2-integration-fix-p2-20261026.md`。
- 增量 run/负控见 §1；旧 clean run/mutations 与旧报告/交接保留。

## 8. P2b 补证：草稿选中态与稳定区域页（2026-10-26）

- 代码/产品未再改；本片只改测试（`ft10_art_runner`、`ft10_12slot_runner`），HEAD `2dc634a8`。
- 新增 targeted run `P/docs/verification/evidence/ft10/run-20261026T1224Z-artv2-fix-p2b`：
  - 4 job（art/ft10m/artshot/ft10mshot），**7,667/0**，final `pass=true`，start/end tracked clean。
  - **128 PNG 总计**（124 张运行截图：artshot 36、12slot 88；另 4 张 source 原图）；本 run 独立 **163/163 SHA**；stderr 0/0。
  - `final-integrity` `c24745ba…`；`SHA256SUMS` `d6c15c18…`；`SEAL` 自身 `f968a3bc…`，163 条；`process-exit` run_exit=0 / seal_returncode=0。
- 草稿选中态：在 `layout_dlg` 打开后实际按 U1→U2→U3，125/150 day/night 对 `dmenu` 实际按钮做 exact text/tooltip/price/FOCUS_NONE/theme icon/glyph/容器断言；`bad=[]`、`bounds=[]`；150% 宽 460 px；1280/1920@150 day/night 各一张 `draft-selected` 截图（U3 可见）。
- 区域页稳定态：打开后等 `0.25 s` 且 `_region_left==0`，断言 `_dirty=false`、`retry_save.visible=false`、F01 已启用、F02 启用费/扩建文字已填、F02 扩建按钮 disabled（启用规则未改）；同一挂载/同一六节点 ID/同一 save，day→night；每尺寸 day/night 各 top/mid/bottom 三张，共 **12 张**，覆盖 F01–F06（含 F05 夜、F06 昼夜）；`retry_visible=false` 记录在 top/bottom，mid 为同一稳定状态。
- 当前 P2 run/mutations（`run-20261026T1143Z...`）未改；M4 结果继续有效。旧 clean run/mutations 也未改。
