# P5 第二轮统一包（A1–A7）锁定（run-20261013T1835Z）

锁定时间：导出 2026-10-13 18:37:45–18:40:41Z；整组运行 2026-10-14 02:47:45–02:51:56 CST（18:47:45–18:51:56Z）。

依据：
- 统筹 2026-10-14【统一新包】派工；
- `research/2026-10-13-iteration-fix-list.md` 顶部“统一新源＋新包＋新run”“同步规格与验收”两段；
- 同文件 2026-10-14 追加段“两路f54e9fd复测合入裁定”：R-01（233 秒离线以寿命耗尽结束）并入 A6 补例；O2/O3 下轮验证，本轮不改代码；不改变本包范围。

本目录是新的 run-id。没有修改 evidence/e1、evidence/pfix、evidence/r2、evidence/r2b 下的任何文件，也没有覆盖任何旧包。

## 候选源
- 分支 feature/p5-visual-demo @ 9b67fd841f072318f7866afb959be032028fd194。导出时 origin 也是 9b67fd8（pre-export-state.txt）。
- 工作树：tracked 差异 0。untracked 项与前几轮相同：`.tools` 符号链接，两个与本任务无关的旧 `.uid`，以及本目录。
- 与上一个锁定包 f54e9fd（pfix）的源码边界见 build/source-boundary.txt：
  - 其间的提交：914c765、71b6749、6f301a7、64b8219、9b67fd8。
  - docs/ 以外只改了 3 个文件，+421/−26：`src/p5_main.gd`、`src/p5_view.gd`、`tests/p5_d1_runner.gd`。
  - 以下各项 0 个文件改动：assets/、p1–p4 模型、p3_store、p3_session、p4_session、save_store、simulation、p5_field_map、p5_theme、project.godot、export_presets.cfg。
  - src 差异的增删行中没有存档 / schema 标识符。
  - 新增的非注释行里，没有 `send(`、session 或 store 的方法调用、文件访问。
  - 与存档有关的改动只有 A7 的显示：页脚读 `session.store.anchor` 显示时间，tooltip 读 `session.store.revision`。
  - custom_user_dir、应用名、bundle id 都没有改。

## 构建（build/）
- 导出源：
  - `git archive 9b67fd8` 得到 `/tmp/r2pkg-run-20261013T1835Z/src-9b67fd8.tar`，sha256 8ccb09815b297479818ea7463af0db0ed5b4dc5901b0707a114aeb4fccef4371，2838 个文件；
  - 解到 `/tmp/r2pkg-run-20261013T1835Z/src-9b67fd8`，再加 `.tools` 符号链接；
  - 不在仓库工作树里导出。导出后仓库 `git status` 除本目录外没有新增。
- 命令：build/export.sh，与 pfix 的 E0b 方法相同。
  - 完整 argv 每行一个参数，见 build/export-argv.txt。
  - 要点：`cwd=/tmp`，`HOME=/tmp/r2pkg-run-20261013T1835Z/home-export`，`Godot --headless --path <archive 副本> --export-debug macOS <zip> --log-file …`。
  - 退出码 0，时段 18:37:45–18:40:41Z。
  - 日志（已去 ANSI 颜色码）：build/export-engine.log、build/export-stdout.log。两者都没有 error 或 warning 行。
- 引擎：Godot 4.7.2.stable.official.ed1daf0bf，编辑器二进制 sha256 c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf。
- 模板：macos.zip，sha256 88df5e2e6fee99088699be66e6d42e4da4fb0c5619d054297d755a49558a4792。
- 引擎与模板都与 pfix 相同，见 build/engine-template.txt。
- 预设：preset “macOS”，debug，ad-hoc 签名，未公证。
- 隔离 HOME 下编辑器写入的文件：build/isolated-home-after.txt，14 项。包括编辑器设置、文档缓存，以及同名 user 目录 `EnergyFactoryP4/objectdb_snapshots/`（空目录）。与 pfix E0b 的情况相同。
- 真实默认目录导出前后的元数据逐行相同：build/default-userdir-meta-before.txt 与 after.txt，各 39 行，含目录自身和子目录。

