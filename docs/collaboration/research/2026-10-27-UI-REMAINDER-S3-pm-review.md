# UI-REMAINDER S3 非作者 PM 首验

结论：**pass，限 S3 本次候选及下述证据范围。** P1=0、未决 P2=0；保留一项非阻断 P3 工具建议及未验边界。可以交 OpenCode 统筹终验，不自行关闭任务，不代表 S4、46 件全部候选落点、全 108 页视觉或 Windows 验收通过。

审查日期：2026-10-27。审查者：Codex PM，本候选非作者；Spec/Standards 由同一 Codex 审查工作流的非执行子审查分别核对，主审亲读代码/关键原始证据、全量重算封存与保护文件并亲自打开 21 张图片。不是外部第三方盲审。审查未运行 Godot、未执行作者 runner/closeout/negative 入口，未改产品、素材、任务或已有证据。仓库内仅新增本报告，无新增 commit/PR/push/merge。

## 固定版本、范围与事实源

- R：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`。
- P：`R/product/energy-factory-art-p2-r2`。
- V：`P/docs/verification/evidence/ui-remainder/run-20261026T185201Z-s3`。
- 基线：`b166f655a46009dae6349bf0606c71122ce79a7f`；候选/审查时 HEAD：`bf808028f1a4b19c54b0e152195282f888796832`，直接父子关系。
- 固定差异：`git diff b166f655...bf808028`，唯一新增提交 `bf808028 feat(ui): submit S3 tutorial help and notification review candidate`。
- 输入：`R/tasks/UI-REMAINDER-INTEGRATION-dispatch.md` S3 段、接入方案、S2 终验/PM fix3 报告、`P/docs/verification/FT10-UI-REMAINDER-integration.md` 与 `P/docs/handoff/handoff-ui-remainder-integration-20261026.md` 顶部 S3。

已读研究/产品规则、阶段与协作补充。按用户本轮授权只做首验并落本报告，不更新任务/阶段/产品材料。下文“已验证”指源码、已有原始运行记录、独立哈希/集合复算或实际目视，不冒称本轮新跑引擎；推断与未验单列。

提交共 **23,140 路径**：5 个产品文件（formal_main、help_panel、settings_panel、tutorial_panel、ui_art）、1 个新增 S3 runner、3 个工具文件、报告/交接，以及 V 的 23,128 封存成员和 SHA256SUMS。没有修改已有 Godot 测试断言、经济/model/session/save/content/B04/旧菜单/场地图。

## P1 / P2 / P3

| 级别 | 项目 | 裁定 |
|---|---|---|
| P1 | 本轮无新增发现 | 未发现越权写盘、经济/保存契约变更或旧证据覆盖。 |
| P2 | 本轮无未决发现 | 设置/教程/帮助/通知语义与契约成立；首轮布局失败已通过局部修正、新回归和关键目视关闭。 |
| P3-01 | 保存负控应要求目标断言命中 | 非阻断建议。继承 `ui_s2_finalize.py:27–29` 对 save 负控以非零退出、任意失败且 ERROR 门通过判 killed，未强制保存目标命中。本轮独立核六条失败确为 halted 错误成功勾，因此本次负控有效。建议下次工具维护时加目标匹配，不需为本次重跑或改封存。 |
| P3 边界 | import 例外、显示夹具、抽样目视与平台限制 | 保留披露，不把机械通过或本次 pass 扩称全量完成。详见未验项。 |

## Standards

未发现本片未决硬规范问题。六个 attempt 的 argv/test/source/gate SHA、exit/result/errors/final 来源链一致；三 final 为 1781/0、2521/0、28600/0，测试 raw ERROR=0，各 import 两条已知错误独立记录。suite-01 九失败、早期专项、无效负控均保留。affected-02 的旧测试身份已披露，产品源一致。

四有效负控 18/99/6/6，exit1、ERROR0；无效负控 17,808 条资源 ERROR、killed=false，未进入根 final。ft07ui 的计数变化与归一化集合核对成立。`ui_s3_closeout.py:50–63、88–97` 核源码、计数、完整 attempt/raw 门及四负控，先 final 后封存；报告保留视觉/平台/S4 未验并停在 review。符合锁定规范 §19、§21、§23；无额外维护性阻断。

## Spec

未发现新增 P1/P2，支持 S3 限定通过。设置只新增说明图标；教程优先级与原文一致，保留待保存和导览已阅；帮助已读只取已有 seen_help。混合通知两图独立，原全文函数不改；历史仅从 saved_history 两数组决定空态，无新增业务写入。

新专项真实挂载，覆盖八步混合四态、优先级、不可用清理、14 主题正反、混合通知、历史空/非空、缩放和 Esc。显示夹具不等同真实保存链，原 notify137 回归作为补充，披露准确。建议项为上表 P3-01；其实际六条目标失败已核实，不阻断本轮。

两轴计数：Standards 硬问题 0；Spec 阻断 0、非阻断建议 1（P3-01）。

## 1. 设置与共用图标助手

**已验证。** `P/src/formal/ui/settings_panel.gd:167` 仅向原 SessionNote Label 接 `settings` 图，原 NOTE、选中状态、当前尺度/主题/来源文字、恢复默认及关闭逻辑未改。100/125/150 截图均明确“仅本次有效，未保存”；图标未挤掉说明或底部按钮。

`ui_art.gd:75–108` 抽出 `label_symbol` 支持 step 资产，原 `label_icon` 保持调用入口和 ui_icon metadata，再委托实际纹理/左留白/尺寸。使用原 Label 身份、文字、父路径和焦点锚；新子 TextureRect 为 IGNORE/FOCUS_NONE，图形 32*s，文字留白 36*s。optional_header 与两处 has_meta 修复未改，未调低文字字号。

新专项检查 NOTE 全文、world/seq/save-root 不变及无 settings 文件；suite settings143 的 NOFILE 段检查设置前后保存根/默认根没有 settings/cfg，并静态排除 settings_panel/formal_main 的 FileAccess/ConfigFile/user:// 等文件入口（`tests/formal/ft10_s_runner.gd:312–336`）。本次产品差异也没有读取或写入配置文件的新路径。结论仍为会话内设置，不是设置持久化交付。

## 2. 教程八步四态、复看、已读与结果

**已验证。** `tutorial_panel.gd:271–303` 的图形优先级与既有 step_state 同序：completed→icon-check；skipped→step-skipped；recommended→step-current；剩余已知步骤→step-pending；`ok=false` 清除步骤图形，不把不可用显示为 pending 或成功。

Status 使用 tutorial 类型；ReviewTitle 跟随复看步骤状态；相关帮助行按 seen_help 显示 check/help；Result 非空只用 info，不按结果文字猜成功。原“待保存”、TUT-08“导览已阅（待保存）”、只读复看/不重置进度等文字和业务按钮逻辑保留。

`ft10_ui_s3_runner.gd:53–90` 在三尺度对八步布置混合四态，核实际纹理/可见/非交互/32*s；TUT-01 做 completed 与 skipped/recommended 重叠优先级，以及 unavailable→pending→current→skipped→completed→pending 往返；相关帮助未读→已读、结果 info 同步。不能把这些测试说成八步逐一四态的完整笛卡尔组合。源码采用同一映射函数，此抽样未发现错态。

首轮 1280@150 TUT-08 的 F01–F05 定位按钮超出滚动视口是真实回归。最终只把教程 body/ReviewBox 两处局部 separation 改为 0（`:115、122`），保留字体、正文、按钮及旧断言。suite-final matrix/matrix-shot 原“六定位完整可见可点”断言均通过；主审亲看昼夜 locate，两行 F01–F06、结束复看、跳过全部引导及关闭均在框内。未通过扩窗或缩字掩盖。

## 3. 帮助 14 主题、焦点与模态

**已验证。** `help_panel.gd:324–340` 将 SeenState 接为未确认 help、已确认 check，进度不可用时清图。TITLES/BODIES、标记已读处理、按钮 disabled/tooltip、anchor 及焦点代码无本次业务差异；打开或浏览不自动标记已读。

S3 专项三尺度对 H01–H14 全部执行 false→true→false 并核实际纹理及正文前缀；H14 三态图已目视，图形/原文/按钮禁用状态同步，没有残留成功勾。原帮助660、教程224、设置143及 ft07ui 回归保留焦点、锚点、Tab/Shift-Tab、F1 叠层、逐层 Esc 等断言。专项还实际发 F1/Esc，核帮助在设置之上、一次 Esc 只关闭帮助。

首轮 H03 正文 377px 超过可见 365px，最终撤掉冗余 TopicTitle 图，将类型保在 SeenState。H03 完整正文旧几何断言最终通过，不删字/改字号/放宽断言。本轮实际看的是 H14 关键图，**未亲看 H03 专门图**，H03 修复结论来自代码差异与几何证据，不冒称全14主题目视。

## 4. 混合通知、历史及保存契约

**已验证。** `formal_main.gd:271–283、682–695` 新增 achievement/tutorial 两个装饰，分别按 completion_shown 的两个数组独立显隐；IGNORE/FOCUS_NONE，缩放时重挂纹理/尺寸。`completion_text` 原成就先、教程后全文逻辑未改，没有拆成竞争消息或覆盖其中一类。知晓仍只清空当前 toast。

`formal_main.gd:309–316` 读取一次 `session.saved_history()`；Title 为 notifications；Info 仅在 achievements 和 tutorials **同时空**时用 empty，否则 notifications。不读取当前 toast 或当前内存完成状态猜历史，不新增保存/授奖。S3 专项单成就、单教程、混合、清空均核文字和图标；历史有→空→有、原全文、不开 toast 及最终 world/seq/save-root 不变均通过。单个保存数组非空的历史组合本轮未专门各截图，AND 判断已静态核对。

新专项中的教程 view、completion_shown 和 `_saved_earned/_saved_completed` 为显示夹具，不能冒充完成业务→落盘全流程。原 notify137 新跑覆盖保存/故障重试/确认/历史语义；S2 regression2521 新跑覆盖 success 仅 ready+无 job+q0、错误/只读/处理中其他分支及往返。产品 SaveState 分支无本次修改，negative-save 六条实际失败对应 halted 应 error 却 save，非脚本崩溃。

## 5. 运行来源、普通 ERROR、四负控与失败保留

| attempt | checks / failures | 测试 ERROR | import 已知错误 | 身份及结论 |
|---|---:|---:|---:|---|
| s3-final | 1781 / 0 | 0 | 2 | 最终专项，exit0、pass |
| s2-regression | 2521 / 0 | 0 | 2 | 最终 S2 回归，exit0、pass |
| suite-final | 28600 / 0 | 0 | 2 | 最终 12 job，全 exit0、pass |
| affected-02 | 8557 / 0 | 0 | 2 | 7 job，产品已为最终字节；S3 runner 尚为早期覆盖 |
| suite-01 | 28720 / 9 | 0 | 2 | matrix4/help1/matrix-shot4 失败，final=false 原样保留 |
| s3-01 | 1430 / 0 | 0 | 2 | 早期覆盖保留，不冒充最终1781 |

suite-final 逐 job：art343、matrix3405、ft03ui199、ft07ui19479、help660、settings143、tutorial224、notify137、pages52、details56、sale319、matrix-shot3583。最终无 timeout、-15 或 SCRIPT ERROR。审查侧重读 stdout/stderr 并对照 errors.json/exit/final；普通 ERROR 门沿用 S2 fix3，共享分类器字节未改，各 import 两条精确已知错误单独记录，重复/非 import/产品回溯/未解释 ERROR 仍阻断。不能写成所有日志 ERROR=0。

三个最终 source-manifest 各 **1,974 项**，逐项 SHA 与各 runtime/当前产品一致。affected-02 同为1974项，runtime 自身全匹配，当前差异仅 `tests/formal/ft10_ui_s3_runner.gd`；该局部回归的产品身份有效，最终新增测试由 s3-final 证明。每 job 的 argv、engine/test/source/gate SHA、隔离 HOME、result/exit、原始日志链均核对。

ft07ui 从 S2 fix3 的 19,539 到本轮 19,479：测试字节相同；审查侧从 result 重算归一化唯一断言仍 **3,499**，新增/缺失均0，净−60 全部是 E02 NAV-05 重复项，差异表与 count-audit 一致。时序导致重复次数变化属于推断，实际总数和未删断言是已验证事实。

| 有效负控 | 退出/失败 | 实际目标 |
|---|---|---|
| negative-pending-as-check-r2 | exit1 / 18 | pending 误显示 check，命中 transition pending exact texture |
| negative-unread-as-check-r2 | exit1 / 99 | 未读误显示 check，命中 H01–H14 read false exact texture |
| negative-mixed-type-hidden-r2 | exit1 / 6 | 隐藏 tutorial 类型，命中 toast type visible tutorial |
| negative-save | exit1 / 6 | 三尺度 halted symbol + texture 各一条，共6条 |

四有效负控普通 ERROR=0、结果 SHA 匹配；前三个每次1685检查，headless无截图，不能与有截图专项1781直接等同。首个 `negative-pending-as-check` 漏隔离导入缓存，出现 **17,808** 资源 ERROR，killed=false/INVALID；根 final 明确未使用，原目录随封存保留。修正工具后新建 -r2，未覆盖无效结果。旧 S1/S2/fix 失败与旧封存另见保护核对。

## 6. 封存、保护与资源

主审独立重算 **23,128/23,128** 封存成员全部匹配，按同一排除规则重新枚举成员集合，缺失0、未列入0。SHA256SUMS 自身 SHA：`581a3e4ff00047de6c371ee6524d55b83aa290c1cbf1efcea17422f39dba0e44`。

本 run 的 seal 指 SHA256SUMS 清单，不另有 SEAL 文件。排除 `.godot/home/scratch/__pycache__` 缓存和清单自身；final-integrity.json 在成员内。closeout 先写 final 后写清单，并拒绝对已封存根再次变更；本轮只重算，未调用作者封存入口。可复现的是封存字节，不声称重跑引擎会产生完全相同日志。

保护普通 **1,631** 项 before/after 相等，当前全部 SHA 匹配。旧证据普通 **291,195** 项 before/after 相等，当前逐项 SHA 匹配；再次枚举旧证据路径集合 added=0/missing=0，包含旧 S1/S2/fix 及其失败/负控。既有素材根 **273/273** 清单再次重算匹配。五JSON/schema/model/session/save/经济/B04/既有资产产品 diff 为0。

`asset-usage.json` 只作46项导入/继承/S3落点索引；不把46导入等同每个候选消费者都已接入。symlink 身份与目标关系未审，完整性结论限普通文件与声明的封存规则。

## 7. 实际目视范围与视觉裁定

266 最终 PNG（S3 48＋S2 130＋矩阵88）的实际 SHA 与 screenshots.json 全部匹配。S3 48张同步 metadata 均 frame_post_draw_arrived=true、synced=true、waited=0。机械非空不等于视觉通过；主审**实际打开21张**，清单/完整 SHA 见后表，其余未声称已看。

目视结论：关键图内新增图形与原中文可辨，未见错态、覆盖文字、异常拉伸或窗口越界。设置100/125/150说明、选中档位及底部按钮完整；教程四态明确（空圈/实心点/横杠/勾），复看与已读一致，未保存结果显示 info；不可用时步骤图消失。150% tutorial-states 顶部视口不能一次容纳全部八步，但有滚动，这是正常视口裁切；另行查看昼夜 locate，六定位与末尾控制完整可见，未把首轮回归留成通过。

H14 false→true→false 的 help/check/help 与原文、按钮状态同步。混合 toast 同时见奖杯和书本，原两行全文完整，知道了按钮在框内；单成就/单教程分别只出现对应图。历史有→空→有时内容区 notifications/empty/notifications 正确切换，标题固定 notifications，原记录全文与关闭按钮可见。

这些是原生 SubViewport 证据的静态目视，不是本轮现场点击/真实设备 DPI 验证。历史 Info 图标在整段 Label 左侧居中，不把它解释成逐条记录的专属类型图。声明范围内未发现需返修的视觉 P2。

## 8. 未验项与下一步

- 本轮不重跑引擎；真实行为取自新原始证据/来源链，主审只读核验。
- 未目视全部266图/全14帮助正文/全部108页；H03修复仅代码与原几何断言核验。未做逐步全部状态笛卡尔组合、历史两种单数组非空的专门新图、极长混合通知全文布局验证。
- 新专项是显示夹具；真实授奖/保存、设置文件禁用、焦点/模态等由本轮已有回归补充，不外推到所有磁盘故障与生命周期。
- import 每组两条已知缺场景错误仍保留；不是导入资源无异常的签认。symlink、Windows/native、物理DPI/字体差异、性能、首次玩家未验。
- S4 未开始，三Title高度门/紧凑HUD文字策略继续保留；不宣称46项所有候选位置完成或整批UI关闭。

建议统筹以 bf808028 和本报告做 S3 限定终验。当前没有必须补改的 P1/P2；P3-01可登记后续工具维护。本次为完成通知，无需用户重复授权；是否接 S4 仍按统筹和已有授权边界处理，本报告不自动启动。

## 9. 实际打开图片与 SHA256

下表路径均相对 V，全部由主审实际打开；不将未列图片计入目视范围。

| 实际打开文件（V 下） | SHA256 |
|---|---|
| `s3-final/jobs/s3/screens/settings-150.png` | `3eb003c9222d7e53a3b4c1e332750f37a9f46324540667dba6945799483e4745` |
| `s3-final/jobs/s3/screens/tutorial-states-150.png` | `5950c315a00f5f27a7a4d7dba26abd5681c74b0629fd985753221bd15b870491` |
| `s3-final/jobs/s3/screens/tutorial-review-150.png` | `9e1f04038e349ebc27caf9b34fa2a8b2c49b19b96dcca08e7a5a3dcb966480ea` |
| `s3-final/jobs/s3/screens/help-150-false-253.png` | `4ca227437be5f0db6173c734719ece2c8c73672e5477fe38be4e7b29a2d57cc7` |
| `suite-final/jobs/matrix-shot/screens/1280x720-150-day-locate.png` | `66a10ef51e26dc78b8b0ea6c573060d4c9d282e72b8cf100c03a5dc59eec9255` |
| `suite-final/jobs/matrix-shot/screens/1280x720-150-night-locate.png` | `997ae9df89b3da2432631465c025439d389224f5c1c037e606b75effe4f07369` |
| `suite-final/jobs/matrix-shot/screens/1280x720-150-day-help.png` | `1e7e255e69b5dda2b5d1e6bd0f6343758dab0d57092665f0ed98b1a2764e4703` |
| `suite-final/jobs/matrix-shot/screens/1280x720-150-night-help.png` | `c505b29cc46cab83c6d1f588baf23223d9a5f21c996821b5a0229f825984d261` |
| `s3-final/jobs/s3/screens/toast-150-4-1-1.png` | `2f978836401801833f607c337693acebea20a2721e2e9e0fc281002b6f7cf138` |
| `s3-final/jobs/s3/screens/toast-150-2-1-0.png` | `16c2207752c45b72986ae5a5e2cf3d4814ef9620bfd0bbdd896b7d985bb51a81` |
| `s3-final/jobs/s3/screens/toast-150-3-0-1.png` | `56a3ebb36592c254d0253432d7a60c0ba64242ceec03d61bfbbada3bf8386031` |
| `s3-final/jobs/s3/screens/history-roundtrip-150-259.png` | `7f03a9deb388cd681e75f6d1148a7cd4b10b72fc39f0a9e5d57a1d1aeb008551` |
| `s3-final/jobs/s3/screens/history-roundtrip-150-260.png` | `1585d804bad2eb688ce3caf212ad1b03ece8d94b4e8fc467fbcf6933986285a6` |
| `s3-final/jobs/s3/screens/tutorial-states-100.png` | `cccb162e6d1d6583d816ff6d052e10c343dfd81e938d63f5c070b6d3b9f1e80a` |
| `s3-final/jobs/s3/screens/tutorial-unavailable-150.png` | `f7cbe332ad1e734810f78466e5cc1979922b270a3499e0478abf175d12ed77ba` |
| `s3-final/jobs/s3/screens/help-150-true-254.png` | `1f8cd9334a5b6bfcd4fd78ad741a5e6224b087b4080e0d80b81b262444d569a9` |
| `s3-final/jobs/s3/screens/help-150-false-255.png` | `4ca227437be5f0db6173c734719ece2c8c73672e5477fe38be4e7b29a2d57cc7` |
| `s3-final/jobs/s3/screens/settings-100.png` | `5bbe473af5fee9d48ce84faf84ee7d20b9f2fe6f311724f5f4c0909c4fa24763` |
| `s3-final/jobs/s3/screens/settings-125.png` | `5d8f43dae3fe468753bbeda329cc4c2f1a42b7eb458d28c81326ccb2105dffe9` |
| `s3-final/jobs/s3/screens/tutorial-states-125.png` | `b77ad79ffb59860267e438cb2998357c5013641c61ff7385613164190982a388` |
| `s3-final/jobs/s3/screens/history-roundtrip-150-261.png` | `7f03a9deb388cd681e75f6d1148a7cd4b10b72fc39f0a9e5d57a1d1aeb008551` |

## 10. 关键证据 SHA256

P/V/R 绝对根见“固定版本、范围与事实源”。下列摘要从实际文件重新计算，全部封存成员以 V/SHA256SUMS 追溯。

| 证据路径 | SHA256 |
|---|---|
| `P/src/formal/formal_main.gd` | `4e6ba3e101657cd7c60e63ba7eb1c86968e3f91b3d4d4ee9d469eb1c5d580669` |
| `P/src/formal/ui/settings_panel.gd` | `b88646008faaf55a3291ff0ccef1d17edd6b55a98dcac7078a59830c8915b64a` |
| `P/src/formal/ui/tutorial_panel.gd` | `5e7fd0a69742050f3acec00c7edd4753c8bb76804ab0ec19457a2da11a9c6108` |
| `P/src/formal/ui/help_panel.gd` | `39971b75461e80afad252934416a30de8a2157cb0cd3a21694d97bbce947303c` |
| `P/src/formal/ui/ui_art.gd` | `1379622bd9967e9ec3a186b37ab6de75aa61479dcfe63c40821744c9606b5d5b` |
| `P/tests/formal/ft10_ui_s3_runner.gd` | `b59ae08600b823f35174c4f3c69fb5070e4d5dd5da8344ad4761cd96c0a5d977` |
| `P/docs/formal-art/ui_s3_closeout.py` | `50c7ea9c46e42a610aefc1b9606c30e8a3eda13e6076ea9c0fa3904d661bf295` |
| `P/docs/formal-art/ui_remainder_run.py` | `cb274cedcc6ba6f0125532d00ea1963617a69e31c18d81d08a9daa1d2b654921` |
| `P/docs/formal-art/ui_error_gate.py` | `fd4ad97c6040db11ce1d212d665d040d5d72996953e88c41fecedbd899a76fe3` |
| `P/docs/verification/FT10-UI-REMAINDER-integration.md` | `6ab9e8d725dbaa925a52a001aae1789e4bd597b82b1484916fa768510d1ba69a` |
| `P/docs/handoff/handoff-ui-remainder-integration-20261026.md` | `0004b33941a875480ce0a62710fd03a9bf2411e905402c1e1dbb6ebef80422d2` |
| `V/SHA256SUMS` | `581a3e4ff00047de6c371ee6524d55b83aa290c1cbf1efcea17422f39dba0e44` |
| `V/final-integrity.json` | `59eb8314e8fc5b136fa2a13f7c5dd3804329bb19c7bce6694aa07495ae6ce5e6` |
| `V/source-audit.json` | `4af033baf68c0bc92e3f60f9bdadb830b892d7bc4fb04a54c14f60523bacddca` |
| `V/count-audit.json` | `752a981eac1d72ecdb05a8c723a7dbf2f035796a5d9e1cae7c75702c7c34e7a3` |
| `V/guard-result.json` | `f326ba69870e42d5b34d15e5eaa26925d0894e9111c4bfa6e6fc7b151899aae5` |
| `V/protected-before.json` | `c5b1deabe14eefe9c250f3adf3c117632249713c6a34734ce85af0a2d76cefac` |
| `V/old-evidence-before.json` | `5f67b646f4021f7c70f29a31a00dc0a4e2439efb30f87deb04d61119970dcc75` |
| `V/screenshots.json` | `c2869b6555ddf5a384fb536aa053df88be486aca0681419ca848bd863bc3d82e` |
| `V/asset-usage.json` | `138430784a23e8f45f09ce7297a557a5c10c0ce85d2c7a4dc7b1a257cab993c9` |
| `V/s3-final/source-manifest.json` | `619e5e8c5613da332b8bbf74a818a860e043fae8b6d4989b5eff68a2fb7629a4` |
| `V/s3-final/jobs/s3/result.json` | `6a196f6a16bfa07316f0b8ef75d8c9344b1520f06619a325099ffecee9903966` |
| `V/s3-final/jobs/s3/s3-records.json` | `995188c75ba439c06e0df7727ecb9fdd96fe0284f6ec0362743287d6969e3a42` |
| `V/s2-regression/final-integrity.json` | `07f7965428769faaf55801ee5f1945e864a0238a89f46b3bc08a0dd3076cabae` |
| `V/suite-final/final-integrity.json` | `c09547701bec20b73ea2d63ddcf55c0368a215c51e5d56a2c5b2926f5674e6bc` |
| `V/affected-02/source-manifest.json` | `4327e310422f94b909224ddbd4ac69ddbcbdcfa772f974eebb67faf2ef3266ef` |
| `V/suite-01/final-integrity.json` | `80e68ed7aec07fd5197b4ccc7f69e2c7869677241eed6990e40b085a73463965` |
| `V/negative-pending-as-check/exit.json` | `5fbbbe4344ee8dc134bc0ff7c1aec478262ed688c97a8af8a289fdebaaafcdf8` |
| `V/negative-pending-as-check-r2/result.json` | `8b07adb2f39817305014e82ea524f050997f3a65055e9a2b79505d7e39b8d304` |
| `V/negative-unread-as-check-r2/result.json` | `823ef6db98d098feae1ceba5cd81bbaee2dfbf0097232fadf1e69856d736d905` |
| `V/negative-mixed-type-hidden-r2/result.json` | `e4955d7e7dba6dcba436fc543d73b32cb5b77cccbe9366cdbbbf5b943dcfe73e` |
| `V/negative-save/result.json` | `65fc8752d7b88b6c9f7b4f2a58486b1c3fd4f5fac0677aeed9c544d869cd636a` |
