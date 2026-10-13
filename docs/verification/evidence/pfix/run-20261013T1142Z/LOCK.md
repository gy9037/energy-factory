# P5 试玩修复 A1–A5 包锁定（run-20261013T1142Z）

锁定时间：2026-10-13 19:41–19:54 CST（11:41–11:54Z）。

依据：
- 统筹【用户新协议：现包可改，修复后 agent 复测迭代】派单；
- 修复范围：research/2026-10-13-playtest-findings-triage.md 的 A 类；
- 补丁原样（应用前）：research/patches/2026-10-13-p5-playtest-fixes/（README 写明各项影响面、待核文案、测量与复验点）。

本目录是新的 run-id，不改 evidence/e1/ 下任何文件。

## 候选源
- 分支 feature/p5-visual-demo @ f54e9fdee0ed692a3b81510c05b015f63e13f5f0。
  - 父提交 b7e291d（文档提交）。b7e291d 的 `src/` 与 351e7fc（E1 返修包）相同。
  - 只改 3 个文件：`src/p5_main.gd`、`src/p5_view.gd`、`tests/p5_d1_runner.gd`，+234/−18。
  - 未改模型、规则、存档格式、资产、`project.godot`、`export_presets.cfg`、custom_user_dir 和应用名。
- 导出时 origin 仍为 b7e291d，f54e9fd 随本记录一起推送。
- 工作树：tracked 差异 0（pre-export-state.txt）。untracked 项与上轮相同：`.tools` 符号链接，以及两个与本任务无关的旧 `.uid`。

## 构建（build/）
- 导出源：`git archive f54e9fd` 解到 `/tmp/pfix-run-20261013T1142Z/src2-f54e9fd`，再加 `.tools` 符号链接。
  - 不在仓库工作树里导出，所以上轮 E1-00 那种“导出时在旧证据目录生成 .uid / .import”的副作用这次没有出现。
  - 导出后仓库 `git status` 除本目录外无新增。
- 命令：build/export.sh，实际参数见 build/export-cmd.txt。
  - `HOME=/tmp/pfix-run-20261013T1142Z/home-export Godot --headless --path <archive 副本> --export-debug macOS <zip> --log-file …`。
  - 退出码 0，导出时段 11:47:09–11:48:04Z。
  - 日志（已去 ANSI 颜色码）：build/export-engine.log、build/export-stdout.log。日志中没有 error 或 warning。
- 引擎：Godot 4.7.2.stable.official.ed1daf0bf，编辑器二进制 sha256 c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf。
- 模板：`.tools/export-templates/templates/macos.zip`，sha256 88df5e2e6fee99088699be66e6d42e4da4fb0c5619d054297d755a49558a4792。
- 引擎与模板均与 E1 返修轮相同，见 build/engine-template.txt。
- 预设：preset.1 “macOS”，debug；exclude `docs/* tests/* .standards/* .tools/*`；ad-hoc 签名，未公证。
- 隔离 HOME 下编辑器写入的文件见 build/isolated-home-after.txt，共 14 项。其中：
  - 编辑器设置、文档缓存；
  - 同名 user 目录 `EnergyFactoryP4/objectdb_snapshots/`（空目录）。

## 包
- zip：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos/EnergyFactoryP5-f54e9fd.zip`
  - 65582586 字节；
  - sha256 2ec4d1afb7433b393729910d967b93eba837a6cde1d59145f604b3b0fa4c1db5。
- 解包（ditto -x -k）：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos/p5-fixed-f54e9fd/`。
- 成员 manifest：build/package-manifest.txt，8 个文件，格式为 路径|字节|sha256。关键成员：
  - 可执行文件 `Energy Factory P4.app/Contents/MacOS/Energy Factory P4`：sha256 dca3508963d6452368d0bd91bc87de3595a64f84011a2d739af80b5a28155500。
  - pck `Contents/Resources/Energy Factory P4.pck`：394992 字节，sha256 27542fd7a350e1fc3f6f21d70feb561b4bf428b34cd06cc5cc18fee00d8f247a。
- pck 内成员：147 项，取自导出日志 savepack 行（build/pck-members-from-export-log.txt）。
  - 排序后与 351e7fc 包（evidence/e1/run-20261012T1543Z/E1-00）的成员名单逐行相同，包括导入哈希后缀。
  - 无 docs/tests/.tools/.standards 内容。
- 签名：
  - build/codesign.txt：Signature=adhoc，flags adhoc,runtime；
  - build/codesign-verify.txt：`codesign --verify --deep --strict` 结果为 valid on disk、satisfies its Designated Requirement。
