<!-- generated from core + overrides; do not edit directly -->
Workspace Version: 0.3.1
Standard Version: v2.0
Standard Source: https://github.com/gy9037/project-collaboration-standards
Standard Snapshot: .standards/v2.0/STANDARD.md
Core Digest: sha256:eaeed1556e8a26c4c871236fe2199eb2a5e5194733245aabeb2b716b7b7d6b65
Overrides Digest: sha256:dd42c7a01ed244f743f02ea152aee742a94b231e3b40eefa58c46b17dc4d7a4f
Generator: 0.1.0

# Workspace Rules
# 通用 Agent 规则

## 开始与恢复

1. 会话打开只读项目 AGENTS.md 和 runtime 状态；任务开始时读 PROJECT.md、当前 Issue/PR，并检查分支、提交与工作区状态；首次接手读锁定规范。
2. 规则或来源冲突时，对照证据处理分类事实源；无法确认的关键取舍交用户判断。
3. 进入执行前检查可验收目标、范围、约束、依赖验证或计划、阻塞负责人和首批任务。

## 执行与验证

- 需要追踪的工作建立 Issue；不明确时按标准任务处理。
- 一个 Issue 一个短期分支；分支执行、验证、commit、push、PR；默认 squash 合并，按下文分档。
- 每个可验证单元验证，失败返回执行；明确记录未验证内容。
- 关键区域、高风险、验证不足或用户要求时安排独立审查。
- 并行前检查依赖与修改范围；同一 Issue 只有一个主要负责人；重叠任务优先顺序执行。
- 合并前同步最新 main；解决冲突后重新验证。
- 提交前检查 diff、敏感信息和无关文件；已验证阶段及时 commit，重要恢复点 push。

## 5. 合并

PR 分两档：

**第一档：AI 自行合并，合并后通知用户。** 同时满足：

1. 不涉及 Critical Areas（含未登记但拿不准的，按涉及处理）；
2. 不包含等待用户取舍的决定；
3. 每条验收标准都有证据，并经执行者以外的验收者核对；需要独立审查的已完成审查；
4. 没有未验证项；
5. 合并本身不会触发第 6 条中的事项（例如合并即部署或发布）。

免 Issue 的极小修改，如果只改文档措辞或纯记录类文件，且不涉及执行规则和 Critical Areas，执行者自查 diff 和验证入口后可按第一档合并，不要求另有验收者。

**第二档：用户确认后合并。** 其余所有 PR。确认时向用户提供：做了什么、验收结果、未验证内容、风险、回退方式、AI 建议。

两档都在 PR 中记录合并档位和依据。PR 正文和独立验收记录分别为五项各写一行，格式为「名称：满足——具体依据」或「名称：不满足——缺项或风险」。五项名称依次为「Critical Areas 未涉及」「无待用户取舍」「逐条验收及必要审查通过」「无未验证项」「合并不触发第 6 条」。

在 PROJECT.md 单设一个二级标题，按以下格式登记。用项目实际路径替换示例。

```markdown
## Critical Areas
合并即部署：否
- assets/saves/**
- scripts/*migrate*.js
```

第一行登记「合并即部署：是」或「合并即部署：否」，随后每行用 `- ` 加一个仓库根相对路径。路径区分大小写，支持字母、数字、点、下划线、连字符和斜杠。`*` 可在单个路径段内匹配任意字符，完整路径段 `**` 可跨目录。工作台读取候选 base 提交的登记，逐个核对文件的新旧路径。合并即部署、清单缺失、为空或格式无效时走第二档。

## 6. 必须由用户审批的事项

只有下列事项需要用户审批：

1. **生产部署和对外发布或发送。** 对外指：发给项目以外的人（客户、终端用户、合作方等）、公开发布内容、以用户个人名义对外沟通。项目群内与 Agent、协作者的沟通不算对外。
2. **不可恢复的删除。** 能从 Git 历史或备份恢复的不算。
3. **账号、密钥和平台权限的变更。** 执行会话内的读写文件、运行命令等工具权限不算。
4. **产生实际费用。**

