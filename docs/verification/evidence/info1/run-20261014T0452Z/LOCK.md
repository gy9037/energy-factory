# P5 信息层批次包（用户试玩反馈 P1）锁定（run-20261014T0452Z）

锁定时间：
- 导出 2026-10-14 04:52:49–04:56:25Z；
- 整组运行 2026-10-14 13:01:03–13:01:37 CST（05:01:03–05:01:37Z）。

依据：
- 统筹【实施批次（用户试玩反馈·P1 信息层）】派工；
- 统筹【补充（用户战略转向）】：本批次做完并出新包，之后 demo 冻结，不再追加改动；U-10 单体升级、U-01、U-02、U-05 转正式版；
- `research/2026-10-14-user-playtest-feedback-triage.md` §3 的 PM 口径（U-10、U-04、U-09、U-07、U-08、U-03）。

本目录是新的 run-id。以下都没有动：
- evidence/e1、pfix、r2、r2b、r2pkg、r2v2 下的任何文件；
- 7d7278b、9b67fd8、f54e9fd 三个包的 zip，以及 p5-fixed-7d7278b、p5-fixed-9b67fd8 解包目录（见 build/old-packages-check.txt）。

**本轮只做了无头运行。** 用户可能正在本机试玩，所以没有开任何窗口。有窗口的检查全部顺延，见下文「未覆盖」。

## 源码改动
- 候选源：feature/p5-visual-demo @ `aa8445074f7ba20f0dd9c42b14b3de0371353c80`，提交于 2026-10-14 04:52:03Z，已推送。
  - 父提交为 d116856（r2v2 证据提交），其源码同 7d7278b。
  - 导出时 origin 也是 aa84450，tracked 差异为 0（pre-export-state.txt）。
- 源码边界（build/source-boundary.txt）：`src/p5_main.gd`（+125/−17）、`src/p5_view.gd`（+116/−0），新增 `tests/p5_info_runner.gd`（430 行），并更新 `docs/verification/P5.md`。
  - 以下 0 改动：p1–p4 model、p3_store、p3_session、p4_session、save_store、simulation、p3_main、p4_main、p5_field_map、p5_theme、assets、project.godot、export_presets.cfg。
  - 经营规则、模型、session、store、存档格式都没有改。

### 各项改法（详见 P5.md「信息层批次」）
- **U-03 资源分组**：顶栏分为「金币 值」「研究点 值」两组，名称紧贴数值（间距 4），两组间距 24，数值左对齐，宽度按上限金额定，「第 N 轮」右对齐。
- **U-04 额定值**：设备详情和建造预览显示「额定（每台）」，数值由 `p1_model.quantity` 按本场地等级算出，不在界面写死。
  - 建造预览放在设备页顶部。从运营页选建造类型会切到设备页并滚回顶部；建造中切回运营页时，预览隐藏，研究按钮保持可见。
- **U-07 散热措辞**：机组详情列出每个相邻散热单元的方向，以及「独享 X/秒」或「N 台共享 X/秒」，共享时注明按热量比例分配；散热单元详情列出它服务的机组。
- **U-09 储能柜**：本柜额定（容量、充放速率）、本场地合计（已存 / 总容量、上一秒充或放、余电浪费及原因），以及 PM 短文（`View.BATTERY_ROLE`）。
- **U-08 前置条件**：运营页列出每个未完成项目还缺什么（未研究 / 未完成的条件、研究点 x/y、「下一步」）；存档锁定或已破产时这条排最前；全部满足、全部研究完各有一句。
- **U-10 升级范围（同类升级，按 PM 口径）**：按钮文字三种；详情始终显示范围（本场地全部同类，含以后新建；另一场地不变；不恢复耐久）；不可升级时逐项给原因（保存锁定、已破产、场地 B 未启用、已是等级 1、缺科技、金币不足及差额）。不加确认框。
  - 单体升级不在本批（统筹补充：转正式版）。
