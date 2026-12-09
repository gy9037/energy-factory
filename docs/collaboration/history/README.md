# Reactor Idle Idea Lab 与协作试点

> 2026-11-06T09:33:32.131262+08:00 最新接力：run980原ps已09:30:11实际exit0，旧等待解除但历史保留。A3 batch06新增60图56FAIL4PARTIAL，累计460图219FAIL241PARTIAL0PASS；335处引用hash重算零失配（含固定源码引用，不等于335张新增图）。三新确认/恢复界面差异已入原队列，尚未本人接收实施。Claude r2已交review、40纯Python控制通过，原独审09:31:40本人已接受并实际开工；未自签工具或产品通过。原设计render另账仍待原返回；旧GPT不唤醒、不重启已取消引擎申请。全部门槛/21:02–21:30及后续等待保留。

> 2026-11-06T09:31:51.200922+08:00 F01接续：Claude r2已09:30:29实际交review，40纯Python控制全部期望满足；旧11631件仅compare_semantics.py变化，产品95fb定点tracked/cached空。原release_gate_audit已实际发送r2独审任务，尚待本人接受。新四项C2已由Claude本批实际Read并本人确认收到；原设计仍未收到新项，不混记。工具层进展不关闭原生/性能/视觉/任何发布门槛。

> 2026-11-06T09:24:09.448804+08:00 run1007最新：A3 batch05已实核60路径，26旧图仅引用、34新增26FAIL8PARTIAL，累计400图163FAIL237PARTIAL0PASS。STATE-BANNER/封锁卡背景/时钟split/设备列表标题已补入原队列；原设计未实收新项。F01 R1已独审封存+统筹限定接收原缺口修正，固定基线/公共观察锚定与生成物分类仍开。Claude r2已实际启动并本人接受（claude-opus-5-5 / f2367e5c-2af6-46da-9ba3-819237f8fe3d），正在仅隔离工具返修，未交付。旧GPT已取消不唤醒，无引擎。所有FAIL/发布门槛和历史等待保留。

> 2026-11-06T09:16:10.157588+08:00 run1006当前：A3 batch03累计306图121FAIL185PARTIAL0PASS，新增fit→build灰边及A03异常路径裁切已核8图hash并纳入原设计/Claude后续队列，设计尚未实收新项。Claude F01修正09:14:38实际交review，model claude-opus-5-5/session4647e361-7e37-4a9b-9c58-8d2d48b47963；root实际跑32合成控制全部期望满足，旧red保留，7445旧件仅比较器变化，产品HEAD95fb定点空diff。原release_gate_audit已实际接续独立审，尚待本人接受/结论。原引擎取消不重启；全部发布门槛与历史延迟保留。

> 2026-11-06T08:56:35.994100+08:00 执行通道交接已实收：Claude `claude-opus-5-5` / session `64ed1b8d-c66b-4804-a7b7-ff4781ab0ffe` 于2026-11-06T08:55:51.396906+08:00返回 accepted=true，11次Read实际结果已核；认证API Key/firstParty，一次调用成功不等于余额或订阅已核。原GPT请求08:42:02.722已用户取消，旧执行者停止。WIP7445件完整封存。只读批已结束，没有后台实现或引擎运行；新任唯一执行者为Claude，下一批按原任务处理隔离比较器F01，原A3/设计不重派。证据 research/2026-11-06-claude-executor-handoff/coordinator-acceptance-verification.json。全部失败/发布门槛/延迟保留。

> 2026-11-06T08:54:56.727905+08:00 当前执行权更换：用户指定Claude优先、实际限额后显式OpenAI API后备。原Codex执行者已08:42:02.722被用户中止，call_e306385e978341408f5d31f0e2ca856d返回aborted by user；不得恢复旧请求。7445文件WIP已全量封存/逐件hash核符，见research/2026-11-06-claude-executor-handoff/wip-manifest.json。Claude首次静态接管请求网络EPERM/零生成；独立获批的只读网络重试进行中，尚未接收，不将CLI启动算交接成功。A3累计250图105FAIL145PARTIAL0PASS，所有门槛保留。

