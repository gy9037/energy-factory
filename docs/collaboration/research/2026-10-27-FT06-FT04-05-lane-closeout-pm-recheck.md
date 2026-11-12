# FT-06 FT-04/05 lane 收口：PM 首验 P2 短复验（代理）

- 复验时间：2026-10-28 01:05–01:15 +0800
- 前次报告：`R/research/2026-10-27-FT06-FT04-05-lane-closeout-pm-review.md`（pass-with-limitations，P1=0，P2=2，P3=7）
- 复验对象：补证提交 `ba0d867c`（`ba0d867cd4eed27b2da0db4678c813df1a9233ec`，2026-10-28 01:06:19 +0800，父提交 `677747b7`；分支 `feature/ft0405-lane-closeout`；未 push：`git branch -r --contains ba0d867c` 输出为空）
- 路径约定：`P=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`，`R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
- 范围：只复验 P2 项，并检查 P3 文档修正是否落地。不重审整个 lane，不运行 Godot，不改 P，不 push 或 merge。本文件是唯一写入的仓库文件；另外，`combine` 的复算输出只写到系统临时目录。
- 审查者：Claude Opus（provider `concertcalendar`，model `claude-opus-5-5`），继续代理 PM（Codex）。**这不是 Codex/GPT 盲审**，代理原因与首验相同：GPT 模型额度为 `usage_limit_reached`。执行者是 Claude Sonnet 5，与审查者同属 Claude 家族，独立性有限。

---

## 1. 结论

**P2-1 已关闭，P2-2 已关闭** [已验证]。没有新的 P1 或 P2。

| 级别 | 首验 | 复验后 |
|---|---|---|
| P1 | 0 | 0 |
| P2 | 2 | **0**（P2-1、P2-2 均关闭） |
| P3 | 7 | 6 项已用文档订正；1 项（V03 第 203/204 行注释）按约定未改，登记为已知 P3。另新增 4 个轻微 P3（见 §6），都是文档措辞问题，不影响判断 |

**允许进入统筹终验** [已验证]。lane 仍是 **accepted-limited 候选**，这**不代表** FT-04/05 或 M2 已关闭。§7 列出的未验项继续保留。

---

## 2. 核对项 1：改动范围与 r4 证据身份 [已验证]

在 `P` 下执行的命令和实际结果如下：

```
$ git diff --name-only 677747b7..ba0d867c
docs/handoff/handoff-ft06-ft04-05-lane-closeout-20261027.md
docs/verification/FT06-FT04-05-lane-closeout.md
tests/formal/ft0405_closeout_prepare_r4.py

$ git diff --numstat 677747b7..ba0d867c
100  5   docs/handoff/handoff-ft06-ft04-05-lane-closeout-20261027.md
85   13  docs/verification/FT06-FT04-05-lane-closeout.md
111  1   tests/formal/ft0405_closeout_prepare_r4.py

$ git log -1 --format=%h -- tests/formal/ft05_v03_runner.gd
677747b7

$ shasum -a 256 tests/formal/ft05_v03_runner.gd
e10e2bb9af263f66f10ef387219768f190d5db848a7c92cdff0ae2e5445f7f3e
$ git show ba0d867c:tests/formal/ft05_v03_runner.gd | shasum -a 256
e10e2bb9af263f66f10ef387219768f190d5db848a7c92cdff0ae2e5445f7f3e

$ git diff --quiet 677747b7 ba0d867c -- docs/verification/evidence && echo evidence-unchanged
evidence-unchanged

$ git status --short --untracked-files=no
(空)
```

- 恰好改了 3 个文件，都是交接、报告和脚本。没有 `.gd`、`src/`、`assets/`、`content/` 或证据目录的改动。
- `ft05_v03_runner.gd` 最后一次被触碰仍是在 `677747b7`。工作树和 `ba0d867c` 中的原始 SHA 都是 `e10e2bb9…7f3e`，与 r4 overlay 的身份一致，所以 r4 证据身份没有失效。

---

## 3. 核对项 2：交接 r4 段与报告 §11.8/§11.9 → **P2-1 关闭** [已验证]

`P/docs/handoff/handoff-ft06-ft04-05-lane-closeout-20261027.md` 现在是 181 行，第 94 行起是 `## r4 增量修复`。

