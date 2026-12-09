# UI-REMAINDER S1 非作者 PM blocked review

审查日期：2026-10-26。审查者：Codex PM（本轮未参与产品实现；按 code-review 技能分 Standards / Spec 独立核对，再由主审亲自看图）。只新增本报告；未运行 Godot、未改产品、素材、任务或既有证据，未 commit/PR/merge。

**结论：接受 blocked 交付事实；授权在 S1 内定点修复 B1/B2，修后另交新 run 复验。S1 未通过，不授权据此继续 S2–S4，也不替代 OpenCode 统筹终验。** 两处均有原始失败、相同旧测试的历史 PASS、源码差异及新旧视觉对照支持，不能用 probe 177/0 抵消 suite 28,608/24。

## 固定范围与证据身份

- R：/Users/guoyong/AI开发项目/Idea Lab/reactor-idle
- P：R/product/energy-factory-art-p2-r2
- E：P/docs/verification/evidence/ui-remainder/run-20261026T124045Z
- O：P/docs/verification/evidence/ft10/run-20261026T1224Z-artv2-fix-p2b
- HEAD：cb81ee87d9ff2a82474cd7d27620ba2c8f6d26b9；当前分支 feature/ui-remainder-integration。审查差异是 `git diff cb81ee87 -- src` 的未提交 WIP（5 个已有文件、42 行新增），另读新增 ui_art.gd 和导入记录。没有本片新 commit，不能仅用 HEAD 标识被测代码。
- E/suite-01/source-manifest.json 固定本次 1,972 项源；逐项重算与隔离 runtime、当前产品对应文件均一致。probe 的 1,972 项与其 runtime 一致，但相对当前五个后接皮肤消费者不同；这是先试片后接线的不同阶段，不能混称同一产品状态。
- 本次引用用户指明的交付报告、交接、派工任务、固定接入方案，以及上述源码/测试/原始 JSON。只审 S1 阻断，不重审 FT10 全批。

## Spec

**P2-01 / B1：真实的菜单接入回归，必须修复。**

原始 result 中失败 20 条 = art 4 + matrix 8 + matrix-shot 8。这是聚合断言数量，不是 20 个不同资产。主菜单覆盖 125/150 × day/night，草稿还覆盖 1280/1920；每条都列 U2/U3。125% U2/U3 字宽为 310/321，available 304；150% 为 370/384，available 364。相同记录的 ▶、完整 text、tooltip、价格、主题 icon、FOCUS_NONE 均相符，失败在净文字宽度。

已验证代码位置：P/src/formal/ui/build_menu.gd:38–57 仍在已测字形（含 ▶ 前缀）后加固定 `16*s` 总留白；P/src/formal/ui/ui_art.gd:28–36、51、59–63 引入按钮左右各 8*s、面板左右各 4*s，选中态也有同样内容边距。150% 旧/新按钮宽 452→440；旧可用文字区 392，新为 440−48（icon）−4（间距）−24（按钮内容边距）=364。面板多吃 12px、按钮多吃 16px，合计 28px，与证据差值一致。不是缺少 ▶ 测量，也不是文字或经济内容变化。

**最小范围：**修正 required_width 的预算来源，纳入实际面板 L/R、normal/selection（及会影响最小尺寸的按钮态）L/R、实际 icon/separation、滚动条与容器开销；选择前后和缩放重建后预算均成立。不得只读取“当前未选中按钮”而漏掉 selection。可局部收紧菜单 content margin，但须同时证明文字与皮肤安全区。保留主地图宽≥400px及草稿地图现有布局契约；若直接加宽挤占地图，则优先回收菜单局部装饰留白，不以扩大窗口、缩字或删除价格解决。不能把改断言为“等于 required_width”当作文字真的容得下。

**P2-02 / B2：真实的教程滚动可见性回归，必须修复。**

matrix 和 matrix-shot 各 2 条 1280@150 day/night 失败。P/tests/formal/ft10_12slot_runner.gd:568–588 先滚至真实最大下界，再要求六定位按钮完整落在滚动口内且未 disabled。F01–F05 并非消失或禁用，而是被滚动口上缘裁掉大部分，F06 尚完整可见。

独立比对 E 与 O 的 matrix.json 中 1280x720-150-day / tour：

|几何量|旧 P2b|本轮 S1|
|---|---:|---:|
|弹窗 x/y/w/h|24/24/1232/672|相同|
|滚动口 y / h|71 / 532|75 / 520|
|scroll_max / scroll_vertical|1135 / 603|1183 / 663|
|F01–F05 y / h|90 / 43|38 / 47|
|F01–F05 disabled / in_scroll|false / true|false / false|

