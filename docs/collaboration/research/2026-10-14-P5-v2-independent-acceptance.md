# P5 v2 包独立测试链复验

2026-10-14。结论：**有保留：包/证据链和两处定点显示返修的归档证据通过；一项低级LOCK计数失配待同步，范围保留如下。** 未发现本轮需要返修的产品代码或确定性证据阻塞。本会话未参与制作、实现或PM验收；只读复核，没有运行游戏或驱动。PM报告`research/2026-10-14-P5-v2-package-pm-recheck.md`只作判据/口径对照，以下结论来自本会话独立读取及重算，不互相替代。实际模型/provider/session工具未暴露，记unknown。

固定对象：研究根`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/`下的源`7d7278b148ee584c75526183936f1e6daa8fb58c`；父`d5adf9913c18bae8afb421f12f84d89e94f7dcc1`；证据提交`d116856115a7df01fac3f09f895fdb738ac3e0bb`。证据根V：`product/energy-factory-p5/docs/verification/evidence/r2v2/run-20261013T1938Z/`。本次核本地固定提交，未重新联网查远端。

**已验证：身份、完整性与隔离。**

| 核对项 | 独立结果 |
| --- | --- |
| 新ZIP | `product/energy-factory/builds/macos/EnergyFactoryP5-7d7278b.zip`，65,586,435B；SHA256=`8c29ab44e8ed522e3b3fca4ba836f21810d3492adb56ac2742e33057854cf732`。 |
| 可执行/PCK | 可执行187,121,136B、SHA256=`d5edca04e5bd4cc07c0e2f3c65851805602b936d2d426be35f665fbc8002d4dd`；PCK398,912B、SHA256=`82f620a548f024f2ccb7dd848d1cc155159b6b4806bbd20a751dfe16d89d0a5b`。 |
| 包成员 | 读取ZIP到8个成员末尾核CRC、大小及SHA256，全部匹配V/build/package-manifest.txt及实际p5-fixed-7d7278b副本，集合无额外/缺失/重复成员。 |
| V索引 | 实际执行`shasum -a 256 -c INDEX-SHA256SUMS.txt`，Exit0、556/556通过；另独立Python全量复算覆盖集合。557总文件（含索引自身），全部匹配d116856 Git blob。 |
| 运行输出 | 14份run.json的403个out_files集合、大小、SHA256全部一致。V共355 PNG（338张1280×720、17张1920×1080）及63 JSON；全部PNG签名/CRC/解压有效、JSON可解析。 |

V/LOCK SHA256=`bc9c90bded193db05e4ad213594b5cc444c61793181d60f350b31dea23854e6e`；V/INDEX SHA256=`a1001151dc9447f864e4321cd7019e59a09f8d4d0a0559951aa744073a15d24a`。14份argv均指向新PCK或新模板二进制，带独立`--verification-dir=<本轮目录>/save`及log-file；env的HOME为同一轮独立home/。inputs的包/引擎锁定hash、13份驱动及1份字符串输入重算一致；31份未复制的旁路文件在临时运行目录内也全部匹配登记hash。导出前后及14轮前后，共30份默认目录元数据记录，每份39行、全部字节相同；14个隔离运行HOME文件登记为空。本验收未读取真实默认档内容。

**已验证：源及新旧边界。**

- d5adf99→7d7278b实际只有`src/p5_main.gd`，14增/5删；7d7278b→d116856只新增V证据。亲读完整diff与固定源码：第794–797行把进度文本/bar赋值移到第806行签名早返回之前；第682–690行在父process前保存结算状态，最后一泵后同步既有footer，未结束时清普通提示。没有模型、session/store、模拟、schema、时钟/步数/保存参数、tests、资产、工程或导出预设变化。
- 实际保留的`/tmp/r2v2-run-20261013T1938Z/src-7d7278b.tar` SHA256=`2360801cc42ca5d1243c1d926670c263dc1e37492023e05ca528b7afcb91f65b`，3409文件逐项匹配7d7278b Git blob。结合导出argv/记录形成包↔固定源关联；不宣称反编译证明源码逐句一致或可复现构建。引擎/模板实际hash与前两轮锁定值相同。
- 独立解析新旧实际PCK，均147项，载荷MD5全部符合包内记录、名单与导出日志相同，无docs/tests等泄漏。138项字节相同，9项不同＝p5_main.gdc＋6个导出.scn＋2个缓存；p5_view、模型/存储/资产载荷字节相同。两个缓存的5份完整脚本类记录及66组UID/path相同，只有顺序不同。六场景的导出不确定性归因沿上轮同源E0/E0b对照证据，仍标为推断，未完整验证场景语义等价。不能声称只有一个PCK成员字节改变。
- 在自己的临时副本上去除签名，新包与9b67fd8二进制均184,729,072B、SHA256=`d064a10c9242d89671f48ede5690ab0b6180b319d7b9d566cbf5a0bd62008e3d`，字节相同；原包及解包文件未改。
- 9b67fd8、f54e9fd旧ZIP仍分别为`5d50783827a2a6f47e897b5d74a65e5dd337454e32b80e2ce08bbd6c777886b5`、`2ec4d1afb7433b393729910d967b93eba837a6cde1d59145f604b3b0fa4c1db5`，两者各8成员及旧解包副本全量匹配旧manifest。Windows固定ZIP仍138,327,757B、hash=`8eeb5e9489eb13029588851accc572aacbab05951be2da4cb2155ff42b687036`。旧r2pkg/r2b/r2/pfix/e1文件集合分别571/544/290/358/988，逐项匹配父提交固定树；旧索引570/543/289/356/1018条全部复算通过（e1为4份索引累计）。没有覆盖旧对象。

