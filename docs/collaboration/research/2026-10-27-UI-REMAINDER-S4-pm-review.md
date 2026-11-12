# UI-REMAINDER S4 非作者 PM 首验

日期：2026-10-27（UTC+8）。结论：**needs-fix**。P1：0；P2：1 项定点补证；P3：4 项限定／后续建议。机械回归与封存成立，已看范围可给限定视觉认可；`notice-info`、`notice-warning` 缺实际消费者纹理到截图的闭环，S4 暂不关闭。此结论不要求重做整批美术，也不把缺证直接判为产品错误。

审查者：Codex PM（当前 Codex 会话；工具未提供可核对的 session ID，不编造），未参与本轮实现、生成测试结果或封存；独立读取源码、原始结果、日志及原图。按 code-review 技能分别进行 Standards／Spec 审查，主审亲自完成视觉检查。未运行 Godot、导入器、作者 runner、负控或 closeout；仅只读重算哈希、解析证据，写本报告。无产品／素材／任务／新旧证据修改，无 commit、PR、push 或终验关闭。OpenCode 统筹仍负责后续终验。

## 固定版本与证据根

- R：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
- P：`R/product/energy-factory-art-p2-r2`
- 候选：`afb8496d5d832ee5309bd1eec5ac07148c6869a6`；父：`bf808028f1a4b19c54b0e152195282f888796832`。固定比较 `git diff bf808028...afb8496d`。
- V：`P/docs/verification/evidence/ui-remainder/run-20261026T200452Z-s4-r2/`。以下运行证据相对 V；代码路径相对 P。
- 规范／需求：用户本轮指令、`R/tasks/UI-REMAINDER-INTEGRATION-dispatch.md`、`R/research/2026-10-26-ui-assets-integration-plan.md` §6、项目执行规则及锁定规范的非作者审查要求。

【已验证】差异共 26,148 路径，除证据外只有新 S4 runner、`ui_remainder_run.py`、S4 stage／negative／closeout 及两份报告交接，共 7 路径；`src/assets/content/project.godot` 本轮 0 diff。原 12 槽、S2、S3 与业务测试未删改。当前产品 tracked clean；运行时 HEAD 是父提交，四份 source manifest 固定了当时新增工具／测试，不能仅凭运行 HEAD 字样认为跑了旧代码。

## P1／P2／P3 裁定

### P1

未发现 P1。没有证据表明保护区或旧证据遭覆盖，也未发现最终运行以超时、异常退出或普通产品 ERROR 冒充成功。

### P2-01：两种通知底板补直接消费者证明（阻断 S4 收口）

【已验证】`asset-consumers.json` 中 `efui-notice-info`、`efui-notice-warning` 均为 observations=0、examples=[]、supplemental_screens=[]。`docs/formal-art/ui_s4_closeout.py:66` 明确列 blocked；`src/formal/formal_main.gd:485`、`:486`、`:489` 分别给 ReadOnlyBar、TutorialEntry、selection warn 接线，但源码接线／预加载不是实际绘制证据。S2 截图可见蓝色新手条，S4 建造画面可见警示文字，仍未闭合这些外观所用的真实 StyleBoxTexture 身份。

依据接入方案 §6.2（第 225 行），每 ID 需至少一个实际使用处截图及节点／style 属性。作者诚实列出缺口是正确交付方式，但不能因此自动把这两项已声明安装的产品消费者降为无需验证的 P3。二者不同于本来就无消费者的 chevron。现有证据不足以断言纹理被覆盖或未生效；本项是**验证充分性缺口**。

最小补证范围：保持候选产品字节不变，在独立新 run 的真实挂载界面触发 TutorialEntry、readonly／lock-conflict 的 ReadOnlyBar，并至少覆盖一个实际显示的 selection warning。记录实际节点路径、可见性、StyleBox 类型／纹理身份、源／产品 SHA、切片与 content margin、rect、原动态文字、FOCUS_NONE／mouse 行为，与同步原 PNG 一一对应。建议 100／125／150 三尺度及昼夜极限槽；文字、按钮、地图最小宽与底栏不得被挤压。不要只造一个独立 Label，也不要仅重新填表为 pass。

先补测试和证据，不预先授权改产品。新证据应有 argv／test/source hash／exit／raw ERROR 门、前后 world／seq／save／保护区与旧证据清单、独立 final 和 seal；保留 V 原封存。若证明现有产品确有缺陷，再单列最小产品修复及对应回归。纯补证且产品 SHA 不变时可引用本轮完整 suite，并明确引用而非冒充重跑；至少复跑新增定向场景及其相关设置／模态／保存状态断言。

### P3-01：chevron 与可选落点接受明确限定

【已验证】`efui-icon-chevron` 只导入，无产品消费者。方案原本允许箭头找不到合适消费者时保留 unused，且要求不以图标强改导航。接受其作为未接入项保留，不强塞新按钮。46 项应表述为 **41 项 S4 可见节点观察＋2 项本轮 S2 SaveState 补证＋2 项待补直接证明＋1 项未接入**，不能称 46/46 全接。SP／TP／HP 100% 页头 applied、125／150 deferred，IS 可选页头未接、紧凑 HUD 重复图标省略，沿用已披露边界。

### P3-02：覆盖门建议锁定完整 49 页集合