- 应用名、窗口标题仍为 “Energy Factory P4”（F4 已裁定不修）。
- 本包的 pck 中含 A1–A5 改动：
  - E1-10 的 p5_d1_runner 在本包 pck 上跑，34 PASS / 0 FAIL。351e7fc 包上为 27 PASS。
  - 多出的 7 项是 f54e9fd 新增的检查，断言的都是新文案或新行为。
  - 其中 `detail_buttons_fixed_across_states` 已确认在改动前的源码上失败（反向对照，见补丁 README 的 0002 一节）。其余 6 项没有逐项做反向对照。

## 第一次导出作废（build-superseded-E0/）：未隔离 HOME，改动了默认目录自身的 mtime
这一节如实记录一次违反“不触碰默认档”约束的操作。

经过：
- 第一次导出 E0 在 11:42:40–11:43:49Z 进行，沿用了上轮 E1-00 的导出命令：未隔离 HOME，只带 `--log-file`。导出源同样是 git archive 副本。
- E0 之前已有记录，见 build-superseded-E0/default-userdir-meta-before.txt。当时默认目录自身的 mtime 是 1791851809，即 10-13 00:36:49Z，与 save.json 的 mtime 相同（用户试玩时写入）。
- E0 之后，`~/Library/Application Support/EnergyFactoryP4` 目录自身的 mtime 变为 1791891829，即 11:43:49Z，正是 E0 导出结束的时刻。
  - 记录见 build-superseded-E0/default-userdir-meta-after.txt，在 11:47:09Z、E0b 开始前采集。

没有变化的部分：
- save.json、backup.json：1931 字节，mtime 1791851809。
- logs/ 下 5 个文件。
- logs/、objectdb_snapshots/、shader_cache/ 三个子目录的大小和 mtime。
- 全程只取元数据（名称、大小、mtime），没有读取任何文件内容。

推断：
- 目录自身的 mtime 只在条目增删或改名时变化。所以 E0 导出期间在该目录下创建并删除了某个条目。
- 具体是哪个条目，未查明。
- 隔离 HOME 的重导出（E0b）中：
  - 编辑器在隔离 HOME 的同名目录里建了 `objectdb_snapshots/`，时间是导出开始后约 4 秒；
  - 导出结束时没有再改动这个目录。
  - 因此与 E0 在真实目录上的表现并不完全相同。
- 没有在真实目录上做进一步实验。

上轮的情况：
- 上轮 E1-00（351e7fc）用的是同一条未隔离的导出命令。
- 当时的 default-userdir-meta 只记文件，不记目录自身的 mtime。
- 所以无法从证据判断上轮是否也发生了同样的变化。之后用户试玩又写过该目录，痕迹已不可查。

处理：
- E0 的 zip 作废，不分发：
  - 已移到 `/tmp/pfix-run-20261013T1142Z/superseded/EnergyFactoryP5-f54e9fd-E0-realHOME.zip`，sha256 47d65183c8d0579296a2d7e97e1a7adefd6f72d7cae57368469b52a5686c0697；
  - manifest 见 build-superseded-E0/。
- 用隔离 HOME 重导出（E0b），即本包。
  - 导出前后，真实默认目录的元数据（含目录自身）逐行相同：build/default-userdir-meta-before.txt 与 build/default-userdir-meta-after.txt。
- E0 与 E0b 的对比：
  - Info.plist、PkgInfo、icon.icns、PrivacyInfo.xcprivacy、.command 这 5 个成员逐字节相同；
  - pck、可执行文件、CodeResources 不同；
  - pck 同为 394992 字节，成员名单逐行相同。
- 启动器 drivers/pfix.sh 的 meta() 改为同时列出目录（含默认目录自身）。以后目录自身 mtime 的变化也会进入 default-save-meta-*.txt，并使 run.json 的 default_user_dir_unchanged 为 false。
- 以后的导出一律隔离 HOME（build/export.sh）。

## 启动器与隔离
`drivers/pfix.sh` 复制自 evidence/e1/run-20261012T1543Z/drivers/e1fix.sh，只改了以下几处：
- run-id；
- 包路径；
- pck 和可执行文件的 sha256 锁定值（见上文）；
- 运行目录根，改为 `/tmp/pfix-run-20261013T1142Z/<case>/<label>/`；
- meta() 现在也列出目录。

其余与 E1 相同：
- 启动前校验三者的 sha256；
- 每次运行使用新目录，`save/` 作为 `--verification-dir`，`home/` 作为子进程的 HOME；
- 带 `--log-file`；
- 留存 argv.txt、env.txt、inputs.sha256、default-save-meta-before/after、stdout.log、engine.log、out/、run.json。

两种运行方式与 E1 相同：
- `t2`：包内 pck（`--main-pack`）+ 同版本 4.7.2 编辑器引擎 + 外部 SceneTree 驱动。属合成输入，不是模板二进制，也不是人工操作。
- `bin`：模板可执行文件本体，无输入，定时自退出。

