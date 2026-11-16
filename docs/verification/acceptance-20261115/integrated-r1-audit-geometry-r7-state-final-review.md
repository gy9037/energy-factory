# 最终几何 r7、OPS 首屏与状态补证独审

2026-11-16，`/root/acceptance_audit`，非主要执行者。只读源码与已保存原始证据，未启动引擎/GUI，也未在本轮亲阅 PNG；父协调者负责最终视觉与用户具体选项。独立 hash、逐条结果、PNG 文件 hash、固定矩形及重开前后字段重算记录见 `geometry-r7-state-final-review.json`。冻结目录前缀 `.local/energy-factory-collaboration/acceptance-fixes-20261115/`，证据前缀 `research/2026-11-15-acceptance-fixes/`。

## 当前结论

没有发现本批必须返修的代码阻断。**r7 几何可提交具体设计选择，不能在用户未选择前冒称按已批几何验收；state-gates 可按既有缺陷修复授权整合；OPS reorder 可作为首屏缺陷修复推进，须如实说明阅读顺序改变；非默认重开 277 项足以补此前默认值证据缺口，不需要为了它修改业务。** 所有候选最终叠加后仍需统一复验，不等于本报告签整体视觉终验。

## LAY 最终尺寸与已确认规范差异

|组合|最终头部|最终地图|相对 stage4 同模式成本|
|---|---|---|---|
|1280@125|[284,76,648,64]|648×464|原 BUILD 488 高，少 24 px|
|1280@150|[308,76,616,80]|616×448|原 BUILD 484 高少 36 px；原 MOVE 482 高少 34 px|
|1920@150|[372,76,1064,46]|1064×842|原 BUILD/未选中 844 高少 2 px；原选中/移动已 842，不再改变|

其它三组合维持 1280@100 头32/地图680×496、1920@100 头32/地图1192×856、1920@125 头40/地图1128×848。r7 原始 84 条记录为 12 组合×7观察场景；各组合头与地图仅一个矩形，包含 BUILD、selected IDLE、KEY_MOVE、PAN、取消、长按 MOVE_PREVIEW、再取消。r7 636 条结果全 true。不是只测22种建筑名后推断移动状态。

r6 的1280头已固定64/80，r7只把宽屏150单行最小头44→46。原 `RemoveSelected` 真实最小高度曾使 BUILD/MOVE 自然撑开不同，最后两轮固定头消除该跳动，保持字体、按钮、完整资金/科技/土地 legend。原 r4 的125移动短fallback失败、r5的150 68→80状态跳动和 r6宽屏20FAIL应继续留作修订缘由。

锁定依据和差异：`decisions/2026-11-08-r9g14-followups-offscreen-render.md` §7-B1批准筛选在滚动区外，§7-B8不授权用旧1920 DEV字号重新设计；§10/11确定 SourceHan 和 Medium 字重，不能复原旧 PingFang 代价估算。`pending-design-r9d8/batch-06-claude-geometry-and-pending/report.md:54` 的150两行68/地图460明确是未批候选；`batch-07-claude-revision/report.md:219`仍写未批准。当前125新增两行、150固定80、宽屏46均应以本表精确尺寸交用户，不能把旧68方案视作已有批准。11-15 continuation 决定要求“确需改变已确认设计时给用户具体方案”。

## DEV r4：独立列裁切，旧 r3 已被替代

已完整读取 `device_column_clip.gd` 和 information_shell/r3_style 的 r4 diff。`device_column_clip.gd`、r3_style 从 r4 到最终 r7 完全同 hash；r7 information_shell 相对 r4仅“当前经营时间”标签变化。不是拿未修旧裁切源作最终证据。

两列各自 mask，整个共享 ScrollContainer/frame 和单滚动条保留。wrapper minimum 来自 body，body保持完整内容高度；mask偏移后body反向偏移，布局内容的全局坐标不变。只有 top/end 按本列整设备行、文字墨迹、卡头、图标向内收边，中间滚动不吸附。裁边循环 first 单调增加、last 单调减少，有限 boxes 下终止；卡片最后一轮裁切后再避免切开设备行。父层不因另一列文字互相推挤至只剩一行。r3_style 仅去除两个测量函数的 ScrollContainer 类型限制，原算法及默认调用未换。

实际528/0逐条核过：12组合首尾没有部分行、实际祖先clip检测、至少2完整设备行、scroll和frame等高、每个真实 device button ensure_visible（未只过滤当前可见项）、中间连续滚动、末尾筛空图标/正文/动作、隐藏dock后的Enter/Tab、清除筛选和跨三页返回、权威 world 不变。实际1280@150首屏左列2整行，右列到等级0；这是有限视口的明确代价，不应宣传“全部设备详情首屏”。

