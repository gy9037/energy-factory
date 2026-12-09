# UI S1 B1/B2 定点修复 · 非作者 PM 复核

日期：2026-10-26。审查者：Codex PM；未参与本候选实现。按 code-review 技能分别核 Spec、Standards；主审独立读取源码、重算文件哈希并亲自打开截图。**只新增本报告，未运行 Godot、未改产品/任务/素材/证据，未提交或合并。**

**结论：pass，限定于 S1 B1/B2 定点修复、主/草稿地图≥400门槛及本轮补证。** B1/B2 可在本次 PM 复核中关闭，候选可交 OpenCode 统筹终验；不是整个 UI 素材包、FT-10/M2 或 S2–S4 的完成/实施授权。P1=0，未关闭 P2=0；一项非阻断 P3 注释修正见下。

## 固定版本与路径

- R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle
- P = R/product/energy-factory-art-p2-r2
- N = P/docs/verification/evidence/ui-remainder/run-20261026T131611Z-s1-fix
- E = P/docs/verification/evidence/ui-remainder/run-20261026T124045Z
- 审查提交：**8639aefc902ee3c815ad11549954968e10f134a1**，父提交 **3d6d15be5c752779813870cad39adadb90ffbdd2**；固定 diff 为 `git diff 3d6d15be..8639aefc`。3d6d15be 是 blocked checkpoint，不能单独视为完整可构建候选。
- 输入任务、更新报告、交接及上轮 PM 报告均已读取。初始审查时分支 feature/ui-remainder-integration，HEAD 为8639aefc，tracked clean。收尾读取时HEAD未变，但外部操作已将旧/新ui-remainder证据下35,603个文件暂存为新增（全部在docs/verification/evidence/ui-remainder/，无unstaged修改）；不是本审查者操作，也不属于8639aefc的59路径。最终再次核对1,972项受测源及新seal均未变。更新的报告/交接/commit-audit作为本地交付文件单列哈希，不冒充已包含在59路径代码提交中。
- suite-final-03 与 art-selected-final：每份 source manifest 1,972项，运行副本逐项相符；其中 **1,878项受Git管理文件逐字匹配8639aefc**，其余94项全为未跟踪.uid。主审再核两份manifest与当前对应文件均无差异。

## Spec

### B1：实际边距预算与选中文字——通过

P/src/formal/ui/build_menu.gd:40–71 测量包含“▶ ”的完整原生文字，随后读取实际 icon宽与icon_max_width、h_separation、normal/hover/pressed/hover_pressed/disabled/focus的StyleBox最小宽、独立selection边距、panel、scroll panel及滚动条最小宽。最终向上取偶数像素；已不依赖固定16*s总预算。:85–91将菜单普通/选中态统一挂紧凑content margin，选择与缩放更新后仍一致。

最终 matrix-shot 的 1280昼间记录如下，夜间同值；主菜单22类和草稿实际按下U1/U2/U3的原字形/文字/tooltip/价格/icon/FOCUS_NONE断言全部通过：

|UI档位|glyph预算|icon|sep|button L+R|panel L+R|scroll panel|bar|菜单宽|主地图宽|草稿地图宽|
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|125%|322|40|4|10|5|0|8|390|577|538|
|150%|384|48|4|12|6|0|8|462|443|402|

125%预算将前缀独立相加，322不等于旧完整U3字串测得的321，是保守测宽，不是文字变短。150%预算合计462；U2/U3 125/150均通过原有真实glyph拟合断言。主/草稿150%新图中U3“2800 C · 6 格”及▶完整；没有以tooltip替代可见文字。

**草稿地图恢复成立。** P/src/formal/ui/layout_dialog.gd:270–278 将侧栏270*s改为256*s，150%回收21px；targeted-02的草稿381px失败仍在，最终为402px。P/tests/formal/ft10_12slot_runner.gd:326无条件检查主/草稿≥400。截图仍为1280×720，字号保持16*s，未扩窗口、缩字、删旧断言或修改业务。侧栏依原有方式换行/滚动。125%偶像素修复是在产品布局端解决0.5001轮滚误差，ft03的0.5阈值未改。

