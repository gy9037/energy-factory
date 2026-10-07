# Windows P0验证包操作指南（未执行）

仅D001 Windows标准用户验证；不安装Godot、管理员组件或依赖，不改原云服务器、网络、账号或默认用户存档。协调者提供测试资源，当前未确认，不重复访谈。此脚本仅在Mac静态核查，**未声称PowerShell解析/Windows运行通过**。

## 包与前置
当前本地忽略产物 `builds/windows-validation/D001-Windows-P0-exitcode-r3.zip` 包含既有导出
`EnergyFactory.exe`、`EnergyFactory.pck`、`verify_windows.ps1`、本指南及hash清单。
因同轮postrename内部测试注入新增，已重新双OS导出；本包使用当前导出（尚未Windows运行），不混用旧五分钟证据的pck：
- exe `5543ab4b6fb453c5dbe7f4effa0aad7f1cc06d73c12e8436adfc9fb266ac34ee`
- pck `275b2dd7ed890555a52382f04c46376a7375bdba4dad962aff4bcd25516388c7`

普通桌面Windows用户解压到自己可写目录，不能“以管理员身份运行”。若SmartScreen/执行策略阻止，记录原提示交协调者，不关闭安全软件、不绕过ExecutionPolicy、不安装或付费。本包为内部未签名调试版，不是公开发行品。

## 脚本流程

2026-10-07仅修采集脚本：原Start-Process/Refresh读ExitCode可能为空，现使用直接Diagnostics.Process，启动即保留Handle，异步收stdout/stderr，读非null退出码后才Dispose。此方法已在独立Server重开脚本实际取得退出0，但本标准用户脚本本身仍未Windows解析/运行，不能迁移声称通过。管理员拒绝、临时档、GUI300秒/完整关闭重开60秒保持不变。

旧包`D001-Windows-P0.zip` SHA256 `b26b2b304e18b317d03ef60d1a939bdb670aec11c1e9124bcdca83b06a6aed8d`是服务器实际使用的历史包，保留不覆盖；r2中间包SHA256 `e3d454cd9149ae1ad90a23dabb3e5a299ef01f13c773870d1b96d57fd6ede0a2`亦保留。当前r3修正finally采集竞态：确认进程退出后显式等待每一路流最多30秒、获取内容并写日志，任何流错误单列capture-errors.json且最终failed，不能缺日志passed。r3包hash见`docs/verification/evidence/windows-package-exitcode-r3-check.json`。所有包exe/pck都是固定a8f4c2a导出，更新的只是验证脚本/指南/清单，不重建游戏。r3仍只经Mac静态检查，未PowerShell/Windows实测。
在解压目录打开普通PowerShell，执行 `./verify_windows.ps1`。先可用Parser只解析：
```powershell
$t=$null;$e=$null
$null=[System.Management.Automation.Language.Parser]::ParseFile((Join-Path $pwd 'verify_windows.ps1'),[ref]$t,[ref]$e)
$e | Select-Object ErrorId,Message
```
有错误先停；不要把Mac静态检查等同解析通过。脚本会拒绝提权令牌、核exe/pck哈希，创建唯一`%TEMP%/energy-factory-p0-<GUID>/save`及evidence；通过验证参数指定该目录，不读写`%APPDATA%/EnergyFactoryP0`。未启动默认存档路径。

启动真实GUI，无headless/快进。首轮300模拟秒，验证参数触发与UI按钮相同的Build回调；这不是人手点击证据。正常观察窗口、不重复建造或提早关闭；第295秒保存游戏视口截图，仅游戏画面。程序保存并完整退出，脚本等2秒以同一临时档重启再运行60秒，退出后核状态/checksum与运行时间。超时仅停止脚本自己启动的进程，不按进程名全杀。

预期：首轮ticks300/coins960/energy300/sold900；重开后360/1140/360/1080，built均true。OS/build/架构和GPU/driver只取必要字段，无序列号/账户/token。两轮各保留stdout/stderr/engine日志、完整保存快照/锚、退出码/墙钟秒；缺窗口或错误即失败，不以生成exe当通过。

## 回传与人工观察
确认窗口确实可见、信息未遮挡、关闭重开为两个进程且继续增长；将观察写入`operator-notes.txt`，包括实际OS/操作时间/异常。不额外要求P1功能。默认自动截图若失败，可仅截游戏窗口并如实记录；不要发整个个人桌面。

回传唯一临时目录内`evidence/`（可压zip）即可，无需默认存档/个人文件。先检查日志中个人路径并脱敏；不要改资金/时间/hash数据。出错也保留result.json与日志，不重复覆盖旧证据。协调者审核后才判断Windows验收/P0状态；脚本passed不代表独立审查或自动关闭Issue。

本轮不复跑Mac五分钟；当前源码仅补内部故障注入并重新导出，Mac短退出/恢复另有证据，旧五分钟只覆盖旧源码。完成后测试者可自行删除本次唯一临时目录和解压包；不删除其他energy-factory目录或默认用户档。
