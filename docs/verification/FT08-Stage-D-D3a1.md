# FT-08 Stage D／D3a-1：功能组交付（待 review，未验收）

开发-Codex（Claude不可用期间临时接棒）；登记GPT-6.1-Sol xhigh／session `term_0facade5-de10-4e10-928c-00c1d2e35a05`，运行时档位无独立核实字段。起点 `7789a37ee03ddbdb265cc3689bc7f87f2cdec7e0`；产品基线 `5d028f5fbbbced786bfcbde5f0026e20ebd4cc79`。

前置：研究根 `research/2026-10-19-FT08-stage-d-d2-review.md` 已读取，结论通过仅限D-C02，IR-D2-01 P3非阻塞。后续引用D2默认对照仅称完整世界／执行边界＋返回摘要／实际收据＋九现金业务键，不称所有版本元数据或全部返回键一致。D2原失败和未执行audit均不回写。

本批按[只读计划](FT08-Stage-D-D3-plan.md)功能组新增 `tests/formal/ft08_d3a1_runner.gd`，六个独立job：net／opp／id／heat／tech／win。首提交 **b082a8a5** 时尚未编译／运行；此历史停点不算交付完成。后续夹具修正 **41eb7f3e**，最终运行实绩及边界见下表；失败原件保留。

- NET：参考24/18/6、切售电优先，缺N1..N4、无U、上游／配电限流与实际储能充放；独立手算整数、守恒及真实运营页。
- OPP：24/5/6为明确标注的Flow合法输入向量；另用固定JSON可达的96E产／66E请求／6E科研做真实Session反例，实际移除R后仍最多售66E，不虚构损失收入。
- ID：多C/G、两U／混合R、两不同库存S、两N1；原报告逐ID汇总与手算总量、C本机合计／G总受冷，不造边量；真实移动／升级／研究后的stale及下一经营步更新。
- HEAT：100H与100.001H、正常／热坏、手动暂停残热、非G拒修、真实修中移动／取消／热修完成后暂停；end_t遵tick-start边界。
- TECH：16节点均枚举。T1-00为合法世界必有节点，只验初始／重复拒绝，不伪造未拥有T1-00的world；其余15节点缺条件／RP差1µRP／真实购买／重复及一次global费用。T1-01不自动升级同类两台。
- WIN：真实Session.frame的0/1/59/60/61、整桶淘汰、F02启用前后本地n、暂停真零及导航不清；同pump三步用明确加大测试预算，仅作功能反例，不证明8ms性能。

全部真实世界经Commands建造、World.validate、隔离WorldStore.commit、释放种子锁和正常boot；双钟固定后通过Session命令／frame推进，不伪造job／queue／预测。复用原RecordingSession与每mount最终硬门，独立期望不调用Observations／InfoProjection生成。显式资金／科技／库存／热量seed不称自然成长。

本批产品预期零diff；如需改产品先携固定失败报统筹。不改五JSON／合同／原测试，不跑D3a-2（PUB/CASH/REC/LIFE/READ/V021）、D3b、D4，不宣布Stage D／FT-08／M2通过，不出M2包。无PR／推送／合并。完成运行后本报告按固定源分版更新，交独立验收链。

## 首轮编译／NET 与夹具修正

固定首源b082a8a5；run-20261019T153343Z-d3a1 prepare及parse PASS。NET原结果333/3 FAIL：上游／配电／充电三夹具都仅一座U1，实际接入60E，需求虽66E仍只请求60E；手算期望要求请求66E。因此配电例也未真实触及80E上限。原in.demand=[66000,84000,300000]、class_sum/class_req=[60000,0,0]足以定位；无产品缺陷结论。仅补第二座合法U1使原66E请求及原整数判据成立；OPP同类96/66/6夹具同步补该前置。不改期望数值、不改产品，新源新run；首轮FAIL/final保留，其余job尚未执行。

## 最终固定运行与结果

最终运行源 **41eb7f3e**，无overlay；[r2证据入口](evidence/ft08/run-20261019T154224Z-d3a1-r2/README.md)。各源完整SHA／runner字节及hash见 `source-bindings.json`、`fixed-input.json`／实际argv。产品相对5d028f5f **零diff**，原测试／RecordingSession未改。先prepare→parse，随后六job按NET→OPP→ID→HEAT→TECH→WIN串行，每job以先前PASS为硬前置。

| 实际job | 检查／失败 | 已完成记录 | required mounts／硬门 | 外层实际秒 |
| --- | --- | --- | --- | --- |
| parse-d3a1-01 | 编译PASS；非业务计数 | check-only | 不计业务挂载 | 见原argv／process |
| net-01 | **336/0 PASS** | 10例 | 10／PASS | 7.787 |
| opp-01 | **33/0 PASS** | 1模型向量＋1真实Session例 | 1／PASS | 4.123 |
| id-01 | **119/0 PASS** | 1混合15台世界／配置变化例 | 1／PASS | 5.591 |
| heat-01 | **121/0 PASS** | 6例 | 6／PASS | 5.958 |
| tech-01 | **744/0 PASS** | 46记录：初始节点1＋其余15×3 | 46／PASS | 13.143 |
| win-01 | **161/0 PASS** | 1边界序列＋1同pump多步 | 1／PASS | 5.309 |
| final | **PASS** | 六job及parse齐备、保护一致 | 全部65挂载健康 | 不作为性能结论 |

