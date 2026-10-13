# 显式交互Process命令参考

先完成03预检，保留变量`$efManifest/$efPackage/$efRoot/$efZipHash`。以下代码只复制为普通PowerShell交互命令/函数定义，不保存/执行ps1、不改策略。本轮未在Windows执行；W1冒烟是实际验证此文档命令和程序渲染的第一步。若输入被截断/命令失败，核文本并停止，不删守卫。

此参考将已验证桥的双ASCII45/Handle/异步双流/独立档/Exit非null/单调墙钟等条件合并为可复用命令；不是包内工具或自动游戏驱动。函数启动后返回，agent可以另看窗口/记录动作，按退出/超时条件收尾。

## 1. 定义一次：目录、启动、采集与envelope读取

```powershell
function Assert-EFCase {
  param($Case)
  $efBase=[IO.Path]::GetFullPath($efRoot).TrimEnd('\')
  $efCaseRoot=[IO.Path]::GetFullPath($Case.Root).TrimEnd('\')
  if($Case.Stage -notin @('P1','P2','P3','P4')){throw 'Unknown stage'}
  $efExpectedParent=Join-Path $efBase $Case.Stage
  if((Split-Path $efCaseRoot -Parent) -ine $efExpectedParent -or (Split-Path $efCaseRoot -Leaf) -notmatch '^[a-z0-9-]+-[0-9a-f]{32}$'){throw 'Case must be this run GUID directory'}
  if($Case.Save -ine (Join-Path $efCaseRoot 'save') -or $Case.Evidence -ine (Join-Path $efCaseRoot 'evidence')){throw 'Case paths changed'}
  foreach($efPath in @($Case.Save,$Case.Evidence,$Case.Exchange)){
    $efCheck=[IO.Path]::GetFullPath($efPath)
    if(-not $efCheck.StartsWith($efCaseRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Path escapes case'}
    while($efCheck.Length -ge $efBase.Length){
      $efItem=Get-Item -LiteralPath $efCheck
      if(-not $efItem.PSIsContainer -or ($efItem.Attributes -band [IO.FileAttributes]::ReparsePoint)){throw 'Missing directory or reparse point'}
      if($efCheck -ieq $efBase){break}
      $efCheck=Split-Path $efCheck -Parent
    }
  }
}
function New-EFCase {
  param([ValidateSet('P1','P2','P3','P4')][string]$Stage,[ValidatePattern('^[a-z0-9-]+$')][string]$Name)
  $efStageRoot=Join-Path $efRoot $Stage
  if(-not (Test-Path -LiteralPath $efStageRoot)){New-Item -ItemType Directory -Path $efStageRoot | Out-Null}
  $efCaseRoot=Join-Path $efStageRoot ($Name+'-'+[Guid]::NewGuid().ToString('N'))
  if(Test-Path -LiteralPath $efCaseRoot){throw 'Existing case refused'}
  New-Item -ItemType Directory -Path $efCaseRoot | Out-Null
  $efCase=[pscustomobject]@{Stage=$Stage;Name=$Name;Root=$efCaseRoot;Save=(Join-Path $efCaseRoot 'save');Evidence=(Join-Path $efCaseRoot 'evidence');Exchange=(Join-Path $efCaseRoot 'exchange')}
  New-Item -ItemType Directory -Path $efCase.Save,$efCase.Evidence,$efCase.Exchange | Out-Null
  Assert-EFCase $efCase
  $efCase
}
function Start-EFPhase {
  param($Case,[ValidatePattern('^[a-z0-9-]+$')][string]$Phase,[int]$Seconds,[switch]$Fixture,[switch]$Manual)
  Assert-EFCase $Case
  if($Seconds -lt 10 -or $Seconds -gt 90000){throw 'Invalid requested duration'}
  if($Manual -and -not $Phase.StartsWith('manual-')){throw 'Early exit allowed only for named manual short cases'}
  $efId=[Security.Principal.WindowsIdentity]::GetCurrent()
  $efPr=New-Object Security.Principal.WindowsPrincipal($efId)
  if($efId.IsSystem -or $efPr.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) -or -not [Environment]::UserInteractive -or $efId.Name -ine 'Yong\game-test'){throw 'Identity/elevation changed'}
  $efMeta=$efManifest.runtime.PSObject.Properties[$Case.Stage].Value
  if($Fixture -and (-not $efMeta.supports_fixture -or (Test-Path -LiteralPath (Join-Path $Case.Save 'save.json')))){throw 'Fixture requires fresh P1/P2 case'}
  if($Phase -eq 'reopen-sixty' -and ($Fixture -or -not (Test-Path -LiteralPath (Join-Path $Case.Save 'save.json')))){throw 'Reopen requires same saved case without fixture'}
  $efExe=Join-Path $efPackage $efMeta.exe;$efPck=Join-Path $efPackage $efMeta.pck
  $efExeHash=(Get-FileHash -LiteralPath $efExe -Algorithm SHA256).Hash.ToLowerInvariant()
  $efPckHash=(Get-FileHash -LiteralPath $efPck -Algorithm SHA256).Hash.ToLowerInvariant()
  if($efExeHash -cne $efManifest.members.PSObject.Properties[$efMeta.exe].Value -or $efPckHash -cne $efManifest.members.PSObject.Properties[$efMeta.pck].Value){throw 'Executable/PCK mismatch'}
  $efResultPath=Join-Path $Case.Evidence ($Phase+'-result.json')
  $efArgvPath=Join-Path $Case.Evidence ($Phase+'-argv.json')
  if((Test-Path -LiteralPath $efResultPath) -or (Test-Path -LiteralPath $efArgvPath)){throw 'Attempt already exists; preserve it'}
  $efEngine=Join-Path $Case.Evidence ($Phase+'-engine.log')
  $efDash=([string][char]45)+([string][char]45);$efQuote=[string][char]34
  $efTokens=@(($efDash+'log-file'),$efEngine,$efDash,($efDash+'verification-dir='+$Case.Save),($efDash+'verification-seconds='+$Seconds))
  if($Fixture){$efTokens+=($efDash+'verification-fixture')}
  foreach($efIndex in @(0,2,3,4)){
    $efToken=$efTokens[$efIndex]
    if($efToken.Length -lt 2 -or $efToken[0] -ne [char]45 -or $efToken[1] -ne [char]45 -or ($efToken.Length -gt 2 -and $efToken[2] -eq [char]45)){throw 'Corrupted option prefix'}
  }
  if($efTokens[2] -cne $efDash -or $efTokens[3] -cne ($efDash+'verification-dir='+$Case.Save)){throw 'User delimiter/save token changed'}
  $efArguments=($efTokens | ForEach-Object {
    if($_.Contains($efQuote) -or $_.EndsWith('\')){throw 'Unsafe token quoting'}
    $efQuote+$_+$efQuote
  }) -join ' '
  if($efArguments.Contains($efDash+[char]45) -or $efArguments -match 'headless' -or [regex]::Matches($efArguments,'verification-dir=').Count -ne 1){throw 'Unsafe final arguments'}
  [ordered]@{tokens=$efTokens;arguments=$efArguments;codes=@($efArguments.ToCharArray() | ForEach-Object {[int]$_});save=$Case.Save;fixture=[bool]$Fixture;manual=[bool]$Manual;scriptFileExecuted=$false} | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $efArgvPath -Encoding UTF8
  $efOS=Get-CimInstance Win32_OperatingSystem
  [ordered]@{utc=(Get-Date).ToUniversalTime().ToString('o');user=$efId.Name;elevated=$false;isSystem=$false;interactive=$true;sessionId=(Get-Process -Id $PID).SessionId;os=$efOS.Caption;version=$efOS.Version;gpu=@(Get-CimInstance Win32_VideoController | Select-Object Name,DriverVersion);exeHash=$efExeHash;pckHash=$efPckHash;zipHash=$efZipHash;save=$Case.Save;scriptFileExecuted=$false} | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $Case.Evidence ($Phase+'-environment.json')) -Encoding UTF8
  $efInfo=New-Object Diagnostics.ProcessStartInfo
  $efInfo.FileName=$efExe;$efInfo.WorkingDirectory=Split-Path $efExe -Parent;$efInfo.Arguments=$efArguments
  $efInfo.UseShellExecute=$false;$efInfo.RedirectStandardOutput=$true;$efInfo.RedirectStandardError=$true
  $efProc=New-Object Diagnostics.Process;$efProc.StartInfo=$efInfo
  $efRecord=[ordered]@{stage=$Case.Stage;case=$Case.Name;phase=$Phase;source_sha=$efMeta.source_sha;report_sha=$efMeta.report_sha;zip_sha=$efZipHash;exe_sha=$efExeHash;pck_sha=$efPckHash;save=$Case.Save;arguments=$efArguments;fixture=[bool]$Fixture;manual=[bool]$Manual;requestedSeconds=$Seconds;utcStart=(Get-Date).ToUniversalTime().ToString('o');utcEnd=$null;wallSeconds=$null;exitCode=$null;pid=$null;result='not-started';scriptFileExecuted=$false}
  $efWatch=[Diagnostics.Stopwatch]::StartNew()
  try {
    if($efProc.StartInfo.Arguments -cne $efArguments){throw 'StartInfo changed'}
    if(-not $efProc.Start()){throw 'Process start failed'}
    $efHandle=$efProc.Handle
    $efRecord.pid=$efProc.Id;$efRecord.result='running'
    $efStdout=$efProc.StandardOutput.ReadToEndAsync();$efStderr=$efProc.StandardError.ReadToEndAsync()
  } catch {
    $efRecord.result='start-failed';$efRecord.error=$_.Exception.Message
    if($null -ne $efRecord.pid){try{if(-not $efProc.HasExited){$efProc.Kill()};$efProc.WaitForExit()}catch{}}
    $efWatch.Stop();$efRecord.utcEnd=(Get-Date).ToUniversalTime().ToString('o');$efRecord.wallSeconds=$efWatch.Elapsed.TotalSeconds
    $efRecord | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $efResultPath -Encoding UTF8
    $efProc.Dispose();throw
  }
  $efRecord | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $Case.Evidence ($Phase+'-launch.json')) -Encoding UTF8
  [pscustomobject]@{Case=$Case;Phase=$Phase;Seconds=$Seconds;Manual=[bool]$Manual;Process=$efProc;Handle=$efHandle;Stdout=$efStdout;Stderr=$efStderr;Watch=$efWatch;Record=$efRecord;ResultPath=$efResultPath}
}
function Complete-EFPhase {
  param($Run)
  Assert-EFCase $Run.Case
  if(Test-Path -LiteralPath $Run.ResultPath){throw 'Already collected; preserve result'}
  $efTimeout=$false
  if(-not $Run.Process.HasExited){
    if($Run.Watch.Elapsed.TotalSeconds -lt ($Run.Seconds+120)){throw 'Still running; observe GUI and collect later'}
    $efTimeout=$true;$Run.Process.Kill()
  }
  $Run.Process.WaitForExit();$Run.Watch.Stop()
  $efRec=$Run.Record;$efRec.exitCode=$Run.Process.ExitCode
  $efRec.processStartUtc=$Run.Process.StartTime.ToUniversalTime().ToString('o');$efRec.processExitUtc=$Run.Process.ExitTime.ToUniversalTime().ToString('o')
  $efRec.wallSeconds=($Run.Process.ExitTime.ToUniversalTime()-$Run.Process.StartTime.ToUniversalTime()).TotalSeconds
  $efRec.monotonicObservedSeconds=$Run.Watch.Elapsed.TotalSeconds;$efRec.utcEnd=(Get-Date).ToUniversalTime().ToString('o')
  $efCaptureErrors=@()
  foreach($efStream in @(@{task=$Run.Stdout;suffix='stdout.log'},@{task=$Run.Stderr;suffix='stderr.log'})){
    try {
      if(-not $efStream.task.Wait(30000)){throw 'Stream collection timed out'}
      [IO.File]::WriteAllText((Join-Path $Run.Case.Evidence ($Run.Phase+'-'+$efStream.suffix)),$efStream.task.GetAwaiter().GetResult())
    } catch {$efCaptureErrors+=$_.Exception.Message}
  }
  foreach($efName in @('save.json','backup.json','pending.json','p1-viewport.png','p2-viewport.png','viewport.png')){
    $efFile=Join-Path $Run.Case.Save $efName
    if(Test-Path -LiteralPath $efFile){
      try {Copy-Item -LiteralPath $efFile -Destination (Join-Path $Run.Case.Evidence ($Run.Phase+'-'+$efName))}catch{$efCaptureErrors+=$_.Exception.Message}
    }
  }
  $efRec.saveFiles=@(Get-ChildItem -LiteralPath $Run.Case.Save -File | ForEach-Object {[pscustomobject]@{name=$_.Name;bytes=$_.Length;lastWriteUtc=$_.LastWriteTimeUtc.ToString('o');sha256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant()}})
  $efRec.result='process-complete-awaiting-state-check'
  if($efTimeout -or $null -eq $efRec.exitCode -or $efRec.exitCode -ne 0 -or $efRec.wallSeconds -lt 0 -or (-not $Run.Manual -and ($efRec.wallSeconds -lt $Run.Seconds -or $efRec.monotonicObservedSeconds -lt $Run.Seconds)) -or $efCaptureErrors.Count){$efRec.result='failed';$efRec.timeout=$efTimeout;$efRec.captureErrors=$efCaptureErrors}
  $efRec | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $Run.ResultPath -Encoding UTF8
  $Run.Process.Dispose()
  if($efRec.result -eq 'failed'){throw ('Preserve failed run: '+$Run.Case.Evidence)}
  [pscustomobject]$efRec
}
function Read-EFEnvelope {
  param($Case,[ValidateSet('save.json','backup.json','pending.json')][string]$Name='save.json')
  Assert-EFCase $Case
  $efEnvelope=Get-Content -LiteralPath (Join-Path $Case.Save $Name) -Raw -Encoding UTF8 | ConvertFrom-Json
  if($efEnvelope.payload -isnot [string]){throw 'Envelope payload is not string'}
  $efHasher=[Security.Cryptography.SHA256]::Create()
  try {$efChecksum=([BitConverter]::ToString($efHasher.ComputeHash([Text.Encoding]::UTF8.GetBytes($efEnvelope.payload)))).Replace('-','').ToLowerInvariant()}finally{$efHasher.Dispose()}
  if($efChecksum -cne $efEnvelope.checksum){throw 'Checksum mismatch'}
  $efData=$efEnvelope.payload | ConvertFrom-Json
  $efMeta=$efManifest.runtime.PSObject.Properties[$Case.Stage].Value
  if($efData.format -cne $efMeta.format -or $efData.schema -ne $efMeta.schema -or ($null -ne $efMeta.rules -and $efData.rules -cne $efMeta.rules)){throw 'Format/schema/rules mismatch'}
  $efData
}
```

