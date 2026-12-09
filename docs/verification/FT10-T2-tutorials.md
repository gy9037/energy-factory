# FT-10 T2：TUT-03/04/05/06/08 真实谓词与 facts（执行报告，review）

状态：**review**。执行者不自我验收；未关闭 FT-10/M2；不写 Windows／首次玩家／物理 1920／性能通过。

## 1. 身份

| 项 | 值 |
| --- | --- |
| 派工 | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/tasks/FT10-T2-dispatch.md` |
| 执行者 | Claude Opus 5.5（`claude-opus-5-5`），Claude Code CLI；session ID 执行者侧不可见，记为未知；唯一主要执行者 |
| 分支／起点 | `feature/ft10-t2-tutorials`，自 `feature/ft10-art-integration` @ `59946374` 新建 |
| 提交 | `879fbd09` feat（产品）→ `f7cb6859` test（新 runner＋旧 runner 预期）→ `fba222ed` test（M8 r1 存活后补的单元边界）→ docs 提交（本报告、交接、run 与负控证据）。无 push／PR／merge |
| 时间 | UTC 2026-10-22 02:14 开工；02:30 本地核心 196/0；02:34–02:43 受保护 run 1 PASS（`f7cb6859`）；02:44 负控 r1（M8 存活）；`fba222ed` 补测；02:46–02:54 受保护 run 2 PASS（判据）；02:55 负控 r2；随后写文档。约 1 小时，未触 3h 检查点／6h 上限，无 WIP 提交 |
| 旧证据 | `git diff --name-only 59946374 -- docs/verification/evidence` 只新增本片 run 与负控目录（已跟踪旧证据 0 diff，§6） |

## 2. 产品改动（`879fbd09`）

| 文件 | 改动 |
| --- | --- |
| `src/formal/model/progress.gd` | facts 真实来源与完成判定（§3）。`advance_candidate` 内：`command` 分支调 `_command_facts`（:192，定义 :330）；`layout_apply` 分支调 `_land_use`（:175，定义 :379）；`tick` 分支调 `_tick_facts`（:188，定义 :404）；公共尾部及 `seen_help` 动作后调 `_tut_t2`（:198、:158，定义 :436）。常量 `URP_PER_RP`、`PHASES`、`TUT06_HELP`（:54–56） |
| `src/formal/ui/tutorial_panel.gd` | 删除 `NOT_WIRED`／`NOT_WIRED_ROW`／`NOT_WIRED_TIP` 及其三处使用（行文字、从这里开始 tooltip、复看）；TUT-08 完成显示“导览已阅”（:254）；TUT-08 复看显示宿主给的导览（:298）与 6 个“定位：区域页 · Fxx”按钮（`locate_requested`） |
| `src/formal/formal_main.gd` | 删除开始结果里的未接入提示；`tutorial_tour()`（:1501）只读已发布 world＋目录：22 设施／16 节点（已研究数）／6 场，逐场“下一资格”（未启用→科技＋启用费；已启用→下一扩建包科技＋费用＋格数；已全扩→已全部扩建）；`_tutorial_locate`（:1527）关闭教程面板后按帮助锚表 `region.field/Fxx` 定位，有其它模态挡住时只提示不延后、不执行 |
| `src/formal/ui/help_panel.gd` | **范围外文字修正（请复核）**：H14 正文“已知限制：TUT-03～06、TUT-08 本版本尚未接入完成判定”在本片后变成错误陈述，改为“已知限制：设置页尚未接入。八段教程都按真实经营事件判定完成（TUT-06 还需确认已阅读 H07、H08、H12）。”其余帮助正文、锚点、seen_help 流程 0 改动。**P2-1 已收口（T2-fix）**：PM 首验不接受此措辞，`feature/ft10-t2-fix` `2d358f78` 按 PM §三 改为“教程按真实经营事件或明确阅读确认判定完成（TUT-06 还需确认已阅读 H07、H08、H12；TUT-08 需确认已阅读本页 H14）。”，`09fa2822` 加精确断言，受保护 run `run-20261022T031756Z-t2fix` final PASS 27,956/0；见 `docs/verification/FT10-T2-fix.md` |

未改：经济／价格／五 JSON／schema／合同／Session／Commands／Layout／Tick／OperatingStep／Codec／World／美术／设置／12 档。`P2_DELTA` 无新增文件（四个文件都已在 c231d27f 基线差异表中）。

## 3. 逐 TUT 来源与谓词

所有 facts 只在 `Progress.advance_candidate` 的真实候选内写（Session 成功命令的 before→candidate、`Layout.apply` 候选、真实 tick 自己的报告）；预览、报价、页面、帮助、教程面板都不调用它。完成只经 `_complete`（TUT 顺序、一次、清同名 resume_id），呈现只经 K4f：保存成功后 `completed_delta`→`take_completions`→toast／历史。

| TUT | facts 写入点（真实来源） | 完成谓词（`_tut_t2`） | 不计 |
| --- | --- | --- | --- |
| TUT-03 | `rp_seen`：tick 报告 `rp_uRP>0` 且该步后余额 ≥1 RP（1 000 000 uRP）。`upgrade_seen`：`cmd=="upgrade"` 成功候选，`T1-01` 在 **before.researched** 中，且 before 中同一 id 的等级在候选中升高到 ≥1 | `rp_seen ∧ upgrade_seen` | 仅余额无产出；产出但余额 <1 RP；未研究 T1-01 的升级（命令本身 TECH_MISSING，且谓词也查 before）；已有 L1 的旧设备；非 upgrade 候选里的等级变化；打开研究／设备页 |
| TUT-04 | `land_marks`：`cmd=="buy_expansion"` 成功候选中新增的 `[fid,eid]`，按目录序、唯一（≤17 由 17 个包天然保证，World 校验沿 §3.1）。`expanded_used`：`build`／`move` 命令候选或 `layout_apply` 候选中，**新出现或锚点／朝向改变**的设备有格落在已标记包的 zone 内 | `land_marks≠[] ∧ expanded_used` | 购地本身；被拒购地；被拒建造；布局报价（预览）；打开区域页；建在初始地块；建在本轮未标记的旧包上（旧档／无事实购入）；tick 候选 |
| TUT-05 | `auto_enabled`：`cmd=="auto_maint"` 成功候选，`T2-01` 已研究，某场 `auto_maint` false→true。`stock_changed`：tick 报告中某储能 `s_ch[i]≠s_dis[i]` | `auto_enabled ∧ stock_changed`（同轮：新轮清 facts） | 开关本身；无 T2-01（命令 TECH_MISSING，谓词也查）；已开着的种子档（无开关事件）＋自动维修；只有库存变化 |
| TUT-06 | `phase_mask |= 1<<rep.phase`（0..5 整数，缺失或越界不计）；`charge_seen`：某场 `out.ch>0`；`discharge_seen`：某场 `out.dis>0` | `popcount(phase_mask)≥2 ∧ charge ∧ discharge ∧ {H07,H08,H12}⊆seen_help`；在 tick 候选或 seen_help 动作候选中判定 | 只有一个时段；无储能；缺任一确认；打开帮助不算确认（沿 H 片） |
| TUT-08 | 无 facts；`seen_help` 含 H14（用户在帮助正文旁点“标记已阅读”的显式提交） | `"H14"∈seen_help`；面板标“导览已阅”，复看注明不代表全部解锁／已掌握、不发金币／RP | 打开 H14；skip_step／resume_step；不新增任何资源（隔离检查） |

说明（推断，供复核）：

- `rp_seen` 取“同一步既产 RP、步后余额 ≥1 RP”。合同原文是“真实产 RP 且本轮已在真实产 RP 后观察到余额 ≥1 RP”；余额只在 tick 中增加、只在研究命令中减少，因此在产 RP 的那一步检查步后余额，与“产后观察”一致；跨轮保留的余额在本轮第一次真实产 RP 的步上被观察到。
- `_tut_t2` 在每个业务候选的公共尾部都跑一次（含 new_round、blueprint_save、command）。一个早于 T2 已确认 H14 的存档，会在下一次真实候选（通常下一秒 tick）完成 TUT-08，保存后 toast 一次；这是“确认已阅读”这一持久事实的真实判定，不是补造，但请 PM 确认可接受。
- `auto_enabled` 只认本轮的开关事件。自动维护在本轮之前（或 T2 之前）已开着的档，需关再开一次才记；这是“真实开启本场 auto_maint”的保守读法（P3）。

## 4. 测试（`f7cb6859`）

### 4.1 新 runner：`tests/formal/ft10_t2_runner.gd`（extends t1b runner）

| 组 | 内容 |
| --- | --- |
| UNIT | 每个 fact 的正／反边界（rp 余额 1 RP−1 uRP／1 RP、无产出大余额；升级无 T1-01、旧 L1（另一命令／无升级的 upgrade 候选）、非 upgrade 候选；购地标记顺序、初始地、未标记旧包、tick 候选、layout_apply 候选新行；开关无 T2-01、关掉后、只有库存；时段越界／缺失、缺 H12、无放电）；H14／H13／skip／resume；一步完成 TUT-03/05/06/08 的顺序与去重；三类命令与 8 个真实 OperatingStep（跨 359/360 时段边界）只改三容器 |
| TUT03 | 真实 Session：研究优先产 RP→rp_seen；T1-01 前升级 TECH_MISSING；攒到 120 RP 真实研究（不完成）；真实升级选中 G1→L1：该命令保存即完成并 toast 一次；只升一台；新 PID 不重放。反例：已有 L1 旧设备不算，另升 C1 才完成；移除 R1、余额 300 RP 不产出则不完成 |
| TUT04 | 真实购地（扣费、标记随命令保存）→报价预览／被拒建造／初始地建造都不记→建到 E1 完成；真实 layout_apply 把 C1 移到 E1 完成；guided 关、先购后移，之后 resume_step 得 ALREADY_COMPLETE；被拒购地（COINS_SHORT）不标记；种子档里无事实购入的包不算 |
| TUT05 | 先有真实库存变化再开开关→开关命令保存即完成；先开开关→之后真实库存变化在内存完成、未存不弹、保存弹一次；无 T2-01 拒绝；已开着的种子档自动修 G1（TUT-02 完成）但 TUT-05 不完成 |
| TUT06 | facts 先（两时段＋充电，暂停发电后真实放电）→H07/H08 不完成→H12 确认的那次保存完成（只改 seq/tutorial）；帮助先→facts 在 tick 完成、保存一次；反例：只一个时段；无储能两时段 |
| TUT08 | 未确认不完成；H14 确认：该保存完成、清 resume、toast 一次；隔离（币／RP／t／设备／场地／qk／现金事件不变）；新 PID 不重放 |
| LIFE | 完成 TUT-04 的建造保存失败：HALTED、pending 有、盘上／视图没有、不弹；10 次失败 retry 不变；一次成功 retry 保存并弹一次；失败后未 retry 崩溃→新 PID 只见上次可信状态；新轮 facts 全回默认、completed 保留 |
| LEGACY | 旧空档第一次真实购地转 v1 并记标记；未来子版本档不进入 ready、什么都不写 |
| UI | 真实 FormalMain：打开研究／设备页、教程、帮助 H05 不改 facts／seq；TUT-08 当前推荐→复看显示目标＋导览已阅说明、22/16/6、F01/F02 下一资格、6 个定位；“阅读…”开 H14 不完成；“标记已阅读”一次保存完成、只改 seq/tutorial、无币；模态开着时不弹 toast；Esc 只关帮助；行与复看标题“导览已阅”；定位 F02 关闭面板、区域页、焦点在 F02 卡片、结果在提示行；关页后 toast 名 TUT-08 一次；打开区域页＋报价不改 facts |
| SHOTS | 窗口 job：1280×720／1920×1080（离屏 SubViewport）×100%／150% 的 TUT-08 导览复看截图，导览在窗口内、行文字以“导览已阅”结尾 |

### 4.2 旧 runner 预期变更（因 NOT_WIRED 移除／H14 现在完成 TUT-08；请复核）

| 文件 | 原预期 | 现预期／原因 |
| --- | --- | --- |
| `ft10_t1a_runner.gd` T1a-actions | `seen_help H14` 不产生完成 | 改为确认 H13（纯元数据用例保持原意）；H14→TUT-08 由 t2 runner 覆盖 |
| `ft10_t1b_runner.gd` panel／T1b-fix-not-wired／review／actions／toast | TUT-03..06/08 行、tooltip、开始结果、复看含“未接入” | 全部不再含“未接入”；`T1b-fix-not-wired` 组改为断言 8 步都没有该提示 |
| `ft10_h_runner.gd` H-seen | 确认 H14 不弹、不完成（“TUT-08 not wired”） | 改为确认 H13；H14 进度行检查保留 |
| `ft04_session_runner.gd` S-07 | 参考 world 的 research／buy 命令不调进度入口 | 参考对这两个命令各调一次 `advance_candidate`（如 Session）；buy 现在记 TUT-04 land_marks |
| `ft05_s1_session_runner.gd` J1/J2/J4 | 参考 `OperatingStep.step` 不调进度入口 | 新 `pstep()`：每个参考步调一次进度入口（同已有 `mref`）；进度现在每步写 phase_mask 等 facts |

后两项是测试参考的修正，不是经济变化：两处比较的是整个 world 的规范文本，T2 前这些路径的进度调用恰好不改字节。

## 5. 受保护 run 与回归

### 5.1 受保护 run 2（判据）：`docs/verification/evidence/ft10/run-20261022T024609Z-t2r2`

快照 `fba222ed`。驱动由 run 1 驱动复制，只改 docstring 首行。run 1 驱动由 art2 `ft10_run.py` 复制，改动为：新增 `t2` job、`parse-t2`、窗口 `t2shot`（同 runner `--job=shots`）、canary 文案；`P2_DELTA` 不变（T2 改的四个产品文件已在表内），guard 不变（`9c969b4d…`）。顺序 prepare → 15 parse → 22 headless → 6 LIFE → 14 窗口 → final，同一时间只跑一个引擎，UTC 02:46:20–02:54:41。[已验证]

- final **PASS**：57 个结果精确集合（15 `PASS (compile only)`＋42 `PASS`），defaults／watched OS 路径与基线相同、HOME canary 通过、输入未变。
- 42 job 合计 **27,742 检查／0 失败**：t2 197/0、t2shot 19/0、t1a 267/0、t1b 224/0、h 650/0、art 129/0、ft06 351/0、k4a–k4f 80/97/92/59/118/137、ft04s 176/0、ft05s1s 247/0、ft07ui 19,624/0、m1 766/0，其余见 `final-integrity.json`。
- 116 个 process gate 全 `games:[]`；`SHA256SUMS.json` 2,695 文件，文件 SHA256 `3b50987c…be0d360c`（排除 source/、inputs/、.godot、__pycache__、canary 目录、符号链接，沿 art2）。
- 截图：`t2shot-01/screens/` 4 张（1280×720／1920×1080 × 100%／150%，离屏 SubViewport）＋`shots.json`。

### 5.2 受保护 run 1（被 run 2 取代，保留）：`run-20261022T023425Z-t2`

快照 `f7cb6859`，UTC 02:34:57–02:43:06，final **PASS**，57/57，27,618/0（t2 196/0）。被取代的原因：负控 r1 中 M8 存活（§6），补了一个单元边界（`fba222ed`，只动测试），产品文件与 run 1 相同。SHA256SUMS 2,695 文件／`f1faf9f1…588b534b`。

另：run 1 第一次 `prepare` 因我改驱动的脚本断言失败、驱动未改就执行了 `prepare`（未启动引擎）；该目录 `run-20261022T023353Z-t2` 与其 canary 已删除重建，不是被隐藏的失败 run。

### 5.3 开发期非受保护运行

开发中直接用引擎跑各 runner（`/tmp` scratch），据此改了 §4.2 的旧预期；结论以 §5.1 为准。

## 6. 变异负控

`t2-mutations-20261022T0255Z-r2/`（判据，HEAD `fba222ed`）含 `mutations.py`、`mutations.json`、每个变异的 result/stdout/stderr 与未变异 `prerun/`（197/0）。每个变异就地改一个已提交文件、跑 headless t2 runner，再 `git checkout --` 恢复并核对与 HEAD 一致（12/12 `restored_to_head:true`）；运行时无其他引擎；0 个脚本错误。**11/12 被杀，M12 为等价变异存活**：

| ID | 变异 | 结果（失败数，被杀用例组） |
| --- | --- | --- |
| M1 | UI 写 facts：打开信息页（研究页）即置 upgrade_seen（`formal_main.gd`） | 杀（2；ui-research-page、ui-T04-open） |
| M2 | 预览写 facts：布局报价在有标记时置 expanded_used（`session.gd`） | 杀（3；T04-build） |
| M3 | TUT-04 购地／纯打开即完成（去掉 expanded_used） | 杀（2；T04-build、unit-T04） |
| M4 | TUT-05 开关即完成（去掉 stock_changed） | 杀（6；T05-switch-first、unit-T05） |
| M5 | TUT-06 未确认 H07/H08/H12 即完成 | 杀（5；T06-facts-then-help、unit-T06） |
| M6 | TUT-08 未读即完成（`if true`） | 杀（22；含 T08-real、unit-T08） |
| M7 | TUT-08 发免费资源：seen_help 候选加 100 C | 杀（5；T08-real、ui-T08、T06、unit-T08 隔离） |
| M8 | 旧设备 L 计入：upgrade 候选里任何 L≥1 即 upgrade_seen | 杀（1；unit-T03-upgrade，r2 新增边界） |
| M9 | 去掉 T1-01 已研究检查 | 杀（1；unit-T03-upgrade） |
| M10 | 无产出也 rp_seen（只看余额） | 杀（3；T03-no-production、unit-T03-rp） |
| M11 | TUT-06 一个时段即可 | 杀（3；T06-one-phase、unit-T06） |
| M12 | `_land_use` 不跳过未移动的设备 | **存活（等价）** |

等价说明（M12，推断）：已标记包的格子只能在购入（标记）之后被占用；而任何占用都来自 build／move／layout_apply 候选，该候选本身已因“新出现或移动”记下 expanded_used。旧档里无事实购入的包不在 land_marks 中，tick 不放置设备，新轮同时清空土地、设备与 facts。因此在可达状态中“不跳过未移动设备”不改变任何结果；保留跳过只是让谓词字面上与合同“后来真实 build/move/layout 改变落位”一致。

第一轮 `t2-mutations-20261022T0244Z/`（HEAD `f7cb6859`）：10/12 被杀，M8 与 M12 存活。M8 存活说明：可达的成功 upgrade 候选总有一台设备等级升高，测试未把“等级升高”与“任意 L≥1”分开；补了单元边界（只有旧 L1、无升级的 upgrade 候选不记）后 r2 杀死。第一轮保留作记录。

## 7. 未验证／未做

- 未做（按派工）：Help 正文其余部分、Settings、12 档矩阵、首次玩家观察、美术、经济／五 JSON／schema／合同。
- 未验证：Windows；物理 1920 显示器（1920×1080 只在离屏 SubViewport）；真实玩家能否理解 TUT-03..08 文案；长时间经营（只跑到数十秒；六阶段整轮未跑，合同也不要求）；离线恢复批里的 TUT-03..06 facts（入口与 TUT-01 相同、按每个实际步调用，但本片没有单独的恢复批用例——推断成立，未单测）；layout_apply 失败保存后 retry 的 TUT-04（命令路径的失败 retry 已测）。
- 未做：截图的人工美观审查；导览“定位”只到区域卡片，没有研究节点定位（H14 帮助自身仍有 `research.node/T1-00` 定位）。

## 8. 风险与建议（P1/P2/P3）

- **P1**：无。
- **P2-1**：H14 正文一句改动属 Help 范围（§2），因原句在本片后为假；请 PM 确认措辞或另派。
  - 状态更新（2026-10-22 T2-fix，review）：已按 PM §三 建议句收口（`2d358f78` 文案、`09fa2822` 精确断言），新受保护 run `run-20261022T031756Z-t2fix`（快照 `09fa2822`）final PASS；详见 `docs/verification/FT10-T2-fix.md`。待 PM 短确认／统筹终验。
- **P2-2**：早于 T2 已确认 H14 的存档会在下一次真实候选完成 TUT-08 并弹一次（§3 说明）。
- **P2-3**：五个旧 runner 的预期／参考变更（§4.2）需复核者独立确认没有掩盖回归。
- **P3-1**：`auto_enabled` 只认本轮开关事件（§3）。
- **P3-2**：phase_mask 每个真实 tick 写入 tutorial 容器（尺寸不变、只位或），已开的 world 每步 tutorial 字节可能变化；不进 forecast_key，不影响经营缓存（`operating_step.gd:171` 只哈希 t/币/RP/科技/fields/devices/救助）。
- 建议：PM 首验重点核 §3 谓词对合同 §5.2 的读法（特别是 rp_seen、auto_enabled、expanded_used 的“新出现或移动”）、§4.2 旧测试变更、P2-1。
