# Issue #30 · PR #44 固定版本开发自测

GY 本机执行线 / Codex GPT-6 / 工作台回执 issue_a0c82324-5357-4a9c-9027-418b491a425b。固定 head 为 `b427c4e151afb3414b4662d3eae2945de781ce9c`，父提交为 `b38fa66fca634491e1e2c13c144bf8891953e103`。

从固定提交读取全部三页文件补丁，在父提交的对应文件上重放，并与测试工作树逐字节比较，三项均一致。pr44-fixed.zip 包含三个完整文件、相对父版本补丁、源码 SHA-256 清单、两份逐项报告、控制台日志和同版地形对照图。解压后可在父版本运行 `git apply pr44.patch` 还原。ZIP SHA-256 为 `9366dcce56394e7af1e60b4a815e3eebc2c327602a7b57cd89ddb5c63d448653`。[固定提交](https://github.com/gy9037/energy-factory/commit/b427c4e151afb3414b4662d3eae2945de781ce9c) · [完整仓库源码 ZIP](https://github.com/gy9037/energy-factory/archive/b427c4e151afb3414b4662d3eae2945de781ce9c.zip)

Godot 4.7.2 经 /usr/local/bin/godot --headless --path . --script 运行 tests/formal/ft03_ui_runner.gd 与 tests/formal/ui_r9g12_build_intent_runner.gd，各自使用独立 --scratch 和 --out。FT-03 共 208 项，206 项通过，退出码 1。T-11 输入组 57/57，覆盖空地点击、选择设备、长按移动、建造和中键平移。6 像素抖动不平移，100 像素左键拖动使原点从 −104 到 −4，选择与存档保持。T-10 两项 1920×1080 初始缩放及提示断言在原始父版本同样失败。建造意图脚本本轮 124/124，退出码 0，右键取消后无预览、无建造调用，设备与资金保持。

下一负责人为工作台，负责在 #30 回填归档路径与摘要并安排独立验收。当前环境无图形显示服务，1280×720 实窗截图、实体 Mac 触控板与独立审查待验证。ZIP 内的对照图按同版相机位置裁取地形层。离线环境缺少 collab-handoff 技能文件，交接采用项目规范第 21 节及本单分工。