定义结束后只读确认：`Get-Command Assert-EFCase,New-EFCase,Start-EFPhase,Complete-EFPhase,Read-EFEnvelope | Select-Object Name,CommandType`；保存函数实际定义和SHA256到本轮证据，防输入不完整，不能把Mac文档静态检查当Windows执行通过。若使用agent shell执行工具，确认它调用普通用户会话且能观察同一GUI；不使用隐藏SYSTEM任务或headless。

## 2. 非阻塞使用方式与收尾

```powershell
$efSmoke=New-EFCase P1 smoke
$efSmokePhase=Start-EFPhase $efSmoke smoke 60 -Fixture
# 启动后立即返回：实际观察窗口并保存至少一张带UTC/PID的截图。
$efSmokePhase.Record.pid
# 巡查时读取自身进程状态/墙钟；每<=3分钟记录一次，不用长阻塞Sleep。
$efSmokePhase.Process.HasExited
$efSmokePhase.Watch.Elapsed.TotalSeconds
# 只在自然退出或超时之后采集；尚在运行会拒绝，不会误杀其他进程。
Complete-EFPhase $efSmokePhase
$efSmokeData=Read-EFEnvelope $efSmoke save.json
$efSmokeData.state.ticks
```

Complete输出仍为awaiting-state-check。对照W判据写`<phase>-state-check.json`、日志/截图和动作结果后，才可汇总pass。记录源码SHA、包/输入hash、revision/anchor单位；保存副本文件名实际为`<phase>-save.json`等，汇报中可以使用这些名字，不需改raw字节。

