# UI-REMAINDER S4 P2-01 补证非作者 PM 复验

日期：2026-10-27（UTC+8）。结论：**pass，仅限 S4 P2-01 补证复验**。P1：0；本轮未闭合 P2：0；原 P2-01 的直接消费者证明已补齐。45 项设计有消费者证据、1 项 chevron 仍未接入；不宣称 46/46 全接，不关闭 M2、Windows、物理 DPI、性能或全发行验收。

审查者：Codex PM，未参与候选产品、runner、运行结果或封存制作。主审独立读取源码、证据与哈希，并亲自打开本轮 48 张 notice 原 PNG；按 code-review 技能另设 Spec／Standards 两个只读审查轴，均未参与实现。此为非作者复验，不是第三方盲审或独立重跑。没有运行 Godot、导入器、作者 runner、负控或 closeout；没有改产品、素材、任务或新旧证据。仅落本报告；无本轮审查 commit／PR／push／merge。OpenCode 统筹仍负责最终复核和任务收口。

## 固定范围与事实源

- R：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
- P：`R/product/energy-factory-art-p2-r2`
- 候选：`e66f5e6641d5e30055b72a03c5324ab43b4a6aa5`；父：`afb8496d5d832ee5309bd1eec5ac07148c6869a6`。固定比较 `git diff afb8496d e66f5e66`，当前 HEAD 与候选一致。
- N：`P/docs/verification/evidence/ui-remainder/run-20261026T213525Z-s4-fix/`。
- V：`P/docs/verification/evidence/ui-remainder/run-20261026T200452Z-s4-r2/`。
- 需求依据：本次用户指令、`R/tasks/UI-REMAINDER-INTEGRATION-dispatch.md`、接入方案，以及 [S4 首验 P2-01](2026-10-27-UI-REMAINDER-S4-pm-review.md)。执行输入为 P 的 verification 报告顶部 S4 P2-01 段及 handoff 顶部补证段。下文代码路径相对 P，证据路径以 N／V 明确区分。

【已验证】提交共 10,658 路径：N 的 10,652 个封存成员＋SHA256SUMS，以及 5 个非证据路径（新 notice runner、运行器路由、closeout、verification、handoff）。`src/assets/content/scenes/project.godot` 相对父提交 **0 diff**；没有旧测试删改，运行器仅加 `notice-` 路由。三个成功 attempt 的 source manifest 各 1,976 项，逐项重算隔离 runtime 与当前工作树均无差异；与 V 的 1,759 项非 tests 产品来源逐项比对也全一致。运行时 S0 HEAD 为父提交，新增 runner 字节由 source manifest 和 argv.test_sha256 固定，不误判为只跑了旧测试。

## P1／P2／P3 裁定

**P1：未发现。** 封存、保护区、旧证据均匹配；最终运行没有超时、异常退出或未解释 ERROR 冒充通过。

**P2-01：本次复验通过。** 原缺口是 notice-info／notice-warning 实际挂载、纹理身份和截图未闭环；现在从真实产品状态进入四场景，48 条记录与原图一一对应。没有为了补证改产品、强制 visible、替换测试 StyleBox 或人工填入警告文字。

**P3 保留，不因本次 pass 消失：**

1. chevron 无消费者，维持 unused。设计账本是 **41（原 S4 可见观察）＋2（S2 SaveState warning/error）＋2（本次两种 notice）＋1（chevron unused）＝46**，即 45 有证明、1 未接。N 中“48 consumers”是 **12 槽×4 场景记录**，不是 48 个设计，也不是把旧 46 项清单覆盖为 48。V 原账本作为历史不改，本报告给出补证后的归并裁定。
2. 首验的完整 49 页集合门加固、各按钮 hover/pressed/disabled 实际绘制和逐锚点焦点的证据边界继续保留；本轮未重审整批，也未新增全 suite／九负控。
3. 100% 菜单既有裁切、设备页“稳”字缺字等历史限定未解决；SP/TP/HP 100 applied、125/150 deferred，IS 可选页头等原范围保持。本轮不能出具全字体／全页面无裁切签认。
4. 非阻断工具建议：`docs/formal-art/ui_notice_closeout.py:76` 引用旧 suite 的 checks/failures 目前为手写数值，后续可从被引用 final 读取。当前 28,485/0 与固定 SHA 已核对一致，本轮不要求改已封存工具或证据。

