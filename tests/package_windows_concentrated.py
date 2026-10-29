import hashlib,json,pathlib,zipfile
r=pathlib.Path(__file__).resolve().parents[1];items={}
for n in range(1,5):
 for ext in ['exe','pck']:
  p=r/f'builds/windows/EnergyFactoryP{n}.{ext}';assert p.exists();items[f'P{n}/{p.name}']=p
for name in ['Windows-concentrated.md','P1-Windows.md','P2-Windows-mapping.md','P3-Windows-mapping.md','P4-Windows-mapping.md']:
 p=r/'docs/verification'/name;items['guides/'+name]=p
hashes={n:hashlib.sha256(p.read_bytes()).hexdigest() for n,p in items.items()}
target=r/'builds/windows/Windows-concentrated.zip'
with zipfile.ZipFile(target,'w',zipfile.ZIP_DEFLATED) as z:
 for n,p in items.items():z.write(p,n)
 z.writestr('SHA256SUMS.txt',''.join(f'{v}  {k}\n' for k,v in hashes.items()))
with zipfile.ZipFile(target) as z:
 assert z.testzip() is None
 for n,h in hashes.items():assert hashlib.sha256(z.read(n)).hexdigest()==h
record={'path':str(target),'sha256':hashlib.sha256(target.read_bytes()).hexdigest(),'members':hashes,'windowsExecuted':False,'connectionRequested':False}
(r/'docs/verification/evidence/p4/windows-concentrated.json').write_text(json.dumps(record,indent=2));print(record['sha256'])
