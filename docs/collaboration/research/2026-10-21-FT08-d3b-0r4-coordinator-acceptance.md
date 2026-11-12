# FT08-D3B-0R4 统筹终验

2026-10-21（Asia/Shanghai）。**结论：接受 D3b-0R4 的限定 PARTIAL；把 P2-D3B0-03 拆分为 P2-03-A“Session.frame/deadline 取点（限定范围）”与 P2-03-B“完整可绘帧覆盖”。P2-03-A 关闭，P2-03-B 保持 INCONCLUSIVE；P2-02 CPU、P2-04 堆峰保持 INCONCLUSIVE。** 本记录不表示 D3b 全量、D4、CPU/frame/heap/p95、Stage D、FT-08、FT-06/FT-10、M2 或 READ 通过。

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支 | `test/ft08-d3b-0r4-timer-recording` |
| HEAD / 父 | `39004eaedf99cc7a060ab1b4cc01ea88114ee971` / `5d0484245cf171fa9bc3810d0658b28e6bea9741`（0R3） |
| 产品锚 / feature | `e6bfa1bbeb31353561231d1ea056ce1b10a9876f`；feature 未移动 |
| 0R4 报告 | `docs/verification/FT08-Stage-D-D3b-0R4-timer-recording.md`，10,081B/SHA `4f3b4d6696912b7a27285a4eb3cb4021c861b52c1d43bfdb59daa6cd3265031e` |
| 0R4 交接 | `docs/handoff/handoff-ft08-d3b-0r4-20261020.md`，SHA `03130ffa9b6da84eaaf07c6414791943db85544f9f21a3bc79b47da16bf9b22b` |
| PM 首验 | `research/2026-10-21-FT08-d3b-0r4-review.md`，9,280B/SHA `f8fa85ece5abd19a11de8876108414f585956cda97f42d0350e6641a883de889` |
| 证据根 | `docs/verification/evidence/ft08/run-20261021T024430Z-d3b0r4/`；SHA256SUMS 91/91 |
| 产品边界 | 锚→HEAD 2,874 路径＝docs 2,832＋tests 42，产品/内容/资源/配置路径 0；tracked clean |
| 旧分支 | V021 `26000546`/`210ccc5e`、D3b-0 `f4392d2d`、0R `788631cd`、bytes `39682ad4`、C 补测 `5031b7de`、0R2 `451ef3b0`、0R3 `5d048424`、nav1000 `af07f8c9` 均未移动 |

## 二、统筹独立抽核

1. **Git/边界**：`git rev-parse HEAD`＝`39004eae…`，父＝`5d048424…`；`git diff --name-only e6bfa1bb HEAD` 共 2,874 路径，docs 2,832、tests 42、产品 0；`git status --short --untracked-files=no` 为空；feature 与 0R/0R2/0R3/bytes/C/nav1000/V021 分支 head 未移动。
2. **身份/证据**：0R4 报告、交接、PM 报告 SHA 与各自声明一致；证据根 `SHA256SUMS` 91/91 全过；原始 0R2/0R3 证据根未被覆盖。
3. **运行结果**：`rec/result.json`、`rec-r2/result.json` 各 **54 checks/0 failures**，`exit.json` 均 `exit=0`、`pid_ended=true`，无 SIG11；两份 `observer_final_gate` 均 `ok=true`、required 2/registered 2/archived 2、failures 为空。
4. **Timer 覆盖**：`timer-coverage.json` 记录 Session.frame 为 Main 调用点、每 lane 114/114；absolute deadline 为消费点、每 lane 6/6；每帧单一 deadline；`deadline-8000` 位于 [调用点入口, advance 入口]；trace 469 段、0 跨帧、0 嵌套违例；`_disconnect_all` 后回调全部断开。rec/rec-r2 的 Session.frame 退出越 deadline 分别 +6,377µs/+904µs，按 elapsed 照记，不作门禁/缺陷裁定。
5. **路径合法性**：原 observer 门未改，required mount 要求精确 `RecordingSession`（base `RealSession`），子类会被拒绝；本轮未开豁免、未替换 Session、未加产品 seam；0R3 的 test-only `_disconnect_all` 生命周期修复保留。
6. **旧失败/保护**：0R2 frame `42/0+SIG11 exit-6` 原件保留；0R3 `fixcov 47/1` 保留；0R4 未重新触发 SIG11。0R4 证据根与当前工作区无 active `writer.lock`；无 Godot/fs_usage/EF-P5-TEST 运行进程；未使用 sudo/root，未读默认档内容。
7. **独立性限制**：PM 首验由未参与执行的 Ollama `kimi-k2.7-code` 只读完成，本终验由统筹独立抽核；因额度优先，本子任务未另派第二个独立第三方复核，故不声称“第三方盲审”。PM 的 P2 拆项建议与执行者一致，统筹采纳其方向。

## 三、P2-03 拆项裁定

### P2-03-A（限定范围）——CLOSED

范围：在“原 observer 门不变、required 精确 RecordingSession、不替换 Session、不加产品 seam”的前提下，**Session.frame 调用点 interval**（114/114）与 **absolute deadline 消费点**（6/6）已取得；`deadline-8000` 位于调用点入口与 advance 入口之间；每帧单一 deadline，budget 前后均为 8000；负控（marker overflow/missing-exit/interval overflow）检出。

限制：这是 **Main 调用点**，不是 Session 方法内部入口；仅覆盖短 pilot；不覆盖 CPU/heap/p95/完整帧。该子项关闭不代表 P2-03 整体或性能门通过。

### P2-03-B（完整可绘帧）——保持 INCONCLUSIVE

仍缺：Session 方法内部入口/子段、未被消费的 deadline、boot 内手动 frame、start/retry/new_round 的 `_resume`、匿名/native 回调与 native GUI 分派、RenderingServer/引擎/资源工作线程、启动/初始化/reset、static balance、完整可绘帧总量。

### 其他开放项

- **P2-D3B0-02 CPU**：未尝试，保持 INCONCLUSIVE；0R4 的 `elapsed_us` 不当作 CPU。
- **P2-D3B0-04 堆峰**：未尝试，保持 INCONCLUSIVE。
- 本轮新增 P1/P2/P3＝**0/0/0**；未发现新增产品缺陷、未放宽门禁、未改写旧证据。
- 0R2 frame SIG11 FAIL 保留为历史；0R3 已将触发条件定位到测试 runner 的 RenderingServer frame_pre/post_draw lambda 生命周期；0R4 沿用 test-only 断开并未再触发。不据此判产品缺陷。

## 四、边界与未做

D3b 全量、D4、1000 导航性能、完整 FT04、Stage D、FT-08、FT-06/FT-10、M2、READ INCOMPLETE、IR-READ-01/P2、Windows/native/真人、真实 OS 故障均未通过或未做。未改产品/测试/旧证据/五 JSON/公共 DTO/保存，无 PR/push/merge/发布。

## 五、下一步

1. **停止 frame/CPU/heap 校准投入**（与当前额度优先级一致）；P2-03-B、P2-02、P2-04 保留 INCONCLUSIVE。
2. 后续只按额度在**可独立判定的功能/结构证据**内选择任务；D3b 全量、D4、FT-04 等需另立任务与验收，不以本轮短 pilot 替代。
3. 若 Codex/Claude/Ollama 额度耗尽，按政策落盘 PARTIAL/交接暂停，恢复后继续；不降判据、不改证据。

本记录为统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