### B2：教程局部布局与底部可达——通过

P/src/formal/ui/tutorial_panel.gd:180–189 恢复弹窗绝对12/8内容边距；局部按钮上下2px，字号仍roundi(16*s)。P/src/formal/formal_main.gd:473在通用皮肤之后调用局部处理。没有改滚动下界、文本、六定位信号、解锁/禁用或跳过逻辑。

最终1280@150 day/night记录：滚动口 y71/h536，F01–F05 y138/h39，F06 y181/h39；六项均in_scroll=true、disabled=false。原“滚至真实最大下界后六定位完整可见且可点”断言保留；:583–587新增TUT-08末行text/review/resume/skip、EndReview、SkipAll/Close可达检查。两支matrix各比旧版新增96检查（24地图＋72末尾），全部通过。主审两张locate图确认六定位、末尾步骤、结束复看、跳过全部、关闭完整可见。

“可点”的本次证据为完整命中区域、非禁用、原信号连接及runner触发F06后导航正确；未声称本次人工逐个点击六按钮。本次仅允许读既有记录，没有运行交互测试。

### 负控与最小内容契约

N/negative六案各exit1、无timeout，stderr均空；拒绝或断言失败与注入目标一致，未把脚本错误当kill：

|负控|实际结果|说明|
|---|---|---|
|missing|导入器非零|明确缺失efui-button-normal.svg|
|sha|导入器非零|明确destination SHA efui-button-normal|
|slice|221 checks /4 failures|四档均击中独立切片契约|
|focus|343/6|22类及125/150选中菜单FOCUS_NONE断言|
|B1|343/4|去掉边距/滚动预算后，125/150昼夜原选中文字拟合失败|
|B2|3405/2|去掉教程局部皮肤后，1280@150昼夜原六定位断言失败|

注入只在各negative副本，正式runtime/产品未被注入。probe新增96×40逻辑尺寸的短原生“确定”按钮、各态安全宽、字号不缩小与焦点检查；221/0成立。其含义限短标签，不保证任意长文都能放入96px按钮。

**P3-01（非阻断）：**build_menu.gd:38–39仍称固定16*s边距且100/125/150全部不裁；:78仍称仅图标处理，与当前多态皮肤及保留100%历史裁切边界不符。建议后续仅修注释。实际代码与本轮要求一致，不重开100%历史范围。

## Standards

本轴未发现新增P1/P2硬规范违例或额外代码气味阻断。

**提交范围：59路径符合预期。**46个逐字节SVG＋6个导入记录/工具＋5个产品源码路径（formal_main、build_menu、layout_dialog、tutorial_panel、ui_art）＋2个测试路径。五JSON、model/session/save、schema、project.godot、既有菜单/场地图/B04不在本提交修改范围；保护记录与重哈希进一步支持0 diff。新增资产仍18个style候选接线、27个符号仅导入、page-header仅probe，未将46导入冒称46接入。

**来源链和实际计数成立。**

|attempt|测试checks / failures|实际状态|
|---|---:|---|
|suite-final-03|28,645 /0|全12测试job，均exit0，final=true|
|targeted-03|343 +3405 +3583 =7331 /0|三测试job均exit0|
|probe-final|221 /0|4张原生试片，exit0|
|art-selected-final|528 /0|主菜单selected等补证，exit0|

suite-final-03逐job为art343、matrix3405、ft03ui199、ft07ui19524、help660、settings143、tutorial224、notify137、pages52、details56、sale319、matrix-shot3583，合计28,645。导入job另计，不混入12测试job。argv、测试/source SHA、结果SHA、exit和final记录相符；各最终job及import退出0、无timeout/SCRIPT ERROR。ft07ui计数由旧19,679变19,524，runner未改；其按帧/等待执行的动态检查数量不能用来声称删断言。

