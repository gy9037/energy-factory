# 协作分工调整：OpenCode 统筹、Codex 产品经理、Claude 执行

日期：2026-10-10。状态：用户决定，生效。
来源：用户在 OpenCode 统筹会话（Orca 终端 term_e86724c4-63ae-42c3-be4b-ca6cf556e40c）的明确指令，要点：由 OpenCode 承担统筹者角色；Codex 承担产品经理，负责确认需求、设计方案、拆分任务；Claude 负责执行；统筹者确保持续进行与完成，并在 Codex 验收通过后再验收一遍。

## 决定

1. **统筹者：OpenCode 统筹会话**。职责：任务与需求的持续性和完成度；分派与交接核实；证据核对；在 Codex 验收通过后进行第二遍（终）验收；重要决定记录并与用户沟通。
2. **产品经理：Codex 会话**（原协调者，Orca 终端 term_933de7f9-3bdc-4e1e-acd8-9b429088b416）。职责：需求确认、方案设计、任务拆分；承担交付的第一道验收（产品/需求符合性）。
3. **执行者：Claude**（新执行会话）。职责：实现、测试、证据产出与交接。
4. **双重验收**：Claude 交付 → Codex（PM）验收 → OpenCode 统筹复核终验。合并门禁不变：用户逐 PR 当前 SHA 批准后，由统筹者执行合并。
5. 原 OpenCode GPT 执行者（concertcalendar/gpt-6-astra，session ses_efd7184daffeec2JZM1t79wzqj）停用保留，不再分派新工作；其历史交付的取证与结论不因本次调整失效。

## 不变的部分

- 锁定 V1.0 规范（.standards/v1.0）不修改；本次为研究根与产品根的本地角色落实，属用户指令范围。
- 证据纪律：未执行不记完成；raw/哈希/日志配对；验收与独立审查分开记录；不冒充第三方盲审。
- 产品门禁：Issue→分支→PR→验证→验收→用户批准→合并；Windows 集中验收、跨 OS、各 PR 当前 SHA 批准与合并仍未完成。
- 原版研究与部署边界、费用/权限/发布未授权事项全部不变。

## 落实清单（2026-10-10 起）

- [x] Orca Run `run_9c3d5ebbb40f` 建立并绑定统筹会话。
- [x] 研究根 `onboarding/current-stage.md`、本决策记录；根 `AGENTS.md` 角色行更新。
- [x] 产品根 `AGENTS.md` 角色行与 `docs/decisions/DR-007-team-role-restructure.md`。
- [x] `tasks/RI-windows-concentrated-acceptance.md` 建立；Claude 已分派（补推 7efb25a 文档 + Windows 验收就绪核查）。
- [x] Codex PM 职责简报已发送。
- 后续：Windows 集中验收执行与双重验收；逐 PR 批准与合并。

## 历史说明

原安排（2026-10-04 起）：Codex 为协调者，OpenCode GPT 为主要执行者。该安排自此为历史；其已完成任务的证据与验收结论保持有效，未验证项保持不变。
