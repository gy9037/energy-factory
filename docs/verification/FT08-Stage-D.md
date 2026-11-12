# FT-08 Stage D／D1：G1与D-C01基线（交review；Stage D未通过）

执行者：开发-Codex（临时）；登记模型 GPT-6.1-Sol xhigh，session term_0facade5-de10-4e10-928c-00c1d2e35a05（运行时档位无独立核实字段）。

依据：[Stage C限定范围终验](../../../../decisions/2026-10-19-ft08-stage-c-acceptance.md)。Stage C限定范围已由统筹关闭；旧报告／FAIL／原图保持历史版本。本轮仅获准D1，不自验收，不宣布Stage D／FT-08／M2通过，不出M2包。

## 1. 起点与固定对象

起始源：**728c2556f2b960c46e34cbbcdefd5d8e0dc7815b**，开始时tracked clean。新增产品／测试后必须固定新full SHA，再由git archive构建无overlay运行源；源变更后的旧运行不回写、不混作同一版本。

本轮硬预检已核对下列身份；失败则停止依赖步骤，留证后重新预检：

| 对象 | 固定字节／SHA256 |
| --- | --- |
| G1收窄稿 | 9564B／c9fc106ef445a7ce76609a6877d09636594520731a4167f0cbf82125adac139a |
| G1定点复核 | 6791B／caa70fc45839717a7c6b31135f7f8f401e5f7bfe144360b53087637707bc4b9c |
| 合同v0.2.1 | 80940B／eea2199b8b96ada6496c3d7eb53e1934199ba7e88d791d686f11b5316fb88084 |
| Stage C PM／D-C01判据 | 19220B／a12044d3f0e7eb535b3c3ddf430de53f0e7e2c5e606a098fe52f51b8bda9c71d |
| 固定economy-time.json | 03ad6824d352888b435e4a66906abf70455a7b155e2db1c8bd340e933a156ee5 |

路径分别位于研究根research下的2026-10-19-FT08-v08-05-scope-correction.md、v08-05-correction-review.md、structure-outline-v0.2.1.md、stage-c-pm-acceptance.md。本产品五JSON保持Catalog.FILE_SHA的原内容，不改schema／价格／经营与保存规则。

## 2. D1–D4证据计划

| 批次 | 目标／证据 | 本次权限／状态 |
| --- | --- | --- |
| **D1** | G1显示＋18边界实际发布／页面；同T主题／不推进经营／历史收入守护；最小候选/已发布T故障与恢复对照；D-C01 12档四页真实正文、长金额、多原因、六卡／16节点／密集列表、滚动／必需动作／返回焦点；逐案text、source_t、geometry、截图、原结果与hash | **本次执行中**；先解析／静态，再按固定源运行 |
| **D2** | D-C02：零→正库存重确认、相关／无关结构、等级／维修qk分支、S2/S3代表、真实queued成功成交、关闭不重退；固定ID／nonce／qk／其它设备／现金／receipt | **未运行，待后续派工**；保留QC-Q0合法拒绝，不伪造_sale |
| **D3** | D-C03其余：网络／科研／逐座遥测反例、60/61／恢复、零tick现金与发布／故障／retry、查询只读；A/B/C及FT-04新增层成本、8ms同域／512KiB／16MiB／64MiB等测量；G1按D1固定证据承接 | **本次不跑全量**；A1旧P-5豁免不覆盖新层成本 |
| **D4** | 固定最终源的影响映射、受影响整合／回归、缺口／失败索引、交PM／Codex／DeepSeek／统筹；FT-06／FT-10／M2范围另按任务顺序 | **未启动**；不以D1局部PASS替代Stage D终验 |

既有native／真人／Windows／OS失焦仍归FT-11/12获准通道。旧input-c3 469/1、matrix5016/1、QC364/1等原字节保留，不再把已分版裁定的历史失败登记成新产品缺陷。

## 3. D1实施与验证口径

G1从已有ObservationView的current_config.world_t／world_t取已发布T，使用固定JSON编译的phase／价格／sun_factor。UI将同一T的市场快照一起替换；最近实绩继续带原[t_begin,t_end)／source／phase／历史价，收入沿原累计，不重算。公开Session／DTO接口不新增第二套键；若仅需为展示保留sun_factor，只在既有固定phase表保留源字符串，不改变任何经济计算。

边界B为180／360／540／720／1080／1440；每个B−1/B/B＋1共18取点。合法时间定位夹具先World.validate＋真实存盘／boot，再由实际Session经营步产生18次发布；不把直接设UI值当真实步，不要求从T=0完整挂机。独立Python期望直接读固定JSON，用整数半开时段与Decimal；不用产品显示函数作oracle。至少留午夜前后及1280/UI150图。

