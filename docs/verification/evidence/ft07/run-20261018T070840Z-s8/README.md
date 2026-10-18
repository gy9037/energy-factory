# FT-07 S8：A03 只置 pending；新轮保留图纸、清 I 与文案

- **执行：** Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-18（UTC）。
- **依据：**
  - `docs/FT-07-kickoff-checklist.md` v0.2 @ b697872：§6.2「成功新轮」一行（清 I，保留原合同允许的图纸及历史 L 窗口；新轮从当前布局初始化；旧成交收据可查但不是新轮应用）；第 263 行（READ_ONLY / BANKRUPT、重启 / 接管和成功新轮都清未提交的 I）；§11 L-10；§12 S8 行（「A03 仅 pending、新轮保留图纸 / 清 I 与文案 | 依赖 S3/S4；L-10 承接记录，无本批发奖」）。
  - FT-01：新一轮保留科研点、科技、成就和布局图纸；A03 = 成功应用一份合法图纸、改动至少一个锚点或朝向，之后真实售电。
  - FT-02 §10.6（新一轮是一个候选、一次提交）、§8.1（新一轮保留图纸）、第 157 行（每场 A04 / A05 连续计数和 A03 pending 标记）。
  - 统筹常驻授权：按 S 表从 S7 连续执行到 S10 / 收尾，每批小批提交并附证据。
- **性质：** 执行者自测证据，不是验收结论。不自验收、不合入、不关任务。
- **快照：** d703ee1d0774ceb6389376b39426638ecfdcf8b1（S7），叠加本批 4 个修改文件和 5 个未改文件（§4.1），只有叠加 v1。
- **结论：**

  | 项 | 结果 |
  |---|---|
  | session runner `ft07s-v1` | **280/0 PASS**，其中 S8 新增 14 项（新轮保留图纸 9、经重试的新轮 2、A03 只 pending 3） |
  | UI runner `ft07ui-v1` | **469/0 PASS**，其中 S8 新增 13 项（S8 NEW ROUND 12、D01 BANKRUPT 状态文字 1） |
  | 受影响回归（同一快照） | ft07b 720/0、ft07 205/0（A01 参考用例 v1）、ft09b04 210/0、ft04s 176/0、ft03m 397/0（只有声明过的一行 stderr）、m1 754/0、m1fb 71/0、ft05 2629/0，均 PASS。**ft03ui 199/1**：与 S5–S7 相同的既有失败，驱动预先声明；`reg-ft03ui-base` 把叠加文件都换回 HEAD 版，失败列表相同（§4.3）。reg-ft04m 见下一行 |
  | reg-ft04m | **258/0 PASS**，M-17 计时 1842.2 µs/步（自举 109.3）。按「1 分钟和 5 分钟负载都 < 20」的门槛等待约 48 分钟后启动，启动时 15.24 / 19.41；只跑一次（§4.4） |
  | 反例对照：54 个故意改错的文件 | **54/54 被检出**（S5 的 12 个、S6 的 13 个、S7 的 19 个在 S8 叠加上重跑；S8 新增 10 个：session 层 7 个、文案 3 个，§3） |
  | 隔离与完整性 | 进程门禁记录 140 份，全部零实例；69 次引擎运行的默认根元数据前后相同，快照输入不变；HOME canary 的读、写都被拒绝（§5） |
  | 产品代码 | `src/formal/formal_main.gd` +4 / −2（1246 → 1248 行）；`src/formal/ui/layout_dialog.gd` +1 / −1（1107 行不变）。**model / session / save 未改** |
  | **待统筹裁定** | §1 出入第 1–10 条。重点：第 1 条（A03 pending 和 A04 / A05 连续计数跨新轮保留）、第 2 条（旧 nonce 在新轮上回放原收据）、第 8 条（reg-ft04m 的负载等待） |

## 1. 本批范围

**行为（本批没有改代码，只补测试）。** S8 要求的行为在 S3 和 R-L1 已经实现，本批逐项加了检查和反例：

