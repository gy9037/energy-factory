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
