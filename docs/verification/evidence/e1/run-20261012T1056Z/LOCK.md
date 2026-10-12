# E1 执行前锁定（run-20261012T1056Z）

锁定时间：2026-10-12 18:54–19:00 CST。依据：`research/2026-10-12-P5-E1-checklist-draft.md` §1（sha256 1df4ec6397d6b1214afde28c6b25efc4cf9dd7d460c71cf9ad2b18b743381eb6）。

## 候选源
- 分支 feature/p5-visual-demo @ f4e899a19c8361d9425e47769de96eb88eb8532a；origin 同一 SHA（本地 remote-tracking ref；统筹另行独立核验）。
- 工作树：tracked 差异 0。untracked：`.tools`（符号链接 → ../energy-factory/.tools，引擎与导出模板）、`tests/existing_volume_probe.gd.uid`、`tests/online_volume_probe.gd.uid`（旧，与本任务无关）。
- 导出时编辑器新生成 4 个 untracked `tests/p5_*_runner.gd.uid`，已记录（E1-00/export-generated-untracked.txt）后删除；`tests/*` 不入包。
- 执行期间不改 `src/`、场景、`project.godot`、`export_presets.cfg`、`assets/`。

## 构建
- 命令：`/tmp/gd.sh --headless --path <p5 工作树> --export-debug macOS <zip>`（/tmp/gd.sh → `product/energy-factory/.tools/godot-macos/Godot.app/Contents/MacOS/Godot`），退出码 0，日志 E1-00/export-mac.log，命令与时间 E1-00/export-cmd.txt。
- 引擎：Godot 4.7.2.stable.official.ed1daf0bf；编辑器二进制 sha256 c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf。
- 模板：`.tools/export-templates/templates/macos.zip`（version.txt 4.7.2.stable，本地已有，零下载），sha256 88df5e2e6fee99088699be66e6d42e4da4fb0c5619d054297d755a49558a4792。
- 预设：export_presets.cfg preset.1 “macOS”，debug，exclude `docs/* tests/* .standards/* .tools/*`，ad-hoc 签名，未公证。

## 包
- zip：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos/EnergyFactoryP5-f4e899a.zip`，sha256 cfeaa06d90e3a54c1806e6a5a95f3d716fa58deea8be4d7429f904f0d807cefd。
- 解包（ditto -x -k）：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos/p5-fixed-f4e899a/`。
- 成员 manifest（8 个文件，路径|字节|sha256）：E1-00/package-manifest.txt。关键：
  - 可执行文件 `Energy Factory P4.app/Contents/MacOS/Energy Factory P4`：sha256 4eac4f1463a7ba4963e8f933b5cf0f0dd90268f24ed6e04513045a88576d79bb（universal x86_64+arm64；本机只运行 arm64）。
  - pck `Contents/Resources/Energy Factory P4.pck`：sha256 7767113de99e9f79ac053bd229d6f775590efb94f49ff5325f5bbb1e05cf073b。
- pck 内成员 147 项（取自导出日志）：E1-00/pck-members-from-export-log.txt。无 docs/tests/.tools/builds，无字体文件。
- 签名：E1-00/codesign.txt（Signature=adhoc，flags adhoc,runtime）。
- 观察：应用名 / 窗口标题仍为 “Energy Factory P4”，bundle id 为 org.energylab.energyfactoryp0（project.godot 自 P4 起未改）。只记录，不改源。

## 证据与独立档
- 证据根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5/docs/verification/evidence/e1/run-20261012T1056Z/`。
- 独立档根：`/tmp/e1-run-20261012T1056Z/<case>/<label>/save`。每次运行使用新目录。
- 包二进制 argv 模板：`"<BIN>" [--resolution WxH] --log-file <vd>/engine.log -- --verification-dir=<vd>/save --verification-seconds=N`。每次运行实际 argv 见 `<case>/<label>/argv.txt`。
- 默认 user 目录 `~/Library/Application Support/EnergyFactoryP4`：
  - 已存在。只记元数据（名称、大小、mtime），不读内容。
  - 每次运行前后比对 save.json / backup.json 的元数据。
  - 不加 `--log-file` 时，引擎会写该目录的 logs/；加上后实测 logs/ 与 shader_cache/ 均无新增。

## 平台
- macOS 15.7.4（24G517），MacBookPro18,2，Apple M1 Max，32 GB。
- 显示器 P40UG：1720×1440 @60Hz，UI Looks like 1720×1440（1x，非 HiDPI）。
- 渲染：OpenGL 4.1 Metal，Compatibility。

## 引用版本
- A 规格 research/RI-P5-A-spec-draft.md：eb91b65cf31c5ee42b2f038eb063629d839892c390e510b7bb1b79d9e5888b17。
- B 资产 research/RI-P5-assets-draft：目录树哈希 5ece5aa7622dcf39fb61b393a77ae14efc8ec34d1bb32dbfa49e11d56c9fe44b（80 个文件）。
- 产品 assets/p5：目录树哈希 c7f779adc6902b4882c2c5e9476267de5cc8e814d9031144c4f41c4b29d83ad2（92 个文件）。
- 资源登记 docs/verification/P5-resources.md：1ed363543a3c5e74e561d4508644f39cf3dce0eb2091fc16eb6ae08b5541ce99。
- B PM 复验 research/2026-10-12-P5-B-pm-recheck.md：17da95025961b99f41e71746f6197a5e30d3819480d735237e0e637c73a70d19。
- B 统筹终验 research/2026-10-12-P5-B-coordinator-final-verification.md：84467ca6c25ecdb9fabe9b3919d507cebed39cc4602ef121c1e125a6f7e77dce。
- 目录树哈希算法：在该目录内 `find . -type f ! -name .DS_Store | LC_ALL=C sort`，逐个 `shasum -a 256`，再对整个输出取 sha256。
