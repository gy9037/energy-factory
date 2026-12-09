# FT08 READ：r7 超时归档（2026-10-20）

状态：**用户要求本轮停止并待命；r7 FAIL_TIMEOUT_NO_GO；动态 IO 为 NOT RUN，IR-READ-01/P2 保留。** 未完成 READ / Stage D / FT-08 / M2 验收，不自动创建 r8。

## 固定身份与范围

- 产品根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`；分支 `feature/formal-f1-foundation`。
- r7 执行源：`720cbb1568b5fbef28472587973306773a9bd497`；初始 harness 源 `683b809ed66e178942bf41598a2f2591640f61af`。后续归档提交仅保存文档/证据，不能替代该执行源。
- 本轮执行 Codex；API 未提供可独立核验的具体模型档位与会话 ID。可核验的普通 Orca shell 句柄见下表；不冒充独立审查。
- 只做 test-only IO harness 和既有授权非 root 操作，无产品、公共 DTO、五 JSON、真实 HOME 权限变更；无 sudo/fs_usage 代执行，无密码采集。V021/D3b/D4 未接。
- 本地源码修订链：`3c3ac9bf` 隔离空默认目录预建 → `70026889` 自有 shader cache 重定位 → `89f667e5` canary open/fstat、原始 bytes/surrogateescape → `720cbb15` 固定 C 先轮询流程。均不合并/发布；无 PR/push/merge。

## r7 实际结果

| 项目 | 实际结果 |
| --- | --- |
| test_parser | 17/0，exit 0；含 bytes SHA 与非 UTF-8 可逆/不可 PASS 回归 |
| test_driver | 8/0，exit 0；含默认档/缓存分账、analyze 缺正控 NOT RUN 与 C 身份匹配回归 |
| prepare | PASS；同源无 overlay，native 仅构建；HOME 拒读写/缓存可写且存档兄弟拒写正控通过 |
| check | PASS，Godot --check-only exit 0，stderr 0B，默认档元数据相同 |
| A | 到 WAIT_BOOT_GO，PID 4772；后等待窗口结束，exit 2，wall 308.246s |
| C | 新建后先轮询，实测超过90秒（90.327614581s）才准备B；620轮后于 2026-10-20 10:27:34 +08:00记 FAIL_TIMEOUT_NO_GO，trace_exists=false |
| B | Orca干净shell预设umask 077/noclobber；只粘贴单行命令，未传 --enter（accepted 231B）；旧PID/命令现已失效 |
| 保护 | default_metadata_identical=true，contents_read=false，changed_input=[]；产品范围相对88eb7811零diff |
| IO/正控 | trace/go/tracer绑定不存在；PC_PRE/PC_POST、Q/U/C未执行，IO为NOT RUN |
| analyze | 未执行；analysis.json/final.json不存在，不制造空 trace 或伪 final |

C 轮询和 A 的等待失败是本次受控执行未完成；本报告不据此判产品失败。A 的 game-exit `reason=normal` 是 driver 退出路径记录，**exit=2 不代表测量通过**。窗口内未观察到有效trace，不推断用户端是否进行了未被观测的操作。

| 角色 | Orca标签 | 句柄 |
| --- | --- | --- |
| A | FT08 r7 A gates launch | `term_dab17be8-3c5a-42bc-b6df-76a8b4381c28` |
| C | FT08 r7 C polling first | `term_652a8faa-e65d-40ec-a04a-66ff1f861d04` |
| B | FT08 r7 B 用户按回车 | `term_cceb22dd-29b5-49a5-88c8-4fcac8f12ab6` |

## 字节与证据绑定

run 绝对路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/evidence/ft08/run-20261020T022125Z-read-root-io-r7`。

原始命令/四步stdout+stderr/退出码位于同级 `run-20261020T022125Z-read-root-io-r7-preflight`；固定输入、compile、保护和游戏退出原件位于run。`archive-index.json` 逐项绑定55份本轮记录，另列两份native二进制SHA；后续新增归档说明与索引本身不自引用。source/导入cache/home/engine-cache与native二进制保留本地，不额外stage成庞大副本；源码由固定commit与fixed-input的1442文件映射绑定。

