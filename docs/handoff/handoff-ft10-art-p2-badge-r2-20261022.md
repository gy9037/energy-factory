# 交接：FT-10 ART-P2-badge r2（超温角标 28 px，review）

- **状态**：review。执行者不自我验收；P2 NIGHT-LIGHT-vs-B04 **仍打开**，待 PM→统筹复核与用户 1x 目视后再定是否关闭。不关闭 FT-10/M2；不写 M2／美术整体／Windows／物理 1920／性能通过。
- **执行者（产品/测试/run）**：Claude Code，模型 Opus 5.5（`claude-opus-5-5`）；session 沿用 22 px 交接的 `336c91c2-abb8-46bf-9b40-862145761f85`（推断同一会话；统筹接手卡 handle `term_4056de5d-6087-4216-b4d7-51897089d6fc`）。产品源单写者。
- **执行者（docs 收尾）**：OpenCode DeepSeek，本会话 `ses_e9dca0249fferi2Z2FbzP3p0oO`。只读代码/证据，写报告、本交接、run `SHA256SUMS.json`、22 px→28 px 的 1x/2× 对比；未改产品/测试/旧证据，未重跑引擎。
- **派工/依据**：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/decisions/2026-10-22-art-p2-badge-enhancement.md`（12:43 r2：28 px、仅 overheat、其它 22 px、1x 原生 + 2× 对比，不再用 6×）；统筹接手卡 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/tasks/coordinator-handoff-20261022-1320.md`；22 px 报告/交接 `P/docs/verification/FT10-art-p2-badge.md`、`P/docs/handoff/handoff-ft10-art-p2-badge-20261022.md`。
- **时间**：受保护 run UTC 2026-10-22 05:30:31–05:54:52；docs 收尾本地 14:06 起，未触 1h 检查点。Claude 13:54 遇 429，run 已 exit 0／final PASS，仅报告与 SHA 封存未完成；本次 docs 收尾未重跑。
- **分支／SHA**：`feature/ft10-art-p2-badge-r2`，自 `feature/ft10-t2-fix` @ `5d611f55`。提交 `f87b6067` feat → `7fb2ff97` test → docs 收尾提交（本报告、本交接、run 证据、分析、开发/变异证据）。无 push／PR／merge。

## 产物（绝对路径，P＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`）

- 报告：`P/docs/verification/FT10-art-p2-badge-r2.md`
- 产品：`P/src/formal/ui/field_view.gd`（`OVERHEAT_BADGE_PX=28`、`BADGE_PLATE_PAD=2`、`BADGE_PLATE_EDGE=2`、`BADGE_PLATE_RADIUS=9`；`badge_px()`／`badge_plate()`／`_plate_box()`；中心 16 px 夹取、标签在背板右缘 +1 px；SHA256 `7de465cf…`）
- 测试：`P/tests/formal/ft10_art_runner.gd`（ART-plate 28/32/22、四角、`+1` 标签、不重叠；plate shots 2 px 边带）；`P/tests/formal/ft09_b04_runner.gd`（组尺寸改用 `FieldView.badge_px(mode)`；该 runner 不在受保护 job 集）
- 受保护全量 run（判据，快照 `7fb2ff97`）：`P/docs/verification/evidence/ft10/run-20261022T053031Z-artp2b28` —— final PASS；57 结果精确集合（15 compile-only + 42 PASS）；42 job **28,168/0**（art 210/0、artshot 364/0、ft07ui 19,824/0）；116 gate 全空；72 张证据截图（另 source 内 3 张项目原图，共 75 PNG）；`SHA256SUMS.json` 2,710 文件／`59484a9c…44f46be9`，逐文件重算 0 不符
- 22 px→28 px 像素差与 1x/2× 对比：`P/docs/verification/evidence/ft10/artp2b28-analysis/diff-artp2r2-vs-artp2b28/`（`diff.json` pass、18 张同名图、84 个裁切；`README.md` 记命令与结果）
- 开发期运行（非受保护）：`P/docs/verification/evidence/ft10/artp2b28-dev-20261022T0500Z/`（README；dev headless 210/0、shots 364/0；判据校准 364/6 已说明；b04 两种断言各 210/1，唯一失败为既有 G2 画布问题）
- 变异负控 R1–R6：`P/docs/verification/evidence/ft10/artp2b28-mutations-20261022T0511Z/`（README、各 run；恢复后 `field_view.gd` SHA `7de465cf…`）
- 工具：`P/docs/verification/evidence/ft10/artp2-r2-tools/`（`badge_diff_r2.py`、`mutate_r2.py`、`seq.sh`、`waitidle.sh`，均标准库/脚本）

