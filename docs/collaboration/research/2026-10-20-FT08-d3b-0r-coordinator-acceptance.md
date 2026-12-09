# FT08-D3B-0R 端点收口校准：统筹终验记录

2026-10-20（Asia/Shanghai）。**结论：接受 D3b-0R 的 PARTIAL 交付；P1/P2/P3＝0/3/1。P2-D3B0-01 在“可编译、可运行、短业务对照的测试参考端点”范围内 CLOSED；P2-02/03/04 仍 INCONCLUSIVE；P3-D3B0R-01 为执行包 v2 顶层入口遗留旧 driver。** 本记录不代表 D3b 全量、D4、V021 整体、Stage D、FT-08、M2 或任何性能/内存预算通过。

## 身份与独立性

- 统筹：OpenCode2 @ Orca，`term_586fd8d2-358f-433d-8dc3-d829191f42cb`，session `ses_ea7281cc7ffeOTakmTVf7NXpQx`。
- 本会话未参与 D3b-0R 执行，未参与 PM 首验，未参与非执行者复核；两次复核均为独立新会话、只读完成，未补做关键实施。本终验不是第三方盲审。
- 执行者已交 REVIEW/PARTIAL、未自我验收；未启动 D3b 全量/D4，未改产品/旧证据。

## 固定输入

| 文件 | bytes | SHA256 |
| --- | ---: | --- |
| D3b-0R 报告 | 16,864 | `cbdbe3e2caebbaf09a52d4ca788d351dc89c565b9af72f2f770d28ebfc21dd15` |
| D3b-0R 交接 | — | `3270cac32d87e5a21e83e12b4e3b7820a3cb9dbb8a27a6a97c64d40a21065bf4` |
| Codex PM 首验 | 35,351 | `d5b399631ba104e784d49bf223ac939e39ef318c3e059bc453a3d36fbd36b763` |
| 非执行者独立复核 | 31,313 | `6dcf68eaf3a5aaf5a455e9a9558bd355fe37e01a1cfddc738381cf4e5f252a5f` |
| 执行包 v2 | — | `5731f085a6cf7db5d743b0616fb0ed871750b9195ba79b976a58251dc1ec9cdb` |

- 分支 `test/ft08-d3b-0r-calibration`，HEAD `788631cd0db13b0bac74838778ea8226bfb6ce6b`；实现提交 `19b75c4cc83ee10a32af78b08140c2922f6202b9`。
- 产品锚 `e6bfa1bbeb31353561231d1ea056ce1b10a9876f`；feature 仍在锚。
- 证据根 `P/docs/verification/evidence/ft08/run-20261020T132550Z-d3b0r`。

## 本会话独立抽核（实际执行）

1. **分支与边界**：`test/ft08-d3b-0r-calibration` HEAD `788631cd`；产品锚→HEAD 676 个新增路径（含 D3b-0 的 284 个），全 A；产品/内容/资源/配置路径 0；tracked clean。
2. **计数**：逐份读五份 `result.json.results[]`，business 276/0、queue 148/0、channels 18/0、dense 1020/0，合计 **1462/0**；frame 脚本 42/0，但进程实际 exit-6（native SIG11），作为 **FAIL** 独立保留，不计入 1462/0 通过。
3. **旧失败**：business 240/3、238/2，channels 72/1、8/3 均原样保留；最终 run 与 `history/` 未覆盖。
4. **索引**：最终 run `SHA256SUMS` 376/376 全部通过（0 FAILED）；报告/交接/执行包 v2 SHA 与交付回复一致。
5. **P2-01 限定 CLOSED**：A_full review-only 候选落成 test-only 参考 Session/Main；F-ref 16 tick、F-aid queue1、C 四页短业务与原 B/Recording 的完整 world/返回/收据/保存/队列/发布序列一致；参考 lane 独立登记，未冒充原 Session/Recording 门。
6. **P2-02/03/04 仍 INCONCLUSIVE**：CPU 无 `OS.get_process_cpu_time`，elapsed 未改称 CPU；frame 仅局部 348 段/356 marker/30 方法，78,223µs 为诊断并集且进程 exit-6 FAIL；堆采样 751–2744µs，8MiB 可捕获，但 12 个“触页后至释放”窗口无采样重叠、至少一次短分配在触页前被采到，采样峰只是下界。
7. **P3-D3B0R-01**：执行包 v2 顶层短入口仍指向旧 D3b-0 driver；六个具体校准入口正确，非阻塞，后续新版包修正。
8. **复核一致性**：PM 与非执行者复核均“接受限定 PARTIAL”，P1/P2/P3＝0/3/1，建议先做可独立判定的 bytes-counts／F-dense 结构数量子任务；D3b-0R2 仅作有明确方案/停点的备选，无实质分歧。

## 结论与下一步

1. **接受 D3b-0R PARTIAL 交付**；P2-01 在短参考端点范围内关闭；P2-02/03/04 与 P3-D3B0R-01 保持开放。
2. **下一步先派独立可判子任务 `bytes-counts`（并入 F-dense 结构/数量核验）**：规范 UTF-8 normalizer、单 DTO ≤512KiB、全活 JSON ≤16MiB、所有权/共享身份、真实 0/1/59/60/61 窗、100 成功零 tick 命令、256 明细/64 分页、六场密集；不依赖 A/CPU/frame/heap，不把整体 D3b 写成通过。
3. D3b-0R2 仅在给出明确 frame SIG11 根因方案、timer 覆盖方案或堆采样改进方案与停点时另派；不直接重开整套校准，不擅增 native/权限/依赖。
4. 保持开放：D3b 全量/D4、1000 导航、完整 FT04、V021 整体、READ INCOMPLETE、IR-READ-01/P2、旧 FAIL、Stage D、FT-08、FT-06/FT-10、M2、Windows/native/真人、真实 OS 故障。

本记录为 D3b-0R 统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
