# FA-1 三款样张节点交接（2026-10-13）

状态：**review**。实际完成本轮授权的三款研究样例＋昼夜＋32/48/64表＋资源登记，交统筹完整性核对、用户风格确认；本人为作者只做自查，未宣布资源验收通过或产品可用。采用既有Codex美术执行例外，不改变Claude产品实施与未参与生成的产品角色→独立测试链。

当前交付根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-13-fa1-samples-v003/`；入口`README.md`。上级`research/RI-P5-formal-art-draft/README.md`指明当前批次。v001/v002自查稿保留；不覆盖B、原样张或产品。

## 1. 产品结果与预览

| 实际三款 | 候选语义ID／占格 | 本次设计 |
| --- | --- | --- |
| 基础机组 | gen-micro，1×1／1格；原候选微型机组别名 | 不对称低机房、转子与阶梯基座，非通用方底。 |
| 高载机组 | gen-highload，1×2／2格 | 高塔、支撑、后机房和端模组，以两格整台显示。 |
| 散热单元 | cooler-column，1×1／1格；原候选冷却柱别名 | 双风口/散热片与分离支脚，整台设施。 |

六份全细节SVG＋六份菜单LOD，真实r0两主题；透明4倍PNG、实际24/32/48/64彩色/灰度/黑形图、100%锚对照均已产。源中无文字、字体或自然地形；地形仅展示背景，没有新场地mask/机制。

重点可呈用户：

- 白天总览：`sheets/2026-10-13-fa1-overview-day.png`
- 夜晚总览：`sheets/2026-10-13-fa1-overview-night.png`
- 白天32/48/64：`sheets/2026-10-13-fa1-32-48-64-contact-sheet-day.png`
- 夜晚32/48/64：`sheets/2026-10-13-fa1-32-48-64-contact-sheet-night.png`

以上均有同名可编辑SVG。另有24px压力表，不把当前Demo小菜单的表现作为正式菜单充分验证；设计建议正式菜单48px附名称/占格，32px紧凑模式保留说明，64px较大预览。没有修改任何产品UI。

## 2. 实际调用与证据

本轮实际执行`python3 -B research/FA-production-tools/fa1_samples.py --output research/RI-P5-formal-art-draft/2026-10-13-fa1-samples-v003`，Exit0；使用已有rsvg-convert2.60.0与Python标准库，无安装/网络/采购。v003主流程40次rsvg调用＋补充24px表2次，全部Exit0；逐条argv/输出路径见`checks/render-commands.json`及`supplement-render-commands.json`。生成源码/参数/B tokens/开始授权/正式回执原字节归档`authoring/`。

75项自动自查0失败：源结构/hash、实际4倍alpha边界未裁剪、真实尺寸、地面锚和昼夜几何。321项交付核对0失败：源/条目关联、菜单灰度/黑形、PNG CRC、源透明度和像素bounds重算；系统ImageIO另抽32/48/64三个文件核尺寸。记录`checks/automated-checks.json`、`delivery-audit.json`、`imageio-size-check.json`。这是作者工具/静态/栅格自查，不是独立验收或游戏运行。

实际目视v003 9张：昼夜总览、昼夜32/48/64表、昼夜24压力表、基础白天100%锚图、高载夜晚100%锚图、散热白天透明大图；记录`checks/manual-review.md`。发现v001基础/散热剪影距离只有约0.072～0.074，去共同方底/改主体后v003约0.260～0.262；指标仅辅助。32px细节有限，48/64更明确；真实玩家识别仍未验证。

实际模型/provider/session工具未暴露，unknown；作者Codex PM。生成工具exec进程session为93016(v001)、29810(v002)、90693(v003)，**不是模型会话ID**。无commit/PR/push/merge，不分派或关闭正式任务。首轮补丁因上下文顺序不符未落盘，随后读实际文件定点修正；不是游戏失败。

## 3. 参数、登记和边界

局部样张用A-02 v0.3参数：U100/V75、96×72、padding12/30/12/12、地面锚12/30、统一缩放0.96、地面影(12,6)。完整源shape与实际alpha bounds另登记。Claude正式回执已实际读到（针对v0.2公式/方向），在A-02补接收说明；未冒充全部v0.3数值及实施落锁。样张新授权覆盖本次三款，不捏造四卡已答或取消全面生产守卫。

资源台账`resources.md`与`resources/resource-entries.json`含3条；每个实际源/LOD/PNG关联SHA。发行权属/NOTICE检查保持未验，预览仅用本机系统字体且不分发字体文件；没有原版或外部建筑素材。未采纳样例由批准正式源替换；采用后接入前查字体/依赖/导入，发布前复核权利。

本轮完整性核对已确认B全部80个现有文件前后哈希一致，P5工作树HEAD仍b7e291d且tracked无diff（原3项untracked保留），Windows固定包仍8eeb5e9489eb13029588851accc572aacbab05951be2da4cb2155ff42b687036。源/主流程只写研究目录，不读默认档或运行游戏。

未完成/未验证：r90/r180/r270实际美术、3/4格及L/T样例、其余15候选、状态/动画、真实Godot导入与地图缩放/遮挡/临边/合法状态叠加、首次玩家、用户风格与独立验收、发行权属/字体等。完整四卡及正式场地澄清仍未决；Demo地图默认不动。正式场地v0.4建议不因本次样图冻结。

最终文件清单：manifest列166个payload文件（源/构图SVG48、PNG90、JSON21、MD5、作者Python2），payload1,230,884字节；其中真实建筑全细节源6＋LOD6，不能把48个SVG混称48款建筑。SHA256SUMS包含166个payload＋manifest共167项，实际重算0不一致。manifest自身SHA256=`6bd73fd1d5a7c7b8dd28c85d935a71e2ea457159bafcc979ee3bb944e09cbfaf`，SUMS自身SHA256=`9292f7752f3b50ed856ba5445fa70a4361232dcfb997f694f5006b816e0f584f`；两者不递归自哈希。两层README共18本地链接已核可达。manifest及SUMS之外，本交接与上级入口另存，不计入payload。

## 4. 交接与协作结果

本节点为三款样张交付通知，不请求重新批准已授权工作。统筹先核manifest/hash/范围，再呈用户白天预览（夜版按需查看）；用户反馈样式取舍后安排定点修订。全面FA批次及场地相关工作等四卡与场地澄清，不借三样扩范围；产品接入仍由Claude按门禁实施。

产品结果：可编辑原创样张/真实检查表/台账与可追溯参数；协作结果：不等待Windows推进研究、依据新授权执行窄范围、作者自查与独立验收分开、未决不冒充确认。没有将样张完成当整个P5或正式版本交付。任务接收及review记录见`research/2026-10-13-FA1-three-samples-authority.md`。
