"""Read-only old evidence audit, then stage only explicit sealed members on request."""
import argparse,hashlib,json,subprocess
from pathlib import Path
P=Path(__file__).resolve().parents[2]
B=P/'docs/verification/evidence/ui-remainder'
N=B/'run-20261026T131611Z-s1-fix'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
ap=argparse.ArgumentParser();ap.add_argument('--stage',action='store_true');a=ap.parse_args()
report={'code_commit':subprocess.check_output(['git','rev-parse','8639aefc'],cwd=P,text=True).strip(),'seals':[]}
stage=[]
for name in ['run-20261026T124045Z','run-20261026T131611Z-s1-fix']:
 r=B/name;lines=(r/'SHA256SUMS').read_text().splitlines()
 for line in lines:
  h,rel=line.split('  ',1);assert sha(r/rel)==h,rel
  stage.append(str((r/rel).relative_to(P)))
 stage.append(str((r/'SHA256SUMS').relative_to(P)))
 report['seals'].append({'root':name,'members':len(lines),'sha':sha(r/'SHA256SUMS'),'pass':True})
old=json.loads((N/'old-evidence-before.json').read_text())
actual={str(p.relative_to(P)):sha(p) for p in (P/'docs/verification/evidence').rglob('*') if p.is_file() and not p.is_symlink() and not p.is_relative_to(N)}
assert old==actual,'old evidence collection or bytes changed'
report['old_evidence_ordinary_files']={'count':len(old),'changed':0,'added':0,'removed':0,'includes_E':True,'symlinks':'not audited'}
sources=json.loads((N/'suite-final-03/source-manifest.json').read_text())
checked=0
tracked=set(subprocess.check_output(['git','ls-files','-z'],cwd=P).decode().split('\0'))
for rel,h in sources.items():
 # Runtime import adds UID metadata; only committed source/content/assets are the deliverable.
 if rel in tracked:
  assert sha(P/rel)==h,rel
  checked+=1
assert subprocess.check_output(['git','diff','8639aefc','--','src','tests','content','assets','project.godot'],cwd=P)==b'','committed source differs'
report['tested_committed_source_matches']=checked
(P/'docs/verification/UI-REMAINDER-commit-audit.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
if a.stage:
 # NUL pathspecs prevent whitespace/option confusion; only sealed members, no HOME/scratch/cache.
 subprocess.run(['git','--literal-pathspecs','add','-f','--pathspec-from-file=-','--pathspec-file-nul'],cwd=P,input=('\0'.join(stage)+'\0').encode(),check=True)
print(json.dumps(report,ensure_ascii=False))