## 四类真实消费者及 48 条证据对应

【已验证】产品安装点仍是 `src/formal/formal_main.gd:485` ReadOnlyBar → notice-warning、`:486` TutorialEntry → notice-info、`:489` selection Warn → notice-warning。`ui_art.gd:9` 按 ID／尺度缓存实际 ImageTexture，`:28` 生成 StyleBoxTexture，`:51`／`:55` 分别安装 panel／normal；这与采集到的对象身份、切片及 margin 相符。

| 场景 | 实际进入方式与产品契约 | 定点判断 |
|---|---|---|
| tutorial-entry | `ft10_ui_notice_runner.gd:11` 真实新档 boot，断言 tutorial_card 可见且尚未 guided；通过既有设置入口应用缩放／主题 | 原新手全文来自 `formal_main.gd:666`，开始／跳过按钮保留；不是脱离产品的示例 Panel |
| selection-warning | runner `:29` 发 G1 菜单 pressed，产品建造预览计算无相邻散热警告，真实 ScrollContainer 滚到 Warn 可见，原全文精确等于 `formal_main.gd:48` 的 NO_COOLER_WARN，之后 Esc 退出 | 12 槽都确实出现警告；不是 U3 空 warning 的假通过，也没有执行建造改变世界 |
| readonly-lock | runner `:43` 建有效存档，WorldStore 持实际 writer lock，第二个真实 FormalMain boot 为 readonly；只读界面经既有设置入口切档 | `session.state=readonly`、lock_conflict=true、reader store.locked=false；原动态 ro_label.text 等于 session.message |
| blocked-lock | 同一持锁机制，但目录无 world，产品 boot 为 blocked；正式 `--ui-scale/--theme` 参数设置档位，断言没有世界时设置不开放 | `formal_main.gd:912` 原条件显示 ReadOnlyBar；实际警告和无法进入游戏说明并存，没有为测试绕开产品契约 |

runner `:83` 至 `:119` 从同一挂载实例采集节点／文字／纹理属性并等待同步截图。N/asset-consumers.json 的 `(slot,scene)` 恰好覆盖 1280×720、1920×1080 ×100/125/150 ×day/night ×四场景，**48 条且无重复组合**；原始采集为 N/notice-03/jobs/notice/notice-consumers.json，closeout 仅补源素材信息和相对 PNG 路径。

【已验证】48/48 满足：实际绝对节点路径、visible 与 visible_in_tree、viewport 内 rect；StyleBoxTexture 类型、style_instance、texture_instance 与产品缓存纹理相等；源和产品 SVG SHA 相等；96×48 源尺寸随尺度采样成 96×48／120×60／144×72，切片 LTRB 为 12／15／18，各 content margin 均为 0。FOCUS_NONE=0；原 Label mouse_filter=IGNORE=2；容纳按钮的 PanelContainer 原 mouse_filter=STOP=0 如实保留，不能称全部面板忽略鼠标。记录中的裁剪祖先均包住目标，bar 的 overlap／overflow／clipped 数组为空。

每条 PNG 的 SHA、IHDR 尺寸与槽一致，frame_post_draw_arrived=true、synced=true、waited=0。48 张有 42 个不同 SHA：6 对相同 SHA 恰为各尺寸／缩放的 blocked-lock 昼夜图；无 world 页不画主题地图，CLI 和记录中的 theme 确实不同。其余场景昼夜背景与菜单图不同，未见错主题或旧帧复用迹象。

【已验证】48 组 isolation before/after 完全一致（world SHA、seq、store_seq、存档文件树、state、settings_files=[]）；readonly/blocked 启动另比对持锁者磁盘树不变。对文字的真实 SubViewport mouse 点击保持焦点且不打开模态。地图≥400×300 的断言用于有世界场景；无世界 blocked 不伪测地图。开始教程／跳过／接管的写入动作不是此 48 张的操作证明，相关动作回归来自下述新关联测试。

## 本轮原图视觉签认

