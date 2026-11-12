from pathlib import Path
import json,hashlib,xml.etree.ElementTree as ET,datetime
from html.parser import HTMLParser
R=Path('/Users/guoyong/AI开发项目/Idea Lab/reactor-idle');P=R/'product/energy-factory-art-p2-r2';O=R/'research/2026-10-30-ui-design-pack/g1-lower-v1'
m=json.loads((O/'manifest.json').read_text());r=json.loads((O/'render-verification.json').read_text());NS='{http://www.w3.org/2000/svg}'
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def node(n):return ET.tostring(n,encoding='unicode')
checks=[]
for a in m['assets']:
 p=O/a['file'];root=ET.parse(p).getroot();checks.append({'id':a['id'],'hashMatches':digest(p)==a['sha256'],'sizeMatches':[int(float(root.get('width'))),int(float(root.get('height')))]==a['canvas']})
base=[]
for rot in [0,90,180,270]:
 for theme in ['day','night']:
  for kind,suffix in [('buildings','v004'),('wind-body','rotorless')]:
   f=f'{kind}/g1-r{rot}-{theme}-{suffix}.svg';old=ET.parse(O/'before'/f).getroot();new=ET.parse(O/'assets'/f).getroot();a=list(old.find('.//*[@id="wind-single-tower"]'));b=list(new.find('.//*[@id="wind-single-tower"]'))
   good=node(old.find('.//*[@id="ground-shadow"]'))==node(new.find('.//*[@id="ground-shadow"]')) and [node(x) for x in a[:5]]==[node(x) for x in b[:5]] and [node(x) for x in a[-5:]]==[node(x) for x in b[-5:]]
   base.append({'file':f,'platformShadowSideboxUnchanged':good})
protection=[str(p) for k,v in m['sourceProtection'].items() if not (p:=P/k).exists() or digest(p)!=v]
rotors=[x for x in r['measurements'] if x['id'].startswith('rotor-')]
minY=min(x['bounds'][1] for x in rotors);upperDist=219-(190-50+minY)
projection=[]
for window,pct,baseY in [('1280x720',100,40),('1280x720',125,9),('1280x720',150,-20),('1920x1080',100,214),('1920x1080',125,182),('1920x1080',150,151)]:
 top=round(baseY-upperDist*.72,2);projection.append({'window':window,'uiPercent':pct,'mapPercent':75,'source':'historical S5a C-03 geometry; not new product run','baseY':baseY,'visibleTopY':top,'fullyVisibleByProjection':top>=0})
class Links(HTMLParser):
 def __init__(self):super().__init__();self.links=[]
 def handle_starttag(self,tag,attrs):
  for k,v in attrs:
   if k in ['href','src'] and v and not any(v.startswith(x) for x in ['http:','https:','#','data:']): self.links.append(v)
broken=[];count=0
for f in [O/'index.html',O/'HANDOFF.html']:
 h=Links();h.feed(f.read_text())
 for l in h.links:
  count+=1;p=f.parent/l.split('#')[0]
  if l=='verification.json':continue
  if not p.exists():broken.append(str(p))
rects=[]
for rot,g in m['geometry'].items():
 x,y,w,h=g['cellRect'];bx,by=g['base'];rects.append({'rot':rot,'centerMatchesBase':x+w/2==bx and y+h/2==by,'sizeMatchesGridAt75':[w*.72,h*.72]==[72,54]})
assert len(checks)==56 and all(c['hashMatches'] and c['sizeMatches'] for c in checks)
assert all(b['platformShadowSideboxUnchanged'] for b in base)
assert all(c['centerMatchesBase'] and c['sizeMatchesGridAt75'] for c in rects)
assert not broken and all(x['edgePixels']==0 for x in r['measurements'])
assert all(c['pixelsDifferentOver8']==0 for c in r['compositions'])
# Protect only files read at task start. Any externally changed product file is reported, not rewritten.
v={'version':'G1-lower-v1','status':'review; assets verified, product integration pending','verifiedAt':datetime.datetime.now(datetime.timezone.utc).isoformat(),'assets':checks,'basePreservation':base,'logicalGeometry':rects,'sourceFilesHashed':len(m['sourceProtection']),'sourceChangesDetected':protection,'localLinkCount':count,'brokenLocalLinks':broken,'rasterEvidence':'render-verification.json','all56NoCanvasEdgeInk':True,'staticAnimationCompositesAgreeWithin1of255':True,'projection':projection,'visualSampling':['original r0 day','new r0 day','new r90 night','new r90 selected'],'notVerified':['Actual product runtime after integration','1280 UI125/150 viewport fix','All eight combinations subjective visual review','User acceptance of shortened proportions','Product hit-testing and occlusion interaction after integration'],'productModifiedByThisTask':False}
(O/'verification.json').write_text(json.dumps(v,ensure_ascii=False,indent=2));print(json.dumps({'assets':len(checks),'basePreservation':len(base),'brokenLinks':broken,'sourceChangesDetected':protection,'defaultTopPx':projection[0]['visibleTopY']},ensure_ascii=False))
