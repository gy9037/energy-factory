# FT05-IR-02 S1 UI（#132）：P-3 评估进度文案与排队命令文案

- **执行：** Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-18。
- **依据：**
  - `docs/FT05-IR-02-disposition.md` §4 S1；
  - 裁定 P-2 = (b)：命令排到作业边界；
  - 裁定 P-3：显示「正在评估恢复」和 probe / forecast 进度，只做显示；
  - S1 证据 `run-20261018T142614Z-s1job` §7 的第一条待办，即 UI 尚未接入。
- **性质：** 执行者自测证据，不是验收结论。不自验收、不合入、不关任务。
- **文案状态：** §3 的文案都还没有过审，交 PM 和文案审。
- **结论：** 下表 14 步全部 PASS，`final` PASS。唯一的失败是 ft03ui 中声明过的 1 项既有失败，与 S1 证据 §6 相同。

## 1. 产品改动（66f2f401，在 1175b79c 之上，只改 UI，不改模型和 Session 语义）

### `src/formal/formal_main.gd`（+141/−57）

- **`_after(r, what, done)`：** 所有改动世界的操作都改为经过它。
  - 结果为 `QUEUED` 时，保存 `done`，提示「已排队（第 N 号）：…」。
  - 其他结果当场执行 `done(r)`，与改动前的文案相同。
  - 经过它的操作：
    - 购买、切换场地；
    - 提交维修、取消维修。取消维修时，在提交前先记下维修单；若执行时维修单已没了，就写「已付维修费不退」；
    - 开关发电机、升级、新一轮；
    - 优先级、研究、建造、移动。
- **`_command_results()`：** 每帧在 `_process` 中调用，取出 `take_command_results()`。
  - 对每条结果，用排队时存下的同一个 `done` 生成文案，前面加上「（排队第 N 号）」。
  - 同一帧有多条时用「；」连接。
  - `layout_apply` 的结果交给 `layout_dlg.queued_result`。
- **P-3 进度显示：** 有作业时，顶栏保存状态（`_refresh_save` / `_job_text`）显示：
  - 「正在评估恢复：试修候选 a / b，已推演 n / 6 秒」，或「正在评估恢复：预测售电，已推演 n / 1440 秒」；
  - 加上「 · 操作将排队（已排队 N 个）」。
- **作业结束后：** 顶栏显示「正在执行排队的操作（剩 N 个）」。
- **`h_rejected`：** 遇到 `QUEUED` 时不改提示，以免把「已排队」覆盖掉。

### `src/formal/ui/layout_dialog.gd`（+62/−3）

- **排队中的确认交易：** 记在 `queued_apply` 中。
  - 在此期间草稿锁定，`can_edit()` 为假，应用按钮也被禁用。
  - 关闭视图后，交易仍会执行。
  - 状态栏显示排队号；确认区显示「已确认并排队……这次确认不能取消」。
- **`queued_result(id, r)`：** 在执行时的世界上给出结果。
  - 成功：显示回执，并刷新为新布局。
  - 保存失败：nonce 进入待重试。
  - 金币不足：若视图开着且 nonce 还在，就保留确认，与直接应用时相同。
  - 其他失败：丢弃 nonce，显示「布局未应用：…」。

### `src/formal/ui/reasons.gd`（+4）

- 新增 `QUEUED` 和 `QUEUE_FULL` 的文案。

## 2. 新 runner：`tests/formal/ft05_s1_ui_runner.gd`（+389）

- 继承 `ft05_s1_session_runner`。
- 用 headless 挂载真实的 Main 场景，`budget_us` = 0（截止已过，每次 advance 只跑一个 `Tick.step`），夹具为 V05 solar，存档写入真实的验证目录。

| 组 | 内容 |
|---|---|
| U1 | 作业跨 367 帧（probe 6，forecast 361），每一帧顶栏和布局视图状态栏都等于 P-3 进度文案；结束后恢复为「已保存」 |
| U2 | 作业期间提交优先级、建造、移动、暂停发电四条命令，全部排队，世界不变。作业结束后每帧执行一条，每条文案都等于“同一 handler 对该命令在其轮次的世界上的模型结果”给出的文案。建造在轮次上金币不足，按实际结果显示失败 |
| U3 | 排满 16 条，第 17 条当场以 `QUEUE_FULL` 拒绝；16 条按顺序执行，各自显示文案 |
| U4 | 布局交易在视图开着和关着两种情况下排队：草稿锁定、不能取消、状态栏显示排队号；Session 拒绝 drop（返回 `QUEUED`），nonce 保留。执行时在新世界上有效，应用后写入 L，主提示为回执；视图释放，重开后可编辑 |
| U5 | 新场景中挂起优先级命令和布局交易后，恢复触发（resume_hint）：两条都以 `RECOVERING` 拒绝，合并为一条提示；nonce 离开 I，视图释放并显示拒绝原因；补算完后回到 ONLINE，视图可编辑 |

## 3. 实际文案（取自 `s1-ui/result.json` 的 `records`，待审）

- **P-3 进度：**
  - 「正在评估恢复：试修候选 1 / 1，已推演 3 / 6 秒（验证目录） · 操作将排队」
  - 「正在评估恢复：预测售电，已推演 0 / 1440 秒（验证目录） · 操作将排队」
- **排队：** 「已排队（第 3 号）：移动 #2 C1 到 D4 r1。正在评估恢复，结束后按顺序重新检查并执行，结果会显示在这里」
- **执行中：** 「已保存 · 第 1 代（验证目录） · 正在执行排队的操作（剩 4 个）」
- **执行结果：**
  - 「（排队第 1 号）已改为科研优先」
  - 「（排队第 2 号）未建造 C1：金币不足，还差 40 C」
