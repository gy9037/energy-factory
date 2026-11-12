# FT-06 K4f 统筹终验（限定收口）

2026-10-22（Asia/Shanghai）。**结论：接受 K4f 限定收口（正式通知 UI／完成呈现＋TUT-07 `completed_delta`＋图纸桥 UI 串行门）。** 不关闭 FT-06；TUT-01..06/08、A07、FT-10、FT-04/05 全量、FT-08 全量、M2 未完成。

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支／HEAD | `feature/ft06-k4f-notification-ui` @ `33074937`（`5fda8540` → `54905783` feat → `9a7c1dcf` test → `f38a5bf4` K4d 迁移 → `33074937` docs） |
| 产品 diff | 相对 `5fda8540` 4 文件：`formal_main.gd` +128/−12、`model/progress.gd` +17、`session/session.gd` +60/−1、`ui/layout_dialog.gd` +42/−6；合计 +247/−19；均在白名单 |
| src 口径 | 锚 `e6bfa1bb`→HEAD **9** 个声明 src（formal_main/layout/progress/single_sale/world/blueprint_store/codec/session/layout_dialog）；`c231d27f`→HEAD 7 个。K4f 未新增 src 文件；报告身份表“e6→HEAD 7”为口径笔误，本节更正 |
| 报告／交接 | `docs/verification/FT06-K4f-Notification-UI.md` 15,583B/SHA `e67eb4ab…5316`；`docs/handoff/handoff-ft06-k4f-notification-ui-20261022.md` 2,743B/SHA `76f839b2…fcfd` |
| PM 首验 | `research/2026-10-22-FT06-k4f-review.md` 12,724B/SHA `edc49fe6…e95f`；P1=0、P2×3、P3×8；接受限定 K4f |
| 验收 run | `run-20261021T183051Z-k4f`：43 结果 `final` 精确 PASS；33 运行 job **25,936/0**；k4f 137/0；k4fshot 23/0；`SHA256SUMS.json` 2,190 文件/SHA `dc17fe36…d02a` |
| 截图 | `k4fshot-01/screens/`：1280×720@100 `294c423b…`、1920×1080@150 `214e83bd…`、1280×720@150 `0a39194a…`；`shots.json` 记录尺寸/文本/SHA |
| 外部动作 | 无 push／PR／merge；tracked clean（仅既有未跟踪 `.uid`/证据） |

## 二、统筹独立抽核

1. **边界**：HEAD `33074937`；`git status --porcelain | grep -v '^??'` 为空；相对 `5fda8540` 仅 4 个声明 src，锚 `e6bfa1bb`→HEAD 9 个声明 src；`content/` 与五 JSON 0 diff；无新 UI 文件/新资源；K3a…K4e 旧 run tracked 0 diff；无 Godot/fs_usage/EF-P5-TEST 残留、无 active `writer.lock`。[已验证]
2. **通知语义**：`Session._published` 只在 commit 成功后更新 `_saved_earned/_saved_completed`，去重入队、按 A01..A06／TUT-01..08 排序；`take_completions()` 为 formal_main 唯一消费者；`CompletionToast` 独立于 command notice，追加不覆盖；≤6/≤8；历史 `saved_history()` 只读最近可信已存世界，加载不重放；失败/pending/retry 重复/未存内存均不发。[已验证·读源＋run]
3. **TUT-07 `completed_delta`**：`completed_of/completed_delta` 与 K4d 成就同形；真实 S→A→E 保存后一次、冻结 E 无、成功 retry 一次、重开无、恢复批 ready 后一次、教程行在成就行后。[已验证]
4. **图纸桥 UI 门**：`Session.tutorial_bridge(field)` 精确回传 `queued/pending/saved/same/unrecorded`；`layout_dialog.bridge_waiting()` 按场地；`_apply_block` 禁用按钮并显示等待文案；`_confirm_apply` 签发 nonce 前复查，直接确认也拒；结果明确解除；`unrecorded` 明确“不计入 TUT-07”不门控；不改经营 FIFO/经济门槛。[已验证·读源＋run]
5. **K4d 测试迁移**：`f38a5bf4` 仅 `ft06_k4d_runner.gd` +5/−4，成就断言从 notice 移到 toast，前/后仍要求 notice 不含“成就”；中间用关闭 toast 清理。严格度基本保持；PM P3 指出“保存后”缺少一条 notice-clean 断言，建议后续补，但不阻断。[已验证]
6. **保护与证据**：final 43 结果精确集合＋状态，`declared_failures:null`、`superseded:null`；sandbox HOME 前后 canary、输入不变、默认根 metadata 与 OS 监视路径一致、每 job `games:[]`、watchdog 未触发、一引擎串行；窗口 loadavg 11.06→22.61 非低负载，仅功能结论。[已验证]
7. **范围记录**：K4f 原终验口径为“正式通知 UI/完成呈现＋completed_delta”；本片并入 K4e PM P2 #1 的图纸桥 `pending/queued` UI 串行门（PM 明确建议“先补 §5.2 串行门再接 FT-10”，且与 TUT-07 完成呈现同属一条 UI 串行链）。该并入已在派工 `tasks/FT06-K4f-dispatch.md` 与任务卡记录；未扩大到 TUT-01..06/08、A07、FT-10 或 FT-04/05 全量。名称来源：A01–A06 取 FT-01 §7，TUT-01..08 取合同 v0.2.1 §5.2；PM 已裁定接受，派工“名称只来自 FT-01 §7”对教程不可执行，后续按两源记录。[已验证]

