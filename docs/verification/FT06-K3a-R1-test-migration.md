# FT-06 K3a-R1：旧测试期望迁移＋干净重跑（交 PM 复核）

日期：2026-10-21（Asia/Shanghai）。临时执行者：DeepSeek V4.1 Flash 1017（OpenCode，session `ses_ea1fca4aaffeS1tw4CQr5EYFhi`），接替 Claude 429 冷却。依据：PM 首验 `R/research/2026-10-21-FT06-k3a-review.md` §三/§八、`docs/verification/FT06-K3a-progress.md`、G0 `1ed5768e`、合同 v0.2.1 §3.1/§4（70,758B／`1caad9a5…2c57d`）。**本文件只交 PM 复核，不自我验收，不关闭 K3a／FT-06，不进入 K4。** 未改 `src/`、合同、五 JSON、旧证据；无 PR／push／merge。

标记：[已验证]＝本轮实际运行／读取；[推断]＝读源推理未运行。

## 1. 身份与边界

| 项 | 值 |
| --- | --- |
| 分支 | `feature/ft06-k3a-progress-schema` |
| 产品基线 | `c231d27f5b78230c3fe4a2348b83034d9a0723e8`（与旧 K3a 相同） |
| test 提交 | `9c6c81f05c3c891cd41e8b9e15ee135b8da95f19`，`test(ft06): migrate old expectations to progress v1` |
| 测试 diff | 6 文件，+28/−11：`ft07_model_runner.gd`、`ft07_session_runner.gd`、`m1_runner.gd`、`ft07_ui_runner.gd`、`ft08_life_runner.gd`、`ft08_life_oracle.py` |
| 新 run | `docs/verification/evidence/ft06/run-20261021T104100Z-k3a-r1b/` |
| 固定源快照 | `9c6c81f0`；`source-identity.json` 记录产品基线 `c231d27f`，`git diff c231d27f 9c6c81f0 -- src/formal assets/formal content project.godot export_presets.cfg formal_main.tscn` 为空 |
| 旧 run | `run-20261021T100318Z-k3a` 原样保留；tracked 部分 `git diff d6fd635f` 为空，`SHA256SUMS.json` 仍为 `e0fc485e…ab2298` |
| 外部动作 | 无 PR／push／merge；无 Windows／native／云 |

## 2. 16 项断言＋1 处 oracle 文档迁移

全部保留原意；未放宽合同断言。逐项对应：

| # | 位置 | 旧假设 | 迁移 | 证据 |
| --- | --- | --- | --- | --- |
| 1 | `ft07_model_runner.gd:1169-1173` | 手写 `a03_pending=true` 无 `a03_t`，identity apply 后仍期望 `[true,true]` | 构造时补 `a03_t = wp["t"]`；期望与断言文本不变 | `ft07m` 205/0，`constructed a03_pending already true…` ok |
| 2 | `ft07_session_runner.gd:1122` | 真实移动后 `achievements == {}` | 期望 `Progress.default_achievements()` → `{v:1,earned:[]}`；“A03 pending、未授成就”不变 | `ft07s` 280/0 |
| 3 | `ft07_session_runner.gd:1144-1145` | 新轮后 per-field 计数与 achievements “as they were” | 期望 `Progress.default_field_ach(r0+1)`＋v1 achievements 默认；断言“本轮计数清空、无 award” | `ft07s` 280/0，`new round clears this round's field counters…` ok |
| 4 | `ft07_session_runner.gd:1182-1183` | 旋转后 `achievements == {}` | 期望 v1 achievements 默认；“A03 pending、无 award”不变 | `ft07s` 280/0 |
| 5–14 | `m1_runner.gd:187-188`（5×2 轮） | 夹具 `achievements={"A01":true}`、`tutorial={"intro":true}`，属未知非空；整 tutorial 跨轮不变 | 夹具改为合法 v1 非空历史：`earned=["A01"]`、`completed=["TUT-01"]`、`skipped=["TUT-02"]`、`seen_help=["H01"]`、`guided=true`、`resume_id="TUT-03"`，facts 取自 `default_tutorial`；`round keeps achievements` 保持精确比较；`round keeps tutorial` 拆为 `v/completed/skipped/seen_help/guided/resume_id` 六项＋`facts == default_facts(field_order, 新轮)` | `m1` 766/0；两轮各 6 项 history＋1 项 facts reset 全 ok |
| 15 | `ft07_ui_runner.gd:1774` | `achievements.is_empty()` | 精确比较 `{v:1,earned:[]}` | `ft07ui` 19,829/0，S8 “the move applied…no achievement awarded” ok |
| 16 | `ft08_life_runner.gd:346` | 新轮把整 `tutorial` 当 preserved | 保留 `researched/achievements/next_device_id/layout_txn_log`；`tutorial` 拆为历史六字段比较＋`facts == LifeProgress.default_facts(field_order, 新轮)` | `liferf` 131/0、`lifero` 196/0；四个 round 场景全 ok |
| — | `ft08_life_oracle.py:19` | `kept` 含整 `tutorial` | `kept` 移除 `tutorial`；新增 `tutorial_history` 六字段与 `tutorial_facts: reset to default_facts(...)`；oracle 生成成功 | `life-oracle-generation.json` exit 0 |

