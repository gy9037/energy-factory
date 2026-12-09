# ART-UI-REMAINDER 非作者 PM 首验

日期：2026-10-26（Asia/Singapore）。结论：**needs-fix，定点补齐 P2-01 后复验**。

原 P1「14 张空白图被当作有效父页面证据」已修复：本次亲自目视新 18 张父页面截图，独立核算全部记录及像素统计，确认有效内容和页面对应。46 个设计、92 个素材、B0/B1/B2 数量、封存与消费者 SHA 均通过。当前退回原因是保存图标的成功语义没有落实为明确的消费状态约束，不是截图仍为空白，也不要求整批重画。

## 身份、对象与权限

- 首验者：Codex PM，本批素材及 P1 返修的非作者。此前参与任务分派；本次独立读取交付、消费者源码和图像，不宣称第三方盲审。
- 制作者：OpenCode / `concertcalendar/gpt-6-astra`；session `ses_e88eca664ffeSarT5GvRd7EYPH`。本报告不是制作者自验，也不代替 OpenCode 统筹终验。
- R（研究根）：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`。
- D（被审交付）：`R/research/art-ui-remainder-20261024/`。
- P（只读消费者）：`R/product/energy-factory-art-p2-r2/`。
- 任务：`R/tasks/ART-UI-REMAINDER-20261024.md`。本次按用户只读要求，仅新增本报告；不改任务状态、素材、产品、交付说明或旧封存。没有 Godot 导入、素材生成、commit/PR、外部消息或子代理。
- 已读 HANDOFF 顶部 P1 返修段及其边界、verification/inventory/mapping/manifest/inputs，以及 build.py、verify.py、preview_tools.py。遵循 game-art-production 的规格、实际消费与视觉/技术分开验收要求。

## 分级结论与返修要求

### P1-01：旧空白证据问题已解决，无新增 P1

**已验证。** 新 `D/evidence/p1-r1/pages-{100,150}-{0..8}.png` 全部有相应页面内容；18 份实际 DOM 的身份、可见性、矩形和逐案 JSON 一致，54 组全图/目标/标题像素统计独立重算一致。旧 `D/evidence/pages-{100,150}-{2..8}.png` 共 14 张仍是单色空白，只作为故障负控和撤回记录使用，绝不作为有效视觉通过证据。旧图 SHA 与修复前封存一致。

旧交接关于「22 案 DOM」的结论不能重新解释为 22 张有效父页面截图。顶部 P1 覆盖说明已明确这一点；本报告只使用新 18 张做父页面验收。

### P2-01：保存图标的成功语义缺少消费条件，需定点返修

**已验证的事实：** `assets/efui-icon-save.svg:1` 的软盘下部内置绿色勾；原尺寸 32×32 PNG、两张联系表和 `evidence/representative.png` 均可看见。`mapping.md:26` 将它列为 `normal`、映射到 formal_main/operating_feedback，`manifest.json:706` 起对应条目同样没有限制成功状态。代表预览以“保存状态”这一通用标签展示它。

但 `P/src/formal/formal_main.gd:908` 的 `_refresh_save()` 包含操作补算/排队、已保存、保存故障、只读、离线补算、破产等不同分支；保存故障和只读分别在 919、921 行。图案的成功勾不是中性的软盘轮廓。

**PM 判断/推断：** 若开发按当前通用映射给所有 SaveState 加上此图，失败或只读旁仍会显示成功勾，可能产生状态误导。目前尚未接入，不能说产品已出现这个缺陷；问题在交付的语义契约尚不完整。父页面 8 已用 error 图标表现故障，但未证明顶栏 SaveState 同时如何处理。

**最小修复：** 作者明确约束该带勾版本仅用于现有“已保存”成功分支，其他分支使用已有适合的状态符号或不显示该图；在 mapping、manifest 的说明/状态约束和代表预览中一致落实。无需新增业务、无需扩大到整批重画，允许保留全部 92 个素材原字节。若作者选择改为中性软盘，也须同步源、PNG、联系表和 SHA，不由 PM 代改。

**复验退出条件：** 提供成功、保存故障、只读/处理中至少三类对照；成功勾不出现在非成功行，动态原生文字保留；映射明确对应既有状态条件；更新证据及新封存，旧封存保留。PM 只复查该差异及受影响证据，再交统筹终验。此项是本次 `needs-fix` 的唯一 P2 阻断项。

### P3-01：版本说明需区分初始盘点与最终消费者快照

**已验证。** `inventory.md:4` 仍写 `30b63068c1cc7ec152763c37ced93abde3fa0b12` 和 art-v2 WIP；`inputs.json` 与当前 P/HEAD 均为 `114513505f4a347505aa51afd815f017a9660ab1`。当前 14 个消费者的实际字节既匹配 inputs，又逐项匹配当前 HEAD 的对应 blob；因此没有消费者漂移证据。

请将前者明确标为“盘点时快照”，并指明最终交付基线是 inputs 中 HEAD+逐文件 SHA。本次初始核算时 tracked 工作树 clean，收尾时出现另一个测试文件的并发变更，见末尾记录；inputs 的 dirty 警告是历史描述，不应作为当前状态。此项是交接清晰度问题，不单独阻断素材。

### P3-02：代表页的“同字段/顺序”描述超过实际对照范围

**已验证。** `evidence/representative.png` 左侧有“研究…”按钮，右侧没有；`build.py:134` 起可核实。两侧资源示意都只列五项，没有呈现真实顶栏的全部字段与控制。该图已标明结构示意，适合看部件风格，但不能证明整栏字段无遗漏或保持完整布局。

请在本次定点返修中补齐左右对应，或把说明准确改成“抽取部件的子集对照”。这不表示科技符号缺货：`efui-icon-tech` 已在 manifest 与两张联系表中。此项不单独阻断素材。

## 独立技术核查

未执行会回写交付目录的 `verify.py`。在 `/private/tmp/art-ui-pm-review-20261026.py` 编写独立只读核算，使用系统已有 `/usr/bin/python3` / Pillow 11.2.1；结果写临时 JSON，本报告固定持久结论和 SHA。没有安装依赖。

| 项目 | 实际结果 | 结论边界 |
|---|---|---|
| 新设计/文件 | 46 唯一 ID；46 SVG + 46 PNG = 92 | 不把预览、参考图或状态复用计作新增设计 |
| 批次 | B0 14/28 文件；B1 11/22；B2 21/42 | 各批 manifest 的条目与总 manifest 一致，各批 SHA 全匹配；all 批次为 46/92 |
| 素材不变 | 92/92 实际 SHA = 总 manifest = `evidence/p1-before-assets.json` = `evidence/p1-r1/pre-fix-SHA256SUMS` | 证实 P1 返修没有改变这些素材字节 |
| 总封存 | 247/247 内容 SHA 匹配，实际纳入集合无缺项 | 排除规则为 `_ref/`、`work/`、`__pycache__/` 和名为 SHA256SUMS 的文件；不把 profile 当交付 |
| SVG/PNG | 46/46 尺寸、viewBox 与元数据一致；PNG 为 RGBA、存在透明和非透明像素；SVG 无 script/image/foreignObject/text 或外链 | 未烘焙动态中文；这不等于完成引擎导入 |
| 规格字段 | anchor `[0,0]`、消费路径存在、适用九宫格切片和小于源尺寸；display_size/状态/来源/审批基准已登记 | 九宫格数值合法不等于 Godot 渲染已通过 |
| 静态状态库存 | 按钮 normal/hover/pressed/disabled/focus；五语义条；selected；教程 current/pending/skipped + 共用 check | 是素材库存覆盖，不是运行时状态迁移全覆盖；保存语义见 P2-01 |
| 消费者 | inputs 的 14/14 实际 SHA 一致，亦与当前 HEAD blob 一致 | 版本固定见后附表；不凭 HEAD 单独推断内容 |
| 复用参考 | C1/S1/G2 菜单 SVG、F01 昼图共 4 个，副本=源=登记 SHA | 仅预览引用，不计新设计 |
| 本地引用 | index 203、representative 24、pages 52，共 279 次引用，0 坏链/远程载荷 | 重复引用计次；非 279 个独立文件 |
| 技能副本 | 自带 SHA 清单的 11/11 文件匹配 | `_ref` 不归入新素材权利声明 |
| 权利 | 总 manifest 与全部 46 条一致：项目署名 / All rights reserved / internal use only / third_party_artwork=false | 与 10-22 项目决定一致；这里只核登记与源构成，不签发商业发行或法律权利保证 |

三份脚本的产物写入目标均在 D；消费者只读采样，引用文件只读复制。结合 14 个消费者 SHA、初始 tracked clean、无产品接入步骤，**未发现本批交付引入产品素材或改变消费者的证据**。这不是对作者整个历史会话的操作审计：不存在全产品逐文件制作前快照，无法证明所有产品树历史上从未被写后还原。本次 PM 自身只读产品，收尾复核发现无关测试文件出现并发变更，具体记录在末尾，不能将整个产品树宣称为全程未变。

### 18/18 机械结果与两项负控

逐案将 `browser-dom.json` 与对应 `pages-*-dom.html` 的 `parent-result` 对照，核 ID/标题与 `pages.html` 的九个稳定目标一致；唯一可见 section、targetVisible、headingVisible、scroll=[0,0]、badImages=[]、fontStatus=loaded 全成立。矩形均落在所记 viewport 内；PNG 实际为 1600×1800，DOM viewport 为 1600×1713，两者未混同。

独立将全图、targetRect、headingRect 转 RGB，按记录整数边界裁区，重算 unique colors、最大通道标准差、非主色比例；18×3=54 组数值与原记录一致，全部满足 `unique>=32 && std>=3 && minority>=0.01`。每张 PNG 的 SHA 与记录一致。

两项负控均重新计算成立：旧 18 张中准确拒绝索引 2–8 的 14 张，0/1 未被误列为这批空白；合成 1600×1800 `#101b23` 单色图被拒绝。它们验证的是**像素拒空门槛**，不是端到端浏览器故障注入，也不证明错页、乱码或艺术质量能被该门槛识别。

