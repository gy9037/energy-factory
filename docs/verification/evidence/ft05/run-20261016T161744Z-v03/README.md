# FT-05 V03：真实 M1 档的加载、升级、维护、重开，以及版本拒绝

- 执行：Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-16。
- 依据：
  - 设计 v2 R3 表 F05-V03（`docs/FT05-recovery-design.md` 第 69 行）。
  - FT-02 §1.2 读取判定（`docs/FT-02-technical-proposal.md` 第 89–96 行）。
  - 统筹回执“按任务板与 V01–V09 映射继续推进”。
- **性质：这是执行者自测证据，不是验收结论。** 不自验收、不合入、不关任务。
- **结论：V03 不通过。**
  - M1 档的加载、升级、维护、退出和重开都通过。
  - 未来 schema、rules 或 content 不符的档都按规定拒绝。
  - **真实的 p3/p4 demo 存档不符合 §1.2**（见 §6 产品偏差）。没有改产品代码，待裁定。

## 1. 改动范围

- **产品代码：无改动。** wrapper 每次 overlay 都断言快照内以下 7 个文件与 `git show HEAD:`（8ab72ad）逐字节相同：
  - `session.gd`、`operating_step.gd`、`codec.gd`、`world_store.gd`、`formal_main.gd`；
  - `tests/formal/ft05_ref_noprune_step.gd`、`tests/formal/ft05_runner.gd`。
- **测试：** 新增 `tests/formal/ft05_v03_runner.gd`，583 行，最终 sha `09747c38…`。
  - 每个进程只跑一种模式，由 `--v03-mode=load|reopen|reject|demo` 指定。
  - 时钟都受控，只有 real-clock 追赶例用真实墙钟。
  - 操作经 `Session.submit` 和面板按钮的 `pressed` 信号进入，没有原生鼠标或键盘（原生输入属于 V08）。
  - 全文见 `drivers/ft05_v03_runner-under-test-v{1,2,3}.gd`。diff 见 `drivers/v03-runner-v1-to-v2.diff` 和 `drivers/v03-runner-v2-to-v3.diff`。
- **wrapper：** `drivers/v03_run.py`（sha `58f0b856…`），由 V06/V07 的 `v0607_run.py` 改编。新增两项：
  - `prepare`：只读复制输入并核对 hash。
  - `--prev=`：记录上一进程目录在重开前后的 hash。

## 2. 输入（`inputs/`，只读 0444，沙盒另外禁止写入）

| 文件 | 来源 | sha256 | 核对 |
|---|---|---|---|
| `m1/world-3.json` | `evidence/m1/run-20261015T093548Z/package/real-recovery/save/`，提交 4ea6900 | `596cefbc…` | 等于该 run 的 SHA256SUMS 行，也等于 HEAD blob |
| `m1/world-4.json` | 同上 | `4c12b872…` | 同上 |
| `m1/world-5.json` | 同上 | `b9e08479…` | 同上 |
| `demo/p4-save.json` | energy-factory-p5 仓（HEAD a5b291f）`docs/verification/evidence/p4/export-20261010T025401Z/save/save.json` | `f4d36739…` | 等于 HEAD blob；信封 `{checksum, payload}`，payload format `energy-factory-p4`，schema 5 |
| `demo/p3-save.json` | energy-factory 仓（HEAD 7efb25a）`docs/verification/evidence/p3/mac-20261009T005623Z/save/save.json` | `e43c4162…` | 同上；payload format `energy-factory-p3`，schema 4 |

- 清单在 `inputs/manifest.json`。
- 每次启动前后都核对 `inputs/`，结果在 `<label>-input-integrity.json`，12 次全部未变。
- runner 只在 `scratch/` 下对输入的再复制品上操作，每次复制都核对 hash。
- 每个模式结束时再核一次 M1 原件。
- 两个 demo 仓都只读，没有在其中运行或写入任何东西。