## 包
- zip：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos/EnergyFactoryP5-9b67fd8.zip`
  - 65586309 字节；
  - sha256 5d50783827a2a6f47e897b5d74a65e5dd337454e32b80e2ce08bbd6c777886b5（build/package-zip.sha256）。
  - 先写到 /tmp，同名文件不存在才复制过来。f54e9fd 包及更早的包都未改动；f54e9fd zip 重算仍为 2ec4d1af…。
- 解包（ditto -x -k）：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos/p5-fixed-9b67fd8/`。
- 成员 manifest：build/package-manifest.txt，8 个文件，格式为 路径|字节|sha256。关键成员：
  - 可执行文件 `Energy Factory P4.app/Contents/MacOS/Energy Factory P4`：187121136 字节，sha256 99eddbf5154c949338a6e0b6be95e9bcfa4ed056b677f585799b5bcd24a3bed8。
  - pck `Contents/Resources/Energy Factory P4.pck`：398832 字节，sha256 dd4b7af17142bcafbc3dd0cf8a793b4e735baf1c5aa2b7e5d1049a83edde94de。
- 签名：
  - build/codesign.txt：Signature=adhoc，flags adhoc,runtime，Identifier org.energylab.energyfactoryp0；
  - build/codesign-verify.txt：`codesign --verify --deep --strict` 结果为 valid on disk、satisfies its Designated Requirement。
- 应用名和窗口标题仍为 “Energy Factory P4”（F4 已裁定不修）。bundle id 不变（P2：本阶段不改）。

### pck 与 f54e9fd 包的差异
- pck 目录：build/pck-directory.txt，format 4，flags 2，147 项。
- 成员名单与 f54e9fd 的 pck 逐项相同：build/pck-compare-f54e9fd.txt，没有 only-A / only-B。
  - 137 项内容相同（比较 pck 存的 md5 和大小）。p1–p4 模型、store、session、simulation、p5_field_map、p5_theme 的 .gdc 和全部资产都在其中。
  - 10 项不同，分三类：
    1. 6 个导出的 .scn。同一 f54e9fd 源的两次导出（作废的 E0 与锁定的 E0b）之间也是这 6 项不同（build/pck-compare-f54e9fd-E0-vs-E0b.txt），属导出不确定性。
    2. `.godot/global_script_class_cache.cfg` 和 `.godot/uid_cache.bin`：条目相同，顺序不同（5 个脚本类；66 个 uid→path）。见 build/pck-cache-diff.txt，提取时已核存储的 md5；比较工具为 build/pck_extract.py、build/uid_cache_compare.py。
    3. `src/p5_main.gdc`、`src/p5_view.gdc`：本轮的实际改动。
  - 所以从 f54e9fd 到 9b67fd8，pck 内实际改了内容的只有 p5_main 和 p5_view 两个脚本，与源码边界一致。
- 可执行文件：两边各去掉 ad-hoc 签名后逐字节相同（184729072 字节，sha256 d064a10c…）。见 build/executable-unsigned-compare.txt。
- pck 内成员名单另取自导出日志 savepack 行：build/pck-members-from-export-log.txt，147 项。没有 docs/、tests/、.tools/、.standards/ 的内容。

## 启动器与隔离
`drivers/r2pkg.sh` 复制自 evidence/pfix/run-20261013T1142Z/drivers/pfix.sh，只改了以下几处：
- run-id、证据根、包路径；
- pck 和可执行文件的 sha256 锁定值，改为上面的值（引擎值不变）；
- 运行目录根，改为 `/tmp/r2pkg-run-20261013T1835Z/<case>/<label>/`；
- 加看门狗：`MAXS` 秒，默认 900，与 r2b 的 run3.sh 相同。用于脚本出错卡住的情况，超时会在 stdout.log 写 `WATCHDOG_KILL`。本轮 16 次运行都没有触发。
- run.json 增加 `files_beside_save_not_copied` 字段，列出驱动写在 save/ 旁边的文件（导出 / 导入文件等）。这些文件留在 /tmp，不复制。与 pfix 一样，只把 save/ 复制到 out/。

