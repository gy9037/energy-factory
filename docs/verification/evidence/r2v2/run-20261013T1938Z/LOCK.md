# P5 v2 包（PM 验收 §4 两处定点返修）锁定（run-20261013T1938Z）

锁定时间：
- 导出 2026-10-13 19:52:32–19:56:27Z；
- 整组运行 2026-10-14 03:59:48–04:04:33 CST（19:59:48–20:04:33Z）。

依据：
- 统筹【两处最小返修＋v2 包】派工，及其重述【统一包两处定点返修（PM验收§4）】；
- `research/2026-10-14-P5-package-pm-check.md` §4：
  - 返修1（中）：结算进度不随真实处理刷新；
  - 返修2（低）：结果卡出现帧残留结算中 / revision 普通提示。

本目录是新的 run-id。以下都没有动：
- evidence/e1、pfix、r2、r2b、r2pkg 下的任何文件；
- f54e9fd、9b67fd8 两个包的 zip 和解包目录（见 build/old-packages-check.txt）。

## 源码改动
- 候选源：feature/p5-visual-demo @ `7d7278b148ee584c75526183936f1e6daa8fb58c`，提交于 2026-10-13 19:49:47Z。
  - 父提交为 d5adf99，即 r2pkg 证据提交；其源码同 9b67fd8。
  - 导出时 origin 也是 7d7278b，tracked 差异为 0（pre-export-state.txt）。
- 只改了 `src/p5_main.gd`（+14/−5）。完整 diff 见 build/source-boundary.txt。

### 返修1（`refresh()`）
- 原因：原来忙碌卡文本和 bar 的赋值写在签名早返回之后。结算中世界不动，签名不变，refresh 在赋值前就返回了，所以文本和 bar 一直停在首次赋的 0。
- 改法：把这段赋值挪到 `_sync_result()` 之后、签名比较之前。
  - 每次 refresh 都按当前 `session.settlement.processed/steps` 写文本和 bar；p3_main._process 每泵一次后会调用 refresh。
  - 文本格式不变。

### 返修2（`_process`）
- 原因：
  - p3_main._process 每泵一次后会写普通提示“正在结算离线，操作暂不可用；”+session.message，最后一泵也写。
  - 原 P5 只在 settlement 非空时清空这条提示。最后一泵后 settlement 已空，清空不再发生，结果卡出现时提示还留着。
- 改法：
  - P5 在调用 super 前记下这一帧开始时是否在结算。
  - 如果在结算，而这一泵后结算已结束：立即调用 `_sync_footer()`。这是 refresh 用的同一个函数，保存失败及其技术详情优先。
  - 如果仍在结算：照旧清空提示。

### 没改的部分
- pump 步数、上限、时钟、存档次数和时机、结算结果都没改。
- 以下文件 0 改动：p1–p4 model、p3_store、p3_session、p4_session、save_store、simulation、p3_main、p4_main、p5_view、p5_field_map、p5_theme、assets、tests、project.godot、export_presets.cfg（build/source-boundary.txt）。

### revision 的去向
- 可见处只剩页脚和状态条的 tooltip“保存版本 N”（A7，未改）。
- p3 的 `session.message` 仍是“已保存 revision N”。按约束不改 p3，P5 普通状态下也不显示它。
- 驱动把它记在 stdout 的 footer 记录里（`message` 字段）。

## 构建（build/）
- 导出源：
  - `git archive 7d7278b` 得到 `/tmp/r2v2-run-20261013T1938Z/src-7d7278b.tar`，sha256 2360801cc42ca5d1243c1d926670c263dc1e37492023e05ca528b7afcb91f65b，3409 个文件；
  - 解到 `/tmp/r2v2-run-20261013T1938Z/src-7d7278b`，再加 `.tools` 符号链接；
  - 不在仓库工作树里导出。
- 命令：build/export.sh，方法与 r2pkg 相同。
  - 完整 argv 见 build/export-argv.txt。
  - 要点：`cwd=/tmp`，`HOME=/tmp/r2v2-run-20261013T1938Z/home-export`，`Godot --headless --path <archive 副本> --export-debug macOS <zip> --log-file …`。
  - 退出码 0。
