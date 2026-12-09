# P5 v2 包产品复验：两处显示返修

日期：2026-10-14（Asia/Shanghai）。角色：Codex 产品经理，第一道产品验收。

**结论：通过本轮两处定点返修的产品复验。** 固定源 `7d7278b`、固定包及归档 T2 证据满足上一轮 PM §4 的完成标准；未发现需再返修的本轮问题。可交统筹安排独立 Codex 测试会话。此结论不等于完整 E1、Windows、人工体验或发行通过，不自行关闭任务、合并或派工。旧 `9b67fd8` 包的两处返修结论保留其历史版本边界，由本报告对新版本给出复验结果。

本次只读源码、包、驱动、原始 JSON、日志、截图，新增此研究报告；未启动游戏、重跑游戏驱动、修改产品/证据/包/规格、commit 或写入旧解包目录。需求与验收建议由本 PM 参与，复验者与 Claude 实现者不同，**本轮不冒充后续独立测试会话**。执行者身份标签 Claude 来自统筹交接；其实际 provider/model/session 未在本次交付入口明确给出，本 PM 运行时型号/session 工具亦未暴露，均记未知，不补造标识。

## 1. 接收、固定对象与依据

已复读研究根 README、阶段卡、协作试点、Wayfinder 地图/唯一 Idea，以及产品 AGENTS、PROJECT、锁定规范 §19–21/23。部分入口仍是 10-10/11 历史摘要；本次职责与验收链以用户最新明确派工为准：PM 产品复验 → 统筹另派独立测试；不将旧入口的“协调者/统筹终验”措辞当本轮授权。

判据来源：`research/2026-10-14-P5-package-pm-check.md` §4/§5，以及本次统筹 v2 派工。两处返修仍为显示层，不扩成机制调整。

