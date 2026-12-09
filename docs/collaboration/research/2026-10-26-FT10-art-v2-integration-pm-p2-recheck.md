# FT-10 美术 v2：P2-01／P2-02 非作者定点复验

日期：2026-10-26（UTC+08）。主审：Codex，非产品／素材执行者。

**结论：needs-fix。前缀代码修复、主菜单选中态、缩略图路径／节点身份、增量运行及封存成立；两项 P2 的证据尚未完整收口。** 剩余仅为：P2-01 的草稿菜单实际选中态；P2-02 的稳定刷新后区域页及未入镜的 F05 夜缩略图、F06 昼夜缩略图。未确认新的 P1 或上述已看画面的素材错主题／U3 文字裁切。不是要求重审整批或重新制作素材。

本次亲自打开 **10 张 PNG**：要求的 4 selected＋4 region，另看 1280@150 day/night 草稿常态 2 张以核宽度改动后的边界。其余图片仅核 metadata／SHA，不声称目视。未运行 Godot、prepare/run/seal／导入器，未改产品、任务、素材、旧／新证据；只新增本报告，辅助只读计算置于临时目录。无 commit／PR／push／merge，不自我验收，不关闭 FT-10/M2，不代替 OpenCode 统筹终验。

## 1. 固定版本与输入

| 别名 | 路径 |
|---|---|
| R | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle` |
| P | `R/product/energy-factory-art-p2-r2` |
| E | `P/docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2` |
| M | `P/docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2-mutations` |
| O | `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix` |
| OM | `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix-mutations` |

别名递归展开为绝对路径。审查基线为上次 PM 报告 `R/research/2026-10-26-FT10-art-v2-integration-pm-recheck.md` 的两个 P2 退出条件及用户本轮指令；同时读取任务、当前阶段、协作补充、需求地图、Idea、R/P 规则、PROJECT 和锁定规范 §3/7/19/20/21/23。

- 上次固定交付：`ffc091f8f873e9d594a89bd103afcc4ce449b84f`。
- 本次代码／测试与 run HEAD：`512a3c28b640d81abdf302152dcc70c776a43cd2`。
- 用户指定 docs：`81365ec4509a048f4c3ed3d61f2b8ba1068b4ea9`。固定 diff：`git diff ffc091f8...81365ec4`。
- 产品代码仅 `src/formal/ui/build_menu.gd` 加前缀测宽；另两个测试文件变化。素材、F02 启用逻辑、信息页、经济／五 JSON／schema／save store／设置持久化无本片改动。
- 审查中 HEAD 后移到 `4214a0f5e3407bdd4c23637f1367e28a6a5ce929`，新增 `cf002f0e`、`4214a0f5` 仅更正三份文档的“原文保留”措辞，共4行替换；没有修改产品、测试或证据。本报告另核这两次措辞修正，不把它们当新产品版本。开始与后续核对 tracked status 均空。
- 作者三份报告／交接已读，P2 专用交接也已读。旧封存内 README 仍保持历史原文；修正以本次更正文档为准。

“已验证”指本次只读源码／日志／字节复算／亲自看图支持；运行事实依赖保存的执行证据，不冒充主审重跑。推断、未验另列。

## 2. P2-01：代码已修，主菜单通过；草稿选中态待补

### 已验证

`P/src/formal/ui/build_menu.gd:48–56` 用当前字体与字号测量 `▶ `，加到每种真实常态行的字形宽度，再计 icon／间距／边距。主菜单和草稿共用该组件。s≤1 的历史250*s分支保留；原 text／tooltip／price／FOCUS_NONE／clip_text=true 未改。

`P/tests/formal/ft10_art_runner.gd:363–394` 在1280×720、125/150 × day/night四组合，逐个 emit 22类按钮，等待一帧后比较真实完整 `▶ ...` 文本、tooltip、价格／格数、主题图标、FOCUS_NONE与字形可用宽度。实际 art result 四条聚合断言均 PASS，覆盖88次类别选中；另宽度／地图≥400等12条断言通过。不能把“四条聚合断言”写成仅测四个类别，也不能把88次迭代写成88条单独 result。

4张 selected截图均为U3，metadata `menu_width=460`、selected=U3、150%、arrived/synced=true、waited=0。主审逐张看见完整“▶ U3 工业供电接入站 2800 C · 6 格”，尾部有余量；1920图还可见U1/U2常态行。图标、文字、地图、右侧说明与底栏在各自可见区域内。1280处下方其他菜单行在滚动口被截是正常滚动显示，不等于U3行裁切。

### M4 负控成立

`M/M4-prefix-ignored.diff` 仅把 prefix测量置0；结果343 checks／4 failures。四条恰为125/150 × day/night的 every selected kind 汇总断言，失败明细均是U2/U3真实字形超宽，其他比较字段一致：

| 尺度 | U2／U3字形宽 | 变异后可用宽 | day/night |
|---|---|---|---|
| 125% | 310／321 | 303 | 各1条汇总失败 |
| 150% | 370／384 | 365 | 各1条汇总失败 |

stdout、result、mutations计数一致；M4 stderr为空。mutations记录exit=1／killed=true；不是扩展ERROR或SCRIPT ERROR造成的失败。初次相对out路径600s超时未产生result，README已披露且未计入。该初次尝试没有可复核的独立原始日志，不声称恢复了其全过程；M4也没有七job同等级的独立argv/exit文件，四条目标断言本身有直接原始结果支持。

### P2-01 剩余退出条件

上一PM报告明确要求“主菜单与草稿”实际选中最长U3（兼U1/U2）的125/150字形和容器断言。本次新增case仅操作 `fm.menu`，selected截图也仅主菜单；`ft10_12slot_runner.gd:631–641` 打开草稿后审计常态菜单，未先选U3。主审核 matrix 的8个125/150组合，草稿U1/U2/U3文本都**没有▶前缀**，按钮宽分别378／452。新草稿bounds通过和共用测宽是有利证据，但不等于已执行草稿选中态。

**判定：代码／主菜单已通过；P2-01覆盖缺口保留，无已目击的新草稿裁切。** 最小补证：草稿实际选择U3、兼U1/U2，在125/150 day/night对实际按钮完整文本做字形和容器断言；补1280@150 day/night最长行可见图。若仅补夹具／证据而不改产品，无需重跑整批。保留本次主菜单通过结果。

## 3. P2-02：路径与同节点通过；视觉覆盖和稳定状态不足

### 机械／身份成立

`ft10_art_runner.gd:1034–1078` 每个尺寸挂载一次，打开region后先day再night；同一六节点、同一save路径。shots.json两组节点ID逐项一致，路径为：

- F01：`res://assets/formal/fields/F01-v006/F01-whole-{day,night}.png`。
- F02：`res://assets/formal/fields/F02-v009/F02-whole-{day,night}.png`。
- F03–F06：whole为空，meadow／rock／grass分别为 `art-v004/terrain/*-{day,night}-v004.svg`；本次逐字段核，不只相信night meadow后缀断言。

