# FT-05 S1/S2＋FT-07 双收尾独立复核

日期：2026-10-19。**结论：保留；本次双收尾尚不满足整体收口条件。** 包及本批证据完整性通过独立复算，S2-b四条实现边界静态符合；P-5冷查仍明确超线，S10原生自动覆盖未完成，储能出售实际库存量显示缺项。KL-05-01和M2门禁保留。本报告不关闭任务、不合并、不放行M2。

## 对象、方法与独立性

- 固定交付：`15d8248291b30ccdf3d0069bb586bc3ca58c514f`；包源：`4194d26addd992b2d33c9d0334f4bb637476c109`；S2验证源：`89fc78c8a9affcb9878c2b0135e990e57bd15081`。验证源→包源→交付的产品路径diff均为空。
- 判据来自[独立准备清单](2026-10-19-double-closeout-independent-review-plan.md)、已采用FT-07 v0.2 `b697872`、[S1/S2方向决定](../decisions/2026-10-17-ft05-ir02-direction.md)、FT05-IR-02处置案及[自有S2证明审查](2026-10-19-FT05-S2-proofs-review.md)。未读取PM首验正文或沿用其结论；执行报告中的PM回执仅作待核线索。
- 本会话未参与实现/制包/取证。源码审查用`code-review`技能的Standards/Spec两轴分开读取；主审另读原始数据并独立复算。所有引擎结果均为**既有记录的重计/审读，非本会话重新运行**。
- **未启动引擎、runner、GUI或输入投递；未读取真实用户档内容；未改产品、包、原证据、任务状态，未commit。** 新写入仅为本报告及[复算附件目录](double-closeout-independent-evidence-20261019/)。无需占用EF-P5-TEST时段。
- `git status --short -uno`为空，表示跟踪文件干净；完整status另有56,404项未跟踪文件（历史source/cache/scratch/UID等），并非全目录无副产物。作者已披露保留，本审未清理；固定git blob和显式manifest是本次对象边界。

## 按严重度的问题与保留项

| 编号/级别 | 独立发现与证据 | 闭合判据 |
|---|---|---|
| DCO-01／P1，高，收口门禁 | **P-5冷查<1s未达。** 从10主测原始向量重算200次冷查，80次≥1s；c最小20.599s、最大27.448s，replica最大31.273s。S1分帧和六泵最终ONLINE不能替代整次卡住tick的收敛线。此为实测门禁未达，不是算法等价失败。 | 在正式采用的优化/处置范围内补齐冷查达线证据，或取得明确版本化门禁调整；在此之前继续保留KL-05-01/M2门禁。S2-c与1440预测改造不得沿此报告自动放行。 |
| DCO-02／P2，中，合同缺项 | **储能出售没有显示实时将丢弃的实际数量。** 清单v0.2:142、217要求数量最新显示，仅零/非零入qk。`layout.gd:585–589`只有`stock=zero/nonzero`；`layout_dialog.gd:654–655`直接调用`Reasons.risk`；`reasons.gd:136–139`仅提示“现有库存会随出售清空（数量以执行时为准）”，无`stock_mE`数值展示链。不是FT-08独立出售延期能覆盖的缺项。 | 报价/确认持续展示所卖每座储能的实际库存量，非零量自然变化不改变qk；零↔非零仍触发风险再确认。核非零→另一非零、归零及确认期间经营更新。不得把实时数量塞入身份键以绕开显示问题。 |
| DCO-03／P2，中，验证缺口 | **S10仅部分原生自动证据，整体仍NOT PASS。** 三轮e01分别0、2、9步；最后前8步`expect_ok=true`，第9步中途断言失败；其后/e02/e01s未执行。34个人工记录栏为空。保护PASS、80/0几何及合成UI不等于E03/V7完成。 | 由统筹安排独立时段与新目录完成剩余指定CGEvent用例，或正式调整承接范围；真人/人工结果另列。当前不要求再跑、不把未执行判产品失败，也不新增本候选的M2产品缺陷。 |
| DCO-04／P3，低，新增证据保留 | **TB5回退传播运行覆盖不足。** 证明稿`FT05-S2-proof-draft.md:490–492`要求代表回退后每成员自己的P(X)/错误文本；`ft05_s2_runner.gd:103–104`回退只断言原P(X)非空，`:113–119`只取单id。补充`drivers/fallback.gd:4–33`虽走真实collect，但5组fast情形均首错停止、`fallback_probes=1`，不能证明后继成员及F场第六tick尾错的完整覆盖。源码回退不memo本身符合，未发现反例。 | 定点补多成员回退调用/自身ID或等效调用轨迹，以及证明所列尾tick错误；保持与原P(X)/错误文本对照。无需重跑整轮矩阵。 |
| DCO-05／P3，低，驱动期望 | **offmap-release中途期待F7不成立。** 独立按原连续路径、几何、源码及两张原窗截图复核，出界前最后预览锚是F2，F7是原设备锚；释放后的取消/F7原位正确。不是已证实产品预览缺陷。 | 未来获派时修订此固定路径的中途期望/用例文字；其它路径分别计算，不全局替换F7。保留本轮原始NOT PASS，不改断言后倒填通过。 |