> **2026-11-06 08:35 当前：原A3静态继续，新确定文案/坐标差异已入原返修队列。** C2-A03-LEVEL-TEXT扩36图，固定源码/测试仍L0与锁定等级{n}不符；另C2-SHELL-125-Y六图y7对照y8。root核hash及源/规范，未改产品。后续实读60条新批次账40FAIL20PARTIAL，累计193路径92FAIL101PARTIAL0PASS；非整项审查完成/通过。原执行者/原设计两补充队列仍未实际送达（原审批未返），不重复派工；run980另账，原生补验继续排队。HEAD95fb/定点空diff，所有旧FAIL、发布门槛和历史延迟保留。证据logs/patrol-relay-ack-20261106-run1004.json；以下历史快照。


> **2026-11-06 08:22 当前：原A3已08:20:58本人接受剩余静态复验，实际开工证据已核。** 新133图检查点52FAIL/81PARTIAL/0PASS及全部hash已实读复算；后续按G4/E8/r0/B04优先分批≤64推进，旧133账保留。batch05独审已交并获统筹限定证据复核，B05-F01样式/B05-F02取证及DEV视口取舍待原设计修订，几何不批准接产品；原设计08:20仍在render.mjs审批页，补充消息未发送。原执行者baseline-import-r1及设计/run980原请求分别无匹配返回，未重跑/代批；原生补验继续排队。HEAD95fb/定点空diff，32FAIL/C2P1P2/旧538FAIL/原生未验/发布门槛与历史延迟保留。证据logs/patrol-relay-ack-20261106-run1003.json；以下为历史快照。


> **2026-11-06 08:05 当前：R9g13已接受接续，但原运行请求待用户审批，尚未启动。** 07:54:20 baseline-import-r1升级请求无匹配返回，jobs/窗口/进程产物均无；08:04实际UI为Needs attention审批页，完整静态报告接续消息blocked-not-sent，未输入/代批/重跑。设计06:59 render请求及run980原ps请求分别仍未返。A3继续静态逐图；原生补验者07:56静态准备已交、实际原生0，待R9g13本人释放及新窗口授权。原设计batch05独立静态预审08:05已本人接受并开工，不替PNG验收。HEAD95fb/定点空diff，所有FAIL/发布门槛/历史延迟保留。证据logs/patrol-relay-ack-20261106-run1002.json；以下为历史快照。


> **2026-11-06 07:52 当前：原执行者R9g13已07:51:26本人接受运行接续，产品仍needs-fix。** A3启动已07:39:10返回/PID1637，07:42:30本人退出释放；CUA native pipe失败、真实输入0、残留writer.lock保留不复用，原生未验，不能再报启动审批未返。A3继续实际逐图，新C2-DEV-SHARED-ACTION P1与C2-OPS-MONEY-VISIBILITY P1/P2已实核并交原执行者定位、列入原设计几何队列；32FAIL及旧538FAIL保留。R9g13接续07:50:16实际送达，07:51:26本人接受，需本人新核窗后引擎运行；独立静态审07:50:15已接受并开工。原设计06:59:11 render.mjs升级请求无匹配返回/0新PNG，未重复启动或代批。HEAD95fb/定点空diff，所有发布门槛与历史延迟保留。证据logs/patrol-relay-ack-20261106-run1001.json；以下为历史快照。


> **2026-11-06 06:55 当前：原三会话已实际接续并本人接受，产品仍needs-fix。** 原A3新95fb/capture2复验06:52:43接受静态开工；原设计补图/32项几何候选06:52:20接受；原唯一执行者R9g13于06:54:01接受静态准备。原三条消息分别06:50:57/06:51:46/06:52:33送达，root已逐字核原rollout及本人回执，不再报prepared未发送。root自身CUA仍失败，临时传递助手原生通道可用并受控传递，非第二统筹/实现者。下一原生优先原A3，须本人新核并领有界窗口；R9g13保持静态等待协调。固定95fb，suite68781/0不盖32定向FAIL；旧538FAIL/新包原生未验与所有发布门槛保持。证据logs/coordinator-run997-acceptance-readback.json，历史阻塞与延迟保留。下方为历史快照。


