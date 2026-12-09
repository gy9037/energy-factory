# FT08-D3B-BYTES-C｜Codex PM 只读首验

**结论：通过限定。新增 P1/P2/P3＝0/0/0。P2-BYTES-01、P3-BYTES-01 均满足本次限定关闭条件，建议统筹在验收链完成后 CLOSED；本报告不修改任务状态、不作统筹终验。**

P2 的关闭对象是“C operations 活动页期间的 100 次成功零 tick 命令及页面持有／自然刷新证据缺口”；P3 的关闭对象是“bytes 执行包顶层 fixed 残留 0R 身份”。旧 bytes 仍为限定 PARTIAL，本次 C 补测为限定通过。两批证据分别承接，不合成一次完整 bytes、瞬时 JSON、性能或 D3b 全量 PASS。

## 身份、方法与输入

- 首验者：本次独立 Codex PM 会话，运行时按 Codex／GPT-6 登记，精确后端型号／档位未独立核实；session `01a15a3c-28e1-7882-90f3-b2a59268ced2`。
- 开始 UTC **2026-10-20 16:56:32**，北京时间 **2026-10-21 00:56:32**；45 分钟截止 UTC **17:41:32**。
- **未参与执行、未启动引擎、未自我验收、不代替统筹终验。** 本会话只做本任务 PM 首验，不是运行复验或第三方盲审；未读取本轮另一位独立复核者的报告。
- 方法：只读 Git、源码、既存 JSON／JSONL／日志、SHA256 和内存中的 tar 成员核对；使用本会话 Python 标准库片段重数、保整数精度重编码、核原始条件。未导入或运行仓库 parser、analyzer、package、runner、driver、guard 或 oracle；未启动 Godot／游戏，未用 sudo/root/fs_usage，未派工或创建子代理。
- 唯一新增文件为本报告。不改产品／测试／交付物／旧证据／判据／任务状态／分支；无 commit／PR／push／merge。
- 已读研究根 README、当前阶段、唯一 Idea、协作试点补充、需求地图、FT-08 任务、会话政策，产品 AGENTS／PROJECT，以及锁定规范第 3、7、19、20、21、23 节。历史入口的旧分工不覆盖本轮明确授权。

**输入位置纠正（已验证）：** 指定简卡 `R/tasks/coordinator-handoff-20261020-1655.md` 实际只到 L59 的 19:0x 补记，没有 00:11／00:52。相应内容实际在 `R/tasks/coordinator-session-handoff.md:369–372`：L369 为旧独立复核的两项缺陷，L370 为仅 operations 的小型补测授权，L371 为 00:52 交付，L372 为本轮 PM／独立复核分派。已读取实际记录，不补造简卡内容，不修改旧入口；该既有位置失配不另计补测缺陷。

定位约定：

