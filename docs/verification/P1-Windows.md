# P1 Windows补测桥（未执行）

固定当前导出、普通非提权Win11桌面。不得用原Windows Server headless代替。
产品根builds/windows/P1-validation.zip为待传包（exe/pck/本指南/hash清单），不需安装Godot。
实际设备/会话由协调者确认；本执行者没有此次远端运行证据。

1. UI桥校zip及成员hash（见P1.md），Parser不适用：此处只显式交互，不执行ps1，不改Restricted/防火墙/账号。
2. 解压到新TEMP目录；普通用户核OS/build/GPU/Elevated=False，准备新GUID save/evidence。
3. 为避免既有三连字符输入问题，用`$dd=([string][char]45)+([string][char]45)`构造全部Godot参数。首轮token为：`$dd+'log-file'`、新engine.log绝对路径、`$dd`、`$dd+'verification-dir='+新save路径`、`$dd+'verification-seconds=1800'`、`$dd+'verification-fixture'`。各token用ASCII34包裹，启动前保存Arguments及每字符码，确认双45/无headless；新ProcessStartInfo/Process、UseShellExecute=false，立即保留Handle，异步双流，等Exit非null0且真实墙钟≥1800，最终等流写日志，不能跳过采集。
4. 明确合成档5000金币/100RP/已解锁两科技，两个场地各五设施，验证参数每240秒通过普通命令移除重建G1、切换售研优先；不是自然成长/P2维修。每分钟切场显示，两场同时推进；协调者观察UI/温度/金币RP/field切换，截图仅游戏，程序1795秒另存viewport。
5. 原进程完整退出后同新测试档重开60秒，**不带verification-fixture**；核schema2、P1 format、checksum、ticks1800→1860、revision/anchor递增、两场设备与科技/优先保留、继续产能。raw envelope与P1_SAVED配对、保存日志/Exit/UTC/墙钟/新PID；不要凭返回码判视窗正常。
6. 回传本次evidence及操作者说明给协调者/GPT，脱敏个人路径；失败原始保留，不更改用户默认EnergyFactoryP0/P1档、不全杀进程。没有补证前P1 Windows保持未验证，执行者不关闭/合并。

更短首次冒烟可用同新测试档60秒确认渲染/参数，然后**另新GUID档**做正式1800秒；不可拼接多个短测为30分钟。步骤是未执行模板，具体落地路径/包hash需实际填写。
