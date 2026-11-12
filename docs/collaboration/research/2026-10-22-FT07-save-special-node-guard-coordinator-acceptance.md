# FT-07/FT-02 save layer 非普通节点静态保护：统筹终验（限定）

2026-10-22（Asia/Shanghai）。统筹5 `term_c9964c12-8451-4b7b-beab-c11cdd9280e5`。本终验未参与执行；独立读取修复源、受保护 run、manifest 与两轮 PM 报告，并复算关键计数。结论：**接受 save layer 静态非普通节点保护（含 macOS APFS 大小写别名）为限定修复；P1-1 关闭、P1=0。不关闭 M2/FT-07；TOCTOU/no-replace、Windows、Unicode、live socket 等残余仍开放。**

## 一、身份与交付

| 项 | 值 |
| --- | --- |
| 分支 / 起点 | `feature/ft07-save-special-node-guard` / `aa1b0570` |
| 提交链 | `b7d409da` fix → `467987d6` test → `d9e6a571`/`08a2cf14` probe → `153c9d0e` docs → `f457da3b`/`d58ea99c` docs → `1c82d8fb` P1-1 fix → `b5e9d522`/`160f894b`/`30b63068` docs |
| 产品范围 | 仅 `src/formal/save/world_store.gd`、`blueprint_store.gd`；tests `ft07_store_runner.gd`＋`ft07_guard_fixtures.py`；docs/证据；其他 src/content/五 JSON/schema/合同/设置持久化 0 改 |
| 受保护 run | `run-20261022T1145Z-guard-ci-full`；63 结果/46 runtime job **34,548/0**、final PASS；`ft07st` 855/0、`ft07ui` 19,819/0、`ft10m` 3,001/0、`m1` 766/0 |
| manifest | 3,007 条目 / 140,034,930 文件字节 / 自身 SHA256 `a1fb34a6a5971956ebb7caf342da7aa5b450df95c983ff4289911d5df1ec15b5` |
| 报告 / 交接 | `P/docs/verification/FT07-save-special-node-guard.md` 26,780B/SHA256 `fa90c93bc59e46a2685dec8e07ec57e9edea7ac13ccb7e53f90a0ab908a1bdf2`；`P/docs/handoff/handoff-ft07-save-special-node-guard-20261022.md` 5,567B/SHA256 `4f59295655b7a41433f8bcfff3d986d03ab32d1e658ea04d994cf664dc44e601` |
| PM 首验 | `R/research/2026-10-22-FT07-save-special-node-guard-review.md` 22,617B/SHA256 `1bf8101caf61a6870e67cb05c19b47ceb61f3e75d41d8c255817ac54494adf78`（needs-fix P1-1） |
| PM P1 复审 | `R/research/2026-10-22-FT07-save-special-node-guard-p1-confirm.md` 5,879B/SHA256 `c9c1abc7d771558f686c9316f47abe5b6d81f72a093c918745d70ac1b7215949`（P1-1 关闭、acceptable limited） |

## 二、独立复核（判据）

1. **范围**：`aa1b0570..HEAD` 非证据改动仅两 save 源＋两个 test/fixture＋报告/交接；`content/`、五 JSON、schema、合同、设置持久化、其他 src 0 diff；tracked clean。
2. **P1-1 闭合**：`world_store.gd:63-87 member_kind` 在精确名枚举未命中后，用 OS 路径解析兜底 `da.is_link(full)`、`DirAccess.dir_exists_absolute(full)`、`da.file_exists(full)`、`FileAccess.file_exists(full)`，四项全假才 `absent`；精确名命中但路径检查失败时 fail closed。`blueprint_store.gd:236-237` 委托同一 `_exists_error`，写前/写后/rename 前三处检查闭合。
3. **测试**：B05 共 135 checks；大小写别名仅在 `case_insensitive(root)` 时断言；world target/pending × 普通/FIFO、blueprint target/pending × 普通/FIFO 均有拒绝文案、节点类型/字节不变、无小写 target/pending；定向负控 `run-20261022T1158Z-guard-ci-mutation` 855/19，覆盖别名用例；正常保存/普通已存在/pending 代际未回归。
4. **产品无子进程/新依赖**：`src/formal/` 无 `OS.execute`/`mkfifo`/`stat`/`python3`/`get_size`；无外部 stat。
5. **run/证据**：63 结果精确集合（46 PASS＋17 compile-only），final pass true；46 runtime 34,548/0；manifest 3,007 项与报告一致（PM 复算条目/字节/自身 SHA；本终验抽核 self SHA）；旧证据 `1c82d8fb..HEAD` 4,576 A、0 M/D；报告在 P1 修复后重写 P1=0，P3-2 措辞已改。
6. **残余**：TOCTOU/no-replace 未消除；写后-rename 前植入无确定性夹具；Windows 命名管道/保留名/reparse/junction、设备节点、live socket、Unicode 规范化别名、硬链接不可识别；均明确保留，不写成完整修复。

## 三、P1/P2/P3

**P1：0（本任务范围；P1-1 关闭）。**

**P2（跟踪，不阻断本限定接受）：**

1. TOCTOU：check→open、check→rename、pending 写后检查→读回/rename 之间仍可替换；不承诺 no-replace。
2. 写后 pending／rename 前分支无确定性“写后-rename 前植入”夹具；定向负控只覆盖路径兜底。
3. Windows 命名管道/保留名/reparse/junction、设备节点、持续监听 live socket 未测。
4. Unicode 规范化别名未测；当前只实测 APFS 大小写别名。
5. 硬链接不可识别；竞争植入硬链接无法区分。

**P3：** 不可读父目录 chmod 夹具未补（仅改措辞）；HOME canary 标记未跟踪/不在 manifest；执行者 session ID 未记录；性能未测。

## 四、接受范围与声明

**接受（限定）**：静态已存在 target/pending 的非普通节点保护——FIFO/socket/目录/链接/普通已存在，大小写不敏感 APFS 别名（普通/FIFO）均拒绝，不覆盖/删除/改名；正常保存、普通已存在拒绝、pending 代际不变；对应 tests/负控/受保护 run/manifest/旧证据。

**不接受 / 不声明**：完整 no-replace/TOCTOU 消除、Windows 命名管道/reparse/junction/设备节点/live socket、Unicode 规范化别名、硬链接、24h/性能、设置持久化、M2/FT-07 整体完成。**S0 P2 的“静态 FIFO/socket target 替换”补丁可记为本限定修复关闭；竞争/平台残余仍开放，不等于 save layer 全部完成。**

**复核链说明**：非执行者 PM 首验发现 P1-1；执行者同分支修复；PM 复审关闭；统筹5 独立复核终验；未另起 Codex 第三方盲审（资源约束），不冒充第三方盲审。分支未 push/PR/merge；用户当前 SHA 批准与协调者合并仍必需。

## 五、下一步

1. 美术接入硬门禁解除：从 `30b63068` 起分支，接 F01/F02 夜图、22 类菜单 B、缩略图主题（PM addendum）。
2. FT-06 剩余/FT-04-05 lane、首次玩家（U1/U3）、M2 打包。
3. 平台/竞争残余（Windows/Unicode/live socket/TOCTOU）在 M2 前按风险另立，不阻塞当前静态修复。
