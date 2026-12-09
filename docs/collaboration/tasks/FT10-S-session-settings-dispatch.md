# FT-10 S：会话级设置 UI（U2=A，派工）

状态：**review（2026-10-22 16:02；OpenCode DeepSeek `term_af4a402c-8e45-4e93-a2a4-dfb33fe02170` 临时替代 Claude 429；分支 `feature/ft10-s-session-settings` @ `550271d1`；受保护 run final PASS 28,273/0；待 PM 首验、统筹复核）**。执行者：OpenCode DeepSeek（`ollama-cloud/deepseek-v4.1-flash:1017`，Claude 429 临时替代）；产品源单写者。
工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`（r2 worktree，**不是 formal-f1**）
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`

起点：角标 r2 已验收 HEAD `2da69b1d`（f87b6067/7fb2ff97/2da69b1d）。
新分支：`feature/ft10-s-session-settings`（从 r2 验收 HEAD 新建）。
时限：**3h 硬上限；1.5h 检查点**。

## 依据

- 用户 U2=A：`R/decisions/2026-10-22-u2-settings-session-only.md`；S0 acceptance `R/research/2026-10-22-FT10-s0-coordinator-acceptance.md`。
- 合同 v0.2.1 §7（设置项/优先级）、§6（帮助/焦点）、§8 V10-06/07；H12/H13 正文已有、settings 锚 NOT_FOUND。
- **不实现设置持久化**；`SettingsStore`/`settings-<gen>.cfg`/pending/文件 IO 全部留 FT-11。

## 目标

1. **会话级设置面板/入口**：
   - 主界面“设置…”入口（或状态栏/顶部），模态；只读/可改当前会话。
   - 设置项（仅现有支持）：UI 缩放 100/125/150；主题 auto/day/night（auto 沿本地时钟）；可加“恢复默认”（会话内）。reduced_motion/window/快捷键等若产品未实现，明示“本版本未接入”或不做，不伪造。
   - 应用后立即生效（ui scale/theme），不写盘；会话结束恢复启动默认（除非已有 CLI 参数）。
   - 面板明示：“本版本设置仅本次有效，未保存；持久化将在后续版本提供。”
2. **不读不写设置文件**：
   - 不创建/读取 `settings-*.cfg`/pending/任何设置路径；不以 `user://`/默认根/其它设备配置作回退。
   - 运行前后 save root/default root 无 settings 文件；测试断言无 settings 路径 open/写。
3. **帮助锚**：
   - `settings/ui_scale`、`settings/theme`（以及实际实现的面板项）从 `SETTINGS_NOT_WIRED` 改为可定位到设置面板对应控件；`settings/motion`、`settings/keys`、`settings/save` 仍 `NOT_FOUND`/正文说明未接入。
   - H12/H13 正文中设置相关句子更新为“本版本会话级设置；持久化未接入”，不冒充 V10-07/§7 通过。
4. **UI/可读性**：1280×720@100/150、1920@150 离屏截图；焦点/Esc 栈与现有模态一致；设置面板不抢交易/恢复/布局/结果卡；文字不裁切。

## 不做

- 不实现 SettingsStore/持久化/分代/pending/损坏/未来版本/跨 PID/12 档；不实现 reduced_motion（若产品无动效开关）或新窗口模式；不改经济/五 JSON/schema/合同/旧证据；不 push/PR/merge；不自我验收。
- 不写 V10-06/07、设置持久化或 M2 通过；S 只是会话级 UI。

## 测试与证据

- 新/扩展 `tests/formal/ft10_s_runner.gd`：
  - 打开/关闭设置，ui scale 100/125/150 实际生效、theme auto/day/night 生效；恢复默认；会话不写盘；
  - 运行前后 save root/default root 无 settings 文件；无 settings 路径 open（可用探针/目录快照）；
  - 焦点/Esc 栈、与确认/布局/恢复/结果卡/教程面板仲裁；H12/H13 settings 锚成功/NOT_FOUND；
  - 1280/1920 截图/几何；世界/seq/经济不变。
  - 全量回归 0 failures、final PASS；新 run；旧 r2/T2/art run 0 diff；一引擎串行。
- 至少 4 个变异负控：设置写盘、settings 路径 open、ui scale 不生效、H12/13 锚仍 NOT_FOUND；等价说明。
- 1.5h 检查点：核心未绿则 WIP＋交接；3h 上限。

## 交付

- 提交 feat/test/docs；报告 `P/docs/verification/FT10-S-session-settings.md`；交接 `P/docs/handoff/handoff-ft10-s-20261022.md`。
- PM→统筹复核；不关闭 FT-10/M2；之后 12 档＋首次玩家。

## 交付记录（2026-10-22 16:02 CST）

- 分支 `feature/ft10-s-session-settings`，起点 `2da69b1d`；feat `4656101a`、test `550271d1`、docs `5a7cae57`（HEAD，报告/交接/证据）。
- 受保护 run：`P/docs/verification/evidence/ft10/run-20261022T0752Z-s`，快照 `550271d1`，final PASS，60 结果精确集合，28,273 检查／0 失败；S 140/0 + sshot 27/0；122 gate 全空；2,773 文件 SHA256SUMS。
- 变异负控：`P/docs/verification/evidence/ft10/run-20261022T0752Z-s-mutations`，M1–M4 分别 6/2/4/4 失败，基线 140/0。
- 报告 `P/docs/verification/FT10-S-session-settings.md`；交接 `P/docs/handoff/handoff-ft10-s-20261022.md`。状态 review；未自我验收；H14 文案 P2-1 留 PM 决定；不 push/PR/merge。