批D未接入部分、35组合方案A待裁、旧性能/覆盖及后续阶段范围另见下文；已披露的延期不冒充新实现缺陷，也不据披露自动验收。

## 包、来源与六索引复算：已验证

[audit.py](double-closeout-independent-evidence-20261019/audit.py)为本审自写的只读复算器，没有执行作者驱动。结果见[package.json](double-closeout-independent-evidence-20261019/package.json)、[indices.json](double-closeout-independent-evidence-20261019/indices.json)。

| 对象 | 独立重算结果 |
|---|---|
| ZIP | `builds/formal-f1/4194d26addd992b2d33c9d0334f4bb637476c109/macos/EnergyFactoryFormalF1-FT07.zip`；71,328,133B；SHA256 **`2e3a9ddfddfcf531746bccba33e7c18e863e776dba3dcc295db32763bcd490f4`** |
| PCK | 7,242,700B；SHA256 **`6a708c1ba18ccf9ef70d59b3a84e8557233962d5670831ab0ed85ab3b9585930`** |
| ZIP集合 | 7个App文件的大小/hash/权限与manifest逐项一致；另有478B模板`.command`启动脚本，故ZIP是8个普通文件，不能把“7个App成员”误写为ZIP总数。未运行该脚本。 |
| 可执行 | 187,121,136B；SHA256 `7d858a6f291eb4ec31aa69c595e4bfc5460bf6c6f5b2df64744d1197249e4299`；与包manifest一致 |
| PCK成员 | 独立解析目录及全部payload：**1,380**，每项offset/size/flags/MD5/SHA256与成员表逐项一致；无禁带tests/docs/研究夹具/旧产品脚本/UID。5份content JSON逐字节等于固定源blob；34脚本remap集合/34个gdc，651美术源均有import成员。 |
| 导出来源 | 两份固定source各1,392文件的字节/hash均符合fixed-input且等于固定源blob；包prepare的overlay文件列表为空。651纹理缓存同时绑定源SHA和PCK payload SHA。引擎及模板文件重算分别符合`c7cccbf8…718ccf`、`88df5e2e…a4792`。编译gdc不是原文本，未声称字节相等或重新编译验证。 |

六份SHA256SUMS以各run为基准，逐条独立hash，**1,306/1,306匹配**；另将六索引及所有payload对应到`15d82482`git blob，零不匹配、无重复/越界/缺失。计数仅指索引集合，不把目录中未提交的重建快照算入交付。

| run（均在`docs/verification/evidence/`） | 条目 | PNG | JSON |
|---|---:|---:|---:|
| ft05/run-20261019T004500Z-s2-r3 | 948 | 0 | 744 |
| ft07/run-20261019T080000Z-s10-package | 53 | 0 | 41 |
| ft07/run-20261019T080000Z-s10 | 38 | 0 | 24 |
| ft07/run-20261019T031345Z-s10-native | 69 | 0 | 49 |
| ft07/run-20261019T032136Z-s10-native-retry | 78 | 2 | 52 |
| ft07/run-20261019T032721Z-s10-native-final | 120 | 22 | 74 |
| **合计** | **1,306** | **24** | **984** |

## 原始检查计数、作业与S2-b：已验证及限制

