# E1 返修复验锁定（run-20261012T1543Z）

锁定时间：2026-10-12 23:43–23:50 CST（15:43–15:50Z）。

依据：
- 统筹【E1 定点返修】派单；
- PM 核查 research/2026-10-12-P5-E1-pm-check.md。

本目录是新的 run-id，不覆盖 run-20261012T1056Z（f4e899a）的任何证据。见下文“导出对旧证据目录的副作用”。

## 候选源
- 分支 feature/p5-visual-demo @ 351e7fc0f0049240eb2303341b379fda49890370。
  - 父提交 565e989（E1 记录），再上一级是 f4e899a（E1 首轮被测）。
  - 相对 f4e899a，`src/` 只改 3 个文件：p5_main.gd、p5_theme.gd、p5_field_map.gd，+150/−21。
  - `tests/`、`project.godot`、`export_presets.cfg`、`assets/`、`*.tscn` 无变化。
  - 未改 p3_store / p3_session / model；未改 custom_user_dir 和应用名（F4 已裁定不修）。
- 导出时 origin 仍为 565e989，新提交随本记录一起推送。
- 工作树：tracked 差异 0（E1-00/pre-export-state.txt）。untracked 项：
  - `.tools`：符号链接 → ../energy-factory/.tools；
  - `tests/existing_volume_probe.gd.uid`、`tests/online_volume_probe.gd.uid`：旧文件，与本任务无关。

## 构建
- 命令：E1-00/export-cmd.txt。
  - `Godot --headless --path <p5 工作树> --export-debug macOS <zip> --log-file /tmp/e1-run-20261012T1543Z/E1-00/export-engine.log`。
  - 退出码 0。
  - 日志副本（已去 ANSI 颜色码）：E1-00/export-engine.log、E1-00/export-stdout.log。
- 引擎：Godot 4.7.2.stable.official.ed1daf0bf，编辑器二进制 sha256 c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf。与 run-20261012T1056Z 相同。
- 模板：`.tools/export-templates/templates/macos.zip`，sha256 88df5e2e6fee99088699be66e6d42e4da4fb0c5619d054297d755a49558a4792。与上轮相同，零下载。
- 预设：preset.1 “macOS”，debug。
  - exclude `docs/* tests/* .standards/* .tools/*`。
  - ad-hoc 签名，未公证。
- 导出生成的 untracked 文件：
  - 4 个 `tests/p5_*_runner.gd.uid`。已记录（E1-00/export-generated-untracked.txt）后删除。

### 导出对旧证据目录的副作用
导出时编辑器做了一次全工程扫描，在 run-20261012T1056Z/ 下新建了 271 个文件：
- 23 个 `drivers/*.gd.uid`；
- 248 个 `*.png.import`（被 .gitignore 忽略）。

处理：
- 全部 mtime 都在导出时段 23:43:44–23:44:24 内。
- 清单见 E1-00/export-generated-in-old-evidence.txt，已逐个删除。
- 删除后，旧目录 `git status --ignored --untracked-files=all` 为空。
- 旧目录 `shasum -c INDEX-SHA256SUMS.txt` 全部 OK。
- 旧证据的已提交内容未被改动。

## 包
- zip：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos/EnergyFactoryP5-351e7fc.zip`，sha256 9a1240d021638bdd8d1ce89af569be166c8bb7fe2698357d9c5d95c90a5fdc14。
- 解包（ditto -x -k）：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos/p5-fixed-351e7fc/`。
- 成员 manifest：E1-00/package-manifest.txt，8 个文件，格式为 路径|字节|sha256。关键成员：
  - 可执行文件 `Energy Factory P4.app/Contents/MacOS/Energy Factory P4`：sha256 e1075e53407871d22943468dc3fe6d4da24411d5518632c164d0a94522c5d993。
  - pck `Contents/Resources/Energy Factory P4.pck`：395968 字节，sha256 84d786823206b9f2d92d0ade3c3fff89ad00acf46a6a1f942e3e28c6ddc468a1。
