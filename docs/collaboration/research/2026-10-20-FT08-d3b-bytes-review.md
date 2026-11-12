# FT08-D3B-BYTES｜Codex PM 只读首验

2026-10-20（Asia/Shanghai）。**结论：接受限定 PARTIAL；本任务新增 P1/P2/P3＝0/0/1。** 固定版本的原始运行、规范字节、数量及 F-dense 结构证据可承接；没有发现新增产品 FAIL 或所测字节／数量超限。新增非阻塞 **P3-D3BBYTES-01**：v3 虽修正旧顶层入口，其顶层 `fixed` 仍保留 0R 的父源、分支、归档 SHA 和 overlay 身份，与本轮相对路径 `source-manifest.json` 指向的源不一致。

接受 PARTIAL 不等于完整字节输入域、CPU／frame／heap、D3b 全量或 D4 通过，不关闭任务。建议先完成后续独立复核，再由统筹处理终验；在复用执行包前安排一个**小型文档收口**，修正新版源身份及补清收口未做项，不需要为这个 P3 重跑四个 worker。未发现必须先补运行才能承接本批限定结果的 P1/P2。

## 身份、范围与方法

- 首验者：本次独立 Codex PM 会话 `01a159f4-94e6-74d0-8e56-4be809d8235a`；精确后端型号／档位未独立核实。
- **未参与执行、未启动引擎、未自我验收、不代替统筹终验。** 未参与 bytes-counts 实施；本报告不是重新运行或第三方盲审。
- 开始 UTC **15:37:57**／北京时间 **23:37:57**；45 分钟截止 UTC **16:22:57**。只读 Git、源码、归档和日志，用自写 Python 标准库片段重数 JSON、保精度重编码、计算 SHA256、在内存核 tar 与 Git blob；**没有导入或运行仓库 analyzer、parser、runner、driver、guard、oracle 或打包脚本**，没有编译、Godot／游戏／fs_usage、sudo/root、子代理或派工。
- 唯一新增文件为本报告。不改产品、测试、交付物、旧证据、判据、任务状态或分支；无 commit／PR／push／merge。只做本首验，完成后停止，不接全量／D4。
- 已恢复研究根 README、当前阶段、唯一 Idea、协作试点补充、需求地图、FT-08 任务及会话政策，阅读产品 AGENTS／PROJECT、锁定规范第 3、7、19、20、21、23 节及相关验证规则。旧入口中的历史分工不覆盖本轮明确授权。