[results.json](double-closeout-independent-evidence-20261019/results.json)按59份内部`results[].ok`重新计数，并逐份对外层result、内部checks/failures、summary：标签唯一59、**57,865/0**，外层均PASS。模型15标签19,951/0＋受影响回归8标签37,626/0＋成本/泵36标签288/0。不是只相加作者小计；中断`real-c-30`无完整外层结果，不计入59/PASS，替代为新标签`real-c-30-resume1`。

| 必核边界 | 固定源码/原证据核对 | 判定范围 |
|---|---|---|
| S5先于类键 | `repair_probe_job.gd:45–67`先留S5、完成基线并查错，之后调用class_key。a场522成员记录36 baseline/6 tail/516 hits，与逐成员比较及首代表处理相符。 | 静态符合；已有原始成功差分支持 |
| G6/任何实际冷却接触排除 | `:125–140`按`residual_after_storage`排除G6；经`Thermal.adjacency`、真实placed_cells判冷却接触，不按外观。K6/K7必要性、混合场/id换位原记录保留。 | 静态符合；K6(ii)仅S5尾tick反向夹具，不冒充自然完整轨迹 |
| GEN_COLS仅去expired_t、不扩域 | `:141–144`保留field/kind/level＋S5全部GEN_COLS，仅略expired_t；`operating_step.gd:383–405`原候选过滤、排序及资金先决条件保留。 | 静态符合；不能把类压缩解释为删除候选/改变停止点 |
| 回退不memo、各自P(X)、不跨assess/tick | Probe`:80/88/94`回退早于`:100`成功memo；OperatingStep`:292–323`回退走当前成员自己的原六tick路径；`:407`每次collect新建Probe上下文。跨帧冻结作业内持有不等于跨assess。 | 静态符合；运行覆盖仅保留DCO-04所述缺口，不宣称TB5全覆盖 |

S1抽核`session.gd:638–679,747–791`：深拷贝私有候选，完成/保存成功后发布；`:226–230,327–340,399–425`排队意图深拷贝，边界按新world重新走正规API；`:754–759,838–847`失败/退出丢作业。结合reg-s1job31,682/0、reg-s1sess247/0、reg-ft07s280/0等原记录，未发现新的确定发布/队列契约缺陷。reg-s1discard1933/0明确关闭fast，不能冒称S2独测；跨PID和完整故障覆盖引用历史固定链，本轮未重新运行。

相对接棒`f3c43e26`，产品改动只有OperatingStep及新增RepairProbeJob，十个共享Session/布局/输入/存储/批D文件身份相同；content、schema、经营规则、导出预设无新增改动。原同步P(X)和无缓存无剪枝参考保留。OperatingStep`:326–343,442–454`仍整世界预测、1440窗口/原automatic及价格，不见S2-c或预测按场改造越界。代码存在原肯定缓存不等于新增跨tick候选memo。

## 成本原始向量与真实泵：门禁未达

[costs.json](double-closeout-independent-evidence-20261019/costs.json)独立重算606组统计（逐advance向量及分组），[pumps.json](double-closeout-independent-evidence-20261019/pumps.json)重算6泵process/interval及commit/非commit分组，整数计数、极值、分位数和超额次数均符合原记录/派生表。均值仅因浮点格式化允许0.1µs显示舍入差，未放宽任何门禁或整数分位值。

环境记录为MacBookPro18,2、10核、32GiB、macOS15.7.4、固定Godot4.7.2。主测与真实泵argv均带`--headless`；泵`--ui`采主循环/Session，不等于实窗GPU帧验证。8,000µs是作业预算，非不可分割调用的上界。背景负载记录保留，不把它改成新验收线或推断空闲机器必通过。

| 夹具 | 设备数 | 20次冷查p50 / max（ms） | 冷查≥1s | 重复入口 |
|---|---:|---:|---:|---|
| dense | 1783 | 9.486 / 11.695 | 0 | 普通重复2次 |
| solar | 1813 | 5.779 / 9.119 | 0 | 普通重复2次 |
| afford | 784 | 20.738 / 24.670 | 0 | 普通重复2次 |
| a | 784 | 125.170 / 218.924 | 0 | 普通重复2次 |
| bmid | 783 | 94.207 / 146.959 | 0 | 普通重复2次 |
| blate | 783 | 124.529 / 211.908 | 0 | 普通重复2次 |
| c | 784 | 22398.693 / 27447.657 | 20 | 普通重复，仍1440预测tick |
| d | 784 | 5517.391 / 7424.353 | 20 | 真热100次，max340.901ms |
| dusk | 784 | 12107.702 / 14858.020 | 20 | 真热100次，max264.995ms |
| replica | 783 | 24091.657 / 31273.394 | 20 | 普通重复2次 |

