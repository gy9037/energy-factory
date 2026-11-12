import {chromium} from '/Users/guoyong/AI开发项目/应用/浏览器自动化/node_modules/playwright/index.mjs';
import fs from 'node:fs';
const O='/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/g1-lower-v1';
const M=JSON.parse(fs.readFileSync(O+'/manifest.json','utf8'));
const browser=await chromium.launch({headless:true});const page=await browser.newPage({viewport:{width:1280,height:720},deviceScaleFactor:1});
await page.goto('file://'+O+'/index.html');fs.mkdirSync(O+'/screens',{recursive:true});
const decode=()=>page.evaluate(()=>Promise.all([...document.images].map(i=>i.decode())));
const visual=[];
for(const theme of ['day','night'])for(const rot of ['0','90','180','270']){
 await page.selectOption('#theme',theme);await page.selectOption('#rotation',rot);await decode();
 const file=`screens/before-after-1280x720-${theme}-r${rot}.png`;await page.screenshot({path:O+'/'+file});visual.push(file);
}
await page.selectOption('#theme','day');await page.selectOption('#rotation','0');await page.setViewportSize({width:1920,height:1080});await decode();
await page.screenshot({path:O+'/screens/before-after-1920x1080-day-r0.png'});
await page.setViewportSize({width:1280,height:720});await page.selectOption('#outline','selected');await page.selectOption('#rotation','90');await decode();await page.screenshot({path:O+'/screens/selected-r90-1280x720.png'});
await page.check('#animate');await decode();const animationImages=await page.locator('.rotor').count();await page.uncheck('#animate');
const measurements=[];
for(const a of M.assets){
 const data=fs.readFileSync(O+'/'+a.file).toString('base64');
 const m=await page.evaluate(async ({data,canvas})=>{
  const i=new Image();i.src='data:image/svg+xml;base64,'+data;await i.decode();const c=document.createElement('canvas');c.width=canvas[0]*4;c.height=canvas[1]*4;const ctx=c.getContext('2d');ctx.drawImage(i,0,0,c.width,c.height);const d=ctx.getImageData(0,0,c.width,c.height).data;let minx=c.width,miny=c.height,maxx=-1,maxy=-1,edge=0;
  for(let y=0;y<c.height;y++)for(let x=0;x<c.width;x++){if(d[(y*c.width+x)*4+3]>0){minx=Math.min(minx,x);miny=Math.min(miny,y);maxx=Math.max(maxx,x);maxy=Math.max(maxy,y);if(x===0||y===0||x===c.width-1||y===c.height-1)edge++}}
  return {bounds:[minx/4,miny/4,(maxx+1)/4,(maxy+1)/4],edgePixels:edge,nativeSize:[i.naturalWidth,i.naturalHeight]};
 },{data,canvas:a.canvas});measurements.push({id:a.id,file:a.file,...m});
}
// Static full sprite and body+phase-frame composition must agree at the fixed canvas anchor.
const compositions=[];
for(const rot of ['0','90','180','270'])for(const theme of ['day','night']){
 const g=M.geometry[rot];const b64=p=>fs.readFileSync(O+'/'+p).toString('base64');
 const data={g,full:b64(`assets/buildings/g1-r${rot}-${theme}-v004.svg`),body:b64(`assets/wind-body/g1-r${rot}-${theme}-rotorless.svg`),rotor:b64(`assets/motion/wind-rotor-${theme}-${String(g.phaseFrame).padStart(2,'0')}.svg`)};
 compositions.push({rot,theme,...await page.evaluate(async d=>{
  const imgs=await Promise.all([d.full,d.body,d.rotor].map(async b=>{let i=new Image();i.src='data:image/svg+xml;base64,'+b;await i.decode();return i}));
  let cs=[0,1].map(()=>{let c=document.createElement('canvas');c.width=d.g.canvas[0]*4;c.height=d.g.canvas[1]*4;return c});
  const a=cs[0].getContext('2d'),b=cs[1].getContext('2d');a.scale(4,4);b.scale(4,4);a.drawImage(imgs[0],0,0);b.drawImage(imgs[1],0,0);b.drawImage(imgs[2],d.g.rotorPivot[0]-50,d.g.rotorPivot[1]-50);
  const aa=a.getImageData(0,0,cs[0].width,cs[0].height).data,bb=b.getImageData(0,0,cs[1].width,cs[1].height).data;let mismatches=0,max=0;
  for(let i=0;i<aa.length;i+=4){let m=Math.max(...[0,1,2,3].map(k=>Math.abs(aa[i+k]-bb[i+k])));if(m>8)mismatches++;max=Math.max(max,m)}return {pixelsDifferentOver8:mismatches,maxChannelDifference:max};
 },data)});
}
const ui={animationImages,imagesDecoded:true,bodyOverflow:await page.evaluate(()=>document.documentElement.scrollWidth>innerWidth)};
fs.writeFileSync(O+'/render-verification.json',JSON.stringify({method:'Chromium SVG rasterization 4x / screenshot capture; not product runtime',measurements,compositions,ui,screens:visual},null,2));
console.log(JSON.stringify({assets:measurements.length,clipped:measurements.filter(x=>x.edgePixels>0).length,compositions,ui}));await browser.close();