`verify.py:69–96` 的源码会从 FAIL 初始化、汇总条件后置 PASS，异常保留错误与 DOM/图，最终失败触发非零退出。PM 本次没有另起浏览器重跑或主动制造命令失败；逐案记录未单列原浏览器 returncode，历史 exit=0 依赖该执行逻辑和已保存 PASS 记录，不能另称 PM 亲测全部进程返回码。中心命中同样是保存 DOM 的浏览器测量，PM 未重新执行 elementFromPoint。

新路径没有逐控件 scrollWidth/文字溢出断言；scroll=[0,0] 和父矩形在 viewport 内不能证明所有子控件永不溢出。下面的截图观察仅覆盖现有示例文字与当前尺寸。

## 亲自目视范围与判断

**指定 22 张全部实际打开查看**：新父页面 18 张、联系表 2 张、早期 index 与 representative 各 1 张。另查看了原尺寸 `assets/efui-icon-save.png` 核实 P2-01。没有用文件名、DOM、作者 PASS 或统筹抽检替代目视。下面的判断是 Codex PM 图像观察，不声称真人用户测试。

| 新父页面索引（各 100% 与 150%，共 18 张） | 实际观察 |
|---|---|
| 0 区域 | 地图符号、F01 缩略图、费用/土地说明和扩建按钮对应；图像有内容，文字清楚 |
| 1 运营 | 实绩/资金/RP 内容及控制按钮可读；卡片层次清晰，当前示例没有明显裁切 |
| 2 研究 | 锁定/可用/完成状态、节点说明与前置定位能对应；图形与文字共同表达状态 |
| 3 设备 | 过滤箭头、C1 设备示例及空态箱可分辨；没有将空状态误当空白页面 |
| 4 设置（仅本次会话） | 100/125/150 选项、主题项、选中/焦点和会话限制文字均可读；不暗示已实现持久化 |
| 5 教程 | check 完成、current 圆点、skipped 横线、pending 空圈及禁用项可区分，中文步骤可读 |
| 6 帮助 | 主题导航、选中/焦点、正文及定位/阅读/关闭动作可见；不是 14 个主题全文覆盖 |
| 7 通知与成就 | 通知铃、奖杯、成功条与空态有对应；“知道了”而非虚构领取奖励 |
| 8 建造菜单与状态条 | C1/S1/G2 复用图、建造文本、错误 X/信息 i 和状态条可读，150% 下主体完整 |