**快照差异已核，不能混称所有attempt同源。**targeted-03相对最终仅build_menu尚未加入偶像素取整；probe-final还保留270侧栏，以及当时仅主地图≥400/草稿>0的测试快照。probe实际执行的ft10_ui_assets_probe与ui_art助手均等于候选，但整棵probe runtime并非最终集成版本。最终suite-final-03与art-selected-final才是8639aefc一致的集成结论；最终main/draft≥400已恢复，无保留弱断言。较早快照和误判过程有原记录，不用补写旧证据掩盖。

**失败保留与封存成立。**E/suite-01仍为28,608/24；N/targeted-02的两支matrix各2条381px失败保留；N/suite-final、suite-final-02各保留ft03ui199/1及exit1，suite-final-03才是成功结果。没有把这几个名字统称成已通过“suite-01/02/03”。

主审独立重算：

- N/SHA256SUMS **31,425/31,425**成员匹配，文件 **4,387,528B**，SHA **46bfec2dc8631a58798df10ca5ea5cb003a5cc5c9b58b8d3033bf7e774f3ea06**。
- E旧封存 **4,244/4,244**匹配，seal仍为 **e04c384e7acfaf440dec91384a5b6db712d015a6455b514a9447eb9d209b1c42**。
- 保护普通文件 **1,631/1,631**、旧证据普通文件 **147,282/147,282**与before全部一致，before/after字典一致；旧证据当前路径集合新增0/删除0，包含E整根及既有clean/P2/P2b/mutations。新根内失败attempt由新seal保全。
- 素材源273/273匹配，46产品SVG逐字节等于源，导入记录相符。
- 以上不包含完整symlink身份/目标审计，也不把排除的缓存/HOME/scratch外推为全磁盘审计；交付文案已明确。

上轮两个P3口径已落实：普通文件/链接边界说明明确；final列出no_settings_files=false实际匹配隔离HOME的Godot editor_settings-4.7.tres，产品设置runner143/0，不再混称全HOME无settings名称。未作syscall级保证。

报告引用的UI-REMAINDER-commit-audit.json在审查初始读取时尚不存在，收尾复查时已补齐；其1878匹配及两seal结论与本次独立核对一致，故不保留为未解决死链。该文件不是本审查者写入，也不是独立核对的替代。docs提交状态须按后续实际Git记录，不把“将另作docs提交”当已发生。

## 主审实际目视与限定

亲自打开 **10张新PNG**，逐张路径/SHA列在下方：

- probe-final四张：100→125→150→100，窄/宽按钮、面板、页头，及96短标签；中文可读，回到100%布局恢复，无明显边框断裂、圆角变形、裁字或字号压小。
- art-selected-final的1280@150 day/night主菜单selected两张：U3前缀、全名、2800 C、6格完整；昼夜图标/地图主题对应，选择描边完整。
- suite-final-03的1280@150 day/night draft-selected两张：U3末字完整，草稿地图占宽恢复；侧栏通过原生换行和滚动容纳内容，未见新横向越界。未把滚动口中未显示的内容称为全部同时可见。
- 同suite的1280@150 day/night locate两张：F01–F06、结束复看、末尾TUT08行、跳过全部及关闭完整，无上轮只露按钮底缘的问题，文字没有缩小。

此视觉签认限B1/B2目标区域和四试片。主页面选择面板滚动裁切、草稿背景透出、100%历史长行裁切等既有边界未重审；未目视全128张最终组图片、1920所有状态或125%每种选中图。125/1920结论来自原始机械记录，不冒充亲眼看过。主/草稿地图最窄402px仅余2px，文字预算也紧，字体/DPI/平台变化需复测，不外推Windows、物理DPI、性能、无障碍。

## 收口

本次产品结果：B1/B2及草稿400门通过非作者定点复核；协作结果：失败原样留存，曾弱化的草稿断言恢复，提交与最终受测源对应，执行者保持review、不自验。后续由OpenCode统筹终验并处理一项P3注释；S2–S4仍需既有流程另行安排。本报告不关闭FT-10/M2，不批准push/merge或整体发布。

## 证据 SHA-256

