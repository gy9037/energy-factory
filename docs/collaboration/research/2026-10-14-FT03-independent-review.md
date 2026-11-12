# FT-03 交付独立复核

结论：**不通过**。固定交付的包、证据索引和常规 runner 结果可信；但独立反例在固定源码及实际导出 PCK 中复现了根内链接保护、未来版本阻断、追赶任务载入校验的契约缺口，当前不能通过关键存储守护。实窗矩阵补证有效，真实输入等必要验证仍有保留。

复核日期：2026-10-15（文件名沿用派审指定日期）。角色：Codex 独立验收；未参与 Claude 实现或 PM 第一道检查。本报告不关闭任务、不宣布 M1 完成。无 commit/PR；未修改产品、包、被验资料或旧证据，未操作现存游戏实例，未读取真实默认档内容。精确模型/provider/session 标识未由工具提供，未猜测。

## 固定对象与方法

- 源：`bda18fe555b8e214a9913733092d627995083698`；交付：`f96bada66fe6c3cbb8e07c21fdee0c2e4b671a4c`；窗口补证：`8c0859ab90aa7615afef6558c70e4237ee6d5dc2`。
- 判据：[FT-03 清单](../product/energy-factory-formal-f1/docs/FT-03-kickoff-checklist.md)、[F1 方案 §8/9](2026-10-14-formal-first-playable-plan.md)、FT-01 v1.0.0、FT-02 v1.0.2 的适用契约；独立读取源码、[实现交接](../product/energy-factory-formal-f1/docs/verification/FT-03.md)、驱动和原始证据，并参考 [PM 检查](2026-10-14-FT03-pm-delivery-check.md)，不以 PM 结论替代实测。
- 使用 `code-review` 技能按 Standards / Spec 两轴并行只读审查；本会话负责证据重算、runner 和反例复现。原始两轴结果分别保留于文末，不把重复发现加总。
- 从 `8c0859a` 导出 48 个已提交源/配置/数据/测试/守卫文件到 `/private/tmp/ft03-independent-7yo2o7bn/snapshot/`。逐字节确认与固定提交相等，产品源/配置/数据又与 `bda18fe` 相等；不纳入并行 FT-04 文件。复核结束 HEAD 已是 `ddd41d6`（FT-04），**不对该新提交作结论**。
- 独立 Godot 运行均 headless、临时 HOME、独立 verification-dir、经 FT-02 预启动守卫生成 argv。反例也在实际 PCK 上以同版本编辑器引擎＋`--main-pack`＋临时外部脚本运行；这不是模板可执行文件的人工作业复测。

## 已验证结果

