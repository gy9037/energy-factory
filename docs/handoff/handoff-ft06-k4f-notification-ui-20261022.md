# Handoff — FT-06 K4f（正式通知 UI 与完成呈现）

状态：**review**（交 PM 复核→统筹终验；未自我验收、未合并、未 push、无 PR）。
日期：2026-10-22（Asia/Shanghai）。
执行者：Claude（Claude Code，模型 `claude-opus-5-5`）；单会话完成，用时约 45 分钟（时限 150 分钟），无 429／限额／压缩中断。

## 交付

| 项 | 绝对路径／值 |
| --- | --- |
| 分支 | `feature/ft06-k4f-notification-ui`（起点 `feature/ft06-k4e-tut07` @ `5fda8540`） |
| 提交 | `54905783` feat 产品；`9a7c1dcf` test K4f runner；`f38a5bf4` test K4d UI 断言迁移；docs 提交（本交接所在） |
| 产品 diff vs `5fda8540` | formal_main.gd +128/−12、progress.gd +17、session.gd +60/−1、layout_dialog.gd +42/−6（均在派工白名单；无新 UI 文件、无新资源） |
| 报告 | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/FT06-K4f-Notification-UI.md` |
| 验收 run | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/evidence/ft06/run-20261021T183051Z-k4f/`（snapshot `f38a5bf4`） |
| 截图 | 同 run 下 `k4fshot-01/screens/`（1280×720@100% toast＋notice；1920×1080@150% 通知历史；1280×720@150% toast＋notice） |
| PR | 无 |

## 结果

final PASS（43 结果精确，无 declared/superseded）；33 job 合计 25,936 项、0 failures；k4f 137/0、k4fshot 23/0；变异负控 9/10 捕获（1 项等价，已说明）。

## 已做

成就＋教程完成的追加式可关闭 toast（不覆盖 command/恢复 notice，结果卡/模态/恢复中延后）；TUT-07 `completed_delta` 经同一 `_published`→`take_completions` 单一消费者呈现一次；通知历史面板（仅已存世界，旧档可看、不重放）；ID→短名呈现表与未知回退；TUT-07 图纸桥 UI 串行门（queued/pending 阻止引导应用确认，含直接确认；saved/same 解除；unrecorded 明确“不会计入”）与图纸消息实时更新；K4d UI 断言 test-only 迁移；新增 k4f/parse-k4f/k4fshot 驱动 job。

## 未做／未验证／待裁

- 教程短名取自合同 v0.2.1 §5.2（FT-01 §7 无教程名）——与派工字面差异，待 PM 裁。
- 1920×1080@150% 为离屏 SubViewport 渲染，非物理 1920 窗口；历史面板键盘遍历/可访问性、toast 自动消失、takeover 清队列未专项。
- TUT-01..06/08、§5.1、A07、FT-10、FT-04/05 全量、跨独立进程、性能/Windows/native/24h；FT-06 不关闭、不宣称 M2。

## 下一步

PM 复核（重点：§5 迁移与名称来源、§6 取舍 1–4、门的场地限定）→ 统筹终验；之后 FT-10 或其余 TUT 切片。
