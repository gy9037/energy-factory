# UI-REMAINDER S2 P2-03 fix3 非作者 PM 复验

结论：**pass，仅限本轮 P2-03 修复及 P2-02 页头无回归。** P2-03 可交统筹终验；没有新增未决 P1/P2。此报告不是 S3/S4、46 件全接入或 Windows 验收，也不替代 OpenCode 统筹终验。

审查日期：2026-10-27。审查者：Codex PM（本候选非作者）；Spec 与 Standards 由同属 Codex 审查工作流的非执行子审查协助，主审亲自打开图片并核封存。不是外部第三方盲审。未补做产品实现，未运行 Godot、作者 runner/finalize/negative 的执行入口，未改产品、素材、任务或已有证据；仓库内仅新增本报告。无新增 commit/PR/push。

## 固定对象与方法

- R：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`。
- P：`R/product/energy-factory-art-p2-r2`。
- V：`P/docs/verification/evidence/ui-remainder/run-20261026T180614Z-s2-fix3`。
- Q：同级 `run-20261026T163400Z-s2-fix2`；N/M：同级 `run-20261026T142335Z-s2` / `run-20261026T151619Z-s2-fix`；E/F：同级 `run-20261026T124045Z` / `run-20261026T131611Z-s1-fix`。
- 候选：`b166f655a46009dae6349bf0606c71122ce79a7f`，父提交 `17c5c7596a0fc998ed4d3b2fc92f3771cc27410e`。核验时 HEAD 等于候选，tracked 工作区为空。
- 输入：任务卡 `R/tasks/UI-REMAINDER-INTEGRATION-dispatch.md`、产品报告顶部 fix3、同名交接顶部、上一轮 PM fix2 报告、代码差异与原始日志/JSON/PNG。

以下“已验证”指独立读取固定字节、静态代码审查、原始日志与结果交叉核对、重新计算 SHA，或实际目视；不意味着本轮重新启动引擎。“推断/未验”单独注明。门禁补充试算仅在内存中运行分类/判定函数，不调用产品或产生运行证据。

## 分级与两轴结论

| 级别/项目 | 判定 | 依据与处置 |
|---|---|---|
| P1 | 无新增未决 | 未发现保护区修改、旧证据覆盖或失真的成功声明。 |
| P2-03：缺失 metadata 普通 ERROR 被漏门 | 已修复，PM 通过 | 两处存在性守卫；新测试普通 ERROR 为 0；原始 ERROR 分类进入 runner 与 finalize；零/正检查数负控均阻断。 |
| P2-02：deferred 页头残留背景 | 本轮无回归 | 72 条实际样式记录符合分档要求；主审抽看 12 张，100% 有背景，125/150% 无残留，回 100% 重挂。 |
| P3：历史错误与计数披露 | 本轮口径成立 | 旧 Q 错误仍保留并被新门拒绝；ft07ui 重复计数差异不冒充删断言；作者明确未目视。 |
| P3：已知 import 与未验边界 | 保留限定，不是新阻断 | 每组仍有两条已知 import 错误，不能写成“全部日志零 ERROR”；symlink 身份、Windows/DPI/性能等未验。 |

**Standards：通过本次范围。** 执行者维持 review，承认上轮门禁漏检，原失败不改写，来源/保护/封存可核；符合非作者先验再统筹终验的责任边界。**Spec：通过本次范围。** 用户指定的两处修复、普通 ERROR 门禁、两种计数负控、来源链与页头抽查均有对应证据。未发现需要执行者再修改的 P1/P2 项。

## 1. 产品差异与 ERROR 门禁

**已验证：**父子提交共 10,646 路径。其中产品仅 `P/src/formal/ui/ui_art.gd:108`、`:113` 两处表达式变化：先 `has_meta("ui_header_owned"/"ui_header_previous")`，为真才 `get_meta`，缺失返回 `null`。未关闭日志、捕获并吞掉错误、设置默认伪 metadata，未改现有对象身份判断、原背景恢复、Title 文字/字号/行高/顺序或高度门。

其余路径是 6 个工具文件、报告与交接，以及新 V 的 10,636 封存成员和 SHA256SUMS。现有 Godot 测试断言没有变化。保护区与旧证据另见第 4 节。

`P/docs/formal-art/ui_error_gate.py:12–33` 分别遍历 stdout/stderr，去 ANSI 后收集每条 `ERROR:`，包含普通 ERROR 和 SCRIPT ERROR。每条保留 stream/行号/message/category/product_trace；`res://src/` 回溯单独标记。无论有无产品回溯，未解释 ERROR 都阻断。

