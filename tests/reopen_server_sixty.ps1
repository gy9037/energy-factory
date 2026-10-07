# Targeted server-only recovery; fixed a8f4c2a binaries, no build/reset, no default save.
$ErrorActionPreference='Stop'
$package='C:\Windows\SystemTemp\D001-server-package-821d13b50be94bae8574ce99b69f1711'
$save='C:\Windows\SystemTemp\D001-server-0eabc4a93d6f44bca5a3e010098d6028\save'
$exe=Join-Path $package 'EnergyFactory.exe';$pck=Join-Path $package 'EnergyFactory.pck'
$out=Join-Path ([IO.Path]::GetTempPath()) ('D001-server-reopen-'+[guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $out | Out-Null
$result=[ordered]@{Result='not-started';Mode='Headless';DesktopAcceptance=$false;Exit=$null;FirstAttemptExit='unknown, not retroactively inferred';EvidenceDirectory=$out}
$p=$null;$stdoutTask=$null;$stderrTask=$null
function Read-Snapshot([string]$file) {
 $outer=Get-Content -LiteralPath $file -Raw | ConvertFrom-Json
 $sha=[Security.Cryptography.SHA256]::Create()
 try{$digest=([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($outer.payload)))).Replace('-','').ToLowerInvariant()}finally{$sha.Dispose()}
 if($digest -ne $outer.checksum){throw 'Save checksum mismatch'}
 $data=$outer.payload | ConvertFrom-Json
 if($data.format -ne 'energy-factory-p0' -or $data.schema -ne 1){throw 'Unexpected save schema'}
 return $data
}
try {
 foreach($dir in @($package,$save)) {
  if((Get-Item -LiteralPath $dir -Force).Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'Reparse directory refused'}
 }
 if((Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash -ne '5543ab4b6fb453c5dbe7f4effa0aad7f1cc06d73c12e8436adfc9fb266ac34ee'){throw 'EXE mismatch'}
 if((Get-FileHash -LiteralPath $pck -Algorithm SHA256).Hash -ne '275b2dd7ed890555a52382f04c46376a7375bdba4dad962aff4bcd25516388c7'){throw 'PCK mismatch'}
 # Read-only process check; never stop an earlier or unrelated process.
 if(@(Get-CimInstance Win32_Process -Filter "Name='EnergyFactory.exe'" | Where-Object {$_.ExecutablePath -eq $exe}).Count){throw 'Fixed test executable still running; do not start a second writer'}
 $before=Read-Snapshot (Join-Path $save 'save.json')
 if($before.revision -ne 22 -or $before.utc_anchor -ne 1791370610 -or $before.state.ticks -ne 300 -or $before.state.coins -ne 960 -or $before.state.energy -ne 300 -or $before.state.sold -ne 900 -or -not $before.state.built){throw 'Existing test checkpoint differs; no launch'}
 $backup=Join-Path $out 'before';New-Item -ItemType Directory -Path $backup | Out-Null
 foreach($name in @('save.json','backup.json','pending.json')){
  $file=Join-Path $save $name
  if(Test-Path -LiteralPath $file){
   if((Get-Item -LiteralPath $file -Force).Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'Save link refused'}
   Copy-Item -LiteralPath $file -Destination (Join-Path $backup $name)
   if((Get-FileHash -LiteralPath $file).Hash -ne (Get-FileHash -LiteralPath (Join-Path $backup $name)).Hash){throw 'Backup mismatch'}
  }
 }
 $id=[Security.Principal.WindowsIdentity]::GetCurrent();$principal=New-Object Security.Principal.WindowsPrincipal($id)
 [ordered]@{IsSystem=$id.IsSystem;Elevated=$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator);SessionId=(Get-Process -Id $PID).SessionId;UserInteractive=[Environment]::UserInteractive;Mode='Headless';OS=@(Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,BuildNumber,OSArchitecture);EXESHA256=(Get-FileHash $exe).Hash;PCKSHA256=(Get-FileHash $pck).Hash} | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $out 'environment.json') -Encoding UTF8
 $engine=Join-Path $out 'reopen-engine.log'
 $si=New-Object Diagnostics.ProcessStartInfo
 $si.FileName=$exe;$si.WorkingDirectory=$package
 $si.Arguments='--headless --log-file "'+$engine+'" -- "--verification-dir='+$save+'" --verification-seconds=60'
 $si.UseShellExecute=$false;$si.RedirectStandardOutput=$true;$si.RedirectStandardError=$true
 $p=New-Object Diagnostics.Process;$p.StartInfo=$si
 $result.UTCStart=(Get-Date).ToUniversalTime().ToString('o');$watch=[Diagnostics.Stopwatch]::StartNew()
 if(-not $p.Start()){throw 'Process start failed'}
 $retainedHandle=$p.Handle # Force acquisition before exit, no Refresh/dispose until code read.
 $result.ProcessId=$p.Id
 $stdoutTask=$p.StandardOutput.ReadToEndAsync();$stderrTask=$p.StandardError.ReadToEndAsync()
 if(-not $p.WaitForExit(150000)){$p.Kill();$p.WaitForExit();throw 'Reopen timeout; stopped only launched PID'}
 $p.WaitForExit();$watch.Stop()
 $code=$p.ExitCode
 $result.Exit=$code;$result.WallSeconds=$watch.Elapsed.TotalSeconds;$result.UTCEnd=(Get-Date).ToUniversalTime().ToString('o')
 [IO.File]::WriteAllText((Join-Path $out 'reopen-stdout.log'),$stdoutTask.GetAwaiter().GetResult())
 [IO.File]::WriteAllText((Join-Path $out 'reopen-stderr.log'),$stderrTask.GetAwaiter().GetResult())
 if($null -eq $code){throw 'ExitCode null: collection failure, NEVER treated as zero'}
 if($code -ne 0){throw "Actual process exit $code"}
 if($result.WallSeconds -lt 60){throw 'Less than 60 wall seconds'}
 $after=Read-Snapshot (Join-Path $save 'save.json')
 Copy-Item -LiteralPath (Join-Path $save 'save.json') -Destination (Join-Path $out 'after-save.json')
 if($after.state.ticks -ne 360 -or $after.state.coins -ne 1140 -or $after.state.energy -ne 360 -or $after.state.sold -ne 1080 -or -not $after.state.built){throw 'Reopen state mismatch'}
 if($after.revision -le $before.revision -or $after.utc_anchor -le $before.utc_anchor){throw 'Checkpoint did not advance'}
 $log=Get-Content -LiteralPath $engine -Raw
 if($log -notmatch 'P0_READY revision=22 ticks=300 coins=960'){throw 'Load log not paired with before checkpoint'}
 $matches=[regex]::Matches($log,'P0_SAVED revision=(\d+) ticks=(\d+) coins=(\d+) anchor=(\d+)')
 if(-not $matches.Count){throw 'Missing save log'}
 $last=$matches[$matches.Count-1]
 if([long]$last.Groups[1].Value -ne $after.revision -or [long]$last.Groups[2].Value -ne 360 -or [long]$last.Groups[3].Value -ne 1140 -or [long]$last.Groups[4].Value -ne $after.utc_anchor){throw 'Final log/save pair mismatch'}
 $result.Before=$before;$result.After=$after;$result.ChecksumValid=$true;$result.LogPairValid=$true;$result.Result='server-headless-reopen-pass'
} catch {
 $result.Result='failed';$result.Error=$_.Exception.Message
 throw
} finally {
 if($p){
  try{if(-not $p.HasExited){$p.Kill();$p.WaitForExit()}}catch{}
  foreach($entry in @(@{Task=$stdoutTask;File='reopen-stdout.log'},@{Task=$stderrTask;File='reopen-stderr.log'})){
   if($null -ne $entry.Task -and $entry.Task.IsCompleted -and -not (Test-Path (Join-Path $out $entry.File))){try{[IO.File]::WriteAllText((Join-Path $out $entry.File),$entry.Task.GetAwaiter().GetResult())}catch{}}
  }
  $p.Dispose()
 }
 $result | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $out 'result.json') -Encoding UTF8
 "EVIDENCE_DIRECTORY=$out"
}
