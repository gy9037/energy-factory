from pathlib import Path
from PIL import Image
import numpy as np,json,hashlib,datetime,csv
R=Path('/Users/guoyong/AI开发项目/Idea Lab/reactor-idle');P=R/'product/energy-factory-art-p2-r2';O=R/'research/2026-10-30-ui-design-pack/terrain-production-v3'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def arr(p,mode=None):
 im=Image.open(p);return np.asarray(im.convert(mode) if mode else im)
fields=json.loads((O/'_authoring/fields.source.json').read_text())['fields'];results=[];assets=[];inventory=[];errors=[]
for f in fields:
 id=f['id'];path=O/id;m=json.loads((path/'mapping.json').read_text());w,h=m['canvasPx'];owners=['initial','permanent']+[e['id'] for e in f['expansions']];masks={n:arr(path/'masks'/f'{n}.png') for n in owners}
 check={'id':id,'grid':[f['width'],f['height']],'initialRect':f['initial_rect'],'initialCells':f['initial_buildable_cells'],'expansionCounts':{e['id']:e['new_buildable_cells'] for e in f['expansions']},'canvas':[w,h]}
 check['binaryMasks']=all(set(np.unique(a)).issubset({0,255}) for a in masks.values())
 check['exclusiveFullCanvasPartition']=bool(np.all(sum(a.astype('uint16') for a in masks.values())==255))
 pm=arr(path/'masks/permanent-outer.png').astype('uint16')+arr(path/'masks/permanent-inner.png').astype('uint16');check['permanentSplitExact']=bool(np.array_equal(pm,masks['permanent']))
 expected=np.zeros((h,w),dtype='uint32');counts={o:0 for o in owners};badcell=[]
 for c in m['cells']:
  x,y,cw,ch=c['rect'];expected[y:y+ch,x:x+cw]=1+c['y']*f['width']+c['x'];counts[c['owner']]+=1
  if not np.all(masks[c['owner']][y:y+ch,x:x+cw]==255):badcell.append(c['id'])
  inventory.append([c['id'],id,c['x'],c['y'],c['zone'],c['owner'],x,y,cw,ch,1+c['y']*f['width']+c['x']])
 packed=arr(path/'masks/cell-id.png').astype('uint32');decoded=packed[:,:,0]+256*packed[:,:,1]+65536*packed[:,:,2];check['cellIdAtlasExact']=bool(np.array_equal(expected,decoded));check['cellMappingErrors']=badcell;check['countMatches']=counts['initial']==f['initial_buildable_cells'] and all(counts[e['id']]==e['new_buildable_cells'] for e in f['expansions'])
 del expected,packed,decoded,pm
 layers=['base-cleared','permanent-outer','permanent-inner']+[e['id'] for e in f['expansions']];check['layers']=[]
 for name in layers:
  day=arr(path/'day'/f'{name}.png','RGBA');night=arr(path/'night'/f'{name}.png','RGBA');alpha=day[:,:,3]
  allowed=(masks['permanent']==0) if name=='base-cleared' else (arr(path/'masks'/f'{name}.png')==255 if name.startswith('permanent-') else masks[name]==255)
  rec={'layer':name,'sizeMatch':list(day.shape[:2])==[h,w] and list(night.shape[:2])==[h,w],'alphaIdentical':bool(np.array_equal(alpha,night[:,:,3])),'nonEmpty':bool(np.any(alpha)),'outsideOwnerPixels':int(np.count_nonzero((alpha>0)&~allowed)),'basePartitionExact':bool(np.array_equal(alpha,255-masks['permanent'])) if name=='base-cleared' else None}
  for theme in ['day','night']:
   p=path/theme/f'{name}.png'
   assets.append({'id':f'{id}-{theme}-{name}','field':id,'theme':theme,'role':'clearable-ground' if name=='base-cleared' else ('permanent' if name.startswith('permanent-') else 'removable-obstacle'),'owner':None if name=='base-cleared' else ('permanent' if name.startswith('permanent-') else name),'file':str(p.relative_to(O)),'composition':str((path/'placements.json').relative_to(O)),'canvasPx':[w,h],'mapOriginPx':[200,150],'cellPx':[100,75],'sha256':sha(p),'bytes':p.stat().st_size,'alpha':'RGBA','collisionSource':False})
  check['layers'].append(rec)
  del day,night,alpha,allowed
 check['removals']=[]
 for theme in ['day','night']:
  before=arr(path/'states'/f'{theme}-stage-0.png','RGBA')
  for i,e in enumerate(f['expansions'],1):
   after=arr(path/'states'/f'{theme}-stage-{i}.png','RGBA');changed=np.any(before!=after,axis=2);check['removals'].append({'theme':theme,'expansion':e['id'],'changedPixels':int(np.count_nonzero(changed)),'changedOutsideOwner':int(np.count_nonzero(changed&(masks[e['id']]==0)))});before=after
  del before
 check['objectCount']=len(json.loads((path/'placements.json').read_text()));check['clearedReferenceExact']=bool(np.array_equal(arr(path/'states'/f'day-stage-{len(f["expansions"])}.png','RGBA'),arr(path/'qa/reference-clean-day.png','RGBA')));check['allStatesOpaque']=all(np.all(arr(p,'RGBA')[:,:,3]==255) for p in (path/'states').glob('*.png')); check['pass']=check['clearedReferenceExact'] and check['allStatesOpaque'] and check['binaryMasks'] and check['exclusiveFullCanvasPartition'] and check['permanentSplitExact'] and check['cellIdAtlasExact'] and not badcell and check['countMatches'] and all(x['sizeMatch'] and x['alphaIdentical'] and x['nonEmpty'] and x['outsideOwnerPixels']==0 and (x['basePartitionExact'] is not False) for x in check['layers']) and all(x['changedPixels']>0 and x['changedOutsideOwner']==0 for x in check['removals'])
 if not check['pass']:errors.append(f'{id} pixel checks failed')
 results.append(check);print(id,'PASS' if check['pass'] else 'FAIL',flush=True)
 for p in sorted((path/'masks').glob('*.png')):
  im=Image.open(p);assets.append({'id':f'{id}-mask-{p.stem}','field':id,'role':'cell-id-atlas' if p.stem=='cell-id' else 'mask','file':str(p.relative_to(O)),'pixelSize':list(im.size),'mode':im.mode,'sha256':sha(p),'bytes':p.stat().st_size,'filter':'nearest','mipmaps':False,'sRGB':False,'collisionSource':False,'authoritativeSource':'fields.source.json; mask is derived evidence only'})
 for p in sorted((path/'states').glob('*.png')):
  assets.append({'id':f'{id}-preview-{p.stem}','field':id,'role':'preview-only','file':str(p.relative_to(O)),'pixelSize':[w,h],'sha256':sha(p),'bytes':p.stat().st_size,'collisionSource':False})