【已验证：主审实际目视】通过本地图片工具逐张打开 **全部 48 张 notice 原 PNG**，不是只看 contact sheet 或 HTML 缩略图。包括 1280@150 day/night 四场景全部 8 张，以及其余 10 槽全部四场景。48 张逐文件路径和 SHA 列于附录；本轮 266 张中的其余 **218 张没有重新逐图目视**，只校验清单、尺寸／哈希和来源。没有将旧 S4 已看图数计入本轮。

- TutorialEntry 的蓝色底板、圆角边缘实际可见。1280@125/150 文案换为两行，末尾“里开始、跳过或复看。”可读，开始／跳过按钮无重叠；1920 各档全文单行可读。提示和状态栏上下分开，没有由 notice 底板挤掉底栏。
- ReadOnlyBar 的金色底板实际覆盖整条，readonly 与 blocked 使用不同原文字。接管按钮及确认提示完整，原只读状态锁符号／禁用建造行为不被成功勾替代。blocked 中心说明与顶端警告同时可见。
- Selection Warn 的金色底板、边缘及黄色原警告全文可见，包括 100 H、每秒 10 寿命秒、热损坏和修后暂停。125/150 换行没有截掉句尾；1280@150 为滚动到 Warn 后的状态，上方详情局部被卷走属于真实滚动，不能声称整张详情始终同时可见。
- notice 使用原 0 content margin，部分文本贴边、底纹线靠近首字，视觉上偏紧，但目标文字未出现因此缺失／遮挡，本轮没有新布局改动。100% 菜单行的既有截断及部分底部紧凑摘要不借本签认宣告解决；“无回归”仅指两种目标 notice 的纹理、文字和几何证据与不变产品相符。

机械 PASS 没有代替此视觉判断；此处认可的是已打开原图中的定点外观，不推及真实操作手感、所有动态字符串长度或未看页面。

## 新运行、错误门及引用旧基线

以下是读取执行者封存证据的复核，不是 PM 新执行。

| attempt／job | checks / failures | 原日志／退出 |
|---|---:|---|
| notice-03 / notice | 2,163 / 0 | exit0、timeout=false、普通 ERROR0／SCRIPT ERROR0 |
| related-settings-modal / settings, tutorial, help, art, matrix, ft03ui, matrix-shot | 143＋224＋660＋343＋3,405＋199＋3,583＝8,557 / 0 | 七个 test job 各 exit0、无 timeout／普通 ERROR／SCRIPT ERROR |
| related-save / s2 | 2,521 / 0 | exit0、timeout=false、普通 ERROR0／SCRIPT ERROR0 |

各 `jobs/*/argv.json` 的实际 script 路径、test SHA 与隔离 runtime/source manifest 对齐，exit.result_sha 与 result 文件匹配。notice runner SHA 为 `1dbd170adbb08092dabbb661bc75d533623ffe04b3c5fa15ef8fc803396f4df5`。继承 `_finish` 仍把 result.runner 写成 ft10_s_runner；作者已在报告第 27 行披露，不能靠该旧标签识别真实执行脚本。

三个成功 attempt 每组 import 各 2 条精确已知错误（Cannot open file / Failed loading resource: res://formal_main.tscn），单列为 import known；不是“所有日志 ERROR=0”。Spec／Standards 只读复核原 stdout/stderr 与分类一致，最终 test ERROR=0。根 final 先完整计算 attempt gate，再写 final，最后独占创建 SHA256SUMS，见 closeout `:82` 至 `:86`；本轮未执行写入入口。

【已验证】V/suite-final 的完整 12 job **28,485/0** 及 V/negative-results.json 九负控是**旧基线引用**，未在 N 重跑。N/referenced-baseline.json 明确 `new_run=false`，引用的 suite final／negative／V seal 三 SHA 均匹配。产品与 V 相同，符合首验 P2-01 允许纯补证引用旧 suite 的条件；这不扩张旧 suite 的平台或覆盖范围。