> **2026-11-06 00:37 当前：R9g11新固定95fbad8f部分review，仍needs-fix。** 完整suite68781/0；定向2059/32 FAIL（16LAY长名+16DEV首屏），几何候选待原设计/独立审，不被suite绿覆盖。新A0112/0，旧12/3保留；统筹新核3154封存和13候选checksum全符。原执行者00:19:55本人释放GUI，旧审批已返回，不再报等待。既有非实施release_gate_audit00:34:04接受的新版本静态审已交，统筹全文读取并限定复核证据链（45933801…），不替A3第一验收；原A3/设计补图与几何/R9g13更新输入仍未送达，本统筹CUA重试仍失败。最新接续tasks/COORDINATOR-RUN972-READY-MESSAGES.md，回执logs/patrol-relay-ack-20261106-run972.json。旧538图FAIL/原OSUNKNOWN/新包独立原生未验及全部发布门槛/历史延迟保留；未达上线标准。下方为历史快照。


> **2026-11-05 18:24 当前：R9g12新固定ae3d14c8交review，产品仍needs-fix。** 完整suite68454/0、新包/475封存件及13候选hash已实核；后台返回未验证，旧A3 OS UNKNOWN/538图FAIL保留。原执行者18:03已接续R9g11，原启动升级请求尚无返回，不重复运行/代批。既有独立审查者18:19:30本人接受R9g12静态专项，18:29统筹已实读正式报告并限定复核通过FT07差额/118边界/封存链；不替原A3原生验收。原A3新固定包任务、原设计补图、R9g13已具体化但未送达：本轮root与审查者电脑控制宿主均失败，非GUI占用等待，已请求恢复连接或人工转发。R9d8四批86合同独立审与统筹限定复核通过，0新增整页PNG，80缺图+16terrain未关。全部发布门槛与历史延迟保留，不Ready、不发布。 详tasks/COORDINATOR-TAKEOVER-20261104-1910.md及COORDINATOR-RUN947-READY-MESSAGES.md；下方保留历史快照。

> **2026-11-05 15:25 当前：产品 needs-fix，未达上线标准。** R9g10已15:22:14封存review/本人释放GUI；真实off8/off24为13.311/13.442秒，quiet补测14.016秒，3秒目标仍FAIL。独立审查者15:18:26本人接受，已核196项封存hash，正式结论待交。原设计R9d8于15:15:30本人接受并静态开工；原唯一执行者15:16:57接受R9g12→R9g11，15:22:27声明开始R9g12，尚未有新固定源码/通过交付，不把排队当完成。R9g8/R9g9已独立静态审并获统筹限定复核；字体3墨迹失败/327压力、原A3 OS触发UNKNOWN及A3 538图FAIL/矩阵PARTIAL保留。所有用户批准、Windows实跑、英文、性能、真人首玩、公证等门槛仍开放，无push/PR/merge/发布。旧审批等待已解除，历史延迟和界面操作重叠已保留。 详 tasks/COORDINATOR-TAKEOVER-20261104-1910.md；下方均按各时间点理解。

> **2026-11-05 15:09 当前：A3完整538图交FAIL，产品仍needs-fix。** 主192及专项/矩阵已交，全部538图hash统筹重算一致；53PASS/126FAIL/358PARTIAL/1blocked。R9g9机制重放已review，原A3 OS触发UNKNOWN；R9g8隔离字体已review，新单层0失轴/0minimum高失败但3墨迹越框和327压力保留，既有非实施者已本人接受独立审。R9g10已15:02:56本人启动性能诊断，窗口未交回，追加细分profile命令请求待返回。R9d8设计分批和R9g11五项确定UI/证据返修已准备，尚未实际发/接受，GUI前重查发现R9g10新占用而未操作。旧10:09CUA及字体封存等待已解除，不再报旧阻塞。全部用户批准和发布门槛保持，未达上线标准。 详[检查点](tasks/COORDINATOR-TAKEOVER-20261104-1910.md)。下方为历史快照。

> **2026-11-05 10:11 更新：R9g9 已实际原生运行，旧启动审批等待已解除。** 第一轮启动身份不符不算复验，第二轮延时首击成功仅为单样本，原A3首击P1/场景P2仍开放；当前原执行者独占诊断GUI，未本人释放。R9g8/R9g10已接受排队。A3静态审至84/192（37PASS/12FAIL/34PARTIAL/1blocked）；另独立审查者已本人接受静态设计参考缺口审计，原设计R9d8尚prepared未发送。统筹自身两次Orca操作时间与潜在干扰已保留，不擅归因。详[检查点](tasks/COORDINATOR-TAKEOVER-20261104-1910.md)。仍未达上线标准；下方均为历史快照。

