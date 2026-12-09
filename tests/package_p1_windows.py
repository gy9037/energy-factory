import pathlib,hashlib,json,zipfile
r=pathlib.Path(__file__).resolve().parents[1]
files={'EnergyFactoryP1.exe':r/'builds/windows/EnergyFactoryP1.exe','EnergyFactoryP1.pck':r/'builds/windows/EnergyFactoryP1.pck','P1-Windows.md':r/'docs/verification/P1-Windows.md'}
hashes={n:hashlib.sha256(p.read_bytes()).hexdigest() for n,p in files.items()}
target=r/'builds/windows/P1-validation.zip'
with zipfile.ZipFile(target,'w',zipfile.ZIP_DEFLATED) as z:
 for n,p in files.items():z.writestr(n,p.read_bytes())
 z.writestr('SHA256SUMS.txt',''.join(h+'  '+n+'\n' for n,h in hashes.items()))
with zipfile.ZipFile(target) as z:
 assert z.testzip() is None
 for n,h in hashes.items():assert hashlib.sha256(z.read(n)).hexdigest()==h
out={'path':'builds/windows/P1-validation.zip','sha256':hashlib.sha256(target.read_bytes()).hexdigest(),'files':hashes,'windowsRun':False}
(r/'docs/verification/evidence/p1/windows-package.json').write_text(json.dumps(out,indent=2));print(json.dumps(out))
