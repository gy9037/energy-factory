import { chromium } from '/Users/guoyong/AI开发项目/应用/浏览器自动化/node_modules/playwright/index.mjs';
import fs from 'node:fs';import path from 'node:path';import {fileURLToPath,pathToFileURL} from 'node:url';import crypto from 'node:crypto';
const O=path.dirname(fileURLToPath(import.meta.url));const sha=p=>crypto.createHash('sha256').update(fs.readFileSync(p)).digest('hex');
const browser=await chromium.launch({headless:true});const page=await browser.newPage({viewport:{width:1280,height:720},deviceScaleFactor:1});const errors=[];page.on('pageerror',e=>errors.push(String(e)));
const cases=process.argv.includes('--all')?[...['day','night'].flatMap(theme=>['G3','G4','G5','G6','S3','U1','U2','U3'].map(kind=>({page:'LAY',ui:150,theme,kind}))),...[125,150].flatMap(ui=>['day','night'].map(theme=>({page:'DEV',ui,theme}))),...['off','on'].map(guide=>({page:'PENDING',ui:100,theme:'night',guide}))]:[{page:'LAY',ui:150,theme:'night',kind:'U3'},{page:'DEV',ui:150,theme:'night'},{page:'PENDING',ui:100,theme:'night',guide:'on'}];
const all=[];
for(const c of cases){
 const id=`${c.page==='PENDING'?'A-INCOME-PENDING':c.page==='LAY'?'LAY-01':'DEV-ALERT'}-1280-`+c.ui+'-'+c.theme+(c.kind?'-'+c.kind:'')+(c.guide?'-guide-'+c.guide:'');
 await page.goto(pathToFileURL(path.join(O,'scene.html')).href+'?'+new URLSearchParams(c));await page.evaluate(async()=>{await document.fonts.ready;await Promise.all([...document.images].map(i=>i.decode().catch(()=>{})));});
 const metrics=await page.evaluate(()=>{
  const rect=e=>{const r=e.getBoundingClientRect();return [r.x,r.y,r.width,r.height]};let ink=[];
  const cv=document.createElement('canvas'),ctx=cv.getContext('2d');
  for(const e of document.querySelectorAll('[data-ink]')){let s=getComputedStyle(e),r=e.getBoundingClientRect(),host=e.closest('.scroll,.buildscroll,.list64'),hr=host?.getBoundingClientRect();
   let visible=r.width>0&&r.height>0&&r.right>0&&r.left<1280&&r.bottom>0&&r.top<720&&(!hr||(r.top<hr.bottom&&r.bottom>hr.top));
   ctx.font=`${s.fontStyle} ${s.fontWeight} ${s.fontSize} ${s.fontFamily}`;const t=e.textContent,m=ctx.measureText(t),lh=parseFloat(s.lineHeight),fa=m.fontBoundingBoxAscent??m.actualBoundingBoxAscent,fd=m.fontBoundingBoxDescent??m.actualBoundingBoxDescent;
   const baseline=(lh-fa-fd)/2+fa;const glyphTop=baseline-m.actualBoundingBoxAscent,glyphBottom=baseline+m.actualBoundingBoxDescent;
   ink.push({text:t,rect:rect(e),font:s.fontFamily,fontSize:parseFloat(s.fontSize),weight:s.fontWeight,lineHeight:lh,advance:m.width,ink:[-m.actualBoundingBoxLeft,glyphTop,m.actualBoundingBoxRight+m.actualBoundingBoxLeft,glyphBottom-glyphTop],fontAscent:fa,fontDescent:fd,visible,scrollHosted:!!host,inkInLine:glyphTop>=-.01&&glyphBottom<=lh+.01,wrap:getComputedStyle(e).whiteSpace,host:host?.id||null});
  }
  return {geometry:window.GEOMETRY,rects:Object.fromEntries([...document.querySelectorAll('[data-rect]')].map(e=>[e.id,rect(e)])),ink,images:[...document.images].map(i=>({src:i.src,loaded:i.complete&&i.naturalWidth>0})),missingImages:[...document.images].filter(i=>!i.complete||!i.naturalWidth).map(i=>i.src),scrolls:[...document.querySelectorAll('.scroll,.buildscroll,.list64')].map(e=>({id:e.id,rect:rect(e),clientHeight:e.clientHeight,scrollHeight:e.scrollHeight,clientWidth:e.clientWidth,scrollWidth:e.scrollWidth})),deviceScale:devicePixelRatio,fontsReady:document.fonts.status};
 });
 const session=await page.context().newCDPSession(page);await session.send('DOM.enable');await session.send('CSS.enable');const {root}=await session.send('DOM.getDocument');const {nodeIds}=await session.send('DOM.querySelectorAll',{nodeId:root.nodeId,selector:'[data-ink]'});let fonts=[];for(const nodeId of nodeIds.slice(0,16)){fonts.push((await session.send('CSS.getPlatformFontsForNode',{nodeId})).fonts);}await session.detach();
 metrics.platformFonts=fonts;metrics.id=id;metrics.renderedAt=new Date().toISOString();metrics.browser=browser.version();metrics.sourceHashes=Object.fromEntries(['scene.html','scene.js','scene.css','inputs.json'].map(x=>[x,sha(path.join(O,x))]));metrics.errors=errors.slice();
 const dir=path.join(O,'pages',id);fs.mkdirSync(dir,{recursive:true});await page.screenshot({path:path.join(dir,'mockup.png')});metrics.pngSHA256=sha(path.join(dir,'mockup.png'));
 fs.writeFileSync(path.join(dir,'measurements.json'),JSON.stringify(metrics,null,2));all.push({id,condition:c,png:`pages/${id}/mockup.png`,sha256:metrics.pngSHA256,measurements:`pages/${id}/measurements.json`,missingImages:metrics.missingImages.length,inkFailures:metrics.ink.filter(x=>x.visible&&!x.inkInLine).map(x=>({text:x.text,fontSize:x.fontSize,lineHeight:x.lineHeight,ink:x.ink}))});
 console.log(JSON.stringify(all.at(-1)));}
await browser.close();fs.writeFileSync(path.join(O,process.argv.includes('--all')?'render-manifest.json':'probe-manifest.json'),JSON.stringify({version:'R9d8-b05-20261106-v1',status:'review-candidate',engineRun:false,visibleGUI:false,renderer:'headless Chromium',entries:all},null,2));
