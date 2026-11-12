# R9g13 F01 Claude 修正独立审查

状态：review；F01 原缺口有限通过，真实比较流水线 needs-followup。实际接受 2026-11-06T09:15:58.734757+08:00。

审查者 `/root/release_gate_audit`，session `01a1a6c2-1b63-7810-80a4-d2f6fa780bb1`；本人 rollout 最新 turn_context `{"timestamp": "2026-11-06T01:15:39.708Z", "model": "gpt-6-astra", "effort": "high"}`。未参与 Claude 修正或产品实现，曾发现并审查原 F01，非盲审；只做独立工具审查，不代产品/原生/性能验收。

## 独立结论

**Claude r1 已修正原 F01 的同源码异元数据误接收；可有限接收为验证工具修正。不能把它称为可立即执行的可信候选等价流水线。** 两项后续缺口已用独立纯 Python 控制确认：没有固定基线/公共观察工具锚定，和生成文件被混入严格源码集合导致条件误拒。原候选数仍 0，未运行游戏/导入，不宣布真实性能或语义通过。

唯一执行者当前按用户11-06决定为 Claude。统筹提供的本批实际身份为 claude-opus-5-5 / session4647e361-7e37-4a9b-9c58-8d2d48b47963，09:14:38 exit0；本审查没有实施修改。CLI先前只读接收 session64ed1b8d…与本写入批不是同一有历史上下文的会话。原 GPT 引擎申请08:42:02.722是用户取消，不是待返回或实验失败，不通过本审查恢复执行许可。

## 固定交付与独立核查

审查根 `E=research/2026-11-06-r9g13-f01-claude-independent-review-evidence`；实验根 `D=research/2026-10-30-ui-design-pack/performance-equivalence-r9g13`。固定字节保存于 E/snapshot，以下源码行号均指该副本。

- compare_semantics.py SHA256 `743ac54b2cdec16e24d7359f95ead4da42a972126f7ed803f02dfd278a31d153`；synthetic_controls.py SHA256 `c1e2a26a3abf97a11d9cc0cea5c18d0b34d1dd556b46a56f9816914477d7ab15`，均与指定交付匹配。
- 独立重算 preexisting-hashes.json 的 **7,445** 旧文件，仅 compare_semantics.py 改变；其原hash8e19d28f…，新hash如上。P HEAD95fbad8f，src/tests/content/assets/project.godot 对HEAD空diff。结果 E/independent-integrity-retention.json。
- AST独立比较：`compare()` 与原版完全相同，`run()` 内整个逐向量检查循环也完全相同；不存在删除旧种子/原字节/结果断言/分支计数/blob引用检查或扩大scrub。新增前置门禁和输出字段在其外。
- 实读原 F01全文、原静态预审、执行路线决定、claude-personal-acceptance.json，副本 E/references/。Claude 本写入批未找对这4份文件名并在delivery承认；本审补读不追记为作者当时已读。下一同作者批应收到精确文件路径，不能只拿旧接收摘要替全文。
- 实读统筹已跑的 `D/f01-claude-r1/controls/20261106T091507-40681595/control-results.json` 及控制源码：32项期望满足＝22前置拒绝＋7语义/证据拒绝＋2正控＋1旧红复现。旧比较器嵌入文本hash与8e19d28f…一致。本人未机械重跑同一32项，另补5项针对新风险的纯Python控制。

## 原F01修正核定

`source_map:56–81` 对规范相对POSIX路径、重复、越界、实际文件hash/bytes、symlink及全目录文件集合核验；内容身份为排序(path,实际hash)规范JSON的digest，排除目录/时间/kind元数据。不同manifest和不同实际runtime树均必需。同内容但不同目录/created不再构成候选。

`run:131–155` 要求14个唯一向量ID、definition schema v2、精确int候选数1，baseline manifest精确int0、candidate精确int1，二者均为semantic lane。bool不能替代int计数。

`check_observer_binding:88–97` 两边都从**各自**Session原文作唯一Observations preload替换，并要求正向/逆向字节对应；基线正文错误复用为候选、仅改观察副本均拒绝。`check_declared_change:100–117` 唯一声明对象严格三字段path/before/after，必须src/内真实不同hash；差异集合仅允许这一文件，只有Session变动才另容许正确重派生observed_session。其余业务、工具、overlay差异拒绝。没有改Session/经济/保存行为或伪造候选。

范围限制：`src/`前缀只界定工具层的声明文件，不证明某真实修改符合“纯派生热点/一个候选/不改经济”等任务授权。真实candidate diff仍须人工逐源审；存在内容差异不等于有收益，也不等于语义等价。

两正控是合成toy source（rate/step变化）和造出的相等trace，正确证明门禁**非全拒绝**及Session派生例外，不证明合法性能优化已运行。本人另用冻结9965真实UTF-8 Session和Observations文本，Session只加控制注释并重派生观察副本；固定工具接受正确2路径差异。这同样仅为源码身份/绑定的正控，只有7文件控制树和合成trace，不是实际candidate或引擎解析证明。