- **成功新轮清 I。** `session.new_round()` 提交成功后清 `layout_issued`（`session.gd:473`）；经重试提交的新轮同样清（`session.gd:445`）。存档失败时不清，仍是上一轮，HALTED。
- **保留 L。** `Commands.new_round` 不动 `layout_txn_log`，收据窗口原样留到新轮。
- **保留图纸。** 图纸在 `blueprints/<场>/` 下，由 BlueprintStore 单独读写；新轮只写一份世界存档，不碰图纸目录。
- **保留每场成就计数。** `Commands.new_round` 不动每场的 `ach`（A03 pending、A04 / A05 连续计数）和 `achievements`。
- **A03 只 pending。** 只有真实移位或旋转的布局交易置 `ach.a03_pending`（`layout.gd:475`）；只买、只卖、只存图纸都不置；本批不发任何成就（L-10，发奖归 FT-06）。

**文案（`formal_main.gd`、`layout_dialog.gd`）。**

- **新轮提示。** 新增常量 `NEW_ROUND_KEPT`，接在「新一轮已开始（第 N 轮），已保存（第 M 代）」之后：「；已保留科技、科研点、成就和图纸（图纸可在布局视图载入，应用时按本轮报价）」。主界面确认新一轮（`_on_confirm`）和重试提交新一轮（`_on_retry`）两处都加。
- **破产状态。** 布局弹框在 BANKRUPT 下的状态改为「已破产 · 存档不再推进：草稿不能修改，图纸不能保存；关闭视图后可确认开始新一轮（已存图纸保留）」。
- **确认框。** 新一轮确认框原有「保留：科技（已研究 N 项）、科研点 N RP、成就、图纸」，本批没有改，只加了检查。

**与检查单的出入，请统筹裁定（实现已按下列方式做）：**

1. **A03 pending 和 A04 / A05 连续计数跨新轮保留。**
   - FT-02 §10.6 的新轮候选只重置金币、设备、扩建、急救、破产标记等，不动每场计数；第 157 行把这些计数列为每场字段。
   - 所以本批让它们原样跨新轮：上一轮真实移位后、还没有售电就开始新一轮时，新轮里 A03 仍是 pending。runner 断言「新轮前后每场计数相同」（反例 n4 检它）。
   - 这些计数怎么用归 FT-06（L-10）。若 FT-06 要求新轮清零，需要改合同和 `Commands.new_round`，不在本批。请裁定。
2. **旧 nonce 在新轮上回放原收据。**
   - `layout_apply` 先在 L 里查 nonce。上一轮已成交的 nonce 在新轮再提交时，返回原收据（`replayed: true`），不应用，不写存档，新轮仍没有设备。这对应 §6.2「旧成交收据可查但不是新轮应用」。
   - 回放结果的 `ok` 为 true。界面上走不到这条路：新轮清了 I，重开弹框时没有保留的确认，草稿从新轮布局重新开始。请确认这一口径。
3. **新轮之前签发、还没有成交的确认，新轮后为 NONCE_UNKNOWN。** 直接新轮和经重试的新轮都测了。
4. **重试提交新轮的界面提示没有 UI 测试。** `_on_retry` 里的 `+ NEW_ROUND_KEPT` 已写，UI runner 没有走到（D04 测的是布局交易的重试，不是新轮的重试），所以那一行没有反例。session 层的新轮重试由 session runner 覆盖。
5. **apply 关闭时的破产原因没有改。** `layout_dialog.gd` 的 `NEXT_STEP["bankrupt"]` 仍是「已破产，关闭视图后可确认开始新一轮」，只有状态行加了「（已存图纸保留）」。是否两处都写，请 PM 裁定。
6. **新轮上应用载入的图纸。** 本批测了载入只填草稿、不应用、不写存档。载入后在新轮上应用（按本轮报价，全部是买入）走的是 S6 的应用路径，本批没有单独做 UI 测试。
7. **5 个未改文件作为叠加带入。** `map_input.gd`、`field_view.gd`、`session.gd`、`commands.gd`、`layout.gd` 本批没有改，作为叠加带入只是为了给反例提供基准副本；每次叠加都断言它们逐字节等于 HEAD（§4.1）。这是驱动相对 S7 的做法变化。
8. **reg-ft04m 的负载等待。**
   - 门槛按 S7 第 14 条的建议，在等待前固定为「1 分钟和 5 分钟负载都 < 20」，写在等待日志首行。S7 第 14 条本身仍待裁定。
   - 第一份批处理脚本有 60 次读数的上限，读满后会不看门槛直接启动。读到第 9 次时我停了它（还没有启动引擎），在日志里记了一行。
   - 第二份脚本门槛相同，没有上限，读了 89 次，08:08:36 UTC 读到 15.24 / 19.41 后启动，结果 258 / 0 PASS。
   - 负载主要来自本机其他进程（next-server、opencode、fseventsd），不是本批的运行。
   - 请裁定：以后是否固定为这一门槛且不设上限。
