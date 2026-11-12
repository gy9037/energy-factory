# FT-06 K4d：成就通知 delta＋A04–A06 保存失败专项

2026-10-22（Asia/Shanghai）。执行者：Claude（Claude Code，模型 `claude-opus-5-5`）。**交 PM 验收→统筹终验；执行者不自我验收。** 不接 TUT-07／FT-10；不关闭 FT-06。

标记：[已验证]＝本轮运行/读源核对；[推断]＝读源推理未独立运行；[未验证]＝未执行；**NOT DONE**＝明确未做、交 PM 裁定。

依据：合同 `R/research/2026-10-19-FT06-FT10-outline-v0.2.1.md` §3.2（“普通内存 tick 尚未检查点”“成功保存／通知”“失败／retry／重开进程”三行）、§3.3、§4；G0 `docs/verification/FT06-G0-inventory.md` 第 98、127、128 行（通知尚缺；`_published` 处比较已存 earned；formal_main 只读 Session 队列、不新增消费者）；K4c 统筹终验 `R/research/2026-10-22-FT06-k4c-coordinator-acceptance.md`（含 K4b run 更正）、PM 复核 `R/research/2026-10-21-FT06-k4c-review.md`。R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`。

## 1. 身份

| 项 | 值 |
| --- | --- |
| 分支 | `feature/ft06-k4d-notify-delta`，起点 `e11cb411`；无 upstream／push／PR／merge |
| 提交 | `f44416b8` feat(ft06) delta＋notice；`d9ffa790` test(ft06) K4d runner；docs 提交 |
| 产品 diff（相对 `e11cb411`） | 3 文件，纯新增：`src/formal/session/session.gd` +23、`src/formal/model/progress.gd` +17、`src/formal/formal_main.gd` +19；相对 `c231d27f` 现为 progress/codec/session/**formal_main** 四文件 |
| 未改 | 经济/价格/五 JSON/世界字段/DTO 键/保存周期/锁/pending/合同/旧证据；既有测试 0 改动 [已验证·git diff] |
| 验收 run | `P/docs/verification/evidence/ft06/run-20261021T161110Z-k4d/`（snapshot `d9ffa790`）：38 结果 final PASS |
| 过程披露 | 首次 `prepare` 被驱动的产品 diff 白名单拒绝（`formal_main.gd` 不在 K3a-P2 白名单）——门禁按设计生效，未启动引擎、未生成快照；在同一 run 的驱动中显式把 `src/formal/formal_main.gd` 加入白名单（注释说明）后重新 prepare |

## 2. 实现 [已验证·读源＋测试]

### Delta 核心（Session，内存）

- `progress.gd:331 earned_of(w)`：世界 earned 副本（legacy/缺失→`[]`）；`:339 earned_delta(saved, now)`：`now − saved`，按 A01..A06 顺序。
- `session.gd:83` `_saved_earned`（最近一次可信已存世界的 earned）与 `_achievements`（待取队列）；`start()` 清空；加载已存档时 `:193 _saved_earned = earned_of(world)`（只读已存集合，不重放）。
- `_published`（`:639`，**只在 commit 成功后**被调用：命令/布局/在线保存点/恢复批/新轮/retry/退出保存/新档）：`earned_delta(_saved_earned, 已发布世界 earned)` 去重并入队列，再按 A01..A06 排序；`_saved_earned` 更新为已发布集合。
- `:995 take_achievements()`：取走并清空队列。
- 因此：未存内存 earned 不入队；保存失败（memory 不变、pending 冻结）不入队；失败 retry 不入队；成功 retry 一次入队冻结候选的 delta；重开/新进程不重放；新轮保留 earned 不入队；队列唯一、有界（≤6）、稳定排序。
- 不新增世界顶层字段、存档键或公共 DTO 键；不改保存周期/锁/pending。

### 最小呈现（formal_main，沿既有唯一消费者）

- `formal_main.gd:160/167 _achievement_notice`：在 `_process` 既有 `take_recoveries` 循环之后调用（同一消费者、不新增节点或第二消费者）。仅当 Session 为 ready/bankrupt/readonly 且确认框、布局弹框、对话框、恢复结果卡均未打开时才取队列（不抢交易/故障/结果卡；恢复期间延后）；在既有 notice 行显示 `成就已达成并保存：A01、A03`；同帧有恢复通知时以“；”拼接。
- **NOT DONE（交 PM 裁）**：成就**名称**未显示——名称只在 FT-01 §7 合同文本中，不在五个内容 JSON 里；为不在 UI 硬编码内容文案，本片只显示 ID。历史面板、独立 toast 样式、可访问性/截图亦未做。

## 3. 测试（`tests/formal/ft06_k4d_runner.gd`，59 项）

| case | 要点 | 结果 |
| --- | --- | --- |
| K4d-delta-unit | 空；无新增；乱序输入按 A01..A06；legacy→`[]`；`earned_of` 为副本 | PASS |
| K4d-delta-session | 打开无；内存 A01 未存→无；保存后 `["A01"]` 一次；取后空；后续两次保存空；无新增的命令保存空；重开不重放；新轮保留 earned、不入队 | PASS |
| K4d-delta-untaken | 多次保存未取：A01 只一次 | PASS |
| K4d-delta-untaken-order | 先存 A04、后存 A03（布局移动→售电）未取：队列 `["A03","A04"]` | PASS |
| K4d-delta-order | 一次保存同时持久 A01–A05（F02 链、research 优先、A03 pending、299/59）：按序各一次 | PASS |
| K4d-delta-recovery | 3700 s 恢复多批提交：已存集合 delta 一次（含 A01；该时长也真实达到 A04 300），之后空 | PASS |
| K4d-fault-A04-A05 | 保存点写故障：冻结含 A04/A05 与 300/60，盘仍 297/57；故障时无通知；5 次失败 retry pending 不变、无通知；成功 retry 发布冻结进度（streak 未重算）且 delta 一次按序；下次保存无 | PASS |
| K4d-fault-A06 | 手动修理命令保存故障：拒绝、HALTED、内存无 repair/行；冻结候选含 manual 行；retry 后盘上一行。修完产电步（repaired 保存点）写故障：冻结 A06 earned＋删行，盘仍有行无 A06；冻结时无通知；retry 发布冻结、A06 通知一次、之后无 | PASS |
| K4d-ui-notice | 真实 `FormalMain`（SubViewport、固定时钟）：内存 A01 未存时 notice 无“成就”；保存后 notice 含 `成就已达成并保存：A01`；队列已被唯一消费者取空；之后再保存不重复 | PASS |

**负控（变异，`/tmp` 预跑，非提交证据）**：保存后不更新 `_saved_earned` → 4 failures；加载不设已存基线 → 1；`earned_delta` 不按 ID 排序 → 1；跨保存队列不排序 → 1（新增 untaken-order 用例后捕获；首轮未覆盖，已补）；在线未存 tick 即入队 → 4。**例外**：去掉队列去重 → 0 failures——`_saved_earned` 单调增长，delta 本身不会重复，去重为冗余防御，变异等价 [已验证·读源]。

## 4. 新 run 结果（`run-20261021T161110Z-k4d`）

| job | 结果 | checks／failures |
| --- | --- | --- |
| parse ×8（ft06/k4a/k4b/k4c/k4d/life/pubd/d1） | PASS (compile only) | — |
| **k4d** | PASS | **59／0** |
| k4c／k4b／k4a／ft06 | PASS | 92／97／80／351，0 |
| ft03mb／ft04s／ft05s1s | PASS | 397／176／247，0 |
| ft07m／ft07s／ft07st／ft07ui | PASS | 205／280／720／19,819，0 |
| ft08en／ft08sale／m1 | PASS | 133／319／766，0 |
| LIFE ×6（窗口，真实 Main 场景含新 notice 消费） | PASS | 131／196／70／83／60／87，0 |
| pub_d ×8（窗口） | PASS | 1,087／0 |
| d1 g1（窗口） | PASS | 373／0 |
| **final** | **PASS** | 38 结果精确集合＋精确状态；`declared_failures:null`、`superseded:null` |

- 合计 30 个运行 job **25,828 项、0 failures** [已验证]。
- 保护 [已验证]：sandbox HOME r/w 拒绝、输入不变、默认根与基线一致、OS 监视路径一致、`games:[]`；watchdog 未触发；一引擎串行。
- 窗口：loadavg 14.01 → 26.23，**非低负载，仅功能**。pub_d/ft07ui 计数仍有运行时重复次数波动，0 failures，不作覆盖等价证明。
- `SHA256SUMS.json`：1,970 文件（`5e91beca…`）；符号链接 57 不列。旧证据各 run tracked 0 diff。

## 5. 设计取舍（交 PM 复核）

1. **基线＝最近一次可信已存 earned**（加载时取盘上值，之后每次成功 commit 更新），符合 §3.2“对比上次可信已保存进度集合”。
2. **队列跨保存累积、全体按 ID 排序**（未取时多次保存合并成一条有序通知），而非按时间先后。
3. **呈现时机**：只在 ready/bankrupt/readonly 且无弹框时取；HALTED/RECOVERING 期间保留在队列，恢复后再显示。
4. **只显示 ID**（NOT DONE：名称）；notice 行会被后续操作消息覆盖，不是持久 toast/历史面板。
5. `takeover()` 重新 `start()` 会清空未取队列（已存 earned 不丢；只可能少一次提示）[推断，未专项测试]。

## 6. 未验证／保留

- NOT DONE：成就名称、独立 toast/历史面板、截图/可访问性、恢复结果卡关闭后延后显示的 UI 专项。
- TUT-07、FT-10、A07 未做；FT-06 不关闭。
- K4c P3：A06 真实 upgrade 保行、F02–F06 真实路径、自然新档仍未跑。
- FT-04/05 其余 runner（并行 lane）未处理。
- 性能/Windows/native/24h 未跑；窗口 job 高负载。

## 7. 交付

无 push／PR／merge；执行者不验收。交接：`P/docs/handoff/handoff-ft06-k4d-notify-delta-20261022.md`。