`m1` 检查数 754→766：`round keeps tutorial` 每轮由 1 项拆为 7 项（六字段＋facts），两轮 +12；不是放宽或减少覆盖。

## 3. 软绿收口

- 新 run **没有** `declared.json`；驱动无 `DECLARED` 表。`finish_result` 要求引擎 exit 0 且 `result.json.failures == 0`、`checks > 0`；job 结果均写 `declared_failures: null`。
- `final` 改为**精确结果集合＋精确状态**：parse 必须 `PASS (compile only)`，job 必须 `PASS`；不使用 `startswith("PASS")`，不接受 superseded FAIL。`final-integrity.json` 记录 `declared_failures: null`、`superseded: null`。
- 未跑 `ft03m`（旧 K3a 中已知 stderr FAIL＋supersede）；以同一 runner 的 `ft03mb` 替代，继续允许自 M1 起既有的故意坏 JSON stderr 行（`ALLOWED_STDERR`，397/0）。该允许行在结果 JSON 中显式记录，不作为失败计数豁免。
- 首次 `final` 尝试因门禁把 parse 的 `PASS (compile only)` 误要求为 `PASS` 而 FAIL；产物保留为 `final-v1-*.json`（`final-v1-integrity.json` `pass=false`）。修正为精确状态映射后重跑 `final` PASS。**job 结果未变，失败仅为驱动门禁 bug。**

## 4. 干净重跑结果

全部 `--headless`（除 LIFE 两项）、sandbox HOME 拒读写、默认根仅元数据、一引擎串行、900s watchdog（均未触发）；`final` 输入不变、默认根与基线一致、OS 监视路径一致、HOME canary r/w 拒绝、无残留进程。

| job | 结果 | checks／failures | wall s | 说明 |
| --- | --- | --- | --- | --- |
| parse-ft06 | PASS (compile only) | — | — | ft06 runner |
| parse-life | PASS (compile only) | — | — | ft08_life runner |
| **ft06** | **PASS** | **329／0** | 2.317 | 与旧 run 相同 |
| **ft07m** | **PASS** | **205／0** | 1.884 | 旧 205／1 declared → 0 |
| **ft07s** | **PASS** | **280／0** | 2.936 | 旧 280／3 declared → 0 |
| **m1** | **PASS** | **766／0** | 10.572 | 旧 754／10 declared → 0 |
| **ft07ui** | **PASS** | **19,829／0** | 103.852 | 旧 K3a 未跑 |
| **liferf** (`round_fail`) | **PASS** | **131／0** | 11.160 | 窗口；旧 K3a 未跑 |
| **lifero** (`round_ok`) | **PASS** | **196／0** | 3.821 | 窗口；旧 K3a 未跑 |
| ft03mb | PASS | 397／0 | 15.925 | 既有允许 stderr 行 |
| ft04s | PASS | 176／0 | 72.155 | 回归 |
| ft05s1s | PASS | 247／0 | 19.653 | 回归 |
| ft07st | PASS | 720／0 | 4.182 | 回归 |
| ft08en | PASS | 133／0 | 1.249 | 回归 |
| ft08sale | PASS | 319／0 | 1.883 | 回归 |
| **final** | **PASS** | 15 个结果，0 failures | — | 精确集合＋精确状态 |

