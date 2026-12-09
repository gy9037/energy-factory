# FT08-READ-R9-A2：Codex PM 定点复核

2026-10-20，北京时间。唯一复核对象为 FT08-READ-R9-A1 分析交付，不替执行者返修。

**结论：保留，仅 1 项 P3 证据表述需定点补记；新增 P1=0、P2=0、P3=1。** 时间语义、28 条事件复算、mmap 能力与实际捕获的区分、Q/U/C 不可判及下一轮建议的主要判断成立。P3 不改变这些判断，也不要求产品或测试返修。原 **IR-READ-01/P2、READ INCOMPLETE、r9 final=NOT RUN、旧 FAIL** 继续保留；原 P2 是既有运行验收缺口，不重复计为本分析稿新增 P2。本审不宣布 READ、Stage D、FT-08 或 M2 通过。

## 复核身份、方法与固定对象

本审为新 Codex PM 会话，未参与 A1 分析稿编写或 r9 执行。本地 CODEX_THREAD_ID 为 `01a1575d-4701-70d3-953c-d3f19764305e`；统筹交接记载外层 handle 为 `term_9db3fe7f-5990-4586-bf48-56bfd42a4ee4`，本审未操控或独立枚举该终端。系统标识为 Codex／GPT-6 系列，精确后端模型和推理档位无独立可核字段，不补造。

研究根 **R**：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`。

产品根 **P**：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`。

以下产品路径相对 P，研究／决定／任务路径相对 R；**E** 指 `docs/verification/evidence/ft08/run-20261020T024314Z-read-root-io-r9`，**EP** 指其同级 `run-20261020T024314Z-read-root-io-r9-preflight`。**A1** 指下表固定分析报告，**H1** 指其交接。引用 trace 行号均按原始 bytes 解码为 UTF-8／surrogateescape 后逐行定位，未清洗或回写。

| 固定对象 | 本审重算身份 |
| --- | --- |
| A1：`docs/verification/FT08-READ-root-IO-r9-analysis-20261020.md` | 221 行／33,459B；SHA256 `4c768cf6d221658daf7700eebd7bfeb77870fe9b7d708e8f95b5d856cdba59e7` |
| H1：`docs/handoff/handoff-io-root-trace-r9-analysis-20261020.md` | 44 行／6,275B；SHA256 `6305f09ec675e2895c5e18a4a269c8cb2bd76053df85aca76d6b5606c2186c33` |
| A1 提交／检查时产品 HEAD | `b91191160070b54961b0e4fd7237c36eaee83a27`；父提交恰为 `e6bfa1bbeb31353561231d1ea056ce1b10a9876f`；tracked clean |
| `E/trace.txt` | 2,986,008B；SHA256 `75ac46cfdaa8a33cd1f98f5206013080331b8994817c501b7b06465d9dd292ad` |
| `E/markers.json` | 551,590B；SHA256 `56ac38a50ead16003eda34aee0082c541656587d1d67d726fc97319892b299b4` |
| `E/analysis.json` | 7,471,041B；SHA256 `343282642f37cff6d5c2a8b99f4055b99634ee0da78147b3d86e497a3880249f` |
| `E/final.json` | 201B；SHA256 `baedc555341d90f2ad4c74e25a5c05988640c14e23d451cb647c0ac16e847324` |
| `E/runtime/result.json` | 756,694B；SHA256 `aadbab596090ac186f6e87a3a37b4b3f36efa92ef101ca31b1750c9df92705b9` |
| `EP/archive-index-full.json` | 14,279 行／810,216B；SHA256 `53aea94d5c709e1a45c82fc1ed9cc4ea90d9de68e617ad00b0eac40113076829` |
| `EP/archive-index.json` | 149 行／7,809B；SHA256 `e99d249c3be182998eabeacf5e8affc1eb00866996520f24a4bd795ca3c78309` |
| READ 原复核 | `research/2026-10-20-FT08-stage-d-d3a2-1e-read-review.md`，17,247B；SHA256 `690c8ea6900b5838d80ac930a526e687e328a1d4117cc4dcc6c563bc13efd68a`；重点 L5、41、91–105、115 |
| Q/U/C 合同解释 | `research/2026-10-20-FT08-read-first-shell-io-ruling.md`，8,366B；SHA256 `b107f7c204ca3a17bc64cbc2d79ac4ad22d0d4c33c40295dc43d02acbf965852`，重点 §2／L20 起及 L34 |
| 会话策略 | `decisions/2026-10-20-session-per-task-policy.md`，1,869B；SHA256 `23904d5c64b280ff6697b07c0fd0cff1fbda2c1ef3b41b7c676b237abcdd8173` |

