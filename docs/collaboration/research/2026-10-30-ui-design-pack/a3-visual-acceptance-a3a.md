# A3a 实际验收：候选核对阶段阻塞记录

**状态：blocked；尚未锁定最终验收对象，尚未开始本轮图片目视。视觉结果 not-verified，0 PASS、0 新 FAIL。** 本文件与 `a3a.done` 是按用户要求落盘的阻塞交接，不能凭 done 文件存在宣称实际验收完成或通过。R9a预检FAIL保留历史，不移植为R9b/R9c结论。

## 本轮已完成与阻塞原因

已读取A3任务与计划、R9b/R9c.done、实现报告§25/§26、R9a预检、R9d3设计修正说明，以及当前阶段/协作规则/需求地图。已核对两版候选的全部86个authoring设计变体对应证据，尚未操作产品、重跑测试或查看新截图。

1. **验收对象冲突，等待明确选择。** 本轮用户启动语首行指定“R9c.done已存在”，先读清单也指定R9c；但要求仍写“固定R9b候选SHA”，A3任务和旧计划也写R9b。R9c.done、报告§26及R9c修正任务明确要求最终A3锁定R9c。已经通过异步问题提交两个固定版本选择，未收到答复，不把低优先级交接文字当成覆盖用户明确版本要求的授权。
2. **若选R9c，六标签地形证据缺失。** 在R9c专门CSV和suite-r3r9c的截图metadata中，未定位TERRAIN-F01/F05/F06同状态截图。authoring已有的12格（3页×两尺寸×100%×昼夜）全部缺少该候选实际图。R9b有对应图，但不能贴上R9c SHA。搜索R9c证据路径亦无TERRAIN/terrain条目；未从A-01或REG-LIST借图代替六标签场景。
3. **候选包未定位。** 两份done和报告§25/§26未给R9b/R9c导出包路径；release下未找到命名含r9的候选目录，R9c证据中未找到zip/pck/dmg。此为已检查范围内未找到，不声称全磁盘绝对不存在。无包不能声称包验收；已有固定SHA截图仍可在对象明确后独立审查。

这是候选/证据阻塞，不是图片容量错误，也不等于产品视觉FAIL。按照用户“候选/截图缺失先落盘并标blocked，不猜”，本轮先记录已核证据，不混用版本作判定。

## 固定版本与原始证据