其余与 pfix 相同：
- 启动前校验 pck、可执行文件、引擎三者的 sha256；
- 每次运行使用新目录：`save/` 作为 `--verification-dir`，`home/` 作为子进程的 HOME；
- 必带 `--log-file`；
- meta() 记录真实默认目录，含目录自身和子目录，只取 名称|大小|mtime；
- 留存 argv.txt（完整 argv，每行一个参数）、env.txt、inputs.sha256、default-save-meta-before/after、stdout.log、engine.log、out/、run.json。

两种运行方式：
- `t2`：包内 pck（`--main-pack`）+ 同版本 4.7.2 编辑器引擎 + 外部 SceneTree 驱动。属合成输入，不是模板二进制，也不是人工操作。
- `bin`：模板可执行文件本体，无输入，定时自退出。

`drivers/run_all.sh` 是 pfix 的同一组运行，顺序相同，另加 r2b 的 A6/A7 检查：
- 锁定的 E1 驱动从 `evidence/e1/run-20261012T1543Z/drivers/` 原地运行，不改动。
- E1-06、E1-08、E1-CMP 三项，A6/A7 改变了锁定驱动的预期。
  - 以 r2b 的副本为准：`evidence/r2b/run-20261013T1535Z/drivers/`，已随 9b67fd8 提交。
  - 锁定的 v2 版本也照跑一次，标为 `*_v2_locked`，仅作对照，预期失败。
- R2B-A6A7：r2b 的 A6/A7 矩阵驱动，覆盖 100/125/150%。
- E1-05 字符串表用锁定的生成器 e1_05_static_strings.py 对 9b67fd8 重新生成，得到 drivers/static_strings_9b67fd8.json。
  - 549 条，其中英文 32 条；
  - sha256 3088912f…，与 r2b 为 64b8219 生成的表逐字节相同。
- 工程 runner 用工作树的 tests/p5_*_runner.gd。工作树 tracked 差异为 0，sha256 与 9b67fd8 git archive 中的副本相同。
- 每次运行的脚本 sha256 记录在各自的 inputs.sha256。

## 运行结果（RUN-TABLE.txt、RUN-LOG.txt）
| 运行 | 结果 |
|---|---|
| E1-00 launch-new-1280（bin，1280×720，20 秒） | exit 0；P5_READY → P3_EXIT ticks=20 revision=3；out/viewport.png 页脚为“已保存 · 02:48:10”，不带版本号（A7） |
| E1-01 p5_layout_runner（windowed） | exit 0，failures=0 |
| E1-02 t2_dynamic_run1（e1_02_v3，锁定） | exit 0，P33/F0 |
| E1-05 t2_font_strings_run1（e1_05_v2，锁定；新字符串表） | exit 0，P14/F0 |
| E1-06 t2_contrast_r2b（以此为准） | exit 0，P53/F0 |
| E1-06 t2_contrast_v2_locked（对照） | exit 1，P40/F4，预期失败 |
| E1-08 t2_save_import_v3（以此为准） | exit 0，P82/F0 |
| E1-08 t2_save_import_v2_locked（对照） | exit 1，P72/F3，预期失败 |
| E1-CMP t2_compact_r2b（以此为准） | exit 0，P176/F0 |
| E1-CMP t2_compact_v2_locked（对照） | exit 1，P153/F13，预期失败 |
| E1-CMP t2_compact_diag_run1（e1_cmpd_v2，锁定） | exit 0，P73/F0 |
| E1-CMP t2_longpath_run1（e1_cmpp_v3，锁定） | exit 0，P64/F0 |
| R2B-A6A7 t2_a6a7_run1（100/125/150%） | exit 0，P341/F0；out/ 59 个文件 |
| E1-10 p5_ui_runner（headless） | exit 0，38 PASS / 0 FAIL |
| E1-10 p5_d1_runner（headless） | exit 0，44 PASS / 0 FAIL |
| E1-10 p5_theme_runner（headless） | exit 1，30 PASS / 1 FAIL；唯一失败为 `override_not_persisted`，即 D5 |