- `R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
- `P=R/product/energy-factory-formal-f1`
- `E=P/docs/verification/evidence/ft08/run-20261020T163248Z-d3bc`
- `EF=P/docs/verification/evidence/ft08/run-20261020T162006Z-d3bc`，本次首失败。
- `EP=P/docs/verification/evidence/ft08/run-20261020T163000Z-d3bc`，preflight 停点。
- `EB=P/docs/verification/evidence/ft08/run-20261020T150825Z-d3bbytes`
- `E0R=P/docs/verification/evidence/ft08/run-20261020T132550Z-d3b0r`
- `runner=P/tests/formal/ft08_d3bc_runner.gd`；`launch`、`package` 为同目录 `ft08_d3bc_launch.py`、`ft08_d3bc_package.py`；`base_runner` 为 `ft08_d3bbytes_runner.gd`。
- “补测报告”=`P/docs/verification/FT08-Stage-D-D3b-bytes-c-supplement.md`；“补测交接”=`P/docs/handoff/handoff-ft08-d3b-bytes-c-20261020.md`。

以下行号绑定固定 HEAD。JSON 用文件及键、JSONL 用行号／记录条件定位，数组下标从 0 起。“已验证”指本次只读核验；执行时事实来自归档，不冒称亲历运行。

| 固定对象 | 本次独立核对值 |
| --- | --- |
| 分支／HEAD | `test/ft08-d3b-bytes-c-supplement`／`5031b7de026da07fbaa8eb3776e4d3f75ccc9d93` |
| 实现／证据提交 | `5060c1e14dcacdc9e3fc31650b95710056b7f11f` |
| 父 bytes 交付 | `39682ad4fd3de096d45b167db9b67f98caf7fbe8` |
| 产品锚 | `e6bfa1bbeb31353561231d1ea056ce1b10a9876f` |
| 补测报告，8,528 B | `e1acda19acd234c577dee22cd8183c96b9dc021f65fed2c0b7acf390cf23037e` |
| 补测交接，3,191 B | `be855c69905c2dcfb55bf0f913b657ef39b0bcdb7125b42bf150d82a31af7143` |
| D3b 计划 | `3796c547d82e1c4fe414c783d181d08920123f9ff95837292d2c5f6881175c02` |
| v4 包 | `c1838a0bc1f3016f65d7693aca841001ab61e2a091ebdaaa3580c4f79aefaefd` |
| E/SHA256SUMS | `2dcbd6f6d1be79b7d4c1deaeb303a52c5a133d0c93cac904932641832e042e3d` |

## P1／P2／P3 计数与明细

| 项目 | 首验裁定 |
| --- | --- |
| 新增 P1 | **0**，未发现本交付中的重大产品破坏、越权或数据损坏。 |
| 新增 P2 | **0**，未发现需要返修本次限定交付的新阻塞；未测完整输入／瞬时峰／性能不记为已通过。 |
| 新增 P3 | **0**，v4 的目标身份问题已修正，未发现新的身份歧义。 |
| 原 P2-BYTES-01 | **满足限定关闭条件**：实际补上 operations 活动页的 100 命令、原始状态／持有根及自然刷新。详 B、E、G。 |
| 原 P3-BYTES-01 | **满足关闭条件**：v4 fixed 正确指向 bytes，历史 0R 和本次 supplement 明确分区；旧 v3／索引保留。详 D。该编号与旧 PM 的 P3-D3BBYTES-01 是同一项，不重复计数。 |
| 继承开放项 | 旧 0R 的 0/3/1 历史记录、P2-D3B0-02/03/04、frame FAIL、READ/P2 等不并入“本次新增”，也不因本次 0/0/0 清零。 |

## A．交付边界

**已验证。** 对完整已提交树作差分，非仅检查产品路径白名单：

| 比较 | 新增 A | M／D／R／其他 | 分布 |
| --- | ---: | ---: | --- |
| 产品锚 → HEAD | **1,736** | **0** | docs 1,711；tests 25 |
| bytes 父交付 → HEAD | **365** | **0** | docs 362；tests 3 |

本次三个测试新增文件恰为 `ft08_d3bc_runner.gd`、`ft08_d3bc_launch.py`、`ft08_d3bc_package.py`；新增 docs 包括两份交付文档与三份 run 的冻结证据。因此产品／五 JSON／公共 DTO／保存／旧 tests／driver／旧证据均零 diff。提交链实为 `39682ad4 → 5060c1e1 → 5031b7de`；tracked status 为空，既有 untracked uid/cache/source 未清理。

引用及最近 reflog 已读：bytes=`39682ad4`、0R=`788631cd`、0=`f4392d2d`、V021=`26000546`、V021-R1=`210ccc5e`、READ A1/B1/B2/B3/B3R1/B3R2=`b9119116/5cd44bdd/1ea48be0/991ac7bf/ec024949/bd72be26`；feature 仍为产品锚。全部最后移动早于补测执行开始 UTC16:16:44；bytes 最后移动北京时间23:32:34，其余更早。没有将当前树不包含的其他分支专属文件当作删除。

**运行源已验证。** `E/source-manifest.json:$.originals` 的 **1,556** 个成员与固定父提交的 Git archive 选择集合逐路径／SHA 相同，加一个新 GDScript overlay 共 **1,557**；E tar 和现场 source 对应文件全部匹配。新 runner SHA=`3da8716562ec211f620d050134a9a229d35bfd45135b37557260a819b85c51d9`。源 tar SHA=`c032c73e09702efe5b281fc115837e98172f26e3ee7ce4f57455070566384c96`；manifest SHA=`15ce93bff40a5217a4e22d52b927ef0fee13b99bba61a01aa58aae934b5f8835`。

纹理 tar 的 **1,394 成员／697 对**逐项核 cache SHA、asset SHA 和 source_md5；E 的 14 份 fixed-materials 原路径／副本／登记 SHA 三方匹配。EF 首失败归档也逐成员匹配其 manifest／父源，不用最终 runner 替换首失败源。只读归档核源，没有解压运行或启动编译。

## B．C 活动页 100 命令

**已验证。** `runner:80–98` 先 `boot_case`，再原 `_open_information("operations")`，`await settle` 成功后才记录 before 并进入命令窗。`base_runner:121–154` 用原 Commands 构造八台 F-ref、明示2000C种子、World.validate、Store/Codec 和原 Main.boot；预算仍8000µs。`ft08_d1_runner.gd:82–98` 的 settle 等待真实可见页、dirty解除、正文及按钮就绪，未调用 `_refresh`。

| 原始取点 | 页／实例／request_serial | publication／changed | t／在线桶 | C／RP 微单位 | dirty；窗口内 API 次数 |
| --- | --- | --- | --- | --- | --- |
| `c-active/before-page.json` | operations／62461577135／1 | 0／0 | 0／0 | `"2000000000"`／`"0"` | false；0／0 |
| `c-active/after-commands-page.json` | 同页、同实例、同serial | 100／100 | 0／0 | 不变 | true；0／0 |
| `c-active/after-refresh-page.json` | 同页、同实例、同serial | 100／100 | 0／0 | 不变 | false；view=1、cash_events=1 |

对 `E/c-active/commands.jsonl` **L1–100** 逐条独立核验：ordinal连续1…100，原 `submit("priority", ["F01", sale/research])` 交替，返回逐条严格等于 `{"ok":true,"reasons":[]}`，没有 queued；before/after publication及changed分别为 i−1/i，实际 priority 随命令交替。200个前后状态均为 ready、operations、visible/visible_in_tree/inside_tree/operations_panel_visible=true、confirmation=false；实例／serial／t／桶／余额／双钟不变。wall_ms=1700000000000、mono_us=0；不是同值拒绝或仅合成观测包。

对 `page-events.jsonl` **313 条**另行重核状态和顺序，未只相信 valid：

- L1 为 before-first-command。
- L2–301 恰好100组 `before-submit → Session.changed → after-submit`，每组 command号相符；同步循环内无 frame 边界、关闭／隐藏／退出事件。
- 共9个 SceneTree.process_frame 边界均在突发后；L307/308 是原 Shell 的 observation_view／cash_events 返回，L309起 dirty=false，L313为 after-natural-refresh。
- 313个事件都保持原页活动及上述不变量；无重开、重置或替换页。

自然刷新因果链也已读源码：`runner:123–130` 只 await settle；`formal_main.gd:627` 将原页标 dirty；`information_shell.gd:197–215` 在原 `_process` 的0.2s节流处刷新。`runner:68–77` 的探针只接原返回并记录。初次／最后完整 API 原件分别为 `ui-returns/0001-observation_view.json` 与 `0003-observation_view.json`，publication **0→100**、current_config.config_version **1→101**；cash原件0002/0004也为publication0/100。最终按钮文字与初始相同是100次交替后的实际结果，不据文字相同否定刷新。

命令 SHA=`24519c9401d88d25a0bf4324587b1a7e25553bd4f528006e0d18afdc3ce17bf9`；事件 SHA=`f182fabffda1bc830877f7440866c2e3a634a60950ddad964ac69ce3067c1c7e`。

**裁定：P2-BYTES-01 的 operations 活动模式缺口已补齐。** 证明的是同步100命令后自然刷新，不是命令之间逐次刷新、可绘帧响应或5Hz性能验收；其他三页突发仍未测。

## C．计数、复算、索引与历史

**已验证。** 从数组重数而非照抄封套：

| 原件 | 数组长度／`ok is not True` | 裁定 |
| --- | ---: | --- |
| E/c-active/result.json `$.results[]` | **582／0** | 最终补测运行检查 |
| E/analysis.json `$.checks[]` | **834／0** | 执行者第二实现复算记录，非独立运行或性能样本 |
| EF/c-active/result.json `$.results[]` | **582／1** | 首失败仍FAIL，exit1 |
| EB 的 normalizer/windows/dense/recovery | **36/0、6940/0、9645/0、156/0** | 原 bytes 独立合计 **16,777／0** |

本会话除重数834条布尔记录外，还独立重评100条命令、313事件、103份规范原件／逐根大小、6条DTO、4份API原件、3个DTO最大值及源／索引／保护等具体条件。没有执行 `ft08_d3bc_package.py`，不把执行者的834项称为本会话新增引擎检查。result SHA=`9da0b7ca3cb8b90d78ab8e46c98ce9047462f628cfd33d09eea698e004dd5f85`；analysis SHA=`06fb85c76cea2beb6a4cc2dc93351199e049a953d4916176f949a8b1b26df640`。

E compile/c-active均exit0、stop=null、pid_ended=true、stderr 0B。原 final gate 为 registered=2、archived=2、required=1、ok=true：活动lane是exact RealSession加透明观测返回探针，独立control lane是原RecordingSession，base_bound及health均通过（`observer-runs.json`；`ft07_ui_runner.gd:261–291`）。旧观察器和门未改。stdout继承的 `FT07_UI` 标签不是入口依据，实际入口由argv／源／result.runner交叉固定。

索引独立逐项核：

| 根 | 匹配／条目 | 索引 SHA256 |
| --- | ---: | --- |
| E | **182／182** | `2dcbd6f6d1be79b7d4c1deaeb303a52c5a133d0c93cac904932641832e042e3d` |
| EF | **174／174** | `19ad4fc0ac7e5e208bb0e165ca31b0ad9680cd0598631f6430cb937723c4a9ac` |
| EP | **1／1** | `20a234ceb99d3f080325ed6c1b0027d21f31c903fd4343305768d617ba9f5b63` |
| EB | **686／686** | `82142d57e584717f54d09af114e55828576a5509532d517ca1965535408ed570` |
| E0R | **376／376** | `8743deefbd3bd93dcd46980e36e5f7487ae9f78810311803a43949a6e67a69cc` |

五个索引均无重复／缺失；tracked集合减索引集合仅SHA256SUMS自身，索引没有指向untracked文件。EB/history-index的 **357项**原路径／副本／登记SHA三方匹配。新补测历史位于EF／EP两个独立目录，入口由E/README及old-evidence-integrity明确指向，不伪称E另有不存在的history目录。

EF唯一失败是原all-mount健康门：控制lane来源 `control` 不在允许集合，observer health保留unknown request source；没有把100条活动命令本身成功当作整轮成功。首失败与最终源的runner差分仅为该来源改成已有合法 `calibration`，以及新增初次／末次完整API返回留存（`runner:16,74–77,161`）；未修改观察器、产品或断言。EP保留ps沙箱拒绝，未启动引擎，不算产品失败。旧0R frame的exit **−6** 保留；旧字节失败／v3／旧报告均未回写。

**不同run的检查数始终分列，不拼成同轮。**

## D．v4 与 P3-BYTES-01

**已验证。** v4 SHA精确等于指定值。`E/execution-package-v4.json:$.fixed`：

- product_anchor=`e6bfa1bb…`，parent=`788631cd…`，delivery_head=`39682ad4…`，branch=`test/ft08-d3b-bytes-counts`。
- source_manifest是EB的绝对路径，SHA=`cf2bb06e73f86542072bef5e1fa577d9bb0306c934af93a385787cb499a61ff4`。
- source_archive是EB的绝对路径，SHA=`ae7d00884a72937831f83e69adb2332bc06be95e1586078f279260bcface0478`。
- 四个bytes GDScript overlays与EB清单／实际文件相同，原bytes launcher／analyzer指纹也匹配。

`$.supplement`另绑定本次parent39682ad4、补测分支、E、一个新GDScript overlay及两个Python工具指纹；其manifest／archive SHA与实际文件完全一致。compile/c-active实际argv逐数组匹配归档。不是把补测源伪装成旧bytes同一运行。

`$.historical.calibration_0R.fixed`明确保留0R的parent f4392d2d／分支／11 overlays，并将manifest、archive、v2、short_recovery路径绑定到E0R绝对历史根。其archive SHA=`4112824ce677cecc7ba49c66de80fa7233114dfa63f12fedc86358839a70e88b`核实；frame状态仍FAIL／−6。`historical.original_bytes_run.actual_jobs`的五组实际argv与exit逐项等于EB原件，并明确纠正旧两组100命令均发生在开页前。

旧v3 SHA仍为 `bc5895540b4f3a517ea53bcc376084d4088d86828cdbc4af79024341b5e58b8d`；旧v2仍为 `5731f085a6cf7db5d743b0616fb0ed871750b9195ba79b976a58251dc1ec9cdb`，原索引未改。元数据构建位置为 `package:154–190`；只新增test/package元数据，无产品改动。

**裁定：P3-BYTES-01满足关闭条件。** 顶层fixed身份冲突消除；未实际重跑执行包，不声称本会话验证了完整重现运行。`full_measurement_entry`仍NOT IMPLEMENTED／NOT RUN，绝对bytes无A/CPU/frame依赖不等于解除性能门。

## E．DTO、所有权与 16MiB 边界

**已验证：实际 DTO 与持有端点。** 亲读未改的normalizer (`ft08_d3bbytes_normalizer.gd:29–57`)；本轮原始载荷没有float，本会话用任意精度整数、固定键序、UTF-8、无空白重编码 **103份states、4份ui-returns、3份dto-max**，逐字节匹配。103份逐根大小及总和全部与ownership相同，没有内容hash去重。

| 量 | 本次独立结果 | 原始定位 |
| --- | ---: | --- |
| observation_view | 4605 → **4611 B** | ui-returns/0001、0003；dto-max/observation_view.json |
| cash_events | 150 → **152 B** | ui-returns/0002、0004；dto-max/cash_events.json |
| operations页面适配封套 | 30767 → **30788 B** | states/0001、0103的InformationShell；dto-max/page_presentation_operations.json |
| 产品持有根最大保守和，去probe返回根 | **36923 B** | ownership ordinal103／states/0103.json |
| 含probe返回根最大和 | **36940 B** | ownership ordinal101／states/0101.json |

6条DTO／页面记录都≤**524288 B**；页面读出包含控件／上下文及隐藏文字，是适配封套，非公共整页DTO。103个端点的9类根和均严格小于**16777216 B**。原件 `ownership.jsonl` SHA=`348428cbbe49fc4dac23191108178838293ddf7bb8a607ccdc10977f9d781b84`。

所有权清单沿 `base_runner:9–10,197–252`：观测业务容器和有界环、projection、四个Session侧车字段、整个信息页控件／上下文、既有I／恢复展示根，probe临时根另列。103点的bucket都空、projection.source为空、pending/batch为空；publication按命令上升。探针 `ft08_d3bbytes_obs.gd:7–54`按属性身份adopt、每方法一次super、原参原返回；历史日志／命令副本属于测试，不当产品持有。

**推断：本次没有新增产品长期持有／缓存。** 依据产品零diff、以上持有根与原源码：`observations.gd:195–214,283–329` 的priority命令只更新配置／接纳当前包，不创建逐命令全局源历史；原Shell刷新仍走现有路径。此结论不扩展为长导航／任意未来输入无泄漏。

**待验证：整个活动窗口的瞬时全活 JSON 严格上界，以及完整输入域／64MiB堆。** 本补测只交返回端点和实际DTO；没有采全临时生命周期或给出新的瞬时并集证明。因此E中的16MiB只能对这些端点作限定通过，不能将E整体写成“瞬时全活JSON门已通过”。旧bytes的10,394,101B静态上界仍只按旧固定合法路径及旧两份复核的限定承接，**不把本次36940B与旧静态余量拼成新窗口上界**。

这是补测报告L31–43、补测交接L14–18、measurement.scope/not_measured及v4.still_open已明示的开放范围；不是已证产品超限，也不是通过本次关闭P2而补写成通过。P2原定义的活动模式／持有端点／刷新证据已补，完整瞬时上界门继续独立开放。

## F．保护与未执行范围

**已验证至源码和归档，未重跑保护。**

- guard原件与归档SHA相同：`9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330`。引擎二进制只读hash为 `c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf`，与environment及实际argv绑定；没有执行`--version`。五JSON实文件hash全部等于environment登记。
- HOME身份未改，`launch:154–163`及`E/game-sandbox.sb`按原式限制HOME读写，限定证据根与引擎读例外；自有canary exit0、stdout=`['r', 'w']`、stderr空、前后SHA一致。
- 默认根仅`launch:44–53`的lstat；compile/c-active两份exit中的before/after与E/default-before完全相同。首失败的默认根metadata也一致。本会话未访问默认档内容；metadata相同不证明READ无IO。
- E prepare、compile前后、c-active前后、final共**6份**归档process gate均clear／active=[]；final own_writer_locks=[]，本次只读查看E／EF的自有scratch也无writer.lock。该进程结论属于执行时归档，本会话未另跑进程探针，不冒称全系统审计。
- watchdog仍**180s**（launch:203–224及两份argv）；异常只终止自有child。`ft07_ui_runner.gd:246–253` unmount触发原Main退出／Session关闭锁，未删外部锁、未杀用户进程。
- 源码、argv和归档未见sudo/root/fs_usage；本会话也未使用。EP的沙箱拒绝与执行者普通用户批准后重试记录保留，未通过改权限或改保护绕开。

**已验证交付边界表达／待验证未执行项。** 补测报告L3、43、65及交接L18、v4.still_open明确未做其他三页突发、全输入bytes、瞬时全活JSON、64MiB堆、CPU／frame／100性能样本、1000导航、完整FT04／长恢复、全量D3b／D4；未将同步命令数当性能样本。归档与入口allowlist相符。无产品变更、旧证据回写、PR／push／merge／发布。

仍开放：旧0R **0/3/1**历史记录及P2-D3B0-02/03/04、frame FAIL／根因和通道；READ INCOMPLETE、IR-READ-01/P2、r9 NOT RUN、旧FAIL；V021整体、Stage D、FT-08、FT-06／FT-10、M2；完整A/B/C成本／CPU／帧／堆及样本门；Windows／native／真人／真实OS故障。旧0R P3的历史处理不在本报告另行更新。

## G．关闭裁定与下一步

| 对象 | PM 首验裁定 | 限定 |
| --- | --- | --- |
| P2-BYTES-01 | **可 CLOSED** | 仅本次授权的operations活动页100次真实成功零tick命令、活动状态、持有端点及自然刷新覆盖；不追认旧C标签、不代表四页／完整bytes／瞬时峰。 |
| P3-BYTES-01 | **可 CLOSED** | v4固定bytes身份、历史0R及supplement分离且指纹匹配；旧v3／索引／失败保留。 |
| 新增 P1/P2/P3 | **0/0/0** | 不包含仍开放的继承问题，不等于整个FT08无问题。 |
| bytes-counts＋C补测 | **建议接受限定组合结果** | 旧PARTIAL与新限定通过分开登记；完成独立复核／统筹终验后，由统筹在现有开放门内确定下一项，不能据此直接放行全量／D4。 |

本报告提供可关闭裁定，**不实际关闭任何任务，不代替另一位非执行者复核或统筹终验**。本次没有补做关键实施、运行或新的瞬时预算证明；没有借首验扩大范围或改口径。

产品结果：缺失的operations活动页突发已有可核原始证据，执行包身份已清楚；实际DTO及端点量通过，完整预算仍开放。协作结果：固定源、原失败、计数和限定均独立核对；简卡与完整交接的位置差异已如实记录，执行者未自验，PM未代终验。

唯一产物：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-21-FT08-d3b-bytes-c-review.md`。无commit／PR。未发生上下文压缩／退化；在45分钟时间盒内完成。

**未参与执行、未启动引擎、未自我验收、不代替统筹终验。完成后停止，不派工、不接全量／D4／其他任务。本次为首验完成通知，无需用户回复。**
