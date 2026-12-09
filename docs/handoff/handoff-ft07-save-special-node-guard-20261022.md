# 交接：FT-07/FT-02 save layer 非普通节点静态保护

2026-10-22（Asia/Shanghai）。状态 **review（P1-1 已修复，待 PM 复审）**；执行者 OpenCode／DeepSeek（`ollama-cloud/deepseek-v4.1-flash`），session ID 执行者侧不可见；唯一执行者。未 push／PR／merge；不自我验收；不关闭 M2/FT-07。

## 一、位置与提交

- 产品根：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`
- 分支：`feature/ft07-save-special-node-guard`，起点 `aa1b0570`；当前 HEAD 以 `git rev-parse HEAD` 为准（本交接所在 docs 提交为 HEAD）
- 初版产品：`b7d409da946b91bdd15b54ca32b6887ea7d2def1` `fix(save): refuse static non-regular target/pending entries (FT-07/FT-02)`
- 初版测试：`467987d63013e85fdf747265f6ce2a13696a97eb` `test(ft07): cover static FIFO/socket/link save guard (FT-07/FT-02)`
- P1-1 返修：`1c82d8fb23a5d47eabc4b972fdd0c4ee2a6a0d7f` `fix(save): refuse case-variant target/pending aliases (FT-07/FT-02)`（产品 + 测试）
- 探针证据：`d9e6a5711ca04a61f61bb678c0656c6c7b753262`；`08a2cf14` 补录 `DirAccess.file_exists`
- 全量受保护 run 源：`1c82d8fb23a5d47eabc4b972fdd0c4ee2a6a0d7f`（产品/测试与当前分支除 docs 外 0 diff）
- 报告：`P/docs/verification/FT07-save-special-node-guard.md`
- 本交接：`P/docs/handoff/handoff-ft07-save-special-node-guard-20261022.md`

## 二、做了什么

- `src/formal/save/world_store.gd`：新增 `member_kind`（父目录枚举，识别 FIFO/socket/目录/链接/普通/缺失；缺失或不可打开 fail closed）与 `_exists_error`；`commit` 在写 pending 前、pending 写完后、rename 前拒绝已存在的目标/pending，不覆盖/不删除/不改名。
- P1-1：`member_kind` 精确名未命中后不再直接 `absent`，先用 OS 路径解析兜底 `da.is_link`、`DirAccess.dir_exists_absolute`、`da.file_exists`、`FileAccess.file_exists`；全部为假才 `absent`。覆盖大小写不敏感 APFS 上 `World-2.JSON`／`World-2.JSON.pending` 等别名。注意 4.7.2 的 `DirAccess.file_exists`／`is_case_sensitive` 是实例方法，不能静态调用。
- `src/formal/save/blueprint_store.gd`：`_exists_error` 委托 world；`_commit` 在写前/写后/rename 前同样拒绝；`_scan` 原有 unknown/read-only 屏障保留。
- B05 新增 `B05-case` 与 world/blueprint 大小写别名（普通文件与 FIFO、target 与 pending）；仅在 `da.is_case_sensitive(root) == false` 时执行，敏感卷跳过。
- 产品运行时无 `OS.execute`/`stat`/Python/`mkfifo`/子进程；普通文件正常保存不变，普通已存在仍按“已存在，不覆盖”拒绝。
- 未改经济/五 JSON/schema/合同/`codec.gd`/`save_root.gd`/设置持久化；产品 diff 仅两个 save 文件（累计 +60/−3、+15/−6），测试累计 +402。

## 三、证据与数字

- Godot 4.7.2.stable.official.ed1daf0bf，binary SHA `c7cccbf8…18ccf`；macOS 15.7.4/APFS。
- 探针：`P/docs/verification/evidence/ft07/run-20261022T1048Z-guard-probe/`；1 进程/15 夹具；`DirAccess.get_size` 不存在；FIFO/socket `FA.file_exists=false`、`DA.file_exists=true`、`get_size=-1`（并打印 ERROR）；父目录成员/`list_dir_begin` 可见；链接→FIFO/socket `is_link=true`。
- 聚焦（返修后）：`run-20261022T1141Z-guard-ci-st/`；`ft07st` **855 checks／0 failures**（B05 135：kind 10、case 3、world 63、blueprint 59），stderr 0B。
- P1-1 负控：`run-20261022T1158Z-guard-ci-mutation/`；旧 `member_kind`（无路径兜底）在同一 runner 上 **855/19 failures**，覆盖全部别名用例。
- 初版变异：`run-20261022T1050Z-guard-mutation/`；整组 guard 移除 **806/20 failures**（旧 runner，不含别名用例）。
- 全量（返修后）：`run-20261022T1145Z-guard-ci-full/`；63 结果（17 compile-only＋46 runtime），**46 job 34,548 checks／0 failures**，**final PASS**；`ft07st` 855/0。`SHA256SUMS.json` 3,007 条目/140,034,930B/manifest `a1fb34a6…ec15b5`；旧证据 0 diff（相对 `1c82d8fb` 仅新增本次三个目录）。
- 计数波动：`ft07ui` 与 `pubd-*` 的 check 数在既有 run 间本来就随随机 key/读者轮次变化；只有 `ft07st` 的 +49 是本补丁预期变化，34,548 与旧 34,503 不能逐 check 对等。

## 四、必须保留的残余风险

- 检查与 `open`/`rename` 之间仍有 TOCTOU；竞争替换可再次造成阻塞或覆盖。**不承诺 no-replace**。
- 写后 pending 检查与读回/rename 之间仍有窗口；硬链接不可识别；Windows 命名管道/保留名/reparse、设备节点、live socket 下保存未测。
- rename 前检查与写后 pending 检查没有确定性的“写后-rename 前植入”测试夹具；初版变异为整组移除，P1-1 只做了定向路径兜底负控。
- Unicode 规范化别名未测；大小写别名只在 APFS 不敏感卷上实测。
- P3-2 的“不可读父目录”测试实际是缺失父目录（`root/missing`）；报告/测试名已改为“缺失/不可打开”，未补 chmod 夹具。

## 五、下一步

1. PM 复审 P1-1：`member_kind` 路径兜底、B05-case 与 world/blueprint 别名断言、`run-20261022T1158Z-guard-ci-mutation`（855/19）、`run-20261022T1141Z-guard-ci-st`（855/0）、`run-20261022T1145Z-guard-ci-full` 的 `final-integrity.json`、`SHA256SUMS.json`。
2. 统筹终验；用户当前 SHA 批准（`1c82d8fb` + 本 docs 提交）；协调者合并。
3. 不关闭 M2/FT-07；不 push/PR/merge；Windows/设备/live socket/Unicode 别名/no-replace 仍保留。
