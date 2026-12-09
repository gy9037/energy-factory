# FT-07/FT-02 save layer：非普通节点静态保护补丁（派工）

状态：**dispatched（2026-10-22 18:35）**。产品源单写；一任务一会话；不自我验收。
工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
起点：12 档终验 HEAD `aa1b0570`。
新分支：`feature/ft07-save-special-node-guard`。
时限：**4h 硬上限；2h 检查点**。

## 依据（S0 已限定复核）

- 报告 `P/docs/verification/FT10-S0-file-type-probe.md`；统筹 `R/research/2026-10-22-FT10-s0-coordinator-acceptance.md`。
- S0 结论：Godot 4.7.2 无 lstat/类型/nlink API；静态 FIFO/socket 可间接判定（`FileAccess.file_exists=false`、`DirAccess` 侧可见、`get_size=-1` 等未文档化语义）；静态打开安全失败；竞争替换可永久阻塞；`rename` 到 FIFO/socket/悬空链接目标会静默替换。
- 现有风险点：`world_store.gd:350-352/390`、`blueprint_store.gd:233-234/612/627` 的 `file_exists` 判缺＋`rename` 对 FIFO/socket target 静默替换。

## 目标（只做静态保护，不承诺消除竞争）

1. 先用 Godot 实测确认本机 4.7.2 下，FIFO/socket/链接到 FIFO/socket 在：
   - `FileAccess.file_exists`、`DirAccess.dir_exists_absolute`、父目录 `DirAccess.get_files/get_directories`、`FileAccess.get_size`、`DirAccess.get_size`、`OS.execute("stat")` 的表现；
   - 记录为测试/诊断证据；不得凭 S0 文本直接假设。
2. 在 `world_store.gd` 与 `blueprint_store.gd` 增加最小“静态条目存在/非普通即拒绝”保护：
   - 目标/pending 在写入/rename 前，若目录成员已存在（含 FIFO/socket/链接/目录等非普通节点），返回失败/只读，不覆盖、不删除、不改名；
   - 正常普通文件路径的保存行为不变；错误信息可读，进入现有 `SAVE_FAILED`/只读路径；
   - 不调用外部 `stat` 作为产品运行时依赖（如必须，先停下报 blocked/方案，不在游戏里起子进程）；
   - 不尝试实现原子 no-replace；竞争窗口在报告/README 明确保留为残余风险（S0 B3/合同另定）。
3. 测试（test-only 夹具可新增）：
   - 正常 world/blueprint 保存仍成功；
   - world target=FIFO、pending=FIFO、target=socket、target=链接→FIFO/socket：保存失败、节点类型/内容不变、无删除/替换；
   - blueprint target=FIFO/socket：同样失败且节点不变；
   - 普通文件已存在仍拒绝覆盖（既有行为）；
   - 变异负控：去掉新保护后，至少 FIFO/socket 用例应失败（证明测试能抓住旧行为）；保留失败 run。
4. 全量回归 0 failures、final PASS；旧 run/旧证据 0 diff；不改经济/五 JSON/schema/合同；不 push/PR/merge。

## 不做

- 设置持久化/SettingsStore、FT-11；不改 `world_store`/`blueprint_store` 之外的产品文件（除非编译/调用点必须，须在报告说明）；不做完整 no-replace/TOCTOU 消除；不做 Windows 命名管道/device/reparse；不跑性能/24h。

## 交付

- 产品最小 diff＋tests＋证据；报告 `P/docs/verification/FT07-save-special-node-guard.md`；交接 `P/docs/handoff/handoff-ft07-save-special-node-guard-20261022.md`。
- 报告分列：S0 映射、实测类型矩阵、改动点、正常/特殊/链接/负控、残余竞争、run 计数、旧证据 0 diff、未做/未验、P1/P2/P3、模型/session、绝对路径。
- 状态 review；PM 首验→统筹终验；不关闭 M2/FT-07。