9. **ft03ui 的既有失败（S5 第 12 条、S6 第 13 条、S7 第 15 条）仍待指示。** 本批没有改 `tests/formal/ft03_ui_runner.gd`，失败项与 S5–S7 相同（§4.3）。
10. **解锁条件。** S8 依赖 S3（交易日志、I、提交）和 S4（图纸存储），都已提交。L-10 的承接记录：本批只置 pending，不发奖；`achievements` 在所有 S8 检查中都为空。

**不在本批：**
- S9：一次受影响回归、F 组、Mac 固定包与 FT-07 报告。
- S10：原生输入（E03 / V7）。
- A03 的最终判定和发奖（FT-06）。
- 等裁定的事项：S6 第 5–7 条，S7 第 1–17 条，本批第 1、2、5 条。

## 2. runner

**参数和做法与 S5–S7 相同**（`++ --scratch=<绝对路径> --out=<绝对路径>`；会话时钟固定；只写 scratch 和 `--out`）。

### 2.1 `tests/formal/ft07_session_runner.gd`（+104，1080 → 1184 行，280 项）

新增 `bp_snap(dir)`（`blueprints/*/` 下每个文件和它的字节）、`a03(w)`、`case_s8()`，文件头加 S8 说明，加载 `BlueprintStore`。

| 组 | 项数 | 内容 |
|---|---|---|
| S8 new round keeps blueprints | 9 | **准备 1。** 存 3 份图纸、删 1 份，没有写世界存档，A03 不是 pending。**交易 2。** 一笔真实移位 / 旋转的交易：提交，A03 pending，`achievements` 为空；新轮前 3 个图纸文件（2 份存档、1 个删除标记），列表 3 个 ID / 2 个在用，两份都能读，L 一条。**签发 1。** 新轮前签发一个确认，I 里有它。**新轮 5。** 提交，轮次 + 1，没有设备，I 为空，新轮前签发的确认为 NONCE_UNKNOWN；图纸文件逐字节不变，列表和读取不变，删掉的仍是删除；L 不变；每场计数不变，没有发奖；旧 nonce 返回原收据（回放），不应用、不写存档，仍没有设备 |
| S8 new round by retry keeps blueprints | 2 | 新轮存档失败：HALTED，仍是上一轮，图纸文件不变；重试提交：轮次 + 2，I 为空，之前签发的确认为 NONCE_UNKNOWN，图纸文件、列表、读取不变，L 不变 |
| S8 A03 pending only | 3 | 只把移位布局存成图纸：世界和存档都不变，A03 不是 pending；新轮上只买：提交，没有移位，A03 不是 pending；原地旋转那台设备：A03 pending，收据把它列为移位，仍没有发奖 |

### 2.2 `tests/formal/ft07_ui_runner.gd`（+72 / −3，1441 → 1510 行，469 项）

| 组 | 项数 | 内容 |
|---|---|---|
| D01 BANKRUPT | +1 | BANKRUPT 状态写明已存图纸由新轮保留 |
| S8 NEW ROUND | 12 | **准备 4。** `layout` 预设存档写入、就绪；草稿把 G1 拖到 C7，存为图纸「S8 图纸」，应用（一笔交易），A03 pending，没有发奖。**新轮 4。** 关闭弹框，打开新一轮确认：列出清空的内容、保留的内容（含图纸）和「此操作不可撤销」；确认后提示以「新一轮已开始（第 N 轮）」开头、以 `NEW_ROUND_KEPT` 结尾；图纸文件、L、I 符合预期。**重开 4。** 草稿等于新轮布局，提示「草稿已按当前场地布局初始化（预览，未应用）」，没有旧收据、结果行、应用消息或保留的确认；图纸仍在列表里；载入只填草稿、写明未应用；弹框和载入没有写世界 |

