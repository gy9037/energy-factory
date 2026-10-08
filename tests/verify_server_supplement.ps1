# Separate server-only supplement. Does NOT replace standard-user desktop verifier.
param([Parameter(Mandatory=$true)][string]$PackageDirectory,
      [Parameter(Mandatory=$true)][ValidateSet('GUI','Headless')][string]$Mode)
$ErrorActionPreference='Stop'
$exe=Join-Path $PackageDirectory 'EnergyFactory.exe'
$pck=Join-Path $PackageDirectory 'EnergyFactory.pck'
if((Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash -ne '5543ab4b6fb453c5dbe7f4effa0aad7f1cc06d73c12e8436adfc9fb266ac34ee'){throw 'EXE mismatch'}
if((Get-FileHash -LiteralPath $pck -Algorithm SHA256).Hash -ne '275b2dd7ed890555a52382f04c46376a7375bdba4dad962aff4bcd25516388c7'){throw 'PCK mismatch'}
$root=Join-Path ([IO.Path]::GetTempPath()) ('D001-server-'+[guid]::NewGuid().ToString('N'))
$save=Join-Path $root 'save';$out=Join-Path $root 'evidence'
New-Item -ItemType Directory -Path $save,$out | Out-Null
$identity=[Security.Principal.WindowsIdentity]::GetCurrent()
$principal=New-Object Security.Principal.WindowsPrincipal($identity)
$environment=[ordered]@{
 Mode=$Mode; IsSystem=$identity.IsSystem
 Elevated=$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
 UserInteractive=[Environment]::UserInteractive; SessionId=(Get-Process -Id $PID).SessionId
 OS=@(Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,BuildNumber,OSArchitecture)
 GPU=@(Get-CimInstance Win32_VideoController | Select-Object Name,DriverVersion,VideoProcessor)
 EXESHA256=(Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash
 PCKSHA256=(Get-FileHash -LiteralPath $pck -Algorithm SHA256).Hash
 Scope='Server supplement only; no Windows10/11 standard-user GUI acceptance'
}
$environment | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $out 'environment.json') -Encoding UTF8
if($Mode -eq 'GUI' -and -not [Environment]::UserInteractive){throw "Non-interactive session: GUI not attempted. Evidence: $out"}
$runs=@()
try {
 foreach($phase in @(@{Name='first';Seconds=300;Ticks=300;Coins=960;Energy=300;Sold=900},@{Name='reopen';Seconds=60;Ticks=360;Coins=1140;Energy=360;Sold=1080})) {
  $args=@('--log-file',('"'+(Join-Path $out ($phase.Name+'-engine.log'))+'"'))
  if($Mode -eq 'Headless'){$args+='--headless'}
  $args+=@('--',('"--verification-dir='+$save+'"'),('--verification-seconds='+$phase.Seconds))
  if($phase.Name -eq 'first'){$args+='--verification-build'}
  $start=(Get-Date).ToUniversalTime();$watch=[Diagnostics.Stopwatch]::StartNew()
   $p=Start-Process -FilePath $exe -WorkingDirectory $PackageDirectory -ArgumentList $args -PassThru -RedirectStandardOutput (Join-Path $out ($phase.Name+'-stdout.log')) -RedirectStandardError (Join-Path $out ($phase.Name+'-stderr.log'))
   $retainedHandle=$p.Handle # Acquire while running; retain Process handle through exit.
  if(-not $p.WaitForExit(($phase.Seconds+90)*1000)){$p.Kill();throw 'Test process timeout; only launched process killed'}
   $p.WaitForExit();$watch.Stop()
   $exitCode=$p.ExitCode
   if($null -eq $exitCode){throw 'ExitCode unavailable; not a successful test result'}
   if($exitCode -ne 0){throw "Test exit $exitCode"}
  $envelope=Get-Content -LiteralPath (Join-Path $save 'save.json') -Raw | ConvertFrom-Json
  $hasher=[Security.Cryptography.SHA256]::Create()
  try{$digest=([BitConverter]::ToString($hasher.ComputeHash([Text.Encoding]::UTF8.GetBytes($envelope.payload)))).Replace('-','').ToLowerInvariant()}finally{$hasher.Dispose()}
  if($digest -ne $envelope.checksum){throw 'Save digest mismatch'}
  $payload=$envelope.payload | ConvertFrom-Json
  if($payload.state.ticks -ne $phase.Ticks -or $payload.state.coins -ne $phase.Coins -or $payload.state.energy -ne $phase.Energy -or $payload.state.sold -ne $phase.Sold -or -not $payload.state.built){throw 'State mismatch'}
  if($watch.Elapsed.TotalSeconds -lt $phase.Seconds -or $payload.utc_anchor -le 0 -or $payload.revision -le 0){throw 'Time/checkpoint invalid'}
  Copy-Item -LiteralPath (Join-Path $save 'save.json') -Destination (Join-Path $out ($phase.Name+'-save.json'))
   $runs += [ordered]@{Phase=$phase.Name;UTCStart=$start.ToString('o');UTCEnd=(Get-Date).ToUniversalTime().ToString('o');WallSeconds=$watch.Elapsed.TotalSeconds;Exit=$exitCode;Payload=$payload}
  if($phase.Name -eq 'first' -and $Mode -eq 'GUI' -and (Test-Path -LiteralPath (Join-Path $save 'verification.png'))){Copy-Item -LiteralPath (Join-Path $save 'verification.png') -Destination (Join-Path $out 'viewport.png')}
  Start-Sleep 2
 }
 [ordered]@{Result='server-supplement-pass';Mode=$Mode;VisibleGUIConfirmed=$false;Runs=$runs;DesktopAcceptance=$false} | ConvertTo-Json -Depth 9 | Set-Content -LiteralPath (Join-Path $out 'result.json') -Encoding UTF8
}catch{
 [ordered]@{Result='failed';Mode=$Mode;Error=$_.Exception.Message;Runs=$runs;DesktopAcceptance=$false} | ConvertTo-Json -Depth 9 | Set-Content -LiteralPath (Join-Path $out 'result.json') -Encoding UTF8
 throw
}finally{
 "EVIDENCE_DIRECTORY=$out"
 'Preserve logs; redact personal paths if present. No default user save or original service was touched.'
}
