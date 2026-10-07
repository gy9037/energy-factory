# P0 standard-user verifier. No installation/admin/network/credentials.
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$exe = Join-Path $root 'EnergyFactory.exe'
$pck = Join-Path $root 'EnergyFactory.pck'
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Use a normal non-elevated PowerShell window.' }
if ((Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash -ne '5543ab4b6fb453c5dbe7f4effa0aad7f1cc06d73c12e8436adfc9fb266ac34ee') { throw 'EXE hash mismatch' }
if ((Get-FileHash -LiteralPath $pck -Algorithm SHA256).Hash -ne '275b2dd7ed890555a52382f04c46376a7375bdba4dad962aff4bcd25516388c7') { throw 'PCK hash mismatch' }
$test = Join-Path ([IO.Path]::GetTempPath()) ('energy-factory-p0-' + [guid]::NewGuid().ToString('N'))
$save = Join-Path $test 'save'
$evidence = Join-Path $test 'evidence'
New-Item -ItemType Directory -Path $save,$evidence | Out-Null
$envSummary = [ordered]@{
  UTC=(Get-Date).ToUniversalTime().ToString('o'); Elevated=$false
  OS=@(Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,BuildNumber,OSArchitecture)
  GPU=@(Get-CimInstance Win32_VideoController | Select-Object Name,DriverVersion,VideoProcessor)
  EXESHA256=(Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash
  PCKSHA256=(Get-FileHash -LiteralPath $pck -Algorithm SHA256).Hash
}
$envSummary | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $evidence 'environment.json') -Encoding UTF8
function Read-TestSave {
  $outer = Get-Content -LiteralPath (Join-Path $save 'save.json') -Raw | ConvertFrom-Json
  $hasher = [Security.Cryptography.SHA256]::Create()
  try { $hash = ([BitConverter]::ToString($hasher.ComputeHash([Text.Encoding]::UTF8.GetBytes($outer.payload)))).Replace('-','').ToLowerInvariant() } finally { $hasher.Dispose() }
  if ($hash -ne $outer.checksum) { throw 'Save checksum mismatch' }
  $outer.payload | ConvertFrom-Json
}
function Run-Phase([string]$Name,[int]$Seconds,[bool]$Build) {
  # Engine --log-file belongs before the user-argument separator.
  $args = @('--log-file',('"' + (Join-Path $evidence "$Name-engine.log") + '"'),'--',('"--verification-dir=' + $save + '"'),("--verification-seconds=$Seconds"))
  if ($Build) { $args += '--verification-build' }
  $watch = [Diagnostics.Stopwatch]::StartNew()
  $si = New-Object Diagnostics.ProcessStartInfo
  $si.FileName=$exe; $si.WorkingDirectory=$root; $si.Arguments=($args -join ' ')
  $si.UseShellExecute=$false; $si.RedirectStandardOutput=$true; $si.RedirectStandardError=$true
  $proc = New-Object Diagnostics.Process
  $proc.StartInfo=$si; $stdout=$null; $stderr=$null; $exitCode=$null; $started=$false
  try {
    if (-not $proc.Start()) { throw 'Process start failed' }
    $started=$true; $retainedHandle=$proc.Handle
    $stdout=$proc.StandardOutput.ReadToEndAsync(); $stderr=$proc.StandardError.ReadToEndAsync()
    if (-not $proc.WaitForExit(($Seconds + 60) * 1000)) {
      $proc.Kill(); $proc.WaitForExit(); throw 'Timed out; only launched process stopped.'
    }
    $proc.WaitForExit(); $watch.Stop()
    $exitCode=$proc.ExitCode
    if ($null -eq $exitCode) { throw 'ExitCode unavailable; never inferred as zero' }
    if ($exitCode -ne 0) { throw "Process failed: $exitCode" }
  } finally {
    $captureErrors = @()
    $confirmedExited = -not $started
    try {
      if ($started) {
        if (-not $proc.HasExited) { $proc.Kill() }
        $proc.WaitForExit()
        $confirmedExited = $proc.HasExited
        if (-not $confirmedExited) { throw 'Process exit could not be confirmed' }
      }
    } catch { $captureErrors += ('Process cleanup: ' + $_.Exception.Message) }
    foreach ($stream in @(@{Task=$stdout;File="$Name-stdout.log"},@{Task=$stderr;File="$Name-stderr.log"})) {
      try {
        if (-not $confirmedExited -or $null -eq $stream.Task) { throw 'Stream capture unavailable or process not confirmed exited' }
        # Wait for EOF/result after process exit; IsCompleted can race and skip logs.
        if (-not $stream.Task.Wait(30000)) { throw 'Stream capture timed out after process exit' }
        $text = $stream.Task.GetAwaiter().GetResult()
        [IO.File]::WriteAllText((Join-Path $evidence $stream.File),$text)
      } catch { $captureErrors += ($stream.File + ': ' + $_.Exception.Message) }
    }
    $proc.Dispose()
    if ($captureErrors.Count) {
      $captureErrors | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $evidence "$Name-capture-errors.json") -Encoding UTF8
      throw ('Output capture failed: ' + ($captureErrors -join '; '))
    }
  }
  if ($watch.Elapsed.TotalSeconds -lt $Seconds) { throw 'Real-time duration too short' }
  $snap = Read-TestSave
  Copy-Item -LiteralPath (Join-Path $save 'save.json') -Destination (Join-Path $evidence "$Name-envelope.json")
  [pscustomobject]@{Phase=$Name;WallSeconds=$watch.Elapsed.TotalSeconds;Exit=$exitCode;State=$snap.state;Anchor=$snap.utc_anchor;Revision=$snap.revision}
}
$results = @()
try {
  'Observe the GUI, do not click Build again or close early. Capture only the game window if needed.'
  $results += Run-Phase 'five-minute' 300 $true
  $a = $results[0].State
  if ($a.ticks -ne 300 -or $a.coins -ne 960 -or $a.energy -ne 300 -or $a.sold -ne 900 -or -not $a.built) { throw 'Five-minute state mismatch' }
  $shot = Join-Path $save 'verification.png'
  if (-not (Test-Path -LiteralPath $shot)) { throw 'Viewport screenshot missing' }
  Copy-Item -LiteralPath $shot -Destination (Join-Path $evidence 'five-minute.png')
  Start-Sleep -Seconds 2
  $results += Run-Phase 'reopen-sixty' 60 $false
  $b = $results[1].State
  if ($b.ticks -ne 360 -or $b.coins -ne 1140 -or $b.energy -ne 360 -or $b.sold -ne 1080 -or -not $b.built) { throw 'Reopen state mismatch' }
  [ordered]@{Status='passed';Runs=$results;Scope='Windows standard-user GUI, verification flag uses UI handler, not human build click'} | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $evidence 'result.json') -Encoding UTF8
} catch {
  [ordered]@{Status='failed';Error=$_.Exception.Message;Runs=$results} | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $evidence 'result.json') -Encoding UTF8
  throw
} finally {
  "Test data only: $test"
  'Review logs/screenshots for personal paths before sending the evidence folder. Default product saves were not used.'
}