归档diff检查仅报告五份原始输出的既有格式：prepare-stdout尾空格，以及compile stdout、compile/runtime godot.log、运行stdout末尾空行；为保持原始证据SHA，不删改这些字节。报告/交接本身另做格式检查。

- 引擎 SHA256：`c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf`。
- 原 guard SHA256：`9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330`。
- sandbox SHA256：`b3f8e3bc7fb4d7f9192c673f7dc5775966b2b2352f640c55adbfc72766711b04`。
- `verification-summary.json` 是 go前非root检查点，不是动态IO验收；最终待命/失败记录是 `operator-stop-record.json`。

| 固定源文件 | bytes | SHA256 |
| --- | ---: | --- |
| `docs/verification/FT08-READ-root-IO-harness-checks.json` | 7266 | `a023de61c8b5fa30b029f0931d269dac5af18698826f657b0f6faf6e75a8bb02` |
| `docs/verification/FT08-READ-root-IO-runbook.md` | 20025 | `802e116f5ed97d581eb0cf1dd9613dc94d1d347727864242b44ac16407710d55` |
| `tests/formal/read_io/canary.c` | 6279 | `151b8ddaac261ca37c49bb06b20015c7408434542668973b5203919554d30ebf` |
| `tests/formal/read_io/driver.py` | 26112 | `1c78d33b31459a693a61da21e19856ba1860bdaf321203693c6fb3ff98ce3992` |
| `tests/formal/read_io/markers.gd` | 1131 | `9e5fc29d50154b1afd9b396179912e5d389e1186f1be5a94121dbf9fcad68491` |
| `tests/formal/read_io/observations_probe.gd` | 1235 | `fef3f4653f4d68927ab7899977785f4d025bd24eb9f05831756b1ead1900864f` |
| `tests/formal/read_io/parser.py` | 12245 | `fde99f141ff5d2944641e38da654d297d7d663447ccebde02648a6cc40139547` |
| `tests/formal/read_io/runner.gd` | 8576 | `76e4c563dba9cadd0c97ca9cdd07be0bfddf0efca232fe321e24744638aa6bd9` |
| `tests/formal/read_io/test_driver.py` | 5397 | `d99380c42886abf7995d5dd7135fb6b39cde926ee3485e1667148a6085d0153d` |
| `tests/formal/read_io/test_parser.py` | 8486 | `045575fb50f4b78d36a3887c2f571db98f4ab08e37c5af5f0330e7b7c859ddfa` |
| `tests/formal/read_io/wait_go.py` | 5677 | `47f3696b9ef8b977341e582c2b580ba33ce50c9b4febbe6ba920e0a62a4951a2` |

## 必须保留的前轮与尚未验证

旧 r1 ps 沙箱拒绝、r2隔离HOME目录失败、r3 shader-cache launch失败、r4等待超时、r5 canary validate EPERM及原始非UTF-8 trace/analyze解码失败、r6未go/短轮询过迟的记录均保留；本轮不重写、不重跑它们消红。r5的实际原生控制失败和r6/r7未执行不能被17/8组合成动态正控通过；修订 canary 的真实Godot同PID九类正控与真实格式适配仍待新run验证。

Q（DTO严格无IO）、U（已建壳浏览/刷新及内嵌query）、C（首次完整建壳/资源）仍按PM裁定分窗，均无本轮系统级结论。缺任一首/尾canary仍NOT RUN；未知/不可解码/边界归因仍不能PASS。IR-READ-01/P2、READ整体INCOMPLETE保留。

## 用户停止指令与后续入口

用户明确：本轮到此停止，只归档r7并待命；不得自动r8、不得重试或sudo。等用户明确“已准备好/可以开始”，再由统筹派发新源/新run的r8。未来仍须A门禁/launch → 新建C确认持续轮询超过90秒 → Orca干净B预填单行不按Enter → 用户本人提交/输入密码 → C身份核对后一次go/等待/analyze；本报告不构成r8授权。过期的PID4772与B命令禁止继续使用。