`drivers/run_all.sh` 是 E1 返修轮 run_all 的同一组运行，顺序相同：
- E1 驱动（e1_02_v3、e1_05_v2、e1_06_v2、e1_08_v2、e1_cmp_v2、e1_cmpd_v2、e1_cmpp_v3）原样取自 `evidence/e1/run-20261012T1543Z/drivers/`。它们已提交，各运行的 inputs.sha256 记录了脚本 hash。
- E1-05 字符串表重新生成为 `drivers/static_strings_f54e9fd.json`。
  - 生成器相同（e1_05_static_strings.py），输入是 f54e9fd 的 git archive。
  - 共 530 条，351e7fc 为 494 条：新增 28 条（A1–A5 新文案），去掉 4 条（被替换的旧超温文案）。英文仍为 32 条。
- 工程 runner 用 f54e9fd 工作树的 tests/p5_*_runner.gd。

## 运行结果（RUN-TABLE.txt、RUN-LOG.txt）
| 运行 | 结果 |
|---|---|
| E1-00 launch-new-1280（bin，1280×720，20 秒） | exit 0 |
| E1-01 p5_layout_runner（windowed） | exit 0，failures=0 |
| E1-02 t2_dynamic_run1 | exit 0，P33/F0 |
| E1-05 t2_font_strings_run1 | exit 0，P14/F0 |
| E1-06 t2_contrast_run1 | exit 0，P44/F0 |
| E1-08 t2_save_import_run1 | exit 0，P75/F0 |
| E1-CMP t2_compact_run1 | exit 0，P166/F0 |
| E1-CMP t2_compact_diag_run1 | exit 0，P73/F0 |
| E1-CMP t2_longpath_run1 | exit 0，P64/F0 |
| E1-10 p5_ui_runner | exit 0，failures=0（38 PASS） |
| E1-10 p5_d1_runner | exit 0，failures=0（34 PASS） |
| E1-10 p5_theme_runner | exit 1，failures=1，唯一失败为 `override_not_persisted`，即 D5 |

- 12 次运行中 11 次 exit 0。
- 唯一的 exit 1 是 p5_theme_runner，原因与 E1 相同：该检查读源码文本，而 pck 中只有 .gdc。按 D5 裁定保留 exit 1，不改写。
- 12 个 run.json 都是：
  - `default_user_dir_unchanged: true`，判定包含目录自身的 mtime；
  - 隔离 HOME 内产生的文件为 0。
- p5_d1_runner 中 f54e9fd 新增的 7 项检查（与 351e7fc 包上 27 项的 PASS 名单逐项比对得出），全部 PASS：
  - A4：`overheat_copy_by_adjacent_cooler`、`rule_backs_overheat_copy`、`overheat_alert_full_text`
  - A3：`seller_lab_battery_flow_copy`
  - A1：`detail_buttons_fixed_across_states`
  - A2：`build_mode_occupied_and_end_button`
  - A5：`build_bar_price_and_first_unmet`
- 与 351e7fc 包上同一组运行（evidence/e1/run-20261012T1543Z）的对比：
  - 各 E1 驱动的 PASS 计数相同，FAIL 都为 0。
  - p5_layout_runner 的输出除时间戳外逐行相同，侧栏所需高度不变。
  - E1-CMP：建造条最小宽度 `bar_min_w` 483 → 555。这是 A2 新增“结束建造”按钮槽（64 px + 间距）的预期变化，1280×720、125%、150% 下都无横向溢出。
  - E1-02 `notice_flash_no_shift`：占用格闪现文案变为“D2 · 此格已有设备，结束建造后可查看”，仍无位移。
  - E1WM 记录的真实鼠标位置：本轮在窗口外 (462, −279)，上轮在窗口内 (514, 613)。这是操作机上物理光标的位置，不是产品差异。

## 未覆盖
- A5 的建造模式行在 150% 下以省略号截断（开发探针测得文字 303–436 px，可用 267 px）。现有 E1-CMP 驱动只检查默认模式行文字，不覆盖建造模式下的新文案。是否可接受需人看或复测判断。
- 详情 5 种状态的观感，需要人看。
- 真实输入（非合成）未做；M-01～M-05 归用户。
- Windows 包未重建，本派单只要求 Mac 包。

## 默认 user 目录
- `~/Library/Application Support/EnergyFactoryP4` 只记元数据（名称、大小、mtime），不读内容。
- 目录自身 mtime 为 1791891829，由 E0 造成，见上文。此后 E0b 导出和 12 次运行前后都没有变化。

## 平台
- macOS 15.7.4（24G517），MacBookPro18,2，Apple M1 Max。
- 显示器 1720×1440（1x）。
- 渲染：OpenGL 4.1 Metal，Compatibility。
- 与 E1 返修轮相同。
