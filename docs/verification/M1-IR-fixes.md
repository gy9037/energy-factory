# M1 独立复核两项 P2 定点修补

2026-10-15，执行状态 **review，待统筹安排未参与实现者定点复验**。本报告只交付 [独立复核](../../../../research/2026-10-15-M1-independent-review.md) 的 M1-IR-01、M1-IR-02，并处理该报告附带的 M1-IR-03 Mac 验证入口遗漏风险；不自行验收 M1。

执行者：开发-Codex（临时），延续 Claude 限额后的意外切换。模型/session 沿交接登记为 `GPT-6.1-Sol xhigh` / `term_0facade5-de10-4e10-928c-00c1d2e35a05`；运行时未提供可独立核实的模型/档位字段，不能把登记当运行时证明。本轮未使用子代理，不兼任 PM 或独立验收。

## 固定对象与范围

- 基线：产品 `c29ac5de02c8f340b60e65f8be584680a71d1f71`、交付记录 `bb10fcd3294f9b5547b77855d8e79ebbe8afb20e`。
- 修补产品源：**`6a6f80cae25718f98b62129d63d291f6197421d8`**，分支 `feature/formal-f1-foundation`。提交信息注明“接棒自 Claude 未提交工作后续”。
- 新包：`builds/formal-f1/6a6f80cae25718f98b62129d63d291f6197421d8/macos/EnergyFactoryFormalF1-M1.zip`，**69,798,910B**；SHA256 **`8e5eb8768e7edb046035f8d35a71069be91aa36563d739b8d66da605eb7cb459`**。PCK SHA256 `5289fa6b1696f2322f9f4e55cbe3cd58e81dc7422c63584e04c4b31886c72e19`，完整清单见本轮 `package/manifest.json`。
- 证据绝对根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/evidence/m1/run-20261015T093548Z/`。
- **已验证**：相对基线，`src/formal/model/`、`src/formal/save/`、`content/`、`assets/formal/`、`project.godot`、`export_presets.cfg` 无修改。没有重做自然 600 秒、120RP/E1 或整轮754项；demo、B03/B04、设备出售及完整FT05/08不在本次实现范围。

## 两项实现与判据对应

**M1-IR-01：同一已发布经营秒的最小实绩。** Session 在发布世界时才暴露 `last_step`，保存失败继续显示上一份世界和上一份实绩；重试成功才一起更新。命令改变优先级/设备后清空旧快照，下一经营秒更新，避免新状态套旧流量。[发布点](../../src/formal/session/session.gd:217)、[在线推进](../../src/formal/session/session.gd:457)。

顶栏显示经营日/时分/时段，本场显示发电、售电、科研、弃电、币/RP速率、储能存量和充放电；选择N1–N4显示单座额定容量、**本场该网段合计**有效容量、实际输入/通过，以及配电分配、缺段或限流原因。[界面绑定](../../src/formal/formal_main.gd:447)、[网段详情](../../src/formal/formal_main.gd:603)、[只读格式化与原因](../../src/formal/ui/operating_feedback.gd:19)。流量直接读取已发布Tick返回值；没有重算经济、也没有虚构每一座并联设备的分流。

**M1-IR-02：已保存、无需领取的完整离线结果。** Session 仅在补算任务最后一批提交成功后收集报告；直到本次恢复回到ONLINE才把所有完整job作为一次通知交界面，避免同一恢复末尾1秒job覆盖长job。持久化 `last_report` 仍按FT02保持最后一个job，格式、时间锚和金额均未改。[提交后收集](../../src/formal/session/session.gd:245)、[完整恢复通知](../../src/formal/session/session.gd:342)。

有效补算≥60秒自动显示“已计入存档”结果卡，显示有效/截断/破产丢弃时长、精确金币/RP净变、维修完成、热坏、救助、破产；确认按钮“知道了”只关闭。未确认长卡可继续合入紧随的短恢复；<60秒不自动弹出，可点“离线结果…”查看。汇总金额只在显示层做十进制字符串相加，防止多job净变合计溢出int64。[通知消费](../../src/formal/formal_main.gd:115)、[完整字段](../../src/formal/ui/operating_feedback.gd:112)、[确认窗口](../../src/formal/ui/recovery_results.gd:1)。本结果记录为当前会话呈现，不承诺跨崩溃永久历史账本。

**M1-IR-03：Mac验证默认保护。** `m1_package.py:22` 在Darwin默认套用两默认目录的子进程deny-write沙箱，并逐次记录递归元数据对比；不再依赖记住`--protect-defaults`。FT02原路径/日志守卫和每次启动前的EF-P5-TEST/游戏互斥检查继续执行。只说明本Mac验证路径，原U17首次comparison=false继续保留，不追认关闭。

## 定点证据

所有启动有 `*-process-gate.json`、argv/actual-argv、PID/exit、stdout/stderr、两个默认目录前后元数据及比较。实窗证据指同版Godot编辑器引擎加载固定PCK、OpenGL真实渲染；测试通过脚本/信号/夹具控制，不冒称原生鼠标或App系统关窗。

| 层次 | 实际结果与证据 |
| --- | --- |
| 修前反例 | `protected-attemptred-feedback`：初版20项、13失败，复现实绩/结果卡缺失；后续修补初绿20/0，保留全部结果，不把它当最终71项覆盖。 |
| 源码定点 | `protected-attemptmatrix1-feedback` 70/0；`protected-attemptsource-feedback-window` 70/0、9张渲染PNG。此时尚未新增确认键盘焦点断言。 |
| **固定新PCK** | `protected-attemptfixed-feedback-pack` **71/0、exit0**，9张PNG；含新增“知道了”获得键盘焦点检查。 |
| 实绩矩阵 | 售电24E/s→科研优先售电18/科研6E/s；对应0.9C/s、0.6RP/s。四网段缺任一段均显示缺段、售电/科研0、弃电24。合法容量夹具96E源/80E瓶颈，区分单座80与并联N1总160，指向N2/N3上游限制。 |
| 提交与结果保留 | 检查点写失败不泄露候选实绩；重试与世界同tick。61秒已付维修显示维修1次/+67.2C；下一1秒保留62秒/维修1。强制同一恢复61+1两个job：持久化最后报告1秒，界面仍62秒/+68.4C/维修1。最终报告提交失败不弹未提交卡，重试只呈现一次；59秒不弹、手动可查。 |
| 热坏与显示边界 | 合法热坏夹具显示热坏1；150%结果框/确认按钮在1280×720内。完整报告字段含分数截断、负净变、救助和破产；多job金额超过单int64的纯显示汇总通过。后两项为格式化夹具，不声称已实现FT05救助/破产经营。 |
| 受影响回归 | `protected-attemptaffected-session` **176/0、exit0**；只跑已有FT04会话回归，未重复整轮模型、UI及自然流程。`ft03_gates.py`静态门禁27文件/2预设/0问题。 |
| 新包普通入口 | `protected-normal-startup` 模板普通入口headless启动exit0，验证根产生正式代档。外部脚本运行于编辑器+固定PCK，与该普通入口测试分别记录。 |
| **真实长离线** | `protected-real-seed` PID73217正常关闭；**115.656真实秒后**PID76238加载相同验证档。`protected-real-long` **8/0、exit0**：有效115秒，金币净变+132C，维修完成1，卡自动显示，所有规定事件字段可见；无需领取，确认不改世界。 |
| **真实短离线** | 上个进程正常退出**15.790真实秒后**PID76643重开同档；`protected-real-short` **8/0、exit0**：本次17个有效秒/+20.4C，自动卡为false，点“离线结果…”可见。17秒与15.790秒进程间隔不同，含上次锚余数和启动耗时；没有重置/伪造时钟。 |

长短两个进程均未注入wall/mono时钟、未改变速度；seed明确为合法付费维修夹具，不能当作自然解锁进度证明。三个PID、墙钟起止、完整世界/报告及可见文本见各`result.json`；两张真实重开截图分别为`protected-real-long/screens/long.png`、`protected-real-short/screens/short.png`（后者是点击后的手动窗口，弹出前false见JSON）。

**已目视范围：**源码实窗的科研分配、容量瓶颈、维修长卡、短尾合并、缺输电段、150%热坏卡；新固定PCK的科研分配、150%热坏卡及上述两个真实重开结果。已看清文字和确认按钮，无此次所测结果卡出屏；不因9张PNG存在就称全部新包截图/所有设备/倍率都目视通过。

**收尾已验证：**12次受保护引擎子进程的默认树元数据逐次相同；每次启动前互斥通过。`final-integrity.json`确认产品源/ZIP/App各文件未变、最终无游戏实例。新PCK458成员逐个MD5/SHA256核验，五JSON匹配，198美术资源齐全，无tests/docs/旧产品代码混入；7项为App文件数，ZIP另带标准辅助`.command`，不说整个ZIP只有7项。旧ZIP仍为`f575c994971d20022d048929f1fd38ebcc869dc1e222c975d8d80fc46ddbf3e7`。静态门禁、未修改经济/存档/资源证明、实际进程间隔和旧包哈希见`targeted-audit.json`。

**工具记录：**第一次导出命令手工填错完整SHA，git在启动引擎/生成ZIP前拒绝bad object；随后读取`git rev-parse HEAD`并按正确SHA导出，未形成错误版本包。初版RED驱动只留结果及驱动hash，未逐版留源码；最终71项驱动及真实离线驱动固定于实现提交。本次补充`real-*`输出目录创建属于验证工具修正，不改固定包产品输入。源码/包结果、原false及失败历史均保留。

归档证据 [README](evidence/m1/run-20261015T093548Z/README.md)、[SHA256SUMS](evidence/m1/run-20261015T093548Z/SHA256SUMS)：**171项**（含集合清单、不含索引自身），索引SHA256 **`832fc7b1cbaa659e4a10a42c9a6641952b0edcb15e22825f06ea4bec50eb0b22`**。矩阵临时scratch不纳入交付索引，运行结果、截图及真实重开代档已归档。

## 复跑与保留

```sh
python3 -B docs/verification/m1_package.py NEW_RUN feedback-pack --source=6a6f80cae25718f98b62129d63d291f6197421d8
python3 -B docs/verification/m1_package.py NEW_RUN real-seed --source=6a6f80cae25718f98b62129d63d291f6197421d8
# seed正常退出后实际等待至少61秒（期间无用户游戏），再运行real-long；之后数秒内运行real-short。
python3 -B docs/verification/m1_package.py NEW_RUN real-long --source=6a6f80cae25718f98b62129d63d291f6197421d8
python3 -B docs/verification/m1_package.py NEW_RUN real-short --source=6a6f80cae25718f98b62129d63d291f6197421d8
```

`NEW_RUN`应为全新`run-<UTC时间>`，勿覆盖旧run；所有模式先查互斥，有实例则拒绝启动。真实离线的seed明确为新建合法“普通耗尽+已付45C维修”夹具，跨PID使用真实wall/mono时钟，不是自然开局路线。引擎模板不接受外部脚本，因此定点矩阵使用同版编辑器引擎加载固定PCK。

既有4ms性能候选、U17初次副作用、原生输入、Windows/平台睡眠等沿独立报告保留。本轮没有把这些待验证项关闭，也没有扩大非作者美术目视范围。无PR、push、合并、发布或新远端；研究根任务状态由统筹更新。
