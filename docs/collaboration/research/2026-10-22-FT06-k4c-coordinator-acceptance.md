# FT-06 K4c 统筹终验（限定收口）

2026-10-22（Asia/Shanghai）。**结论：接受 K4c 限定收口（A04 无浪费 streak、A05 售电+科研 streak、A06 manual/auto 维修后同 ID 产电）。** 不关闭 FT-06；通知/delta、TUT-07、FT-10、FT-08 全量、M2 未完成。

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支 / HEAD | `feature/ft06-k4c-a04-a06` @ `e11cb411`（父 `a2d0c681`） |
| 产品基线 | K4b；相对仅 `progress.gd` +134/−2；锚 `e6bfa1bb`→HEAD 仍 6 声明 src |
| K4c 报告 | `docs/verification/FT06-K4c-A04-A06.md` 10,255B/SHA `ea8c1d62…0e97`；交接 SHA `c627a5bb…e2cc` |
| PM 复核 | `research/2026-10-21-FT06-k4c-review.md` 13,379B/SHA `d18d9d92…5d7c` |
| 验收 run | `run-20261021T151518Z-k4c`：29 job **25,678/0**、final 36 结果精确 PASS、无 declared/superseded |
| 旧证据 | K4a/K4b 旧 run 保留；K4b 验收路径更正为 `run-20261021T141808Z-k4b-r1` |

## 二、统筹独立抽核

1. **边界**：HEAD `e11cb411`，tracked clean；产品相对 K4b 仅 progress.gd +134/−2；未动 Session/Layout/Commands/Tick/经济/价格/五 JSON/保存/锁/pending/旧证据；无 PR/push/merge。
2. **A04**：同场有效 tick P>0 且（交付>0 或科研>0）且弃电=0→streak+1 饱和300；否则0；成功 pause 当候选清；仅卖库存/无发电不计；跨场不拼；新轮0；跨帧一次。
3. **A05**：同场真实 tick 售电>0 且科研>0→+1 饱和60；否则0；暂停但储能仍供售/研按真实谓词继续；新轮0；跨帧一次。
4. **A06**：manual/auto 真实维修建行；`_finish_repair`→await_output→同 ID 真实 out_mE>0→earned/移行；aid/thermal/cancel/delete、移动保 ID、热修清旧、仅修完无产电不算；救助不建行。
5. **证据/保护**：29 job 25,678/0、final 36 精确 PASS；SHA/旧 run 保留；无 Godot/fs_usage/EF-P5-TEST 残留、无 active writer.lock。
6. **P2/P3**：P1=0；P2 #3（FT-04/05 其余 runner）仍由并行 lane 处理（15 失/22 NOT RUN，未接受）；K4b 记录路径已更正；P3 保留（A04–A06 save-fault/retry 专项、A06 upgrade、自然 300/60、F02–F06、UI 拖动、通知/TUT-07/FT-10 等）。

## 三、接受范围与开放项

- **接受**：A04/A05/A06 的计数/earned、真实路径/反例、K4c 回归。
- **开放**：通知/delta、TUT-07、A04–A06 save-fault/retry 专项、A06 upgrade 实测、F02–F06 真实路径、自然新档、UI 拖动、FT-04/05 全量、性能/Windows/native/24h、FT-06、M2。
- **记录更正**：K4b 验收 run 为 `run-20261021T141808Z-k4b-r1`；`141233Z-k4b` 为失败保留 run。K4b 结论不变。

## 四、下一步

1. 开 **K4d 通知/delta**：保存成功后按 `earned_delta` 有界通知（排序稳定、只读 Session 队列、不新增消费者），并补 A04–A06 保存失败/retry 专项；不接 TUT-07/FT-10。
2. 之后 **K4e TUT-07**：布局 S→A→E 链、场次/保存/应用/售电顺序、旧位/重放反例；再接 FT-10。
3. 并行 lane FT-04/05 参考链迁移仍待裁（15 失/22 NOT RUN，未接受）；不阻塞 K4d。
4. M2 仍须 FT-08 D4＋FT-06＋FT-10 完成。

本记录为统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
