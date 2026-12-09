# FT08-D3B-0 端点校准：统筹终验记录

2026-10-20（Asia/Shanghai）。**结论：接受 D3b-0 的 PARTIAL 交付；P1/P2/P3＝0/4/0。四项 P2 均为测量/证据缺口，未发现产品性能缺陷。D3b-0R 收口前不放行全量 D3b。** 本记录不代表 V021 整体、Stage D、FT-08、M2 或任何性能预算通过。

## 身份与独立性

- 统筹：OpenCode2 @ Orca，`term_586fd8d2-358f-433d-8dc3-d829191f42cb`，session `ses_ea7281cc7ffeOTakmTVf7NXpQx`。
- 本会话未参与 D3b-0 执行，未参与 PM 首验，未参与非执行者复核；两次复核均为独立新会话、只读完成，未补做关键实施。本终验不是第三方盲审。
- 执行者已交 REVIEW/PARTIAL、未自我验收；未启动 D3b 全量/D4，未改产品/旧证据。

## 固定输入

| 文件 | bytes | SHA256 |
| --- | ---: | --- |
| D3b-0 报告 | 20,861 | `68b9f710d4e85ba08295c3c97250ff90e3c8334383f98bb53838c48f42124a52` |
| D3b-0 交接 | — | `e5b48b798a8d811463edb688748fd4a7d3eafe08b5e6118d6bbe67bdfa4ebb42` |
| Codex PM 首验 | 31,004 | `1a9389d3aed2078c7a05102402d573be119862747aa75b6651b2d05011163e72` |
| 非执行者独立复核 | 32,687 | `a647fd8c67f5d03c5bad2735293b92fe5210ab48d206ea3788d500bddea5b661` |
| D3b 计划 | 31,489 | `3796c547d82e1c4fe414c783d181d08920123f9ff95837292d2c5f6881175c02` |

- 分支 `test/ft08-d3b-0-calibration`，HEAD `f4392d2da347ed7a64ef3cdcc6e91921ea414ecd`；实现提交 `3f0ae5d5b8c6d40e621a4bedf2e2b6797bd35a16`。
- 产品锚 `e6bfa1bbeb31353561231d1ea056ce1b10a9876f`；feature 仍在锚。
- 证据根 `P/docs/verification/evidence/ft08/run-20261020T121053Z-d3b0`。

## 本会话独立抽核（实际执行）

1. **分支与边界**：`test/ft08-d3b-0-calibration` HEAD `f4392d2d`；锚→HEAD 为 284 个新增路径（全 A），产品/内容/资源/配置路径 0；tracked clean。
2. **计数**：逐份读四份 `result.json.results[]`，channels 57/0、business 191/0、queue 120/0、frame 58/0，合计 **426/0**；与报告/PM/独立复核一致。
3. **旧失败**：`run-20261020T115600Z-d3b0/channels` 仍为 **72/1**；`run-20261020T120541Z-d3b0/channels` 仍为 **8/3**；最终 run 未覆盖或改绿。
4. **索引**：最终 run `SHA256SUMS` 278/278 全部通过（0 FAILED）；报告/交接 SHA 与交付回复一致。
5. **产品零 diff**：锚→HEAD 无产品路径；五 JSON/公共 DTO/保存实现/旧 tests/driver 未改；V021/READ 旧分支与旧证据未移动。
6. **保护/清理**：最终 run 无 `writer.lock`；当前无 Godot/fs_usage/EF-P5-TEST 执行进程；报告记录了前两轮沙箱/内存正控失败与旧 FAIL 保留。
7. **复核一致性**：PM 与非执行者复核均“接受 PARTIAL”，P1/P2/P3＝0/4/0，四项 P2 为测量/证据缺口，均建议先做 D3b-0R，无实质分歧。

## 四个 P2（保持开放）

| ID | 内容 | 本终验裁定 |
| --- | --- | --- |
| P2-D3B0-01 | A_full/完整 A-B-C 差 | 测量/证据缺口；review-only 候选未编译/未运行；需 D3b-0R 验证或保留 INCONCLUSIVE |
| P2-D3B0-02 | 首次准备 50ms CPU | 无校准主线程 CPU 或已认证保守上界；需 D3b-0R 验证或保留 INCONCLUSIVE |
| P2-D3B0-03 | 全新增计时/可绘帧总量 | shell/输入/全部自动 pump/projection 嵌套覆盖不足；需 D3b-0R 扩展或保留 INCONCLUSIVE |
| P2-D3B0-04 | 窗口峰值/64MiB | lifetime peak 不可重置、历史峰遮蔽、A_full 缺失；需 D3b-0R 采样窗口峰或保留 INCONCLUSIVE |

四项不是已证产品性能缺陷；不得用“PARTIAL 接受”写成性能通过，也不得用局部 timer/帧号相加替代完整新增成本。

## 结论与下一步

1. **接受 D3b-0 PARTIAL 交付**，保留四项 P2 开放；D3b-0 的源锚、短 pilot、A_partial 业务等价、通道正控、保护与执行包可限定承接。
2. **下一步先派 D3b-0R**（新会话，test-only）：目标是尽量闭合四项 P2——A_full 候选编译/短跑与透明性、主线程 CPU 或保守上界、timer/frame 全回调覆盖与显式溢出门、窗口峰采样正控；不能闭合的项明确保留 INCONCLUSIVE，不擅自加产品 seam/权限/原生扩展。
3. D3b-0R 通过后再决定全量 D3b 的分 job 执行；全量 100 冷×3 约 2.6h+，不含预热/启动/页别，需按执行包分块并保留 partial/NOT RUN。
4. 保持开放：V021 整体、READ INCOMPLETE、IR-READ-01/P2、旧 FAIL、Stage D、FT-08、FT-06/FT-10、M2、Windows/native/真人、真实 OS 故障。

本记录为 D3b-0 统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
