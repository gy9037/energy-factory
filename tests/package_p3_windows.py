"""Prepare a versioned candidate package; exporting is not Windows validation."""
import hashlib
import json
import pathlib
import zipfile

root = pathlib.Path(__file__).resolve().parents[1]
paths = {
    'EnergyFactoryP3.exe': root / 'builds/windows/EnergyFactoryP3.exe',
    'EnergyFactoryP3.pck': root / 'builds/windows/EnergyFactoryP3.pck',
    'P3-Windows-mapping.md': root / 'docs/verification/P3-Windows-mapping.md',
}
hashes = {name: hashlib.sha256(path.read_bytes()).hexdigest() for name, path in paths.items()}
target = root / 'builds/windows/P3-validation.zip'
with zipfile.ZipFile(target, 'w', zipfile.ZIP_DEFLATED) as archive:
    for name, path in paths.items():
        archive.writestr(name, path.read_bytes())
    archive.writestr('SHA256SUMS.txt', ''.join(f'{value}  {name}\n' for name, value in hashes.items()))
with zipfile.ZipFile(target) as archive:
    assert archive.testzip() is None
    for name, value in hashes.items():
        assert hashlib.sha256(archive.read(name)).hexdigest() == value
record = {'path': 'builds/windows/P3-validation.zip', 'sha256': hashlib.sha256(target.read_bytes()).hexdigest(),
          'members': hashes, 'windowsExecuted': False, 'status': 'candidate; incomplete local acceptance'}
(root / 'docs/verification/evidence/p3/windows-package.json').write_text(json.dumps(record, indent=2))
print(json.dumps(record))
