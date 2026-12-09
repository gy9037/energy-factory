# FT04/05 lane closeout — 最终交接（2026-10-27，r3 收尾 + r4 增量修复）

执行者 Claude（subagent），本会话；统筹 OpenCode（`ses_e82f7c96affe17Vc7rtK159FTe`）。r3 时点曾计划
由 opencode `concertcalendar/gpt-6-astra` 做 PM 首验；因 Codex/GPT 额度持续 `usage_limit_reached`，
PM 首验实际由 Claude Opus（provider `concertcalendar`，model `claude-opus-5-5`）代理完成，见
`R/research/2026-10-27-FT06-FT04-05-lane-closeout-pm-review.md`（结论 pass-with-limitations，
P1=0/P2=2，均已在 r4 段处理）。不自我验收、不 push/PR/merge。

根目录 `P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`。
分支 `feature/ft0405-lane-closeout`，base `e66f5e6641d5e30055b72a03c5324ab43b4a6aa5`。

**本文件分两段：r3 段（§最终状态 r3 … 下方到"r4 增量修复"之前）为 2026-10-27 22:00–22:10 写就的原始
交接，原样保留，不回改；r4 段（"## r4 增量修复"起）记录在 r3 之上的新授权增量修复、rerun 与新 commit
`677747b7`，并在其内新增"PM 首验后"子节，记录 2026-10-28 对 PM 首验 P2-1/P2-2/P3 的 docs/tools-only
处理（本节即是 P2-1 要求的"r4 段"）。两段都不回改彼此正文。**

r3 HEAD（仅 test 提交）`5ae3b8b2cd5640f2a11b88734cad2cdb456465c5`；r3 恢复 19:56 开始，20:56 一小时
检查点已交，22:00–22:10 写最终报告，硬上限 22:56（Asia/Shanghai）。

## 最终状态（r3 时点）：**blocked**（非 review/accepted-limited，更非全绿）

## 已做（本会话）

1. 独立复核 V06 根因（直接读 `session.gd:306`、`progress.gd`），确认工作树中已有的 V06 修复
   （`ft05_runner.gd` `transactions_v06()` upgrade 分支补 `ProgressF5.advance_candidate(...)`）
   与派单规格完全一致：不排除 achievements/tutorial/fields[].ach，不放宽断言，未碰
   `progress.gd`/`commands.gd`/`session.gd`。本会话**唯一的编辑动作**就是确认这段已存在的代码，
   未对其做进一步修改。
2. 新建 r3 run 根 `docs/verification/evidence/ft06/run-20261027T115604Z-ft0405-closeout-r3/`：
   复制 r2 的 `drivers/`（仅改 watchdog 截止时间为 `2026-10-27T22:20:00+08:00`），新建
   `overlay.json`（5 文件当前 SHA，仅 `ft05_runner.gd` 因 V06 修复与 r2 不同），新建
   `fixed-input.json`（未复用 r2）。`prepare HEAD` PASS：产品对 base diff 为空，产品对 HEAD/overlay
   唯一例外为 `operating_step.gd`，无非 `.uid` 未跟踪产品文件。
3. 先单独跑 `ft05`：**PASS，2642 checks / 0 failures**（r2 失败时为 2641/1）—— V06 确认修复。
4. 按 r2 顺序跑完整矩阵 + 全部 13 个（非派单所称 22 个，见报告 §5.5 的测量订正）此前 NOT RUN 任务。
   **50 个任务 PASS（9 parse + 41 model/session job，0 failures），1 个任务 FAIL
   （`v03load`，8 failures），6 个任务因此停跑未执行**
   （`s1v09afford`、`v03demo`、`v03reject`、`v03reopen`、`v09mafford`、`v09pump`）。
5. **新发现、本会话未授权修复的真实缺陷**：`v03load` 失败的 8 条全部指向
   `tests/formal/ft05_v03_runner.gd` 的 V03 model reference 与 V06 同源的保真缺口——
   `upgrade`/`repair`/pause/unsaved-tail/resume 路径下 model 侧未补 command 进度事实
   （`a04_streak`、`tutorial.facts.upgrade_seen`、`tutorial.completed` 不一致）。此文件不在本次派单
   授权编辑范围内（只授权 `ft05_runner.gd` 的 V06 upgrade 分支）。按派单"根因不同则停并报
   blocked，不扩范围"的明确要求，**未修复**，矩阵在此正确停止，未删除/覆盖任何失败证据。
6. 重新实测 `protection`（非预计数量）：1631 个受保护文件实测 0 变化（唯一已知例外
   `operating_step.gd`，即本次唯一授权产品改动）；旧证据检查因 398k+ 文件全量 rehash 超时，改用
   mtime 代理法（排除 r3 自身目录及其 HOME-canary 兄弟目录后，0 文件被修改）并在报告中明确声明此
   方法局限；input integrity / HOME canary / process gate 均实测 PASS。