上述是执行者验证，非独立验收。不把编译／保护计为功能检查；不同job按各自原result分列，不以总数量宣布D-C03全量通过。实际为真实Godot主场景／Session＋SubViewport渲染、控制器入口API和校准来源命令，**本批没有原生／真人输入，也不声明新键盘导航通过**。通用基类result的runner/input说明为继承元数据；实际D3a1脚本及真实投递范围以argv／trace／本报告为准。

### 功能证据要点

- NET的0缺口参考链及缺N1..N4／无U均取真实步。上游实际96E→80E、浪费上游16E／总弃24E；配电112E上游／80E配电，售62E＋研18E；充12E／放12E两支实际执行。三修正夹具在加第二U1后实际请求66E，保持首轮原数值判据。每例有原in/out／世界／已发布DTO／页面text和独立整数守恒，原价不拿当前价回填。
- OPP的24/5/6向量售5／研6／弃13，去科研仍售5／弃19，明确不称可达World或Session发布。另固定JSON真实96E生产、两U1总接入120E／居民需求66E，实际研6E而售66E；真实独立出售R后下一步仍只售66E、收入3.30C，未发明“少卖6E／损失收入”。向量和真实Session原件分账。
- ID为15台合法世界：两G1、两C1正交共邻G[1,2]、两N1、另三网段、U1/U2、R1/R2、两S1库存1234/56789mE。手算p0=48000、放电13234、科研30000、售电31234mE／RP4200000µRP；逐U/R/S/G加回场合计。每C已分3000mH、每G总受冷3000mH／残热3000mH，ΣC.used=ΣG.cooled；两N1均显示本场176000mE能力，不重复相加。真实移动C、逐座升级G、研究冷却工艺使旧实绩stale，下一真实步恢复valid，未知／跨场选择清空。未造逐C→G边量。
- HEAT四个独立手算边界包括冷却后100000mH不加超温损耗、100001mH额外10s，以及正常耗尽／热坏。告警未自动关发电；手动暂停150H残热仍损寿。真实修中移动、取消不退款且关机、重新热修处理tick-start end_t后发布T11：status=ok、repair=null、gen_on=false、热量仍150H；非G维修拒绝。多C/G共享量由同源ID例承接，不伪称HEAT另跑同一矩阵。
- TECH对T1-00只测合法初始已知／重复拒绝；不能造缺T1-00的非法world。其余15节点各有全部实际缺条件、全前置但差1µRP、真实购买并重复三种独立boot。拒绝不改世界；真实购买精确扣RP且不扣币，一笔command/global/research_spend/uRP，重复不增事件；T1-01后两G1在下一真实经营步仍L0。节点实际页面text入证；FT06五主干自然贯通未由本seed代验。
- WIN真实frame取0/1/59/60/61，暂停后有实际零发电样本，n仍增长；T59启用F02先n0，T60/T61为1/2，老窗不复制；T61整桶区间[1,61)，页读取不清窗。另在同一Session.frame、无await的pump内记录T62/63/64三次发布及连续publication；为功能反例临时budget_us=1000000，随后恢复8000，**不证明8ms／性能／多步恢复**。

每job的 `cases.json` 保存实际世界／原step／观测／事件及页面记录；`result.json`保留逐断言，`request-trace.jsonl`与`observer-runs.json`保存请求归属。十方法原观察器复用，实际动态请求均为calibration，未声称十方法全动态覆盖；六job共76对entry/exit，逐mount配对并与JSONL一致，65/65最终硬门通过。

### 原失败、保护及归档

[首轮目录](evidence/ft08/run-20261019T153343Z-d3a1/README.md) 的NET333/3／final=false原样保留，其他五job当轮NOT RUN；r2是新源／新run。首轮 `driver-composition-01-abort.json`另记Python驱动拼接硬断言失败：尚未生成驱动／启动引擎，按实际一行旧门修正后才做预检；非游戏失败。原产品／判据未因任一失败改变；`fixture-fix.diff`只显示合法U1前置补齐。

两轮使用原FT02守卫SHA `9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330`、真实App、隔离HOME边界／verification／日志；默认档不读内容不写入，只查元数据。每次引擎前后EF-P5-TEST/Godot/Energy互斥清，默认根及watched OS元数据一致、HOME canary拒绝读写、源与只读输入未变。r2相同107源文件／651纹理MD5绑定，原argv/guard/profile/进程退出均入证，未预期stderr及watchdog均无。

`artifact-audit.json`为执行者只读产物自检：重数六组结果／65挂载／请求配对，八张PNG签名／1280×720尺寸／原SHA；旧21个run的2562索引成员及索引身份前后均一致（`prior-evidence-before/after.json`）。这不是新游戏运行或独立审查。执行者实际目视三张：OPP运营、ID-cooler、HEAT-repaired-paused；OPP流量数字在下方滚动正文，完整实际text保存在cases，不称该单图展示全部正文。余图未逐张目视，不扩大为D-C01矩阵。全部八张原图／日志／结果／驱动／清单／hash归档；source、生成inputs、纹理cache、隔离save/scratch不整体入库，可依固定源／驱动重建，不纳用户默认档。

**本批D3a-1交review；产品零diff，不自行验收。D3a-2（PUB/CASH/REC/LIFE/READ/V021）、D3b预算／内存／FT04成对成本、D4均未跑，Stage D／FT-08／M2未通过。** 查询只读、14分类全来源／完整生命周期、跨批恢复／V021等不因本批样本关闭。原生／真人／Windows仍归FT11/12；无M2包／PR／push／合并，下一步交统筹安排独立复核与后续派工。