## 3. load（`load-v2`，73 项，0 失败）

**解码同一性（18 项）。** world-3/4/5 在 FT05 构建下都解码为 valid，标识为当前的 schema、rules、content 和 catalog。payload 和信封重编码后都与原字节逐字节相同，也都通过 `validate`。
- world-3：t 115，无任务。
- world-4：t 115，带离线任务 job 2。
- world-5：t 132，无任务。

**resume-job2。** 只放入 world-3/4，用 FT05 打开。job 2 续跑 17 tick，credit 17182 ms，提交出的 world-5 与 M1 归档的 world-5 **逐字节相同**，内存也与之相同。

**real-clock：真实墙钟，只跑一次。**
- 归档锚点距打开时 109,544,888 ms，约 30.4 h。
- job 3 按 8 h 上限计入：credit 28,800,000 ms，28,800 tick，截断 80,744,901 ms，没有丢 tick。截断量在“打开时距离减上限”的上下界内。
- 追赶本身耗时约 5.7 s，因此接着有 job 4（credit 5726 ms，5 tick）。
- 全部计入 tick 的经济状态等于纯模型（`OperatingStep` 在副本上跑）。t 和锚点精确，锚点不超前于 now。
- M1 的 G1 在 8 h 内正常耗尽：L0，`normal_expired`。

**m1-play：在真实主场景里继续玩 M1 world-5。** 主场景挂在窗口尺寸的 SubViewport 里，时钟固定在锚点上。

| 步骤 | 结果 |
|---|---|
| 打开 | ready，无提示；内存等于归档 world-5；打开时不写盘；锁属本进程 |
| 研究优先 200 tick | 等于模型；T1-01 研究完成 |
| 面板按钮升级 G1 0→1 | 显示确认；只存一次（seq 21），扣 288 C，`field_rev` +1，等于模型。过期的 L0 确认被拒，不扣钱、不存档；L2 需要 T4-01，拒绝时不存档 |
| 售电优先，跑到正常耗尽（273 tick，t 605） | 等于模型 |
| 面板按钮 L1 正常维修 | 只付一次 54 C；t 611 修好，保留等级；修理过程和修好后都等于模型 |
| 暂停 F01 3 秒后恢复 | 等于模型 |
| 打开自动维护 | 缺 T2-01（TECH_MISSING），被拒，不存档 |
| 7 个未保存 tick | 等于模型；退出前内存领先于检查点 |
| 完整退出（`Main._exit_tree` → `Session.shutdown`） | 最新代是退出提交 world-46（sha `d3d8dfb1…`，t 621），去掉 seq 后等于退出前内存；锁已释放；无隔离文件、无 pending；目录剩 world-44/45/46 |

load-v1 与 load-v2 是两个独立进程，最终的 world-46 sha 相同。

## 4. reopen（`reopen-v2`，19 项，0 失败）

- **新进程**：PID 32763，上一进程是 31971。读取 `load-v2/result.json`，上一进程 0 失败。
- 上一进程没有留下锁。最新代自退出后未被改动：`reopen-v2-prev-dir-before.json` 记录了 world-44/45/46 的 hash，与 load 记录一致。打开后 payload 等于退出提交。
- **受控间隔 30.5 s**：
  - job 3 credit 30500 ms，30 tick，经济状态等于纯模型 30 s。
  - t +30，锚点 +30000，余下的 500 ms 保留。
  - 短离线结果不自动弹出，可以手动查看。
- 升级和科技都已持久化。过期的 L0 确认被拒，不存档。
- 退出提交等于内存（world-49），锁已释放，无隔离文件。
- **注意：** reopen 打开的就是 load 的同一个存档根，所以 `load-v2/scratch/m1-play` 现在是 world-47/48/49。load 结束时的状态见 `reopen-v2-prev-dir-before.json` 和 `load-v2/result.json`。`load-v1` 目录同样被 `reopen-v1` 改写过。

