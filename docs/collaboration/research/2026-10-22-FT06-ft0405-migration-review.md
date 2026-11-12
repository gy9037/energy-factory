# FT-04/05 并行参考链迁移：PM 独立裁定

2026-10-22（Asia/Shanghai）。**结论：接受“参考链迁移”这一 test-only 主体，但不接受该 lane 作为 FT-04/05 全绿收口；状态＝需返修。** 迁移确实消除了 20 项参考链差异，产品 src 相对 `a2d0c681` 为 0；但运行仍有 **15 failures** 和 **22 NOT RUN**，且 S1／S2／S3 三类不能由本 test-only lane 自行“改绿”。S1 应产品改动另立；S2／S3 可做 test-only 迁移但属语义变更，须 PM/合同明确批准；22 项应在 S3 定向修复后分批补跑，不能直接宣布全量通过。

标记：[已验证]＝本轮读取 Git／文件／证据核对；[推断]＝读源推理未运行。

路径别名：R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`。

## 一、身份与独立抽核

| 项 | 声明 | 本轮核对 | 判定 |
| --- | --- | --- | --- |
| 分支／HEAD | `test/ft06-ft04-05-reference-migration` @ `3269b4db` | `git log`：`3269b4db` 父 `23f0a29c`，起点 `a2d0c681`；无 upstream | [已验证] |
| 提交 | `23f0a29c` test(ft05) 三条参考链步前 progress；`3269b4db` docs/evidence | `git show --stat` 一致；产品源码 0 diff | [已验证] |
| 产品 diff | 相对 `a2d0c681` 0 | `git diff --stat a2d0c681..3269b4db -- src/formal assets/formal content project.godot export_presets.cfg formal_main.tscn` 为空 | [已验证] |
| test diff | `ft05_runner.gd` +9、`ft05_v03_runner.gd` +10、`ft05_v09_runner.gd` +7；只新增 | 无删除/放宽断言；比较函数 `econ()`／`game()` 未改 | [已验证] |
| 报告 | 12,670B／SHA `b7fc32cc…` | 12,670B／`b7fc32cc7456b0ef050994fc20b84e948baa676c55dd70dcc14961fcfa3dbcc5` | [已验证] |
| 交接 | 2,715B／SHA `995a2b9b…` | 2,715B／`995a2b9b9672009ab4e96ac4f1b6376076a49ac7cad262b7aec2bc92db485fa1` | [已验证] |
| 迁移后 run | `run-20261021T144623Z-ft0405m-r1`（snapshot `23f0a29c`） | 33 结果，24 个运行 job **41,265 项／15 failures**，final FAIL | [已验证] |
| 迁移前 run | `run-20261021T143709Z-ft0405m-pre`（snapshot `a2d0c681`） | 11 job **34,962 项／28 failures**，final FAIL | [已验证] |
| NOT RUN | 22 项 | `final-integrity.not_run` 逐项列出 22 项 | [已验证] |
| 证据 | r1 1,086 文件；pre 689 文件 | `SHA256SUMS.json` 结构为 `files` 计数＋`sha256` 映射；范围排除 `source/`、SHA 自身 | [已验证] |
| 旧证据 | 0 diff | `git diff a2d0c681..3269b4db -- docs/verification/evidence` 除本 lane 两个 run 外 0 行 | [已验证] |
| 保护 | canary/input/default/OS/process gate | r1 final-home-canary pass、input unchanged、defaults identical、`games:[]`；无 declared／superseded | [已验证] |

## 二、15 failures 与 22 NOT RUN（独立重数）

### 15 failures

| 类别 | job | failures | 明细 |
| --- | --- | --- | --- |
| S1 | ft05 | 1 | `V05 ignored round_index +1 legal` |
| S1 | s1v05 | 1 | 同名 |
| S1 | s2v05 | 1 | 同名 |
| S2 | v03load | 2 | `V03 resume job 2: FT05 commit reproduces the M1 world-5 byte for byte`；`memory equals the archived world-5 payload` |
| S2 | v03reopen | 1 | `previous load process had no failures`（v03load 级联） |
| S3 | s1v09dense／s1v09solar | 1＋1 | `V09 fixture hash == profile world_hash` |
| S3 | s2v09dense／s2v09solar | 1＋1 | 同名 |
| S3 | v09mdense／v09msolar | 1＋1 | `fixture hash == profile world_hash` |
| S3 | v09reala | 1 | 同名 |
| S3 | v09realdense30／v09realdense60 | 1＋1 | 同名 |

合计 **S1 3＋S2 3＋S3 9＝15** [已验证]。`ft04m/ft04s/ft05s1s/s1ui/s1discard/s2guards/v03reject/v03demo/v09mafford/s1v09afford` 等 PASS；`ft04s 176/0`、`ft05s1s 247/0` 已在 r1 补跑 PASS（pre 因 wrapper parse 映射缺失 NOT RUN，属驱动 bug，r1 已修复）。

### 22 NOT RUN

`final-integrity.not_run` 共 22 项：`s1v09` a/blate/bmid/c/d/dusk/replica（7）；`s2v09` a/afford/blate/bmid/c/d/dusk/replica（8）；`v09m` a/blate/bmid/c/d/dusk/replica（7）。其中 18 个为 HASH 表 fixture（a/blate/bmid/c/d/replica 各 6），预计命中同一 S3 hash 失败；4 个非 HASH（s1v09 dusk、s2v09 afford、s2v09 dusk、v09m dusk）不等同于 S3，可先作代表补跑 [推断]。

### 迁移前后

- pre 28 failures 中，**20 项参考链差异**（V07 7、V03 model 9、V09 model 2×2）在 r1 消失；r1 15 项全部是 S1/S2/S3 非参考链问题，**没有新增失败类型** [已验证·两 run 对照]。
- r1 `v09realdense60` checks 7 与 pre 8 的差异来自真实墙钟 pump 报告条数波动，不是失败 [推断·读源]。
- r1 `final` 无 declared／superseded；FAIL 仅因 15 failures＋22 not_run；不能按 PASS 收口。

## 三、S1／S2／S3 逐类裁定

### S1 `V05 ignored round_index +1 legal`（3 项）

**位置／原因**：`ft05_runner.gd:1637` 变异只把顶层 `round_index += 1`；K3a 后 `fields[].ach.round_index` 与 `tutorial.facts.layout_flow[].round_index` 必须等于 `world.round_index`，所以该世界 `PROGRESS_INVALID`。要让世界合法，必须同时改每场 `ach.round_index`（及 flow 的 round_index）；但 `operating_step.gd:172 forecast_key` 把整个 `w["fields"]`（含 `ach`）放进 key，于是变异从“ignored（同 key）”变成“causal”，原 V05 断言意图改变。

**裁定：产品改动另立（test-only lane 不做）。**

- 建议另开一个**产品切片**：让 `forecast_key` 排除进度容器（至少排除 `fields[].ach`；可保留 fields 的经济列），并在该切片内补缓存键回归。依据：进度容器不影响经济预测；当前把它放进 key 只会造成进度变化时的无谓 miss，正确性上不是必需 [推断，但读源支持]。
- 产品切片通过后，本 lane 再做 **test-only 合法化**：`round_index +1` 时同步更新每场 `ach.round_index`／flow round_index，断言仍为“same key/hit/same decision”；这才是保留原 V05 意图的最小迁移。
- **风险**：改 `forecast_key` 是产品缓存语义变更，需独立回归；在本 lane 直接合法化只会把“ignored”改成“causal”，属于改变断言意图，不可静默。若 PM 不批准产品改动，则只能**登记已知**并把 V05 排除出全绿口径；不能声称 V05 通过。
- 该 3 项不阻断本 lane 的“迁移主体”价值，但阻断 FT-04/05 全绿收口。

### S2 `V03 resume job 2 byte-for-byte vs M1 world-5`（2＋1 级联）

**位置／原因**：`ft05_v03_runner.gd:207-209` 断言 FT05 恢复 M1 job 2 的 world-5 与 M1 归档 **字节相同**；K3a/K4a 后真实批内 tick 经 `_progress` 规范化 v1 并计 A01，提交 `world-5` 为 `3cb014ec…`，不再等于 M1 `b9e08479…`。这是合同 §3.2 的产品行为，不是参考链问题。

**裁定：test-only 迁移（语义变更，须 PM/合同明确批准）；不选产品改动，不默认登记。**

- 新增断言建议：
  1. **经济字节**：去掉 `achievements`／`tutorial`／每场 `ach` 后，`Codec.payload_text` 与 M1 world-5 的经济 payload 完全一致（保留 t/币/RP/研究/设备/场地/日志等全部经济列）。
  2. **进度规范化**：`Progress.classify == "v1"`、`World.validate == []`；按合同/真实恢复事件断言进度（至少 A01 及对应 `sale_uC`/`ach` 的预期），不再要求整 world 字节等于 M1。
  3. `v03reopen` 的 `previous load process had no failures` 由 v03load 归零后自然恢复；无需单独改语义。
- **风险**：退役“FT05 字节级重放 M1”的证明；这是 FT-06 进度协议带来的**合同语义变化**，不是测试放宽。必须把新期望写清楚（经济字节＋v1 进度），并由 PM/统筹批准；若无法独立定义进度期望，只能**登记已知**，V03 不得计入全绿。
- 不建议产品层让恢复 tick 不计进度；那会违反 K3a/K4a，不可取。

### S3 `fixture hash == profile world_hash`（9 项，且 22 NOT RUN 预计同因）

**位置／原因**：`HASH` 常量来自 `run-20261016T060545Z-profile`，fixture 由 `World.new_world` 构建；K3a `c231d27f` 起 `World.new_world` 加入 progress 容器（achievements/tutorial/ach），原始 world hash 不再等于旧 profile hash。

**裁定：test-only 迁移（改比较口径，不重定旧锚点）；不选重定 baseline，不选产品回退。**

- 新增 `profile_hash(w)`：去掉 `achievements`／`tutorial`／`fields[].ach` 后，对剩余世界做 hash；保留旧 `HASH` 常量与 profile 证据锚点。
- 另加独立断言：fixture 的 progress 是合法 v1 默认（`Progress.classify=="v1"`／`World.validate==[]`，或与 `Progress.default_world_parts` 对应）；避免“去进度 hash”掩盖进度默认值错误。
- **风险**：profile hash 不再覆盖进度容器；用独立默认检查补足；旧锚点仍可对照，优于重定 baseline（后者会让旧 profile 证据失去可比性）。若 PM 要求 raw-world hash，才另立重定锚点切片；不能在本 lane 静默改常量。
- S3 修复前，9 个已观察失败不会消失；22 个 NOT RUN 中 18 个 HASH 表 fixture 预计同样失败，故必须先修 S3 再补跑；4 个非 HASH 可先跑。

## 四、22 NOT RUN 建议

**总建议：先定点修 S3（以及 S2/S1 的对应前置），后分批补跑；HASH 表 fixture 没有一项建议“现在补跑”，非 HASH 的 dusk/afford 可先跑代表。** S3 未修前直接跑 HASH 矩阵会重复同一 hash 失败，浪费约 75 min；若时间盒不允许补跑，只能“暂缓并登记”，并明确本 lane 不是 FT-04/05 全绿。

| 组 | 项 | 建议 | 理由／预计 |
| --- | --- | --- | --- |
| `s1v09` a/blate/bmid/c/d/dusk/replica | 7（6 HASH＋dusk） | **dusk 现在补跑；6 HASH 先定点修后补跑** | s1job 未改、纯模型；dusk 不在 HASH 表，可先作代表；a/blate/bmid/c/d/replica 先修 S3 后跑；时间盒不足则**暂缓并登记** |
| `s2v09` a/afford/blate/bmid/c/d/dusk/replica | 8（6 HASH＋afford/dusk） | **afford/dusk 现在补跑；6 HASH 先定点修后补跑** | s2 未改、纯模型；afford/dusk 不在 HASH 表，可先作代表；a/blate/bmid/c/d/replica 先修 S3 后跑；时间盒不足则**暂缓并登记** |
| `v09m` a/blate/bmid/c/d/dusk/replica | 7（6 HASH＋dusk） | **dusk 现在补跑；6 HASH 先定点修后补跑** | matrix 模式不调 `model_chain`；dusk 不在 HASH 表，可先验证；a/blate/bmid/c/d/replica 先修 S3；时间盒不足则**暂缓并登记** |
| 已观察 9 个 S3 job | s1v09dense/solar、s2v09dense/solar、v09mdense/solar、v09reala、v09realdense30/60 | **S3 修后立即重跑** | 先证明 hash 口径修复；再进入 22 项 |
| V05 3 项 | ft05/s1v05/s2v05 | **S1 产品切片＋test-only 合法化后重跑** | 不在本 test-only lane 内改产品 |
| V03 2 项 | v03load/v03reopen | **S2 test-only 迁移后重跑** | 经济字节＋v1 进度；不重定 M1 锚点 |
| 估算 | — | 22 项约 **75 min**；完整 FT-04/05 约 **95 min** | 报告给出的时间盒；先定点 9＋V05/V03，再全矩阵 |

**不建议“现在补跑”HASH 表 fixture**：22 项中 18 个 HASH 表 fixture，S3 未定时会重复同一失败，浪费约 75 min；4 个非 HASH（s1v09 dusk、s2v09 afford/dusk、v09m dusk）可先作代表。**若时间盒不允许补跑**，只能“暂缓并登记”，并明确本 lane 不是 FT-04/05 全绿；不能用 0 failures 口径收口。V09 pump 非 real 未跑，修 S3 后也应至少补一个 pump 代表。

## 五、P1／P2／P3

### P1（阻断 lane 全绿收口）

1. **15 failures 未清**：S1 3、S2 3、S3 9；本 lane 不能宣称 FT-04/05 全绿。
2. **22 NOT RUN 未清**：即使 15 项修复，lane 仍缺 22 项；未跑/未裁定不能作 PASS。

### P2（裁定后执行，不阻断“迁移主体”价值）

1. **S1 产品改动另立**：`forecast_key` 排除进度容器（至少 `ach`）＋缓存键回归；之后 test-only 合法化 V05。风险：缓存语义产品变更；不在本 lane 静默做。
2. **S2 test-only 迁移**：经济字节与 v1 进度规范化替代 M1 整 world 字节；风险：退役 exact-byte 证明，须 PM/合同批准；若不批准则登记已知。
3. **S3 test-only 迁移**：`profile_hash` 去进度＋独立 v1 默认断言；风险：hash 不覆盖进度；优于重定旧锚点。
4. **22 分批补跑**：4 个非 HASH（s1v09 dusk、s2v09 afford/dusk、v09m dusk）现在可先跑；9 个已观察 S3＋18 个 HASH 待 S3 修复后跑；V05/V03 分别待 S1/S2；约 75／95 min。

### P3（记录）

1. pre 28 failures 中 20 项参考链差异已消失，r1 15 项无新增类型；`ft04s/ft05s1s` pre 的 NOT RUN 是 wrapper parse 映射 bug，r1 已修复。
2. `v09realdense60` checks 7 vs pre 8 是真实墙钟 pump 报告条数波动；不是失败。
3. 负载未控、窗口/性能/Windows/24h 不在本 lane；证据 `source/` 未 tracked，可由 `git archive` 复现；旧证据 0 diff。
4. 报告/handoff SHA 与 r1/pre 证据计数一致；无 PR／push／merge。

## 六、结论与下一步

**结论**：**迁移主体（test-only、产品零 diff、参考链 20 项差异消除）可保留；本 lane 不能作为 FT-04/05 全绿收口，状态为需返修。** 不是 blocked：问题均可定位，S2/S3 可 test-only，S1 需产品另立。

**下一步（按顺序）**：

1. **S3 test-only 迁移**：`profile_hash` 去 progress＋独立 v1 默认断言；先重跑 9 个已观察 S3 job，验证口径。
2. **S2 test-only 迁移**：V03 经济字节＋v1 进度新期望；重跑 v03load/v03reopen；由 PM/合同确认语义变更。
3. **S1 另立产品切片**：`forecast_key` 排除进度容器并回归；随后本 lane test-only 合法化 V05，重跑 3 项。不能在本 test-only lane 静默改产品。
4. **补跑 22 NOT RUN**：先在 S3 未修时跑 4 个非 HASH 代表（s1v09 dusk、s2v09 afford/dusk、v09m dusk）；S3 修复后跑 9 个已观察 S3＋18 个 HASH fixture；约 75 min；全量约 95 min。若时间盒不足，明确登记 NOT RUN，不声称全绿。
5. 统筹终验复核本报告与 r1/pre 证据；未经用户确认不合并、不 push。

**不验收声明**：本报告是 PM 独立裁定，未运行引擎、未改任何产品/测试/证据/任务文件，只新增本报告；不自我验收、不代替统筹终验。当前 lane 的 15 failures／22 NOT RUN 不得被写成 PASS 或 FT-04/05 完成；S1 产品改动、S2/S3 语义变更均需相应批准后才可执行。