已知 import 例外只有两种精确消息：缺失 `res://formal_main.tscn` 和加载该资源失败。须同时为 import job、stderr、相应引擎回溯、没有产品回溯，每种最多一次。两条分别计数。相同消息出现在测试 job、stdout、缺少对应回溯、重复出现，或混入产品错误均不获豁免。

`ui_remainder_run.py:43–47` 将分类结果保存到 errors.json/exit 元数据，以 `job_ok` 决定通过；`ui_error_gate.py:35–47` 还要求 exit0、无 timeout/SCRIPT ERROR，非 import 必须 checks>0 且 failures=0。`attempt_ok` 重读原始双流日志，旧 final.pass=true 不能越过错误门。

`ui_s2_finalize.py:41–47` 对 suite/fix/affected 三个 attempt 使用上述判定，连同两种产品负控、错误门负控和保护检查决定 final.pass，再写 final，最后生成 SHA256SUMS。没有只汇总检查数而忽略错误的旧漏洞。

## 2. 门禁负控与旧 Q 复算

**已验证：**`V/negative-error-gate` 是独立 Python 进程向 stderr 输出 Godot 格式 missing-meta 产品回溯，进程退出 0。原始文本含真实换行；聚合 result.json 分别保存 checks=0 与 checks=1 两个场景，failures 均 0。其脚本使用同一 `classify/job_ok/attempt_ok`，并创建故意为 true 的旧 final 夹具。

| 场景 | 分类门 | runner 判定 | finalize 判定 |
|---|---|---|---|
| missing-meta，checks=0 / failures=0 / exit0 | blocked | blocked | blocked |
| missing-meta，checks=1 / failures=0 / exit0 | blocked | blocked | blocked |
| 两种精确 import 已知消息各一次 | known 各 1，unexplained=0 | 仅允许该 import 例外 | 不扩大到测试 job |
| 同消息在非 import | blocked | 不可通过 | 不可通过 |
| 已知消息重复或混入产品 ERROR | blocked | 不可通过 | 不可通过 |

审查侧独立在内存复算同类反例，包含 stdout/缺回溯场景；checks=1 仍被拒绝，证明不是仅靠零检查门。负控目录里的 `final-integrity.json` 是故意伪造的 legacy PASS 夹具，真正负控结论是 `result.json`。最终 job result 保留最后一次 checks=1，checks=0 在聚合结果与脚本中可核，不将其误说成两套独立 Godot run。

**范围限定：**这是合成原始日志对共享判定函数的负控，未实测整个 runner/finalize CLI 端到端故障执行，也不是新 Godot missing-meta 注入。作者已如实说明；结合入口调用链、新引擎日志与旧 Q 复算，足以覆盖此次漏门修复。

审查侧重读 Q：fix-01 / affected-02 / suite-final 分别恢复 **147 / 656 / 1274** 条产品 ERROR，均被新门拒绝，与 `V/source-error-audit.json` 一致。旧 Q 原 PASS 和上轮 needs-fix 历史不改写，不把旧机械 PASS 改称旧产品通过。

## 3. 新运行、负控与来源

| attempt | 测试检查/失败 | 测试普通 ERROR | import 已知 ERROR | 退出/门禁 |
|---|---:|---:|---:|---|
| V/fix-01 | 2,521 / 0 | 0 | 2（分别各 1） | exit0、无 timeout，pass |
| V/affected-01，7 job | 8,557 / 0 | 0 | 2（分别各 1） | 全 exit0、无 timeout，pass |
| V/suite-final，12 job | 28,660 / 0 | 0 | 2（分别各 1） | 全 exit0、无 timeout，pass |

