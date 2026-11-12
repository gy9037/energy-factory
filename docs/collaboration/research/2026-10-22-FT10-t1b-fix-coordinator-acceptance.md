# FT-10 T1b-fix 统筹终验（限定收口：T1b P2/P3 收口）

2026-10-22（Asia/Shanghai）。**结论：接受 T1b-fix 限定收口。** Esc index 防回归、入口卡 skip 文案、NOT_WIRED 三处动作点、快捷键 T、`_completion_notice` 面板/历史延后、入口卡 F01/legacy 条件均成立；**P1＝0；P2 两项残留**（面板 skip_all 无记录路径文案、legacy 转 v1 后新 PID 再现）。不关闭 FT-10/M2，不写 V10-01/02/08 任何通过。

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支／HEAD | `feature/ft10-t1b-fix` @ `5d7ec0a3`（`d76f370e` → `cfe12d3f` feat → `2b9cee41` test → `5d7ec0a3` docs） |
| 产品 diff | 相对 `d76f370e` 2 文件：`formal_main.gd` +21/−9、`ui/tutorial_panel.gd` +6/−3；无新文件；相对 d76f370e 的 model/session/save/content/五 JSON/project.godot/schema/经济 0 diff；锚 `e6bfa1bb`→HEAD 11 个声明 src |
| 测试 | `ft10_t1b_runner.gd` +207/−10；其它测试 0 diff |
| 报告／交接 | `docs/verification/FT10-T1b-fix.md` 12,280B/SHA `fffc2512…bbfa`；`docs/handoff/handoff-ft10-t1b-fix-20261022.md` 3,136B/SHA `8f77d1c3…96fc` |
| PM 首验 | `research/2026-10-22-FT10-t1b-fix-review.md` 13,636B/SHA `0b1d5b64…bd80`；P1=0、P2×2、P3×10；建议接受 T1b-fix 限定 |
| 验收 run | `run-20261021T212155Z-t1bfix`：48 结果/36 job **26,248/0**；t1b **219/0**、t1bshot 30/0＋6 PNG；SHA256SUMS 2,400/SHA `6d6612f1…ff40`；98 process gate 全 `games:[]` |
| 保护 | final PASS、input unchanged、默认根 metadata/OS 路径一致、HOME canary 前后通过、`declared_failures:null`、`superseded:null`；旧 A/B/T1a evidence 0 diff |
| 外部动作 | 无 push/PR/merge；tracked clean（仅既有未跟踪 `.uid`/证据） |

## 二、统筹独立抽核

1. **Esc index 断言**：test-only；`confirm.get_index()==get_child_count()-1` 且高于 recovery/history/tutorial/dialog/layout/information；恢复卡高于 history/tutorial；产品 Esc 行为未改；`_open_confirm` `move_child` 仍在（`formal_main.gd:1302-1305`）；M1 去 `move_child` 只杀该组 2 条，断言确实锁住机制。**接受。**
2. **入口卡 skip 文案**：按钮“跳过（本次不再提示）”，结果精确“本次不再提示：引导本来就未开启，无需保存；下次启动若仍无教程记录会再提示…”；不保存、本会话收起、新 PID 再现；精确文本，未放宽。**接受（卡路径）。**
3. **NOT_WIRED**：TUT-03/04/05/06/08 行后缀、可用“从这里开始”tooltip、启动成功结果三处可见；TUT-01/02/07 不带；复看说明保留；T2 删除 `NOT_WIRED` 成员即可移除。**接受。**
4. **快捷键 T**：`_unhandled_key_input` 地图段、所有顶层模态之后；pressed/非 echo/KEY_T/IDLE/无修饰；打开面板并吞键；Esc/关闭回源；地图状态/世界不变；地图 Tab 环仍 5 个、不含教程按钮，ft07ui/ft08 0 failures。**接受为 T1b 限定键盘入口**，不宣称完整键盘可访问（T 可发现性 P3）。
5. **toast 延后**：`_completion_notice` 在教程面板/通知历史可见时不取队列；关闭后下一帧一次；K4f 真值/队列/历史未改；M4 杀 2 条。**接受（面板/历史）；信息页仍 P3。**
6. **入口卡 F01/legacy**：`fid=="F01"` 与 `not _tut_legacy`（本运行读到 legacy 即锁存）；新档 F01 显示、F02 隐藏、legacy 不显示、首 tick 转 v1 后仍不显示、新 PID 空教程显示（recorded）。**接受当前会话条件；legacy 转换后再现列 P2 已知限制。**

