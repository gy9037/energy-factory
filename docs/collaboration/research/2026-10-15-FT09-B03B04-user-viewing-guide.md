# B03 / B04 看图说明（白天版，2026-10-15）

本次确认**场地图的地形表现、建筑与地图的协调、状态及动效样式**。建筑沿用已确认的 B01/B02 v004；区域选择图保持冻结。所有图均为静态美术预览，实际游戏接入后再验证操作与动画。

## B03：六场地——先看整体，再看地形

先看 [六场地白天总览](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b03-field-components-v002/sheets/B03-six-fields-day.png>)。场地名称、面积和禁建分区均对应 FT-01 v1.0.0：

| 合同 ID / 场地 | 尺寸 | 这次的主要看点 |
| --- | --- | --- |
| F01 平原试验站 | 16×12 | 开阔草地、岩脊、早期八设施组合 |
| F02 河湾工厂 | 20×16 | 河道贯穿并分开两岸，曲线河岸融合地面 |
| F03 林间台地 | 24×18 | 林带进入场地内部，空地形成不规则分区 |
| F04 峡谷厂区 | 28×16 | 体积岩层分割厂区，谷底保留连接空间 |
| F05 海岸工业区 | 28×22 | 海岸曲线与工业地表融合 |
| F06 综合基地 | 36×26 | 大场地同时有河道、岩岛与多类设备组合 |

重点放大看 [河湾](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b03-field-components-v002/sheets/B03-F02-day.png>)、[林间](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b03-field-components-v002/sheets/B03-F03-day.png>)、[峡谷](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b03-field-components-v002/sheets/B03-F04-day.png>)、[海岸](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b03-field-components-v002/sheets/B03-F05-day.png>)。

新增的是六张地表构图及九类水岸、树林、岩谷、铺地组件；已定建筑的竖直体块、比例、地影和占格保持。格角弱化，地形进入场地内部；没有增加水力、砍伐、采矿或道路功能。

主图以**全扩建状态**示意，蓝虚线标初始土地；建筑摆放不代表新档赠送。可对照 [河湾初始土地／全扩建](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b03-field-components-v002/sheets/B03-F02-ownership-day.png>)。水域含绿岸、岩缝、树林间留白仍属于原禁建格，实际建造提示将依据合同格位判断。

## B04：状态与动效——依次看三张

| 看图入口 | 图中名字与状态 | 主要看点 |
| --- | --- | --- |
| [选中／焦点／状态叠加](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b04-state-motion-v002/sheets/B04-states-day.png>) | G1风力发电机＝暂停；G4燃煤发电厂＝超温；G5大型燃煤电厂＝已耗尽；G6燃气发电厂＝热损坏；C3冷却塔、R2研究中心展示轮廓 | 告警与建筑是否易辨，选中实线／焦点虚线是否清楚；轮廓保留多格孔位 |
| [维修／自动维护／风机分层](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b04-state-motion-v002/sheets/B04-repair-assembly-day.png>) | G4维修进度；G6自动维护设置；G1风机转子 | 维修和设置标记是否容易区分，风机仍保持已确认的立体外形；自动维护图标不表示正在修理 |
| [风机／储能／维修分镜](</Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b04-state-motion-v002/sheets/B04-motion-day.png>) | 风机叶片转动、储能流向、维修进度比例 | 动作表达是否清楚；储能符号共用于 S1储能电池柜、S2储能电站、S3快充储能站 |

新增全22类建筑的四向选中／焦点／悬停层，以及三类动效分镜。维修进度按真实计时显示，储能箭头按实际充放显示，动画不产生额外电能或收益。暂停图标表示主动暂停发电；太阳能夜间零出力、燃气无需求待机另行表达。

**确认重点：**地形是否自然、分区是否清楚；建筑与环境是否协调；选中、告警、维修是否容易识别。夜色资源已保留，本次只呈白天。实际缩放、密集遮挡、点击与动画播放仍需接入后验证。