- 日志：build/export-engine.log、build/export-stdout.log，两者 error/warning 行均为 0。
- 引擎：Godot 4.7.2.stable.official.ed1daf0bf，编辑器 sha256 c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf。
- 模板：macos.zip，sha256 88df5e2e6fee99088699be66e6d42e4da4fb0c5619d054297d755a49558a4792。与 pfix、r2pkg 相同（build/engine-template.txt）。
- 预设：“macOS”，debug，ad-hoc 签名，未公证。
- 隔离 HOME 下编辑器写入的文件：build/isolated-home-after.txt，14 项。种类与 r2pkg 相同：编辑器设置、文档缓存、空的 `EnergyFactoryP4/objectdb_snapshots/`。
- 真实默认目录导出前后的元数据逐行相同：build/default-userdir-meta-before/after.txt，各 39 行。
- 导出后的步骤：build/post_export.sh 和 build/cache_diff.sh。
  - post_export.sh 第一版里有一段 .godot 缓存比较，把 “res://…” 名传给了 pck_extract.py，因 KeyError 没有产出。
  - 该段已移到 cache_diff.sh 重跑，经过见 RUN-LOG.txt 尾部注记。

## 包
- zip：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos/EnergyFactoryP5-7d7278b.zip`
  - 65586435 字节；
  - sha256 8c29ab44e8ed522e3b3fca4ba836f21810d3492adb56ac2742e33057854cf732（build/package-zip.sha256）。
  - 先导出到 /tmp，同名文件不存在才复制过来；复制后与 /tmp 中的 zip 逐字节比对一致。
- 解包（ditto -x -k）：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos/p5-fixed-7d7278b/`。
- 成员 manifest：build/package-manifest.txt，8 个文件。关键成员：
  - 可执行文件 `Energy Factory P4.app/Contents/MacOS/Energy Factory P4`：187121136 字节，sha256 d5edca04e5bd4cc07c0e2f3c65851805602b936d2d426be35f665fbc8002d4dd；
  - pck `Contents/Resources/Energy Factory P4.pck`：398912 字节，sha256 82f620a548f024f2ccb7dd848d1cc155159b6b4806bbd20a751dfe16d89d0a5b。
- 签名：
  - build/codesign.txt：Signature=adhoc，flags adhoc,runtime，Identifier org.energylab.energyfactoryp0；
  - build/codesign-verify.txt：valid on disk，satisfies its Designated Requirement。
- 应用名、窗口标题、bundle id 都不变，仍为 “Energy Factory P4” / org.energylab.energyfactoryp0。

### 与 9b67fd8 包的差异
- pck 目录：build/pck-directory.txt，format 4，flags 2，147 项。
- 成员名单与 9b67fd8 的 pck 逐项相同。138 项内容相同（比较存储的 md5 和大小），9 项不同（build/pck-compare-9b67fd8.txt）：
  1. 6 个导出的 .scn：导出不确定性。r2pkg 已记录同源两次导出之间也是这 6 项不同。
  2. `.godot/global_script_class_cache.cfg` 和 `.godot/uid_cache.bin`：条目相同，顺序不同。
     - 类 / 路径对排序后相同；66 个 uid 集合相同。
     - 见 build/pck-cache-diff.txt；提取时已核存储的 md5。
  3. `src/p5_main.gdc`：本轮的实际改动。
- 所以 pck 中实际改了内容的只有 p5_main，与源码边界一致。
- 可执行文件：两边各去掉 ad-hoc 签名后逐字节相同（184729072 字节，sha256 d064a10c…），见 build/executable-unsigned-compare.txt。
- 导出日志 savepack 行列出的 pck 成员：build/pck-members-from-export-log.txt，147 项。其中没有 docs/、tests/、.tools/、.standards/ 的内容。

## 启动器与运行组
- `drivers/r2v2.sh` 复制自 r2pkg 的 `drivers/r2pkg.sh`，只改了以下几处，其余逐行相同：
  - 文件头注释和用法里的名字；
  - RUN、证据根 EV、包路径 APP；
  - PCK_SHA、BIN_SHA 两个锁定值（引擎锁定值不变）；
  - /tmp 运行目录根。
