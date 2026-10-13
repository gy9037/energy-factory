# 手册准备与核验记录

2026-10-12，Codex PM。依据统筹本轮Issue#12交接指令，在指定worktree/分支`windows/runbook-20261012`、base`7e1c46badeff9d73c5ca3bcc542fa937bcecdf3d`仅新增本目录。没有产品代码/包修改、安装、Windows连接/运行或main合并；执行模型/session未由本轮工具提供，unknown。

已实际完成：

- 新五份入口文档及交互Process命令；包manifest/source快照、五份固定包原指南、原SHA256SUMS及P2 Mac夹具检查点提炼。无需研究根文件即可执行主要步骤；引用的源路径仅作来源，不作Windows运行依赖。
- Mac本地重算原Windows-concentrated.zip（138,327,757B）的外层SHA256=8eeb5e9489eb13029588851accc572aacbab05951be2da4cb2155ff42b687036；13成员0不一致；SHA256SUMS原字节/hash与13行无重复完整覆盖均匹配；五指南字节一致。
- P2 Mac两份源envelope实际重算payload UTF8 checksum均通过，提炼ticks/coins/RP/revision/aid等对照，不当Windows结果。
- 五份入口的本地链接、Markdown围栏、JSON解析、分支/base与git改动范围检查通过；15个交付文件（本记录加入前）共67,514B、22个本地链接，无凭据标记。首次范围检查因Git中文路径转义误报，改用porcelain -z后15路径均在本目录，不改文件掩盖误报。
- 人工复核W1/P2夹具与P3/P4无fixture、P3/P4毫秒锚及P4继承日志、默认档/默认日志保护、Process真实起止与Stopwatch观测上界的区别、schema隔离和Mac两道验收范围。

未验证/限制：本机无pwsh，PowerShell定义未做Windows语法/运行验证，执行者须先核定义并跑W1冒烟。Windows agent/工具/登录/附件通道及当前现场仍未知；旧预检不代替本次检查。P3自动向量不可从固定包跑、满盘需安全可抛弃卷、挂起需用户批准、跨OS需统筹确定传输。P5-F没有交接固定包，保持blocked。

Issue#12的存在与要求以统筹本轮交接为依据；尝试gh读取遇api.github.com连接失败，GitHub connector返回404，不能据此断言Issue不存在，也未成功读取实际Issue正文。远端push与commit以本轮最终实际结果汇报，不在准备记录预填成功。统筹收到后复核手册一致性及执行边界，PM不自称独立审查本人命令。

## 2026-10-13 独立验收F1/F2定点修订

依据独立验收报告（统筹本轮转交，研究根文件名`2026-10-12-runbook-acceptance-report.md`）：

- F1：W2保存`$efP2First`/`$efP2Reopen`，显式Complete/Read并封存首轮后再启动重开；首轮失败或尚在运行时不继续。
- F2：git add改为实际W1 case目录派生的明确文件数组；锁文件路径从经Assert-EFCase核的实际P3 case推导。可执行代码无尖括号路径；目录命名说明保留。
- 修改仅本目录的02、04、interactive-process及本记录；固定包、原五份参考指南、manifest/source快照、产品代码均未修改。中文提交后由统筹推送，本PM不push/merge或自行宣布独立复验通过。
- 本机未找到pwsh，仍只静态检查函数对象归属、先后顺序、路径/守卫、本地链接/JSON及git diff --check；42项文档静态检查通过。初次占位符扫描把目录命名图误计为可执行代码，随后限定PowerShell围栏重查通过；命名图保留。没有Windows运行或PowerShell运行通过结论。后续按新commit交独立验收者定点回核，实际命令运行仍在Windows预检/W1验证。
