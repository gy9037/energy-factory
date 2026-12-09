# FT08-D3B-0R2 frame SIG11/timer：统筹终验记录

2026-10-21（Asia/Shanghai）。**结论：接受 D3b-0R2 的限定 PARTIAL；P1/P2/P3＝0/3/1；P2-D3B0-03 仍 INCONCLUSIVE；frame SIG11 FAIL 保留；新增流程 P3 为检查点/停机叙述偏差。** 本记录不代表 D3b 全量、D4、CPU/frame/heap 性能、V021 整体、Stage D、FT-08 或 M2 通过。

## 身份与独立性

- 统筹：OpenCode2 @ Orca，`term_586fd8d2-358f-433d-8dc3-d829191f42cb`，session `ses_ea7281cc7ffeOTakmTVf7NXpQx`。
- 本会话未参与 0R2 执行，未参与 PM 首验/独立复核；两者为独立新会话、只读完成。本终验不是第三方盲审。
- 执行者交 PARTIAL/REVIEW，未自我验收；未改产品/旧证据。

## 固定输入

| 文件 | bytes | SHA256 |
| --- | ---: | --- |
| 0R2 报告 | 7,796 | `afc3fe160e08bd3885055fb218fea17964ebe5fac9c71948cbac6983a1d93cd7` |
| 0R2 交接 | — | `2a11afc8280783cde78072b6d1401cd39c7067ed8539abcf4ba7dd73565475e5` |
| 0R2 PM 首验（最终） | 29,437 | `b685aba56044d3b21b41c577f9bb4d0b264a5b8261e00b27b88a152055762666` |
| 0R2 独立复核（重绑后） | 27,761 | `1284f6eb41cad0536b4b13c9526f6a7f61c9ab0edcb28d7ee837c10f6487f80d` |

- 分支 `test/ft08-d3b-0r2-frame-calibration`，HEAD `451ef3b073ed020852782382a4edd45f93b14a8e`；产品锚 `e6bfa1bb`；最终 run `run-20261020T173813Z-d3b0r2`；v5 执行包已归档。

## 本会话独立抽核

1. **边界**：产品锚→HEAD 仅新增 tests/docs/evidence，产品路径 0；tracked clean；0R/bytes/C/V021/READ 分支未移动。
2. **复现/基线**：无 wrapper 同负载基线 46/0、exit0；原 0R frame 复现 42/0 后 SIG11、exit-6；栈/exit 记录保留。
3. **分组诊断**：缩小到 Information 信号/标记/负控组，但精确根因未证，生命周期修复候选未运行；不能写成已证根因或产品缺陷。
4. **P2-03**：timer/deadline/完整帧覆盖未完成，P2-03 保持 INCONCLUSIVE；P2-02/P2-04 未尝试，继续 INCONCLUSIVE；P1＝0、P2＝3、P3＝1。
5. **检查点纪律**：执行者自报 45 分钟检查点偏晚、分组在检查点后启动、总时间 1h3m；超时分组仅作诊断线索，不用于关闭门禁；记流程 P3，不据此判产品失败。
6. **身份重绑**：PM 最终版 29,437B/SHA `b685aba5`；对照快照 29,201B/SHA `c82c7014`；独立复核重读后确认差异仅为末尾两行收口注记，无实质变化，结论仍 PARTIAL/0/3/1。
7. **保护/旧证据**：guard/HOME/canary/默认根 metadata/互斥/watchdog/锁清理通过；无 sudo/root/fs_usage；旧 0R/bytes/C/V021/READ 证据未改；v5 包已归档；无 PR/push/merge。

## 结论与下一步

1. **接受 0R2 限定 PARTIAL**；P2-03 保持 INCONCLUSIVE，frame FAIL 保留；不关闭 P2-02/03/04。
2. **停止本轮校准**：不再投入 CPU/native/堆工具链，不新增权限/依赖；性能门按 INCONCLUSIVE 保留。
3. **下一步转独立可判的功能/结构子任务 `nav1000`**：1000 次真实有效导航、四页/两场/筛选/选择/分页/关闭重开、≥65 设备与 >64 事件、稳定点与引用增长；帧/堆门继续 INCONCLUSIVE，不把导航功能结果写成完整性能通过。
4. 仍开放：D3b 全量/D4、CPU/frame/heap、1000 导航性能、完整 FT04、V021 整体、READ INCOMPLETE、IR-READ-01/P2、旧 FAIL、Stage D、FT-08、FT-06/FT-10、M2、Windows/native/真人、真实 OS 故障。

本记录为 0R2 统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
