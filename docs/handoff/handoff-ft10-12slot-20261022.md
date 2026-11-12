# FT-10 12 档 UI 矩阵交接（2026-10-22）

状态：**review**。执行者不自我验收；未 push／PR／merge；不关闭 FT-10/M2。

## 1. 身份与入口

| 项 | 值 |
| --- | --- |
| 执行者 | OpenCode／DeepSeek（`ollama-cloud/deepseek-v4.1-flash`）；session ID 执行者侧不可见，记为未知 |
| 工作目录 | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2` |
| 派工 | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/tasks/FT10-12slot-dispatch.md` |
| 分支 | `feature/ft10-12slot`，自 `04db4176` 新建 |
| 提交 | `4f83a3c0` test（runner）；docs 提交为本交接与报告 |
| 报告 | `docs/verification/FT10-12slot.md` |
| 受保护 run | `docs/verification/evidence/ft10/run-20261022T0942Z-12slot` |
| 快照 | `4f83a3c009e4e6caf70ad7db1ece4deed59a38dd`；base `04db4176`；产品基线 `c231d27f`；无 overlay |

## 2. 已完成实际验证

- 新增 `tests/formal/ft10_12slot_runner.gd`（576 行，test-only）：1280×720／1920×1080 × UI 100／125／150 × day／night 共 12 档。
- 缩放／主题都经 S 设置面板的真实会话路径；每档覆盖设置（打开/缩放/主题/恢复默认/Esc）、教程入口卡、教程面板、TUT-08 复看与滚动、六个定位 on-screen、帮助 H01–H14、锚定位、返回焦点、Esc 栈、信息页／布局／确认／恢复卡仲裁、顶栏与状态栏不压字／不横向溢出。
- 每档 5 张 PNG（settings/entry/tutorial/locate/help），共 60 张；几何／scroll clip／focus／裁切记录在 `ft10mshot-01/matrix.json` 与 `shots.json`。
- `ft10m` 3,001 checks／0 failures；`ft10mshot` 3,063 checks／0 failures。
- 受保护全量 run final PASS：63 个结果精确集合（17 parse＋46 实跑）；46 个实跑 job 合计 34,462 checks／0 failures；输入未变、defaults／watched OS 路径相同、HOME canary 通过。
- NOFILE：每档 world／seq／cash／observations／tutorial 不变；保存目录树（名字＋SHA256）不变；保存目录与默认根无 settings／`.cfg` 名。
- `SHA256SUMS.json`：2,947 条目／140,749,802B／manifest SHA256 `4890300dbc543925c4ae19833f03f7a13046b4fe806a955b633bec0c9b63df8a`；逐文件 0 missing／0 mismatch／0 extra。
- 旧证据 0 diff：`git diff --name-only 04db4176 -- docs/verification/evidence` 为空（docs 提交前）；产品 `src/formal`／content／场景／导出预设 0 diff。
- 开发期夹具误判（把布局草稿当成 Esc 可关闭）已 test-only 修正；失败未出现在受保护 run；产品未改。

## 3. 未做／未验证

- 首次玩家（U1/U3）、设置持久化／SettingsStore、save layer、Windows、物理 1920／系统 DPI、性能／24h、T1b 键盘入口、H P2-3/P2-4、`help/progress`、信息页 toast。
- 未改经济、五 JSON、schema、合同、旧证据；未重跑 S/H/T2/T1b 的变异全集；截图非物理显示器／真实鼠标／人工审美签字。
- 未自我验收；不宣布 FT-10／M2 或 V10 通过。

## 4. P1／P2／P3

- P1：0；P2：0。
- P3：每档 5 张代表图（14 篇帮助正文断言在 matrix.json，未逐篇出图）；焦点“可见”为矩形判定；ft07ui 等计数随运行时长波动；开发期夹具误判已记录在报告 §4.2。

## 5. 下一步

PM（Codex）首验 runner 与 `matrix.json`／`shots.json`／`final-integrity.json`／`SHA256SUMS.json` → 统筹终验 → 用户批准当前 SHA 后由协调者合并。本分支不 push、不合并；不关闭 FT-10/M2。
