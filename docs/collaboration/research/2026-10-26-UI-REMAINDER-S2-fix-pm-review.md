# UI-REMAINDER S2 补证：非作者 PM 复验

日期：2026-10-26。结论：**needs-fix**。P1：0；未关闭 P2：1（页头残留）；非阻断 P3：1（工具参数文案）。原 P2-01a 稳定截图、P2-01b 信息页正反切换、原 P3-01 finalize 汇总门，本轮可关闭。原 P3-02 页头风险已有确定证据，升级为 P2-02；S2 整体尚不能通过，不据本报告开启 S3/S4。

本报告由 Codex 作为非主要执行者做第一道 PM 复验。主审亲自读取源码、记录、日志及图像，独立重算封存和保护清单；Standards／Spec 两个只读审查代理分别核对工具与规格。未参与产品实现，未运行 Godot、作者 runner 或 finalize；只新增此报告，未改产品、任务、素材、证据、旧报告，无 commit／PR。最终复核仍由 OpenCode 统筹负责；本报告不是作者自验，也不冒充无上下文盲审。

## 固定范围与事实源

- R：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
- P：`R/product/energy-factory-art-p2-r2`
- M（本次补证）：`P/docs/verification/evidence/ui-remainder/run-20261026T151619Z-s2-fix`
- N（旧 S2）：`P/docs/verification/evidence/ui-remainder/run-20261026T142335Z-s2`
- E／F（S1）：同级 `run-20261026T124045Z`／`run-20261026T131611Z-s1-fix`。
- 基线实测 HEAD：`90e8fed0a27a30b4b7823ce9202658571ad59f44`；工作树 6 个 tracked WIP，不能简称 HEAD 已包含 S2。6 路径为 `docs/formal-art/ui_remainder_run.py`、执行报告、交接、`src/formal/formal_main.gd`、`src/formal/ui/information_shell.gd`、`src/formal/ui/ui_art.gd`。新增 runner／finalize 和证据另在未跟踪范围，6 不代表所有文件数量。
- 规格：`R/tasks/UI-REMAINDER-INTEGRATION-dispatch.md:110–114`、本轮用户要求、前轮 `R/research/2026-10-26-UI-REMAINDER-S2-pm-review.md`；执行报告顶部 S2 补证段、同名交接顶部。

以下“已验证”指本轮独立读取／重算／实际目视支持；“推断”标出原因；未亲自运行的引擎结果均表述为封存执行证据，不宣称 PM 新跑。

## P1／P2／P3 裁定

| 编号 | 结论 | 证据与影响 |
|---|---|---|
| P1 | 无新增 | 未见覆盖旧证据、越界写产品或将失败 attempt 计为成功的事实。 |
| 原 P2-01a | 关闭，本轮已验证 | 60 次稳定记录全部满足实际等待与刷新门；新稳定 region／research 图已有人读得出的名称、费用、条件，ready 下无重试入口。 |
| 原 P2-01b | 关闭，本轮已验证 | 三尺度研究 7 阶段、设备 3 阶段、现金事件 6 阶段，实际节点纹理、列表／禁用状态及 Back 关闭成立；限定为显示与读取链。 |
| **P2-02（原 P3-02）** | **未关闭；必须定点修复** | SP／TP／HP 125/150% 的 deferred 分支没有撤回先前 applied 的页头 normal override；状态与实际背景不一致，并保留旧尺度 StyleBox。 |
| 原 P3-01 | 关闭，本轮已验证 | finalize 使用完整 attempt 门；fix-01／02 不通过，fix-03／info-regression 通过；根 final 不再仅以 failures 汇总判定。 |
| P3-03 | 非阻断文字修正 | 执行报告第 21 行称“必传新根/attempt”，实际 finalize 第 9 行只有 run-root required，两 attempt 参数有默认值。本次实际身份明确，不影响结果，后续文档须按实参定义说明。 |

### P2-02：高度不足时残留旧页头，是产品显示缺陷

已验证：`ui_art.gd:106–113` 在 `title.size.y < 24*s` 时仅写 deferred metadata 后返回；没有移除此前通过 `label()` 添加的 `normal` override。调用入口为 `formal_main.gd:481–486` 的 deferred 标题处理。Title 本身、字号、行高没有被新建或替换。

