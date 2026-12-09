# Energy Factory：其他 Agent 接手入口

更新：2026-11-12。用户要求整理项目并同步 GitHub，以便更换 Agent 协作。

> **同步范围更正（用户最新决定）：** 协作必要资料已同步，可开始协作。全量产品截图、before 图和运行证据保留本地，未完成上传且已停止续传。下文报告/清单中的图片路径是本地证据索引，并不保证远端存在。当前 GitHub 入口、代码、设计和任务足够梳理与开发；需要视觉复验时由证据持有者按问题提供对应图片。`snapshot-manifest.json`、`SHA256SUMS` 和 `verification-20261112.json` 描述此前本地完整包，不能用作远端全量文件存在的声明。新协作者无需等待全部截图。

## 当前状态
| 对象 | 固定版本 / 状态 |
|---|---|
| 最新产品 | 原始提交 `a465e3821f379bdcde70cd33309fad60231fdbd9`；第十批，review，未终验、未获用户 SHA 批准 |
| 已批准开发基线 | 第九批 `a500c270176e2414e1c8fd4f5e6ada6932563469`，批准用于后续开发 |
| 第十批实现 | A1 差额列表、B1 卡片裁切、C1 教程位置、D2 H02 文案已提交；E2 停止 |
| 工程记录 | `suite-r3r9g14b10-r2`：28 子运行、77,453 checks、0 failures；本次只核记录/hash，未重跑游戏 |
| 独立视觉记录 | 17 组 / 261 张已有逐图结果：205 FAIL、56 PARTIAL、0 PASS；待统筹终验 |
| 整体产品 | needs-fix；测试断言通过不等于视觉或发布验收通过 |

## 阅读顺序
1. 仓库根 `AGENTS.md`、`PROJECT.md`；本包范围与路径说明见 [SYNC-SCOPE.md](SYNC-SCOPE.md)。
2. [最近用户决定](decisions/2026-11-08-r9g14-followups-offscreen-render.md)：重点 §12–16，断行、EXP-04、A1/B1/C1/D2/E2。
3. [第十批任务](tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH10-DESIGN.md)及[执行报告](research/2026-11-10-r9g14-claude-dev-batch10-design/report.md)。
4. [视觉复验任务](tasks/UI-IMPL-R3-R9g14-BATCH10-A3-REVIEW.md)、[逐组结果](research/2026-11-11-r9g14-batch10-a3-review/)、[最新计数](review-accounting.json)。
5. [设计入口](DESIGN.md)，按页面打开原图与后续批准的设计修订。

## 建议接续顺序
| 优先 | 工作 | 完成条件 |
|---|---|---|
| 1 | 接收第十批全部复验结果，核查新增问题与 before/after 归因 | 给出逐项终验结论；补齐必要证据，不把 261 张 FAIL/PARTIAL 改成通过 |
| 2 | 汇总 E2 取舍交用户 | E2 试验引入 7 处 ≥2 em 行尾；现代码未接入，停做 diff 和探针已附 |
| 3 | 提出下批修复范围 | 重点检查差额数字单位拆行、教程行首标点、末卡露边等；区分旧问题、新回退和推断 |
| 4 | 执行、独立复验、统筹终验 | 一项任务一个执行者；更新固定 SHA；用户批准版本后才进入合并流程 |

## 需要保留的事实
- `serial.log` 记录 2026-11-12 09:47:50 补看结束；旧 `aggregate.json` 的缺 32 张是历史计算。`review-accounting.json` 是本次机械重算，不是新视觉审查。
- 首轮 suite 1920-night 曾 600 秒超时；定向复现未复现，第二轮通过，原因仍未知。
- E2、32 项历史几何 FAIL、13–14 秒离线性能、原生输入、Windows、英文、真人首玩、公证及相关版本批准仍有未关闭项；按具体任务核对，不凭旧摘要关闭。
- Claude 调用曾反复 API 499；这是调用中断记录，尚不能判断为模型本身故障。此次没有重启旧自动接力或重新派开发。
- 本次整理者为 OpenCode / `concertcalendar/gpt-6-astra`，仅整理与机械验证，没有参与产品实现，也没有代签独立视觉验收。
- 本地原工作树存在 167,398 条历史 tracked 删除及大量未跟踪证据，快照从固定提交取产品文件，未提交这些删除。

## 给接手 Agent 的启动语
在 `handoff/2026-11-12-agent-collaboration` 分支接手能源工厂。先读 `docs/collaboration/START-HERE.md`、根 `AGENTS.md` 和 `PROJECT.md`，核对源代码映射到 a465e382。先完成第十批 A3 结果接收和待办梳理，再提出下一批范围；E2 停做、视觉 FAIL/PARTIAL 和发布未验项保持可见。历史角色是当时安排，当前由用户选择新的协作者；报告实际模型、session 和承担角色。不要自动启动旧 Claude relay。当前 GitHub 同步不等于 main 合并或正式发布。
