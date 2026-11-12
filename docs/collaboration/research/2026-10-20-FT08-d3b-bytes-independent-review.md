# FT08-D3B-BYTES｜非执行者源码／证据独立复核

2026-10-20 任务；本次复核跨北京时间 2026-10-21 零点。**结论：有一项 P2 需小型补测／收口；现有 PARTIAL 的实际运行、字节、数量与结构事实可以承接，但不能按报告的 B/C 表述认定活动 C 页的 100 次零 tick 命令已测。此次新发现 P1/P2/P3＝0/1/1。** 没有发现产品字节超线、数量超线或产品业务 FAIL；P2 是测试覆盖与交付表述不一致，P3 是 v3 顶层固定源身份仍混入 0R。

实际 API 最大 76,487B、产品持有根最大保守和 528,577B、固定已执行路径的静态并集上界 10,394,101B，以及实际数量／F-dense 结构均有可核原件。它们不代表全输入的 512KiB／16MiB 门、活动 C 页突发、CPU／frame／heap 或 D3b 整体通过。建议只补一个有明确边界的 bytes-counts 收口任务，保留本批 PARTIAL 和全部旧失败，不直接启动全量／D4。本报告不关闭任何任务，不代替统筹终验。

## 身份、顺序与方法

- 复核者：本次 Codex 独立会话；运行时 GPT-6，精确后端型号／档位未独立核实。session `01a15a06-5542-7882-812d-87f9cba10210`。
- 开始 UTC **2026-10-20 15:56:12**／北京时间 **23:56:12**；45 分钟截止 UTC **16:41:12**。本报告先写入独立结论，最后才读取本任务 PM 首验；阅读顺序和差异对照见文末。
- **未参与执行、未参与 PM 首验、未启动引擎、未自我验收、不代替统筹终验。** 未运行 Godot／游戏／Godot parser／仓库 analyzer、runner、driver、guard 或 oracle；未 fs_usage、sudo/root、派工或创建子代理。
- 只用只读 Git、源码／日志阅读和本会话独立的 Python 标准库片段，重数 JSON、规范编码比对、哈希、内存中的 tar 成员比对及 mask／footprint 算术。没有导入交付测试程序。下文“已验证”是本次静态／已有证据核验，不是本会话重新运行游戏。
- 唯一新增文件为本报告；不改产品、测试、交付物、旧证据、判据或任务状态；无 commit／PR／push／merge。
- 已恢复研究根 README、当前阶段、唯一 Idea、FT-08 任务、产品 AGENTS／PROJECT、协作试点补充、需求地图、会话政策及锁定规范第 3、7、18–21、23 节。历史阶段／分工不覆盖本轮单任务只读授权。已读用户指定的 0R 终验、0R 两份复核、本次报告／交接／计划与证据。

**输入缺项（已验证）：** 接手卡 `R/tasks/coordinator-handoff-20261020-1655.md` 实际 59 行／5,901B，SHA256 `161e5e010f01570ee63f4488719d5a50322673ec52f8494a4c7db505a0d60b6e`，仅到 L54–59 的 19:0x 补记；没有所指 23:32／23:54 补记。不冒称读到这些补记，不补造统筹批准。当前明确复核授权及固定交付足以继续；该既有入口失配不另计本任务缺陷。

定位约定：