`M/fix-03/jobs/s2/s2-records.json` 共 36 个页头记录（3 次挂载 × 4 次尺度 × 3 面板）：

| 尺度 | Title 实高／门槛 | 状态 | override | 次数 |
|---|---|---|---|---|
| 100%，含回到 100% | 24／24 | applied | true | 18 |
| 125% | 29／30 | deferred | **true** | 9 |
| 150% | 35／36 | deferred | **true** | 9 |

这不是“125/150 新尺度应用成功”，也不只是少测一个分支。可选背景在不满足高度门时应回退；现实现依赖先前缩放历史，保留旧背景及其内容边距／切片尺度。源码和记录已足够确定退出分支缺陷。已看的旧 N 同产品字节 SP／TP／HP 三尺度图中，125/150% 仍可见细长蓝灰页头条及左端短金色饰线，与残留事实相符。没有据此声称标题文字已严重裁断，P2 的依据是实际背景未遵守门及尺度状态，非审美偏好。

`ft10_ui_s2_runner.gd:84–96` 仅要求 status 为 applied 或 deferred，且 applied 时有 override；它没有要求 deferred 时撤销旧 override。fresh 短 Label 无背景断言只覆盖首次进入，不覆盖 applied 后退出。因此 **1465/0 不等于页头通过**。执行报告第 17、27 行已诚实披露，不能因作者只获补证授权而指责其未自行改产品；本次由 PM 明确裁定修复范围。

### 最小修复范围与交回门

只修 `UIArt.optional_header` 的自有背景生命周期，加定点测试和新证据。deferred 时清除本助手此前挂入的 normal override／恢复原背景；若原节点已有非本助手 override，应保留或恢复它，不能一概删除。保持 Title 身份、原文字、字号、行高、布局顺序；不靠扩大标题、缩字或取消高度门解决。

对同一实际 SP／TP／HP Title 补 100→125→150→100、从 125/150 开始以及 repeated deferred 的往返检查：applied 对应当前尺度纹理／切片／边距；deferred 不残留本助手背景；回到 applied 能正确重挂，原背景可恢复。应记录可见状态和实际 StyleBox，不能只断言 metadata；fresh 短 Label 测试保留。增加一项“省略清除”负控，证明新断言能杀死本次缺陷。

新独立 run、失败 attempt 保留，不改 M／N／E／F。复跑改后的 S2 专项、SP／TP／HP 对应 s／t1b／h、共用 ui_art 的 art／matrix／ft03ui／matrix-shot 等受影响回归；最终候选若修改产品 src，须提供新的完整 12 job 回归，旧 N 不再作为修复后产品的完整回归替代。提交三面板 100/125/150 与回到 100 的真实可见截图，包含具体背景状态记录，再由非作者定点复验。不得动经济、五 JSON、schema、save store、设置持久化、FOCUS_NONE、动态文字及业务禁用条件。本报告只裁定范围，不执行修复或改变任务状态。

## 稳定门与状态切换核对

**已验证稳定门成立。** runner 第 7–28 行先 `create_timer(0.25)`，再用实际 ticks 循环至少 250ms，然后最多 180 帧等 `_dirty=false/_region_left=0`；不是固定等若干截图帧。60 次记录实际 250–285ms，全部 dirty=false、region_left=0、retry_visible=false、state 非空；world 深拷贝与 last_saved_seq 前后相等。第 20 行诊断断言写 >=200ms，但前面的 while 保证 >=250ms，本次记录也全部达到；不将单独 200ms 断言误报为 250ms 的唯一保障。

区域第 153–154 行核 F01 已启用、F02 启用费和扩建顺序。亲见 100/125/150 图不再是空详情／默认裸卡；F01 已启用、F02 2000 C／科技与金币不足、扩建顺序出现。仍有“实绩：待统计”，对应 t=0 无已结算经营样本，不能把刷新完成等同产生统计数据，也不当作本轮原空白缺陷复发。

**已验证直接切换成立。** runner 第 36–82 行走真实挂载的信息页：