18 张均未见明显中文缺字方框、标题错页、文字压叠或可见内容被面板切断。下部大片背景是完整目标置顶后的剩余画布，不能算旧式空白故障。结果只适用于这些截图内的内容。

两张联系表分别为 1360×2640，均实际覆盖 46 设计的浅/深两种检查衬底。100% 的 32px 符号轮廓能区分：金币 C、土地叠层、RP 烧瓶、科技树、时钟、闪电，以及页面导航和风险/完成符号。RP 与研究原子、科技树并非同一图形。保留原生标签/tooltip 的契约合理，未声称无文字也能让首次玩家完全理解。150% 联系表由 SVG 重栅格，未见行高截断或明显透明边缘杂色；这不是 1× PNG 在引擎内放大的品质保证。

按钮 normal/hover 的亮度变化较克制，pressed 的暖色边线、focus 独立亮框、disabled 变暗及 selected 边标可辨；教程四类步骤和五类状态条有素材，页面示例用符号+文字补足颜色语义。没有检查所有组合/交互转移。浅衬底上土地/闪电等浅色细线较弱，但本包明确为深石板单皮肤，浅底用于透明边缘检查，不能据此签署浅色 UI 主题可用。

整体是深石板蓝灰、细描边、统一圆角和暖金点缀，与复用的风扇/电池/太阳能菜单小图能够协调。属于功能型原生矢量 GUI 衍生；没有本批已批准整页图可作逐像素忠实度比对，不把它称为已批准插画的拆件。