7. 澄清 r2 的 `protection-result.json` "FAIL" 标签实为 `final` 门禁对因 `ft05` 提前 STOP 而缺失的
   结果键的默认回退字符串，并非保护被重判失败；r2 实际 `protection-result.json` 内容是 PASS 形态
   （1631/0 diff）。r3 已独立重测，不依赖这一澄清本身。
8. 写正式报告 `P/docs/verification/FT06-FT04-05-lane-closeout.md`（含身份表、产品/测试 diff、V06
   根因与修复、全部 50 PASS 任务逐项 checks/failures、`v03load` 失败全文 8 条、6 个 NOT RUN 列表、
   NOT-RUN 计数订正说明、r2→r3 差异、run manifest/SHA、保护实测结果、未验证项列表）。

## 未完成 / 阻塞

- **`v03load` 真实失败，8 条断言失败**，根因是 V03 model reference 的进度保真缺口（与 V06 同构，
  但在不同文件、不同命令路径），本会话无权限修复。这是把最终状态定为 `blocked` 而非
  `review`/`accepted-limited` 的直接原因。
- 6 个任务因矩阵在 `v03load` 处停跑而未执行：`s1v09afford`、`v03demo`、`v03reject`、`v03reopen`、
  `v09mafford`、`v09pump`。`v03demo`/`v03reject`/`v03reopen` 与失败的 `v03load` 同属 V03 家族，应
  视为高风险、未验证，而非假定会通过。
- Windows / 首次玩家 / 性能验证均未执行，未声称通过。
- 全量（内容哈希）旧证据 rehash 未执行（398k+ 文件超时），以 mtime 代理法替代，报告中已明确声明
  为方法局限。

## Run 产物与证据根

- `docs/verification/evidence/ft06/run-20261027T115604Z-ft0405-closeout-r3/`（本会话新建，当前
  run 根；未覆盖/删除 r2 或更早证据）。
- `docs/verification/evidence/ft06/run-20261027T032500Z-ft0405-closeout-r2/`（上一轮，只读，未改动）。
- 正式报告：`P/docs/verification/FT06-FT04-05-lane-closeout.md`。

## 建议下一步

1. 另开独立授权任务，专门修复 `tests/formal/ft05_v03_runner.gd` 的 model reference（大概率是对
   `repair`/`field_switch`/pause/resume 路径补 `advance_candidate` command-kind 事实，与 V06 修复
   同一模式），不在本 lane 范围内顺带做。
2. 该修复落地后，重跑 `v03load`、`v03demo`、`v03reject`、`v03reopen` 及剩余 6 个 NOT RUN 任务，
   产出 r4（或更新版本）证据，才能谈 FT-04/05 矩阵全绿。
3. 本会话后续动作：提交当前候选（V06 修复确认 + r3 证据 + 本报告 + 本交接）到
   `feature/ft0405-lane-closeout`（不 push/PR/merge），记录 commit SHA 并交 PM 首验。验收路径按
   派单 §五：执行者交 review → PM 首验 → 统筹终验；本 lane 的"接受"范围到此为止，不代表 FT-04/05
   全绿、不代表 M2 关闭。

## 模型/会话（r3 时点）

执行模型：Claude（harness 标注 "Claude Sonnet 5"，provider `concertcalendar`，model id
`claude-sonnet-5`）。Session ID 未由工具显式提供给执行者本身；统筹会话 ID 见上。

---

## r4 增量修复（本次新增，2026-10-27 22:15–23:xx Asia/Shanghai）

授权：`R/tasks/FT0405-LANE-CLOSEOUT-resume-20261027.md` §六（"second resume"）。不改 r3 已入库证据，
只在其上做新授权的增量修复、rerun 与新 commit；不自我验收、不 push/PR/merge。

### r4 提交

- HEAD `677747b7`（2026-10-27 23:06 +0800），父提交 `f62fd71d`（r3 HEAD，22:04，未被 amend），祖先链
  `f62fd71d` → `5ae3b8b2` → `e66f5e66`。
- 产品 diff（相对 r3 HEAD）：无，`f62fd71d` 已携带唯一授权产品改动
  （`src/formal/model/operating_step.gd` forecast_key，+4/−1）；r4 本身零产品改动。
- 测试 diff（相对 r3 HEAD）：仅 `tests/formal/ft05_v03_runner.gd`
  （`791102e5…` → `e10e2bb9…`，详见报告 §11.1 的两处修复：`a04_streak` 0→17、`upgrade`/`repair`/
  pause/unsaved-tail 路径补 `ProgressV03.advance_candidate` command-kind 事实）。

### r4 run 证据

- Run 根：`docs/verification/evidence/ft06/run-20261027T143225Z-ft0405-closeout-r4/`（新建，未复用/
  覆盖 r3 的 run 目录）。
