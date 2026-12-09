from pathlib import Path
import json,base64,hashlib,re,datetime
O=Path(__file__).resolve().parents[1];A=O/'_authoring'
d=json.loads((A/'data.json').read_text());html=(O/'index.html').read_text();script=(A/'portal.js').read_text()
paths=sorted(set([a['file'] for a in d['assets']]+[f for p in d['pages'] for v in p['variants'] for f in [v['file'],v.get('actual')] if f]))
index={};blobs={}
for f in paths:
 raw=(O/f).read_bytes();key=hashlib.sha256(raw).hexdigest();index[f]=key
 if key not in blobs:blobs[key]='data:'+('image/svg+xml' if f.endswith('.svg') else 'image/png')+';base64,'+base64.b64encode(raw).decode()
script=re.sub(r'src="\$\{([^}]+)\}"',r'src="${embeddedImage(\1)}"',script)
script=script.replace("'审核自动保存在此浏览器；建议完成一组后导出 JSON。'","'离线单文件：审核保存在此浏览器；更换文件位置前请导出 JSON。'")
assert (A/'portal.js').read_text() in html
injection='const EMBED_INDEX='+json.dumps(index,separators=(',',':'))+';const EMBED_IMAGES='+json.dumps(blobs,separators=(',',':'))+';function embeddedImage(path){return EMBED_IMAGES[EMBED_INDEX[path]]||path;}\n'
html=html.replace((A/'portal.js').read_text(),injection+script)
html=html.replace('<title>Energy Factory · 全界面设计审核</title>','<title>Energy Factory · 离线完整设计审核</title>')
f=O/'energy-factory-review-r3.html';f.write_text(html)
report={'generatedAt':datetime.datetime.now(datetime.timezone.utc).isoformat(),'file':str(f),'bytes':f.stat().st_size,'embeddedPaths':len(paths),'uniqueImages':len(blobs),'sourceFilesUnchanged':True,'imagesReencoded':False,'localServerRequired':False}
(A/'standalone-export-r3.json').write_text(json.dumps(report,ensure_ascii=False,indent=2));print(json.dumps(report,ensure_ascii=False))