以下相对路径统一前缀为 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/`。

| 对象 | 本轮核实 |
| --- | --- |
| 源提交 | `7d7278b148ee584c75526183936f1e6daa8fb58c`，父提交 `d5adf9913c18bae8afb421f12f84d89e94f7dcc1`。 |
| 证据交付 | 本地 `feature/p5-visual-demo` HEAD 与本地 origin 跟踪引用均为 `d116856115a7df01fac3f09f895fdb738ac3e0bb`。未重新联网 fetch，不把本地引用一致扩大为本轮直接查询远端。 |
| ZIP | `product/energy-factory/builds/macos/EnergyFactoryP5-7d7278b.zip`；实测 65,586,435B；SHA256 `8c29ab44e8ed522e3b3fca4ba836f21810d3492adb56ac2742e33057854cf732`。 |
| 解包 | 同 builds/macos 根 `p5-fixed-7d7278b/`；8 个实际文件与 ZIP、`build/package-manifest.txt` 逐项大小/hash 一致，读取 ZIP 到成员末尾通过 CRC。 |
| 可执行文件 | `Energy Factory P4.app/Contents/MacOS/Energy Factory P4`；SHA256 `d5edca04e5bd4cc07c0e2f3c65851805602b936d2d426be35f665fbc8002d4dd`。 |
| PCK | `Energy Factory P4.app/Contents/Resources/Energy Factory P4.pck`；398,912B；SHA256 `82f620a548f024f2ccb7dd848d1cc155159b6b4806bbd20a751dfe16d89d0a5b`。 |
| 新证据根 V | `product/energy-factory-p5/docs/verification/evidence/r2v2/run-20261013T1938Z/`。实际读取 LOCK、HANDOFF、RUN-LOG、RUN-TABLE、build 对照、各 run.json、驱动、原始输出及图片。 |
| 核心原始证据 O | V 下 `R2V2-A6A7/t2_a6a7_v2_run1/out/`：`r2v2_traces.json`、`r2v2_a6a7_result.json`、实数102张 PNG 等。下文 O 均指此目录。 |

## 2. 独立核验与改动边界

**已验证：** `git show 7d7278b` 与 `git diff 9b67fd8 7d7278b` 排除文档后，只有 `src/p5_main.gd`，14 增/5 删。已亲读完整 diff 与相关继承/显示路径：

- `src/p5_main.gd:789`：进度赋值移到 refresh 的签名早返回之前，每次刷新直接读取当前 settlement 的 processed/steps；没有改每泵步数、上限、时钟、结果或保存次数。
- `src/p5_main.gd:681`：先记本帧是否在结算，父类 process 后若 job 已结束，立即 `_sync_footer()`；未结束则清普通结算提示。由既有 `_sync_footer()`（1026 行）保留保存故障原因/技术详情优先级。
- 既有 `_sync_result()`（827 行）仍要求 job 已清、非 halted、无其它对话框才开结果卡；未改 p3/p4 的 model/session/store、simulation、规则、schema、地图、资产、project.godot 或导出预设。

**包/运行绑定核验：** V 索引实际 65,679B、556 条，独立逐文件重算 0 不一致、无未索引文件（索引自身除外）。14 份 run.json 的 403 个 out_files 大小/hash 全部匹配。逐 run 核 inputs.sha256 与当前实际 PCK/二进制/引擎/13 个驱动；静态字符串附加输入亦匹配。14 份 argv 均指向新包并带独立 `--verification-dir=`，不是误用旧包。

独立读取新旧 PCK 目录与全部载荷：两包均 147 项、名称一致、存储 MD5 全部匹配；138 项内容 SHA 相同。9 项不同为 `p5_main.gdc`、6 个导出 .scn、2 个缓存，模型/存储/资产载荷均在相同项内。场景/缓存的导出不确定性/顺序解释依据 V/build 对照，源码文件未变已独立核实；不宣称 PCK 只有一个字节项不同，也不以此声称已反编译证明包与源码逐句相同。

默认档边界：导出前后及 14 次运行前后共 28 份默认目录元数据，与导出前基线 39 行逐字节一致。本 PM 未读取默认档内容。**元数据一致不能证明引擎全程未访问或内容字节未变**，E0 历史结论仍按上轮报告 §3 与 addendum 的收窄口径保留。

## 3. 两处返修逐项结论

### 返修1：进度文本/bar 随真实 job 刷新——通过

独立解析 O/`r2v2_traces.json` 全部 **46 段、4,006 个采样**，重算而非直接采用 trace_summaries.bad_count：

- 46 段初始样本均为 processed=0、bar=0，文字与 job.steps 对应；结算中每个采样的文字/bar/最大值与 job 一致，0≤processed≤steps，steps 不变，processed 单调不减。
- 16 段 steps≥3600 的轨迹都有多个非零批次。共 3 次相邻重复，来自三档 live_1h 开启 process 后第一帧尚无 pump；符合“单调不减”，不能当倒退或必须逐帧严格增加。
- 全部结算中采样结果卡关闭、进度文字/bar 可见、revision 未提前提交。40 段成功后 revision 增加并按规则显示/免提示；6 段失败后 halted、revision 不变、结果卡不显示。重算摘要与归档摘要一致，0 反例。

| 轨迹 | 初值→最后结算样本→完成 | 批次/提交 |
| --- | --- | --- |
| launch_9h | 0/28800 → 28752/28800 → job 清除、结果实际处理 28800 秒 | 421 个不同非零批次；revision 2→3。 |
| s100_live_1h | 0/3600 → 3538/3600 → 完成 | 50 个不同非零批次；revision 39→40。 |
| s125_live_1h | 0/3600 → 3566/3600 → 完成 | 49 个不同非零批次；revision 80→81。 |
| s150_live_1h | 0/3600 → 3553/3600 → 完成 | 50 个不同非零批次；revision 121→122。 |
| s150_live_fail | 0/3600 → 3575/3600 → 提交失败 | 50 个不同非零批次；revision 123 保持、卡片等待。 |

完成时 job 清除、进度控件隐藏并切到结果卡；隐藏控件保留上一数值可接受，不新增“必须绘制 100% 后才能切卡”的要求。结果实际处理量由既有 report 给出。

### 返修2：最后一泵/结果阶段页脚同步——通过

独立核 O/`r2v2_a6a7_result.json.live` **10 个 live 用例**（启动 9h＋三档各成功/失败/重试）：

- 最后结算状态及期间 distinct notice 为空；成功结果首个结束采样与下一采样共 20 组普通 notice 均为空，没有过期“正在结算/暂不可用/revision”。这是驱动记录的节点状态与图片证据，不冒称 OS 真人逐帧录制。
- 成功的页脚时间由原始 anchor 按 Asia/Shanghai 独立换算，与 label 一致；版本仅在保存 tooltip，内部 session.message/log 中的 `revision` 保留可接受。可见紧凑保存条与页脚 label/tooltip 一致。
- 三档写入失败均保持 halted、结果卡等待、未提交的 revision；“尚未保存 · 经营已暂停”、重试按钮、原因与技术详情保留。普通 notice 为空并不抹去错误：告警条/保存状态与 tooltip 承担该信息，目视 150% 首帧/下一帧确认告警仍在。
- 三档取消测试注入后由 Viewport 合成点击“重试保存”，产品自身 process 完成后才出待处理结果，成功时间/tooltip 正确；6 组成功/重试关闭后普通 notice 仍空，队列清空。
- 150% 例：写失败 revision 123 保持，重试点击成功提交 124，短结算最终提交 125；首个结果/下一采样均显示“已保存 · 04:00:39”，内部 message 为“已保存 revision 125”，普通 notice 为空。

再次独立核 50 组卡片 wanted/open、无文字裁切/出窗口/盖固定条；43 组关闭前/中/后世界、存档/revision/event 等记录一致。精确不变限驱动停 process 的操作段；启动 9h 卡片下仍正常在线推进，不能要求整个活跃运行段字节不变。

**HANDOFF补充点保留裁定：** 内部日志/tooltip 的版本号与失败信息分区展示可接受；三个 live_retry 的 job 为 0 秒、首帧即完成，缺 last_busy PNG 的 `E1SHOT err=-1` 是采集边界，不是假称截图成功，不要求凭空补一张。它们有第0样本及首个结束/下一采样；非零长结算进度由其它 16 段覆盖。旧包提示的真实停留时长仍未知，本轮无需重放正在复测的旧包来补量化。

## 4. 影响范围守护与证据分层

14 次归档运行：**1 次导出模板二进制无输入、13 次包 PCK＋编辑器＋外部驱动 T2**；13 次 exit 0，theme runner exit 1 保留。不是本 PM 重跑，也不是 14 次真人操作。

| 相关运行 | 亲读实际日志/结果 |
| --- | --- |
| 新 R2V2-A6A7 | 579 PASS/0 FAIL；含原矩阵与新增两处返修检查。 |
| 原 R2B-A6A7 新包守护 | 341/0。 |
| E1-08 v3 | 82/0；写/校验/替换失败、重试仍失败、恢复与版本/中文错误保留。 |
| E1-CMP / CMPD / CMPP | 176/0、73/0、64/0；紧凑保存/故障、弹框、长路径等守护保留。 |
| E1-00 / E1-01 | 模板无输入定时退出 exit0；布局 runner failures0。 |
| E1-02 / 05 / 06 | 33/0、14/0、53/0。 |
| UI / D1 / theme | 38/0、44/0；theme 30/1，仅已知 D5 `override_not_persisted`。 |

并非只读 PASS：独立比较 E1-08 的 write/verify/replace 三组原始 record，失败态与再次失败相同，屏障前后相同，第二次点击在结算中不新增命令；恢复/结算 revision 分别 8→9→10、10→11→12、12→13→14。原始 UI 失败原因/技术详情保留，成功 label 与文件 anchor/revision 配对一致。实际 E1-08 最终 save 的 payload checksum 通过、revision15，文件 SHA 与 final.disk 记录一致；另核 R2V2 最终/矩阵两份 save checksum，通过、revision5/125。不能据此声称所有中间档均已归档并重新解码。

D5 已亲读测试条件：`FileAccess.get_file_as_string("res://src/p5_main.gd")` 后检查源码字符串；导出包只有 gdc，不能沿此方法证明“不持久化主题”。保留为此包该断言未通过/源码检查方法限制，不列新显示缺陷，更不洗成全0。没有修改测试或扩展其通过范围。

实际目视 **11 图**（未目视全部102图）：O 下

- `r2v2_a6_s100_cap8_busy_p0.png`；`r2v2_a6_s125_live_1h_first_done.png`；
- `r2v2_a6_s150_live_1h_busy_p0.png`、`r2v2_a6_s150_cap8_busy_half.png`、`r2v2_a6_s150_live_1h_last_busy.png`、`r2v2_a6_s150_live_1h_first_done.png`；
- `r2v2_a6_s150_live_fail_first_done.png`、`r2v2_a6_s150_live_fail_next.png`、`r2v2_a6_s150_live_retry_first_done.png`、`r2v2_a6_s150_live_retry_next.png`；
- `r2v2_a6_launch_9h_next.png`。

进度空/半/近满与记录对应；150% 卡片正文、风险、知道了及固定保存条可读，无本轮新裁切；失败告警优先，重试结果无旧提示。页顶需滚动及其它此前紧凑布局限制不由此关闭。

## 5. 旧对象保护、未验与交接

旧 ZIP 本轮只读重算：

- `EnergyFactoryP5-9b67fd8.zip`：65,586,309B，SHA256 `5d50783827a2a6f47e897b5d74a65e5dd337454e32b80e2ce08bbd6c777886b5`；8 个成员、同名旧解包文件与 r2pkg manifest 一致。
- `EnergyFactoryP5-f54e9fd.zip`：65,582,586B，SHA256 `2ec4d1afb7433b393729910d967b93eba837a6cde1d59145f604b3b0fa4c1db5`；8 个成员、同名旧解包文件与 pfix manifest 一致。
- r2pkg/r2/r2b/pfix 索引570/289/543/356条重算0不一致、无未索引文件（各索引自身除外）；e1 旧两 run 的索引625/361条重算0不一致。`git diff d5adf99 d116856 -- docs/verification/evidence/{e1,pfix,r2,r2b,r2pkg}` 为空，冻结区未由新提交覆盖。没有在这些目录解压、执行、写文件或切换正在使用的旧包。

交付前再次重算三份 ZIP 与五份索引文件的8个摘要，与本轮检查前一致。产品 git status 仍仅有原先 `.tools` 与两个 probe `.gd.uid` 未跟踪项，本 PM 未处理这些无关内容。

**未验证/保留：** T2 使用测试时钟/fixture，真实输入为 Viewport 合成，部分操作停 process/manual pump；导入依旧不是 OS 文件列表自动选择。自然离线/睡眠/真人首点击、O1/O2/O3/C1、M-01～M-05、Windows/跨 OS、E2/V6 新玩家，以及发行签名/公证仍沿此前待验状态。本轮未另造加载拒绝→结果阶段场景；源码故障路径未变，E1-05/08 守护保留，不能扩大为所有系统故障验证。Mac debug/ad-hoc 包可用于研究测试，不是已通过发行检查的包。

**下一步：** 统筹接独立 Codex 测试链，在新源/新包/新证据上复核这两处与 E1-08/CMP 影响范围；不重复整轮 P1–P4。DeepSeek 对旧9b67fd8的二轮结果继续保留其固定对象，不能自动当新包实测。独立测试/人工设备项完成前，本 PM 不关闭任务或宣布整阶段完成。

产品结果：两处显示返修通过有限范围产品复验。协作结果：固定版本交接、原始轨迹重算、目视补查、旧对象只读保护和产品/独立测试链分开记录完成；入口历史摘要滞后如实披露，未擅改事实源。整体仍处执行↔验证，不迁移阶段。

本报告绝对路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-14-P5-v2-package-pm-recheck.md`。本次为产品复验交付，无新增 Issue/PR/commit/merge，无需用户另作需求确认。
