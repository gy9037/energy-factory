# FT05-IR-03：真实 demo 信封识别修复与真实输入证据

- **执行：** Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-17。
- **依据：**
  - 独立复核 `research/2026-10-17-FT05-independent-review.md` §FT05-IR-03 及其完成判据：按已锁合同识别真实历史信封；修复要用真实输入核对分类、原位保留、正式代选择和提示，不能只测合成重包形状。
  - FT-02 §1.2（`docs/FT-02-technical-proposal.md:93`）：`format` 属于 `energy-factory-p0/p1/p2/p3/p4` 时，明确提示“这是旧 demo 存档，正式测试版不读取”；不改、不移动、不隔离该文件，也不当作损坏。
  - V03 证据 `run-20261016T161744Z-v03/README.md` §6（demo 45 项 / 20 失败，按 STOP 处理）及 §9 裁定点 1 的方案 A。
- **性质：** 执行者自测证据，不是验收结论。不自验收、不合入、不关任务。V03 能否据此记为通过，由复验决定。
- **结论：** `drivers/ir03_seq.sh` 全部 PASS，结果为 `ALL PASS`。
  - V03 四个模式都在真实输入上运行，全部 0 失败：
    - demo 45/0（修复前 45/20）
    - reject 172/0
    - load 73/0
    - reopen 19/0
  - 6 个回归 runner 全部 0 失败。

## 1. 产品改动（提交 7abd844，在 c1f263d 之上）

**codec.gd。** 顶层 `format` 检查之后，新增一个分支：
- 适用条件：信封恰为 `{checksum: 字符串, payload: 字符串}`，payload 能解析为 JSON 对象，且其 `format` 属于 `DEMO_FORMATS`（p0–p4）。
- 结果：判为 `demo`，原因“旧 demo 存档”。
- 只看 payload 里的 format，不核 checksum。demo 档本来就不读取，checksum 错不应让它变成“损坏”（§1.2 写明“也不当作损坏”）。
- 静默解析。payload 不是 JSON 时，照旧走到后面的结构检查，判为 `invalid`。
- 正式信封仍然只认 `{payload, sha256}`。正式 payload 装在 `{payload, checksum}` 里时判为 `invalid`，不会被当成 demo 放行。

**world_store.gd 不用改。** `demo` 分支早已存在：
- `world_store.gd:227-228`：只加一条提示“`<文件名>` 是旧 demo 存档，正式测试版不读取（未改动）”。不进入 invalid 列表，因此不会隔离，也不会触发“已从上一份存档恢复”。
- `world_store.gd:192`：demo 文件名中的编号计入 `seq_hw`，下一个正式代写在它之上，不会覆盖它。本次 world-1 的用例在运行中证实了这一点：新档是 world-2。
- `world_store.gd:224`、`:383-387`：清理旧代只处理 `good_seqs`，也就是有效的正式代，因此 demo 文件永远不会被删除。这一条是代码阅读，本次没有构造多次提交的运行。

**ft03_model_runner.gd 新增 8 个 codec 用例（397/0）。**
- p0–p4 各一个 `{payload, checksum}` 信封，均判为 demo；
- checksum 错误时仍为 demo，不当作损坏；
- 正式 payload 装在 `{payload, checksum}` 信封里，判为 invalid；
- payload 不是 JSON，判为 invalid。

**历史信封形状（只读核对两个 demo 仓的源码，没有在其中运行或写入）。**
- p0–p2：energy-factory 仓 `src/save_store.gd`，见 30a2e12（p0）和 0d3f2cf（p1）；p2 由 `p2_main.gd:30` 复用同一个 Store。p3/p4：`src/p3_store.gd:88`。p5 视觉 demo（energy-factory-p5 仓 a5b291f）由 `p4_session.gd:5` 写入 format `energy-factory-p4`。
- 以上全部写成 `{"payload": text, "checksum": sha256(text)}`，format 在 payload 内。
- 所以新分支覆盖的是所有历史写入方的同一种形状。
- 但两个仓都只归档了 p3/p4 的存档文件（`git ls-files` 中没有 p0–p2 的 `save.json`），p0–p2 只有上述合成的 codec 用例。

## 2. 真实输入

| 输入 | 来源 | sha256 | 核对 |
|---|---|---|---|
| `demo/p4-save.json` | energy-factory-p5 仓 a5b291f `docs/verification/evidence/p4/export-20261010T025401Z/save/save.json` | `f4d36739…` | 等于本仓 HEAD blob、V03 manifest 和复核者 manifest |
| `demo/p3-save.json` | energy-factory 仓 7efb25a `docs/verification/evidence/p3/mac-20261009T005623Z/save/save.json` | `e43c4162…` | 同上 |
| `m1/world-3/4/5.json` | M1 归档（同 V03） | `596cefbc…` / `4c12b872…` / `b9e08479…` | 同上 |

