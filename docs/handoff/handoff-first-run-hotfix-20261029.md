# Handoff · FIRST-RUN-HOTFIX · 2026-10-29/30

- Executor: **DeepSeek V4 Pro (OpenCode, provider ollama-cloud / deepseek-v4-pro:0813), disclosed backup executor** (Claude providers still unavailable at dispatch). Single main executor; not self-accepted.
- Branch: `feature/ui-first-run-hotfix` (base `feature/ui-layout-a-polish` @ `e7854b02`), local only. No push / PR / merge.
- Report: `docs/verification/FIRST-RUN-HOTFIX.md`. Dispatch: `R/tasks/FIRST-RUN-HOTFIX-dispatch.md`.

## Done (verified unless marked)

| Item | Path | Verification |
|---|---|---|
| Blocked screen 新开一局（保留旧档）：rename 存档目录 → `-backup-<ts>`（不删除，旧档字节不变），重建目录开 content 1.0.1 新档；二次确认、错误回滚、取消不动 | `src/formal/formal_main.gd` (`blocked_new_run`, `_open_archive_new_run`, `_archive_backup_path`, `_archive_and_new_run`, confirm tag `archive_new_run`) | `ft10_firstrun_runner.case_blocked_new_run`（backup 目录 = 1 个；旧 world-1.json / keep-me.txt 逐字节相同；backup 无陈旧锁；新 dir world-1 seq 1 / content 1.0.1 / 无设备 / ready；cancel 后完全不变） |
| 新手引导卡片：效果图风格「新手引导 · 1/5」标题 + 一行短文案 + 开始引导/跳过；卡在目标卡之上不被遮 | `formal_main.gd` (`tutorial_card_title`, `_tutorial_start`) | `ft10_firstrun_runner.case_tutorial_card`（标题/文案/按钮/几何/z 序；t1b 225/0） |
| 开始引导 = resume_step(TUT-01) 保存 + **真实打开教程面板进入 TUT-01**（旧实现只写 resume 点） | `formal_main._tutorial_start` | `ft10_firstrun_runner` + `ft10_t1b_runner`（panel visible, 当前推荐 TUT-01）；walkthrough 30/0 |
| 迷雾减重：暖灰淡蓝、FOG_ALPHA 0.85→0.5、层 [0.30,0.20,0.12]；只盖未购 zone；初始 8×8 零雾；hover 价格/点击购买/购买淡出保留 | `src/formal/ui/field_view.gd` (C_FOG/FOG_ALPHA/FOG_LAYERS) | `ft10_firstrun_runner.case_fog_light`（覆盖 == 未购格；8×8 零雾）+ a1 1056/0（A3 fog 检查原样）+ shots 像素抽样（fog 格 luminance>0.35、低饱和，中心更亮） |
| 演示存档：release 附带 `demo-save/`（world-1 v1.0.1，G1 1×1+C1+N1–N4+U1+R1 全链）| `R/release/2026-10-29_formal_test_a/demo-save/{world-1.json,README.md}`，生成器 `tests/formal/firstrun_demo_save.gd` | 生成日志 sha256 `42a67f5a…`；加载检查 devices=8 / content 1.0.1 / notes 空 |
| 真实首档走查驱动 | `tests/formal/firstrun_walkthrough.gd`（真实窗口渲染；打包后以 `--main-pack` 驱动成品） | 编辑器运行 **30 checks / 0 failures**；截图 01-firstrun-card…05-reopen + 2 份 world snapshot |
| A2 UI suite 回归 | `docs/verification/evidence/ui-layout/hotfix1/suite-hotfix1/`（FINAL False：matrix/settings/matrix-shot 源码门禁，见下；已修）→ `…/hotfix2/suite-hotfix2/` | **hotfix2 FINAL True / source_unchanged**：18 jobs 0 failures（matrix 3393 · settings 143 · firstrun 44 · t1b 225 · a1 1056 · matrix-shot 3571 · firstrun-shot 37 …） |
| 源码门禁修复 | 归档/新档文件操作移出 formal_main.gd → `SaveRoot.backup_path_for` / `archive_for_new_run`（formal_main 不再含 settings / 文件 API / user://） | 直接引擎重跑：settings 143/0、matrix 3393/0、firstrun 44/0、t1b 225/0、a1 1056/0；suite-hotfix2 全绿 |
| macOS universal 导出 + smoke + m1_package_probe + **打包首档走查** | `docs/verification/evidence/ui-layout/hotfix-export/`（export-result.json / walk/out/） | **EXPORT PASS**：ZIP 68,029,579 B sha256 `b0e03f8e…`；binary `a9b9a3fa…`（x86_64+arm64）；PCK 9,017,748 B `bfd392ad…`；smoke exit 0（world-1/2）；probe **23/0**；**packaged walkthrough 30/0**（新档→引导→建链→买 E1→保存重开，截图 01–05） |
| 新 release 目录 | `R/release/2026-10-30_formal_test_a_hotfix/`（ZIP + App + demo-save + README；旧 A3 release 未动） | 内容与上面同一构建 |

## Harness / disclosure notes

- Walkthrough 只有 RP 积累用了 ~60× 时钟加速（T1-01 要 120 RP，新档 0 RP，真实等约 200 s）；其余全部真实时钟/真实输入路径。result.json 的 input 字段写明了这一点。
- 截图证据为**记录**而非目视验收：本执行者模型不能看图（与 A3 片相同），视觉结论来自几何/像素抽样检查；PNG 供人复核。
- 打包 probe 的合成点击是 SubViewport push_input（与既有 m1_package_probe 相同口径）。

## Not done / out of slice

- 应用内只读“查看演示布局”入口：未做（采用 release `demo-save/` 优先路径；时间）。
- 电网 switch UI、ft05 Heisenbug、ft08 d3a1、ft05_v03 M1：不变、片外（见 G1 addendum）。
- Blocked 归档的 rename/重建失败回滚路径只有代码实现，未做故障注入测试。
- 真人手动走查未做（walkthrough 为合成输入驱动；首次 packaged 尝试失败是 driver 用相对 verification dir 的调用错误，已修正并 fail-closed）。
- Independent review、Codex PM 验收、用户批准：必需，非我所能申请。

## Commits (local only)

- `69ac43b6` — 核心修复 + 测试。
- `86e67536` — walkthrough + demo 生成器。
- `44758a01` — blocked 归档文件操作移到 SaveRoot（settings/matrix 源码门禁修复）。
- `24dcb6b0` — walkthrough 对 blocked/errored boot fail-closed。
- 后续：证据/报告/handoff 提交。
- 提交身份 `郭勇 <guoyong@MacBook-Pro-2.local>`（本机 git 配置，与前几片一致）。
- 模型/耗时：DeepSeek V4 Pro（ollama-cloud / deepseek-v4-pro:0813，备用披露执行者），约 3 h 墙钟（派单 3 h 上限；suite/export/walkthrough 收尾略有超出并全部记录）。

## 下一步（验收方）

1. 人眼看截图：`firstrun-{1280x720,1920x1080}-{default,tutorial,demo-layout}.png`（suite-hotfix1 的 firstrun-shot 与 walkthrough 的 01–05）。
2. 真机双击 release app 用新档/演示档走一遍（我未做真机手动操作，只做了合成输入驱动）。
3. 验收 blocked 归档：用一个真的旧 1.0.0 档目录验证备份/新档（测试里是用 1.0.0 content 字段的合成 mismatch 档）。
