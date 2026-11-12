# FT08 Stage D／D4 统筹终验

2026-10-21（Asia/Shanghai）。**结论：接受 D4 限定 Stage D 收口；D4-R1 content 腿通过；D4-F01 CLOSED（仅 content 腿）；D4-N01 保持 P3；CPU 主线程／完整可绘帧／窗口堆峰按用户决定 A 记 INCONCLUSIVE 已知风险。** 本记录不表示 D4／Stage D／FT-08／FT-08 全量 V08／FT-06／FT-10／M2 通过。

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支 | `test/ft08-d4-r1-content` @ `f0f3492e87374c7dc728c16c7fb588108697a4e4`，自 `c1d2350a` |
| 产品锚 / feature | `e6bfa1bbeb31353561231d1ea056ce1b10a9876f`；feature 未移动 |
| D4 报告 | `docs/verification/FT08-Stage-D-D4.md`，11,730B/SHA `09e9b973b1da0b34a7bb95c9d731360526a466be71d7db4bc17bbb393f645df0` |
| D4-R1 报告 | `docs/verification/FT08-Stage-D-D4-R1-content.md`，5,825B/SHA `977ccb2db9657869f4344ce48cbdfef3bbfcb816d56d53ad7c7ef86169e76af1` |
| D4-R1 交接 | `docs/handoff/handoff-ft08-d4-r1-content-20261021.md`，2,230B/SHA `834de74b16efa73cbb634dfeeff5dd4e66f27cb34f26a15dfd9c00f1bd8e49b2` |
| D4 PM 首验 | `research/2026-10-21-FT08-d4-review.md`，15,509B/SHA `f1c7e228e879ef4a31ed9d9e50247c3396634852e8cfc4fd084402a175d3db14` |
| D4-R1 PM 复核 | `research/2026-10-21-FT08-d4-r1-review.md`，12,924B/SHA `a97abd7497c9720a40360c8046e77a7f801dec6119f0d71f0210825134b09a46` |
| 证据 | D4 `run-20261021T070522Z-d4`（241）＋`-d1`（592）；D4-R1 `run-20261021T083441Z-d4r1-content`（SHA256SUMS.json 677/677） |

## 二、统筹独立抽核

1. **Git/边界**：D4-R1 HEAD `f0f3492e`，父 `c1d2350a`；产品锚 `e6bfa1bb`；`git diff --name-only e6bfa1bb..HEAD` 1,517 路径全 docs，产品/内容/资源/配置 0 diff；tracked clean；feature 与 V021/D3b 全链分支未移动。
2. **身份**：D4/D4-R1 报告、交接、PM 两份复核 SHA 与声明一致；D4-R1 报告工作树与 Git blob 均 5,825B/SHA `977ccb2d…`。
3. **content 腿**：`content-01` **28,839/0 PASS**、final PASS、exit 0/132.254s、无 watchdog/script error；436/436 PNG 与 D1 r6 同名逐字节相同；原 D4 379 张也全部相同，原缺 57 张补齐；原停滞页 0.789s 产出、最大相邻间隔 1.45s，外部监控未触发。
4. **证据**：D4-R1 `SHA256SUMS.json` 677/677（missing/bytes/SHA/unlisted 均 0）；D4 旧 run 241/241、592/592 SHA 匹配且 mtime 未变，未被覆盖。
5. **回归/旧失败**：D4 C2b **19,313/0 PASS**（仅该 job；D4-N01 NAV 3284→3270 保持 P3）；D1 G1 373/0；D1 r4 364/1、r5 28,839/389、D3a1 NET 333/3、IR01 167/8、D4 原 INCOMPLETE 均保留。
6. **保护/残留**：原 guard/HOME/canary/默认根 metadata/180s watchdog 保留；无 sudo/root/fs_usage；无 Godot/EF-P5-TEST 运行进程；无 active writer.lock；未读默认档内容。

## 三、D4-F01 / D4-N01 / P3 裁定

- **D4-F01（P2）→ CLOSED（仅 content 腿）**：同源 `e6bfa1bb`、同 `d1_run.py`、新 run 复跑 content-01 通过，解除“最终源 content 矩阵未成立”的阻塞条件。
  - 限定：不关闭停滞根因；根因未知，单次通过不证明不可复现；若 FT-06／FT-10 同页再次停滞，立即停止并按潜在 P1 诊断，不得无证据归因环境。
- **D4-N01（P3）保持**：NAV 3,284→3,270，两侧 0 失败；D4-R1 未重跑 C2b，不追查、不关闭；若 FT-06/FT-10 回归进一步漂移再升级。
- **文档 P3**：源映射精度、content result 措辞/CPU 2.4% 无采样/旧 FAIL 摘要非穷举，已由 D4-R1 §5 修正，按已修正承接；工作树 1,487 未跟踪项（含 source/inputs/canary 排除项）保持 P3，不清理/不 ignore。
- **新增 P1/P2/P3＝0/0/0**；按已修正计入关闭，在案 P1/P2/P3＝0/0/2（D4-N01＋工作树杂项）。

## 四、Stage D 限定收口与开放项

- 接受 D4 限定 Stage D 收口材料：最终源/影响映射、C2b/D1 回归、缺口/失败索引可承接。
- **性能门**：CPU 主线程、完整可绘帧/timer、窗口堆峰按用户决定 A 记 **INCONCLUSIVE 已知风险**，不是 PASS；不得写 8/16ms、p95、512KiB、16MiB、64MiB 达标。
- 保持开放：READ INCOMPLETE／IR-READ-01 P2、nav1000 两项 P2、V021 整体、D3b 全量、1000 导航性能、完整 FT-04、native/真人/Windows、FT-06、FT-10、FT-08 全量 V08、M2。
- 无 PR/push/merge/发布；未改产品/五 JSON/schema/价格/旧证据。

## 五、独立性限制与下一步

- 本终验由统筹独立抽核；D4 PM 首验与 D4-R1 content 复核由未参与执行的 OpenCode/Ollama PM 只读完成，本子任务未另派第二个第三方盲审，故不声称“第三方盲审”。
- **下一步**：按用户 A 开 FT-06；先做 adopted checklist 的 G0 开工门禁＋已实现/待验/缺口盘点＋影响面与第一片实施计划（docs-only），PM/统筹确认后再改共享产品源；随后 FT-06→FT-10，M2 仍须三项完成。
- 若同页再次停滞，立即停止重试并按潜在 P1 诊断，不改写本次 PASS 或旧 INCOMPLETE。

本记录为统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