| 对象 | 顺序及直接核对 | 边界 |
|---|---|---|
| research T1-01 | done→missing prereq→poor RP→enough→poor→missing→done；三尺度合计 21 次；check／lock／info 的 meta 与实际 Button texture、disabled 对应 | RP 不足仍为 info；足额可用，已研究可查阅。测试断言原生标题以“阶段”开头，并保留记录中的完整文本；不把这一断言夸称逐字验证全部科技文本。 |
| devices | actual type_filter 的 select + item_selected；empty→nonempty→empty，合计 9 次；实际 _list_count 与 empty／devices 图标相符 | 空是当前筛选无匹配，不代表设备类型解锁；画面文字也保留该区别。 |
| cash events | error cursor→empty→info→empty→error→info，合计 18 次；走真实 cash_events 解析／格式化，meta 与 TextureRect.texture 匹配；滚至目标并断言 event_text 全在 viewport 内 | 观察记录由测试注入，未执行真实赚钱命令；只能证明读取／显示链与退回状态，不等于经济链。 |
| nav／Back | 每次 stable 检查四 nav 与 Back 实际 texture；Back icon_max_width=32*s；每尺度实际发 pressed 后信息页关闭 | 是合成信号，不冒称真实鼠标／Windows 输入。 |

**保存各态保持通过，范围不扩大。** 60 条三尺度状态／回到 success 记录核精确动态文字、纹理、非交互、world／seq 不变；成功勾仅 ready + 无 job + q0。halted 为 error、readonly 为 lock、job／queue／recovering 为 clock、bankrupt 为 warning、其他无图。另保留非零 2/10 秒补算检查。本轮看了 150% 的全部 10 种保存截图，原代次／验证目录／队列／补算文字可见，没有发现非成功状态残留成功勾。仍是 test-side 状态注入，不是实际磁盘故障或恢复时钟全链复现。

## 执行证据、封存与旧基线

| 本次 attempt／负控 | 读取到的结果 | PM 核对 |
|---|---|---|
| fix-01 | parse 失败；s2 exit1，无 result，SCRIPT ERROR；final=false | 保留 stdout／stderr／argv／exit／runtime；不能以无结果视为 0 fail。 |
| fix-02 | 1465 checks／48 failures；exit1、SCRIPT ERROR；final=false | RP int／String 夹具错误及等待问题记录保留。 |
| fix-03 | 1465／0；exit0，无 timeout／SCRIPT ERROR；final=true | import 与 s2 身份、test/source/result SHA 链成立。 |
| info-regression | pages52 + details56 + sale319 = 427／0；各 exit0，无 timeout／SCRIPT ERROR；final=true | 新跑三项，非新增 12 job。 |
| negative-save | 1349 checks／6 failures；exit1；killed=true，无 SCRIPT ERROR | 独立 runtime 将 halted 的 error 改成 save；6 是三个尺度各 symbol/texture 两条失败，不是 6 种状态或 6 个 job。 |

finalize 第 32–36 行确实要求 attempt.pass、source_unchanged、每 job exit0／no-timeout／no-script-errors，并对非 import job 要求 checks>0、failures=0，再结合 negative 与 guard。独立按现存记录计算，两个失败 attempt 都不能过门。第 37–39 行先写根 final 再封存，已封存根拒绝重写。本轮不执行该脚本，避免产生新证据。根 final 标 review，visual 明写执行者未验，与作者交接一致。

**独立重算：**