路径简称按上文R/P/N/E定义；均为本次实际读取文件的SHA。

|文件|SHA-256|
|---|---|
|R/tasks/UI-REMAINDER-INTEGRATION-dispatch.md|7f0145499974d561277719bead7d1ae9bbe33b16c09f7155aba38fb64fbcc54b|
|R/research/2026-10-26-UI-REMAINDER-S1-pm-review.md|388f0aeed0c16235056f8931e80f718c6cefdad56a9c73e8b4420d9354a92dd6|
|P/docs/verification/FT10-UI-REMAINDER-integration.md|69126b38e0e89b549bb305315a3618580085e6c276a5e110d450717ffe0dd58f|
|P/docs/handoff/handoff-ui-remainder-integration-20261026.md|a20fb9a72eff25cea0fe708b4cd54afdaa5ed2c5f75ec061a149448414bbc16d|
|P/docs/verification/UI-REMAINDER-commit-audit.json|a060e1053387a8e3d523e6111b2a2fe2b790c28f555af97764120af3d8486d2a|
|P/src/formal/ui/build_menu.gd|3b88efa8552cb9ea299d849353dc5b2aede293ec976c93225e9e16ea611539d7|
|P/src/formal/ui/layout_dialog.gd|1f64459ce211bd22dcc24ad36314d75cddb4ae5dcba07c1328ada1d8dfaffbde|
|P/src/formal/ui/tutorial_panel.gd|cf469005ac05fed15199f73fad534024d4c765ce653da6724b829aa3c7216d4e|
|P/src/formal/ui/ui_art.gd|9b6ac1de738b80c1303dabc5a09679048120cb407eabe50775f1099478244f54|
|P/src/formal/formal_main.gd|d012ea06bf4aa6bd45e3b5dd0b074ba511cb08f6b8365ad9f6e06377de0f44d7|
|P/tests/formal/ft10_12slot_runner.gd|2164a81ef4197d46acd307e72a9f101a94b6c47f95e92e76ec8f2c451c75ab25|
|P/tests/formal/ft10_ui_assets_probe.gd|7a9a732d56bc4455d6b9e9d862a63336968ae25e5d5cd48e3fee0fcdc277f4fc|
|N/SHA256SUMS|46bfec2dc8631a58798df10ca5ea5cb003a5cc5c9b58b8d3033bf7e774f3ea06|
|N/guard-result.json|2bb7efd1ed06cba57722f59c2ade05758800e8b75a347609a18be0579b15eeb4|
|N/protected-before.json|705bccae8adacbac9fe7fb98ecee65ea72f7de059c2ec369a1f138b3e7c95f05|
|N/protected-after.json|705bccae8adacbac9fe7fb98ecee65ea72f7de059c2ec369a1f138b3e7c95f05|
|N/old-evidence-before.json|349b0cd42b7a3f1e503489a6b439b0b57127f723089c751ec810e47cdc055a40|
|N/old-evidence-after.json|349b0cd42b7a3f1e503489a6b439b0b57127f723089c751ec810e47cdc055a40|
|N/suite-final-03/source-manifest.json|673aa37095b1bf448429b6a20f1611ceb72031e825120dba6f575a5a5fce0724|
|N/suite-final-03/final-integrity.json|7af8dd3b28140f6dc4154c94161df5febb71dd0ccc53ba26f19ade3a92ecf872|
|N/suite-final-03/jobs/matrix-shot/matrix.json|e26632315d51e1e37a08e299b56d1dfc43b354f4c9192e5e664fc1d7d25b4ce5|
|N/suite-final-03/jobs/art/result.json|dc68360f6014043cdadb841ad2534910a77c58443a13a5d9e6b69f5a5f4a62e7|
|N/suite-final-03/jobs/matrix/result.json|d296cddeb1bf9835da5e2acd1d6cae07a6e768e648c2ac952ec3fb6037d2717d|
|N/suite-final-03/jobs/matrix-shot/result.json|d473b118f08137ce23d54cc4cfecb6eb16c979b150d8614c87d243f65d62573f|
|N/targeted-03/final-integrity.json|c0632bdbc62079c3bf72098561b295bb84c4f05ec3bc1ec596b64fc51784e95c|
|N/probe-final/final-integrity.json|a075a0e59bae390c7b887d0c039648b8341b5ea27050d65efbad98eddc97546d|
|N/probe-final/jobs/probe/result.json|0e01f0ff4c5068a3e2d85df6277f99cd0be1b622bf8a146e09bbe554b99f2bed|
|N/art-selected-final/final-integrity.json|39204cb9c4ee1f66555616d64f99d79fe23894500e0a9c61c1d54dd266a76c2f|
|N/art-selected-final/jobs/artshot/result.json|f4eb4350f908406933fe04b4f89f048a067797eb9bc977e5d301ee8ae589b7a9|
|N/negative/results.json|40307a11ff0df6797a194214721c00b3cdfb6429516978b06e43d52c7c45e522|
|N/negative/B1/result.json|3f2f51d5e1d7b0e69fb935849709c62e57b358f69a32b18e856c77ca07eda3e1|
|N/negative/B2/result.json|e1f2bccd8abbff96bf7c470caef451e502877c0f2152a2ebc41e19a1fe87dc4c|
|N/targeted-02/final-integrity.json|0422938463062f18e40bdbcaa9ccf1efca5fd3f217ec41b24f1a1bc2c95376bc|
|N/suite-final/final-integrity.json|6a1915fa30f15e53f053c4c309ea0545d09a47474f5abf05bb70a3820ab9920e|
|N/suite-final-02/final-integrity.json|866b66b67296141f361f695576581c2dcaf20788b105b09a920e82ceb5b5c56a|
|E/SHA256SUMS|e04c384e7acfaf440dec91384a5b6db712d015a6455b514a9447eb9d209b1c42|

