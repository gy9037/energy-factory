import {chromium} from '/Users/guoyong/AI开发项目/应用/浏览器自动化/node_modules/playwright/index.mjs';
import fs from 'node:fs';import {pathToFileURL} from 'node:url';
const O='/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack';
const D=JSON.parse(fs.readFileSync(O+'/english/startup-errors.en.json','utf8'));
const b=await chromium.launch({headless:true});const p=await b.newPage();const results=[],errors=[];p.on('pageerror',e=>errors.push(e.message));
for(const d of D.pages)for(const [w,h] of [[1280,720],[1920,1080]])for(const scale of [100,125,150]){
 await p.setViewportSize({width:w,height:h});await p.goto(pathToFileURL(O+'/pages-en/'+d.id+'/design.html').href+'?scale='+scale);await p.waitForFunction(()=>window.READY);await p.evaluate(()=>document.fonts.ready);
 const check=await p.evaluate(()=>{const c=document.querySelector('.card').getBoundingClientRect(),f=document.querySelector('footer').getBoundingClientRect();return {inBounds:c.top>=0&&c.bottom<=innerHeight&&c.left>=0&&c.right<=innerWidth,footerVisible:f.top>=0&&f.bottom<=innerHeight,bodyHeight:document.querySelector('.body').clientHeight,overflow:[...document.querySelectorAll('h1,p,button,li,footer,.head')].filter(n=>n.scrollWidth>n.clientWidth+2).map(n=>n.textContent),remainingChinese:/[\u3400-\u9fff]/.test(document.body.innerText),brokenImages:[...document.images].filter(i=>!i.complete||!i.naturalWidth).length}});
 if(scale===100)await p.screenshot({path:O+'/pages-en/'+d.id+'/'+(w===1280?'mockup.png':'mockup-1920.png')});
 await p.locator('details').evaluate(n=>n.open=true);const expanded=await p.evaluate(()=>({horizontal:document.querySelector('.body').scrollWidth>document.querySelector('.body').clientWidth+2,scrollable:document.querySelector('.body').scrollHeight>document.querySelector('.body').clientHeight}));
 await p.locator('footer button').first().click();await p.keyboard.press('Escape');
 results.push({id:d.id,w,h,scale,...check,expanded});
 fs.writeFileSync(O+'/english/startup-layout-qa.json',JSON.stringify({results,errors},null,2));
}
await p.setViewportSize({width:1280,height:720});await p.goto(pathToFileURL(O+'/pages-en/START-NEW-LOCK/design.html').href+'?scale=150');await p.getByRole('button',{name:'View lock information',exact:true}).click();await p.getByRole('button',{name:'Take over this location…',exact:true}).click();const disabled=await p.locator('#proceed').isDisabled();const focus=await p.locator('#back').evaluate(n=>n===document.activeElement);await p.locator('input[type=checkbox]').check();const enabled=await p.locator('#proceed').isEnabled();await p.keyboard.press('Escape');const noOperation=!(await p.locator('#result').innerText());
const interaction={takeoverInitiallyDisabled:disabled,defaultBackFocus:focus,enabledAfterExplicitCheck:enabled,escapeNoOperation:noOperation};
fs.writeFileSync(O+'/english/startup-layout-qa.json',JSON.stringify({results,errors,interaction},null,2));await b.close();console.log(JSON.stringify({cases:results.length,failures:results.filter(r=>!r.inBounds||!r.footerVisible||r.bodyHeight<40||r.overflow.length||r.remainingChinese||r.brokenImages||r.expanded.horizontal),errors,interaction}));