d/dusk每次热查原记录`cache_hits=1, forecast_ticks=0`；c两次重复均hits=0、1440预测，未混称热命中。c首冷查q=319、36 baseline、6 tail/classes、313 class hits、fallback=0，候选探测已减少而整世界预测仍昂贵。各场主测首查＋额外2进程共30个首查样本与原向量符合；产品作业前已跑参考，**不是独立冷编译证明**。

| 真实墙钟泵 | 产品段秒 | 发布tick | process最大ms |
|---|---:|---:|---:|
| dense30 | 3.533 | 4 | 156.955 |
| dense60 | 3.154 | 2 | 24.318 |
| a60 | 5.497 | 5 | 282.332 |
| c30-resume1 | 54.791 | 55 | 242.847 |
| d60 | 12.445 | 12 | 246.836 |
| replica60 | 30.562 | 30 | 257.638 |

六泵原始outcome均ready、无in-flight、cap未触发、连续ONLINE3s完成，终t与同步参考相同；这是本次夹具的有限收敛证据，不是冷查<1s或4/15/33ms均达标。dense60无commit样本，不能补出保存帧统计。最大合法G6/密集冷却回退场未有额外20/100完整压力矩阵；“max”只是本机十场观测最大值。该覆盖缺口、旧F06约0.5–1.2s布局确认长帧及异常样本、既有ft03ui文案断言/负载相关失败分别保留，不能统归KL-05-01而消项。

## S10三轮、offmap与目视抽查

[native.json](double-closeout-independent-evidence-20261019/native.json)由三份原始steps.jsonl重计。8份驱动逐文件比较，轮次间仅`s10_step.py`不同：第二轮增加最多15s窗口等待，第三轮只传本次last_input给HID后检；原helper源/二进制及其余驱动未变。

| 轮次 | 独立核到的原始事实 | 保持的状态 |
|---|---|---|
| 031345Z | 窗口查询未等就检查；0步/0截图，0.336s清理自有PID45424，退出-15 | NOT PASS；基建等待问题，无产品窗口失败结论 |
| 032136Z | 2步/2截图；quick-40px按下至松开250.5ms、图文/timing符合，HID后检错误使用启动空闲条件；PID57014清理，退出-15 | NOT PASS；未用第三轮逻辑倒改第二轮 |
| 032721Z | 9步/22截图；前8步真，第9步中途shot失败，最终取消look通过；前后HID均真、前台PID64898一致，清理后退出-15 | e01整体NOT PASS；后续/e02/e01s未验 |

独立目视最后run两张原窗：`09-offmap-release-shot1.png`（`b15814a8…c403b`）显示“从F7→到F2/不能放下/松开放下”；`09-offmap-release.png`（`5c56373c…1dc29`）显示地图外取消、设备仍占F7–F9。两图均列入已重算索引。截图、事件时序和源码相互符合，未以OCR独自定结论。

路径从F8按下(587,513)、经多个地图内点向上拖，最后内点(588,154)、再到列头(587,103)。geo2记录cell=96×72、view_global=(210,92)、origin=(-151,-119)，F3中心(587,153)、F8中心(587,513)，按下偏移(0,1)。出界前F3减此偏移得到F2；`map_input.gd:107–113`在NONE时保留最后预览，`:151–154`出界松开取消。动态原窗也直接显示F2/F7两阶段，支持DCO-05。长按尚未达350ms已出界、从原位初始化的hold-offmap是另一路径，本轮没跑，不合并推论。

人工表34栏实为空；CGEvent不填真人栏。UI125%实际原生e01s、UI150%、K09b、真实物理抖动/系统切焦点/Windows仍未验；geo2的UI100/125、合成InputEvent和SubViewport分别保留原证据层次。

## 批D与后续边界

