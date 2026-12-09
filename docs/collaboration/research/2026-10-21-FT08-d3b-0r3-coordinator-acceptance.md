# FT08-D3B-0R3 frame SIG11：统筹终验记录

2026-10-21（Asia/Shanghai）。**结论：接受 D3b-0R3 的限定 PARTIAL/REVIEW；P1/P2/P3＝0/0/0（本轮新增）；P2-D3B0-03 STILL INCONCLUSIVE；frame SIG11 已定位到测试端 RenderingServer 帧信号 lambda 生命周期，test-only 断开候选 6/6 短 pilot exit0。** 本记录不代表 D3b 全量、D4、CPU/heap/完整帧性能、Stage D、FT-08 或 M2 通过。

## 身份与独立性

- 统筹：OpenCode2 @ Orca，`term_586fd8d2-358f-433d-8dc3-d829191f42cb`。
- Claude Opus 5.5 执行；Ollama Codex（`ollama-cloud/kimi-k2.7-code`）做 PM 首验；两者均未参与彼此任务。本终验不是第三方盲审。
- 执行者交 PARTIAL/REVIEW、未自我验收；未改产品/旧证据。

## 固定输入

| 文件 | bytes | SHA256 |
| --- | ---: | --- |
| 0R3 报告 | 8,534 | `3c3847513fa46c28e62c24a47bda0813779e57f80c9667939fad9dd4a639a51d` |
| 0R3 交接 | 2,114 | `b8e5aca499faaf29706ccec05323f392bef6fa04da9490e5674c254acfe631d1` |
| Ollama PM 首验 | 10,932 | `c4c0a892e59e9635875b61117607b0973e63131b2fcaf3bc773201b316ba754f` |

- 分支 `test/ft08-d3b-0r3-frame-lifecycle`，HEAD `5d048424`（父 `af07f8c9`）；产品锚 `e6bfa1bb`。
- 证据根 `run-20261021T021312Z-d3b0r3`；558 项 SHA；history fixcov 47/1 与 repro SIG11 保留。

## 本会话独立抽核

1. **边界**：锚→HEAD 2,775 路径全 docs/tests，产品路径 0；0R2/nav1000/V021/READ 分支未移动；tracked clean；产品/五 JSON/DTO/保存/旧 tests/driver 零 diff。
2. **SIG11 定位**：无 wrapper 基线 46/0 exit0；原 0R repro 42/0 SIG11 exit-6；单 `frame_pre_draw`、单 `frame_post_draw`、render/full 均 SIG11；仅 `process_frame`、仅 `Session.changed`、仅 negctl 均 exit0。触发条件为测试 runner 把 GDScript lambda 连接到 `RenderingServer.frame_pre_draw`/`frame_post_draw` 且退出前未断开。
3. **修复候选**：test-only `_disconnect_all` 在 unmount 前断开 process/pre/post/changed 并禁用 Trace；renderfix/fix/fixint 各 2 次、history fix 1 次均 exit0；原 repro 仍 SIG11、旧 FAIL 未改绿；未改产品/断言/observer 门。
4. **覆盖**：Shell 33 方法、Main input、changed marker、projection 嵌套、process/pre/post marker、overflow/missing-exit 负控均有短 pilot；同帧归属 0 跨帧、并集=独占；**Session.frame/absolute deadline 仍未覆盖**（`fixcov` 47/1 exit1，observer 门拒绝非原 Session）；匿名/native 回调、startup/reset 等未覆盖。
5. **P2**：P2-03 仍 INCONCLUSIVE；P2-02 CPU、P2-04 堆峰未尝试，保持 INCONCLUSIVE；本轮新增 P1/P2/P3=0/0/0 准确。
6. **保护**：guard/HOME/canary/默认根 metadata/互斥/watchdog/锁清理通过；无 sudo/root/fs_usage；无 PR/push/merge；旧证据未改。

## 裁定与下一步

1. **接受 0R3 限定 PARTIAL**；SIG11 触发条件已定位，test-only 断开候选有效；**不把 SIG11 写成产品缺陷**。
2. **不批准 observer 门豁免**（Ollama PM 建议）：保留原门禁安全口径；Session.frame/absolute deadline 继续 INCONCLUSIVE。
3. **下一步 0R4（Claude，test-only）**：尝试在既有批准的 RecordingSession/observer timed mount 路径中接入 Timer wrapper，覆盖 Session.frame entry/exit 与 absolute deadline；不改产品/不放宽门；仍不可行则 P2-03 保留 INCONCLUSIVE。
4. 后续任何连接 `frame_pre_draw/post_draw` 的 frame runner 都必须使用 `_disconnect_all` 模式；不因 0R3 短 pilot 宣布完整帧/CPU/heap 通过。
5. 仍开放：P2-02/03/04、D3b 全量/D4、1000 导航性能、完整 FT04、V021 整体、READ INCOMPLETE/IR-READ-01/P2、Stage D、FT-08、FT-06/FT-10、M2、Windows/native/真人。

本记录为 0R3 统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