独立列不会新增业务动作；原按钮仍在同一真实树。鼠标裁切由 clip_contents 祖先限制，空态旧dock隐藏/焦点修复有测试。上述ensure_visible证明可达，不是完整原生键盘遍历实测；端点裁掉的部分区域与中间连续滚动应在父协调者最终图/原生回归中保留核查。

固定 dock 仍为当前字体实际布局：1280@125 y634/h40，1280@150 y627/h45；旧B6/B7对比为624/40与613/45，不可混称旧锁定位置。当前保留所有原操作顺序，附加发电/取消维修/出售也在固定区，不照抄旧设计把次级动作移回滚动区。用户已选固定筛选，新的具体dock/可读设备行代价应与LAY同票展示。

## 图证与测试版本归属

已核文件存在、hash、执行exit0及前后source相等：DEV r4 20PNG/72检查；r5完整组合72PNG/264；r6实际改动1280@150 12PNG/44；r7实际改动1920@150 12PNG/44。原始结果无false行；冻结source与运行后manifest逐文件匹配。

最终证据是按未变范围组合，不是“全部72张来自r7”。r7 636是LAY状态几何；probe中 clocks 函数未在本轮调用，因此不能把636说成重新验证OPS全部时点语义。该语义仍依赖此前1751独审及相应源不变。r5主2165广矩阵也不能改写成r7整合复跑。父协调者还需看最终对应PNG；本报告未冒称亲看。

## OPS-firstscreen 与 state-gates

OPS 仅两行新增把 Market 的卡容器移到左列0位，修复居民倍率首屏：732/20→732/0，最终原始732条全true，字体/文案/列宽/外壳/告警条件不变。代价是“经营时段”先读、实时流向下移，需要滚动读取的内容顺序变化。未找到明确锁定这两卡先后顺序的用户决定，因此不额外制造授权阻断；现有继续修复授权支持推进。建议在正在准备的具体几何票中附带前后图、此顺序取舍，让用户知情，而非声称视觉完全没变。旧B6 report:96–102要求倍率首屏且不缩字删项，候选符合该目标。

state-gates 仍是之前独审的同一 frozen hash：`invalidate()`立即复用 `_sync_operation_gates()`，操作要求ready且场地启用，自动维护另需T2-01，重开允许ready/bankrupt；原0.2秒文字刷新保留。首次打开三状态按钮瞬间错误启用的原162/3→候选162/0，递归目录hash/实际可用焦点→故障Enter及Tab证据仍有效。Session业务拒绝原本就正常，本修复没有增加权限或改seq合同。可直接整合，没必要请用户为立即禁用再作设计决定。

## 非默认重开补证

完整读 `restart-nondefault-probe.gd` 和其父 `bankruptcy-probe.gd`；277条全true，运行exit0、无SCRIPT ERROR，实际runtime为display-semantics-project，与run/source.json全部源码hash匹配。四组合1280/1920×100/150每组前后记录独立重算：RP123456789、16科技、1条实际出售receipt、六场地均已启用/扩建/科研优先/暂停/自动维护；重开后RP/科技/成就/t/next_device_id/事务记录保持，设备清空、仅F01启用、土地清空、暂停/自动维护复位，科研优先保留，seq只+1。新增记录确实补了原176自然链的默认值弱断言。

界限必须准确：此为合法synthetic contract fixture，继承真实自然破产记录，之后显式设置非默认状态并通过World.validate；ready中实际sell生成receipt，再把legal结束状态用于重开。不是这些科技/扩建自然赚取的全过程。两个入口都实际打开确认并取消；最终确认只从横条入口执行一次，不应声称两入口各完成确认。源码 footer 的 bankrupt分支与横条都进入 `_open_new_round`，共享确认new_round handler，故不构成当前业务整合阻断。

补证在bankrupt时尝试save_blueprint可能被正确拒绝，未把它当成功；这份277自身不证明非空图纸文件保留。必须与原176自然链成功保存的非空图纸及递归文件hash一起引用。只有本次报告和补证，没有新的重开产品代码需要整合。

## 整合注意点

r7只含几何+display语义，不含OPS reorder或state-gates；三者共享 information_shell，禁止用后一个整文件覆盖前一个。r7 formal_main 基于较早冻结版，须按窄diff保留当前已审性能/其它修复；C5/C6是另一组文件，不能拿老runtime整树覆盖产品。geometry helper的新文件和r3_style泛化必须一起带入。合并后固定sourcehash，统一跑DEV首/末/筛空/可达、LAY状态稳定与完整legend、OPS首屏和clock、三状态门禁及重开关键路径；最终图交父协调者。几何选择未答复不是批准，不能用测试绿代替用户取舍。

低影响记录：r7 legend tooltip拼接出现“土地。。”双句号（原始records可见），不影响完整事实或几何，不作为阻断；后续普通文字整理可去重。source.json若仍写untested，需按实际证据更新状态；不改变原始红证据。