定位约定：`R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；`P=R/product/energy-factory-formal-f1`；`E=P/docs/verification/evidence/ft08/run-20261020T150825Z-d3bbytes`；`E0R=P/docs/verification/evidence/ft08/run-20261020T132550Z-d3b0r`；`E0=P/docs/verification/evidence/ft08/run-20261020T121053Z-d3b0`。`runner`、`launch`、`norm` 分别为 `P/tests/formal/ft08_d3bbytes_runner.gd`、`ft08_d3bbytes_launch.py`、`ft08_d3bbytes_normalizer.gd`；“交付报告”是 `P/docs/verification/FT08-Stage-D-D3b-bytes-counts.md`。

行号绑定下列固定 HEAD；JSON 用文件及键／数组条件定位。“已验证”指本次只读复核，运行事实均来自执行者归档；静态上界、适用范围和建议另标“推断”，未覆盖域保持“待验证”。

**输入位置纠正，已验证：** 指定接手卡 `R/tasks/coordinator-handoff-20261020-1655.md` 仍只有 59 行，SHA `161e5e010f01570ee63f4488719d5a50322673ec52f8494a4c7db505a0d60b6e`，只到 19:0x 补记。23:32 交付补记实际在 `R/tasks/coordinator-session-handoff.md:365`，首验派工在 `:366`。已读取实际位置及 0R 统筹终验、指定三份旧复核；不补造接手卡内容，不改旧记录，不将此既有入口失配另计本任务缺陷。

## 固定身份与指纹

以下已独立核验，全部匹配本轮指定值。

| 对象 | 实际值／SHA256 |
| --- | --- |
| 分支／HEAD | `test/ft08-d3b-bytes-counts`／`39682ad4fd3de096d45b167db9b67f98caf7fbe8` |
| 实现／证据提交 | `609f8ccf2bf51a93c6550ba1149cb5065f77d451` |
| 父交付 | `788631cd0db13b0bac74838778ea8226bfb6ce6b` |
| 产品锚 | `e6bfa1bbeb31353561231d1ea056ce1b10a9876f` |
| 交付报告，16,742 B | `fa96f5e64aabaf9bb3bfc3101736f62550e9107c191a0c0ca3dc47753254255c` |
| 交接，5,894 B | `7da4af07f9dce9cedec9b0b331ba690efebdffa5e8ffdfadff5650fed50631de` |
| D3b 计划，31,489 B | `3796c547d82e1c4fe414c783d181d08920123f9ff95837292d2c5f6881175c02` |
| E/execution-package-v3.json | `bc5895540b4f3a517ea53bcc376084d4088d86828cdbc4af79024341b5e58b8d` |
| E/SHA256SUMS | `82142d57e584717f54d09af114e55828576a5509532d517ca1965535408ed570` |
| E/analysis.json | `2a2061102388767c38381d44c88580edf3d939d041a81734ae27f06a11561469` |
| E/source-manifest.json | `cf2bb06e73f86542072bef5e1fa577d9bb0306c934af93a385787cb499a61ff4` |
| E/source-fixed.tar.gz | `ae7d00884a72937831f83e69adb2332bc06be95e1586078f279260bcface0478` |

## P1／P2／P3 明细

| 项目 | 本次裁定 |
| --- | --- |
| 新增 P1 | **0**。未发现本交付证明的重大产品破坏、越权或数据损坏。 |
| 新增 P2 | **0**。没有已证字节／数量超限，也没有需要否定本次限定 PARTIAL 的新阻塞；完整未测域不伪装通过。 |
| P3-D3BBYTES-01 | **1，非阻塞，开放。** v3 顶层固定源身份残留 0R，详 G；不影响已经匹配的实际 argv／manifest／archive／结果，但影响按包核源和复用。 |
| 继承 0R 的 0/3/1 | 历史交付／终验口径保持，不并入本任务新增计数。P2-02/03/04、frame FAIL 仍开放；旧 P3 的“顶层旧 driver”具体问题在 v3 已修正，是否正式关闭由后续复核及统筹决定，本报告不改旧状态。 |

执行者报告的“新增 0/0/0”可解释为其未发现新增产品 FAIL／超限；本 PM 比执行者多识别上述一个执行包 P3。不能把本任务的 P2=0 解读为旧三个预算缺口清零，READ 的 IR-READ-01/P2 也不在此计数内。

## A．交付边界

**已验证。** 使用 `git --no-optional-locks diff --name-status` 核完整树，非仅产品白名单：

| 差分 | A 新增 | M／D／R | 分布 |
| --- | ---: | ---: | --- |
| 产品锚 → HEAD | **1,371** | **0** | docs 1,349；tests 22 |
| 0R HEAD → HEAD | **695** | **0** | docs 689；tests 6 |

因此锚上既有产品、五 JSON、公共 DTO、保存、旧 tests／driver／旧证据零 diff；本轮新增只在 tests/docs/evidence。提交链为 `788631cd → 609f8ccf → 39682ad4`，tracked status 为空。未清理既有 untracked source/cache。

独立读取各引用及最近 reflog，均未在 bytes 执行开始 22:50:16 之后移动：

| 分支 | 当前提交 | 最后移动（北京时间，10 月 20 日） |
| --- | --- | --- |
| feature/formal-f1-foundation | `e6bfa1bb…` | 10:42:40 |
| test/ft08-d3b-0-calibration | `f4392d2d…` | 20:27:40 |
| test/ft08-d3b-0r-calibration | `788631cd…` | 21:57:35 |
| test/ft08-v021-01-r1 | `210ccc5e571720b351d8a741adc7e7ce41c06449` | 16:54:37 |
| docs/ft08-read-r9-a1 | `b91191160070b54961b0e4fd7237c36eaee83a27` | 11:21:41 |
| READ B1／B2／B3 | `5cd44bdd…`／`1ea48be0…`／`991ac7bf…` | 12:24:49／13:16:33／14:21:44 |
| READ B3R1／B3R2 | `ec024949…`／`bd72be26…` | 14:39:38／15:04:32 |

V021 原分支亦保持 `26000546397cef4fe3c93da745c4a7d768bb5b65`。未将当前分支未包含的旧分支专属证据当成删除；本轮没有重验全部 READ／V021 索引。

**已验证运行源。** 内存读取父提交的 `src/formal`、`content`、`assets`、`project.godot`、`formal_main.tscn`、`tests/formal` 选择集合，**1,550 originals** 的路径／SHA 与 manifest 完全一致；加 4 个 GDScript overlay 为 **1,554**。source archive 每成员及现场 source 的对应文件全部匹配，4 overlay 与交付 tests 相同。纹理 archive **1,394 成员／697 组**的资产 SHA、cache SHA、source_md5 绑定全匹配；31 份 fixed-materials 的原件／副本／登记 hash 全匹配。定位：`launch:130–155`、`E/source-manifest.json:$.originals/$.new_test_overlays/$.caches`。这是读归档核源，没有启动或解压运行源。

## B．计数、索引与失败保留

**已验证。** 逐份直接重数 `result.json:$.results[]` 长度及 `ok is not True`，再核 exit 和原 observer final gate：

| job | 检查／失败 | exit／stop | 原件 SHA256 |
| --- | ---: | --- | --- |
| normalizer | **36/0** | 0／null | `f345d494bf9dcd3621945e62992f3a4aa066ecaa8a1adc8f7d500aa8bb852ae9` |
| windows | **6940/0** | 0／null | `1991c1c457312fb8a2dd137dd2c2f53dd242d07eb28d1b7d42b0ecdcc107154a` |
| dense | **9645/0** | 0／null | `b97331c974930cae47352da2890956e8b80e5e062230e388cdc4e4f8bee3dc33` |
| recovery | **156/0** | 0／null | `45a20ae6f771f3f5c8f9c3facf77ad459fb24cacd2b5ce522c08936f2a0da3dc` |
| 合计 | **16,777/0** | 全部正常退出 | 断言数，不是性能样本数 |

**Python 7,253 项不是仅数封套。** 自写只读实现重新评估相应条件：4 job 的 exit／结果／endpoint 最大值；18 份保存信封 payload SHA；4,026 条 DTO 字节门；18 份 DTO 最大原件的长度／hash／保精度重编码；123 份 ownership 的原件重编码／逐根大小／根和；normalizer 精度和阈值；936 台设备的成员关系、1,802 占地格、mask／类别／等级／接触；最后上界。得到 **7253/0**，检查名称的重数分布也与 `analysis.checks[]` 完全相同。没有执行原 analyzer。

另独立按容器结构及原条目重算补充 **51,578/0**，核现金 scope／类别集合、每桶字段集合和连续性、当前与最近完整恢复、侧车关系、三计时环、真实命令及分页。该数与 `counts-independent.json` 一致；不是新增引擎运行。141 份规范原件＝123 states＋18 DTO maxima；18 保存信封另核。

**索引已验证。** 最终 **686/686**、旧 0R **376/376** 全匹配。最终 E 有 687 个 tracked 文件，除 `SHA256SUMS` 自身外，全部恰好由 686 行索引覆盖，无缺项／多项。`history-index.json` **357 项**原现场、历史副本及登记 SHA 三方相同。

失败独立保留：

- 本次首标签 `run-20261020T150033Z-d3bbytes`：compile 的 `stop="script error"`、exit **-15**；stderr 原文为 `StoreProbe.new()` 缺至少两个参数，位置旧 runner:514。是新测试编译失败；依赖 job 没运行，不计产品失败。
- 次标签 `run-20261020T150140Z-d3bbytes` 是计量范围扩充前版本，后续新标签另跑；其检查数没有拼入 16,777。
- 旧 0R business 两份原结果独立重数仍 **240/3、238/2**；旧 0 channels 两份仍 **72/1、8/3**。旧 0R frame 仍 **exit -6／FAIL**，未用脚本 42/0 改绿。0R 索引验证覆盖这些冻结原件。

## C．DTO／JSON 字节与所有权上界

### C1．规范编码及 512KiB

**已验证，限归档载荷。** `norm:8–57` 对整数直接 `str`，字符串按 JSON 转义，固定键序／无空白／UTF-8，浮点展开十进制并保留 `.0`，数组顺序保持；Packed／StringName／整数成员键的适配有类型表，键名转换冲突／不支持类型／非有限数有断言。没有将整数经 binary64 截断。`runner:79–118` 的样本实际保留 `9007199254740993`、int64 两端、中文／é／转义、PackedInt64、整数字典键和浮点；本次用 Python 任意精度整数／Decimal 再编码核对。

512KiB 样本 **524287/524288/524289 B**、16MiB 样本 **16777215/16777216/16777217 B** 的边界与 `within` 布尔一致；是编码／门限正负控，不是伪装成 API 实例。64 位正负统计串分别 66/67 B，第 65 位拒绝、加一溢出返回空串的原检查保留；没有写入 world.coins。

| 类型 | 本次重算最大 B | 裁定 |
| --- | ---: | --- |
| observation_view | 7,609 | 实际 API 原返回 |
| cash_events | 18,638 | 实际 API，最大 64 条 |
| field_enable_quote | 2,271 | 实际 API |
| sell_quote | **76,487** | 最大实际 API，出售预览 |
| sell_issue_nonce | 76,476 | 实际 API |
| region／operations／research／devices 页面读出 | 42,642／42,643／42,705／53,965 | 保留控件／上下文的适配封套，含隐藏文字，非产品整页 DTO |

定位：各 job `dto-sizes.jsonl`、`measurement.json:$.dto_max`、`dto-max/<kind>.json`；`runner:157–175,197–207,307–318,510–519`。18 个最大原件的实际 UTF-8 长度和 SHA 全对；4,026 条返回记录全部 ≤524288。数字宽度静态扩展的 10 项另重算，最大 **160,159 B**，仅整数／数值串宽度扩大，未扩大数组基数或任意文字域。

**裁定：本轮实际 API／页面适配实例的 512KiB 门限定通过。** 静态宽度样本是高估适配；不是全部合法世界、所有 ID／文字／错误列表的 schema 极值证明，完整输入域仍待验证。没有将页面适配值、实际 API 或静态值混写成同一种对象。

### C2．实测根与静态临时余量

**已验证算术与来源：**

| 量 | 独立结果 | 原始定位 |
| --- | ---: | --- |
| 产品持有根保守和最大，去显式 probe 返回根 | **528,577 B** | `dense/ownership.jsonl` 对应 `states/0028.json`，`dense-confirmation`；总和528579减空临时根2 |
| 含显式返回临时根最大 | **680,820 B** | `dense/states/0029.json`，`dense-issued-DTO`／t61；该点不含临时根为527822 |
| 临时载荷静态并集余量 | **9,713,281 B** | `temporary-allowances.json:$.allowances` |
| 合计保守上界 | **10,394,101 B** | 680820＋9713281，低于16777216，余量6383115 |

这里不是 `528577＋9713281`；包含 quote／issued 两个测量调用返回的 **680820** 才是合计基数。`runner:225–254,515–521` 明确把它们命名为 probe-visible temporaries，未称产品长期 cache。

从 ownership／DTO／运行计量表独立重建八项算式，结果依次为：

`140769 + 55341 + 20633 + 20624 + 110601 + 221989 + 611896 + 8531428 = 9713281`。

最大项的正确完整算式含 **8 份引用表**：

`936×64×104 + 8×11776×20 + 2×208626 = 6230016 + 1884160 + 417252 = 8531428 B`。

208626 是 dense 初始 world 的规范字节；64 槽来自审计的44槽加20槽余量，104B容纳短 ASCII 键、65字符标量和标点；引用表按全局 bbox 四邻引用容量高估。**64 不是观测源允许的新标量限额，观测源仍 ≤32。** 少写因子8不能复现8531428。

**所有权端点已验证。** `OBS_KEYS/PROJ_KEYS`（runner:9–10）与原 observations／projection 业务属性相符；runner:197–252 另计 `_obs_pending/_obs_batch/_obs_before/_obs_new_round`、页 request／sale／IDs／游标／文字、整个 I/layout_pending、Session 恢复通知、Main 恢复展示及持有参数。原 world／原报告的共享基础数据不再冒充新增复制；实际 source 新复制数组全部计入。原产品 `information_projection.gd:41–70,74–104,181–185`，`observations.gd:91–102,228–242,283–329`，`session.gd:349–362,779–827` 支持这些持有／复制关系。

123 点均 `dedup_applied=false`：既不按内容 hash 去重，也未对已证明相同的引用扣减。Dictionary／Array 别名与等内容副本有正负控；Packed 无可靠身份扣减也全计。身份记录独立重数：latest.fields 与最后桶相同76次；pending.seal 与 published source 相同5次；return 与 pending 相同14次、与 batch 相同5次；current recovery 与 last complete 在有值代表中是不同对象。JSON 内容本身不能证明对象身份，本结论同时依赖源码 `is_same` 端点及已归档正常退出，未把等值当同对象。

**静态上界的裁定是推断，不是瞬时实测。** 已亲读 capture／accept／view、Shell refresh／open_sale、Session sell_quote／issuance，以及 Layout normalize／match／quote／key_doc／cooling 和 Thermal.adjacency。固定合法单售是合法布局的子集，未触发 `layout.gd:162–175` 的成对 OCCUPIED 错误增长；`layout.gd:281–383,637–684` 和 `thermal.gd:26–44` 的临时容器可由该大幅重复计数的固定路径余量覆盖。多站点生命周期不同时出现仍相加，包含原 Layout 基础辅助工作的额外高估，并有两份 world 余量，不是只测稳定终态。

临时包大小取运行 `payload_max` 及源码计量端点，不是每次包都保留完整原件；例如登记 capture_step 最大49225B，归档选中 checkpoint 的最大包49177B，本首验没有把后者冒称覆盖全部调用。batch／seal 原件最大2705／3411B可直接复核。较大的登记计量值和静态并集均保留，未以抽样较小值降低上界。

**裁定：接受列明合法固定路径下的 16MiB 保守 JSON 上界；不关闭完整全输入门。** 上界公式及量纲已验证，覆盖充分性属于有源码依据的静态保守推断。任意非法布局、全部类别／等级／长期导航及全 schema 极值仍待验证；不把10394101B称 allocator峰、真实堆、64MiB新增量或CPU／frame结果。`temporary-allocation-audit.md` 与交付报告:58–73 已作同样限定。

## D．数量门

**已验证，方法为原始状态逐容器计数＋原命令／分页数组核对＋源码上限核对。**

| 判据 | 本次独立结果与定位 |
| --- | --- |
| 在线0/1/59/60/61 | B/C均为 **0/1/59/60/60**；t61窗为[1,61)，继续至t129为[69,129)。`windows/measurement.json:$.counts` 与 states 全部一致；原 `observations.gd:312–318` 先追加再挤旧桶，瞬时第61桶计入静态余量，稳定整桶最多60。 |
| 每场41/48；六场344/386 | 遍历每桶每场叶标量仅得 **41**；现金14类另计，六场实数 **6×41＋7×14=344**。**6×48＋7×14=386** 是预留，不是已存在386经营字段。presence／封套另入字节。 |
| open／恢复7×14 | open_cash、window_cash、每桶 cash、当前与最近完整恢复 by_scope 的集合均为 F01–F06＋global及14指定类别。非空当前／最近摘要分别计，未合并为一份。 |
| 侧车／单源 | 每状态 pending／batch 不同时保留两个不同活侧车；回放源码是 `_obs_pending=_obs_batch; _obs_batch={}`。单最新源，无60份设备表。 |
| 每设备≤32／接触引用 | 从 source 的 meta、g/o/h实际列按设备ID重新归属，**936台，最大11标量**；1457 C/G引用与原表逐项相同，全部为实际物理邻接对。≤11776。1457不是全类别2296物理边。 |
| selected 有界 | `dense/measurement.json:$.cases[0]` 及原结果：既有 hold seam保持同一个499B selected，下一真实tick替换全局source，根身份遍历无旧source。测试比较引用随后释放（runner:522–539）。不声称1000导航引用增长已验。 |
| 明细256／API64 | 两条lane在129真实tick产生258条后保留256且clipped；4页各64、256唯一cursor、末页next=null；65实际返回BAD_LIMIT。`windows/{B,C}-event-pages.json`，runner:340–364。UI自身仍每次32事件，未改为64。 |
| 设备页 | `dense-device-pages.json` 六页 **64/64/64/64/64/26**，拼接正好等于world中F06的346个稳定ID，无重漏；当前64≤128上限，未构造128参数。 |
| 同t100成功命令 | `windows/{B,C}-100-commands.json` 各100条真实submit，sale/research交替、全部成功，publication严格1…100、t恒0；原result另核不queued／余额不变／桶0。 |
| 冻结恢复 | 原resume通知触发3＋2秒，首次末批write失败＋3次失败retry，pending包和pending world身份不变、发布不变；一次成功仅增加一次发布并清空侧车。`recovery/result.json`、ownership、runner:555–607；不是V021或真实OS故障。 |
| 有界计时环 | 全states实测 capture/accept最大229，query最大256，均≤256；只判容器，不判耗时。 |

**裁定：上述真实代表用例的数量门限定通过。** 无把清空状态、拒绝命令、适配包或重复不变导航充数；未验证的所有未来输入／长恢复／导航不由这些计数关闭。

## E．F-dense

**已验证，未采用旧0R总数作计算输入。** 本会话直接用固定 `fields.json.mask_rows`、已购扩建 zone、`buildings.json.footprint_r0`、新 `dense-structure.json` 的每台kind／位置／rot／level重建各场格子。逐格检查在已购mask内且无重叠；只向右／向下统计不同设备的接触边，再将ID对集合去重；最后才与新记录和旧结论对照。

| 场 | bbox | 净地 | 设备 | 占地格 | 物理边 | 唯一设备对 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| F01 | 192 | 128 | 62 | 123 | 151 | 127 |
| F02 | 320 | 210 | 104 | 197 | 238 | 199 |
| F03 | 432 | 246 | 122 | 231 | 274 | 230 |
| F04 | 448 | 250 | 124 | 233 | 287 | 239 |
| F05 | 616 | 358 | 178 | 349 | 466 | 389 |
| F06 | 936 | 693 | 346 | 669 | 880 | 740 |
| 合计 | **2944** | **1885** | **936** | **1802** | **2296** | **1924** |

每场N1/N2/N3/N4/U1/R1/S1各1；G1/C1依次26/29、42/55、50/65、50/67、81/90、157/182；全L0。类别／等级／面积与原表匹配，unique_pairs内容集合也全等。实际 **958** 成功命令＝5启场＋17扩建＋936建造；原runner:375–439走 Commands，不直接填 enabled／expansions／devices。全科技closure和初始9000000000000000uC为明确seed，非自然成长。

原 `World.validate`、Store/Codec commit、真实Main/原Session boot、62次真实tick均有源码与原result通过证据（runner:135–154,476–541）。18份自有保存信封payload SHA已复核，其中包含dense保存；本轮不是只承接旧0R的构造数据。全部936设备在t1/59/60/61实际调用查询，原normal-load gap为空。

原件SHA：`dense/dense-structure.json`＝`6890ebf1bf389712108de0f0db72638452fdefbfb94d6bb071b544da54897f3f`；`dense-independent-recount.json`＝`7159de53634c9b086a021a9c24bda4eb837dde994d7583ffbb26ce3fac089eb8`。

**裁定：结构与本轮有限运行事实已验证。** 2944仅bbox，11776＝2944×4仅保守引用容量；不把它们写成可达设备台数或实际接触。不是最大合法布局、全22类／等级、长经营或性能证明。

## F．PARTIAL 与开放限制

**已验证报告表达，政策触发细节按记录承接。** 交付报告:3–5,110–123、交接:17,31–47及统筹完整交接:365,373一致说明：运行／实现证据先提交，报告收口发生上下文压缩，压缩后只补写停点／交接，未继续实验。Git最后提交只加两份文档；本首验没有原会话全部内部遥测，不伪称独立观察到压缩过程。

报告清楚列出未做：任意无效布局的大错误列表／瞬时规模、全22类／等级、1000导航、3600／7201长恢复与完整FT04／全部retry、100性能样本、A差、CPU／完整frame／heap、D3b全量／D4、Windows／native／真人／真实OS故障。所有权覆盖、静态临时上界和最终交付交给非执行者复核，并未自验。

“最终扩展检查未继续”没有单独逐项列出压缩前还计划追加的具体检查名。因此**不能宣称已完成执行者心中全部收口计划**；已列未覆盖域与实际完成清单足以界定这批PARTIAL。建议文档收口时将“完成／本来拟追加但未做／不在本任务范围”明确列成清单，不补造旧运行。

旧 **0R 0/3/1、frame FAIL、READ INCOMPLETE／IR-READ-01/P2、V021整体、Stage D／FT-08／M2**均仍开放。新0/0/0原口径仅表示未发现新增产品FAIL／超字节／超数量，不能证明性能、堆、CPU、帧通过；本首验新增P3后亦不改变这个边界。

## G．v3 执行包

**已验证已完成的修正。** `$.entry_for_short_pilot`（v3:5）已改为明确标记“HISTORICAL 0R only”的正确 `ft08_d3b0r_launch.py`／d3b0r入口；本轮 `$.entry_for_bytes_counts`、`$.analysis_entry` 和 bytes-counts job 的 measurement_entry 指向新launcher／analyzer，父源788631cd、新标签、seed、命令、输出、180s及失败／压缩停点均有说明。五个 `bytes_counts_actual_jobs` 的 actual_argv及exit与对应原件逐数组／结构相同。

`jobs[job=bytes-counts].baseline_dependency` 明写 **NONE: no A_full/CPU/frame/heap dependency**，`depends_on_open_gates=[]`；这符合绝对字节／数量的判据，不是对性能依赖的豁免。`launch:135,147–155,193–259` 的固定父源／overlay／allowlist／不覆盖旧目录与说明相符。按README使用fresh隔离checkout和原批准引擎／cache可审；本首验未实际重建启动。

**仍未实现：** 顶层 `full_measurement_entry` 明确NOT IMPLEMENTED／NOT RUN；cpu-pump、ui-first-refresh、heap-peak、nav1000、ft04-cost五项measurement_entry仍null。短job不可循环100遍充全量。原v2 SHA仍为 `5731f085a6cf7db5d743b0616fb0ed871750b9195ba79b976a58251dc1ec9cdb`，旧frame FAIL／预算门原样。

**P3-D3BBYTES-01，已验证：新版固定源元数据不一致。**

- 位置：`E/execution-package-v3.json:456–477`，`$.calibration_run_id`、`$.fixed.parent/branch/source_manifest/source_archive_sha256/test_overlays`。
- `fixed.parent=f4392d2d`、branch=`test/ft08-d3b-0r-calibration`、归档SHA=`4112824ce677cecc7ba49c66de80fa7233114dfa63f12fedc86358839a70e88b`、11个0R overlay，仍是旧0R。`fixed.source_manifest` 却是无历史限定的相对路径 `source-manifest.json`，在当前E解析得到 **base788631cd、1550 originals＋4 bytes overlay**；实际当前archive SHA是 **ae7d0088…0478**。
- 新顶层 `source_parent=788631cd`（:873）及bytes job source_setup正确，故存在两套未明确隔离的身份。`drivers/package-evidence.py:29–59` 从v2整体载入、更新入口及新job，但未更新／历史命名空间化 `fixed`，说明来源。
- 影响：只按 `fixed` 核本轮归档会得到错误hash／父源；按错误父源prepare也会被launcher的BASE硬门拒绝。已有正确manifest、归档、bytes source_setup与实际argv完整且相互匹配，因此定 **P3非阻塞**，不是产品错误或本轮跑错源。
- 最小修正建议：另存新版执行包，将0R identity完整放入带绝对旧证据路径的 historical/calibration块；本轮fixed填788631cd、bytes分支、本轮manifest／archive SHA与4个overlay，补上launcher／analyzer固定指纹。保留v2、v3和索引原件，不原地重写冻结证据。

旧P3的具体入口错指已修正；上述新残留不能因入口修正一并忽略。本报告不替统筹正式关闭旧P3。

## H．保护、裁定与最小下一步

**保护已验证至源码／归档，未重跑保护。**

- 原guard与归档副本逐字相同，SHA `9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330`。五份actual_argv均经原guard输出及sandbox-exec，实际引擎路径、固定引擎hash、headless／1280×720／UI150在environment与argv可追溯；本次未执行引擎。
- `launch:44–53,156–188` 对默认根仅lstat，HOME身份未改变，访问profile做隔离；自有canary exit0、拒读拒写、前后hash相等。compile＋四job的default_before/after全相同、stderr空、pid_ended=true。metadata相等不单独证明无IO，不关闭READ合同。
- **12份**prepare／各job前后／final process gate均clear、active空；180swatchdog只处置自有child，原互斥遇已有游戏停手。原unmount（`ft07_ui_runner.gd:246–253`）触发Session释放锁，当前E自有树无writer.lock；本首验未删除锁或运行进程探针。
- 原8mount／4required Recording门通过：1＋3＋2＋2；其余4精确RealSession。逐mount绑定／基类／health全通过，四份observer trace展开各2条，与原request-trace逐条相同。`ft07_ui_runner.gd:261–291`最终门零diff；Obs探针按属性身份adopt、各覆盖方法一次super，Store探针只用已存在逻辑write故障，未改产品seam。
- incidents保留Git索引／收口ps沙箱拒绝及普通用户显式工具批准。源码、实际argv、归档未见sudo/root/fs_usage／杀用户进程／删外部锁；本首验也未作这些操作。这是交付链核验，不冒称全系统活动审计。

| 验收对象 | 本次裁定 |
| --- | --- |
| 512KiB | **已验证：本轮实际API实例限定通过**；静态宽度样本另列，完整schema待验证。 |
| 16MiB | **算术已验证／覆盖为静态保守推断：接受固定合法路径上界10394101B**；不是瞬时实测或全输入通过。 |
| 数量门 | **已验证：所列窗／槽／源／侧车／明细／页／零tick命令通过**；不扩成1000导航或完整长恢复。 |
| F-dense | **已验证：1885/936/1802/2296/1924，958命令及boot/62tick**；非最大地图性能。 |
| 所有权与共享 | **已验证持有清单及身份记录／推断静态临时余量可承接**；无内容hash去重，无以JSON代堆。 |
| 执行包 | **P3需小型收口**；实际运行源可核，顶层fixed须在新版修正。 |

**建议，未派工／未执行：**

1. 接受这批PARTIAL的事实和限定裁定，交下一位未参与执行的复核者重点看所有权上界及上述P3，之后由统筹终验。不要把本PM首验当终验关闭。
2. 在包被复用前做一个新文件／新版本的文档收口：修正固定源身份、历史校准命名空间和指纹；明确本次停止时最终检查的完成／未做清单及全门仍开放范围。现有证据无需因此整轮重跑。
3. 若之后要扩大字节／数量覆盖，另立一个有明确用例和停点的独立子job；先选尚缺的一小块，例如合法数值／ID／类别极端或新增所有权路径。不能把任意非法布局／1000导航／长FT04无差别并入收口，更不能直接进入D3b全量／D4。

**不应做：** 改产品／五JSON／DTO／保存／旧测试；改旧v2/v3／FAIL／SHA索引；降低阈值／缩小地图／抬180s；用JSON/RSS/节点数替64MiB；将elapsed改名CPU、局部计时当完整帧、断言数当性能样本；重开READ/root工具链；关闭旧P2、frame FAIL、V021整体、Stage D、FT-08或M2。

## 仍开放与交接停止

仍开放：旧P2-D3B0-02/03/04、frame异常退出及完整预算通道；旧P3的正式关闭和本次P3-D3BBYTES-01；完整字节／数量输入域及静态schema边界、非法布局瞬时规模、1000有效导航、完整FT04／长恢复／全部retry、A/B/C完整成本／100样本／CPU／完整帧／64MiB静态堆；D3b全量、D4、V021整体、READ INCOMPLETE／IR-READ-01/P2与旧FAIL、Stage D、FT-08、FT-06／FT-10、M2、Windows／native／真人／真实OS故障。

产品结果：本轮规范字节、实际数量及F-dense有限证据可承接。协作结果：按固定交付独立只读核验、原失败及旧限制保留，识别一个非阻塞执行包身份问题；没有补做关键实施或替统筹终验。

UTC **15:53:06**／北京时间 **23:53:06** 收口检查点，处于45分钟时间盒内；未发生上下文压缩／退化。最终核查HEAD仍为39682ad4、产品tracked clean，原交付报告／交接／v3 SHA全部保持。唯一写入为本报告及其定稿修正。

本次唯一产物：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-20-FT08-d3b-bytes-review.md`。无commit／PR。本报告完成后停止，不接全量／D4／其他任务。**未参与执行、未启动引擎、未自我验收、不代替统筹终验。** 本次为首验完成通知，无需用户回复。
