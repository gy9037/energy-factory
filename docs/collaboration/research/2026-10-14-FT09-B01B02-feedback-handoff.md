# FT-09 B01/B02 用户反馈修订交接 v002

2026-10-14；Codex PM／授权美术作者；status=review，不自验收、不关闭任务。实际模型/provider/session工具未暴露，记未知；未切换模型。无commit/PR/merge、无产品编辑／游戏运行、无采购／下载字体。

## 转用户的要点

- 风机上一批确实偏离v002方向，本次恢复高塔、宽三叶、蓝轴心、小控制柜，保留竖直体积与受光。
- 风机定位是低价、早期稳定电源；**三格是PM首轮布局测试参数，不是现实面积必需，也没有平衡证据**。建议后续优先比较两格方案，不能拿建筑高度当占地理由。
- 全22类占格、费用、能力、解释与合理性评估在[答复与依据表](2026-10-14-FT09-footprint-and-style-feedback.md)。起步链19格、四网段13格；重点再评G1、S3/U2长条及早期网络土地成本。拟改格数属下一版内容合同决定，本轮FT-01 v1.0.0全部名单／形状／能力／价格原样。
- B01/B02全部22设施移除整片占地灰板，改脚部淡接触影与短、渐淡的右下投影；只保留必要的小实体基座。首场地／孔位与邻机组合也同步重出。

## 先呈这三张（白天）

1. 风机／灰块旧新对比：
   `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b01-early-eight-v002/sheets/B01-feedback-comparison-day.png`
2. 早期八设施：
   `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b01-early-eight-v002/sheets/B01-eight-day.png`
3. 其余十四设施：
   `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b02-remaining-fourteen-v002/sheets/B02-fourteen-day.png`

同名SVG可编辑。总览／风机对比按可见轮廓裁去透明留白以展示外形（非地图比例，已标注），不改变源PNG、占地或命中。四向表保留各源fit；首场地组合才按真实落地坐标显示。夜色、四向、LOD、地表状态及孔位表用于检查，不要求用户重复评审夜版。

## 批次与固定交付

| 批次 | 完整绝对目录 | 数量／作者检查 | manifest SHA256 |
| --- | --- | --- | --- |
| B01-v002 | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b01-early-eight-v002/` | 8设施＋8地表＋6状态；108资产SVG＋284资产PNG；11组SVG/PNG预览；2055断言0失败，11最终图实际目视 | `9fade14beb62c3055848f2f618773edd57a7d6c2fd3b583954b0aa314a4e7069`；440固定文件 |
| B02-v002 | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b02-remaining-fourteen-v002/` | 14设施；140资产SVG＋448资产PNG；7组SVG/PNG预览；3729断言0失败，7最终图实际目视 | `0fe56ee302f6b431f49f3bb9eada18717eae9b6934a9625b0a295a2ee3b9b254`；628固定文件 |

两包均在绝对目录 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/deliveries/`：

- `FT09-B01-early-eight-v002.zip`：3,599,212B、442成员，SHA256 `05bb814611d1cb51d428c0bcef0f422952e59b151e3d393498ce37c634284965`。
- `FT09-B02-remaining-fourteen-v002.zip`：6,418,899B、630成员，SHA256 `acd0591235e6987be08dace80c0df8a494fceb406b2a2e1973fb470763824580`。

每批有resources.md、resource-entries.json、authoring/geometry.json、checks/final-author-check.json、checks/revision-scope.json、checks/visual-review.md、manifest.json、SHA256SUMS。包未包含可变派生checks/checks.json与Python缓存；固定检查快照已包含。封包与逐成员字节读回0不一致。额外对比表生成器在研究根 `research/FT09-feedback-revision-tools/compare.py`；核心资产生成／检查工具在各包authoring/，完整研究环境重现时一并使用根工具。

## 验证充分性与适配影响

**已验证（作者层）**：所有源／PNG尺寸与CRC、菜单边缘及灰/剪影alpha、四向真实占格、日夜bounds/锚一致、竖直高度、输入及快照hash；局部地影不含占地rect或footprint-ground，单层alpha≤0.08；B02影层按真实占格裁切，L/T孔未被地影填平。B01表头误差最大约2.27e-13px。21种非风机地图体块共168朝向／主题XML逐个与旧版一致；真实占格全部一致。

B02初稿168失败均来自24/32px菜单影触底，原检查JSON及生成器留在authoring/round01/；只上移菜单地影7源单位，按原透明边缘判据复验3729项0失败，未放松标准。B01已复验2055项0失败。作者目视18张最终表，不将数值剪影检查当新玩家识别通过。

**G1视觉适配**：上padding30→84；地面单位100×75与显示比例0.96不变；落地锚[12,30]→[12,84]，viewBox高度相应增54。源高塔98、叶片半径39，所有旋转／日夜几何登记；状态锚随实际地面锚修正。首场地按`P+s*(q-anchor)`合成。影子/高塔不扩碰撞区；此参数仍须Claude导入／密集邻接／地图边缘遮挡实测。

**依赖边界**：B03-v001未改。B04-v001仍依赖旧B01/B02，旧G1去叶主体、叶片枢轴和旧视框状态不能直接接新G1；用户确认新源后需新版本定点重绑定，全部状态组合复查。当前未声称动态光照／引擎动画／鼠标命中或玩家识别已完成。许可仍按登记限制，系统字体只用于联系表、不打包。

旧固定批次回读、两新包／登记读回结果：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-14-FT09-B01B02-v002-integrity.json`。旧v002概念、B01–B04及其他既有批次均保持原manifest和固定文件一致。产品存在Claude在途改动，前后git状态已留研究工具目录；本PM未触产品，不声称其工作树冻结或干净。

## 下一步与完成边界

请统筹核完整性并呈用户：①修订风机／淡地影方向；②是否另开内容合同迭代评估G1两格及早期网络。作者不独立验自身素材。产品接入由Claude按门禁执行；新形状、经济、图纸/教程/参考case变更须版本化合同后再实施，不能随美术偷偷改。当前是美术定点交review，非F1产品可测交付或正式美术验收完成。
