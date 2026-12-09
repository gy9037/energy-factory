# name-shape-concepts-v002 独立验收

验收日期：2026-10-14（文件名沿统筹指定的交付日期）。结论：**通过（研究交付范围，保留下述未验证项）**。本次未发现需要返修的完整性、哈希、登记或派生绑定问题；不代表用户风格、命名、机制或正式资产批准。

对象：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-13-name-shape-concepts-v002/`。对照 `research/2026-10-13-name-shape-v002-handoff.md`，重点为第37–45行“实际证据与范围”。本独立验收会话未参与制作或作者自查；模型/provider/session未由工具暴露，记unknown。验收读取封包，不执行作者生成器或游戏。

**已验证：**

| 核对项 | 独立结果 |
| --- | --- |
| 文件/清单 | 49 payload、51总文件、50条SUMS；payload共1,469,695B。全量重算SHA256与清单字节数一致，集合无重复、缺漏或额外文件；SUMS含manifest、不含自身。 |
| 固定版本 | manifest SHA256=`f78ab2800ef2b990c41acf38dfd280d0e6234d777b2486386909df0718a38ca5`；SUMS SHA256=`9d7cbc8566e2bf67f6389a0619c24ee3ee833b3f50437586c1dd90af3120c147`，与派工/交接相同。 |
| 作者检查记录 | `automated-checks.json`实际103行、`delivery-audit.json`实际177行，全部passed=true，声明count/failed一致；各自检范围与现有文件对应。独立复核文件hash、13组源/PNG映射、16份SVG引用、16份PNG签名/CRC/解压、13份透明边界及69份高度记录算术。未把作者103/177项冒称本会话全数重跑。 |
| 数量与登记 | 9款设备＝5发电＋散热/储能/售电/科研各1；4网络图解＝升压站/输电塔/降压变电站/配电站；3整页＝联系表/重点对比/五环节图。对应16组SVG/PNG，设备1440×1280、网络720×640；13个唯一ID与建议名、源title、登记路径及源/PNG hash一致。 |

- 第6发电款只有联系表内的“待定”卡，无第六份设备源/PNG；map中`source:null`、`counts_as_asset:false`，manifest的`pending_sixth_generator_not_an_asset:true`与README第3行、resources第32行及交接第39行一致。4网络项均标为`workflow-illustration-not-approved-building`，未计为已批准正式建筑。风机合并仍为建议，未静默认定用户批准。
- 9款联系表内嵌矢量逐项匹配设备源；五环节图的风机、4网络器件及散热/储能/科研内嵌矢量匹配对应源，用电房屋为已登记说明的抽象负荷形状。主链、双向储能辅助、散热配套及科研分流标注与交接一致，精确接入层明确未定。实际目视联系表、五环节图及太阳能电站/储能柜/降压变电站PNG，未见明显裁切或图名错配。
- 使用现有rsvg-convert 2.60.0独立重渲染5例：太阳能电站、储能电池柜、降压变电站、重点旧新对比、五环节图。均Exit0、无stderr，PNG与交付字节完全一致。临时证据：`/private/tmp/name-v002-independent-render-thdtjaa9/independent-render-results.json`；输出仅在该临时目录。
- 22:51的key-comparison预核可并入：4组旧新对应为gen-highload→wind-turbine、gen-twin→同ID、storage-cabinet→同ID、seller-terminal→同ID，8组内嵌矢量与源一致。最终SVG SHA256=`dd1bea3cd72dbd478ba5aa0614557f97099f301f84cfa97f28c70088925326bf`、PNG SHA256=`5f6aa96610baef6a688cd89f5e109f77999fb7652d5d199a2af45fcf0a2e3e0f`与预核时相同；本轮又独立重渲染确认。
- `resources.md`第3–34行与map的13项登记一致，注明自产几何、内部工具/色板、研究用途、未采纳稿处理与后续正式制作要求。设备/网络SVG未发现text/style/image/script、事件属性或外部资源引用；系统字体只用于说明图，未打包字体。设备占格/朝向/锚/生产契约为null、runtime为not-run；网络项也无正式占格/朝向/锚。源本地依赖检查不扩大为全项目版权结论。10个本地Markdown链接全部可达，**v003“归档回执相对链接”低项未复发**。
- **旧批次与固定包边界通过。** 独立重算v001全部38文件、v004全部175文件、B全部80文件，与本批制作前完整hash索引逐项一致；其manifest/SUMS也与本会话此前独立验收基线相同。tokens归档与B原字节相同。Mac固定zip仍65,582,586B、SHA256=`2ec4d1afb7433b393729910d967b93eba837a6cde1d59145f604b3b0fa4c1db5`；Windows固定zip仍138,327,757B、SHA256=`8eeb5e9489eb13029588851accc572aacbab05951be2da4cb2155ff42b687036`。`p1_model.gd`与f54e9fd字节一致，hash=`0c4eb9a65dd6962eb63cece72102fb29363eaa149378ce60ed28b91891324514`。这些事实支持交接第43–45行的固定产物声明。

**问题与保留项：**

1. **高/中/低返修问题：本次未发现。** 作者最终16条渲染argv/退出码齐全，文件级证据与交接一致。
2. **待验证：历史渲染。** 仅最终轮16条argv保留；前两轮每轮16次且均Exit0为作者历史陈述，缺少对应冻结草稿/完整日志，无法独立复证。`checks/manual-review.md`第16行已明确此限制，未用末轮hash证明旧稿；不影响最终交付的文件及派生抽查通过。
3. **待验证：全过程产品写入归因。** 交接已明确Claude并行迭代、不声称整树冻结。验收当前P5 HEAD为`6f301a72500f651eae4d088c96fd8eae69c8e08c`，另有main/view、D1测试和r2b证据等工作树变化。归档脚本可见写入集中本研究批次，固定包/旧批次/模型可核对；缺少全过程进程级写入记录，不能独立证明作者历史上从未写任何产品文件，也不把并行变化归因本批越界。后续代码/证据不在本次验收范围。
4. **范围保留：** 用户逐名/逐形采纳、煤电大小款实质差异、第6发电款及正式18款、正式占格/朝向/锚/LOD、低分辨率识别、Godot导入与运行、网络/需求/存档机制、玩家理解及发布权利仍未验。交接和资源登记均未将其记为完成，本次不替用户批准。

交接统筹：仅新增本报告及上述临时QA输出；未改被验资料、产品、包、B或旧批次，未运行游戏，无commit/PR/push/merge，未改review状态，未自行呈用户。产品结果为研究封包与派生抽查通过；协作结果为独立证据与作者自查、历史陈述及未验范围分别记录。本次为完成回报，交统筹复核接收。
