# 交接：FT08 READ 受控 root IO 追踪（2026-10-20）

状态：**harness 准备交 review；未执行 root 追踪；本会话交接后停止待命。**

## 1. 身份、唯一任务与权威入口

- 开发-Codex（临时）；登记 GPT-6.1-Sol / xhigh，运行时档位无独立核验字段；session `term_0facade5-de10-4e10-928c-00c1d2e35a05`。
- 用户新政策：一任务一会话，压缩/退化后换新会话。本次只收口 IO harness，不 sudo、不运行 root tracer、不启动 V021 / D3b / D4、不接新任务。新 Codex 会话只接管这一次 root tracer 验证，仍由用户亲自输入管理员密码。
- 研究根 R=`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`。产品根 P=`R/product/energy-factory-formal-f1`，分支 `feature/formal-f1-foundation`。
- 新会话先读 R/AGENTS.md → R/tasks/F1-formal-playable.md → R/tasks/coordinator-session-handoff.md → 本交接 → P/docs/verification/FT08-READ-root-IO-runbook.md → PM 首建壳 IO 裁定。旧阶段页/聊天不能替代实际任务与固定证据。

## 2. Git 明细与提交边界

- 原 HEAD `0b1921a85deba17c02f8f53e73a6eea38743ddac`：D3b **仅计划**，不实施。
- 本次 harness 固定提交 **`683b809ed66e178942bf41598a2f2591640f61af`**，标题 `test(ft08): prepare controlled root IO harness for review`。10 个新增文件，1385 行；无产品 diff、无旧证据修改、无 overlay、无 run。
- 产品仍与 `88eb781128dbb8a40ae64426c79bc59883eee646` 的 src/formal/content/assets/formal/project/scene/export 字节一致。
- 本交接作为随后 docs commit 归档；该文档 commit 不改变 harness 源。运行时明确用上面的 **683b809e full SHA**，不要把之后文档 HEAD 误当新的执行源。最终交接 HEAD 见本文件的产品仓库提交与交付回报。
- R 不是 Git 仓库。按指定路径写 R/tasks/handoff-io-root-trace-20261020.md；**同字节副本**位于 P/docs/handoff/handoff-io-root-trace-20261020.md，并由产品仓库 docs commit 归档。根路径不是另一个未提交 WIP，也不声称 R 已 commit。
- 本任务无 PR/push/merge/导出包。产品树原有大量未跟踪 uid/generated inputs/source/scratch 未碰、未 stage；不可用 add -A。交接提交后本任务不留源/测试 WIP。

## 3. 已交文件的字节与 SHA256

下表为 harness 固定提交的实际文件；交接自己的 SHA 由最终回报提供，避免自引用。

| P 相对路径 | bytes | SHA256 |
|---|---:|---|
| `tests/formal/read_io/canary.c` | 5721 | `689ea93715bc1087749f731c7044cded293bf605c797aa0db591cf6ea38e6c91` |
| `tests/formal/read_io/driver.py` | 23584 | `ab5b05eec3734a011123f798a15a2399876a470a77e2f7c52c8613b64b7f1510` |
| `tests/formal/read_io/markers.gd` | 1131 | `9e5fc29d50154b1afd9b396179912e5d389e1186f1be5a94121dbf9fcad68491` |
| `tests/formal/read_io/observations_probe.gd` | 1235 | `fef3f4653f4d68927ab7899977785f4d025bd24eb9f05831756b1ead1900864f` |
| `tests/formal/read_io/parser.py` | 11633 | `152a1ed3230f0977dc457ca2559c7279bbf2c2429d17942bf827c510461d0911` |
| `tests/formal/read_io/runner.gd` | 8576 | `76e4c563dba9cadd0c97ca9cdd07be0bfddf0efca232fe321e24744638aa6bd9` |
| `tests/formal/read_io/test_driver.py` | 2200 | `56601706fe947e5a1a298b062f47a222cab2972cbe78a9e0e699c6ec83c2f8cf` |
| `tests/formal/read_io/test_parser.py` | 7471 | `ebeb54ea03da7ab591a52d606df6459767168a699a99ab72162c71e60ab39ea2` |
| `docs/verification/FT08-READ-root-IO-runbook.md` | 14851 | `916d2159c9a956d9db2ff4b3c1cc141370411a98d98b02236b397ec98fd7fbb2` |
| `docs/verification/FT08-READ-root-IO-harness-checks.json` | 7266 | `a023de61c8b5fa30b029f0931d269dac5af18698826f657b0f6faf6e75a8bb02` |

