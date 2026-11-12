import {chromium} from '/Users/guoyong/AI开发项目/应用/浏览器自动化/node_modules/playwright/index.mjs';
import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
const root=path.resolve(import.meta.dirname,'..'), D=JSON.parse(fs.readFileSync(path.join(root,'_authoring/data.json'),'utf8'));
const mime={'.html':'text/html; charset=utf-8','.svg':'image/svg+xml','.png':'image/png','.json':'application/json','.css':'text/css','.js':'application/javascript'};
const server=http.createServer((req,res)=>{let uri=decodeURIComponent(new URL(req.url,'http://localhost').pathname);let file=path.resolve(root,'.'+uri);if(!file.startsWith(root+path.sep)){res.writeHead(403);return res.end()}if(fs.existsSync(file)&&fs.statSync(file).isDirectory())file=path.join(file,'index.html');if(!fs.existsSync(file)){res.writeHead(404);return res.end()}res.setHeader('Content-Type',mime[path.extname(file)]||'application/octet-stream');fs.createReadStream(file).pipe(res)});
await new Promise(r=>server.listen(0,'127.0.0.1',r));
const browser=await chromium.launch({headless:true});
const requested=process.argv[2],samples=['A-01','A-02','A-05','T-02','REG-LIST','H03','SET-AUTO','LAY-01','BUILD-ALL'];
const jobs=D.pages.flatMap(p=>p.variants.map(v=>({p,v}))).filter(({p,v})=>requested==='sample'?samples.includes(p.id)&&v.width===1280&&(v.scale===100||p.id==='A-02'&&v.scale===150)&&v.theme==='day':requested?requested.split(',').includes(p.id):true);
const reports=[];let next=0;
async function worker(){const page=await browser.newPage();while(next<jobs.length){const {p,v}=jobs[next++];await page.setViewportSize({width:v.width,height:v.height});const errors=[];page.removeAllListeners('pageerror');page.on('pageerror',e=>errors.push(e.message));await page.goto(`http://127.0.0.1:${server.address().port}/_authoring/scene.html?id=${p.id}&w=${v.width}&scale=${v.scale}&theme=${v.theme}`,{waitUntil:'load'});await page.evaluate(()=>Promise.all([...document.images].map(i=>i.decode().catch(()=>{}))));await page.waitForFunction(()=>window.READY===true);const checks=await page.evaluate(()=>({broken:[...document.images].filter(i=>!i.complete||!i.naturalWidth).map(i=>i.getAttribute('src')),textOverflow:[...document.querySelectorAll('.top,.footer,.maptools,.modalfoot,.modalhead')].filter(x=>x.scrollWidth>x.clientWidth+2).map(x=>({class:x.className,scroll:x.scrollWidth,client:x.clientWidth})),scene:window.SCENE,dialogs:[...document.querySelectorAll('.modal')].map(x=>{let r=x.getBoundingClientRect();return {x:r.x,y:r.y,w:r.width,h:r.height,inBounds:r.x>=0&&r.y>=0&&r.right<=innerWidth&&r.bottom<=innerHeight}})}));fs.mkdirSync(path.dirname(path.join(root,v.file)),{recursive:true});await page.screenshot({path:path.join(root,v.file)});reports.push({id:v.id,errors,...checks});if(reports.length%25===0)console.log('rendered',reports.length,'/',jobs.length);}await page.close()}
await Promise.all([worker(),worker(),worker()]);
const reportFile=path.join(root,'_authoring',requested==='sample'?'render-samples.json':'render-report.json');
const merged=requested&&requested!=='sample'&&fs.existsSync(reportFile)?[...JSON.parse(fs.readFileSync(reportFile,'utf8')).filter(r=>!reports.some(n=>n.id===r.id)),...reports]:reports;
fs.writeFileSync(reportFile,JSON.stringify(merged,null,2));
await browser.close();server.close();console.log(JSON.stringify({rendered:reports.length,errors:reports.filter(x=>x.errors.length||x.broken.length||x.textOverflow.length||x.dialogs.some(d=>!d.inBounds))}));
