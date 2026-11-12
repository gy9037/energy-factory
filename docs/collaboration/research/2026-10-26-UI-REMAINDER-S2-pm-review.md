# UI-REMAINDER S2 非作者 PM 首验

日期：2026-10-26。审查者：Codex PM；未参与本片实现。依据 code-review 技能分别核 Spec / Standards，主审亲读源码、重算封存并亲自看图。**本轮只新增本报告，未运行 Godot、未改产品/任务/素材/既有证据，无本审查者 commit/PR/merge。**

**结论：needs-fix。** 保存状态与资源符号部分已有可接受的限定证据；S2整体首验未通过，原因是信息页新增状态语义的验证不足，且至少两张核心截图明确拍在数据刷新前。不是已经证明研究/设备/事件业务代码错误，也不是要求整批重做。P1=0；P2=1（两部分补证要求）；P3=2。暂不据此推进S3/S4或宣布46件全部接入。

## 固定输入与身份

- R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle
- P = R/product/energy-factory-art-p2-r2
- N = P/docs/verification/evidence/ui-remainder/run-20261026T142335Z-s2
- E = P/docs/verification/evidence/ui-remainder/run-20261026T124045Z
- F = P/docs/verification/evidence/ui-remainder/run-20261026T131611Z-s1-fix
- HEAD **90e8fed0a27a30b4b7823ce9202658571ad59f44**，feature/ui-remainder-integration；固定审查差异为 `git diff 90e8fed0` 的6个tracked WIP，而非已提交S2。
- 6文件为formal_main.gd、information_shell.gd、ui_art.gd、ui_remainder_run.py、执行报告、交接。另有新增未跟踪 tests/formal/ft10_ui_s2_runner.gd、docs/formal-art/ui_s2_finalize.py及新证据；“6 WIP”不是全部新交付文件数。
- 输入任务卡、执行报告顶部S2段、交接、上轮S1结论与源码/原始证据已读取。任务总卡的S2–S4路线标题不替代本片事实；本片报告明确仅S2、S3/S4未开始。
- N/s2-final/source-manifest.json **1,973项**与运行副本及当前对应文件全匹配。suite-02也1,973项与其runtime匹配；与最终仅新增S2 runner的9行非零恢复测试不同（增加18checks），三产品文件完全相同。不能以HEAD单独标识本次受测WIP。

## Spec

### 1. 七个资源符号消费者——源码与已看画面成立，长文本边界未全验

|原消费者|接入符号|核对结果|
|---|---|---|
|top_coins|coins|保留金币原文与Label|
|top_land|land|保留场地/可建格原文|
|top_rp|rp|保留科研点原文|
|top_tech|tech|保留已研究列表|
|operating_time|clock|保留经营日/时间段原文|
|top_save|按SaveState选图|见下表|
|operating_feedback|energy|保留运营实绩原文|

P/src/formal/formal_main.gd:458–466新增显示调用；ui_art.gd:75–103仅在原Label下添加/复用UIResourceIcon，IGNORE、FOCUS_NONE，32*s图形、36*s文字槽，未替换Label、改名称/父路径或赋值原text。清空时隐藏并清texture，回收槽宽。字体未改。对象保留是本次源码差异确认，**476专项并未逐一记录七Label实例ID**，不把SaveState测试扩称七资源全边界测试。

亲看1280@150保存各态顶栏，七个消费者在相应画面可见，中文与图标对应，未见目标Label明显裁字或错图。技术列表/资源数字的极长值和长root_tag尚未覆盖，不能外推所有动态文本。性能未测（纹理缓存不等于每次StyleBox创建无成本）。

### 2. SaveState——强制契约通过限定复核

P/src/formal/formal_main.gd:948–980保留原文字逻辑，之后按同一次refresh读取的state/job赋图，不解析本地化字符串：

|状态条件|图标|动态文字|
|---|---|---|
|ready、job空、q=0|save成功勾|已保存、代次、root_tag|
|ready且job非空或q>0|clock|任务进度、排队说明/队列数；原已保存代次文字按既有逻辑保留|
|halted|error|保存故障、root_tag|
|readonly|lock|只读、root_tag|
|recovering（含有/无job）|clock|补算；total>0时done+running/total，任务描述|
|bankrupt|warning|已破产、存档不再推进、root_tag|
|其他|无图|原state文字|

新runner:30–50三尺度各10条件并返回ready成功，共60次记录，核精确text、texture、图标非交互、world与seq不变。:63–71另覆盖total10/done2、job有无及返回成功；total0也覆盖。476/0属真实显示分支记录，**使用测试侧状态/job/queue注入，不证明真实磁盘故障、只读或破产触发链全测**。