## 5. reject（`reject-v1`，172 项，0 失败）

**变体的构造：**
- 从 M1 world-5 的 payload 文本做唯一替换：`"seq":5,` 改为 6，再替换下列字段之一，然后重新算信封 sha。runner 先断言被替换的串各只出现一次。
  - schema 1 → 2；
  - rules → `formal-f1-rules-2`；
  - content → `formal-f1-content-1.0.1`；
  - `catalog_sha256` → 全零。
- `Codec.decode` 的分类：schema 2 为 future，其余三个为 mismatch。

**每例连续打开两次，判据相同：**
- state 为 blocked；message 和 note 写明文件名和原因；主场景的阻断视图显示原因。
- 建造、新轮、重试分别返回 READ_ONLY、READ_ONLY、NOTHING_TO_RETRY。
- 时间不走，内存为空；打开期间除锁以外不写任何东西。
- 退出后每个文件逐字节不变：没有隔离、没有新代、没有锁，没有迁移或清理。

| 例 | 位置 | 观察到的 message / note |
|---|---|---|
| future schema 2 | M1 之上作为 world-6；单独存在 | 存档来自更新版本，原文件已保留 / `world-6.json：存档来自更新版本（schema 2），原文件已保留` |
| rules-2 | M1 之上；单独存在 | 存档的规则或内容版本不符，原文件已保留 / `world-6.json：规则或内容版本不符，原文件已保留` |
| content 1.0.1 | M1 之上 | 同上 |
| catalog 全零 | M1 之上 | 同上 |

**对照组：** 把真实 p4 payload 改造成 codec 能识别为 demo 的两种形状。这一组只说明 codec 的 demo 分支本身可用，不代表真实 demo 档。
- `rewrap`：放进正式信封 `{payload, sha256}`，作为 M1 之上的 world-6。
  - 结果：ready，“已加载存档”，载入 M1 world-5。提示 `world-6.json 是旧 demo 存档，正式测试版不读取（未改动）`。
  - 在其上提交一条命令得到 world-7。demo 字节和 M1 world-5 都不变。
  - 按 seq 窗口清理后剩 5、6、7。
- `top`：p4 信封顶层加 `format`，单独作为 world-1。
  - 结果：ready，“新档已创建”，有同样的 demo 提示。
  - 新档 world-2 写在 demo 旁边，demo 不变，无隔离。第二次打开时为“已加载存档”。

## 6. demo（`demo-v1`，45 项，**20 失败**）：产品偏差

**真实档的分类。** p3/p4 存档的信封键是 `["checksum","payload"]`，payload 是字符串，其中 format 为 `energy-factory-p3` / `energy-factory-p4`。`Codec.decode` 对这两个档都返回 **`invalid`，原因“信封结构不符”**，而 FT-02 §1.2 要求的是 `demo`。

原因在 `src/formal/save/codec.gd`：
- 第 47 行只检查信封**顶层**的 `format`。
- 第 49–50 行要求信封恰好是 `{payload, sha256}`，否则直接判 invalid。
- 第 57 行才检查 payload 里的 format。

因此真实 demo 的 `{checksum, payload}` 信封走不到 payload 的 format 检查，§1.2 的 demo 那一行只有对照组那种合成形状才能触发。

| 例 | 观察到的结果 | §1.2 要求 |
|---|---|---|
| p4 以原名 `save.json` 放进空根 | ready，“新档已创建”，**无提示**；新建 world-1；demo 不变，无隔离 | 通过（`world-<seq>.json` 以外的文件不读，见裁定点 2） |
| p4 作为 `world-1.json`，空根 | **blocked**，“存档全部无效，原文件全部保留”；note：`world-1.json 无效：信封结构不符`；不新建档，**无法开始游戏**；文件不变 | 应提示 demo、不当作损坏，并照常新建正式档 |
| p3 作为 `world-1.json`，空根 | 同上 | 同上 |
| p4 作为 `world-6.json`，在 M1 之上 | ready，“**已从上一份存档恢复**”（world-5）；note 判为无效，并且**已隔离**：`world-6.json` 被移到 `quarantine/world-6.json.q-<ms>-0` | 应提示 demo，不改、不移动、不隔离，照常载入 world-5 |
| p3 作为 `world-6.json`，在 M1 之上 | 同上 | 同上 |