D-C01按1280×720／1920×1080 × UI100／125／150 × day／night，共12档。等待真实页面刷新与正文条件完成，记录完整实际text与来源T；每个关键控件记录viewport／scroll clip／geometry、滚动及焦点前后，附截图。非黑／bounds不替代正文，英文初始键名、空正文或必需动作不可达则FAIL；不得手写text消错。合法长金额／多原因与密集列表夹具单列来源，不外推为自然成长／D-C02测试。

所有运行沿现有固定FT02启动守卫、真实App路径、隔离verification／scratch／日志、HOME读写边界／canary及默认根元数据保护。每次启动前后互斥查EF-P5-TEST／Godot／Energy；不读默认档、不写默认目录、不用原生输入。原始失败保留，新源新run，汇总不能弱化判据。

## 4. D1交付实绩（执行者验证；未自行验收）

**本批D1交review。Stage D未通过，FT-08／M2未通过。** 不启动D2/D3，不出包。执行模型／session见首行；本轮持续为Claude不可用期间开发-Codex临时接棒。无PR／推送／合并。

最终固定运行源：**924ea85920314869d66bf21f5026dc3254aee37f**。产品显示实现在dd74d3fd，语法修正在721de4d5；b41a994c／06802652／543d1134／924ea859均仅修D1测试。721de4d5之后产品未改。最终run：[run-20261019T142019Z-d1-r6](evidence/ft08/run-20261019T142019Z-d1-r6/README.md)，无overlay；105个src/tests/content源文件逐字节等于固定SHA，651份纹理cache以源MD5匹配，未复制脚本cache。

| 实际执行 | 原始结果／边界 |
| --- | --- |
| Python oracle语法、git diff --check | PASS；非游戏运行 |
| parse-d1-01 | PASS，check-only；不计作运行判据 |
| g1-01 | **373/0 PASS**，实际10余秒；6个边界×B−1/B/B+1=18个真实经营步发布／页面；7个mount观察健康 |
| content-01 | **28,839/0 PASS**，实际126.538秒；12档×四页丰富正文＋区域/研究受限正文=72例；72个mount观察健康 |
| final-integrity | PASS：互斥现场净、HOME canary、默认档及watched OS元数据相同、固定源与只读输入未变 |
| 原始产物自检 | PASS：独立复算373/0与28,839/0、18点、72例；455张PNG尺寸／原图SHA／ImageIO实际解码取样；79个mount绑定真实Session且health=true。此为执行者自检，不是独立审查 |

G1与正文不相加为整轮游戏检查数。运行是实际Godot渲染＋SubViewport合成按键/滚轮，**不是原生输入或真人测试**。各目录的时间段为批次标签，实际启动UTC以*-process.json为准。

### 4.1 产品diff与固定hash

相对728c2556仅3个产品文件，**+37/−4行**：

- src/formal/model/econ.gd：在既有6行编译phase元数据保留原JSON sun_factor字符串；经营算术不变。
- src/formal/ui/information_text.gd：已发布T的当前/下一phase、三类固定价、两日照系数与剩余经营秒；历史实绩及历史固定价明确另标。每次刷新只做固定行数格式化，不推断未来产出。
- src/formal/ui/information_shell.gd：运营页新增FixedMarket Label，和现有正文用同一次observation_view刷新。未显示新候选T为已发布数据。

新增tests/formal/ft08_d1_oracle.py及ft08_d1_runner.gd。完整diff与文件字节/hash绑定：[source-bindings.json](evidence/ft08/run-20261019T142019Z-d1-r6/source-bindings.json)、[product-test.diff](evidence/ft08/run-20261019T142019Z-d1-r6/product-test.diff)。

| 文件 | 字节 | SHA256 |
| --- | ---: | --- |
| econ.gd | 12011 | 51ce8d76a30ac806c0c038c18bfa0e9b95b6aa9e4767338fb909f27878617f01 |
| information_text.gd | 13557 | e14746fe8403af3a7e2aab759a06baaf3d6a9d13ab7db787f4b26cc563c0c9fd |
| information_shell.gd | 26501 | dd97aa191430551c5c42ef70162f3e5ee6b9365eb519cb9b2a4988b224822874 |
| ft08_d1_oracle.py | 3053 | 8f45a5bba7653a101994df1c111c3747d822c2d16fcafeafb89dd6352b59c365 |
| ft08_d1_runner.gd | 22158 | 8658300a2e18918512f49524b0a45f5da2b871105dc259e0351fdaf43ac8a681 |

