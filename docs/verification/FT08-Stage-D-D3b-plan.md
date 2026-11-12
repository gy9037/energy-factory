# FT-08 Stage D／D3b：性能、内存与FT-04新增成本只读计划

**v0.1／实施准备，未实施、未运行、未验收。** 2026-10-20（Asia/Shanghai）。开发-Codex（临时执行者）；登记 **GPT-6.1-Sol xhigh**／session **`term_0facade5-de10-4e10-928c-00c1d2e35a05`**，运行时档位无独立核实字段。读取HEAD **`0dde4160968731d045c679984e95a82c8c3f6f53`**、分支 `feature/formal-f1-foundation`，tracked clean；产品仍与 **`88eb781128dbb8a40ae64426c79bc59883eee646`** 相同。

本次只读 D3a2 plan §9、D3总计划§6、采用合同及现有端点／旧性能原件，仅新增本文。**没有运行引擎、parser、测试、benchmark、系统跟踪器，没有创建run或新探针／runner／driver，没有改产品／测试／旧证据。** 本文所有测量／样本／门禁为未来计划，不是PASS或性能根因诊断。

用户 **IO方案A/B/C尚未回复**，READ仍 **IR-READ-01/P2保留／功能分源4075/0／动态IO未验**，原notify29/2、R1 final FAIL、R2 INCOMPLETE保持。本文的**性能模式A/B/C**是预算合同中的三种测量配置，不能与用户IO方案混同。任一IO决定到达即暂停计划工作，按统筹决定处理；不自行sudo／换观测环境／实施V021／启动D3b或D4。后续实施仍须明确派工与测量端点核定。

