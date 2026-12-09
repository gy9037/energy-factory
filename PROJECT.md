# 能源工厂：当前状态

## 当前摘要（2026-11-12 协作快照）

独立 Godot 能源布局/放置游戏，当前为正式 F1 UI 执行↔验证阶段。第十批产品源 `a465e3821f379bdcde70cd33309fad60231fdbd9`，已批准的前一开发基线为 `a500c270`。A1/B1/C1/D2 已实现，E2 因新增排版失败停止。状态 **review / needs-fix**，第十批 SHA 未获用户批准。

第十批 suite 重跑记录 77,453 checks / 0 failures；初轮 1920-night 超时原因未知。独立静态复验已落盘 261/261，205 FAIL / 56 PARTIAL / 0 PASS；尚待统筹终验。本次整理仅核对产物、路径、哈希及计数，没有重跑产品或重新视觉审查。

用户本次授权整理资料、同步 GitHub，供其他 Agent 协作。独立分支 `handoff/2026-11-12-agent-collaboration` 提供当前代码与设计/任务/决定快照；不改变 main/发布/验收门禁。角色由用户新指定，不从旧 session 号自动续派。

下一步、未完成项和全部入口：[START-HERE](docs/collaboration/START-HERE.md)。本快照的新 SHA 与源提交不同，映射及上传范围见 [SYNC-SCOPE](docs/collaboration/SYNC-SCOPE.md)。

## 以下为历史摘要（不作为当前状态）

## 当前摘要（2026-10-10）

**非Windows有限范围完成，整体仍review。** 协调者已完成固定P4导出人工操作、raw和Windows集中包13成员hash核验；非执行者已独立回核源码、有界retry及新增证据。依据研究根`research/RI-P4-coordinator-review.md`与`research/RI-P4-independent-review.md`，产品摘要见[非Windows清单](docs/verification/non-windows-closeout.md)和[P4报告](docs/verification/P4.md)。

本次同步基于交付head `223b6a76fb5f27bfee761ac3989ad8c6f8bee1ca`，产品源码固定`5a64ad400ab0871a584fb98f7733a42f7f97a1d5`；Issue9/PR10、feature/p4-growth-experience，base为feature/p3-offline-save。P1–P4各固定阶段Windows运行、跨OS/故障/回访仍待集中；逐PR当前SHA用户批准及协调者合并门禁保留。

P3原24小时回访已实际完成并回核，不再等待；性能≤3秒候选未达继续登记。活动源码2h、暂停导出2h/恢复、熟悉规则的协调者人工导出活动操作是不同证据，不能混称一次活动导出2h或首次玩家验证。无全OS/全部故障矩阵/发行通过结论。

## 历史阶段摘要（以下截至2026-10-09，不作为当前状态）

当时P4 Issue#9/PR#10已实现交review；下面保留的“P4仅准备”“24h运行中”“审查待做”等为此前检查点，已由上方当前摘要及正式报告更新。

项目类型：code。立项日期：2026-10-07。当前阶段：P3 Issue#7实现中并交部分证据检查点，feature/p3-offline-save最新c4b8156；24小时真实回访运行中，Windows最后集中。P2本地有限审查通过但Windows待补；P4仅准备，等待P3本地审查；正式名称待定。
来源Idea保留在外部研究工作区；仓库内自包含批准范围见[需求](docs/requirements.md)，不上传原版研究/存档。

目标：独立能源工厂布局与放置产品，Steam首发Windows/macOS。Godot已批准；[DR-005](docs/decisions/DR-005-p3-p4-continuation.md)将连续授权扩至既有P4，延续DR-004串联/Windows后验顺序。前继本地验证及独立审查通过后由协调者接续实现；最终各阶段Windows验收、当前SHA用户批准及协调者合并仍必需。
第一阶段：Godot双平台最小运行、单机生产循环、可靠本地保存/完整退出恢复；Win/Mac各实际5分钟运行，纯数据相同输入100次结果一致，原版代码/资源/存档分离，依赖版本与来源有记录。P0候选16–28有效工程小时，到上限未通过先报告复评，不等于模型时长或交付日历承诺。

## 历史检查点重点

1. 用户已批准私有README种子及[DR-001人工门禁](docs/decisions/DR-001-private-manual-gates.md)；保护HTTP403，main protected=false。
2. P0用户批准head1c7a5ec、协调者合并PR#2为7e1c46badeff9d73c5ca3bcc542fa937bcecdf3d，Issue#1 Closed；本执行者fetch/API核过，人工闭环见docs/verification/P0-manual-adoption.md，不冒称服务端保护。
3. P1 Issue#3由同一OpenCode GPT执行并交review，分支feature/p1-energy-heat，P1 PR#5仍待验收/合并；[P1报告](docs/verification/P1.md)含先验/守恒/热量/保存/P0回归、Mac1804秒GUI和重开62秒证据，Windows实际运行待集中后验。P2 Issue#4已正式接受并交review，分支feature/p2-maintenance-recovery从P1 head9ccb2f5串联推进，当前head645c50f，P2本地有限审查通过。P3 Issue#7已从645c50f串联实现，PR#8 draft，当前head c4b8156；报告见docs/verification/P3.md，尚有24小时回访/完整OS矩阵/性能风险待审。P4不提前实现。

## 历史边界快照

P1/P2实现分别在保留任务分支；P2从9ccb2f5串联，PR base为feature/p1-energy-heat，见DR-004，已完成本地有限审查但Windows待补。P3从645c50f串联，PR base为feature/p2-maintenance-recovery，独立model/session/store/UI、离线cap/UTC锚/导入导出/故障屏障已实现；新版Mac30分钟回访和多项故障/GUI证据已交，24小时回访运行中，性能候选目标未达且待审，报告docs/verification/P3.md。P4只有准备文档。main仍已核P0合并7e1c46b，P1/2/3均未整体验收或合并。不发布/付费/云变更，Windows集中不被导出/Server替代。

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

人工门禁见DR-001，用户当前SHA批准后仅协调者merge。P1整体等待Windows；P2本地有限审查通过但等待Windows/合并；P3当前交部分review，24小时回访和性能/OS矩阵风险保持可见。P3本地审查通过前不接P4实现；后续入口：[P3任务](docs/tasks/P3.md)、[P3报告](docs/verification/P3.md)、[P3先验契约](docs/P3-contract.md)、[P4任务](docs/tasks/P4.md)。