合并按第 5 条处理，不在本清单中。清单以外的事 AI 自行处理，在对应 Issue / PR 中留下记录并汇报，不因等待审批停工。任何自动化都不得绕过本条和第 5 条。

## 通知渠道

确认卡与合并通知由机器人发往项目登记的飞书群。当前登记如下。

通知渠道：飞书群「项目协作通知」
通知 chat_id：oc_37b623740c73bb1eead0e6bff371b94d

## 交接

切换执行者、模型、暂停或额度临近限制时，在当前 Issue 写进度、完成/未完成、关键改动、风险、下一步和 commit/PR。

复杂交接才建立 docs/handoff；意外中断按 commit、Issue、PR 和分支状态恢复。

## 决策与边界

重要决定按规范建立 Decision Record；反馈与规范升级按规范处理。

凭据、密钥、Cookie、私钥不得写入 Git；大文件按外部资料规则记录位置和版本。

# Project Overrides
## 项目入口

规范源：https://github.com/gy9037/project-collaboration-standards
锁定快照：[STANDARD.md](.standards/v2.0/STANDARD.md)；v1.0 快照、[SOURCE](.standards/v1.0/SOURCE.md) 与 [ADOPTION](.standards/ADOPTION.md) 保留，仅供追溯。独立产品根为本目录，避免继承研究目录旧的未立项限制；立项依据见 PROJECT.md。

开工前按顺序读 PROJECT.md、此文件、当前 Issue、当前 PR，再核对分支、提交与工作区状态；首次接手读锁定快照全文。对照规范第 10 条触发表，场景匹配时先读对应 skill（正本在规范源仓库 `skills/`）再执行；skill 与规范冲突时以规范为准。一任务一主要执行者，执行者交 review，独立验收者与实现者分离。

验证入口：以 D001 或当前 Issue 的验收标准及真实运行日志为准（[D001 验证](docs/verification/D001.md)）；完成、未验证与推断分开写。交付写明绝对路径、模型／session、commit／PR、已做与未做、下一步。

通知用户的渠道：飞书群「项目协作通知」（上文通知渠道）。第一档合并通知、第二档确认卡和待用户决定的问题都发到这里，消息注明项目「能源工厂」。项目群继续用于与 Ash 等协作者沟通。

## Overrides

- 合并：规范第 5 条两档取代 [DR-001](docs/decisions/DR-001-private-manual-gates.md) 的人工门禁（每个 PR 由用户批准当前 head SHA），见 [DR-007](docs/decisions/DR-007-升级规范v2.0取代人工门禁.md)。main 保护由执行端拦截（pre-push 钩子与工作台共同规则）承担，不冒称 GitHub 服务端保护已启用。
- Windows 验收：各版本仍需 Windows 实机验收。缺少 Windows 验收的 PR 不满足第一档「无未验证项」，走第二档。
- 阶段授权：P0–P2 连续推进按 [DR-002](docs/decisions/DR-002-p0-p2-continuation.md)；其中「用户批准当前 head SHA」一句按 DR-007 改为按第 5 条分档。协作分支上的 DR-003～006（P3、P4 串联与 Windows 集中后验）随该分支进入 main 后适用，同样按第 5 条分档合并。

## 项目特殊约束

全部重写产品，原代码／资源不带入；独立保存目录。首次引入第三方或临时资产登记来源、版本／hash、许可、用途和替换节点（[依赖与来源](docs/dependencies.md)）。原部署维护保持隔离。

Steam 发布、云服务、费用和权限变更未授权，按规范第 6 条由用户审批。

Critical Areas 登记在 PROJECT.md。纯数据模拟、时间协调、保存恢复、规则／存档版本和引擎模板来源的变更，需有真实验证和独立审查。

切换执行者或暂停时，在当前 Issue 写进度、完成与未完成、风险、下一步和 commit／PR。
