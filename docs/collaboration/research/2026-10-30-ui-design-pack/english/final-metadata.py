from pathlib import Path
import json
O=Path('/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack')
def read(f):return json.loads((O/f).read_text())
def write(f,d):(O/f).write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n')
m=read('english/manifest.json');c=read('coverage-english.json')
for p in m['pages']:
 if p['id']=='TERRAIN-FOG':p['designClass']='Archived proposal / not selected'
 elif p['kind'] in ['guided','terrain']:p['designClass']='Proposal'
 elif 'designClass' not in p:p['designClass']='Existing page/state design'
classes={p['id']:p['designClass'] for p in m['pages']}
for p in c['covered']:p['classification']=classes[p['id']]
boundaries=[{'scope':'Other B layout pages and states','state':'not covered','reason':'Only B-01 direction was requested; no invented counterparts.'},{'scope':'Native import/export file picker','state':'not covered','reason':'Only pre/post selection designs; native operating-system dialogs and file contracts remain separate.'},{'scope':'Reduced motion, window mode and key remapping','state':'not covered','reason':'No additional feature design authorized.'},{'scope':'Production terrain removal layers, all fields and nights','state':'not delivered','reason':'Whole-field images are direction references; production masks and pixel registration require separate work.'},{'scope':'English product integration and actual screenshots','state':'not verified','reason':'Design HTML only; no product runs or source changes.'}]
m['coverageBoundaries']=boundaries;m['finalAudit']='EN-final1';c['coverageBoundaries']=boundaries;c['finalAudit']='EN-final1';write('english/manifest.json',m);write('coverage-english.json',c)
f=O/'english/index.html';s=f.read_text();a=s.index('const DATA=')+11;_,length=json.JSONDecoder().raw_decode(s[a:]);s=s[:a]+json.dumps(m,ensure_ascii=False,separators=(',',':'))+s[a+length:]
s=s.replace('<a href="../index.html">Chinese portal</a>','<a href="HANDOFF.html">English handoff &amp; final checks</a><a href="../index.html">Chinese portal</a>') if 'English handoff &amp; final checks' not in s else s
s=s.replace("return {schema:'energy-factory-english-review/1',revision:DATA.revision,integrated:false", "return {schema:'energy-factory-english-review/1',revision:DATA.revision,finalAudit:DATA.finalAudit,coverageBoundaries:DATA.coverageBoundaries,integrated:false")
s=s.replace('<h2>Not covered in this English page set</h2>', '<h2>Uncovered boundaries</h2>${(DATA.coverageBoundaries||[]).map(b=>`<p><b>${E(b.scope)} · ${E(b.state)}</b> — ${E(b.reason)}</p>`).join(\'\')}<h2>Missing page IDs in the requested English set</h2>')
f.write_text(s)
d=read('_authoring/data.json');d['englishDesign']['finalAudit']='EN-final1';d['englishDesign']['finalVerification']='english/final-verification.json';write('_authoring/data.json',d)
print('Explicit proposal classifications and uncovered boundaries added; review keys and image files unchanged.')