| 范围 | 独立结果与限度 |
| --- | --- |
| 证据集合 | `run-20261014T1442Z/INDEX-SHA256SUMS.txt` **124/124** 全量 SHA256 相符；固定 `8c0859a` 的 125 文件恰为索引覆盖的 124 文件加索引自身，全部与提交字节相等。当前磁盘另有 36 个 PNG `.import` 和 2 个驱动 `.uid` 生成文件，未纳入固定交付，不据此认定证据缺失；其生成者未确认。 |
| 索引与交接身份 | 索引 SHA256 `1dfd60c1e0ac43ea14973d1a7709cfc0251485e193dd88e527311f0435bd8521`；FT-03.md SHA256 `0fc9f241a1e2b77d6d0b03fdf77223f9f8b0320f2484dd5fc356b2f5d9810a98`。 |
| Mac 包 | ZIP 60,560,287 B，SHA256 `1444efde321fdb73ee880e4125807954b14e25d734280bbb6db2eda37b8fc8bb`；7 个非目录成员 CRC 正常、与现有解包逐字节相等。可执行 SHA256 `d12ff13511ee16325c0abdfbf1ef32d6a9c651ab157e29bce0c5dbbd63c9b80e`；PCK SHA256 `2b966b81566e91d3250110bb2e25ede35ff95aa1a53cb595430dd4263988964d`，147,048 B。均与交接相符。 |
| PCK / U-18 | 独立解析实际 PCK 的 44 项目录和数据，名单/大小/MD5 与清单相等，44/44 实际数据 MD5 正确；5 个 JSON 字节同时等于固定产品源与 FT-01 输入。无 tests/docs、旧 p1–p5 入口；formal 源与导出缓存边界相符。 |
| 6 次已交运行 | 两次模板二进制、三次无输入 T2 探针、一次实窗矩阵；各 exit=0。逐项核对 argv、HOME、run.json、49 个登记输出的大小/哈希、存档信封及 seq=1/t=0；日志位于同一独立 vdir，验证参数在 `++` 后。各 default-meta 前后字节相同。 |
| 独立复跑 | model **247/0**，UI **188/0**，gates **18 files / 2 presets / 0 failures**，全部 exit=0。model/UI 墙钟约 12.961/1.458 s。UI 为合成事件和测试时钟；未冒称真实输入。model 的故意坏 JSON 解析 ERROR 与用例相符；本环境另有引擎系统 CA 查询诊断 `get_system_ca_certificates`，保留原日志，不算业务断言失败。 |
| 模型/交互切片 | 单源 GridBasis=96×72，地图缩放 75/100/125/150 与 HUD 缩放分开；22 种四向占格、3/4 格与孔位、建造/移动/CAS 扩建、拒绝不发布、保存失败停机与固定候选重试的源码及常规测试相符。F01 初始64格；E1 41格/492C、E2 23格/414C。 |
| fail-closed 反例 | 在临时副本的 `buildings.json` 增加一个空格，源码与 PCK 探针均得到具体文件名的内容校验错误，候选存档目录未创建。 |
| 默认目录 / 补证边界 | 本会话只做真实默认树递归 lstat：P4 的39节点 mode/size/mtime_ns 全程相同，F1 默认目录始终不存在。临时副本48文件复跑后仍与固定字节相等。窗口补证相对 f96bada 只改 docs；原证据只有 RUN-LOG 和索引追加更新，其余原始文件未覆盖。未作全历史旧包扫描，元数据相同也不升级为历史“从未读取”证明。 |

## 问题清单（本会话复核结果，按严重度）

以下六项均**已验证**：反例只用人工构造的临时存档和根外临时替身，没有指向真实默认目录；源码与实际 PCK 结果一致。源位置均以 `bda18fe` 为准。