- 本 run 重跑 7 个任务 + 3 个 parse（即 r3 停跑/失败遗留的全部 7 项，见 r3 段"未完成/阻塞"）：

  | 任务 | checks/failures |
  |---|---|
  | v03load | 100/0 |
  | v03demo | 45/0 |
  | v03reject | 172/0 |
  | v03reopen | 19/0 |
  | s1v09afford | 43/0 |
  | v09mafford | 12/0 |
  | v09pump | 10/0 |

  3 个 parse（parse-v03、parse-s1job、parse-v09）均 `PASS (compile only)`。
- `combined-final-summary.json`：`pass:true`，56/56（46 项从 r3 `final-integrity-complete.json` carry
  过来，10 项本 run 新跑；r3 的 `v03load` FAIL 槽位不被 carry，由本 run 的新鲜 `v03load` 结果取代）。
  carried/fresh 两集合的 overlap、missing、unexpected 均为空。
- `protection-result.json`：`pass:true`，1631 个受保护文件实测 0 改动（唯一授权产品改动
  `operating_step.gd` 不在保护集内，已声明为例外）。旧证据检查仍是 mtime 代理法（非全量内容哈希，
  因 398k+ 文件全量 rehash 在交互环境下不现实），已在报告与 `old-evidence-mtime-check.json` 中声明
  为方法局限；r3/r4 已入库证据之外的未跟踪旧证据不在覆盖范围内。

### P2-2 可复现性闭合（本次 docs/tools-only 补充）

PM 首验（`R/research/2026-10-27-FT06-FT04-05-lane-closeout-pm-review.md` P2-2）指出
`combined-final-summary.json`/`carried-results.json` 当时没有入库的生成脚本。本次已在
`P/tests/formal/ft0405_closeout_prepare_r4.py` 新增 `combine` 子命令，纯只读地从 r3/r4 run 目录
+ 当前工作树 runner 文件重新计算这两个文件，不改动、不覆盖任何已入库证据。

可复算命令（输出到临时目录，不写回已入库证据）：

```
python3 tests/formal/ft0405_closeout_prepare_r4.py combine \
  docs/verification/evidence/ft06/run-20261027T115604Z-ft0405-closeout-r3 \
  docs/verification/evidence/ft06/run-20261027T143225Z-ft0405-closeout-r4 \
  <临时输出目录>
```

执行结果：`carried-results.json` 与 `combined-final-summary.json` 两个文件的内容（JSON 对象逐字段比较）
与已入库版本**完全一致**（`json.load(a) == json.load(b)` 为 `True`；唯一差异是末尾换行符，内容字节不受
影响）。即 PM 独立重算得到的"数值正确"结论现在有了可复现的入库脚本支撑，不再只依赖审查者的一次性
手算。

### 未验项（不得被 56/56 或"全绿"掩盖）

- Windows 平台运行；
- 首次玩家体验；
- 性能；
- 全量（内容哈希）旧证据 rehash（PM 首验已补做 r2/r3/r4 已入库部分的 git blob 重哈希，
  2789/2999/1918 个文件 0 mismatch/0 missing，但未跟踪的旧证据仍未覆盖）；
- K4a/K4b 集合以外的回归，不在本 lane 范围内；
- `v03 a04_streak=17` 的逐 tick waste==0 没有逐帧复算，依赖在线实测 + 代码规则推断（PM 首验 §3.3）；
- `tests/formal/ft05_v03_runner.gd` 第 203/204 行注释矛盾（"G1 surplus is wasted" vs "no waste"），
  已知 P3 遗留，不影响行为，修复需要改动该测试文件、从而改变 r4 overlay/source SHA，因此**本次
  docs/tools-only 修复明确不碰这两行**，留待未来一次允许 rerun 的授权窗口处理。

### 建议当前状态

**accepted-limited**（待统筹终验最终复核；不代表 FT-04/05 / M2 关闭）。依据：PM 首验
（`R/research/2026-10-27-FT06-FT04-05-lane-closeout-pm-review.md`）结论为 pass-with-limitations，
P1=0，P2=2（本次均已处理：P2-1 即本 r4 段 + 报告 §11.8 落点；P2-2 即上面的 `combine` 子命令），
P3=7（6 项为文档/口径类，已在报告中订正；1 项为 `ft05_v03_runner.gd:203-204` 注释矛盾，按上述原因
不在本次修复，已登记为已知遗留）。PM 首验本身由 Claude Opus 代理完成（与执行者同属 Claude 家族），
统筹终验时应将这一点作为独立性局限纳入考量；GPT/Codex 额度恢复后可补一次异族复核。

### 模型/会话（r4 段）

执行模型：Claude（harness 标注 "Claude Sonnet 5"，provider `concertcalendar`，model id
`claude-sonnet-5`），与 r3 段同一执行者自述、不同 session。本次 docs/tools-only 修复用户授权依据：
PM 首验报告 §4"是否允许进入统筹终验"第 1 条建议（"执行者先补一个 docs/tools-only 提交"）。
