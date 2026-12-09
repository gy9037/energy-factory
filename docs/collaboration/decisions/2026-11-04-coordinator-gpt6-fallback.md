# 统筹模型切换与 fallback

- 用户授权（2026-11-04）：使用 OpenCode 中 GPT-6 接替原统筹；如 OpenCode GPT 也限流，直接使用 Codex GPT。
- 原阻塞：统筹终端 `term_7e82498a-fb61-4058-b5dc-5020d6051a60` 的 Ollama Cloud / DeepSeek V4.1 Flash 1017 连续 monthly usage limit。01:48巡查与本次终端实读一致。
- 本次切换：在原终端模型选择器选择 `concertcalendar/gpt-6-astra`（显示 GPT-6 Astra / ConcertCalendar Cloud），保留原会话；未修改全局默认或凭据。
- 输入恢复：选择模型后有 Select variant 弹窗，前两次文字进入搜索框，不能算模型接收。实际截图确认后 Escape 关闭，再投递交接。随后出现持续上下文整理输出与 esc interrupt，未见 GPT 限流；后续接管确认以交接日志记录为准。
- 交接文件：`tasks/COORDINATOR-GPT6-RESUME-2026-11-04.txt`，要求读取最新 A3 R9g-4 FAIL、更新过期看板并实际分派已定值修正，保留未决范围/发布门禁。
- fallback触发：若 OpenCode GPT-6 实际出现限流/额度错误，停止该调用，由 Codex GPT 接替统筹；先核实原统筹停止和新统筹实际接收执行，避免双统筹分派。未触发前不宣称 Codex 已接管。
- 本次只恢复统筹；不批准上线、不降低视觉验收标准、不替代独立审查。执行者不得自验自己的实现。既有无push/PR/merge与经济/content/占地/存档边界继续。
- 接管实证（08:53）：OpenCode实际模型`concertcalendar/gpt-6-astra`已读取恢复/验收证据并实际派R9g-5及R9d5；两终端turn_started及后续读图/源码活动已核，任务本人回写in-progress。原发送者结束模型切换交接并恢复唯一产品执行职责；未另启并行统筹。回执见tasks/coordinator-session-handoff.md顶部。
