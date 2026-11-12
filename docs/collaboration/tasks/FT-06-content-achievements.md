# FT-06 内容／科技／六场／成就：实施任务

状态：**in-progress（2026-10-22 03:05；K3a/K3a-P2/K4a/K4b/K4c/K4d/K4e/K4f 限定收口已终验；FT-10 G0 已确认，T1a-core 派工中；TUT-01/02 在 T1a，TUT-03..06/08 归 FT-10，FT-06 保留 Progress 容器/复核）**。执行者：Claude Opus 5.5（临时 OpenCode DeepSeek 备用）；一个主要执行者，共享 Commands/Session/formal_main 串行。依据：`decisions/2026-10-19-ft06-ft10-v021-adoption.md`、v0.2.1 `1caad9a5…2c57d`、FT-08 采用记录 `decisions/2026-10-19-ft08-v021-adoption.md`；用户 C＋固定价、2026-10-21 用户 A。实施准备参考：`research/2026-10-19-FT06-kickoff-checklist.md`（32,771B/SHA `bcef6af4…f2ee4`）；G0 门禁/盘点：`docs/verification/FT06-G0-inventory.md`（18,218B/SHA `9d553fd4…c438`，commit `1ed5768e`）；K3a 接入点裁定：`decisions/2026-10-21-ft06-k3a-progress-hook.md`；K3a 终验：`research/2026-10-21-FT06-k3a-coordinator-acceptance.md`（3,967B/SHA `6a88d2f4…e350`）；K3a-P2 终验：`research/2026-10-21-FT06-k3a-p2-coordinator-acceptance.md`（3,047B/SHA `c960eb21…18f0`）；K4a 终验：`research/2026-10-21-FT06-k4a-coordinator-acceptance.md`（3,324B/SHA `7e9cb0f9…f775`）；K4b 终验：`research/2026-10-21-FT06-k4b-coordinator-acceptance.md`（3,410B/SHA `37e89ed7…0454`，验收 run 已更正为 `141808Z-k4b-r1`）；K4c 终验：`research/2026-10-22-FT06-k4c-coordinator-acceptance.md`（3,259B/SHA `37758003…1a3f`）；K4d 终验：`research/2026-10-22-FT06-k4d-coordinator-acceptance.md`（3,258B/SHA `9d8ada4d…cf9c`）；K4e 终验：`research/2026-10-22-FT06-k4e-coordinator-acceptance.md`（3,027B/SHA `e9c9982e…b35e`）；K4f 终验：`research/2026-10-22-FT06-k4f-coordinator-acceptance.md`（7,874B/SHA `3b6f2274…9242`），接受正式通知 UI/完成呈现（含 TUT-07 completed_delta 与图纸桥 UI 串行门）；FT-10/全量覆盖后续。

## K4f 范围说明（2026-10-22 统筹4）

K4f 以 K4e 终验 §四的“正式通知 UI/完成呈现”为主，并合并 K4e PM 复核 P2 #1（图纸桥 pending/queued 时阻止 TUT-07 引导的应用确认）——PM 明确建议“先补 §5.2 串行门，再接 FT-10”，且该门与 TUT-07 完成呈现同属一条 UI 串行链；不据此扩大到 TUT-01..06/08、A07、FT-10 或 FT-04/05 全量。派工与验收边界见 `tasks/FT06-K4f-dispatch.md`。

## 并行 lane 状态（2026-10-22 02:14 PM 裁定）

FT-04/05 并行参考链迁移 `test/ft06-ft04-05-reference-migration` @ `3269b4db`：**迁移主体保留，但不接受为 FT-04/05 全绿，状态需返修**。PM 报告 `research/2026-10-22-FT06-ft0405-migration-review.md`（14,520B/SHA `cf127b27…5bfc`）：r1 15 failures（S1 3＋S2 3＋S3 9）＋22 NOT RUN 属实。裁定：S1（V05 round_index）需产品另立 `forecast_key` 排除进度容器；S2（V03 exact-byte）与 S3（V09 fixture hash）可做 test-only 语义迁移，但须保留独立 v1 默认/经济断言；22 NOT RUN 先跑 4 个非 HASH 代表、18 个 HASH 待 S3。定点修排在 K4f 交付后串行执行，不与产品写者共用工作树/引擎；S1 产品切片另立。不得写成 PASS/FT-04/05 完成。

### 2026-10-28 lane 收口统筹终验：accepted-limited

