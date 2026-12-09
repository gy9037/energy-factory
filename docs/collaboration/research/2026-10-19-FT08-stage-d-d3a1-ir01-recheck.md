# IR-D3a1-01 定点回核

任务归档日2026-10-19，复核完成2026-10-20（北京时间）。

**结论：通过，IR-D3a1-01 可闭合；无残留、无需返修。** 两个独立例均从真实 online／valid 样本出发，仅做upgrade或research；下一经营步前，旧sample／来源版本／全部原值保留并独立变stale，下一真实frame发布新版本valid。与[原独立复核](2026-10-19-FT08-stage-d-d3a1-review.md)已接受项合并，D3a-1限定功能组的唯一P2补证缺口已消除。本审不自行关闭任务；D3a2／D3b／D4、Stage D／FT-08全量及M2不在此通过结论内。

本审未参与补证制作或执行，沿code-review技能分Standards／Spec两轴核对。**未启动游戏、引擎、parser或runner，未读取用户／默认档内容**；Python仅读取固定Git和既有归档重算。仅新增本报告和自有研究证据，未改产品／测试／旧报告／证据，无commit／PR。精确运行后端模型／session本轮无可核字段，记未知。

## 1. 固定对象

| 对象 | 已核身份 |
| --- | --- |
| 交付 | `8d6150aa9d05f2c97334fc305c38f24922a217e4`；初读HEAD一致、tracked clean |
| 报告 | `product/energy-factory-formal-f1/docs/verification/FT08-Stage-D-D3a1-IR01.md`，**8,863B／SHA256 `8605d95934cc64c9326cd625d60762d64d313b0b31290231d1653bcc5be3260b`**，等于固定Git blob |
| 最终运行源 | `8fc8645beaf04bfb309448a1e020cd53269b043e`；新runner **9,093B／SHA256 `2fba3932dba2fc9b1939874463daf3e92b2a2614207ce8c13aef369f7d453113`** |
| 首轮源 | `116b255df7de49e3655de990fd6b2594650ca241`；167/8 FAIL、final=false保留 |
| 产品基线 | `5d028f5fbbbced786bfcbde5f0026e20ebd4cc79`；产品零diff |
| 判据 | 原IR-D3a1-01的两个最小隔离子例，采用稿v0.2.1 §7.1／V08-06；不扩为全轮验证 |

证据在产品 `docs/verification/evidence/ft08/`：首轮 `run-20261019T161036Z-d3a1-ir01`，最终 `run-20261019T161400Z-d3a1-ir01-r2`。本审完整读取新137行runner及首轮→r2差异、两例完整cases、result／stdout／trace／observer／保护记录；未运行作者驱动或作者audit。

## Standards

**确定违规0；实质代码气味0；最高严重度：无。**

- 从起点253e34b3至固定交付，仅新增专用测试、报告和两轮证据；产品源码／资源／五JSON／包／项目和导出配置零diff，旧runner、观察器和旧证据无修改或删除。两轮各108份src/tests/content快照逐份对固定Git核实，**216份一致、无overlay**。
- 新runner `:39` 继承原真实validate→WorldStore.commit→释放writer→正常boot路径。`:49`在冻结双钟调用真实frame，无私有resume_hint／job／queue／观测写入；`:54,117`经原d3_step走Session.frame／自然后续帧。不是伪造观测样本或直接改版本。
- `:62–64`把online＋root/selected valid设为硬前置，未达就停，不把waiting改判成功。`:68–70`真实submit后同步取完整DTO，中间没有await／frame／UI刷新；`:79–89`保留旧样本逐键与stale检查。
- 默认目录归档before/after元数据相等，comparison明确contents_read=false；互斥前后门clear、HOME canary读写均拒绝；实际argv含sandbox、独立verification-dir及log-file。这里只核归档保护记录，不接触默认目录，不扩大成系统调用全追踪结论。

## Spec

**未闭合项0；最高严重度：无。IR-D3a1-01两项期望均通过。**

### 两个隔离子例

两例分别新mount、不同epoch，初始均T0；boot及零时间frame前后世界／双钟相同、无latest_step。其后真实在线步到T1，n=1、sample_t=0、source=online、root／selected均valid，目标命令前trace为空。第二例没有承接第一例的旧版本或旧样本。

