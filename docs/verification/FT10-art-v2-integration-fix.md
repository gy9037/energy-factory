# FT-10 美术 v2 接入修复（F1–F4，执行报告，review）

状态：**review，执行者交付待审，未自我验收**。不 push／PR／merge；不关闭 FT-10/M2；不宣布视觉通过。输入：`research/2026-10-26-FT10-art-v2-integration-pm-review.md`（needs-fix；视觉 blocked）与用户 F4=A（修到 1280@150 不裁/不越界，视觉由 Codex 复验）。

## 1. 身份与固定件

| 项 | 值 |
| --- | --- |
| 派工/复核 | `R/tasks/FT10-ART-V2-INTEGRATION-dispatch.md`；PM review 2026-10-26 |
| 产品根 | `P=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2` |
| 分支 | `feature/ft10-art-v2-integration` |
| 代码/测试 HEAD | `733d9a20`（clean 十 job）；P2 补证 HEAD `512a3c28`；run HEAD `f19a7807`（clean run） |
| 执行者/模型 | OpenCode / `ollama-cloud/deepseek-v4.1-flash`；session ID 执行者侧不可见，记为未知 |
| 旧 run | `P/docs/verification/evidence/ft10/run-20261026T0729Z-artv2` 与原 `...-mutations` **原样保留** |
| 新 run | `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix` |
| 新负控 | `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix-mutations` |
| 时间 | 2026-10-26 18:21 起；3h/1.5h 内收口；最终交付轮无额度中断；18:49/18:56 有 extension_list 中止（未留档，不能读成全程无中断） |

## 2. F1 截图同步状态（已修，闭合 PM F1）

- `tests/formal/ft06_k4f_runner.gd` 的 `shot()` 改为共享字典 `state := {"drawn": false}`，回调写 `state["drawn"]`；不再用按值捕获的标量。
- 截图前调用 `RenderingServer.force_draw()`，最多等 30 个 process frame；到达后保存 PNG。超时执行 `ok("frame_post_draw "+tag, false)` 并返回未同步记录，**不保存 fallback 图片、不宣称同步**。
- 结果：新 run `artshot` 20/20、`ft10mshot` 84/84 条 metadata 均 `frame_post_draw_waited=0`、`arrived=true`、`synced=true`；旧 102 张 false/300 的问题已由新 run 取代，旧截图仍保留作历史。
- 负控 M1（把 `shot()` 退回标量捕获）被 **20 条 `frame_post_draw` 断言**杀死，证明该缺陷不会再次静默通过。

## 3. F2 全新有界十 job（已修，闭合 PM F2）

新 run 不使用复用结果；在隔离 runtime 上全新执行：

- runtime：`/tmp/ft10-artv2-fix-runtime` = `git archive HEAD` + 复制 Godot import cache + `.tools` 链接；`source/` 快照与 runtime 逐文件一致（`source_ok=true`，manifest `2d77199b7392709bd96d677cc79e7b390b8f753347155943ca73572a6ef60585`）。
- 每个 job 有 `jobs/<name>/argv.json`（HEAD、test SHA-256、argv、timeout 600 s）、`stdout.txt`、`stderr.txt`、`result.json`、`exit.json`（exit code、timeout、elapsed、result SHA）。一个引擎串行。
- 结果：**10 job，28,434 checks / 0 failures**，`final-integrity.json` **PASS**（`start_status_tracked`/`end_status_tracked` 为空；`job_ok/import_ok/seal_ok/source_ok` 均 true）；无 timeout、无 `-15`、无缺失 result。

| job | mode | checks | failures | 耗时 |
| --- | --- | ---: | ---: | ---: |
| art | headless | 279 | 0 | ~3 s |
| ft10m | headless | 3,273 | 0 | ~17 s |
| ft03ui | headless | 199 | 0 | ~3 s |
| ft07ui | headless | 19,684 | 0 | ~2 min |
| h | headless | 660 | 0 | ~11 s |
| s | headless | 143 | 0 | ~3 s |
| t1b | headless | 224 | 0 | ~13 s |
| k4f | headless | 137 | 0 | ~28 s |
| artshot | windowed | 392 | 0 | ~9 s |
| ft10mshot | windowed | 3,443 | 0 | ~28 s |