negative-save仅把halted的error改成save，headless **392checks/6 failures、exit1、无SCRIPT ERROR**：6失败是100/125/150三尺度各symbol与texture两条，**不是六种负控状态**。本次正确捕获错误成功勾。亲看150%全部10种保存画面：成功勾只出现在ready+空job+q0，故障/只读/处理中/破产/未知无旧成功勾残留；所拍root_tag、排队数、预测进度文字完整。非零补算2/10本次仅机械记录，未另有该状态截图。

### 3. 信息页实现静态合理，但首验证据不足——P2-01

新增调用按既有数据：四内部导航region/operations/research/devices及Back；六区域卡region；研究done→check、真实prereqs缺失→lock、其余→info，RP不足本身不映射科技锁；设备依据真实筛选ids为空用empty，否则devices；市场段operations；现金事件result.ok=false用error、空events用empty、其余info。相关位置为information_shell.gd:188–194、272–281、435、495–496。原价格/投影/disabled/保存分支未改。IS没有独立Title，未硬加一行；FM主HUD四页入口保持纯文字是有记录的高度回归修复。

**P2-01a：核心信息页截图早拍，已目视确认。**

- N/s2-final/jobs/s2/screens/page-150-region.png：状态行尚空、正常ready夹具仍显示“重试保存”，卡片只有初始名称/待统计，缺F01已启用及F02启用费/扩建条件，扩建按钮仍处初始外观。**“待统计”单独并不代表失败**；这里与空details、错误retry可见性一起证明未达到刷新状态。
- page-150-research.png：研究按钮只显示T1-00、T1-01等初始ID，没有刷新后的阶段/名称/费用及check/lock/info；不能用于签认研究图标。
- runner:58–61打开页面后仅wait3帧，information_shell.gd:233–245在_acc≥0.2才刷新，区域还需逐帧完成_region_left。show_page只invalidate；因此渲染frame_post_draw已同步，**不等于页面数据已稳定**。
- 42张新增图的synced/arrived均true、waited=0成立；上述两图仍为早拍。130 PNG存在/非空/封存成立，也不能替代稳定状态验收。其他未看的档位不自动判全部失败。

**P2-01b：新增信息页状态语义没有直接正反切换证据。**

476专项的信息页只做三尺度×四nav metadata共12条；没有研究done/prereq/RP不足分离、设备empty↔devices、现金事件error/empty/info切换及恢复清理的断言，也未核Back真实texture。旧pages/details/sale通过并不覆盖这些新增图标。已看operations图显示市场段，事件图标目标在当前滚动口之外；devices图只有8台非空状态，不能证明empty分支。

执行报告如实写“未验”，这一披露值得保留，但该部分属于本次S2交付范围，不能因披露而作为已验收通过。当前结论是**验证不足，未认定产品状态映射已出错**。

### 4. 可选页头——披露基本诚实，P3-02保留专项

formal_main.gd:479–485延后查找SP/TP/HP已有Title；ui_art.gd:106–113仅在当前height≥24*s时应用page-header，短Title记录deferred，不强增高。报告没有宣称三个Title全已显示；IS无独立Title、不额外增行符合边界。

主审补看suite-02的1280@150 night settings/help/tutorial：三张均可见页头背景/金色标记，标题可读，无明显断裂或裁字。**不可把三个消费者一律归成“未显示/deferred”。**当前未记录逐页height/threshold/status/override，applied及deferred分支仍未专门验证。deferred分支只写metadata、不清已有override；applied→短Title时是否残留背景是待验证风险，未运行复现，不直接判当前功能错误。建议补逐页状态记录和缩放往返；chevron等未接资源在下一用途表明确剩余，不声称46全接。

## Standards

本轴未发现本轮新增P1/P2流程硬违规；一项P3工具稳健性建议如下。

**来源与原始结果成立：**

|attempt|实际结果|结论边界|
|---|---|---|
|s2-01|458/0、exit0，但SCRIPT ERROR|final=false真实保留，不能计成功|
|s2-02|458/0，exit0，无SCRIPT ERROR|修正OperatingStep phase夹具后通过|
|suite-01|ft03ui199/1，map room=(443,289)，exit1|final=false保留|
|suite-02|12测试job 28,655/0|全exit0，无timeout/SCRIPT ERROR|
|s2-final|476/0|最终显示分支专项，exit0|
|negative-save|392/6，exit1|目标错误成功勾被杀|

