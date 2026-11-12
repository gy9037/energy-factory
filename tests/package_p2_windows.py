import pathlib,json,hashlib,zipfile
r=pathlib.Path(__file__).resolve().parents[1]
items={'EnergyFactoryP2.exe':r/'builds/windows/EnergyFactoryP2.exe','EnergyFactoryP2.pck':r/'builds/windows/EnergyFactoryP2.pck','P2-Windows-mapping.md':r/'docs/verification/P2-Windows-mapping.md'}
hashes={n:hashlib.sha256(p.read_bytes()).hexdigest() for n,p in items.items()};target=r/'builds/windows/P2-validation.zip'
with zipfile.ZipFile(target,'w',zipfile.ZIP_DEFLATED) as z:
 for n,p in items.items():z.writestr(n,p.read_bytes())
 z.writestr('SHA256SUMS.txt',''.join(h+'  '+n+'\n' for n,h in hashes.items()))
with zipfile.ZipFile(target) as z:
 assert z.testzip() is None
 for n,h in hashes.items():assert hashlib.sha256(z.read(n)).hexdigest()==h
result={'path':'builds/windows/P2-validation.zip','sha256':hashlib.sha256(target.read_bytes()).hexdigest(),'members':hashes,'windowsRun':False}
(r/'docs/verification/evidence/p2/windows-package.json').write_text(json.dumps(result,indent=2));print(json.dumps(result))
