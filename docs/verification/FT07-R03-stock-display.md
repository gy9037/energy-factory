# FT07-R03 / B1 储能出售实际库存量显示（执行交review）

2026-10-19，开发-Codex（临时执行者）。模型/session登记：`GPT-6.1-Sol xhigh` / `term_0facade5-de10-4e10-928c-00c1d2e35a05`；运行时未暴露可独立核实档位。依据研究根`tasks/FT07-R03-stock-display.md`及`decisions/2026-10-19-m2-kl05-01-waiver.md`的B1。状态 **review**，待PM→独立Codex→DeepSeek→统筹验收；未自行关闭、合并、推送或放行M2。本次为执行完成通知，无需回复。

## 版本与范围

| 对象 | 固定版本／事实 |
|---|---|
| 基线 | `15d8248291b30ccdf3d0069bb586bc3ca58c514f`，该轮报告及证据未改写 |
| 产品提交 | `100f2b8a4d2542dd88984f6b0410b150b65f9590`，只改`src/formal/ui/layout_dialog.gd`，44新增／4删除 |
| 首轮测试提交 | `b03c264fb01b1d1882f13136e5fb3bc8c9cf8095`，新增定点runner／隔离驱动；既有UI回归仅更新一处摘要文案断言 |
| 测试夹具诊断／定点修正 | `45d030eb3f414cbfff9dfc240b559360347fc33c`补检查点；`4db39bd7f0224ac6adc68c520d52716d5345a75b`要求资金夹具选已购地。均无产品变化 |
| 最终运行源 | **`4db39bd7f0224ac6adc68c520d52716d5345a75b`**，git archive零overlay，89份HEAD-equal源／测试／表，651纹理缓存逐份MD5绑定；最终报告／证据提交不替换该对象 |
| 包关系 | 本轮未导出新包。旧内部包仍是source4194d26a／ZIP `2e3a9ddfddfcf531746bccba33e7c18e863e776dba3dcc295db32763bcd490f4`，**不含B1**；M2包增量及其验收待统筹安排 |

唯一产品文件的固定行号：`:569`在已发布世界／草稿变更时刷新；`:637`报价表加实际库存；`:651`只读真实设备、逐座按ID显示精确整数mE，不读虚拟草稿库存；`:667`只刷新确认框独立的“执行前实时预览（当前值）”；`:723`将本次报价／数量文本冻结为“本次报价快照”。关闭／返回／确认时一并清理显示缓存。

数量仅存在于UI文本缓存，未加入quote、qk、intent、nonce、回执或保存对象。`scope-audit.json`确认相对15d82482的全部产品路径只变此UI文件；`layout.gd`、`session.gd`、`world.gd`、`world_store.gd`、`reasons.gd`和五JSON共10份blob逐字节相同。模型qk仍只区分库存零／非零；交易仍按执行时实际库存丢弃，原流程、价格、退款、schema均未修改。

单位依统筹最后更正保持 **mE**，与设备面板`formal_main.gd:746`一致；未保留曾提出后撤回的E格式化改动，无浮点转换或舍入。

## 已验证结果

最终证据根 **E3**：`docs/verification/evidence/ft07/run-20261019T051330Z-r03-stock-r3/`。

| 必测 | 实际观察／证据 |
|---|---|
| 零库存 | 两座各显示`0 mE（当前值）`及`0 mE（本次报价快照）`，风险仍各为zero。1 mE也按精确整数显示，没有舍入成零；`stock-functional/result.json`的zero组 |
| 非零→另一非零、qk不变 | 初始1500／2500 mE；确认期间真实经营tick变为12500／13500 mE，报价表和执行前当前值同步更新，已冻结摘要及qk不变。再构造3344／5566非零边界，qk仍相同，不要求再确认；operating组及metrics |
| 非零→零及反向 | 1500→0改变qk与对应风险类，旧确认未交易、未写新回执，提示重新确认；显式打开新摘要后方可执行。0→1同样拒绝旧确认；to-zero／zero组 |
| 确认期间经营／资金变化 | 真实tick只更新独立实时段；冻结文本前缀与`_shown`完整内容不变。另构造资金归零、库存仍非零，旧qk不变但执行按最新资金拒绝COINS_SHORT并保留确认；资金增加不自动成交，再次显式确认才执行，最新库存为4444／6666；funding组 |
| 执行时丢弃 | 同一旧非零qk在实际库存3344／5566时成交，两个真实储能ID均移除、回执只记一次；金币仅增加既有60 C退款，没有把库存折成额外收入。双击确认只成交一笔；operating组 |
| 最长数字／中文版面 | 1280×720、UI100和125各核实报价表／确认框几何，再用实际渲染器生成8张PNG并逐张目视。19位`9223372036854775807`及16位`9007199254740991`完整显示，窄栏允许换行，无横向截断；快照／当前值标注和确认／返回按钮可见。`visual-review.json`及`stock-render/screens/` |
| FT07回归 | 模型205／0、Session280／0、UI469／0，包含既有风险、qk、确认、交易、故障与双击用例。UI合成不等于原生或真人操作 |

