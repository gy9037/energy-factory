# FT-08 Stage C 阶段报告（保留，未通过）

执行者：开发-Codex（临时接替Claude）；登记模型 **GPT-6.1-Sol xhigh**，session **term_0facade5-de10-4e10-928c-00c1d2e35a05**（运行时档位无独立核实字段）。本报告为执行者交付，未自行验收、未宣称独立复核。

结论：单售、信息详情和取图专项已有PASS证据；受影响FT07 UI原回归仍有1个未裁定失败，**Stage C不通过**。按统筹最新安排，仅固定本报告与证据，**Stage D未启动**；等待PM预期变更提案＋Codex独立复核，旧测试不改。无M2导出、无push／PR／合并。

## 1. 固定身份与改动范围

采用：研究根 `decisions/2026-10-19-ft08-v021-adoption.md`，PM v0.2.1 SHA256 `eea2199b8b96ada6496c3d7eb53e1934199ba7e88d791d686f11b5316fb88084`＋技术v0.1.2 `4c15571b26272da8014933827bee5da4f499759fae19bc7089c4bcb59c500ef8`。本阶段不改采用稿、五JSON、schema、价格或经营规则。

| 对象 | 固定commit／作用 |
| --- | --- |
| Stage A/B既有交付 | A证据e6d4ad47；B截图源eb1f9291、证据b9a2f39a；本阶段不重做 |
| 网络恢复WIP保存 | 55de2198：5个tracked＋2个新源，静态证据[WIP快照](evidence/ft08/stage-c-wip-20261019/snapshot.json)，当时未运行声明保留 |
| C首轮源 | 23a85491：单售／详情专项，L窗口夹具预算不足后停止 |
| C专项固定源 | **b165b9d7**：只补L窗口夹具预算与失败早退，产品业务源不因夹具失败改规则 |
| 输入／透底修正源 | **22b796da**：`formal_main.gd`持有拖动Tab与模态方向键仲裁；`information_shell.gd`单售确认Panel不透明底色。原FT07测试不改 |

主要实现入口（路径相对本产品）：

- [Session单售接口](../../src/formal/session/session.gd:329)：sell_quote／sell_issue_nonce／sell_apply／sell_drop_nonce；可信L重放先于状态及目标存在性，沿原Layout价格／qk／nonce／pending／保存。
- [单售纯适配与守卫](../../src/formal/model/single_sale.gd:1)：完整场地布局只删指定ID；报价与候选后置均核对，其他设备逐列不变；[共享layout_apply](../../src/formal/session/session.gd:522)及出队执行同一守卫。
- [经营事件捕获](../../src/formal/session/observations.gd:209)：单售退款独立分类，不双计layout_refund，retry沿同一侧车接纳。
- [运营／设备页面](../../src/formal/ui/information_shell.gd:378)、[精确文案](../../src/formal/ui/information_text.gd:1)：41标量与现金／RP分类、当前秒／闭合在线／恢复分列；稳定ID筛选64台分页、22类目录、原逐座升级／维修动作；N只用本场合计，不造逐边散热量。
- [独立单售确认](../../src/formal/ui/information_shell.gd:456)：签发成功摘要冻结；实时库存／退款／余额另列，精确mE与“执行时丢弃”保留；queued／pending不因关窗撤销。
- [输入修正](../../src/formal/formal_main.gd:1231)：GUI前拦截持有状态Tab及模态方向键；布局自身网格仍接箭头。

旧FT07 runner保持 **75,314B / SHA256 9f9b450d8500e322028a07cf1ac9208ee4daf2084f72a74e054c003f41c1d895**；b165b9d7→22b796da无diff，本报告不修改其字节。

## 2. 实际运行结果（失败不改写）