已读统筹交接末尾 11:03、11:12 派工、11:22 交付及 11:26 A2 派工条，README、当前阶段、唯一 Idea、FT-08 任务、产品 PROJECT／AGENTS、协作试点补充、需求地图及锁定规范 §3／7／18–21／23。历史入口中的旧阶段或角色摘要不覆盖本次明确派工。

本审用独立 Python 只读代码重算 SHA、索引集合、JSON 数字及原 trace 时间区间；**未导入或运行执行者 parser、runner、audit／oracle，未启动游戏、引擎、测试、新 run、sudo 或 fs_usage**。Apple 固定源码从官方仓库另行只读下载，未只依赖 A1 的临时副本。事实、推断及未知在下文分别标明。没有补做新的运行验收。

## Standards 与 Spec 分列

| 项目 | Standards：规范与范围 | Spec：A–F 交付要求 |
| --- | --- | --- |
| 发现 | 新增规范违规 0；P1/P2/P3=0/0/0 | P1/P2/P3=0/0/1，R9-A2-01／P3 |
| 证据 | 指定 6 文件 docs-only 提交；原件对账；A1 L7–12、194–221、H1 L3–11、36–44 | 时间与 28 条复算一致；A1 L49–55、89–119；mmap 论证成立；仅 A1 L137 的一段物理读归因过宽 |
| 范围 | 未见产品／测试／五 JSON／公共 DTO／保存格式变更，未新增验收口径 | Q/U/C 未判通过；未用静态代码、native 成功或空输出替代系统正控 |
| 结果 | 交付物层面符合；A1 的全部历史操作无法由 Git diff 独立证明，见 F | 分析稿保留，需新会话定点补记 P3；原 IR-READ-01/P2 另行保持开放 |

## 发现：R9-A2-01／P3，字体证据链包含一条未指向字体的 RdMeta

**位置与身份：** A1 **L137**，SHA256 `4c768cf6d221658daf7700eebd7bfeb77870fe9b7d708e8f95b5d856cdba59e7`；所引原件为 `E/trace.txt` **L7665–7677**，SHA256 `75ac46cfdaa8a33cd1f98f5206013080331b8994817c501b7b06465d9dd292ad`。

**原表述：** 将“7665–7675”整体写为“同字体物理读”，且置于 F 事实段。原件 **7665–7674** 的确是路径明确的 `LucidaGrande.ttc`／`RdData[A]`；但 **7675** 为 `RdMeta[S] D=0x001494b9 B=0x1000 /dev/disk3 /dev/disk3`，完成时间 10:54:41.785754、duration 612µs。该行没有字体路径／文件 FD，不能仅凭时间相邻升级成已验证的同字体物理读。

**影响与分级：** 这是局部证据措辞与 F/I 分级问题，定 P3。7676 的字体归属仍由 **7648 open F9 → 7676 read F9 → 7677 close F9** 的完整生命周期支持，中间未见 F9 重开；它在完成时间重算后不命中 query 的结论不变。28 条计数、Q/U/C 不可判及 mmap 缺口均不受影响，没有据此确认新的产品缺陷或系统 IO 豁免。

**需要补什么：** 由统筹安排新会话在新补正记录／后续稿中将明确字体物理读证据收窄到 7665–7674，将 7675 单列为来源未定的磁盘元数据事件；如需归为字体相关，应提供实际 vnode／调用来源证据。前一种文字补记即可，不需要为此新跑游戏或提权。本审未修改 A1／H1／原 trace，也未替执行者补写返修稿。

## A. 交付与归档

**已验证：** `git diff-tree b9119116` 与 `git diff e6bfa1bb b9119116` 均仅为以下 6 个新增文件，全部磁盘字节等于提交 blob，没有修改／删除条目：

1. `docs/verification/FT08-READ-root-IO-r9-analysis-20261020.md`。
2. `docs/handoff/handoff-io-root-trace-r9-analysis-20261020.md`。
3. `docs/handoff/handoff-io-root-trace-r9-analysis-compacted-20261020.md`。
4. `docs/handoff/handoff-io-root-trace-r9-nonroot-20261020.md`。
5. `docs/verification/FT08-READ-wait-1800-r9-nonroot-20261020.md`。
6. `EP/archive-index-full.json`。