| 要求 | 位置 | 结果 |
|---|---|---|
| `677747b7`，父 `f62fd71d` | 第 101–102 行（还写了祖先链 `f62fd71d → 5ae3b8b2 → e66f5e66`） | ✅ |
| r4 run 路径 | 第 111 行 `docs/verification/evidence/ft06/run-20261027T143225Z-ft0405-closeout-r4/` | ✅ |
| 7 个 job 结果 | 第 113–123 行的表：v03load 100/0、v03demo 45/0、v03reject 172/0、v03reopen 19/0、s1v09afford 43/0、v09mafford 12/0、v09pump 10/0，与首验 §3.3 一致 | ✅ |
| 3 个 parse | 第 125 行：parse-v03、parse-s1job、parse-v09 均为 `PASS (compile only)` | ✅ |
| combined 56/56（46+10） | 第 126–128 行：`pass:true`，r3 的 v03load FAIL 不 carry，overlap/missing/unexpected 均为空 | ✅ |
| protection 为 pass:true，并说明 mtime 局限 | 第 129–132 行 | ✅（措辞有一处小误，见 §6 P3-N1） |
| 未验项 | 第 155–166 行：Windows、首次玩家、性能、全量 rehash、K4a/K4b 以外、streak 逐 tick 未复算、203/204 注释 | ✅ |
| 建议 `accepted-limited` | 第 168–175 行，并写明"不代表 FT-04/05 / M2 关闭"，也说明了同家族代理的局限 | ✅ |
| 头部状态说明 | 第 3–7、12–15 行已改成"PM 首验由 Claude Opus 代理完成"，并指向 r4 段 | ✅ |

报告 `P/docs/verification/FT06-FT04-05-lane-closeout.md`（728 行）：
- §11.8（第 684–689 行）第 687 行现在指向交接文件的 `"## r4 增量修复" section`，并写出 `677747b7` 和父提交 `f62fd71d`。悬空引用已消除。✅
- §11.9（第 691–728 行）逐条记录了 P2-1、P2-2 的处置、P3 订正，以及第 203/204 行注释"明确不修"的理由。理由是：改这两行会改变 r4 overlay/source SHA，相当于不重跑就让已提交的 r4 run 失效。这个理由成立。第 726–728 行声明"not a closure declaration; coordinator final-review is still required"。✅

---

## 4. 核对项 3：`combine` 子命令与复算 → **P2-2 关闭** [已验证]

### 4.1 代码检查

`P/tests/formal/ft0405_closeout_prepare_r4.py`：

- 第 121 行起是 `elif sys.argv[1] == 'combine':`，参数为 `<r3-run-dir> <r4-run-dir> <out-dir>`。只读取 r3 的 `final-integrity-complete.json` 和各 result 文件，以及 r4 的 fresh result 文件；输出只写到 `out_dir`。
- `out_dir.mkdir(parents=True, exist_ok=False)` 不允许目录已存在，所以不会覆盖已提交的证据。我实测过：对同一目录第二次执行会报 `FileExistsError: [Errno 17] File exists`。
- 第 26–52 行把 JOBS/PARSES 成员写死在脚本里。我用 python 把它和 r4 driver `drivers/ft0405_run.py:33-62` 的表逐项比较：JOBS 47 项（runner 路径一致），PARSES 9 项，两者都是 `True`，共 56 项。r3 和 r4 driver 的第 33–62 行用 `diff` 比较也完全相同。
- fresh 集合是 7 个 job 加 3 个 parse（第 50–51 行）。`R3_FAIL_JOB='v03load'` 被排除在 carry 之外。

### 4.2 按文档命令实际运行（工作目录为 `P`）

```
$ OUT=/private/var/folders/bx/rfrw3l4x1sl0yhnx6vb1j63h0000gp/T/opencode/ft0405-recheck-combine-1793120857
$ python3 tests/formal/ft0405_closeout_prepare_r4.py combine \
    docs/verification/evidence/ft06/run-20261027T115604Z-ft0405-closeout-r3 \
    docs/verification/evidence/ft06/run-20261027T143225Z-ft0405-closeout-r4 \
    $OUT
{"pass": true, "carried_count": 46, "fresh_r4_count": 10, "pass_count": 56, "fail_count": 0}
rc=0
```

与 r4 已提交版本比较：

| 文件 | `json.load(新) == json.load(已提交)` | 字节比较 |
|---|---|---|
| `carried-results.json` | **True** | 新文件 20965 B，已提交 20964 B；`新 == 已提交 + b"\n"` 为 True |
| `combined-final-summary.json` | **True** | 新文件 3355 B，已提交 3354 B；`新 == 已提交 + b"\n"` 为 True |

- 唯一的字节差异是已提交文件末尾没有换行，脚本输出末尾多一个 `\n`。JSON 内容完全一致，和交接第 151 行的说明相符。
- 运行后 `git status --short --untracked-files=no` 仍为空，已提交证据没有被改动。

结论：combined/carried 现在可以用已入库的脚本复现。审计缺口已补上，**P2-2 关闭**。

---

## 5. 核对项 4：P3 文档修正落地情况 [已验证]

