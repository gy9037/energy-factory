# FT-06 K4e：TUT-07 布局教学链（S→A→E）

2026-10-22（Asia/Shanghai）。执行者：Claude（Claude Code，模型 `claude-opus-5-5`）。**交 PM 验收→统筹终验；执行者不自我验收。** 不接正式通知 UI／FT-10／A07；不关闭 FT-06。

标记：[已验证]＝本轮运行/读源核对；[推断]＝读源推理未独立运行；[未验证]＝未执行。

依据：合同 `R/research/2026-10-19-FT06-FT10-outline-v0.2.1.md` §3.1（layout_flow 六条记录、save_ref／apply_ref 精确结构、尺寸预算）、§3.2、§5.2 TUT-07 行、“图纸来源桥及定序”、有界状态机表、A/E 失败与同轮重开段落、T07-C1..C8；K4d 统筹终验 `R/research/2026-10-22-FT06-k4d-coordinator-acceptance.md`、PM 复核 `…k4d-review.md`。R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`。

## 1. 身份

| 项 | 值 |
| --- | --- |
| 分支 | `feature/ft06-k4e-tut07`，起点 `68c2256d`；无 upstream／push／PR／merge |
| 提交 | `5a28eb33` feat(ft06) TUT-07 链＋图纸桥；`fd081c93` test(ft06) K4e runner；`34bebb89` test(ft07) D02 迁移；docs 提交 |
| 产品 diff（相对 `68c2256d`） | 5 文件：`model/progress.gd` +89/−2、`session/session.gd` +67、`save/blueprint_store.gd` +8/−2、`ui/layout_dialog.gd` +7/−2、`model/layout.gd` +2/−1 |
| 未改 | 经济/价格/五 JSON/保存周期/锁/pending 机制/合同/旧证据；无新世界顶层字段 [已验证·git diff] |
| 验收 run | `P/docs/verification/evidence/ft06/run-20261021T171825Z-k4e/`（snapshot `34bebb89`）：40 结果 final PASS；首跑即绿 |
| 驱动白名单 | 本 run 驱动显式把 `layout.gd`、`blueprint_store.gd`、`layout_dialog.gd` 加入产品 diff 白名单（注释说明用途），prepare 未被拒 |
| 过程披露 | 首次本地提交误把 10 个未跟踪的 Godot `.uid` 生成文件带入；未 push，已 soft reset 重做为同内容同消息的三个提交（`.uid` 仍未跟踪）；旧 SHA 不存在于分支 |

## 2. 实现 [已验证·读源＋测试]

### 图纸来源桥（单一所有者）

- `blueprint_store.gd`：`save()` 结果新增 `sha256`＝已读回校验并提交的该代 payload 文本 hash（合同 save_ref.sha256 定义），失败为 `""`。
- `session.gd:1000 blueprint_store()`：本 Session 存储上的唯一 BlueprintStore；`layout_dialog.gd` 的 `bp` 改用它（列表/读/删不变）。
- `session.gd:1014 save_blueprint(field,id,name,items)`：真实 `BlueprintStore.save`；仅当已提交，用其结果构造 receipt `{field,id,gen,sha256}` 并记录：
  - ONLINE 且无运行中作业 → `_record_save`（`:1040`）：内存副本经 `Progress.advance_candidate(blueprint_save)`、`World.validate`、`_save` 一次世界提交；无进度变化（applied/sold 或同 receipt）→ `same`、不写；保存失败 → `pending`（HALTED，冻结候选按既有 retry）。
  - 作业运行中 → 沿既有队列 `tutorial_save`（`:480`），**最多一条**，新 receipt 替换旧 receipt；作业结束按队列执行。
  - 非 ONLINE（HALTED/RECOVERING/只读/破产）→ `unrecorded`（图纸已存，不猜、不补）。
  - 返回值附 `tutorial`；不存在接受任意 receipt 的公开入口。
- `layout_dialog.gd` 保存按钮改走 `m.session.save_blueprint`，并在图纸消息后附“布局教学已记录 / 教学记录未保存（可重试）/ 已排队 / 未记录”。

### Progress 状态机（`progress.gd`）

- `:149 blueprint_save` → `:231 _flow_save`：receipt 格式严格（否则 `BAD_BLUEPRINT_RECEIPT` 拒绝）；本场 `blueprint_fields` 诊断位置 1；idle/saved → saved 并以新 save_ref 替换、apply_ref=null；applied/sold 不变。
- `layout_apply` → `:250 _flow_apply`：仅当 `moved` 非空（匹配真实 ID 锚/rot 改变）、**before（已发布世界）本场为 saved**、且带真实 nonce/quote_key（`layout.gd` 新增传入）→ applied，apply_ref `{nonce, quote_key, t}`。idle＋A、applied/sold＋A 不变。合法 L 重放走 Session 早退、不进入 Layout.apply。
- tick 售电谓词（同 A01：connected 且 income>0）→ `:262 _flow_sell`：applied 且 `t_end > apply_ref.t` → sold（一次）。
- `:270 _tut07`（每个候选末尾）：F02 已启用、F01/F02 本轮 `a02_sold`、任一行 sold → completed 加 `TUT-07`（按 TUT 顺序、一次），若 `resume_id=="TUT-07"` 清 null；`completed_delta` 返回（未接通知 UI）。
- 新轮：K3a 既有 facts 全清（六行 新 round/idle/null/null、两位集清 0），completed 保留。

## 3. 测试（`tests/formal/ft06_k4e_runner.gd`，118 项）

| case | 要点 | 结果 |
| --- | --- | --- |
| K4e-unit | 坏 receipt 拒绝；idle＋S→saved（ref＝receipt、bit0）、saved＋新 S 替换；idle＋A 仅 A03 pending；缺 nonce/qk 或无 move 的 A 不推进；saved＋A→applied；applied＋新 S 保链；E 在 t_end==apply t 不消费、他场售电不消费、其后本场售电→sold＋TUT-07；再售不重复；F02 未售时 sold 不完成、之后 F02 售电完成并清 resume_id | PASS |
| T07-C2 | 真实 S（世界提交一代、图纸可读）→同 t 新 A（apply_ref＝真实 nonce/qk/t）→无 E 不完成→E sold＋完成；保存；教程尺寸 ≤8 KiB | PASS |
| T07-C1 | A→E（A03 earned、flow idle）→S：仅 saved，两诊断位均 1；继续售电不完成 | PASS |
| T07-C3 | 暂停场 A（A03 pending）→S→恢复售电：A03 earned、flow 仍 saved；旧 nonce 合法重放 `replayed`、仍 saved；新 A→E→完成 | PASS |
| T07-C4 | 桥世界写故障：图纸已存可读、`pending`、HALTED、内存与盘 idle、冻结 saved；10 次失败 retry 不变；成功 retry 仅至 saved；之后 A/E 完成。图纸自身写故障：无 S、无世界写。桥外保存（模拟记录前崩溃）后重开：idle，不扫描目录补领；随后 A 不推进 | PASS |
| T07-C5 | saved 后 A 写故障：拒绝、HALTED、内存 saved、冻结 applied；失败 retry 不推进；成功 retry applied 一次、无币变化。E 步保存点写故障：盘 applied、冻结 sold＋完成；retry 发布冻结、TUT-07 一次 | PASS |
| T07-C6 | saved 检查点重开行逐项相同；applied 后删除图纸、零间隔重开行相同，无需再存即 E→完成。仅 F01（F02 未启用）链 sold 不完成，保存重开 sold 保持，之后付费启用 F02＋建链＋售电 → 由已存 sold 完成 | PASS |
| T07-C7 | applied 部分链新轮后六行全 新 round/idle/null；新轮只有 E 不完成；新轮写故障：HALTED、旧轮 saved 保留，retry 后 idle；已完成历史跨新轮保留且只一次 | PASS |
| T07-C8 | F01 S→F02 A/E 不拼；F01 S 后纯买、纯删（卖新买冷却器）、原位相同、报价+签发、拒绝、单售均仍 saved，售电不完成；applied＋新 S → `same` 不写；E 后行不再变 | PASS |
| K4e-queued-record | 作业运行中两次保存：图纸均存、记录排队且只一条（新 receipt 替换）；作业结束后以新 receipt 记录一次并落盘。HALTED 时保存：图纸存、`unrecorded`、idle | PASS |

**负控（变异，`/tmp` 预跑，非提交证据）**：A 不要求 before saved → 15 failures；E 不要求 t_end>apply t → 3；TUT-07 不要求双场 → 4；S 重置已有链 → 3；以 A03 诊断位代替 sold → 3；去掉“无变化不写” → 1。**例外**：去掉 `save_blueprint` 外层“非 ONLINE→unrecorded” → 0 failures——`_record_save` 内同样按 state 返回 `unrecorded`，外层判定冗余，变异等价 [已验证·读源]。

**FT-07 测试迁移（`34bebb89`，test-only，1 处语义＋1 个辅助）**：ft07ui D02 原断言“保存图纸不写世界代”。合同 §5.2 的桥要求 S 以一次世界提交持久化，故改为：保存后**游戏状态（t、设备、币）不变**、恰多一代、F01 flow 为 saved；随后以记录后的世界重新取基线，后续“载入不写世界”“失败保存/取消不写”断言保持原严格度。预跑中另发现并修复一个产品问题：对话框原自建 BlueprintStore，使测试注入的图纸故障不作用于 Session 的保存（D02/D04 失败保存被误判为成功）→ 对话框改用 `session.blueprint_store()`（单一所有者）。

## 4. 新 run 结果（`run-20261021T171825Z-k4e`）

| job | 结果 | checks／failures |
| --- | --- | --- |
| parse ×9（ft06/k4a–k4e/life/pubd/d1） | PASS (compile only) | — |
| **k4e** | PASS | **118／0** |
| k4d／k4c／k4b／k4a／ft06 | PASS | 59／92／97／80／351，0 |
| ft03mb／ft04s／ft05s1s | PASS | 397／176／247，0 |
| ft07m／ft07s／ft07st／ft07ui | PASS | 205／280／720／19,734，0 |
| ft08en／ft08sale／m1 | PASS | 133／319／766，0 |
| LIFE ×6（窗口） | PASS | 131／196／70／83／60／87，0 |
| pub_d ×8（窗口） | PASS | 1,087／0 |
| d1 g1（窗口） | PASS | 373／0 |
| **final** | **PASS** | 40 结果精确集合＋精确状态；`declared_failures:null`、`superseded:null` |

- 合计 31 个运行 job **25,861 项、0 failures** [已验证]。
- 保护 [已验证]：sandbox HOME r/w 拒绝、输入不变、默认根与基线一致、OS 监视路径一致、`games:[]`；watchdog 未触发；一引擎串行。
- 窗口：loadavg 14.46 → 21.64，**非低负载，仅功能**。ft07ui/pub_d 计数仍有运行时波动，0 failures。
- `SHA256SUMS.json`：2,073 文件（`32c6ba45…`）；符号链接 57 不列。旧证据各 run tracked 0 diff。

## 5. 设计取舍（交 PM 复核）

1. **桥的世界提交改变了 FT-07 “保存图纸不写世界” 的既有行为**（合同 §5.2 要求）；游戏状态不变，只多一代进度记录。`same` 时不写。
2. **非 ONLINE 时不记录**（`unrecorded`），而不是排队到恢复后——合同要求“若记录前崩溃不猜、须重新显式保存”，本实现把 RECOVERING/HALTED/只读/破产同等处理 [推断]。
3. **排队记录最多一条、新替旧**，与“saved＋新 S 替换 save_ref”一致。
4. **E 谓词与 A01/A03 相同**（connected 且 income>0），`t_end` 取步后候选 t。
5. **`completed_delta` 已返回但未接任何通知/UI**（按范围）；`tutorial_view()`、recommended、resume/skip 等 §5.1 动作未实现。
6. 图纸消息中的教学记录状态文案为新增 UI 文本（4 条）。

## 6. 未验证／保留

- 正式通知 UI、FT-10、A07、TUT-01..06/08、§5.1 教程动作与只读视图未做；FT-06 不关闭。
- 桥在真实 UI 上的“记录处理中”串行提示（合同要求应用确认前等待桥结果）只做了消息文本，未对“桥 pending 时阻止该引导的应用确认”做 UI 门 [未验证]；rename-done 故障点未专项。
- 跨 PID 以“新 Session 实例重开”代表，未起独立进程。
- K4c/K4d 遗留：A06 upgrade 实测、F02–F06 真实路径、自然新档、成就名称；FT-04/05 其余 runner；性能/Windows/native/24h；窗口高负载。

## 7. 交付

无 push／PR／merge；执行者不验收。交接：`P/docs/handoff/handoff-ft06-k4e-tut07-20261022.md`。