## 已做

1. 只把主模式 overheat 的角标画成 28 px；其它四种主模式仍 22 px。背板为角标外扩 2 px（32×32），亮边 2 px，圆角 9；先画背板再画 B04 角标（图标在上）。
2. overheat 组中心按 16 px 夹进地图，四角不越界；`+N`/`N座` 标签从背板右缘 +1 px 开始；多选环随 28 px 调整；分组碰撞矩形仍 `grow(2)`，背板不压别组。
3. headless：五模式、四档缩放、四角、`+1` 标签、组矩形不重叠、世界 seq/occ/命中不变；窗口：三尺寸 × 昼夜的真实角标尺寸与 2 px 边带、图标可见、其它模式无带型。
4. 22 px→28 px 像素对比：18 张图 pass；每超温背板 926–960 变化像素且都在改后 32 px 背板内；其它模式 0 变化；世界 B 仅转子帧变化（单列）。84 个 1x/2× 裁切，不再用 6×。
5. 受保护全量回归 0 失败、final 精确 PASS；旧证据 0 diff（artp2r2 2,709、t2fix 2,695、t2r2 2,695、art2 2,578 文件按 SHA256SUMS 均 0 不符）。
6. 变异负控 6/6 被抓；R5（背板遮图标）与 R6（1 px 边）只有像素层能抓；无背板/尺寸/分组变异由 headless 抓。
7. docs 收尾补齐 run `SHA256SUMS.json`、1x/2× 分析 README、本报告与交接；未夹带 `.uid`。

## 未做／未验证

- 按派工不做：v005 暖光调整、v004 冷光统一、其它角标、新 SVG 变体、30/32 px 变体、其余 5 场、菜单 UI、12 档、首次玩家、push/PR/merge。
- 未验证：Windows、物理 1920、系统 DPI、性能/帧时、用户目视/审美；`ft09_b04_runner` 尺寸断言未进受保护 job 集；地图右缘 `+N` 标签是否被裁切未断言；1x/2× 是机器裁切，不等于用户判断。
- 判据余量：昼景 2 px 边带最低 0.638 对 0.6 下限仅 0.038；夜景 0.555 对 0.45 有 0.105。

## 下一步

1. PM（Codex）首验：独立读 `P/src/formal/ui/field_view.gd:51–61, 311–351, 919–930`、`P/tests/formal/ft10_art_runner.gd:448–560, 750–805` 与 run 证据；目视 `artp2b28-analysis/diff-artp2r2-vs-artp2b28/crops/` 的 1x 图（先看 `plate-1920x1080-150-night-scene-1x.png` 与 `art-1920x1080-150-wA-night-overheat0-1x.png`），再对整图 `run-20261022T053031Z-artp2b28/artshot-01/screens/plate-1920x1080-150-night.png`、`art-1920x1080-150-wA-night.png`。
2. 统筹复核；用户 1x 目视决定 P2 关闭或再调（若嫌小，见报告 §6 P3-1 的 30/32 px 或矢量方案，另批）。
3. 本分支不合并、不 push；用户对当前 SHA 的批准与协调者合并仍为必需。
