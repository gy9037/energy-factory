# A3a 预检：R9a 五页代表图

**预检结论：FAIL；覆盖状态 PARTIAL。五个已看变体均存在明确不一致，0 页 PASS。** 这是 A3a 预检完成通知，不是最终 A3a，不是产品功能验收、统筹终验或用户美术批准。其他变体均 not-verified；不得以本报告直接签 R9b 通过。

## 身份、版本与证据

- 验收者：新独立 Codex A3 会话；用户指定 GPT-6-Astra，开发者身份为 GPT-6，精确 serving model/session ID 未暴露。阶段页记录的分派角色为 `term_4a40a9ff`，不是本工具独立认证的 session ID。本会话未参与实现、设计、资源制作；已读历史交接，非无上下文盲审。
- 固定产品 SHA：`f27b728992706a86b86df5b47b97b227bf44e652`，交付分支 `feature/ui-design-pack-r9`。R9a.done 已存在，状态 review。没有把可变分支头、R8 图或 R9b 未交付内容当候选。
- R = `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；D = `R/research/2026-10-30-ui-design-pack`；P = `R/product/energy-factory-art-p2-r2`；E = `P/docs/verification/evidence/ui-layout/r3s1`。以下路径缩写按此展开。
- 实际图采用 E/r9a/screenshots.csv 所指 `r9a/shots-pages/` 的归档完成 PNG；runner 原路径为 `/tmp/r3s1/shots-r9a-pages/`，本轮未读取该临时目录。5/5 PNG 完整解码、尺寸1280×720，SHA 同时匹配CSV与pages-records.json；每图身份、清单行号与完整哈希见[证据清单](a3a-precheck-r9a-evidence/manifest.json)。先目视，再完成哈希复核；结论仅在核验后落盘。
- `suite-r3r9a3/final-integrity.json` 记录 source_unchanged=true、pass=true，属于执行者运行证据，不等于视觉PASS。本轮另将 source-manifest 2471 项对固定SHA git blob校验：2443项匹配、0差异；28个 `.gd.uid` 在该提交不存在，完整列表保留于manifest。不能宣称2471项全匹配或从此证明可独立复现整个运行环境。
- 设计来自 `_authoring/data.json` 的 `variants.file`：A-01/A-05为pages-r3-income，其余为pages-r3；未用actual字段的hotfix2旧图。设计图、索引、HANDOFF和R9规格均固定本次SHA256。
- 恢复阅读：README、当前阶段、唯一Idea、协作试点、需求地图、锁定规范3/7/19/20/21/23、A3任务/计划、三份历史视觉报告及HANDOFF。旧“有限通过”只保留历史，不沿用到本轮。用户已明确授权此次预检，无新增决策请求。
- 图片能力探针实际成功：A-01效果图有湖河林丘、较小设备、三张右卡；实际图为黄色细纹草地、较大设备、右栏整体外框，收入1.20/累计12.00与六段路径可见。不是凭工具成功文本判读。
- 目视共10张源图（5实际+5设计），每批最多4张；另看1张G1局部双裁剪板。产品运行0次，按钮/键盘/保存/经济计算均未测。没有构建包验收。

## 逐项结果

全部为 **1280×720 / UI100% / day**。坐标以原图左上为原点，下面约数来自图片定位，不冒充运行时控件测量。六项中的PASS只指该项在该张图，不构成页面通过；至少一项FAIL即变体FAIL。覆盖PARTIAL不能抵销已证实FAIL。

| 页 | 布局结构 | 元素完整性 | 视觉样式 | 无裁切/遮挡 | 文案 | 关键动作同屏 | 变体/页面结论与覆盖 |
|---|---|---|---|---|---|---|---|
| A-01 | FAIL | FAIL | FAIL | PASS（本图） | not-verified，差异待绑定 | PASS（本图） | FAIL；仅1/12，另11 not-verified |
| A-05 | FAIL | FAIL | FAIL | PASS（本图） | not-verified，教程修订有依据 | PASS（本图） | FAIL；仅1/12，另11 not-verified |
| A-02 | FAIL | FAIL | FAIL | FAIL | FAIL | PASS（本图） | FAIL；仅1/12，另11 not-verified |
| A-03 | FAIL | FAIL | FAIL | PASS（本图） | not-verified，按钮词有差异 | PASS（本图） | FAIL；仅1/12，另11 not-verified |
| REG-LIST | FAIL | PASS（六卡/入口） | FAIL | PASS（本图） | FAIL | PASS（本图） | FAIL；仅1/2已有设计图，1920 not-verified |

本表文案not-verified表示文案逐字一致性尚未完成有效修订绑定，不把待解释差异算PASS；页面FAIL已有独立布局/样式依据。REG-LIST其余比例/夜间没有authoring对应图，按计划not-covered，不扩成已审12格。

### PC-01 共享外壳与右栏：FAIL

证据：四张A页与各自效果图；[A-01并排板](a3a-precheck-r9a-evidence/A-01-comparison.png)。

- 设计地图工具条约y56–108，高52；实际约y56–88，高32。设计控件顺序为「− / 场地总览 / + / 布局…」，实际为「− / + / 场地总览 / 布局…」。默认A-01/A-05/A-03设计“建造”有金边选中态及叠层图标，实际无同样选中态且换成闪电。
- 设计顶栏时间块约x188，实际约x139；金币、研究点随之左移。不是字体栅格化差异。
- A-01/A-05设计收入卡约[964,134,303,88]，实际约[954,113,322,96]；供电路径设计y233–397，实际y221–376；概况设计y407–570，实际y389–531。实际增加包住整个右栏的大圆角框，内卡边距压缩，底部两按钮约y645而设计约y632，右按钮贴到窗口边；不符合卡片位置/边距/框层级。
- 实际文字字重层级、按钮圆角/边框、节点字重与效果图不同；A-03升级禁用键实际灰色，设计为暗金色。即使都可读，仍不一致。
- 四页地图“已购8×8·64格”实际省去设计的“外围为永久地貌”说明；不能把缺失文字当数值差异。此为元素/文案差异，要求核对是否有明确设计修订。
- A-01已看收入1.20/秒、累计12.00、已记录10秒/售电24，六节点箭头按蛇形连续，概况及查看运营/扩建土地同屏；A-05为0/0、尚未产生收入、六段红色缺少、0台与2000金币。此处未见右栏横向裁切，不外推六场地标签态或高缩放。

### PC-02 A-05 新档：FAIL（外壳）；教程修订不倒退

证据：[A-05并排板](a3a-precheck-r9a-evidence/A-05-comparison.png)。CSV与runner均标new save · empty，world_t=0/save_seq=1；图中0台，不借demo冒充空档。教程停靠图底，跳过/查看入门教程完整同屏，未见覆盖。

效果图的“开始操作引导”与实际“查看入门教程”不同，但 `tasks/UI-IMPL-R3-20261031.md:40`、`:42` 明确GUIDE前用真实教程入口，本轮不要求恢复虚假高亮承诺。实际教程正文也有扩写；最终严格一致性需要修订图/覆盖关系，旧图不能自动证明该正文与按钮样式通过。页面已因PC-01失败。

### PC-03 A-02 建造态：FAIL

证据：[A-02并排板](a3a-precheck-r9a-evidence/A-02-comparison.png)、[G1局部板](a3a-precheck-r9a-evidence/G1-detail.png)。

- 设计建造栏x64–294（约230宽），实际x64–272（约208宽）；卡片设计约62高、实际约51高，实际首屏容纳8张而设计6张多，左栏/字号/卡片密度明显不同。实际地图有坐标标尺带，效果图没有；非仅真实数值改变。
- 底座/设备参数/供电路径三卡均在，但实际整体上移压缩，并增加约[955,459,320,64]黄色热风险框。效果图未有该第四块；需绑定正式修订，不能仅以“警告有用”当一致。
- 警告中“超过100 H”仍出现内部单位H（在图中换行后可见），与中文热量口径不一致；记FAIL，不判断其经济数值是否正确。
- G1预览绿色框确已仅围混凝土底座，未见R8那种包塔大框；但是C6预览格合法✓圆点被底座/预览压住，局部图清楚可见半圈，违反无遮挡及清晰合法标记。其余空格✓、取消、确认放置、结束建造均可见。截图不能证明所有✓资格计算正确。

### PC-04 A-03 选中态与G1：FAIL（整页）；紧致框仅本样本观察改善

证据：[A-03并排板](a3a-precheck-r9a-evidence/A-03-comparison.png)、G1局部板。实际选中G1高亮、其余设备淡化，金框紧贴主底座，不包塔/叶轮/副机箱，标签在下方，本图未见第二重框或遮住叶轮。对照 `r9-design-decisions.md` §3，新框不能按旧高塔外观机械要求倒退。

但本轮未测源坐标、描边向内及≤1px几何容差、净距≥4px，也未看四朝向/hover/徽章/边缘兜底。新造型专用效果图绑定仍缺；不得将这一张观察写成V-P2-03全矩阵关闭或G1用户批准。实际设备详情入口、L0状态与“暂停发电”相对旧图有增加/改词，需逐项版本化；寿命590对600可作为已运行10秒的真实状态差异，不列经济缺陷。页面PC-01仍FAIL。

### PC-05 REG-LIST：FAIL

证据：[REG-LIST并排板](a3a-precheck-r9a-evidence/REG-LIST-comparison.png)。六张卡、3×2结构、区域/运营/研究/设备页签、返回地图及六入口均完整可见。

- F01实际caption仍为“岩峡崖壁”；当前批准值是“开阔草甸 · 林丘环绕”，见 `decisions/2026-11-02-r9-f01-copy-and-1280-fields.md:22` 及R9d2 §1。不要求恢复旧PNG“湖岸草甸·连绵林丘”，但当前实际也不符合批准修订，因此FAIL；属于R9b待修不构成豁免。
- 设计卡首行y214、第二行y447，实际约y204/y435；缩略图实际顶角为直角，效果图卡顶圆角；字幕、标题及按钮的位置/卡片高度亦不同。选中导航和字体样式仍继承PC-01。
- F02–F06 caption也与旧PNG不同，例如F02实际“河道水域·岩峡崖壁”、F05同类通用词，设计分别为“曲流河湾·河岸林带”和“海湾·沙丘·岬角林”。用户F01决定明确其他场地按真实地貌字符生成，因此不擅自把其他caption改成F01句式；需要设计修订绑定后复核，不能声称旧PNG逐字一致。

## 地貌 v3 专项边界

**已验证观察**：四张F01主图在本次视口未见旧式矩形底色拼接缝、纯灰露底；REG六缩略图本次也未见灰色填边。实际已是连续草地观感，不继承R8截图来声称“R9a仍有同样矩形接缝”。

**尚未验证/未批准**：实际F01画面以放大的草纹和稀疏树丛为主，设计图有广阔林丘湖河/聚落，设备尺度与相机构图亦不同；REG缩略图的细碎草纹、岩/树尺度与效果图差异明显。v3生产资源差异须逐项说明适配依据，本次不代替用户接受最终造型，也不把它们统统豁免成字体或数据差异。R9d2 §4 已将F02/F03/F04/F06融合列needs-fix，保持开放。

1920、fit、最大pan、夜间、125/150、扩建/重入全未目视。执行报告 `UI-IMPL-R3-S1.md:958` 起列出的F01 1920/fit露边是执行者披露，本会话不冒称复现，也不关闭V-P1-01。A2六标签态右栏裁切不在本次五页状态中，亦不关闭。

## 后续与交接

- 本轮仅完成授权的五页代表预检；已看5/50张对应authoring已有图，余45 not-verified，不用PARTIAL签PASS。A3a其他页、A3b的36张、A3c矩阵均未做。
- 下一步等待R9b.done与统筹watcher的最终A3a提示。必须重新锁定R9b完整SHA、截图清单/候选包与设计修订，再逐变体独立对照；本报告只作问题导航，不能直接沿用结论签收。R9a.done不触发最终A3a。
- 本会话仅新增本报告、证据清单/对照板/局部板、done，并在A3任务追加交接；未改产品、设计源、release、旧证据；无commit/PR/push/merge，未批准地貌/G1，未关闭主任务。
- 协作结果：实现与验收分离，版本与图片有哈希链；历史图/运行断言未替代目视；文案批准与造型批准分开。仍有设计PNG与后续文字修订不同步、运行manifest含未入提交UID的追溯边界，均显式保留。

本次为预检完成通知，无需回复。最终A3a仍待R9b固定版本及统筹提示。

## 原图与哈希索引

并排板均为左设计、右实际，原图1:1、无裁切；画布2576×768（上48px标签、中央16px间隙），查看器可能缩小展示，可打开原图。G1局部板仅将标注矩形以最近邻放大2倍，不用于冒充完整视口。报告中的布局坐标为原始1280×720图坐标。

### A-01

- Variant：`A-01--1280-100-day--income1`；CSV第2行；scene=`demo-8 · 10 s online`；world_t=10，save_seq=1。
- 实际：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9a/shots-pages/A-01-1280x720-100-day.png`
- 实际SHA256：`fc8be9332dfc16b2af9fa3db832e8bf908f0d28f2adf7ecb7c657bfd3731ca45`
- 设计：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-01/mockup.png`
- 设计SHA256：`ca3ab6bbbb144d6d0e620f7cca60bb8b84d34c6643e94f837d1f30caf4e5ae2c`

### A-05

- Variant：`A-05--1280-100-day--income1`；CSV第38行；scene=`new save · empty`；world_t=0，save_seq=1。
- 实际：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9a/shots-pages/A-05-1280x720-100-day.png`
- 实际SHA256：`516299c26dd6a4274e63aeb7bb1421e82ac391be8c96955e43f11d01be4dbdbe`
- 设计：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3-income/A-05/mockup.png`
- 设计SHA256：`021ef77e3ce1d4552f33ca1d40c48cd3d57556d8b04059d318a16e6ab8dbb27e`

### A-02

- Variant：`A-02--1280-100-day`；CSV第14行；scene=`demo-8 · 10 s online`；world_t=10，save_seq=1。
- 实际：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9a/shots-pages/A-02-1280x720-100-day.png`
- 实际SHA256：`e2ef44c3910f90be11ae562cff5d0166e717683968e5ca265a5d2a3157705c3f`
- 设计：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-02/mockup.png`
- 设计SHA256：`f9936a1076cd73f5744addbc1d1c3452de4d1c49ea56b3446706795c655818e9`

### A-03

- Variant：`A-03--1280-100-day`；CSV第26行；scene=`demo-8 · 10 s online`；world_t=10，save_seq=1。
- 实际：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9a/shots-pages/A-03-1280x720-100-day.png`
- 实际SHA256：`8d0554e32e1dabb8b4626c9f2f4185836c7aba6561fe9447ed45a9c225b8a027`
- 设计：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/A-03/mockup.png`
- 设计SHA256：`6d99b015a8641bb11184d5841a8b5fcc6f3910508d67765d0774333042b6ba4b`

### REG-LIST

- Variant：`REG-LIST--1280-100-day`；CSV第50行；scene=`demo-8 · 10 s online`；world_t=10，save_seq=1。
- 实际：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9a/shots-pages/REG-LIST-1280x720-100-day.png`
- 实际SHA256：`b66fc0eaecf47f92946076ef16032012e27c0a942009d36df6386660740ccfe6`
- 设计：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/pages-r3/REG-LIST/mockup.png`
- 设计SHA256：`9d28587c09380f2496d4b9d4ecc69dc9753f57a5b2fffeeb48beb4765b024fd3`

记录时间：2026-11-02T20:41:55.522391+08:00。
