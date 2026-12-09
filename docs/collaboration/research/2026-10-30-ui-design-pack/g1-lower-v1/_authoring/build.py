from pathlib import Path
import xml.etree.ElementTree as ET
import json,hashlib,copy,datetime
R=Path('/Users/guoyong/AI开发项目/Idea Lab/reactor-idle'); P=R/'product/energy-factory-art-p2-r2'; O=R/'research/2026-10-30-ui-design-pack/g1-lower-v1'
NS='http://www.w3.org/2000/svg'; ET.register_namespace('',NS)
def tag(t):return '{'+NS+'}'+t
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def save(root,p):p.parent.mkdir(parents=True,exist_ok=True); ET.ElementTree(root).write(p,encoding='unicode')
manifest={'version':'G1-lower-v1','status':'review / not integrated','createdAt':datetime.datetime.now(datetime.timezone.utc).isoformat(),'decision':'用户 C-03：降低风机地图美术塔高，使1280×720默认视图完整显示塔顶。','sourceMode':'native-svg semantic geometry edit; no image generation','productModified':False,'assets':[],'geometry':{},'sourceProtection':{}}
for rot in [0,90,180,270]:
 odd=rot in [90,270];cx=162 if odd else 62; by=144 if odd else 219;oldpy=48 if odd else 123;newpy=115 if odd else 190
 w,h=(324,171) if odd else (124,321)
 geom={'canvas':[w,h],'base':[cx,by],'logicalFootprint':[1,1],'cellArtUnits':[100,75],'cellRect':[cx-50,by-37.5,100,75],'oldRotorPivot':[cx,oldpy],'rotorPivot':[cx,newpy],'rotorCanvas':[100,100],'rotorCenter':[50,50],'rotorShapeScaleBakedInSvg':0.45,'runtimeRotorScaleMultiplier':1,'upperVisibleBoundsArtUnits':[cx-18,by-47,36,36],'upperBoundsSuggestedPadding':0.5,'mastFootY':by+2,'mastTopY':newpy,'splitY':125 if odd else 200,'overlayCanvas':[w,188 if odd else h],'phaseFrame':{0:0,90:3,180:6,270:9}[rot]}
 manifest['geometry'][str(rot)]=geom
 for theme in ['day','night']:
  for kind,src in [('buildings',P/f'assets/formal/art-v004/buildings/g1-r{rot}-{theme}-v004.svg'),('wind-body',P/f'assets/formal/art-b04/wind-body/g1-r{rot}-{theme}-rotorless.svg')]:
   tree=ET.parse(src);root=tree.getroot();tower=root.find('.//*[@id="wind-single-tower"]');children=list(tower)
   assert children[5].get('fill')=='url(#mast-volume)'
   children[5].set('d',f'M{cx-5.5} {by+2} L{cx-2.7} {newpy} L{cx+2.7} {newpy} L{cx+5.5} {by+2} Z')
   head=children[6:12] if kind=='buildings' else children[6:10]
   wrap=ET.Element(tag('g'),{'id':'lowered-head','transform':f'translate({cx} {newpy}) scale(0.45) translate({-cx} {-oldpy})'})
   for node in head:tower.remove(node);wrap.append(node)
   tower.insert(6,wrap)
   root.find(tag('title')).text=f'G1 {rot}° {theme} G1-lower-v1 · logical 1×1 · fixed base'
   dst=O/'assets'/kind/src.name; save(root,dst)
   original=O/'before'/kind/src.name;original.parent.mkdir(parents=True,exist_ok=True);original.write_bytes(src.read_bytes())
   manifest['sourceProtection'][str(src.relative_to(P))]=sha(src)
   manifest['assets'].append({'id':f'{kind}-r{rot}-{theme}','file':str(dst.relative_to(O)),'source':str(src),'sourceSha256':sha(src),'sha256':sha(dst),'canvas':[w,h],'base':[cx,by]})
  for state in ['hover','selected']:
   src=P/f'assets/formal/art-b04/overlays/g1-r{rot}-{theme}-{state}.svg'
   root=ET.parse(src).getroot();root.set('height',str(geom['overlayCanvas'][1]));root.set('viewBox',f'0 0 {w} {geom["overlayCanvas"][1]}')
   root.find(tag('title')).text=f'G1-lower-v1 {state} {rot}° {theme} · 1×1 source-space cell outline'
   for el in list(root):
    if el.tag!=tag('title'):
     el.set('d',f'M{cx-50} {by-37.5} h100 v75 h-100 Z')
   dst=O/'assets/overlays'/src.name;save(root,dst)
   manifest['sourceProtection'][str(src.relative_to(P))]=sha(src)
   manifest['assets'].append({'id':f'overlay-r{rot}-{theme}-{state}','file':str(dst.relative_to(O)),'source':str(src),'sourceSha256':sha(src),'sha256':sha(dst),'canvas':geom['overlayCanvas'],'base':[cx,by]})
for theme in ['day','night']:
 for frame in range(12):
  src=P/f'assets/formal/art-b04/motion/wind-rotor-{theme}-{frame:02}.svg';root=ET.parse(src).getroot()
  group=ET.Element(tag('g'),{'id':'lowered-rotor','transform':'translate(50 50) scale(0.45) translate(-50 -50)'})
  for el in list(root):
   if el.tag!=tag('title'):root.remove(el);group.append(el)
  root.append(group);root.find(tag('title')).text=f'G1-lower-v1 rotor {theme} frame {frame:02}'
  dst=O/'assets/motion'/src.name;save(root,dst)
  original=O/'before/motion'/src.name;original.parent.mkdir(parents=True,exist_ok=True);original.write_bytes(src.read_bytes())
  manifest['sourceProtection'][str(src.relative_to(P))]=sha(src)
  manifest['assets'].append({'id':f'rotor-{theme}-{frame:02}','file':str(dst.relative_to(O)),'source':str(src),'sourceSha256':sha(src),'sha256':sha(dst),'canvas':[100,100],'pivot':[50,50]})
# Protect source consumers, content and save-related implementation without modifying them.
for folder in ['src','content']:
 for f in (P/folder).rglob('*'):
  if f.is_file():manifest['sourceProtection'][str(f.relative_to(P))]=sha(f)
manifest['sourceCodeReadHead']='5878a4cf58f5223a4e6c5cfebae2f2643a7c4ddf'
manifest['acceptanceBoundary']='Historical S5a projection only; product runtime pending'
(O/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2))
(O/'manifest.js').write_text('const M='+json.dumps(manifest,ensure_ascii=False)+';')
(O/'progress.json').write_text(json.dumps({'status':'in-progress','completed':'56 SVG assets and geometry manifest generated; visual verification pending','productModified':False},ensure_ascii=False,indent=2))
print('56 SVG generated; product files untouched')
