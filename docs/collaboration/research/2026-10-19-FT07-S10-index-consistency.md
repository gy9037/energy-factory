# FT07-S10：报告／7b50fcd5证据索引一致性核对

2026-10-19，Codex PM。**仅文件与记录核对，不作S10、双收尾或M2通过／不通过判定。** 未运行产品、native、helper、权限查询或驱动；未操作输入法／控制台。精确后端模型／session未暴露，记未知。

产品根 `P=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`；`E=P/docs/verification/evidence/ft07`；包证据 `B=E/run-20261019T080000Z-s10-package`；原生准备证据 `N=E/run-20261019T080000Z-s10`。对象为 **`7b50fcd54f662502cd40c2e3ddfeb52b9bca1049`** 中的 `P/docs/verification/FT07-S10.md` 与所列证据。本轮观察HEAD等于该提交，S1/S2成本报告／统计脚本仍有执行中改动；未收到双收尾正式交付，不读取其WIP作验收结论。

## 1. 文件级核对事实

| 项目 | 实际核对范围／结果（不代表运行通过） |
| --- | --- |
| “53项／96文件”的含义 | `B/SHA256SUMS` **53条**，`N/SHA256SUMS` **36条**，均无重复、逐文件重算未见缺失或hash不一致。两目录分别加校验表自身为54、37文件；另3份文档＋2份canary标记，合计 **96个提交文件**。96份磁盘内容按Git blob身份对照7b50fcd5一致。53是包证据校验条目数，**不是53项功能测试或53个App成员** |
| 固定包身份 | 源 **`4194d26addd992b2d33c9d0334f4bb637476c109`**；ZIP=`P/builds/formal-f1/4194d26addd992b2d33c9d0334f4bb637476c109/macos/EnergyFactoryFormalF1-FT07.zip`。实算71328133字节，SHA256 **`2e3a9ddfddfcf531746bccba33e7c18e863e776dba3dcc295db32763bcd490f4`**，与报告／manifest／原生fixed-input一致；ZIP内7个App文件逐项大小/hash对上manifest |
| PCK与源绑定 | ZIP内PCK实算SHA256 **`6a708c1ba18ccf9ef70d59b3a84e8557233962d5670831ab0ed85ab3b9585930`**，与两目录一致。manifest登记1380成员、34脚本、651源美术、无缺失／禁带；本轮未重新解码全部PCK成员作源码语义验收。`89fc78c8→4194d26a`在project／场景／src/formal／content／assets/formal无diff，支持报告“沿用89fc78c8差分证据”的产品版本关系，不代替差分验收 |
| 原导出NOT PASS与补核 | `B/export-result.json`原`pass=false`保留；退出0／无ERROR与“产品状态不完全相等”并存。`export-postflight-result.json`登记唯一新增未跟踪`src/formal/model/repair_probe_job.gd.uid`、未重导出、ZIP不变；报告未隐去原结果。其修正口径可追溯，完整保护／副作用判定留首验 |
| 运行边界记录 | `B/{startup-result.json,f02-result.json,final-integrity.json}`与`N/{geo2-result.json,geo2/result.json,final-integrity.json}`分别登记启动、守卫、80/0几何与最终保护；`final`的true仅指保护核对，**不包含原生功能**。本轮只读原记录，未复跑codesign、守卫自测或启动 |
| 原生未执行可对账 | `N/native-e01-quiet.json`有52次观测，HID空闲 **0.0019075–7.226174208秒**，均未锁／onConsole，未达10秒；`input_posted=false`。`native-auto-summary.json`记e01 NOT RUN、e02/e01s未跑、`all_pass=false`；未见native会话输出目录。约30秒的等待记录与报告原因一致，不是游戏失败 |
| 权限与人工状态 | `native-permission-preflight.json`登记ScreenCapture／PostEvent为true且未申请权限；`input-source-preflight.json`登记系统拼音。`HUMAN-REVIEW.md`仍待人工：H组15行、K组16行、S组3行，共 **34个含子步骤的记录栏为空**；报告以H01–H10／K01–K11／S01–S03概括，不应将主编号数当实际已测行数 |

## 2. 首验仍需补交／人工承接的S10项

以下均为**待补交／待承接／待首验核**，不是本轮返修或通过裁定。