with (O/'cell-mapping.csv').open('w') as f:
 writer=csv.writer(f);writer.writerow(['cellId','field','x','y','symbol','owner','leftPx','topPx','widthPx','heightPx','packedId']);writer.writerows(inventory)
unchanged=[]
for f in fields:
 for p in [O/f['id']/'mapping.json',*sorted((O/f['id']/'masks').glob('*.png'))]:
  previous=O.parent/'terrain-production-v1'/p.relative_to(O)
  same=sha(p)==sha(previous);unchanged.append({'file':str(p.relative_to(O)),'byteIdentical':same})
  if not same:errors.append('geometry changed:'+str(p.relative_to(O)))
protection=json.loads((O/'_authoring/product-protection.json').read_text());changed=[k for k,v in protection.items() if not(P/k).exists() or sha(P/k)!=v]
verification={'revision':'terrain-production-v3','checkedAt':datetime.datetime.now(datetime.timezone.utc).isoformat(),'status':'pass' if not errors else 'needs-fix','scope':'asset geometry, raster alpha, ownership removal, source preservation; not product runtime','errors':errors,'v1GeometryPreservation':unchanged,'fields':results,'cellCount':len(inventory),'assetCount':len(assets),'productSourceChangesObserved':changed,'productWrittenByThisTask':False,'sourceFieldsCurrentHash':sha(P/'content/formal-f1-content-1.0.1/fields.json'),'sourceFieldsSnapshotHash':sha(O/'_authoring/fields.source.json'),'visualReview':'see visual-review.json; not inferred from pixel tests','productRuntimeVerified':False}
(O/'verification.json').write_text(json.dumps(verification,ensure_ascii=False,indent=2));(O/'asset-inventory.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2));print('summary',verification['status'],'assets',len(assets),'cells',len(inventory),'source changes',len(changed),flush=True)