### 逐张目视清单（10张）

|新PNG（相对N）|SHA-256|
|---|---|
|probe-final/jobs/probe/screens/probe-0-100.png|4d5f07ade53264f10ed79f0ddda8f054ff835f485cdaf45357635296501ecb85|
|probe-final/jobs/probe/screens/probe-1-125.png|6a081f9fc44ae9099e08bb5f2f05f38505c07734bfd879ef40f1f8de6c116225|
|probe-final/jobs/probe/screens/probe-2-150.png|88f1986e3e9c3771d4e550d07801f9740f2c94fb711d9e243b795a5ff85781f4|
|probe-final/jobs/probe/screens/probe-3-100.png|4d5f07ade53264f10ed79f0ddda8f054ff835f485cdaf45357635296501ecb85|
|art-selected-final/jobs/artshot/screens/menu-selected-1280x720-150-day.png|321119c46fb44fcfa14be6c1e53404b52cf659f55b336c6171e75220c02f080b|
|art-selected-final/jobs/artshot/screens/menu-selected-1280x720-150-night.png|ceff7eaef4395264575617f5d054719052d5190a78de09c33756b2ce3b622d0e|
|suite-final-03/jobs/matrix-shot/screens/1280x720-150-day-draft-selected.png|5697e3e7940bb81efb5491be76ccb1cb459deefcbabf40762181fa130904f1fe|
|suite-final-03/jobs/matrix-shot/screens/1280x720-150-night-draft-selected.png|4c3dafc7cc9956b99522359c09b2b71e62608a53302d887a9d10f98ebdb7e78a|
|suite-final-03/jobs/matrix-shot/screens/1280x720-150-day-locate.png|668a16142e8d37e4fcc9a6b8418b326e877a7307661a666a01f44ff574ac79a2|
|suite-final-03/jobs/matrix-shot/screens/1280x720-150-night-locate.png|7f1feb7847c6f2923b1d3794ec5457d99ae64734709761f198d1afe5ad6aa9a8|

双轴汇总：Standards未发现未解决硬违规；Spec未发现未关闭P1/P2，留1项P3过时注释。总体pass仅限上述定点范围。
