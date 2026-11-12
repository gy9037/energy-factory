from pathlib import Path
from html.parser import HTMLParser
from urllib.parse import urlparse,unquote,parse_qs
import json,re
O=Path('/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack');M=json.loads((O/'english/manifest.json').read_text());ids=set(p['id'] for p in M['pages']);rows=[];errors=[];external=[]
class Parser(HTMLParser):
 def __init__(self):super().__init__();self.refs=[];self.ids=set()
 def handle_starttag(self,t,attrs):
  a=dict(attrs)
  if 'id' in a:self.ids.add(a['id'])
  for key in ['src','href']:
   if key in a and (t not in ['script','style'] or key=='src'):self.refs.append(a[key])
files=list((O/'english').glob('*.html'))+list((O/'pages-en').glob('*/design.html'))+[O/'_authoring/scene-en.html',O/'_authoring/scene-remaining-en.html']
for file in files:
 p=Parser();p.feed(file.read_text());rows += [{'from':str(file.relative_to(O)),'href':r} for r in p.refs]
for file in (O/'english').glob('*.css'):
 for ref in re.findall(r'url\(\s*[\"\']?([^\)\"\']+)',file.read_text()):rows.append({'from':str(file.relative_to(O)),'href':ref})
dynamic=O/'english/final-dom-links.json'
if dynamic.exists():rows+=json.loads(dynamic.read_text())
data=json.loads((O/'_authoring/data.json').read_text())
rows += [{'from':'index.html','href':a['file']} for a in data['assets']]
for page in M['pages']:
 for v in page['variants']:rows += [{'from':'index.html','href':v['file']},{'from':'index.html','href':v['chineseFile']}]
unique={(r['from'],r['href']) for r in rows};checked=[]
for origin,href in sorted(unique):
 u=urlparse(href)
 if u.scheme in ['data','blob','javascript','mailto']:continue
 if u.scheme in ['http','https']:
  if u.hostname not in ['127.0.0.1','localhost']:external.append(dict(origin=origin,href=href));continue
  target=O/unquote(u.path.lstrip('/'))
 elif u.scheme=='file':target=Path(unquote(u.path))
 else:target=(O/origin).parent/unquote(u.path) if u.path else O/origin
 target=target.resolve()
 if target.is_dir():target=target/'index.html'
 if not target.exists():errors.append({'from':origin,'href':href,'error':'file missing'});continue
 if u.fragment and target.suffix=='.html':
  if u.fragment.startswith('page='):
   id=parse_qs(u.fragment).get('page',[''])[0]
   if id not in ids:errors.append({'from':origin,'href':href,'error':'unknown page ID'})
  else:
   parser=Parser();parser.feed(target.read_text())
   if unquote(u.fragment) not in parser.ids:errors.append({'from':origin,'href':href,'error':'missing fragment'})
 checked.append({'from':origin,'href':href,'target':str(target.relative_to(O)) if target.is_relative_to(O) else str(target)})
r={'htmlFiles':len(files),'uniqueReferences':len(unique),'checkedLocal':len(checked),'errors':errors,'external':external,'dynamicReferencesIncluded':dynamic.exists(),'references':checked}
(O/'english/final-links-qa.json').write_text(json.dumps(r,ensure_ascii=False,indent=2)+'\n');print(json.dumps({k:v for k,v in r.items() if k!='references'},ensure_ascii=False))