【已验证】实际 588 个唯一 `(slot,page)` 恰为 12×49，当前无缺页或重复。但 `ui_s4_closeout.py:44` 的 required 仅含 12 个核心页面，不能防止未来 H02–H14、bottom、Esc 后状态漏拍仍通过。后续把每槽预期 49 页集合、唯一性和总数同时入门禁。当前实物已完整，本项不另阻断。

### P3-03：已安装样式与实际绘制／可达性保留区别

扫描器 `tests/formal/ft10_ui_s4_runner.gd:110` 证明可见节点安装的样式纹理；不能证明每个 hover／pressed／disabled 状态都实际绘制，也不自动证明所有祖先裁剪区域内均可见。作者已如实注释。新帮助段检查 box／关闭／已读与正文末尾可达，建议补逐锚点和当前焦点的 inside 检查；原继承矩阵相关断言仍在，不能说断言被删。S4 build-selected 的 U3 已进入建造预览，但截图中的菜单滚动仍在前几项，不能把它当作 U3 菜单行选中符号目视证明。

### P3-04：设备页既有缺字现象，字体验收不关闭

【已验证】1280@150 day/night 的 `devices-top` 在“稳定ID排序／按稳定ID选择”的“稳”字显示缺字方框；源码 `src/formal/ui/information_shell.gd:435`、`information_text.gd:124` 是正常中文。另打开旧 S3 `s2-regression/jobs/s2/screens/devices-stable-false-142.png`，相同位置已有同现象。此为继承的字体显示问题，非本轮 S4 源码回归；本轮不改字体或文案，也不给“中文全部无豆腐／全字体通过”的签认。建议单独记录字体覆盖修复与复验；具体字体回退原因未诊断，不能仅凭图定因。

## Standards

独立 Standards 轴未发现本轮 diff 的硬性规范违规。四个最终 attempt 的 argv、测试／source manifest／错误门 SHA、exit 与原始结果相符，test ERROR=0，import 的两条精确已知错误单列。九个负控均匹配指定失败目标；缺图与错 SHA 由导入器拒绝，不以意外脚本崩溃代替负控命中。旧失败、首次基线中断与未验边界均有披露，作者状态为 review，未自验。

ft07ui 的 19,479→19,364 为同测试字节、归一化 3,499 唯一断言集合一致，仅 E02 NAV-05 重复计数差异，净 −115；没有缺失／新增唯一断言。未发现需阻断的代码异味；不为测试夹具的直接节点访问要求生产架构重构。

## Spec

独立 Spec 轴结论为 needs-fix：P2-01 的两种 notice 底板尚欠真实节点纹理与原图对应，源于方案 §6.2 的逐 ID 消费者要求。chevron 原允许不用，按 P3 限定处理。另有完整 49 页集合门、帮助逐锚点／焦点检查的 P3 加固建议；原矩阵仍保留。

【已验证】s4-01 的 50 失败为 48 条将信息页 Esc 焦点错误期待为地图画布、2 条无设备上下文 H03 正文需滚动。产品 `formal_main.gd:811` 附近已有返回精确导航源的行为；最终测试改为对应按钮，并增加正文滚到底末尾可达和 top/bottom 图，原继承矩阵未移除。该调整与实际产品行为／可滚动阅读契约一致，不是靠改产品或删旧断言消除回归。Spec 轴未发现本轮额外产品范围扩张。

## 运行来源、错误门、负控与完整性

以下均为对执行者已有证据的只读复核，不是 PM 新跑结果。

| 最终 attempt | checks / failures | 退出与 ERROR |
|---|---:|---|
| s4-final | 5,743 / 0 | test exit0、无 timeout／SCRIPT ERROR、普通 ERROR0 |
| suite-final | 28,485 / 0 | 12 test job 全 exit0，同上 |
| s2-regression | 2,521 / 0 | 同上 |
| s3-final | 1,781 / 0 | 同上 |

suite 12 job 逐项为 art 343、matrix 3405、ft03ui 199、ft07ui 19364、help 660、settings 143、tutorial 224、notify 137、pages 52、details 56、sale 319、matrix-shot 3583；另有 import，不把 import 算成第 13 个测试 job。四组 import 各 2 条：`Cannot open file 'res://formal_main.tscn'.`、`Failed loading resource: res://formal_main.tscn.`，原始 stdout/stderr 与分类记录一致。测试日志无普通 ERROR；没有把所有 ERROR 忽略或用 SCRIPT ERROR-only 门冒充干净。

| 负控 | failures / 指定目标命中数 | 结果 |
|---|---:|---|
| slice | 36 / 24 | 错页头左切片，exit1、ERROR0 |
| focus | 276 / 276 | 装饰抢焦点，exit1、ERROR0 |
| save | 6 / 3 | halted 错成功勾，exit1、ERROR0 |
| header | 135 / 36 | deferred 残留 override，exit1、ERROR0 |
| pending | 18 / 6 | pending 错勾，exit1、ERROR0 |
| unread | 99 / 84 | 未读帮助错勾，exit1、ERROR0 |
| mixed | 6 / 6 | 混合批次漏教程符号，exit1、ERROR0 |
| missing | 不适用 | 导入器 exit1，明确拒绝 efui-button-normal 缺图 |
| sha | 不适用 | 导入器 exit1，明确拒绝 efui-button-normal 字节 SHA 不符 |

