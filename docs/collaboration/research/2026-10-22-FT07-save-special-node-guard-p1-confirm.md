# FT-07 save layer P1-1 修复：PM 只读复核

2026-10-22（Asia/Shanghai）。对象：`feature/ft07-save-special-node-guard` @ `30b63068`。结论：**P1-1 关闭；本项 acceptable (limited)**。P1=0 仅限已覆盖的静态已存在节点（含 macOS APFS 大小写不敏感别名），不等于 TOCTOU/no-replace、Windows、Unicode、live socket 已解决。不自我验收，不关闭 M2/FT-07。

身份：OpenCode／DeepSeek（`ollama-cloud/deepseek-v4.1-flash`），PM 复审（非执行者）；只读，未运行 Godot／引擎、未改产品/测试/证据、未 push。标记：[已验证] 读 Git/文件/证据并复算；[推断] 平台语义推理；[待验证] 需后续实测。

## 1. P1-1 代码闭合 [已验证]

`world_store.gd:63-87` 的 `member_kind` 现在先精确枚举，未命中不再直接 `absent`；在 `:76-84` 用 OS 路径解析兜底：

- `da.is_link(full)`、`DirAccess.dir_exists_absolute(full)` → `nonregular`
- `da.file_exists(full)` → FIFO/socket 等非普通节点
- `FileAccess.file_exists(full)` → 普通文件

只有四项全假才 `absent`；精确名已命中但路径检查失败时仍返回 `nonregular`（fail closed）。因此大小写不敏感 APFS 上真实名 `World-2.JSON`／`World-2.JSON.pending` 而调用小写名时，普通文件返回 `plain`（`_exists_error` 拒绝“已存在”），FIFO/socket/目录/链接返回 `nonregular`，均在写 pending 前拒绝（`world_store.gd:401-405`）；写后 pending 检查（`:421`）与 rename 前目标检查（`:431-433`）同样生效。

`blueprint_store.gd:236-237` 的 `_exists_error` 委托 `WorldStore._exists_error`；`_commit` 的写前/写后/rename 前三处检查（`:582-586`、`:605`、`:620-622`）因此同样闭合。`_scan` 的 unknown/read-only 屏障未变。

## 2. 测试与负控 [已验证]

- B05 共 135 checks（B05-kind 10／case 3／world 63／blueprint 59）；聚焦 `run-20261022T1141Z-guard-ci-st` 855/0，stderr 0B；全量 `run-20261022T1145Z-guard-ci-full` 的 `ft07st` 855/0。
- 别名用例仅在 `case_insensitive(root)`（`DirAccess.open(root).is_case_sensitive(root)==false`，`ft07_store_runner.gd:346-349`）时执行；大小写敏感卷走 skipped check（`:1339-1340`、`:1487-1488`、`:1643-1644`）。
- world 覆盖 target/pending × 普通/FIFO：`:1431-1488`；blueprint 覆盖 target/pending × 普通/FIFO：`:1588-1642`。断言包括拒绝文案、节点类型/字节不变、无小写 target/pending、目录/文件快照不变。
- 定向负控 `run-20261022T1158Z-guard-ci-mutation`（去掉 `member_kind` 路径兜底）855/19，失败覆盖 B05-case 2、B05-world 7、B05-blueprint 10，含全部别名 target/pending 普通/FIFO 用例。说明测试确实抓住旧行为，不是空断言。
- 普通保存未回归：B05 “normal world save still succeeds”、既有普通已存在拒绝、B03 pending 代际用例均 PASS；全量 34,548/0。

## 3. 交付、报告与计数 [已验证]

- 分支/HEAD：`feature/ft07-save-special-node-guard` @ `30b63068`；`1c82d8fb` 为 P1-1 产品+测试修复，`b5e9d522`/`160f894b`/`30b63068` 为后续 docs。tracked clean。
- 范围：`aa1b0570..HEAD` 非证据改动仅 `src/formal/save/world_store.gd`、`blueprint_store.gd`、`tests/formal/ft07_store_runner.gd`、`ft07_guard_fixtures.py`、报告、交接；`content/`、五 JSON、schema、合同、设置持久化、其他 src 0 diff。
- 产品源码 `OS.execute/mkfifo/stat/python3/get_size` 0 命中；无新依赖。
- 报告/交接：26,780B／`fa90c93b…bdf2`、5,567B／`4f592956…e601`；产品四个关键 SHA 与报告 §11 一致。
- 全量：63 结果精确集合（46 PASS＋17 compile-only），`final-integrity.json` pass=true；46 个 runtime job 合计 34,548/0；`ft07st` 855/0、`ft07ui` 19,819/0、`ft10m` 3,001/0、`m1` 766/0；`ft07st-01-stderr.txt` 0B。
- manifest：3,007 条目／140,034,930 文件字节／SHA256 `a1fb34a6…ec15b5`，与报告一致；条目数、字节总数与 manifest 自身 SHA 复算一致（未逐文件重算全部 3,007 个 SHA）。
- 旧证据：`1c82d8fb..HEAD` 证据 diff 4,576 A、0 M、0 D；分支累计非 `A` 为空。
- 报告 P1=0：当前版本在修复后 `b5e9d522` 重写，并明确“P1-1 已修复、待复审”；`d58ea99c` 的旧 P1=0 是首验前版本，已被 PM 首验 P1-1 推翻。P3-2 措辞已改为“缺失/不可打开父目录”（报告 `:200`、测试 `:1328`、交接 `:42`）。

## 4. P1／P2／P3 与结论

**P1：0（本任务范围；P1-1 关闭）。** 仅指上述静态已存在节点保护；不是完整 no-replace。本轮未发现新的 P1 级真实缺陷，无需追加最小返修。

**P2（跟踪，不阻断本次 P1-1 关闭）：**

1. TOCTOU：check→open、check→rename、pending 写后检查→读回/rename 之间仍可被替换；不承诺 no-replace。
2. 写后 pending／rename 前分支没有确定性的“写后-rename 前植入”夹具；定向负控只覆盖路径兜底。
3. Windows 命名管道/保留名/reparse/junction、设备节点、持续监听 live socket 未测。
4. Unicode 规范化别名未测；当前只实测 APFS 大小写别名。
5. 硬链接不可识别；竞争植入的硬链接无法区分。

**P3（记录）：** P3-2 已改措辞但未补 chmod 不可读父目录夹具；HOME canary 标记仍未跟踪/不在 manifest（P3-4）；执行者 session ID 仍不可见（P3-1）。

**结论：acceptable (limited)。** P1-1 可关闭，报告可作为本轮复核记录定稿；建议进入统筹终验与用户当前 SHA 批准。仍不得把 P2 写成已消除，也不由本报告关闭 M2/FT-07。若未来要求 no-replace／Windows／Unicode／live socket，需另立最小返修与实测。

边界：本轮只读，未运行 Godot，未改产品/测试/证据，未 push；不是 Codex/第三方盲审，不自我验收。