- M 的 SHA256SUMS **10,325／10,325** 全匹配，清单路径集合与排除缓存／home／scratch／__pycache__ 后的实际成员完全相等，无漏项／多项。SHA256SUMS 自身不递归封入；没有冒称另有独立 SEAL。
- M 的 58 张成功截图，路径／实际 SHA 与 shot records 相符，58/58 arrived=true、synced=true、waited=0。58 是 fix-03 成功集合，fix-02 留存的失败图不混进通过数。
- fix-03、info-regression 各 **1,973** 项 source-manifest，对 runtime 与当前 P 逐项重算均一致。
- 与 N/s2-final、N/suite-02 比较，两者均仅 `tests/formal/ft10_ui_s2_runner.gd` 的快照 SHA 不同；**131 个 src 条目全相同**。据此 N/suite-02 的 **12 job 28,655／0** 可引用为本次未变产品的历史完整回归。报告已明说本次只新跑专项及三 job，未冒充新跑 12 job。
- protected before/after **1,631** 普通文件清单相等，当前逐项 SHA 无变化；old-evidence before/after **229,357** 清单相等，当前逐项 SHA 全匹配。额外独立扫描旧证据普通文件路径集合：0 新增／0 删除。
- 覆盖旧 N 的成功与失败、S1 E/F、旧 FT10 clean/P2/P2b/mutations 等清单内普通文件；旧 N seal SHA 保持不变。symlink 身份／目标未完整审计，不扩大“0 diff”的范围。
- 素材源 273 项及 manifest/seal 由 guard 引用，保护清单与未变产品快照提供持续性证据；本轮不重新做素材权利或全包视觉验收。

## 实际目视范围与限制

本轮主审逐张打开原 PNG，**共 34 张：M 新图 25 + N 旧基线页头图 9**。下表完整列路径及重算 SHA。没有把全 58 图、旧 130 图或失败图计作全量已看，也没有使用空白旧证据替代。

- 新信息页 15 张：三尺度 region／research 共 6；150% operations 1；research done／missing／enough 3（poor 由 page-150-research 覆盖相同画面）；devices empty／nonempty 2；events error／empty／info 3。
- 新 SaveState 10 张：150% 全部 10 种状态组合；100/125% 保存图只核机械记录，未逐张看。
- 旧 N 页头 9 张：1280×720、night、SP／TP／HP 各 100/125/150。M 没有新增页头 PNG；M 页头有运行记录，视觉引用同产品字节的 N，不能把旧图说成 M 缩放往返的现场截图。

视觉结论：目标中文、图标和状态含义能辨认；稳定信息页不再出现前轮早拍空白／ready 重试／裸 ID。研究缺前置为锁，缺 RP 为 info；事件错误叉、空盒、有内容 info 与文字对应；Back 和导航可见。保存各态目标文字和符号无新错配。已看页头文字可读，但 125/150% 仍显示残留背景，按 P2-02 不通过。

这不是整屏“无任何裁切”的签认：区域／研究／设备列表和教程／帮助仍有 ScrollContainer 当前视口截断的下方内容，研究按钮保留既有省略号；保存长态画面中的右侧说明也有滚动视口边界。此次不将这些既有视口表现夸称全部可见，不从静态图推断点击可达。原 100% 历史裁切边界、F03–F06 fallback、F02 启用规则及此前限定保持；本轮未重审它们。

未验：M 新页头修复后截图及往返视觉（尚无修复）、全 day/night × 1280/1920 × 100/125/150 矩阵、Windows／物理 DPI／字体替换／极长文字或 root_tag／性能、真实磁盘故障、真实鼠标路径、symlink 全身份。不是 46 件全部接入验收，S3/S4 未做，不能随本次已关闭项一起关闭。

## Standards

独立只读代理核定：未发现新增硬规范违规；前轮 finalize P3 已关闭。成功／失败 attempt、来源 SHA、旧基线引用及只补测试范围表述符合证据与未验披露要求。剩余 1 条非阻断文案问题：执行报告“attempt 必传”与实际有默认值不一致（P3-03）。未发现需增加阻断的代码气味；不把页头规格问题混入此轴。

## Spec

独立只读代理核定：原 P2-01a／b 已有真实稳定门与直接切换证据；新确认 1 条 P2：deferred 未撤销已 applied 页头（P2-02）。无需以重审整批取代定点修复。主审的图像结论与其源码／记录结论相符；代理没有代称亲自看图。

两轴计数：Standards 1 条非阻断 P3、无硬违规；Spec 1 条未关闭 P2。机械补证通过，S2 总结论仍为 **needs-fix**。

## 关键证据 SHA-256

路径使用上文 R/P/M/N 定义；均为本轮读取文件的完整 SHA。截图逐项 SHA 另列下节。

