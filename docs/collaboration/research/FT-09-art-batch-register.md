# FT-09 常备正式美术批次台账

2026-10-14，Codex PM自管制作流水线；统筹调度/门禁与验收职责不转给作者。本表只管研究区批次，不标游戏任务Closed。

| 批次 | 内容 / 依赖 | 实际状态与路径 |
| --- | --- | --- |
| B01 | T1-00早期8设施：G1/C1/U1/R1/N1–N4；四向/昼夜/菜单LOD；F01首场地8组件与基础状态。FT-01 v1.0.0 / A-02局部参数。 | review；research/RI-P5-formal-art-draft/2026-10-14-ft09-b01-early-eight-v001/；108资产SVG＋284资产PNG，另10组SVG/PNG联系表。96项菜单边缘失败已留档并修复，最终1784作者断言0失败、10图目视完成；登记/454文件manifest/456成员研究包回读通过。manifest=67a7f0a4ff213f019d7cc5ec96c9b434c1125be9004e23b2234bdc3a538ab535；包a40ffdb504b8804820b82b1471b7047295ff18ea0fcab3ab6f8a8b6aa57a042d。非作者验收/用户确认/引擎接入待办，见research/2026-10-14-FT09-B01-handoff.md。 |
| B02 | 其余14设施四向/昼夜，重点3/4/6格与L/T孔；实际名单G2–G6/C2–C3/S1–S3/U2–U3/R2–R3，以FT-01同版为准。 | review；research/RI-P5-formal-art-draft/2026-10-14-ft09-b02-remaining-fourteen-v001/；140资产SVG＋448资产PNG，7组联系表，作者3171断言0失败；G6右边/R2顶边初稿失败保留并修源；633文件manifest=44e31dbf0375c471ed69ff1bad96cf48d78d6cca1a72111b69a01efea7fb4dcf。包/交接见research/2026-10-14-FT09-B02-handoff.md；未验收/未接入。 |
| B03 | 六场地地表层＋9类新增水岸/林地/岩谷组件；F01既有组件引用复用。 | review；research/RI-P5-formal-art-draft/2026-10-14-ft09-b03-field-components-v001/；30资产SVG＋30资产PNG、8组预览，438作者断言0失败；自然曲线/岸缘仅在真实禁建mask内，六夜色已目视，风格/引擎未验；manifest=772bec4c6bce073fee08f5415eb82c1e90259a1f006ad04848f2b4670e6185ec，包51ea63754c9f07ea4ad388305f3d093314a3613abd265970729e86f7e11a5394。 |
| B04 | 全22设施四向/日夜的选中/焦点/悬停；六状态复用与角色约束；风机/储能/维修分镜、风机可动层。 | review；research/RI-P5-formal-art-draft/2026-10-14-ft09-b04-state-motion-v001/；596资产SVG＋596资产PNG、6组预览、27逻辑资源；3692作者断言0失败、六表目视；维修预览重叠原图保留并修正。manifest=7b859a482cc39c21c428765e5144dec56f3e4c3982fcb5e302f0ec6edab63128；包7cfd0736ffc2bf312144fe7b0d998956d0d3e323206dfd725a0c99a1138d6379。非作者验收/用户确认/实际缩放、密集遮挡与引擎动画仍待，非已实现动画。 |

正式任务（FT-08/FT-10/产品验收）优先，空闲恢复下一未完成批次；不等待额外重复派工、不自动采购或接入。批次独立冻结/登记/manifest/hash；作者检查、非作者验收、用户风格确认和Godot运行分层。整批检查与交接后更新状态review，未经验收不标accepted/integrated。

2026-10-14用户反馈后的最新修订（上表v001作为历史原样保留）：