| 项目 | 具体证据／缺口 | 首验承接要求 |
| --- | --- | --- |
| e01/e02/e01s实际输入 | 三组全部NOT RUN；已有geo2不证明拖动、焦点、系统快捷键或真实窗口行为 | 等统筹依据用户“开始”信号安排新run，或明确转人工／FT-11的记录。不能把“等待开始”写成永久取消V7，也不能由本任务重试native |
| 原生补跑的证据最小集 | 当前无真实输入事件序列／会话截图／实际关闭结果，保护final不能替代 | 新run绑定同一ZIP／source／驱动；新seed及120秒有效期、console/TCC/HID/输入源实况、PID／argv／日志、实际单调事件时刻与350ms/6px判据、关键截图、取消／失焦／关闭及结束清零；门槛前截图迟到记不确定。若包变更，重绑几何并说明影响，不套旧坐标 |
| 人工专属与未测变体 | 真人抖动、实体鼠标／触控板差异、Cmd+Tab／焦点、K09b弹框滚轮、UI150%、Windows等尚未证明；e01s仅UI125%短版 | 自动CGEvent与真人填表分别记录。原生自动不代填34行人工结果；UI150%／Windows及平台行为由统筹明确后续范围。保留FT-05 IR-04已转FT-11的独立归属，不自动以此覆盖FT-07 V7 |
| **人工入口引用缺口** | `N/HUMAN-REVIEW.md`准备段写“见README §5”，但 **N目录没有README.md**；旧准备目录的README仍绑定旧97161ed包 | 执行者补自包含命令入口，或准确链接旧准备说明并明确覆盖包／source／driver与新目录，避免复核人按旧包／旧坐标启动；截图虽不必逐行强求，但应明确首验所需关键画面与用例关联 |
| **驱动绑定的本地UID边界** | `N/fixed-input.json/drivers`有9项；其中`s10_seed.gd.uid`仅本地存在，既不在7b50fcd5的8个驱动文件中，也不在36项校验索引内；其余驱动本地hash与绑定相符 | 交代该UID可再生／非执行源的边界及移机重建方式。无需把生成UID强塞进Git，但不能把9项全部说成已随8份驱动交齐；新prepare应登记实际驱动集合，保留旧绑定原件 |
| 输入源条件 | 人工表要求ABC，当前只读preflight是`com.apple.inputmethod.SCIM.ITABC`系统拼音 | 执行前由执行者／复核人确认ABC或明确验证其它输入源的适用性；权限true不等于输入法／空闲／窗口条件都满足。本轮不切换设置 |
| 与双收尾的最终关系 | S10当前包源4194d26a已固定，后续S2成本／最终报告尚在推进；报告保留S1–S9未验分支、F06长帧、旧ft03_ui失败与FT06/08承接 | 双收尾给最终源／包／证据映射，产品若不变可说明复用；如变更，补受影响项。明确原生剩余项的责任节点，不以本文件完整、成本结果或回归断言数解除M2／KL-05-01门禁 |

参考首验判据：研究根 `research/2026-10-19-double-closeout-pm-acceptance-plan.md` F07-05、G01–G04及S10边界。报告中的“统筹终验”等旧链条措辞在收尾时应按现行产品首验／独立测试／统筹调度职责分开，不能借此替代尚未发生的测试。

本轮只新增本核对报告，不修改产品／执行者报告／索引／包，不跑游戏或native，不提交／合并／关闭任务。**“身份与索引可对账”不等于“S10已通过”**；双收尾正式交付到达后转首验，本小任务不作为额外门禁。

## 补交回执：9b37e8b0（2026-10-19）

定点对象：`9b37e8b0b78c7044a70c6bf2642542127902efad`，仅核上文“人工入口引用缺口”和“驱动绑定的本地UID边界”。**两处文档补交点均已闭合；不是S10实现／原生输入／移机运行验收。** 上文两行保留为7b50fcd5时的事实快照，当前状态以本节为准。

| 补交点 | 本轮只读核对与回执 |
| --- | --- |
| README入口 | 新`N/README.md`明确绑定4194d26a、ZIP/PCK、实际manifest与8份固定驱动，区分旧97161ed说明；列新run复制／prepare／重做geo2／新seed、自动与真人入口及暂停边界。`HUMAN-REVIEW.md`已准确指向存在的README §5.2，并补关键截图要求；wrapper静态指向同一20261019包manifest。**原引用缺口闭合**，命令实际运行仍待派工，不据此认定可执行验证已过 |
| 第9项UID | `N/UID-BOUNDARY.json`明确9项历史绑定＝8份已提交执行文件＋本地生成元数据；逐项核8文件与7b50fcd5及原binding hash一致。UID的ASCII＋LF定义在内存重算为19B／`4b8212ac6786806c10cb0d8f6a60b86b751453588ad3c49e980be8cb56a6b59b`，与原binding／本地文件一致；seed源无`uid://`引用，wrapper按`--script`路径启动。README给历史hash重建及未来仅复制8文件、UID另记的规则，并明确未做无UID引擎运行。**可移交说明缺口闭合**，未扩大成“无UID移机运行已证明” |

完整性只读复算：本提交5份文件均与磁盘字节一致；原`fixed-input.json`及旧36项载荷（除获批修正文案的人工表）保持原字节，8驱动未改；当前原生目录索引**38项**均存在且hash一致，新增README／UID说明已入表；包目录原**53项索引未变**。历史运行记录、NOT RUN及34行人工空白状态未被补交抹除。

e01/e02/e01s、真人／人工专属、输入源与新run保护、最终双收尾／M2门禁仍按前文待验／待承接；本回执不新增运行结论、不提前验收。仅追加本研究回执，无产品／包／执行者证据写入，无游戏、helper、native或驱动运行，无commit／PR／任务关闭。