- 看门狗（MAXS 默认 900 秒）不变，本轮 14 次运行都没有触发。
- `drivers/run_all.sh` 共 14 次运行：
  - 新的 R2V2-A6A7；
  - 加上 r2pkg 的同组运行，顺序相同，但去掉 3 个 `*_v2_locked` 对照。它们失败的原因已在 r2pkg 说明，本轮没有变化。
- 锁定的 E1 驱动从 `evidence/e1/run-20261012T1543Z/drivers/` 原地运行。
- E1-06、E1-08、E1-CMP 以 r2b 副本为准：`evidence/r2b/run-20261013T1535Z/drivers/`，与 r2pkg 相同。
- E1-05 字符串表用锁定的生成器对 7d7278b 重新生成：drivers/static_strings_7d7278b.json，549 条，其中英文 32 条。
  - 与 9b67fd8 的表相比，(文本, 文件, 是否英文) 的多重集合相同，只有 src/p5_main.gd 的行号移动（STRINGS-compare-9b67fd8.txt）。
- 工程 runner 用工作树的 tests/p5_*_runner.gd：9b67fd8..7d7278b 之间 tests/ 没有变化，tracked 差异 0。
- 每次运行的脚本 sha256 记录在各自的 inputs.sha256。

## 新驱动 drivers/r2v2_a6a7.gd（返修1/2的检查以此为准）
它复制自 r2b 的 `r2b_a6a7.gd`。原驱动未改，本轮照跑一次，脚本 sha256 11702879…。保留原有 341 个检查名，另加 238 个，共 579 个。

### 返修1：忙碌卡跟随 job
- 每次结算记一条样本序列 trace，每个样本读 `session.settlement` 和忙碌卡的显示：
  - 第 0 个样本：resume 之后、第一泵之前；
  - 矩阵用例：此后每泵一个。驱动调用 `pump_settlement()` 再 `refresh()`，与 p3_main._process 每帧所做的一对相同。
  - live 用例和 launch_9h：此后每帧一个，由产品自己的 `_process` 泵。
- 检查项：
  - `*_busy_starts_at_0`（46）。
  - `*_busy_text_bar_follow_job_monotonic_le_total`（46），每个结算中的样本都要满足：
    - 文本 = 按当前 job 的 processed/steps 格式化的文本；
    - bar 值 = processed，bar 最大值 = max(1, steps)；
    - steps 不变，processed ≤ steps 且从不减少；
    - 忙碌卡可见、标题正确、结果卡未开。
    - 某个样本前若没有泵过，会重复上一个值，这时计入 repeats，不算失败。三档 live_1h 各有 1 次 repeats，均在第 1 帧；其余 trace 都是 0。
  - `*_busy_several_nonzero_batches`（16）：只对 steps ≥ 3600 的 trace，要求非 0 批次 ≥ 2，且最后一个结算中样本满足 0 < processed < steps。
  - `*_card_only_after_commit`（40）：结算后第一个无 job 的样本处，revision 已前进，结果卡才开。
  - `*_settled_commit_failed_no_card`（6）：提交失败时停机，不开卡。
- 短 job（26/59/60/233/70/10/1/0 秒）1–5 泵就完成，只做跟随和单调检查，不做“多批”检查。
- 实测：
  - live_1h（100%）：0 → 50 个非 0 批次 → 3538/3600 → 下一帧结果卡开，revision 39→40。
  - launch_9h：0 → 421 个非 0 批次 → 28752/28800 → 结果卡，revision 2→3。
  - cap12：约 600 批（593–602）。