P2人工短场景示例：`$efManualCase=New-EFCase P2 normal-repair`；`$efManualRun=Start-EFPhase $efManualCase manual-normal-repair 900 -Manual`。完成实际动作后点游戏“保存退出”，Complete允许早退，判据是实际动作及持久化，不把它算作900秒稳定性。

长跑进程意外退出，照常Complete回收失败；只在该Process尚运行且超过N+120时结束它。时长硬判同时核实际Process.StartTime/ExitTime间隔与Stopwatch观测跨度；Stopwatch到采集才停、只是观测上界，另记monotonicObservedSeconds，不把延迟采集冒充持续GUI。若系统钟跳变、进程起止时间不可读或界面长时间不可见，留下异常/范围限制，不能只用较大的Stopwatch通过。24h关闭间隔依据实际退出/下次启动UTC及末checkpoint，另记录等待开始时间，不依据采集耗时。

## 3. 文件占用与注入的隔离边界

仅对**已经生成有效save并封存原件/hash的GUID测试档**执行。准备文件占用场景时保留`$efP3LockCase=New-EFCase P3 file-lock`的实际对象，先按Start/Complete/Read生成并核有效档，再启动同case的人工短运行。以下在持有该对象、`$efRoot`和函数定义的原普通PowerShell执行；Start本身非阻塞，可同时由agent观察同一GUI。对象未就绪停止，锁路径只从本case推导，不输入任意绝对路径或默认档：