删掉的 3 行是文件头说明和阶段完整性列表（加 S8 NEW ROUND）。其余各组的项数和内容与 S7 相同。

**prepare 之前的修改。** 正式运行前，在工作树上试跑 runner，并在 `/tmp` 的副本上预跑了 S8 的 10 个拟定反例（不在本目录，不是证据）：
- **session runner 补了一项。** 原来新轮前 I 本来就是空的（交易成交后 nonce 已从 I 移除），「新轮后 I 为空」不起作用。改为新轮前先签发一个确认，新轮后断言 I 为空、该确认为 NONCE_UNKNOWN。
- **反例 n7 加了目录存在判断。** 第一版在没有图纸目录的用例里调用 `DirAccess.get_files_at`，引擎输出 ERROR 行，驱动会判为脚本错误。加 `dir_exists_absolute` 后只剩断言失败。

修改后 session runner 为 280 项。本目录的所有运行都用修改后的版本。

## 3. 反例对照（`mutant <name>`）

**做法与 S5–S7 相同。**
- 每个反例只对当前叠加的一个文件做一处文本替换，锚点在文件中只出现一次。`anchors` 模式在任何引擎运行前核对了全部 54 个锚点；每个反例运行时，在创建任何目录之前再核对一次。
- 改后的文件保存在 `drivers/mutants/<文件名>-<反例名>.gd`，原文和新文记录在 `mutant-*-mutation.json`。
- runner：S8 的 n1–n7 默认用 session runner（ft07s，驱动的 `MUTANT_RUNNER`），其余都用 UI runner（ft07ui）。
- 通过条件：runner 退出 1，failures > 0，没有解析错误或脚本错误。运行后恢复叠加副本，再核对完整性，结果都是 unchanged。54 个反例的 stderr 都为空。
- **S5–S7 的 44 个** 锚点在 S8 叠加上仍各出现一次，原样重跑，失败项数与 S7 证据逐个相同：l1 17、l2 2、l3 5、l4 13、l5 2、l6 1、l7 2、l8 1、l9 19、l10 5、f1 13、f2 38、a1 3、a2 5、a3 2、a4 5、a5 4、a6 4、a7 2、a8 9、a9 3、a10 3、a11 1、a12 2、a13 1、e1 1、e2 1、e4 2、e5 2、e6 2、e7 8、e8 1、k1 2、k2 4、k3 1、k4 10、k5 4、k6 1、k7 4、k8 1、k9 4、k10 2、k11 1、k12 1（各 / 469）。改动和代表性失败项见 S5–S7 README §3。
- **S8 新增 10 个**，见下表。

所有反例都只在叠加 v1 上跑过一次，没有重跑。

| 反例 | 文件 | runner | 改动 | 失败项 / 检查项 | 失败项 |
|---|---|---|---|---|---|
| n1-new-round-keeps-issued | ss | ft07s | 直接新轮提交后不清 I | 2 / 280 | C03「READY 下新轮清 I」；S8「新轮后 I 为空、之前的确认为 NONCE_UNKNOWN」 |
| n2-retry-keeps-issued | ss | ft07s | 经重试提交的新轮不清 I | 2 / 280 | C03「重试提交新轮清 I」；S8 重试一项 |
| n3-new-round-clears-log | cm | ft07s | 新轮清空 L | 4 / 280 | C02「从 BANKRUPT 新轮后 L 保留」；S8「L 保留」「旧 nonce 回放原收据」、重试一项 |
| n4-new-round-resets-ach | cm | ft07s | 新轮把每场计数清零 | 1 / 280 | S8「每场计数不变，没有发奖」 |
| n5-a03-on-any-layout | ly | ft07s | 任何成交的布局都置 A03 pending | 1 / 280 | S8「新轮上只买，A03 不是 pending」 |
| n6-a03-awarded | ly | ft07s | 真实移位时直接写 `achievements["A03"]` | 3 / 280 | S8 三项「没有发奖」 |
| n7-new-round-drops-blueprints | ss | ft07s | 新轮提交后删掉 F01 的图纸文件 | 3 / 280 | S8「图纸文件逐字节不变」，及重试部分的两项（基准已变） |
| t1-no-kept-notice | fm | ft07ui | 确认新一轮的提示不接 `NEW_ROUND_KEPT` | 1 / 469 | S8 NEW ROUND「提示写明保留的内容」 |
| t2-confirm-no-blueprints | fm | ft07ui | 新一轮确认框的保留项去掉「图纸」 | 1 / 469 | S8 NEW ROUND「确认框列出保留的内容（含图纸）」 |
| t3-bankrupt-no-blueprint-note | ld | ft07ui | BANKRUPT 状态去掉「（已存图纸保留）」 | 1 / 469 | D01 BANKRUPT「状态写明已存图纸保留」 |