- 输入从已提交的 `run-20261016T161744Z-v03/inputs` 复制而来，逐个与上表三处来源比对，记录在 `input-provenance.json`。
- 复制后设为 0444，sandbox 拒绝写 `inputs/`。每个标签结束后都重新核对（`<label>-input-integrity.json`，10 个全部 `unchanged: true`）。
- 修复前对照 `reviewer-v03-demo-prefix-result.json`（sha `326b2bc9…`）：复核者的 v03-demo 原始结果，45 项 / 20 失败。它与本仓 `run-20261016T161744Z-v03/demo-v1` 的 45/20 相同。

## 3. demo 模式：修复前后对照

**分类**（`v03-demo/result.json` 的 `records.classify`）：

| 档 | 信封键 | payload format / schema | 修复前 | 修复后 |
|---|---|---|---|---|
| p4 | `checksum, payload` | `energy-factory-p4` / 5 | invalid，“信封结构不符” | **demo**，“旧 demo 存档” |
| p3 | `checksum, payload` | `energy-factory-p3` / 4 | invalid，“信封结构不符” | **demo**，“旧 demo 存档” |

**五个场景**（`records.cases`，每格是状态、消息和文件结果）：

| 场景 | 修复前 | 修复后 |
|---|---|---|
| p4 以原名 `save.json` 放进空根 | ready，“新档已创建”，无提示；新建 world-1 | 相同（只读 `world-<seq>.json`，见 §6 待定 1） |
| p4 改名为 `world-1.json`，空根 | **blocked**，“存档全部无效，原文件全部保留”，无法开始游戏 | ready，“新档已创建”；提示 `world-1.json 是旧 demo 存档，正式测试版不读取（未改动）`；新档 world-2 写在旁边 |
| p3 改名为 `world-1.json`，空根 | 同上，blocked | 同上，ready，新档 world-2 |
| p4 改名为 `world-6.json`，放在 M1 world-3/4/5 之上 | ready，“**已从上一份存档恢复**”（world-5）；world-6 判为无效并**被移进** `quarantine/` | ready，“已加载存档”，载入 world-5 且不变；提示 `world-6.json 是旧 demo 存档…`；world-6 原位不动，没有隔离 |
| p3 改名为 `world-6.json`，放在 M1 之上 | 同上，被隔离 | 同上，原位不动 |

- 每个场景都检查 demo 文件在原位、字节相同（sha 与输入一致），并且没有隔离。
- M1 副本和 M1 原件的 hash 在开始和结束时都不变。
- 修复前的 20 项失败正好是上表中所有“改名放进根”的判据。runner 判据没有改动，它在 V03 当时就是按 §1.2 原文写的。

## 4. 运行与回归（`drivers/ir03_seq.sh`：一次一个引擎，遇到第一个 NOT PASS 即停）

| 标签 | runner / 模式 | 结果 | 与 V03（10-16）对比 |
|---|---|---|---|
| v03-demo | `ft05_v03_runner.gd --v03-mode=demo` | 45 / 0 | 45 / 20 → 45 / 0 |
| v03-reject | `--v03-mode=reject` | 172 / 0 | 相同 |
| v03-load | `--v03-mode=load` | 73 / 0，PID 51294 | 相同 |
| v03-reopen | `--v03-mode=reopen --prev=v03-load/result.json` | 19 / 0，PID 52078（与 load 不同） | 相同 |
| reg-ft03m | `ft03_model_runner.gd` | 397 / 0 | 389 → 397（新增 8 个 codec 用例） |
| reg-ft05 | `ft05_runner.gd` | 2629 / 0 | 与 IR-01 相同 |
| reg-ft04m | `ft04_model_runner.gd` | 258 / 0 | — |
| reg-ft04s | `ft04_session_runner.gd` | 176 / 0 | — |
| reg-m1 | `m1_runner.gd` | 754 / 0 | — |
| reg-m1fb | `m1_feedback_runner.gd` | 71 / 0 | — |

- 唯一声明的例外：reg-ft03m 的 stderr 恰好有 1 行 `ERROR: Parse JSON failed…got 'not'`。它来自 t09 故意放的 “not json” 坏档，与 IR-01 和 M1 证据中的同一行一致。
- **demo 分支不产生这种 stderr。** codec 先用 `JSON.new().parse` 静默解析 payload。