R = `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P = `R/product/energy-factory-art-p2-r2`；E = `P/docs/verification/evidence/ui-layout/r3s1`；D = `R/research/2026-10-30-ui-design-pack`。

| 候选 | 完整SHA | 交付及截图入口 | 本轮86格匹配结果 |
|---|---|---|---|
| R9b | `d3cf50495136f962aeb6e02972fe3308705cedba` | P/docs/verification/UI-IMPL-R3-R9b.done；报告§25；E/r9b/screenshots.csv；E/suite-r3r9b/jobs/*/r3s1.json | 86有图，0缺失；全部未目视 |
| R9c | `a816c9b9d5541b61323c1d8a8cf785f5a42b7b8e` | P/docs/verification/UI-IMPL-R3-R9c.done；报告§26；E/r9c/screenshots.csv；E/suite-r3r9c/jobs/*/r3s1.json | 74有图，12地形格缺失；全部未目视 |

R9c专门CSV仅五页60张，并非全部A3a；其suite另有A-11/STATE-BANKRUPT、LAY-01/02、EXP-01/02/04及ZH探针记录。不能把“专门CSV没列”误判成其他页面截图不存在。本次从suite记录补齐可定位条目，保留各自metadata来源；同页优先使用专门CSV归档图，不混合场景存档序号。

证据清单：[candidate-inventory.json](acceptance-final-evidence/a3a/candidate-inventory.json)。包含两版逐格的完整SHA、page ID、实际路径/哈希、窗口、UI比例、主题、scene或fixture/state/t/save_seq原始记录、设计variant/路径/哈希、metadata来源与缺失原因。86+74=160个匹配条目的实际PNG均做完整性verify及SHA256比对，与对应CSV或runner sha一致；这是文件核验，**不是160张目视**。suite final-integrity分别记录各自head/source_unchanged，尚未独立全量核对其源码manifest与提交内容，不冒称完成源码审查。

## 页面覆盖台账

所有现有图均not-verified。PARTIAL只用于整个工作进度（证据核对已做、图片验收未做），不用来包装页面通过。

| Page ID | authoring有图数 | R9b可定位 | R9c可定位 | 目视/逐项六项结论 |
|---|---:|---:|---:|---|
| A-01 | 12 | 12 | 12 | 0图；全部not-verified |
| A-05 | 12 | 12 | 12 | 0图；全部not-verified |
| A-02 | 12 | 12 | 12 | 0图；全部not-verified |
| A-03 | 12 | 12 | 12 | 0图；全部not-verified |
| REG-LIST | 2 | 2 | 2 | 0图；全部not-verified |
| LAY-01 | 2 | 2 | 2 | 0图；全部not-verified |
| A-11 | 12 | 12 | 12 | 0图；全部not-verified |
| STATE-BANKRUPT | 2 | 2 | 2 | 0图；全部not-verified |
| EXP-01 | 2 | 2 | 2 | 0图；全部not-verified |
| EXP-02 | 2 | 2 | 2 | 0图；全部not-verified |
| EXP-04 | 2 | 2 | 2 | 0图；全部not-verified |
| LAY-02 | 2 | 2 | 2 | 0图；全部not-verified |
| TERRAIN-F01 | 4 | 4 | 0 | 0图；全部not-verified |
| TERRAIN-F05 | 4 | 4 | 0 | 0图；全部not-verified |
| TERRAIN-F06 | 4 | 4 | 0 | 0图；全部not-verified |

ZH-G1选框/徽章四朝向、单状态/过热+N/聚合/边缘：两版suite中均找到相关probe索引（清单记录indexed_probe_keys），本轮未逐张核哈希或目视，不记通过。它们没有同名authoring专用效果图，需使用R9d3§5绑定的低塔资源/前后设计合成参考及R9d§2/3几何，不能把A-03父页图伪装为所有特殊状态的专用效果图。

## 恢复验收口径

- 若确认R9c，锁定a816c9b9完整SHA；先审74个有同名设计的有效截图，另列12个缺失地形格为blocked/not-verified，要求补同SHA六标签图。R9b只作历史定位，不补作R9c修复证据。
- 若确认严格R9b，锁定d3cf5049完整SHA及其86格；R9c截图仅作另版资料，不用于关闭R9b不一致。R9c针对预检的修正不能倒灌为R9b已有。
- 设计用authoring variants.file，A-01/A-05走pages-r3-income，其他走pages-r3。未目视前不作六项结论；每批最多4张，先图像能力探针，再逐页逐变体对照。
- R9d3只在明确覆盖处修订旧PNG：工具条/外壳数值、真实教程入口、REG caption与无裁切卡高、A-02风险内嵌与✓。例如REG第二排y444替代旧图约447；不能因新旧文字不同机械要求倒退，也不能用文字规格代替对未覆盖布局/样式的图片验收。
- LAY-01用R9d三栏参考图并保留与原authoring关系；EXP/报价文案按R9d2；新低塔不要求恢复旧高塔。高缩放、渐变平涂、按钮附加文字等执行者needs-design披露只是待核问题，尚非本会话经目视证实的FAIL。
- 完成实际图片阅读后逐图保存六项评分、差异坐标和对照板。本轮尚无对照板，因为尚未开始图片判读；不生成板子冒充已经审阅。

## 交接与权限边界

验收者为独立Codex会话，用户指定GPT-6-Astra；精确服务端模型ID/session ID工具未暴露，不编造。本会话未参与R9a/b/c实现或设计。此次新增报告、候选盘点、阻塞done及任务交接；未改产品、设计、release或旧验收记录；无commit/PR/push/merge，无产品运行，不替用户批准地貌/G1。

协作结果：已识别watcher提示与后续版本交付不一致，分别固定证据身份；没有把哈希核对、执行者全绿或R9a预检当新视觉结论。实际视觉验收尚未完成，主任务不得关闭。需要明确R9b/R9c对象；如选R9c，还需补同SHA六标签地形证据。已提交的异步选择仍待答复。

记录时间：2026-11-03T00:16:15.611165+08:00。