最长数字测试是**只用于显示的构造世界**，INT64_MAX未经营／未写存档，不冒称自然容量或加载存档上限；普通功能夹具使用实际Commands.build、合法存档和真实Session。跨零／资金边界用测试代码复制并发布世界，单列为构造边界；自然经营更新另由实际tick验证。

| E3完成标签 | 检查／失败 | 进程wall秒 |
|---|---:|---:|
| stock-functional | 101／0 | 3.965 |
| regression-model | 205／0 | 4.842 |
| regression-session | 280／0 | 3.880 |
| regression-ui | 469／0 | 11.114 |
| stock-render | 49／0 | 9.759 |
| **合计** | **1104／0** | 各进程串行，未并跑游戏 |

原始记录为各标签result／argv／stdout／stderr／exit及模型内部result；`summary.json`、`scope-audit.json`、`visual-review.json`和`SHA256SUMS`为复核入口。渲染截图来自SubViewport，未运行S10 native、未投递OS鼠标／键盘事件，也不称真人试玩。

三轮SHA索引分别35／37／109项，共181项逐文件重算一致；8张PNG实际尺寸均1280×720，三份wrapper均精确等于b03c264f已提交驱动。核对记录见[FT07-R03-archive-check.json](FT07-R03-archive-check.json)。

## 失败保留与隔离终态

- **E1** `docs/verification/evidence/ft07/run-20261019T050535Z-r03-stock/`，source b03c264f：资金夹具选到未购买土地，确认未打开；runner未先检查摘要为空即读quote_key，出现SCRIPT ERROR后立即停止。无完整内部result，不将前半程当通过。
- **E2** `docs/verification/evidence/ft07/run-20261019T050814Z-r03-stock-r2/`，source45d030e：95检查／1失败；新增诊断明确是`UNPURCHASED F01-E1`阻止打开确认，符合产品规则。测试夹具改为同时通过既有Commands.build的已购地检查，产品未改。
- 两轮原始失败、argv、日志及`final.pass=false`保留，没有翻绿或覆盖。各自final的固定输入、默认根／监视路径元数据和HOME canary保护字段全为true，结束门禁零游戏；E3另以新目录固定修正后测试源复验，五外层PASS、**final PASS**。

字段澄清（统筹证据查询）：各轮`summary.json`的`failure_not_rewritten`在汇总时对失败轮E1／E2置true、对全通过轮E3置false，表达“本轮有失败原记录需要保留”的适用范围；**E3的false表示本轮无失败、该声明不适用，不表示改写过失败，也不评价其它轮**。此布尔命名有歧义，不应当作“是否发生证据改写”的反向审计结果；失败状态以各轮原始结果／exit／final及SHA索引为准。本次仅补报告说明，三轮证据字节保持原样，未重跑。

全过程沿FT02固定守卫／真实App路径；每次引擎前后检查Godot／Energy／EF-P5-TEST，单游戏串行。HOME身份不替换，sandbox拒绝真实HOME访问（本轮目录及引擎只读白名单除外）、默认根显式deny-write；默认档只比较元数据，不读取内容。canary仍拒读写，输入／源码无overlay。历史未跟踪UID／source／cache／scratch保留，验证档不混入提交；原始日志尾空行保留其字节。三轮新证据单独归档，不覆盖旧双收尾材料。

## 承接与未验

本轮仅交B1源码修正与定点证据，PM／独立Codex／DeepSeek／统筹验收尚未发生。新导出包、移机运行、真人／Windows未在本轮验证。用户A1已明确豁免M2前性能门禁，P-5冷查未达事实与KL-05-01仍保留；不授权S2-c／预测优化。C2将原S10未验转FT11，三轮原始NOT PASS及offmap P3结论不改。其它M2内容及旧台账不因B1检查通过而关闭。

F1绝对根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/`。运行复核须用新验证目录绑定上述固定提交，使用E3 README／驱动入口；不得复用已有label或修改已归档输入。最终证据／报告commit见本文件git记录及本次交付回报，无PR／无远端动作。