`evidence/index.png` 为早期首页的一个 viewport，底部后续卡片未完整进入截图，**不据此宣称已看全 46 件**；全量由两张联系表覆盖。`evidence/representative.png` 可用于检查中文、部件对照及五按钮状态，不能覆盖全部真实顶栏，缺口见 P3-02。

## 未验项及后续责任

- 未运行 Godot；未验 SVG 导入、StyleBoxTexture 九宫格/内容边距、键盘 Tab、popup、实际 pressed/hover/focus 组合及 FOCUS_NONE 保持。
- 未验真实产品 100/125/150% 全档；本次是 HTML 100/150 示例截图，没有 125%、1280@150、小窗口、全量长文本/64 设备列表/全部帮助主题的数据密度结论。
- 未验 Windows/其他系统字体、性能、对比度数值与无障碍标准、首次玩家图标识别；中文可读仅对所看截图成立。
- 未验精确批准整页忠实度、正式发行权利审查；没有把研究素材交付当作产品接入完成。

协作结果：作者已撤回错误证据、保留旧封存并区分机械/视觉；PM 已补上独立图像首验。新 P2 需要由原主要执行者处理，PM 不代改关键交付后再自验。OpenCode 统筹负责跟进定点返修与 PM 复验后的终验；本报告不改变任务 review 状态、不关闭任务、不宣布 Ready，也不声称已另行发消息派返修。

## 固定证据与 SHA-256

以下交付路径均相对 D；消费者路径相对 P。完整 92 素材及 247 封存文件的逐项 SHA 以已独立核验的 manifest/SHA256SUMS 为准，本文另列全部 22 张实际目视图与关键记录，供复验定位。

### 全部 22 张指定目视图

| 路径 | 尺寸 | SHA-256 |
|---|---|---|
| `evidence/p1-r1/pages-100-0.png` | 1600×1800 | `fa5784100c6c3e04d222d2ea4ef121e2c96718611de93c5463f25e9a117b7dfb` |
| `evidence/p1-r1/pages-100-1.png` | 1600×1800 | `dbdaa391a7e33762806299d719acf3ff24e7e668e0dde42cafde7096fcab791b` |
| `evidence/p1-r1/pages-100-2.png` | 1600×1800 | `f9434714130a83aa69bfc4105e019b9d0fbccbee436b5ce2f046f7ef96e99b39` |
| `evidence/p1-r1/pages-100-3.png` | 1600×1800 | `c1be3793d3209005d826e48af5fb3ea0d9db2ef26666cb6e4311b4030ee2cfc7` |
| `evidence/p1-r1/pages-100-4.png` | 1600×1800 | `80609d221bc49f72b6cd9759663ea3bc1f42403bbd7fd4796f967c125562dd7f` |
| `evidence/p1-r1/pages-100-5.png` | 1600×1800 | `55ac43cd932174e7b0536c3f12f5a2412e300764f470890514a7bca4532fcf51` |
| `evidence/p1-r1/pages-100-6.png` | 1600×1800 | `00ef86907342f03425b8a42db0b8734aef7babeaa6030d645a43a36edcb3d9a3` |
| `evidence/p1-r1/pages-100-7.png` | 1600×1800 | `c163db57272b073c74d46c18dbf2563050824fb4d629a1ded686a8a17e208107` |
| `evidence/p1-r1/pages-100-8.png` | 1600×1800 | `07e8b9622e2dc5177389ed64b5b966a56b7ffde0b197c7f81101d836842c24dc` |
| `evidence/p1-r1/pages-150-0.png` | 1600×1800 | `f08b3d68fee9d9a8aec68e5c5d8023a08c33cfe43b0213e950d021b22de7448f` |
| `evidence/p1-r1/pages-150-1.png` | 1600×1800 | `433060259bafff6d7ac85dec4079c6dd499b95a25af409c9c63334359bc30806` |
| `evidence/p1-r1/pages-150-2.png` | 1600×1800 | `b9af3bc9fa2b14ac230b2e5a2126350b54907c607bfb410ad980097c432593e6` |
| `evidence/p1-r1/pages-150-3.png` | 1600×1800 | `be44294eabc2263467f726be66c4521710c89ff1b68c32663ff6a2e13f2801c9` |
| `evidence/p1-r1/pages-150-4.png` | 1600×1800 | `1665ade1a34f54815e3865f0362196e5364c56a763388b848db1a4b50f7b29df` |
| `evidence/p1-r1/pages-150-5.png` | 1600×1800 | `e7f61254bd694dbd940ec85f9abe71bb2931cc67ca82df08f5e39235d6facf4b` |
| `evidence/p1-r1/pages-150-6.png` | 1600×1800 | `3391b8be47faef8c36e72f3b46f16e8f12686c9fa0b11e8ba37e07be6745ae73` |
| `evidence/p1-r1/pages-150-7.png` | 1600×1800 | `2cddf3dcd58a35ec7dfdd5348d37a78850c7ea0620d6d0f5087d98dcdd773bb6` |
| `evidence/p1-r1/pages-150-8.png` | 1600×1800 | `3e695290ed449e19641dc14380dcace038ad8a418038754a85c8b0964cbff9b1` |
| `previews/contact-100.png` | 1360×2640 | `c713f55d5dac8e441ef0d6cb072f8a0703a0002bd89f060c076d94d37f53452d` |
| `previews/contact-150.png` | 1360×2640 | `67671ce4bb722a7f52ee26130beb932b115453feb09b8c498c3b31207d5582af` |
| `evidence/index.png` | 1600×1100 | `0d0865200dddc251631603c1e5b4595ef3067b456f2d1cc9f6f5eeaee9208563` |
| `evidence/representative.png` | 1600×1100 | `60ac4b2b6befecf2c7b633ea2af091063eddad5518bffda9a2d908633f0e3aca` |