| run／固定源 | 标签 | 实际结果 | 解释 |
| --- | --- | --- | --- |
| [details-c](evidence/ft08/run-20261019T094000Z-details-c/final-integrity.json)／23a85491 | sales-01 | 258检查／2失败，脚本异常停；final **FAIL** | 连续买卖L窗口夹具5000C耗尽，建造失败后驱动访问空报价；原失败保留。UI未运行，不算UI失败 |
| [details-c2](evidence/ft08/run-20261019T094500Z-details-c2/final-integrity.json)／b165b9d7 | sales-02 | **319/0 PASS**，1.839s | 单售数据链专项 |
| 同上 | details-01 | **55/0 PASS**，1.861s | 实际场景／控件调用，合成验证 |
| 同上 | details-render | **61/0 PASS**，5.022s | 渲染SubViewport，含3张非黑像素断言和PNG；有下述透底视觉缺口，不冒充版面全通过 |
| 同上 | reg-ft07ui | **469/10 FAIL**，10.099s | E01共8项及E02共2项；因此details-c2整run final **FAIL保持** |
| [input-c3](evidence/ft08/run-20261019T095000Z-input-c3/final-integrity.json)／22b796da | reg-original-ft07ui | **469/1 FAIL**，10.291s，无脚本错误 | 原runner不变；9项修复已验证，剩E02主场景Tab；final **FAIL保持** |

每个目录均有固定源／argv／真实App路径／启动守卫／输入完整性／默认目录前后元数据／进程前后互斥／HOME canary／SHA256索引。三run的默认目录、受监控OS路径、输入与canary保护均通过；run的final因实际失败为false，**保护通过不等于整run PASS**。沿既有HOME内容隔离保护，HOME身份不改，canary拒读／写；默认存档只查元数据，不读内容。没有原生输入、真人操作或Windows验证。

原日志和索引：

- [details-c索引](evidence/ft08/run-20261019T094000Z-details-c/SHA256SUMS.json)
- [details-c2索引](evidence/ft08/run-20261019T094500Z-details-c2/SHA256SUMS.json)，[单售原结果](evidence/ft08/run-20261019T094500Z-details-c2/sales-02/result.json)，[详情原结果](evidence/ft08/run-20261019T094500Z-details-c2/details-01/result.json)，[FT07原469/10结果](evidence/ft08/run-20261019T094500Z-details-c2/reg-ft07ui/result.json)
- [input-c3索引](evidence/ft08/run-20261019T095000Z-input-c3/SHA256SUMS.json)，[原469/1结果](evidence/ft08/run-20261019T095000Z-input-c3/reg-original-ft07ui/result.json)，[stderr](evidence/ft08/run-20261019T095000Z-input-c3/reg-original-ft07ui-stderr.txt)

## 3. 已验证覆盖与边界

单售319条包括：严格ID类型；正库存实际经营变为另一正值且qk不变；确认摘要不被实时值／返回容器反写；正→零要求再确认，旧I结束；零库存出售；执行移除目标／丢弃库存／精确退款／全部其他设备原列及场设置保留；单售分类不双记；只读／恢复／破产／halted中合法L重放不存盘、不再发钱；新轮／重开不重结算；write/readback/rename失败原世界不变、pending与serial冻结、retry一次发布；队列双击首笔成交后只读重放；通用共享apply拒绝非单目标形状；int64恰到上限成功、超1拒绝；签nonce不新增资金门；旧通用同形收据可只读回；L32窗口外不给虚构重放。

详情55条包括：在线n=1／固定价／全局账户标签、全部22类目录可查；S当前精确mE与非G不出现维修；冻结与实时分栏、运行更新后快照不替换；确认顶层Tab；出售后清ID不选下一台；原逐座升级CAS及占地／热寿命不变；保存故障显示待重试，retry提交原目标删除。

这些检查不是完整Stage D矩阵：S2/S3单售运行样本、零→正库存、全部目标／别台结构风险变化、全角色遥测反例、全部分辨率与主题／最长数值、故障／性能／内存与全量回归仍待后续，不用本阶段PASS数量掩盖未测。

## 4. 9项修复与唯一未裁定项

[逐项定位记录](FT08-FT07-input-delta.md)保留首轮分析及原样复跑回执。

