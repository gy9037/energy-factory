# FT-08 实施记录（进行中，未验收）

执行者：开发-Codex（临时），登记 GPT-6.1-Sol xhigh / term_0facade5-de10-4e10-928c-00c1d2e35a05（运行时档位无独立核实字段）。采用记录：研究根 decisions/2026-10-19-ft08-v021-adoption.md；PM v0.2.1 SHA256 eea2199b8b96ada6496c3d7eb53e1934199ba7e88d791d686f11b5316fb88084；技术 v0.1.2 SHA256 4c15571b26272da8014933827bee5da4f499759fae19bc7089c4bcb59c500ef8。

实现起点 e6b4eb08d65fd101a25024be6bf76e645ed8a76d，跟踪树干净；旧UID／辅助证据不清理。无M2导出、无push／PR／合并。仅F1工作树改动，五JSON／schema／价格／经营规则保持原约束。

## 阶段与证据

- 0 / FT-06启用接口：固定源 **0970de61**。Commands及Session报价／submit、ALREADY_ENABLED原因映射；专项133/0，FT-04 Session176/0、FT-07 Session280/0，总589/0；保护final PASS。证据 [run-20261019T081651Z-enable](evidence/ft08/run-20261019T081651Z-enable/final-integrity.json)，启动真实路径／固定源／HOME canary／默认根元数据／互斥前后均通过。后期科技夹具明确不冒充自然F02路线，后续区域集成再补自然路径。
- A：网络恢复后先固化两份未跟踪WIP：`session/view_numbers.gd`（精确展示整数）与 `ui/information_projection.gd`（单份封存来源／单座派生投影）。静态字节／SHA证据见 [stage-a-wip-20261019/snapshot.json](evidence/ft08/stage-a-wip-20261019/snapshot.json)。这是半程保存，未运行、未宣称解析或功能通过；观测所有者／Session核心捕获发布／完整DTO及测试继续实施。启用接口0970de61与证据c05f5005不重做。
- B：共用壳／区域／研究初版待验证。稳定控件键／原生Tab与Enter焦点、Esc只关顶层、新场视口缓存、六张采用美术图卡／启用确认、16节点含已研究查阅／直接前置定位／全部费用条件／等级资格说明；Catalog只缓存原JSON已有effects，不修改五JSON。主场景仍唯一排空结果。专项含自然新档→8基础设施→真实经营赚取RP／金币→逐项研究→F02启用保存重开；后期夹具另列。
- C：**保留／未通过**。半程55de2198及静态证据保留；后续专项源b165b9d7单售319/0、详情55/0、取图61/0，但原FT07 UI469/10失败。修正22b796da后原测试469/1，仅E02主场景Tab候选预期冲突；两轮final FAIL保持。详情见 [Stage C阶段报告](FT08-Stage-C.md)。等待PM预期变更提案＋Codex独立复核，旧测试不改；单售确认底色已在后续单独授权新run补图复验，见阶段报告§7。
- D：**未启动**。按统筹最新停止边界，不启动整合／UI矩阵／故障／性能／回归／最终交付阶段。

V021-01保存触发子例：后续以真实在线第15检查点触发（先合法推进14步，保留真实ckpt_t），对第15步注入保存故障，失败不纳第15桶、已发布零tick命令不回滚，retry成功仅纳一次；另保留原两步无保存反例。不改SAVE_EVERY、不伪造ckpt_t、不引入每步保存。该子例当前待实现／执行，不声称已通过独立核。

Stage A第二固定源：新增仅内存Observations所有者、Session实际发布点钩子与专项runner。同步捕获41标量／14分类，普通tick先捕获后发布，保存侧车随pending冻结；恢复逐步仅入固定批合计，成功批才接纳；在线60桶／明细256环、64位十进制累计、非消费DTO、单份必要派生来源、gap重建及新轮epoch。当前为待验证代码，包含真实第15步保存故障子夹具；不得由本段推定预算或功能已通过。网络恢复WIP保存56e013da继续保留。

Stage A首轮源5b5a91f0：prepare PASS；obs-01解析即停（Session通过外部Script嵌套访问Projection常量无法解析），0业务检查，非经营结果。原日志／保护终检保留 [a首轮](evidence/ft08/run-20261019T083835Z-observation-a/final-integrity.json)，final因该失败如实FAIL。修正为Observations封装seal_batch方法，下一轮新目录，不覆盖失败字节。

Stage A第二轮源b2540131：prepare PASS；obs-02解析即停，明确根因为常量名Projection冲突Godot内建类型；改名InfoProjection。0业务检查；[a第二轮](evidence/ft08/run-20261019T084200Z-observation-a2/final-integrity.json)保留全部解析错误，final因运行失败如实FAIL；不改旧证据。

