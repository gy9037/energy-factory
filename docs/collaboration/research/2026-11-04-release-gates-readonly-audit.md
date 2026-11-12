# 发布门槛只读审计：2026-11-04

结论：**可立即并行准备 Windows 新包/接收清单、字体候选预审、性能测量准备、英文映射；当前不足以签上线。** 三项 UI 返修不是唯一剩余工作。以下只审事实与可执行依赖，不是产品第一验收或终验。

审计者 `/root/release_gate_audit`；接受时间2026-11-04T21:32:26+08；实际模型gpt-6-astra，child thread `01a1a6c2-1b63-7810-80a4-d2f6fa780bb1`，从本人rollout turn_context核定，非沿用父会话身份。未参与产品/测试实现；未启动游戏、测试、GUI或远控；只写本报告和独立审计证据。无commit/push/PR/merge/发布。已读R/P规则、PROJECT、当前阶段、试点、地图、Idea与锁定规范3/7/18–21/23。P=研究根/product/energy-factory-art-p2-r2；基准HEAD f8ea99d544912b4164d75b973533e6efcae7d366，固定源9d8a3f207a517508455dbe0f59599f87ea39e5ba。本轮静态输入hash见[static-audit](2026-11-04-release-gates-readonly-evidence/static-audit.json)。

## Windows：发现本地旧摘要漏掉的真实后续交付

已只读查询现有GitHub远端，而非沿用本地10月12日手册的“P1未启动”。2026-11-04当前远端：