（ss = session.gd，cm = commands.gd，ly = layout.gd，fm = formal_main.gd，ld = layout_dialog.gd。）

n1、n2、n3 也被 S3 的 C02 / C03 检出，说明这些行为此前已有检查；S8 的检查对它们是第二道。n4–n7、t1–t3 只被 S8 的检查检出。

## 4. 运行清单

### 4.1 输入

- 快照 `source/` 取自 HEAD d703ee1 的已跟踪文件，范围与 S7 相同（`project.godot`、`formal_main.tscn`、`src/formal`、`content`、`assets/formal`、`tests/formal`），共 1386 个文件，清单见 `fixed-input.json`。
- 叠加 9 个文件，都在 HEAD 中已跟踪，本批没有新文件。其余 `src/formal` / `tests/formal` / `content` 已跟踪文件逐字节等于 HEAD（准备时断言）。
- 叠加副本在 `drivers/under-test-v1/`。只有 v1 这一版，没有 reoverlay。

| 文件 | 本批 | HEAD sha256 | 叠加 v1 sha256 |
|---|---|---|---|
| `src/formal/ui/layout_dialog.gd` | 修改 | `982911a810846e6e…` | `454d7a02dc08fb4f…` |
| `src/formal/formal_main.gd` | 修改 | `7cc92b37f5cd283b…` | `bf7536972f8abefb…` |
| `tests/formal/ft07_ui_runner.gd` | 修改 | `d3a20caa85ffe5e6…` | `6bc9ac5e29cda4d8…` |
| `tests/formal/ft07_session_runner.gd` | 修改 | `88c88dddc2f36e01…` | `5b2104372d9265cb…` |
| `src/formal/ui/map_input.gd` | 未改 | `e6785057b43a8c66…` | 同左 |
| `src/formal/ui/field_view.gd` | 未改 | `4c18c57bc98a11f9…` | 同左 |
| `src/formal/session/session.gd` | 未改 | `fc3978969589115e…` | 同左 |
| `src/formal/model/commands.gd` | 未改 | `bdc47f86fc476c99…` | 同左 |
| `src/formal/model/layout.gd` | 未改 | `f1873d941c7b375a…` | 同左 |

完整 sha 见 `fixed-input.json` 和各 `*-argv.json` 的 `overlay_sha256`。前三个文件的 HEAD 列等于 S7 证据中的叠加 v1（S7 已提交）。5 个未改文件在 `fixed-input.json` 的 `overlay.unchanged_overlays` 中列出，每次叠加都断言等于 HEAD。

- **纹理缓存。** prepare 按 `*.svg.import` 和 `*.png.import` 绑定了 651 项，都按 `.md5` 的 `source_md5` 与快照中的源文件核对，都取自工作树的 `.godot/imported`。见 `import-cache-binding.json`。
- **A01 参考用例。** `a01-cases-v1.json`（默认种子 20261017），与 S3–S7 相同的生成方式，只供 reg-ft07 使用。

### 4.2 结果

所有标签都用同一份驱动 `06a054df…`（§4.5）。