- `feature/ft0405-lane-closeout` @ `ba0d867c`（base `e66f5e66`；`5ae3b8b2` cherry-pick → `f62fd71d` r3 → `677747b7` r4 → `ba0d867c` P2 docs/tools）。未 push/PR/merge。
- 产品仅 `src/formal/model/operating_step.gd` 的 `forecast_key` 去 `fields[].ach`（+4/−1）；tests 4 个 `.gd`＋5 个 `.py` 工具；无 content/五 JSON/schema/save/UI 产品改动。
- r3 50 results（49 PASS＋v03load 8 failures STOP）；r4 7 job＋3 parse 全 PASS；`combined-final-summary.json` **56/56 tracked PASS**（46 carried＋10 fresh，missing/unexpected/overlap 空；r3 v03load FAIL 未携带）。V06 `ft05` 2,642/0；V03 v03load 100/0、v03demo 45/0、v03reject 172/0、v03reopen 19/0、s1v09afford 43/0、v09mafford 12/0、v09pump 10/0。
- protection `pass:true`，1631 受保护文件 0 改；旧证据 mtime 代理，全量 398k+ rehash 未跑（PM 补做已入库 r2/r3/r4 证据 git blob 重哈希 2,789/2,999/1,918 文件，0 mismatch/0 missing）。
- PM 首验/复验由 Claude Opus 代理（GPT-6/Terra 均 `usage_limit_reached`；`gpt-oss:20b` 试审无效）：首验 pass-with-limitations P1=0/P2=2，复验 P2 全关、无新 P1/P2；终验 **accepted-limited**，P3 已知项见终验报告。
- 接受范围只到本 lane 的 tracked 56/56；**不**声明 FT-04/05 单次完整 run 全绿，**不**关闭 FT-04/05/FT-06/M2，**不**代表 Windows/首次玩家/性能/UI 合并通过。用户 2026-10-29 已批准；lane 只做本地 fast-forward 到 `feature/ui-remainder-integration` @ `ba0d867c`，**未 push、未合 `main`**（main 仍 P0，本地栈含 P1–P4 open PR；直接合 main 会绕过 Windows 门禁）；范围决定 `decisions/2026-10-29-ft0405-lane-merge-scope.md`。
- 终验报告 `research/2026-10-27-FT06-FT04-05-lane-closeout-coordinator-acceptance.md`；PM `research/2026-10-27-FT06-FT04-05-lane-closeout-pm-review.md`、`...-pm-recheck.md`。

## 范围

- 22 设施真实功能/费用/占格四向/L0-L2；16 科技节点/五阶段；六场/17 扩建；6 本地成就（A01–A06）。
- F01/F02 自然主线深入（新档 2000C→参考 1020C→收入/科研/升级/维修/扩建→F02 付费启用/双场后台）；F03–F06 合法来源夹具基础可玩，不冒充自然全程。
- 复用已采用 FT-08 启用/单售/观测/别名接口；成就/教程持久子协议按 v0.2.1 §3–§4（候选内 Progress.advance_candidate、成功后通知、跨轮表、A03/A06 来源）；不造第二套经济/科技/存档系统。
- 固定价硬范围；不改五 JSON/schema/价格/经营规则；不新增 Steam 成就实接、跨场输电、道路/港口、月级容量。

## 依赖与顺序

1. FT-08 完成并通过适用验收（四页/观测/单售/信息投影）后再开始；FT-06 提供场地启用接口（已由 `0970de61` 增量实现基础，自测尚非 FT-06 验收；不得重造）。
2. 先盘点 FT-03/04/05/07 已有能力与证据，再补六场/22/16/17/6 成就缺口。
3. 实施顺序：自然 F01/F02→六场逐包/全22/16节点→6成就与保存/故障→对 FT-08/FT-10 输出与回归。
4. FT-10 依赖 FT-06 的真实解锁/成就/场次事件。
5. **教程谓词归属（2026-10-22 Q3 裁定）**：TUT-03..06/08 的完成谓词与 facts 写入点归 FT-10（I4 教程脚本），按片随教程实施；FT-06 保留 Progress 公共候选层（I2）的容器/校验/跨轮所有权与复核，不单独实施教程谓词、不另写第二套谓词。TUT-01/02 在 FT-10 T1a，TUT-07 维持 K4e/K4f 已收口不重做；每次 `progress.gd` 改动跑 FT-06 K3a/K4 系列回归。

## 验收

- V06-01..08、12档（与 FT-08 共同矩阵）、≥3 名首次玩家条件、原生/合成/Windows 分列。
- 证据：固定源/五JSON hash、影响面、自然路径与合法夹具来源、22×四向×L0-L2 实际适用分组、16节点、17扩建、6成就触发/持久/跨轮/失败重试、原始日志/截图/SHA、启动/默认档保护。
- 成就/教程持久协议、设置（FT-10）和观测（FT-08）的保存/故障/重试/跨PID必须实测；静态代入不记 PASS。
- 验收链：执行者交 review → PM 首验 → Codex 独立复核 → DeepSeek 复核 → 统筹终验；不自行关闭/合并/放行 M2。

## 禁止

- 不以测试加钱/解锁冒充自然路径；不把灰卡/图片/升级皮肤算独立建筑；不改冻结名单/价格/占格。
- 不抢 FT-08 公共接口或另建队列/观测/成就通知通道；不提前出部分 M2 包；不改旧证据。