两组region相关断言均通过；world JSON与seq在切主题前后相同。这里证明模型快照未变，**不是对磁盘所有写入的独立监控**。产品diff没有信息页／场地命令／内容配置改动，故未改变F02启用规则；night图中F02仍显示启用费2000C及未启用扩建按钮，不把测试中有足够钱／科技或卡片可见称为已启用F02。

| 尺寸 | day与night共用节点ID（F01→F06） |
|---|---|
| 1280×720 | 728416389940、728835820363、730010225510、732627471235、733164342173、733701213111 |
| 1920×1080 | 794183076845、794602507268、795776912415、798394158140、798931029078、799467900016 |

### 主审实际视觉结果

| region图 | 实际入镜缩略图与观察 |
|---|---|
| 1280 day | F01/F02整图与F03 fallback完整；F04–F06不在可见区域。F01河流／村庄、F02牧地／路径对应各自场地，未见图像溢出框。 |
| 1280 night | F01/F02完整且变冷蓝夜色，F01局部暖灯可辨；F03仅标题在底部，F03缩略图与F04–F06未入镜。 |
| 1920 day | F01–F05缩略图完整，F06仅标题，无F06缩略图。F03/F04为旧v004地形，F05水岸轮廓可辨。 |
| 1920 night | F01–F04缩略图可见；F04文字卡底部越过滚动口，F05/F06未入镜。F03/F04夜fallback确实变暗，未见错用日图。 |