| 编号 / 严重度 | 问题、证据与完成判据 |
| --- | --- |
| **F03-01 / 高** | **根内文件/子目录链接未按 K-18 阻断。** [world_store.gd:149](../product/energy-factory-formal-f1/src/formal/save/world_store.gd) 直接打开代文件，162–174 行直接进入 quarantine 并改名，未先检查目标/父目录链接。将 `world-1.json` 链接到根外临时有效档后，Session 正常 ready/持锁并加载；将 `quarantine/` 链接到根外临时目录后，坏 world-2 被实际移至根外，Session 仍 ready。FT-02 §11 第844行明确要求根内不跟随链接、发现即只读；本例不依赖 TOCTOU。**完成判据：**各代、pending、quarantine、writer.lock/owner、清理/接管等实际 I/O 前落实链接检查，链接场景不跟随/不移动/不删除并切只读；补普通路径、文件链接、目录链接回归。Windows junction 另列实测，不虚称已过。 |
| **F03-02 / 中** | **FT-02 v1.0.2 追赶载入最低校验未落实。** [world.gd:170](../product/energy-factory-formal-f1/src/formal/model/world.gd) 仅查四字段、t区间和锚关系，[codec.gd:103](../product/energy-factory-formal-f1/src/formal/save/codec.gd) 据此返回 valid。哈希正确的 catchup 只含 `{start_t:0,target_t:86400,start_anchor_ms:0,trunc_ms:0}` 也被接收；将世界 `next_job` 设为2，并给 catchup 加入 `job:1,credit_ms:1000,wall0_ms:1000,rep_ticks:0,rep_coins:"0"` 后仍接收，尽管 `target_t-start_t=86400` 而 `credit_ms//1000=1`。键集、job编号、额度/截断、report等校验缺失。FT-02 第564–594行明确规定 **FT-03 起**载入实现同一最低列表；“FT-03 不创建任务”不能豁免读取校验。本轮未运行假任务，不猜后续损失。**完成判据：**落实该列表及 last_report 约束，哈希正确但关系不成立的代按既定坏代规则拒绝；补有效 C0/中间/终档与各关系反例。 |
| **F03-03 / 中** | **未来版本会先被旧数值规则误判为坏档，并继续写旧代。** [codec.gd:61](../product/energy-factory-formal-f1/src/formal/save/codec.gd) 全 payload `_ints()` 早于 schema/rules/content 判定。有效 world-1 加哈希正确的 schema=2 world-2（新增 `new_ratio:0.5`），得到 invalid“数值不是整数”；随后隔离 world-2、回退 ready，普通 C1 建造成功并生成 world-3。违反 FT-02 §1.2 第94–95行未来/不匹配版本只读阻断与不隔离约定；原未来文件被保留于隔离区，未声称被删除。**完成判据：**信封/最小身份验证后先识别未来及不匹配版本，再对本版 payload 校验；新格式新增小数等场景只读阻断、不隔离、不产生新代，旧 demo 处理保持原合同。 |
| **F03-04 / 低** | **合法设备 ID 被 32 位占格数组截断。** [world.gd:98](../product/energy-factory-formal-f1/src/formal/model/world.gd) 用 PackedInt32Array，但读取范围未与之匹配。`id=2147483648,next_device_id=id+1` 的合法 G1，codec valid，occupant=-2147483648，与自身重叠的移动误报 OCCUPIED；id=4294967296 时 occupant=0，已有占格被当空地。没有证据表明普通短期游玩会自然达到该编号。**完成判据：**ID声明上界、next_device_id增长与索引宽度一致，读取越界拒绝而不回绕；覆盖32位临界值/自重叠/非空格。 |
| **F03-05 / 低** | **JSON 安全整数上界多放一个值，可接收已舍入的输入。** [dec.gd:7](../product/energy-factory-formal-f1/src/formal/model/dec.gd) 的上界及比较允许2^53，FT-02 第570行要求至2^53−1。独立构造 t=9007199254740993，信封哈希正确，decode 返回 valid 且 t 变为9007199254740992。**完成判据：**本版 JSON整数按2^53−1等声明上界拒绝，不接受已舍入的超界值；补最大合法值和超界原文输入。本例是范围守护缺陷，未声称正常时间尺度会触发。 |
| **F03-06 / 低** | **16 位合法 seq 被文件名过滤忽略。** [world_store.gd:50](../product/energy-factory-formal-f1/src/formal/save/world_store.gd) 限制15位数字，与 codec可接收范围不一致。唯一 `world-1000000000000000.json` 信封/payload合法且seq匹配，Session却“新档已创建”，loaded_seq/seq_hw=1，生成world-1；原16位文件仍在。违反第467行扫描所有观察代并取高水位约定。**完成判据：**文件名/codec/递增上界统一，合法高位代正确加载并参与高水位，非法或耗尽上界安全阻断，不能静默走新档。 |

## 保留项与截图抽查

**中 / 必要补证（已交未测，非已观察产品失败）：真实 OS 输入与完整实窗移动提交仍待验。** 窗口矩阵记录243条逐条ok、36张PNG，结果与stdout计数相等；36张均独立核哈希、PNG chunk CRC、解压长度、记录尺寸。驱动确实创建窗口并等待渲染，但事件由 `Viewport.push_input` 合成；`real_os_input_events={}`。全6档只有红色非法移动预览、Esc取消，没有实窗绿色合法释放提交。地图75/150端点有源码/UI测试，实窗驱动主要走100→125→100，未证明端点真实输入。按清单R-18，不能替代V7或关闭PM R1；应由统筹安排系统级输入/人工通道，并固定新证据关联。

目视抽查 **12/36**：六档全部 `_1_init`，另 `1280x720_100_2_select`、`1280x720_125_3_zoom`、`1280x720_150_4_pan`、`1920x1080_100_5_edge`、`1920x1080_125_6_move`、`1920x1080_150_6_move`。占位建筑、多格/表头、选择及红预览与记录一致，未发现截图阶段/尺寸错配；未逐张目视或独立重测全部像素中心，不把驱动的1.616px测量冒称本人测量。截图来自根视口纹理。1720×1440物理屏上1920窗口超界，完整纹理不能证明人眼整窗可视；作者对此已如实披露。

