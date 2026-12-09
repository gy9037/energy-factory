# FT-10 12 档 UI 矩阵（派工）

状态：**dispatched（2026-10-22 17:30）**。产品源单写；一任务一会话；不自我验收。首次玩家不在本片。

工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`

起点：T2 P3＋H14 限定终验 HEAD `04db4176`（base `5a7cae57`）。
新分支：`feature/ft10-12slot`。
时限：**4h 硬上限；2h 检查点**；压缩/限额即停并保留 WIP＋交接。

## 依据

- FT-10 任务卡验收：V10-01..10、12 档、与 FT-08/FT-06 的控件/焦点/模态仲裁。
- FT-08 D1 已用同一 12 档口径：1280×720／1920×1080 × UI 100／125／150 × day／night，共 12 档（`FT08-Stage-D.md` §D-C01）。
- S 会话设置、T1b 教程面板/复看、H 帮助、T2 TUT-03..06/08 已限定终验；本片只做矩阵验证，不改谓词。

## 目标

1. 在 `feature/ft10-12slot` 上建立 12 档矩阵 runner（test-only 优先）：
   - 分辨率：1280×720、1920×1080；
   - 缩放：100%、125%、150%（通过 S 的会话级设置真实生效，不用直接改主题常量）；
   - 主题：day、night（F01 夜地貌/A2 与 v005 建筑已接入）。
2. 每个档位覆盖 FT-10 玩家可见面：
   - 设置面板（打开/缩放/主题/恢复默认/关闭；标签不裁切、按钮可达）；
   - 教程入口卡、教程面板、复看/滚动、TUT-08 六个定位按钮 on-screen；
   - 帮助面板 H01–H14（正文可读、锚定位、返回、Esc 栈）；
   - 与确认/恢复卡/布局/信息页的模态仲裁至少各一例；
   - 状态栏/顶部按钮不压字、不横向溢出（1280@150 重点）。
3. 每档至少 4 张截图（设置、教程、帮助、定位/复看），共 ≥48 张；记录尺寸、控件 viewport/scroll clip/bounds、焦点前后、文字是否裁切。
4. 世界/seq/cash/observations/tutorial 前后不变；不写盘/不读设置文件（沿用 S NOFILE 口径）。
5. 若发现产品缺陷：**停下写 blocked/报告**，不擅自改产品；若仅为测试夹具问题，可 test-only 修正并保留失败 run。
6. 全量回归 0 failures、final PASS；旧 run/旧证据 0 diff。

## 不做

- 首次玩家（U1/U3 用户未定）、设置持久化/SettingsStore、save layer、Windows、物理 1920/系统 DPI、性能/24h、T1b 键盘入口、H P2-3/P2-4、`help/progress`、信息页 toast、经济/五 JSON/schema/合同改动。
- 不 push/PR/merge；不自我验收；不写 V10 通过；不关闭 FT-10/M2。

## 交付

- commit test/docs；报告 `P/docs/verification/FT10-12slot.md`；交接 `P/docs/handoff/handoff-ft10-12slot-20261022.md`；证据根 `P/docs/verification/evidence/ft10/run-<UTC>-12slot`。
- 报告分列：12 档矩阵结果、每档截图/几何、模态/焦点、NOFILE、run 计数、旧证据 0 diff、未做/未验、P1/P2/P3、模型/session、绝对路径。
- 状态 review；交 PM 首验→统筹终验。