新按钮只有 y75–85 的约10px落在视口内。P/src/formal/ui/tutorial_panel.gd:94–97 原弹窗固定 12/8 边距，被 P/src/formal/formal_main.gd:472 的 12*s/8*s 皮肤覆盖；共享按钮垂直 padding 也增加了高度。tutorial_panel 和两支旧 runner 均与 cb81ee87 逐字相同，旧断言 PASS，新断言 FAIL；加上几何和看图，足以认定样式接入回归。**按钮/弹窗/文字换行分别贡献多少仍是推断，未做运行隔离实验，不宣称单一根因已完全证实。**

**最小范围：**限教程局部弹窗/按钮 content margin、纵向间距与滚动内容布局；保留原字号、完整文案、六定位信号和业务条件。验收目标是“滚到复看底部时六个完整可见且可点”，不能降级为“来回滚动能逐个找到”。若调整滚动下界，必须同时证明末尾步骤、结束复看、跳过全部、关闭仍可达，不能截断后续内容或仅修改测试滚动位置。优先局部修复，避免为了教程改变所有共享按钮。

未发现经济、业务状态或 S2–S4 越界实现。缺图/错 SHA/错切/抢焦点负控、96px 最小内容契约及实际 hover/press 组合仍明确未做；它们不是本轮24失败之外的“已执行失败”，也不能因本次接受 blocked 就视作通过。

## Standards

非作者来源链核对与主审重算一致：probe 177/0；suite 12 个测试 job 合计 28,608 checks /24 failures，final=false。逐个 result 的行数、失败数与汇总一致；art/matrix/matrix-shot exit=1，其余测试 job exit=0，两个 import exit=0；job result SHA、argv/exit 与 final 一致，无 timeout。没有把作者未看图写成视觉 PASS。按停止门停下、列明未验/无 commit、交非作者审查，符合交接和非自验要求。

**P3-01：保护说明需限定范围。**独立重算保护 1,631/1,631、旧证据 139,184/139,184 普通文件全部与 before 匹配，before/after 字典一致；旧证据当前普通文件路径集合也完全一致（新增0/删除0）。E 的 SHA256SUMS 4,244/4,244 全匹配，失败 result/截图/runtime 均在封存内。素材源273/273匹配；46个产品SVG逐字节等于素材源及导入记录。未发现保护区、旧 clean/P2/P2b/mutations 或本次失败证据被改。
但 ui_remainder_guard.py:21 跳过符号链接；139,184不是所有目录实体/链接目标的证明。下次交接须明示普通文件范围，链接身份尚未完整审计，不得扩称已证明链接不变。此次没有发现链接篡改。

**P3-02：设置指标需解释。**两份 final-integrity 的 no_settings_files=false；命中的是隔离 HOME 中 Godot editor import 生成的 editor_settings-4.7.tres。该泛化字段不参与 final pass。旧 runner 的产品设置/默认根检查通过，与“设置仅会话”并不自动矛盾。后续报告应区分编辑器配置与产品 settings 持久化，不应将 false 隐去或把它解释成产品故障。

没有新增流程硬违规或需要额外阻断的代码气味判断。P3为补充口径，不掩盖Spec两项阻断。

## 主审实际目视

主审亲自打开原始 PNG 共 **11 张**：4 张 probe、5 张本轮实际页面、2 张旧 P2b 对照。未使用拼图或机械非空结果代替打开原图。逐张路径/SHA见文末。

- 4 张 probe（100→125→150→100）：按钮/面板/页头的窄宽两列均完整；中文、百分比与 FOCUS_NONE 文字可读；圆角、边框、页头金色装饰无明显断裂或拉扁，未见文字越界。只签认这些尺寸与静态画面，不覆盖96px极限、交互各态或真实页面密度。
- 本轮1280@150 day/night draft-selected：U3末尾“格”被裁，确认B1；旧同名day图完整。day/night图标和地图主题有对应变化。新选择描边及面板样式可辨识。
- 本轮1280@150 day/night locate：F01–F05只露底缘，F06完整；旧day locate六按钮可见，确认B2。
- 另看本轮day tutorial顶部图：正常滚动裁切不等于底部验收已过。弹窗外框及关闭/跳过按钮仍在窗口内。
- 草稿背景透出及未滚到的右侧内容属于既有边界，本次不据此重开整批视觉审查。没有审完88张集成图、全部页面/状态，也没有签认S1整包视觉通过。

## 授权修复范围与复跑门