**快照。** 用 `git archive HEAD`（7abd844）生成，选取范围与 IR-01 相同。
- 无 overlay，断言与 HEAD 逐字节相同（`fixed-input.json`）。
- 快照共 468 个文件。

**隔离。** 每次运行都有以下保护：
- sandbox-exec 拒绝子进程读写 HOME，只放行本 run 目录和固定引擎（`isolation.json`）。
- canary 实际被拒绝读写（`home-canary.json`，目录 `run-20261017T033948Z-ir03-home-canary/`）。
- 两个默认存档根每次运行前后的元数据都相同（`<label>-default-comparison.json`，10 个全部 `metadata_identical: true`，内容从未读取）。
- 每次启动前后都做进程门禁；最后一个门禁 `after-reg-m1fb-process-gate.json` 为零实例。
- 纹理缓存只复用与快照 SVG md5 一致的部分，不复用脚本缓存（`import-cache-binding.json`）。

## 5. 对 V03 口径的更正

- 10-16 的 V03 README 已把 demo 记为 **NOT PASS / STOP（产品偏差）**，其他已提交文档也没有把 V03 写成通过（V09 README 第 265 行同样把它列为阻塞项）。因此要更正的不是已有文字，而是状态本身。
- 现在 demo 偏差已按 §1.2 原文和方案 A 修复，并由上述真实输入证据支撑。
- V03 四个模式在同一快照上全部 0 失败。
- 这是执行者自测。V03 是否记为通过，由复验决定。

## 6. 仍待裁定或确认

1. **原名 `save.json` 不扫描、不提示。** 这是 V03 README §9 裁定点 2，仍然开放。
   - 正式版只读 `world-<seq>.json`。demo 档以原名放进正式根时，现状是不读、不动、不提示。
   - §1.2 的“明确提示”是否也覆盖这种情况，请统筹或 PM 定。若要覆盖，需要在扫描时额外识别 `save.json` 并给出提示，改动只在 world_store 的扫描循环。
2. **不核 checksum。** 这是我在实现中的取舍：checksum 错的 demo 档仍判为 demo、给出提示，不当作损坏。理由见 §1。若 PM 要求区分“损坏的 demo 档”，需要另定提示文案。
3. **demo 占用编号对保留代数的影响。** 这是 V03 README §8 已记录的现象，未改。
   - 清理按 FT-02 §9.2 第 6 步删除 k < n−2 的正式代；demo 文件占用了编号，但它本身不会被删。
   - 结果是在 demo 编号附近，实际保留的健康代可能少于 3。这与规格一致，这里只是记录。

## 7. 限制

- 只跑了 headless 和 runner，没有截图，也没有原生输入。提示文案只核对了 notes 和 notice 字段的文本。
- p0–p2 没有真实归档文件（§1），只有合成的 codec 用例，以及对历史写入代码的只读核对。
- FT-02 第 538 行“导入 demo 存档按 §1.2 拒绝”：`src/formal` 中目前没有导入功能，无法测试。
- `ft03_ui_runner` 不在本集中，原因同 IR-01 README §4：存在一条既有的过期断言“离线补算 200 秒”。

## 8. 文件

- `drivers/ir03_run.py`（sha `da1f67ea…`）：wrapper，改编自 `ir01_run.py` 和 V03 的 `v03_run.py`，含 `prepare` 和 `run <label> <runner> [args]`。新增的部分是真实输入的来源比对、`inputs/` 只读和逐标签完整性核对，以及 reopen 时对 `--prev` 所在目录前后的 hash 记录。
- `drivers/ir03_seq.sh`（`e813813f…`）：顺序执行脚本。
- `drivers/launch_guard.py`（`9c969b4d…`）：启动守卫，与 IR-01 相同。
- `input-provenance.json`、`reviewer-v03-demo-prefix-result.json`、`fixed-input.json`、`isolation.json`、`home-canary.json`、`import-cache-binding.json`、`default-baseline.json`。
- 每个标签各有一组 `<label>-{argv,exit,process,process-gate,default-before,default-after,default-comparison,input-integrity,result}.json`、`-stdout.txt`、`-stderr.txt`，以及 `<label>/` 下的 `result.json` 和运行目录。reopen 另有 `-prev-dir-before/after.json`。
- 快照 `source/` 和 `__pycache__` 不提交，可由 7abd844 复现。
- 本目录全部提交文件的 sha256 见 `SHA256SUMS`。
