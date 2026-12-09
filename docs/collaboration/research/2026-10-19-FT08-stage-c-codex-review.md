# FT-08 Stage C 独立复核

日期：2026-10-19。**结论：通过，限 Stage C 的运营／设备／独立单售接入及采用后的 E02 输入、请求观察子门。未发现必须先返修产品的新增确定缺陷。** D-C01..03 与 L-C01..06 按下述边界保留，不构成 FT-08 全量 V08、Stage D、原生／真人、M2 的通过或放行；任务关闭仍由统筹执行既定验收链。

本审未参与 Stage C 实现、测试制作或 PM 首验；此前 C1／QC／matrix／popup 是本独立复核链的子项，并非新增第三方盲审。按 code-review 技能分 Standards／Spec 两轴复查；两名只读复核代理分别检查旧守护与单售契约，主审独立复算证据、审查页面数据源和范围，不直接采用 PM 结论。模型后端精确版本／session 无本轮可核字段，记未知。

**方法边界：已验证**指固定 Git 对象、源码、原 JSON／JSONL／索引重算和指定截图读取；**未启动游戏、引擎、parser、runner、导入或导出，未读用户／默认档内容**。不改代码、测试、被验报告、包或旧证据，仅新增本报告及本审证据；无 commit／PR／合并／关闭。

## 1. 固定对象与证据身份

产品根为 `product/energy-factory-formal-f1`。开始及复算结束 HEAD 均为 **`728c2556f2b960c46e34cbbcdefd5d8e0dc7815b`**，tracked 工作树 clean；不声称既存未跟踪辅助文件不存在。

| 对象 | 独立核实身份／解释 |
| --- | --- |
| 总提交 | 仅新增 `docs/verification/FT08-Stage-C-submission.md`，9,596B；SHA256 `a51cd3bfec0c3b16380e987140deaff88cafc1b290f347551ab6921dba0e0590` |
| 合同／采用 | [FT-08 v0.2.1](2026-10-19-FT08-structure-outline-v0.2.1.md)，80,940B／`eea2199b…8084`；[采用记录](../decisions/2026-10-19-ft08-v021-adoption.md)；[实施任务](../tasks/FT-08-information-pages.md:14) 明确 C 接页面／单售，D 接整合、矩阵、故障与预算 |
| 技术／E02 | 技术稿 v0.1.2 `4c15571b…0ef8`；E02 采用稿 `ab21ef61…d87d`及[决策](../decisions/2026-10-19-ft07-e02-tab-expectation-v021.md)；未以此次复核改合同 |
| PM 首验 | [固定报告](2026-10-19-FT08-stage-c-pm-acceptance.md)，19,220B／`a12044d3f0e7eb535b3c3ddf430de53f0e7e2c5e606a098fe52f51b8bda9c71d`；只作对照，不作为本审通过依据 |
| 分批源 | 业务补图 `22b796da`；C1 `a7845327`／交付 `9ce854f9`；C2a `f1b638c1`／`95589a3b`；QC `87a7790b`／`574b51a3`；matrix 源 `574b51a3`／`0cf3dcb6`；regression 源 `0cf3dcb6`／`71366bd4`；popup 测试 `9738ab24`／`1b98a38e`。分批测试版本不同，未拼成“同源整轮重跑” |

总提交的 submission 是历史整理草稿，写“popup 待审”；旧 `FT08-Stage-C.md` 是此前保留停点。两者均不应重写为当前验收。本次以固定子项及后续[popup 独立复核](2026-10-19-FT07-E02-c2b-popup-review.md)补足时间顺序，未把历史措辞误作新产品缺陷。

## Standards

**新增确定违规 0；未发现需单列的代码气味。** 已核项目隔离、固定身份、旧失败保留、范围及独立验收规则。

