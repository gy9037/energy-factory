# FT-10 美术 v2 接入修复：非作者 Codex 复审与视觉签认

日期：2026-10-26（UTC+08）。固定审查范围：`a67eb898..ffc091f8`。

**结论：needs-fix。F1 截图同步、F2 全新十 job 来源链、F3 当前封存成立；F4=A 已看场景可作有限视觉签认，但 BUILD 选中菜单前缀没有纳入宽度测量／验证，区域页主题缩略图缺运行截图，不能签成全部视觉通过。** 不再沿用此前“模型无法看图”的整体 blocked；本次已实际打开 44 张图。未发现本切片 P1 产品数据问题，保留 2 项 P2 接入／证据缺口和下述 P3 记录问题。

主审：Codex，非产品／素材主要执行者。本次没有补写产品、测试或美术，故不存在由主审自验自己实现的情形。独立读取代码、JSON、日志、Git 对象并计算 SHA；图像由主审本人实际打开判读，支持子审不承担视觉结论。不运行 Godot，不执行交付的 prepare/run/seal 脚本，不改产品、任务、旧／新证据，不 commit／PR／push／merge。唯一正式新增产物为本报告；辅助计算写临时目录。

## 1. 固定输入与证据身份

| 别名 | 绝对根 |
|---|---|
| R | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle` |
| P | `R/product/energy-factory-art-p2-r2` |
| E | `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix` |
| M | `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix-mutations` |
| O | `P/docs/verification/evidence/ft10/run-20261026T0729Z-artv2` |
| OM | `P/docs/verification/evidence/ft10/run-20261026T0729Z-artv2-mutations` |

所有别名可按上表递归展开为绝对路径。审查依据为用户本轮 F1–F4／只读指令、R/tasks/FT10-ART-V2-INTEGRATION-dispatch.md、前次 PM 报告及本次作者修复报告／交接。根 README／当前阶段／唯一 Idea／协作补充／需求地图、R/P AGENTS／PROJECT 与锁定规范 §3/7/19/20/21/23 已读取；历史角色文字以用户已确认的 Codex PM、OpenCode 统筹结构为准。

- 交付 HEAD：`ffc091f8f873e9d594a89bd103afcc4ce449b84f`；分支 `feature/ft10-art-v2-integration`。
- 复审起点：`a67eb8987e8137db346783411cec8b18749420c7`；merge-base 正是此提交，两点 diff 与此范围的三点 diff 等价。
- 代码／测试修复：`3d89ae4a` → `261d69b9` → `733d9a20`；运行 HEAD：`f19a780788c4753d4bcb6b8b39f73388eb31e362`；之后交付提交没有改变 src/tests/assets/content/project.godot/docs/formal-art。
- 指定 diff：9 个修改、2527 个新增路径；非 docs 修改恰为 4 src（formal_main、build_menu、layout_dialog、selection_panel）＋4 tests（ft06_k4f、ft10_12slot、ft10_art、ft10_s）。另一修改是 formal-art README。新增为文档／证据，不把 source 快照中的代码副本重复计为产品改动。
- 初始核对时 tracked status 为空；存在既有未跟踪产物，**不称整个工作树 clean**。收尾发现并行工作区改动，见下方冻结说明。

**收尾冻结说明（19:39 UTC+08）**：HEAD仍为`ffc091f8`，但工作区此时报告3项未提交修改：`src/formal/ui/build_menu.gd`、`tests/formal/ft10_12slot_runner.gd`、`tests/formal/ft10_art_runner.gd`。这些不是本次主审写入，未纳入本次固定版本结论，也未对其作返修验收。逐项回核报告中68条文件SHA记录：原证据／图像未变；其中12slot脚本工作区字节已变化，但本报告所列SHA仍与`ffc091f8`的Git对象一致。E的179项封存收尾重算仍179/179。下文“当前脚本／当前文件”均指审查时已固定的交付版本；后续改动须另行提交固定HEAD和补证复验。

结论用语：**已验证**＝本次只读复算／源码／实际图像支持；**推断**＝有依据但未重现；**待验证**不计通过。作者记录的进程执行由保存的 argv/exit/log/result 链支持，本次没有重跑引擎。

## 2. F1：截图同步与 M1 负控——通过

已读取 `P/tests/formal/ft06_k4f_runner.gd:147` 起的 shot 实现：捕获共享字典，回调写 `state["drawn"]`；连接一次性 post-draw 后 force_draw，最多等待 30 个 process frame；未到达则记失败，返回 path 空／synced=false，不保存 fallback PNG；返回前清理仍连接的回调。

主审递归解析两份 shots.json，并逐条核 PNG 路径与 SHA：

| job | metadata | PNG | arrived=true／synced=true／waited=0 | 重复 tag／路径SHA不符 |
|---|---:|---:|---:|---:|
| artshot | 20 | 20 | 20/20 | 0 |
| ft10mshot | 84 | 84 | 84/84 | 0 |

waited=0 与 force_draw 后立即收到事件的实现相符；不能把“等待0帧”误判为没有同步。同步断言只证明该绘制信号及图像保存链，不自动证明任何给定业务状态均已拍到，仍需看图及夹具状态核对。

M1 的 diff 确实退回标量捕获；M1-result 为 372 checks／20 failures，20 项全部名为 `frame_post_draw <tag>`、detail `waited=30`；stdout 对应，`M1-screens/` PNG 数为 0。负控成立：不会把未同步结果继续当成功图片。M1 进程 exit 记录为0，但断言 failures=20；“killed”按断言失败成立，**不是进程非零或 SCRIPT ERROR 杀死**。新负控仍有扩展加载 ERROR，见 §7，不掩盖。

## 3. F2：全新十 job 来源链——通过（已保存证据范围）

`E/run.py` 显式逐 job subprocess 执行，没有旧 run 结果导入／复制分支，`reuse_headless=false`。`prepare.sh` 使用 git archive 创建隔离 runtime 和 source 快照，复制 import cache，清空 runtime 的 extension_list，链接既有工具。主审未执行这些脚本。

独立核验：

- `source/` **1847 文件**，路径集合与 run HEAD 的指定 Git archive 路径集合一致，逐文件 Git blob ID 无差异；重新计算聚合 SHA 为 `2d77199b7392709bd96d677cc79e7b390b8f753347155943ca73572a6ef60585`，与 final／gates 的 source/runtime digest 一致。现存 runtime 同口径也是1847，缺失／额外／字节差异均0。
- 每 job 的 argv 和 exit 两份 argv相同，head相同；test SHA与source及当前相同文件一致；final内argv摘要吻合；实际result SHA与exit及final一致；checks／failures三处一致。timeout_s均600，exit均0、timeout均false、result_missing均false。
- 保存的UTC时间按串行顺序为 **11:04:55–11:09:21**（本地19:04:55–19:09:21）；无重叠job、无计入的timeout或-15。start/end tracked 均为空；start/end engine、canary、保护区 gates 均true。
- 十份新clean job stderr 实际 **0 ERROR／0 SCRIPT ERROR**；stdout末尾计数与result一致。不能把这个范围扩大到负控或丢失尝试。

| job | checks | failures | elapsed ms | result SHA256 |
|---|---:|---:|---:|---|
| art | 279 | 0 | 4,897 | `dfdcea9e4b1d93b47c4b56eed5f8ff440af240c5e1f87735c9322eb73258a132` |
| ft10m | 3,273 | 0 | 18,792 | `574cea46e7da7fb1c37bf56929db7586a601af0ee8eb036095efa87d18fa09ed` |
| ft03ui | 199 | 0 | 3,497 | `29985aa289c929c2b6742a7232169cffd99e034d1d302e16d57ef4df92d678b0` |
| ft07ui | 19,684 | 0 | 127,876 | `01c0f5c09173da1e4a76c49e9c1fe955d0ccc77584edb521d1cf2776f367ddca` |
| h | 660 | 0 | 11,010 | `d3c8ae5c08cfa4e69df6f1d8c5cf4682fc495549f3ae53dac30d78006391751a` |
| s | 143 | 0 | 6,365 | `0e8a46be322ca3e387ad13603f64945f57e57fca34c46c9274120a1b6d5d1095` |
| t1b | 224 | 0 | 21,114 | `f97df309ad0f37e81bb9953633fd96a27433d60ddc4fd359e94dbf497d10ebc5` |
| k4f | 137 | 0 | 28,280 | `b8890c082d96958743cdebb6a7ba624da5ac8f1ecebd1bc1d6f64202cc425354` |
| artshot | 392 | 0 | 11,106 | `8377c09de11b5b1c52495146e7b87f92feb43881f01a45a177f4c1299ebeab60` |
| ft10mshot | 3,443 | 0 | 32,494 | `4a2b5e47f89558c0b617b947a29cfd2f4a6970e92d42a7789d2a2e0d0e8c0fa3` |
| **总计** | **28,434** | **0** | — | 10份结果分别固定 |

各 job 的原始 argv/test SHA/exit/result 都由 E 的179项封存覆盖；报告附录另列测试SHA便于直接核对。不能据这些记录声称已重现当时每一个操作系统行为；本次结论是最终这轮来源链满足复审要求，不是恢复已被覆盖的更早尝试。

## 4. F3：179 项封存——通过，文档哈希标注需纠正

本次独立实现 seal.py 的**只读重算**：按相同排除规则遍历，计算每个文件SHA，再在内存按相同 JSON 排序／缩进／换行序列化。没有运行会写文件的 seal.py。

- manifest列出179项；缺失0、额外0、错SHA0；重建 `SHA256SUMS.json` 的字节与实际文件完全一致。
- 按 manifest SHA构造 SEAL 内容，内存重建 `SEAL.json` 的字节也完全一致。
- `final-integrity.json` 被纳入179项，其 SHA 为 `bd4e744cba162da3340986f2c676d2cd5136b903da66fd71ee2917a08553b47f`；final没有嵌入本轮manifest／SEAL哈希，没有循环依赖。
- 读 run.py 可确认先写 manifest/final、commands，再调用seal，后面没有再次写final；seal.py只写SHA256SUMS/SEAL、不写final。当前封存与这一路径一致，不沿用旧run“先哈希再改final”的缺陷。
- source/inputs/home/scratch/cache不在179项中，排除公开；source另由final中的聚合SHA和本次Git对象复核绑定。**179不是整个run目录的文件数。**

正确身份：`SHA256SUMS.json` SHA＝`c88c6db1bad27598b61f9821c1e9720378afc50fd4aef6ca823f4e506bef6022`；`SEAL.json`自身SHA＝`0ba6b2d07c2f0b08ad08b9cc8eb4dedc89459aa3721764b4831c57dbdcc81f69`。作者报告／交接把前者写成SEAL自身SHA，是P3文档错误，不是179项证据损坏。

可复现不等于防覆盖：prepare.sh 会删除 runtime/source；run.py 会重用job目录，seal.py会重写manifest/SEAL，且run.py没有将seal子进程退出码纳入最终return。本次当前封存已独立证实有效，但**不应在已交付目录重跑这些脚本**；下一次另建run并保留失败尝试。这里不通过重跑去覆盖本次证据。

## 5. F4=A：本次实际视觉签认

### 5.1 看图方法与范围

主审使用可接受图像输入的本地查看工具实际打开 **44个不同PNG文件**，非OCR／文件存在性推断：

- 新run artshot：**20/20全部**（14 art含两张dedicated-hot，6 plate）。
- 新run 12slot：**18/84抽核**，覆盖1280×720／1920×1080 ×100／125／150 ×day/night全部12组合，重点1280@150额外看entry、教程、locate、帮助、设置。其余66张仅做metadata／SHA核对，**未逐张目视**。
- 旧run：3张（1280@150 day-menu、night-draft、day-entry）。
- 产品F01、F02夜整图：2张。
- 原素材22类B全量联系表：1张，逐行看day/night的32px列，兼看48/64列作形状参考。这是素材联系表，不冒充Godot全22项滚动后的运行截图。

逐文件路径和SHA见附录；不把同一文件重复打开计第二张。1920 PNG以图像视图查看，不是物理1920显示器／系统DPI测试。

### 5.2 已可签认的具体场景

| 目标 | 实际观察与限定签认 |
|---|---|
| 旧／新1280@150 day-menu | 新菜单约433宽，旧375宽；旧U1尾部“1格”被右边截掉，新图完整显示。G1/C1/R1/N1/N2当前可见行的图标、中文、价格、格数可读。地图变窄但仍有可见区域，未见右侧面板越出窗口。**仅常态可见行**，不是BUILD选中态全通过。 |
| 右侧选择面板 | 额外打开新day-entry与night-entry：可见“#1 G1风力发电机”，固定底部“按住350ms并拖动6px移动；或／按M用方向键移动”两行完整在面板内，不再被教程卡压住。详情区仍有正常滚动裁切，不能据半行出现在滚动口边缘判面板越界。旧day-entry实际显示“未选中”，因此不能当作相同选择状态的严格像素before/after。 |
| 底部StatusBar | 新1280@150图右端通知历史入口与窗口边有余量；教程／帮助／设置入口留在底栏内。按钮的“…”是已有文案／显示形式，不按末尾省略号误判新越界。M3实际能抓去边距变异，支持当前截图。 |
| 旧／新1280@150 night-draft | 新草稿菜单可见G4/G5/G6/C2的末尾格数恢复，原名／价格仍在；右侧购买／退款／余额／不能应用／操作说明可见部分留在弹窗右边界内，关闭按钮、底部DraftNotice在窗口内。下方更多内容通过右侧滚动区容纳，当前图没有证明滚到底后的全部状态。 |
| 教程底行 | 新1280@150 tutorial/locate：定位F01–F06、TUT-01…08、跳过全部／关闭在面板内；已看底部按钮无越界。草稿图背后被压暗的“TUT…”属于底层主界面StatusBar，不是草稿自己的教程控件；不混为同一项。 |
| F01/F02夜整图 | 两图保留可辨的地形／道路／树／建筑轮廓；暖黄窗灯分布在部分房屋／帐篷，未见整幅发黑或全屋同亮。F01在新运行图中与建筑／徽标整体配合可辨；F02仅签静态源图，**未签玩家可进入F02**。 |
| 22类32px菜单符号 | 联系表G1–G6、C1–C3、S1–S3、U1–U3、R1–R3、N1–N4全部看过昼夜32px列：风／太阳／火、散热／电池、住宅／商店／工厂、实验／研究、上下箭头／网络拓扑等主要轮廓可辨，同组有稳定配色；N1/N3与同系列级别仍须依赖文字，不能代替首次玩家识别测试。运行100%截图里可见的32px图标未见破图。未把联系表证明扩大为运行时全部22项所有状态的视觉签字。 |
| artshot/plate | 20张全看：昼夜区分、建筑轮廓、热风险徽标／底板清楚；1280@150地图窄导致热簇总览不能覆盖三设备，另两张dedicated-hot确实拍到G1，不能仍称单张overview全覆盖。未见新增黑屏、缺纹理或徽标消失。 |
| 12slot抽核 | 已看18张，覆盖12组合；中文无观察到的豆腐字；设置“仅本次会话”、帮助H14、教程底按钮可读。100%历史长行裁切仍存在，见§8；这不是本次声称修完的范围。 |

### 5.3 未签认部分

1. **BUILD选中菜单最长行**：未见带“▶ ”的U1/U2/U3图或对应字形断言，见P2-01。选择设备G1的entry图不是选择建造类别，不能相互替代。
2. **区域页主题缩略图**：新104张的场景标签只有art/plate及settings/menu/entry/tutorial/locate/help/draft；没有region／thumbnail画面。`ft10_art_runner.gd:493`起及art结果确实覆盖6缩略图的day/night路径、原节点reload和world不变，但没有产品页面截图供亲自看图。原整图或素材thumb预览不替代产品缩略图，见P2-02。
3. 草稿透明背景仍透出后方选择面板文字，旧图也存在；此次未见由新菜单宽度造成的右侧越界，但整体叠字可读性并未被“全部UI视觉通过”解决。记录为既有体验限制，不据此额外要求本片整体换肤。

## 6. P1／P2／P3与退出条件

### P1

本次固定切片未确认P1。冻结路径相对30b63068到ffc091f8仍0diff：五JSON、project.godot、model/session/save、ft07_store_runner、旧建筑／菜单／B04与F01/F02昼图。a67到ffc无素材文件修改；没有发现本轮改经济、schema、save store或设置持久化。此结论不覆盖全产品所有风险。

### P2-01：宽度测量漏掉BUILD选中前缀，F4=A不能全面收口

- **已验证的缺口**：`P/src/formal/ui/build_menu.gd:50`重拼无前缀文本用于测量；`:132–133`实际在BUILD选中类别前加“▶ ”。`:93`仍clip_text=true。`refresh()`末尾虽重测，但仍用同一无前缀字符串，不能自动补足这一状态。
- **量化支持**：M2的150%草稿审计记录U1/U2/U3字形宽330/343/357px，旧按钮367px、净可用307px；新matrix同档按钮425px，同样扣除48图标＋12样式／间距后净宽365，最长U3仅余8px。前缀未计已确定；“加前缀后会裁”是强推断，**本次未运行引擎测该前缀精确宽度，不写成已目击裁切**。
- **所需最小返修／补证**：按真实最坏行（含▶及空格）测宽或等价预留，保持文字／tooltip／FOCUS_NONE／价格不变；主菜单与草稿都通过实际选择最长U3（兼U1/U2）的125/150字形和容器断言，补1280@150 day/night选中态截图。新宽度若改变地图／侧栏，补受影响边界回归；不要借机修100%全历史或改经济。

### P2-02：主题缩略图视觉证据缺失

- **已验证**：新run所有104个PNG路径／场景已枚举，无区域页缩略图截图；源码和art结果中的映射断言成立，但不能证明缩略图实际绘制、裁切和主题观感。
- **退出条件**：在新的增量证据目录补区域页day/night对照、同一节点切换前后，包含F01/F02（即使卡片锁定，也不要为截图改变玩家启用规则）及F03–F06 fallback；说明主题、尺度、存档、节点和截图SHA，再由非作者亲自目视。未补前本项视觉待验，不把F02整图签认冒充缩略图／玩家路径签认。

### P3（记录／表述修正，不冒充新的经济缺陷）

1. **draft边界断言没有在可见时执行。** `ft10_12slot_runner.gd:405–407`有dmenu/side检查，但bounds_audit只在entry:449、tutorial:535调用；实际draft:630打开后只有text_audit:634和shot:637。因此作者报告§5“dmenu/side在dialog内”的机械全绿表述过强。本次可签所看截图边界；建议补调用并记录执行分支，或明确只由视觉覆盖，不能继续称该断言已跑过。
2. **M2 40项失败不是40处独立裁切。** text_audit:372–379跨root共用bad；菜单错误继续记到selection/status/tutorial-card标签。M2确被杀，归因应写“40条失败记录，含累计重复”。不要把这些失败当作selection/status真的被该变异裁切。
3. **文档固定身份错写。** 修复报告§3和E/README仍写source manifest `adfe36...`，实际clean run为`2d77199b...`；修复报告§4／交接把SHA256SUMS的`c88c6d...`写成SEAL自身SHA，正确值见§4。`“U1/U2/U3不再clip_text”`应改为“已测常态无裁切”，因为属性仍true。修正文档应另建更正／新版本，不改已封存179项内容或原失败记录。
4. **ERROR披露范围不完整。** clean十job的0/0成立；新M1–M3每份stderr仍有48条旧GDExtension加载ERROR、0 SCRIPT ERROR，作者只专门解释旧run，没有明确分类新负控的48条。负控由目标断言杀死而不是脚本异常，故不否定M1/M2/M3；仍应在更正记录说明负控环境与clean环境差别。
5. **失败尝试覆盖为不可恢复的过程缺口。** 作者已诚实承认，不能补造日志。报告表格“无中断”须限定为最终交付未因额度中断，不应读成没有18:49/18:56中止。下一轮目录拒绝复用，且seal返回码应参与最终状态；不因本轮179项有效就声称脚本已提供不可变封存保障。

## 7. 披露、负控与旧证据保全

- 作者报告§6.1、交接“证据缺口”、E/README均明确：同名fix目录的dirty/limited尝试被clean rerun覆盖；18:49/18:56两个扩展加载中止尝试的jobs/logs已删除，未另存。**本次验证的是披露确实存在**；原日志不存在，不能独立重建其“唯一原因”或中止全过程。最终clean证据不能追溯补回这些损失。
- clean run的十job全部无ERROR；O旧run每份42 ERROR/0 SCRIPT ERROR是历史口径；新M的三份则各48 ERROR/0 SCRIPT ERROR，三份stderr SHA相同。路径涉及FT08 r2–r9的16个pre/post.gdextension配置，每配置3类加载错误；没有将其误判为美术代码SCRIPT ERROR。
- 新负控M1/M2/M3原始result、stdout、diff与mutations.json计数一致：20同步失败／40文字审计失败／24边界失败，三项成立；失败计数不等于不同产品缺陷数。没有把负控exit0当作成功产品job。
- `git diff a67eb898..ffc091f8 -- O OM`及两份旧报告／旧交接为空；O的163项manifest本次重算全部匹配。研究源旧三封存 **71/71、137/137、191/191** 逐项复算一致。新证据与旧run分开，**不把被覆盖的dirty fix目录称为“保留的旧证据”**。

## 8. 限定边界继续保留

- 100%历史长行裁切保留。本次亲见1280@100的U1／G5等长菜单尾部及1920@100草稿的长行仍裁；源码对s≤1返回250。按原PM允许的范围不因这些旧问题要求本片全修，但禁止写100/125/150全部不裁。
- F03–F06本片未接N2，使用v004主题fallback；不算新夜整图已接。F02资源路径有机械与静态图支持，玩家启用路径未由本片验收。
- 1920图片尺寸不是物理1920窗口签认；系统DPI、Windows、其他字体／硬件、性能／24h、首次玩家、无障碍、设置持久化、发行权利均未获得本次新验收。
- 18/84矩阵目视是有明确范围的抽核；66张未目视、所有未截图交互／状态不隐去。无需在此只读复审中补跑Godot。
- 已签素材外观和当前截图不等于用户审美签字；不关闭FT-10/M2，不宣布整体Ready，不替代统筹终验、用户当前SHA批准或合并流程。

## 9. 支持性双轴审查（分开保留，不作为主审看图替代）

本次按 [code-review技能](/Users/guoyong/.agents/skills/code-review/SKILL.md)要求使用两个只读子审；本地task与用户明确的diff/spec直接提供事实源，不发起外部Issue查询或改变tracker。以下按最终回复轻度整理，主审已回读相关源码；最初“104张均无选择面板”的子审推断被主审实际entry图纠正，**不采纳已撤回结论**。

### Standards

`/root/ft10_standards`：读规则、完整产品／测试diff、修复报告／交接及运行／封存脚本。规范表述问题2项：报告把draft dmenu/side条件检查写为已执行，而调用时draft尚未打开；“U1/U2/U3不再clip_text”与仍true的属性不符。依据锁定规范§23未验项须明确。

判断性风险3项：宽度测量与真实文本重复实现遗漏▶（可能Duplicated Code）；M2跨root bad累计导致重复归因；run.py可覆盖既有result且不检查seal返回码。保护区和旧证据无diff；未见自验／越权。最重要的Standards问题是机械覆盖表述过强。

### Spec

`/root/ft10_spec`订正版：F1共享状态、同步metadata和M1成立；选择面板entry已有实际图，撤回无图推断。P2待补为BUILD前缀测量与选中最长行证据；两项P3为draft bounds调用覆盖和M2重复计数。dirty覆盖／中止日志／历史边界已披露。最重要的Spec缺口是F4选中态不能由常态断言代替。子审未看图、未跑Godot、未改文件。

## 10. 下一步（不在本次只读任务执行）

建议仅返两项P2：①最长BUILD选中行的测量／截图与受影响边界；②主题缩略图day/night真实画面。同步用新的更正记录澄清P3身份／覆盖／ERROR口径。全部新增到新run或补证目录，保留当前clean和负控封存；不要求重画已签素材，不自动重跑无关全量。修复变动影响的测试必须按新固定HEAD重跑，旧28434不得直接搬为新版本结果。

随后Codex定点复验，OpenCode统筹终验。当前状态为 **needs-fix**；F1–F3已通过及本次有限视觉签认可以保留，不必再退回“无法看图”的blocked。

## 附录A：关键证据 SHA256

下列均为本次主审从实际字节独立计算，不能用SHA本身替代内容验证。

| 路径 | SHA256 |
|---|---|
| `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix/final-integrity.json` | `bd4e744cba162da3340986f2c676d2cd5136b903da66fd71ee2917a08553b47f` |
| `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix/SEAL.json` | `0ba6b2d07c2f0b08ad08b9cc8eb4dedc89459aa3721764b4831c57dbdcc81f69` |
| `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix/SHA256SUMS.json` | `c88c6db1bad27598b61f9821c1e9720378afc50fd4aef6ca823f4e506bef6022` |
| `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix/run.py` | `8946e869f20c1010533db16d63c084b3cebe5569feafaaafcf8d903ffc95d453` |
| `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix/seal.py` | `a044ba7f4ae833cab5f765e8b7d27a64147f5ce4f959ca14b1719273182470e2` |
| `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix/prepare.sh` | `55a6194de70f5cf12e85b1304f7579c46337f380caf8aae9d776845716442389` |
| `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix-mutations/mutations.json` | `639d7d07a496b1aa3c76e5465da8d46c7b698687433b886db59d17ba73c77266` |
| `P/docs/verification/FT10-art-v2-integration-fix.md` | `529a3d9d663057aa67520ca4599fc2556d2d139be5133839a0d06329bb3cc72f` |
| `P/docs/handoff/handoff-ft10-art-v2-integration-fix-20261026.md` | `2a983a059b659b5634f35cc9a2e0dbc224ca46363ed7c0a21bf8f1051a680a33` |
| `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix/jobs/artshot/shots.json` | `233fd1f0fdd35f7094154aabd1524d9ac8160ba6daa4d72e965cf7038d35954a` |
| `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix/jobs/ft10mshot/shots.json` | `0bce29ecb7d1ac084e681a0487be6a9ce1d93c3303dfe7940136828bdbcdf5ec` |
| `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix/jobs/ft10mshot/matrix.json` | `1197b6ae029cd63ad9960c361bcad324f73bbcb4294904ea30c0c147c6ff42ea` |
| `P/docs/verification/evidence/ft10/run-20261026T0729Z-artv2/SHA256SUMS.json` | `7589dda132c305b24f5c6e1789e92c63c5e9c4e902fc3f4f2d5ec998710c447c` |
| `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix-mutations/M1-result.json` | `33a102048ee440d44e37b62bb2e5cfe7437e044507c72a9fc31824b353f21f2e` |
| `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix-mutations/M2-result.json` | `273df79ec9c2bf310b327dabc0b7b4bcec40e2e76b0fef18c89a26318a3ae252` |
| `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix-mutations/M3-result.json` | `f2f1e8b30bf0793f25e8079a484a8d26ff488fb4a76f987d6352c2f8bc7eed85` |
| `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix-mutations/M1-scalar-capture.diff` | `ba03027b088aebabf571e20b6a9fc68052668b6e39bc33ce24e4740b40f8855e` |
| `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix-mutations/M2-menu-250.diff` | `04f693c4da0640ca8dfc8f734060f01b7a66b070476688bee28e41473c86eeec` |
| `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix-mutations/M3-status-margin.diff` | `e581cd03e210e8886aba5fd55eea8e48a9d5797e9516451776657dce9954ccb6` |
| `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix-mutations/M1.stderr.txt` | `462967848d7063a70fc6c8952495fb2081dd20391d84e2f0c44182d95ee248d2` |
| `P/src/formal/ui/build_menu.gd` | `d5989a85d577b87930fe012f4b2170ca266a15abf5c16fb1f3179832aa554f3e` |
| `P/src/formal/ui/selection_panel.gd` | `c3e1b4b856d7146cf91028ffb9ed8526c7db49be87ea2b73d93880575f399460` |
| `P/tests/formal/ft10_12slot_runner.gd` | `4b810b961a012dacb61da1855c92e44bb3191b8364b807891b34b9605259c3b7` |
| `P/tests/formal/ft06_k4f_runner.gd` | `4ce3d25fe778be47af24288544ca880bc198f4171a6a7f207297b9c4927d6887` |

### 各job的test SHA（argv／exit／source已交叉核）

| job | 测试脚本 | SHA256 |
|---|---|---|
| art | `tests/formal/ft10_art_runner.gd` | `32ebd7cbc1157c5dff85ce858ae73e27592a1e1128df39185a406eba3e5caf6e` |
| ft10m | `tests/formal/ft10_12slot_runner.gd` | `4b810b961a012dacb61da1855c92e44bb3191b8364b807891b34b9605259c3b7` |
| ft03ui | `tests/formal/ft03_ui_runner.gd` | `a87c2c8a4ed94652640b934d7569635ff1ef085133cd6a2989bfac0202ef179a` |
| ft07ui | `tests/formal/ft07_ui_runner.gd` | `cd9277196db32e4342ccfc0aba7826f7e323af9e46aa76f1e1a798d78cb83766` |
| h | `tests/formal/ft10_h_runner.gd` | `7af5d38e8ebd4736297bf2b97cf468a450bde658e1704b02150771ce014eb039` |
| s | `tests/formal/ft10_s_runner.gd` | `7523241e498fbddb8b6b632ff209941055ac2edfa89281628b8eaf3978b45512` |
| t1b | `tests/formal/ft10_t1b_runner.gd` | `091f9a11f5c7f01be42735272188b8674801943a837b336e94e7456c11704e30` |
| k4f | `tests/formal/ft06_k4f_runner.gd` | `4ce3d25fe778be47af24288544ca880bc198f4171a6a7f207297b9c4927d6887` |
| artshot | `tests/formal/ft10_art_runner.gd` | `32ebd7cbc1157c5dff85ce858ae73e27592a1e1128df39185a406eba3e5caf6e` |
| ft10mshot | `tests/formal/ft10_12slot_runner.gd` | `4b810b961a012dacb61da1855c92e44bb3191b8364b807891b34b9605259c3b7` |

## 附录B：实际打开的44张图，逐件路径／SHA

这里列的是实际目视文件，不是所有104张自动截图的清单。E、O、P、R按§1展开。art与matrix数量由本次打开记录去重计算；未列文件不声称目视。

| # | 实际目视路径 | SHA256 |
|---:|---|---|
| 1 | `O/screens/ft10mshot/shots/1280x720-150-day-menu.png` | `33d6db087933d10a27ecfe1c60a8ac96df8ebe88279b22dae0883b8540d900a1` |
| 2 | `E/jobs/ft10mshot/screens/1280x720-150-day-menu.png` | `f1ae5a2ab917b1554879d8cd446275fa500b97d4d38494e0da97858183525174` |
| 3 | `O/screens/ft10mshot/shots/1280x720-150-night-draft.png` | `663ecb4e70939eea8845b655af3be264099cb2fc5652c88b9c16869f9f895f73` |
| 4 | `E/jobs/ft10mshot/screens/1280x720-150-night-draft.png` | `df5ff8ba311ab81fe02c852b46cee580fb1b7fddaab85acb2acdbff752d60c9f` |
| 5 | `P/assets/formal/fields/F01-v006/F01-whole-night.png` | `1a45786655cb82cad595dc564c9a7e9e5cab30aa95934698f92e73c8458e9900` |
| 6 | `P/assets/formal/fields/F02-v009/F02-whole-night.png` | `bfa5e27c67ad21582e3df5eba3f6d28fe0dcffdef6ee3bca49ca282985137564` |
| 7 | `E/jobs/artshot/screens/plate-1280x720-100-day.png` | `7a40ca657800cf50f3b303d5ac5e3981eb78d1a3a61d6463aa67743a1cc550ed` |
| 8 | `E/jobs/artshot/screens/plate-1280x720-100-night.png` | `83164fe99ef009a13da207722b56baf1c3763500ae642f3eebff4d7bb0d4b4fd` |
| 9 | `R/research/art-delivery-20261022-menu-all/previews/menu-B-all-contact-sheet.png` | `0cf02c645a90743b3ab4ebfd1494dba1ab7f865294d018a02576e5fea172a510` |
| 10 | `E/jobs/ft10mshot/screens/1280x720-150-day-entry.png` | `5ceabae9ab4e274d8c949da65e28e7c0700ea8a341c6b57c9b48143bb1ca060f` |
| 11 | `E/jobs/ft10mshot/screens/1280x720-150-day-tutorial.png` | `c00db21e5a71cc73f04a87ac9046327b7677d6e066263dcf6e24efcc3d25169b` |
| 12 | `E/jobs/ft10mshot/screens/1280x720-150-night-locate.png` | `c44ac83b9b53b602e48be6f0d1b5e333eb59eb79ce9790a009794dff4e656607` |
| 13 | `O/screens/ft10mshot/shots/1280x720-150-day-entry.png` | `33d6db087933d10a27ecfe1c60a8ac96df8ebe88279b22dae0883b8540d900a1` |
| 14 | `E/jobs/ft10mshot/screens/1280x720-150-night-entry.png` | `3c4495774c78c50a8e0b06f84b7d5598900877d8976f5e6e73c2502ca486131e` |
| 15 | `E/jobs/ft10mshot/screens/1280x720-150-night-help.png` | `876707772cc1a51b3092d477a5878c640bb9e2e0c1aa71a1844492b920f09863` |
| 16 | `E/jobs/ft10mshot/screens/1280x720-150-day-settings.png` | `c3adca193d47df1c7483b3b6665e0223d0066135b1f7feb78877409489f5ec32` |
| 17 | `E/jobs/ft10mshot/screens/1280x720-125-day-draft.png` | `ebcbaabdce497dda3ad727c96bc5b5f7570803b7c2390357cf60c82806394b69` |
| 18 | `E/jobs/ft10mshot/screens/1280x720-125-night-menu.png` | `2b1486b4afa8e51aec5ac264bad95a720d62cae65c5541ce84e94851fa10bc3d` |
| 19 | `E/jobs/artshot/screens/art-1280x720-150-wA-day.png` | `65f6da39103f68de7ba193f071fa9491f71ecdc6cc98f1f468a7aef5237fd584` |
| 20 | `E/jobs/artshot/screens/art-1280x720-150-wA-night.png` | `94c4b346923e94b4dd3e273e9d4b2346f1d4f79ce996ec4b897510ad8bc4bb35` |
| 21 | `E/jobs/artshot/screens/art-1280x720-150-wA-night-hot-G1-11.png` | `50fbb6b3330e3b09e48cf55f24889ed4c13a66baad7f333a659263d0c521505c` |
| 22 | `E/jobs/artshot/screens/art-1280x720-150-wB-night.png` | `07b4491148ba91aa1bef5a60b7154bae0b9051de83960b3077d82ea5065e25ef` |
| 23 | `E/jobs/ft10mshot/screens/1920x1080-100-day-menu.png` | `fa7ddc40d7a2b2765ec3e5227a5ec6739c294c709ec706ea489e91565f64afdd` |
| 24 | `E/jobs/ft10mshot/screens/1920x1080-100-night-draft.png` | `e9e436e5dadd10abade010e143b7e424f21d388852eba8d96d970ec2b6c2e3bc` |
| 25 | `E/jobs/ft10mshot/screens/1280x720-100-day-menu.png` | `a706138d15df2efec886688d6cbe1e07a0127c817c3d62d342dfe61755d0cc78` |
| 26 | `E/jobs/ft10mshot/screens/1280x720-100-night-draft.png` | `f6d543bd1e7f08b7cc76dee2507c3283504dcbb6f36ccf9fb526250ec8608dde` |
| 27 | `E/jobs/ft10mshot/screens/1920x1080-125-day-settings.png` | `b6bd41ed6cf996f339c0369d3aacc8a4ff008b91954400998e3fb0aaf68f86fc` |
| 28 | `E/jobs/ft10mshot/screens/1920x1080-125-night-help.png` | `b28f6a2703bc8fccd722e225a74c38a53dd1757f7f67c93779594e010e1e926b` |
| 29 | `E/jobs/ft10mshot/screens/1920x1080-150-day-menu.png` | `31359c1426267e0212b6af8108e5d246e514da73830c0cc59cf220eb616cad98` |
| 30 | `E/jobs/ft10mshot/screens/1920x1080-150-night-draft.png` | `41dc5086326971af2b3e930112dab88f78b28d696fbffa78e3d9cc8c45488e24` |
| 31 | `E/jobs/artshot/screens/art-1280x720-100-wA-day.png` | `a02f115a9cc702d1f2c7f6778fa6f53a2c8f3e2298bb28ec2f860e67ad3769cd` |
| 32 | `E/jobs/artshot/screens/art-1280x720-100-wA-night.png` | `f18488716e56f3897fefe10e6644bbfc2a19978c26961bc567bff760e8ac6896` |
| 33 | `E/jobs/artshot/screens/art-1280x720-100-wB-day.png` | `0a511d2f31fcd4c976d7631f120a9b1e0d0a125b9d8270031b8dd9048e2d864f` |
| 34 | `E/jobs/artshot/screens/art-1280x720-100-wB-night.png` | `4133d1d498ae3982b0ff9835eecd71c370d012f8f2f943a4e2e1358be9ff0836` |
| 35 | `E/jobs/artshot/screens/art-1280x720-150-wA-day-hot-G1-11.png` | `eeceacee48fbec2061d2191abf12332d16eefa2029b06cfb17bedb7f20f213ab` |
| 36 | `E/jobs/artshot/screens/art-1280x720-150-wB-day.png` | `dc8b3fefddd8a909aae51979cb73ce56d79a5681c257576521ca78d006afca49` |
| 37 | `E/jobs/artshot/screens/art-1920x1080-150-wA-day.png` | `452b44dbe2f55246ea48958f988c035c92cff25a5e6cc98f1cd367fcc528094a` |
| 38 | `E/jobs/artshot/screens/art-1920x1080-150-wA-night.png` | `41b2b8473e3d41527c0024804137011ca293d2235554e908a111e058b328eaff` |
| 39 | `E/jobs/artshot/screens/art-1920x1080-150-wB-day.png` | `e21117c0b767b6e68e4d3c054e5abf80707c6f840593e9b061ccc0b654d55830` |
| 40 | `E/jobs/artshot/screens/art-1920x1080-150-wB-night.png` | `afbcbd63b3ec014784431793db8ebe3b3c2f048044500ad250bc0cb0468d4c44` |
| 41 | `E/jobs/artshot/screens/plate-1280x720-150-day.png` | `53bd42330e0b88d12e587a3c67c52fec21897cb2c3abb6a752f8e9ed1949a4dc` |
| 42 | `E/jobs/artshot/screens/plate-1280x720-150-night.png` | `d066c56fcee07e01ed0d46617b7a901d012977e23b6928c3c4c839ef4908cc0c` |
| 43 | `E/jobs/artshot/screens/plate-1920x1080-150-day.png` | `b2a4a161797a4e9b42e3ba6459ce97efdd9ac0d2d5ed782dd4fb6084341a65c4` |
| 44 | `E/jobs/artshot/screens/plate-1920x1080-150-night.png` | `72cef415407d803f1d2aad89cdbcc49678905c96d59bafa9371e13e28b5cdeca` |

### 12slot实际目视分布

| 组合 | 已打开场景 |
|---|---|
| 1280×720，100，day | menu |
| 1280×720，100，night | draft |
| 1280×720，125，day | draft |
| 1280×720，125，night | menu |
| 1280×720，150，day | menu、entry、tutorial、settings |
| 1280×720，150，night | draft、entry、locate、help |
| 1920×1080，100，day | menu |
| 1920×1080，100，night | draft |
| 1920×1080，125，day | settings |
| 1920×1080，125，night | help |
| 1920×1080，150，day | menu |
| 1920×1080，150，night | draft |

本报告未写入产品／证据／任务，未启动Godot；无commit／PR／push／merge。双轴记录分别保留：Standards为2项验证表述＋3项判断风险，最重为draft覆盖表述；Spec为1项选中态P2＋2项P3，最重为BUILD前缀缺证。主审额外发现缩略图视觉输入缺口及文档SHA／新负控ERROR口径，均已单列。