- 被隔离的两份文件已核对，与输入逐字节相同（`f4d36739…`、`e43c4162…`），说明只是移动，内容没改。
- demo-04/05 中 M1 world-3/4/5 的副本，以及结束时的 M1 原件 hash，都未变。

**影响范围：**
- 正式版用新的目录名（FT-02 第 863 行），旧 demo 目录在构造上不会被触及。
- 只有玩家把 demo 档手动复制进正式存档根，**并且**改名为 `world-<seq>.json`，才会出现上表后四种情况。实际风险低。
- 但这四种情况的结果与 §1.2 的“不移动、不隔离、不当作损坏”直接相反：一种把文件移走，一种挡住整个开局。

**按 STOP 处理：** 保留现场，没有改 codec，也没有放宽检查。runner 的判据按 §1.2 原文写，每条判据旁都记录了观察值（`demo-v1/result.json` 的 `records.cases` 和 `records.classify`）。

## 7. 输入、隔离与运行

- **源快照：** `git archive 8ab72ad -- project.godot formal_main.tscn src/formal content assets/formal tests/formal` 导出到 `source/`，加上 runner overlay，共 467 个文件，sha256 见 `fixed-input.json`。`source/` 不提交。
- **overlay 历史：** v1 `b1cc1a1d`，v2 `5621e9fa`，v3 `09747c38`。v3 与工作树中的 runner 逐字节相同。
- **引擎与启动：**
  - Godot 4.7.2.stable.official.ed1daf0bf，用真实路径，sha `c7cccbf8…`。
  - 经 3dc7983 的 FT-02 launch guard 启动（`drivers/launch_guard.py`，sha `9c969b4d…`）。
- **沙盒与 HOME：**
  - sandbox-exec 配置与 V05/V06 相同，另外禁止写入 `inputs/`。
  - HOME canary 读、写都被拒，标记文件未变。
  - 默认存档根只比对元数据，不读内容，每次前后都相同。
- **每次启动：**
  - 前后都过进程门，25 个门全部 clear，没有终止任何进程；单引擎串行。
  - 快照完整性和 `inputs/` 都不变。
  - stderr 只有 parse-v03 v1 非空。

| label | overlay | 结果 | 检查 | 墙钟 s | 说明 |
|---|---|---|---|---|---|
| prepare | — | PASS | — | — | 输入复制与 hash |
| parse-v03 | v1 | **FAIL；STOP** | — | 0.6 | 偏差 1 |
| parse-v03-v2 | v2 | PASS | — | 1.1 | |
| load-v1 | v2 | PASS | 73，0 失败 | 14.0 | |
| reopen-v1 | v2 | **FAIL；STOP** | 19，1 失败 | 1.2 | 偏差 2 |
| load-v2 | v3 | PASS | 73，0 失败 | 13.4 | |
| reopen-v2 | v3 | PASS | 19，0 失败 | 1.4 | |
| reject-v1 | v3 | PASS | 172，0 失败 | 1.5 | |
| demo-v1 | v3 | **NOT PASS；STOP** | 45，20 失败 | 1.2 | §6 产品偏差 |
| reg-ft05 | v3 | PASS | 2409，0 失败 | 91.6 | 下注 |
| reg-ft04m | v3 | PASS | 258，0 失败 | 18.2 | 下注 |
| reg-ft04s | v3 | PASS | 176，0 失败 | 12.6 | 下注 |
| reg-m1 | v3 | PASS | 754，0 失败 | 3.9 | 下注 |

