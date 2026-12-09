# FT08-V021-01-R1 统筹终验记录

2026-10-20（Asia/Shanghai）。**结论：通过统筹终验，接受 V021-01-R1 的限定交付；P1/P2/P3＝0/0/1（与 PM 首验、非执行者复核为同一 P3）。** 本记录只关闭 `FT08-V021-01-R1` 这一测试实现/证据子任务，不表示 V021、Stage D、FT-08 或 M2 验收通过。

## 身份、独立性与方法

- 统筹：OpenCode2 @ Orca，`term_586fd8d2-358f-433d-8dc3-d829191f42cb`，session `ses_ea7281cc7ffeOTakmTVf7NXpQx`。
- 本会话未参与 V021-01-R1 执行，未参与 Codex PM 首验，未参与非执行者复核；两项复核均为独立新会话、只读完成。本终验不是第三方盲审，也不把复核者的阅读/计算冒充为本会话执行。
- 执行者已交 REVIEW、未自我验收；PM 与独立复核均未补做关键实施，只读源码与归档证据。未启动 Godot/游戏/parser/runner/driver/oracle/fs_usage，未 sudo/root，未改产品/测试/交付物/旧证据/口径，未 commit/PR/push/merge。

## 固定输入

| 文件 | bytes | SHA256 |
| --- | ---: | --- |
| V021 R1 报告 | 8,742 | `af822008e92715ec2c5be3b56f08a3231818f0021135b7e863b6ea5d75fc7d4b` |
| V021 R1 交接 | 3,570 | `9e02bcf1013ea9208fbc45ab8f2f3c013a1b41a00b6309bbb679124f47950f9b` |
| Codex PM 首验 | 28,127 | `9e313a27f642128f2eaa46a3d8b067010dff094214c9f2b9e4d4583940fc434d` |
| 非执行者源码/证据复核 | 28,130 | `34eb8e0a943b32dabbbbf14f47af60762c550b390d4fbebc4763061755e7c697` |
| READ 限定收口决定 | 3,626 | `b8e92a07ae21f00e46116f32778d307d23129db478262fb01b6abb4aef5451c9` |

- 产品锚：`e6bfa1bbeb31353561231d1ea056ce1b10a9876f`。
- 分支/HEAD：`test/ft08-v021-01-r1` / `210ccc5e571720b351d8a741adc7e7ce41c06449`。
- 代码提交：`d4affa9fb06f0a37814f1a7c6f00a0156141ed0b`；执行源投影：`549aeae02661469e92f09b659efcff2c1152fa17`；原 BLOCKED 基线：`26000546397cef4fe3c93da745c4a7d768bb5b65`。
- 证据根：`product/energy-factory-formal-f1/docs/verification/evidence/ft08/run-20261020T083112Z-v021-r1`。

## 本会话独立抽核（实际执行）

