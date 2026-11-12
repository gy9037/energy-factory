# FT-06 K4b 统筹终验（限定收口）

2026-10-21（Asia/Shanghai）。**结论：接受 K4b 限定收口（A03 新布局投产成就 + K4a P2 #1/#2 收口）。** 不关闭 FT-06；A04–A06、通知、TUT-07、FT-10、FT-08 全量、M2 未完成。

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支 / HEAD | `feature/ft06-k4b-a03` @ `a2d0c681`（`35cacd7a`→`07864fd7`→`a2d0c681`） |
| 产品基线 | `c781685b`；相对仅 `progress.gd` +10/−1 |
| K4b 报告 | `docs/verification/FT06-K4b-A03.md` 10,318B/SHA `b701b301…b334`；交接 SHA `0f44fccd…78a2` |
| PM 复核 | `research/2026-10-21-FT06-k4b-review.md` 15,060B/SHA `8486304f…` |
| 新证据 | `run-20261021T141808Z-k4b-r1`：28 job **25,603/0**、final 34 结果精确 PASS、无 declared/superseded；SHA256SUMS 1,841/1,841 |
| 首次失败 | `run-20261021T141233Z-k4b` 的 ft06 350/1（布局用例消费标记）保留、final FAIL |

## 二、统筹独立抽核

1. **边界**：HEAD `a2d0c681`，tracked clean；产品相对 `c781685b` 仅 progress.gd +10/−1；未动经济/价格/五 JSON/保存/锁/pending/旧证据；无 PR/push/merge。
2. **A03 成立**：真实 layout_apply 新提交匹配 ID 锚/rot 改变→pending/a03_t；后续真实 tick t_end>T 且同场售电>0→earned、清 pending、tutorial 位；一次 earned；已 earned 更新来源不重复。
3. **反例**：save_blueprint、拖动/预览、纯买、纯删、原位、拒绝、失败、旧 L 重放、single_sale 均不建标记；新轮清 pending；删除/取消不清合法 pending。
4. **K4a P2 #1/#2**：A01/A02 save-fault/retry 专项、参考链步前 before 已收口；P2 #3（FT-04/05 其余 runner）转并行 lane/K4c。
5. **回归/证据**：`run-20261021T141808Z-k4b-r1` 28 job 25,603/0、final 34 结果精确 PASS、无 declared/superseded；失败 run `run-20261021T141233Z-k4b` 350/1 保留；SHA 1,841/1,841；无 Godot/fs_usage/EF-P5-TEST 残留、无 active writer.lock。
6. **P3**：earned_delta 排序、UI 拖动未测、计数波动、高负载窗口仅功能、F03–F06 位、标签、阈值/全量、A04–A06/通知未做；不阻断本片。

## 三、接受范围与开放项

- **接受**：A03 计数/earned、真实路径/反例、K4a P2 #1/#2 收口；限本片。
- **不接受为已关闭**：A04–A06、通知、TUT-07、FT-10、完整 FT-04/05、性能/Windows/native/24h、FT-06、M2。
- **P2 开放**：FT-04/05 其余 runner（并行 lane `term_9ee2870f` 处理中；当前 41,265/15 FAIL，未接受）。
- **P3 保留**：如上。

## 四、下一步

1. 开 **K4c A04/A05/A06**（单写、批量）：A04 无浪费 streak 300、A05 售电+科研 60、A06 manual/auto 维修后同 ID 产电；覆盖 299/300、59/60、暂停 0 tick、退款/救助/thermal/cancel/delete、同 ID、新轮、跨帧一次；不接通知/TUT-07/FT-10。
2. 并行 lane FT-04/05 参考链迁移继续；通过后 PM 复核。
3. K4c 通过后，再做通知/TUT-07/FT-10；M2 仍须 FT-08 D4＋FT-06＋FT-10 完成。

本记录为统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。

## 五、记录更正（2026-10-22 00:0x）

K4b 验收 run 应为 `run-20261021T141808Z-k4b-r1`（28 job、25,603/0、final 34 结果 PASS）；`run-20261021T141233Z-k4b` 是失败保留 run（ft06 350/1、final FAIL），不是验收证据。本记录已更正路径；结论不变。