| 修订 | 最新状态与产物 |
| --- | --- |
| B01-v002 | review；`research/RI-P5-formal-art-draft/2026-10-14-ft09-b01-early-eight-v002/`。8设施阴影全部修订、G1恢复v002高塔三叶方向；108 SVG＋284 PNG，11组预览，作者2055断言0失败，11图目视；manifest `9fade14beb62c3055848f2f618773edd57a7d6c2fd3b583954b0aa314a4e7069`，研究包 `05bb814611d1cb51d428c0bcef0f422952e59b151e3d393498ce37c634284965`。G1局部源上padding/锚30→84，真实3格保持。 |
| B02-v002 | review；`research/RI-P5-formal-art-draft/2026-10-14-ft09-b02-remaining-fourteen-v002/`。14设施去整片灰板、改局部淡影；140 SVG＋448 PNG，7组预览，作者3729断言0失败、7图目视；168菜单边缘失败已留档并修源、原判据通过。manifest `0fe56ee302f6b431f49f3bb9eada18717eae9b6934a9625b0a295a2ee3b9b254`，研究包 `acd0591235e6987be08dace80c0df8a494fceb406b2a2e1973fb470763824580`。21非G1地图体块与旧源XML逐个一致；只改影层。 |

占格评估：`research/2026-10-14-FT09-footprint-and-style-feedback.md`，提出G1两格等候选，未改FT-01或实施。修订交接：`research/2026-10-14-FT09-B01B02-feedback-handoff.md`。B03-v001仍原样；B04-v001仍绑定旧B01/B02，**不得直接与新G1组合**；新源用户确认后需定点重绑定风机去叶主体/枢轴/状态视框，并复验全部新图叠加，不冒称动画或引擎接入已完成。

2026-10-14第二轮用户反馈后的最新批次（v001/v002均保持冻结）：

| 修订 | 最新状态与产物 |
| --- | --- |
| B01-v003 | review；`research/RI-P5-formal-art-draft/2026-10-14-ft09-b01-early-eight-v003/`。C1重设计护罩双风扇；U1协调三户住宅/小接入柜；N3/N4围栏场院及检修留白。108资产SVG＋284 PNG、11组预览，2165作者断言0失败、11表目视；manifest `31b3ae2de0fdd6e318eea5ba933e9963178e0fd87efdaf86c13fca3801285a34`；研究包 `09cc9c5ab26f0307a67c565dd85c6f41b2baa2237b23418d126ad86293fd1770`。占格/源视框/锚较v002无变化。 |
| B02-v003 | review；`research/RI-P5-formal-art-draft/2026-10-14-ft09-b02-remaining-fourteen-v003/`。G2/G3为16/24小型面板组，G3配套设备缩小；S2为12储能单元及配套设备；仍各一个实例、能力不变。140资产SVG＋448 PNG、7组预览，3869作者断言0失败、7表目视；manifest `b34a455ac9711a410ffc238f8aa95d48c402c606e85857035f70b6f49d3ddec8`；研究包 `f1d40fb77bd36a27639df4eca01a73ebb6e558d8b6fb25d464bdf4f45675ea50`。 |

本轮交接 `research/2026-10-14-FT09-B01B02-feedback2-handoff.md`；读回 `research/2026-10-14-FT09-B01B02-v003-integrity.json`：11旧批次3928固定文件不变、两新包及登记hash0不一致；15未涉及设备120地图体块XML与v002一致。B03场地源原样，F01组合与新C1孔位示意已重出；B04依赖仍待新版本重绑定/组合验证。作者检查不作为非作者验收或引擎接入结论。

2026-10-14第三轮反馈最新修订（此前所有版本保持冻结）：

| 修订 | 最新状态与产物 |
| --- | --- |
| B01-v004 | review；`research/RI-P5-formal-art-draft/2026-10-14-ft09-b01-early-eight-v004/`。C1改单风扇嵌入机箱前面、侧格栅；风扇开口完整位于前面内，尺寸比例/四向日夜实际检查。其余保留v003。108资产SVG＋284 PNG、11组预览，2181作者断言0失败、11表目视；manifest `60baed7d2a4c588a69dea918d84059756080734c304ef311092e2470bd575bcd`，研究包 `2e0a424be42bed4b2505b9b34c9beab4bf33505add89c606d13df536862e058a`。 |
| B02-v004 | review；`research/RI-P5-formal-art-draft/2026-10-14-ft09-b02-remaining-fourteen-v004/`。G2的42源/PNG与v002精确相同，恢复4组大面板；G3保留24面板组，控制房前面21×11→50×30并加门窗、变配设备0.60→0.78。140资产SVG＋448 PNG、7组预览，3911作者断言0失败、7表目视；manifest `7e0668e0a9c9497145d5dac0b65f0f9e837d3dd2fa53dcff87fdc8b5facdba95`，研究包 `dfb71244f5d2e9aa9741e034e8769d64a05450dcb9603e1fa29a13b73d447854`。 |

