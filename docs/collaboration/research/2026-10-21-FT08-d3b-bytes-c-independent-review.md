# FT08-D3B-BYTES-C｜非执行者独立复核

**结论：通过限定。新增 P1/P2/P3＝0/0/0。P2-BYTES-01 可就“C operations 活动页的真实同 t 100 命令覆盖缺口”CLOSED；P3-BYTES-01 可就“bytes 执行包固定源身份错误”CLOSED。** 两项均有实际补证或新包修正，不是重命名旧结果。本报告给出独立复核裁定，不修改任务状态，正式关闭由统筹终验决定。

建议接受 **旧 bytes-counts 限定 PARTIAL＋本次 C operations 限定补测** 的组合结果，交统筹终验后决定下一项有明确范围的工作。不能据此宣布完整 bytes、16MiB 瞬时门、性能、D3b、D4 或 M2 通过。本会话不派工、不承接下一任务。

## 身份、阅读顺序与方法

- 复核者：本次 Codex 独立会话；运行时 GPT-6，精确后端型号／档位未独立核实。session `01a15a3c-28e2-7d60-9a4b-9573e4e04f69`。
- 开始 UTC **2026-10-20 16:56:26**／北京时间 **2026-10-21 00:56:26**，45 分钟截止 UTC **17:41:26**。UTC **17:01:44** 已形成以下独立结论；首次落盘前没有读取 C 补测 PM 首验报告。最后对照单列于文末。
- **未参与执行、未参与 PM 首验、未启动引擎、未自我验收、不代替统筹终验。** 未启动 Godot、游戏、Godot parser、仓库 runner／driver／analyzer／package／guard；未 fs_usage、sudo/root、创建子代理或派工。
- 方法仅为只读 Git、源码／报告／归档阅读，以及本会话自写 Python 标准库片段：重数 JSON、重编码与算术、逐文件 SHA256、内存读取 tar、Git blob 比对。未导入或执行交付测试程序；JSON 解码不等于运行项目 parser。没有重新运行游戏或现场复演 UI。
- 唯一新增文件为本报告；未修改产品、测试、交付物、旧证据、口径、分支或任务状态；无 commit／PR／push／merge。
- 已恢复 README、当前阶段、唯一 Idea、FT-08 任务、研究根／产品 AGENTS、PROJECT、协作试点补充、需求地图、会话政策，以及锁定规范第 3、7、18–21、23 节。历史分工与阶段快照不覆盖本轮明确的单任务只读授权。

**入口位置失配，已验证：** 指定简卡 `R/tasks/coordinator-handoff-20261020-1655.md` 实际仍为 59 行，SHA256 `161e5e010f01570ee63f4488719d5a50322673ec52f8494a4c7db505a0d60b6e`，只到 19:0x。00:11／00:52 补记实际分别位于 `R/tasks/coordinator-session-handoff.md:369,371`；C operations 补测范围在 L370，复核分派在 L372。本会话已读实际位置，未补造简卡内容；此既有入口问题不新增计入 C 补测缺陷。

定位约定：

