# Chrome远程桌面 INVALID_HANDLE 与离线诊断备忘

日期：2026-10-12。Codex PM按统筹追加调查；只读本地记录及官方资料，无Windows连接/命令执行/配置修改。实际模型/session工具未提供，未知。以下命令是待执行诊断，不是已取得结果。

## 结论与事实边界

**已验证（文档定义）**：Win32 ERROR_INVALID_HANDLE=6，意思是传给API的句柄无效；ERROR_ACCESS_DENIED=5为不同错误。它不直接表示恢复策略损坏、没有管理员权限或CRD安装不完整。[微软错误码](https://learn.microsoft.com/en-us/windows/win32/debug/system-error-codes--0-499-)

**用户报告，未本轮复现**：services.msc恢复页点“帮助我设置恢复操作”才报内部错误(INVALID_HANDLE)，服务运行中，非管理员控件不可操作。点击帮助不是应用恢复策略；未知具体失败组件/API。帮助查看器/MMC状态、失效服务句柄均是排查假设，没有权威证据说明此特定帮助链接错误的“常见根因”。不要包装成已知Windows bug。

服务查询、启动/停止、改变配置是不同权限。非管理员看得见状态但不能控制，与服务ACL相容，不证明安装坏；权限拒绝通常需读到实际错误5才能判定。[微软服务访问权限](https://learn.microsoft.com/en-us/windows/win32/services/service-security-and-access-rights)

**本地记录**：tasks/RI-windows-concentrated-acceptance.md:37–38记录设备注册后正在启动且重启未解决；:41–43记录重新启用与并发操作、注册步骤/PIN归属未完整确定；:47的“从未启动/账号PIN网络无问题”是执行者当时判断，随后:48用户确认自动且正在运行，覆盖“从未启动”，也不足以证明主机进程所有出站连接正常。:34管理员为另一个账号，UAC由用户本机处理。无UAC操作记录≠确定没有执行过安装提权。

**恢复配置损坏待验证**：先看sc.exe qfailure是否成功。FailureActions是崩溃后的SCM动作，不负责Google注册/网络在线握手；服务持续运行但不上线时，改“失败后重启”没有已证实的修复价值。[微软恢复动作结构](https://learn.microsoft.com/en-us/windows/win32/api/winsvc/ns-winsvc-service_failure_actionsa)

**与离线关系未知**：若只有帮助入口报错而qc/qfailure正常，优先将帮助错误与CRD离线分开；若这些查询也失败、服务二进制不存在或退出/应用崩溃日志吻合，再追服务/安装。即使服务RUNNING，内部主机、认证、网络或版本也可能异常，必须有日志/版本证明。Google官方建议检查网络、防病毒限制并更新Chrome/主机；未确认本机具体原因。[Google使用与排障](https://support.google.com/chrome/answer/1649523)

## 第一步：普通PowerShell只读（可先做，不需要点击帮助）

使用sc.exe而非sc，避免Windows PowerShell的Set-Content别名。先找实际服务名，不假定中文显示名等于注册名；预期chromoting但以结果为准。

```powershell
Get-Service | Where-Object { $_.Name -match 'chromoting' -or $_.DisplayName -match 'Chrome.*Remote|Chrome.*远程' } | Format-Table Name,DisplayName,Status
# 上面确认Name后填写，以下以chromoting为例
$crdSvc='chromoting'
sc.exe queryex $crdSvc
sc.exe qc $crdSvc
sc.exe qfailure $crdSvc
sc.exe qfailureflag $crdSvc
sc.exe sdshow $crdSvc
$crdKey="HKLM:\SYSTEM\CurrentControlSet\Services\$crdSvc"
Get-ItemProperty $crdKey | Select-Object ImagePath,Start,ObjectName,Type,ErrorControl,DelayedAutoStart,@{n='FailureActionsBytes';e={if ($null -eq $_.FailureActions) {'absent'} else {$_.FailureActions.Length}}},FailureActionsOnNonCrashFailures
Get-CimInstance Win32_Service -Filter "Name='$crdSvc'" | Select-Object Name,State,StartMode,ProcessId,ExitCode,ServiceSpecificExitCode,StartName
```

保留每条完整结果/时间与错误号。某查询ACCESS_DENIED则由本机管理员在提权PowerShell重复**同一只读命令**，不要先改ACL。FailureActions不存在或长度0未必损坏，也可能未配置；二进制长度不是有效性证明。sdshow只读，不用sdset。

从qc/ImagePath确认实际可执行文件路径（带引号路径须手工正确截取，不把参数当路径），检查存在、版本、签名：

```powershell
# 在本机替换为qc中实际exe路径
$crdExe='C:\实际路径\remoting_host.exe'
Test-Path -LiteralPath $crdExe
(Get-Item -LiteralPath $crdExe).VersionInfo | Select-Object FileVersion,ProductVersion
Get-AuthenticodeSignature -LiteralPath $crdExe | Select-Object Status,StatusMessage
$crdSvcInfo=Get-CimInstance Win32_Service -Filter "Name='$crdSvc'"
if ($crdSvcInfo.ProcessId -gt 0) { Get-Process -Id $crdSvcInfo.ProcessId | Select-Object Id,ProcessName,StartTime }
Get-WinEvent -FilterHashtable @{LogName='System';ProviderName='Service Control Manager';StartTime=(Get-Date).AddHours(-4)} -MaxEvents 50 | Select-Object TimeCreated,Id,LevelDisplayName,Message
Get-WinEvent -FilterHashtable @{LogName='Application';StartTime=(Get-Date).AddHours(-4);Id=1000,1001} -MaxEvents 30 | Select-Object TimeCreated,Id,Message
```

事件/签名查询若受限，记录后由管理员只读复查。只回收与CRD及同一故障时段有关的事件，分享前去个人信息。不要读取/上传host.json、OAuth令牌、私钥、PIN或完整服务注册表导出；注册成功不需要用泄露配置来证明。未知道本机主机日志路径，可先在事件查看器观察；不编造通用日志位置。

## 第二步：按结果采取最小修复

1. **qc/qfailure成功，仅帮助报错**：关闭该属性页和services.msc，重新打开，直接查看恢复参数，不再点帮助链接。必要时本机管理员“以管理员身份运行”services.msc对照；若帮助仍报错而查询成功，作为帮助/MMC独立问题记录，先处理CRD上线。无需修改FailureActions或注册表。
2. **普通查询拒绝，提权查询成功；服务持续RUNNING**：这是权限边界。管理员/UAC由用户物理操作，不给game-test长期管理员/服务ACL权限；随后检查事件、二进制版本、正确Google账号/设备注册及网络。不要反复卸载或声称权限就是离线根因。
3. **服务停了或日志显示异常退出**：先保留日志；经统筹安排无人并发窗口，本机管理员执行`Restart-Service -Name chromoting`（必须以实际服务名替换），然后`sc.exe queryex chromoting`，再由Windows/Mac刷新/access观察是否在线。重启会中断远程通道，必须本机在场且另有恢复方式；它是状态变更，需要管理员/UAC，不由本调查自动执行。
4. **qfailure在提权后仍失败，或ImagePath目标缺失/安装明显异常**：先保留错误、版本及相关事件；管理员通过“设置→应用”卸载Chrome Remote Desktop Host，再从官方https://remotedesktop.google.com/access重新下载主机安装器，完成UAC并在正确Google账号下重新启用、设置PIN。重装的是Host，不是先重装Chrome；会撤销/重建远程入口，需本机用户同意并操作。不要手删服务键或猜测重写FailureActions；没有证据时不做这一分支。
5. **服务与安装正常但离线**：检查Chrome/Host更新、Windows时间是否正确、Google页面是否可访问、现有VPN/代理/安全软件策略；能开网页不证明所有主机通信可用。若需网络对照，可经用户同意改用其已有热点做一次对照。不要关闭Windows防火墙/杀毒、不开放入站端口、不购买服务。具体允许规则必须等日志证据后单独提出。若发现具体版本问题，再核官方记录，不凭相似论坛帖做降级。

恢复动作页不用于证明上线；“服务运行”也不等于上线。成功标准：Windows及Mac/access都显示在线，授权后Mac实际连接并操作一次，退出后能再次连接；支持共享与远程访问分开记录。观察稳定性时注明实际时长，不能凭瞬时在线认定长跑通道已可靠。

## 本轮交接

v9风格稿已优先交付。本调查完成的是证据分层+诊断/修复阶梯，不是Windows修复结果；sc查询、事件、版本均尚未执行。下一步统筹先让用户在普通PowerShell执行第一组短只读命令，再按实际错误决定是否需本机管理员。优先获取qc/qfailure/queryex，避免重复全轮注册/重装。任何远程控制仍遵守逐次用户确认、无并发、UAC本机处理。