本文件绝对路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/FT08-Stage-D-D3b-plan.md`。下文P为F1产品根，R为研究根 `P/../..`；源码行号绑定0dde4160，不能套用技术稿较早行号或将不同版本性能相减为当前新增成本。

## 1. 判据与固定事实源

| 材料 | 本次核对身份／用途 |
| --- | --- |
| [D3a2 plan §9](FT08-Stage-D-D3a2-plan.md) | **26,502B／`ff363ecf77d85b1af799edfc528a9c065e4708ed31c3e58391ffa6f848c3b06e`**；固定新源、分job、证据与原失败保留 |
| [D3总计划 §6](FT08-Stage-D-D3-plan.md) | **26,154B／`cf53102f373ec1ca386ca36b454ea6af72a49ca19cd07740a4820b762e4bf565`**；A/B/C、内存／导航／FT04及端点不足处理 |
| [PM v0.2.1 §8](../../../../research/2026-10-19-FT08-structure-outline-v0.2.1.md) | **80,940B／`eea2199b8b96ada6496c3d7eb53e1934199ba7e88d791d686f11b5316fb88084`**；数量／字节、4/8/16ms、首次50ms、20预热/100样本、同一8000µs截止域 |
| [技术 v0.1.2 §7](../../../../research/2026-10-19-FT08-technical-proposal.md) | **78,668B／`4c15571b26272da8014933827bee5da4f499759fae19bc7089c4bcb59c500ef8`**；保留预算及所有权、测量规程，不另起性能方案 |
| [既有A1豁免](../../../../decisions/2026-10-19-m2-kl05-01-waiver.md) | **2,504B／`08c02468c08010b2f94be23c0eb301b3054c9c66444349d221419ac53f16a97c`**；只豁免旧KL-05-01的M2前门禁，保留卡顿事实，不豁免本新增层、不授权S2-c／1440优化 |
| [READ Q/U/C口径](../../../../research/2026-10-20-FT08-read-first-shell-io-ruling.md) | **8,366B／`b107f7c204ca3a17bc64cbc2d79ac4ad22d0d4c33c40295dc43d02acbf965852`**；首次壳本地美术单列；Q查询仍严格无IO，动态通道未验不能称零IO |
| [REC修正批准及R1追加](../../../../decisions/2026-10-20-ft08-rec-ir01-fix-approval.md) | **2,466B／`bc8b7bec830afac379965597ca76c2b794c4741574e956a1f496b28124ca9a54`**；现产品新增有界最近完整恢复摘要及提交标志；D3b必须计实际成本，不能按旧源漏掉这份槽 |

[READ复核](../../../../research/2026-10-20-FT08-stage-d-d3a2-1e-read-review.md)最终现场身份按统筹更正为 **17,247B／`690c8ea6900b5838d80ac930a526e687e328a1d4117cc4dcc6c563bc13efd68a`**，P2不变。[V021计划](FT08-Stage-D-D3a2-1f-plan.md)已固定25,419B／`a85d07faa255e1a3d28a652c49f1d7bf892a2295aab555c47ee38d3d84dc63cc`，只读计划已提交，不是V021运行通过。D3b不越过这两个未验项或M2 C门禁。

## 2. 旧性能证据及不能承接的结论

本次只读原result／报告／源，未执行旧runner或审计程序；以下是历史实测，不是最终88eb产品的D3b结果。

| 旧证据 | 已读实际结果 | 本次使用边界 |
| --- | --- | --- |
| [启用地基FT04回归](evidence/ft08/run-20261019T081651Z-enable/regression-ft04-session-result.json)／[观测Stage A回归](evidence/ft08/run-20261019T084600Z-observation-a3/reg-ft04-result.json) | 两者各176/0，整套驱动wall **13.274s／95.907s**。两个wrapper均373B，SHA分别`7fd264b19e4c503e28327c07b65d6666d01defdf1b10477461d90b6f6cd26a58`／`c8520fe2b3a3e0a488aef17f36787bb1e8fa025303252a3cedba7acd7ed09436` | 不同源、整套含参考算法／保存／启动，不把差值当当前观测层CPU。旧FT04 open默认budget=1000000000µs，不是原8ms帧预算的证明 |
| [FT05 S1/S2报告](FT05-IR02-S1S2.md)／[成本原表](evidence/ft05/run-20261019T004500Z-s2-r3/cost-tables.json) | 成本JSON159,374B／`b0ad2f4320b4b3afe36ca44f06d7cdffa32d1fb84130bd90214070eb961715c8`；源89fc78c8；十场各20冷查，d/dusk各100真热，其他场普通重复不等于cache hit；replica最大31,273.394ms，c p95/max27,447.657ms | 证明旧模型冷预测和采样代价，A1已豁免旧门禁；不能把旧20个冷样本当D3b每模式≥100样本。旧p95为0起floor(.95N)，新合同为1起ceil(.95N)，不混算法或改旧表 |
| [S9 headless](evidence/ft07/run-20261018T084124Z-s9/perf-headless/result.json)／[render](evidence/ft07/run-20261018T084124Z-s9/perf-render/result.json) | 各552/0、k=7；wrapper wall97.857s／84.457s。原result分别287,997B／`4a207d5c952c8c57962a8d2df31e6450154f371ca1d3a07481271e1824159bc8`，287,830B／`dca0b093ee83aa6b17e4422094c459667486fe3b51a5f599b3e73c099cc16464` | 是布局规模测量／旧候选线计数，非FT08新层8ms/堆门禁；headless不能充可绘帧成本；旧seed直接开放场地，不替代本轮真实Commands资格与合法保存取证 |
| [READ报告](FT08-Stage-D-D3a2-1e.md) C记录 | 首次壳从open前到首次可见约294ms，六缩略图资源身份已记；原键begin_cpu_us/end_cpu_us实际为单调经过时间 | 不能拿294ms直接判50ms准备CPU失败或通过；首次壳≠资源/磁盘冷缓存。旧frame／窗口截图不证明JSON/堆峰值；IO未验不由本计划补写 |
| 已验PUB/CASH/REC/LIFE | 有真实发布、零tick突发、7201批、retry冻结、双读及原观察器硬门 | 供选夹具和业务oracle，不把功能绿数／有界字段结构推导成CPU、16MiB、64MiB或1000导航PASS；旧红／audit FAIL／中断标签均保留 |

## 3. 当前端点、计时覆盖与缺口

| 当前文件／函数 | 可读事实与未来需测的部分 |
| --- | --- |
| `session.gd:65,724–770,861–890` frame/_recover/_online | budget8000；原业务absolute deadline进入advance／batch，完成工作后再检查，是协作软截止。同步采集／接纳和原保存会消耗／可能超过该窗口；不能重开第二个8ms |
| `session.gd:779–827,894–942` | 恢复每tick先capture／batch_add，末批seal；在线capture→内存accept或真实save→accept。需串起frame/pump／report／packet／publication／commit，不能只测最终DTO查询 |
| `observations.gd:37,169,196,218` enabled_for_test | false只令三个capture入口早退；初始化、reset、balance、空accept调用、query及Session钩子仍存在，不能直接称完整无层A |
| `observations.gd:39–41,160–329,332–415` | capture/accept/query计时环最多256；恢复batch_add、seal、layout捕获等不全被这些环独立覆盖；accept内含publish与明细，query内含selected。须记录原区间及嵌套关系，不能叠加环均值／p95 |
| `information_projection.gd:47–112`及selected | try_seal数组复制／publish替换／selected按需构建均同步；hold只制造旧DTO，不是CPU切片。当前未见统一派生deadline入口，不能静态声称已满足余量／跨帧预算 |
| `information_shell.gd:172–218,218–457` | 首次open建完整壳；_process按0.2s处理dirty，region另分六帧查询；work_us最多256项，混有空闲帧，不是全部新增CPU。切页／筛选也invalidate，需区分重刷新、查询、格式化、控件工作及首可见 |
| `formal_main.gd:127–158,241,627,955` | 原Main先session.frame、收通知；changed后原刷新会使information dirty。信息壳子节点_process与输入回调也可能在pump外工作，必须按同一可绘帧合并，不只包Main._process便称完整C |
| Obs `recovery/_last_complete_recovery/_recovery_committed` | 现有批准保留一份最近完整摘要；活恢复／最后完整可能是两份不同容器，结束也可能有副本。计活数据及临时峰值，不将其误当无限历史表，也不能按旧“一episode”说明漏算实际持有 |
| 现有测试计量 | 没有读到已验证的Godot静态堆／可重置窗口峰值测量、主线程CPU、共享容器身份／短暂分配正控；不得把候选API名称当通道可用。校准前这些项目均待验证 |

`Time.get_ticks_usec`测的是单调经过µs，**不是CPU time**。新增函数段的经过时间、主线程CPU、首次可见墙钟、GPU／导入／资源载入必须分列。现有spy的只读日志／JSON.stringify／截图／文件hash也会花时间和堆，不能直接带入主样本后称产品成本。

## 4. A/B/C配置与端点校准门（D3b-0）

| 性能模式 | 合同定义 | 当前实施准备／可判边界 |
| --- | --- | --- |
| A_full | 同源、无新增观测适配／信息页层的反事实基线，原模型、保存、队列／输入／时钟不变 | 当前没有已验证的完整关闭端点。优先拟**测试专用参考Session/Main**，从同一固定源以可审阅最小差分去掉新增适配钩子及信息壳持有／处理；逐项列删除点与保留路径，不能借此改业务算法或跨版本用0970de61作A。先提交具体差分／透明性与业务对照给统筹定点核，再用于全量 |
| A_partial | enabled_for_test=false、页关 | 可做现有开关的校准比较，但必须列残留：balance/初始化/reset/空调用及公共UI静态持有等；其B−A_partial不能冒充完整B−A。不得自行扣一个估计常数补成A_full |
| B | 原观测启用、信息页关闭（保持真实核心采集） | 与A相同seed／Commands／Clock／nonce序列；新的摘要／source／核心成本全计。关页不停止观测；独立进程不先开C再关页冒充从未建壳B |
| C | 观测启用＋一个活动信息页 | 区域／运营／研究／设备分别成子模式，不混池取平均。B与C本身可做同源直接对照，但不能用C−B替代B−A缺失的核心成本 |

**D3b-0先过以下门，才执行可据以验收的后续样本：**

1. 固定实际新源、五JSON、引擎路径/hash/编译档位、机器与显示参数；所有测量变体是明确测试差异，产品路径零diff。A_full若不能透明隔离，则全A/B/C比较与完整堆增量留INCONCLUSIVE；可交直接分段或A_partial结果，不宣布总门禁通过。若隔离要求产品seam／公共合同变化，先报，不在此计划授权实现。
2. 用真实业务序列核A/B/C完整world／业务返回／收据／tick、保存和队列发布顺序相同；随机epoch/cursor/实例/锁身份单列。允许协作让出导致pump数不同，但完成同一业务序列，不丢tick、少采、少存或重置world凑速度。A没有观测DTO不是B/C可漏统计的许可。
3. 测量主体为默认真实Session；原RecordingSession作独立归属/正确性lane、所有mount最终硬门保留，不把巨大trace开销计成产品新增成本，也不关闭健康门以少记事。
4. 透明计时器每方法一次super／原参原返回、原属性／缓存／writer锁不变；固定容量，仅保留timestamp/计数/身份，在测量窗口外写盘。计时器空壳正控／开关成对测开销，原始包含与校准值均留，不静默扣噪声／裁负差。不能通过故意sleep、假作业、调deadline制造让出成功。
5. 各计量通道需正控：已知工作段能被归到正确pump/帧；可见帧标记能覆盖子节点／输入回调；内存大块分配→触页→释放能被静态堆监测，峰值可见且已知历史启动峰不遮蔽本窗口。正控是未来自有测试控制，不注入经营结果。通道不可用／不透明为NOT RUN/INCONCLUSIVE，不改权限／依赖凑出PASS。

## 5. job切分与合法负载

下列均为**拟job，NOT RUN**；实际执行名／源／run待派工固定，不在本文虚构run-id。先D3b-0端点，再短功能/正确性门，按标签串行进入CPU→UI→字节→堆→导航→FT04；故障／业务／门禁失败即保留原失败并停止依赖测试，不能换空世界继续宣布整组通过。

| job | A/B/C及输入 | 主测量窗口／产出 |
| --- | --- | --- |
| `cpu-pump` | A/B/C各相同真实参考链、六场普通密集、G/C接触密集、合法probe/forecast，冷／真热／失效分列；C逐页子模式 | 一次完整真实tick／命令、每Session.frame pump、每个可绘帧；capture/batch_add/seal/accept/query/UI并集／独占µs、旧模型/保存单列，原deadline及剩余量、发布/队列顺序、完成泵数 |
| `ui-first-refresh` | C四页分别首次壳／同壳暖页；A/B对应无活动信息页控制；固定1280×720 UI150为主域，代表1920/主题变更单列 | open前→首个完整版本准备→首次可见；累计准备CPU／主线程经过时间／资源与渲染等待分开；5Hz重刷新、无变化命中、焦点/状态/确认/真实结果下一可绘帧 |
| `bytes-counts` | B/C真实0/1/59/60/61窗、同t真实100成功命令、256明细／64分页、六场密集、恢复批／pending冻结；合法数值与schema上界分层 | 每个真实状态的所有权清单、每DTO UTF-8、全活JSON及瞬时副本上界、各容器／标量／接触／页数。序列化在计时/堆主样本外，不能测自己序列化的临时堆当产品峰值 |
| `heap-peak` | A/B/C独立worker同输入；普通／接触密集、首次建壳、60/61替换、实际capture/封存/query复制、pending/retry、REC当前/最近完整摘要 | 经校准静态堆窗口／临时峰值，公共基线和资源/GPU分账；完整新层增量≤64MiB。源/DTO替换、queue_free结束两侧均取点，不只看终态 |
| `nav1000` | C真实四页往返＋选择/筛选/设备分页/事件翻页/关闭重开，B同业务无UI交互；世界中≥65设备及>64真实事件 | 1000次真实有效导航，分10块、每块100；起点/100/250/500/750/1000稳定点与所有瞬时峰值，活节点/闭包/订阅/DTO/缓存/游标引用、JSON/堆、业务不变量、代表图 |
| `ft04-cost` | A/B/C同最终源，原S-02实际7200+500ms余量／3600批／28800cap，另恢复7201、合法维修及冻结retry代表 | 真实start、C0、每tick/每批／末批／save/retry及全部frame/pump；参考算法单独计时；完整episode wall与新增段成本分开，不沿旧1e9预算凑8ms数据 |

负载集至少分三类：**F-ref**原八台参考链／明确2000C测试种子，核普通4ms采集、零tick与60/61；**F-dense**真实六场扩建、G/C/S/U/R/N混合及大量接触，核源/DTO/控件规模；**F-aid**合法到期候选＋现金不足＋有连接客户，确实由原经营产生probe／forecast、真缓存命中与因果失效。全部科技/资金seed明示，不冒充自然成长；用原Commands校验启用与17扩建及逐座建造，World.validate／Codec实际通过再保存boot。

六场bbox **2944**与接触引用 **11776**是保守容器上界，真实最终净地 **1885**不能偷换成2944合法单格设备。记录每场实际mask/净地、台数/类别/等级/面积及接触数；不往不可购格塞设备或用假邻接凑压力。旧S9 dense6/max_u1构造可参考，不能直接跳过本轮启用资格／保存上限核验。源容量／DTO schema保守上界检查另标静态／单元压力，不冒充可达满地图性能。

## 6. 测量窗口、样本与固定时间门禁

### 6.1 时间归属与同域

每个原始区间记录 `mode/fixture/temp/replicate/worker/frame_id/pump_id/business_id/phase/t0/t1`，其中frame_id按真实引擎可绘帧周期统一；多个pump、输入命令、子InformationShell处理、changed回调、页格式化/控件创建都归本帧。若引擎提供的process/render标识映射未能校准，pump结果可交、帧总量必须标未证，不能用两个不同回调的帧号想当然相加。

内部段形成嵌套树：例如capture含try_seal，accept含projection.publish，query含selected；总观测耗时取区间**并集**，独占分项从父段扣子段，不重复计数，也不能只报较小子段。原模型／预测／保存的区间与同步changed基础UI分别标注；新增壳／invalidate成本仍计新层。pump外页查询记无pump但有frame，不能从总帧中消失。计量buffer写盘、hash、oracle、JSON大小检测、截图均在窗口外，原始产品保存留在真实业务窗口另栏。

保留原absolute deadline和进入/退出时间：**8000µs不重置、不延长、不固定预扣一份、不另加8ms。** 核心在已完成业务的本次发布同步捕获／接纳，真实耗时越界照记；仅派生可使用余量／后续有界帧，保旧完整DTO。deadline用完后派生仍在同帧工作也计总量，不能以不在Session.frame内为由免计。普通无故障载荷gap、无限stale／积压源、业务等待派生、按墙钟少跑业务、保存/队列顺序改变均为FAIL；不能用gap保性能或以A1抵消新增成本。

### 6.2 不可静默放宽的门禁

| 量 | 门禁／报告要求 |
| --- | --- |
| 单次真实tick或命令新增采集／合计 | **p95≤4000µs、max≤16000µs**，含复制、必要封存、大整数；原模型/保存耗时另列。直接内部测量及B−A、C−A原差值同时报，不只看两个噪声wall之差 |
| 一次Session pump／同一可绘帧全部新增工作 | 两者分别 **p95≤8000µs、max≤16000µs**；同帧多pump／多命令合并。4ms＋8ms不是可累计新增许可 |
| 单次有界DTO投影 | **p95≤8000µs、max≤16000µs**；cache hit／真实miss分组，不能用大量无变化返回稀释重算 |
| 首次完整页面准备 | **累计准备CPU≤50000µs**，每切片仍受pump/帧门禁；另报首次可见wall和等待泵数。引擎启动／导入／shader／资源读解码单列，不能从失败里无依据扣除 |
| 刷新／响应 | 重型刷新≤5Hz；无相关版本/选择/筛选变化不重投影；状态/焦点/确认按钮/最终交易结果下一可绘帧响应。200ms显示节流不许旧资金或目标参与交易 |

计时原语若仅是`Time.get_ticks_usec`，字段明确写elapsed_us，不称CPU。50ms CPU门须有校准的主线程CPU通道，或证明工作全在主线程且以对应准备段wall并集给出保守CPU上界；若存在未归属线程／等待无法分离、或wall超限但不能判断CPU，则CPU门留INCONCLUSIVE，不偷换名词。首壳资源耗时按READ Q/U/C记录用途/路径/冷暖，既不能把资源全算成投影CPU，也不能将首次open全程抹掉。

### 6.3 样本规程及长样本成本

- **每夹具×模式×要判定的操作类别**先至少20次同型有效预热，再记录至少100个原始样本；各模式顺序用ABC/CBA/BCA等平衡轮换，输入完全一致。p95=升序第ceil(0.95N)项（1起），同时给N/min/p50/p95/max、超4/8/16ms数、缺失/超时数。不得改旧S2表的旧算法来冒充新测。
- 一个跨很多pump的真实冷forecast只算**一个冷业务操作样本**；其中上百pump可用于pump分布，但不充100次冷操作。完整恢复同理：pump/tick样本和episode样本分开，不将7201秒视为7201次完整恢复样本。
- 普通同Session连续tick必须保留真实业务变化；冷／热比较若需重复同一输入，则每重复fresh合法Session／原Store boot，或以已审透明模式重建同一已保存输入，不回写运行中world/ckpt/job。真热须由原产品真实运行建立有效forecast cache，下一次实际命中计数为正；不能手填cache或把同世界普通重复叫热命中。
- 首次壳测量每次fresh Main/shell，20个牺牲实例只能预热引擎／资源，不能先开被测壳。区分壳冷、进程首次、资源cache、系统页cache；系统冷热未知就写未知。新进程少量首样本只能描述冷启动现象，不以N不足的记录声称p95门禁通过。
- 每worker拟沿既有**180s watchdog**作初始安全边界，短区间先核端点；100样本可拆多个固定标签/worker，完整保留顺序与所有样本，不能截取最快100个。六场重forecast旧单次可到31s：仅100冷×3模式就约9300s（约2.6小时），尚未含预热/启动/页别；这是按旧上限量级估算，非新源工期承诺。不得把180s内少量记录写全测；更长执行安排需统筹据pilot与当前授权核定，不自行抬watchdog或降低N。

## 7. 数量、规范JSON与真实静态堆

### 7.1 数量和字节固定门

| 容器／载荷 | 实际计数与门禁 |
| --- | --- |
| 在线窗 | ≤60整桶；每场当前41经营标量、上限48，**14类C/RP另计**；六场当前344／预留386槽（含global14），presence/身份/封套/opening等另计字节，不能嵌套逐设备/逐事件历史 |
| open/恢复 | 各7scope×14类固定槽；现产品活恢复＋一份批准的最近完整摘要逐一计量，不能漏副本，也不能多建历史表 |
| 侧车／派生 | 1活侧车或同一对象转冻结态；单最新全局源、每设备≤32标量＋有界接触引用；selected旧DTO有界；current/pending/latest/meta/buckets及准备中暂存都入所有权清单，不保60份全设备报告 |
| 明细／页面 | ≤256明细，API每次≤64；设备页实现当前64，上限128；不新增不存在的128参数或改UI来凑测例。一个活动页DTO＋一个区域摘要，旧控件/闭包/游标不随导航累积 |
| 单DTO | **规范UTF-8 JSON≤512KiB=524288B**；包括元数据／完整金额/ID，不能截数字或用字符数代字节；单个observation_view、cash_events和实际页面DTO分项标明，不混为同一种对象 |
| 全部活观测JSON | **≤16MiB=16777216B**，包括侧车／准备态／当前与最近完整摘要／活动DTO及临时真实副本；技术3/5/5MiB分配是估算，不是允许两份完整raw报告并存 |

规范编码固定键序、无空白、UTF-8、规范十进制及原标量类型；记录normalizer版本与样本，不能在字节测试时把整数转float或截金额。内部Packed数组等需透明规范化，保容器语义和所有数值。对真实共享引用只有在身份端点证明时才去重；**内容hash相同不等于同对象**，两个相等副本都算。不能核共享身份时给保守载荷上界／限制，不把JSON多算或少算直接冒称真实堆。

按真实持有根列所有权：Session.observations全部业务容器/最新source/cache、`_obs_pending/_obs_batch/_obs_before`、页面保持DTO／摘要／确认展示、原始报告中新增保留引用／临时复制。基础world及原有report若仅被共享且原来已有不重复算新层，但新增复制不能藏在“world”名字下。测量器保留的历史样本在外部流，不算产品持有；测试若自己长期存DTO/字符串必须剔离主样本并单报。

真实合法世界金额受int64／JSON约束；64位十进制统计字符串与第65位负控沿CASH的分层。可另做DTO schema最长字段的保守尺寸检验，但要标**静态／适配载荷**，不能把64位数塞进world.coins声称真实经营，不能以10000合法适配包替代真实Session100成功零tick命令／运行堆。

### 7.2 堆通道与瞬时峰值

**同源、同夹具、开/关新层的Godot静态堆峰值增量≤64MiB=67108864B**。候选监测为固定引擎的静态内存当前值／峰值监测；其API可用性、debug编译／release行为、粒度、重置能力和线程覆盖**本次未运行核实**，必须在D3b-0用自有分配/触页/释放正控验证。不能用RSS、进程物理峰、JSON字节或节点数替代静态堆。

独立worker匹配共同资源预热／基础world／渲染配置，记录阶段基线、窗口绝对峰和基线校正值，按业务步骤/边界配对；同时报B−A、C−A及C−B，不裁负值。startup历史峰若高于工作窗口且计数不可重置，不能由“峰没涨”断言无瞬时分配。主线程函数前后采样也可能漏掉`duplicate(true)`／字符串／控件临时峰；**窗口峰不可见就留未证**，不擅加权限、原生扩展或新依赖。

图像／导入缓存／GPU按同等预热单列排除，新增信息壳控件、闭包、索引、Variant/Dictionary/String／冻结侧车及实际临时副本都计入。首次C含建壳，不能先建完后换基线以消掉壳增量；B需另起从未开页worker，不能关闭C后把已持有的壳算共同基础。可见窗口中的系统资源冷暖和脚本堆分配各有局限，不能只取稳定后持有量过64MiB门。

## 8. 1000次真实导航及引用增长

定义一次有效导航为原页面／场地／筛选／选择／分页／关闭重开中**确有目标变化且原逻辑完成**的操作，不以重复`show_page(同页)`或1000次不变query充数。按可重建固定序列10×100：覆盖四页、两场、类型／状态过滤、≥65设备翻页、真实>64事件翻页、选择被筛选隐藏及跨场清选择、关闭／重开；不发交易/nonce/apply来把只读导航变成经营压力。

主测试冻结业务双钟，boot通知由原Main处理后硬核稳定；另设publication/rates/主题变化的真实业务变体，分别有原命令/step来源，不能与“导航本身不推进”混池。各checkpoint保留world/pending/I/L/queue/核心账不变或对应业务独立期望；读者不调用take，主控所有权不动。

每个操作测瞬时节点／DTO／内存峰，checkpoint等待原queue_free自然处理后核稳定持有；不强行free产品节点、断订阅或清cache来保证不增长。跟踪旧页控件/闭包/信号绑定/持world引用/旧cursor，逐块报告绝对数与增量；有界缓存首次填充与随历史线性增长分开。无泄漏阈值不得凭“涨得不多”自定；超既定容器上限或保留旧页链为FAIL，端点不足无法追踪引用则未证。

截屏只留起点、代表中段、1000终点及异常；不为每次操作保存1000图污染CPU/堆。原始有效操作序列、完成版本/焦点/页/选择/ID、checkpoint引用与bytes/heap保留；该合成引擎路径不是native／真人／Windows，也不替代D-C01全分辨率UI验收。

## 9. FT-04新增观测层成本专项

读到 `ft04_session_runner.gd:106–113` 的open默认 **1000000000µs**，S-02 `:251–307` 在start内完成7200及28800cap并用同步`ref`另算期望。**不能原样跑整套后称8ms同域，亦不能只把默认值改8000而保留“start返回即ready”断言。** 旧文件／旧测试／旧95.907s记录均不改。

拟新增测试驱动承接原合法seed／业务期望：真实Session.start前注入双钟，预算原8000；start可能只完成C0／部分作业，后续保持时钟原frame直到真实完成。核相同7200500ms间隔→7200步、500ms余量、两批3600、C0及4个成功代；cap用原10h间隔→28800 credit／7200000ms trunc／八批，真实next_job／last_report／币RP与合法原参考算法一致。另有7201末尾1秒与已批准REC旧事实区分，不用7200代7201或反过来。

分段保存start/catalog/Store.open/首次recover、C0、advance模型／probe／forecast、每tickcapture/batch_add、末批seal／accept、真实commit／解码／改名、原UI及新增页面；`ref(w,n)`／oracle／Codec对账放在被测窗口外并单记实际耗时。新测试序列不调用 `_recover(FAR)`／`_online_tick`绕预算，不修改SAVE_EVERY/BATCH/cap或省略现金以提速。完整套件若后续统筹另派，单列旧大预算功能回归与新8ms专项，不以同名FT04混为一项。

A/B/C各同输入从头独立运行：A/B可覆盖真实on-open恢复；C在Main.boot返回后最早合法打开页，明确第一pump尚无页，不能声称start前信息页已活动。如另取“已建壳→真实离线间隔→原Main通知→原frame”的C全活动恢复窗口，要单列触发差异与相同credit／业务结果，不手写resume_hint或假C0。

包含cap／批末／合法维修保存及冻结重试代表，用来测峰值和一次侧车转态；**不代替V021 W/R/N/D实施／12次门禁**，不在等待期先跑重试。每episode完整wall、各pump／帧新增段、总模拟秒／保存次数／pending峰值和机器负载分列；若只够一个episode，则episode p95未全测，不能将数万tick当100次恢复。先短片段核模式与端点，再按获准时间块采足；长负载超窗口即保存已完成标签、partial及未跑表，不静默缩地图／取消现金／少模拟秒。

## 10. 实施边界、失败保留与停点

未来每run应有：实际fixed source／五JSON／采用与批准hash、A_full或A_partial测试差异与残留清单、原guard／真实App／argv、机器/OS/引擎/渲染/UI参数／负载、seed资格和保存、逐operation/pump/frame区间及来源、业务正确性对照、原始µs/p95算法、bytes/所有权与heap通道正控、冷暖／首次可见分账、1000有效导航记录／代表图、FT04模型与参考算法分栏、全mount观察器健康／trace、所有FAIL/NOT RUN/INCONCLUSIVE、索引SHA256SUMS及自包含README。当前没有创建这些运行产物。

启动纪律沿已验版本：EF-P5-TEST/Godot/Energy启动前后互斥、HOME隔离／自有验证根、原启动守卫及真实App路径、默认目录只lstat元数据且绝不读写内容、自有canary、异常即停。不因性能测量自行换非隔离启动、不关闭安全保护省成本；保护开销在模式间相同并披露。IO root／系统观测权限由用户另决，不由D3b计划继承。

失败分四层分别保留：**业务或完整观测错误**（立即停依赖）；**端点不透明／测量通道不足**（未证，不能PASS）；**已验证通道下预算超线**（如实FAIL/未达，不改阈值）；**未采满／超watchdog／用户互斥**（partial／NOT RUN，不把未执行判产品失败）。原raw／错误行／中断／失败final原样归档，新源／夹具／计量修正只用新run标签，不覆盖红证据、不挑样本、不把不同源拼成整轮PASS。

本次只读结果：已列A/B/C测量边界、端点缺口、预算/样本/成本、字节与真实堆区分、导航/FT04专项及不覆盖项。**产品／测试零改动；V021、D3b、D4均未启动。** 不优化S2-c／1440预测，不修改经营/保存/Codec/WorldStore/五JSON/公共DTO，不跑全P1–P4、Windows/native/真人，不补READ动态IO、不关闭IR-READ-01/P2，不出M2／PR／push／合并。

下一步：只归档本文并回报固定字节/hash，继续待命；用户IO决定到达按统筹处理。后续真正D3b须先确认A基线/堆/CPU/帧归属端点与长样本执行安排，再另派实现；执行者交review、由独立审查及统筹验收，不能以本计划或作者自查解除门禁。本次是计划交付通知，无需用户重答已定合同。