- 窗口 job 使用已修的有界等待与 600 s watchdog；watchdog 未触发，exit 0。截图 **104 PNG**（12 档 84＝7/档；art/plate 20，含两张 dedicated hot 设备图）。

## 4. F3 可复现封存（已修，闭合 PM F3）

- `run.py` 先写 `final-integrity.json`（不含 SHA256SUMS 哈希），再调用 `seal.py`；**seal 后不再改写 final**。
- `seal.py` 独立扫描证据（排除 `source/`、`inputs/`、`home/`、`scratch/`、`__pycache__/`、`SHA256SUMS.json`、`SEAL.json`），写 `SHA256SUMS.json`（包含 `final-integrity.json`）和 `SEAL.json`（记录 179 条、manifest SHA256、命令、排除项）。无循环依赖。
- 独立复算 `SHA256SUMS.json`：**179/179 一致，0 missing/mismatch/extra**；`final-integrity.json` SHA256 `bd4e744cba162da3340986f2c676d2cd5136b903da66fd71ee2917a08553b47f`，`SHA256SUMS.json` SHA256 `c88c6db1bad27598b61f9821c1e9720378afc50fd4aef6ca823f4e506bef6022`，`SEAL.json` 自身 SHA256 `0ba6b2d07c2f0b08ad08b9cc8eb4dedc89459aa3721764b4831c57dbdcc81f69`。`commands.txt` 与 `jobs/*/argv.json` 记录了命令。

## 5. F4=A 1280@150 文本/边界（已修，视觉待 Codex 复验）

| 区域 | 修复 | 断言 |
| --- | --- | --- |
| 建造/草稿菜单 | `build_menu.required_width()` 按真实字形 + icon 32*s + separation + 16*s 边距测量；125/150 使用实测宽度（1280@150 常态 **433 px**；P2-01 加 `▶ ` 后 **460 px**；原 250*s=375），100% 按 PM P2-F4“历史裁切不要求本片修完”保留 250*s | 12 档字形/最小尺寸审计；U1/U2/U3 已测常态无裁切（`clip_text` 属性仍 true） |
| 右侧选择面板 | 长移动提示从 details scroll 移到面板固定底部；面板内容在 389/470 px 高度内完整收进，不被 tutorial entry card 遮住 | `hint` 必须在 `SelectionPanel` rect 内 |
| 底部状态栏 | status bar 左右内容边距 8 px；最后按钮不再贴窗口右边 | 每个状态栏控件须在 bar 内容边距内 |
| 布局弹窗 | 草稿菜单同用实测宽度；右侧列/底部教程行保持动态文字与原有滚动 | draft/教程文字字形、最小尺寸、按钮高度；P2 起在 draft 打开后调用 bounds_audit；clean run 当时未在可见时执行，本节已更正 |
| 12 档 | 1280@150 day/night、1920@150 菜单/草稿截图；新 run 84 张 12slot 图；旧 run 同位置图保留 | 12slot 3,273/0；`text_audit`/`bounds_audit` 全绿 |

- 1280@150 对照（旧 run → 新 run）：
  - day-menu：`...run-20261026T0729Z-artv2/screens/ft10mshot/shots/1280x720-150-day-menu.png` SHA256 `33d6db08…d900a1` → 新 `...run-20261026T1042Z-artv2-fix/jobs/ft10mshot/screens/1280x720-150-day-menu.png` SHA256 `f1ae5a2a…5174`。
  - night-draft：旧 `663ecb4e…895f73` → 新 `df5ff8ba…d60c9f`。
  - 视觉判读仍由有图像能力的 Codex/用户做；本报告只声明程序化字形/边界断言与截图存在。
- 负控 M2（`required_width` 固定 250*s）被 **40 条累计失败记录**杀死（跨 root 含重复标签，不是 40 处独立裁切）；M3（去掉状态栏边距）被 **24 条** 边界断言杀死。
- 100% 历史长行裁切未在本片扩大修复；PM P2-F4 明确不要求借本切片修完所有历史裁切，报告保留该限制。

## 6. 旧证据/冻结/导入

