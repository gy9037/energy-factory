# b08: merge all22 + route4 manifests and the 6 carried B7 comparison pages into render-manifest.json; re-hash every PNG/measurements file (writes only inside O)
import json,hashlib,pathlib,datetime
O=pathlib.Path(__file__).resolve().parent;B7=O.parent/'batch-07-claude-revision'
sha=lambda p:hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
a=json.loads((O/'render-manifest-all22.json').read_text());r=json.loads((O/'render-manifest-route4.json').read_text());c7=json.loads((B7/'render-manifest-compare6.json').read_text())
assert a['inputHashes']==r['inputHashes']
mism=[]
entries=[]
for e in a['entries']+r['entries']:
  for k,p in [('sha256',e['png']),('measurementsSHA256',e['measurements'])]:
    if sha(O/p)!=e[k]:mism.append(p)
  for x in e['extraPngs']:
    if sha(O/x['png'])!=x['sha256']:mism.append(x['png'])
  e['source']='b08 rendered ('+('route4' if e in r['entries'] else 'all22')+')';entries.append(e)
carried=[]
for e in c7['entries']:
  e=dict(e);pid=e['id']
  for k,p in [('sha256',e['png']),('measurementsSHA256',e['measurements'])]:
    if sha(O/p)!=e[k] or sha(B7/p)!=e[k]:mism.append('carried:'+p)
  e['source']='carried unchanged from batch-07 (b07 sources, hotfix label/rest still 17/15); not re-rendered in b08 (decision §7(b)1 FILTERSCROLL kept as comparison evidence; 1920 current-scheme pages are its side-by-side baseline)'
  e['b07InputHashes']=c7['inputHashes'];e['b07Run']=c7['run']
  note={'id':pid,'carriedFrom':str(B7/'pages'/pid),'pngSHA256':e['sha256'],'measurementsSHA256':e['measurementsSHA256'],'b07InputHashes':c7['inputHashes'],'b07BrowserVersion':c7['browserVersion'],'reason':e['source']}
  (O/'pages'/pid/'carried-from-b07.json').write_text(json.dumps(note,ensure_ascii=False,indent=1)+'\n')
  carried.append(e)
m={'version':'R9d8-b08-20261108-v1','status':'review-candidate','engineRun':False,'visibleGUI':False,'renderer':a['renderer'],'browserVersion':a['browserVersion'],'deviceScaleFactor':1,'font':a['font'],
 'inputHashes':a['inputHashes'],'runs':{'all22':a['run'],'route4':r['run']},'generatedAt':datetime.datetime.now(datetime.timezone.utc).isoformat(),
 'counts':{'renderedB08':len(entries),'carriedB07':len(carried),'gatingPassRendered':sum(e['gatingPass'] for e in entries),'knownNoiseConsoleErrorsPerPage':sorted({e.get('knownNoise') for e in entries}),'nonNoiseErrors':sum(e['errors'] for e in entries)},
 'hashMismatches':mism,'entries':entries,'carriedEntries':carried}
(O/'render-manifest.json').write_text(json.dumps(m,ensure_ascii=False,indent=1)+'\n')
print(json.dumps(m['counts']),'mismatches',mism,'browser',m['browserVersion'])