## 三、P2／P3

**P1：0。**

**P2（记录，不阻断本片限定）：**

1. **面板 `skip_all` 无记录成功路径文案**：`guided=true` 但 completed/skipped/seen_help 仍空时，面板“跳过全部引导”仍显示“已关闭引导（教程进度已保存…）”，没有“本次/下次会再提示”口径；下次启动卡会再现。需补文案/说明与“开始引导→面板跳过→新 PID 再现”用例；不改 schema/T1a 语义。可并入 H 或 T1c 小片。
2. **legacy 转 v1 后新 PID 再现**：旧档首个保存转 v1 空教程后，新 PID 无字段区分旧档/新档，卡会像新档出现；当前不改 schema 正确，需入口状态/迁移标记专门片决定，M2/玩家可见声明前收口。

**P3（记录，不阻断）：**

1. T 可发现性仅 tooltip（需鼠标）与入口卡正文（仅新档）；回归玩家无持久可见提示；H13/帮助/状态栏统一键表时补。
2. 信息页打开时 `_completion_notice` 仍未延后；K4f P3-6 同类，H/UX 收口。
3. `fid=="F01"` 测试是直接置 `fm.fid="F02"`，不是真实 F02 UI 路径（当前 formal_main 不切换 fid），属防御条件。
4. `_tut_legacy` 未在 takeover 重置；若 takeover 换档，可能沿用旧锁存，边缘。
5. 入口卡收起时地图重居中一次；非逐帧。
6. `tutorial_view`/`classify` 每次 `_refresh` 调用；有界未测性能。
7. ft07ui 检查数浮动（19,449 vs 19,634/19,554）；0 failures 为判据；ft03 UI 基线 2 失败未复跑。
8. 1920×1080@150 仍为离屏 SubViewport/窗口截图；物理 1920/Windows/native/DPI/性能/24h 未测。
9. `seen_help` 无正文仍是 H 片前置；TUT-06/08 完成谓词必须后于 H。
10. `tutorial_view` 的 `legacy` 额外字段仍沿 T1a P3。
11. 本终验为统筹复核＋PM 首验（DeepSeek）；未另起 Codex/第三方盲审（资源约束）；若按 FT-10 任务卡完整链，M2 前仍需独立复核。

## 四、接受范围

- **接受**：Esc index 防回归（test-only；产品 Esc 行为未变）；入口卡 skip 文案/结果（卡路径）；NOT_WIRED 三处动作点；快捷键 T 作为 T1b 限定键盘入口（不进焦点环，ft07ui/ft08 0）；`_completion_notice` 在教程面板/历史打开时延后；入口卡 F01 条件与本次运行 legacy 锁存；受保护 run 48 结果/36 job 26,248/0、t1b 219/0、t1bshot 30/0＋6 PNG、SHA 2,400/`6d6612f1…ff40`、98 process gate、HOME/默认/输入、旧 A/B/T1a 0 diff。
- **不接受为已完成/不关闭**：面板 skip_all 无记录文案（P2-1）、legacy 转换后新 PID 再现（P2-2）、T 可发现性、信息页 toast、F01 真实路径、takeover 锁存、性能/1920/物理；帮助/设置/TUT-03..06/08/12 档/首次玩家；V10-01/02/08 任何通过；FT-10/M2。

## 五、下一步

1. **H 片（下一主片）**：HelpUI/H01–H11/H14、锚解析器、`seen_help` 正文与显式提交；H12/H13 settings 锚待 S 或正文先行；**H 必须先于 TUT-06/08 谓词**。顺带收口 T1b-fix P2-1 面板 skip_all 文案与用例（不改 schema）。
2. **T2**：TUT-03..06/08 谓词/facts，随 FT-06 内容可达；移除 `NOT_WIRED`。
3. **S0 设置类型判定探针**（docs/探针）与 **S**（U2 后）；**12 档＋首次玩家**最后。
4. **P2-2 legacy 入口状态/迁移标记**：在 H/S 或专门小片决定；不改 schema 的当前行为可保留，但 M2 前需明确。
5. 用户决策 U1/U2/U3 仍待用户；不替用户定。
6. 不合并/push/关闭 FT-10/M2；用户当前 SHA 批准与合并流程仍必需。

本记录为统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