合计运行断言 **23,728** 项，**0 failures**。旧 K3a 的 14 项 declared 全部消失；`ft07ui` 与 `ft08_life` 两项读源可判定失败也已实际跑绿。

## 5. 证据与保护

- 证据根：`P/docs/verification/evidence/ft06/run-20261021T104100Z-k3a-r1b/`。
- `SHA256SUMS.json`：1,320 个文件记录，逐一复算 SHA/bytes 全部匹配。排除 `source/`、`inputs/`、`.godot`、`__pycache__`、`run-…-home-canary` 与本文件自身；57 个符号链接中 34 个指向普通文件并按目标内容记录，17 个指向目录，6 个 dangling，均未列入。
- `fixed-input.json`：`snapshot_commit=9c6c81f0`、`product_baseline=c231d27f`、guard `9c969b4d…`、engine `c7cccbf8…`；`candidate-overlays.json` 无 overlay。
- 旧 run tracked 部分零改动；旧 `SHA256SUMS.json` 哈希不变。新 run 之外的 `docs/verification/evidence` 无 tracked 改动。
- LIFE 窗口：两项均无 `--headless`（见 argv）；运行前用 `caffeinate -d -u -t 900` 保持显示唤醒；gate 时无 Godot 残留进程。**但 1 分钟 loadavg 为 16.62／19.71，未达到“低负载”目标**（`next-server`、`fseventsd` 活跃）。两项仍分别 11.16s／3.821s 完成、0 failures、无 watchdog；只能作为**功能**结果，不作性能判定。见 `window-conditions.json`。

## 6. 失败／过程记录

1. **预跑 parse 失败（未进 job）**：首个新 run `run-20261021T103839Z-k3a-r1` 的 `parse-ft06` 报 `The member "Progress" already exists in parent class ft07_session_runner.gd`——父类新增 `const Progress` 与继承者 `ft06_progress_runner` 同名。未启动任何引擎 job。修正为 `ProgressS8` 后，测试提交 amend 为 `9c6c81f0`，另建 `run-…-r1b`。原目录保留在本地但未提交，不作为验收证据。
2. **首次 final FAIL（驱动门禁）**：见 §3；保留 `final-v1-*`，修正后 PASS。
3. **窗口负载未达低负载**：见 §5；不把本轮窗口结果写成性能或稳定性证据。
4. 未发生 watchdog、SCRIPT ERROR 停跑、默认根/HOME canary/输入完整性失败。

## 7. 未验与仍开放项

- K3a 仍不关闭 FT-06：A01–A06 计数、earned/通知 delta、A06 来源、TUT-07 链未实现（K4）。
- 尺寸阈值拒绝分支未独立触发；P8 只是代表样本，不是全局最大。
- 性能、Windows、native、完整 FT-04/FT-05、`ft08_pub_d`、`ft08_d1 g1` 未跑；本文件不声称全回归。
- `ft08_life` 仅跑 `round_fail`／`round_ok`；`readonly`／`bankrupt`／`recovery_halt`／`reload` 未跑。
- PM 首验 P2 的 `_c0` legacy 写回解释、future 分类顺序、K4 `_batch_run before` 语义仍开放；本轮未改产品源。
- 未做 PR／merge／发布；等 PM 复核测试 diff＋新结果＋旧证据未改，再由统筹终验决定 K3a 限定收口。

## 8. 结论

test-only 迁移完成：16 项断言与 1 处 oracle 文档均已对应修改，原意保留；同一产品源 `c231d27f` 上的新 run 全部 scoped runner 0 failures，`final` 精确门 0 failures、无 declared／superseded。**交 PM 复核，不自我验收。**
