# FT-11 承接：FT-07 S10 原生/人工输入（C2）

状态：pending-handoff（2026-10-19 用户 C2 决定：S10 原生转 FT-11；本周期不再重跑 native）。承接责任人：FT-11（当前任务表登记 Claude；Claude 鉴权暂停时由统筹另行指派，不自行改派）。依据：`decisions/2026-10-19-m2-kl05-01-waiver.md`、`docs/verification/FT07-S10.md`、`research/2026-10-19-double-closeout-independent-review.md`、`research/2026-10-19-deepseek-acceptance-plan.md` §4。

## 承接范围

- e01 第 9 步之后的剩余步骤与整体判定（当前 e01 整体 NOT PASS）。
- e02、e01s 全部未跑用例；UI150%、K09b 弹框滚轮等变体。
- 真人物理鼠标/键盘、触控板差异、系统焦点/Cmd+Tab、HID 外部干扰场景。
- offmap 固定路径未来期望修正：该路径出界前最后预览锚为 **F2**，F7 是原设备位置；只修该路径期望，不全局替换 F7，不把 P3 驱动期望登记为产品缺陷。
- Windows、平台退出/睡眠/掉电等 FT-11 既有平台边界。
- FT-05 IR-04 既有 FT-11 归属继续处理；不自动覆盖 FT-07 V7。

## 原始证据（只读保留，不覆盖）

- `product/energy-factory-formal-f1/docs/verification/FT07-S10.md`
- `docs/verification/evidence/ft07/run-20261019T031345Z-s10-native/`
- `docs/verification/evidence/ft07/run-20261019T032136Z-s10-native-retry/`
- `docs/verification/evidence/ft07/run-20261019T032721Z-s10-native-final/`
- `docs/verification/evidence/ft07/run-20261019T080000Z-s10/HUMAN-REVIEW.md`（34 个真人记录栏保持空白）
- 固定包：源 `4194d26a`，ZIP `2e3a9ddf…490f4`，PCK `6a708c1b…5930`

## 承接要求

1. 新 run 必须使用新目录，绑定同一或明确升级后的包/源/驱动；不得覆盖三轮原证据，不得回填 PASS。
2. 自动 CGEvent 与真人/人工分别记录；CGEvent 不等于真人物理输入；人工表不能由自动结果代填。
3. 修正 offmap 期望后，e01 剩余步骤可重新跑；e02/e01s 须按固定用例表；如无法取得控制台空闲窗口，保留具体阻塞与承接请求。
4. 记录固定 argv、进程门禁、默认根/隔离、HID/前台/单调时间、截图、结果与 SHA256SUMS。
5. 完成后交 PM/独立/DeepSeek/统筹验收；本任务在未取得新证据前不得标完成。

## 当前状态

- 决策已记录；原三轮 NOT PASS/部分证据已保留；FT-11 任务记录已作业化（本文件）。
- 尚未安排新 run/人工窗口；M2 试玩可继续，但 M2 包必须披露 native/V7 未验，不得宣称已通过。