v004交接：`research/2026-10-14-FT09-B01B02-feedback3-handoff.md`；读回：`research/2026-10-14-FT09-B01B02-v004-integrity.json`。13旧批次4995固定文件不变，19未涉及设备152地图体块与v003一致，所有源视框/锚/占格无变化。用户未确认新C1/G3为最终稿，仍review。B03下一步复用已存v001场地稿进行收整/组合；B04依赖适配未关闭。

2026-10-14本轮节点：FT-02 v1.0.1 R1/R2产品定点复核已通过、可交独立审（research/2026-10-14-FT02-v101-pm-recheck.md）；随后B02→B03→B04均实际制作/检查/登记/封包交review。B01–B04合计874资产SVG＋1358资产PNG，31组预览；不是874种建筑，也不是产品美术接入完成。全部2416固定文件回读0不一致（research/2026-10-14-FT09-all-batch-integrity.json），正式工作树仍4f70ca4且干净。作者阶段这四批交付完成，后续非作者/用户/引擎反馈继续定点迭代，不自行放过实机缺口或关闭FT-09。

## 用户确认定版（2026-10-14 23:22，后续记录）

用户原话：**“这一版整体没什么问题了。继续推进”**。统筹本轮明确 v004 为 B01/B02 用户确认定版；时间来自 `tasks/F1-formal-playable.md` FT-09 行，精确秒未知；本会话接收核查时间 2026-10-14 15:23:03 UTC。

- B01 v004 包 SHA256：`2e0a424be42bed4b2505b9b34c9beab4bf33505add89c606d13df536862e058a`。
- B02 v004 包 SHA256：`dfb71244f5d2e9aa9741e034e8769d64a05450dcb9603e1fa29a13b73d447854`。
- 两包本轮实际重算一致；目录、manifest 和包完整信息：`research/2026-10-14-FT09-B01B02-user-finalization.json`。

此前“用户未确认／review”是交付当时的历史状态；当前**用户美术定版已确认**，不覆盖历史。冻结目录/manifest/包原样不动；这不等于独立验收、Godot 接入或实机通过。后续若需改定版素材，先交用户/统筹确认，另建版本。

B03 接续六场地 v001 研究稿制作新 v002，使用 FT-01 v1.0.0 原始 mask 和 v004 建筑；B04 随后按新定版适配。

## B03 接续 v002（v004 用户定版后）

review；`research/RI-P5-formal-art-draft/2026-10-14-ft09-b03-field-components-v002/`：30资产SVG＋30PNG、15逻辑资源；44SVG/44PNG定版建筑原字节引用，11预览；作者1271断言0失败，11表目视，5639历史冻结文件原样。manifest `effca5913eee70649dfbc6a3700f44ffb9ff1edc285bde908c90f09694e72605`；包 `48b413cbf7b833dfe981be53b09885c0fd2eb8aa79814f9fd835c9430e162699`。六场地/17扩建/mask不变，78静态摆放仅证明占格/组合，未证经营。handoff=`research/2026-10-14-FT09-B03-v002-handoff.md`，完整性=`research/2026-10-14-FT09-B03-v002-integrity.json`。用户/非作者/引擎仍待；B04接续重绑定v004。

## B04 接续 v002（交付记录2026-10-15）

review；`research/RI-P5-formal-art-draft/2026-10-14-ft09-b04-state-motion-v002/`：596资产SVG＋596PNG、27逻辑资源、6预览；绑定已定B01/B02v004，作者3724断言0失败、6表目视，八份风机静态源重组与定版PNG零像素差，5847历史冻结文件原样。manifest `996d195b9eaa85dea6c04bc3ab66d7e979d42f775b9aa76edce749b7f827dd07`，包 `bc41c47f245783809900963fc5639d200326b9d180c3bc64611dc2fc6876943a`。handoff=`research/2026-10-15-FT09-B04-v002-handoff.md`。作者不自验，真实动画/Godot/UI/Windows未验；原v001只作历史，不混与新G1。