| 路径 | SHA-256 |
|---|---|
| P/docs/verification/FT10-UI-REMAINDER-integration.md | f95ed3ef8e297572795788476309133d11c684a4c09585ab69b38de625be68a5 |
| P/docs/handoff/handoff-ui-remainder-integration-20261026.md | a631ec8cb442c5415fe7c7daeccdc1755a747c6dd963aa7e3240fb06d4939021 |
| P/docs/formal-art/ui_s2_finalize.py | a31411ef36a02c8ec3c6c68d523c6aba1b24cd4b90f41ffacac5f4c8b369a5d2 |
| P/tests/formal/ft10_ui_s2_runner.gd | 848bfd70b83d2607d9d0be00cc3ab5c69c9af590895459439e3b685e7784e13a |
| P/src/formal/ui/ui_art.gd | de45fa147086d2f14994904d34d5db21c6361e31c482932865d6468e16ac41e3 |
| P/src/formal/ui/information_shell.gd | 026602064d0b54035dafa4e9e584e53ffb35997fa0541e515afcb8e67bfb3af2 |
| P/src/formal/formal_main.gd | 6c04b5f5763ad93595f86413e48db365c64e8f5ef06a5863482b5927e3e856cb |
| M/SHA256SUMS | 4fa853101fee4e7317a226469450685d25fdf3df7836f7a2e4541ada7b4d1e24 |
| M/final-integrity.json | 74d7ad1f6ee066f698f0b7304351b749ff88e025f78196de4e2c912d6991944b |
| M/fix-03/final-integrity.json | 737c985eb89c08f0d8260a3659d62fde690f2cc63187ad0052ac33738838f6c2 |
| M/info-regression/final-integrity.json | 74ca2633d98701f947769b99f082ee11555b2cbee6f167b5d1dbe066458daebe |
| M/fix-03/source-manifest.json | 7dea168ba5579be28f488e9e6815eddac446a72c6b316e3993e09d0dbc21ce99 |
| M/fix-03/jobs/s2/s2-records.json | 67d1443eaf92a6227d70a7b2cacaf1f017a388239dc296e4c631dd26869f4844 |
| M/fix-03/jobs/s2/result.json | 6488e0813817cfb0a4ea1cf0e18d611981a0f9f923c11a9854d421bf4803e017 |
| M/negative-save/result.json | b83b43c0ef56e56117ad87847ce4c4ca6c556821d737b5794bac9209df68c736 |
| N/SHA256SUMS | aa091429c18d0a7682512fcdabf8a85bb0a35952b096d7bae4f20588d9f87ad8 |

## 实际打开的截图与 SHA-256

新图目录 A = `M/fix-03/jobs/s2/screens/`；旧图目录 B = `N/suite-02/jobs/matrix-shot/screens/`。只有本节所列 34 张计入本轮目视范围。