### 交付记录与审查定位

| 路径 | SHA-256 |
|---|---|
| `HANDOFF.md` | `6437491d741b3b9c32ed8a8fdaa0ff56026785bc43f2bc265570f32760bed402` |
| `verification.json` | `e4137ceb3ccc2d0a1835dde4bc99d31cfed527cd4560598e734e8fd2da4308a0` |
| `inventory.md` | `87edacd38ca4a8c7648588f8694451a9de3a205ddbb3d4c236e5534659b16222` |
| `mapping.md` | `c22e3cfbb9b5b85fc9ba0168c9099d6fb50e708c318c6aad945c68228ba5d4ad` |
| `manifest.json` | `bf1ab3a8f2ff56196a8243d501fb381d0d3d73263ad9fef60ae65000f76eaa60` |
| `inputs.json` | `dde49f4783e16c3e44e49ed6b0c6c7d2a7b87e7ba5f451e03f613f54355dee01` |
| `SHA256SUMS` | `75fbcfaef15e66dcc464bb2b58e75048e09f85d8cd895540c9a735ae58f7afdb` |
| `build.py` | `c07fce94b2f2509eccb3fbf28edca684a4a958da70b9dd5e6b4ddb39d11b596f` |
| `verify.py` | `2ac04e40db92fdc845d7132b53991eff4d5a40cda3cf07c762c4ce217b2063ef` |
| `evidence/p1-before-assets.json` | `370377d301469ca290943c52704f095c10872ccce8c94becfb44284377b6464e` |
| `evidence/p1-r1/browser-dom.json` | `c6ec9c0d5af0e79a00fa1cddf2d31256cdea4f6140eacbab39e526b32d4f4fbf` |
| `evidence/p1-r1/negative-controls.json` | `83d5242f6362b4e49dbbe66521524a9ac99e519bdca3cd2a2c0b5b35eb9a1969` |
| `evidence/p1-r1/rejected-originals.json` | `cd9332d829aa2c84ff6dcba0fa4038d5942f42cb9df78c7f45a357d586dbbd8c` |
| `evidence/p1-r1/pre-fix-SHA256SUMS` | `bc98bbc0e0e867799d8551a6746a40f0032ec0b6cb2f1d1a9e3e6b18cff47be2` |
| `evidence/p1-r1/pre-fix-HANDOFF.md` | `c8dad90c0102fd107f4cef294e4029e1f9afafa97c90c1c0b5a25617f59186ff` |
| `pages.html` | `0dc8718947d2bed4994a25da00ef597d772a3ca390c558a2c68aec74d524c982` |
| `preview_tools.py` | `5ea0b9c6fc02fa67826313050548ff76afd21e1ce7e4be4b0c8796d6d2f717ce` |
| `assets/efui-icon-save.svg` | `cdb33ba82e17b50a91181f8cbb76dbbe6d1ef67cb343ba66ea977de7b64707a1` |
| `assets/efui-icon-save.png` | `8f0eee22f167faf6de5553e4a19657786e75feb351aac884c88b7339803208ea` |

