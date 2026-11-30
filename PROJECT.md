# 能源工厂：当前状态

项目类型：code。立项日期：2026-10-07。当前阶段：D001有限双平台证据已由协调者验收与独立raw审查核过，主任务review待最终当前SHA合并门禁。正式名称待定。
来源Idea保留在外部研究工作区；仓库内自包含批准范围见[需求](docs/requirements.md)，不上传原版研究/存档。

目标：独立能源工厂布局与放置产品，Steam首发Windows/macOS。Godot已批准；[DR-002](docs/decisions/DR-002-p0-p2-continuation.md)允许P0–P2按原范围连续推进，每阶段验收/当前SHA合并门禁仍需执行，P3/P4未启动。
第一阶段：Godot双平台最小运行、单机生产循环、可靠本地保存/完整退出恢复；Win/Mac各实际5分钟运行，纯数据相同输入100次结果一致，原版代码/资源/存档分离，依赖版本与来源有记录。P0候选16–28有效工程小时，到上限未通过先报告复评，不等于模型时长或交付日历承诺。

## 当前重点

1. 用户已批准私有README种子及[DR-001人工门禁](docs/decisions/DR-001-private-manual-gates.md)；保护HTTP403，main protected=false。
2. [D001/P0任务](docs/tasks/D001.md)与[真实验证](docs/verification/D001.md)：Win11首轮305.5338504s/Exit0，修正argv后恢复64.4839254s/Exit0，raw独立审查及协调者有限验收已完成。Win11子任务由协调者Closed，主Issue #1未关闭/PR#2未合并。
3. P1 [Issue#3](https://github.com/gy9037/energy-factory/issues/3)/[验收卡](docs/tasks/P1.md)，P2 [Issue#4](https://github.com/gy9037/energy-factory/issues/4)/[验收卡](docs/tasks/P2.md)已创建准备且blocked，未认领实现/建分支；不依赖未验收P0开始实现。

## 当前边界

P0只最小生产/保存/双OS导出，P1–P4未实施。不发布、不付费、不改原版。main仍README种子9a6e9883d4b0b84c4a86b6bdb5ad708f05dfe4e6，所有当前代码在任务分支。Git已安全fetch种子，现有文档保留；Issue #1真实创建。Windows Server原研究服务器不作为Windows桌面验收机。首个PR尚未协调者合并，人工闭环接入验收也未完成。

高风险边界：Godot4.7.2及模板已锁；当前Mac/Win11有限运行证据已核，不证明全故障矩阵/所有GPU/IntelMac/发行签名。错误三连字符轮可能触及默认产品新档，具体副作用未核，不擅清理；正确恢复用复制原字节的新临时档。无新恢复PNG，协调者CUA观察独立记录。

## Critical Areas
合并即部署：否
- AGENTS.md
- PROJECT.md
- overrides.md
- .workspace.lock
- .standards/**
- versions/**
- .codex/**
- .github/**
- .gitignore
- project.godot
- export_presets.cfg
- docs/dependencies.md
- docs/requirements.md
- docs/decisions/**
- licenses/**
- COPYRIGHT.md
- src/simulation.gd
- src/main.gd
- src/save_store.gd
- src/*_model.gd
- src/*_store.gd
- src/*_session.gd
- src/formal/model/**
- src/formal/save/**
- src/formal/session/**
- src/formal/content/**
- content/**

## Critical Areas 说明

规范 v2.0 起，上方清单决定合并档位：PR 改到清单内任一路径（含重命名前路径），或拿不准是否涉及，走第二档由用户确认。格式由工作台读取，只能写路径行，说明写在本节。

- 协作规则自身：AGENTS.md、PROJECT.md、overrides.md、规范快照与锁、执行端规则。
- 引擎与构建：project.godot、导出预设、依赖与来源登记、许可文件。
- 纯数据模拟 src/simulation.gd、时间协调 src/main.gd、保存恢复 src/save_store.gd，以及后续阶段的 model／store／session 与正式版 `src/formal/` 的模型、存档、会话、内容目录；`content/` 规则与内容数据。
- 规则／存档版本：docs/requirements.md 与全部 DR。
- 其余待识别：UI、美术接入目前不登记。a8f4c2a 独立代码复验与最新 Mac 长测证据独立回核已完成各自范围；未声称完整故障矩阵通过。

## 导航

执行规则：[AGENTS.md](AGENTS.md)、[锁定规范 v2.0](.standards/v2.0/STANDARD.md)（2026-11-30 起；v1.0 快照保留追溯）。合并按规范第 5 条分档，[DR-007](docs/decisions/DR-007-升级规范v2.0取代人工门禁.md) 取代 DR-001 人工门禁；下文提到的「用户当前 SHA 批准」仅适用第二档。
批准依据及范围：[自包含需求快照](docs/requirements.md)、[人工门禁决定（已被 DR-007 取代）](docs/decisions/DR-001-private-manual-gates.md)。
实际验证入口：[D001](docs/verification/D001.md)。关键代码为src/simulation.gd、src/save_store.gd、src/main.gd；既有独立审查及raw回核范围已记录，不等于用户最终SHA批准。

人工门禁已获批准：见docs/decisions/DR-001-private-manual-gates.md。保留私有/免费与用户当前SHA批准，未启用服务端保护。Server headless仅历史补充，Win11实际标准用户GUI单独验收；原版暂缓体验不是P0门禁。P1/P2此轮仅准备，未扩到P3/P4。
