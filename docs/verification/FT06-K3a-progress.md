# FT-06 K3a：Progress v1 容器与严格校验（交 review）

日期：2026-10-21。执行者：Claude Opus 5.5（`claude-opus-5-5`），Claude Code session `812b5f7c-48c9-4ddf-801d-b569fe389863`。依据：合同 v0.2.1 §3.1/§3.2/§4（70,758B／`1caad9a5…2c57d`）、G0 `1ed5768e` §8、统筹裁定 `R/decisions/2026-10-21-ft06-k3a-progress-hook.md`（Q1/Q2）。**不自我验收；未实现 A01–A06 计数／成就／通知／FT-10／FT-08 UI；未跑全量或性能。**

标记：[已验证]＝本轮受保护运行实测；[推断]＝读源推理未运行；[未验证]＝未运行。

## 1. 身份

| 项 | 值 |
| --- | --- |
| 分支 | `feature/ft06-k3a-progress-schema`，自 `1ed5768e`（e6bfa1bb＋G0 docs） |
| 源提交 | `c231d27f` feat（src）、`27b7cc63` test（runner）；**运行固定源 `27b7cc63dfa2f33db4483c863af0f7e71c5f966c`** |
| 五 JSON | 未改；Catalog 内嵌 hash 校验照旧通过（所有 runner 加载 Catalog 成功） |
| 证据根 | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/evidence/ft06/run-20261021T100318Z-k3a/`（SHA256SUMS.json 1,083 文件；排除 source/、inputs/、.godot、__pycache__、-home-canary，与 D4-R1 相同） |
| 驱动 | `drivers/ft06_run.py`（派生自 D4-R1 `d1_run.py` 287dc898…；guard `9c969b4d…`；engine sha `c7cccbf8…`）；`ft06_run.v1.py`/`v2.py` 为运行中修订前原样副本（见 §5） |

## 2. 改动（产品仅必要文件）

| 文件 | 内容 |
| --- | --- |
| `src/formal/model/progress.gd`（新） | `default_world_parts/default_field_ach/default_facts/default_tutorial`；`classify(cat,w)`→v1/legacy/future/invalid；`validate(cat,w)`（§3.1 全键/类型/界限/关系：earned 有序唯一、九键 ach、sale_uC 规范串 0..1000000、a03_pending⇔a03_t、a04≤300/a05≤60、a06 五列行与设备/repair 关系、tutorial 七键、facts 十二键、land_marks 本轮已购有序唯一≤17、layout_flow 恰 6 条与 idle/saved/applied/sold 引用关系；256K/8K/1K 尺寸）；`normalize_v1`；`is_legacy/legacy_to_v1`（不需 cat，供 SingleSale 镜像）；`advance_candidate(cat,before,candidate,facts)`（只做 legacy→v1、新轮重置、Layout 待定标记；deltas 恒空）；`sizes` |
| `model/world.gd` | `new_world` 直接 v1；`validate` 在其余规则全部通过后 append `Progress.validate` |
| `save/codec.gd` | `_ints` 后、键集/validate 前识别进度子版本 future→`future`（PROGRESS_FUTURE），沿用现 store「任一 future 代→blocked_future」 |
| `model/layout.gd` | 删除旧 476 行直写；在唯一 `World.validate`（原 485）前调用 `Progress.advance_candidate(kind=layout_apply)`：`moved` 非空→本场 `a03_pending=true, a03_t=w.t`（FT-07 原行为，v1 需补 a03_t） |
| `model/single_sale.gd` | `candidate_shape` 的期望副本对 legacy 世界同样 `legacy_to_v1`（否则 legacy 档首次单售被误判 SINGLE_SALE_MISMATCH——实施中发现并修复） |
| `session/session.gd` | 单一适配 `_progress(before,cand,facts)`；调用点：`submit` 命令成功后、唯一 validate 前；`new_round` 与 `retry` 新轮重建后、validate 前；`_online_done` 两分支前（未存 tick 不加 validate，Q2）；`_batch_run` 每个实际步后、批提交前。queue 经 `_run_queued` 回到 submit/layout_apply/new_round，同一路径。普通 retry 提交冻结候选，不再调用 |

未改：经济/价格/五 JSON/Commands 签名/保存周期/锁/pending 语义/旧 tests/旧证据。

## 3. 设计取舍（交 PM 复核）

1. **legacy 只读原样**：validate 接受精确旧形态（`{}`/`{}`/三键）；只在首个真实业务候选转 v1，旧未完成计数置 0/false（含旧 `a03_pending=true`→false，不推断）。未接 `_c0` 恢复起始提交（该提交不改进度，legacy 保持 legacy 原样写回）。[推断]
2. **混合形态即 invalid**：任一容器 legacy 而另一容器 v1 拒绝；未知非空（如 `{"A01":true}`）拒绝。
3. **新轮重置在 Session 适配**（裁定 Q1 字面）：Commands.new_round 只在 Session 两处调用 [已验证·grep]。
4. **Layout 待定标记保留**：这是 FT-07 既有行为在 v1 下的必要映射（pending=true 必须带 a03_t），不是 A03 计数；消费/earned 未实现。
5. **尺寸阈值**：合法结构的 earned/tutorial/a06 都被 ID/设备数约束，合法输入达不到 1K/8K/256K；阈值分支只能用“先被 ID 规则拒绝”的合成值旁证，**阈值拒绝本身未被独立触发**。

## 4. 运行结果（受保护，固定源 27b7cc63）

全部 `--headless`、sandbox HOME 拒读写、默认根仅元数据、一引擎串行、900s watchdog（非性能判定，均未触发）。

| job | 结果 | checks/failures | wall s |
| --- | --- | --- | --- |
| parse-ft06 | PASS (compile only) | — | — |
| **ft06 progress** | **PASS** | **329/0** | 2.04 |
| ft03m-01 | FAIL; STOP（仅 stderr 一行，见 §5） | 397/0 | 17.3 |
| ft03mb-01 | PASS（允许该既有 stderr 行） | 397/0 | 15.8 |
| ft04s | PASS | 176/0 | 76.3 |
| ft05s1s | PASS | 247/0 | 17.4 |
| ft07m | PASS（仅预声明合同差异） | 205/1 | 1.9 |
| ft07s | PASS（仅预声明合同差异） | 280/3 | 2.5 |
| ft07st | PASS | 720/0 | 3.7 |
| ft08en | PASS | 133/0 | 1.0 |
| ft08sale | PASS | 319/0 | 2.1 |
| m1 | PASS（仅预声明合同差异） | 754/10 | 8.8 |
| final | PASS：输入不变、默认根元数据与基线相同、OS 监视路径相同、HOME canary r/w 拒绝；结束时无 Godot 进程 | — | — |

ft06 runner 覆盖 [已验证]：P7 全组（legacy 边界 300/60 接受、-1/301/bool/1.5/int-as-bool/未知键拒；未知非空 achievements/tutorial；两种混合；achievements/tutorial/F02 ach 的 v2→future 且 decode=future；v=0/"1"/true；earned 乱序/重复/A07/非串；ach 15 种坏值、缺/多键、a03 关系；a06 13 种坏行含跨场/非 G/重复/降序/aid/阶段/repair 不符；tutorial 9 种＋resume/guided 关系；facts 7 种＋缺/多键；land_marks 未购/乱序/重复/跨场/未知；layout_flow 15 种）——每例同时要求 `World.validate` 首条以 progress 开头且 `Codec.decode` 为 invalid/future。路径：新档 v1 往返重开；future-only 代→blocked 且文件字节不变；legacy 打开/只读第二窗口/关闭全程字节不变且内存仍 legacy；submit、拒绝命令（不转换不写）、在线未存 tick（内存 v1、盘不变）→第 15 tick 保存点 v1、恢复批、layout 移动（a03_t=t）与纯买保持、legacy 单售、queue、保存失败冻结 retry（提交冻结进度）、新轮（历史保留、九键/facts 重置到第 2 轮，内存＋磁盘）、新轮保存失败保留旧轮→retry 重建、legacy 新轮。P8 合法代表最大（六场全启用全购地，贪心密铺 G1 共 616 台，每台一行 a06；earned 6、tutorial 全满、17 land_marks、6 条 sold flow）：进度 30,210B、tutorial 2,972B、achievements 54B、信封 84,401B，均远低于 256K/8K/1K/1MiB，decode 往返一致并经真实 Store 提交——**不是证明的全局最大**。经济：同世界 legacy vs v1 在线 45s 去除进度后完全相等；同候选 OperatingStep 120 步有/无 Progress 每步报告与世界（去进度）相等。

## 5. 失败、差异与过程记录

- **预声明合同差异（14 项，均因合同 §3.1/§4 与旧测试假设冲突，未改旧 tests）**：
  - ft07m `A03 constructed a03_pending already true…`：旧测试手写 pending=true 无 a03_t，v1 关系不合法→INVARIANT。
  - ft07s ×3：两处断言 `achievements == {}`（现新档为 `{v:1,earned:[]}`）；一处 `per-field achievement counters as they were … FT-02 §10.6 does not reset them; their use is FT-06's`——合同 §4 现规定新轮清本轮未完成计数。
  - m1 ×10（同 5 项×2 轮）：夹具写 `achievements={"A01":true}`、`tutorial={"intro":true}`，属“未知非空”被拒→提交失败连锁。
  - 这些旧断言需 PM 决定改测试期望（另开 test 提交）或调整合同；本片未改。