suite-02逐job：art343、matrix3405、ft03ui199、ft07ui19534、help660、settings143、tutorial224、notify137、pages52、details56、sale319、matrix-shot3583，合计28,655。原有runner未删除断言/放宽阈值；suite-01高度失败通过移除重复主HUD导航图标解决，IS内部图标保留。五attempt source→runtime各1,973项一致，argv/test/source/engine SHA、result SHA、exit/final链相符。没有用0 failures掩盖s2-01脚本异常。

**保护与封存由主审独立重算：**

- N封存 **12,676/12,676**全匹配，SHA256SUMS = **aa091429c18d0a7682512fcdabf8a85bb0a35952b096d7bae4f20588d9f87ad8**。
- 保护普通文件 **1,631/1,631**，旧证据普通文件 **205,620/205,620**均与before相同，before/after字典一致；旧证据当前路径集合新增0/删除0。
- 另外逐项复核E旧4,244和F旧31,425封存全匹配，seal仍为e04c384e…b1c42与46bfec2d…3ea06；旧clean/P2/P2b/mutations及S1失败证据保留在旧证据保护范围。
- 五JSON/model/session/save/schema/既有资源/project.godot不在六WIP修改范围。源素材273项核验记录仍存在，素材源未在本轮写入。当前资源/旧证据保全范围限普通文件；symlink身份/目标未完整审计。
- 最终PNG清单130张＝suite-02 88＋s2-final42；逐项哈希在封存中。失败attempt不用于冒充成功图。
- editor_settings属于隔离Godot编辑器配置；产品设置NOFILE旧runner通过，不外推syscall级全磁盘不写入。

**P3-01：根汇总pass计算不足。**docs/formal-art/ui_s2_finalize.py:28–30仅组合failures、negative killed、guard，未纳入attempt自身pass/exit/script_errors。当前最终attempt全部真实通过，未造成当前假PASS；但s2-01已展示0failures也可能有脚本错误。下次改工具时应复用完整attempt门禁，不能只加计数。此为工具健壮性建议，不替代本轮P2证据缺口。

## 实际目视范围（17张）

1. s2-final 1280@150全部10张SaveState：ready无job/q0、halted、readonly、ready job/q0、ready无job/q2、ready job/q2、recovering无job、有job、bankrupt、blocked。限定保存槽与资源顶栏未见错图、错误成功勾、明显裁字。
2. s2-final 1280@150四信息页：导航/Back可见；region与research为上述不合格早拍证据；operations市场段可读，events未在所拍范围；devices只覆盖非空状态。
3. suite-02 1280@150 night设置/帮助/教程三张：标题可读，页头背景实际可见。未把这三张扩称页头所有分支/缩放往返通过。

未目视剩余113张，不将100/125、1920、day/night全矩阵机械结果称为全量人工视觉签认。没有人工点击操作；“不改产品、不跑Godot”边界保持。

## 定点补证要求与退出条件

优先补测试和证据，不预设改业务、不重审整批。若稳定图才暴露新布局问题，再限定修改对应显示布局。

1. 信息页截图先等有界稳定门：至少覆盖0.2秒刷新，_dirty=false；区域再等_region_left==0。复用ft10_art_runner.gd:1121–1127已有0.25秒＋区域队列门思路，保存page/state/node ID/同world/图标/文字/disabled快照，失败要真实退出，不绕过。刷新ready下retry必须不可见；区域F01详情与F02启用/扩建条件正确。
2. 增加直接状态矩阵：研究已完成check、前置缺失lock、前置已满但RP不足info、满足条件info；设备同一页empty→nonempty→empty（实际筛选）；现金事件错误→空→有记录及反向，检查真实texture、metadata、原生text/disabled/world/save不变。导航四项及Back同时核texture/尺寸/原交互。
3. 1280@150稳定图至少覆盖上述关键状态；区域/研究不能再交裸初始控件。运营事件区需滚到目标处，设备要实际空态。SaveState成功→非成功→成功和当前负控保留；无需重新证明所有真实磁盘故障。
4. 页头补逐页height/24*s/status/override与100→125→150→100记录；短Title保持deferred可接受，不能把残留旧背景伪称当前应用成功。若决定继续延后，明确消费者状态与原因。
5. 新建补证run根，保留N及全部失败/negative/seal，不覆盖重封。仅test/evidence变化可先重跑S2专项及触及的pages/details/sale；若改ui_art/信息页/布局，补受影响12槽和旧runner。补证完成再交非作者复验、随后统筹终验。