```powershell
if($null -eq $efP3LockCase){throw 'Retain the actual prepared P3 file-lock case'}
Assert-EFCase $efP3LockCase
if($efP3LockCase.Stage -cne 'P3'){throw 'Requires the prepared P3 case'}
$efLockPath=Join-Path $efP3LockCase.Save 'save.json'
if(-not (Test-Path -LiteralPath $efLockPath -PathType Leaf)){throw 'Missing sealed save; no lock'}
$efLockHandle=[IO.File]::Open($efLockPath,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::None)
# 保持该句柄，另一会话让游戏保存；留风险/旧字节/revision证据。
# 故障观察完成即释放。异常收尾也必须释放此句柄。
$efLockHandle.Dispose()
```

锁定成功本身不等于游戏写失败；如果Windows允许目标替换，就记录该方法未形成故障。锁期间某些hash读取也会被拒，应使用锁前封存hash/原件，释放后复核，不放宽共享模式来凑证据。

损坏/未来版本测试只在完整退出后复制到新GUID，再改那个副本。原版/默认/其他阶段档不读取。强退仅本Run.Process持有PID，另记expected-kill结果、最近checkpoint和下一新进程恢复，不沿普通Exit0模板伪造通过。修改ACL、系统时钟、主盘填充、驱动/脚本安装均不在命令权限内。