- pck 内成员：147 项，取自导出日志 savepack 行，见 E1-00/pck-members-from-export-log.txt。
  - 去掉导入哈希后缀后，与 f4e899a 包的成员名单完全相同。
  - 无 docs/tests/.tools/builds 内容。
- 签名：E1-00/codesign.txt（Signature=adhoc，flags adhoc,runtime）。
- 应用名、窗口标题仍为 “Energy Factory P4”（F4 已裁定不修）。

## 启动器与隔离
统一启动器 `drivers/e1fix.sh` 是自包含的：
- 不 source 任何环境文件；所有路径都是绝对路径。
- 启动前校验 pck、可执行文件、引擎三者的 sha256 与上文锁定值一致，不一致就拒绝运行。
- 每次运行使用新目录 `/tmp/e1-run-20261012T1543Z/<case>/<label>/`，目录已存在就拒绝运行：
  - `save/` 作为 `--verification-dir`；
  - `home/` 作为子进程的 `HOME`（HOME 隔离）。
- 每次运行都带 `--log-file <运行目录>/engine.log`。

两种运行方式：
- `t2`：包内 pck（`--main-pack`）+ 同版本 4.7.2 编辑器引擎 + 外部 SceneTree 驱动。属合成输入，不是模板二进制，也不是人工操作。
- `bin`：模板可执行文件本体，无输入，定时自退出。

每次运行在 `<case>/<label>/` 下留存：
- `argv.txt`：逐行参数；
- `env.txt`：HOME、cwd；
- `inputs.sha256`：pck、二进制、引擎、驱动脚本，以及形如 `--x=<现有文件>` 的参数文件；
- `default-save-meta-before.txt` / `default-save-meta-after.txt`：真实默认目录的元数据；
- `stdout.log`、`engine.log`：已去 ANSI；
- `out/`：save/ 的副本；
- `run.json`：退出码、耗时、产出文件哈希、隔离 HOME 内产生的文件、默认目录是否不变。

驱动：
- `drivers/*.gd` 由 `drivers/assemble.sh` 拼装，组成为：首部 4 行 + `lib.part`（第 5–103 行）+ [`cmp_helpers.part`] + 用例主体。
  - assemble.sh 是开发辅助，内含 /tmp 开发路径，仅用于说明拼装方式。
  - 运行和留证的都是拼装好的 .gd。
- 第 5–103 行与 run-20261012T1056Z/drivers/e1_cmp_v1.gd、e1_05b_tooltip_v3.gd 的第 5–103 行逐字相同（sha256 85020d94…）。
  - 上轮各驱动的这段并不完全一致（e1_02/e1_09 与 e1_06_v1 各有出入），所以驱动首部“shared helper block … copied unchanged”指的是这一版本。
- E1-05 的静态字符串表 `drivers/static_strings_351e7fc.json`（494 条，英文 32 条）：
  - 用 `drivers/e1_05_static_strings.py` 从 `git archive 351e7fc src` 生成；
  - 与开发期使用的表逐字节相同。
- 工程 runner（tests/p5_*_runner.gd）取自 351e7fc 工作树，tests/ 自 f4e899a 起未改。

## 默认 user 目录
- `~/Library/Application Support/EnergyFactoryP4` 已存在。只记元数据（名称、大小、mtime），不读内容。
- 本轮开始前的元数据：E1-00/default-userdir-meta-before.txt。
- 每次运行前后的元数据见各运行目录。
- 所有运行都隔离了 HOME，并带 `--verification-dir` 和 `--log-file`。

## 平台
- macOS 15.7.4（24G517），MacBookPro18,2，Apple M1 Max。
- 显示器 1720×1440（1x）。
- 渲染：OpenGL 4.1 Metal，Compatibility。
- 与上轮相同。