本报告不批准产品改动、不运行复跑、不关闭S2。S2不是46全接，S3教程步骤/已读/通知等未开展；S4整体验证、Windows、物理DPI、性能、无障碍、长动态文本边界继续未验。

## 证据 SHA-256

路径简称按上文R/P/N/E/F定义；以下是实际读取文件哈希。

|文件|SHA-256|
|---|---|
|R/tasks/UI-REMAINDER-INTEGRATION-dispatch.md|96b1dfcef73c31b460f7ac265bdbfd2210e7e0ccfe4ba9bb5d30600397e9a2e0|
|P/docs/verification/FT10-UI-REMAINDER-integration.md|05fecc7169c2f6b16433ba5cf59f28e6dd5c4aeda02b469d31b7441faa24ac67|
|P/docs/handoff/handoff-ui-remainder-integration-20261026.md|180b984e86ad08182382a8b08bef33e9e1d958debc53367fe832af91503f005d|
|P/src/formal/formal_main.gd|6c04b5f5763ad93595f86413e48db365c64e8f5ef06a5863482b5927e3e856cb|
|P/src/formal/ui/information_shell.gd|026602064d0b54035dafa4e9e584e53ffb35997fa0541e515afcb8e67bfb3af2|
|P/src/formal/ui/ui_art.gd|de45fa147086d2f14994904d34d5db21c6361e31c482932865d6468e16ac41e3|
|P/tests/formal/ft10_ui_s2_runner.gd|8abaa16cce8131c7ff7dc8c4217e18985c34c5ee87c568f56e9cba79123e2774|
|P/docs/formal-art/ui_remainder_run.py|5b54468a46a4d35aeda0ddcd946499a02dae8ac93520cbdf5cbf1ceeb6c1b718|
|P/docs/formal-art/ui_s2_finalize.py|d265bd4255bd55ee02fdec43282080290b4f6bde8a9ed7d4e3782d5bd5ee195c|
|N/SHA256SUMS|aa091429c18d0a7682512fcdabf8a85bb0a35952b096d7bae4f20588d9f87ad8|
|N/final-integrity.json|e7d4e8f1653f5689fd8c2edc9423f1e46529eee8f881f256daaa57a1505fc556|
|N/guard-result.json|2306a75dac0431e5f6e974c867d6dd995187018f855fd004cb653eeefb5d1b8b|
|N/protected-before.json|705bccae8adacbac9fe7fb98ecee65ea72f7de059c2ec369a1f138b3e7c95f05|
|N/protected-after.json|705bccae8adacbac9fe7fb98ecee65ea72f7de059c2ec369a1f138b3e7c95f05|
|N/old-evidence-before.json|17eaebfef1e40d29db1e394e832e78ec4b46b9748ddb387599e9f9b6e977217e|
|N/old-evidence-after.json|17eaebfef1e40d29db1e394e832e78ec4b46b9748ddb387599e9f9b6e977217e|
|N/suite-02/source-manifest.json|dace96ed2a428ba8c63bc87e346bcf33437ec8ac74f184affa738c6bffe52462|
|N/suite-02/final-integrity.json|2809cec76579902f4a14d5f1ccc3bbcd74c905ee6c0939c2efcafbf458eeb83c|
|N/s2-final/source-manifest.json|7b6828ff160f594d1cd99886c63bc177cbdb69139482cd40bb405c5efea53747|
|N/s2-final/final-integrity.json|e1565abeeb49ce7b8992ab379ddb98c70c7408c7ad8d84d2d7af4bca5e11b38a|
|N/s2-final/jobs/s2/result.json|bd92504fffd9c07bb233172d3da8f985f931a3df71eef19075c58e8973d29d4f|
|N/s2-final/jobs/s2/s2-records.json|6300ccee3d70d05c0ceba5f770b25b360317a97d5e10e7a62383c30d704f7cfb|
|N/s2-01/final-integrity.json|dc1f16bcd7f215ba80a1d3fa25fb604cb6832a6ceea716163daa7cfd08c0db99|
|N/s2-02/final-integrity.json|1565018da336be491b254f8449e0cd84a05ab0e45da5b140c2aa902b3388ae78|
|N/suite-01/final-integrity.json|621001713c73b851f14cc84c831f532062b2de056548580f87f7ef9b8e77652b|
|N/suite-01/jobs/ft03ui/result.json|5f668eb3c6692fabc016dae87af05da9a4ef8d6174c0073d1e91356ac5e8ddb9|
|N/negative-save/argv.json|f6418aaf075d3e65924889135e0fb6338b6d86882cd775e6c6146acf1cc8326d|
|N/negative-save/exit.json|08f78476a289946fcba5b66775b07084a274c8ee966e11994cb0ebc461c3e7f0|
|N/negative-save/result.json|06160c90bb6eb91a9db2371ef2212a68ddd5d78ae12bd2ab772de738bf84a474|
|N/screenshots.json|0bf47f84857989f5efd91a380427c1fce40781f3c8c18d75a7c06acab1e4e254|
|E/SHA256SUMS|e04c384e7acfaf440dec91384a5b6db712d015a6455b514a9447eb9d209b1c42|
|F/SHA256SUMS|46bfec2dc8631a58798df10ca5ea5cb003a5cc5c9b58b8d3033bf7e774f3ea06|