## R1：固定基线及公共观察/向量未锚定

确定事实：r1只比较两lane彼此差异，未读取/绑定 frozen-inputs.json，也不验证manifest.baseline_sha；未锚定已审semantic overlay或vectors.json的既定hash。14个唯一ID只能证明数量，不能证明原5+9名称/required_actual_counts未被共同改写。

独立控制 `shared-unpinned-baseline-change`：在正常单一声明差异之外，baseline与candidate共同将Observations源换成另一段字节，更新各自合法完整manifest，结果pass=true。`shared-unpinned-observer-change`：共同改变runner overlay也pass=true。两者都没有破坏Session派生绑定；这说明“彼此只有一处diff”不等于“相对固定9965及批准观察工具只有一处diff”。证据 E/independent-control-results.json；全部控制明确synthetic，未污染实验原件。

最小修正边界交原唯一Claude执行者：建立一个独立可信、固定hash的基线输入锚（9965文件集合/hash＋批准observer/runner派生规则与hash＋vectors完整hash）；baseline必须精确对应它，candidate必须在该锚上仅有已声明变动和正确派生例外。不要接受两lane共同重写“锚”后自证，也不能只检查字段baseline_sha文字相同。已有冻结清单和观察映射可复用，不新增业务优化或删旧原证据。当前交付delivery已承认基线未钉定，本审把该已知缺口具体化；不指控作者伪造真实运行。

## R2：源码输入与导入生成物的集合尚未分开

现场只读核查：runtime-baseline-r1 输入/实际均2462文件；runtime-measurement-r1均2460；两者尚无`.godot/`项。未执行被用户取消的导入。run_job.py 创建导入进程的路径为runtime，并只对原manifest所列文件做运行前后hash核对，没有为新生成物更新完整输入集合。

r1 `source_map:75–80` 将目录下所有实际文件纳入集合，要求等于manifest：

- 独立纯Python控制模拟导入后新增 `.godot/uid_cache.bin`，其余不动→`incomplete manifest`。
- 两边均将不同cache字节写入各自完整manifest→通过完整性后在唯一候选diff检查被拒绝为undeclared cache差异。

这是对生成文件**条件拒绝**的确定反例；不是实际Godot导入已失败。已有本地产品缓存目录有uid_cache/imported/editor等也不能代替本轮导入实跑。

最小修正边界：规范源码输入身份继续精确覆盖所有批准输入；运行生成物另设完整清单、来源/类别、前后hash与路径规则，保留证据，与实际引擎及输入绑定。不能仅把所有额外文件/隐藏目录忽略；不能一概跳过src下`.gd.uid`、资源`.import`或可能改变资源绑定的文件；也不能将两lane不同生成物误当“第二业务候选”。明确输入文件被改必须失败，未知新增可执行源码/资源必须失败，允许的生成物按狭义规则登记核验。若设计选择冻结导入后基线，再明确导入前后清单及只允许候选造成的派生变化，而非覆盖旧manifest掩盖事实。真实导入仍未经本批授权。

## 独立补充控制结果

| 控制 | 实际结果 | 有限含义 |
| --- | --- | --- |
| 新增未列入模拟cache | 前置拒绝 | 完整集合门禁会拒生成物 |
| 两lane各列入不同模拟cache | 未声明差异拒绝 | 单源diff与生成物差异尚冲突 |
| 两lane共同换未锚定基础源码 | pass | R1基线锚定缺口 |
| 两lane共同换runner | pass | R1公共观察工具锚定缺口 |
| 固定真实Session文本＋注释控制＋正确派生 | pass | 正向源码/观察绑定非全拒绝，无真实运行结论 |

脚本 E/independent-controls.py 只在本独立证据目录新建控制文件；复用固定比较器代码和合成fixture助手，未改D/P。原32控制与本5项用途不同，不把“37项全绿”混报成游戏验证。

## 剩余依赖与交接

materialize_runtime.py仍只会复制固定baseline并写candidate_count=0，现有observer副本也按基线生成；交付README明确承认，未被本批实现。修好比较器不等于允许制造真实候选；完整baseline分支/profile、最多一个候选定义、真实materializer/seed/raw/源绑定、等价后无插桩完整计时仍待实际推进。seq逐尝试/原始事件数、付费种子范围、before完整copy、profile扰动等原预审边界未被删除或关闭。

本批交review供唯一统筹有限复核：可接收F01原问题修正及旧断言保留；R1/R2与candidate materializer在正式等价前需完成。原32 FAIL、旧538、全部C2、原生UNKNOWN/真实输入缺口、13–14秒性能失败及全部发布门槛持续保留。无GUI/引擎/产品写入，无commit/PR/push/merge/发布，不自签上线。

固定交付回读：2026-11-06T09:21:36.562126+08:00，两份指定源码hash仍匹配，P指定区域cached diff亦为空；固定R1证据已独立封存，后续r2另审。