【已验证】四个 source manifest 均为 1,975 项，SHA 同为 `a544363632e24cd697d91ddb96626405168938bca6b88033ca107e43db289712`；逐项重算当前产品和隔离 runtime 均 0 差异。保护区前后 1,631 项清单一致且当前字节 0 差异；旧证据前后 332,276 项清单一致，重新枚举当前集合 0 新增／0 缺失，逐项字节 0 差异。包含旧 S1/S2/S3/Q/N/M/E/F、旧 clean/P2/P2b/mutations，以及首次 S4 基线目录。源素材 273 项封存重算全部匹配；46 导入项字节与来源约束由本轮 guard/import 及受保护资产核对支撑。

【已验证】V 的 SHA256SUMS **26,138/26,138** 全部重新哈希匹配，成员集合与按相同排除规则重新枚举集合完全一致；含 root final-integrity，排除 .godot／home／scratch／__pycache__，不声称缓存与 symlink 身份也已验收。按作者 `Path` 排序规则在内存重建清单，SHA 为 `704d103a1cf0dfbf0a07979d2cf49125b6f77fab20f219cfca813480e39abc97`。`ui_s4_closeout.py:101`–`:105` 先写 final 后 seal，禁止已有 seal 被覆盖；当前未改写旧 seal。本轮不是只比清单自身 SHA。

首次 `run-20261026T200452Z-s4/` 基线阶段 120 秒外层 timeout 已披露且目录保留；它不是成功测试 attempt。V 内 s4-01 的 5,947 checks／50 failures／final=false 及原日志仍封存。最终 attempt 无 timeout 不等于整个执行过程无中断；不扩大表述。

## 实际目视与抽样范围

主审亲自打开 **本轮 130 张原生 PNG＋旧 S3 对照 1 张，共 131 张**，未用 contact sheet、合成图、作者视觉描述或非空统计代替目视。942 张最终 PNG 全部核文件 SHA 和 PNG 尺寸；其中 588 条 S4 新页记录是 12×49 唯一组合，全部 arrived=true、synced=true、waited=0，scale／theme 与槽位一致。942 图由 S4 676（继承88＋新增588）、suite 88、S2 130、S3 48 组成；并非 942 张全部逐张看过。

| 槽位 | 本次实际打开 |
|---|---|
| 1280×720 @150 day、night | 各全部49页／状态，共98张 |
| 1280×720 @100 day、night | 各 settings-tab-focus、help-H03-bottom、notification-mixed |
| 1280×720 @125 day、night | 各 settings-tab-focus、help-H03-bottom、history-saved |
| 1920×1080 @100 day、night | 各 settings-tab-focus、help-H03-bottom、recovery-over-help |
| 1920×1080 @125 day、night | 各 settings-tab-focus、help-H03-bottom、confirmation-after-esc |
| 1920×1080 @150 day、night | 各 settings-tab-focus、help-H03-bottom、tutorial-review-bottom |
| S2补充 | save-150-halted-jobfalse-q0、save-150-bankrupt-jobfalse-q0 |
| 旧S3对照 | devices-stable-false-142 |

49 页明确包含：HUD选中、build-selected；region／operations／research／devices 各 top、bottom；settings、settings-tab-focus；tutorial-four-states、tutorial-review-bottom；H01–H14 各 top／bottom；notification-mixed、history-saved、confirmation、help-over-confirm、confirmation-after-esc、recovery-over-help、help-after-recovery-esc。完整逐图路径与 SHA 见末表。

【已验证／视觉】在这些图中，主要 UI 边框、主题、图标、模态关闭按钮与焦点环一致，未发现新增越窗或明显九宫格断裂。1280@150 教程底部 F01–F06 定位、结束复看、跳过全部与关闭可见；completed／skipped／current／pending 对应勾／横线／实心点／空圈。H14 已读为勾且按钮禁用，H01–H13 未读为问号。H03 无设备上下文的 top 图正文末尾在滚动区域外，bottom 图末句完整、已读／定位／关闭仍可见，这是可滚动内容，不当成全部正文必须一屏容纳。

【已验证／视觉】信息页 top/bottom 内容已填充；区域顶端 F01 已启用，F02 禁用条件文本可见，底端 F06 操作行可见；day/night 缩略图对应主题，F03–F06 沿用 fallback。研究节点完成／不足／锁定图标与文字相符。设置当前尺度与实际主题文字正确，Tab 焦点和选中态区分；100 页头有底板，125/150 无残留页头底板。

【已验证／视觉＋源码】混合通知有奖杯和教程书两图及完整两行；历史只展示保存数组中的 0 个成就、2 个教程。此处混合通知是显示夹具，不代表 A01 已真实保存进历史，不能把前后差异误判为存档丢失；真实持久后通知由原 notify 137 回归覆盖。Help 覆盖确认后单次 Esc 恢复确认；恢复卡覆盖 Help 后单次 Esc 保留 Help，与对应截图和断言相符。保存 halted 为红叉、bankrupt 为警告，未误显示成功勾。

