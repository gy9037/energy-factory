# FT-10 美术 v2：P2b 非作者定点复验

日期：2026-10-26（UTC+08）。主审：Codex，非产品／素材／测试执行者。

**结论：pass（仅 P2-01／P2-02 定点范围）。** 草稿菜单真实选中 U1/U2/U3 的字形／状态／容器证据补齐；区域页已等待动态刷新，F01–F06 昼夜缩略图在本组图中都有实际视觉覆盖，特别是此前缺失的 F05 夜与 F06 昼夜。新四 job **7,667/0**、封存 **163/163** 成立，旧 clean/P2 run 及各 mutations 未改。前两项 P2 可在本切片收口；旧 P2 process-exit 来源说明仍作为非阻断 P3 保留，不借本轮通过掩盖历史缺口。

本次亲自打开 **16 个 PNG 文件**（4 draft-selected＋12 region；其中1920 mid/bottom昼夜各重复一视口，合计14种不同文件字节），未重审整批。仅新增本报告；未运行 Godot、作者run/seal/prepare或导入器，未改产品／测试／任务／素材／任何证据。只读辅助计算在临时目录，无 commit／PR／push／merge。没有补做执行内容，不自验，不关闭 FT-10/M2，不替代统筹终验或合并批准。

## 1. 固定对象与版本

