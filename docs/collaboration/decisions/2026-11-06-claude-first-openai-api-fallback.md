# 执行通道：Claude 优先，OpenAI API 后备

用户决定：2026-11-06 在巡查会话 01a1ac1e-34fb-74e1-8f3c-b13c32f05b51 明确要求实际执行切换为 Claude 优先，Claude 限量后使用其已接入的 OpenAI API，以减少当前 GPT 额度消耗；并说明已取消 R9g-3 Executor (Codex fallback) 的权限申请。

这是执行通道与顺序授权，不是产品验收、发布批准或对取消命令的重新批准。唯一统筹仍 thread 01a1a640-708b-7523-b70d-ee432f591134，Orca reactor-idle「核验统筹状态并接管任务」。巡查不接管统筹、产品实现或验收，不唤醒旧 term_7e82498a。

## 已核事实

- 原执行者 session 01a1a071-9775-7920-99bb-616047351bf3，call_e306385e978341408f5d31f0e2ca856d 的真实返回为 2026-11-06T00:42:02.722Z `aborted by user after 2862.5s`，随后 turn_aborted；不再报告为“无匹配返回”。申请为 R9g13 `run_job.py --name baseline-import-r1 ... --kind import --claim-window`，不能因更换工具自动重试此已取消请求。
- 本轮完整 `ps -axo pid,ppid,etime,comm` exit0、未截断，无 Godot/Energy Factory；GUI 最新本人释放为原 A3 07:42:30，之后未见新领取。仍应在每次接续前重新核查。
- 产品 HEAD `95fbad8f8618e8faf484a84250953a2674208abe`，指定 src/tests/content/assets/project.godot tracked/cached 空 diff。R9g13 实验准备位于 research/2026-10-30-ui-design-pack/performance-equivalence-r9g13/，需单独保存其未提交文件，不可仅凭产品空 diff 当全部交接完毕。
- Claude Code `/opt/homebrew/bin/claude` 2.1.318；`claude auth status` exit0，loggedIn=true、authMethod=api_key、apiProvider=firstParty、apiKeySource=ANTHROPIC_API_KEY。只记录认证类型，不记录密钥。未做模型请求，未验证剩余额度/订阅模式。
- Codex CLI `/opt/homebrew/bin/codex` 0.166.0；当前 shell 可读取 OPENAI_API_KEY（只检查存在），OPENAI_BASE_URL 未设。已有 config 默认模型 gpt-6-astra，未配置额外 provider。未执行 API 生成请求，密钥有效性、模型权限与余额未验证；不得将 Key 存在等同可用。

## 唯一统筹接续要求

1. 实读本决定和原 R9g13 检查点，核原请求取消、无遗留子进程，保存 HEAD、定点 diff、实验目录清单/hash、剩余事项与原失败。记录旧执行者停止、新执行者接受；同一时间一个写入者。
2. 优先使用现有 Claude Code 终端入口承接既有执行任务；先完成只读接管/记录实际 model/session/接受回执。明确 Claude 当前认证来自 API Key，核实际可用额度，不能声称已使用订阅额度。不要重开已停止的 GPT 执行者进行长任务。
3. Claude 发生可确认的额度/限流阻塞时，先写交接并停止该批，再以终端 Codex CLI 的显式 OpenAI API 认证接续同一任务；不得悄然回落 ChatGPT 登录、不得把一般测试失败或权限拒绝当额度不足。API 凭据沿现有安全通道，禁止写入任务/日志/命令参数；不覆盖当前统筹全局登录。
4. API 后备先做最小可用性核验并记录实际模型/认证来源/调用结果；按有界批次运行，避免无变化轮询调用模型。没有成功回执，不写“已经切换完成”。
5. 取消的引擎申请不通过 Claude/API 绕过；先静态接管，下一次引擎执行仍走明确的现有授权与实际权限申请。GUI串行、默认存档保护、原失败/证据保留、隔离候选边界、独立审查不变。
6. 原 A3 和原设计已有静态任务，不重复派工；只有实际参与实现的人更换，不把其当独立验收者。32FAIL、新C2差异、旧538FAIL、所有发布门槛和21:02–21:30及后续延迟全部保留。

状态：用户路线已授权；环境只读核查完成；实际执行权交接/Claude 接受/API 后备验证待唯一统筹执行。巡查未启动第二实现者、未修改产品、未运行测试、无commit/PR/push/merge/发布。

参考：[官方 Codex 认证说明](https://learn.chatgpt.com/docs/auth?surface=cli)。已安装 CLI 的实际能力以本机 `codex exec --help` 为准。

## 实际接收回写

> 2026-11-06T08:56:35.994100+08:00 执行通道交接已实收：Claude `claude-opus-5-5` / session `64ed1b8d-c66b-4804-a7b7-ff4781ab0ffe` 于2026-11-06T08:55:51.396906+08:00返回 accepted=true，11次Read实际结果已核；认证API Key/firstParty，一次调用成功不等于余额或订阅已核。原GPT请求08:42:02.722已用户取消，旧执行者停止。WIP7445件完整封存。只读批已结束，没有后台实现或引擎运行；新任唯一执行者为Claude，下一批按原任务处理隔离比较器F01，原A3/设计不重派。证据 research/2026-11-06-claude-executor-handoff/coordinator-acceptance-verification.json。全部失败/发布门槛/延迟保留。