18 份实际 DOM 均已逐案核对，其自身 SHA 受上表 SHA256SUMS 封存；逐案标识及 PNG SHA 也固定在 browser-dom.json。

### 14 个消费者（初始核算时 HEAD 与 inputs 一致）

| P 相对路径 | 实际 SHA-256 |
|---|---|
| `src/formal/formal_main.gd` | `7d6956bb9e82f7725a7b74f1e650a00b615d13e990fb37610313d9840fcba702` |
| `src/formal/ui/settings_panel.gd` | `7522246a094fd553d06c2152ee101d4bf88e5992fd696b87e57b7f336aa6fc0f` |
| `src/formal/ui/tutorial_panel.gd` | `81894d6e4f79aaf23fdea357148a450eba866f437306e85bba4b9e2c1b4be709` |
| `src/formal/ui/help_panel.gd` | `b6af858114e970275c0a13a1c1b658e177def7eafdf217b3fc4d2b356cdee55c` |
| `src/formal/ui/information_shell.gd` | `ebdfc759ce110d7126f3ac3510617bea2d9a7659ade215d472881abc4fbbc64f` |
| `src/formal/ui/build_menu.gd` | `20455a7e57c7ff728b182785804dbf8e0834b8f006c90f8670574461e5e1e499` |
| `src/formal/ui/selection_panel.gd` | `4ce8254e71a6881c7afb053fd8961330d113bd2966b314462b68ee55daf3da6e` |
| `src/formal/ui/operating_feedback.gd` | `46048f3edcb52623bc66496fda391a1a6e0bc0981eedbe6926c2b1249c2c953a` |
| `src/formal/ui/confirm_dialog.gd` | `52d29711415818f58ccb2965733030c20c1637761c92dd15a5de73d0d46a9c1f` |
| `src/formal/ui/layout_dialog.gd` | `bc54b3d5c59c3cb47839bf9d1f069f16c4198c955dcb60310feeb043e016fadc` |
| `src/formal/ui/expansion_dialog.gd` | `e381a0215ab7130d3301ec36e524b8af6b5fd5aa3f024f105a4e1b29d0ad73b6` |
| `src/formal/ui/recovery_results.gd` | `b20329b033c110f25ce039fc6719035daaefc4c1140995619bd1af1320b68cad` |
| `src/formal/ui/art_b04.gd` | `f654a05d8eaa13336c340ca89d4f4adc137f94540b9485562ef2e18939a4545b` |
| `src/formal/ui/menu_art.gd` | `14cf1e0e89ee43d89f41e0e60a53960a636591f7e63b280d84e7842312afd143` |

### 只读复核收尾

结束快照时间：2026-10-26T08:23:12+00:00。247 个封存文件相对本次核算快照无变化，14 个消费者无变化；P/HEAD 为 `114513505f4a347505aa51afd815f017a9660ab1`。原总封存自身 SHA 仍为 `75fbcfaef15e66dcc464bb2b58e75048e09f85d8cd895540c9a735ae58f7afdb`。

产品 tracked git status 初始为空，结束快照为：

```text
 M tests/formal/ft10_art_runner.gd
```

本次 PM 没有修改这些文件。期间观察到的 `tests/formal/ft10_art_runner.gd` 差异是 FT10 截图测试的热簇构图/状态可见性检查（21 行新增、1 行删除），不属于本批 14 个消费者；未据此推断作者身份，也未回退或接管。消费者/交付封存核验与此并发变更分开记录。

该测试文件当前 SHA-256：`988315a7e31a59af52f372ab868976f1cb30bbf435a682db4c624d85b015b675`。

本次临时独立核算脚本 SHA-256：`8868fb49067ac6c46a0d04f3c6ca547890d33888d7a2b4e21968596027e4b075`；结果无机械不一致项。临时文件不是作者交付的一部分；本报告未重写作者的 verification、manifest 或封存。