失败保全：N/notice-01 final=false、2,271/102、exit1，24 SCRIPT ERROR 来自测试对 blocked 空 world 的错误序列化；同时存在无世界设置期待和 U3 无热警告的错误夹具。N/notice-02 final=false、2,163/36、exit1，仍为 U3 空 warning；最终改 G1，产品未改。失败源／argv／日志／result 均封存，没有改成 pass。旧 S1–S4 失败、S4 首次 timeout 和 s4-01 50 失败仍在旧证据保护集合内，本轮未把它们当成功证据。

## 封存、保护及范围保全

【已验证：独立逐文件重算】

| 项目 | 本轮复算结果 |
|---|---|
| N/SHA256SUMS | **10,652/10,652** 字节哈希匹配；唯一成员数 10,652；按封存排除规则重建集合，缺失0／多余0 |
| protected-before/after | **1,631** 项前后相同；当前字节全匹配 |
| old-evidence-before/after | **379,095** 项前后相同；当前字节全匹配 |
| 用户所指旧 332,276 基线 | V 的旧证据集合完整包含在上述集合中，0 缺失／0 hash 改值 |
| 新增保护范围 | 46,819 项全部属于 V 全根；379,095＝332,276＋46,819。含 V 的 26,138 seal 成员＋SHA256SUMS＋20,680 个缓存／home／scratch 等普通文件，不是保护缩减或冒填数 |
| 三份 source manifest | 各 1,976 项 runtime／当前源均 0 mismatch；共同 manifest SHA 见附录 |
| 源美术封存 | 273 项逐文件匹配；原源 manifest／seal 保持原 SHA |
| 新成功运行 PNG | screenshots.json 中 266 项 SHA／IHDR 尺寸全部匹配，48 notice＋88 matrix＋130 S2 |

SHA256SUMS 的排除项 `.godot/home/scratch/__pycache__` 沿用约定；本报告不声称这些新 run 临时缓存也被 seal 覆盖，也未审 symlink 身份。旧证据普通文件保护与新 run seal 是两个不同集合，不混为一谈。报告和 handoff 是提交中的文档，不在 N seal 内，其独立 SHA 见附录。

## 未验项与下一步

本轮没有重新运行 Godot，没有重新逐图审查整批 266 PNG／旧 S4 942 PNG，没有做真实操作系统窗口、物理 DPI、Windows、性能、长时间保存／跨进程故障或全发行验证；原字体、可选页头、未用 chevron 及历史 P3 持续保留。未验证项不因本轮通过而被关闭。

建议统筹以本报告和不变的 e66f5e66 候选做终验：可收口原 S4 P2-01 的两种 notice 证据缺口，保留 45＋1 的设计账本及上述边界；无须为本次通过再改产品或旧封存。协作结果：本轮按定点补证推进，失败保留、引用与新跑分清，作者未冒称目视或自行关闭，主审未代作者补关键实现。**本次为完成通知，无需回复。**

## 附录：固定证据 SHA 与实际看图清单

以下 SHA256 由本轮只读复算。相对路径按 N／P／V／R 前缀展开；48 张图全部相对 `N/notice-03/jobs/notice/screens/`。