### 返修2：普通提示与结果阶段同步
在三档 live 用例和 launch_9h 中，记录每帧的页脚状态：notice 和 tooltip、页脚标签和 tooltip、状态条、保存按钮、message、revision、anchor、halted。
- L1 live 1 h：结算 → 结果卡 → 鼠标点击关闭。
- L2 live 1 h + 注入写入失败：不开卡，显示保存失败。
- L3 在 L2 之后真实点击“重试保存”：重试自身的结算 → 结果卡 → 空格关闭。
- launch_9h：真实 p5.tscn `_ready`，存档 9 小时前。
- 检查项：
  - `*_notice_empty_while_settling`（10）。
  - `*_no_stale_notice_when_card_appears`（7）：结果首帧和下一帧，都要求：
    - 可见 notice 为空，不含“正在结算 / 暂不可用 / revision”；
    - 页脚为“已保存 · <anchor 的本地时分秒>”，tooltip 为“保存版本 N”；
    - revision 已前进；
    - 状态条可见时与页脚一致。
  - `*_save_failure_kept_no_stale_notice`（3）：首帧和下一帧都要求：
    - 页脚“尚未保存 · 经营已暂停”，tooltip 以“原因：”开头并含技术详情；
    - notice 的 tooltip 以“技术详情”开头；
    - 按钮“重试保存”，不开卡。
  - `*_after_close_no_stale_notice`（6）。
  - `*_revision_on_disk`：盘上存档的 revision 与界面一致。
  - live 结果卡的卡片检查，与矩阵相同：数据行取自 report、焦点、吞点击、在窗口内不截断。
- 截图：每档每个 live 用例都有 busy_p0 / last_busy / first_done / next / 卡片 / after_close，launch_9h 同样。
  - 三档的 `live_retry_last_busy` 没有图（E1SHOT err=-1）。这是结构所致：重试 job 的 steps 为 0，开启 process 后的第一帧就完成了，没有“结算中的一帧”可存。它的忙碌状态只有第 0 个样本。
- 文件头注释 “2 h” 改正为 “9 h”（r2b 观察第 3 点）。

### 同一旧驱动在新旧包上的对照
PM §4 引用的字段，本轮用未改的 r2b 驱动在 7d7278b 上重跑，取同一 JSON 的同一字段。

| 字段（`R2B-A6A7/t2_a6a7_run1/out/r2b_a6a7_result.json`） | r2pkg（9b67fd8） | 本轮（7d7278b） |
|---|---|---|
| `busy.s100/s125/s150_cap8`，第 3 泵时的 text / bar_value / processed | “已处理0 / 28800秒”/ 0 / 221、216、218 | “已处理214 / 28800秒”/ 214 / 214；213 / 213 / 213；223 / 223 / 223 |
| `cards.launch_9h.running.at_open.notice` | “正在结算离线，操作暂不可用；已保存 revision 3” | 空 |

r2b 驱动本身不断言这两个值，所以它在两个包上都是 341/0。

## 运行结果（RUN-TABLE.txt、RUN-LOG.txt）
| 运行 | 结果 |
|---|---|
| R2V2-A6A7 t2_a6a7_v2_run1（新驱动，100/125/150%） | exit 0，P579/F0；out/ 107 项，其中 png 102 张 |
| E1-00 launch-new-1280（bin，1280×720，20 秒） | exit 0；P5_READY → P3_EXIT ticks=20 revision=3；out/viewport.png 页脚“已保存 · 04:01:18” |
| E1-01 p5_layout_runner（windowed） | exit 0，failures=0；输出与 r2pkg 逐行相同，只有 anchor_ms、时间戳、输入法系统消息不同 |
| E1-02 t2_dynamic_run1（锁定） | exit 0，P33/F0 |
| E1-05 t2_font_strings_run1（锁定；新字符串表） | exit 0，P14/F0 |
| E1-06 t2_contrast_r2b | exit 0，P53/F0 |
| E1-08 t2_save_import_v3（存档失败、导入拒绝守护） | exit 0，P82/F0 |
| E1-CMP t2_compact_r2b（紧凑守护） | exit 0，P176/F0 |
| E1-CMP t2_compact_diag_run1（锁定） | exit 0，P73/F0 |
| E1-CMP t2_longpath_run1（锁定） | exit 0，P64/F0 |
| R2B-A6A7 t2_a6a7_run1（r2b 原驱动） | exit 0，P341/F0 |
| E1-10 p5_ui_runner（headless） | exit 0，38/0 |
| E1-10 p5_d1_runner（headless） | exit 0，44/0 |
| E1-10 p5_theme_runner（headless） | exit 1，30/1；唯一失败为 `override_not_persisted`，即 D5，原因同前（pck 内只有 .gdc） |