- `b9a2f39a...728c2556 -- src/formal` 为 7 文件 +629/−18；新增 SingleSale／信息格式化与页面，Session 单售接口和共享执行守卫属于本阶段授权范围。content、assets、World／Tick／Commands／Layout 模型、save 主体及导出预设无差异；未引入 schema、新价格或经营算法。不能简写成“Session 完全未改”。C1 至总提交的产品源／内容／资源／场景无差异，分批产品证据可继承；测试源仍须分账。
- C1／QC／matrix／popup 先前独立报告固定身份重核一致：[C1](2026-10-19-FT07-E02-c1-review.md) `dd097cf2…3fa`、[QC](2026-10-19-FT07-E02-c2b-qc-review.md)、[matrix](2026-10-19-FT07-E02-c2b-matrix-review.md) `b357cc66…df7`、[popup](2026-10-19-FT07-E02-c2b-popup-review.md) `57903f59…2cb`。C2a 正向健康门 4/0；overflow／missing-exit 原始各 4/1、unbound／factory-null 各 3/1，四者 gate=false。外层预期检出通过没有把原负例改绿。
- 对 input-c3／matrix／首轮 QC／details-c2，从各自初次归档提交到固定总提交的 tracked 目录 diff 均为空。旧 469/1、5016/1、364/1、469/10 和各 final=false 原样存在；C1 首轮解析错误及早期 sales 失败也保留。后续限定成功不覆盖原 FAIL。
- **L-C06 仍是已知流程保留**：popup 引用身份断言失败后编排继续，功能定点通过不能证明该编排已修。下一批须对真实采用对象先做硬前置校验，失败停止；更正则另存新预检。无需为此重跑已经独立闭合的 popup 功能，也不能把旧断言改判绿。

## Spec

**新增确定契约缺陷 0；Stage C 范围通过。** 本次代码审查及运行归档支持下表；未运行分支不能由静态推断补成 PASS。

| 条款／对象 | 独立核对与通过边界 |
| --- | --- |
| §2.1／5–7，运营页 | `information_shell.gd:255` 读取唯一 `observation_view`／`cash_events`；`information_text.gd:38` 分本场／全局、最近经营秒／在线 n／open_cash／恢复聚合，标固定价、客户请求与实际、科研／储能支路、N1–4 能力与上游弃电，无反事实机会成本收入。维护后净现金以有符号售电和维修相加，不把救助补差当收入。`formal_main.gd:513,627` 的真实 Session 变化使页面失效，页面按 0.2s 刷新；没有仅凭稀疏截图认定“永久不刷新”。55 条详情原始记录含 n=1、固定价和全局账户分栏。**通过接入，不等于全窗口／恢复／现金类别通过。** |
| §2.1／7，设备页 | `information_shell.gd:378` 按真实稳定 ID、类型／状态过滤、64 台分页；World 的 ID 有序数组不按行号充当身份。删除后清选择，不自动换台。`information_text.gd:93` 分当前额定／旧步实绩，C 为总分配、G 为总受冷、N 明示本场合计，当前几何与旧经营秒分列；非 G 不造维修动作。沿既有升级／维修／暂停接口，不直接写 world。55/0 中“22 类”只证目录映射，不能当 22 类均有逐座实绩。 |
| §4／13，单售协议 | `session.gd:365` 先查可信身份及 L，后查状态／I／目标；合法旧收据只读重放，无新退款／保存／现金事件。`single_sale.gd:19` 与共享 `session.gd:548` 在报价及候选两层限制为只删目标，保留其余设备原列；队列继续原 FIFO，不因 UI 关闭重签意图。精确金额复用原 Layout，未另写退款算法。`observations.gd:209` 只归 single_sale_refund（含零额），不双记 layout_refund；失败候选／侧车冻结，成功 retry 接纳一次。原 sales **319/0** 支持正库存变化、正→零、重放／窗口、队列／双击、金额及 write/readback/rename 故障等有限专项。 |
| §4／B1，确认与动作 | `information_shell.gd:456` 冻结签发摘要，实时库存／退款／余额另栏，NEEDS_RECONFIRM 终止旧确认；pending 关闭只改呈现，保存仍由原候选处理。三张补图原文件目视：运营有真实链路／请求正文；设备 #9 S1 明示 500000→488000mE；单售冻结 488000mE、实时 476000mE、执行时丢弃、退款及确认／返回可见，面板不透底。详情专项有逐座升级、删除清选、真实失败后 retry 原目标。**没有由这一屏证明滚动下方全部动作可达。** |
| E02 承接 | 五节点环与入口来源、模态优先、IDLE 入口及 fallback 两守卫沿已采用 C1。独立比较旧／新 `e01/e01_place/e01_cancels/e02/e02_move` 函数无变化；e02_tab 仅替换 IDLE stay 预期并增加独立 snap／IDLE／selection／cursor 断言，其后布局／拖动／主确认断言代码保持。不是删除旧失败断言后仅凭新计数过关。 |