相对 e6bfa1bb，`src/tests/content/assets/project.godot/formal_main.tscn/export_presets.cfg` 零 diff；相对产品基准 `88eb781128dbb8a40ae64426c79bc59883eee646`，`src/content/assets/project.godot/formal_main.tscn` 也为零 diff。没有把此前合法新增的 IO harness 与基准产品代码混为一谈。

三份归档文档的尺寸／SHA 与 A1 L200–202、H1 L31–33 一致：

| 原样归档件 | bytes | SHA256 |
| --- | ---: | --- |
| compacted 交接 | 8221 | `8f509bdda334abb91b34d2c33be9067c9ef7cf8e23ed08c0c69e2fda1022bdb4` |
| r9 nonroot 交接 | 1970 | `4011ceda9f764bad74d0896a0ef051a08c06052ed140ce12921ae5abe2d70dd8` |
| wait-1800 nonroot 报告 | 4672 | `2e263eb225254ee07f856a0f0bbda61bfc1ccece614291d84bc343af73a86300` |

**独立全量对账：** 以 `os.walk(..., followlinks=False)` 枚举两个指定目录，普通文件比较 bytes 与 SHA256，目录比较完整相对路径集合，符号链接用 lstat／readlink 语义比较目标及目标文本 SHA。排除索引自身后，得到 **r9 2,795 项＋preflight 38 项＝2,833 项，2,832 个普通文件＋1 个符号链接，普通文件总 24,546,231B，77 个目录**。遗漏、额外项、字节／SHA 不符、目录集合差异、链接目标差异均为 **0**。唯一链接指向本 run 的 `engine-cache/shader_cache`，未随链接重复遍历；该目标目录内容已按独立目录列入。

完整索引确实包含启动前与启动后的现存材料：source、native、compile、runtime、engine-cache、trace／markers／analysis／final、launch／protection，以及 preflight 的 go、detected-tracer、analyze、supplement 等；不是仅列 launch 前文件。索引不自哈希，外置 SHA 与 A1／H1 相符。索引是现存证据清单，不等于这些原件全部已进入 Git。

旧索引仍是 **36 成员**，尺寸／SHA 见固定对象表，36 项全部 bytes／SHA 相符；r9 `SHA256SUMS.json` **49 成员**、fixed-input 的 **1,442 源码成员**、**651 组源资源／缓存绑定（1,302 个 SHA 比较）** 全部相符。链接目标文本 SHA 也相符。A1 表列的十份 harness／产品阅读文件均与 r9/source、e6bfa1bb blob 同字节，SHA 与 A1 L207–216 一致。

**历史边界：** 旧 `archive-index.json` 不在父提交 e6bfa1bb 的 Git 树中，本次提交也没有纳入它。可独立确认的是它当前仍保留 36 项、当前身份与交付声明相符及旧成员对账通过；不能仅凭 Git 零 diff 证明一个未跟踪文件从 launch 前至今从未被任何进程改写。未发现被改写的反证，也不补造不可得的历史快照。A1 L194、196 已明确旧索引和新索引分开，没有用完整索引覆盖旧件。

## B. 时间语义及应用范围