- `R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
- `P=R/product/energy-factory-formal-f1`
- `E=P/docs/verification/evidence/ft08/run-20261020T163248Z-d3bc`
- `F=P/docs/verification/evidence/ft08/run-20261020T162006Z-d3bc`（首轮失败）
- `B=P/docs/verification/evidence/ft08/run-20261020T150825Z-d3bbytes`
- `O=P/docs/verification/evidence/ft08/run-20261020T132550Z-d3b0r`
- `runner/launch/package` 分别指 `P/tests/formal/ft08_d3bc_runner.gd`、`ft08_d3bc_launch.py`、`ft08_d3bc_package.py`。
- 下文行号绑定固定交付树；JSON 以文件、键、ordinal／order 定位，JSONL 行号从 1 起。“已验证”指本次核过源码或已有原件；动态事实来自归档，不冒称本会话新运行。

| 固定对象 | 本次独立核验值 |
| --- | --- |
| 分支／HEAD | `test/ft08-d3b-bytes-c-supplement`／`5031b7de026da07fbaa8eb3776e4d3f75ccc9d93` |
| 实现／证据提交 | `5060c1e14dcacdc9e3fc31650b95710056b7f11f` |
| 父交付 | `39682ad4fd3de096d45b167db9b67f98caf7fbe8` |
| 产品锚 | `e6bfa1bbeb31353561231d1ea056ce1b10a9876f` |
| C 报告，8,528B | `e1acda19acd234c577dee22cd8183c96b9dc021f65fed2c0b7acf390cf23037e` |
| C 交接，3,191B | `be855c69905c2dcfb55bf0f913b657ef39b0bcdb7125b42bf150d82a31af7143` |
| D3b 计划，31,489B | `3796c547d82e1c4fe414c783d181d08920123f9ff95837292d2c5f6881175c02` |
| v4 包 | `c1838a0bc1f3016f65d7693aca841001ab61e2a091ebdaaa3580c4f79aefaefd` |
| E/source-manifest.json | `15ce93bff40a5217a4e22d52b927ef0fee13b99bba61a01aa58aae934b5f8835` |
| E/source-fixed.tar.gz | `c032c73e09702efe5b281fc115837e98172f26e3ee7ce4f57455070566384c96` |
| E/SHA256SUMS | `2dcbd6f6d1be79b7d4c1deaeb303a52c5a133d0c93cac904932641832e042e3d` |

C 报告、交接、计划均另与 HEAD 的 Git blob 逐字相等。

## P1／P2／P3 明细

| 对象 | 裁定与边界 |
| --- | --- |
| 新增 P1 | **0**。未发现本交付证明的产品破坏、越权或数据损坏。 |
| 新增 P2 | **0**。活动页覆盖已补实；未发现新的确定性覆盖或证据阻塞。未测域仍明确开放。 |
| 新增 P3 | **0**。v4 固定源及历史命名空间一致，未发现新的交付元数据缺陷。 |
| P2-BYTES-01 | **可 CLOSED，限定 C operations。** 依据 B；另外三页突发及全输入预算不由本项关闭。 |
| P3-BYTES-01 | **可 CLOSED，限定 v4 固定源身份修正。** 依据 D；与旧 PM 的 P3-D3BBYTES-01 是同一缺陷，不重复计数。 |
| 继承问题 | 旧 0R **0/3/1**、P2-D3B0-02/03/04、frame FAIL、READ/P2 等仍开放，不计作本次新增，也不被本次 0/0/0 清零。 |

## A．交付边界

**已验证。** 比较完整已提交树，不只检查产品白名单：

| 范围 | 新增 A | 修改／删除／重命名 | 分布 |
| --- | ---: | ---: | --- |
| 产品锚 → HEAD | 1,736 | 0 | docs 1,711；tests 25 |
| bytes 父交付 39682ad4 → HEAD | 365 | 0 | docs 362；tests 3 |

因此产品、五 JSON、公共 DTO、保存实现、锚上旧 tests，以及 bytes 父交付已有的 driver／测试／旧证据均零 diff。仅新增三个 `ft08_d3bc_*` 测试文件及对应文档／证据。tracked status 为空；现存 untracked source/cache/uid 等未清理，不能将 tracked clean 说成整个目录没有未跟踪文件。

**已验证引用未移动：** 当前 bytes=`39682ad4`、0R=`788631cd`、0=`f4392d2d`、产品 feature=`e6bfa1bb`、V021 原／R1=`26000546/210ccc5e`；READ A1/B1/B2/B3/B3R1/B3R2=`b9119116/5cd44bdd/1ea48be0/991ac7bf/ec024949/bd72be26`。这些引用最近 reflog 均早于 C 补测执行起点 UTC16:16:44；本次没有切分支或改引用。

**已验证运行源身份：** E manifest 的 **1,556 originals＋1 overlay＝1,557** 个成员，逐项与 source tar 和现场 `E/source/` 对应文件 SHA 相等；全部 originals 又与父提交 `39682ad4` 的 Git blob 相等。唯一 GDScript overlay 是本次 runner，SHA `3da8716562ec211f620d050134a9a229d35bfd45135b37557260a819b85c51d9`，匹配交付源码。texture tar 的 **1,394 成员／697 对**逐一核 cache SHA、asset SHA、source_md5 绑定；14 个 fixed-materials 的原件／副本／登记 SHA 均匹配。五 JSON 当前哈希与 environment 登记相同。定位：launch L123–150、E/source-manifest.json、E/fixed-materials.json；未解压或执行归档。

## B．C 活动页 100 命令

**已验证调用顺序与业务路径。**

1. runner L80–89 先 `boot_case`，再调用原 `m._open_information("operations")`，等待继承的 `settle("operations",0)`，留 before-page 与持有根，之后 L90 才开启活动监视、L99 才进入 100 命令循环。
2. `ft08_d3bbytes_runner.gd:121–154` 使用原 Commands 八台参考建造、明示 2000C 种子、World.validate、原 Store/Codec commit 和 Main.boot；这些初始化步骤不是本次计数的 100 命令。原 `ft07_ui_runner.gd:215–243` 建 SubViewport、注入原双钟接口；非 recording lane 是 exact RealSession，预算 8000µs，未替换为简化 Session。
3. `ft08_d1_runner.gd:82–98` 的 settle 只读页状态／正文／dirty 并等待真实 frame，没有调用刷新或重开页面。原 Main 的开页路径见 `formal_main.gd:955–960`，原 Shell 的 visible／page／serial 变更见 `information_shell.gd:172–184`。
4. runner L99–118 每次真实调用 `s.submit("priority",["F01",value])`，sale／research 交替；没有改 world、伪造 reply 或手加 publication。`session.gd:240–283` 的原路径先检查 ready／队列，再经 Commands、World.validate、capture_command、真实保存，成功后发 changed。

**已验证原始状态：**

| 原件 | 页与实例／serial | publication／changed | t／桶 | C／RP 微单位 | dirty；窗口内 UI API |
| --- | --- | --- | --- | --- | --- |
| `c-active/before-page.json` | operations；62461577135／1；活动 | 0／0 | 0／0 | 2000000000／0 | false；0／0 |
| `c-active/after-commands-page.json` | 同实例、同 serial；活动 | 100／100 | 0／0 | 不变 | true；0／0 |
| `c-active/after-refresh-page.json` | 同实例、同 serial；活动 | 100／100 | 0／0 | 不变 | false；1／1 |

三个点均 visible、visible_in_tree、inside_tree、operations_panel_visible=true，confirmation_visible=false，state=ready；wall_ms=1700000000000、mono_us=0。

**已验证 100 条命令全量，而非抽样。** `commands.jsonl` L1–100／ordinal1–100：返回逐条精确为 `{"ok":true,"reasons":[]}`，没有 queued；before/after 都满足上表活动／双钟／t／桶／余额不变量，publication 为 i−1→i，changed_count=i，after.dirty=true，真实 priority 在两值间改变。循环期间 UI 两个调用计数均为0。序号100后才等待自然刷新；控制 lane 的另一个命令在卸载被测页后执行，不混入这100条。

**已验证活动事件顺序：** `page-events.jsonl` 共 **313** 行。L1=`before-first-command`；L2–301 是100组连续 `before-submit → Session.changed → after-submit`，每组 command 相等、before/after 与命令原件逐结构相等；L302–306 为 frame，L307=`Shell API return observation_view`，L308=`Shell API return cash_events`，L309–312 为 frame，L313=`after-natural-refresh`。共9个 frame事件、100个 changed事件，全部 valid=true，本会话还独立重算各 state 的活动及不变量，未仅相信 valid 封套。无 closed／visibility_changed／tree_exiting，实例和 serial 从未替换。

**自然刷新已验证至源码与返回。** 原 `formal_main.gd:241,513–536,627` 将 Session.changed 连到刷新并 invalidate 信息页；原 Shell `information_shell.gd:197–215,257–268` 在 `_process` 的0.2秒门中处理 dirty，调用 observation_view／cash_events。runner L123–132 只等待 settle，L68–77 的探针捕获原返回，不直接调用这两个 API。四份 `ui-returns` 的 publication 成对为 **0、0、100、100**，最后 dirty=false。不能因为100次为偶数、最终按钮文案与初始相同就省略返回版本证据；本次返回版本确实更新到100。

**推断与限制：** 源码同步循环无 await，加上逐命令／changed／生命周期／frame记录，足以排除“这100条在开页前执行”或“被测页中途关闭再重开”的覆盖错误。这里是 headless/SubViewport 合成路径，不是真人连续操作；没有证实每条命令之间都有页面重刷，也没有把0.2秒逻辑当作刷新性能或响应预算通过。

原件 SHA256：

| 原件 | SHA256 |
| --- | --- |
| `E/c-active/commands.jsonl` | `24519c9401d88d25a0bf4324587b1a7e25553bd4f528006e0d18afdc3ce17bf9` |
| `E/c-active/page-events.jsonl` | `f182fabffda1bc830877f7440866c2e3a634a60950ddad964ac69ce3067c1c7e` |
| `E/c-active/ownership.jsonl` | `348428cbbe49fc4dac23191108178838293ddf7bb8a607ccdc10977f9d781b84` |

## C．计数、索引与失败保留

**已验证，直接从原始数组重数，未运行原程序：**

| 运行／文件 | 检查数／非 true | 退出／说明 |
| --- | ---: | --- |
| E/c-active/result.json `results[]` | **582／0** | exit0；stop=null；stderr空 |
| E/analysis.json `checks[]` | **834／0** | 执行者第二实现复算记录；本会话另核原始事实 |
| F/c-active/result.json `results[]` | **582／1** | exit1，原 final gate失败 |
| B/normalizer、windows、dense、recovery 各 result | **36／0、6940／0、9645／0、156／0** | 原四轮退出均0 |
| B 四 job 合计 | **16,777／0** | 旧批次单列，不与C补测相加宣称全量 |
| B/analysis.json `checks[]` | **7,253／0** | 旧分析原件，未重跑其完整算法 |

新 result SHA `9da0b7ca3cb8b90d78ab8e46c98ce9047462f628cfd33d09eea698e004dd5f85`；新 analysis SHA `06fb85c76cea2beb6a4cc2dc93351199e049a953d4916176f949a8b1b26df640`。

本会话除重数834数组外，独立检查了100命令、313事件、103持有根、4份API原返回及DTO最大原件、索引和身份等事实；不把执行者跑过834项表述为本会话重新运行其package程序。旧密集几何、所有旧复算项不在本次重新实施范围；按已读旧复核及本次哈希完整性限定承接。

**已验证原硬门未改变。** 新结果2挂载、2归档、1 required Recording；被测 C 是 exact RealSession，另一个控制lane bound/base_bound=true、health.ok=true。`observer-runs.json` 与原 `ft07_ui_runner.gd:261–291` 一致，未将Recording豁免为默认Session。原门源码零 diff。

**已验证 SHA 索引：** 最终 E **182/182**、首失败 F **174/174**、preflight **1/1**、旧 bytes **686/686**、0R **376/376**均匹配，无重复项；各 tracked集合减索引集合只余SHA256SUMS自身，索引无指向untracked成员。B/history-index **357项**的原路径、冻结副本、登记SHA三方一致。

首失败真正原因见 F/c-active/observer-runs.json：控制lane origin=`control`，health错误为 invalid／unknown source；不是活动页关闭或业务失败被改绿。对首失败source tar与最终runner作静态diff，仅见新runner将来源改为既有合法`calibration`，并增加初次／末次完整API返回留存；未改原观察器或硬门。首轮582/1、exit1仍在，未承接为整轮通过。

`run-20261020T163000Z-d3bc/preflight-stop.json` 保留 ps 沙箱 PermissionError，只有preflight记录及索引，没有引擎运行产物；标签时间不是实际启动时间，不能当作游戏失败或额外成功样本。0R frame原exit仍−6、stdout仍含signal11；旧FAIL、v3、旧报告及旧PARTIAL通过哈希和全树零修改保持。补测绿数没有覆盖旧问题。

## D．v4 与 P3-BYTES-01

**已验证。** `E/execution-package-v4.json:10–29` 的顶层fixed已统一为 bytes：

- parent=`788631cd0db13b0bac74838778ea8226bfb6ce6b`，branch=`test/ft08-d3b-bytes-counts`，delivery_head=`39682ad4...`。
- source_manifest为B的绝对路径，SHA `cf2bb06e73f86542072bef5e1fa577d9bb0306c934af93a385787cb499a61ff4`。
- source_archive为B的绝对路径，SHA `ae7d00884a72937831f83e69adb2332bc06be95e1586078f279260bcface0478`。
- 四个bytes GDScript overlay及旧launcher／analyzer指纹逐一与manifest／现存原文件相等，不再是11个0R overlay。

`historical.calibration_0R`（L31–60）单列0R身份、原绝对manifest／archive／v2／frame原件路径；原0R archive SHA与manifest overlay匹配，frame=-6／FAIL明确保留。`historical.original_bytes_run`的五份实际argv／exit逐结构匹配B的compile和四worker，coverage_correction明确承认旧两个B/C标签突发均在开页前。新 `supplement` 则独立绑定parent396、C补测分支、E manifest／archive、唯一C runner overlay、两份实际argv及工具指纹；没有混用两个源集合。

v4 SHA精确为指定 `c1838a0bc1f3016f65d7693aca841001ab61e2a091ebdaaa3580c4f79aefaefd`。旧v3仍为 `bc5895540b4f3a517ea53bcc376084d4088d86828cdbc4af79024341b5e58b8d`，旧索引亦保持。新包status保留旧PARTIAL与新限定REVIEW，full_measurement_entry仍NOT IMPLEMENTED／NOT RUN；源码构造见package L154–201。修正只在新增测试／包元数据中，产品零改动。

**裁定：P3-BYTES-01可CLOSED。** 这是可核的身份修正，不是伪造历史重跑；旧0R其他问题的正式状态不由该裁定一并关闭。

## E．DTO、所有权与16MiB的精确边界

**已验证规范字节。** 使用未改的 `ef-canonical-json-1`（`ft08_d3bbytes_normalizer.gd:29–57`）；int直接十进制、UTF-8、稳定键序、无空白，未把载荷整数先转float。本会话对103份states、4份完整API返回及三个DTO最大原件用独立标准库编码逐字比较，并重算每根bytes／总和，全部相等；金额保留字符串。结果封套中的浮点化计数没有用于原载荷字节计算。

| 量 | 本次独立结果 | 原始定位 |
| --- | ---: | --- |
| observation_view两次 | 4605／4611B | ui-returns/0001、0003 |
| cash_events两次 | 150／152B | ui-returns/0002、0004 |
| operations控件／上下文适配读出 | 30767／30788B | dto-sizes.jsonl；dto-max/page_presentation_operations.json |
| 产品持有根最大保守和，去显式probe根 | **36923B** | states/0103.json，C-after-natural-refresh |
| 含显式probe返回根最大和 | **36940B** | states/0101.json，C-command-100-returned |

六条DTO／页面读出记录均小于524288B；页面适配封套不是持久“整页公共DTO”。103个返回端点根和均小于16777216B。states/0001、0102、0103总和分别36074／36900／36925B，各含空probe根2B；不能把36925当作产品根36923。

**已验证所有权计量方式。** 沿原 `ft08_d3bbytes_runner.gd:9–10,197–254` 清单计 Observations／Projection、Session四个_obs根、活动／隐藏页文字与请求／确认上下文、I／恢复展示／Main持有参数；每根独立计字节，103条均dedup_applied=false，没有内容hash去重。`ft08_d3bbytes_obs.gd:7–54` 按is_same承接原属性，每个原方法一次super并返回原值，新增sink只做测量记录。没有向产品加入长期持有、业务cache或历史DTO表；命令／页面历史属于测试证据流。

**推断：** 在已读透明探针、未改产品、真实端点和有界原计时环范围内，未见本补测引入产品长期缓存或100份页面DTO保留。此结论不是1000导航泄漏测试或所有闭包／Node堆审计。

**待验证，不能据端点关闭：C活动窗口完整瞬时全活JSON≤16MiB。** 本批未记录每个命令内部临时副本峰，也没有建立C活动突发独立的完整临时并集上界。C报告L31–43、measurement.cases[0].not_measured、v4.still_open均明确这个限制。旧B/temporary-allowances的 **680820＋9713281＝10394101B** 是旧固定已执行路径的静态保守上界；本次只核其原件与算术，**不把36940加旧余量，拼成新的C瞬时证明，也不把10394101扩成全输入门**。

因此，单DTO的实际实例与端点持有量可限定通过；旧限定上界继续承接；完整瞬时JSON、全输入、64MiB堆及CPU/frame仍开放。P2-BYTES-01原问题是“标C的100命令实际上未开页”，本次按明确的operations补测授权修复该问题。关闭它不关闭上述独立预算门；已披露的未测域不改写为PASS，也不据此虚构新的产品超限。

## F．保护和范围

**已验证至源码／归档；未重新启动保护测试。**

- guard原文件／归档SHA同为 `9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330`。guard `ft02_launch_guard.py:114–163` 在启动前检查验证目录和日志目标、创建后再查，统一设置log及verification路径。本次只读引擎二进制SHA为 `c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf`，匹配environment；没有执行--version。
- compile与c-active的guard_status=SPAWNED、exit0、stop=null、pid_ended=true，wall分别2.1473s／5.1833s，stderr空；actual_argv与guard输出加sandbox-exec一致，又与v4.supplement逐数组相等。180秒watchdog未提高。launch L188–254只允许compile／c-active，超时只处置自身child。
- HOME身份未改；E/game-sandbox.sb对HOME读写限制并只给本run／引擎所需例外。自有canary exit0，stdout为拒读拒写，前后SHA相同。默认根检查仅涉及路径／元数据：launcher L44–53用lstat快照，原guard另有路径及stat身份核对；未读默认档内容。两份exit的default_before／default_after均等于default-before.json。
- prepare、compile前后、c-active前后、final共**6份**process gate均clear、active为空；final own_writer_locks为空。本会话仅在E/F自有证据树查锁，亦未见writer.lock，未删锁或杀进程。原unmount路径 `ft07_ui_runner.gd:246–253` 触发退出释放。
- launch／package／实际argv未见sudo/root/fs_usage或提权链；普通用户执行与归档记录一致。这是交付链核验，不是全系统操作审计。metadata相同不证明READ无IO合同，未据此关闭READ。
- E/README、C报告L53–67、v4.still_open与实际仅compile／c-active的产物范围一致。无全量、D4、1000导航或完整FT04执行；没有以本轮短跑声称性能、可绘帧、堆或跨OS通过。旧证据／旧口径未回写。

## G．关闭裁定、仍开放项与建议

**已验证基础上的限定裁定：**

- **P2-BYTES-01可CLOSED：** 新run证明operations先开、100次真实成功未排队命令全在同页活动窗口内、同t／桶／余额不变、publication+100、100 changed后原页自然刷新，并留独立DTO／所有权原件。旧两个关页突发仍按其真实范围保留，不追认成活动C证据。
- **P3-BYTES-01可CLOSED：** v4顶层bytes身份、独立supplement身份与历史0R命名空间均核对一致；旧v3与索引原字节保留。
- **新增P1/P2/P3＝0/0/0。** 此计数只针对C补测与v4修正，不是项目总缺陷数或全部预算通过声明。

**仍开放／待验证：** 另三页活动突发、C窗口完整瞬时16MiB、所有合法输入／全schema／非法布局瞬时规模；1000有效导航、完整FT04／长恢复；A/B/C完整成本与样本、50ms CPU／4–8–16ms／64MiB堆，P2-D3B0-02/03/04；旧0R 0/3/1及frame FAIL；READ INCOMPLETE、IR-READ-01/P2、r9 NOT RUN及旧FAIL；V021整体、Stage D、FT-08、FT-06／FT-10、M2；D3b全量／D4、Windows／native／真人／真实OS故障。旧0R P3正式状态亦不在本报告改写范围。

**建议（未派工／未授权执行）：** 统筹可接受旧bytes限定PARTIAL＋本次C限定结果，完成终验后再选择下一项独立、有明确判据及停点的工作。不能把本报告理解为直接启动全量／D4或取消既有门禁。本次产品复核结果为补足活动场景和包身份；协作结果为新旧证据分离、独立阅读与失败保留成立，没有代执行者补做实现。

## 与 C 补测 PM 首验的最后对照

本节在以上独立结论首次落盘后填写；在此前没有读取 `R/research/2026-10-21-FT08-d3b-bytes-c-review.md`。

**阅读顺序已留痕：** UTC17:05:06核本报告首版已存在，22,720B，SHA256 `4ecd35bc59241b7f9dac68f8370fbd0c059b62ad1b97ff1edf07a2db018cec42`；当时PM目标文件尚不存在。UTC17:06:39确认PM文件出现后才首次读取全文。对照版本为 **22,149B／197行**，SHA256 **`6d2f2a105d80e5ee0dfcc8dd1a3c97839e943040026f71c95b54a6b27667797a`**。

**一致，无实质分歧：**

| 对照点 | PM位置 | 本次独立结论 |
| --- | --- | --- |
| P2限定关闭／P3关闭／新增0/0/0 | L3–5、184–191 | 与B、D、G一致；正式关闭仍归统筹 |
| 先开页、313事件、100成功命令、自然刷新 | L74–95 | 与本次原始序列及源码核验一致 |
| 582/0、834/0及旧16,777/0分列，首582/1保留 | L99–126 | 与C一致，不把复算数冒充新运行 |
| v4三种身份及旧v3／索引保持 | L130–143 | 与D一致 |
| 4611／152／30788B、36923／36940B | L147–159 | 与E独立重编码一致 |
| 瞬时全活JSON／完整输入／堆性能仍开放 | L161–165、178–180 | 与E、G一致，不拼接旧静态余量关闭新窗口门 |
| 接受限定组合结果，不直接全量／D4 | L189–193 | 与G一致 |

PM L91另列current_config.config_version **1→101**；对照后本会话又直接读两份原API返回，核实该值与publication **0→100**一致。这是补充定位，没有改变已形成结论。源清单还核了父Git选择集合与1,556 originals的路径集合完全相等。PM L173将默认根检查简写为launcher的lstat；本报告F另外区分原guard的路径／stat身份核对，两者均没有默认档内容读取或READ无IO通过的主张。

## 最终交付与停止

UTC **2026-10-20 17:07:13**／北京时间 **2026-10-21 01:07:13** 收口复核：HEAD仍为指定5031b7de，tracked clean；在45分钟时间盒内完成，未发生上下文压缩／退化。

最终结论仍为 **通过限定，新增P1/P2/P3＝0/0/0；P2-BYTES-01、P3-BYTES-01可按本报告边界CLOSED，待统筹终验作正式关闭。** 其他开放项不变。

唯一新增产物：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-21-FT08-d3b-bytes-c-independent-review.md`。无commit／PR。最终SHA256见交付回复。

**未参与执行、未参与 PM 首验、未启动引擎、未自我验收、不代替统筹终验。完成后停止，不派工、不接全量／D4／其他任务。本次为完成通知，无需用户回复。**