### 2.1 regression 原始 trace 与覆盖限制

独立从 `regression-01/result.json.results` 重数 **19,383/0**：setup3、E01 **27**、E02 **39**、K **3838**、NAV-05 **15270**、GUARD **205**、观察总门1；不把重复不变量检查数当独立玩法场景数。

- 原 JSONL **106 行＝53 entry＋53 exit**，与 176 个已归档 mount 的 trace 串联逐条相等；按 mount＋call_serial 重配，method／root／depth／origin／queue 及 accepted_root／case／event 身份一致。29 顶层根＋24 子调用；submit5、两 issue 各18、两 drop 各4、两 apply 各2。submit 4 次成功、1 次真实 OCCUPIED，后者是 E01 非法释放的预期拒绝。
- **176 required mount** 均实际绑定观察器及真实基类、health=true。**3284 事件**逐项核对 clean 基线无 queue／pending／online job／恢复批次，前置 world hash 与对应键前快照相等；trace 区间实际根等于允许根。**3258 个零请求事件**前后 world hash／queue_id 不变；其余为明确许可的真实确认根。基线状态 ready3114、readonly170，未把只读浏览当接管。
- 实际动态 **7/10 方法**；retry／new_round／takeover 为零。3 个旧 move 仍标 origin=setup，新增链 50 次 entry 为 ui；不得改称所有旧 move 都有 UI 事件归属。研究与单售的 UI100／150 正向操作有真实提交，不只取消窗口。
- 固定 regression job 仅调五组，未调 legacy D01–D04／完整 fit／S8；request-calibrations、QC／matrix 等专属数组确为空，不计覆盖。旧 E01/E02 原有 fixture focus 操作仍在；新增键盘路径另证。GUARD 的 focus-exit 是 **Control 层**，不是 OS 窗口／应用失焦。

### 2.2 QC／matrix／popup 与原失败

QC r2 **389/0** 与先前独立结论一致：真实多帧接受 queue_id=1，关闭0新根，8次自然 pump 后独立 queue 根关联 accepted_root_id=3；返回 NEEDS_RECONFIRM 与默认 Session 一致，证明合法重新校验拒绝，**未证排队出售成交**。真实写失败的 H0 中 world／I／pending／layout_pending／queue／queue_id 冻结、trace 不增，不为方法覆盖按 retry。

matrix 原全轮仍为 **5016/1**：核心4673/0、variants338/1、setup4＋gate1。12 组合与每组合10张焦点图匹配；120图 hash／PNG CRC／解压／尺寸核过。继承先前实际像素解码与有限目视，不将非黑和 bounds 等同正文完成。

popup **170/0** 的 F07MAT-01 已由固定独立子审闭合：实际嵌入 root Window，真实 embedder→引擎子窗→window_input，5条菜单输入＋1条关闭后普通输入；Down0→1、Up1→0、Esc只关 popup、信息页仍开，业务／地图／请求不变。只限实际嵌入路径；新测试 hash 未重跑全 matrix／regression，产品及共享 UI／观察器无变化，不能创造“同一新 hash 全量 PASS”。

### 2.3 对 PM D／L 保留项的独立裁定

以下是已有未验边界，**不冒充新游戏失败，也不关闭其最终验收义务**。