> **2026-11-05 09:52 当前：原唯一执行者已09:49:07实际接受接续。** R9g9首击P1及场景身份P2定位已静态开工，R9g8字体、R9g10性能accepted-queued；不再报prepared。A3已09:40:55本人释放GUI并继续独立静态审，24/192（9PASS/4FAIL/10PARTIAL/1blocked）未全通过。原执行者09:50:27原生诊断启动的沙箱升级请求尚无匹配返回，不计已运行；旧A3宽屏审批阻塞已解除。run913通知/实际投递/本人接受与P2任务hash均核，详[检查点](tasks/COORDINATOR-TAKEOVER-20261104-1910.md)。所有发布门槛保留，未达上线标准；下方为历史快照。


> **2026-11-05 09:24 最新：新包原生首击P1仍未通过。** 原A3已实际运行，首次未建造/重选成功，原因未知；首轮已关闭，第二轮1920夜间启动的沙箱升级请求尚无返回，GUI尚未本人交回。统筹已准备原执行者R9g9首击定位（优先）→R9g8字体→R9g10性能，尚未发送/接受，待安全交回后实际接续。字体R9d7仅静态隔离续测设计已独立审+统筹限定接受，产品字体未换；性能约14s、Windows仅导出及其他发布门槛保留。详[当前检查点](tasks/COORDINATOR-TAKEOVER-20261104-1910.md)。以下均为历史快照。


> **2026-11-05 09:09 当前：R9g6新固定源9965ab3f、HEAD f1e1ae23已交review，未达上线标准。** 原A3已09:07:21本人接受新192图/矩阵/包及原生独立复验，09:08领取约30分钟GUI；原设计09:06:26接受字体定点处理。R9g7隔离实验93轴丢失、96高失败、327>320已经独立核实；R9g8最小隔离返修prepared，尚待GUI交回后实际发送。完整suite68479/0不代表视觉/发布通过；off8/off24约14秒未达3秒，Windows只交叉导出。run910真实唤醒当前唯一统筹并有接续接受回执，历史通知延迟保留。详[统筹检查点](tasks/COORDINATOR-TAKEOVER-20261104-1910.md)。COVER扩围、发布字体、用户地貌/G1及当前SHA批准、Windows/英文/性能/真人首玩/公证仍开放；下方是历史快照。


> **2026-11-04 22:18 当前：R9g6返修中，未达上线标准。** 原A3续审已交，70/70特殊静态图已看；旧固定版仍FAIL/矩阵PARTIAL。新隔离包真实鼠标首建、暂停/恢复采样、设置Tab获得有限结果，完整周期/其他状态仍未验证；GUI22:13:41交回。原执行者22:14:49实际接剩余矩阵及后续字体隔离任务，land-green305/0、coverage-preflight2320/0，ZH补测继续；尚无新固定SHA/full suite/新包交付。字体仅候选准备已独立预审+统筹终复核通过，未替换产品。15分钟巡查已恢复真实输出，21:33通知到达有回执；GUI占用期间延期通知如实保留。详[统筹检查点](tasks/COORDINATOR-TAKEOVER-20261104-1910.md)、[原唯一执行者返修](tasks/UI-IMPL-R3-R9g6-A3-FIX.md)。COVER扩围/发布字体/视觉与SHA批准/Windows/英文/性能/真人首玩/公证仍开放。**下方为历史快照，不能作为当前运行状态。**

> **2026-11-04 21:34 当前状态：review / needs-fix，未达上线标准。** 原A3已完成主192及专项36实际目视，确认工具栏底色、100%教程位置、150%单场地行高三项确定差异；原生隔离首击一次PASS，旧GUI两次未验证记录保留。已实际返[原唯一执行者R9g6](tasks/UI-IMPL-R3-R9g6-A3-FIX.md)，21:32:08本人接受并读源开工；[原A3续审56特殊图](tasks/UI-IMPL-R3-R9g5d-A3-CONTINUE.md)21:31:42接受并核源/hash。发布门槛另由只读审计代理核实，不新增产品执行者。巡查原先只落盘未唤醒导致返修延迟，21:33真实通知已到当前统筹并回执，21:34同ID自动化已保存实际通知/去重规则；后续运行仍需核输出。COVER125/150、字体发布、视觉/SHA批准、Windows/英文/性能/真人首玩/公证仍开放。**以下为各时间点历史快照，不作当前运行状态。**