- **队列满：** 「未改为科研优先：排队的操作已满，请等评估结束后再试」
- **布局交易排队：**
  - 确认区：「已确认并排队（第 21 号）：正在评估恢复，结束后在最新的游戏状态上重新检查并执行；这次确认不能取消，结果会显示在这里」
  - 状态栏：「游戏照常经营（正在评估恢复：…）；已确认的布局交易排队第 21 号，评估结束后执行；草稿暂不能修改」
- **布局交易结果：** 「（排队第 21 号）布局已应用到游戏并保存：回执（t=1083，场地 F01）：出售 #8；净额 -14 C」
- **恢复触发后的拒绝：** 「（排队第 1 号）未改为科研优先：正在补算离线时间，完成后才能操作；（排队第 2 号）布局未应用：正在补算离线时间，完成后才能操作」

**请审的点：**
- 状态栏第二行的「经营提示」会显示上一条主提示，例如 U4 中仍是 U3 的「（排队第 20 号）未改为科研优先：已经是科研优先」。这是既有行为，本次没有改。
- 恢复触发后，拒绝原因沿用 `RECOVERING` 的既有文案「正在补算离线时间」。

## 4. 运行（`drivers/s1ui_seq.sh`，一次一个引擎，遇第一个 NOT PASS 即停）

| 标签 | runner / 参数 | 结果 |
|---|---|---|
| s1-ui | `ft05_s1_ui_runner`，U1–U5 | 60 / 0 |
| s1-sess | `ft05_s1_session_runner`，J1–J7 | 246 / 0 |
| reg-ft07ui | `ft07_ui_runner` | 469 / 0 |
| reg-ft07s | `ft07_session_runner` | 280 / 0 |
| reg-ft04s | `ft04_session_runner` | 176 / 0 |
| reg-m1 / reg-m1fb | `m1_runner` / `m1_feedback_runner` | 754 / 0；71 / 0 |
| reg-ft03ui | `ft03_ui_runner` | 199 / 1，为声明的既有失败 |
| reg-b04 | `ft09_b04_runner` | 210 / 0 |
| reg-ft05 | `ft05_runner` | 2629 / 0 |
| v03-load / reopen / reject / demo | `ft05_v03_runner`，输入为 HEAD 中 `run-20261016T161744Z-v03/inputs` 的 blob，只读 | 73 / 0；19 / 0；172 / 0；45 / 0 |

- **选取理由：**
  - 本次只改了 `formal_main`、`layout_dialog` 和 `reasons`，所以重跑了所有挂载 Main 场景或布局视图的 runner，以及 Session 和 FT-05 主 runner。
  - 模型和 Session 代码与 S1 证据（5644bab0）逐字节相同，因此 `ft05_s1_job_runner`、V09 pump 和 `ft03_model_runner` 没有重跑。
- **开发运行（sandbox 外，不属于本证据集）：**
  - 上表各项结果相同；
  - 另外 `ft03_model_runner` 397 / 0，`ft04_model_runner` 258 / 0，`ft07_store_runner` 720 / 0；
  - `ft07_model_runner` 带 `--cases=…/run-20261018T084124Z-s9/a01-cases-v1.json` 时为 205 / 0；
  - V09 pump solar 和 dense 各 9 / 0。

## 5. 快照与隔离

- **wrapper：** `drivers/s1ui_run.py` 与 S1 证据的 `s1job_run.py` 相同，只是：
  - 加了 `s1ui` runner（列入 SCRATCH_OUT）；
  - canary 文字改为 #132；
  - 改了 docstring。
- **快照：** 由 `git archive HEAD`（66f2f401）生成。
  - 无 overlay，86 个跟踪文件断言与 HEAD 逐字节相同；
  - 产品树与 HEAD 相同，未跟踪的只有 `.uid`。
- **隔离：**
  - sandbox-exec，HOME canary 见 `home-canary.json` 和 `run-20261018T160256Z-s1ui-home-canary/`；
  - 默认存档根和受监视路径的元数据前后相同；
  - 每次启动前后做进程门禁；
  - launch guard 为 3dc7983 的 9c969b4d；
  - 纹理缓存 651 个，按 md5 绑定；
  - WATCHDOG 1800 s，未触发。

## 6. 限制（未完成，不能据此声称）

- **未测原生窗口：** 只跑了 headless，没有原生窗口，没有截图，也没有长文案在 100 / 125 / 150% 下的排版检查。
- **未测成本（#131）：** 包括 `Session.frame` / `_process` 的分布，以及真实墙钟下的追赶。
- **S2 未开始，** 须经独立复核放行。
- **ONLINE 作业超过 1 s 时，单调时间继续累积额度。** 这个问题仍按处置方案的 S1 边界处理，本次没有改。
- **不出包：** 本次没有出包，也没有更新 FT-05 报告。

## 7. 文件

- `drivers/s1ui_run.py`（`b0b0e18a…`）、`drivers/s1ui_seq.sh`（`70cedf2b…`）、`drivers/launch_guard.py`（`9c969b4d…`）。
- `inputs/`：V03 的只读输入。
- `<label>/result.json`；`<label>-*.json`、`-stdout.txt`、`-stderr.txt`。
- 不入库：`source/`、各标签下的 `scratch/`。
- `SHA256SUMS` 覆盖本目录所有入库文件，以及 canary 的 `own-marker.txt`。
