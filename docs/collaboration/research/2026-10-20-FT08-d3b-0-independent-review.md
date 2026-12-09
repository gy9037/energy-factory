**FT08-D3B-0｜非执行者源码／证据独立复核**

2026-10-20（Asia/Shanghai）。复核者：Codex，本任务独立会话 `01a1595b-1e1a-7912-93c1-9a71a8d2f8b0`；精确后端型号／档位未独立核实。开始 UTC 12:50:24，45 分钟截止 UTC 13:35:24。

**结论：接受 PARTIAL 作为真实、限定准确的校准交付；不接受为完整 D3b-0 通过，也不放行依赖这些端点的全量预算验收。P1/P2/P3＝0/4/0。** 四个 P2 沿用原编号，均为未闭合的测量／验收证据缺口，不是四项已证产品性能缺陷。未发现应另列的 P1/P2/P3。建议先另行安排有界的 **D3b-0R**，收敛端点可行性与依赖关系，再决定可判定的 D3b job；不建议带着四项未证直接投入整套长样本。

本报告不关闭 D3b-0 的四项门、不代替统筹终验；“接受 PARTIAL”仅承认固定版本交付事实和限制，不是“性能合格”或“可以关闭任务”。执行者没有用最终 426/0 覆盖旧失败。

**独立性、方法与输入边界**

本会话**未参与执行、未参与 PM 首验、未启动引擎、未自我验收、不代替统筹终验**。未启动 Godot／游戏／Godot parser／测试 runner／driver／oracle／fs_usage，未 sudo/root，未派工、未创建子代理、未接 D3b 全量或 D4。只读源码、Git 对象／引用、归档日志和 JSON；使用独立的标准库读取、逐项比较、计数、SHA256 和内存内 tar 成员核对，未导入或执行仓库的验证程序，尤其未执行 `closeout.py`。归档运行结果不是本会话重新运行的结果。

本文件 A–G、四项裁定及下一步建议先于 PM 首验阅读形成并落盘；最后才阅读指定 PM 报告，差异对照追加在文末。仅新增本文件，不 commit／PR／push／merge，不改产品、测试、交付物、旧证据或口径。

已读 README、当前阶段、唯一 Idea、协作试点补充、需求地图、产品 AGENTS／PROJECT、FT-08 任务、会话政策及锁定规范第 3、7、18–21、23 节。历史入口的旧分工／旧阶段快照不覆盖本次用户明确派工。已读固定 D3b 计划、D3a2 §9、D3 总计划 §6、PM v0.2.1 §8、技术 v0.1.2 §7和 V021-R1 统筹终验。

**输入缺项说明，不计本交付缺陷：** 实际 `R/tasks/coordinator-handoff-20261020-1655.md` 是 5,901 B，SHA256 `161e5e010f01570ee63f4488719d5a50322673ec52f8494a4c7db505a0d60b6e`，末尾只有 **19:0x** 更新，未见派工所述 19:4x／20:3x 补记。没有把不存在的补记写成已读。当前用户提供的 D3b-0 固定身份、实际 Git 和两份交付文件足以核验本任务；不据缺失补记推断已获统筹放行。

以下路径缩写固定为：