| 首验 P3 | 报告位置 | 结果 |
|---|---|---|
| P3-1 `.uid` 噪声 | §2 第 94–99 行 "Known noise"：说明是 Godot sidecar，并建议以后加入 `.gitignore`（本阶段不改仓库配置） | ✅ |
| P3-2 V03 第 203/204 行注释矛盾 | `tests/formal/ft05_v03_runner.gd:203-204` **未改**（"G1 surplus is wasted" 和 "no waste" 仍在）；已登记在报告 §11.9 第 719–724 行和交接第 164–166 行 | ✅ 按约定不改，作为已知 P3 |
| P3-3 §5.2/§5.5 计数 | 第 210–215 行改为 40 run PASS、54,339 checks、1 FAIL（v03load 93/8）、9 parse，共 50 entries；第 287–290 行把 "PASSED 7" 改为 **6** | ✅ |
| P3-4 "22" 与 "13" 的口径 | 第 273–280 行：22 来自 `R/research/2026-10-22-FT06-ft0405-migration-review.md:21`（r1/pre），13 是 r2 实测，两者是不同的量 | ✅ |
| P3-5 mtime 代理局限 | §11.9 第 715–717 行重申；交接第 129–132、159–161 行写明只覆盖已入库部分，未跟踪的旧证据未覆盖 | ✅ |
| P3-6 派单写的"5 文件" | 第 87–92 行：4 个 `.gd` 加 5 个新增 `.py` 工具 | ✅ |
| P3-7 §2 numstat 基准 | 第 58–64 行注明基准为 `5ae3b8b2`，相对 base `e66f5e66` 为 23/8/43/34 | ✅（数字核对见 §6 P3-N2） |

numstat 复算（`git diff --numstat e66f5e66..f62fd71d -- 'tests/formal/*.gd'`）：ft05_runner 21+2=23，s1_job 5+3=8，v03 40+3=43，v09 30+4=34，与报告数字一致。

---

## 6. 核对项 5：新问题

**没有新的 P1 或 P2。** 新发现的几项都是文档措辞问题，记为 P3，不阻断：

- **P3-N1 保护集措辞**：交接第 129–130 行写 `operating_step.gd`"不在保护集内，已声明为例外"。实测 r4 `protected-before.json` 共 1631 项，**包含** `src/formal/model/operating_step.gd`；`protected-reference.json` 的 `exceptions` 为 `["src/formal/model/operating_step.gd"]`，`preexisting_differences` 为 `[]`。实际情况是：它在保护集内，并被登记为例外；r4 prepare 时按已提交的修复版本重新取了基线，所以 0 改动。`pass:true` 的结论不受影响，只是措辞不准。
- **P3-N2 numstat 口径说明**：报告第 60 行把 23/8/43/34 称为"added/removed-line counts"，但它们其实是"新增+删除"的合计行数，第 66–71 行的 `--stat` 表同样是合计口径。数字没错，名称不精确。
- **P3-N3 交接内部小瑕疵**：
  - 第 14 行说 r4 段里有"PM 首验后"子节，实际标题是 `### P2-2 可复现性闭合`（第 134 行）；
  - 第 94 行时间写成 `23:xx`，是个占位符；
  - 报告 §11.9 第 715 行说"see inline fixes at §2, §5.2, §5.5 below"，但这些段落都在 §11.9 **上方**。
- **P3-N4 `combine` 有一个字段是常量**：`'depends_on_ft05_v03_runner': False` 是脚本里写死的常量，不是计算出来的。首验 §3.4 已用 grep 独立确认没有任何 `.gd` 引用 `ft05_v03_runner.gd`，所以这个值是对的，但脚本本身不会检查它。如果以后的 lane 复用这个脚本，应该改成按依赖实际计算。

这些 P3 可以在终验时登记，以后顺手修；不需要为它们再补提交。

---

## 7. 是否允许进入统筹终验

**允许**。仍然只是 **accepted-limited 候选**。

需要带入终验、不能被 56/56 掩盖的事项：
- 未验项：Windows、首次玩家体验、性能、未跟踪旧证据的全量 rehash、K4a/K4b 集合以外的回归；
- `a04_streak=17` 的逐 tick waste==0 没有逐帧复算，依赖在线实测加代码规则推断；
- 已知 P3：`ft05_v03_runner.gd:203-204` 注释矛盾，留到以后获准重跑时处理；以及 §6 的 4 个新 P3；
- 独立性局限：PM 首验和本复验都是 Claude Opus 代理完成，与执行者同属 Claude 家族，不是 Codex/GPT 盲审。GPT/Codex 额度恢复后，建议补一次异族复核。

本复验不关闭任务，不宣布 Ready，也不代表 FT-04/05 或 M2 关闭。

---

## 8. 复验局限

- 没有运行 Godot。对 r4 run 结果的判断沿用首验结论，本次只核对了文档引用的数字是否一致。
- 本次只复验 P2 和 P3 是否落地，没有重审 V03/V06 修复的逻辑。
- `combine` 复算依赖当前工作树里的 runner 文件 SHA。由于工作树对已跟踪文件是干净的，等同于 `ba0d867c`。
- 临时输出目录保留在 `/private/var/folders/bx/rfrw3l4x1sl0yhnx6vb1j63h0000gp/T/opencode/ft0405-recheck-combine-1793120857/`，在仓库之外。