| 标签 | runner | 结果 | 检查 / 失败 | 用时 s |
|---|---|---|---|---|
| parse-ft07ui | ft07_ui_runner `--check-only` | PASS | — | 1.1 |
| parse-ft07s | ft07_session_runner `--check-only` | PASS | — | 0.7 |
| ft07ui-v1 | ft07_ui_runner | PASS | 469 / 0 | 8.5 |
| ft07s-v1 | ft07_session_runner | PASS | 280 / 0 | 2.1 |
| 54 个反例 | ft07_ui_runner（44 + 3）/ ft07_session_runner（7） | 全部 DETECTED | 见 §3 | UI 每个约 8–12，session 每个约 2–3 |
| reg-ft03ui-base | ft03_ui_runner，叠加文件为 HEAD 版（`base` 模式） | PASS（只有声明过的既有失败） | 199 / 1 | 2.2 |
| reg-ft03ui | ft03_ui_runner | PASS（只有声明过的既有失败） | 199 / 1 | 2.1 |
| reg-ft07b | ft07_store_runner | PASS | 720 / 0 | 3.5 |
| reg-ft07 | ft07_model_runner（`--cases=a01-cases-v1.json`） | PASS | 205 / 0 | 2.0 |
| reg-ft09b04 | ft09_b04_runner | PASS | 210 / 0 | 2.5 |
| reg-ft04s | ft04_session_runner | PASS | 176 / 0 | 12.5 |
| reg-ft03m | ft03_model_runner | PASS | 397 / 0 | 19.9 |
| reg-m1fb | m1_feedback_runner | PASS | 71 / 0 | 2.2 |
| reg-m1 | m1_runner | PASS | 754 / 0 | 3.9 |
| reg-ft05 | ft05_runner | PASS | 2629 / 0 | 90.2 |
| reg-ft04m | ft04_model_runner | PASS | 258 / 0 | 18.4 |

- reg-ft03m 的 stderr 有一行预先声明的允许错误：`ERROR: Parse JSON failed. Error at line 0: Expected 'true', 'false', or 'null', got 'not'`，来自 t09 故意喂入的非 JSON 存档，与 S3–S7 的声明相同。驱动只对 ft03m 放行这一行。
- 其余标签的 stderr 都为空。
- session runner 是本批的主 runner（`ft07s-v1`），所以没有单独的 reg-ft07s。回归范围与 S7 相同。S9 仍按检查单在最终版本上做一次。

### 4.3 ft03ui 的既有失败与 `base` 模式

- **失败项。** 「FT-04 R2 UI catch-up done: ready, t=203, report notice」，与 S5–S7 §4.3 相同：`tests/formal/ft03_ui_runner.gd` 期望的 notice 文字早于 6a6f80c（M1），其余 198 项都通过。
- **预先声明。** 驱动的 `KNOWN_FAIL` 与 S7 相同，只对 ft03ui 有效，失败列表必须恰好等于声明的那一项。
- **`base` 模式。** 9 个叠加文件都换回 d703ee1 的字节（5 个未改文件本来就相同），运行后恢复叠加副本，再核对完整性。`reg-ft03ui-base-base.json` 记录了每个文件换回的 sha 和恢复用的叠加副本。两次都是 199 / 1，失败的是同一项。
- **没有修改。** `ft03_ui_runner.gd` 不在本批范围，见出入第 9 条。

### 4.4 reg-ft04m

- **门槛。** 「1 分钟和 5 分钟负载都 < 20」，在等待前固定，写在 `ft04m-load-wait.log` 首行（S7 第 14 条）。
- **第一份批处理脚本。**
  - reg-ft05 在 07:20:13 UTC 结束，脚本从 07:20:14 起每 30 s 读一次负载。
  - 它有 60 次读数的上限，读满后会不看门槛直接启动。第 9 次读数（07:24:14）之后我停了它，它没有启动引擎。07:24:32 在日志里写了一行说明。
- **第二份批处理脚本。**
  - 门槛相同，没有上限，从 07:24:32 起每 30 s 读一次，共 89 次。
  - 08:08:36 读到 15.24 / 19.41，启动。日志末两行是启动读数和退出码。