注：四个回归的检查名称、顺序和结果，与 V06/V07 运行中对应的 `ft05-v0607-v2`、`reg-ft04m`、`reg-ft04s`、`reg-m1` 完全相同。

**偏差（测试侧）：**
1. **parse-v03 v1：** 有两处错误，见 `parse-v03-stderr.txt`。STOP，现场保留，只做了下面两处改名或加类型，然后 reoverlay v2。
   - helper 名 `seed` 与 GDScript 内置函数冲突，改名为 `seed_dir`。
   - `var fee :=` 无法推断类型，改为 `var fee: int =`。
2. **reopen-v1：** 只有 1 项失败，是测试写错了：上一进程 result.json 里的 `failures` 经 JSON 解析成了浮点 0.0，与整数 0 比较不等。其余 18 项都通过（job 3、credit 30500、30 tick、退出 world-49）。
   - 只在该处加了 `int()`，然后 reoverlay v3。没有放宽检查。
   - 因为 reopen-v1 已改写了 load-v1 的目录，所以先跑新的 load-v2，再跑 reopen-v2。
3. 另有一次 reopen 调用：路径变量在 shell 里展开为空，wrapper 在启动引擎前就报错退出，没有生成任何产物。之后改用字面路径。

## 8. 未做与限制

- 只跑了 headless：主场景挂在 SubViewport 中，`pressed` 信号驱动。没有导出包，没有原生输入，也没有截图。这些属于 V08。
- “完整退出”是 runner 进程结束时经 `Main._exit_tree` → `Session.shutdown` 退出，不是关闭真实窗口。
- real-clock 只有一个样本（约 30.4 h 的间隔）。重开用的是受控的 30.5 s，没有做真实墙钟重开。
- 未来 schema 和 rules/content 不符的档都由 M1 world-5 的文本替换得到，不是真实的新版本构建（目前没有这样的构建）。content 不符和 catalog 不符只跑了“在 M1 之上”，没有跑“单独存在”。
- demo 只核对了 p3、p4 两份真实归档。p0–p2 的信封形状没有查。
- FT-02 第 538 行“导入 demo 存档按 §1.2 拒绝”：`src/formal` 中目前没有导入功能，未测。
- seq 窗口：demo 或无效文件占用 seq 时，清理按 FT-02 §9.2 第 6 步（删除 k < n−2）进行，健康代实际只剩 2 代（对照组里剩 5、7）。实现与规格一致，这里只做记录。

## 9. 需统筹裁定

1. **真实 demo 信封（产品偏差，阻塞 V03 通过）。** `{checksum, payload}` 的 p3/p4 档被判为无效：
   - 在空根中作为 `world-N`：整个开局被挡住。
   - 在有效代之上：被隔离。

   可选方案：
   - **A（建议）：** 在 `codec.gd` 中、`{payload, sha256}` 结构检查之前，识别 `{checksum, payload}` 信封，且 payload 是字符串、解析后 format 属于 p0–p4，就判为 `demo`。是否先核 checksum，以及是否同时覆盖 p0–p2 的形状，请一并裁定。改动只在 codec，配套 runner 用例已经写好（`demo` 模式），预期会转为通过。
   - **B：** 维持现状，修订 §1.2：改了名的真实 demo 档按损坏处理。
2. **原名 `save.json` 静默忽略。** 正式版只读 `world-<seq>.json`，demo 档以原名放入时既不提示也不改动。是否需要按 §1.2 的“明确提示”扫描并提示？现状不读、不动、不提示，判据按“不读”写。
3. 已列的裁定点继续有效，没有变化：
   - V09 长阻塞和 Q2/Q3/Q4/Q6；
   - can_afford 的理由差异；
   - 1440/1441 计数夹具；
   - 升级崩溃的语义；
   - 变异对照；
   - F05-O01 隔离路径。