## 4. 实现状态与测量协议（已写，运行未验）

- `driver.py` 非 root：prepare 固定已提交源/源 MD5 对应纹理 cache、构建测试 native、隔离 HOME、原启动守卫/互斥/元数据保护；check 编译门；launch 在 Session/catalog/首次信息壳之前 WAIT_BOOT_GO；status 打印单 PID 的精确用户 sudo 命令；go 核 root tracer 的 UID/argv/唯一 PID + 游戏 lstart/完整 argv/nonce；abort 只结束已核对的自有游戏；analyze 离线归因。
- 真实合法种子、WorldStore commit、原 Main/RecordingSession/真实 frames/8000µs；不伪造 job/queue/DTO。不改变产品，Observations 测试探针只复制承接既有内部状态并调用原查询一次，原返回不改。
- 全流：PC_PRE → BOOT/33 真实步 → Q 冷不同 ID/重复 ID两读者 → C 首次 open 前至完整可见 → U 四页/分页/过滤及内嵌 Q → PC_POST → RAM dump → 等 tracer 退出 → release/原 shutdown/观察器硬门。
- marker 上限8192条，wall 前后夹取+mono；窗口内不写日志/JSON/截图、文件哈希/目录快照、控制子进程/握手 IO。WAIT 与 TAIL 的文件轮询/输出单列，trace 不删。
- 同 Godot PID 的 test-only C 校准入口：真实 open/write/fsync/read/mmap-touch/close + 自建127.0.0.1 TCP connect/accept/send/recv，环境→RAM 保留 PID/TID/FD/临时端口/结果；不用 Python 子进程冒充。无需 SDK/签名/entitlement/SIP 修改。加载失败即 NOT RUN，不扩大权限。
- parser：PROCESS 后缀为 TID；PID 以唯一 root tracer argv 独立绑定。Q 和 U/C 内 query 零 IO；C 必要且完整路径已绑定的资源读单列；FD close 后失效。TOD±duration 保守归因；缺首/尾任一九类正控/空 trace→NOT RUN；未知/截断/边界/钟跳/丢事件→INCONCLUSIVE；其他窗口网络不借 loopback 豁免；默认档/输入/健康最终硬门均须过。

## 5. 验证结果与明确未验

**已验证，仅静态/合成：** parser 15 tests PASS；driver 身份门禁5 tests PASS；4个 Python文件 AST PASS；C `-fsyntax-only -Wall -Wextra -Werror` PASS；CLI help PASS；staged diff check PASS；产品相对基准零 diff。结果/命令/输出/文件 SHA 在 checks JSON。

初版合成测试两次15/1：测试把破坏 PC_POST/PC_PRE span 后的缺正控 NOT RUN 误要求为 INCONCLUSIVE；已改成“query缺exit/overflow为INCONCLUSIVE，破坏PC_PRE的坏时钟为NOT RUN”精确期望。parser 门禁未放宽。checks JSON 保存经过，不把它们当产品失败或真实动态 IO。

**NOT RUN：** Godot check-only、游戏 runtime、dylib 实际构建/加载与正控执行、fs_usage、sudo/root、Q/U/C动态IO判定。未建立任何 IO run。READ IR-READ-01/P2 仍待验，不因本补交关闭。此 harness 尚需统筹审查；执行者不自我验收。