- `windows/acceptance-20261012` = **7ae3f80a54ed8239a3a34eb2da27c2137b3ab446**，提交时间2026-10-13T15:22:49Z，标题“交接Windows验收失败边界与24小时待验”。
- `windows/runbook-20261012` = **df8fe9600660833eabc8c60fccd0ae9a5edcf42a**，早于本轮的本地416cf9c不是远端最新。
- [Issue12](https://github.com/gy9037/energy-factory/issues/12) open，当前无comments；不能以无comments推断没执行。
- [固定验收报告](https://github.com/gy9037/energy-factory/blob/7ae3f80a54ed8239a3a34eb2da27c2137b3ab446/docs/verification/Windows-acceptance-20261012.md)已下载到[本地原文](2026-11-04-release-gates-readonly-evidence/Windows-acceptance-7ae3f80a.md)，此为旧固定P1–P4报告，不是当前Formal包验证。

原Windows执行者身份（固定报告:3–11）：Codex，任务指定gpt-6.1-sol但真实运行型号unknown；接受2026-10-13T00:19:37Z；**term_9ffa1a10-8258-44fd-b0da-4a4c2ce4eabb**，task_d2f9876b2982，dispatch ctx_23e0f436007c，run_35c5aa1c867b；工作树`D:\AI开发项目\energy-factory-win-acceptance`，证据根`D:\EF-Windows-20261012`（获准替代TEMP）。这是真实本机执行者登记，不是Mac侧runbook审查term_db917cbf。

固定报告最终范围：W1 1800秒+重开实际pass、独立验收未收到；W2数值及维修/救助有限通过，但人工巡查FAIL、后轮原进程Exit/wall未验证；W3实际只读保存FAIL、其他故障/重入部分通过、24h回访未完成；W4连续自然2h和列明互动通过，但人工巡查FAIL；跨OS/满盘/挂起/W5未做。不能继续说“Windows从未运行”，也不能说“Windows已通过”。24h种子最早回访已是10月14日，**现在日历等待已结束**，剩余是恢复原GUID/hash/现场并实际回访，不能再列“未到时间”。

[Issue13](https://github.com/gy9037/energy-factory/issues/13)本次实查仍open，更新时间2026-10-13：P3 source b50ae2e，真实只读保存失败时主档没变而backup被改写。属于旧P3固定包的已证失败；**没有证明当前Formal世界存储存在同一缺陷**。处理应先独立核原字节与当前消费者相关性，再判断独立保存任务范围，不能塞进当前UI返修或自动关闭。

接收路线：10月12日起已采用“Windows本机Agent + git证据分支”方案，原session/term可供统筹恢复。历史逐次确认要求针对**远程桌面控制**（tasks/RI-windows-concentrated-acceptance.md:33–35），不扩张为普通本机Agent只读联系的审批条件。本次未发现可直接调用该远端term的工具，也未验证它仍在线；不能称不可恢复或已接收。工具发现只有本机shell/GUI及GitHub等，无跨机器terminal-send接口。可先通过统筹现有已授权Agent传递通道核该term是否存在/是否忙、让其回写当前身份、固定包/旧GUID是否保留、后续运行是否另有未推送证据；没有安全通道时才向用户请求具体接收入口，**不用先要求远控或重新安装**。不要复用已结束dispatch发心跳。

本次GitHub插件两项读取均404，`gh api`能实际访问。部分gh调用因沙箱代理connect被拒，按工具要求沙箱外只读重试成功。无凭据输出/写入，无远端状态修改。

本次远端读取摘要、固定下载hash与原Agent身份见[windows-remote-read-summary.json](2026-11-04-release-gates-readonly-evidence/windows-remote-read-summary.json)。报告下载SHA256为`831e4813bd507bb514dc1ec362fef0593f5fafda1f7279980ddc4fde1cd4a2e6`。

## 当前Formal Windows包：可在Mac准备，不等设备连通

已核P/export_presets.cfg:1–15具`Windows Desktop`、x86_64与实际模板；`.tools/export-templates/templates/windows_release_x86_64.exe`存在109268480B，debug模板103176704B。编辑器也在P/.tools。当前r9g5d候选只有macOS，没有Windows exe；不缺模板这一基础条件。

新包必须使用新固定R9g6 SHA或明确标为旧9d诊断包，独立archive输入；不得导出可变工作树或覆盖旧候选。现有`docs/formal-art/ui_layout_export.py`只做macOS（:2–5、52）；`tests/package_windows_concentrated.py`只收P1–P4旧exe/pck，不能直接用来产生当前Formal候选。

可准备的实际执行对象：以固定源archive目录为`SOURCE`，新空输出目录为`OUTPUT`，命令形态是P/.tools/godot-macos/Godot.app/Contents/MacOS/Godot `--headless --path SOURCE --export-release "Windows Desktop" OUTPUT/EnergyFactoryFormalF1.exe`。必须先锁输入/模板hash、在隔离目录导入、记录完整argv/exit/文件清单并验证PCK与包的身份；本审计未运行。由唯一原执行者追加构建/补证，不派第二产品实现者。运行验收另交Windows本机Agent，GUID隔离、普通非提权桌面、原生输入、保存关闭重开、双平台比较及完整异常矩阵均保持；交叉导出成功不等于Windows运行通过。新包传递/回收路径目前未核实；旧报告跨OS附件通道仍blocked，git大附件禁入，不据历史共享D盘说明假定Mac可直接读取。

## 其他发布门槛与并行分工

| 门槛 | 本轮已核事实 | 不依赖三项UI返修的行动 / 真正依赖 |
|---|---|---|
| 字体400/600 | 固定Git assets/src和当前assets都无ttf/otf/ttc；r3_style.gd:208–214的bold直接返回base。11月3日决定允许本轮Regular fallback，但要求发布前合法400/600对应face与双OS复验 | **统筹已分派原设计Agent R9d6字体预审，本审计不重复研究或下载。** 可先核发行、许可证、hash/实际字重与同文样本/字号/行框；产品替换仍回唯一执行者，不能在当前返修偷偷换字形 |
| 英文S5b | 两标记CHINESE-ACCEPTED.done、UI-IMPL-R3-S5b.done实际不存在。QUEUE.json:56–60明确禁止前置英文接入；coverage-english为covered-design/pending、integrated=false | 可做英文同ID映射、长文/数值/按钮长度及设计缺项清单；产品实现等中文独立验收、统筹终验和用户中文候选确认。D7 proposal设计不是范围批准 |
| 性能 | P3-contract.md:17–19将≤3秒列候选性能目标，10月8日授权仍保留候选标记。R4固定5878a4cf实测8h13.5–14.2s未达；不能说这是新9d实测 | 现有r3_release_perf_probe.gd可测new/demo/off1/off8/off24，r8_terrain_perf_probe.gd可测F01–F06切换/帧p95/纹理内存。准备新隔离目录/固定包/负载记录即可；实际跑需与GUI测试串行、按沙箱权限执行。优化不能降低目标冒通过 |
| 性能优化范围 | UI报告§18.1撤回去掉前世界deep-copy，因FT06 normalize-paths契约；原生整段循环/稳态跨秒/进度契约/观测稀疏/后台线程等只为候选 | 可只读形成最小保持语义的方案与预计收益/等价门槛。涉及Tick、FT06、观察层/会话的变更须独立任务审查；用户“尽快上线”不授权改经济/content/存档。≤15秒只是报告建议，未见已批准替换≤3秒的决定 |
| 真人首玩 | UI报告§16.3明确47/0是脚本输入并有科研加速。A3新原生一次首击也不是首次玩家理解测试 | 可准备固定版本体验脚本、招募/记录表、自然节奏及问题判据；实际初见参与者尚未登记。已有规范提3名新人15–20分钟，需统筹查FT12当前有效要求，不用agent冒充新人 |
| 签名/公证 | 本次codesign读取当前app为adhoc、TeamIdentifier not set，universal。export_presets.cfg:32–33公证=0 | 可整理签名/公证输入清单、版本号/ID/entitlements与只读签名证据。现有Apple身份/可用证书/账户及公证权限未核，不宣称不存在；不先采购或创建密钥，正式提交/发布仍受用户边界 |
| 用户视觉/SHA | COVER125/150、地貌/G1最终视觉、新最终SHA批准仍未获得 | 可汇整小而完整的对照页/证据卡。之前批准旧SHA不带到R9g6；新SHA尚未形成时不要请求空白批准 |

字体交给原设计Agent的精确入口：R9d4=`research/2026-10-30-ui-design-pack/r9-design-a3-response.md` §4（:114–150），正文400、标题/关键数值600，真实face、tabular digits，局部行框优先；设计HTML的实际CSS使用`'PingFang SC','Microsoft YaHei',sans-serif`，这不是可分发字体资产承诺。旧候选备忘`research/2026-10-12-P5-commercial-font-options.md`给Source Han Sans/Noto Sans CJK及对应官方LICENSE路径，但当时建议Regular+Medium/Bold **不能自动等同新定值400/600**。设计须重新核具体发行/字重；旧许可摘要不充当本轮新下载文件的法律核验。原fallback保持。

性能已有的风险接受不能遗漏或扩大：`decisions/2026-10-21-m2-new-layer-perf-inconclusive-acceptance.md`明确接受Stage D新层CPU/可绘帧/堆三门为M2前INCONCLUSIVE已知风险，并禁止D4重开校准；**不是性能PASS，也不是8h补算≤3秒的目标替换或正式发布豁免**。本审计不建议未经范围核对重跑那些已接受限定的旧校准。

## 优先接续建议（统筹决定分派，审计者未擅派）

1. 继续原执行者R9g6和A3特殊矩阵；原设计Agent并行字体预审，不重叠写产品。
2. 用上面真实Windows本机term身份恢复只读联系，先收“当前现场/原证据/新包接收方式”的回执。并行准备Formal Windows archive/export与两版包身份表；本地可做的准备不等Windows设备。
3. 同一GUI轮结束后补固定包性能测量（当前已有命令/探针）。把“候选目标决策”和“超出UI的优化范围”单列供统筹，不擅改模型或门槛。
4. r9g6交付→A3锁新SHA复验→统筹终验→用户中文候选确认→S5b；字体替换可能改变布局，最终主矩阵必须在真实字体版本再验，避免将旧Regular通过移植为发布通过。

本次为审计交付，所有待运行项均未运行；不宣称已达到上线标准。
