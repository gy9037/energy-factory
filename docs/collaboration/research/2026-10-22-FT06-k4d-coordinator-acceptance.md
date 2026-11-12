# FT-06 K4d 统筹终验（限定收口）

2026-10-22（Asia/Shanghai）。**结论：接受 K4d 限定收口（成功保存后的 earned_delta + 最小 notice）。** 不关闭 FT-06；TUT-07、正式通知 UI、FT-10、FT-08 全量、M2 未完成。

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支 / HEAD | `feature/ft06-k4d-notify-delta` @ `68c2256d`（`f44416b8`→`d9ffa790`→`68c2256d`） |
| 产品基线 | `e11cb411`；相对仅 `session.gd` +23、`progress.gd` +17、`formal_main.gd` +19 |
| K4d 报告 | `docs/verification/FT06-K4d-Notification-Delta.md` 8,948B/SHA `05784b3a…`；交接 SHA `e846d2c7…` |
| PM 复核 | `research/2026-10-22-FT06-k4d-review.md` 11,606B/SHA `5db1d8bc…b59b` |
| 验收 run | `run-20261021T161110Z-k4d`：30 job **25,828/0**、final 38 结果精确 PASS、无 declared/superseded；SHA 1,970 |
| 旧证据 | K3a/K3a-P2/K4a/K4b/K4c 旧 run 0 diff；K4b 记录路径已更正 |

## 二、统筹独立抽核

1. **边界**：HEAD `68c2256d`，tracked clean；产品相对 `e11cb411` 仅 3 文件 +59；未动经济/价格/五 JSON/保存周期/锁/pending/旧证据；无 PR/push/merge。
2. **通知 delta**：仅成功保存后按已存 earned 基线生成 `earned_delta`；Session 内存队列、有界/去重/稳定排序；未存/失败/冻结/加载/新轮/recovery 不通知/不重放；不新增世界顶层字段/存档键/公共 DTO 键。
3. **唯一消费者**：`formal_main.gd` 既有 notice 行唯一消费 `take_achievements`；未新增第二消费者；`_command_results` 仍为既有队列。
4. **A04–A06 保存失败/retry**：冻结、无通知、retry 一次、发布冻结不重算；K4c P3 该项关闭。
5. **白名单 scope 变更**：`src/formal/formal_main.gd` 首次进入 7 个声明 src；PM 已接受，理由为通知唯一消费者/最小呈现。**本终验记录并接受该 scope 变更**；不据此扩大其它产品改动。
6. **P3**：正式通知 UI（名称/历史/toast/截图）、同帧 command notice 覆盖（UX 合并）、TUT-07/FT-10、A06 upgrade、F02–F06、自然新档、UI 拖动等未做；不阻断本片。
7. **P2 #3**：FT-04/05 其余 runner 仍由并行 lane（3269b4db，15 失/22 NOT RUN，未接受）处理，不阻塞 K4d。

## 三、接受范围与开放项

- **接受**：K4d 通知 delta + 最小 notice；A04–A06 保存失败/retry 专项；scope 变更记录。
- **开放**：TUT-07、正式通知 UI、FT-10、完整 FT-06 覆盖（22/16/6/17/6、自然 F01/F02）、FT-04/05 全量、性能/Windows/native/24h、FT-08 全量、M2。
- **记录**：K4b 验收 run 已更正为 `141808Z-k4b-r1`；`141233Z` 为失败 run。

## 四、下一步

1. 开 **K4e TUT-07**：布局 S→A→E 有序链（保存→真实新应用→本场真实售电）、stage idle/saved/applied/sold、旧位/旧 A03/重放/纯买/纯删/原位/拖动/单售/跨场反例、保存失败/retry、新轮/跨 PID；不接 FT-10。
2. TUT-07 通过后，补正式通知 UI/UX 合并，再做 FT-06 全量覆盖与 FT-10；M2 仍须 FT-08 D4＋FT-06＋FT-10 完成。
3. 并行 lane 3269b4db 未接受；按 PM 裁/定点修，不按 PASS。

本记录为统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
