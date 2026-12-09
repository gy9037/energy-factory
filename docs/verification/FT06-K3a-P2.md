# FT-06 K3a-P2：K3a-R1 复核 P2 五项处理＋干净重跑

2026-10-21（Asia/Shanghai）。执行者：Claude（Claude Code，模型 `claude-opus-5-5`）；续跑自中断 WIP `a36cacfe`（前一会话 19:29 因 usage limit 中断）。**交 PM 验收→统筹终验；执行者不自我验收。**

标记：[已验证]＝本轮运行/读源核对；[推断]＝读源推理未独立运行；[未验证]＝未执行。

依据：`R/research/2026-10-21-FT06-k3a-r1-review.md` §六 P2 1–5、`R/research/2026-10-21-FT06-k3a-coordinator-acceptance.md`、`docs/verification/FT06-K3a-progress.md`、`docs/verification/FT06-K3a-R1-test-migration.md`、`a36cacfe` diff。R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`。

## 1. 身份

| 项 | 值 |
| --- | --- |
| 分支 | `feature/ft06-k3a-p2`（无 upstream；无 push/PR/merge） |
| 提交 | `a36cacfe`（WIP，保留不改）→ `5f29c034` fix(ft06) → `1fbaf71e` test(ft06) → 本 docs 提交 |
| 产品基线 | `c231d27f`；相对基线产品 diff **仅 3 文件** +33/−1：`src/formal/model/progress.gd` +19、`src/formal/save/codec.gd` +4、`src/formal/session/session.gd` +11/−1（`source-identity.json` `product_diff_allowed` 精确门） |
| 未改 | 经济/价格/五 JSON/content/保存周期/锁/pending/合同/旧证据 [已验证·git diff] |
| 新 run | `P/docs/verification/evidence/ft06/run-20261021T121154Z-k3a-p2r/`（snapshot `1fbaf71e`） |
| 预跑（未提交，不作证据） | `P/docs/verification/evidence/ft06/run-20261021T120949Z-k3a-p2/`（snapshot `5f29c034`）：parse×4 PASS，`ft06` 346/1 FAIL——新增 multi-frame 断言夹具未让 tick 作业跨帧（测试设计问题，非产品失败）；保留在磁盘，已停止，未跑其余 job |

## 2. P2 逐项

### P2 #4 `_batch_run` 每步 before —— 已修正＋补测 [已验证]

- WIP 在每次 while 迭代开头取 `step_before=_batch.duplicate(true)`。**缺陷 [已验证·读源]**：tick 作业可跨帧（`OperatingStep.advance` 在 probe/fast/forecast 阶段到 deadline 返回 `{}`），下一帧续跑时 `_job_kind=="batch"`，此时 `_batch` 已被 `begin()` 推进 `t`，WIP 会把**步中**状态当 before。
- 修正（`session.gd`）：新增成员 `_batch_before`，仅在 `begin()` 前（`_job_kind != "batch"`）快照；步结束交给 `_progress(before, _batch, tick)` 后清空；`start()`、`_fault()`、`_drop_job()`(batch) 均清空。K3a 的 `advance_candidate` 不读 before，故**本轮无行为差异**；为 K4 计数提供正确 before。
- 测试 `K3a-batch-before`：legacy 档＋过期且付不起修理费的发电机（进入 probe 阶段）、budget 0 → 作业跨帧；断言 `_batch_before.t == _batch.t − 1`（begin 前）、首步 before 为 legacy／后续为 v1、下一步 before 前移或清空、settle 后清空、落盘 v1。另 `K3a-batch-retry`（WIP 带入）：批保存失败→HALTED、pending v1、盘上仍 C0 legacy；retry 发布冻结 t、盘 v1。

### P2 #3 future 分类先于 `_bad_number_literal`/`_ints` —— 确认 [已验证]

- `codec.gd:82-85`：`Progress.future_raw(raw)` 在 schema/rules/content 身份之后、`_bad_number_literal` 与 `_ints` 之前；用 `Dec.json_int` 读原始 JSON 的 `v`（JSON 数为 float），achievements/tutorial/每场 ach 任一 `v>1` 即 future。原 `_ints` 后的 `Progress.classify` future 判定保留（双保险）。
- 测试（`case_p7`）：v2＋`t=MAX_JSON_INT+1` → future；`v=2.0`＋`t=1.5` → future；v1＋越界/小数 → 仍 invalid。均 ok。
- 边界 [推断]：`v` 本身为非整数（如 2.5）不算 future，走既有 invalid；与 schema 规则一致。

### P2 #2 `_c0` legacy 写回 —— 不属于“第一次真实业务候选”，无产品改动，留证 [已验证＋推断]

- 合同（outline v0.2.1 §3.1）：“读取／readonly 不改原字节……**第一次真实业务候选**或显式教程元数据候选统一转 v1”；G0 §140 列真实业务候选为 submit/layout_apply/tick/new_round。
- `_c0`（`session.gd` `func _c0`）只做恢复记账：`wall_consumed_ms += gap−credit`、写 `catchup` job、`next_job+1`，**无 tick、无业务 facts**，不对应任何业务操作种类 [已验证·读源]。紧随其后的第一个批 tick 步即真实候选，经 `_progress` 归一化 [已验证·测试]。
- 结论 [推断，交 PM 裁定]：C0 不是业务候选，legacy 原样写回符合“不改进度、不推断”；不新增 Progress fact 种类。
- 留证测试：`C0 keeps legacy containers verbatim`（achievements/tutorial/每场 ach 规范 JSON 与原 legacy 逐字节一致）、`C0 wrote a catch-up job`（t 不变、catchup 非空）、`C0 anchor generation stays legacy`。
- 若 PM 裁定 C0 属业务候选：需另开切片（新增 facts kind 或在 `_c0` 调 `_progress`）并补测，本轮未做。

### P2 #1 `ft08_pub_d`／`ft08_d1 g1` —— 已补跑 PASS [已验证]

- 按 FT-08 原驱动方式（`pub_d_run.py` r2/r3、`d1_run.py` r6）：窗口运行、`--job`＋独立 oracle。pub_d 全部 8 个批准 job：s0 113、s1 159、p0 61、p1 121、identity 53、readers 196、boundary 87、default 265，均 0 failures；d1 g1 373/0。
- pub_d oracle 读取已提交旧证据 `ft08/run-20261019T164020Z-d3a2-pub-r3/pubs-01/cases.json`（只读，SHA 记录于 `pub-d-oracle-generation.json`，`cases_tracked_unchanged:true`）。
- 计数与 2026-10-19 PUB-D 运行略有差异（如 s0 116→113、p0 64→61、p1 120→121）；该次运行在旧产品源上，未逐项对比原因 [未验证]。

### P2 #5 `ft08_life` 其余四 job —— 已补跑 PASS [已验证]

- readonly 70/0、bankrupt 83/0、recovery_halt 60/0、reload 87/0；连同 round_fail 131/0、round_ok 196/0，LIFE 6/6。
- 窗口运行（无 `--headless`，argv 记录 `windowed:true`），`caffeinate -d -u -t 1500`；**loadavg 13.40 → 31.80，非低负载**（`window-conditions.json` `low_load_target_met:false`）。**仅功能结果，不作性能／稳定性证据。**

## 3. 新 run 结果（`run-20261021T121154Z-k3a-p2r`）

| job | 结果 | checks／failures | 备注 |
| --- | --- | --- | --- |
| parse-ft06／parse-life／parse-pubd／parse-d1 | PASS (compile only) | — | |
| ft06 | PASS | 350／0 | r1b 329 → +21（P2 新断言） |
| ft03mb | PASS | 397／0 | 既有允许 stderr 行 |
| ft04s | PASS | 176／0 | |
| ft05s1s | PASS | 247／0 | |
| ft07m | PASS | 205／0 | |
| ft07s | PASS | 280／0 | |
| ft07st | PASS | 720／0 | |
| ft07ui | PASS | 19,599／0 | 见下注 |
| ft08en | PASS | 133／0 | |
| ft08sale | PASS | 319／0 | |
| m1 | PASS | 766／0 | |
| liferf／lifero／liferd／lifebk／liferh／liferl | PASS | 131／196／70／83／60／87，0 | 窗口 |
| pubd-s0…pubd-default（8） | PASS | 1,055／0 | 窗口 |
| d1g1 | PASS | 373／0 | 窗口 |
| **final** | **PASS** | 30 个结果精确集合＋精确状态 | `declared_failures:null`、`superseded:null` |

- 合计 26 个运行 job **25,247 项检查，0 failures** [已验证]。
- `ft07ui` 注：r1b 19,829 → 本次 19,599；差异全部在 `NAV-confirm-*` 的每键步检查条数（`NAV-confirm-sale-*` 2,624→2,439），该数随运行变化（FT-08 e02-c2b 回归为 2,649）；用例集合相同、0 failures。判定为运行时键步数波动，**非覆盖减少 [推断]**，未逐帧证明。
- 保护 [已验证]：sandbox HOME r/w 拒绝（`final-home-canary`）、输入不变、默认根元数据与基线一致、OS 监视路径一致、`final-process-gate` `games:[]`；watchdog 未触发；一引擎串行。
- `SHA256SUMS.json`：1,701 个普通文件（SHA `7c4d20fe…0600`）；符号链接 57（34 文件／17 目录／6 dangling）不列；排除 `source/`、`inputs/`、`.godot`、`__pycache__`、home canary、自身。
- 旧证据：`run-20261021T100318Z-k3a`、`run-20261021T104100Z-k3a-r1b` tracked 0 diff [已验证]。

## 4. 未验证／保留

- C0 是否属业务候选为执行者解释，待 PM 裁定（§2 P2#2）。
- `_batch_before` 只在 K3a 下无行为差异；K4 计数接入后的 before 语义需在 K4 再测。
- 窗口 job 高负载；性能、Windows、native、24h、完整 FT-04/05 未跑。
- `ft03m` 仍以 `ft03mb` 代（同 R1，P3）；`ft06-01-stdout` 仍打印继承标签 `FT07_SESSION`（P3）。
- A01–A06／K4、通知/TUT-07 未实现；FT-06 不关闭。
- pub_d 计数与 10-19 差异原因未逐项分析。

## 5. 交付

无 push／PR／merge；执行者不验收。交接：`P/docs/handoff/handoff-ft06-k3a-p2-20261021.md`。