- **ft03m-01 FAIL 保留**：唯一原因是 stderr `ERROR: Parse JSON failed…got 'not'`，该行自 M1 起 ft03_model 即有，FT-07 `ft07_run.py` 以 `FT03M_STDERR` 同文允许；我的 v1 驱动漏抄。修订驱动加入同一允许行，以新 label `ft03mb-01` 重跑 PASS，final 记录 `superseded`。**过程缺陷**：我的串行循环未在 ft03m FAIL 后停止而继续跑后续 job（各 job 独立目录，互不覆盖）。
- **final 首次 FAIL 为驱动 bug**（集合运算优先级），原输出保留为 `final-v1-*.json`；修正后 final PASS。驱动原样副本 `ft06_run.v1.py`（运行 jobs 时）、`v2.py`（加 ft03mb 后）。
- **开发迭代**（非证据）：正式运行前在 /tmp 以 HOME 重定向＋sandbox 拒写真实 HOME 跑过 ft06 runner 与回归，用于定位并预声明差异；其中 ft08_life 在 `--headless` 下挂起约 15 分钟后由我终止（该 runner 原以窗口模式运行）。
- **未跑**：ft08_life（round_ok/round_fail，窗口模式）——推断其 `new round preserves tutorial` 将因 facts 重置失败 [推断，未验证]；ft07_ui、ft08_pub_d、ft08_d1 g1/content、FT-04/05 其余 runner、性能、Windows/原生。

## 6. 未验与风险

- A01–A06 计数、earned/通知 delta、A06 来源、TUT-07 链：未实现（K4）。
- 阈值拒绝分支未独立触发（§3.5）；合法最大为代表样本。
- legacy 档经 `_c0` 恢复起始提交仍以 legacy 写回（字节外进度不变）[推断]。
- Progress 每 tick 成本未测（性能 INCONCLUSIVE 背景延续）；validate 增加的尺寸序列化在保存点执行。
- 旧测试差异待裁定前，FT-07/m1 相关 runner 在新源上不是全绿。

- 证据计数：SHA256SUMS.json 只列 1,083 个普通文件；提交另含 ft03m/ft03mb/ft07st 链接夹具在 scratch 下生成的符号链接／空目录链接及 SHA256SUMS.json 自身；中文命名的 scratch 路径在 git 列表中为不同 Unicode 规范化形式，字节内容相同 [已验证·比对脚本]。

无 PR／push／merge。