允许执行者在现有 S1 中修 B1/B2：build_menu.gd 的实际预算、ui_art.gd 的必要局部 content margin、formal_main.gd 的相关皮肤参数、tutorial_panel.gd 的纯布局（确有必要才改），以及新增针对性断言/记录与新run工具参数。保留既有断言；不得缩字、截短原生动态文字、改变价格/定位/解锁/禁用/焦点/模态/Esc契约。不得改经济、五JSON、schema、model/session/save、project.godot、原素材或旧证据；保存成功勾仍未接入，不借本修复提前铺开。

按以下顺序交新证据：

1. 先做定点：ft10_art_runner.gd（art），ft10_12slot_runner.gd（matrix及windowed matrix-shot）。保留125/150昼夜所有选中22类/草稿U1-U3及字形预算；补实际各态边距/容器/滚动条预算与地图≥400检查。1280/1920@150 day/night selected、1280@150 day/night locate必须有同步后的新截图和几何。
2. 若动 ui_art 或其参数，重跑 ft10_ui_assets_probe.gd，覆盖100→125→150→100及窄/宽九宫格。用独立负控恢复旧边距/宽度缺陷，确认新增保护断言能杀死B1/B2；不把旧美术负控当成本片负控。
3. 鉴于本片动共享主题，提交恢复S1门禁时重新跑全12 job：art、matrix、ft03_ui_runner、ft07_ui_runner、ft10_h_runner、ft10_s_runner、ft10_t1b_runner、ft06_k4f_runner、ft08_pages_runner、ft08_details_runner、ft08_sale_runner、matrix-shot。要求全部0 failures、退出0、无timeout/脚本错误、原有断言不减少；补齐本片缺图/错SHA/错切/抢焦点负控与96最小内容契约后再请求S1通过。S2保存勾负控留S2。
4. **新 run 必须是新的根目录。**现有 ui_remainder_run.py、guard.py、closeout.py 把E硬编码为根；不得直接重跑 closeout/guard --after 或往E追加后重新seal。先让工具接收新根/新attempt并拒绝覆盖，保留E原4244封存、旧clean/P2/P2b/mutations。新基线须连E也纳入旧证据保护，不能继续按整个ui-remainder族一概排除。
5. 每job留argv、engine/test/source SHA、隔离HOME/runtime、stdout/stderr/result/exit；final先写后封存，封存逐项复核，失败/负控另存不覆盖。修复后的图由非作者PM目视，之后OpenCode统筹终验。本报告不替执行者运行或自验。

P1：未发现本次新增P1；P2：B1、B2未关闭；P3：上述两项口径待补。未知仍包括运行隔离后的精确根因贡献、未覆盖视觉/负控/极限尺寸、Windows、真实DPI、字体与性能；不关闭FT10/M2或放大为整包接受。

## 证据 SHA-256

路径简称按上文R/P/E/O定义；以下均为本次读取文件的实际SHA，旧图不算新run产物。