- **门禁记录的负载（1 / 5 / 15 分钟）。** 运行前 15.24 / 19.41 / 23.46，运行后 21.98 / 20.64 / 23.82。占 CPU 最多的是 next-server（207.5 %）和 fseventsd（47.7 %），见 `reg-ft04m-process-gate.json` 的 `top_cpu`。
- **结果。** 258 / 0 PASS，用时 18.4 s，stderr 为空。M-17 实测 1842.2 µs/步，自举 109.3 µs/步，174 台（S7 的 reg-ft04m-v2 为 2330.3 / 101.1），见 `reg-ft04m/result.json` 的 `timing`。
- 只跑了一次，没有重跑。

### 4.5 驱动版本

- `drivers/ft07_run.py` 只有一版：`06a054df443a08fff3d95f54339ba5954fddb1c6e65ceba5da355b4a53406834`。
  - 写于 prepare 之前（07:08:40 UTC），之后没有修改。
  - 所有 `*-argv.json` 的 `wrapper_sha256` 都是这个值。
- 它由 S7 的驱动 `7fbeecd6…` 用一个生成脚本做逐处替换得来（每处替换的原文都断言只出现一次），差别如下：
  - 文件头说明换成 S8；快照提交为 d703ee1。
  - `OVERLAYS` 为本批 4 个修改文件加 5 个未改文件（`UNCHANGED`）；`overlay()` 对 `UNCHANGED` 也断言等于 HEAD，并在记录中列出。
  - `MUTANTS` 为 S5–S7 的 44 个加 S8 的 10 个；新增 `MUTANT_RUNNER`，n1–n7 默认用 ft07s，命令行给出的 runner 优先。
  - canary 文字改为 S8。
  - 签发、运行、门禁、比较和判定的其余逻辑没有变化。
- `drivers/launch_guard.py` 与 S3–S7 相同，取自 3dc7983，未改。

## 5. 隔离与完整性

- **沙箱。** 每次引擎运行都经 `sandbox-exec -f home-and-default-protection.sb`，规则说明见 `isolation.json`：
  - 子进程不能读写 HOME，只有两个例外：本运行目录，以及只读的固定引擎 app。
  - 快照内只有 `.godot` 可写。
  - 两个默认存档根（`EnergyFactoryFormalF1`、`EnergyFactoryP4`）不可写。
- **HOME canary。** 自有标记文件 `../run-20261018T070840Z-s8-home-canary/own-marker.txt`（内容为 `FT07 S8 self-owned HOME boundary canary`）。在沙箱内读、写都被拒绝，结果为 `['r','w']`，见 `home-canary.json`。
- **进程门禁。** prepare、cases 各 1 份，69 次引擎运行前后各 1 份，共 140 份 `*-process-gate.json`，全部为 `clear: true`，没有其他 Godot 实例或游戏实例。门禁也记录了负载和占 CPU 最多的进程。门禁本身不按负载拦截，reg-ft04m 的负载门槛由批处理脚本在启动前判断（§4.4）。
- **默认根。** 每次运行前后，默认根的元数据（mode / size / mtime / inode / nlink）全部相同（`metadata_identical: true`）。只比元数据，不读内容（`contents_read: false`）。
- **输入完整性。** 每次运行后，快照输入都与 `fixed-input.json` 一致（`changed_files` 全部为空）。54 个反例和 `reg-ft03ui-base` 的叠加副本都已还原并重新核对。
- **未提交的内容：** `source/` 快照；各标签下的 `scratch/` 存档；`reg-m1fb/screens/`、`reg-ft05/screens/`（本批为空目录）。

## 6. 复现

在工作树根目录执行。路径含空格，必须加引号。