> 2026-11-04 19:10 最新：用户授权新 Codex 唯一统筹接管，旧统筹已核空闲。R9g5d源码9d8a3f20、HEAD f8ea99d5交review，统筹复核192图/345新图及包7项hash一致；原独立A3已实际收任务并进入Working，验收尚未完成。巡查run855已于19:18:38实际落盘并回读，首次恢复有效。详[接管记录](tasks/COORDINATOR-TAKEOVER-20261104-1910.md)和[独立验收任务](tasks/UI-IMPL-R3-R9g5d-INDEPENDENT-ACCEPTANCE.md)。

> 2026-11-04 最新：OpenCode GPT-6统筹已恢复。R9g-4产品`8a552243`交review；独立A3实读192图、192 FAIL/0 PASS、整体PARTIAL。R9g-5确定差异返修已由唯一Codex执行者接受并开工；R9d5设计会话核未决COVER/E8/r0证据。当前状态见[看板](tasks/UI-IMPL-R3-BOARD.md)与[统筹交接](tasks/coordinator-session-handoff.md)顶部；下方旧状态仅历史，尚未通过视觉验收或发布。

> 2026-11-02 15:40 最新状态：R8 中文最终候选已完成独立运行验收（有限 PASS）与 10 页视觉抽验：4 页有限 PASS、6 页 FAIL，2 类 P1（地貌拼接/露边、LAY-01 同屏）与 3 类 P2（F01 文案、G1 徽章压塔、底座选框）。R9 已分派：Claude 接入 terrain-production-v3 候选、Codex 设计出 LAY-01/G1 徽章/选框/文案/视口规格、Codex GPT-6 续审剩余 P0 页与 terrain v3/G1 资源包；用户已批准 F05/F06 窄屏显式适配与 F01 文案“开阔草甸 · 林丘环绕”（决定见 [记录](decisions/2026-11-02-r9-f01-copy-and-1280-fields.md)）。任务保持 review / needs-fix；未 push/merge，不宣称用户批准或发布。见 [R9 分派](tasks/UI-IMPL-R3-R9-FIX-dispatch.md)、[视觉验收](research/2026-10-30-ui-design-pack/acceptance-final-visual.md)。

> 2026-10-27 最新状态：美术/UI 收口已到接受边界。剩余 UI 素材包已由 Astra 交付 46 设计/92 文件并统筹 16:45 接受限定；美术 v2 经 F1–F4 修复、clean/P2/P2b 三组定向 run 和 Codex P2b 复验，统筹 20:40 接受接入限定。UI 产品接入 `feature/ui-remainder-integration` 的 S1（22:18）、S2（02:46）、S3（03:43）、S4（06:43）均已限定终验，候选 `e66f5e66`，45/46 设计有消费者证据、chevron unused；用户当前 SHA 批准/合并未做。FT-10/FT-06 整体、M2、Windows/native、首次玩家仍未通过。见 [当前阶段](onboarding/current-stage.md)。

> 2026-10-28 01:20 追加：FT-04/05 lane 收口 `feature/ft0405-lane-closeout` @ `ba0d867c` 经统筹终验 **accepted-limited**（combined 56/56 tracked job PASS；V06/V03 修复；P1=0/P2=0；protection `pass:true` 1631/0 改；PM 首验/复验为 Claude Opus 代理，GPT-6/Terra 额度不可用）。这不是 FT-04/05 单次完整 run 全绿，也不关闭 FT-04/05、FT-06 或 M2；Windows/首次玩家/性能/全量旧证据 rehash 仍未验。终验见 [coordinator acceptance](research/2026-10-27-FT06-FT04-05-lane-closeout-coordinator-acceptance.md)。
>
> 2026-10-29 追加：用户已批准该 accepted-limited SHA。统筹只做 lane → UI 的本地 fast-forward（`feature/ui-remainder-integration` @ `ba0d867c`）；**未 push、未 PR、未 merge `main`**——`origin/main` 仍是 P0，本地栈比它多 359 commits，含 P1–P4 的 open PR #5/#6/#8/#10；直接合 main 会绕过 Windows/首次玩家门禁。范围决定见 [2026-10-29 merge scope](decisions/2026-10-29-ft0405-lane-merge-scope.md)。同日 10:07 修复首个包缺 raw SVG 的美术打包问题后重建 macOS 可测试构建 [release/2026-10-29_formal_test](release/2026-10-29_formal_test/)：`fix/export-include-ui-svg` @ `3efd9d9f`（基于 `ba0d867c`；`e01f9de2` 导出 filter＋`3efd9d9f` 导出时回退已导入 UI 纹理），universal、ad-hoc 签名、未公证；ZIP SHA `5cbc19cf…`。首包 `ce11adac…` 因缺 raw SVG 导致图标/面板缺失，已作废。构建记录见 [test build](research/2026-10-29-formal-test-build-ba0d867c.md)。这不是 M2/正式发行，也不是最终生产画面。