**两处返修的证据链复算：**

1. **进度显示通过。** 未运行作者分析脚本，独立解析`R2V2-A6A7/t2_a6a7_v2_run1/out/r2v2_traces.json`的46段、4,006采样。每段初始processed/bar=0；结算中每个采样文本、bar值/最大值与job一致，0≤processed≤steps，steps固定，processed单调不减；busy可见，result未开。16段长job有多个非零批次；三档live_1h共3次重复0均为未泵的首帧，不能判为倒退。40个成功提交末采样revision前进，6个失败提交revision不变且不开结果卡。launch_9h有421个非零批次，最后结算样本28752/28800；100% live_1h为50批、末样本3538/3600。
2. **首帧提示同步通过。** 独立复算结果JSON的10组live记录：7个成功/重试/启动用例、3个失败用例。全部结算中notice为空；结果首帧和下一帧，成功分支的可见notice为空，页脚时间与anchor相符、tooltip对应revision、可见状态条与页脚一致。失败分支不开结果卡，保留“尚未保存 · 经营已暂停”、原因/技术详情及“重试保存”。6组关闭后记录也无旧普通提示。三档live_retry为0秒job，只有初始busy样本，下一帧即完成；缺last_busy图的3个E1SHOT err=-1已明确记录，不当作遗漏有效结算帧或全0截图成功。
3. **同驱动旧新对照支持修复。** 未改r2b驱动在旧包第三泵显示0/bar0，但job为221/216/218；在新包显示214/213/223，各自与bar和job相同。启动结果卡的旧notice“正在结算离线，操作暂不可用；已保存 revision 3”在新记录为空。旧r2pkg、本轮R2B和R2V2共有44份卡片的显示行及可对应的处理/上限/净变化/异常字段一致，没有把显示修复当经济改动。
4. **守护一致。** RUN-LOG、RUN-TABLE、14份run.json及stdout/engine检查序列相符，无看门狗；TABLE/LOG为外层时段，包含run.json内部时段。R2V2为579 PASS/0 FAIL；原R2B为341/0；E1-08为82/0，CMP三组176/0、73/0、64/0；其它E1 33/0、14/0、53/0，UI38/0、D1 44/0。11组具有具名检查的共有驱动/runner，其检查名及PASS/FAIL与r2pkg一致；另layout的`P5_LAYOUT_RESULT failures=0 []`结果行与旧包相同。E1-08原始write/verify/replace记录中，失败/再次失败、屏障前后与结算中第二次点击均稳定，revision分别8→9→10、10→11→12、12→13→14；最终save payload checksum通过，revision15。R2V2最终/矩阵save checksum也通过，revision5/125。
5. **D5保留失败。** 唯一Exit1为theme的30 PASS/1 FAIL、`override_not_persisted`。固定测试第87–88行读取`res://src/p5_main.gd`源码字符串，导出包只有.gdc；与旧包相同，按已裁定的源码检查方法限制保留原始失败，不洗成全0或当新增显示缺陷。新TABLE另列[Rp30/Rf1]，上一轮RUN-TABLE计数歧义已处理。

实际目视4张归档PNG：150% cap8忙碌半程、live_1h结果首帧、live_fail首帧、live_retry下一帧。进度14432/28800及约半条bar、成功结果、保存失败告警和重试结果与记录对应，未见这4图的本轮新增裁切；没有冒称目视全部102张新驱动PNG或真实输入复测。

**问题与保留项：**

- **高/中：本次未发现。低：LOCK第171行计数失配。** 写新驱动out/107项，实际及run.json为**108项＝102 PNG＋6 JSON**（save/backup、矩阵save/backup、结果JSON、轨迹JSON）；403总out和556索引均完整。建议维护者用追加说明同步数字，保留固定证据。本项不改变两处修复证据通过结论。
- **范围保留：** 本次是独立归档证据复核，未运行游戏。T2有fixture、测试时钟、手动pump及合成Viewport输入；真实输入、自然离线/睡眠、首次玩家、Windows/跨OS、O/C/M等既有未验项和发行签名/公证不因此通过。没有独立新增“启动加载拒绝→结果阶段”用例，原故障路径及E1-05/08守护未扩成全部系统故障验证；未量化旧包提示停留时长。元数据一致不证明默认档内容字节不变或引擎全过程未访问默认目录。六场景归因及源码/编译包关联的证明限度如上。

交接统筹：报告绝对路径`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-14-P5-v2-independent-acceptance.md`；独立复算明细在`/private/tmp/p5-v2-independent-audit-pe7hmtqd/`。仅新增本报告及临时QA记录/去签名副本，未改包、产品或新旧证据，未运行游戏或作者驱动，无commit/PR/push/merge，未自行关闭/改状态/呈用户。产品结果为两处定点返修的有限证据通过；协作结果为PM复验和独立链分开、原始复算及一项低级失配明确记录。交统筹复核，不将旧包试玩结果自动视为新包实测。本次为完成通知，无需回复；保持待命。