- `R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
- `P=R/product/energy-factory-formal-f1`
- `E=P/docs/verification/evidence/ft08/run-20261020T121053Z-d3b0`
- `runner=P/tests/formal/ft08_d3b0_runner.gd`
- `timer=P/tests/formal/ft08_d3b0_timer.gd`
- `driver=P/tests/formal/ft08_d3b0_driver.py`
- `交付报告=P/docs/verification/FT08-Stage-D-D3b-0-calibration.md`
- `交接=P/docs/handoff/handoff-ft08-d3b-0-20261020.md`

**固定身份（已验证，当前文件与提交对象一致）**

| 对象 | 实际身份 |
| --- | --- |
| 分支／HEAD | `test/ft08-d3b-0-calibration` / `f4392d2da347ed7a64ef3cdcc6e91921ea414ecd` |
| 实现／证据提交 | `3f0ae5d5b8c6d40e621a4bedf2e2b6797bd35a16` |
| 产品锚、实现提交的直接父提交 | `e6bfa1bbeb31353561231d1ea056ce1b10a9876f` |
| 交付报告 | 20,861 B / `68b9f710d4e85ba08295c3c97250ff90e3c8334383f98bb53838c48f42124a52` |
| 交接 | 5,740 B / `e5b48b798a8d811463edb688748fd4a7d3eafe08b5e6118d6bbe67bdfa4ebb42` |
| D3b 计划 | 31,489 B / `3796c547d82e1c4fe414c783d181d08920123f9ff95837292d2c5f6881175c02` |
| V021-R1 统筹终验 | 6,501 B / `a747effd568be5e41794c16a3d04beb137961cecbaf8a77679f92182f78f5b9e` |
| `E/SHA256SUMS` | 278 个成员 / 索引 SHA `09cc63ada9a4fda219e2147e5460a192025cbba62e2d63ef372006b4e664b2c8` |
| `E/closeout-integrity.json` | `686a95e190c206e08fa89db2def948ef9c6f34640e2b3c5787abfa0d51aace5a` |
| runner / timer / driver | `dc8083a513dc026750304a56b607e018d2ed29802bbea2918cc145af30a1b006` / `b3f8d0eff0f8f61569b49bed12120d215955770d036b4b694eea4b541578ed44` / `eff345740f923a242e2a049ceb7c8102d326a8396a51d94f7238f3b036a4ec84` |

**A．交付边界与分支**

**已验证：** `git log` 显示 `e6bfa1bb → 3f0ae5d5 → f4392d2d`，没有从 V021／READ 分支混入实现。锚到 HEAD 恰有 **284 个 A 路径：docs 281、tests 3，无 M/D/R**。三个 tests 即上列 runner／timer／driver；另两份报告／交接与 279 个证据目录文件构成 docs 新增。因此产品 `src/content/assets`、配置、五 JSON、公共 DTO、保存实现以及锚上已存在的 tests／driver／证据均零 diff。tracked status 为空；未把现场 untracked 的运行源／缓存和前序 run 当成污染或清理目标。

当前报告／交接不仅 SHA 符合派工值，也逐字等于 `git show HEAD:<path>`。`feature/formal-f1-foundation=e6bfa1bb`，`test/ft08-v021-01=26000546397cef4fe3c93da745c4a7d768bb5b65`，`test/ft08-v021-01-r1=210ccc5e571720b351d8a741adc7e7ce41c06449`。五个 READ 分支末指针分别为 `5cd44bdd…`、`1ea48be0…`、`991ac7bf…`、`ec024949…`、`bd72be26…`；逐一读 reflog，最后移动时间均早于 D3b-0 开始的北京时间 19:48:30（READ 最晚 15:04:32，V021-R1 16:54:37，feature 10:42:40）。这支持“本轮未移动”，不只依据分支名称。

**归档可重建性已验证：** `E/source-manifest.json` 的 1,534 个 originals 与从 `e6bfa1bb` 只读取得的相同路径 Git archive 文件集合及全部 SHA 完全一致；加入两个 GDScript overlay 共 **1,536** 个文件。`source-fixed.tar.gz` 成员和现场 `E/source` 均逐个匹配，缺失／额外／错误均 0。纹理 archive 有 **1,394** 个文件，697 组纹理／md5 绑定逐一核资产 SHA、source_md5、cache SHA 均通过。22 个 fixed 副本全部匹配固定指纹。

定位：`driver:123–148,186–198`；`E/source-manifest.json:$.originals/$.new_test_overlays/$.caches`；`E/closeout-integrity.json:$.sources_checked/$.source_changed/$.archives`。两个 archive SHA 分别为 `58c5dc8cf5b5d61601e255e44573a1ba751b744041c28b10c521cdb1d1b2b999`、`64c9fd64ea039780859c7068d29fa4f3b8f95f12941191894fe7a3c8d48d6ba2`。

**B．原始计数与旧失败**

**已验证：** 直接读取四份 `result.json.results[]`，检查每项 `ok is true`，并与封套和 stdout 交叉核对：

| 原件（相对 E） | results 数／非 true 数 | 原件 SHA256 |
| --- | ---: | --- |
| `channels/result.json` | 57 / 0 | `3a6ea9623407a9ab6fbb9040a72cc81de748866c285773b052b05f86c355834b` |
| `business/result.json` | 191 / 0 | `d30e800a3d5cb1600244eb4877ef24bcfd1387cea9d2be2c175c36c3b930a5e8` |
| `queue/result.json` | 120 / 0 | `3163b7529498ca2fead691f1857389bb324ec94984bf4e657849e0540ff7ba53` |
| `frame/result.json` | 58 / 0 | `5ccfe268324ca793eda3b14dfd164113cfa4e52e51b69250a84f8fca5aa7e99c` |
| 合计 | **426 / 0** | 是断言数，不是独立性能样本数 |

没有以 `closeout-integrity` 的总数代替重数。`SHA256SUMS` **278/278** 成员重新计算通过。`closeout-integrity:$.history_copies` 的 **131** 项，逐项同时核副本、原现场文件及登记 SHA，全部相等。

`E/history/run-20261020T115600Z-d3b0/channels/result.json` 仍为 **72/1**，唯一失败是 32MiB current 分配增量断言；原 `pilot.json:$.heap_positive_control` 为 33,934,595→67,005,511 B，净增 33,070,916 B，比 33,554,432 少 **483,516 B**；历史 peak 94,059,769 B 未动。

`E/history/run-20261020T120541Z-d3b0/channels/result.json` 仍为 **8/3**：128MiB 增量断言、requested pilot completion、无 required mount 的最终门。原 current 34,050,099→167,784,311，净增 133,734,212 B，再少 **483,516 B**；peak 实际上升到 168,268,671 B。后两失败由早退导致完成门／mount 门失败，不能算成另外两个已证产品问题。

**已验证：** 最终 runner 的 128MiB 下限仍是 `>=128*1024*1024`（`runner:298–306`），没有松阈值。旧 runner 精确版本保留在两套 `history/.../overlays/tests/formal/`。新 run／job 防覆盖由 `driver:124,188` 的不存在断言实现；实际目录和红结果仍在。

**推断，未证根因：** 相同的 483,516 B 差额以及换成独立函数／预分配槽后通过，支持“实验临时对象生命周期干扰净差”的解释；没有逐分配追踪，不能证明这就是精确根因。交付报告 §5 保持了这一限定，未将旧失败改为 PASS。

**C．端点、变体与业务等价**

**已验证静态身份：** `0dde4160→e6bfa1bb`、`88eb7811→e6bfa1bb` 在 `src/content/assets/project.godot/formal_main.tscn/export_presets.cfg` 全为零 diff。`E/endpoint-map.json:$.files[]` 的五份源码 SHA 和所有 **203** 条函数声明／行号（48+26+10+36+83）逐条匹配当前固定源码。重点包括 Session `frame:724`、`_batch_run:779`、`capture:799`、`seal:822`、`_online:861`、balance 调用 `896`、capture/accept `933/937`，Shell `open:172/_process:201/_refresh:218`，Projection `try_seal:48/publish:74/selected:113`，Main `_process:127/boot:213/_open_information:955/_input:1255`。不能只计 Main 自动 pump 而漏掉 Shell 子回调。

五 JSON 重新 hash 与 `environment.json:$.five_json` 及报告一致：

| 文件 | SHA256 |
| --- | --- |
| buildings | `d074de16fedec3d47231bde449a7b7856593363444204c41d8080d3a7450572f` |
| economy-time | `03ad6824d352888b435e4a66906abf70455a7b155e2db1c8bd340e933a156ee5` |
| fields | `bd4fbfd46cd50c8c5809ace18a9b88cf8c61c7a20dbbecbbe8c461c932d7ec12` |
| reference-cases | `4f09c128f0f9a9db15b25c45d2a5093e11136e8affed71273724c8ea446f886d` |
| technology | `5c5515d6f018ea64585e0ad1568a5d3b57af7512490e7ed40e4a0a212cee2980` |

**已验证归档运行身份：** 既有引擎真实二进制只读 SHA 为 `c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf`，与环境登记相同；五份 stdout 和四份 pilot 记录 4.7.2 stable official／`ed1daf0bf001b61586d9930840f2f1394092c079`，`debug=true/editor=true/template=false`。本会话没有运行 `--version`。归档机器为 MacBookPro18,2／M1 Max／10核／32GiB／macOS15.7.4 24G517，屏幕 1720×1440@60Hz；测试 viewport 1280×720、UI150、day。前三 job headless，frame 的 argv 不含 headless，stdout 为 macOS GL Compatibility。`environment.json` 的准备期显示说明只描述 headless；报告已指出 frame 例外，未隐瞒。loadavg 29.73/24.81/21.10，不能称低噪声性能环境，更不能外推 release／Windows。

**A_full（已验证只读候选存在；透明性待验证）：** `E/candidates/status.json` 明示 NOT COMPILED／NOT RUN／NOT APPROVED；候选不在 source archive／实际运行源码的 preload 链中。独立从原 Session/Main 与候选重新生成 unified diff，与 362 行 `A_full-review-only.diff` 逐字相同（SHA `45089d3b5be2997b9291c6fb7a1e8850264c7ee8857dfa162352e0648934cd00`）。其删除点确为观测实例、侧车、采集／接纳／恢复通知／DTO 转发，以及 Main 信息导航、壳、dirty、焦点／模态／恢复延后分支；原模型／Store／保存／时钟／队列路径在差分中保留。

但删除 `_map_focus_ring` 的按钮项（diff:308–315）、确认关闭恢复焦点（252–265）、恢复卡延后（216–234）、输入路由（317–359）改变了可见控制结构。静态保留业务代码不等于同输入透明。原门明确只接受原 RecordingSession 或显式原 Session（`ft07_ui_runner.gd:261–290`）；不能把候选冒充 explicit_default，或换原 RecordingSession 基类来绕门。**A_full 没有可承接的编译／业务／输入／队列运行证据，P2-01 成立。**

**A_partial（已验证残留表覆盖当前实现的主要新增路径）：** 实际在 boot 后才置 `enabled_for_test=false`（`runner:94–125`）；只挡住 `observations.gd:169/196/218` 的三种 capture。实例属性初始化和 start 再实例化、reset／随机 epoch、zeros/configs/projection、balance、空 capture/accept/batch/seal 调用、侧车槽、begin/end recovery 和最近摘要逻辑、公共 DTO 委托／脚本引用、Main 信息壳子节点及导航／信号／dirty／输入分支仍存在。`variant-contract.json:$.A_partial.residuals` 八项与源码相符，未发现会改变本次限定结论的遗漏；这不是对所有可能历史状态穷尽枚举的动态证明。B 从未开页，C 仅 operations；本次同进程依次 fresh Session/Main 的正确性比较不具备独立 worker 堆比较资格。

**F-ref（已验证归档结构等价，不是新跑）：** 不调用交付的 closeout 程序，直接比较 `business/pilot.json:$.business[mode]` 的 `initial/returns/final/publications`，五 lane A_partial/B/C/TIMER/RECORDING 完全相等，并逐份核 `final.generations` 与其 scratch 下原保存文件内容一致。源配方通过原 Commands 建八台链、合法种子保存和 boot（`runner:77–125`）；声明的 2000C／全科技等种子不是自然成长。

五 lane 都是 16 tick、t1 新建 C1(9,9)、`PRIORITY_SAME` 原拒绝、nonce `000102030405060708090a0b0c0d0e0f` 的真实单售收据，18 次 changed 的 world.t 序列为 `[1,1,1,2,...,16]`，末 world.t／checkpoint 都 16、last_saved_seq=4；双钟末为 wall 1700000016000／mono 16000000、acc=0；最终保留 world-2/3/4，初始快照保留 seed world-1。原 `SAVE_EVERY` 及 `_online_done` 保存条件未改（Session:917–943）；没有将保留文件数量当提交次数。固定 nonce、完整世界、收据、pending／issued／queue 均留在比较里；随机 epoch／cursor、Session/Store 实例、root、lock token 独列 `identity_excluded`（`runner:195–213`），没有靠删业务字段制造相等。

**F-aid（已验证归档结构与真实调用路径）：** `runner:355–415` 只在 fresh seed 上设置 t1079、显式科技／寿命／现金等，真实 Commands 启 F02／建链；首 pump 的原 budget 8000，四 lane 的 `active.progress.phase=forecast`，forecast_tick 为12/11/13/11，最终 forecast_ticks 都361、probe_candidates 都1。没有填 cache／queue，也未用 sleep 或改 deadline 制造让出。

`queue/pilot.json:$.business[]` 中 `initial/accepted/final/deliveries/publications` 四 lane 逐项相等：queue id=1、submit priority(F01,sale)，自然至 t1080／checkpoint1080／seq2；两次 changed；delivery 是 before_main_take（一条成功通知）→after_command_take（空）→after_main_process（空，售电提示）。仅移除探针 frame_id，保留全部业务内容及顺序。原 `ft08_pub_main_probe.gd:9–29` 每处一次 super，仅旁读；Main `formal_main.gd:162–164` 执行 take，测试未代取。队列原保存 world-1/2 与归档快照逐份相等。

**待验证：** 其它三页、F-dense 实建、长恢复／retry、全冷热／失效、1000导航、100样本。局部通过不能外推这些场景，也不能从 A_partial 差值补一个估计常数得到完整 A-B-C。

**D．通道正控、透明性与保护**

**堆正控已验证于归档：** `runner:235–273,285–306` 分配／触页／释放用预分配 PackedInt64Array 槽，边界不构造测量 Dictionary、不写盘。`channels/pilot.json:$.heap_positive_control_raw` 重新算得：

| 取点 | current B | lifetime peak B |
| --- | ---: | ---: |
| 起点 | 34,074,822 | 94,681,572 |
| 128MiB 触页后 | 168,292,574 | 168,292,574 |
| 释放 | 34,074,822 | 168,292,606 |
| 后续 1MiB | 35,123,422 | 168,292,606 |
| 再释放 | 34,074,822 | 168,292,606 |

128MiB 净增／释放均 **134,217,752 B**，比 payload 多24B；1MiB 净增1,048,600B。触页 stride=4096。一个自有 Thread 用信号量保持32MiB，主线程 current=67,631,262B，join 后34,076,574B；含 Thread／Semaphore 等对象，不能当裸 payload 精确归因。OS／Performance 最后相邻 current 均34,076,574、peak 均168,292,606。证明固定 debug allocator 大分配及这个线程可见，不证明所有引擎／外部分配器线程、所有小粒度或 release 模板。

**窗口峰仍未证：** 后续1MiB current 明显上涨，peak 却仍被128MiB历史峰遮住。前后 current 也会漏过中间已释放的 duplicate／字符串／控件分配。API 名称列表未提供可用重置证据；不能从中推断整个引擎绝不存在其他办法。当前证据不足以判64MiB，P2-04 正确；无需假装是已证内存超标。

**计时器静态透明性已验证，覆盖范围有限：** `timer:15–27` 预分配8192×8个 int64 槽、按脚本原属性引用 adopt 后逐项 is_same；`timer:52–103` 八方法各一次 super，参数和返回保留，void 原样，不赋值 Store／clock／deadline。`enter/leave:30–49` 只写固定槽及 frame/pump 身份，溢出置 flag；记录缓冲524,288B是测量器持有，不是产品新层。

`channels/pilot.json:$.timer_control` 的12次空壳 `[8,2,0,0,1,0,1,1,1,0,0,1]µs`、12个原差 `[-6,3,-1,0,-1,0,0,1,1,0,1,1]µs` 逐项重算相符，on/off 返回相同。负差没有裁掉，也没有扣成固定校正值。控制只覆盖短小无可信 world 的 cash_events 返回路径，不等于已校准所有重路径的开销分布。

真实 TIMER lane 的38段重数为16 capture_step、18 accept、1 command、1 layout、1 view、1 cash_events；6段 pump_id=-1，其余归16个手动 pump；各 exit≥enter，无溢出。**batch_add/seal_batch 无动态覆盖，init/reset/balance 和整个 UI／输入／自动 pump 亦未完整计时**。capture 包含 try_seal、accept 包含 publish、view 包含 selected（Observations:168–191、283起，Projection:48/74/113），将来必须做嵌套区间并集／独占，不能把内部环、外层 timer 和分位数相加。`runner:128–147,191–204,47–49` 的深快照／JSON／文件读取属于正确性 lane；timer 内无 IO不等于整套 pilot 没有测量污染。交付报告已披露不能用这些时间判产品成本。

**elapsed／CPU：** Time.get_ticks_usec 提供单调经过时间，本提交无主线程 CPU 通道校准，也没有“所有准备工作均已归属主线程、wall 并集是可用 CPU 上界”的证明。API 文档版本与运行时不同不能补此证据。P2-02 成立。

**帧正控已验证至取点，完整帧未证：** `frame/pilot.json:$.frame_markers` 重数90条＝process/pre_draw/post_draw各27＋manual enter/changed/exit各3，drawn_total31；三组 `(process,drawn,pump)` 为 `(22,22,17)/(25,25,18)/(28,28,19)`，changed timestamp 都在对应 enter/exit 内。`runner:276–282,335–351` 只钩SceneTree和draw信号、手动 pump；没有完整Shell子回调、输入、全部Main自动pump／格式化的区间。不能由相同计数器值相加推出完整可绘帧总量，P2-03 成立。

**mount／健康已验证：** 四份 `observer-runs.json` 独立重数1/5/4/2 mount，共12；required Recording 各1，共4。四个原门 `ok=true`，全部 required 的原脚本／基类绑定、health 合格，非 required 是原 Session。逐条展开 observer trace 与 `request-trace.jsonl` 相等，行数12/12/6/12；前三种F-ref参考 trace 各6entry/6exit，queue为2entry/2exit及drain_peek/drain_return。原 `ft07_ui_runner.gd:139–169,261–290` 门和4096上限未改；`runner:64–74` 只在 super 完成后保留继承模板描述并写D3b0身份，未重写检查值。

**保护与清理已验证于源码＋归档＋当前只读检查：** guard SHA `9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330` 与原件相同；driver:44–62只lstat默认根、启动前后互斥，153–171生成HOME访问隔离和自有canary正控，199–239是自有PID的180秒watchdog／脚本错误STOP。五份 argv 都通过原guard和 sandbox-exec，五份 exit 都 exit0、stop=null、pid_ended=true、默认根前后元数据相等；11份process-gate都是clear。canary exit0、stdout `['r','w']`、前后SHA一致。

原 unmount→Main `_exit_tree`→Session shutdown 释放自己的锁（ft07_ui_runner:246–253；Main:121–123），本会话只查最终和前两run下 writer.lock，均为空，未删除锁。只读 ps 起初被外层沙箱拒绝；按既有授权范围以普通身份、沙箱外重试进程名读取，筛选 Godot／Energy／EF-P5-TEST／fs_usage 无匹配，没有 sudo/root 或杀进程。默认根内容未读取。该次读取拒绝不是产品失败。

**E．四个 P2 的独立裁定与最小收口**

P1＝0；P2＝4（下表，沿用编号，不重复计数）；P3＝0。分级针对预算验收缺口：已有明确受影响的硬门，不能降为普通文档 P3；尚无已校准通道下的超线或业务破坏证据，不升为已证产品性能 P1/P2。未见需另列的新问题；这一判断限于本次固定交付审查，不等于产品全面无缺陷。

| 编号 | 独立裁定／影响 | 最小收口建议（建议，不是派工） |
| --- | --- | --- |
| **P2-D3B0-01** | **保留，基线／透明性证据缺口。** A_partial残留实质存在；A_full候选未编译运行，完整B−A/C−A和完整堆差不可判。不能称A_full技术上不可能。 | 先固定候选差分及参考lane身份／门设计，核焦点、非信息页输入、确认关闭、恢复卡仲裁；编译后用短F-ref、F-aid及代表恢复／保存路径核完整world／返回／收据／tick／真实保存／队列一致。保留原Recording参考和原真实mount硬门，参考lane单独明示并审查，不伪装explicit_default、不换原Recording基类、不加产品seam。 |
| **P2-D3B0-02** | **保留，CPU通道证据缺口。** 现有elapsed不能判首次准备累计50ms CPU，没证实产品超过50ms。 | 在既有权限和依赖内验证一个真实CPU通道，或证明所有计入的准备工作及线程归属、用完整对应wall区间并集构造保守CPU上界。资源／等待分列且不能凭假设扣除；仅有wall超50ms时仍不能据此判CPU失败。若现边界不可得，明确不可得原因和门保持未证，另提交具体替代方案，不无限试工具。 |
| **P2-D3B0-03** | **保留，完整成本／帧归属证据缺口。** 38段局部timer和90帧标记不能判完整4/8/16ms门。 | 补从boot/reset/balance、恢复batch/seal、projection到Shell建壳／刷新／输入／自动及手动pump的覆盖矩阵；已知正控分别穿过各回调，建立真实可绘帧映射，原始嵌套区间并集／独占、绝对deadline和pump外工作不漏记。使用不留世界历史的计量lane，并把正确性／Recording、序列化／hash留在窗口外；先短正控，不先跑100样本。 |
| **P2-D3B0-04** | **保留，窗口瞬时峰与完整增量证据缺口。** 大块current／lifetime peak正控成功；小窗口被启动／历史峰遮蔽已经实证。没有64MiB失败结论。 | 各模式独立worker、共同资源基线，证明所选通道确实捕获工作窗内分配—释放的瞬时峰或可审计的保守上界；正控应包含低于既有历史峰的短命分配，不能只用更大块刷新高水位。窗口前后current、RSS、JSON、节点数均不足。依赖A_full；若固定引擎／现权限下无可用办法，明确端点阻塞及另需批准的具体方案，不擅增native扩展／权限／依赖。 |

这里没有给四项缺口“预先通过”条件豁免。D3b-0R 可以得出“部分通道在现边界内不可得”的诚实结果，但这种结果仍不是相关预算通过，后续必须由统筹明确依赖和范围。

**F．执行包是否足以派全量 D3b**

**已验证设计内容，未验证可执行性：** `E/execution-package.json`（SHA `304e1601b9c3629d5a413d1dfabb9356350801caa45597ae5a3f034bf0fda73d`）明确 DESIGN ONLY／NOT RUN；`$.full_measurement_entry` 未实现。它是可审的下一步输入，**目前不足以直接派“全量预算验收运行”**。短driver仅允许prepare/compile/channels/business/queue/frame（driver:186–188,243–252），不能把它当全量执行器。

| 项目 | 已验证／待验证与派工前要求 |
| --- | --- |
| F-ref／F-aid | 上述短配方和业务路径有原件支持；60/61窗、100成功零tick、真热cache hit与因果失效仍待新实现，不能用一次短跑充数。 |
| F-dense | `$.fixtures.F-dense` 为NOT BUILT。合法Commands启六场、17扩建、真实mask及N/U/R/S、G/C布局方向合理；Commands:105–167资格／扣费路径保留。必须先实际建成、World.validate／Codec／Store通过，记录净地／占地／类别／接触，不将“首个合法格”文字算法当已测负载质量。1885净地、2944 bbox、11776接触引用三种界不能互换。 |
| 样本及分位数 | `$.sampling` 保留每夹具×模式×操作20有效预热、至少100原样本；`ceil(.95*N)-1` 对应1起第ceil(.95N)项。六排列ABC/CBA/BCA/ACB/CAB/BAC轮换，四个C页分池；冷操作、pump、tick和episode分开，缺失／超时／负差全留。实现后须核实际计数，现包没有样本PASS。 |
| 归属和计量lane | 先补P2-01/02/03；完整堆job还依赖P2-04。需要从纯正确性pilot切换到无深世界快照／巨大Recording trace的主计量lane，保留独立业务oracle；不能直接将现pilot循环100次当全量。 |
| 长样本成本／watchdog | 31.273394秒旧上限×300＝9382.0182秒≈2.606小时，与“约9300秒、2.6h+”估算一致；这是旧源规模假设，不是当前源实测或最低耗时承诺，且不含20预热、页别／启动／其它job。全量前固定会话交接块、worker内有效操作数及恢复方式；20+100不能任意塞进同一个180秒worker。单episode超180秒要STOP保留，不默延watchdog／降N／减少模拟秒。 |
| FT-04 | `$.ft04` 保持8000，start可尚未ready，后续自然frame；7200500ms→7200tick+500ms、两批3600/C0/seq4，10h→28800cap/八批/7200000ms截断，7201尾批另列；参考算法／序列化不进主窗。旧1e9µs runner不改。这些仅设计，长恢复计量和样本尚未做。 |
| 导航／字节 | `$.navigation` 1000有效变化、10×100、0/100/250/500/750/1000稳定点和自然queue_free合理；必须先满足≥65设备及>64真实事件，证明控件／引用／缓存跟踪端点和规范UTF-8／共享身份计量，不能靠强制free／清cache或JSON替代堆。512KiB／16MiB并未因堆正控而通过。 |
| 证据和停点 | `$.evidence/$.stops/$.watchdog` 有新run-id、固定源／argv、原raw／业务oracle／校准、所有失败、退出和SHA索引；互斥／保护／源漂移／脚本／mount／业务失败停依赖；计量不足INCONCLUSIVE；压缩／退化和时间检查点交接。规则充分，但全量实现及实际恢复能力待验，不能由文本推导执行READY。 |

**建议：先 D3b-0R，拒绝将“接受 PARTIAL”自动转换为整套全量放行。** 原计划:53–68明确D3b-0门先于可据以验收的样本；重复100次无法补回缺失基线、漏记UI或不可见的短暂峰。0R的最小产物是参考lane方案与短业务验证、通道覆盖／正控、分门依赖及可运行job入口，不必重新跑旧READ/V021或扩大产品范围。

若0R证明某通道在现边界内不可用，可由统筹另行选择**独立可判且有价值的子job**（例如规范字节／容器计数，或明确限定的B/C直接对照），相关整体门继续INCONCLUSIVE；那是范围明确的部分D3b，不是本报告建议直接启动的“全量D3b”。任何需新增产品seam、权限／native依赖、延长watchdog或正式修订判据的具体方案，须按原边界另决；本复核没有授权这些变更。

**G．报告／交接一致性与仍开放项**

**已验证：** 交付报告:3、141–156及交接:3、27–34统一 PARTIAL→REVIEW、0/4/0；分门READY只标源／保护／短业务／限定堆正控，A_full、CPU、完整帧、窗口峰均INCONCLUSIVE。没有把426/0写成100性能样本，未声称D3b全量或D4完成。报告:116–127保留旧失败和两次沙箱问题；README:25–29说明复现只能新标签、基线准备和候选未运行，交接未暗示可原地覆盖。

**已验证限制与待验证项保持开放：** D3b全量、D4、C其它三页、F-dense实建、100样本、1000导航、512KiB/16MiB/64MiB、FT-04新增成本、长恢复／全部retry／冷热、Windows/native/真人；READ INCOMPLETE、IR-READ-01/P2、r9 NOT RUN及旧FAIL、C/U资源必要性与有界性、未覆盖IO类别；V021整体、Stage D、FT-08、M2及FT-06／FT-10。V021-R1的限定终验不关闭V021整体，更不承接性能。现有debug引擎结果不代表release、跨OS或真实OS故障。

**产品结果：** 固定源、保护、归档、计数、短业务等价和通道局部正控可承接；完整预算与长期表现仍无结论。**协作结果：** 原失败保留、执行者交REVIEW而未自验、独立审查先读原件后对照PM；未修改其它事实源来制造收口。输入接手卡缺补记已如实列明，不补造历史。

**与 PM 首验的差异对照**

上述独立正文先落盘，其读取 PM 前版本 SHA256 为 **`8f04f4c8a51be529e73bc9f165dcc764358eb1aa5fbed821c81a1ce0073b933e`**。随后才首次读取 `R/research/2026-10-20-FT08-d3b-0-review.md` 全文；PM 报告本次读取 SHA256 为 **`1a9389d3aed2078c7a05102402d573be119862747aa75b6651b2d05011163e72`**。这一前序 SHA 标识独立形成的正文版本，不是本文件追加对照后的最终 SHA。

| 对照项 | 一致／分歧 |
| --- | --- |
| 总结论和分级 | **一致，无实质分歧。** PM:3–5接受PARTIAL真实性与限定、0/4/0，保留四门；与本报告独立结论相同。 |
| 426/0／旧失败／源锚 | **一致。** PM:44–92、98–129的提交边界、278成员、源归档、计数、两轮旧红和A_partial限制与本会话直接读取结果一致；本会话没有用PM封套代替重数。 |
| 四项P2性质 | **一致。** PM:187–198也分别裁为基线、CPU、计时／帧、窗口堆证据缺口，未判四个产品性能缺陷。 |
| 后续路线 | **一致。** PM:226–235先0R、短正控和合法夹具／分片，再由统筹决定可判子job；不直接以四门INCONCLUSIVE启动整套长样本。 |
| 开放项／权限／独立性 | **一致。** 未把D3b-0局部READY提升为D3b/D4/Stage D/FT-08/M2通过；未代替统筹。PM:24也记录接手卡缺补记，本次另外明确了派工所指20:3x补记同样未见。 |
| 核验覆盖差别 | PM:63–69另逐份复验了旧V021／READ分支的七套SHA索引；本报告没有重复这些七套全量重算，不把PM的旧索引计数写成本会话执行结果。本会话对旧路径的结论来自锚到HEAD全部为新增、原分支提交及reflog未移动，以及本轮131项history副本／原件直接对照；覆盖差别不构成结论冲突。 |

**对照后的定点补充核读（不改变预先形成的结论）：**

- 实际只读 `docs/ft08-read-r9-a1` 指针为 `b91191160070b54961b0e4fd7237c36eaee83a27`，末次 reflog 为北京时间11:21:41，早于D3b-0。补齐A节五个test/READ分支之外的docs/READ分支身份；同样没有移动。
- PM:177特别指出 `runner:278` 的 frame mark 达4096后直接return。该源码本会话已读：当前90条未触限，不构成这轮数据丢失；后续完整采集器必须增加显式 overflow／missing 门。将此明确归入已有 **P2-D3B0-03** 的最小收口，不另增P2，也不能因为timer自身有overflow就声称frame marker同样有。
- PM:100的 `balance45` 只是报告指向函数体返回行，实际声明为Observations:44；本会话的203条声明核对使用endpoint-map，全部匹配。此处没有版本错配，不新增P3。

**完成与停止**

UTC 13:05:06（北京时间21:05:06）完成差异对照检查点，处于45分钟时间盒内。未发生上下文压缩／退化／网络中断；只读ps曾被沙箱拒绝并按既有范围成功重试，未降低判据。最后仅对本报告及固定HEAD／交付SHA／tracked状态做收口读取。

本次唯一新增产物为 `R/research/2026-10-20-FT08-d3b-0-independent-review.md`；无commit／PR。**最终意见仍为：接受PARTIAL；P1/P2/P3＝0/4/0；建议D3b-0R，不放行整套全量D3b。** 未参与执行、未参与PM首验、未启动引擎、未自我验收、不代替统筹终验。到此停止，不接D3b全量、D4或其它任务。本次为复核完成通知，无需用户回复。