[supplement.py](double-closeout-independent-evidence-20261019/supplement.py)独立读登记/研究源/固定产品blob：[art.json](double-closeout-independent-evidence-20261019/art.json)核**939对SVG＋PNG共1,878文件hash全部匹配**，ID唯一，分区无重叠/缺项；446张产品SVG与研究源和登记逐字节一致。研究交付ZIP重算`6d939cbef5035328dc0451c0b1e23a4b83d6059796ade4ad95c6ed27db3f3468`一致。

实际分区：**446已接入＋181 focus未接＋300 lifecycle不直接取用＋2 disabled＋10 superseded＝939**。446包括common12、hover/selected各176、wind-body8、wind24、storage32、repair18；不能声称939对全部玩家可达。651整体纹理绑定包含这446；本轮reg-b04210/0是分支回归，不替代玩家入口/观感全验。

另全量复算原批D`run-20261018T042954Z-artD/SHA256SUMS`，**2,451/2,451匹配**（见[boundary-and-art-index.json](double-closeout-independent-evidence-20261019/boundary-and-art-index.json)）。目视抽3张原始after图：`st-d100-sel9.png`（储能放电/288000mE）、`st-n100-sel10.png`（热坏＋超温＋暂停与+2）、`crowd-d100.png`（密集角标）。可见内容与分支/模型记录相符；静态图不证明动画节奏或全状态转换。未参加素材制作，不代替用户风格批准。

状态/动画调用来自既有model/last_step，未见改费用、mask、经营规则或schema。focus素材、75–150%下紧凑级不可达、reduced_motion无玩家设置入口仍是范围保留。批C仅五类r0/昼v005，其余15昼＋20夜回退v004；方案A采用/方案B补齐未由本审批准。候选素材mask差异不能替代正式命中/土地合同。

FT06 A03发奖、FT08独立出售/运营看板、FT10教学设置、FT11 Mac退出/Windows/物理输入及睡眠/掉电边界按原承接继续；不是本次“新增失败”，也未因双收尾而完成。

## 隔离与来源核对

[provenance.json](double-closeout-independent-evidence-20261019/provenance.json)重算9份wrapper字节版本，59完成argv＋1中断argv均可绑定；runner/profile哈希一致，独立verification-dir与log在本run下，无默认档启动参数。原启动守卫/canary/沙箱证据保留；本审只读其已有记录，未复跑canary。

59对原始default-before/after元数据JSON独立比较均相等；三轮native原记录的默认根/监视路径及包保护一致、cleanup核自有PID、final游戏清零。元数据一致不能证明未被读取；不读取的依据为沙箱deny-read、驱动/守卫审读与已有探针记录，不能冒称法证上的绝对证明。本审未访问真实默认目录内容。

旧source/cache/UID及R2失败大日志未清理；原失败、NOT RUN、中断c和新替代标签分开。这里不对未列入本次索引的所有历史本地文件作全盘未覆盖保证。包/产品固定身份与本次git边界可核，未发现新增越界改动。

## Standards

规范/存储/登记/界面契约轴：**1项明确P2违例，见DCO-02**（数量实时显示）。图纸存储复用世界写锁，目录链/目标守卫及删除标记抽核未见新增可证实违例；批D源/副本一致。未报告纯启发式代码气味。此轴不以这些抽核替代全故障实跑。

## Spec

S1/S2合同轴：**1项运行覆盖缺口，见DCO-04；未发现确定源码违约。** 四条S2-b边界、S1私有作业发布/队列重新校验、S2-c/预测未越界的静态依据见上表。guards101/0、fallback196/0、reg-s1sess247/0等已亲读，但不把单id/首错停止称逐后继成员回退覆盖。

两个轴分别为Standards 1（最严重P2实际库存量显示）、Spec 1（TB5证据缺口）；不以任一轴通过项抵销另一轴。包、计数、性能及原生证据为主审另行复算结果。

## 交接

独立复核交review，**结论保留、整体收口条件未满足**。可确认的为固定身份/完整性、既有结果计数、S2-b静态实现边界及上述有限证据；DCO-01/02/03继续影响整体收口，DCO-04/05按定点证据/驱动承接。没有安排新运行、关闭、合并、M2放行或自行呈用户。后续由统筹定级终审和派工。