滚动区外的卡片没有入镜，**不是证明产品无法滚动或布局越界**；但也不能支持代码注释`:1032`的“All six cards are captured”。F05夜图、F06昼夜图没有可亲自签认的像素证据。

更重要的是，**两张day图均尚未显示F01“已启用”、F02启用费、扩建条件等动态内容，顶部仍出现“重试保存”**；night图已有在线状态／启用费／扩建条件，卡片高度也变了。`information_shell.gd:219–225`按0.2秒门槛刷新，`:236–251`才填状态／启用文字与按钮disabled；截图夹具打开后只等3帧（`:1040`），没有等待这些业务状态／布局稳定的断言。图像事实与该时序相符，推断为day采集早于首次动态刷新；本次没有跑引擎重现原因，**不把“重试保存”可见误判为真实存档故障或新的产品回归**。post-draw同步保证绘制到达，不保证业务UI已经刷新。

**判定：P2-02路径、节点和F01/F02已看缩略图通过；完整页面视觉补证仍needs-fix。** 最小补证：等待state/details/disabled等刷新到预期稳定状态，再在同一挂载、同节点ID、同save下拍day/night对应视口；滚动补齐F05夜与F06昼夜，最好使六卡各有完整昼夜证据。应保留自然滚动与F02启用规则，不通过缩字号、提前启用F02或改产品来凑截图；不重画素材、不覆盖本轮证据。

## 4. 增量run／封存与旧证据保全

独立只读复算（未执行作者脚本）：

- final记录 `pass=true`；七个job逐项argv与exit一致，test SHA与source及交付测试一致，head均512a3c28，argv摘要／result SHA／三处计数一致。均exit0、timeout=false、result_missing=false，timeout600s。七份stderr均0 ERROR／0 SCRIPT ERROR。
- 保存时间为UTC11:48:13–11:51:29（本地19:48:13–19:51:29）。start/end tracked空，source/canary/engine/frozen gates通过。只对保存的运行来源链作确认，不称主审重跑。
- source **1847文件**，路径集合及逐文件Git blob与512a3c28一致，无缺失／额外／差异；聚合SHA=`d567b79436f1317bb2fb59f28c0d865e778e662b1a25c521603a74574d652b9c`，与final的source/runtime声明相同。
- **171/171**：所有列出文件SHA一致，缺失0／额外0；在内存按seal规则重建SHA256SUMS和SEAL，两个JSON字节均与交付相同。final已入封存；源码和process-exit等排除项明示。171不是整个run目录文件数。
- artshot 28＋ft10mshot84＝**112张运行PNG**，metadata全部arrived/synced=true、waited=0、实际PNG SHA匹配。目录另有source内4张原图，故总116；不是116张新截图。
- O当前2509个tracked文件、OM16个tracked文件逐件Git blob与ffc091f8一致；固定diff中两目录均0变化。O旧179封存再算179/179。新增E/M未覆盖旧clean run或负控。

| job | checks | failures | exit／timeout |
|---|---:|---:|---|
| art | 343 | 0 | 0／false |
| ft10m | 3,285 | 0 | 0／false |
| ft03ui | 199 | 0 | 0／false |
| ft07ui | 19,434 | 0 | 0／false |
| s | 143 | 0 | 0／false |
| artshot | 498 | 0 | 0／false |
| ft10mshot | 3,455 | 0 | 0／false |
| **合计** | **27,357** | **0** | 七job，非十job全量 |

不将本轮27,357与旧28,434混算或互相替代；h/t1b/k4f等未在本片重跑。

## 5. P3逐项落实情况与剩余说明

