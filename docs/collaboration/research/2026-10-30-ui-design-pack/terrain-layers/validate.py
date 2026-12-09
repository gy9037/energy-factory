#!/usr/bin/env python3
"""Read-only checks for terrain-layers1. Does not launch the product or edit art."""
import argparse,json,hashlib,sys
from pathlib import Path
T=Path(__file__).resolve().parent; O=T.parent; R=O.parent.parent
spec=json.loads((O/'terrain-layers-spec.json').read_text()); expected=json.loads((T/'production-manifest.template.json').read_text())
a=argparse.ArgumentParser();a.add_argument('--logic',action='store_true');a.add_argument('--production',type=Path);a.add_argument('--report',type=Path);args=a.parse_args();errors=[];checks=0
if not args.logic and args.production is None:a.error('choose --logic and/or --production PACK_DIR')
def check(ok,msg):
 global checks
 checks+=1
 if not ok:errors.append(msg)
raw=(R/spec['source']['file']).read_bytes();check(hashlib.sha256(raw).hexdigest()==spec['source']['sha256'],'source fields.json changed: regenerate/review mappings')
catalog=json.loads(raw)
for f in catalog['fields']:
 m=json.loads((T/f['id']/'mapping.json').read_text());w,h=f['width'],f['height'];check(m['sourceFieldsSha256']==spec['source']['sha256'],f['id']+' mapping source hash');check(m['grid']==[w,h] and m['rows']==f['mask_rows'],f['id']+' grid/rows')
 check(len(m['cells'])==w*h and len({c['id'] for c in m['cells']})==w*h,f['id']+' unique cells')
 check(m['mapOriginPx']==[200,150] and m['canvasPx']==[(w+4)*100,(h+4)*75],f['id']+' canvas')
 x0,y0,iw,ih=f['initial_rect'];zeros={(x,y)for y,row in enumerate(f['mask_rows'])for x,z in enumerate(row)if z=='0'}
 check(zeros=={(x,y)for y in range(y0,y0+ih)for x in range(x0,x0+iw)} and len(zeros)==f['initial_buildable_cells'],f['id']+' initial rectangle/count')
 owners={e['zone']:e['id'] for e in f['expansions']}
 for i,c in enumerate(m['cells']):
  x,y=i%w,i//w;z=f['mask_rows'][y][x];owner=owners.get(z,'initial' if z=='0' else 'permanent')
  check(c['x']==x and c['y']==y and c['zone']==z and c['owner']==owner and c['rect']==[200+x*100,150+y*75,100,75] and c['center']==[250+x*100,187.5+y*75],f'{f["id"]}:{x}:{y} mapping')
 for e in f['expansions']:check(sum(c['owner']==e['id'] for c in m['cells'])==e['new_buildable_cells'],e['id']+' cell count')
if args.production is not None:
 try:
  from PIL import Image,ImageDraw,ImageChops
 except ImportError:
  print('Pillow required for production pixel checks; no files modified',file=sys.stderr);sys.exit(2)
 root=args.production.resolve();mf=root/'manifest.json'
 if not mf.exists():errors.append('production manifest.json missing; template is not delivered art')
 else:
  manifest=json.loads(mf.read_text());check(manifest.get('schema')==expected['schema'],'manifest schema');check(manifest.get('sourceFieldsSha256')==spec['source']['sha256'],'manifest source hash')
  fs=manifest.get('fields',[]);check(len(fs)==6 and {f['id'] for f in fs}=={f['id'] for f in expected['fields']},'six unique fields required')
  def load(rel,size):
   p=(root/rel).resolve()
   if not p.is_relative_to(root):errors.append('path escapes pack: '+rel);return None
   if not p.exists():errors.append('missing asset: '+rel);return None
   im=Image.open(p);im.load();check(im.format=='PNG' and list(im.size)==size,'PNG size: '+rel);return im
  for f in fs:
   target=next((x for x in expected['fields'] if x['id']==f['id']),None)
   if target is None:continue
   size=target['canvasPx'];m=json.loads((T/f['id']/'mapping.json').read_text())
   for k in ['canvasPx','mapOriginPx','cellPx','registrationAnchors']:check(f.get(k)==target[k],f['id']+' '+k)
   check(set(f.get('masks',{}))==set(target['masks']),f['id']+' mask owners')
   masks={}
   for owner in target['masks']:
    want=Image.new('L',size,255 if owner=='permanent' else 0);dr=ImageDraw.Draw(want)
    for c in m['cells']:
     x,y,w,h=c['rect'];dr.rectangle((x,y,x+w-1,y+h-1),fill=255 if c['owner']==owner else 0)
    masks[owner]=want
    if owner not in f.get('masks',{}):continue
    im=load(f['masks'][owner],size)
    if im is not None:check(im.mode=='L' and im.size==want.size and ImageChops.difference(im.convert('L'),want).getbbox() is None,f['id']+' exact binary mask '+owner)
   for theme in ['day','night']:
    st=f.get('themes',{}).get(theme,{})
    check(bool(st),f['id']+' missing '+theme)
    check(set(st.get('obstacles',{}))==set(target['themes'][theme]['obstacles']),f['id']+' zone layers '+theme)
    layers=[('base',st.get('base'),None),('permanent',st.get('permanent'),'permanent')]+[(eid,path,eid)for eid,path in st.get('obstacles',{}).items()]
    for kind,rel,owner in layers:
     if not rel:errors.append(f'{f["id"]}/{theme}/{kind} missing');continue
     im=load(rel,size)
     if im is None or list(im.size)!=size:continue
     check(im.mode=='RGBA',rel+' must be RGBA');alpha=im.convert('RGBA').getchannel('A')
     if owner is None:check(alpha.getextrema()==(255,255),rel+' base must be opaque')
     elif owner in masks:
      check(alpha.getbbox() is not None,rel+' empty layer')
      check(ImageChops.multiply(alpha,ImageChops.invert(masks[owner])).getbbox() is None,rel+' ground alpha spills outside owner mask')
    for group in ['overhang','lighting']:
     check(group in st,theme+' must explicitly declare '+group)
     for obj in st.get(group,[]):
      owner=obj.get('owner');check(owner in masks and owner!='initial','optional object owner');check(obj.get('occlusion_policy')=='clip_to_unowned_at_runtime','optional overhang/light must not cover owned cells')
      check(bool(obj.get('id')) and 'anchorCell' in obj and 'file' in obj,'optional object metadata')
      if obj.get('file'):load(obj['file'],size)
result={'mode':'logic+production' if args.production else 'logic-only','checks':checks,'pass':not errors,'errors':errors,'productionReady':False,'limits':['No visual registration, seam, style or runtime validation.','Optional overhang/light consumer behavior requires runtime verification.','A passing file check alone never marks productionReady.']}
if args.report:args.report.write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
print(json.dumps(result,ensure_ascii=False));sys.exit(1 if errors else 0)