[unchanged-rules.json](evidence/ft08/run-20261019T142019Z-d1-r6/unchanged-rules.json)实证content／Session与Observations／world／Commands／Tick／OperatingStep／save／启动配置相对起点无diff；未改五JSON、schema、价格、经营或保存规则。没有为显示新增第二套公共DTO。

### 4.2 G1实际边界／发布语义

[boundary-18.json](evidence/ft08/run-20261019T142019Z-d1-r6/g1-01/boundary-18.json)逐点保留独立期望、步前世界、实际已发布T、checkpoint／pending／candidate T、原ObservationView、页面真实text／geometry、截图SHA。期望直接读固定JSON（整数经营时钟＋Decimal），不读产品显示函数。合法定位夹具先World.validate及真实commit/boot，随后实际_online_tick产生发布；不是只设UI文本，也不声称从T=0完整挂机。

| 边界T | 新phase | B−1/B/B+1的剩余秒 |
| ---: | --- | --- |
| 180 | 上午 | 1 / 180 / 179 |
| 360 | 正午 | 1 / 180 / 179 |
| 540 | 下午 | 1 / 180 / 179 |
| 720 | 晚高峰 | 1 / 360 / 359 |
| 1080（跨0点） | 夜间 | 1 / 360 / 359 |
| 1440（次日06点） | 早高峰 | 1 / 180 / 179 |

边界T的最近实绩仍来自[T−1,T)，保留原phase／三类历史价与收入，不按新价重算。当前市场与历史在同页明确区分。例：T1080市场已为夜间，而[1079,1080)历史仍为晚高峰；[午夜页面](evidence/ft08/run-20261019T142019Z-d1-r6/g1-01/screens/boundary-1080-0.png)。

[market-guards.json](evidence/ft08/run-20261019T142019Z-d1-r6/g1-01/market-guards.json)：同已发布T179切昼夜主题并等真实1.1秒，市场／历史／世界不变。正常寿命耗尽触发真实保存路径，再注入write失败（未改SAVE_EVERY），HALTED时pending T180、发布T179，页面仍早高峰／剩余1秒；候选未冒充已发布。清故障后走真实控制器retry及恢复，可信T182显示上午／剩余178秒；恢复summary为[180,182)实际2秒、source=recovery、complete且committed_t=182，online n=0。再真实在线一步至183，n=1、source=online。此为G1最小发布守护，**不是D-C03完整故障/恢复矩阵**。

### 4.3 D-C01正文、几何、滚动与焦点

[content-matrix.json](evidence/ft08/run-20261019T142019Z-d1-r6/content-01/content-matrix.json)与[actual-combination-check.json](evidence/ft08/run-20261019T142019Z-d1-r6/actual-combination-check.json)逐例验证实际viewport／UI percent／theme与标签一致、source_t=180；等待自然刷新完成后才取样，没有手动调用_refresh／_process或覆写正文。每例有全部控件实际text、位置尺寸、scroll clip、连续分段滚动、动作前后、返回地图焦点和世界不变对照。

丰富正文夹具：全科技闭包、六场合法启用、F01两次合法扩建、66台设备；金币/RP取World.MONEY_ABS=2^62，显示4611686018427.387904 C/RP，各场暂停防溢出，然后真实179→180一步生成实绩。此为经World.validate的最大合法显示夹具，**不声称自然经营所得**。受限夹具为未解锁场/前置、零金币/RP；两类夹具均由实际save/boot载入。

- 四页中文正文齐全，运营无priority/paused/auto_maint初始英文键残留；含长金额、当前/历史、六区域卡、16科技节点、66台稳定ID分页（64＋2）。
- 区域同时可见缺科技＋缺金币；研究同时可见缺前置T5-00＋缺9000 RP。原因采用各页既有中文，不以单一理由冒充多原因。
- 实际滚轮到正文底部，分段间隔不超过viewport；控件横向不溢出。六个发电机动作逐个记可见/禁用状态，启用动作实际Tab获得焦点且在clip内；不点击世界修改动作凑覆盖。
- 实际Tab/Enter执行F06进入、最新明细、已研究节点查阅、设备第二页及末尾ID选择；Esc/来源入口后连续Tab回地图。每例world逐值保持，观察器逐mount/请求硬门不弱化。

本次正文436图＋G1 19图＝455图。[artifact-audit.json](evidence/ft08/run-20261019T142019Z-d1-r6/artifact-audit.json)为原结果计数/绑定与全部PNG自检；[visual-samples.json](evidence/ft08/run-20261019T142019Z-d1-r6/visual-samples.json)列最终run已目视7张，仅作抽样，未冒称455图全部人工目审。长金额可换行、完整可滚动阅读；自然滚动时上/下局部裁剪不当作横向溢出。遵统筹收口后未再扩展目视或游戏运行。