**官方来源独立核验：** 从 Apple 官方仓库独立取得 [固定 commit 的 fs_usage.c](https://github.com/apple-oss-distributions/system_cmds/blob/0ce86cd7632ac9dac7fb0fd4f6ce5222baab8384/fs_usage/fs_usage.c)。文件 91,960B，SHA256 **`48223e578b9ecb3497bde8010a25af507555a985abc2591192cef5d4908ebbd6`**，与 A1 引用一致。另查 [官方 tag 对象](https://api.github.com/repos/apple-oss-distributions/system_cmds/git/tags/705ff094b0223fe47d9aaff6622852d7e0dd8933)，`system_cmds-1026.140.2` 指向 `0ce86cd7632ac9dac7fb0fd4f6ce5222baab8384`。以下记该固定文件为 S。

本审只读取 `/usr/bin/fs_usage` 字节，SHA256 **`c8b458ffa7e7c0ca6ec961f81ea887d616d5995928578852430c81c154718ee5`**，内嵌 `system_cmds-1026.140.2`；没有执行该二进制。与 A1 L43–45 的当前本机身份一致。r9 当时二进制未单独归档及“没有重建核对出厂二进制”的限制继续保留。

| 复核命题 | 固定源码证据与判断 |
| --- | --- |
| 普通 syscall TIMESTAMP 是完成时刻 | S [L3184–3214](https://github.com/apple-oss-distributions/system_cmds/blob/0ce86cd7632ac9dac7fb0fd4f6ce5222baab8384/fs_usage/fs_usage.c#L3184)：START 保存 stime，exit 查找对应项并用结束 event.timestamp 调 format_print；[L1720–1765](https://github.com/apple-oss-distributions/system_cmds/blob/0ce86cd7632ac9dac7fb0fd4f6ce5222baab8384/fs_usage/fs_usage.c#L1720) 取该 event.walltime 格式化。成立，未推广到所有未审类型 |
| PgIn／RdData 时间与线程 | S L3675–3677 保存 issued_time／issuing_thread／issuing_pid，L3731–3733 保存 completed_time／completed_walltime；L3870–3871 用完成时间输出。故本表物理 IO 也应向过去复原，线程指发起线程，不证明用户代码显式调用 read／mmap |
| duration 含等待 | S [L2939–2965](https://github.com/apple-oss-distributions/system_cmds/blob/0ce86cd7632ac9dac7fb0fd4f6ce5222baab8384/fs_usage/fs_usage.c#L2939)：`ceil(mach_to_nano(now-stime)/1000)`，未减去调度离开／等待；是单调经过时间，不是 CPU 时间。不能再额外加一份等待 |
| W 与 -w | S L774–780 区分宽输出 -w 和 waited 跟踪 -W；L1048–1060 按需订阅调度事件；L3870–3871 对磁盘输出直接传 waited=1。A1 L51 的限定正确，PgIn 后 W 不独立证明曾采到调度切换 |
| 旧 parser 的区间方向 | 固定 `parser.py` L123–126 将 D+2µs 向两侧展开。SHA256 `fde99f141ff5d2944641e38da654d297d7d663447ccebde02648a6cc40139547`。已知完成时刻 T 后，名义活动区间为 `[T−D,T]`，不能把 D 作为向未来延伸的时间误差 |

本审独立从 raw 行抽取时分秒与六位微秒，duration 以十进制精确换算为整数微秒；marker 按 id 配对，取 enter.lo 至 exit.hi。为核 A1 表，复用其明确披露的外包 **`[T−D−2,T+2]`** 做几何相交，**不把 2µs 当已校准误差上限或新的验收规则**。894 markers 构成 447 对＝10 phase＋437 query，未配对 **0**，局部 wall 双读最大宽度 **6µs**；这些数字不证明 ktrace 与 Godot 两路 wallclock 偏差已校准。

28 条名义区间、D 值、旧 query 列及新 query 列逐条与 A1 L89–116 比较，差异 **0**；旧 22 条有 query hit，重算 **21 条有／7 条无**。仅在这 28 条既有 Q_EVENT 上复核时间方向，没有改写全部 11,992 行的判定，也没有生成新的 analysis／final 状态。

## C. 28 条 Q 候选逐条复算与归因

原 analysis 的 **28 条＝Q_COLD_IDS 25＋Q_REPEAT_ID 1＋C_FIRST_SHELL 内嵌 1＋U_OPERATIONS 内嵌 1**。机制计数 **15 条 swap PgIn＋12 条资产／相关 FD／路径候选＋1 条字体 read＝28**；“12 条”并非 12 次成功读取资产，其中包括 remap 缺失、目录元数据和 FD 操作。没有把 syscall read 与其物理 RdData 相加后称两次独立业务读取。

下表时间均为 **10:54:xx（UTC+8）**，区间列是名义 `[T−D,T]`；命中列按上节外包方法计算。Q冷／Q复／C／U运分别指上述四个原归属。S＝路径明确的 swap 机制，R＝资产链或路径候选且最终来源不可判，F＝字体 FD 归属事实、首次壳用途仅推断。表中“同”表示新旧 query id 集合相同，并非因果确认。

| trace 行／A1 行 | 原窗／调用 | D µs；名义区间 | 旧 query → 重算 query | 独立归因 |
| --- | --- | --- | --- | --- |
| 7285／89 | Q冷／PgIn[S] | 156；41.298233–41.298389 | #5 → 同 | S，swapfile31 |
| 7286／90 | Q冷／PgIn[S] | 125；41.299026–41.299151 | #8 → 同 | S，swapfile35 |
| 7287／91 | Q冷／PgIn[S] | 2057；41.306712–41.308769 | #60–69 → #60–66 | S，swapfile39 |
| 7288／92 | Q冷／PgIn[S] | 1380；41.309533–41.310913 | #66–72 → #66–69 | S，swapfile41 |
| 7289／93 | Q冷／PgIn[S] | 573；41.321843–41.322416 | #148–153 → #148–152 | S，swapfile32 |
| 7290／94 | Q冷／PgIn[S] | 1431；41.322555–41.323986 | #153 → 同 | S，swapfile33 |
| 7291／95 | Q冷／PgIn[S] | 1427；41.322562–41.323989 | #153 → 同 | S，swapfile33 |
| 7292／96 | Q冷／PgIn[S] | 1856；41.324073–41.325929 | #153 → 同 | S，swapfile40 |
| 7293／97 | Q冷／PgIn[S] | 1850；41.326076–41.327926 | #153 → 同 | S，swapfile13 |
| 7294／98 | Q冷／PgIn[S] | 182；41.328037–41.328219 | #153 → 同 | S，swapfile21 |
| 7295／99 | Q冷／PgIn[S] | 130；41.328486–41.328616 | #153 → 同 | S，swapfile25 |
| 7296／100 | Q冷／PgIn[S] | 143；41.328682–41.328825 | #153 → 同 | S，swapfile40 |
| 7297／101 | Q冷／PgIn[S] | 469；41.339572–41.340041 | #241–246 → #241–243 | S，swapfile10 |
| 7298／102 | Q冷／stat64 | 53；41.346590–41.346643 | #290,291 → 同 | R，`.svg.remap`，errno2 |
| 7299／103 | Q冷／stat64 | 15；41.346676–41.346691 | #291 → 同 | R，`.svg.import` 元数据 |
| 7300／104 | Q冷／access | 3；41.346690–41.346693 | #291 → 同 | R，同 `.import` |
| 7301／105 | Q冷／stat64 | 5；41.346697–41.346702 | #291 → 同 | R，同 `.import` |
| 7302／106 | Q冷／getattrlist | 8；41.346703–41.346711 | #291 → 同 | R，`/Users`，路径解析候选 |
| 7303／107 | Q冷／getattrlist | 6；41.346712–41.346718 | #291 → 同 | R，用户目录，errno1 |
| 7304／108 | Q冷／open | 40；41.346720–41.346760 | #291 → 同 | R，`.import` F9，仅 query 尾边界相交 |
| 7305／109 | Q冷／fcntl | 2；41.346760–41.346762 | 无 → 无 | R，F9 GETFD |
| 7306／110 | Q冷／fcntl | 1；41.346762–41.346763 | 无 → 无 | R，F9 SETFD |
| 7307／111 | Q冷／fstat64 | 2；41.346764–41.346766 | 无 → 无 | R，F9 |
| 7308／112 | Q冷／RdData[A] | 1650；41.346777–41.348427 | 无 → 无 | R，路径明确为该 `.import`；跨 phase 尾 |
| 7309／113 | Q冷／read | 1676；41.346766–41.348442 | 无 → 无 | R，F9／0x438 字节；跨 phase 尾 |
| 7356／114 | Q复／PgIn[S] | 224；41.461529–41.461753 | 无 → 无 | S，swapfile18；跨 phase 尾 |
| 7676／115 | C／read | 11451；41.776304–41.787755 | #423,424 → 无 | F，LucidaGrande.ttc；Q 前已完成 |
| 7708／116 | U运／PgIn[S] | 490；41.971951–41.972441 | #429 → 同 | S，swapfile41 |

**关键边界独立核算：** Q_COLD phase 为 **41.298045–41.346848**，Q_REPEAT 为 **41.450575–41.461549**；query291 为 **41.346626–41.346722**；query423／424 分别为 **41.792199–41.792273／41.792338–41.792378**。markers 的 id 行号分别为 phase #3 的 L120／8488、phase #292 的 L8501／12229、query #291 的 L8459／8472、#423 的 L12287／12300、#424 的 L12316／12329，与 A1 表相符。

- **7304：** 完成虽晚于 query291 结束 **38µs**，名义开始仍早 **2µs**；不能只看完成时刻排除 open，也不能以 2µs 相交确认由 cash_events 发起。它在 Q_COLD phase 内。A1 L127 保留边界歧义合理。
- **7309／7308：** read 开始早于 phase 末 **82µs**、完成晚 **1,594µs**；物理读分别早 **71µs**／晚 **1,579µs**。因此是跨 phase 尾事件，均未命中 query291，不可因完成在窗外而全部删除。7304–7311 无 F9 重开，7310 read B0／7311 close 后才出现后续 ctex 链；路径与 FD 生命周期支持 `.import` 身份。
- **7356：** 开始在 Q_REPEAT phase 结束前 **20µs**、完成在其后 **204µs**，没有 query hit；原 parser 按 phase 成为 Q_EVENT，A1 没有将其重写为 query 发起。
- **7676：** 结束早于 query423 开始 **4,444µs**；旧对称扩展将结束点向未来加 11,453µs 才错误命中 #423／424。字体 FD 归属可核；首次壳字体准备用途是推断，不能当 C 白名单已通过。L137 的单条 RdMeta 过归因见 P3。

资源身份也已核：`wind-rotor-day-06.svg` SHA256 `ba2191bd284a08c2d91a549166930b47eca28b9cd840ac925d507f6b57f96268`；`.svg.import` 为 `ef2e708f72bf483e5ac0499754e95ae11227ac8ced47a958ce7afa3b943831d2`；其 remap／deps 指向 `.godot/imported/wind-rotor-day-06.svg-a855b2238c3d8bb39523cd60a7b4488f.ctex`，该缓存为 `f0d1a5ec42204fce0a8b6b45e209db8f4e2c6d250d54d3a650697d0062ef58d9`。它未命中原 c_resource_paths，A1 没有扩白名单消错。

**归因审查：** 本审追读固定 `session.gd:321–329`、`observations.gd:332–409`、information_projection；cash_events 的显式调用是内存校验／复制，没有显式文件或网络调用。`field_view.gd:118–121,615–623,854–855` 与 `art_b04.gd:229–230` 则确有按转子帧惰性 load 的候选链。这支持渲染资源装载解释，但没有证明这些事件由该调用链独占发起。runner L73–87 的 Q 循环无 await，28 条线程尾号又都与 native main_tid=258115273 相同；这一紧张关系必须保留，不能用“后台启动预载”硬解。A1 L131–133 已保留未校准时钟／逐 query 原生线程／调用栈缺口，12 条 R 均未放行。

15 条 swap 的明确 VM 路径只确定系统换入机制，不能证明触发内存与产品／引擎无关。A1 L85 及 L119 把上层触发者和 Q 门如何处理留待证据／既有合同，没有从 Q 表删除它们。本审未发现将这些 PgIn 冒称产品主动 read、或把路径明确的产品资产 IO 一概洗为系统 IO 的倾向；唯一局部越过 F 证据的是上列 P3。

## D. mmap 能力、过滤、执行和捕获

**工具能力与过滤已验证到固定源码：** S L318 定义 BSC_mmap，L545 登记 FMT_MMAP；L1249–1254 订阅 BSD syscall 与 extended；L1334–1352 补 FD／地址／大小／offset／protection；[L2482–2517](https://github.com/apple-oss-distributions/system_cmds/blob/0ce86cd7632ac9dac7fb0fd4f6ce5222baab8384/fs_usage/fs_usage.c#L2482) 有真实格式化路径。因此“同版本支持 file-backed mmap 输出”有完整代码链，不能因手册未列 mmap 就判工具根本不支持。

S [L783–787](https://github.com/apple-oss-distributions/system_cmds/blob/0ce86cd7632ac9dac7fb0fd4f6ce5222baab8384/fs_usage/fs_usage.c#L783) 将多次 -f 按位 OR，mmap 在 L1610–1614 的默认分支由 FILESYS_FILTER 放行。原 argv 的 filesys＋network 不会因最后一个 network 覆盖前者。L1229–1233 的 MAP_ANON 丢弃分支确实存在，位于 BSD callback；canary 的用户态 flags 不含 MAP_ANON，但原始内核 entry／exit 字段未归档，不能从用户态参数直接证明实际两类事件均未触发该分支。A1 L147、153、164、171 对此保留未知，未强称已排除全部过滤分支。

**用户态执行证据：** 固定 `canary.c:71–88`（SHA256 `151b8ddaac261ca37c49bb06b20015c7408434542668973b5203919554d30ebf`）在同 PID 做 open／write／fsync／read 后，以 `PROT_READ, MAP_PRIVATE, FD9, offset0` 调 mmap，检查 MAP_FAILED，每 4096B 读取一次并 munmap。65,536／4,096＝**16 次触碰**，16×0x5a＝**1,440**。PRE／POST 结果均 ok=true、step=complete、errno=0、mmap_sum=1440、PID47282、main_tid258115273。native-build.json 绑定该固定源及 **-O0、exit0**；pre／post dylib 均 **34,936B**，SHA256 同为 **`a73ebda2095ecfde273dfd456773cc65058ee42dff02f1d9ff615e50dfb42454`**。这足以支持用户态走过映射／触碰成功路径，不能替代观察器正控。

**本轮捕获证据：** 原始 **11,992 行**逐行检查调用名及全行 mmap／map_fd 均 **0 命中**，不是 parser 将已有 mmap 分错桶。旧 parser L20–31 接受 mmap／map_fd，L155–161 按已登记 FD 生命周期做正控归属。本审没有执行 parser。PRE／POST 的 controls_seen 都只有 **8 类**：open／read／write／fsync／connect／accept／send／recv，两端 missing_controls 均只有 mmap（原 analysis L4–32）。

PRE 的 canary FD9：trace **4550 open → 4556 read（40.459506）→4557 close（40.459539）→4558 socket 复用 FD9**；POST 为 **7805 open →7811 read（43.764636）→7812 close（43.764653）→7813 socket**。根据 C 源同步顺序，mmap 位于对应 read 后、close 前，两段均在各自 PC phase 和 trace 首尾内部。PRE phase **39.646121–40.461904**，POST **43.595913–43.765940**。整段漏在 trace 外或仅靠错误 FD 归属解释缺 mmap，均没有现有依据。

canary basename 实际在 **4550／4553／7805／7808 共 4 行**可见。trace 存在 **34 个不可 UTF-8 解码字节、涉及 25 行**，部分路径截断；但调用名零行不是路径解析失败。native 先 read 同一文件，之后映射触碰可能命中缓存；因此不能要求一定另有物理 PgIn，也不能用 PgIn 当 mmap syscall 正控替身。A1 对旧摘要“canary 路径零命中”的纠正有原件支持。

**最小诚实结论成立：** “同版本公开实现支持，但本轮未捕获可见 mmap 输出；不能区分底层未发出与发出后未捕获／未配对／特定分支抑制。”这不是零 IO 或工具已验证可观测 mmap。现有目录及完整索引中没有可用于还原此链的原始 ktrace entry／exit／extended 事件、映射调用精确 marker 或调用栈。原文本全部能按旧格式解析、无显式丢失告警，也不足以证明内核到输出的链完整。未发现 A1 遗漏了现存、足以唯一辨别该根因的原始证据。

新通道／原始事件诊断、用户态映射前后 RAM marker、参数和跨钟校准是**未来待安排证据**，不是本审补测或新增验收口径。S L761–766 还会放宽物理磁盘事件的 PID 过滤，本审因此保留 issuing_thread 语义，不把单 PID argv 当作每条磁盘 IO 来源的独立保证。

## E. 结论及下一轮价值

| 门槛 | 本审判断 | 对应证据／未解边界 |
| --- | --- | --- |
| Q | **不可判成立** | 15 条 swap 机制明确，12 条资产链存在因果／微秒边界歧义；字体旧命中已解释，但 mmap 首尾正控仍缺。不能把几何命中视为产品 Q 主动 IO，也不能据静态纯内存链宣布零 IO |
| U | **不可判成立** | 原 U_DEVICES 有 `.import`／ctex 的 open／read（trace7722／7728、7735／7741），不在 28 条 Q 表内；原未归因 36 条不能靠“引擎活动”整体放行。U_OPERATIONS 另有 3 条未归因及内嵌 query swap |
| C | **不可判成立** | 首壳区间完整，字体 read 与 query 可分开；但原 257 条 C 未归因、必要／本地／有界的归因和工具覆盖尚未完成。字体并非自动美术白名单；也不能声称首次 open 全程零 IO |

原事件归属独立重数为 **OUTSIDE 11,470＋CONTROL_SETUP_OR_UNRESOLVED 178＋POSITIVE_CONTROL 20＋Q_EVENT 28＋UNRESOLVED_WINDOW_EVENT 296＝11,992**。其中 296＝C257＋U_DEVICES36＋U_OPERATIONS3；338 条 errors 则为 **257＋36＋3＋25 编码＋9 query 边界＋8 phase 边界**。诊断可以落在同一事件，不是 338 个已证产品错误。runtime 原 **185 个 results／185 checks、0 failures** 与 summary 一致，不替 IO 通过。

A1 L175–178、188 的“有条件值得下一轮；按原配置仅再跑一次不值得”有充分且有界的理由：完成时间方向已有可修正依据，缺 mmap 不能由这组 -f 类别缺失解释；先认证观测能力能避免整轮反复落入同一缺口。boot settle 有助区分渲染资源准备，却不能修复 mmap 正控，也不能隐藏原启动／冷查询成本。该建议是投入价值推断，**不意味着相同配置必然永远捕不到 mmap，也不预选新的工具、权限或结果**。保持未验同样是允许处置，由统筹决定后续；本审不发起下一轮。

保留状态已从原件核：r9 `final.json` 的 status／parser_status 均为 **NOT RUN**；READ 原复核 L5／91–105／115 的 IR-READ-01/P2 没有被本分析稿关闭。另读原 `run-20261019T205100Z-read/final-integrity.json`，仍为 **FAIL; STOP、pass=false**，SHA256 `02153fa658b867c46f6b664ba5efa63ff309c6d6ffcdd1e8aef571731f51fff5`；`run-20261019T205800Z-read-notify-r2/final-integrity.json` 仍为 **INCOMPLETE (IO not demonstrated)、pass=false**，SHA256 `8f1c35affee8a1b75f57389070e94b7aa99bba9b4378655279ee9b1008fd1d21`。原 4075/0 仅为分源功能结果，未扩大为整个 READ 通过。

## F. 标准、可复核性与交接边界

A1 L11 明确 F／I／H；L49–55、125–139、145–171 将原件、固定源码行为、时间相交、渲染候选和根因假设分开。除 R9-A2-01 外，未发现需新增 P1／P2 的事实分级或 Spec 偏离。A1 提供固定 commit、原件完整 SHA、源码行号、marker id 行号和 28 条表；本审已核表中关键行号和源文件身份，具备复核入口。

交付范围可从本次 6 文件提交、产品／测试零 diff、现存证据 SHA 对账确认；没有产品、测试、五 JSON、DTO 或保存格式改动。**“A1 会话历史上完全没有运行任何游戏或 sudo”属于作者的过程声明，本审没有其完整工具调用审计，不能由 docs-only 提交独立证明这个否定命题。** 现有材料未见与只读任务边界冲突的新运行证据。与此区分，本审自身全程未启动游戏／引擎／sudo／fs_usage，未操作用户密码、默认档或 GUI，未请求运行追踪权限；网络只用于 Apple 固定源码和 tag 元数据只读下载。

未解项继续保留：

- mmap 底层事件是否发出、entry／exit／extended 是否到达或配对、实际 MAP_ANON 分支参数与出厂实现差异；r9 时点 fs_usage 二进制未独立归档。
- ktrace walltime 与 Godot wallclock 的跨钟校准，逐 query 原生 TID／调用栈，12 条资产候选与无 await 查询循环之间的唯一因果来源。
- swap 的上层内存触发者；C 其余资源／字体的必要性及有界性；U_DEVICES 的资源加载来源、重复性及成本；完整类覆盖。
- 旧未跟踪 archive-index 的历史不变性无法仅用 Git 证明；当前尺寸、SHA、成员和新完整索引与盘一致已核，见 A。
- 本稿 P3 补记未由执行者新会话交付／复核，统筹终验尚未进行。

**交接：** 请统筹仅为 R9-A2-01 安排新会话定点补记，或在后续审定稿中明确此 P3 保留；不由本会话返修 A1，不要求因这处措辞重跑。本审产物自身未独立验收，不能自我宣布审查链终验完成。其余运行缺口仍按既有 IR-READ-01/P2 与 Q/U/C 合同开放，分析稿的主要结论不能代替运行验收。

本轮唯一新增交付为 `R/research/2026-10-20-FT08-read-r9-analysis-review.md`；无 commit／PR／push／merge／发布。未修改产品／测试／被复核报告／交接／原索引／旧证据／旧 FAIL，未运行执行者 parser，未开展 V021／D3b／D4 或其他任务。完成本文件后停止，不承接下一任务。本次为完成通知，无需用户回复。