- **Q-05 待决：**当前仅鼠标路径设置地图选中，M要求已有选中；IDLE方向键/Enter不选机。FT-01 §8.1保留键盘选择入口，但清单Q-05的格光标只是待PM裁定提议。列为范围/可访问入口待澄清，不擅认格光标机制已批准，也不据此另判确定缺陷。
- **低 / 已知复验可携性：**PM R2仍成立，旧驱动引用 `/tmp/ft03/` helper；说明已披露。本次使用固定守卫及临时 supervisor，无需修改原驱动，未据此否定旧运行真实性。
- **未验证：**Windows junction/大小写、真实磁盘故障与原生关闭、触控板、人工M项；隔离HOME的引擎空目录/缓存副作用沿FT-11。默认树元数据一致不替代这些检查。
- **M1守护：**固定FT-03源无经营tick/自然回款科研链，建筑仍占位；扩建 fixture 不证明正常新档自然可达扩建。此为已批准分工的未完成部分，须FT-04及必要FT-08/09另交固定包，不能将本报告或243项窗口检查替代M1产品/试玩验收。

## 两轴审查原始口径

**Standards：6项规范违约，优先级P1三项、P2三项；未发现额外的 Fowler 代码结构类问题。** P1按子审原顺序为根内链接未保护、v1.0.2强载入校验缺失、未来schema先被旧数值校验误判；P2为设备ID的int32回绕、2^53上界、seq文件名15位过滤。各项固定源均为bda18fe，初始子审为静态推断；本会话随后全部复现，如上F03-01..06。最应先处理根内链接保护。

**Spec：2项实现缺陷候选＋1项范围保留。** 中：catchup载入关系校验不足；低：大ID占格截断；范围保留：键盘选机入口尚未落定，Q-05机制待决。旋转、多格、CAS、数据/费用与保存后换入等其余切片未发现新增确定违反。此轴与Standards有重合，不能相加宣称8个独立缺陷。

## 独立原始记录与交接

独立记录绝对根：`/private/tmp/ft03-independent-7yo2o7bn/`（临时产物，未提交；产品证据未写入）。`model/`、`ui/`、`gates/`、`probes/`、`package-probes/`、`boundary-source/`、`boundary-package/` 含结果/argv/日志；`probes.gd` 和 `boundaries.gd` 为反例驱动，`run-independent.py` 为隔离supervisor，`artifact-audit.py/.json` 为包/索引独立审计，`boundary-audit.json` 为固定字节与默认元数据收尾核对。复现须使用新的临时根/HOME/vdir和新夹具，不能复用已创建链接及代文件。

关键独立结果 SHA256：

| 文件（相对上述临时根） | SHA256 |
| --- | --- |
| model/result.json | `3d8de455db082bd4e6ff09b4801c2cfbaf0a0e2dbb0fb1c7c5709055ea4f6485` |
| ui/result.json | `ed530de2641004defd629ad3c1bc253a89c4d706d73ea2e2fd5b6a728b7b7ee0` |
| package-probe-results.json | `f79098552980dec665ec936d1f034ab0cb2d6ce19670a8ef6207b8698ae3bde2` |
| boundary-source/result.json（与package结果同字节） | `1c7b9e9dd9554b45021994965f0fc7d2a3f566e36e1ed562282707274fa8bbe1` |
| artifact-audit.json | `0c4b2bacd308c485e5ebe212c53be346411365bf07374155e7b1d7b23346732c` |
| boundary-audit.json | `1535b30ed4dc020476da63f0a4d46cf2cc2b036a5665a9fd06cda7d20eb57b3c` |

交统筹：F03-01..03优先定点返修，后续复核固定新源/包与新增反例结果；F03-04..06按边界影响明确修复或保留决定。真实输入及M1缺项继续分通道补证。本会话不替PM作产品批准、不自行关闭FT-03。