1. **Git/产品边界**：`test/ft08-v021-01-r1` HEAD `210ccc5e`，feature `e6bfa1bb`，tracked clean；锚→HEAD 全路径 diff 仅 `docs/` 1,572 与 `tests/` 5，产品/内容/资源/配置路径为 0；锚→HEAD 无产品路径。
2. **修复边界**：`git diff 26000546 d4affa9f` 与证据根 `fix.diff` 逐字相等（cmp exit 0），SHA `0c982e7fe9c7a3e0837e7b77617cc20687b10e26b853fb05180030ba0f76fcf1`；仅 `tests/formal/ft08_v021_runner.gd` 的 1 个声明＋7 个本文件引用 `snap`→`snap_state`，共 8 处替换，无其他字节。
3. **原始计数**：逐份读四个 `execution-v021/<job>/result.json.results[]`，W/R/N 各 13,609 项/0 非 true，D 8,087 项/0 非 true，合计 **48,914/0**。W/R/N 每 lane `commit-attempts.json` 13 项＝seed/build 2 次成功＋11 次预期故障；目标区间 12/11/1。D 每 lane 2 项＝seed/build 1 次成功＋目标 1 次成功，另有 `NOTHING_TO_RETRY`；目标区间 74/66/8、128 步与报告一致。
4. **索引完整性**：R1 `SHA256SUMS` 1,517 个成员全部通过（0 FAILED）；原 BLOCKED `SHA256SUMS` 49 个成员全部通过（0 FAILED）。
5. **产品零 diff**：`closeout-integrity.json` 的 1,506 个产品/内容/资源/配置路径与产品锚 `git ls-tree` 集合完全相等；五 JSON 当前 SHA 与 readiness 固定值一致（buildings `d074de16…572f`、economy `03ad6824…6ee5`、fields `bd4fbfd4…7ec12`、reference `4f09c128…886d`、technology `5c5515d6…e2980`）。
6. **旧证据保留**：原 BLOCKED `final.json` 仍为 `BLOCKED`、`compile_only="FAIL; STOP"`、business_checks=0、四 job/八 lane NOT RUN；`STOP.json` 仍为 compile-only hard gate failure；49 个索引成员及 16 份只读副本未被本轮绿色结果覆盖。
7. **保护/清理**：证据根与固定 snapshot 均无 `writer.lock`；当前无 Godot/fs_usage/EF-P5-TEST 执行进程；guard/engine SHA、隔离 HOME、canary、默认根 metadata 与报告/复核一致。
8. **报告一致性**：PM 首验与非执行者复核均结论“通过”，P1/P2/P3＝0/0/1，无实质分歧；两者均明确限定于本子任务，不把 48,914/0 扩写为 V021/Stage D/FT-08/M2 通过。

## 问题与记录

- **P1/P2：0/0。**
- **P3（同一问题，不重复计数）**：`V021-R1-PM-01` / `IR-V021-R1-META-01`——四个 `result.json` 的 `$.runner`/`$.input` 继承 FT07 模板文字，实际入口由 argv/固定源码明确指向 V021 runner；最小处理为文档补记，保留原 result/父 runner 字节，不重跑、不改业务期望或封存件。
- **统筹侧记录（非交付缺陷）**：PM 首验终端实际发生两次网络超时/重连（`Request timed out`、`Stream disconnected`），其报告末段“未发生网络失败”的会话说明与终端记录不符；不影响 A–G 技术结论与问题分级。非执行者复核也遇到一次首轮超时，重试后完成，其报告已按重试后事实表述。该记录用于文档准确性，不新增 P1/P2。

## 结论与后续

1. **接受并关闭 `FT08-V021-01-R1` 子任务**：限定于同一产品锚上的改名修复及一次固定本机 W/R/N/D 执行证据；不代表 V021 整体、Stage D、FT-08、M2、READ 或性能/内存验收。
2. 分支 `test/ft08-v021-01-r1` 仍为 test/docs-only，未合回 feature；`feature/formal-f1-foundation` 仍在 `e6bfa1bb`；分支整理另案，不是 D3b 先决门禁。
3. **下一步**：D3b 实施前先做 **D3b-0 端点校准**（新会话，按 `FT08-Stage-D-D3b-plan.md`，SHA `3796c547…5c02`，L53–68）：确认 A_full/A_partial 基线、CPU/帧/堆通道正控、固定源/引擎/机器与透明测试差异；端点不可透明则相关门留 INCONCLUSIVE，不擅自加产品 seam/权限。D3b-0 通过后再按 A/B/C、8ms/512KiB/16MiB/64MiB、1000 导航、FT-04 成本分 job 采样本（计划按旧上限估算 100 冷×3 模式已约 2.6h，不含预热/启动/页别；长样本执行安排须另行确认，不自行抬 watchdog/降 N）。随后 D4/验收。仍无 PR/push/merge/发布，无 Windows/native/真人、真实 OS 故障、READ IO 扩链。
4. 保持开放：READ INCOMPLETE、IR-READ-01/P2、r9 NOT RUN、旧 FAIL、C/U 资源必要性与有界性、dup3/直接 syscall/内核/跨 OS、D3b/D4、FT-06、FT-10、Stage D 整体、FT-08 全量、M2。

本记录为统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