- 旧 run 与旧 mutations 均无修改（`git status --porcelain --untracked-files=no -- docs/verification/evidence` 为空；新 run 仅在提交时新增）。
- 冻结路径（content 五 JSON、project.godot、model/session/save、ft07_store_runner、art_v004/v005/B04、F01/F02 昼图、旧 A menu）0 diff。
- 导入器 6/0；封存 71/137/191 0；旧 clean run/mutations 未改；本报告按 P3 更正更新，P2 详情另见 `FT10-art-v2-integration-fix-p2.md`（不覆盖旧 clean run/mutations）。
- 清空 runtime 的 `.godot/extension_list.cfg` 后，clean run 十份 stderr 均为 **0 ERROR / 0 SCRIPT ERROR**；旧 M1–M3 负控各 48 条旧 GDExtension ERROR / 0 SCRIPT ERROR（其 runtime 未清 extension_list）；18:49/18:56 两次中止日志已删除/覆盖，未另存，不能声称保留。

## 6.1 证据缺口（明确）

- `run-20261026T1042Z-artv2-fix` 目录先用于一轮 dirty/limited 尝试（`final-integrity.pass=false`，唯一原因是 start/end tracked 有 `M docs/formal-art/README.md`）；该轮随后被 clean rerun **覆盖**，未另存独立副本。不得声称该 dirty run 已保留。
- 18:49/18:56 两次在清空 `extension_list` 前的中止尝试，其 `jobs/`/`logs/` 在重跑前已删除，没有单独归档；本报告不把它们当作证据。
- 保留的旧证据只有 `run-20261026T0729Z-artv2` 与 `...-mutations`（未改、未覆盖）以及本 clean run/负控。

## 6.2 P2 补证（Codex 复审后，`512a3c28`）

- P2-01：`build_menu.required_width()` 已把 `▶ ` 计入；125/150 day/night 实际选中 22 类，exact text/tooltip/price/FOCUS_NONE/theme icon/glyph/容器断言；1280@150 菜单宽 **460 px**，地图仍 ≥400；4 张 selected 截图（1280/1920@150 day/night）；M4 负控 4 条选中态断言杀。
- P2-02：区域页 1280/1920@150 day→night 同一挂载/同一 thumbnail node IDs；F01/F02 整图昼夜、F03–F06 v004 fallback；4 张 region 截图 + shots.json 记录 theme/scale/save/node/SHA；未改 enable/存档。
- 增量 run `run-20261026T1143Z-artv2-fix-p2`：7 job，**27,357/0**，final PASS；**116 PNG 总计**（112 截图＋4 source）；source `d567b794…`；final `33a944fa…`；SUMS `70e31259…`；SEAL own `b451b245…`，171 条；`process-exit` run_exit=0、seal_returncode=0。
- 旧 clean run/mutations 未改；新 P2 负控 `...-fix-p2-mutations/`（M4）。P2b 草稿选中态/稳定区域页补证见 `FT10-art-v2-integration-fix-p2.md` §8。

## 7. P1/P2/P3

- **P1：0（本片范围）。**
- **P2**：① P2-01/P2-02 已补，选中态/区域页视觉仍待 Codex 定点复验；② 100% 历史菜单长行裁切保留（PM P2-F4 允许）；③ F03–F06 未接、F02 玩家不可见；④ 32px 菜单符号真人目视未签；⑤ 物理 1920/Windows/DPI/性能/24h 未验。
- **P3**：A `<title>`/封存 README 历史说明；作者/许可发布前法律审查；旧 GDExtension stderr 分类；dedicated hot 截图使 art 证据增至 20 张。

## 8. 未做/边界

- 未改经济/五 JSON/schema/合同/save store/设置持久化/字段；未改旧 run、旧 mutations、旧报告/交接。
- 未做真实浏览器/真机 DPI/Windows/物理 1920/性能/24h/首次玩家；未对 32px 图标作审美裁决。
- 未自我验收；不关闭 FT-10/M2；不 push/PR/merge。

## 9. 交付

- 本报告：`P/docs/verification/FT10-art-v2-integration-fix.md`。
- 交接：`P/docs/handoff/handoff-ft10-art-v2-integration-fix-20261026.md`。
- 新 run（clean）：`P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix/`；新负控：`...-fix-mutations/`；dirty/limited 旧 fix run 已被覆盖，未保留（§6.1）。
- P2 增量：`P/docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2/` 与 `...-fix-p2-mutations/`；详见 `FT10-art-v2-integration-fix-p2.md`。
- 旧 run/旧 mutations/旧报告/旧交接原样保留。
- 状态：review；PM 再审 → Codex 视觉复验 → 统筹终验 → 用户当前 SHA 批准与协调者合并。