| 上次P3 | 本次核对 |
|---|---|
| draft bounds不可见分支 | **落实。** `ft10_12slot_runner:631–636`打开草稿、等待后显式include_draft=true；ft10m与ft10mshot各12条draft bounds PASS，matrix各12个`tour.bounds.draft.bad=[]`。这只闭合边界调用，不代替P2-01选中态。 |
| M2累计计数 | **落实。** 更正文档明确40条累计／重复标签，不再说40处独立裁切；保留旧原始M2不改。 |
| old source身份 | **落实。** 更正为`2d77199b7392709bd96d677cc79e7b390b8f753347155943ca73572a6ef60585`；旧封存内README未重写。 |
| SEAL与SUMS混淆 | **落实。** O/SEAL自身`0ba6b2d07c2f0b08ad08b9cc8eb4dedc89459aa3721764b4831c57dbdcc81f69`；O/SHA256SUMS自身`c88c6db1bad27598b61f9821c1e9720378afc50fd4aef6ca823f4e506bef6022`，独立字节核对。 |
| clip_text表述 | **落实。** 文档改为已测常态无裁切、属性仍true；不能外推100%。 |
| 负控48 ERROR | **落实。** 新更正明确旧M1–M3各48扩展加载ERROR／0 SCRIPT ERROR；新七job和M4无ERROR。 |
| 无中断限定 | **落实。** 限最终交付轮无额度中断；dirty覆盖、18:49/18:56中止未留档继续披露，不能补回消失证据。 |
| seal返回码 | **代码落实。** `E/run.py:200–212`将seal非0映射到run_exit=1，process-exit记录0/0；但该状态文件来源仍需下述说明。 |

**P3-新增说明：process-exit不是封存driver模板的逐字原始产物。** 现存`process-exit.json` note为`outside SHA256SUMS.json by design; final run exit and seal return code`，`run.py:206`生成模板却为`process-exit.json is written after sealing and is not part of SHA256SUMS.json`。因此不能只凭此文件断言其为这份driver未经改写的直接输出；且它按设计在171项之外。数值0/0与七job成功、171可复现不矛盾，**不否定封存有效**。建议执行者在新说明中交代生成／改写来源；若补外层进程exit记录应独立保存，不修改既有seal。本次能确认“文件记录0/0”和“代码会传播seal失败”，未获得独立外层shell exit原始记录。主审已单独固定该文件SHA。

文档历史措辞：81365ec4的P2表仍称fix报告／交接“保留原文”，但实际已更正；审查期间cf002f0e／4214a0f5已明确更正的是文档、保留的是旧clean证据。本项已收口。旧文件中笼统“视觉待验”不撤销上一PM实际44图有限签认，后续请引用具体范围。

## 6. P1／P2／P3结论、边界及下一步

- **P1：0项新确认。** 本片没有经济／保存／启用规则改动；不扩大为全产品无P1保证。
- **P2-01：部分通过、待补草稿选中态。** 前缀修复、主菜单四组合22类与四张U3截图通过；最小剩余见§2。
- **P2-02：部分通过、待补稳定完整视觉证据。** 同节点／路径／模型不变通过，F01/F02已看部分可签；剩余见§3。未把滚动口裁切当成产品越界，也未把缺图当成错主题。
- **P3：上次列出的8类更正均落实；保留1项process-exit来源说明。** 不为此要求重跑全量。

下一步仅增量补草稿选中态及稳定区域页／缺失缩略图视口，附固定HEAD、source/test身份、截图metadata／SHA与新的封存，保留本轮E/M/O/OM。若不改产品，复用本轮已经核实的产品身份；不得把旧测试计数搬成新执行计数。Codex再作定点验收，然后OpenCode统筹终验；本报告不安排实施、不关闭任务。

继续保留：100%历史长行裁切、F03–F06无新整图而用v004 fallback、F02玩家启用路径未由本轮交互验收、物理1920／Windows／DPI／性能／24h／首次玩家／发布权利等边界。此次图片中的150%是UI尺度，地图角标100%是地图缩放，两者不混淆。上一轮其余44图签认不重开，本次也未重审全批。

## 7. 独立双轴支持审查

按 [code-review技能](/Users/guoyong/.agents/skills/code-review/SKILL.md)由两个只读子审分别审查。两者均未参与实现、未看图、未跑Godot、未写文件；主审亲自看图并回核关键源码／结果。任务及明确diff为spec事实源，无外部Issue操作。

### Standards

`/root/p2_standards`：本片未发现新的P1/P2规范违例；旧clean/mutations固定diff为空，新171封存一致；draft bounds两个job各12条实际PASS。P3身份、累计计数、clip_text、48ERROR、中止限定均落实，seal返回码代码已修。保留1项P3来源说明：process-exit.note不同于driver模板、且排除seal，不可单凭该文件证明真实shell exit。依据R/AGENTS证据保留及规范§19／23；代码气味仅作判断，本窄diff未发现值得新增的维护性阻断。