视觉限制：原有100%菜单／长提示滚动裁剪保持，未重定义既有几何；长列表 top/bottom 截图不是所有中段全目视；设备页缺字见 P3-04。未逐图视觉审完全部942张，未实际手动输入／点击运行应用。按钮全状态实际绘制、全部长数据／64设备内容、所有字体、Windows、物理DPI、性能、首次玩家体验和完整发行均未签认。SubViewport 1920×1080 截图不等于物理1920窗口／DPI已测试。S4不是M2，也不是46件全接或FT-10整体发行验收。

## 后续与交接

保留本轮技术核对与已看图范围的限定认可；执行者仅需先补 P2-01 的消费者证据，新增 run 不覆盖本轮。Codex 再做定点非作者复验，通过后交 OpenCode 统筹终验；本报告不替作者修测试、不替其生成运行证据、不更新任务状态。字体问题独立跟踪，chevron 与其他 P3／未验边界继续显式保留。

双轴汇总：Standards 0 项硬违规；Spec 1 项 P2 补证、3 项 P3 建议／限定（chevron、完整页集合门、几何／状态证明边界）。主审另记录既有字体 P3-04；两轴结论分别保留。

## 证据 SHA 索引

以下哈希由本次只读核对计算；原图相对 V，`../` 开头为明确旧 S3 对照。报告本身不自包含自身 SHA。

### 关键运行与源码文件

| 路径 | SHA256 |
|---|---|
| V/final-integrity.json | `622d4c7ee81bac83962b737b56368aa776ca3b9999669aa857dcea5879e39098` |
| V/SHA256SUMS | `704d103a1cf0dfbf0a07979d2cf49125b6f77fab20f219cfca813480e39abc97` |
| V/source-audit.json | `03e60593369dfb565932783b426b5d4dca111b1e7a0fd655bf535f16a64ae630` |
| V/coverage-audit.json | `bcc3eff0e207277e5a8cfb75cbde3bd8b8bace953be069a5dc48e0f4a7be20b1` |
| V/asset-consumers.json | `6ad97e79099b0422e7fe32ca5ec40b13c915172f155bda5cd20e396c205eddbc` |
| V/blocked-list.json | `b91e669dd8cd7bec0b52363a755bdb62f5659bb57c66154f0c06bf962125e6da` |
| V/negative-results.json | `892098ee91e8b14d7ba3f73173b37d037b4fb509d806ed446633953f8e01d70c` |
| V/count-audit.json | `75b81d0c60b6fb5b06df519b438883058e5ea916bb14f45f29a667902c6292d3` |
| V/guard-result.json | `060d5784cb9b223189834063eb1dc6c9429be97234a5ed5e7aff6589480e107d` |
| V/protected-before.json | `c5b1deabe14eefe9c250f3adf3c117632249713c6a34734ce85af0a2d76cefac` |
| V/protected-after.json | `c5b1deabe14eefe9c250f3adf3c117632249713c6a34734ce85af0a2d76cefac` |
| V/old-evidence-before.json | `950501e8782c4dd70428e9dd124a18e146b048c45653710e2af56e9a918adc2d` |
| V/old-evidence-after.json | `950501e8782c4dd70428e9dd124a18e146b048c45653710e2af56e9a918adc2d` |
| V/screenshots.json | `2932a394f7d68958b55ffa3746f56b56b62fb8cf0f8997a18ae5907975d1a145` |
| V/s4-final/source-manifest.json | `a544363632e24cd697d91ddb96626405168938bca6b88033ca107e43db289712` |
| V/s4-final/final-integrity.json | `a46a9f44213e1351a0bef27f6f77a38150f0915706afa103a846d5fea67d1903` |
| V/s4-final/jobs/s4/result.json | `549240e2ff3c8882161510fa26ca6b5253f5f0d22a2de80c4061326c49245d34` |
| V/s4-final/jobs/s4/s4-coverage.json | `e44b3ab1150b23a864c34013039efd56b7fe0471f3238f6c9d9ff31d233bfa0e` |
| V/suite-final/final-integrity.json | `cb7827e372394e9fd12eaa066a4826b2b51c35116f3704cab32f66550d64cd36` |
| V/s2-regression/final-integrity.json | `ae4fdec6adbf9b2e78d304a4fc1e72546d7c2c8291a2e7a53679ae4f79e6ca35` |
| V/s3-final/final-integrity.json | `2cdc97669e41248301277a4395e87630d738aa1906bc27d54f85653caf6b47e8` |
| V/s4-01/final-integrity.json | `9ffe631888bcb184dc73b7590cbc3e6ad6e1a8ad9cdfd0bf7e5ef51cb97690c3` |
| P/docs/verification/FT10-UI-REMAINDER-integration.md | `c1492b2f600b4f24d92f06cca89c9471a9110da08a2e031143002be962e9466e` |
| P/docs/handoff/handoff-ui-remainder-integration-20261026.md | `2d4f74856b6c6cf6ca19bbfa1d92bd8d09b21085d2ed4133662c159a894f4f1b` |
| P/tests/formal/ft10_ui_s4_runner.gd | `423fad3b5d10fb2245295eed2f2419081113d10b011ce15f16838a0f54b65d18` |
| P/docs/formal-art/ui_s4_closeout.py | `161fbfac602e8c386773e5226a596d3b1003340b6f6290b182ec34799d6bd4c0` |
| P/docs/formal-art/ui_s4_negative.py | `484d2909445623477fda4719f8b5e320f70aecd850175f9c1f198e6f8fa4a4c4` |
| P/docs/formal-art/ui_error_gate.py | `fd4ad97c6040db11ce1d212d665d040d5d72996953e88c41fecedbd899a76fe3` |
| P/src/formal/formal_main.gd | `4e6ba3e101657cd7c60e63ba7eb1c86968e3f91b3d4d4ee9d469eb1c5d580669` |
| P/src/formal/ui/ui_art.gd | `1379622bd9967e9ec3a186b37ab6de75aa61479dcfe63c40821744c9606b5d5b` |
| P/src/formal/ui/information_shell.gd | `026602064d0b54035dafa4e9e584e53ffb35997fa0541e515afcb8e67bfb3af2` |
| P/src/formal/ui/information_text.gd | `c7e94f84cca4a7ac959d743cc75156892a8e2ea7c610702e3d17a6a3a8f4833c` |
| R/research/2026-10-26-ui-assets-integration-plan.md | `3b5e68490096820bd17f0179d2f01f76168bcd3ba001f9e9a3ee297acd244040` |