- `R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
- `P=R/product/energy-factory-formal-f1`
- `E=P/docs/verification/evidence/ft08/run-20261020T150825Z-d3bbytes`
- `E0R=P/docs/verification/evidence/ft08/run-20261020T132550Z-d3b0r`
- `runner=P/tests/formal/ft08_d3bbytes_runner.gd`；`launch`／`analyze` 为同目录同前缀的 `launch.py`／`analyze.py`。
- `报告=P/docs/verification/FT08-Stage-D-D3b-bytes-counts.md`；`交接=P/docs/handoff/handoff-ft08-d3b-bytes-counts-20261020.md`；`计划=P/docs/verification/FT08-Stage-D-D3b-plan.md`。
- 下文源码行号绑定固定 HEAD；JSON 使用文件及键／记录条件定位，数组下标从 0 起。

## 固定身份与分级

以下 SHA／身份均已独立核对。报告、交接、计划还逐字匹配 HEAD 的 Git blob。

| 对象 | 值 |
| --- | --- |
| 分支／HEAD | `test/ft08-d3b-bytes-counts`／`39682ad4fd3de096d45b167db9b67f98caf7fbe8` |
| 实现提交 | `609f8ccf2bf51a93c6550ba1149cb5065f77d451` |
| 父交付 | `788631cd0db13b0bac74838778ea8226bfb6ce6b` |
| 产品锚 | `e6bfa1bbeb31353561231d1ea056ce1b10a9876f` |
| 报告 SHA256 | `fa96f5e64aabaf9bb3bfc3101736f62550e9107c191a0c0ca3dc47753254255c` |
| 交接 SHA256 | `7da4af07f9dce9cedec9b0b331ba690efebdffa5e8ffdfadff5650fed50631de` |
| 计划 SHA256 | `3796c547d82e1c4fe414c783d181d08920123f9ff95837292d2c5f6881175c02` |
| v3 执行包 SHA256 | `bc5895540b4f3a517ea53bcc376084d4088d86828cdbc4af79024341b5e58b8d` |
| E/SHA256SUMS SHA256 | `82142d57e584717f54d09af114e55828576a5509532d517ca1965535408ed570` |

| 级别／编号 | 明细与影响 |
| --- | --- |
| P1＝0 | 未证实产品破坏、越权或重大真实预算超限。 |
| **P2-BYTES-01** | **C 活动页的 100 成功零 tick 命令未执行，却被 B/C 表述涵盖。** runner L321–339 先完成两轮各 100 个命令，第二轮到 L339 才首次 `page_cycle()`。计划 L60 定义 C 为一个活动信息页，L78 要求 B/C 的真实同 t 100 命令。源码与 raw 证明第二轮命令期间页未打开，不能承接该 C 子用例。详 D。属于测试覆盖／报告限定缺口，不是产品 FAIL；需最小补测，或在新补充件中明确撤回该覆盖并继续留待验证。 |
| **P3-BYTES-01** | **v3 顶层 `fixed` 整块仍为 0R。** parent、branch、archive SHA 和 overlays 沿用旧包，与 bytes 专属入口／源清单相冲突；现有实际运行可归属，故非阻塞元数据问题。详 G。与旧 P3-D3B0R-01 同一执行包清理链相关，不能据修正旧入口就宣布身份完全收口。最后对照确认本项就是 PM 的 **P3-D3BBYTES-01**，两个编号指同一项，不重复计数。 |

上述是**本次新增复核计数 0/1/1**。0R 已有 P2-D3B0-02/03/04、frame FAIL 和原 P3 记录继续保留；不把它们消掉，也不把相关 P3 不加区分地重复累加成产品缺陷。

## A．交付边界

**已验证。** 实际 `git diff --name-status`：

| 比较范围 | A 新增 | M／D／R／其他 | 分布 |
| --- | ---: | ---: | --- |
| 产品锚 → HEAD | **1,371** | 0 | docs 1,349，tests 22 |
| 0R 父 HEAD → HEAD | **695** | 0 | docs 689，tests 6 |

不是只查产品白名单：整棵已提交树均只有 tests/docs 新增路径。因此产品、五 JSON、公共 DTO、保存、旧 tests／driver／旧证据零 diff；新测试正好 normalizer／obs／store／runner 四个 GDScript，加 launcher／analyzer 两个 Python。tracked status 为空，既有 untracked source/cache/uid 等没有清理。

分支引用及最近 reflog 均早于 bytes 执行开始 UTC14:50:16：feature=`e6bfa1bb`（10:42:40+08）；D3b-0=`f4392d2d`（20:27:40）；0R=`788631cd`（21:57:35）；V021-R1=`210ccc5e571720b351d8a741adc7e7ce41c06449`（16:54:37）；READ A1/B1/B2/B3/B3R1/B3R2 分别仍为 `b9119116/5cd44bdd/1ea48be0/991ac7bf/ec024949/bd72be26`。V021 原分支仍 `26000546`。未把其他分支专属文件不在当前树误称删除。

**已验证源归档。** E/source-manifest 的 **1,550 originals＋4 overlays＝1,554** 成员，与 source-fixed.tar.gz 和现场 source 对应文件逐项 SHA 相同；originals 的 Git blob 身份与固定父源逐一匹配，overlays 与交付 tests 相同。source archive SHA `ae7d00884a72937831f83e69adb2332bc06be95e1586078f279260bcface0478`。texture archive **1,394 成员／697 对**，cache SHA／asset SHA／source_md5 全匹配。五 JSON 与 environment 登记全匹配。定位：launch L130–155、E/source-manifest.json、E/provenance.json。

## B．计数、索引与旧失败

**已验证，独立从各 `result.json.results[]` 重数。**

| job | 数组长度／非 true | timing.exit | stderr |
| --- | ---: | ---: | ---: |
| normalizer | 36／0 | 0 | 0B |
| windows | 6,940／0 | 0 | 0B |
| dense | 9,645／0 | 0 | 0B |
| recovery | 156／0 | 0 | 0B |
| 合计 | **16,777／0** | 全 0 | 全空 |

`analysis.json.checks[]` 长度 **7,253**、非 true **0**，等于其封套；counts-independent 登记 **51,578/0**。后者是执行者第二实现自查计数，本复核不冒称重新运行那 51,578 项程序。本会话另从所有 **123** 所有权快照、**4,026** DTO 流记录重数／重编码，并检查 **3,942** 个桶记录的字段与分类；这是独立只读核验，不是新增性能样本。

8 个 mount、4 个 required Recording：normalizer/windows/dense/recovery 分别 1/3/2/2 mount，每 job 1 个 required；其余 4 个 exact RealSession。各 `observer-runs.json` 的 bound/base_bound/explicit_default/health 与 final gate 一致。原最终门 `ft07_ui_runner.gd:261–291` 未改；new Obs 每方法一次 super／原参原返回，adopt 逐原属性 `is_same`（`ft08_d3bbytes_obs.gd:7–54`），没有把 Recording 巨大 trace 当成本测量。

**已验证索引：** E 的 **686/686** 哈希正确、无重复项；Git tracked **687** 与索引集合差集**只有 `SHA256SUMS` 自身**，无其他漏项，也无索引指向 untracked。E0R **376/376** 同样全匹配，其索引 SHA `8743deefbd3bd93dcd46980e36e5f7487ae9f78810311803a43949a6e67a69cc` 未变。

**已验证历史保留：** history-index **357** 项逐一核原路径／副本／登记 SHA 三方相等。首 run `150033Z` 的 compile stderr 仍为 `StoreProbe.new` 缺两个参数的 Parse Error，exit=-15、stop=`script error`；这是 launcher 停止自有子进程后的结果，不改写为成功或产品失败。次 run `150140Z` 绿测保留，随后计量补全另起最终 run。0R frame 的 exit=-6 和 stdout signal 11／回溯仍在，旧业务／channels FAIL 经原索引和零 diff 保留。最终 16,777 不混入历史绿数。

## C．512KiB、16MiB 与所有权上界

### C1．规范编码与单 DTO

**已验证。** normalizer L8–57：整数用 `str(int)`，不经过 float／JSON.parse；字符串 UTF-8、成员名排序、无空白、数组顺序保留；Packed 数值／字符串数组透明展开且另记类型；整数键转字符串并检测冲突；float 另支处理、展开指数。已读样本包含大于 binary64 精确整数范围的 `9007199254740993`、int64 两端、1.0、1.25、负零本次输出0.0、中文／é／转义、PackedInt64 和整数键。

本会话使用任意精度整数与 Decimal 的独立编码片段，对 **141 份 states／DTO 最大原件逐字匹配**，全部 root 的单根 bytes／sum、最大 DTO 的 raw bytes／SHA 全匹配。原 `result.json` 继承模板的数字浮点化不影响这些原始载荷；载荷由 Norm 在 parse 前直接编码，见 runner L28–32、69–76、167–175。

| 真实 API | 最大规范 UTF-8 B |
| --- | ---: |
| observation_view | 7,609 |
| cash_events | 18,638 |
| field_enable_quote | 2,271 |
| sell_quote | **76,487** |
| sell_issue_nonce | 76,476 |

页面读出 region/operations/research/devices 为 **42,642／42,643／42,705／53,965B**，是控件文字／上下文的适配封套，不是产品持久整页 DTO。4,026 个返回记录都低于 **524,288B**。正常样本记录与原返回探针一致，最大 API 的裁定**仅覆盖实际返回／固定路径**。

512KiB 的 524287/524288/524289、16MiB 的 16777215/16777216/16777217 控制，`within` 分别 true/true/false；是测试预算比较和编码长度控制，不是产品存在一个拒绝超大 DTO 的 API。64 位十进制统计串 bytes=66/67，65 位 Big.valid 拒绝，未塞入 world.coins。静态数字宽度最大 160,159B 保持数组基数／枚举、故意放宽金额串，**不是全 schema／所有合法极端输入的证明**（报告 L38–56；analyze L59–77）。

### C2．所有权、共享与实际最大根

**已验证。** runner L9–10、197–252 的持有根覆盖 Observations 的业务容器／环、Projection 的唯一 source／selected／发布错误边界，Session 的四个 `_obs_*`，信息页 request／sale／ID／cursor／视口／隐藏及显示文字，整个既有 I/layout_pending，以及恢复通知／Main 展示与持有参数。Session world／原 last_step 的原有共享持有未重复冒称新增层；新 source 数组明确复制。

没有按 hash 或相等内容去重；连已经证明同对象的别名也重复计入，故这里是**保守载荷和**，不是精确对象堆。Dictionary／Array 别名／相等副本正负控有效；Packed 不使用身份去重。本次独立重数身份表：latest.fields 与末桶同对象 **76** 个 checkpoint；return 是 pending **14**、return 是 batch **5**、pending.seal 是 published source **5**；不能把其他空根的 false 当业务失败。dense 的 **168** 个原数组／source 数组身份记录全部是不同 Array，未漏算这些复制件。源码对应 `information_projection.gd:41–94`。

| 量 | 本会话重算 | 定位／含义 |
| --- | ---: | --- |
| 最大产品根和，去掉整个显式 probe 临时根 | **528,577B** | dense/states/0028.json，ownership label=`dense-confirmation`；该行总和528579含空临时根 `{}` 的2B |
| 最大含 probe 返回临时根和 | **680,820B** | dense/states/0029.json，label=`dense-issued-DTO`；其中实际产品根527822B |
| 静态临时并集余量 | **9,713,281B** | temporary-allowances.json.allowances |
| 固定已执行路径的合计上界 | **10,394,101B** | 680820＋9713281；低于16777216，余量6383115B |

这里不能把528577与9713281相加替代报告公式；报告实际使用更保守的680820。probe 保留 quote/issued 是测量调用者临时根，不能说成产品长期 cache。原 Shell.open_sale 确有局部 q/issued（information_shell.gd:459–476），所以把其同时计入再加临时余量是保守的。

### C3．静态临时项裁定

**算术已验证；“足以覆盖列明合法路径”是基于源码的保守推断，不是实测瞬时峰。** 逐项字节为：

| 临时站点 | B |
| --- | ---: |
| capture／packet／metrics／seal | 140,769 |
| batch 输入／返回／seal | 55,341 |
| accept 第61桶／挤出旧桶／cash／latest | 20,633 |
| view／selected／最近完整摘要副本 | 20,624 |
| 明细列表／64行页副本 | 110,601 |
| UI 格式化／旧控件／ID 列表 | 221,989 |
| sale quote／issue／refresh／编码文本 | 611,896 |
| Layout／邻接辅助与两份 world | **8,531,428** |

对应 analyze L241–280 的公式逐项吻合；产品源码 observations L160–192、228–259、283–408，projection L97–104、113–185，Shell L381–416、447–476 具有所列复制／临时站点。第61桶及257条明细的短暂 append 不是稳定数量门失败；静态并集已另留桶／明细余量。数量门指返回／持有状态的有界环。

最大项独立算术：

```text
936 × 64 × 104          = 6,230,016
8 × 11,776 × 20         = 1,884,160
2 × 208,626(world JSON) =   417,252
合计                    = 8,531,428B
```

该式没有改变每设备观测源≤32门，64 是多个 Layout 临时站点合计的保守槽数。已亲读 `SingleSale.items`（model/single_sale.gd:12–16）、Layout.normalize_intent／match_rows／quote／key_doc／_cooling（layout.gd:122–176、209–247、281–383、637–684）及 Thermal.adjacency（thermal.gd:26–44）：

- 本次单售只从合法场地删除一台，目标集不重叠，normalize 不生成二次方 OCCUPIED 对；没有新增 cooler，after_new 不生成任意规模的新设备记录。
- 4 输入＋4 normalize＋8匹配索引＋3标量列表＋17 key_doc／items＋8冷却行／映射＝44，向上取64；单售实际最大场仅346台，式中使用全局936台。短键≤32字节、值≤65字符加 JSON 引号／分隔符可落在104B槽内；本次字段实际更短。
- 全局11776＝2944 bbox×4，不是实测物理接触；八份这种引用表明显高于本次单场合法几何／邻接需求。两份完整world进一步重复计了原有行引用。

因此接受**固定已执行合法用例的静态载荷高估**；没有证据要求将其判成测到8.5MB分配。其范围不能延伸到非法布局巨大错误列表、任意未来输入、所有类别／等级、活动C页100命令、1000导航／长FT04，也不能将未序列化的 Node／闭包／Variant 开销算成已经验证的64MiB堆。

**512KiB裁定：实际 API 记录通过；全输入门仍开放。16MiB裁定：已执行路径的根与静态并集可限定承接；不是全输入或 allocator 峰值验收。所有权裁定：未见基于相等内容去重造成的漏算，静态上界的适用前提必须保留。**

## D．数量门、真实命令及新增 P2

**以下已验证至原件和源码：**

| 门 | 实际核验结果／定位 |
| --- | --- |
| 0/1/59/60/61 | B、名为C的后续页面运行各取点0/1/59/60/60；t61最早桶t_begin=1。Windows所有权流及 runner L321–370；最多60，继续至129。C在t1之后已开页；C最初0点在开页前，另有t0开页后的真实快照。 |
| 每场／六场 | 逐桶经营叶标量41，≤48；六场41×6＋14×7＝344；386＝48×6＋14×7是预留，不冒称实有386。无桶内逐设备历史。 |
| open／恢复 | open_cash每份7×14；32份非空recovery、18份非空last_complete均7×14；presence／封套／opening等另入JSON。 |
| 明细／API | 真实129tick的258条事件后保留256、clipped；B/C事件页各64/64/64/64、256唯一cursor、末页next=null；65返回BAD_LIMIT。原UI实际用32（Shell L447–448）。runner L352的“259th”仅断言名不准，报告正确写258，不据名称改原事实。 |
| 设备页 | F06六页64/64/64/64/64/26，346个唯一ID；按钮数与本页相符。当前64符合128上限，未造128参数。 |
| source／设备 | 唯一最新source，936设备；从实际列独立累加得最大11标量≤32；C/G邻接1457条，每条在独立重建物理设备对中，≤11776。 |
| selected | held旧selected前后499B同对象，真实t62 source替换；遍历观测持有根不再含旧source。限定既有hold测试开关，不代表1000导航无泄漏。 |
| 侧车／恢复 | 原恢复3＋2秒，当前／最近完整为两个不同Dictionary；首次写失败＋3次retry共4次logical write失败，pending包与世界身份保持、publication不变；成功只增1并释放。runner L565–606、对应result名／ownership。 |
| 环 | capture／accept最大229，query最大256，≤256；计时值不作CPU／p95数据。 |
| 同 t 命令的业务真实性 | B、名为C的两轮各100次priority交替sale/research成功、不queued；原始文件每条t=0、publication连续1..100，余额不变、桶0。不是同值拒绝或静态适配包。 |

**P2-BYTES-01 的确切缺口（已验证）：**

1. 计划 §4／L60 的 C 合同为“观测启用＋一个活动信息页”，§5／L78 的 bytes-counts 指定 B/C 真实同t100成功命令。
2. runner L323先boot；L328–337完成100个命令；L338记录状态；**L339才第一次 `page_cycle()`**。该函数 L307–318 才调用 `_open_information`。
3. 原 Shell `_ready` L63–66设visible=false；`open/show_page` L172–184才设visible=true并增加_request_serial。原mount只boot，不开页（ft07_ui_runner L216–224）。不存在测试前隐式开页。
4. `windows/ownership.jsonl[label=windows-C-100commands]` 指向 **states/0022.json**：InformationShell.page_context 的 `_request_serial=0`、`request={}`、`work_us=[]`、focus_key为空，与初始关页态一致；`page="region"`只是默认值，不能作为活动页证据。该snapshot SHA `93711507167ba0473f1465abb37452a248856a379d47bb1256a63fea2cda74c6`。C-100-commands.json SHA `d0bf8707590896fe649e3add7cf1f8ebdfe8d03caa132378b686955d43e50f98`。
5. 报告 L27／82、交接 L26、执行包 `jobs[job=bytes-counts].fixtures.F-ref` 写“B/C各”会把这段 B 等效命令窗算成 C 活动页突发。**活动C页期间100成功命令及对应页持有／刷新所有权组合是待验证项**，不能由之后开页或真实100命令总数代替。

这不撤销两轮100成功／零tick／publication的真实结果，也不抹掉后续C在线窗／页面检查；不推断产品在缺失场景必然超限。dense-C亦在t61后才开四页（runner L476–494），应理解为“dense业务→页面检查”的阶段序列，不当成前61tick一直有活动C页。

**数量裁定：已实际观察的容器数量符合门；C活动页零tick突发的覆盖没有闭合。** 最小修正见 H，不要求重跑全套性能。

## E．F-dense 结构与实际 boot／经营

**已验证：本会话从原world设备及固定五JSON的mask_rows／footprint_r0重新计算，不使用旧0R总数作为输入。** 逐设备复建格点、检查购地可达／无重叠、对右／下邻居数物理边及去重设备对，再与新dense-structure及recount比较：

| 场 | bbox | 净地 | 台数 | 占地格 | 物理边 | 唯一设备对 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| F01 | 192 | 128 | 62 | 123 | 151 | 127 |
| F02 | 320 | 210 | 104 | 197 | 238 | 199 |
| F03 | 432 | 246 | 122 | 231 | 274 | 230 |
| F04 | 448 | 250 | 124 | 233 | 287 | 239 |
| F05 | 616 | 358 | 178 | 349 | 466 | 389 |
| F06 | 936 | 693 | 346 | 669 | 880 | 740 |
| 合计 | **2944** | **1885** | **936** | **1802** | **2296** | **1924** |

每场N1–N4/U1/R1/S1各1；G1/C1依次26/29、42/55、50/65、50/67、81/90、157/182，全部L0／rot0。实际位置／mask／设备对集合均与raw完全相符；命令数组实际**958＝5启场＋17扩建＋936建造**，全部true。

runner L375–438走原Commands，不直接填enabled／expansions／devices；全科技closure／9000000000000000uC是明示测试seed，不称自然成长。runner L135–154走World.validate、Store.commit、Main.boot；dense result保留相应检查、62个原frame tick和最终行。18份各job存档信封payload SHA全部正确；dense-C原Codec列式设备表在t45/60/62均**936行**，几何／类别／等级与seed相符，最高seq6/t62；列式格式由codec.gd L22–31说明。

dense-structure SHA `6890ebf1bf389712108de0f0db72638452fdefbfb94d6bb071b544da54897f3f`；dense-source-counts SHA `448bff639d264290ee5e8794a55014ec19b1a6294ec66062d26e3ecd3fa2322c`；dense-independent-recount SHA `7159de53634c9b086a021a9c24bda4eb837dde994d7583ffbb26ce3fac089eb8`。

**裁定：F-dense结构／合法保存boot／62tick事实可承接，确为新运行与新复算。** 2944仅bbox，11776仅引用容器上界，1457投影C/G对与2296全类别物理边口径不同。未证明最大可达布局、全部22类／等级、长经营或性能预算。

## F．PARTIAL、计数口径与仍未做检查

**已验证报告限定，未独立观察执行者当时压缩事件。** 报告 L3–5／121、交接 L3／17／33明确在报告收口压缩后停止、PARTIAL→REVIEW；Git显示实现证据提交23:25:26、报告／交接提交23:32:34。这与说明一致；仅凭提交／报告不能独立证明内部上下文压缩时刻，因此该触发事件标为**执行者自述，未独立实证**，不伪造时间证据。

已运行结果与运行分析保持原字节，报告没有将PARTIAL偷改全量PASS。它明确未继续“最终扩展检查”，并列未验：任意非法布局OCCUPIED瞬时规模、所有22类／等级、1000导航、完整FT04／长恢复／全部retry、CPU／frame／heap／100性能样本。未逐个命名所有原计划中的额外检查，故不能把笼统的“最终扩展”反向理解为其余一概完成。本复核另明确加入 D 的活动C突发缺口。

执行者0/0/0只能读作“当时未发现新产品FAIL／字节或数量超线”，**不是性能／堆／CPU／frame通过，也不是复核者必须维持0缺陷**。本次P2/P3据源码／证据另立；没有将未执行判为产品失败。

**仍开放：** 0R的0/3/1历史记录、P2-D3B0-02/03/04、frame FAIL及根因；READ INCOMPLETE／IR-READ-01/P2／r9 NOT RUN／旧FAIL；V021整体、Stage D、FT-08、FT-06/FT-10、M2；D3b全量／D4、1000导航、完整FT04、独立A/B/C成本、50ms CPU／4–8–16ms／64MiB堆、Windows／native／真人／真实OS故障。未发现本次改掉这些状态或门禁。

## G．v3 执行包、依赖与 P3

**已验证修正部分。** v3 L5 将旧短入口明确标为 HISTORICAL 0R，并指向正确0R launcher；不再用旧D3b-0 driver冒充0R。`entry_for_bytes_counts`、`analysis_entry` 和 `jobs[job=bytes-counts]` 正确登记新launcher、normalizer/windows/dense/recovery、固定父788631cd、seed、输出、fresh-run标签与180s停点。5份实际compile／worker argv与各归档argv逐数组相等，exit亦相等。只读核可执行路径，不声称本次重新试跑。

**P3-BYTES-01已验证。** v3 L457起的 `fixed` 与旧v2 **整块相等**：

- parent=`f4392d2d`、branch=`test/ft08-d3b-0r-calibration`；
- source_archive_sha256=`4112824c…`，实际本次archive为`ae7d0088…`；
- test_overlays仍11个0R文件，而本次manifest为4个bytes GDScript；
- `source_manifest="source-manifest.json"` 是相对当前E的名字，放在该旧身份块会与当前manifest发生矛盾。

v3的source_parent／bytes专属source_setup则正确（L317、873）。因此不判定实际跑错源，但读者不能直接用顶层fixed复现bytes。最小修复应在**新版本包**把当前fixed统一，并将0R/calibration/short_recovery的旧相对路径和身份显式归历史区；旧v2/v3/索引不改。

旧v2 SHA仍 `5731f085a6cf7db5d743b0616fb0ed871750b9195ba79b976a58251dc1ec9cdb`，和E/fixed副本一致。仅旧入口文本修正不能由作者自行关闭整项P3或统筹终验。

**依赖裁定已验证：** bytes条目 `depends_on_open_gates=[]`、`baseline_dependency=NONE: no A_full/CPU/frame/heap dependency for absolute bytes/counts` 正确。字节／数量不需A成本差；缺失的C场景也不需要先解决CPU/堆才可补测。其他五个完整测量job的measurement_entry仍null／NOT IMPLEMENTED；full_measurement_entry明确不可循环短job冒充100性能样本。没有完整D3b执行器可因此放行。

## H．保护、建议与停止边界

**保护已验证至源码和归档，没有重跑。** launch L44–62／156–178／193–246保留默认根仅lstat、HOME访问隔离、自有canary、互斥、180s watchdog、只处理自有child PID及原guard。HOME身份未改；environment明确区分身份与访问隔离。

- 原guard及归档SHA均 `9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330`；只读引擎二进制SHA为`c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf`，与环境登记一致，未运行`--version`。
- canary exit0，stdout `['r', 'w']`，前后SHA一致；5份exit的默认根metadata彼此及与default-before相等。
- prepare／compile／四worker前后／final共**12**份process gate均clear/active=[]；该结论是执行者当时归档。本会话没有另启动进程探针。
- 当前E各自有scratch未见writer.lock；原unmount→Main退出→Store关闭路径见ft07_ui_runner L246–253。没有删外部锁或杀用户进程补救。
- incidents保留Git外部索引及ps沙箱拒绝、同范围批准后完成的说明；源码／argv／证据未见sudo/root/fs_usage。没有读取默认档内容，也不借metadata未变断言READ无IO合同通过。

**最小下一步建议，未派工／未执行：**

1. 将本批实际运行／字节／结构作为可承接PARTIAL保留，但先补一个 **C活动页零tick突发＋执行包身份收口** 的小任务。无需再跑CPU/frame/heap校准，也无需重做全部dense构造。
2. 新test-only／新run：在100个真实priority交替命令前，明确打开并settle活动信息页；记录page/visible/request_serial和前后持有根、每命令返回/publication/t/余额/桶，以及100命令后实际刷新。如承接计划C四页合同，四页分开列结果，不能一个默认region字段冒充四个活动模式。原8000预算、正常业务／mount硬门、180s、安全保护和停止条件保持。
3. 补充件明确C100旧证据实际为关页态，补测范围与新的512KiB／16MiB／数量结果分开登记；若不补运行，就明确该项NOT RUN并保持bytes覆盖缺口开放，不通过改名称关闭P2。
4. 新执行包修顶层fixed／历史相对路径，绑定正确父源／manifest／archive／overlays；保持所有旧包／旧FAIL／旧SHA不变。再交非执行者复核及统筹终验。

**不应做：** 直接接全量／D4；把JSON当heap、elapsed当CPU、静态高估当实测峰；将桶／断言数当性能样本；缩地图／减少N／抬watchdog／调预算；改产品／五JSON／公共DTO／保存／旧tests；把C标签当活动页证据；覆盖失败／重置交付分支；重开READ/root追踪；自我验收或宣称M2就绪。

产品复核结果：现有固定用例有可信数据，C活动页突发少了一段实际覆盖。协作复核结果：独立阅读／重数／哈希／失败保留成立，发现测试模式与执行包身份两处收口问题；只交报告，未代执行者补做关键内容。

## 与 PM 首验的最后对照

本节在以上独立结论首次落盘后补充。首次落盘前未读本任务的 `R/research/2026-10-20-FT08-d3b-bytes-review.md`。

**阅读顺序：** UTC **16:08:32.454173** 首先核本报告对照前版本 **29,098B**、SHA256 **`9f4125641068a8ed483b17f2ad37ed78a35c75266fc620e535e6daa9d1c7fe86`**；然后首次读取 PM 全文。该 SHA 定位对照前版本，不是本最终文件 SHA。PM 文件 **31,047B**、SHA256 **`eb7e54c03318e23ed6620e1638e133344fcd6395acd369c2ef7c29704f8b2c91`**，共261行。

| 项目 | 一致／分歧 |
| --- | --- |
| 固定身份／边界／索引／原失败 | **一致。** PM L51–100与本报告A/B均得到1371新增、695本次新增、16777/0、686/686与376/376、357项history。没有把失败改绿。 |
| 字节／所有权／临时上界 | **一致。** PM L104–154同样区分API／页面适配、528577／680820、静态9713281／合计10394101；8份引用表因子不可漏，覆盖是固定合法路径静态推断，非heap。 |
| 实际数量与F-dense | **实际数一致。** PM L158–196得到同样窗／页／侧车／结构与62tick。双方都确认两组100条真实成功命令；本报告额外检查命令发生时页面是否活动。 |
| **C活动页100命令覆盖／P2** | **有实质分歧。** PM L3–5／45／170／174／240认为无新增P2并承接所列数量用例，建议仅文档收口。本报告独立落盘前已由runner L328–339、Shell L66／172–181和C的states/0022确认：100命令在开页前完成。两组真实命令并不同时证明活动C页的同一场景。故保持 **P2-BYTES-01**；不把PM未单列该时序限制当已验证活动C。 |
| 执行包P3 | **一致，同一项。** PM L216–224的P3-D3BBYTES-01与本报告P3-BYTES-01都指顶层fixed旧0R身份；只计1项。 |
| 下一步 | **范围接近，补测要求不同。** PM L247–249建议小型文档收口后另选扩展。本报告H建议在同一小型收口中优先补活动C突发，再修新版身份。双方均不建议重跑全部四worker或转全量／D4，不需先补A/CPU/frame/heap。 |
| 旧门与独立性 | **一致。** 原0R三个P2、frame FAIL、READ、V021／Stage D／FT08／M2不因PARTIAL承接关闭；两份报告均无引擎运行、不代替终验。 |

P2的分歧不否定PM已重算的数字，也不表示任何缺测场景都必须重跑整轮；问题是**一个已有合同模式被用case标签代替实际活动状态**。若统筹仅接受“两个关页突发＋之后C在线／页面”的明确限定PARTIAL，可承接这批事实；活动C突发仍须留待验证，不能据该限定接受把P2关闭。完成原B/C覆盖则需要一小段新证据。本次不自行实施或修改交付口径。

**对照后追加核实的入口位置：** 根据PM L19线索，只读核了 `R/tasks/coordinator-session-handoff.md:365–368`：23:32交付、23:54首验及本次独立复核分派确在这份完整交接，而不在指定简卡；L375另记23:34压缩停点观察。这补足正式记录定位，但不改变本会话未亲历压缩的限定。未改写两份交接，不增加缺陷计数。

**方法边界：** PM报告宣称独立重新评估7253及51578全部条件；本报告未将PM这部分工作冒领为自己执行。本会话独立重数其checks数组，并逐份核141规范原件、123所有权、4026DTO流、3942桶记录、18保存信封及dense几何／源引用等具体事实。所有门的本次结论依本报告列出的源码／原件及静态推断。

## 最终交付与停止声明

独立结论保持 **有P2需小型补测／收口；本任务新增P1/P2/P3＝0/1/1**，已有PARTIAL实际结果可按缩窄后的真实范围承接。与PM的C活动模式覆盖分歧已明确，未为了取得一致而降低判据。所有原交付物／旧证据保持原字节；本报告没有作任务关闭、终验或后续执行授权。

唯一产物：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-20-FT08-d3b-bytes-independent-review.md`。无commit／PR。最终SHA256由交付回复给出。

**未参与执行、未参与 PM 首验、未启动引擎、未自我验收、不代替统筹终验。** 本会话未发生上下文压缩／退化；只完成本次只读复核，完成后停止，不派工、不接全量／D4／其他任务。本次为完成通知，无需用户回复。