- **侧栏宽 360 → 400**，并去掉「选中设备」标题。

## 构建（build/）
- 导出源：
  - `git archive aa84450` 得到 `/tmp/info1-run-20261014T0452Z/src-aa84450.tar`，sha256 5152853867d79cf7a3a36165ef93f1d160cff4a570b4912545b67b686626aed4，3967 个文件；
  - 解到 `/tmp/info1-run-20261014T0452Z/src-aa84450`，再加 `.tools` 符号链接；不在仓库工作树里导出。
- 命令：build/export.sh，复制自 r2v2，只改 run-id、源 hash 和路径。完整 argv 见 build/export-argv.txt。
  - 要点：`cwd=/tmp`，`HOME=/tmp/info1-run-20261014T0452Z/home-export`，`Godot --headless --path <archive 副本> --export-debug macOS <zip> --log-file …`。
  - 退出码 0。
- 日志：build/export-engine.log、build/export-stdout.log，两者 error/warning 行均为 0。
- 引擎：Godot 4.7.2.stable.official.ed1daf0bf，编辑器 sha256 c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf。
- 模板：macos.zip，sha256 88df5e2e6fee99088699be66e6d42e4da4fb0c5619d054297d755a49558a4792，与 r2v2 相同（build/engine-template.txt）。
- 预设：“macOS”，debug，ad-hoc 签名，未公证。
- 隔离 HOME 下编辑器写入的文件：build/isolated-home-after.txt，14 项，其中 app 目录只有空的 `EnergyFactoryP4/objectdb_snapshots/`。
- 真实默认目录导出前后的元数据逐行相同：build/default-userdir-meta-before/after.txt，各 39 行。
- 导出后：build/post_export.sh（与 7d7278b 包对照）；build/cache_diff.sh（.godot 缓存差异，r2v2 起就是单独脚本）。

## 包
- zip：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos/EnergyFactoryP5-aa84450.zip`
  - 65594939 字节；
  - sha256 5147b7cad1bb9df28237df145f5eb5327db8038c8b7fa62d99a988a87ce40360（build/package-zip.sha256）。
  - 先导出到 /tmp，同名文件不存在才复制过来；复制后与 /tmp 中的 zip 逐字节比对一致。
- 解包（ditto -x -k）：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos/p5-fixed-aa84450/`。
- 成员 manifest：build/package-manifest.txt，8 个文件。关键成员：
  - 可执行文件 `Energy Factory P4.app/Contents/MacOS/Energy Factory P4`：187121136 字节，sha256 6395904d76a4797cabc6b3ea33c2f066ace6376f4ee507c2061be4972d48d073；
  - pck `Contents/Resources/Energy Factory P4.pck`：407136 字节，sha256 42bd8bed723a851995dabe00b7274a9430c4992f42af01978b64d1390a87138b。
- 签名：
  - build/codesign.txt：Signature=adhoc，flags adhoc,runtime，Identifier org.energylab.energyfactoryp0；
  - build/codesign-verify.txt：valid on disk，satisfies its Designated Requirement。
- 应用名、窗口标题、bundle id 都不变，仍为 “Energy Factory P4” / org.energylab.energyfactoryp0。

### 与 7d7278b 包的差异
- pck 目录：build/pck-directory.txt，format 4，flags 2，147 项。
- 成员名单与 7d7278b 的 pck 逐项相同。137 项内容相同（比较存储的 md5 和大小），10 项不同（build/pck-compare-7d7278b.txt）：
  1. 6 个导出的 .scn：导出不确定性，r2pkg 已记录同源两次导出之间也是这 6 项不同。
  2. `.godot/global_script_class_cache.cfg` 和 `.godot/uid_cache.bin`：条目相同，顺序不同。类 / 路径对排序后相同，66 个 uid 集合相同（build/pck-cache-diff.txt，提取时已核存储的 md5）。
  3. `src/p5_main.gdc`、`src/p5_view.gdc`：本轮的实际改动。