本项目有两个目标：先交付固定原版的持续体验环境，再独立开发面向商业发布的游戏；同时用真实工作测试 V1.0 协作方式，记录问题和修正效果。原版持续保留用于对照，产品代码、资源、部署和存档独立。

## 从这里开始

- [当前阶段与本轮交付目标](onboarding/current-stage.md)：阶段目标、产物、完成标准、授权边界及结果通知。
- [唯一 Idea](ideas/ready/2026-10-03-reactor-idle.md)：所在目录代表阶段，当前摘要与历史分开。
- [需求决策地图](.scratch/requirements-wayfinding/map.md)：需求澄清与立项决策，逐个问题与用户确认。
- [执行规则](AGENTS.md) · [协作试点补充](onboarding/collaboration-pilot.md) · [项目词汇](CONTEXT.md)

Codex 为协调者；实际调用成功的 OpenCode GPT 为主要执行者。任务头承载实时执行状态。候选方案与开发任务不代表用户已批准的需求或实现授权。

## 工作与证据入口

- [源码与运行调研](tasks/RI-R001-source-feasibility.md) · [原版研究与候选方案](tasks/RI-R002-original-study-independent-plan.md)
- [当前优先的原版体验部署](tasks/RI-R003-original-research-deployment.md) · [部署维护说明](deploy/RI-R003-runbook.md)
- [独立开发路线决定](decisions/2026-10-04-independent-development-route.md) · [原版云端体验授权](decisions/2026-10-04-original-research-cloud-environment.md)
- [候选立项方案](plans/RI-R002-user-confirmation.md) · [候选开发任务](plans/RI-independent-development-task-breakdown.md)

2026-10-07 当前优先为立项前方案审查：原版入口可用，体验验收按用户要求暂缓；RI-R005需求和方案已交付review，协调者与独立方案审查定点补证中。最新候选见 [立项确认稿](plans/RI-R005-project-confirmation.md)，旧RI-R002方案/任务拆分仅作历史，不作为当前开发授权。需求整理无需等待原版体验验收，完成方案审查与必要决定后再判断 Ready 并由用户决定立项。任务关闭、地图建成和方案审查都不能替代该决定。

## 协作验证与历史

- [试运行记录](onboarding/trial-validation.md)：已覆盖与未覆盖的协作环节。
- [流程反馈及回检](onboarding/process-feedback.md)：偏差、影响和实际修正效果。
- [阶段整理前的 README 留档](onboarding/history/2026-10-05-readme-before-stage-alignment.md)

采用 [锁定 V1.0](.standards/v1.0/STANDARD.md)，来源见 [校验记录](.standards/v1.0/SOURCE.md)。本地试行补充由用户在 2026-10-05 确认；中央规范没有升级。正式项目的 Issue/Branch/PR、平台保护、合并和发布流程须在立项后实际试运行，再记录其结果。

2026-10-07已正式立项：[能源工厂产品入口](product/energy-factory/PROJECT.md)。Idea已Ready，范围票resolved；当前D001已分派OpenCode做只读预检，正式仓库初始化及平台接入待确认。原版研究和部署继续保留，原体验验收未改为通过。

## 最新执行摘要（2026-10-07，覆盖上方历史快照）
正式产品P0已批准，D001当前review，PR#2未合并。Mac最新版本完整运行补证及非设备收尾任务见[tasks/RI-D001-pre-windows-closeout.md](tasks/RI-D001-pre-windows-closeout.md)；[Win11桌面验收](tasks/RI-D001-win11-desktop-acceptance.md)已登记等待用户最后提供设备，目前不要求安装或连接。服务器有限headless恢复证据通过，不能替代桌面验收；原版体验验收继续按用户要求暂缓。P1–P4不启动。