### Spec

`/root/p2_spec`：保留1项覆盖缺口——上次退出条件要求主／草稿实际选择U3，新增测试及四张selected仅fm.menu，草稿常态审计不能替代选中态执行。前缀测量和主菜单22类四组合／M4成立；region机械路径／同节点／world seq成立；未改F02启用。draft bounds修复成立。视觉由主审判断，本报告§3的画面覆盖缺口不是子审虚构的目视结论。

双轴计数：Standards 1项P3来源说明；Spec 1项P2草稿覆盖缺口。主审另有§3的区域页实际视觉缺口；不将两轴合成评分或替代主审签认。

## 附录A：实际目视10张与SHA256

全部由主审通过图像查看工具打开原文件；以下不包含未目视的其余102张运行截图。

| # | 路径（相对E） | SHA256 |
|---:|---|---|
| 1 | `jobs/artshot/screens/menu-selected-1280x720-150-day.png` | `d6d1c0baa7e82624d24a9dce143186901d3cb676000fe326e013ae64f5a9f381` |
| 2 | `jobs/artshot/screens/menu-selected-1280x720-150-night.png` | `49251f5e535534c1126058f7b8029830a9542fe0d60fd0427a3a3683a8df0121` |
| 3 | `jobs/artshot/screens/menu-selected-1920x1080-150-day.png` | `8c4b51303e2338b2c4eff2c667abb9926a29a99b41af96f83c992ab12ccc5bfc` |
| 4 | `jobs/artshot/screens/menu-selected-1920x1080-150-night.png` | `7a328fe65f224f3499b62326739e1a431ab404ac5c2414e0ef81c25006314425` |
| 5 | `jobs/artshot/screens/thumb-region-1280x720-150-day.png` | `43b7400743af3e9aadc99f3fd6aa995336f8a5a6b439c487149afe623329282d` |
| 6 | `jobs/artshot/screens/thumb-region-1280x720-150-night.png` | `d79d7d0f4eb1c5cc384f0f7d69b80c843a926e4d855349b53a253895508fc67f` |
| 7 | `jobs/artshot/screens/thumb-region-1920x1080-150-day.png` | `7478529c9893b9fe71f2e9c490360c3c31d2461e10a7f4304d66c773310d56dc` |
| 8 | `jobs/artshot/screens/thumb-region-1920x1080-150-night.png` | `d5524b07a1bae2c4d8794d5b497bb6d79004b0900fdcaa0c97f4719a223d9c3b` |
| 9 | `jobs/ft10mshot/screens/1280x720-150-day-draft.png` | `0ae6338e49e4843afb2f4c659061c20b04f6033a03a3bbc2c63c8aae42ae2efa` |
| 10 | `jobs/ft10mshot/screens/1280x720-150-night-draft.png` | `dead3c00725fd9a606be56b3d0ba8a049f977e1c9b906ed5777f676986575ff4` |

## 附录B：关键证据SHA256

均为主审按实际字节复算。文档SHA为收尾已见的4214a0f5版本；产品／测试与增量证据仍同512a3c28／81365ec4。路径相对P。