## 5. 本轮失败保留与修正分账

以下各run的原结果／stderr／argv／final保留，**旧final仍false**；汇总不能将其改绿。表内r编号表示尝试顺序，不按预留目录时间标签排序。

| 尝试／固定源／目录后缀 | 原结果 | 定位与最小修正 |
| --- | --- | --- |
| r1 dd74d3fd / 140504Z-d1 | parse FAIL，未进运行 | D1 seed(t)与基类void seed()冲突；b41a994c改名display_world及调用。不是最终已确认的“内建函数冲突”；此前口头推断已纠正 |
| r2 b41a994c / 141000Z-d1-r2 | parse FAIL，未进运行 | information_text历史标识末尾多一个]；721de4d5仅修语法 |
| r3 721de4d5 / 141700Z-d1-r3 | parse PASS；G1脚本中止，无完整判据计数 | price_mC为DTO规范String，测试拿int比较；06802652统一精确字符串类型，数值/收入判据不改 |
| r4 06802652 / 142300Z-d1-r4 | G1 364/1 FAIL，18点/19图仍保留 | 误期望恢复2秒进入online窗口。按合同§6.3，543d1134改为n=0并加强恢复区间/秒数/来源及下一真实在线n=1；产品不动 |
| r5 543d1134 / 143000Z-d1-r5 | G1 373/0；content 28,839/389 FAIL | 376个基类导航事件缺nav_case＋1最终health硬门失败；另12个研究页误套区域“科技未解锁”措辞。924ea859仅设置nav_case，按实际页断言缺前置与缺RP；请求硬门不变，产品不动 |
| r6 924ea859 / 142019Z-d1-r6 | parse PASS；G1 373/0；content 28,839/0；final PASS | 新固定源/新run，无overlay，不覆盖前五轮 |

各目录均位于docs/verification/evidence/ft08/run-20261019T...；完整映射与各final原值见[attempts-summary.json](evidence/ft08/run-20261019T142019Z-d1-r6/attempts-summary.json)。r1首次final在执行沙箱内无法读ps，随后按既有保护路径提权完成只读核对（final仍FAIL），没有绕过互斥启动。归档自检另保留两次工具中止：缺Pillow；ImageIO审计函数width被本地变量遮蔽。保留旧脚本与abort JSON，最终只修审计工具，不重跑游戏/不改原结果。

旧FT-08证据[prior-evidence-after.json](evidence/ft08/run-20261019T142019Z-d1-r6/prior-evidence-after.json)：初始索引1059项前后SHA/字节一致；另对Stage C补图64项做末次索引核对，全匹配（未冒称这64项也有本轮初始before）。旧content失败和r3/r4/r5均纳入新增索引，不覆盖。六个新run索引统计：run-20261019T140504Z-d1：32项／index SHA256 46d8b62d10f7e53d99770ae581eaad66302266e90a0c87773bf751ab8fa767ed；run-20261019T141000Z-d1-r2：32项／index SHA256 299d61037f748db2670c3c3505e9cf90d4864a5d413f4bb894456611a2acb8c7；run-20261019T141700Z-d1-r3：46项／index SHA256 a591a0ae5635ef562b9925459c137586b007d7e4115af6bff86d8ab387ac0c23；run-20261019T142300Z-d1-r4：74项／index SHA256 0eff32e2bba3c4f049afa07a0f3b6afdba9e0c574ee74b8a338ef52ff168aa78；run-20261019T143000Z-d1-r5：534项／index SHA256 78381ff37512ab459e4d909759c66ed97c7f703583e1d502c32991faa1af86e7；run-20261019T142019Z-d1-r6：547项／index SHA256 73250c8ff074e3d63045f09693ab33f0596b604746b700c3570f5174177def9f。

## 6. 交接／未验项

D1报告/源/测试/证据交统筹安排PM与独立验收；执行者未自行验收关闭。产品修改限定3文件，未改Session/MapInput/FieldView业务、观察核心、五JSON/schema/经营规则/价格，没有M2包。

**未跑D-C02与D-C03全量，Stage D未通过。** D2单售变体/真实queued成交；D3网络科研逐座遥测反例、60/61及跨批恢复/零tick现金发布故障、性能内存/FT04新增层成本与8ms同域；D4最终整合/回归/验收报告均待后续派工。G1最小候选/retry证据不关闭完整生命周期或十入口动态覆盖。原生/真人/Windows/OS失焦、popup native/fallback仍按Stage C采用边界归FT-11/12。455图与12档局部PASS不替代以上未验项，也不外推FT-08/M2已通过。