### 逐张目视清单（17张）

|PNG（相对N）|SHA-256|
|---|---|
|s2-final/jobs/s2/screens/save-150-ready-jobfalse-q0.png|4e3a6a0cf705a701db612a6c85d472b414231c705e92af8ed44d76b5536fb31c|
|s2-final/jobs/s2/screens/save-150-ready-jobtrue-q2.png|ac7f09492ee95e5a6f858c369847823e7b470dc1aa34d018493c411cefeb91c2|
|s2-final/jobs/s2/screens/save-150-halted-jobfalse-q0.png|7993653acf8a6b0d71fab4ae7917430a37fc47f17329735f34b7615b444183c2|
|s2-final/jobs/s2/screens/save-150-readonly-jobfalse-q0.png|e4480474fe8e9ce3ba1f34a51057322e0cacfd2c4f00ad5a31c0f4d3485a8ec8|
|s2-final/jobs/s2/screens/save-150-bankrupt-jobfalse-q0.png|c444df4b6701005bdeba12f7cff72fbe72ea80206ff41840550e30e0958ec835|
|s2-final/jobs/s2/screens/save-150-ready-jobtrue-q0.png|5114ca258f0c7927ed63566cfe442845ab5deddc7557a6fd9b62aff521e101d3|
|s2-final/jobs/s2/screens/save-150-ready-jobfalse-q2.png|5c616d43a87420336dc8ad06d6a70b9bf029cf556b4a45f8fa746886750f3147|
|s2-final/jobs/s2/screens/save-150-blocked-jobfalse-q0.png|05b3b23bafcb2964412004a2b61d41769d9348e96bf3ed427d220b58f0a268fb|
|s2-final/jobs/s2/screens/save-150-recovering-jobfalse-q0.png|de7372d738d99af0bee9fa7e3e51e42a73ba8aabfda3e32b8e62ff9b40b01b01|
|s2-final/jobs/s2/screens/save-150-recovering-jobtrue-q0.png|685e6942b6593aa189ed13cc1201f6fc5da182bbbde5624b54cc6aee9f983741|
|s2-final/jobs/s2/screens/page-150-region.png|531cb7e302d469767de7dd7f4f79b8c0561eeeb44137ebc6caf321ecda819bc0|
|s2-final/jobs/s2/screens/page-150-operations.png|c80fc8d2b2af22b1e79520985e2e8ea76b7979f0687a8524dfb11af1b55d70e7|
|s2-final/jobs/s2/screens/page-150-research.png|efa3046d8911fda6d178a6e1bf4d611bc156a098af033f084fc10c09c3277a37|
|s2-final/jobs/s2/screens/page-150-devices.png|afcfbff261c0b6f2220f2459b30980dae35a18231cda7d72a7b1c6d9b6e80d94|
|suite-02/jobs/matrix-shot/screens/1280x720-150-night-settings.png|3e0c56cb4ae260bbf0a422e1b900a28f92e00cc2dce3fed62b5d6b70bb88558b|
|suite-02/jobs/matrix-shot/screens/1280x720-150-night-help.png|381a8c248087b8e9c1b102abe6692eac80f5fd8db57ec6b4a91acd7f69d202c7|
|suite-02/jobs/matrix-shot/screens/1280x720-150-night-tutorial.png|3b953516745206606d58364c4f1003fc1976c86278c15e141fa6e3cd6dcd0952|

双轴汇总：Standards 1项P3汇总工具建议、未发现新增硬违规；Spec 1项P2信息页验证缺口及1项P3页头分支待验证。总体needs-fix，保存分支的限定通过不抵消信息页缺口。