| 项目 | 本审裁定及闭合要求 |
| --- | --- |
| **D-C01，P2 未证风险，V08-13** | 分期合理，必须承接。前次 matrix 抽图出现运营仅初始英文键名／稀疏正文；本次补图证明一种正常正文，不能解释前图原因或保证全部12档。D 固定源等待真实刷新，记录实际 text／source_t／geometry，并验四页中文关键正文、长金额／多原因／六卡／16节点／密集列表及滚动后的必需动作和返回焦点。若持续空正文或动作不可达，按产品问题返修。 |
| **D-C02，§4／V08-10** | 分期合理，未发现以其掩盖确定实现缺陷。D 至少补零→正库存、相关／不相关结构、目标等级／维修 qk 分支，M2 可售 S2/S3 的代表及真实 queued 后成功成交／关闭不重复退款。比较全部其他原列、nonce/qk、receipt、现金事件；保留 Q0 合法拒绝，普通磨损／余额变化不应一概重确认。 |
| **D-C03，V08-03..09/11/12/14** | 仍待完整业务与预算。网络／科研反例、混合逐座、六时段、0/1/59/60/61、多步／恢复、零 tick 现金、发布／故障 retry、查询只读、A/B/C 性能及内存不能由导航计数替代。沿合法 V021-01 保存夹具；8ms 同预算域、p95 4/8/16ms、512KiB／16MiB／64MiB 均不豁免。按固定源影响映射补证，非无差别重跑历史整轮。 |
| L-C01／L-C02 | 可接受限定：十包装静态透明＋指定动态校准，不要求每 job 十方法全跑；但后续相关整合需补真实 retry／新轮／接管的请求边界。旧 sales／details 的真实 retry 不等于新 E02 观察链已覆盖。Q1/H1 一根 drop 未证可达，不能伪造 _sale 凑根；真实新路径出现时再测，不能弱化现零根案。 |
| L-C03／L-C04 | 可接受未验：原生／真人／Windows／OS失焦归获准后续通道及互斥时段；popup 只接受已证嵌入链。将来走 native／fallback 时另证实际事件达窗及 Esc 顶层边界，取不到证据继续待验，不降门槛。 |
| L-C05／L-C06 | 历史 FAIL 保留合理；旧预期及旧注入端点问题按采用／新定点分账，不重写旧绿。L-C06 编排仍未修复通过，见 Standards；不能由 Stage C 通过抹掉流程责任。 |

现有任务已将 D 作为 FT-08 完整验收阶段，因此这些保留不要求 C 先冒充全量 V08 才可独立通过。固定价／用户 C 仍是硬门：未见价格编辑、动态电价、价格效率或高价优先；FT-06／10／11／12 依赖与未验范围未被本审削减。

## 3. 本审复算及可复查产物

自编只读 [audit.py](FT08-stage-c-independent-evidence-20261019/audit.py) 以 Git／归档文件复算，最终 **15,910 项静态／归档断言、0失败**，不是新游戏测试。较 PM 的11个 run／1092项多纳入最早 sales 失败 run 的31项，故为 **12个 run／1123索引成员全匹配**；不是与 PM 数量冲突。原 final 状态全部保留。

本审另核 QC／regression／popup **14条源绑定**到固定 Git blob，regression快照 **103个 src/tests/content 文件**逐字节等于固定源；PNG共 **132张＝补图3＋matrix120＋popup9** 逐一核签名／CRC／解压／身份。三张业务补图本次全尺寸目视；matrix／popup 沿前次子审有限目视，不声称全目视或人机输入真实性已认证。索引排除的可再生成 cache／source 不冒充归档 payload；本次单独核的103源文件另列。

证据：[汇总](FT08-stage-c-independent-evidence-20261019/summary.json)、[全部断言](FT08-stage-c-independent-evidence-20261019/checks.json)、[索引重算](FT08-stage-c-independent-evidence-20261019/index-recalculation.json)、[原结果重数](FT08-stage-c-independent-evidence-20261019/raw-result-recount.json)、[源绑定](FT08-stage-c-independent-evidence-20261019/source-binding-recalculation.json)、[PNG元数据](FT08-stage-c-independent-evidence-20261019/png-metadata.json)、[产品diff](FT08-stage-c-independent-evidence-20261019/stage-c-product.diff)。完整 SHA 见[身份表](FT08-stage-c-independent-evidence-20261019/file-identities.json)。本审脚本曾将不同 source-binding schema 统一读键、及函数后分节注释当函数体，出现本审读取／比较错误；按实际 schema 和函数边界纠正后复算通过，无被验文件修改，不算游戏失败。

**两轴计数：Standards 新增发现0、无新增最高项（既有 L-C06 流程保留）；Spec 新增确定缺陷0、无新增最高项（D-C01 P2未证风险及其余未验继续承接）。Stage C 独立通过，交统筹复核，不自行关闭或放行后续阶段。**
