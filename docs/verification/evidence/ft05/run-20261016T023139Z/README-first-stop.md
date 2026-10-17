# FT-05 WIP 3dc7983 运行验证——启动保护异常停止

2026-10-16，执行者开发-Codex（临时）。登记模型/session沿FT05记录：GPT-6.1-Sol xhigh / term_0facade5-de10-4e10-928c-00c1d2e35a05；运行时未提供可独立核实字段。本轮按统筹授权验证WIP，最终提交等待设计v2复核，本轮**无commit**。

固定源码`3dc798364fef9456c7c55b8fafbb5ecc19fed844`，当前工作树HEAD`13ae7e2`仅多设计文档。`source/`从该提交选取454项真实产品/FT05 runner输入，`fixed-input.json`逐文件hash绑定，另固定同提交的FT02启动守卫。引擎共用既有锁定工具，未拷入/改动产品代码和模板。

HOME变量与用户账户身份不改；沙箱拒绝子进程读写真实HOME，例外仅本轮输入/输出和只读锁定引擎App，固定副本仅`.godot`可写；真实两个默认档根另有deny-write。`home-canary.json`证明本轮自建HOME边界标记读/写均PermissionError，原hash/mtime不变。此为**HOME访问隔离**，不能说成更换了环境变量HOME；没读取用户默认档内容。

准备及启动前互斥检查均无游戏/EF-P5-TEST。首次解析启动被`sandbox-exec`在execvp阶段拒绝，Godot尚未执行；stdout为空，stderr及exit原样保存。`launch-path-analysis.json`说明argv用了`.tools`别名，沙箱读例外则为真实App路径；别名/实际工具hash相同。已准备`drivers/wip_validate_realpath.py`仅改用真实工具路径及另名日志，**尚未执行**，按“异常即停”已在会话请求重跑许可。

实际结果：

| 项 | 结论 |
| --- | --- |
| 固定输入/工具hash | 已建立；454文件前后不变 |
| HOME边界canary | 读写均被拒，原字节/mtime不变 |
| 真实默认目录 | 仅递归元数据，前后完全一致 |
| Godot解析/类型检查 | **未进入**，环境启动保护错误，不能记作产品解析失败或通过 |
| 模型/事务/UI | **未执行**，没有断言数量、截图或运行通过结论 |
| 冷/热缓存及六场合法密集最坏耗时 | **未执行**，由启动异常停止；不是超常规运行时长，不填0ms或伪造未命中/命中成绩 |
| 收尾 | 沙箱子进程结束；after-parse进程核对为空，产品/测试源码未改 |

关键证据：`parse-argv/process/exit`、`parse-stdout/stderr`、`parse-default-before/after/comparison`、`parse-input-integrity`、`after-parse-process-gate`、`execution-summary.json`。固定source副本及drivers是重现材料；无最终包。原M1/FT05历史证据未改，不把本轮当V01–V09完成或FT05收口。
