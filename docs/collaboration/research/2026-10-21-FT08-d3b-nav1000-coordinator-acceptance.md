# FT08-D3B-NAV1000：统筹终验记录

2026-10-21（Asia/Shanghai）。**结论：接受 nav1000 的限定 PARTIAL；P1/P2/P3＝0/2/1；P2-NAV-01/02 保留，P3 为元数据描述问题；帧/堆/CPU 继续 INCONCLUSIVE。** 本记录不代表 D3b 全量、D4、V021 整体、Stage D、FT-08 或 M2 通过。

## 身份与独立性（配额受限）

- 统筹：OpenCode2 @ Orca，`term_586fd8d2-358f-433d-8dc3-d829191f42cb`，session `ses_ea7281cc7ffeOTakmTVf7NXpQx`。
- 本会话未参与 nav1000 执行，未参与 PM 首验；PM 首验为独立新会话、只读完成。
- **因 Codex 周额度约 21%（10-27 14:32 重置），本子任务未再做第二个非执行者独立复核**；采用 PM 首验 + 统筹终验，明确不是第三方盲审。若 PM 发现 P1 或身份不一致，才另派独立复核。此限制已通过飞书无 @ 风险提示告知用户。
- 执行者交 PARTIAL/REVIEW，未自我验收；未改产品/旧证据。

## 固定输入

| 文件 | SHA256 |
| --- | --- |
| nav1000 报告 | `bfe8ec8cfafe01d5ae885f1b38a27aa3175d1de7e84af34fba6f60d4ed79bd30` |
| nav1000 PM 首验 | `b3cf19f7778141b87b0933ce9df44e12fb897f690324343c4633d62b80af114e` |
| v6 执行包 | `630d1a1d382644c6e54d76447a76ff8d1dac3302fb7f82feebd22175164028be` |

- 分支 `test/ft08-d3b-nav1000`，HEAD `af07f8c9d0d6f7ccbf212fdc2a9fda9ef6312ad8`；产品锚 `e6bfa1bb`。
- 证据根 `run-20261020T190700Z-d3bnav`；221 新增路径/214 evidence SHA 全过。

## 本会话独立抽核

1. **边界**：产品锚→HEAD 仅新增 tests/docs/evidence，产品路径 0；tracked clean；0R2/bytes/C/0R/0/V021/READ 分支未移动。
2. **导航**：1000/1000 有效导航；10×100 覆盖四页/两场/筛选/选择/分页/关闭重开、≥65 设备与 >64 事件；六 checkpoint 业务/所有权快照一致。
3. **引用**：首次填充后 tracked live Main nodes 448、information nodes 272、bindings 3063；100→1000 增量 0；created 5788/freed 5340；稳定旧节点 0；t/seq/ckpt=35/3/30；与原始 checkpoint/截图一致。
4. **P2/P3**：P2-NAV-01（完整瞬时引用峰/匿名 Callable/native 可达图未证）、P2-NAV-02（绑定摘要缓存/采样时序限制）保留；P3 为变体 result input 描述与静态审计函数名不准确，非阻塞；无新增已证产品 FAIL/超限。
5. **v6/保护**：v6 入口/固定源/seed/输出/180s 停止条件；guard/HOME/canary/默认根 metadata/互斥/watchdog/锁清理通过；无 sudo/root/fs_usage；旧证据未改；无 PR/push/merge。

## 结论与下一步

1. **接受 nav1000 限定 PARTIAL**：功能/结构/可见引用增长可限定承接；两个 P2 与 P3 保持开放；不签“完整无泄漏/完整瞬时引用无增长”。
2. **D3b 可测子集到此基本收口**：A_full 短参考、bytes/counts、C 活动页、nav1000、F-dense 结构均有有限证据；CPU/完整帧/堆峰仍 INCONCLUSIVE，frame SIG11 FAIL 保留，完整 D3b/D4 未通过。
3. **配额策略**：不再启动大规模 Codex 实现/校准；先做 D3b 汇总与后续任务包准备；Codex 额度重置或用户调整优先级后再继续 FT-06/FT-10/M2。
4. 仍开放：D3b 全量/D4、CPU/frame/heap、1000 导航性能、完整 FT04、V021 整体、READ INCOMPLETE、IR-READ-01/P2、旧 FAIL、Stage D、FT-08、FT-06/FT-10、M2、Windows/native/真人、真实 OS 故障。

本记录为 nav1000 统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