suite 逐 job：art343、matrix3405、ft03ui199、ft07ui19539、help660、settings143、tutorial224、notify137、pages52、details56、sale319、matrix-shot3583，合计 28,660。每 job 的 argv/test/source/gate SHA、exit/result、errors.json 与 attempt final 对齐；逐个重读 stdout/stderr，测试无普通 ERROR、未解释 ERROR、产品回溯 ERROR 或 SCRIPT ERROR。不能将三组 import 合计 6 条已知错误写成“所有 ERROR 为 0”。

三个 attempt 的 source-manifest 各 **1,973** 项，独立逐项重算，runtime 与当前产品都完全相符。每个测试的实际字节与 argv 来源一致。没有将旧基线冒充此次新跑。

negative-header：exit1、135 failures，包含撤回自有背景与恢复原 override 的目标断言；negative-save：exit1、6 failures，为 halted 错误成功勾负控。两者 raw ERROR=0，均由目标测试失败杀死，不靠脚本崩溃。负控范围与隔离副本 mutation 可在各自 argv/runtime/result/exit/errors 中追溯。

ft07ui 从 Q 的 19,504 到本轮 19,539，测试文件字节相同；审查侧归一化对照仍为 **3,499 个唯一断言，缺失 0、新增 0**，净增 35 均是 E02 NAV-05 重复项。计数受 observer/baseline 重复次数影响是推断；可验证的事实是原断言字节与唯一集合没有删减，不能为了统一数字改写实际总数。

## 4. 封存、保护与旧失败

**已验证：**独立读取 SHA256SUMS，重算 **10,636/10,636** 个成员，差异 0；按同一排除规则枚举实际普通文件，成员集合缺失 0、未列入 0。SHA256SUMS 自身 SHA 为 `3b67e21a9b0ef6c5a8db02ac3c5d8b949a7b3d2b0e61eec2f39f3137ea9705a2`。

这里的 seal 是 SHA256SUMS 清单，不存在单独的 SEAL/SEAL.json 文件；不混淆命名。排除项为 `.godot/home/scratch/__pycache__` 和清单自身。final-integrity.json 位于封存成员内；源码顺序为先 final 后清单，已封存根再次 finalize 会拒绝。可复现指按清单重算相同摘要，不声称重跑引擎能产生逐字节相同日志。

保护普通文件 **1,631** 项，before/after 映射相等，当前逐项 SHA 全匹配。旧证据 **271,491** 项 before/after 相等，当前全量重算一致，重新枚举旧证据普通路径集合 added=0/missing=0。Q/N/M/E/F、旧 clean/P2/P2b/mutations 以及既有失败/中止记录在覆盖范围内，未被新 V 覆盖。原素材根 273 条 SHA 清单再次重算全匹配。

完整性限定为已声明普通文件和封存规则；未审 symlink 身份/目标关系，未扩称整台机器文件系统不可变。产品 model/session/save/content 等保护区及五 JSON/schema/经济/持久化未发生本提交差异。

## 5. 页头机械记录与实际视觉签认

`V/fix-01/jobs/s2/s2-records.json` 共 72 条页头记录：100% applied/has_override=true/StyleBoxTexture 24 条；125%、150% 各 deferred/has_override=false/StyleBoxEmpty 24 条。覆盖三种起始档位、重复 deferred、缩放返回；fresh 短 Label、既有及中途替换 override 的断言保留。专项 130 张截图的 frame_post_draw_arrived=true、synced=true、waited=0 均成立。

`V/screenshots.json` 的 **218 张**（专项130＋矩阵88）实际文件 SHA 全匹配。机械非空记录不能代替目视。主审本轮**实际打开 12 张**，仅抽查三页各 100→125→150→100 的关键页头；未声称看完全部 72/218 张。具体文件和 SHA 见后表。

目视结果：SP/TP/HP 的 100% 标题有蓝灰圆角背景及左侧短金色装饰；125/150% 标题恢复无局部背景的样式，旧圆角横条不残留；返回 100% 背景重新出现。中文标题完整可读，未见页头切字/溢出，字体随档位增大，没有靠缩字修复。弹窗外框的左侧金线仍在，是原容器装饰，不误判为 header override 残留。

