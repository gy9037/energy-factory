"""Local-only packaging/static validation. Does not execute PowerShell or Windows."""
import hashlib, json, pathlib, zipfile
root = pathlib.Path(__file__).resolve().parents[1]
out = root / 'builds/windows-validation'
out.mkdir(exist_ok=True)
members = {
    'EnergyFactory.exe': root / 'builds/windows/EnergyFactory.exe',
    'EnergyFactory.pck': root / 'builds/windows/EnergyFactory.pck',
    'verify_windows.ps1': root / 'tests/verify_windows.ps1',
    'WINDOWS-P0.md': root / 'docs/verification/WINDOWS-P0.md',
}
hashes = {name: hashlib.sha256(file.read_bytes()).hexdigest() for name, file in members.items()}
script = members['verify_windows.ps1'].read_text()
assert hashes['EnergyFactory.exe'] in script and hashes['EnergyFactory.pck'] in script
assert '--verification-dir=' in script and 'IsInRole' in script
assert '-Verb RunAs' not in script and 'ExecutionPolicy Bypass' not in script
assert 'Refresh()' not in script and 'Start-Process ' not in script
assert '$retainedHandle=$proc.Handle' in script and 'if ($null -eq $exitCode)' in script
assert 'ReadToEndAsync' in script and script.index('$exitCode=$proc.ExitCode') < script.index('$proc.Dispose()')
assert '.IsCompleted' not in script and '$stream.Task.Wait(30000)' in script
assert 'Output capture failed:' in script and 'capture-errors.json' in script
manifest = ''.join(f'{digest}  {name}\n' for name, digest in hashes.items())
target = out / 'D001-Windows-P0-exitcode-r3.zip'
if target.exists():
    raise SystemExit('Preserve existing versioned package; choose a new revision')
with zipfile.ZipFile(target, 'w', zipfile.ZIP_DEFLATED) as bundle:
    for name, file in members.items():
        bundle.writestr(name, file.read_bytes())
    bundle.writestr('SHA256SUMS.txt', manifest)
with zipfile.ZipFile(target) as bundle:
    assert set(bundle.namelist()) == set(members) | {'SHA256SUMS.txt'}
    for name, digest in hashes.items():
        assert hashlib.sha256(bundle.read(name)).hexdigest() == digest
result = {'package': 'builds/windows-validation/D001-Windows-P0-exitcode-r3.zip',
          'sha256': hashlib.sha256(target.read_bytes()).hexdigest(), 'bytes': target.stat().st_size,
          'members': hashes, 'staticMacChecks': 'hashes, temp-save/non-admin guards, retained handle, null rejection, explicit stream wait/error failure, zip contents; no PowerShell execution',
          'powershellParsed': False, 'windowsExecuted': False}
(root / 'docs/verification/evidence/windows-package-exitcode-r3-check.json').write_text(json.dumps(result, indent=2))
print(json.dumps(result))
