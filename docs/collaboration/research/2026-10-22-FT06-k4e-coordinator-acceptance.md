# FT-06 K4e 统筹终验（限定收口）

2026-10-22（Asia/Shanghai）。**结论：接受 K4e 限定收口（TUT-07 布局教学链）。** 不关闭 FT-06；正式通知 UI、全量覆盖、FT-10、FT-08 全量、M2 未完成。

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支 / HEAD | `feature/ft06-k4e-tut07` @ `5fda8540`（`5a28eb33`/`fd081c93`/`34bebb89`/`5fda8540`） |
| 产品基线 | `68c2256d`；相对 5 src +173/−7（progress +89/−2、session +67、blueprint_store +8/−2、layout_dialog +7/−2、layout +2/−1）；锚→HEAD 9 声明 src |
| K4e 报告 | `docs/verification/FT06-K4e-TUT-07.md` 11,156B/SHA `067f6c7d…cfe0`；交接 SHA `d04fb14a…6798` |
| PM 复核 | `research/2026-10-22-FT06-k4e-review.md` 12,443B/SHA `1b3a5de8…7591` |
| 验收 run | `run-20261021T171825Z-k4e`：31 job **25,861/0**、final 40 结果精确 PASS、k4e 118/0；SHA 2,073 |
| 旧证据 | K4a/K4b/并行 lane 失败 run 保留；旧证据 0 diff |

## 二、统筹独立抽核

1. **边界**：HEAD `5fda8540`，tracked clean；产品相对 `68c2256d` 5 src +173/−7；未改经济/价格/五 JSON/保存/锁/pending/旧证据；无 PR/push/merge。
2. **TUT-07**：S（真实 save_blueprint）→A（真实 layout_apply 新提交、匹配 ID 锚/rot）→E（同场真实售电）；stage idle/saved/applied/sold；旧位/旧 A03/重放/纯买/纯删/原位/拖动/单售/跨场反例；先 A 后 S 不完成；E 只消费一次。
3. **持久/故障**：保存/重开/跨 PID、保存失败/retry、新轮重置；不伪造历史 receipt/不扫描图纸补领。
4. **scope 变更**：`blueprint_store.gd`、`layout_dialog.gd`、`layout.gd` 进入白名单，PM 接受；本终验记录并接受该扩项，理由为 TUT-07 有序链/真实保存/应用来源；不据此扩大其它改动。
5. **P1/P2/P3**：P1=0；P2×3（TUT-07 UI 门/completed_delta 呈现、FT-04/05 并行 lane）；P3×7 记录；不阻断限定收口。
6. **保护/残留**：无 Godot/fs_usage/EF-P5-TEST 残留、无 active writer.lock；旧失败 run 全在；其余分支 head 未移动。

## 三、接受范围与开放项

- **接受**：TUT-07 的有序链/阶段/反例/持久与失败路径；K4e 回归；scope 扩项记录。
- **开放**：正式通知 UI（名称/历史/toast/截图、同帧 notice 合并）、completed_delta 呈现、TUT-07 UI 门、FT-04/05 全量、FT-06 全量覆盖（22/16/6/17/6、自然 F01/F02）、FT-10、FT-08 全量、性能/Windows/native/24h、M2。
- **P2 #3**：并行 lane 3269b4db 15 失/22 NOT RUN，未接受。

## 四、下一步

1. **K4f 正式通知 UI/完成呈现**：TUT-07 完成/成就通知的正式 UI（追加而非覆盖 command notice）、completed_delta 呈现、截图/可读性；或先补 FT-04/05 全量。
2. 之后 FT-06 全量覆盖与 FT-10；M2 仍须 FT-08 D4＋FT-06＋FT-10 完成。
3. 并行 lane 按 PM 裁/定点修，不按 PASS。

本记录为统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