这些图由挂载页的 show/hide 夹具展示。设置正文仍可显示初始 100% 选择，教程/帮助正文区为空，底层 HUD 可留夹具 blocked 状态；不能据此宣称真实用户打开、点击、刷新全部完成。本轮签认对象是页头背景及可读边界，不把夹具正文当完整页内容证据，也不据此重新打开历史页内容缺陷。帮助目录滚动裁切属于滚动视口，本轮不签认全目录一次可见或鼠标可达。

## 6. 未验项、交接与后续边界

- 本轮未运行 Godot；引擎行为基于新原始证据与来源链，错误门另作静态与内存判定复核。没有全新现场互动体验。
- 仅目视下列 12 张页头图；其余新图只核 SHA/结构，保存、信息页全状态视觉沿用既有审查范围，不冒称本轮全部重看。
- 每组 import 的两条历史缺场景错误仍属已披露限制，不等于导入资源无异常；此例外必须继续限定消息/回溯/次数/阶段。
- Windows、物理 DPI、长文字、性能、真实磁盘故障触发链、symlink 身份未验。
- 不代表 S3/S4 已做、46 件全接入、发布就绪或终验关闭。建议统筹以 b166f655 与本报告为固定候选完成终验，不自动启动下一阶段。

审查发现不要求补改；旧 P2-03 可在统筹复核后关闭。当前提交/任务状态的最终处理仍由统筹负责，本报告不自行修改。

## 7. 实际目视文件与 SHA256

下表每个文件均由主审实际打开。共同前缀：`V/fix-01/jobs/s2/screens/`。

| 实际打开文件 | SHA256 |
|---|---|
| `header-start100-step0-100-SettingsPanel.png` | `dba35ef2e86c9933ab181512183effadce510d2d22afc204d1a080cf79461e03` |
| `header-start100-step3-125-SettingsPanel.png` | `8733faec0b57f993d19994f2e5dccad66b4f8de656ea55c1e130e7338627bb7c` |
| `header-start100-step5-150-SettingsPanel.png` | `257d4e8c4fdb2fb30bbf7b5dec342961410c1447f12c5f38877a1a17336baa65` |
| `header-start100-step7-100-SettingsPanel.png` | `c13c256a0ea060ce68203c654d2bbfd411d1d421bd24bf20350ac991b1c20e26` |
| `header-start100-step0-100-TutorialPanel.png` | `a352f92e0636b605cfbeac74139efaa6154d3b246e56cf339134282642ad95d9` |
| `header-start100-step3-125-TutorialPanel.png` | `33c397fa8a54782c9c967ffed188edc37f6050036ebf90b9dc342c1dbd74da8d` |
| `header-start100-step5-150-TutorialPanel.png` | `b78d03bf3989af659882afa0127ed3e667cb884f52725ee020b6f75bbf7438d8` |
| `header-start100-step7-100-TutorialPanel.png` | `a352f92e0636b605cfbeac74139efaa6154d3b246e56cf339134282642ad95d9` |
| `header-start100-step0-100-HelpPanel.png` | `9cd6e8b2b9244fa75c74737df906c13f4815a23316ebffac72722e418f3202df` |
| `header-start100-step3-125-HelpPanel.png` | `f12278282ee083692641ea86d2946bba5d5d98ba990dc229edb648279388e717` |
| `header-start100-step5-150-HelpPanel.png` | `7c85d438239f21d90fddfb070f3ddf570c6461a3f2700a61071e5779d2fb9515` |
| `header-start100-step7-100-HelpPanel.png` | `a2fce611def7774b5c6cbf741a4a7a70e7d0823c6a0f95319cf150337ce23f97` |

## 8. 关键证据 SHA256

以下为审查时从实际文件重新计算的完整摘要；V/P/R 的绝对根见“固定对象与方法”。完整成员追溯以 V/SHA256SUMS 为准。

