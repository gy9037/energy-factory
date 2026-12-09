# FT-06 K3a-P2 统筹终验（限定收口）

2026-10-21（Asia/Shanghai）。**结论：接受 K3a-P2 限定收口（`_batch_run` per-step before、future 分类提前、`_c0` 裁定、补跑 ft08_pub_d/d1 g1 与 LIFE 其余 job）。** 不关闭 FT-06；K4（A01–A06 计数/通知）未实现，FT-10、FT-08 全量、M2 未完成。

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支 / HEAD | `feature/ft06-k3a-p2` @ `925e25cf`（`a36cacfe`→`5f29c034`→`1fbaf71e`→`925e25cf`） |
| 产品基线 | `c231d27f`；相对仅 `progress.gd`/`codec.gd`/`session.gd` +33/−1 |
| K3a-P2 报告 | `docs/verification/FT06-K3a-P2.md` 8,589B/SHA `c648ab76…32ae5`；交接 SHA `1fb07288…1fc69` |
| PM 复核 | `research/2026-10-21-FT06-k3a-p2-review.md` 13,817B/SHA `d07b9a0b…e1d9` |
| 新证据 | `run-20261021T121154Z-k3a-p2r`：26 job **25,247/0**、final PASS |
| 旧证据 | K3a `run-…100318Z`、K3a-R1 `run-…104100Z` 未变；预跑 `run-20261021T120949Z-k3a-p2` 的 346/1（夹具未跨帧）留盘披露、未提交 |

## 二、统筹独立抽核

1. **Git/边界**：HEAD `925e25cf`；tracked clean；产品相对 `c231d27f` 仅 3 文件 +33/−1；未动经济/价格/五 JSON/保存周期/锁/pending/旧证据；无 PR/push/merge。
2. **P2 #4**：`_batch_run` 每步 `step_before` 快照，进度在该步自身 validate 前推进一次；多步 batch、失败/冻结/retry 由 ft06 新断言覆盖。
3. **P2 #3**：`codec.decode` 的 future 分类提前到 `_bad_number_literal`/`_ints` 之前；future v2 越界/浮点与 v1 同值 negative controls 通过。
4. **P2 #2**：`_c0` legacy 写回裁定与测试纳入报告；未放宽合同。
5. **P2 #1/#5**：ft08_pub_d/ft08_d1 g1、ft08_life readonly/bankrupt/recovery_halt/reload 已补跑；高负载窗口仅作功能结果，不作性能结论。
6. **证据/失败**：26 job 25,247/0、final PASS；预跑 346/1 保留并披露；旧 run/旧 FAIL 未覆盖；无 Godot/fs_usage/EF-P5-TEST 残留、无 active writer.lock。

## 三、接受范围与开放项

- **接受**：K3a-P2 的 5 项 P2 收口；限本批，不表示 FT-06 完成。
- **P3 保留（6 项）**：按 PM 报告 §P3；包括窗口高负载仅功能、预跑 346/1、ft03m allowlist 等；不阻塞 K4 第一片。
- **K4 前置**：A01–A06 计数/通知未实现；K4 第一片须专项断言“跨帧一步只计一次”，并复用已通过的 `_batch_run` before 语义。

## 四、下一步

1. 开 **K4a 第一片**：A01/A02（真实售电累计/双场标记）计数与 earned 状态，先不接 UI 通知；覆盖 999999→1000000、跨场不拼、退款/救助不计、新轮清零、暂停 0 tick、跨帧一步只计一次。
2. K4a 通过 PM→统筹后，再做 A03–A06 与通知/FT-10 接口；M2 仍须 FT-08 D4＋FT-06＋FT-10 完成。
3. 开放项保持：FT-10、FT-08 全量、M2、READ INCOMPLETE、IR-READ-01/P2、V021 整体、性能/Windows/native。

本记录为统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
