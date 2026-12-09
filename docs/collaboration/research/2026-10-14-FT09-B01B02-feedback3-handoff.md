# FT-09 第三轮用户美术反馈修订 v004

2026-10-14；Codex PM／授权美术作者；status=**review**，不称最终定稿或独立验收通过。实际model/provider/session工具未暴露，记未知；本会话执行、未切模型。无commit/PR/merge、产品写入／游戏运行／采购／原素材／字体下载或嵌入。

本次已读实际F1任务、前次交接/工具/素材、试点与地图；当前F1执行↔验证、FT-09美术分批，旧入口历史快照不覆盖新授权。未变更统筹任务头、重复派发或验收关闭。

## 三项差异及其余处理

| 对象 | v003 → v004实际变化 | 保持的边界 |
| --- | --- | --- |
| G2 太阳能阵列 | 按用户明确指令恢复v002形态：16小组恢复4组大面板，地图四向／日夜、菜单源与24/32/48/64彩灰剪影，共42文件逐字节与v002一致 | 仍4格、84E/s×日照；不是近似重画，也不改G3 |
| G3 太阳能电站 | 保留24组面板；将旧21×11服务箱改成50×30前面的控制房，加两窗／门／檐部细节，变配体块比例0.60→0.78；菜单对应房屋外形放大 | 仍6格、300E/s×日照；房屋和配套均在同一实例内，无新功能 |
| C1 散热风扇 | 取消两只突出屋顶的风扇；改为单风扇嵌入机箱前立面＋侧格栅。风扇开口直径28，机箱前面62×42，四边均有至少4源单位空间；圆环／叶片／轴心与顶侧受光、脚部淡影保留 | 仍1格、3H/s；风扇数量变化只调整图形，不改冷却/热/维护 |
| 其余19种 | 保留用户“基本没问题”的v003外形方向，包括U1住宅组团、N3/N4场院、S2十二单元、淡地影；本轮细节集中收整C1/G3，不大改已认可建筑 | 152幅地图体块XML与v003相同；没有借“细节优化”修改玩法或大量重设计 |

源视框、落地/状态锚与v003完全一致，真实占格/费用/能力/角色及FT-01全部输入保持。图稿里的构件不产生新实例。小尺寸/四向/夜色同步重出，用于检查；用户呈图仍只白天。

## 转用户先看这三张

- 三对象旧新对比（左v003／右v004）：
  `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b01-early-eight-v004/sheets/B01-feedback3-comparison-day.png`
- 新八设施：
  `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b01-early-eight-v004/sheets/B01-eight-day.png`
- 新十四设施：
  `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b02-remaining-fourteen-v004/sheets/B02-fourteen-day.png`

同名SVG可编辑；总览按可见轮廓等比fit，不表示统一地图比例。F01初始/扩建组合及L/T孔位新C1组合也已实际重出。

## 两批正式记录与包

| 绝对批次目录 | 数量／作者检查 | manifest SHA256 |
| --- | --- | --- |
| `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b01-early-eight-v004/` | 108资产SVG＋284 PNG；11组SVG/PNG预览；22逻辑资源；2181断言0失败、11表实际目视 | `60baed7d2a4c588a69dea918d84059756080734c304ef311092e2470bd575bcd`，441固定文件 |
| `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-14-ft09-b02-remaining-fourteen-v004/` | 140资产SVG＋448 PNG；7组SVG/PNG预览；14逻辑资源；3911断言0失败、7表实际目视 | `7e0668e0a9c9497145d5dac0b65f0f9e837d3dd2fa53dcff87fdc8b5facdba95`，627固定文件 |

包绝对目录：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/deliveries/`。

- `FT09-B01-early-eight-v004.zip`：3,865,551B／443成员，SHA256 `2e0a424be42bed4b2505b9b34c9beab4bf33505add89c606d13df536862e058a`。
- `FT09-B02-remaining-fourteen-v004.zip`：6,485,438B／629成员，SHA256 `dfb71244f5d2e9aa9741e034e8769d64a05450dcb9603e1fa29a13b73d447854`。

来源/使用限制与每项资产登记：resources.md／resource-entries.json；全部文件固定清单manifest.json／SHA256SUMS；作者检查checks/final-author-check.json／visual-review.md／revision-scope.json；G2精确恢复逐文件对照在B02的checks/g2-restoration.json。核心工具/输入快照/实际rsvg argv均在各批authoring/checks；研究包不含可变派生checks/checks.json与缓存。

## 验证与剩余边界

**作者已验证**：6092断言0失败、0设定剪影警告，18最终PNG逐张目视；原CRC/边缘/输入hash/四向/日夜几何/LOD判据不降低。新增核C1风扇开口全在机箱前面、宽高比例28/62与28/42，G3房屋前面放大，G2恢复42文件与旧版完全一致。全部源视框/锚/真实占格不变，19未涉及设备152地图体块原样。

两新包逐成员hash/ZIP CRC回读0不一致，13旧批次4995固定文件全部原样。记录 `research/2026-10-14-FT09-B01B02-v004-integrity.json`。产品有Claude在途改动，研究工具目录记录前后只读git状态；PM未写product/、未跑游戏，不宣称产品冻结/工作树干净。

**仍未验证**：新C1/G3是否获用户风格确认、小尺寸玩家识别、引擎贴邻/命中/状态遮挡/性能/实际缩放、发布许可。字体仅联系表用系统声明，源不带字体或第三方位图。作者自查不是非作者验收，本轮不自行把v004叫最终版。

**后续B03**：复用已存在 `research/RI-P5-formal-art-draft/2026-10-14-ft09-b03-field-components-v001/`（六场地/九类组件、已有作者438检查及8表），接续场地收整与新设备组合，不重做素材调查，不改变真实mask或区域层冻结决定。本次未覆盖B03源；B04旧风机/状态绑定仍需新源定点适配与实际验证。

产品结果＝第三轮反馈修订、可编辑源/PNG/登记/包交review；协作结果＝遵从G2精确恢复，保留已认可对象与旧版本，作者与独立/用户验收分开，未悄改参数或关闭任务。请统筹核完整性后呈用户确认新C1/G3；这是交付通知，仍须风格评审，不表示整个F1阶段结束。

## 用户确认定版（2026-10-14 23:22，后续记录）

用户原话：**“这一版整体没什么问题了。继续推进”**。统筹本轮明确 v004 为 B01/B02 用户确认定版；时间来自 `tasks/F1-formal-playable.md` FT-09 行，精确秒未知；本会话接收核查时间 2026-10-14 15:23:03 UTC。

- B01 v004 包 SHA256：`2e0a424be42bed4b2505b9b34c9beab4bf33505add89c606d13df536862e058a`。
- B02 v004 包 SHA256：`dfb71244f5d2e9aa9741e034e8769d64a05450dcb9603e1fa29a13b73d447854`。
- 两包本轮实际重算一致；目录、manifest 和包完整信息：`research/2026-10-14-FT09-B01B02-user-finalization.json`。

此前“用户未确认／review”是交付当时的历史状态；当前**用户美术定版已确认**，不覆盖历史。冻结目录/manifest/包原样不动；这不等于独立验收、Godot 接入或实机通过。后续若需改定版素材，先交用户/统筹确认，另建版本。

B03 接续六场地 v001 研究稿制作新 v002，使用 FT-01 v1.0.0 原始 mask 和 v004 建筑；B04 随后按新定版适配。