| 证据路径 | SHA256 |
|---|---|
| `P/src/formal/ui/ui_art.gd` | `e2d739f7583db6c4b759fd8e3ca62349517259f34a2091a84d57dd7737e812d0` |
| `P/docs/formal-art/ui_error_gate.py` | `fd4ad97c6040db11ce1d212d665d040d5d72996953e88c41fecedbd899a76fe3` |
| `P/docs/formal-art/ui_error_gate_negative.py` | `cfc897074b8c75c40ee4aeeddc8e14cf7a2f8ddcb8856eac3e3958d0ede5245f` |
| `P/docs/formal-art/ui_remainder_run.py` | `b970dac2bd28a56724a6fbcb0ffd78b57f3c11c2387ba8db22c097afa5e85925` |
| `P/docs/formal-art/ui_s2_finalize.py` | `fb8084acfc0371f907d6a3c37d6045c1314f52fd2cbb9b3edb9f2e09784b8edc` |
| `V/SHA256SUMS` | `3b67e21a9b0ef6c5a8db02ac3c5d8b949a7b3d2b0e61eec2f39f3137ea9705a2` |
| `V/final-integrity.json` | `f82cc80082dd15d5651ff4d8090953328328bf71daf411d1e07cd8c339528f4f` |
| `V/source-error-audit.json` | `66d4ed55409068f0c30153130b765689882839dc0f1a2a7927dcf3607c7606a7` |
| `V/guard-result.json` | `addf6400a73fcf2d6a67177dce875a2fcb54a9481df8eb38a42f8e232dd3e9e0` |
| `V/protected-before.json` | `c5b1deabe14eefe9c250f3adf3c117632249713c6a34734ce85af0a2d76cefac` |
| `V/old-evidence-before.json` | `bb7ef775f5662c4ecf75fdafddea2c3307ae20f01e7d85e2cebf645d14ebde62` |
| `V/screenshots.json` | `a92bcc813b5df4862bf522c7d9b8830a5b15662bee0bb6fdd1e75e0f3af7e302` |
| `V/fix-01/source-manifest.json` | `ade23d85dd90fa7107a4ff4c40592e3d3f3cc396408ac2bbfe30fbfe1a0bf3e8` |
| `V/fix-01/jobs/s2/result.json` | `34e5f8c654f0b2b02be16b8e9c9ddf2eaabd38c3d1892b0545c23ba5da56ee59` |
| `V/fix-01/jobs/s2/s2-records.json` | `0d081ca053e3bda76c6c0ccaf7fe8ab2da345143eaf1d264e0528c8cc4ffa586` |
| `V/affected-01/final-integrity.json` | `ba1811ed49d161e5ca73c26bc4e58eefa11bc5e5fc35139f301180ef8570deb6` |
| `V/suite-final/final-integrity.json` | `869f8e08e5ce1fbe473c1042bd6183ee31332166de104c6484001b276c642525` |
| `V/suite-final/jobs/ft07ui/result.json` | `7253a26e1b8f01b987fa6ccf0a96759ed31445ae562ec82d847ef12911d3ea6c` |
| `V/negative-header/result.json` | `6e109d5faee8ae957d66a9452052fc310e23567660d27261cfd086744be9f366` |
| `V/negative-save/result.json` | `b6e34ff4ef5e5cf58482eeca54f703f881e20baa4a2a3fd877bd51912e85298c` |
| `V/negative-error-gate/result.json` | `9eebe10b732c8c4f5a7f656f2dd6618879c800341ba23a0dee77fb21a26d2be9` |
| `V/negative-error-gate/jobs/s2/stderr.txt` | `c458cd062ad87482326fe4fa591e7fa1c1be1310253e112946d53dea170e87d1` |
| `P/docs/verification/FT10-UI-REMAINDER-integration.md` | `2445358fbac8caf85f5bc53afc8c0cab9bd78400a39772e97d006ccf497fbdfd` |
| `P/docs/handoff/handoff-ui-remainder-integration-20261026.md` | `a90b92d98f2ebda6d75dde9e8d5a059d6eb0a75c73b0e67de7fcec8a283e0d49` |
| `P/tests/formal/ft10_ui_s2_runner.gd` | `46a18fa51924845714d4fcd10e010bd146198a080d91f60c75839d1a7efe2353` |