| 证据 | SHA256 |
|---|---|
| `N/SHA256SUMS` | `71b03b173db885b00fb1a86557ccb95d9bc7b698aa4daa796561bb04430b7872` |
| `N/final-integrity.json` | `763939db7a7535b0a83dbf1640940cc67517c5adee86de11d8f57d4bcb765913` |
| `N/asset-consumers.json` | `7dbc424494ecdb52c2d279dea5affaf276e943526f8d69e3390d8db60f54dd11` |
| `N/screenshots.json` | `b91d301c78cd083e12f92bef7b5f281e64390f81ed4b06b34b3c2fe491f1edc1` |
| `N/source-audit.json` | `23ddb2efa0ea39e244389933c770af09728a6a10d5bb7d31cab3b8c4e4c32b5e` |
| `N/guard-result.json` | `9db9b6133971afaa7fffbb5ccc6b8c52f6e5e0f0b617c3911561e53723123c24` |
| `N/referenced-baseline.json` | `d6c631ed3e9a1f33dbe7358cbe7eda8baf7e14b937c0f2a05a67717238a035a3` |
| `N/notice-03/source-manifest.json` | `67906d47c02d1675278b9a896ccaece4e670db959815cab60c5b21ab3f0df4f7` |
| `N/notice-03/final-integrity.json` | `5d19d980bc9ffc3ac6af5c5ac4fe605f2d76710bd99c95174f445dd90f77de4b` |
| `N/notice-03/jobs/notice/argv.json` | `65adadb2d196fc7f79d0ba3bda3744b08f4c43fe238ee1a8d2e92591a4384b64` |
| `N/notice-03/jobs/notice/exit.json` | `5cb52fdd6dcc909f5286af5c6c8b821477f5294ab013d926a93a1ff142d4aea7` |
| `N/notice-03/jobs/notice/result.json` | `883f0138fefb88844dc57b2b85da53e2b96d7d144516867e81096509bc913adf` |
| `N/notice-03/jobs/notice/notice-consumers.json` | `edb127ccb67cebf05f7332283c6154d864588a466ec273ddc1f2c952fc874aa3` |
| `N/related-settings-modal/final-integrity.json` | `2d8f32d002814639773095c1290be556de46be1b6164ff22195a1e7e0ae75cfa` |
| `N/related-save/final-integrity.json` | `ce577201cca2a514daf444118deaac2b617e123a641e9c6d79cdb3dc2771d776` |
| `N/notice-01/final-integrity.json` | `22a95305154217373f28ff959d7c8e5c2d90cc191fd583cd81cf8b87bf185ecc` |
| `N/notice-02/final-integrity.json` | `01e99d2011498264b45a731ab3eaa12963f80b99081dc1a9f1c5d30511fb9948` |
| `P/docs/verification/FT10-UI-REMAINDER-integration.md` | `61d214ec5d3043891157c6a64ff8bf817e3b0fb28518517bb89f96a71a03294a` |
| `P/docs/handoff/handoff-ui-remainder-integration-20261026.md` | `2359b80e9cb8901e8667e108a02abad215bea29b11e164ea21b7666d74cb067b` |
| `P/src/formal/formal_main.gd` | `4e6ba3e101657cd7c60e63ba7eb1c86968e3f91b3d4d4ee9d469eb1c5d580669` |
| `P/src/formal/ui/ui_art.gd` | `1379622bd9967e9ec3a186b37ab6de75aa61479dcfe63c40821744c9606b5d5b` |
| `P/tests/formal/ft10_ui_notice_runner.gd` | `1dbd170adbb08092dabbb661bc75d533623ffe04b3c5fa15ef8fc803396f4df5` |
| `P/docs/formal-art/ui_notice_closeout.py` | `96314de4c6b541eb6e3870901291da461e6aa3e5c7a7f4b12d917c20fa8ec781` |
| `P/assets/formal/ui-remainder-v1/efui-notice-info.svg` | `34066847ac430377d5b780286d4c9b7bf571002dfddc3d6f41c0eeb9a40c273a` |
| `P/assets/formal/ui-remainder-v1/efui-notice-warning.svg` | `10b76bd4b839173e634e1eaa9cedde7f5a1cf5fb4de206e6a22b6deb16dd6195` |
| `V/SHA256SUMS` | `704d103a1cf0dfbf0a07979d2cf49125b6f77fab20f219cfca813480e39abc97` |
| `V/suite-final/final-integrity.json` | `cb7827e372394e9fd12eaa066a4826b2b51c35116f3704cab32f66550d64cd36` |
| `V/negative-results.json` | `892098ee91e8b14d7ba3f73173b37d037b4fb509d806ed446633953f8e01d70c` |
| `R/research/2026-10-27-UI-REMAINDER-S4-pm-review.md` | `097a8e5f995f7466feeb37707da60ff1141d3adb01793d3abecf7f122ce13706` |
| `R/research/art-ui-remainder-20261024/manifest.json` | `67b7aec5e398048d1a014fdd5be9a0d90130d472d2ceeb6744e8ca616bd51835` |
| `R/research/art-ui-remainder-20261024/SHA256SUMS` | `4fb5d9455609fcc79c82cb2183e27277722ad6e065c383c5bcc0e94d02b4e5a5` |

### 主审实际打开的 48 张原 PNG