- 所以 pck 中实际改了内容的只有 p5_main 和 p5_view，与源码边界一致。tests/p5_info_runner.gd 不在 pck 内。
- 可执行文件：两边各去掉 ad-hoc 签名后逐字节相同（184729072 字节，sha256 d064a10c…），见 build/executable-unsigned-compare.txt。
- 导出日志 savepack 行列出的 pck 成员：build/pck-members-from-export-log.txt，147 项，其中没有 docs/、tests/、.tools/、.standards/ 的内容。

## 字符串表
- 用锁定的生成器（`evidence/e1/run-20261012T1543Z/drivers/e1_05_static_strings.py`）对导出用的 archive 副本重新生成：drivers/static_strings_aa84450.json，631 条，其中英文 32 条（7d7278b 为 549 条、英文 32 条）。
- 与 7d7278b 的表对照：
  - STRINGS-compare-7d7278b.txt：r2v2 的 strings_compare.py，按位置比，条数不同时不易读；
  - STRINGS-delta-7d7278b.txt：本轮 drivers/strings_delta.py，按多重集合比（忽略行号）：p5_main.gd 去掉 9 条（「选中设备」、旧升级按钮文字、移到 p5_view.gd 的散热措辞等），新增 91 条，全部在 p5_main.gd / p5_view.gd，**新增英文 0 条**。

## 启动器与运行组
- `drivers/info1.sh` 复制自 r2v2 的 `drivers/r2v2.sh`，只改了以下几处，其余逐行相同：
  - 文件头注释和用法里的名字；
  - RUN、证据根 EV、包路径 APP；
  - PCK_SHA、BIN_SHA 两个锁定值（引擎锁定值不变）；
  - /tmp 运行目录根。
