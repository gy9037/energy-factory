# FT-06 K3a 统筹终验（限定收口）

2026-10-21（Asia/Shanghai）。**结论：接受 K3a 限定收口（Progress v1 容器、严格校验、legacy normalize、test-only 迁移与干净重跑）。** 不关闭 FT-06；A01–A06 计数/成就/通知、K4、FT-10、FT-08 全量、M2 均未完成。PM 首验与 K3a-R1 复核均已完成。

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支 / HEAD | `feature/ft06-k3a-progress-schema` @ `4d66039a`（自 `1ed5768e`） |
| 产品源 | `c231d27f`（source）；产品锚 `e6bfa1bb`；产品 src 相对 `c231d27f` 零 diff |
| 测试提交 | `9c6c81f0`，仅 6 个 test 文件 +28/−11（ft07_model/session/ui、m1、ft08_life runner、oracle） |
| K3a 报告 | `docs/verification/FT06-K3a-progress.md` 10,164B/SHA `a079a393…74d4` |
| K3a-R1 报告 | `docs/verification/FT06-K3a-R1-test-migration.md` 9,804B/SHA `a571a19d…f073` |
| K3a PM 首验 | `research/2026-10-21-FT06-k3a-review.md` 21,239B/SHA `204481ea…f00d` |
| K3a-R1 PM 复核 | `research/2026-10-21-FT06-k3a-r1-review.md` 13,437B/SHA `0cb77848…1d022` |
| 新证据 | `docs/verification/evidence/ft06/run-20261021T104100Z-k3a-r1b`；13 job 23,728/0；SHA256SUMS 1,320/1,320 |
| 旧证据 | `run-20261021T100318Z-k3a` SHA `e0fc485e…ab2298` 未变；旧 FAIL 保留 |

## 二、统筹独立抽核

1. **Git/边界**：HEAD `4d66039a`；`9c6c81f0` 父 `d6fd635f`，仅 test 文件；`git diff c231d27f..4d66039a -- src content` 空；tracked clean；无 PR/push/merge。
2. **迁移**：PM 首验裁定的 16 项旧断言＋oracle 文档已迁移；保留原意、未放宽合同；ft07m 205/0、ft07s 280/0、m1 766/0、ft07ui 19,829/0、liferf 131/0、lifero 196/0。
3. **干净重跑**：13 job 全 0 failures、合计 23,728；`final` PASS 为精确结果集合＋精确状态，`declared_failures:null`、`superseded:null`；`final-v1` 首次 FAIL 保留（驱动门禁 bug，job 未变）。
4. **证据**：新 run SHA 1,320/1,320；旧 run 未覆盖；57 个符号链接（34 文件/17 目录/6 dangling）已披露；final canary/input/process gate 通过，无 Godot/fs_usage/EF-P5-TEST 残留、无 active writer.lock。
5. **LIFE 限制**：ft08_life 两项为窗口模式，loadavg 16.62/19.71（low_load_target_met=false），仅作功能结果，不作性能结论。
6. **产品边界**：仅新增/修改 K3a 声明的 src 与 test；五 JSON、经济数据、价格、保存周期/锁/pending 语义、旧证据未改；K3a 未实现 A01–A06/K4。

## 三、接受范围与开放项

**接受**：K3a 的 Progress v1 容器、严格 validate/classify/normalize、legacy/future/invalid 处理、Q1/Q2 接入点、test-only 迁移与干净回归。范围仅限 K3a；不表示 FT-06 完成。

**P2（转开放项，K4 前处理）**：
1. ft08_pub_d / ft08_d1 g1 未跑。
2. `_c0` legacy 写回是否属于“第一次真实业务候选”仍需确认。
3. future 分类仍位于 `_bad_number_literal`/`_ints` 之后。
4. K4 前需修正 `_batch_run` 的 per-step before 语义。
5. ft08_life 仅 2/6 job，其余 readonly/bankrupt/recovery_halt/reload 未跑。

**P3 保留**：ft03m 以 ft03mb＋既有 allowlist 替代；final-v1 FAIL；窗口高负载仅功能结果；ft06 stdout 标签仍为 FT07_SESSION；阈值分支未独立触发、P8 非全局最大、性能/Windows/native 未跑。

## 四、下一步

1. 先做 **K3a-P2 收口**（bounded）：优先 #4 `_batch_run` per-step before 语义、#3 future 分类顺序、#2 `_c0` legacy 确认/最小修；再补跑 #1 ft08_pub_d/ft08_d1 g1、#5 LIFE 其余 job。若某项需合同/产品设计变更，停止交 PM。
2. P2 收口后再定 K4（A01–A06 计数/earned/通知）第一片；不直接声称 FT-06/M2 完成。
3. 保持开放：FT-10、FT-08 全量、M2、READ INCOMPLETE、IR-READ-01/P2、V021 整体、性能/Windows/native。

本记录为统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
