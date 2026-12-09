from pathlib import Path
import json
O=Path('/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack');A=O/'_authoring';L=O/'english';T=json.loads((L/'strings.en.json').read_text())
# Keep the Chinese scene logic intact; translate the completed design DOM, then reflow it.
js='const EN_STRINGS='+json.dumps(T,ensure_ascii=False,separators=(',',':')).replace('<','\\u003c')+''';
function englishText(s){let t=s.trim();if(EN_STRINGS[t])return s.replace(t,EN_STRINGS[t]);return s}
function applyEnglish(){document.documentElement.lang='en';document.body.classList.add('en');let walker=document.createTreeWalker(document.body,NodeFilter.SHOW_TEXT),n;while(n=walker.nextNode()){if(['STYLE','SCRIPT'].includes(n.parentElement.tagName))continue;n.textContent=englishText(n.textContent)}for(let el of document.querySelectorAll('[title],[aria-label],[placeholder]'))for(let attr of ['title','aria-label','placeholder'])if(el.hasAttribute(attr))el.setAttribute(attr,englishText(el.getAttribute(attr)));if(page.kind==='settings'){for(let b of document.querySelectorAll('button')){if(b.textContent==='Simplified Chinese')b.classList.remove('on');if(b.textContent==='English (design preview; not integrated)')b.classList.add('on')}}document.title=page.id+' · English design proposal';document.fonts.ready.then(()=>{positionWorld();for(let e of document.querySelectorAll("button"))e.childNodes.forEach(n=>{if(n.nodeType===3)n.textContent=englishText(n.textContent)});requestAnimationFrame(()=>requestAnimationFrame(()=>window.ENGLISH_READY=true))})}
applyEnglish();
'''
(L/'translate.en.js').write_text(js)
s=(A/'scene.html').read_text();s=s.replace('</style>','\n'+(L/'layout.en.css').read_text()+'</style>',1);s=s.replace('</body>', '<script>'+js+'</script></body>');(A/'scene-en.html').write_text(s)
print('English scene assembled',len(s))