- **已验证产品回归修复**：拖动中Tab先被GUI移焦导致取消；它连带影响E01合法／非法释放、离图取消／自位、125%缩放与400ms＋5.9／6px。22b796da后原E01全部8项通过。
- **已验证产品回归修复**：确认框方向键GUI迁移／穿透；22b796da后原E02确认框Tab／箭头项通过。
- **待PM＋Codex裁定，未改测试**：原E02主场景断言（tests/formal/ft07_ui_runner.gd:1280）要求16次Tab／Shift-Tab始终停地图；FT08已采用PM v0.2.1 §2.2要求Tab／Shift-Tab／Enter可到实际信息入口。新四入口获得焦点后，该旧断言仍失败。执行者只登记候选预期冲突，不自行豁免或替换；等PM预期变更提案＋Codex独立复核后再动。

## 5. 确认框透底：原阶段报告停点

执行者已查看b165b9d7的 [运营150%](evidence/ft08/run-20261019T094500Z-details-c2/details-render/screens/operations-1280-150.png)、[设备150%](evidence/ft08/run-20261019T094500Z-details-c2/details-render/screens/devices-1280-150.png)、[单售确认150%原图](evidence/ft08/run-20261019T094500Z-details-c2/details-render/screens/single-sale-1280-150.png)。第三张确认Panel透底，与背后文本重叠，故不能以61/0声称该版面通过。

修正在22b796da：[information_shell.gd:88](../../src/formal/ui/information_shell.gd:88)给本页确认Panel覆盖alpha=1的`#202934`底色与边距。**204b0e33阶段报告停点时，input-c3只运行原FT07 UI，尚未补跑新单售截图，故当时视觉修复未验证**。后续单独授权的实际补图见§7；原图不覆盖。

## 6. 停点与后续

当前产品源停在22b796da；本报告提交只增加文档／input-c3归档，不增加产品修改。tracked产品源码无未提交WIP；既有未跟踪UID／运行快照等辅助产物不删除。

协作结果：两次网络恢复均先固化WIP和静态身份；夹具／脚本失败、黑屏／透底截图及回归失败按原run保存。新增可聚焦入口引入的输入回归由旧测试捕获并修源验证；剩余新旧预期冲突交正式提案与独立复核，不由执行者改测试消错或自行验收。性能／内存及完整矩阵未测状态继续保留。

下一步由统筹组织PM预期提案与Codex独立复核，再明确派工：裁定后才可能定点调整E02测试；单售确认的补图已按后续单独授权在§7完成。Stage C仍未通过，不自行验收、不启动Stage D、不提前出M2包。

## 7. 后续单独授权补图（固定源22b796da）

新run [run-20261019T095337Z-stage-c-screens](evidence/ft08/run-20261019T095337Z-stage-c-screens/REPORT.md)，显式归档22b796da，无产品／测试改动。details-render **61/0**、同源sales-02 **319/0**、details-01 **55/0**、保护final **PASS**。

已读三张1280×720／UI150%图：[运营](evidence/ft08/run-20261019T095337Z-stage-c-screens/details-render/screens/operations-1280-150.png)、[设备](evidence/ft08/run-20261019T095337Z-stage-c-screens/details-render/screens/devices-1280-150.png)、[单售确认](evidence/ft08/run-20261019T095337Z-stage-c-screens/details-render/screens/single-sale-1280-150.png)。确认Panel不透明、框内无透底，冻结／实时数据、执行丢弃提示及按钮可读；[视觉记录](evidence/ft08/run-20261019T095337Z-stage-c-screens/visual-review.json)。这是实际渲染SubViewport＋合成控件证据，不是原生或真人。

旧三run的138个索引成员字节复核未变，原final FAIL不改写；FT07测试不改、不重跑。此补图仅补齐修正版确认框的执行者视觉证据，交后续复核；**不判Stage C通过，E02仍待PM提案＋Codex独立复核，Stage D未启动**。