Stage A通过固定源 **8343a72f**：[a第三轮](evidence/ft08/run-20261019T084600Z-observation-a3/final-integrity.json) 专项74/0、FT07 Session280/0、FT04 Session176/0，保护final PASS。专项覆盖规范整数／真实0、1、59、60、61桶／零tick命令／第15步保存失败重试／恢复聚合后新在线段／派生滞后／核心gap／明细裁剪分页。FT04全量长离线回归实际95.907s（启用地基源此前13.274s），功能通过但性能明显增加，须Stage D A/B/C测量优化；本轮不冒称性能／全部故障矩阵已通过。

Stage B首轮443eca42：prepare PASS，UI脚本在图卡返回场地时异常停（旧扩建按钮queue_free仍在父容器，新按钮同帧自动改名，刷新误作eid）。无完整runner汇总，不将未完成项记通过；[B首轮](evidence/ft08/run-20261019T090000Z-pages-b/final-integrity.json)原失败保留。修正仅先remove_child再queue_free，不改扩建合同；新固定源／新run继续。

Stage B第二轮 **aa3e30bd**：[B第二轮](evidence/ft08/run-20261019T090500Z-pages-b2/final-integrity.json)功能／自然路径51/0，真实1287tick（含按实际状态付费正常维修）→T1-01/T1-02/T2-00→2000C→启用F02→重开保持；结构渲染runner34/0，保护final PASS。**人工读图发现两PNG黑屏，版面证据不可用**：继承SubViewport未强制渲染，旧runner只检查写PNG成功。原图保留，补UPDATE_ALWAYS与采样颜色数>16断言，再以新run取图；不以34/0冒充视觉通过。

Stage B截图修正固定源 **eb1f9291**：[B第三轮](evidence/ft08/run-20261019T091000Z-pages-b3/final-integrity.json)36/0（含两张非黑像素断言），保护final PASS。执行者已读 [区域150%](evidence/ft08/run-20261019T091000Z-pages-b3/render-03/screens/region-1280-150.png)／[研究150%](evidence/ft08/run-20261019T091000Z-pages-b3/render-03/screens/research-1280-150.png)：中文换行／滚动／返回入口可见。性质为实际渲染SubViewport＋合成控件动作，不是原生或真人；其他全页矩阵留Stage D。B主体已具备本阶段证据，未自行验收；C继续。

Stage C专项准备：独立单售runner覆盖零／非零变化、跨零再确认、库存执行丢弃、其余设备逐列不变、write/readback/rename冻结重试、FIFO重复／共享守卫、int64边界、旧通用同形收据只读重放／32窗口淘汰、新轮重开；UI runner覆盖运营分区／22类目录／单座动作／冻结与实时确认／Tab顶层仲裁／保存故障重试。当前待运行，不提前判通过。网络恢复半程保存55de2198保留在链。

Stage C首轮 **23a85491**：[C首轮](evidence/ft08/run-20261019T094000Z-details-c/final-integrity.json)prepare PASS，sales-01共258检查／2失败，脚本异常停；L窗口连续买卖夹具只有5000C，净支出耗尽后建造未成，随后取不存在目标报价导致Nil访问。原结果／日志保留，final因失败如实FAIL；未跑UI，不记失败。仅测试夹具提高至100000C并加建造失败早退，产品不因该夹具失败改规则；新run继续。

Stage C第二轮 **b165b9d7**：[C第二轮](evidence/ft08/run-20261019T094500Z-details-c2/final-integrity.json)单售319/0、details UI55/0、渲染61/0；但FT07 UI原回归469/10 FAIL，因此**整run final FAIL保持**。执行者读图发现单售确认透底，另修不透明底；原三截图保留。10失败定位及候选新旧预期冲突见 [输入差异](FT08-FT07-input-delta.md)；旧FT07测试不改，先修源后原样复跑，再请PM/Codex裁定唯一可能的旧预期冲突，不能直接改测试消错。

Stage C输入修正 **22b796da**：[input-c3](evidence/ft08/run-20261019T095000Z-input-c3/final-integrity.json)原FT07 UI469/1，9项产品回归已恢复通过，唯一剩余E02主场景Tab等待正式预期裁定；final FAIL原样归档。单售确认框底色已修但未补图，Stage C未宣布通过；本次只交阶段报告，随后待命，不启动Stage D。

每个新run使用既有保护驱动派生：真实App路径、固定git快照、MD5绑定导入缓存、默认目录只查元数据、HOME内容边界与canary、启动前后互斥、错误即停并保留原失败；原生／真人／Windows未授权本批运行。执行者交review，不自行关闭任务。