### 实际打开的131张原图

| 相对 V 路径 | SHA256 |
|---|---|
| s4-final/jobs/s4/screens/1280x720-150-day-s4-hud-selection.png | `24d85822ea9d18202ed53d85c10f645cd1159937bfdf7332f9dd65de1a645db9` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-build-selected.png | `3550ece6074b63ffbdb9c050f47353c92c272076d53f6addd9984cb200deb1e1` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-region-top.png | `a9be846a27c72344731d687df189c5cd01465a58c2cfc86e2d434adf021c81d6` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-region-bottom.png | `9bd2aa08b9c0cd9fb2510fe6b4900673555a566a114a65ad5b601b302f53da81` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-operations-top.png | `c80fc8d2b2af22b1e79520985e2e8ea76b7979f0687a8524dfb11af1b55d70e7` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-operations-bottom.png | `4e349d79d8ddee4ef76cfacda987f066f63cf190d7888185b0640a026f987104` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-research-top.png | `408381076d6746186191f44ca9b024a38869d243f04862e1829050227d2d066f` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-research-bottom.png | `d80c372389cee19f9ea8963b887fbf958f8183d6b3702448b09509a22e56d426` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-devices-top.png | `afcfbff261c0b6f2220f2459b30980dae35a18231cda7d72a7b1c6d9b6e80d94` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-devices-bottom.png | `654e28652c05775c853b2c5bc1373e9d92dc64965da245d6e1eb569c20b593db` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-settings.png | `d070dc86a8ed012f7f52bfb510621af83634f841a6c51cd95fb57bf0f842903d` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-settings-tab-focus.png | `bc43de88bed6a6591789ca5bc3c0f79511f79867d319e3b916ebd2f486fb9d47` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-tutorial-four-states.png | `e046d41df631bd63ef308cc5632c283571d177edf80b5ba9132e57223d5e7cd1` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-tutorial-review-bottom.png | `0e145160a367e5478b1c6ec91b34823a457d92368ba26dc7cc794e1b4f72522f` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H01.png | `effa8beb68a1932732c87a5e9b19095edd0aa1e688ab5e684d49840479cff027` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H01-bottom.png | `effa8beb68a1932732c87a5e9b19095edd0aa1e688ab5e684d49840479cff027` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H02.png | `e8cc512cf43a0c3bd97a29015f2cf08df16b17f9208417c9e34619ffb447b36b` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H02-bottom.png | `e8cc512cf43a0c3bd97a29015f2cf08df16b17f9208417c9e34619ffb447b36b` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H03.png | `8885ba86da9cedd533a17d3dccd8bc9bd68fdffd82fd2baba64f9df7e5e0bd90` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H03-bottom.png | `86139a90718360d248f656dfd41eeeb8c42fa77ab82a3e09362b3237a253cb6e` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H04.png | `43ebf21c53554a97f610b8977b103d117648e4a32e851f4b89a6802fc74fa8ea` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H04-bottom.png | `43ebf21c53554a97f610b8977b103d117648e4a32e851f4b89a6802fc74fa8ea` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H05.png | `5fbac2339c856d922ac18af1d7cc3b40984fe717d486a365527f738695adc1e0` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H05-bottom.png | `5fbac2339c856d922ac18af1d7cc3b40984fe717d486a365527f738695adc1e0` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H06.png | `8b636874f99d240d0eda96ad198cfbd2c16722a0a47254a6c0a17714a7c94d19` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H06-bottom.png | `8b636874f99d240d0eda96ad198cfbd2c16722a0a47254a6c0a17714a7c94d19` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H07.png | `5f496b57bdc82e41e63363169817d167eb172ee182848390f1738996b0ab8fd6` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H07-bottom.png | `5f496b57bdc82e41e63363169817d167eb172ee182848390f1738996b0ab8fd6` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H08.png | `8da843a26faf424a5f1ef43989d0bc56ae4eac068199db3c9a2c11fe20686f4e` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H08-bottom.png | `8da843a26faf424a5f1ef43989d0bc56ae4eac068199db3c9a2c11fe20686f4e` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H09.png | `41bbb10fddfd69ce679ec52e2de2beb75307ac6e37f7f9d36dcedbb60b6da983` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H09-bottom.png | `41bbb10fddfd69ce679ec52e2de2beb75307ac6e37f7f9d36dcedbb60b6da983` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H10.png | `a6ea88feb30bd0d6ea26333db7b22290c68ef15e8780725fc5d4406afd3975ac` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H10-bottom.png | `a6ea88feb30bd0d6ea26333db7b22290c68ef15e8780725fc5d4406afd3975ac` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H11.png | `8cbd7d228103c4a03c52c35876ab27e147109229435c4ec285950b7daf9aed9a` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H11-bottom.png | `8cbd7d228103c4a03c52c35876ab27e147109229435c4ec285950b7daf9aed9a` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H12.png | `cbc1014d7e588f4548e7ec81f425af8cec310fa96927d6ff996a029c96dd5d4e` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H12-bottom.png | `cbc1014d7e588f4548e7ec81f425af8cec310fa96927d6ff996a029c96dd5d4e` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H13.png | `df5e31094a0423729b78784b47903f9a8abeb453acbdb22e4625f4cc3417989f` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H13-bottom.png | `df5e31094a0423729b78784b47903f9a8abeb453acbdb22e4625f4cc3417989f` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H14.png | `e8a38d49bf9c8f39ba39238d88d9051a46d69ea891131e0e3ee951627ccb1f38` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-H14-bottom.png | `e8a38d49bf9c8f39ba39238d88d9051a46d69ea891131e0e3ee951627ccb1f38` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-notification-mixed.png | `5b9a1d938cdcca3d0486c1b6fc66c8f1467bf28b31984d95392784f87ea4a039` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-history-saved.png | `f8e458ba82206f4e125946abf1a2b0f705216b228f98281a503e93d34a770dae` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-confirmation.png | `11e20e8e6a2b8b1c5fa2ed41211540c04919b3bcbba46007f5cdbeb676d8cf41` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-over-confirm.png | `37ac5a34ec9775fc7a28738c1148404714444d9898978ee271a7d804d672cad6` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-confirmation-after-esc.png | `11e20e8e6a2b8b1c5fa2ed41211540c04919b3bcbba46007f5cdbeb676d8cf41` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-recovery-over-help.png | `9758a55009ab4d7ff4505ddf8bbc434a759ee541165527d66b2771ddf00c31f9` |
| s4-final/jobs/s4/screens/1280x720-150-day-s4-help-after-recovery-esc.png | `ff67a52b263a058180e03c42737b5f472dccfcfb6e12e9dfc5ae0405b75e55f5` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-hud-selection.png | `3aea92223939d105f20ca077744f1853ec22ccf5df9eb20757a14c3b127585a0` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-build-selected.png | `ffda08c80d3485e7482a3986b0cc579861b05239f65894743620c0d34bcbdd02` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-region-top.png | `135a78eac7b53d75a8bb3682136495ee920090600b972221e108d02604e9e39c` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-region-bottom.png | `658e2aaa3d2e5b0ecb7dfdf6df31a5fa6b5bc2ca3d0412f337123c9adab25c58` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-operations-top.png | `c80fc8d2b2af22b1e79520985e2e8ea76b7979f0687a8524dfb11af1b55d70e7` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-operations-bottom.png | `4e349d79d8ddee4ef76cfacda987f066f63cf190d7888185b0640a026f987104` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-research-top.png | `408381076d6746186191f44ca9b024a38869d243f04862e1829050227d2d066f` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-research-bottom.png | `d80c372389cee19f9ea8963b887fbf958f8183d6b3702448b09509a22e56d426` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-devices-top.png | `afcfbff261c0b6f2220f2459b30980dae35a18231cda7d72a7b1c6d9b6e80d94` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-devices-bottom.png | `654e28652c05775c853b2c5bc1373e9d92dc64965da245d6e1eb569c20b593db` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-settings.png | `c552d2abbaabadd0450506e654d4eb2a3d79f441ee6766010630844f545b003d` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-settings-tab-focus.png | `f5aa196954f1dc56ed686675e28a8ad6431c20bae3673389523795e316df47f0` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-tutorial-four-states.png | `5257a08980c427d19e4f91688cc759b1a3d02d2ec9c06324a5324af69329e012` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-tutorial-review-bottom.png | `a43ef211fc2ed5c3f0e9e96c75a0b5f98a187a6db32140d2d3ccc399fbc7ec66` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H01.png | `941a694bcdcd5e309eab7102eaa62201371382e27d1c535020a238bc94364633` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H01-bottom.png | `941a694bcdcd5e309eab7102eaa62201371382e27d1c535020a238bc94364633` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H02.png | `43fa26504e5ff636f29f0ad2ad9ab4fd0462ae2027b784ca2b10c8b6fb9c3d42` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H02-bottom.png | `43fa26504e5ff636f29f0ad2ad9ab4fd0462ae2027b784ca2b10c8b6fb9c3d42` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H03.png | `b04139b14f2b5aeb2550d5cd335f669af069b2c64ea593f29c8bea2ee6d93c3f` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H03-bottom.png | `2edade5921b90b731c7ca61a54c9064ff17d4989078f678e69a9da2d8dc8141f` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H04.png | `00064734a956907af318fd409c7010f4451e7a5ac4d0f1a89d4af528aad369c7` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H04-bottom.png | `00064734a956907af318fd409c7010f4451e7a5ac4d0f1a89d4af528aad369c7` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H05.png | `ac98ba70e1047a90708b05e785d41622a9a771fa80c66698f9c2ff935d6b844c` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H05-bottom.png | `ac98ba70e1047a90708b05e785d41622a9a771fa80c66698f9c2ff935d6b844c` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H06.png | `52de98d03052e5732c0446e4fd93bb04d51da4e5516ff1dd8a64642023873a53` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H06-bottom.png | `52de98d03052e5732c0446e4fd93bb04d51da4e5516ff1dd8a64642023873a53` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H07.png | `271f3aceab2dbda0707df233b1cfd6529f458047530639fc11a51729dde7c687` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H07-bottom.png | `271f3aceab2dbda0707df233b1cfd6529f458047530639fc11a51729dde7c687` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H08.png | `5e3976aad663b89da711dbf0e988a6ddbb7e54c993a0e3486560404e068eadd6` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H08-bottom.png | `5e3976aad663b89da711dbf0e988a6ddbb7e54c993a0e3486560404e068eadd6` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H09.png | `01f2cdea44c398a81f6e849889620d36f1bd1d520a19f90a632d92b98dbe9364` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H09-bottom.png | `01f2cdea44c398a81f6e849889620d36f1bd1d520a19f90a632d92b98dbe9364` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H10.png | `230fc21cf58ac3fe07269596d1e381b27e6f7d04d853882dcd3f8ba85bc7d1bb` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H10-bottom.png | `230fc21cf58ac3fe07269596d1e381b27e6f7d04d853882dcd3f8ba85bc7d1bb` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H11.png | `faae465d689a24186846bd428b3b65a8b7d734f5226f10ab9c65af81c71974cc` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H11-bottom.png | `faae465d689a24186846bd428b3b65a8b7d734f5226f10ab9c65af81c71974cc` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H12.png | `4bb50b336da5d2bd102915606635ed5e543e346e924e4cb08b9624df307eaa4a` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H12-bottom.png | `4bb50b336da5d2bd102915606635ed5e543e346e924e4cb08b9624df307eaa4a` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H13.png | `7cdbcc6cfd8718f50d6afa749740df288bb6bb2d4876068f525b940ad72e6871` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H13-bottom.png | `7cdbcc6cfd8718f50d6afa749740df288bb6bb2d4876068f525b940ad72e6871` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H14.png | `153bf50690967c992ff350c0e4c77d599ffa9fc886d165c528f2cb8baab08d6e` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-H14-bottom.png | `153bf50690967c992ff350c0e4c77d599ffa9fc886d165c528f2cb8baab08d6e` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-notification-mixed.png | `048232fe53686d53d544b4ea8d4b9c546649ba76320627243bf668d3c8830092` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-history-saved.png | `c33f2a36be550f5cf39f57acfe45915e20705cf120bb0c5087908827fc6872ee` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-confirmation.png | `d7402003d11251110fb3690c699f0ba825eba666312d77fa682d9d8b4dc5b076` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-over-confirm.png | `d36c8b6a10581b6b05d3672e875ed9485c731a1b74f6f32ce18583cdb965bf97` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-confirmation-after-esc.png | `d7402003d11251110fb3690c699f0ba825eba666312d77fa682d9d8b4dc5b076` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-recovery-over-help.png | `886023dcb7e14846a633475f2bf10e56ab21053ca2307384a8a8c3e2bcbf351b` |
| s4-final/jobs/s4/screens/1280x720-150-night-s4-help-after-recovery-esc.png | `7074ba8b059ecd1a8e47254a74ee497561eff98e279bc175a6bf493ad4b68995` |
| s4-final/jobs/s4/screens/1280x720-100-day-s4-settings-tab-focus.png | `938a3799fa530ca238794dd39dfddcbd4f365d54fafc58f6841fccdcfa7cb434` |
| s4-final/jobs/s4/screens/1280x720-100-day-s4-help-H03-bottom.png | `bb28625a3ae032608548801ff3c19f4a1c2ac03bb582699289e400b0821e2faa` |
| s4-final/jobs/s4/screens/1280x720-100-day-s4-notification-mixed.png | `818045fbdd73b296944c2a87d238cda70bac4cce46ca3453b860da2c034e1bd6` |
| s4-final/jobs/s4/screens/1280x720-100-night-s4-settings-tab-focus.png | `64a383f1b83dbf56216719d57c9753f44a9a4c091e4bbc4e2417caa72dea76cb` |
| s4-final/jobs/s4/screens/1280x720-100-night-s4-help-H03-bottom.png | `df50fe746528a8e5d5ef71b1bde4cfbaafb9bbf0896156f6c7d0b1799e5b8620` |
| s4-final/jobs/s4/screens/1280x720-100-night-s4-notification-mixed.png | `976c564678b689601aa48c0c07d44b6de88cef508e7917ff5347f34f303811d3` |
| s4-final/jobs/s4/screens/1280x720-125-day-s4-settings-tab-focus.png | `15c388601f1348566a1c8a27e64859b254aadf1b16b58380642b172444713d2a` |
| s4-final/jobs/s4/screens/1280x720-125-day-s4-help-H03-bottom.png | `8f14adad65317e6f434cd2c6387d0d24eeabc0682ad26c60a01413be23674352` |
| s4-final/jobs/s4/screens/1280x720-125-day-s4-history-saved.png | `e346eeafba63a28eb5de3aa1931a717685c527e7067d2ab6ef7ad8ea2ff29c22` |
| s4-final/jobs/s4/screens/1280x720-125-night-s4-settings-tab-focus.png | `eb199fe3f10528863f275adcae80c79f17fe844ddc4b08c88be79a96fc52e568` |
| s4-final/jobs/s4/screens/1280x720-125-night-s4-help-H03-bottom.png | `f76b4ad7d49503b9b520a579ae6ca5992f91bd06a76092eea9b9aebf598fa574` |
| s4-final/jobs/s4/screens/1280x720-125-night-s4-history-saved.png | `c1ef278e6e1f3e6f4dee4dd065377b8c687d635f8a0d4d0216ec9d3e6d4bfe86` |
| s4-final/jobs/s4/screens/1920x1080-100-day-s4-settings-tab-focus.png | `87062be22e0fc68c1ddeac871b4b935943f102f8b7b3e9322f96b052261b72c7` |
| s4-final/jobs/s4/screens/1920x1080-100-day-s4-help-H03-bottom.png | `0241f7790a0bdb47600a7f0970e9598488cdd44655bbd2e3b8fe66355ff3b151` |
| s4-final/jobs/s4/screens/1920x1080-100-day-s4-recovery-over-help.png | `52a0e3cb11b68db07deefff6dbf7872b0aa8cc9230e576300b90360f9abe507b` |
| s4-final/jobs/s4/screens/1920x1080-100-night-s4-settings-tab-focus.png | `246896fce762b1807f859f732c9cce34dc726bd57d721bee682e9d95c1e05a65` |
| s4-final/jobs/s4/screens/1920x1080-100-night-s4-help-H03-bottom.png | `c81242d78e2777938da4b19f831ca56fe2849459c31afb01db0577289fa82a55` |
| s4-final/jobs/s4/screens/1920x1080-100-night-s4-recovery-over-help.png | `f29d30427cf500618654fdcc50e665cba839818da4b702e591f0eb12c9ba16ea` |
| s4-final/jobs/s4/screens/1920x1080-125-day-s4-settings-tab-focus.png | `112a32046eb7e91b4f5de2ab0db70fbe79158a4577b9bce1e09504d084aa80ed` |
| s4-final/jobs/s4/screens/1920x1080-125-day-s4-help-H03-bottom.png | `a26468d42f6ddc68b5705dd4cbe5cdd71e199e34bc79e1e12cf04e12a456f4ba` |
| s4-final/jobs/s4/screens/1920x1080-125-day-s4-confirmation-after-esc.png | `24260d573f6fc1eda3d15c771cbf484915010c1ff402cf3c470146b539f8f2f1` |
| s4-final/jobs/s4/screens/1920x1080-125-night-s4-settings-tab-focus.png | `e822eececcfc3a4c4909bbdf922fe5ef17e2ac05c730bdc989ee8c6cfc049dcc` |
| s4-final/jobs/s4/screens/1920x1080-125-night-s4-help-H03-bottom.png | `b5bc6328c531284fc30e2fec342a97d386bf3f1240f951d3e15f24c04abc359a` |
| s4-final/jobs/s4/screens/1920x1080-125-night-s4-confirmation-after-esc.png | `21486bb96a798f433bba914a724bb5c3d044f45dae1337e8c7301cbf77abd28d` |
| s4-final/jobs/s4/screens/1920x1080-150-day-s4-settings-tab-focus.png | `dd8281fbb948d8a9c228b44780cbe4177f78b105e1ff8b60eca0b927fb1d288b` |
| s4-final/jobs/s4/screens/1920x1080-150-day-s4-help-H03-bottom.png | `f67a46f254fea3ffa399719fd1c3fc651dd3427b7e87bd3d5533a30b7f7d66f0` |
| s4-final/jobs/s4/screens/1920x1080-150-day-s4-tutorial-review-bottom.png | `b5e9e96be17810157fc88e2ab6b2b0b59214e4e6260df1ad62d9104a5ae5121d` |
| s4-final/jobs/s4/screens/1920x1080-150-night-s4-settings-tab-focus.png | `b99aacaa5c269fc23eab983ef08354cbf733b35f6dd9ad87dc11cde4fd40dcf3` |
| s4-final/jobs/s4/screens/1920x1080-150-night-s4-help-H03-bottom.png | `a522b45c9eaef1628fb2fb5569d81a51f0a571b0f099a41cbf0e9cd6cea4f477` |
| s4-final/jobs/s4/screens/1920x1080-150-night-s4-tutorial-review-bottom.png | `911383fcdc198d85df5b5e1cf76bd625881f3c6dba9986fc157076c9488725c0` |
| s2-regression/jobs/s2/screens/save-150-halted-jobfalse-q0.png | `7993653acf8a6b0d71fab4ae7917430a37fc47f17329735f34b7615b444183c2` |
| s2-regression/jobs/s2/screens/save-150-bankrupt-jobfalse-q0.png | `c444df4b6701005bdeba12f7cff72fbe72ea80206ff41840550e30e0958ec835` |
| ../run-20261026T185201Z-s3/s2-regression/jobs/s2/screens/devices-stable-false-142.png | `afcfbff261c0b6f2220f2459b30980dae35a18231cda7d72a7b1c6d9b6e80d94` |