| 已核取点 | upgrade：G1 #1 | research：C1 #2 |
| --- | --- | --- |
| 唯一命令 | `submit("upgrade",[1,0])`，ok=true | `submit("research",["T2-02"])`，ok=true；此前未购T2-02 |
| 命令前当前／样本版本 | config/rates 1/1；旧源1/1 | config/rates 1/1；旧源1/1 |
| 命令后、下一步前 | T仍1、双钟不变；当前2/1；L0→L1 | T仍1、双钟不变；当前1/2；只有目标研究新增 |
| 保留的旧实绩 | sample_t0／online／pub1／源1/1；全部values原样，出力仍24000mE | sample_t0／online／pub1／源1/1；全部values原样，C能力仍3000mH |
| 失效状态 | selected、field latest_step、root及device/page projection均stale；core valid | 同左，独立由research触发 |
| 下一真实frame | T2、sample_t1／区间[1,2)／online／pub3／源2/1；root／field／selected valid，出力31200mE | T2、sample_t1／区间[1,2)／online／pub3／源1/2；root／field／selected valid，能力3300mH |

旧selected的device_id、kind、sample_t、source、publication_id、config_version、rates_version、scope、**整个values容器**逐键相等；旧field的来源／publication／区间／phase／metrics亦不变。根发布序号为1→2→3：pub2是命令发布，仍引用pub1旧实绩；pub3才是下一步新样本，没有把根序号与历史来源混同。

本审独立重算 `24000×130/100=31200mE`、`3000×110/100=3300mH`，并比较完整命令前后世界：upgrade仅目标level、所属field_rev、288C费用与seq改变；research仅研究集合、480RP费用与seq改变。没有move／其他结构命令先制造stale，没有经营时间推进夹在同步取点之间。原step与DTO、固定JSON费用、现金变化相互吻合。

**请求与发布门：** r2两mount均required／bound／base_bound、健康且最终硬门PASS。两例各仅一对submit entry/exit，共**2对／4行trace**；case／call／root／参数完整匹配、origin=calibration、queue_id及accepted_root_id均null，next-frame后的trace原样。JSONL与observer归档逐条一致；没有第二业务命令、队列或重试混入。本轮只证明这两个submit路径，不声称十入口全动态覆盖。

### 首轮失败与端点修正

首轮result、stdout、封套均为**167/8 FAIL**，final=false；原文件及索引保留。8个失败中包含两处内部last_step恒等、两处观察器参数形状，以及research的online／root valid／root stale／core valid前置关联项；没有抹掉为新173/0。

- 首轮research原DTO确为recovery来源、n=0、root waiting；它不能关闭原“online valid后单动作失效”判据。r2补零时间真实frame和online/valid硬门，旧样本stale期望不降为waiting。
- 删掉内部last_step恒等断言合理：`src/formal/session/session.gd:594–609`在命令提交后依保存步来源清空该瞬态字段。原IR要求保留**公开DTO历史样本**；r2对其逐键检查仍在，原瞬态step前后仍照实归档。
- 参数期望改为原观察器既定有界`{type:Array,size,head}`，未改观察器或命令实参；真实upgrade/research身份检查保留。

**不确定性分账：** r2两例boot的resume_hint实际均false，零时间frame没有新增样本；这证明本次online基线成立，未复现“首轮由focus-in触发”的完整事件链。报告已把该触发归因为源码支持的推断；首轮recovery/waiting事实与触发原因分开，不妨碍本P2闭合，也不把此归因写成产品缺陷或已重现事实。

## 2. 完整性与结论范围

新两索引**56＋59＝115项全量重算通过**。另独立重算此前30个run的**3,071成员**，其索引与补证前253e固定Git一致，且包含本审上一轮保留的23个索引身份；合计**32个run／3,186成员**通过大小／SHA256／路径唯一及边界检查。旧ID119/0、新runner以外的旧测试、原D3a1报告10,230B／7afb76f0…及原runner22,361B／302e12d9…身份均未变。

r2逐断言重数**173/0**，与stdout、外封套一致，2 cases／2 mounts；compile-only PASS不计业务断言。首轮167/8与所有原final失败未改写。本轮没有新PNG或视觉覆盖主张；无需为该数据契约追加截图或启动游戏。本审归档／DTO／整数复算共**3,592检查、0失败**，不冒称新引擎运行。

自有证据：[说明](FT08-stage-d-d3a1-ir01-independent-evidence-20261019/README.md)、[复算脚本](FT08-stage-d-d3a1-ir01-independent-evidence-20261019/audit.py)、[检查结果](FT08-stage-d-d3a1-ir01-independent-evidence-20261019/audit-results.json)、[索引重算](FT08-stage-d-d3a1-ir01-independent-evidence-20261019/index-recalculation.json)、[两例与旧失败复算](FT08-stage-d-d3a1-ir01-independent-evidence-20261019/case-recalculation.json)、[端点修正diff](FT08-stage-d-d3a1-ir01-independent-evidence-20261019/test-endpoint-fix.diff)。

**交接：IR-D3a1-01定点通过，可供统筹收口D3a-1限定功能组。** 本次未重跑旧六组，沿其固定版本已接受结论承接；不关闭任务、不扩展至D3a2／D3b／D4，不放行Stage D／FT-08全量／M2。Standards 0项，最严重无；Spec 0项残留，最严重无。