与 r2pkg 的比对：脚本 drivers/compare_9b67fd8.py，输出 COMPARE-9b67fd8.txt。
- 检查名集合：两边都有的 12 个驱动 / runner 逐项相同，theme 的 D5 也相同。
  - R2V2-A6A7 对比 r2pkg 的 R2B-A6A7：仅 r2pkg 有的 0 个，仅 r2v2 有的 238 个，FAIL 为 0。
- 结果值不变（返修只涉及显示）：所有 A6/A7 用例中，卡片由 report 算出的行（处理秒数与上限、金币变化、研究变化、风险行），以及 R-01 233 秒用例，共 28 项。
  - 在 r2pkg R2B、本轮 R2B、本轮 R2V2 三处，状态和明细文本逐字相同：28/28。
  - 即结果时长和净变化不变。R2V2 多出的 6 项是 live 卡的同类检查，均为 PASS。
- 14 个 run.json 都是：
  - `default_user_dir_unchanged: true`；
  - 隔离 HOME 内产生的文件 0；
  - `files_beside_save_not_copied` 只有驱动自己的导出 / 导入 / 坏文件样例。

## 开发期运行（不作证据）
导出前，在 /tmp/r2v2/dev-proj 上用编辑器跑过一轮。dev-proj 是当时 HEAD d5adf99 的 archive，加上未提交的 p5_main.gd，其 sha256 870928ff… 与 7d7278b 相同。
- 驱动第一版 dev-r2v2-1：576/3。
  - 3 项都是驱动自己的“严格递增”检查：live_1h 第 1 帧前未泵，重复了 0；文本和 bar 与 job 一致。
  - 已改为“单调不减 + 计 repeats”。
- dev-r2v2-2：579/0。
- E1-08 v3、CMP r2b、E1-06 r2b、E1-02、r2b 原驱动、d1、ui、theme 均无失败。
- 明细见 RUN-LOG.txt 尾部注记；/tmp 下的这些目录不入库。

## 未覆盖
- 所有交互都是 T2 合成输入，或模板二进制无输入。没有做真实鼠标 / 键盘输入；M-01～M-05 归用户。
- “加载拒绝”在结算→结果卡的切换中没有单独用例：启动加载被拒时，`p3_session.open` 在开始结算前就返回（src/p3_session.gd:24）。它的显示优先级由 E1-08 v3（导入拒绝）和 E1-05（坏文件）守护，两者检查名与 r2pkg 相同，全部 PASS。
- 旧提示在可见帧上停留多久（PM 返修2 所说的“可见持续时长”）：本轮在结果首帧和下一帧已断言 notice 为空，没有再量化旧版本的停留时长。
- 忙碌卡和结果卡的观感，以及 150% 下的文字宽度：只有驱动测量和截图，需人看。
- O2 / O3 / C1、Windows 包、B7 / P2 改法、A-02 多格 / 尺寸、美术资源：按边界都没有动。
- 第二轮复测（使用 9b67fd8 包）不在本派单内。本轮没有碰 builds/macos/p5-fixed-9b67fd8 和旧 zip，只做了只读校验。

## 默认 user 目录
- `~/Library/Application Support/EnergyFactoryP4` 只用 stat/find 取元数据（名称、大小、mtime），没有读取内容。
- 导出前后、14 次运行的每次前后，元数据都逐行相同（39 行，含目录自身和子目录）。
  - 28 个运行记录都与导出前的记录 build/default-userdir-meta-before.txt 逐字节相同。
  - 这只说明元数据相同，不是内容证明。
- E0 的措辞仍以 `evidence/pfix/ADDENDUM-E0-2026-10-14.md` 为准。

## 平台
- macOS 15.7.4（24G517），MacBookPro18,2，Apple M1 Max；显示器 1720×1440（1x）。
- 渲染：OpenGL 4.1 Metal，Compatibility。
- 与 pfix、r2b、r2pkg 相同。