| 目录 | 文件（已实际打开） | SHA-256 |
|---|---|---|
| A | page-150-region.png | 135a78eac7b53d75a8bb3682136495ee920090600b972221e108d02604e9e39c |
| A | page-150-research.png | 408381076d6746186191f44ca9b024a38869d243f04862e1829050227d2d066f |
| A | devices-stable-true-116.png | 7cdc3163d332d7aacff3a2131b5dd53cace57eb3228bd9ccffbc8d2b73ce6e9f |
| A | events-stable-error-122.png | fdc6162f0a4c24ab25fddfdf7792f44d6aa9e3d0b849df26efc2dc4f296af8b0 |
| A | devices-stable-false-118.png | afcfbff261c0b6f2220f2459b30980dae35a18231cda7d72a7b1c6d9b6e80d94 |
| A | events-stable-empty-124.png | 4e349d79d8ddee4ef76cfacda987f066f63cf190d7888185b0640a026f987104 |
| A | events-stable-info-126.png | ea7fc056f4873e0758613dbb14e56d9cab4fc382f1d348b221cddf330445bd89 |
| A | research-stable-done-102.png | e0dbd2c0bc1b380666b859a57263f03fc1e6371a7bc5c08cd83bf0765f02d215 |
| A | research-stable-enough-108.png | 2d583fe3c2f4e1b8f5ca897be45b5d0517e0265811d1213eda6ba0255a32aa6c |
| A | research-stable-missing-104.png | 1a6febefe96fb2fbedcac28ccea8091aeb7bb444f34c8b57a645f2795da525db |
| A | save-150-ready-jobfalse-q0.png | 4e3a6a0cf705a701db612a6c85d472b414231c705e92af8ed44d76b5536fb31c |
| A | save-150-halted-jobfalse-q0.png | 7993653acf8a6b0d71fab4ae7917430a37fc47f17329735f34b7615b444183c2 |
| A | save-150-readonly-jobfalse-q0.png | e4480474fe8e9ce3ba1f34a51057322e0cacfd2c4f00ad5a31c0f4d3485a8ec8 |
| A | save-150-ready-jobtrue-q0.png | 5114ca258f0c7927ed63566cfe442845ab5deddc7557a6fd9b62aff521e101d3 |
| A | save-150-ready-jobfalse-q2.png | 5c616d43a87420336dc8ad06d6a70b9bf029cf556b4a45f8fa746886750f3147 |
| A | save-150-ready-jobtrue-q2.png | ac7f09492ee95e5a6f858c369847823e7b470dc1aa34d018493c411cefeb91c2 |
| A | save-150-recovering-jobfalse-q0.png | de7372d738d99af0bee9fa7e3e51e42a73ba8aabfda3e32b8e62ff9b40b01b01 |
| A | save-150-recovering-jobtrue-q0.png | 685e6942b6593aa189ed13cc1201f6fc5da182bbbde5624b54cc6aee9f983741 |
| A | save-150-bankrupt-jobfalse-q0.png | c444df4b6701005bdeba12f7cff72fbe72ea80206ff41840550e30e0958ec835 |
| A | save-150-blocked-jobfalse-q0.png | 05b3b23bafcb2964412004a2b61d41769d9348e96bf3ed427d220b58f0a268fb |
| A | page-100-region.png | 5ad1544ae0b81a111e38b1035cd9dc7124acda7cf981b6dcd62599ed3df192d5 |
| A | page-125-region.png | 09020e5f900595499537a40b56ef99dd18afe41973febceaddc9f80a6d656b2f |
| A | page-100-research.png | 349a2781356262c7648d277e4e79e0e66bc309fbed74fe28c3db7fae13ec3dfd |
| A | page-125-research.png | a2475dc9ab32774a0796747ddc73ddf9f118106ba3d7044045e8b050948f815e |
| A | page-150-operations.png | c80fc8d2b2af22b1e79520985e2e8ea76b7979f0687a8524dfb11af1b55d70e7 |
| B | 1280x720-100-night-settings.png | 16b9667bfd47c852ab01f0587e77bc712ab9e2e9e94f77dbdac457870ec09c79 |
| B | 1280x720-125-night-settings.png | f2d590a46a3af0470d667f41bc397dd72a92e71b6f58ad8f4f64a54576848202 |
| B | 1280x720-150-night-settings.png | 3e0c56cb4ae260bbf0a422e1b900a28f92e00cc2dce3fed62b5d6b70bb88558b |
| B | 1280x720-100-night-tutorial.png | 7ed177a2c0cb589d8cc64d21b99fcbbccd3688d48602dc88847dbff2cd14f229 |
| B | 1280x720-125-night-tutorial.png | 397d6f1fac7b7b99eb4527e0aa8b92faad308ff303f686f2526d7e4d02180cf5 |
| B | 1280x720-150-night-tutorial.png | 3b953516745206606d58364c4f1003fc1976c86278c15e141fa6e3cd6dcd0952 |
| B | 1280x720-100-night-help.png | ebc5da218407a442fec158f7fd4701a450f77f965e564dbbf7e24500f97a02ef |
| B | 1280x720-125-night-help.png | 3c13223eadabdaad5487d776763b3f2dfedcce5ce289f3ffca489d393e57c4d6 |
| B | 1280x720-150-night-help.png | 381a8c248087b8e9c1b102abe6692eac80f5fd8db57ec6b4a91acd7f69d202c7 |