| 路径 | SHA256 |
|---|---|
| `docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2/final-integrity.json` | `33a944fa680a139b6a5f06a36e2f1f2f38f4889d75c18e3d5d0c96fcaf6e5888` |
| `docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2/SHA256SUMS.json` | `70e31259c545ddc87f07ae19bc137f5cf0ae02ed8028094b89378fb0167f0347` |
| `docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2/SEAL.json` | `b451b245a9284c866f4d0fe629b80500998eeee9d10712788887a5202de832e1` |
| `docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2/process-exit.json` | `a097d4c2913b64c9044ca62e139fe64bf43757dfd3678ba485a2a2989371dc33` |
| `docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2/run.py` | `4c587565c0c6fe6f74208b4279fa3f3b3252364951ae4ba0d47b6872f9226175` |
| `docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2/seal.py` | `dc6ac24268aaf4a44ca496a4129fa500eb750956f6b50a844d7ad07e09b6bc63` |
| `docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2/jobs/artshot/shots.json` | `1666508eb5bb1cb7637458d26ca021f7ba078c48a9ae4f88af5c8aa5db14f03d` |
| `docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2/jobs/ft10mshot/matrix.json` | `2dc77934167b5f038c688a5a89d5087476cce1f2488f49303225492473091ad3` |
| `docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2-mutations/M4-result.json` | `b3080422afadd0219365ac5fbce777bc7d0440f653b0a13709dee793691bc490` |
| `docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2-mutations/M4-prefix-ignored.diff` | `c786aabb41fa301b4e9b109959d98dc628bc025d27b09f73af085441d180ec78` |
| `docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2-mutations/mutations.json` | `5732066a7d95f56e61ce7ccf9742d996f524b2a63a49e4c67747130373527eab` |
| `docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2-mutations/M4.stdout.txt` | `94cc667661644cd4e93f00a4ca7122f5daf761ed587fdb9e5020f35ac2f8bd5e` |
| `docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2-mutations/M4.stderr.txt` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `docs/verification/FT10-art-v2-integration-fix-p2.md` | `d4e32911d4dddeb6f9792230e895f7d7a7748cc05556b04015d50c89e02f5148` |
| `docs/verification/FT10-art-v2-integration-fix.md` | `583a658d7eb00ec4e35ef02ffb5b6d878e1d89188556a995daa7956a5275537a` |
| `docs/handoff/handoff-ft10-art-v2-integration-fix-20261026.md` | `a8078d4ef9a62c4b637c39191fdf1dc72e5c991778fbaf3abed28cd87542bfb7` |
| `src/formal/ui/build_menu.gd` | `d5989a85d577b87930fe012f4b2170ca266a15abf5c16fb1f3179832aa554f3e` |
| `tests/formal/ft10_art_runner.gd` | `a15f85c82ba7436853047669a3be25b03705cb41145f8e8ecdc5dfcc35f36114` |
| `tests/formal/ft10_12slot_runner.gd` | `3e158023ccd8a4048e918fb1621461b41a9801c1fe0ee46960276bbaa37f8733` |

### 每job来源链摘要

argv／exit／result均在171封存中；下列测试SHA与source和交付测试一致。

| job | test SHA256 | result SHA256 |
|---|---|---|
| art | `a15f85c82ba7436853047669a3be25b03705cb41145f8e8ecdc5dfcc35f36114` | `77e2c449036673b81ac57fd2b06fc62fdaa935374fc2109b4b2b4fedbdadbef8` |
| ft10m | `3e158023ccd8a4048e918fb1621461b41a9801c1fe0ee46960276bbaa37f8733` | `f40efaef704eea2c31ea88e86e18ffddfde00883e24a365213c4482ee505ef8d` |
| ft03ui | `a87c2c8a4ed94652640b934d7569635ff1ef085133cd6a2989bfac0202ef179a` | `f423146968f909995b2369aaf1a2411f6f1860fa662e4688cc25d8bc4837dc2a` |
| ft07ui | `cd9277196db32e4342ccfc0aba7826f7e323af9e46aa76f1e1a798d78cb83766` | `4bb96f90d228a311980c10fab93b590691ba4cc8f2edb2e5d218b27ac514e5b9` |
| s | `7523241e498fbddb8b6b632ff209941055ac2edfa89281628b8eaf3978b45512` | `c12fa24593d7e7d49090a39c8ef41bf1197cc2781bf0f784f57c257d56a09398` |
| artshot | `a15f85c82ba7436853047669a3be25b03705cb41145f8e8ecdc5dfcc35f36114` | `65e9ba905e2730037ccb0a9583313371d1b6db6434f1dfe7fbfeb6fb16aaa2b3` |
| ft10mshot | `3e158023ccd8a4048e918fb1621461b41a9801c1fe0ee46960276bbaa37f8733` | `f03ee31f2db83273353e559ed266474a9c854320f4750872b86ab49b9aff4810` |

本次为定点复验结果通知，无需用户重新确认只读审查授权。剩余补证由执行者推进；本报告未代执行者补关键内容或自验。
