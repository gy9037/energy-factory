# b09: merge all22 + route4+fixture2 manifests, copy the 6 carried comparison pages from B8 (B8 itself carried them unchanged from B7),
# re-hash every PNG/measurements file, and derive inset evidence. Writes only inside O.
import json,hashlib,pathlib,datetime,shutil
O=pathlib.Path(__file__).resolve().parent;B8=O.parent/'batch-08-claude-revision'
sha=lambda p:hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
a=json.loads((O/'render-manifest-all22.json').read_text());r=json.loads((O/'render-manifest-route4+fixture2.json').read_text());m8=json.loads((B8/'render-manifest.json').read_text())
assert a['inputHashes']==r['inputHashes'],'input hashes differ between runs'
mism=[];entries=[]
b8png={e['id']:e['sha256'] for e in m8['entries']}
for e in a['entries']+r['entries']:
  for k,p in [('sha256',e['png']),('measurementsSHA256',e['measurements'])]:
    if sha(O/p)!=e[k]:mism.append(p)
  for x in e['extraPngs']:
    if sha(O/x['png'])!=x['sha256']:mism.append(x['png'])
  e['source']='b09 rendered ('+('route4+fixture2' if e in r['entries'] else 'all22')+')'
  e['pngVsB08']='NEW (no b08 page)' if e['id'] not in b8png else ('byte-identical to b08' if b8png[e['id']]==e['sha256'] else 'changed vs b08')
  entries.append(e)
carried=[]
for e in m8['carriedEntries']:
  e=dict(e);pid=e['id'];src=B8/'pages'/pid;dst=O/'pages'/pid
  if dst.exists():shutil.rmtree(dst)
  shutil.copytree(src,dst)
  for k,p in [('sha256',e['png']),('measurementsSHA256',e['measurements'])]:
    if sha(O/p)!=e[k] or sha(B8/p)!=e[k]:mism.append('carried:'+p)
  e['source']='carried unchanged: copied from batch-08 pages/'+pid+' (B8 carried it unchanged from batch-07; b07 sources, hotfix label/rest 17/15, b07 detector). Not re-rendered in b09; the b09 detector (R01 chain) was NOT run on it.'
  note={'id':pid,'carriedFrom':str(src),'originallyFrom':str(O.parent/'batch-07-claude-revision'/'pages'/pid),'pngSHA256':e['sha256'],'measurementsSHA256':e['measurementsSHA256'],'b07InputHashes':e.get('b07InputHashes'),'reason':e['source']}
  (dst/'carried-from-b08.json').write_text(json.dumps(note,ensure_ascii=False,indent=1)+'\n')
  carried.append(e)
# inset evidence (item 2), derived from measurements cardInsets
ins=[];LU=round(1/64,3)+0.0005  # measurements are rounded to 3 decimals, so 1/64 px (0.015625) appears as 0.016
for e in entries:
  mm=json.loads((O/e['measurements']).read_text())
  for c in mm['cardInsets']:
    if c['route']:
      u,l=c['route']['upper'],c['route']['lower']
      ins.append({'page':e['id'],'card':c['id'],'outer':c['outer'],'nodeWidth':u['nodeWidth'],'upper':[u['leftOuter'],u['rightOuter']],'lower':[l['leftOuter'],l['rightOuter']],'upperPaddingBox':[u['leftPaddingBox'],u['rightPaddingBox']],
        'maxAbsLeftMinusRight':round(max(abs(u['leftOuter']-u['rightOuter']),abs(l['leftOuter']-l['rightOuter'])),4),'equalWithinOneLayoutUnit':max(abs(u['leftOuter']-u['rightOuter']),abs(l['leftOuter']-l['rightOuter']))<=LU+1e-9,'inPageFlag_leftEqualsRight_tol0.01':c['route']['leftEqualsRight']})
b8ins=[]
for pid in ['A-01-ROUTE-1280-125-day','A-01-ROUTE-1280-150-day','A-INCOME-PENDING-1280-100-night-guide-off','LAY-01-1280-150-night-U3']:
  mm=json.loads((B8/'pages'/pid/'measurements.json').read_text());g=mm['geometry']['route'][0];card=g['card']
  nodes=[x for x in mm['ink'] if x['parent']=='node' and x['text'] in ('发电','输电','接入','降压')]
  b8ins.append({'page':pid,'card':card,'nodeWidth':g['nodeWidth'],'leftOuter_calc':1+8,'rightOuter_calc':round(card[2]-(1+8+3*g['nodeWidth']+24),3),'note':'b08: nodes from padding box +8, width (W-40)/3 with outer W -> outer 9 / 7 (padding box 8 / 6)'})
(O/'inset-evidence.json').write_text(json.dumps({'convention':'card rect = outer box incl. 1px border; spec offsets measured from the outer edge; node width (W-16-24)/3 with W = outer width; CSS value = spec - 1',
 'tolerance':'equalWithinOneLayoutUnit uses 1/64 px (Chromium LayoutUnit) as 0.016 + 0.0005 because measurements are rounded to 3 decimals; fractional node widths (e.g. 94.667) are snapped to 1/64 px, leaving a 0.016 px residual on the right. The in-page flag leftEqualsRight used a 0.01 px tolerance and is false where that residual occurs; it is kept unaltered in measurements.json.',
 'b09':ins,'b08_for_comparison':b8ins},ensure_ascii=False,indent=1)+'\n')
m={'version':'R9d8-b09-20261109-v1','status':'review-candidate','engineRun':False,'visibleGUI':False,'renderer':a['renderer'],'browserVersion':a['browserVersion'],'deviceScaleFactor':1,'font':a['font'],
 'inputHashes':a['inputHashes'],'runs':{'all22':a['run'],'route4+fixture2':r['run']},'detectorRule':'b09 (b08 reference + enclosing containers of unbounded flex/grid items)','generatedAt':datetime.datetime.now(datetime.timezone.utc).isoformat(),
 'counts':{'renderedB09':len(entries),'carried':len(carried),'gatingPassRendered':sum(e['gatingPass'] for e in entries),'pngByteIdenticalToB08':sum(e['pngVsB08']=='byte-identical to b08' for e in entries),'pngChangedVsB08':sum(e['pngVsB08']=='changed vs b08' for e in entries),'pngNew':sum(e['pngVsB08'].startswith('NEW') for e in entries),'knownNoiseConsoleErrorsPerPage':sorted({e.get('knownNoise') for e in entries}),'nonNoiseErrors':sum(e['errors'] for e in entries)},
 'hashMismatches':mism,'entries':entries,'carriedEntries':carried}
(O/'render-manifest.json').write_text(json.dumps(m,ensure_ascii=False,indent=1)+'\n')
print(json.dumps(m['counts']),'mismatches',mism,'browser',m['browserVersion'])
print(json.dumps(ins,ensure_ascii=False)); print(json.dumps(b8ins,ensure_ascii=False))