| 别名 | 路径 |
|---|---|
| R | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle` |
| P | `R/product/energy-factory-art-p2-r2` |
| E | `P/docs/verification/evidence/ft10/run-20261026T1224Z-artv2-fix-p2b` |
| O | `P/docs/verification/evidence/ft10/run-20261026T1042Z-artv2-fix` |
| Q | `P/docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2` |

别名递归展开为绝对路径；O/Q各自的`-mutations`同级目录也在保全范围。

- 基线：上一PM复验 `R/research/2026-10-26-FT10-art-v2-integration-pm-p2-recheck.md`，上次交付docs到`4214a0f5`。
- 测试／run HEAD：`2dc634a85204d99d80ae1ec477486548a2af6bec`；指定docs：`1c4724380c0d4ff47a76b7b19cd7e696d798eeeb`。
- 固定diff：`git diff 4214a0f5...1c472438`。非docs变化仅`tests/formal/ft10_art_runner.gd`与`tests/formal/ft10_12slot_runner.gd`；src、assets、content、project.godot及经济／schema／save／设置持久化等保护区 **0 diff**。
- 开始时HEAD已为`765fd9d67ac4103c2a6d7ad3b9cfdaff8f0269c5`，只删除P2报告§8的“171?”残留；后续`cb81ee87d9ff2a82474cd7d27620ba2c8f6d26b9`仅在fix报告／交接添加P2b入口。已读这两次docs差异，不把它们当产品或证据变化。核对时tracked status为空。
- 已读更新P2报告／P2交接及相关fix文档、任务与当前阶段；沿用已读R/P执行规则、锁定规范§19/23等、协作补充及需求地图。本轮是已有授权的验证循环，不进行阶段迁移。

“已验证”＝本次源码／原始结果／字节复算／亲自看图支持；保存的执行链不是主审重新运行。未验边界单列。

## 2. P2-01 草稿选中态：通过

`P/tests/formal/ft10_12slot_runner.gd:415–459`新增`draft_selected_audit`，`:694`在layout仍打开且help关闭后调用，操作对象确为`fm.layout_dlg.dmenu`，不再用主菜单代替：

1. 实际触发U1→U2→U3按钮pressed信号，每次等待一帧，检查真实选中行的`▶ `、完整name/price/cells文本、tooltip、FOCUS_NONE、当前主题图标及字体字形宽度≤按钮可用宽度。
2. 比较草稿菜单宽度与`required_width()`，选中U3后滚到可见位置，再做`bounds_audit(..., true)`；最后结束BUILD状态，避免污染后续测试。
3. 125/150 × day/night ×1280/1920共8组合；ft10m与ft10mshot各8个matrix记录均为`pressed=[U1,U2,U3]`、`bad=[]`、`bounds.bad=[]`。每job的文字／宽度／容器共24条结果全通过。100%分支明确跳过，不冒称修复历史裁切。
4. 1280/1920@150 day/night四张draft-selected均记录selected=U3、menu_width=460、arrived/synced=true、waited=0，PNG SHA与metadata相同。

**主审视觉签认：**四张均看见完整“▶ U3 工业供电接入站 2800 C · 6 格”，图标、前缀、价格与最后“格”都在菜单内。1920图还可见U1/U2常态行；1280图U3被滚至上部。草稿地图仍可见，右侧列留在弹窗内，底部“草稿已按当前场地布局初始化（预览，未应用）”、结束建造及关闭入口未越界。

右侧说明在滚动口边缘有部分行被遮，且半透明草稿仍透出底层文字；这是之前已记录的滚动／透明背景边界，不签成全UI无任何裁切／叠字，也不把它新增为本片前缀问题。主菜单22类／M4已在上一轮通过，本轮产品实现未变，不重复重审负控。

**退出条件已满足：**此前缺少的草稿真实选择、125/150昼夜字形与容器断言、1280@150昼夜最长行图片均有直接证据；额外1920图也已目视。

## 3. P2-02 稳定区域页及六场昼夜缩略图：通过

### 稳定状态、节点与主题

`P/tests/formal/ft10_art_runner.gd:1034–1153`每尺寸只挂载一次；`_wait_info_stable`先等待0.25秒，再在至多30帧内等待`_region_left==0`，最后断言`[_dirty,_region_left]==[false,0]`。两个尺寸day/night共4次稳定断言通过，不再以仅等3帧代替业务刷新。

初次day截图前检查：retry_save不可见、F01 details含“已启用”、F02 details含“启用费”和“扩建顺序”、F02-E1 disabled、F01-E1 enabled。两尺寸均PASS；night再次稳定且retry不可见。按钮程序断言为E1代表项；主审top图还看见F01两项扩建按钮正常、F02三项灰显，与未改动的信息页按场地enabled设置各按钮的源码一致。没有宣称完成F02实际购买／启用交互验收。

12张region来自两次挂载，每尺寸6张（day/night的top/mid/bottom），各组save路径与六节点ID完全相同；每张scale=150，PNG SHA匹配。top/bottom共8条记录`retry_visible=false`；mid未重复存该字段，来自同一次已稳定页面且目视无“重试保存”，不能写成12条metadata都显式含retry字段。

| 尺寸 | 共用F01→F06节点ID | day/night滚动位置 |
|---|---|---|
| 1280×720 | 727460088627、727879519050、729053924197、731671169922、732208040860、732744911798 | top=0、mid=835、bottom=1106 |
| 1920×1080 | 793679760364、794099190787、795273595934、797890841659、798427712597、798964583535 | top=0、mid=556、bottom=556 |

路径逐字段核对：F01/F02分别为`fields/F01-v006/F01-whole-{day,night}.png`、`fields/F02-v009/F02-whole-{day,night}.png`；F03–F06 whole为空，meadow/rock/grass分别为对应`*-{day,night}-v004.svg`。并非仅检查一个night meadow后缀。同节点切主题及world JSON/seq不变断言通过；没有产品／启用逻辑变化。

**world/save边界：**本轮证明同save根目录、模型JSON/seq在截图与主题切换期间未变化；没有独立磁盘写监控，不外推为所有磁盘字节绝对无写入，也没有测试F02真实启用事务。

### 亲自目视范围与结果

| 尺寸／位置（昼夜各看） | 实际看到的内容 |
|---|---|
| 1280 top | F01/F02缩略图完整，F01已启用、F02启用费2000C、扩建顺序文字已填；F02扩建按钮灰显；在线状态存在，retry不存在。F03仅标题出现在底端，不把它计成该尺寸F03缩略图已看。 |
| 1280 mid | F04/F05缩略图完整；F04标题在上滚动口有裁切，但场地图形及F05卡片可见。F05夜fallback的水岸边界与日图相同、配色变暗。 |
| 1280 bottom | F05/F06缩略图完整，F06河道与两岸轮廓可辨；F06昼夜均已实际看见。文字自然换行，未见缩略图越框或横向丢边。 |
| 1920 top | F01–F04缩略图可见，F03昼夜完整，动态状态／启用文字与1280一致；F04卡底超出滚动口属于滚动显示。 |
| 1920 mid / bottom | F03–F06缩略图完整；F04/F05/F06标题、费用和扩建文字可见。mid被滚动上限限制到bottom，因此这两文件各主题像素相同，是重复视口，不是三种独立位置。 |

**视觉结论：**这组图合并覆盖F01–F06昼夜，补齐F05夜与F06昼夜；F01/F02整图缩略图与其场地身份相符，F03–F06保持旧v004 fallback，未见错主题、目标图形裁切／越框或上轮day未刷新状态。中文启用费／扩建条件等动态文字已出现，day/night同视口布局与状态相符。“实绩：待统计”在无latest_step时为已有正常文案，不当作未完成刷新；`_region_left==0`亦有断言支持。

**范围限定：**本轮不声称1280三个视口单独覆盖六场——其F03缩略图未入镜，F03的直接视觉支持来自1920 top/mid。联合图组满足本次补证目标；不由此证明全分辨率／全滚动位置均已目视。滚动口边缘截去部分卡片文字，不等于整个页面布局越界。

## 4. 四job来源链、163封存和旧证据保全

主审独立读取argv/exit/result/log/final，计算SHA与Git blob，不运行交付脚本。

| job | checks | failures | exit／timeout |
|---|---:|---:|---|
| art | 343 | 0 | 0／false |
| ft10m | 3,309 | 0 | 0／false |
| artshot | 528 | 0 | 0／false |
| ft10mshot | 3,487 | 0 | 0／false |
| **合计** | **7,667** | **0** | 四个定向job |

- 四job的HEAD均2dc634a8，argv与exit argv一致，argv摘要、test SHA、result SHA及计数在各记录间一致；test与source及当前交付测试相同。均timeout_s=600、result_missing=false，stderr为空，无ERROR／SCRIPT ERROR。
- 保存执行时间为UTC12:25:27–12:26:45（本地20:25:27–20:26:45），start/end tracked空，final pass=true，source／保护区／canary／engine gates均通过。计数不与旧27,357或28,434混算。
- source1847文件的路径集合、逐文件Git blob均匹配2dc634a8，0缺失／额外／字节差异；聚合SHA `ed4635a13a471c0a67c8fe7afddb4a50253971dd0ba1e2c5a98850a0a2c1d0fc`与final source/runtime记录一致。
- **163/163封存**逐项匹配、0缺失／额外。按seal同一排除规则在内存重建SHA256SUMS与SEAL，字节均完全一致。final被纳入，run.py先写final再seal，seal不改final；没有执行会写文件的封存脚本。
- artshot36＋ft10mshot88＝**124张运行PNG**，全部metadata arrived/synced=true、waited=0，PNG SHA逐件吻合；加source内4张原图为128 PNG。主审只目视其中16文件，余108运行图只核metadata与SHA。
- `run.py:198–210`将seal非0传播为run非0；本轮process-exit记录run_exit=0、seal_returncode=0，note与封存driver模板一致。本状态文件明确排除163项，并单列SHA；“记录0/0与代码分支一致”不扩大为主审观察过外层OS进程退出。

旧证据独立保全核对（以4214a0f5的Git对象为基准）：

| 目录 | 原tracked文件数 | 当前逐件Git blob差异 | 旧封存重算 |
|---|---:|---:|---|
| O clean | 2509 | 0 | 179/179 |
| O-mutations | 16 | 0 | 原始16文件均未改 |
| Q P2 | 2353 | 0 | 171/171 |
| Q-mutations（M4） | 6 | 0 | 原始6文件均未改 |

四目录在固定diff均0变化。增量E独立保存，没有覆盖旧clean、旧P2或其负控。src/assets/content/project.godot在本轮0diff，未改变F02启用、经济、五JSON、schema、save store或素材。测试修复不会被描述为产品逻辑又发生变化。

## 5. P1／P2／P3与原有边界

- **P1：本次定点范围0项新确认。** 不外推为全产品无P1。
- **P2-01：通过。** 前轮通过的主菜单／真实前缀实现加上本轮草稿执行与视觉证据，退出条件闭合。
- **P2-02：通过。** 稳定态、同节点／同save、主题路径与联合六场昼夜视觉证据闭合。图片正常滚动裁切及1280 F03未入镜限制已明示，不称所有组合全覆盖。
- **P3：保留1项旧来源说明，非本轮阻断。** Q/process-exit的note不同于旧driver模板，生成／改写来源仍未在作者更新报告／交接解释；本轮新process-exit一致不能倒推旧文件来源已证实。旧P3已在上一PM报告记明，本次继续保留，未凭其否定有效的旧171项或新163项封存。

此前P3口径保持一致：draft bounds是在打开草稿后调用；M2为累计40条而非40处独立裁切；旧source为2d77199b…；旧SEAL自身0ba6b2d0…与SUMS c88c6db1…区分；clip_text仍true，仅已测状态无裁切；旧M1–M3各48扩展ERROR、clean／新run零错误；dirty覆盖及18:49/18:56中止未归档继续披露，“无中断”只限最终交付轮；seal返回码已传播。当前P2报告§5与fix文档保留这些说明。本轮没有以“最后一轮”要求替代证据判断。

100%历史菜单长行裁切、草稿透明背景叠字、F03–F06未接新整图、F02玩家启用路径、物理1920／Windows／DPI／性能／24h／首次玩家／发行权利等仍沿原有限验收边界，不因本轮pass自动关闭。图中150%为UI尺度，地图的100%角标为地图缩放，勿混为系统DPI。

下一步可交OpenCode统筹终验本切片，携带本报告与保留P3；无需为本次两个P2再重跑无关整批。任务状态、整体FT-10/M2完成、用户当前SHA批准与合并均不由本报告代办。

## 6. 支持性独立双轴审查

沿用 [code-review技能](/Users/guoyong/.agents/skills/code-review/SKILL.md) 两轴，均只读、未参与实现、未看图、未跑Godot、未写文件；主审另亲自看图与核原始证据。

### Standards

`/root/p2_standards`：本轮没有新增P1/P2硬规范违例。tests-only、保护区0diff、163封存与source1847 Git对象、四job来源链、旧179/171保全符合R/AGENTS及规范§19/23。新process-exit模板一致且seal返回码传播；旧Q/process-exit来源说明仍保留P3。后续765fd9d6只删报告“171?”，非证据变化。启发式代码气味未发现本窄范围需新增的维护性阻断。

### Spec

`/root/p2_spec`：机械退出条件已落实，无新P1/P2缺项。草稿8组合每job24条glyph/width/container通过，4selected身份匹配；稳定区域页四次dirty/left断言、day动态文字与E1按钮状态、12张同节点／save／主题路径均成立。1920 mid=bottom应明示，world/save JSON+seq不等于磁盘监控；视觉由主审确认。

双轴计数：Standards新增硬违例0、保留旧P3来源说明1；Spec阻断0。两轴分别保留，不合成评分；主审视觉范围见§2–3。

## 附录A：实际打开16张PNG的路径与SHA256

路径相对E。每一行均实际打开；重复字节不计为新的视觉场景。

| # | 路径 | SHA256 |
|---:|---|---|
| 1 | `jobs/ft10mshot/screens/1280x720-150-day-draft-selected.png` | `3c5126f6afa812612b1610df599013c15043e82a576b346f493440fc1171e02c` |
| 2 | `jobs/ft10mshot/screens/1280x720-150-night-draft-selected.png` | `9b9a4bb756bdf1831eeeb3433e026ea6401061067df6bca0e572a4f1b0c19e3b` |
| 3 | `jobs/ft10mshot/screens/1920x1080-150-day-draft-selected.png` | `e428f030b7a9fc6af8e32ccc245133f772a070c3751d24bf814a0f27351da481` |
| 4 | `jobs/ft10mshot/screens/1920x1080-150-night-draft-selected.png` | `4e34130f49e34d1276c8d2806007bfe13b71aa41911fa682e29fd6a4b12c28d1` |
| 5 | `jobs/artshot/screens/thumb-region-1280x720-150-day-top.png` | `88eba65a5c93e8b7a7db4f54978c6a60e01ef56b4f963271d95afcb8f42da42a` |
| 6 | `jobs/artshot/screens/thumb-region-1280x720-150-day-mid.png` | `38c3e3bc9e4264b607d6c51e7b7752578817e465161538240c80804110fa9510` |
| 7 | `jobs/artshot/screens/thumb-region-1280x720-150-day-bottom.png` | `57e0bffbb977d78d80ab042443c066fbf47f64763753927859f6abb913c34e5a` |
| 8 | `jobs/artshot/screens/thumb-region-1280x720-150-night-top.png` | `d79d7d0f4eb1c5cc384f0f7d69b80c843a926e4d855349b53a253895508fc67f` |
| 9 | `jobs/artshot/screens/thumb-region-1280x720-150-night-mid.png` | `aa56d04171a1ca0d032f95403e5c112674a8a692ebd51334fbb6070e37f09442` |
| 10 | `jobs/artshot/screens/thumb-region-1280x720-150-night-bottom.png` | `89de17482689de2012838fdbbb33140cfd780c151938c8c9d1a8f4daee6635fb` |
| 11 | `jobs/artshot/screens/thumb-region-1920x1080-150-day-top.png` | `467de2d50907c4308752eb56bed18cd2b3b2fca2b51341f2a2a89417ca3a1500` |
| 12 | `jobs/artshot/screens/thumb-region-1920x1080-150-day-mid.png` | `6149445c5774a6dff788090dbaf1200b090be66d629fd88c8861d349a8a73ea6` |
| 13 | `jobs/artshot/screens/thumb-region-1920x1080-150-day-bottom.png` | `6149445c5774a6dff788090dbaf1200b090be66d629fd88c8861d349a8a73ea6` |
| 14 | `jobs/artshot/screens/thumb-region-1920x1080-150-night-top.png` | `d5524b07a1bae2c4d8794d5b497bb6d79004b0900fdcaa0c97f4719a223d9c3b` |
| 15 | `jobs/artshot/screens/thumb-region-1920x1080-150-night-mid.png` | `291510141d7a02783cf885ecb38c6bafb19850979e32d5cbdf87f2437d658aec` |
| 16 | `jobs/artshot/screens/thumb-region-1920x1080-150-night-bottom.png` | `291510141d7a02783cf885ecb38c6bafb19850979e32d5cbdf87f2437d658aec` |

## 附录B：关键证据SHA256

路径相对P；文档为收尾已见版本，测试和E证据仍绑定2dc634a8／1c472438。

| 路径 | SHA256 |
|---|---|
| `docs/verification/evidence/ft10/run-20261026T1224Z-artv2-fix-p2b/final-integrity.json` | `c24745babafd0fcb707376dcfadefa8f1ae4d8f2f8e16423d19b91b36be7db40` |
| `docs/verification/evidence/ft10/run-20261026T1224Z-artv2-fix-p2b/SHA256SUMS.json` | `d6c15c18ad3dcf2d3722f5cd4d909c152050fcc72462bb8d71c9eab26e9d16fc` |
| `docs/verification/evidence/ft10/run-20261026T1224Z-artv2-fix-p2b/SEAL.json` | `f968a3bce4df0e8c2fbd275b6f138d0b2b258fb72648c47eb3ec89dde138f999` |
| `docs/verification/evidence/ft10/run-20261026T1224Z-artv2-fix-p2b/process-exit.json` | `fc81e05fbf81841380ecbeb17c597668d26022c2f335745707f525caf7264a4c` |
| `docs/verification/evidence/ft10/run-20261026T1224Z-artv2-fix-p2b/run.py` | `0ad63ede917242a42280d1728e80bdeeea4d9e47ac84ad781f24a57b9904aeba` |
| `docs/verification/evidence/ft10/run-20261026T1224Z-artv2-fix-p2b/seal.py` | `dc6ac24268aaf4a44ca496a4129fa500eb750956f6b50a844d7ad07e09b6bc63` |
| `docs/verification/evidence/ft10/run-20261026T1224Z-artv2-fix-p2b/jobs/artshot/shots.json` | `c051463c6f8301184db5fffb27935d392f28acb6387c293fab3529475dcb4869` |
| `docs/verification/evidence/ft10/run-20261026T1224Z-artv2-fix-p2b/jobs/ft10mshot/matrix.json` | `3d4f685dd064b839d8fd0d3acf6c0f8969f01949135837b13838392fc583497c` |
| `tests/formal/ft10_art_runner.gd` | `267d631f990c92ea6489edad596f32333af6a51fad0b9f7e72290ebdf2f1de0e` |
| `tests/formal/ft10_12slot_runner.gd` | `f8dcf82ab5e44f70f832e8c8c1f155786a70f5e9fb05e7109e15c68478ff47f6` |
| `docs/verification/FT10-art-v2-integration-fix-p2.md` | `75f647368ec1e7d2c8e0fdc5f6489795452ce1791d06ee6722406a5e9100fbfb` |
| `docs/handoff/handoff-ft10-art-v2-integration-fix-p2-20261026.md` | `73a3fab60177c08fbd32475a90822e95384b67287fa4ae4b03c095028de4c816` |

### 四job来源链摘要

| job | test SHA256 | result SHA256 |
|---|---|---|
| art | `267d631f990c92ea6489edad596f32333af6a51fad0b9f7e72290ebdf2f1de0e` | `80e53498fcf06d51ef1d72167a66300dcac69c9165ba5eee648b290dcb82dc88` |
| ft10m | `f8dcf82ab5e44f70f832e8c8c1f155786a70f5e9fb05e7109e15c68478ff47f6` | `d983caab6f98557b72e40401e12a4d98f6503f68b1bab4cbedad95a5d03529ce` |
| artshot | `267d631f990c92ea6489edad596f32333af6a51fad0b9f7e72290ebdf2f1de0e` | `974b91fb74a5199c8b7879d3397abf4d02067e6bd86d08bc92172166b56bd666` |
| ft10mshot | `f8dcf82ab5e44f70f832e8c8c1f155786a70f5e9fb05e7109e15c68478ff47f6` | `b82d441b0904b66f384ef2dffce72ed6b02740bea19ac8504659e14e3c03e210` |

本次为完成通知，无需回复；产品定点结果pass，协作结果为非作者只读验收与实际视觉签认，统筹终验仍由统筹者完成。