每行均已实际打开并目视；SHA 列为原文件字节。下表不代表其余 218 张也被目视。

| 文件（上述 screens 根下） | SHA256 |
|---|---|
| `1280x720-100-day-blocked-lock.png` | `8d31d528c6dced936793602f6bddcd1109da58df4b753b77089331613ae1b4a0` |
| `1280x720-100-day-readonly-lock.png` | `2ef631f2b9fb5f34f57053d4f17fc4ecc990029a1b1da7e1ec65b642cd561866` |
| `1280x720-100-day-selection-warning.png` | `c106ed1144fdad868318c3476185a10d5948dcf41344d4940a3bf50f91bb016a` |
| `1280x720-100-day-tutorial-entry.png` | `25a260b41df045858caaaa75f42eee6d746099d718c624971b0571849ad523ef` |
| `1280x720-100-night-blocked-lock.png` | `8d31d528c6dced936793602f6bddcd1109da58df4b753b77089331613ae1b4a0` |
| `1280x720-100-night-readonly-lock.png` | `5937c295b758ff3dcd66d151c41c25f81e3e7c599e39ebf2bf18b959f22d135b` |
| `1280x720-100-night-selection-warning.png` | `a7f726e95f5de316a16927e36e3f6335287e585a0913eedf051164d0322e68a5` |
| `1280x720-100-night-tutorial-entry.png` | `5e40d62c684f3069f608bda17c30658c1820182030b167a31745113464c3f793` |
| `1280x720-125-day-blocked-lock.png` | `cc10360c87cd38ecbe0aefa9311f586a6d5878293493ec84f1de8aee8eb81087` |
| `1280x720-125-day-readonly-lock.png` | `929e309eda604909861d23c0b6d8683a9609dd2bcf42afd704166f650796f29e` |
| `1280x720-125-day-selection-warning.png` | `46a312b4019d64e4b97299c408e5fe87f3b65a54c7a4d8ee77c724a8e94af3d5` |
| `1280x720-125-day-tutorial-entry.png` | `690fc766303090b8865868288e4b32e8a9178f3d8d1961a7280ba343cff64ad2` |
| `1280x720-125-night-blocked-lock.png` | `cc10360c87cd38ecbe0aefa9311f586a6d5878293493ec84f1de8aee8eb81087` |
| `1280x720-125-night-readonly-lock.png` | `de1be1a7194d7b06d96cb19a6b95f2220f1a3b99ca97af5cebdc3b932c79444c` |
| `1280x720-125-night-selection-warning.png` | `fc295863ad80a1e1e6c693ed198b9815cc436da176953f8ff865b005a5674429` |
| `1280x720-125-night-tutorial-entry.png` | `cb72b5a98234d9df9e3a33794bb11f14fa515ed08e46fd2094430a409d365079` |
| `1280x720-150-day-blocked-lock.png` | `3f28b7d3a6e51f21f07b67a159e1cb2c4658d34304f92f26f9836d67c2fe6320` |
| `1280x720-150-day-readonly-lock.png` | `cb25a170de4e4dc98b48c879a4dc169ca5f9ba6da99b7be52f48e06eac478ae9` |
| `1280x720-150-day-selection-warning.png` | `b14d157bc78b96dfe66656440196bb2b879f218adb51c1bf8f72ef66964b53f2` |
| `1280x720-150-day-tutorial-entry.png` | `ee8e041da45d8a2ab7b6489a1e0f7a31e43ff6c7a0e935d6fc62ba2021bfc627` |
| `1280x720-150-night-blocked-lock.png` | `3f28b7d3a6e51f21f07b67a159e1cb2c4658d34304f92f26f9836d67c2fe6320` |
| `1280x720-150-night-readonly-lock.png` | `cf61172a23291f97c0698ada15f2de544ecb48d9f77f8f2ab626f2a65fb851df` |
| `1280x720-150-night-selection-warning.png` | `de84f0f7a6a9a28d7e907369d7f5aeb9aa2dfee632ab80cb514b41a679f48435` |
| `1280x720-150-night-tutorial-entry.png` | `df5c385ee29d7e09a1baf343e8fca06b190966c70c7c5af683f2120baff5a46f` |
| `1920x1080-100-day-blocked-lock.png` | `dc87dea910a2a9dea77d167b264a65af83dd1b76a722a667888774e05595473e` |
| `1920x1080-100-day-readonly-lock.png` | `4e2b0b600d68da82e6446e8528d280765370d28acda1f6f61204d6c477a2c774` |
| `1920x1080-100-day-selection-warning.png` | `db1d6bdbeb23fa41019a3c3c95a72a29a08907a4e816572bd9a46244bed95e7c` |
| `1920x1080-100-day-tutorial-entry.png` | `358466f602ed7d87c181da71d0e7e71e992ef7c0bbf2b4c1701fa46c7429f2ad` |
| `1920x1080-100-night-blocked-lock.png` | `dc87dea910a2a9dea77d167b264a65af83dd1b76a722a667888774e05595473e` |
| `1920x1080-100-night-readonly-lock.png` | `dac242cd2edfb3e577ba8610c75e18ad51fbbad11ee95f69b1dd4188fe2e0582` |
| `1920x1080-100-night-selection-warning.png` | `a73ca14e2a1092806306538141ced47066edf9c846ebbb93c3066f5627dafb8c` |
| `1920x1080-100-night-tutorial-entry.png` | `b47e89bc593ff36b6ccbd448e3f7d68ddb7b99daf066f6d503f104ce318802bb` |
| `1920x1080-125-day-blocked-lock.png` | `f80f1d23bc469457ba08e53fa9c4b2c288eb45d46c3ed0824ddbf9a3fef53712` |
| `1920x1080-125-day-readonly-lock.png` | `d4f612c8d054c0570a07e4936b8f846f4a3f55989cab7ed45ce42c7c45410115` |
| `1920x1080-125-day-selection-warning.png` | `cafec5d5816735dc55be905f7f10b99d0d56e4c4ad42afca7fb40d3208a13799` |
| `1920x1080-125-day-tutorial-entry.png` | `b7c1d553e5ea15e8af5fff74b4ceb1c76059e124c81e5f6fa93ca2449f424a51` |
| `1920x1080-125-night-blocked-lock.png` | `f80f1d23bc469457ba08e53fa9c4b2c288eb45d46c3ed0824ddbf9a3fef53712` |
| `1920x1080-125-night-readonly-lock.png` | `8548271dbf8eb6c0b422faa21083d169763aa3fcc568bdc944dbc3ae96ef489b` |
| `1920x1080-125-night-selection-warning.png` | `c1931e2d82624a96c24605770b4abce50cd9a6dd2622a7a09a2ef03bd6568887` |
| `1920x1080-125-night-tutorial-entry.png` | `c291124a20d1076c27ef0fba58ae614ca4ac735edf0ff1d58edbef3c97053c78` |
| `1920x1080-150-day-blocked-lock.png` | `e6ba7e5c1a9c4f891628cf2274aec8ef64f7b3deea0aa62fc52a63bc0f378039` |
| `1920x1080-150-day-readonly-lock.png` | `f581c961e4cf3a069c76853d14d6acbe441d0cbb70cd9effb4f9264df40c9aa3` |
| `1920x1080-150-day-selection-warning.png` | `05e45e089fe63f7ed6af46017d5d483119a19785a67227b14747d41790884364` |
| `1920x1080-150-day-tutorial-entry.png` | `567e953b1aabd752fee273bdae2c2a4227b2ee5e94815c592aed600f22eaabb8` |
| `1920x1080-150-night-blocked-lock.png` | `e6ba7e5c1a9c4f891628cf2274aec8ef64f7b3deea0aa62fc52a63bc0f378039` |
| `1920x1080-150-night-readonly-lock.png` | `2a2eed8b2c6cb9b8b9b3334452ca7306da04a8d17442dcf6745926bb1959abd1` |
| `1920x1080-150-night-selection-warning.png` | `f1a9fea77d1c39bc65a7f442988e4ee754bd7f571b1c84360f07395139cc74b0` |
| `1920x1080-150-night-tutorial-entry.png` | `f27b391d686fe9ba8f836c7fbd2d76aaa4c6c512ecc100d5b694b30e90a9e942` |