**风险：** GDScript override/原生 ABI/动态扩展的实际兼容未验；root/kernel/TCC能力未验；fs_usage截断路径/FD缺失/线程异步/格式差异可能导致INCONCLUSIVE；首壳资源本来可能已被地图使用，必须分壳冷与资源/系统缓存未知，不能称全冷或全程零IO；60s tracer含WAIT/TAIL噪声但必须原样保留。任何编译/保护/互斥失败，先停并报具体证据，不让用户先输密码。

## 6. 新会话下一步与待用户 sudo 时点

1. 只读核对以上 commit/每文件SHA与runbook，再核任务授权/用户窗口；不接 V021/D3b/D4。
2. 统筹审核 harness/runbook后，普通用户终端按 runbook §4 固定源 **683b809ed66e178942bf41598a2f2591640f61af**、fresh新目录，执行 prepare/check。产品仍零diff。守互斥与默认档保护；首个失败停并留 partial/原日志。
3. 通过后按 §5：A普通用户 launch→WAIT_BOOT_GO并打印PID；**B由用户本人**运行A打印的 `sudo /usr/bin/fs_usage -w -f filesys -f network -t 60 单个实际游戏PID > 绝对新run/trace.txt 2>&1`，密码只在B提示时输入。助手/脚本不 sudo、不收密码、不全局抓取。
4. B已启动后C普通用户go；预/后正控均必须在原trace可见。测量30s watchdog、tracer60s、release等待75s；仅用户能在B Ctrl-C停止root tracer，driver只处理自有普通用户游戏；不强行续跑/重试。
5. A/B结束后离线analyze，保留原 trace/markers/进程/argv/保护/health/analysis与SHA索引。若canary缺失NOT RUN、未知归因INCONCLUSIVE，不将空输出当零IO。补测报告交PM/Codex独立复核；不直接宣布READ/Stage D/M2通过。
6. 若需要适配真实工具格式或修harness，先据原行/实际编译错误定点说明；新源新run，旧失败不动。若涉及产品/公共DTO/五JSON/保存/新增权限，先停报，不自行扩范围。

## 7. 必须承接的旧证据与未启动计划

- READ报告 P/docs/verification/FT08-Stage-D-D3a2-1e.md：38,332B / `73be329b0b946c4de242c6875e73540a52f49e2914fd22731f718ab2dafe8b7a`。
- READ复核 R/research/2026-10-20-FT08-stage-d-d3a2-1e-read-review.md：实际17,247B / `690c8ea6900b5838d80ac930a526e687e328a1d4117cc4dcc6c563bc13efd68a`；P2 IR-READ-01 动态IO未验。旧17,235B/38c身份不用。
- PM裁定 R/research/2026-10-20-FT08-read-first-shell-io-ruling.md：8,366B / `b107f7c204ca3a17bc64cbc2d79ac4ad22d0d4c33c40295dc43d02acbf965852`。
- 功能限定4075/0：P/docs/verification/evidence/ft08/run-20261019T205100Z-read（固定4ec2810b：dto3019/0、cursor691/0、browse148/0、predict47/0；notify29/2和final FAIL保留），及 run-20261019T205800Z-read-notify-r2（固定b7c10dd3：notify170/0；io非rootfs_usage exit1；final INCOMPLETE）。索引157/70 members；旧56个run/5705项原样承接，不重写、不重跑功能消红。
- V021仅计划：`FT08-Stage-D-D3a2-1f-plan.md`，25,419B / `a85d07faa255e1a3d28a652c49f1d7bf892a2295aab555c47ee38d3d84dc63cc`，0dde4160归档，未建run/未实施。
- D3b仅计划：`FT08-Stage-D-D3b-plan.md`，31,489B / `3796c547d82e1c4fe414c783d181d08920123f9ff95837292d2c5f6881175c02`，0b1921a8归档；A基线/堆/帧归属端点待核，未benchmark。旧13.274/95.907与1e9预算边界保留。

本次为 harness 准备完成/交接通知，需统筹审查后由新会话承接用户执行步骤；不重复请求A/B/C。交接归档后，本会话停止待命。
