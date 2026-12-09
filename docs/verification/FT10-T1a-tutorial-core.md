# FT-10 T1a：教程 query/submit＋R1–R4＋TUT-01/02（执行报告，交 review）

日期：2026-10-22（Asia/Shanghai；UTC 2026-10-21 19:04 起）。执行者：Claude Opus 5.5（`claude-opus-5-5`），Claude Code session `18c539a2-396a-4895-8d66-431f551a0067`。派工：`R/tasks/FT10-T1a-dispatch.md`（5,884B／SHA `22187ed6…e470`）。**状态：review。不自我验收；不宣称 FT-10／M2／任何 V10 项通过。** T1a 无面板/入口，结论仅为**模型/Session 级**；玩家可见部分留 T1b（P1 声明门）。

标记：**[已验证]**＝本轮命令/运行实际得到；**[推断]**＝读源推理未单独运行；**[待验证]**＝须后续实测。R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`。行号指 `0da75086`。

## 1. 身份

| 项 | 值 |
| --- | --- |
| 起点 | `docs/ft10-kickoff` @ `4710e451`（产品源同 `33074937`） |
| 分支 | `feature/ft10-t1a-tutorial-core`（`git switch -c … 4710e451`）[已验证] |
| 提交 | `74ff4b5f` feat core → `e72c978a` test core → `376c5391` feat TUT → `0da75086` test TUT（＋K4f 测试迁移）→ 本 docs 提交 |
| 产品 diff（相对 `4710e451`） | 3 文件：`model/progress.gd` +108/−8、`session/session.gd` +79/−2、`ui/reasons.gd` +14/−0；无新增 src 文件；`content/`、五 JSON、`project.godot`、schema、经济/价格均 0 diff [已验证 `git diff --stat`] |
| 测试 diff | 新 `tests/formal/ft10_t1a_runner.gd`（852 行，41,021B／`751b390d…1b3a`）；`ft06_k4f_runner.gd` +8/−7，7 处期望迁移（§5） |
| 证据 run | `docs/verification/evidence/ft10/run-20261021T192938Z-t1a`（snapshot `0da75086`） |
| 外部动作 | 无 push／PR／merge；本地提交 |

## 2. 范围

- **T1a-core（必交，已做）**：`Session.tutorial_view()`；`Session.submit("tutorial",[action,subject])` 四动作；R1–R4；reasons；状态门/排队/冻结 retry；NO_CHANGE/ALREADY_COMPLETE 不保存不入队；元数据隔离。
- **T1a-TUT（增量，已做）**：TUT-01（`_count_sales` 同真值点）、TUT-02（`_a06_tick` 同 ID 产电点，manual|auto，Q2）；只经 K4f `completed_delta`→`take_completions`→toast/历史。
- **未做（按派工）**：教程面板/复看/入口（T1b）、帮助正文/HelpUI/锚解析器、Esc 栈式化、设置、TUT-03..06/08、12 档、首次玩家、性能/Windows/native/24h。

## 3. 实现

**Progress（`src/formal/model/progress.gd`）**

- `TUT_ACTIONS`（:42）；`advance_candidate` 新 kind `"tutorial"`（:140-148）：只调用 `tutorial_action` 改 `world.tutorial` 五个元数据字段，**在公共尾部之前 return**——不跑 `_a06_clean`、不跑 `_tut07`（点教程按钮不会补完成 TUT-07，P2 #8）。
- `tutorial_copy(w)`（:483）：legacy `{}`→v1 默认（§3.1“显式教程元数据候选统一转 v1”），非 v1 标记→`{}`，不修复。
- `tutorial_action(t,action,subject)`（:497）：§5.1 动作效果表；返回 `[]`＝有变更，否则原因：`TUTORIAL_BAD_ACTION`（未知动作、非字符串、skip_all 带 subject）、`UNKNOWN_TUTORIAL`、`UNKNOWN_HELP`、`TUTORIAL_ALREADY_COMPLETE`（resume 已完成）、`TUTORIAL_NO_CHANGE`。幂等矩阵按 PM P2 #2 定死：skip_step(completed)＝NO_CHANGE（不撤历史、不并入 skipped）、skip_step(skipped)＝NO_CHANGE、resume_step(当前 resume)＝NO_CHANGE、seen_help(已有)＝NO_CHANGE、skip_all(已关)＝NO_CHANGE。`skip_all` 只改 guided/resume_id。
- `recommended(t)`（:540）：R2 guided=false→null；R3 resume_id→其本身；R4 固定 TUT-01→08 取首个不在 completed∪skipped 者，无则 null。R1 由调用方（Session）判。
- `_complete(w,id,delta)`（:306）：TUT 序、一次、清同名 resume_id；`_tut07` 改为共用它（行为不变，K4e/K4f 回归绿）。
- TUT-01（:209）：`_count_sales` 中 `connected && income_uC>0` 之后立即 `_complete("TUT-01")`，任意场、不等 A01 的 1C。TUT-02（:389）：`_a06_tick` 中 await_output 行同 ID `out>0` 时与 A06 同点 `_complete("TUT-02")`；行只由 manual normal repair 与 auto_repairs 开（aid/thermal 不开，cancel/删机由 `_a06_clean` 清），A06 已 earned 仍跟踪。

**Session（`src/formal/session/session.gd`）**

- `submit`（:274）在状态门之后、队列判定之前把 `"tutorial"` 交 `_tutorial`。
- `_tutorial(a)`（:329）：**先**在已发布世界的私有教程副本上跑 `tutorial_action`，用户错误/无变更原样 `{ok:false,reasons}` 返回——保持 ready、不保存、不入队、不 `_fault`（P1 #1）。真实变更：tick 作业中经现有 `_enqueue`（kind `"tutorial"`，执行时从头重校验）；否则 `world.duplicate`→`_progress(kind tutorial)`→`World.validate`→`_save`；失败走现有 HALTED/`pending`/`retry()`。不调用 `observations.capture_command`（`_obs_pending` 为空，`accept({})` 直接返回）。
- `_run_queued`（:565）把 `"tutorial"` 与 `"submit"` 同路执行；`_qres` 的 `kind:"tutorial"` 使排队结果可区分（P2 #1）；离开 ready 时沿 `_to` 统一拒绝。
- `tutorial_view()`（:363）：深拷贝 `{ok,reasons,v,completed,saved_completed,skipped,seen_help,guided,resume_id,recommended,storage_state,legacy}`；只读 `world`（不读 `pending`）；R1：无可信世界→`NO_TRUSTED_WORLD`，`classify` 为 future/invalid→`PROGRESS_FUTURE`/`PROGRESS_INVALID`，全字段 null。`storage_state`：无可信世界或 HALTED 无冻结→`unavailable`；HALTED 有冻结→`pending`；`readonly`；内存领先检查点（`t≠ckpt_t`）→`unsaved`；否则 `saved`。legacy 读作 v1 默认＋`legacy:true`，不写盘。

**Reasons（`src/formal/ui/reasons.gd:126-139`）**：五个教程码＋`PROGRESS_FUTURE`/`PROGRESS_INVALID` 中文；未知码仍走既有兜底 `"%s %s"`。

## 4. 测试（`tests/formal/ft10_t1a_runner.gd`，267 checks）

| 组 | 覆盖 |
| --- | --- |
| VIEW | 未 start 的 Session：NO_TRUSTED_WORLD、全 null、unavailable、动作被状态拒；future 存档→blocked、view 不可用、原件保留；新档 v1 默认/R2 null/saved；深拷贝（改返回值不影响内存）；20 次查询 0 写盘；1 个未存 tick→unsaved；第二窗口 readonly 可读、动作 READ_ONLY；内存 future→PROGRESS_FUTURE、非法 resume_id/乱序 completed→PROGRESS_INVALID 且不修复、不显示非法 ID；legacy 读作默认、不写盘、内存仍 legacy |
| RULE | V10-02 例：completed 01/02、guided→R4 03；resume_step(04)→04；skip_step(04 当前)→清 resume、guided 保持、→03；resume 已跳过项移出 skipped；skip 非当前不改 resume；skip_all→null 且三集合保留；显式 resume_step 重开；R4 跳过 completed∪skipped（独立 oracle）直至 TUT-08、全无→null；新 PID 一致；新轮保留五项且新 PID 一致；TUT-07 真实链完成 resume→清、guided 保持、R4 下一项，保存重开一致 |
| ERR | 19 条矩阵（未知/非字符串/null 动作、0/1/3 参数、skip_all 带 subject、未知/非字符串/小写/H 号步骤、未知/步骤号/null 帮助、completed/skipped 的 skip、completed 的 resume=ALREADY_COMPLETE、当前 resume、已读帮助、已关 skip_all）；每条断言 ok=false＋精确码、无 queued、`state=="ready"`、内存 payload/seq_hw/世界文件不变、队列不增、无 toast、无命令结果；tick 作业运行中再跑一遍矩阵且作业结束后无排队项 |
| ACT/ISO | 内存领先 3 个未存 tick 时写元数据：一次提交（memory=disk），未存 tick 随之落盘；每次真实写：world 去掉 seq/tutorial 后**逐键相等**，另显式比对 t、锚 `wall_consumed_ms`、币、RP、各场 `field_rev`、devices、fields、同配置 Layout qk、`forecast_key`、`observations.publication_id`、`cash_events()`；无教程完成被抛出；skip_all 保留 completed/skipped/seen_help/**facts**；seen_help 固定 H 序；新 PID 一致 |
| LEGACY | legacy 档 skip_all＝NO_CHANGE 不写、仍 legacy；首个真实动作一次保存为 v1（achievements/ach 默认），经济部分逐键不变 |
| TAIL | `advance_candidate("tutorial")`：只改元数据，含可完成 TUT-07 的 dual 状态与陈旧 a06 行时**不**完成 TUT-07、**不**清行；对照 command 候选二者都发生；未校验动作→ok=false（Session 不会送达） |
| QUEUE | 作业中两次 resume_step(02)→QUEUED（递增 id，非成功），内存/磁盘不变；作业后按序各执行一次，第二条重校验为 NO_CHANGE、仅一次写；作业中 skip_step 被恢复触发拒绝→结果 kind tutorial、RECOVERING、未执行 |
| FAULT | 写故障→SAVE_FAILED/HALTED；未 retry 崩溃→新 PID 只见上次可信状态；冻结时 view=pending、推荐与选择为旧值、候选含新值但不外泄；HALTED 下动作（含用户错误）均 HALTED 拒、不入队；10 次失败 retry 状态不切换、冻结 payload 不变、无新提交代（只有 store 既有 `.pending` 残留，不加载）；成功 retry 一次切换；无完成通知；新 PID 一致 |
| TUT01 | 单元：未接通/无售电不完成；5 uC 售电即完成（A01 未达）、清 resume、guided 保持、一次；F02 售电亦可；已跳过仍可完成（完成优先）。真实：bootstrap 序首 tick 内存完成、未存不通知、storage unsaved；保存后经 K4f 一次、再存不重复、新 PID 历史有且不重放、新轮保留；**反向建序**逐台建造、链未齐前从不完成、齐后首售完成并一次通知；卖掉 U1（退款）后无售电不完成；救助 tick（未售电）不完成；离线批提交后 ready 一次；保存点写故障冻结含 TUT-01、磁盘无、无通知、5 次失败 retry 无通知、成功 retry 一次 |
| TUT02 | 单元：manual 行；修完无出力/他 ID 出力不完成；同 ID 出力完成并清 resume；A06 已 earned 仍完成且无 A06 delta；auto 行完成（Q2）；thermal 不开行、修完出力不完成；救助清行不完成；删机清行不完成。真实：手动修→同 ID 产电完成、保存一次通知；修中关发电→修完无出力不完成；取消不完成；自动维护完成（Q2）；救助修完产电不完成（A06 亦无）；A06 已 earned 档完成并通知、A06 不再通知 |
| TUTUI | 真实 FormalMain（1280×720@100 SubViewport，headless）：TUT-01 仅内存时 toast 空；保存后 toast 含“TUT-01 首次供电”（K4f 名称表）；后续保存不重复加 |

## 5. K4f 测试迁移（test-only）

`tests/formal/ft06_k4f_runner.gd` 7 个断言 [已验证 预跑 7 failures→迁移后 137/0]：K4f 的 dual 夹具首 tick 即真实售电，TUT-01 现按合同在同一首售点完成，并随第一次提交（S 桥记录或保存点）保存；原期望把“教程完成集合”写死为仅 `["TUT-07"]`。迁移只把精确期望列表改为 `["TUT-01","TUT-07"]`（或首条 `["TUT-01"]`），断言仍是精确相等、未放宽；“TUT-07 未存不通知/保存后一次/失败不通知/重开不重放”语义原样保留。属于 T1a 行为变化的直接后果，交 PM 判断是否接受（同 K4f 对 K4d 的迁移先例）。

## 6. 负控（变异，`/tmp` 预跑 headless t1a，非提交证据）

| 变异 | failures |
| --- | --- |
| M1 用户错误进 `_fault` | 43（state→halted，后续 HALTED） |
| M2 元数据隔离泄漏（tutorial kind 改 `field_rev`） | 42（isolation 键差 `fields`、`forecast_key` 变） |
| M3 skip_all 清 skipped | 6 |
| M4 R4 不跳过 skipped（顺序错） | 6 |
| M5 未存 tick 也抛教程完成（toast） | 3（含真实 FormalMain toast） |
| M6 tutorial kind 落入公共尾部（`_tut07`/`_a06_clean`） | 1（TAIL 组专测） |
| M7 view 读冻结 pending | 2 |
| M8 TUT-01 不要求 connected | 4 |
| M9 skip_step(completed) 照常保存 | 4 |
| M10 TUT-02 修完即完成（不等同 ID 出力） | 4 |
| M11 先入队再判用户错误 | 23 |
| M12 教程写调用 `capture_command` | 20（`publication_id`/`cash_events` 变） |

无等价变异。M1 另触发 SCRIPT ERROR（halted 后的后续调用），仍判为被杀。

## 7. 证据（`run-20261021T192938Z-t1a`）[已验证]

- 驱动：`drivers/ft10_run.py`（31,505B／`b8e8659c…1db7`）＝K4f `ft06_run.py` 复制，**仅**新增 `t1a` job、`parse-t1a`、`P2_DELTA` 加 `src/formal/ui/reasons.gd`（相对 `c231d27f` 的累计产品差集，`prepare` 断言精确相等）、canary 文案；guard `launch_guard.py` SHA `9c969b4d…9330` 未变。
- `final`：**PASS**；45 个结果精确集合与精确状态（11 个 parse＝`PASS (compile only)`，34 个 job＝`PASS`）；`declared_failures:null`、`superseded:null`；输入不变、默认根 metadata 与 OS 监视路径与基线一致、HOME canary 前后通过（`final-integrity.json` 3,597B／`fba73559…32a5`）。
- 34 个运行 job 合计 **26,103 checks／0 failures**；`t1a` **267/0**（`t1a-01/result.json` 38,156B／`b7589432…a44e`）；k4f 137/0、k4e 118/0、ft06 351/0、ft04s 176/0、ft05s1s 247/0、ft07s 280/0、ft07ui 19,549/0、m1 766/0、LIFE×6、pubd×8、d1g1 373/0、k4fshot 23/0。ft03mb 的既有 JSON stderr 行按白名单允许（与 K4f 同）。
- 一引擎串行：92 个 process-gate 均 `games:[]`；每 job watchdog 未触发。窗口 loadavg 13.22→27.08（`window-conditions.json`），非低负载，**仅功能结论**。
- `SHA256SUMS.json`：2,292 文件／`4df9cf65…5681`（排除 `source/`、`inputs/`、`.godot`、`__pycache__`、canary 目录、符号链接，同 K4f）。
- 旧证据：`git diff --quiet HEAD -- docs/verification/evidence` 为真（tracked 0 diff）。

## 8. 未验证／推断／限制

- **V10 声明门**：未写 V10-01/02/04 通过。V10-02 的“玩家可见/复看不重启 guided”、V10-01 的“费用/坐标/选中 ID 准确、教学可跳不锁建造”的 UI 部分均待 T1b；本报告只证明模型/Session 行为。`seen_help` 仅为模型写入点，无 HelpUI/正文，不算 V10-08。
- `storage_state=unsaved` 以“内存领先检查点（`t≠ckpt_t`）”判定，不单独比较教程字段 [推断：命令即时保存，只有在线 tick 会让内存领先]。
- **TUT-01“仅库存不完成”的口径** [推断，P2 待 PM 确认]：实现与 A01 完全同源（`connected && income_uC>0`）。若某步本场四网段齐全且收入来自储能放电售电，该步计为“本场售电>0”而完成；“仅库存”在本实现中解释为“仅充电/库存变化而无售电收入”，此情形不完成（单元“connected, no sale”）。若 PM 要求排除储能放电售电，需改谓词并与 A01 分源。
- bootstrap F01 首 tick 即达 1C，故“TUT-01 不等 A01”只在单元级（5 uC）证明，真实路径记 note。
- `seen_help` 使 TUT-06/08 完成的“清同名 resume”分支不在本片（TUT-06/08 谓词未做）。
- legacy 档首个真实教程动作会按 §3.1 把 achievements／每场 ach 一并转 v1，因此该次提交 `fields[i].ach`（进而 `forecast_key`）会变；v1 档上隔离逐键成立。属合同规定的一次性迁移，非泄漏。
- 未测：`QUEUE_FULL` 下的教程动作（复用通用 `_enqueue` 上限）；takeover 后教程状态（沿 K4f P3-4）；跨独立进程并发写；物理 1920/Windows/native/DPI；性能/24h。
- 负控在 `/tmp` 副本预跑，非提交证据；预跑同用 `HOME=/tmp/t1a-home`、`--verification-dir` 于 scratch。

## 9. P1／P2／P3（自查，供复核参考）

- **P1：无已知。** 三道 P1 门（用户错误不进 `_fault`、元数据隔离、声明门）均有断言与对应负控（M1/M2/M11/M12；§8 声明）。
- **P2**：① TUT-01 储能放电售电口径（§8）；② K4f 测试期望迁移需 PM 接受（§5）；③ `formal_main._command_results` 对 kind `tutorial` 仍显示通用“已执行／未执行”文案（可区分但无专用文案，留 T1b）；④ `NO_TRUSTED_WORLD` 中文仍是布局交易口吻，教程视图复用时措辞欠准（T1b 呈现时再定）。
- **P3**：① `tutorial_view` 每次调用 `classify` 全量校验进度（有界，未测性能）；② R1 future/invalid 只能在内存注入测试（可信世界不可能持有），已注明；③ 报告行号以 `0da75086` 为准。

## 10. 下一步

PM 复核（独立读源＋证据）→统筹终验；之后 T1b（面板/入口/复看＋Esc 栈式化，独立提交）。本片不关闭 FT-10/M2。