```bash
E="docs/verification/evidence/ft07/run-20261018T070840Z-s8"
python3 "$E/drivers/ft07_run.py" prepare            # 快照 + 叠加 v1 + 纹理缓存 + 沙箱 + canary，不启动引擎
python3 "$E/drivers/ft07_run.py" anchors            # 54 个锚点各出现一次；不启动引擎，不写文件
python3 "$E/drivers/ft07_run.py" parse ft07ui       # 同理：parse ft07s
python3 "$E/drivers/ft07_run.py" run ft07ui-v1 ft07ui
python3 "$E/drivers/ft07_run.py" run ft07s-v1 ft07s
python3 "$E/drivers/ft07_run.py" mutant n1-new-round-keeps-issued   # 同理：§3 中其余 53 个（runner 按 MUTANT_RUNNER）
python3 "$E/drivers/ft07_run.py" cases              # A01 参考用例（默认种子 20261017），只供 reg-ft07 使用
python3 "$E/drivers/ft07_run.py" base reg-ft03ui-base ft03ui
python3 "$E/drivers/ft07_run.py" run reg-ft03ui ft03ui
python3 "$E/drivers/ft07_run.py" run reg-ft07b ft07b
python3 "$E/drivers/ft07_run.py" run reg-ft07 ft07 "--cases=$(pwd)/$E/a01-cases-v1.json"
python3 "$E/drivers/ft07_run.py" run reg-ft09b04 ft09b04   # 同理：ft04s、ft03m、m1fb、m1、ft05
python3 "$E/drivers/ft07_run.py" run reg-ft04m ft04m       # 等 1 分钟和 5 分钟负载都 < 20 后
```

- **本目录的实际次序：**
  1. prepare（07:08:57 UTC）→ anchors → parse-ft07ui → parse-ft07s → ft07ui-v1 → ft07s-v1；
  2. 54 个反例（l1…l10、f1、f2、a1…a13、e1、e2、e4…e8、k1…k12、n1…n7、t1…t3）；
  3. cases → reg-ft03ui-base → reg-ft03ui → reg-ft07b → reg-ft07 → reg-ft09b04；
  4. reg-ft04s → reg-ft03m → reg-m1fb → reg-m1 → reg-ft05（07:20:13 结束）；
  5. 等 1 分钟和 5 分钟负载都 < 20 → reg-ft04m（§4.4）。

  第一次引擎运行（parse-ft07ui）在 07:09:06 UTC 开始，最后一次（reg-ft04m）在 08:08:55 UTC 结束。
- **驱动不覆盖已有结果。** 同名标签已存在时直接中止，所以复现要在新目录中进行，或换标签名。
- **快照的来源。** prepare 用 `git archive HEAD`。本目录的快照取自 d703ee1。要逐字节复现，需先检出 d703ee1，再按 `fixed-input.json` 中的叠加 sha 放入 `drivers/under-test-v1/` 的副本。
- **引擎。** `../energy-factory/.tools/godot-macos/` 下的固定版本 4.7.2-stable。

## 7. 文件

- `README.md`：本文件。
- `SHA256SUMS`：除 `source/` 和它自身之外，所有提交文件的 sha256，格式为 `sha  ./路径`。
- `fixed-input.json`：快照清单、叠加记录（含 `unchanged_overlays`）、与 HEAD 相等的文件。
- `import-cache-binding.json`：纹理缓存的绑定。
- 隔离：`isolation.json`、`home-and-default-protection.sb`、`home-canary.json`、`default-baseline.json`。
- A01 参考用例：`a01-cases-v1.json`、`a01-cases-v1-meta.json`。
- 门禁：`prepare-process-gate.json`、`cases-v1-process-gate.json`、`*-process-gate.json`、`after-*-process-gate.json`。
- `ft04m-load-wait.log`：reg-ft04m 启动前的负载读数，由两份批处理脚本先后写出（§4.4），不是驱动的输出，首行写明门槛。
- 每个标签的记录：`<label>-{argv,exit,process,process-gate,default-before,default-after,default-comparison,input-integrity,result}.json`、`<label>-stdout.txt`、`<label>-stderr.txt`；反例另有 `<label>-mutation.json`；`reg-ft03ui-base` 另有 `reg-ft03ui-base-base.json`。
- `<label>/result.json`（runner 自身的输出，parse 标签没有）和 `<label>/save/godot.log`。
- 驱动：`drivers/ft07_run.py`、`drivers/launch_guard.py`；`drivers/under-test-v1/`：9 个叠加副本；`drivers/mutants/`：54 个反例文件。
- 同级目录中的 `../run-20261018T070840Z-s8-home-canary/own-marker.txt`。
