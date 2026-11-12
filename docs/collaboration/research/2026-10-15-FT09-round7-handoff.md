# FT-09 第七轮地图修订交接 v005-regional

2026-10-15；依据用户19:44反馈。作者：Codex PM，沿用用户授权美术执行例外；精确运行模型/provider/session未暴露，未知。**状态review：供统筹核对后呈用户，不代表风格已获批、合同已生效或独立验收通过。**

## 本轮结果

| 用户反馈 | 本轮产物／结论 | 性质 |
| --- | --- | --- |
| F02/F06名称难懂 | 建议“赤岩台地→黄土山地”（功能名：台地工业区）、“都市河洲→江边城区”（功能名：河网综合区）；旧合同名/上一图名/建议名有完整交叉表，ID不变 | PM提案，待用户确认 |
| 六场环境楼房/田舍不能雷同 | F01田舍；F02土拱院；F03林场木屋；F04错台挑廊；F05多层港区连廊楼；F06板楼/塔楼/商业裙房。各有中国区域设计意向和文字参考，不宣称复原真实地区 | 已绘制并作者目视；审美认可待用户 |
| F05岛上可建 | 新岛为沙岸＋草地，推导**8格新增候选净地**，可容纳原G2 2×2或G3 3×2形状；建议并入F05-E3，以原135C/格计增量**1080C** | 几何/算术已查；具体mask与扩建归组待批准，未写生效数据 |
| F03湖泊不自然 | 撤两块独立圆片水面，改成主河连续岸线、宽窄过渡与局部回水湾 | 已绘制并作者目视；自然程度待用户 |

F05不增跨水/航运：按已读FT-01 §3.1和实际`flow.gd`的gather/route，同场网络按层容量聚合，岛仍归F05；玩家在同场平移/缩放后选择建造。散热正交接触规则不变，不存在跨海冷却。该判断是合同/源码读取，**没有游戏运行验证**。

## 给用户优先看的图（绝对路径）

1. 六场聚落对比：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-15-ft09-b03-redraw-v005-regional/sheets/settlement-regional-compare-day.png`
2. F03水体前后：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-15-ft09-b03-redraw-v005-regional/sheets/F03-water-revision-day.png`
3. F05岛地前后/建造态：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-15-ft09-b03-redraw-v005-regional/sheets/F05-island-buildable-proposal-day.png`
4. 六场总览：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-15-ft09-b03-redraw-v005-regional/sheets/B03-six-fields-day.png`

同名SVG可编辑；单场、叠加和接缝图在该批次`sheets/`、`overlays/`。建造标志仅示意建造时显示，平时不显示，未烘入常态地貌。原画先整图绘制，再按格技术裁片。

详细命名／六场参考／聚落差异／mask预算：
`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-15-ft09-b03-redraw-v005-regional/design-notes.md`

机器可读对照：同目录`name-crosswalk.json/.csv`、`mask-delta-v004-v005.json`、`F05-island-mask-impact.json`，含坐标、形状锚点、来源文件SHA和未实施声明。

## 检查与完整性

- 6张地图、11逻辑资源（6场＋沿用5设备增量）；2944常规裁片＋2944可选gutter；32编辑层。5设备增量不是本次新版本，字节保留。
- 生成检查 **3523/0**；文件/格位/图层/冻结区作者审计 **16802/0**；8张最终PNG实际目视。记录在批次`checks/`；`prepare_impact.py`复现4份方案数据，无字节变化。
- 直接整图裁片回拼通过；SVG编辑层回组精确。PNG层单独混合最大通道误差按场为6/2/3/3/3/4，已披露；默认使用合成裁片，不将此项冒称像素精确。
- 6238索引文件；ZIP 6240成员、37,455,316字节，CRC与所有成员SHA核对无误。
- manifest SHA256：`318c4d832bfbb7454b2c95b5ce7f51a371431d94fddc666c21f64e0236e621c2`
- ZIP SHA256：`c0d4cb769da657591cebdbbb5828b4a719b2ffd23c85b2a9c6d01140f6ddbe34`
- ZIP：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/deliveries/FT09-B03-redraw-v005-regional.zip`
- 完整性JSON：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-15-FT09-B03-regional-v005-integrity.json`

审计核过四旧批2528载荷、前阶段v003的1760载荷、v004的6226载荷、四旧包与固定M1包未改变。F01已认可原画保留字节；F02/F04/F06地面域不变。新地域聚落只是静态环境，不新增第23设施。本批无产品写入、游戏运行、默认档访问、commit、PR、merge或任务关闭；未清理其他执行者产物。

## 仍须分开决策／验证

1. 用户确认F02/F06建议名、六场聚落差异与F03/F05效果。作者不自验；统筹核完整性后呈用户。
2. **接入前收口整个新mask**：本批相对生效合同净地仍为F01 115/128、F02 204/210、F03 282/246、F04 282/250、F05 309/358、F06 597/693。不能用“岛多8格”掩盖整场仍少49格；全场扩建成员/成本尚未划定。
3. F05岛8格建议归E3、1080C仅增量预算；不能宣称原45格E3直接改53格即最终定案。无新免费已购地。
4. F03相对v004候选新增12格、移除4格，净+8；未来须检查这4格旧设备冲突，不能自动删设备。其他四场候选mask未改。
5. 后续执行者另做正式合同/数据、实际引擎采样/遮挡/命中、经营/扩建/保存兼容验证。本批未验证夜景、实际窗口辨识或性能；不入当前M1，不覆盖冻结资产。

阶段产品结果：本轮要求的修订图、命名对照、区域设计注记、岛地影响与预算均交付review。协作结果：按作者例外只写研究区，事实/提案/待验分开，保留旧批和原M1，精确模型/session未知明示，不代替统筹或独立测试角色。