- 看门狗（MAXS 默认 900 秒）不变，本轮 6 次运行都没有触发。
- `drivers/run_all.sh` 共 6 次运行，全部 headless（t2：包的 pck + 同版本编辑器引擎 + 外部脚本）。
- 工程 runner 用工作树的 tests/*.gd：与 aa84450 的 tracked 差异 0；每次运行的脚本 sha256 记录在各自的 inputs.sha256。
- 本轮新写的两个驱动：
  - `drivers/info_ops_alert.gd`（INFO-OPS-ALERT）：早期运营页（前置 5 条）在 0 / 1 / 2 / 3 条告警下，侧栏需要 / 可用高度、研究按钮是否在可视区内、前置列表可见多少。超温、寿命耗尽、热损坏由真实建造的 g1 加直接写字段的夹具产生（脚本内已标注）。
    - 计失败的：无告警时运营页放得下；每种告警下两个研究按钮都完整在侧栏可视区内，告警卡在窗口内。
    - 只记录不计失败的：有告警时运营页要滚动（P5.md 已知限制）。
  - `drivers/info_glyphs.gd`（INFO-GLYPHS）：E1-05 中不需要窗口的那部分。用 P5 Label 主题字体在 14 / 12 px 下排版字符串表全部 631 条，查缺字形（`analyze()` 与 e1_05_v2.gd 相同）；F3 存档消息中文映射一段原样照搬；另查 p5_main / p5_view 中有无英文条目。
  - 两个驱动在跑包之前，都先在源码副本上试跑过一次（RUN-LOG.txt 尾注），结果与 pck 运行相同。

## 运行结果（RUN-TABLE.txt、RUN-LOG.txt）
| 运行 | 结果 |
|---|---|
| INFO p5_info_runner（本批 runner，headless） | exit 0，35/0；PASS/FAIL 行与提交前源码运行（/tmp/uib/src3-info.log）逐字节相同，含明细数值 |
| INFO-OPS-ALERT t2_ops_alert_run1 | exit 0，5/0；见下表 |
| INFO-GLYPHS t2_glyphs_run1 | exit 0，4/0：631 条无缺字形（14 / 12 px）；p5_main / p5_view 英文条目 0；F3 映射 36/36 |
| E1-10 p5_ui_runner | exit 0，38/0；检查名与 r2v2 相同 |
| E1-10 p5_d1_runner | exit 0，44/0；检查名与 r2v2 相同 |
| E1-10 p5_theme_runner | exit 1，30/1；唯一失败为 `override_not_persisted`，即 D5，原因同前（pck 内只有 .gdc），与 r2v2 相同；源码运行为 31/0 |

INFO-OPS-ALERT 实测（1280×720，无头，场地 A 运营页，全新档）：

| 状态 | 侧栏需要 / 可用 | 研究按钮在可视区 | 前置列表可见 |
|---|---|---|---|
| 无告警 | 486 / 520 | 是 | 144 / 144 px |
| 1 条（超温） | 507 / 450 | 是 | 124 / 165 px |
| 2 条（超温、寿命耗尽） | 507 / 429 | 是 | 103 / 165 px |
| 3 条（再加热损坏；卡片显示「另有 1 项」） | 507 / 387 | 是 | 61 / 165 px |

- 数值来自 `INFO-OPS-ALERT/t2_ops_alert_run1/out/info-ops-alert-report.json`。
- 有告警时前置列表由 144 变 165 px：文字不变，是侧栏出现竖向滚动条后标签宽由 368 变 360，多折了一行。这一点只在源码副本上用临时探针看过（/tmp/uib/runs/prereq-text2），不作证据。
- 6 个 run.json 都是：`default_user_dir_unchanged: true`；隔离 HOME 内产生的文件 0；`files_beside_save_not_copied` 0。

## 未覆盖（顺延）
- **有窗口的检查全部未做**（用户可能在试玩）：
  - E1-00（模板二进制启动）、E1-01 p5_layout_runner；
  - E1-02、E1-05 完整驱动（运行时采集 + 截图）、E1-06（对比度）、E1-08、E1-CMP 三个、R2V2-A6A7、R2B-A6A7；
  - 400 宽侧栏下的有窗口测量和截图，以及 125 / 150% 截图。P5.md 中 501 / 520 等数值仍是 360 宽时的有窗口实测。
  - 这些驱动在 r2v2 均为 0 失败。本批改动只在侧栏和顶栏显示，但侧栏变宽 40 px、地图区相应变窄，有窗口的布局和紧凑检查要重跑才能确认。
- 125 / 150% 只有 p5_info_runner 内的无头测量（升级按钮、额定、散热、范围几行换行后完整、在侧栏内）。
- 所有交互都是 T2 合成调用，没有真实鼠标 / 键盘输入；M 项归用户。
- **已知限制（已写入 P5.md）**：
  - 早期有告警时运营页要在侧栏内滚动（上表）。研究按钮始终可见；每条前置也写在对应禁用按钮的 tooltip 里（p5_info_runner 的 U-08 各阶段检查「列出 = 规则拒绝 = 按钮禁用且 tooltip 相同」）。
  - 设备页选中等级 1 储能柜并同时预览建造储能柜时需要 537 / 520，设备页滚动；预览在顶部，未滚动时完整可见（`u04_preview_in_view_with_longest_selection`）。
- demo 冻结后不再追加改动；U-10 单体升级、U-01、U-02、U-05 按统筹补充转正式版，本批没有做。

## 默认 user 目录
- `~/Library/Application Support/EnergyFactoryP4` 只用 stat/find 取元数据（名称、大小、mtime），没有读取内容。
- 导出前后、6 次运行的每次前后，元数据都逐行相同（39 行，含目录自身和子目录）。
- 这只说明元数据相同，不是内容证明。
- E0 的措辞仍以 `evidence/pfix/ADDENDUM-E0-2026-10-14.md` 为准。

## 平台
- macOS 15.7.4（24G517），MacBookPro18,2，Apple M1 Max。
- 本轮全部 headless，没有用到显示器和渲染器。
