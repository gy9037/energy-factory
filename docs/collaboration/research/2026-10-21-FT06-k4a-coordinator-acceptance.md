# FT-06 K4a 统筹终验（限定收口）

2026-10-21（Asia/Shanghai）。**结论：接受 K4a 限定收口（A01/A02 计数与 earned）。** 不关闭 FT-06；A03–A06、通知、TUT-07、FT-10、FT-08 全量、M2 未完成。PM 首验接受限定 K4a；P2 三项作为 K4b／完整 FT-04/05 前条件保留。

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支 / HEAD | `feature/ft06-k4a-a01-a02` @ `c781685b`（`fec487a7`→`456da9af`→`4db0d34a`→`c781685b`） |
| 产品基线 | `925e25cf`；相对仅 `progress.gd` +51/−4、`session.gd` +2/−2 |
| K4a 报告 | `docs/verification/FT06-K4a-A01-A02.md` 10,266B/SHA `c0b25434…4809`；交接 SHA `99ada5a5…ea55` |
| PM 首验 | `research/2026-10-21-FT06-k4a-review.md` 11,915B/SHA `2500d568…cc270` |
| 新证据 | `run-20261021T132000Z-k4a-r1`：27 job **25,332/0**、final 32 结果精确 PASS |
| 首次失败 | `run-20261021T131229Z-k4a`：ft04s 176/15、ft05s1s 247/20，保留 |
| 旧证据 | K3a/K3a-P2 旧 run tracked 0 diff；SHA 1,757/1,305 |

## 二、统筹独立抽核

1. **边界**：HEAD `c781685b`，tracked clean；产品相对 `925e25cf` 仅 progress/session 两文件；未动经济/价格/五 JSON/保存周期/锁/pending/旧证据；无 PR/push/merge。
2. **A01**：每场真实 connected income 累计/饱和 1,000,000；四段+真实售电；退款/救助/RP/跨场不凑；新轮清零；暂停 0 tick；在线/恢复/跨帧每步一次。
3. **A02**：F02 付费启用 + F01/F02 两场真实售电；仅解锁/单场不算；新轮未完成标记清零；保存/重开续接。
4. **回归**：k4a 80/0、ft06 350/0、ft03mb 397/0、ft04s 176/0、ft05s1s 247/0、ft07 系列、ft08en/sale、m1 766/0、LIFE 6、pub_d 8、d1 g1 373/0；final 32 结果 0 failures、无 declared/superseded。
5. **证据/保护**：SHA 1,757/1,305 全匹配；旧证据 0 diff；窗口 job loadavg 13.55→27.05，仅功能结果；无 Godot/fs_usage/EF-P5-TEST 残留、无 active writer.lock。
6. **P2/P3**：PM P1=0；P2 三项（A01/A02 保存故障/retry 专项、参考链 before 语义、FT-04/05 其余 runner）保留；P3 八项记录，不阻断本片。

## 三、接受范围与开放项

- **接受**：A01/A02 的计数/earned 与真实路径测试；ft04/05 参考链 test-only 迁移；本片 25,332/0 的限定证据。
- **不接受为已关闭**：A03–A06、通知、TUT-07、FT-10、完整 FT-04/05、性能/Windows/native/24h、FT-06、M2。
- **K4b 前置**：先修参考链 before 语义（步前快照）与 A01/A02 保存故障/retry 专项；再实现 A03（layout pending/a03_t→真实 tick 售电→earned，清 pending、tutorial layout_sale_fields 位）；FT-04/05 其余 runner 盘点/迁移可并行或明确排除。

## 四、下一步

1. 开 **K4b A03**：P2 #1/#2 先收口，再做 A03；覆盖保存/拖动/纯买/纯删/原位/拒绝/失败/旧L重放/单售反例、新轮清 pending、已 earned 更新教程来源不重复；不接通知/FT-10。
2. K4b 通过 PM→统筹后，再做 A04–A06 与通知/FT-10 接口；M2 仍须 FT-08 D4＋FT-06＋FT-10 完成。
3. 开放项保持：FT-10、FT-08 全量、M2、READ INCOMPLETE、IR-READ-01/P2、V021 整体、性能/Windows/native。

本记录为统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
