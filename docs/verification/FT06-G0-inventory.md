# FT-06 开工门禁 G0＋缺口盘点＋首片计划（docs-only，交 review）

日期：2026-10-21（UTC 09:14 起）。执行者：Claude Opus 5.5（`claude-opus-5-5`），Claude Code session `812b5f7c-48c9-4ddf-801d-b569fe389863`。**本文件只做 G0 登记、盘点和计划；未改产品／tests／五 JSON／旧证据，未启动引擎或游戏，未跑 D3b／FT-10／M2；不自我验收，不宣称 FT-06 已开工实施。** 第一片实施须 PM→统筹确认后再做。

标记：**[已验证]**＝本轮实际命令／读源得到；**[推断]**＝依据源码阅读的推理，未运行；**[待验证]**＝须实测。源行号均指 `e6bfa1bb`（工作树 src/tests/content 与 e6 无差异，见 G0-2）。

R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`。

---

## G0-1 FT-08 D4 限定收口可承接性

依据：`R/research/2026-10-21-FT08-d4-coordinator-acceptance.md`（统筹终验）、`R/tasks/FT-08-information-pages.md`。

- [已验证·读记录] 统筹终验：接受 D4 限定 Stage D 收口；D4-R1 content 腿通过（28,839/0，436/436 PNG 与 r6 相同）；D4-F01 CLOSED（仅 content 腿）；在案 P1/P2/P3＝0/0/2（D4-N01 NAV 3284→3270、工作树 1,487 未跟踪杂项）。下一步明确写“按用户 A 开 FT-06；先做 G0＋盘点＋影响面与第一片计划（docs-only），PM/统筹确认后再改共享产品源”。
- **可承接**：FT-08 §13 公共接口（启用 `Commands.field_enable_reasons/enable_field`、`Session.field_enable_quote/submit("enable_field")`；单售 `sell_quote/sell_issue_nonce/sell_apply/sell_drop_nonce`；`observation_view`/`cash_events`；六别名；四页稳定 ID）在 e6bfa1bb 存在且已过 D4 限定回归，FT-06 可直接复用，不重造。
- **开放项（FT-06 承接时不得掩盖）**：READ INCOMPLETE／IR-READ-01 P2；nav1000 两项 P2；V021 整体；D3b 全量；1000 导航性能；完整 FT-04；native/真人/Windows；CPU 主线程／完整可绘帧／窗口堆峰 INCONCLUSIVE（用户决定 A，非 PASS）；D4-F01 停滞根因未知（若 FT-06 同页再停滞→立即停止按潜在 P1 诊断）；D4-N01 若进一步漂移升级。
- **结论**：FT-06 可在 PM/统筹确认本 G0 后开工第一片；**不宣称 FT-08 全量 V08／Stage D／M2 通过**。FT-08 返修若到达，优先处理，不并行写共享源。

## G0-2 身份与工作树

| 项 | 值 |
| --- | --- |
| 接手时 | branch `test/ft08-d4-r1-content` @ `f0f3492e87374c7dc728c16c7fb588108697a4e4`；tracked clean；约 1,487 未跟踪（.uid／旧证据辅助物，非本人，不清理） |
| 本轮分支 | `docs/ft06-kickoff`，`git switch -c docs/ft06-kickoff e6bfa1bb`；基点 `e6bfa1bbeb31353561231d1ea056ce1b10a9876f`；切换后 tracked 修改 0，未跟踪 1,484 |
| 产品锚核对 | [已验证] `git diff --quiet e6bfa1bb -- src tests content project.godot formal_main.tscn` 在 f0f3492e 上为真（e6..f0 仅 docs） |
| 执行者 | Claude Opus 5.5（claude-opus-5-5），session `812b5f7c-48c9-4ddf-801d-b569fe389863` |
| 前继 | FT-08 D4 `c1d2350a`、D4-R1 `f0f3492e`；报告 `docs/verification/FT08-Stage-D-D4.md`、`FT08-Stage-D-D4-R1-content.md`；统筹终验见 G0-1；FT-06 启用基础 `0970de61`／自测 `c05f5005`（执行者自测，非验收） |
| 无 | PR／push／merge／引擎运行 |

注：本分支自 e6 起，故工作树中不含 e6..f0 的 FT-08 D4 docs（仍在 Git `f0f3492e`）；本文件按路径引用。

## G0-3 固定合同与五 JSON

[已验证] `wc -c`／`shasum -a 256`：

| 对象 | 期望 | 实际 |
| --- | --- | --- |
| `R/research/2026-10-19-FT06-FT10-outline-v0.2.1.md` | 70,758B／`1caad9a5d7404f905290d3eea81ea9e5e090b61cc4228d205775a82d33d2c57d` | 70,758B／同 ✔ |
| buildings.json | `d074de16…0572f`（合同 §1 与 `catalog.gd:12-18` FILE_SHA） | 18,355B／`d074de16fedec3d47231bde449a7b7856593363444204c41d8080d3a7450572f` ✔ |
| economy-time.json | `03ad6824…6ee5` | 2,674B／`03ad6824d352888b435e4a66906abf70455a7b155e2db1c8bd340e933a156ee5` ✔ |
| fields.json | `bd4fbfd4…7ec12` | 11,510B／`bd4fbfd46cd50c8c5809ace18a9b88cf8c61c7a20dbbecbbe8c461c932d7ec12` ✔ |
| reference-cases.json | `4f09c128…886d` | 11,345B／`4f09c128f0f9a9db15b25c45d2a5093e11136e8affed71273724c8ea446f886d` ✔ |
| technology.json | `5c5515d6…2980` | 4,838B／`5c5515d6f018ea64585e0ad1568a5d3b57af7512490e7ed40e4a0a212cee2980` ✔ |

工作树与 `git show e6bfa1bb:<path>` 均一致。无版本差异，无需停。

## G0-4 盘点：已实现可复用／已有自测待验／尚缺／仅夹具可达

方法 [已验证·读源＋grep]：读 `src/formal` 关键文件；用字符串 grep 统计 `tests/formal/*.gd` 中对各 ID 的引用。**grep 只证明“测试文本提到”，不证明覆盖或通过；按 catalog 循环的测试（如 `ft03_model_runner.gd:104-110,146,222`）不会被 ID grep 计入。** 目录／界面存在≠可玩。

### 4.1 22 设施

通用实现 [已验证·读源]：`catalog.gd:_build` 读 22 类×四向（`Shapes.four`）、L0-L2 升级费／科技、维修费；`Commands.build:59`（TECH_MISSING／COINS_SHORT／占格）、`move:83`、`upgrade:216`（CAS、L1 需 T1-01、L2 需 T4-01）、`repair:270`；`Flow.gather/route`（按 role 通用）；`build_menu.gd:refresh` 按 `unlock in researched` 显示；`Layout.apply` 统一买卖移。

| 类 | 解锁 | 现状 | 分类 |
| --- | --- | --- | --- |
| G1 C1 U1 R1 N1–N4 | T1-00 | 自然路径 FT-08 B2（`aa3e30bd`，1287 tick）＋多 runner | 已实现可复用；自然证据为 FT-08 自测，FT-06 V06-02 待验 |
| G4 C2 S1 | T2-00 | 模型／会话 runner 提及；S1 有单售/D2 | 已实现；F02 自然可达但 G4/C2 未见自然路径样本 → 已有自测待验 |
| G2 S2 U2 R2 | T3-00 | ft04_model/ft05/ft07/ft08_d2/d3a1 提及 | 已实现；**仅夹具可达**（T3-00 需 1200RP，未有自然证据） |
| G3 C3 S3 U3 R3 | T4-00 | 多数仅 ft04_model（R3 仅 ft04_model） | 已实现；仅夹具可达；UI/会话样本稀薄 → 尚缺真实会话/菜单证据 |
| G5 G6 | T5-00 | ft04_model/ft05/ft05_s2 | 已实现；仅夹具可达；G6 余数在 FT-04 模型证据 |

- **尚缺**：22×4 向×L0-L2＝264 名义组合覆盖索引（V06-01）；逐类菜单可达截图；L2（T4-01）真实升级会话样本仅 ft05/ft05_v03/ft07_model 提及。
- 推断：无需新增设施算法；缺口是证据与覆盖索引，不是代码。

### 4.2 16 科技

通用实现 [已验证·读源]：`Tech.research_reasons/research`（`tech.gd`；前置／RP_SHORT／ALREADY）；效果由 `Econ.tech_factors:276`（同类取 max，不连乘）、`World.cap_s:264`（离线上限）、`Commands.field_switch`（T2-01 自动维护）读取；UI：FT-08 研究页 `information_shell.gd:128-136,239-256,294-305`（16 卡、前置定位、submit research），旧菜单 `formal_main.gd:1235-1239`。

| 节点 | tests 提及 | 分类 |
| --- | --- | --- |
| T1-00/T1-01/T1-02/T2-00 | 多 runner；FT-08 B2 自然路径研究 T1-01→T1-02→T2-00 | 已实现可复用；自然证据为 FT-08 自测，V06-04 待验 |
| T2-01（自动维护 240RP） | ft05 系列、ft07_session、ft08_d3a2_cash | 已实现；自然可达未证 → 已有自测待验 |
| T2-02 | ft04_model、ft08_d3a1 | 已实现；已有自测待验 |
| T3-00..T5-03（10 个） | 多数仅 ft04_model（倍率）；T3-02/T5-02 cap 仅 ft03_model／ft08_d1 | 已实现；**仅夹具可达**；逐节点真实 research 命令前置/不足/重复/效果会话证据**尚缺** |

### 4.3 六场与 17 包

[已验证·读 JSON] 净地合计 1885，17 包，数值与合同 §2.1 表一致。通用实现：`Commands.field_enable_reasons/enable_field:105-133`（0970de61）、`expansion_reasons/buy_expansion:136-170`、`World.land/land_cells`、`expansion_dialog.gd`、FT-08 区域页启用确认 `information_shell.gd:227,275,294-305`。

| 场 | 现状 | 分类 |
| --- | --- | --- |
| F01（E1 T1-01、E2 T2-00） | E1/E2 被 ft03_model/ft07 提及；buy_expansion 会话仅 ft04_session、ft08_d3a2_cash | 已实现；已有自测待验 |
| F02（2000C，E1–E3 T2-00） | ft08_enable 133/0、FT-08 B2 自然 F02 启用＋重开 | 启用＝已有自测待验；**F02-E1..E3 按 ID 无测试引用**（可能由 catalog 循环覆盖，待核）→ 尚缺 |
| F03–F06 | 启用/购地为通用代码；F03–F06 场图/视口由 FT-08 区域页渲染 | **仅夹具可达**；按 ID 无扩建/经营证据 → 尚缺逐场夹具＋回款＋科研 |

### 4.4 6 成就（A01–A06）与持久子协议

| 项 | e6 实际 | 分类 |
| --- | --- | --- |
| `world.achievements` | `World.new_world:50` 初值 `{}`；Codec 只核顶层键集（`codec.gd:14-17,93`）；`World.validate:162-250` **不检查内容** | 尚缺（v1 容器、严格校验、旧空兼容、future） |
| `fields[i].ach` | 旧三键 `{a03_pending,a04_streak,a05_streak}`（`world.gd:41`）；**validate 不检查** | 尚缺 v1 九键 |
| `world.tutorial` | `{}`；validate 不检查 | 尚缺（FT-06 交后台，FT-10 接交互） |
| A03 来源 | 唯一写点 `layout.gd:475-476`：`moved` 非空即置 `a03_pending=true`，随后 `layout.gd:485` validate | 部分存在（旧布尔），不满足 v1 因果（无 a03_t、无消费、不清） |
| A01/A02/A04/A05/A06 | 任何源均未读写 streak／sale／a06 | 尚缺 |
| Progress 模块 | 不存在 | 尚缺（新文件） |
| 通知 | 无成就通知；FT-08 `formal_main.gd:148,164` 为 take_* 唯一消费者 | 尚缺（保存成功后 delta） |

**本节关键发现 [已验证·读源]**：当前 Codec/World 对三容器零内容校验——任意字典可被当作合法存档读入。K3 必须先补严格校验再接计数，且要保证现有存档 `{}`/三键仍可读。

## G0-5 测试计划绑定（本轮不运行）

- 驱动沿 D4-R1 `docs/verification/evidence/ft08/run-20261021T083441Z-d4r1-content/drivers/d1_run.py`（SHA `287dc898…abf4`）模式另制 `ft06_run.py`：`docs/ft02/ft02_launch_guard.py`（SHA `9c969b4d…9330`，与 GUARD_SHA 一致 [已验证]）启动守卫；`sandbox-exec` 拒绝 HOME 写（除本 run）；`<run>-home-canary/own-marker.txt` 前后 SHA/mtime；`guard.default_protected` 默认根**仅元数据**（mode/size/mtime/inode/nlink）前后对照；固定源快照 `source/`＋inputs 只读；进程模式 `/Contents/MacOS/(Godot|Energy)|EF-P5-TEST` 前后清零；180s watchdog（不是性能判定）；一引擎串行；原始 stdout/stderr＋SHA256SUMS.json。
- 证据根：`P/docs/verification/evidence/ft06/<run-id>/`，每轮新 run，不覆盖失败目录。
- 回归绑定：每个触碰 Session/Commands/Layout 的片须跑 ft04_session、ft05_s1_session、ft07_session/store、ft08_enable、ft08_life、ft08_pub_d、ft08_d1 g1；渲染页面变动再跑 content-01（若同页停滞→停止，按 D4-F01 潜在 P1 诊断）。
- 未获运行窗口不启动；本轮未运行任何项。

## G0-6 持久子协议、预算、FT-10 接口

- 子协议按合同 v0.2.1 §3.1（三容器 v=1 精确键）、§3.2（`Progress.advance_candidate(cat,before,candidate,facts)` 内部纯入口，只改三容器）、§3.3（A01–A06 来源）、§4（生命周期表）实现；不改顶层 schema=1、COLS、五 JSON。
- 预算：三容器规范 JSON ≤256KiB、单 tutorial ≤8KiB、earned ≤1KiB、信封 ≤1048576B；Progress 目标 p95≤1ms/max4ms 在原 8000µs 同截止域，不追加；性能 INCONCLUSIVE 风险延续（不写达标）。
- 旧档／future：只接 `{}`／旧三键；子 v>1 → `PROGRESS_FUTURE` 只读阻断；分类须在选代前（与 `codec.gd:72-75` schema future 优先一致）。
- FT-10 接口：FT-06 交三容器地基＋严格校验＋跨轮表＋真实事实单一提供点＋layout_flow 结构与 A/E 接线卡；S 桥、教程 R1–R4、设置、帮助页归 FT-10（合同 §7）。
- **无新增用户范围问题。** 有一处合同解释需 PM 裁定（见 §8 Q1）。

## 7. 影响面卡（实际调用点）

| 面 | 文件:行（e6） | FT-06 插入/改动 |
| --- | --- | --- |
| Catalog/Tech/BuildMenu | `content/catalog.gd:_build`；`model/tech.gd`；`ui/build_menu.gd:refresh`；`information_shell.gd:128-256` | 无代码改动预期；只出覆盖索引 |
| Progress（新） | 建议新文件 `src/formal/model/progress.gd`（纯静态，与 commands/tech 同风格） | `normalize_v1`、`validate`、`advance_candidate`、`new_round_reset` |
| World/Codec | `world.gd:41,50`（初值）、`world.gd:validate:162`；`codec.gd:14-19,72-75,117` | new_world 改 v1 初值；validate 调 `Progress.validate`；decode 在选代前识别子版本 future |
| Commands | `commands.gd:270-281 repair`、`284-296 cancel_repair`、`329-344 new_round`、`216 upgrade`、`159 buy_expansion`、`123 enable_field` | 由 Session 统一适配（见 Q1）；new_round 内调用 `Progress.new_round_reset` |
| Layout | `layout.gd:475-476`（旧 a03 写点）、`485` validate | 替换旧布尔为 `Progress` A03 因果（pending/a03_t），在 485 前；删除行清 a06 来源 |
| OperatingStep/Tick | `operating_step.gd:41 automatic`、`step:29-70`、`advance` 内 `272` 与 aid `485`；`tick.gd:114 _finish_repair`；报告 `r.fields[].out`（income_uC/rp_uRP/waste/sold）、`r.repaired`、`r.auto_repairs`、`r.aid_device` | Progress 读逐步报告；**不放进 OperatingStep 内部**，以免投影/预测（`repair_probe:149`、`future_sale:175`、probe 路径 `306`）误调 |
| Session 保存/通知 | `session.gd:240-283 submit`（273 validate）、`522-570 layout_apply`（554 Layout.apply）、`654 retry`、`686 new_round`、`779-829 _batch_run`（791 advance/799 capture）、`922-944 _online_done`（935 不存直接发布、942 _save_checked）、`594 _published` | 在线：`_online_done` 于 933 后、935/942 分支前调用 Progress（两分支共用）；恢复：`_batch_run` 每步 791 后；submit：res 成功后、273 validate 前；成功保存后（`_published`）比较已存 earned 生成 delta |
| formal_main | `formal_main.gd:148 take_recoveries`、`164 take_command_results`、`183 _after`、`34/1171` 新轮文案 | 只读取 Session 的 delta 队列，不新增消费者；通知呈现位置待 K4 |
| FT-08 锚 | `information_shell.gd` 四页与稳定 ID；`observations.gd:168 capture_step` | 成就只读入口 K4；不改观测/现金分类 |

## 8. 第一片实施建议（K3a：Progress v1 容器与严格校验，无计数）

理由：K3 是 K4 前置；当前零校验是最大风险；本片不改经济、不接 tick/命令，影响面最小，可独立回归。K1/K2 主要是证据补齐，可在 K3a 后插入。

- **分支**：`feature/ft06-k3a-progress-schema`，自 PM/统筹确认后的锚（拟 e6bfa1bb＋本 docs 提交）。
- **文件/函数**：
  1. 新 `src/formal/model/progress.gd`：`default_world_parts()`、`default_field_ach(round_index)`、`validate(cat,w)->Array`（§3.1 全键/类型/界限/关系，含 a06 行、layout_flow 6 条、facts、≤256K/8K/1K）、`classify(w)->"v1|legacy|future|invalid"`、`normalize_v1(cat,w)`（旧 `{}`/三键 → v1，旧计数置 0/false，仅内存）。
  2. `world.gd:new_world` 改为直接 v1 初值；`World.validate` 末尾 append `Progress.validate`（legacy 形态在 validate 中接受，但候选提交前须已 normalize）。
  3. `codec.gd:decode`：在 `World.validate` 前识别子版本 >1 → `future`（PROGRESS_FUTURE），未知非空 → invalid；原件不改。
  4. `session.gd`：首个真实业务候选（submit/layout_apply/tick/new_round）前调用 `normalize_v1` 一次——**本片只放在 submit 273 前、layout_apply 554 前（经 Layout 内）与 `_online_done`/`_batch_run` 每步之前，且不推进任何计数**。
- **测试**（新 `tests/formal/ft06_progress_runner.gd`）：P7 全组（旧 {}/三键、未知非空、子 v2、bool 当 int、负/超界 streak、未知/跨场/重复 ID、错误阶段/ref、未知键）；新档 v1 往返；legacy 档只读不改字节；normalize 后保存/重开；P8 合法最大信封与 256/8/1KiB 阈值（合法世界构造）；有无 Progress 的经济差分为 0（同 tick 序列币/RP/t）。回归按 G0-5 列表。
- **风险**：(a) validate 收紧可能使现有测试夹具（手写 `ach`/`tutorial`）失败——需逐个登记，不放宽；(b) legacy→v1 迁移在 readonly/恢复中不得写盘；(c) 1MiB 合法最大构造成本高，可能需分步；(d) Progress.validate 叠加在每 tick 保存点的成本（性能 INCONCLUSIVE 背景下需有无对照）。
- **提交计划**：①`feat(ft06): progress v1 containers and strict validation`（src）②`test(ft06): P7/P8 progress schema runner`（tests）③`docs(ft06): K3a run evidence`（docs/evidence，回指①②源 SHA）。不 push/PR/merge，交 review。

### 待 PM 裁定（不暗选）

- **Q1（合同解释）**：清单 §3 写“不可 Session 拿返回值后才修字段”，合同 §3.2 要求“命令最后一次 World.validate 之前、各路径一次”。实际源中除 `Layout.apply:485` 外，Commands 均**不**调用 validate，唯一 validate 在 `Session.submit:273`。建议：命令路径在 `Session.submit` 的 res 成功后、273 validate 前，通过单一适配函数调用 `Progress.advance_candidate` 一次（满足“最终 validate 前、一次”）；Layout 路径在 `layout.gd:485` 前。若 PM 认为必须进入每个 Commands 函数内部，需改 10 余处签名，请明确。
- **Q2**：在线未存 tick（`session.gd:935` 直接 `world = c`，无 validate）上的进度是否需每步 validate？建议不加（维持现成本），由下一保存点 `_save_checked` 校验；仍在同候选内推进。

## 9. 未验项与限制

- 本轮未运行任何引擎／测试；所有“已有自测”为既往执行者记录，未复核。
- ID grep 不等于覆盖；catalog 循环覆盖未逐项展开。
- F02-E1..E3 与 F03–F06 实际可达性、22×4×3 覆盖、16 节点逐项会话证据、六成就全部待实施与实测。
- 性能 INCONCLUSIVE、D4-F01 根因、D4-N01 延续。
- 无 commit 以外的外部动作；无 PR／push／merge。
