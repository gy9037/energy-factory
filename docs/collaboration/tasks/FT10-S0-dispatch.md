# FT-10 S0：Godot 非普通文件类型判定探针（派工）

状态：**dispatched（2026-10-22）**。执行者：Claude（Claude Code，Opus 5.5）；**docs/test-only，不改产品源**。
工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`

起点：`feature/ft10-art-p2-badge` @ `5d611f55`（角标加强限定终验）。
新分支：`test/ft10-s0-type-probe`（从 `5d611f55` 新建；只允许 docs/verification、tests/probe、evidence、交接）。
时限：**2h 硬上限；1h 检查点**。

## 必读

1. G0 盘点 `P/docs/verification/FT10-G0-inventory.md` §2.3（Settings/非普通节点门）
2. G0 PM 复核 `R/research/2026-10-22-FT10-g0-review.md` §二(5)、统筹确认 U2
3. 合同 v0.2.1 §7.3（设置持久化/非普通节点/链接）
4. `P/docs/ft02/ft02_launch_guard.py`、`P/src/formal/save/world_store.gd`、`save_root.gd`

## 目标

回答一个问题：**Godot 4.7.2 脚本层能否在设置持久化路径上可靠识别非普通文件（FIFO/socket/device/hardlink），并对链接/父目录/pending/lock 做同等保护？**

- 在 scratch/sandbox 下构造：普通文件、目录、symlink、hardlink、FIFO（`mkfifo`）、Unix socket（Python/`nc -lU`）、device（若可安全创建；不要碰系统设备/根路径）。
- 逐一测试 Godot API/行为：
  - `DirAccess.is_link`、`DirAccess.get_files`、`FileAccess.file_exists`、`FileAccess.open`（读/写）、`FileAccess.get_file_as_bytes`、`DirAccess.get_file_type`（若存在）、`OS.get_user_data_dir` 等；
  - FIFO/socket 打开是否阻塞/报错/崩溃；用超时/子进程隔离，禁止挂死主流程；
  - hardlink 是否可识别（Godot 是否有 nlink API；`OS.execute("stat",...)` 作为外部兜底是否可接受）；
  - 父目录/目标/pending/lock 的 symlink/链接检测是否与 `world_store` 同样有效。
- 记录 Godot 版本、平台（macOS）、调用、退出码、stderr/stdout、是否阻塞、结论。
- 给出 U2 的选项与建议：
  - A 设置仅本会话有效，持久化留 FT-11；
  - B 做原生/平台适配证明类型判定（列依赖/成本/风险）；
  - C 从 M2 移除设置持久化。
- 不实现 SettingsStore、不改产品 `src/assets/content/五 JSON/project.godot`；不改旧证据。

## 测试/证据

- 探针脚本放 `P/tests/probe/` 或 `P/docs/verification/evidence/ft10/s0-.../`（test-only，不 import 产品逻辑）；scratch 用 `--verification-dir`/临时目录；HOME 沙箱、不碰默认根。
- 产物：`P/docs/verification/FT10-S0-file-type-probe.md`（方法、逐 API 结果表、阻塞/崩溃、结论、U2 选项）、脚本、原始日志/截图/SHA。
- 若 FIFO/socket 打开阻塞，必须用超时/子进程隔离，记录并停止该子项，不挂死。
- 1h 检查点：核心 API 结果未出则 WIP＋交接；不硬扛。

## 交付

- 报告 + 交接 `P/docs/handoff/handoff-ft10-s0-20261022.md`；状态 review；不自我验收。
- 完成后 PM/统筹复核；U2 由用户决定；不关闭 FT-10/M2。

## 执行回执（Claude，2026-10-22 ~05:10Z）

- 状态：**review**（未自我验收）。分支 `test/ft10-s0-type-probe`（起点 `5d611f55`）；commits `bb020966`、`35725d99` 及交接 SHA 补记提交；无 PR/合并。
- 报告 `P/docs/verification/FT10-S0-file-type-probe.md`；交接 `P/docs/handoff/handoff-ft10-s0-20261022.md`；证据 `P/docs/verification/evidence/ft10/s0-typeprobe/`（SHA256SUMS）。
- 要点：无类型/nlink API；静态 FIFO/socket 可间接判定且打开即时失败；竞争替换下 `fopen` 3/3 永久阻塞（对照通过）；硬链接 WRITE 写穿；rename 静默替换非普通目标。设备/Windows 未测。建议 U2=A，待用户决定。
