# 2026-10-29 macOS 可测试构建（ba0d867c）

用户 2026-10-29 要求“尽快拿到可以测试体验的正式版内容”，并授权统筹决定是否合并。统筹决定：**不合 main、不 push**；从已 accepted-limited 的 `ba0d867c` 直接导出 macOS 构建，作为可测试候选。合并范围见 `decisions/2026-10-29-ft0405-lane-merge-scope.md`。

## 2026-10-29 10:07 重建：修复 UI 美术缺失

09:59 的首个包在运行日志出现 `UI art SVG failed: icon-save@100` / `buffer_size == 0`：`ui_art.gd` 用 `FileAccess.get_file_as_string("res://.../efui-*.svg")` 读取 raw SVG，但导出包只带导入纹理，raw SVG 源不在 PCK，图标/面板样式缺失，画面会乱。修复分两步（新分支 `fix/export-include-ui-svg`，父 `ba0d867c`）：

- `e01f9de2`：`export_presets.cfg` 的 macOS/Windows `include_filter` 加 `*.svg,*.png`，让导出带上 raw UI 资源。
- `3efd9d9f`：`src/formal/ui/ui_art.gd` 在 raw SVG 读空时回退到 `load("res://.../efui-*.svg")` 的导入纹理，保证导出环境也能显示；编辑器路径仍按 UI 缩放栅格化。
- 重建源 `P/builds/formal-f1/3efd9d9f/source/`，导出 `P/builds/formal-f1/3efd9d9f/macos/EnergyFactoryFormalF1.zip`。
- 新 ZIP SHA256 `5cbc19cf4293e001a7070a70364f79d378b221086c6991e4bd7cdc33a378ed91`；App 可执行文件 SHA256 `e40ad36a744cdaef2dd9684bc77fbcd3bbb0df5d8ad0942db47b4bd0a887cd2d`。
- 启动重建包后日志不再出现 `UI art SVG failed`/`missing`；窗口可见建造菜单图标、资源栏、地图与教程层。修复包已替换到 `R/release/2026-10-29_formal_test/`。
- 这不是 FT-04/05/FT-06/M2 的重新验收；只是让测试构建可用。`fix/export-include-ui-svg` 仍是候选修复分支，未合入 UI/lane、未 push/PR/merge。

## 构建身份（09:59 首包，已被 10:07 重建取代）

- 分支：`feature/ft0405-lane-closeout`，HEAD `ba0d867cd4eed27b2da0db4678c813df1a9233ec`（父 `677747b7`；`feature/ui-remainder-integration` 已本地 fast-forward 到同一 SHA）。
- 产品范围：当前正式测试主线；无新增产品改动。构建源为最小快照，含 `project.godot`、`export_presets.cfg`、`formal_main.tscn`、`src/formal`、`assets/formal`、`content/formal-f1-content-1.0.0`；不含 `docs/`、`tests/`、`builds/`、`.tools/`、`assets/p5/`。
- 引擎：Godot `4.7.2.stable.official.ed1daf0bf`，macOS 模板 `.tools/export-templates/templates/macos.zip`。
- 快照：`P/builds/formal-f1/ba0d867c/source/`（10MB、1,761 文件；`.tools` 为指向产品根的符号链接）。
- 导出命令：
  ```bash
  .tools/godot-macos/Godot.app/Contents/MacOS/Godot --headless \
    --path P/builds/formal-f1/ba0d867c/source \
    --export-release "macOS" P/builds/formal-f1/ba0d867c/macos/EnergyFactoryFormalF1.zip
  ```

## 产物

- 用户交付目录：`R/release/2026-10-29_formal_test/`
  - `Energy Factory Formal Test.app`（172MB，macOS universal arm64+x86_64，ad-hoc 签名，未公证）
  - `EnergyFactoryFormalF1.zip`（65MB）
  - `README.md`（启动/存档/范围/反馈）
- 构建目录：`P/builds/formal-f1/ba0d867c/macos/`（含 unzipped，gitignored）
- ZIP SHA256：`ce11adacb89c501b3297df432acb6685b78446f9b371b0a367e108b240d45c8e`
- App 可执行文件 SHA256：`26eeb98c0c0def7e6723380f9d7089516b0957322bbe1c07ffaa12a8a539d1fc`
- 版本：`CFBundleShortVersionString` 0.1.0；bundle id `org.energylab.energyfactory.formaltest`。

## 过程说明

- 直接从完整 r2 工作树导出时，Godot 首次扫描 40 万+ `docs/verification/evidence` 文件，10 分钟超时且无产物；随后改用最小源快照，导出在数分钟内成功（rc=0）。
- 导出为 `--export-release`，使用 preset `macOS`；`export_filter=all_resources`，保留 content JSON 的 include_filter；docs/tests/builds 等按 preset 排除。
- 没有修改任何产品文件、测试、证据或分支提交；`builds/` 为 gitignore，不入库。

## 冒烟验证

- 2026-10-29 09:59 通过 `open` 启动 `Energy Factory Formal Test.app`，进程 PID 9557。
- 系统截图 `/tmp/ef_smoke.png` 实际查看：游戏窗口标题 `Energy Factory Formal Test`，可见主界面、地图/建造菜单、教程/帮助覆盖层与资源栏；无崩溃/错误弹窗。
- 游戏写入 `~/Library/Application Support/EnergyFactoryFormalF1/world-1.json`、`world-2.json`（09:59），说明保存路径可用。
- 截图包含桌面其他窗口，未归档到仓库；只记录查看事实。
- 未做长时间运行、首次玩家理解、Windows/native、性能或完整 M2 验收；冒烟不等于正式验收。

## 未验 / 风险

- 这是 macOS 测试构建，不是正式发行包；未公证，首次打开如遇 Gatekeeper 拦截需右键打开（本地构建通常无 quarantine）。
- 存档目录可能包含旧测试存档；用户可选择保留或重开。
- UI/美术/FT-04/05 lane 均为 accepted-limited 范围；Windows、首次玩家、性能、全量旧证据 rehash 未验。
- `main` 未合并、远端未 push；构建不代表 main 状态。

## 下一步

1. 用户直接试玩并反馈（操作步骤/期望/实际/截图/日志）。
2. 如需 Windows 测试包，可用同一快照和 Windows preset 导出（需确认目标机器与验收范围）。
3. 根据反馈决定是否补产品切片；M2 打包、Windows/native、首次玩家、性能仍按原门禁另行推进。