16 次运行的结论：
- 以 r2b 副本或锁定驱动为准的运行全部通过；ui、d1 也通过。
- 4 次 exit 1 都在预期内：
  - 3 次是锁定 v2 对照，与 r2b 在 64b8219 上的结果比对：失败数相同，失败的检查名也逐项相同。
    - E1-06（4 项）：均为白天主题场地 B 建造模式的采样。原因是 A6：夜间“重试保存”的结算净亏损，结果卡弹出，v2 没有关闭它。
    - E1-08（3 项）：F10 的三项断言旧页脚文案，均为 A7 所致。
    - E1-CMP（13 项）：A7 底条文案 7 项，加上结果卡未关闭导致维修 / 重开确认框未弹出 6 项。
    - 原因说明见 evidence/r2b/run-20261013T1535Z/README.md “Locked-version runs that fail”一节。
  - 1 次是 p5_theme_runner。原因与 E1 和 pfix 相同：该检查读源码文本，而 pck 中只有 .gdc。按 D5 裁定保留 exit 1，不改写。
- 16 个 run.json 都是：
  - `default_user_dir_unchanged: true`，判定包含目录自身和子目录；
  - 隔离 HOME 内产生的文件为 0；
  - `files_beside_save_not_copied` 只有驱动自己的导出 / 导入 / 坏文件样例。
- 与 r2b（源 64b8219，在 archive 副本上用编辑器运行，未出包）的比对：
  - 共比对 14 个驱动 / runner 的检查名集合（E1CHK 的 PASS/FAIL+名称，或 runner 的 PASS/FAIL+名称），其中 13 个逐项相同。脚本 drivers/compare_r2b_check_names.sh，输出 COMPARE-r2b-check-names.txt。
  - 唯一不同的是 p5_theme_runner 的 `override_not_persisted`：r2b 是源码运行所以 PASS，本包是 pck 所以为 D5 FAIL。
- R-01 补例 `expire233` 的检查 `*_r01_life_end_stops_output_not_simulation` 在 s100、s125、s150 都是 PASS：
  - processed 233，ticks +233，金币 +105.00，研究 0；
  - 未超上限；结果卡保留当前“寿命耗尽”告警。
- p5_layout_runner 的输出与 pfix、r2b 逐行相同。只有 P5_READY 的 anchor_ms 和 macOS 输入法的一行系统消息不同。

## 未覆盖
- 所有交互都是 T2 合成输入，或模板二进制无输入。没有做真实鼠标 / 键盘输入；M-01～M-05 归用户。
- O2（研究室需点两次）、O3（主题翻转）：按追加段下轮验证，本轮没有做。C1 退出问题待按输入通道定位，本轮没有做。
- 第二轮复测未启动，由统筹另派。
- Windows 包未重建，本派单只要求 Mac 包。
- A5 的 150% 文字宽度、A6 结果卡的观感，只有驱动测量和截图，需人看。
- B7 / P2 改法、正式 A-02 多格 / 尺寸、美术资源，按边界都没有动。

## 默认 user 目录
- `~/Library/Application Support/EnergyFactoryP4` 只用 stat/find 取元数据（名称、大小、mtime），没有读取内容。
- 本轮导出前后、16 次运行的每次前后，元数据逐行相同，含目录自身和三个子目录，共 39 行。
  - 导出前的记录 build/default-userdir-meta-before.txt，与最后一次运行（p5_theme_runner）之后的记录逐行相同。
  - 这些“相同”只指元数据相同，不是内容证明。
- 目录自身 mtime 为 1791891829，来自 pfix 的 E0 导出。E0 的结论以 `evidence/pfix/ADDENDUM-E0-2026-10-14.md` 的措辞为准：
  - E0 期间 7 个文件的大小和 mtime 未变；
  - 目录自身的 mtime 变了；
  - 三个子目录在 E0 前后是否未变，没有证据；
  - 元数据不能证明内容未改，也不能证明 E0 期间引擎没有读取或访问默认目录。
- pfix LOCK.md 原文“三个子目录未变”一句已由该 addendum 撤回，本文件不引用它。

## 平台
- macOS 15.7.4（24G517），MacBookPro18,2，Apple M1 Max。
- 显示器 1720×1440（1x）。
- 渲染：OpenGL 4.1 Metal，Compatibility。
- 与 pfix、r2b 相同。