|文件|SHA-256|
|---|---|
|P/docs/verification/FT10-UI-REMAINDER-integration.md|2f87f97d675a64df8393516b32a6f7f9de99a8b8985223683e3fa1f06800b31e|
|P/docs/handoff/handoff-ui-remainder-integration-20261026.md|ec000f5d72d0a64020b9781ef27c91cb4529ddc1a744341c5c6e68df67fb2413|
|P/src/formal/ui/ui_art.gd|9b6ac1de738b80c1303dabc5a09679048120cb407eabe50775f1099478244f54|
|P/src/formal/ui/build_menu.gd|493b598cde403aeccba2ebc614938ec85820502d25a834978350efcd6ee1f456|
|P/src/formal/ui/tutorial_panel.gd|81894d6e4f79aaf23fdea357148a450eba866f437306e85bba4b9e2c1b4be709|
|P/src/formal/formal_main.gd|5aa4f2cb90ada61388e7c25103bece97dd3188b50c810e5b533675d802981397|
|P/tests/formal/ft10_art_runner.gd|267d631f990c92ea6489edad596f32333af6a51fad0b9f7e72290ebdf2f1de0e|
|P/tests/formal/ft10_12slot_runner.gd|f8dcf82ab5e44f70f832e8c8c1f155786a70f5e9fb05e7109e15c68478ff47f6|
|E/SHA256SUMS|e04c384e7acfaf440dec91384a5b6db712d015a6455b514a9447eb9d209b1c42|
|E/s0.json|016f9035915781a1427762500c460dc26f4098019bb817213f856bbca315ae2c|
|E/guard-result.json|eb9502acb019cb9b5fd3606f8a175834a760796c80dc301b88fcd47b5ed2278d|
|E/protected-before.json|705bccae8adacbac9fe7fb98ecee65ea72f7de059c2ec369a1f138b3e7c95f05|
|E/protected-after.json|705bccae8adacbac9fe7fb98ecee65ea72f7de059c2ec369a1f138b3e7c95f05|
|E/old-evidence-before.json|72de940b2b04d7d48af75178796771c781c7a7cfa0df9b118be59c36a3bf9345|
|E/old-evidence-after.json|72de940b2b04d7d48af75178796771c781c7a7cfa0df9b118be59c36a3bf9345|
|E/probe-01/source-manifest.json|13401f9ac5d57a8f19d25b69c8a203ed5ec429281797c16fa8091ee98cd79a82|
|E/probe-01/final-integrity.json|9336e20c6657078886aa0e1a135dd76bdf7f79ab5401c27380f63d7150fc93f4|
|E/probe-01/jobs/probe/result.json|027f22caed56b9d588a4760888f27c0b1cdf01b088e428bfeeb37ebcec7b4ac6|
|E/suite-01/source-manifest.json|7cc5769c8da650494dc90106c7cd15d5350f9eb941035e5dcbace4e6dd5987af|
|E/suite-01/final-integrity.json|d2adb3fc254ef8ab116a7d16e6a2860ef2ce725129fd9963aedff54bd6115aa0|
|E/suite-01/jobs/art/result.json|5686d56b450d9eedd0ec087f995c08dcbceb9c34d5c1a1a5eb28b702e5fe1b92|
|E/suite-01/jobs/matrix/result.json|1518c1259ee69175c48c5dc52ff1cf173749e684eab0e1abea2024cf2e38b417|
|E/suite-01/jobs/matrix-shot/result.json|c1bb7b5dd6b99183a877f92dcb9ccbe1aa5e24b7097b70aeed9be78e05c3f4a9|
|E/suite-01/jobs/matrix-shot/matrix.json|7c339cb5f2bc4241b29ecfcd7b62af7aa01f1244b18ffe5996c1ff0cbdef11fa|
|E/screenshots.json|aa78871b145f0a8c3d1c4f746ec28d5b1c86e8fed06108d6df3d6b04e461a35a|
|O/jobs/ft10mshot/matrix.json|3d4f685dd064b839d8fd0d3acf6c0f8969f01949135837b13838392fc583497c|

### 逐张目视清单

|实际打开的PNG|SHA-256|
|---|---|
|E/probe-01/jobs/probe/screens/probe-0-100.png|5f2c1ffa862b28eb0cacae3d0676ba5d5daa64af909834c7a6f4084a963a2d17|
|E/probe-01/jobs/probe/screens/probe-1-125.png|49af0f052cde5b93d2dfcc6dd53fe52beb741925fe917e9c21d44946499d24b6|
|E/probe-01/jobs/probe/screens/probe-2-150.png|6ed27235385211ffc06aa666c7009f222ca64be2104dd8e84b335285cd6dd9a6|
|E/probe-01/jobs/probe/screens/probe-3-100.png|5f2c1ffa862b28eb0cacae3d0676ba5d5daa64af909834c7a6f4084a963a2d17|
|E/suite-01/jobs/matrix-shot/screens/1280x720-150-day-draft-selected.png|1511b61db10562986456c05c8eebd29227d54e8f48b26846c09a76f22fccce93|
|E/suite-01/jobs/matrix-shot/screens/1280x720-150-day-tutorial.png|d3ed32cd29e761a4e31ed641d1dff48a0751925c6824670684479e0e8c6f6f57|
|E/suite-01/jobs/matrix-shot/screens/1280x720-150-day-locate.png|2c09ad14faf33a52dc2c5cda1dff59b3873da71b146ef5a324797e01a4d58922|
|E/suite-01/jobs/matrix-shot/screens/1280x720-150-night-locate.png|92664e17a2c0341be777083e4c9ddccbf1f513762d60a673e70233f5cbe47a0e|
|E/suite-01/jobs/matrix-shot/screens/1280x720-150-night-draft-selected.png|13909efe07902559d04aafcf4b795a49d990041513674f7dde75c6c3ec8e8dd5|
|O/jobs/ft10mshot/screens/1280x720-150-day-locate.png|e4d33ae49f6880b1d2c06307aea097e686ae18257e3583440554e09973ee55f7|
|O/jobs/ft10mshot/screens/1280x720-150-day-draft-selected.png|3c5126f6afa812612b1610df599013c15043e82a576b346f493440fc1171e02c|

双轴汇总：Standards 2项P3说明待补，未发现新增硬违规；Spec 2项P2布局阻断，B1/B2均须修后复验。
