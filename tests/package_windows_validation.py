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
manifest = ''.join(f'{digest}  {name}\n' for name, digest in hashes.items())
target = out / 'D001-Windows-P0.zip'
with zipfile.ZipFile(target, 'w', zipfile.ZIP_DEFLATED) as bundle:
    for name, file in members.items():
        bundle.writestr(name, file.read_bytes())
    bundle.writestr('SHA256SUMS.txt', manifest)
with zipfile.ZipFile(target) as bundle:
    assert set(bundle.namelist()) == set(members) | {'SHA256SUMS.txt'}
    for name, digest in hashes.items():
        assert hashlib.sha256(bundle.read(name)).hexdigest() == digest
result = {'package': 'builds/windows-validation/D001-Windows-P0.zip',
          'sha256': hashlib.sha256(target.read_bytes()).hexdigest(), 'bytes': target.stat().st_size,
          'members': hashes, 'staticMacChecks': 'hashes, explicit test-save argument, non-admin guard, zip contents',
          'powershellParsed': False, 'windowsExecuted': False}
(root / 'docs/verification/evidence/windows-package-check.json').write_text(json.dumps(result, indent=2))
print(json.dumps(result))
