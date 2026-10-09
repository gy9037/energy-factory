# 正式产品执行入口

Standard Version: v1.0
源仓库：https://github.com/gy9037/project-collaboration-standards
锁定：[STANDARD](.standards/v1.0/STANDARD.md)，来源：[SOURCE](.standards/v1.0/SOURCE.md)，接入门禁：[ADOPTION](.standards/ADOPTION.md)。独立产品根为本目录，避免继承研究目录旧的未立项限制；立项依据见PROJECT.md。

开始：读PROJECT.md、本文件、实际任务/Issue/PR及分支状态；涉及关键数据/依赖/审查/权限时读规范18–20、23节；任务收尾读21节。Codex协调、OpenCode已验证GPT主要执行，一任务一执行者。

执行：Issue→短期任务分支→实现与验证→PR→独立审查→用户确认当前版本→合并。main只接收已确认PR。用户已批准初始化和项目人工门禁例外，具体见docs/decisions/DR-001-private-manual-gates.md；完成Issue/任务分支等准备后可执行D001，服务端保护不冒称已启用。

验证：以D001或实际Issue验收标准及真实日志为准，完成、未验证与推断分开；main合并、发布、云部署、权限或实际费用由用户确认。交付给绝对路径/模型/session/commit/PR/已做未做及下一步；执行者交review，协调者验收。

项目约束：全部重写产品，原代码/资源不带入；独立保存目录。首次引入第三方或临时资产登记来源、版本/hash、许可、用途和替换节点。P0已合并；DR-004允许Windows集中后验、P2从已审P1串联开发；DR-005/DR-006允许P3有限审查后串联实现P4，但P3整体未验收的24h/只读满盘/Windows跨OS/性能风险持续保留，P4完整体验前须有界化长retry并独立复审。最终各版本Windows验收、用户各PR当前SHA批准及协调者合并仍必需；Steam发布、云/费用/权限未授权。原环境隔离。

Overrides：用户2026-10-07批准仅本项目以人工门禁替代不可用的服务端main强制保护，规则源docs/decisions/DR-001-private-manual-gates.md。Issue/分支/PR/实际验证/审查/用户当前SHA批准/协调者合并仍必需，执行者不合并。首个真实闭环后记录人工流程接入验收；服务端门禁始终标不可用。
