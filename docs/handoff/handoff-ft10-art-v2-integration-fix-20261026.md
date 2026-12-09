# 交接：FT-10 美术 v2 接入修复（F1–F4）

状态：**review，执行者未自我验收**。不 push/PR/merge，不关闭 FT-10/M2。旧 clean run/mutations 原样保留；本报告/交接已按 P3 更正更新，P2 报告/交接另存。

## 固定件

- 产品根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`
- 分支：`feature/ft10-art-v2-integration`
- 代码/测试 HEAD：`733d9a20`（clean 十 job）；P2 补证 HEAD：`512a3c28`；run HEAD：`f19a7807`（clean run）；docs/证据提交为分支 HEAD。
- PM 复核：`R/research/2026-10-26-FT10-art-v2-integration-pm-review.md`（needs-fix）；Codex 复审：`R/research/2026-10-26-FT10-art-v2-integration-pm-recheck.md`（F1–F3 通过；P2-01/P2-02）
- 用户裁定：F4=A，修到 1280@150 不裁/不越界；视觉由 Codex 复验。
- 新 run：`docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix/`
- 新负控：`docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix-mutations/`
- 修复报告：`docs/verification/FT10-art-v2-integration-fix.md`；P2 补证报告：`docs/verification/FT10-art-v2-integration-fix-p2.md`
- P2 增量 run：`docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2/`；P2 负控：`...-fix-p2-mutations/`

## 已做

- **F1**：`shot()` 共享状态 + `force_draw` + 30 frame 有界等待；超时 `ok()` FAIL，不保存 fallback。新 run 20/20 art、84/84 12slot 截图 `arrived/synced=true`，`waited=0`；M1 负控 20 杀。
- **F2**：全新十 job（无复用）在 `/tmp/ft10-artv2-fix-runtime`（git archive HEAD + import cache）上串行；每 job `argv.json`/`exit.json`/result/log，HEAD/test SHA/timeout 600 s/exit 身份齐全。**28,434/0**，final PASS（start/end tracked clean）；无 `-15`；十份 stderr 0 ERROR/0 SCRIPT ERROR。
- **F3**：`run.py` 写 final 后调用 `seal.py`；seal 不再改 final，写 179 条 `SHA256SUMS.json`（含 final，SHA256 `c88c6db1…bef6022`）与 `SEAL.json`（自身 SHA256 `0ba6b2d0…cc81f69`）；独立复算 179/179 一致；命令在 `commands.txt`/`jobs/*/argv.json`。
- **F4=A**：菜单按真实字形测量（常态 1280@150 = 433 px；P2-01 加 `▶ ` 后 = 460 px；100% 保留历史 250*s）；选择面板长提示移到固定底部；状态栏左右 8 px 内容边距；草稿菜单同实测宽度；教程底部/右侧列边界断言（P2 起在 draft 打开后调用）。12slot 3,285/0；文字/边界负控 M2 40 条累计记录杀、M3 24 条杀；M4 前缀 4 条选中态杀。
- **P2-01**：125/150 day/night 实际选中 22 类，exact text/tooltip/price/FOCUS_NONE/theme icon/glyph/容器断言；4 张 selected 截图；150% 宽 460 px、地图 ≥400。
- **P2-02**：区域页 1280/1920@150 day→night 同一挂载/同一 node IDs；F01/F02 整图昼夜、F03–F06 v004 fallback；4 张 region 截图 + shots.json theme/scale/save/node/SHA；未改 enable/存档。
- P2 增量 run：7 job **27,357/0**，final PASS；116 PNG 总计（112 截图＋4 source）；source `d567b794…`；final `33a944fa…`；SUMS `70e31259…`；SEAL own `b451b245…`，171 条；process-exit run_exit=0/seal_returncode=0。P2b 草稿选中态/稳定区域页补证见 P2 报告 §8。
- 旧 run/旧 mutations 未改；本报告/交接已按 P3 更正更新，P2 报告/交接另存；冻结/旧证据 0 diff；导入器 6/0、封存 71/137/191 0。

## 证据缺口

- 本 fix run 目录先用于一轮 dirty/limited 尝试（`final-integrity.pass=false`，唯一原因 start/end tracked 的 `M docs/formal-art/README.md`），随后被 clean rerun 覆盖，未另存副本；dirty 记录未保留。
- 18:49/18:56 两次 extension_list 中止尝试的 jobs/logs 已删除，无单独归档；不得声称保留。
- 旧 run `run-20261026T0729Z-artv2` 与 `...-mutations` 未改、未覆盖。

## 未做/未验

- 视觉仍待 Codex 定点复验：选中态 4 张、区域页 4 张、22 个 32px、F01/F02、1280@150 新旧图；程序化字形/边界不等于视觉通过。
- 100% 历史菜单长行裁切保留（PM P2-F4 允许）；F03–F06 未接、F02 玩家不可见；物理 1920/Windows/DPI/性能/24h/首次玩家未验。
- 未改经济/五 JSON/schema/合同/save store/设置持久化；未自我验收。

## 下一步

1. Codex 视觉复验：重点看新 `1280x720-150-day-menu.png` / `night-draft.png` 与旧图对照；F01/F02 夜图、22 类 32px 菜单、缩略图。
2. PM 再审 F1–F4 修复与证据链：`jobs/*/argv.json`/`exit.json`、`final-integrity.json`、`SEAL.json`、M1–M3 负控、1280@150 文字/边界断言。
3. 统筹终验 → 用户当前 SHA 批准 → 协调者合并；之后才考虑 Windows 集中验收与 F03–F06 另立切片。
