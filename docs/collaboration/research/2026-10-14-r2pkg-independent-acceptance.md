# P5 第二轮统一包独立验收

2026-10-14。结论：**有保留（包身份、证据完整性和提交边界通过；一项低级汇总口径歧义及下述证据范围保留）**。未发现包/索引阻塞问题。本会话未参与实现、出包或作者自查；本次不是行为复测，不替代并行PM产品验收或试玩会话结论，不自行关闭任务。实际模型/provider/session工具未暴露，记unknown。

固定对象：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5/docs/verification/evidence/r2pkg/run-20261013T1835Z/`。导出提交为`9b67fd841f072318f7866afb959be032028fd194`，最近实现提交为`64b82194a14198e4d726c47af829f8ef5686e014`，证据提交为`d5adf9913c18bae8afb421f12f84d89e94f7dcc1`。**两次派单的源版本口径可据Git消解：64b8219→9b67fd8只有docs变化，产品代码一致；9b67fd8→d5adf99只新增本次r2pkg证据。** 本次核本地固定提交；未另查远端，不把派单提供的远端状态冒称独立查证。

**已验证的包与证据身份：**

| 对象 | 独立重算结果 |
| --- | --- |
| zip | `product/energy-factory/builds/macos/EnergyFactoryP5-9b67fd8.zip`，65,586,309B；SHA256=`5d50783827a2a6f47e897b5d74a65e5dd337454e32b80e2ce08bbd6c777886b5`，与LOCK/HANDOFF/派单一致。 |
| 可执行文件 | 187,121,136B；SHA256=`99eddbf5154c949338a6e0b6be95e9bcfa4ed056b677f585799b5bcd24a3bed8`。 |
| PCK | 398,832B；SHA256=`dd4b7af17142bcafbc3dd0cf8a793b4e735baf1c5aa2b7e5d1049a83edde94de`。 |
| 8个包成员 | 直接读取zip全部8个文件，路径/大小/SHA256与`build/package-manifest.txt`及现有`p5-fixed-9b67fd8/`副本逐项一致，无额外/缺失/重复文件。 |
| 证据索引 | 实际执行`shasum -a 256 -c INDEX-SHA256SUMS.txt`，Exit0，**570/570通过**；另用独立Python全量复算并核覆盖集合。证据共571文件（包含索引自身），全部匹配d5adf99 Git blob，无未登记文件。 |
| 图/JSON | 354 PNG＝331张1280×720＋23张1920×1080，全部签名/CRC/解压有效；68 JSON全部可解析。16份run.json登记的out/共405文件（354 PNG＋51 JSON），集合、大小、SHA256逐项一致。 |

本次索引SHA256=`df101bb3c2c75dfb134035900c1fbf332f15901eacca4d9aacb53d65d09aab04`；LOCK SHA256=`a967ebe3921a02eb7a9404a98eb53bd977563ba181b0a04176eebcc672fd4d9f`。

**包↔源与边界：**

- `build/export-cmd.txt`记录archive、隔离HOME、导出Exit0及起止时间；实际保留的`/tmp/r2pkg-run-20261013T1835Z/src-9b67fd8.tar` SHA256=`8ccb09815b297479818ea7463af0db0ed5b4dc5901b0707a114aeb4fccef4371`，2838个文件逐项匹配9b67fd8 Git blob。导出日志无error/warning行。实际引擎与模板分别重算为`c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf`、`88df5e2e6fee99088699be66e6d42e4da4fb0c5619d054297d755a49558a4792`，与LOCK及上一固定包一致。
- 自`f54e9fdee0ed692a3b81510c05b015f63e13f5f0`到9b67fd8，非docs只改`src/p5_main.gd`（+129/−13）、`src/p5_view.gd`（+37/−4）、`tests/p5_d1_runner.gd`（+255/−9），合计+421/−26。资产、p1–p4模型、store/session、simulation、p5_field_map/theme、工程/导出配置和六份场景源无变化。亲读两份src差异：新增代码没有send、session/store方法调用、文件访问或schema标识符；A7读取anchor/revision供显示。A4的`B.step(g.core)`用于提示计算，固定p1_model第165–166行先深复制输入。此静态边界不冒称已行为复测。
- 独立解析新旧实际PCK，均format4、147成员；全部成员实际数据MD5符合包内记录，名单与导出日志/目录记录一致，无docs/tests/.tools/.standards泄漏。**137项字节相同、10项字节不同**：p5_main/view两个.gdc，六个导出.scn，以及两个缓存。脚本类缓存5份完整记录相同、UID缓存66组uid/path相同，只有顺序差异。实际作废E0包与锁定E0b包（同一f54e9fd源）的差异恰为同六个.scn，且对应场景源未改，支持这六项为导出不确定性的归因；属于推断，未完整反序列化证明场景语义等价。不能把“仅两份脚本的源有实际改动”写成“PCK只有两个成员字节不同”。
- 仅在本验收临时副本上独立执行`codesign --remove-signature`，两份可执行文件均184,729,072B、SHA256=`d064a10c9242d89671f48ede5690ab0b6180b319d7b9d566cbf5a0bd62008e3d`，字节一致；没有改包内/解包的原文件。debug、ad-hoc、未公证的范围继续保留。
- **旧对象未被覆盖：** f54e9fd zip仍65,582,586B、SHA256=`2ec4d1afb7433b393729910d967b93eba837a6cde1d59145f604b3b0fa4c1db5`。e1/pfix/r2/r2b现有文件集合分别988/358/290/544，全量匹配9b67fd8固定树，且本次提交对这些路径无差异；其索引分别1018/356/289/543条全部复算通过（e1为4份索引累计）。pfix数含9b67fd8已提交的根级E0 addendum，旧锁定run未回写。

**16次运行的记录一致性：**

- RUN-TABLE、RUN-LOG和16份run.json的运行集合、退出码、stdout结果行一致；TABLE时间对应run.json内部时段，LOG为包含准备/收尾的外层时段。stdout与engine.log检查名/PASS/FAIL序列一致，无WATCHDOG_KILL。15份外部驱动hash与9b67fd8中的脚本一致，字符串输入hash实际一致；每次inputs锁定包/引擎hash正确，argv指定本包及独立verification-dir，env指定独立HOME。临时运行目录中41份未复制的旁路导入/导出/坏样例文件仍可读，其大小/hash也全部匹配run.json。
- 正式采用的8组E1/R2B驱动分别P33/14/53/82/176/73/64/341、均F0/Exit0；layout报告failures=0，UI为38 PASS/0 FAIL，D1为44 PASS/0 FAIL。只有下列4组Exit1，失败原样保留：

| 运行 | 独立计数与归因证据 |
| --- | --- |
| E1-06/t2_contrast_v2_locked | P40/F4；四个day场地B建造采样检查。失败名与r2b旧v2逐项相同。 |
| E1-08/t2_save_import_v2_locked | P72/F3；F10_write/verify/replace_settled_saved_and_live_alerts旧页脚预期。与r2b相同。 |
| E1-CMP/t2_compact_v2_locked | P153/F13；七个旧保存文案检查、六个确认框检查。与r2b相同。 |
| E1-10/p5_theme_runner | 30 PASS/1 FAIL，唯一失败`override_not_persisted`；与r2b源码运行相比唯一PASS→FAIL项，即已裁定D5。 |

- 独立比对14组检查名与PASS/FAIL结果，13组相同，仅theme上述D5不同，与`COMPARE-r2b-check-names.txt`一致。旧v2失败作为对照，未转成通过，也未混入新版驱动成功结论。
- **R-01 expire233补例：** s100/s125/s150三组stdout与结果JSON一致：processed=233、ticks增加233、coins_delta=105000（SCALE1000，即+105.00）、research_delta=0、capped=false；结果卡保留“寿命耗尽”，关闭前后记录快照一致。抽查100%/150%截图及模板启动截图，文字对应记录。这里只核已有合成证据的一致性，不冒称独立真实输入复测。

**默认目录边界：** 导出前后两份、16次运行前后32份元数据，共34份记录，每份39行、全部逐字节相同；各run.json标记与此一致，16个隔离运行HOME文件登记为空。只读取归档元数据，不读取真实默认存档。LOCK第147–157行已正确收窄为元数据证明，并引用pfix E0 addendum：旧事故目录自身mtime变化、三个子目录缺前证据、内容及引擎访问未知，不再沿用旧LOCK的过宽结论。

**问题与保留项（按严重度）：**

1. **高/中：本次未发现确定的包或证据链阻塞。** 源/包关联由固定archive、导出记录、成员/输入hash支持；未重建，不宣称可复现构建或对编译脚本逐条还原证明。
2. **低：RUN-TABLE的[P/F]口径未注明。** 末尾计数只统计E1CHK；项目UI/D1/theme runner因此均显示[P0/F0]，theme同一行正确写了`exit=1 … failures=1`（第10行），可能被误读为零失败。建议补E1CHK计数说明或并列runner计数。主结果、LOCK和HANDOFF正确，本项不改变四次预期Exit1结论；本验收不修改锁定资料。
3. **推断保留：** 六个.scn的导出不确定性归因有同源重导出及源码不变证据，但未做场景语义完整解析/行为复测。两个缓存内容条目一致已验证，不能与六场景的推断混为同等证明。
4. **范围保留：** 元数据相同不证明默认档内容相同或整个引擎过程未访问默认目录。M-01～M-05、真实输入、O2/O3/C1、Windows、产品体验及A1–A7修复效果由既定PM/试玩验收链负责。本次不借其并行结论证明本报告，也不替代其工作。

交接：报告绝对路径为`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-14-r2pkg-independent-acceptance.md`。独立复算明细在`/private/tmp/r2pkg-independent-audit-9hbs3cx8/`（索引完整输出、身份/旧证据/PCK/运行/R-01/旁路文件及临时去签名结果）。仅新增本报告和临时QA副本/记录，未修改产品、包或新旧被验资料，未运行游戏、未commit/PR/push/merge、未改review/关闭状态、未自行呈用户。产品结果为包与证据链有限通过；协作结果为固定版本、实际重算、推断及并行验收职责分别记录。交统筹复核接收，完成后保持待命。
