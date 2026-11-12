import { chromium } from '/Users/guoyong/AI开发项目/应用/浏览器自动化/node_modules/playwright/index.mjs';
import fs from 'node:fs';
const k=setTimeout(()=>process.exit(3),60000);
const b=await chromium.launch({headless:true});const p=await b.newPage();
const css=fs.readFileSync(process.argv[2],'utf8');
await p.setContent(`<style>${css}</style><main id="canvas" style="width:1280px;height:720px"><button id="b-narrow" style="left:10px;top:200px;width:40px;height:30px;overflow:visible;justify-content:flex-start;padding:0"><span data-ink style="font-size:18px;line-height:28px">逐座升级不可用</span></button></main>`);
console.log(await p.evaluate(()=>{const s=document.querySelector('span');const tn=s.firstChild;const r=document.createRange();r.setStart(tn,0);r.setEnd(tn,1);const b=document.getElementById('b-narrow');return {rects:[...r.getClientRects()].map(q=>[q.x,q.y,q.width,q.height]),span:s.getBoundingClientRect().toJSON(),btn:b.getBoundingClientRect().toJSON(),ov:getComputedStyle(b).overflow, disp:getComputedStyle(s).display}}));
await b.close();clearTimeout(k);