## 三、接受范围

- **接受**：成功 commit 后成就/教程追加式可关闭 toast（不覆盖 command/恢复/布局 notice；恢复/结果卡/确认存在时延后；≤6/≤8；稳定去重）；TUT-07 `completed_delta` 一次呈现；通知历史（只读已存世界、不重放、无新持久字段）；图纸桥 `queued/pending` 场地门（按钮＋直接确认、`saved/same` 解除、`unrecorded` 明确、不改经营队列）；K4d test-only 迁移；k4f 137/0、k4fshot 23/0、33 job 25,936/0、final 43 精确；截图/SHA/保护。
- **不接受为已关闭**：TUT-01..06/08、§5.1 教程动作/只读视图、A07、FT-10、FT-04/05 全量、自然 V06-02、跨独立进程、物理 1920/Windows/native/DPI、性能/24h、FT-08 全量、FT-06、M2。

## 四、P1／P2／P3

**P1：无。**

**P2（记录，不阻断 K4f 限定）：**

1. **教程短名两源**：A01–A06 取 FT-01 §7，TUT-01..08 取 v0.2.1 §5.2；接受。后续派工/任务统一写两源，不再写“只来自 FT-01 §7”。名称只是 UI 呈现，不改五 JSON、不作为合同/经济真值。
2. **1920×1080@150 为离屏 SubViewport**：是逻辑尺寸视觉证据，不是物理 1920 窗口；不能据此声称 native/Windows/DPI/全屏无裁切。物理 1920/Windows 矩阵另列后续。
3. **FT-04/05 并行 lane** `3269b4db`：15 failures／22 NOT RUN，未接受；K4f 不依赖，但不得把 FT-04/05 全量写完成。

**P3（记录）：**

1. K4d 迁移“保存后”缺少一条 notice 不含“成就”的断言（前/后有，K4f UI 也覆盖），建议补。
2. toast 无自动消失计时，只手动“知道了”；长驻遮挡需后续 UX 决定。
3. 通知历史 Tab 焦点/屏幕阅读器/可访问性未专项；复用 ConfirmDialog 的模态输入已接，未遍历测试。
4. `takeover()` 重新 `start()` 清空未取队列与桥状态；已存进度不丢，可能少一次提示（未专项）。
5. 图纸消息“游戏未改变”文案保留；K4e P3 #1 未改，ft07ui D02 依赖，后续可改。
6. `_completion_notice` 未检查 `history.visible`/`information.visible`；历史/信息页打开时可能在背后更新 toast；不影响真值，建议 UI 切片收口。
7. TUT-01..06/08、§5.1、A07、FT-10、FT-04/05 全量、自然新档、跨独立进程、物理 1920/Windows/native、性能/24h 未做。
8. 计数波动（ft07ui 19,649、pub_d 1,087）、窗口高负载、`ft03m`/标签、报告“e6→HEAD 7”口径笔误（本节更正为 9）等记录。
9. 本终验为统筹独立抽核＋PM 首验（DeepSeek）；未另起 Codex/第三方盲审。若按 FT-06 任务卡完整链，M2 前仍需独立复核。

## 五、下一步

1. **K4f 限定收口完成**；不关闭 FT-06、不宣称 M2。
2. **下一片**由统筹按路线选：FT-10（教学/设置/帮助/持久/12 档/新玩家）或 TUT-01..06/08/全量覆盖；FT-04/05 lane 按 PM 裁定先 S3→S2→S1 产品切片→22 补跑，不并行占用产品工作树/引擎。
3. K4f 报告身份表“7”已在本终验更正为“9”（e6→HEAD）；无需产品返修。若要 artifact 自洽，可另做 docs-only 修订，不改变验收。
4. 美术 A1/A1+A2 仍等用户选；M2 仍需 FT-06 剩余＋FT-10＋美术裁定＋打包验收。

本记录为统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
