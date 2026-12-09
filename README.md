# 能源工厂（临时名）

## 2026-11-12 协作接手快照

> 当前按用户要求仅同步协作必要资料。代码、设计稿、决定、任务与报告已在此分支；全量截图/运行日志保留本地，已停止上传。开始协作不依赖完整证据归档；需要定点视觉复验时按问题补充图片。

**先读 [Agent 接手入口](docs/collaboration/START-HERE.md)。** 当前产品源码来自 `a465e382`（R9g14 第十批），仍为 review / needs-fix；下方 P0/P1 描述仅为历史。当前入口场景为 `formal_main.tscn`。

- [当前状态](PROJECT.md) · [待办与接手顺序](docs/collaboration/START-HERE.md) · [设计稿导航](docs/collaboration/DESIGN.md)
- [同步范围与旧路径换算](docs/collaboration/SYNC-SCOPE.md) · [逐文件来源](docs/collaboration/snapshot-manifest.json)
- 分支：`handoff/2026-11-12-agent-collaboration`；独立协作快照，未合并 main，未发布。
- Godot 版本/来源见 `docs/dependencies.md`；安装后在本仓库运行 `godot --editor --path .` 导入资源，再 `godot --path .`。默认正式测试存档目录为 `EnergyFactoryFormalF1`，验证请依任务使用隔离存档。
- 设计预览：`python3 -m http.server 8795 --bind 127.0.0.1`，打开 `/docs/collaboration/design-gallery.html`。

## 历史入口（截至原 P1 阶段）

## 当前P1分支
P0已按用户批准由协调者合并；当前P1双场地/六类建筑、售研储能、共享科技/独立等级、正交共享散热、超温与暂停残热。点击空格建造，点设备选择；选择类型后可升级，场地按钮切视图不停止另一场地。参数仍候选，维修/救助在P2，P3离线尚未实现。P1独立`EnergyFactoryP1`存档/schema2，不自动读旧P0档。

运行同下方Godot命令（现入口p1.tscn）。P1测试：`Godot --headless --path . --script tests/p1_runner.gd`；P0原测试继续可用。最终Mac30分钟与恢复通过，Windows新版本仅导出，见[报告](docs/verification/P1.md)和[Windows桥](docs/verification/P1-Windows.md)。后文P0描述保留为历史切片。

独立开发的能源工厂布局与放置游戏，优先Steam Windows/macOS，移动小游戏后续。2026-10-07用户正式立项，当前仅P0。此分支已实现单机生产/自动售电与独立本地存档；Mac导出包5分钟及完整退出/强退恢复通过，Windows仅导出未实际运行，P0未整体验收。

当前状态见[PROJECT.md](PROJECT.md)，执行入口见[AGENTS.md](AGENTS.md)。私有仓库采用[已批准人工门禁](docs/decisions/DR-001-private-manual-gates.md)，未启用服务端保护；执行者不合并。无原版代码/资源/存档。

## 运行与测试
工具版本与官方hash见[依赖来源](docs/dependencies.md)，工具放`.tools/`且不提交。需Godot标准版4.7.2和同版模板；本项目用自定义模板路径，不更改系统安装。
```sh
.tools/godot-macos/Godot.app/Contents/MacOS/Godot --path .
.tools/godot-macos/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/p0_runner.gd
```
启动后点击Build generator，花40获得每秒4能量，自动售3能量得3金币，其余储存。15秒自动保存/建造与退出保存。P0不补离线收益，不包含热/科研/两场地。
保存目录默认macOS `~/Library/Application Support/EnergyFactoryP0`、Windows `%APPDATA%/EnergyFactoryP0`，与原版localStorage无关。非法/未来档不静默清除；保存失败停止继续模拟并显示错误，可重试保存。校验和仅检损坏，不是防作弊认证。
完整[验证报告](docs/verification/D001.md)含复现、日志、截图和Windows缺项；[任务](docs/tasks/D001.md)、[需求快照](docs/requirements.md)。
