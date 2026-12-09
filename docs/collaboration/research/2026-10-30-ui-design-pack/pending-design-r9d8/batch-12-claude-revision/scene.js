// R9d8-b11-20261109-v1 (derived from b10 scene.js; differences listed in CHANGES.md)
// b10 item 1: font = Source Han Sans CN (scene.css @font-face SHSCN). 600 roles carry class w6 (CSS weight 600 -> Medium face, decision §10.2); everything else 400 -> Regular.
//  600 roles (R9d4.md:122-125, R9d3.md:63/65/86/119/129, R9d4.md:52): card titles, page / right-column titles, path node names, key amounts/values, primary button text, build-card names.
// b09 item 2 (card coordinate convention): a card rect [x,y,W,H] is the OUTER box incl. its 1px border. Every spec offset measured 'from the card top/left'
//  (row frames R9d4.md:48-54 and §3 :98-102, paddings R9d3.md:64, R9d.md:57/59 sums) is measured from that outer edge, the border counts inside the offset,
//  and W in node-width formulas is the outer width. CSS absolute children are relative to the padding box, so CSS value = spec value - CARD_BORDER.
//  Edge-flush layouts without a spec offset (bottom-actions right alignment, palette/draft-list flow lists) and the DEV page (B6 authoring paddings) are not offset lists and stay unchanged.
const CARD_BORDER=1,bb=v=>v-CARD_BORDER;
const D=window.INPUT, Q=new URLSearchParams(location.search), kind=Q.get('page')||'LAY', ui=+(Q.get('ui')||150), theme=Q.get('theme')||'night', guide=Q.get('guide')==='on', chosen=Q.get('kind')||'U3';
// b07: window size parameter (DEV comparison renders 1280x720 and 1920x1080); variant=filterscroll moves only the DEV filter row into the scroll body (B1).
const VW=+(Q.get('w')||1280), VH=VW===1920?1080:720, variant=Q.get('variant')||'current';
// b11: top-bar wallet value; default 980 (unchanged pages), EXP-04 uses the fixture balance 400 (wallet stays 400 weight, decision §11.3).
const BAL=kind==='EXP'?window.INPUT.exp04.fixture.balance:980;
const B=Object.fromEntries(D.buildings.map(x=>[x.id,x]));
const esc=x=>String(x).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const px=r=>`left:${r[0]}px;top:${r[1]}px;width:${r[2]}px;height:${r[3]}px;`;
const image=(src,style='',cl='')=>`<img src="${src}" style="${style}" class="${cl}" draggable="false">`;
const ic=(name,n=20)=>image(D.icons['icon-'+name]||D.icons[name],`width:${n}px;height:${n}px;`,'icon');
const money=(v,n=20,fs=null,lh=null,tgt='',w6=false)=>`<span class="money">${ic('coins',n)}<span data-ink${w6?' class="w6"':''}${tgt?` data-target="${tgt}"`:''}${fs?` style="font-size:${fs}px;line-height:${lh}px"`:''}>${esc(v)}</span></span>`;
// b07 B3: check mark is a vector icon (no font glyph). Same path is used in the LAY legend and the map legal markers.
const CHECK_D='M3.2 8.4L6.6 11.6L12.8 4.6';
const checkIcon=(n,color,cls='chk',extra='')=>`<svg class="${cls}" data-vicon="check" style="width:${n}px;height:${n}px;${extra}" viewBox="0 0 16 16"><path d="${CHECK_D}" fill="none" stroke="${color}" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/></svg>`;
// b07 R03: footprint label. Rectangle (cells == W*H) -> "W×H"; non-rectangular -> shape + cell count (user decision: "L 形 · 3 格"); never a bounding box for non-rectangles.
function footprintLabel(cells){const w=Math.max(...cells.map(c=>c[0]))+1,h=Math.max(...cells.map(c=>c[1]))+1,n=cells.length;if(n===w*h)return `${w}×${h}`;
 const has=(x,y)=>cells.some(c=>c[0]===x&&c[1]===y);let shape='异形';
 if(n===3&&w===2&&h===2)shape='L 形';
 else if(n===4&&((w===3&&h===2)||(w===2&&h===3))){const deg=cells.map(([x,y])=>[[1,0],[-1,0],[0,1],[0,-1]].filter(([dx,dy])=>has(x+dx,y+dy)).length);if(deg.includes(3))shape='T 形';else if(deg.filter(d=>d===1).length===2)shape=(has(0,0)&&has(w-1,h-1)&&!(has(w-1,0)&&has(0,h-1)))?'Z 形':'L 形';}
 return `${shape} · ${n} 格`;}
window.FOOTPRINT_LABELS=Object.fromEntries(D.buildings.map(b=>[b.id,footprintLabel(b.footprint_r0)]));
// b06 F01: R9d4 §4 surface.income — local endpoints (0,.32)->(1,.68), projected linear, clamped outside (CSS stops clamp natively).
const incomeGradient=(w,h)=>{const vx=w,vy=.36*h,len=Math.hypot(vx,vy),th=Math.atan2(vx,-vy),L=Math.abs(w*Math.sin(th))+Math.abs(h*Math.cos(th)),a=L/2-len/2,b=L/2+len/2;window.GEOMETRY.incomeGradient={rect:[w,h],p0:[0,.32*h],p1:[w,.68*h],cssAngleDeg:th*180/Math.PI,gradientLineLength:L,stopsPx:[a,b],colors:['#223C38','#172B30'],origin:'border-box'};return `background-image:linear-gradient(${(th*180/Math.PI).toFixed(4)}deg,#223C38 ${a.toFixed(3)}px,#172B30 ${b.toFixed(3)}px);`;};
const line=(text,size=18,lh=28,extra='',tgt='',w6=false)=>`<span data-ink${w6?' class="w6"':''}${tgt?` data-target="${tgt}"`:''} style="font-size:${size}px;line-height:${lh}px;${extra}">${esc(text)}</span>`;
const box=(id,r,cls,body,extra='')=>`<section id="${id}" data-rect="${id}" class="box ${cls}" style="${px(r)}${extra}">${body}</section>`;
// b10: primary (gold) button text is a 600 role (R9d3.md:65, R9d4.md:125); normal/disabled buttons stay 400.
const button=(id,text,r,cls='',size=18,attrs='')=>`<button id="${id}" data-rect="${id}" class="${cls}" style="${px(r)}font-size:${size}px;line-height:${size+10}px;"${attrs}>${line(text,size,size+10,'','action-'+id,/\bprimary\b/.test(cls))}</button>`;
const fsize=ui===150?18:ui===125?16:14;
// b06: 'build' icon key absent from inputs (B5 rendered a broken <img>); _authoring/scene.js navs uses 'land' for 建造 (R9d3 §1.2 叠层地块图标)
const navs=[['land','建造'],['region','区域'],['operations','运营'],['research','研究'],['devices','设备']];
function chrome(mode='main'){
 let top=56,nav=64,foot=40;if(mode==='mainhi')foot=32; // b08 (b09 R03 citation fix: was ':24'): R9d4.md:15 status bar 32 (y688) at UI125/150
 if(mode==='dev'){top=ui===125?70:84;nav=ui===125?72:80;foot=ui===125?48:54;}
 let out=box('top',[0,0,VW,top],'top',`<div class="brand">${ic('energy',28)}<div>${line('能源工厂',18,24)}<small>经营与建设</small></div></div><div class="time">${ic('clock',18)}${line('第 1 天 · 06:00',14,24)}${line('早高峰',11,20)}</div><div class="wallet">${money(BAL,18)}</div><div class="rp">${ic('rp',18)}${line('0',14,24)}${line('研究点',12,20)}</div><div class="topright">${line('已保存',12,20)}${ic('notifications',20)}${ic('help',20)}${ic('settings',20)}</div>`);
 out+=box('nav',[0,top,nav,VH-top-foot],'nav',navs.map(([k,t],i)=>`<div class="navitem ${mode==='dev'?i===4?'active':'':i===0?'active':''}">${ic(k,24)}${line(t,12,20)}</div>`).join('')+`<div class="navbottom">${ic('tutorial',24)}${line('教程',12,20)}${ic('settings',24)}${line('设置',12,20)}</div>`);
 out+=box('status',[0,VH-foot,VW,foot],'status',`${line('供电链完整',12,20,'color:#a4dfb5')}${line(`主题：${theme==='night'?'手动夜晚':'白天'} · 演示布局`,12,20)}${line('鼠标悬停查看 · M 移动 · R 旋转 · Esc 返回',12,20)}<span class="spacer"></span>${line('教程　帮助　通知历史',12,20)}`);
 return out;
}
function mapView(id,r,{legal=false,preview=false}={}){
 const [x,y,w,h]=r;let iy=Math.ceil((h-432)/2),ix=(w-576)/2;
 if(iy-7.2<8)iy=Math.ceil(15.2);
 const origin=[ix-144,iy-108];const ground=[ix-288,iy-216,1440,864];
 let body=D.terrain[theme].map(src=>image(src,px(ground),'terrain')).join('');
 let occupied=new Set();for(const d of D.devices)for(const [fx,fy] of B[d.kind].footprint_r0)occupied.add(`${d.x+fx},${d.y+fy}`);
 for(const d of D.devices){let sp=D.sprites[d.kind][theme],g=sp.geom;let sr;
 if(d.kind==='G1')sr=[origin[0]+(d.x+.5)*72-62*.72,origin[1]+(d.y+.5)*54-219*.72,124*.72,321*.72];
 else sr=[origin[0]+d.x*72-g[2]*.72,origin[1]+d.y*54-g[3]*.72,g[0]*.72,g[1]*.72];
 body+=image(sp.url,px(sr)+`z-index:${20+d.y};`,'sprite');}
 let legalCoords=[];
 if(legal){for(let gy=2;gy<10;gy++)for(let gx=2;gx<10;gx++){
 const cells=B[chosen].footprint_r0.map(([dx,dy])=>[gx+dx,gy+dy]);if(cells.every(([xx,yy])=>xx>=2&&xx<10&&yy>=2&&yy<10&&!occupied.has(`${xx},${yy}`)))legalCoords.push([gx,gy]);}
 if(preview){let p=D.sprites[chosen][theme],g=p.geom;let rr=[origin[0]+2*72-g[2]*.72,origin[1]+8*54-g[3]*.72,g[0]*.72,g[1]*.72];body+=image(p.url,px(rr)+'opacity:.65;z-index:50;','sprite');body+=`<div style="${px([origin[0]+144,origin[1]+432,216,108])}border:2px solid #f2dca1;z-index:51;position:absolute"></div>`;}
 // b07 B3: legal marker = 16px badge drawn with CSS + vector check (no ✓ glyph, no font dependency)
 for(const [xx,yy] of legalCoords){let cx=origin[0]+(xx+.5)*72,cy=origin[1]+(yy+.5)*54;body+=`<span class="legal" style="left:${cx-8}px;top:${cy-8}px" data-legal="${xx},${yy}">${checkIcon(14,'#163c27','legalchk')}</span>`;}}
 window.GEOMETRY.map={rect:r,I:[x+ix,y+iy,576,432],U:[x+ix+22.68,y+iy-7.2,26.64,26.64],E:[x+ix,y+iy-7.2,576,439.2],T:[x+ground[0],y+ground[1],1440,864],scale:75,cell:[72,54],initialComplete:true,legalOrigins:legalCoords,deviceCount:8,theme,artApproval:false};
 return box(id,r,'map',body);
}
// b07 B7: one arrow rule for 100/125/150 and for main/LAY path cards:
//  horizontal slot = 12px (R9d4.md:51 main 125/150, R9d4.md:100 + R9d.md:57 LAY), node width = (W-16-24)/3;
//  arrows are vector strokes sized to the slot (12×10 horizontal; vertical = the locked inter-row gap), never font glyphs.
//  At 100% this replaces the 18px text glyph of R9d3.md:66 (its intent "不省略箭头来省宽" kept: all five arrows always drawn).
// b09 item 1: main-interface node state word = '健康' (R9d4.md:51 main semantics 健康/缺少/风险; R9d3.md:59 same for 100%). The draft card keeps '齐全' (R9d4.md:110).
// b09 item 2: all offsets inside the card are outer-edge offsets (see CARD_BORDER); node width (W-16-24)/3 with W = outer width -> left inset 8 = right inset 8 from the outer edge (7 = 7 inside the border).
// b08 item 7: mode 'mainhi' = main-interface path card at UI125/150, row boxes per R9d4.md:51 (title y8/h28; rows y40/h56 and y108/h56; vertical slot y96/h12;
//  name/status 28 each; name 18/20, status 14/16 for 125/150; node width (W-16-24)/3, horizontal slot 12). Same B7 arrow rule, no new rule.
function route(r,large=false,states='健康',mode=null){
 mode=mode||(large?'lay':'main100');const hi=mode==='mainhi';
 const P=mode==='lay'?{nh:52,ty:34,by:94,tTop:6,tLeft:12,tFs:20,tLh:28,nFs:20,nLh:26,sFs:18,sLh:26,title:'草稿供电路径'}
  :hi?{nh:56,ty:40,by:108,tTop:8,tLeft:8,tFs:ui===150?20:18,tLh:28,nFs:ui===150?20:18,nLh:28,sFs:ui===150?16:14,sLh:28,title:'供电路径'}
  :{nh:43,ty:44,by:107,tTop:12,tLeft:12,tFs:14,tLh:24,nFs:12,nLh:20,sFs:11,sLh:18,title:'供电路径'};
 const slot=12,cw=(r[2]-16-2*slot)/3,nh=P.nh,ty=P.ty,by=P.by,stroke='#9fcab8';
 const names=['发电','升压','输电','降压','配电','接入'];let body=`<h3 style="left:${bb(P.tLeft)}px;top:${bb(P.tTop)}px;">${line(P.title,P.tFs,P.tLh,'','',true)}</h3>`;
 names.forEach((name,i)=>{let col=i<3?i:5-i,row=i<3?ty:by;body+=`<div class="node" style="left:${bb(8+col*(cw+slot))}px;top:${bb(row)}px;width:${cw}px;height:${nh}px">${line(name,P.nFs,P.nLh,'','',true)}${line(states,P.sFs,P.sLh,'color:#A8D6B4')}</div>`;});
 const hx1=8+cw,hx2=8+2*cw+slot,vx=8+2*(cw+slot)+cw/2,vy=ty+nh,vh=by-ty-nh;
 const svg=(x,y,w,h,d,dir)=>`<svg class="varrow" data-varrow="${dir}" style="position:absolute;left:${bb(x)}px;top:${bb(y)}px;width:${w}px;height:${h}px" viewBox="0 0 ${w} ${h}"><path d="${d}" fill="none" stroke="${stroke}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>`;
 const H=(x,y,dir)=>svg(x,y-5,slot,10,dir>0?'M1 5H11M7 1L11 5L7 9':'M11 5H1M5 1L1 5L5 9',dir>0?'right':'left');
 // vertical arrow: fills the locked gap (LAY 8, main-100 20) leaving 1px clearance at each end when the gap allows it
 const pad=vh>=12?2:0,va=vh-2*pad;
 body+=H(hx1,ty+nh/2,1)+H(hx2,ty+nh/2,1)+H(hx2,by+nh/2,-1)+H(hx1,by+nh/2,-1)+svg(vx-6,vy+pad,12,va,`M6 1V${va-1}M2 ${va-4}L6 ${va-1}L10 ${va-4}`,'down');
 window.GEOMETRY.route=window.GEOMETRY.route||[];window.GEOMETRY.route.push({card:r,large,slot,nodeWidth:cw,verticalGap:vh,verticalArrow:[vx-6,vy+pad,12,va],rule:'B7 unified: slot12 vector arrows at all scales',convention:'b09: outer-box offsets; node width (W-16-24)/3, W = outer width; CSS = spec - 1',insetSpec:{leftOuter:8,rightOuter:r[2]-(8+3*cw+2*slot)},states,mode,ui,fonts:{title:[P.tFs,P.tLh],name:[P.nFs,P.nLh],state:[P.sFs,P.sLh]}});
 return box('path',r,'card',body);
}
// b09 item 3: long-name / large-amount FIXTURE (test sample only, not product copy, not an economy value). URL fixture=long puts one synthetic card
//  right after the chosen card and drops the other catalogue cards, so the list content stays shorter than the 280px list viewport (no scroll cut) and the
//  .cardrow1/.cardrow2 wrap rules are exercised in the real LAY palette geometry. Name/amount/footprint are deliberately oversized.
const FIXTURE=Q.get('fixture')==='long'?{id:'FIXTURE-LONG',name:'样例：超长建筑名称换行测试用高压直流换流站',purchase_C:'12345678901234',footprint:'L 形 · 3 格',status:'未解锁',menu:'S3'}:null;
function buildCard(k){
 const f=k==='FIXTURE-LONG'?FIXTURE:null,name=f?f.name:B[k].name,amount=f?f.purchase_C:B[k].purchase_C,fp=f?f.footprint:window.FOOTPRINT_LABELS[k],st=f?f.status:(B[k].unlock==='T1-00'?'可规划':'未解锁'),menu=f?f.menu:k;
 return `<div class="buildcard ${k===chosen?'chosen':''}"${f?' id="fixture-card" data-rect="fixture-card" data-fixture="long"':''}>${image(D.menus[menu][theme],'width:42px;height:42px;')}<div style="flex:1;min-width:0"><div class="cardrow1">${line(name,18,28,'',f?'fixture-name':'',true)}<span class="spacer"></span>${line(st,14,28,'color:#b9b497','card-status')}</div><div class="cardrow2">${money(amount,20,null,null,f?'fixture-amount':'')}${line(fp,18,28,'',f?'fixture-footprint':'')}</div></div></div>`;}
function layout(){
 const s=150;const listIds=FIXTURE?[chosen,'FIXTURE-LONG']:[chosen,...D.buildings.map(b=>b.id).filter(k=>k!==chosen)];let out=box('draftHead',[12,12,1256,56],'panel',`${line('布局草稿',27,36,'','',true)}${line('草稿最新预览 · 未应用 · 经营继续',18,28,'color:#a2bcc6')}<span class="spacer"></span>${line('关闭　×',18,28)}`,'display:flex;align-items:center;padding:0 12px;gap:16px;');
 // b07 R02: build card = row1 name + right-end short status (R9d.md:45); row2 coin+amount and footprint.
 out+=box('palette',[12,76,288,400],'card',`<div class="palettehead">${line('选择建筑',20,28,'','',true)}</div><div class="filters">${['全部','发电','散热','电网'].map((v,i)=>`<button class="${i===0?'chosen':''}">${line(v,18,28)}</button>`).join('')}</div><div id="building-list" class="buildscroll">${listIds.map(k=>buildCard(k)).join('')}</div><button class="endplace">${line('结束放置',18,28)}</button>`);
 out+=box('draft-list',[12,484,288,128],'card',`<div class="tabrow"><button>差额</button><button>图纸</button></div><div class="list64">${line('保留 8 台 · 尚未新增',16,26)}<br>${line('当前选择仅为放置预览',16,26)}</div><div class="lowerfixed"><button>详情</button><button disabled>载入</button><button disabled>删除</button></div>`);
 // Explicit candidate: 44 -> 68, 128 -> 152; right/left/footer stay fixed.
 let selected=B[chosen],fp=window.FOOTPRINT_LABELS[chosen];
 // b07 B3: legend check is a vector icon followed by the unchanged copy text (R9d4.md:110 "✓ 可规划；应用时核对资金、科技与土地。")
 out+=box('draft-tools',[308,76,616,68],'panel',`<div class="draft-first"><span id="selected-title" data-ink class="w6" data-target="lay-title">${esc(selected.name)}</span><span class="spacer"></span><span id="selected-footprint" data-ink data-target="lay-footprint">${esc(fp)}</span>${money(selected.purchase_C,20,null,null,'lay-price',true)}</div><div class="draft-second" id="full-legend">${checkIcon(20,'#b3e3be','chk','margin-right:5px')}${line('可规划；应用时核对资金、科技与土地。',20,29,'','lay-legend')}</div>`);
 out+=mapView('draft-map',[308,152,616,460],{legal:true,preview:chosen==='U3'});
 out+=route([932,76,336,152],true,'齐全');
 const row=(y,label,value,amount=false)=>`<div class="metric" style="top:${bb(y)}px;height:26px">${line(label,18,26)}${amount?money(value,20,null,null,'',true):line(value,18,26)}</div>`;
 out+=box('forecast',[932,236,336,160],'card',`<h3 style="top:${bb(2)}px;left:${bb(8)}px">${line('预测产出',20,28,'','',true)}</h3>${row(30,'预计发电','24 电量/秒')}${row(56,'预计售电','24 电量/秒')}${row(82,'预计收入','1.20 /秒',true)}${row(108,'科研用电 0','弃电 0')}<div class="metric" style="top:${bb(134)}px;height:24px">${line('非结算 · 零级健康估算',16,24)}${line('假设详情',16,24)}</div>`);
 let purchase=`<h3 style="top:${bb(2)}px;left:${bb(8)}px">${line('采购与余额',20,28,'','',true)}</h3><div class="metric" style="top:${bb(30)}px;height:24px">${line('计划保留8 · 新增0 · 出售0',18,24)}</div>`;
 [['当前余额',980],['采购支出',0],['出售回收',0],['净支出',0],['应用后预计余额',980]].forEach(([k,v],i)=>purchase+=`<div class="metric" style="top:${bb(54+24*i)}px;height:24px">${line(k,18,24)}${money(v,20,null,null,'',true)}</div>`);
 purchase+=`<div class="metric" style="top:${bb(174)}px;height:24px;justify-content:flex-end">${line('撤销新增',16,24)}</div>`;out+=box('purchase',[932,404,336,200],'card',purchase);
 out+=box('bottom-actions',[12,620,1256,88],'panel',`<input style="${px([0,0,320,40])}" placeholder="图纸名称（1–40字）">${/* b06: right-aligned to the panel inner box (1256-2*1px border=1254), R9d §1 L30 */''}${button('save-as','另存为新图纸',[658,0,180,40],'',18)}${button('save','保存图纸',[846,0,224,40],'',18)}${button('apply','检查并应用',[1078,0,176,40],'primary',18)}<div style="position:absolute;left:10px;top:48px;height:40px;display:flex;align-items:center;gap:14px">${line('草稿预览 · 未应用',16,24)}${line('F01 初始 8×8 · 地图 75% · UI 150%',16,24)}${line('选择未落位，报价未变化',16,24)}</div>`);
 window.GEOMETRY.fixture=FIXTURE?{...FIXTURE,purpose:'b09 item 3: long name + large amount wrap evidence for .cardrow1/.cardrow2 (test sample, not product copy)',listIds}:null;
 window.GEOMETRY.candidate={type:'LAY150-two-line',lockedHead:[308,76,616,44],proposedHead:[308,76,616,68],lockedMap:[308,128,616,484],proposedMap:[308,152,616,460],firstRow:[316,80,600,31],secondRow:[316,111,600,29],titleFont:21,legendFont:20,deltaHeight:24,footprintLabel:fp,draftLockedSemantics:'locked buildings plannable in draft; tech checked at apply (user decision 2026-11-08T12:40, decisions/2026-11-08-r9g14-followups-offscreen-render.md §4)',source:'R9d §1 + R9d4 §3 + run972 two-row candidate; not approved',amountUnchanged:true};return out;
}
function pending(){
 let out=chrome();out+=box('tools',[64,56,886,52],'tools',line('F01 平原试验站 · 75%',12,24)+button('minus','−',[660,12,30,28],'',14)+button('fit','场地总览',[698,12,72,28],'',12)+button('plus','+',[778,12,30,28],'',14)+button('layout','布局…',[816,12,58,28],'',12));
 out+=mapView('main-map',[64,108,886,guide?456:572]);
 // Land note is a protected UI overlay; no ownership inferred from terrain.
 let noteY=guide?526:642;out+=box('land-note',[78,noteY,300,26],'land-note',line('已购 8×8 · 64 格 · 外围为永久地貌',11,16));
 out+=box('aside',[950,56,330,624],'aside',`<div class="aside-title">${line('收入与供电',16,24,'','',true)}<br>${line('平原试验站',11,18)}</div>`);
 // b09 item 2: income padding 9/11 (R9d3.md:64) and row tops 9/35/61 are outer-edge offsets (B7/B8 CSS tops 8/34/60 already equalled outer 9/35/61; CSS left/right 11 meant outer 12 -> now outer 11).
 // b08 item 4: cumulative value '0.00' is an amount -> key amount/number role R9d4.md:124 UI100 column 16/24 (600 = Medium face since b10); its row grows 21->24 and the state row moves 58->60 (card stays 88).
 // b07 R06: income roles per R9d3.md:63 — card title 14 (600 = Medium face since b10), main number 16 (600 = Medium face since b10), unit/description 12/18, base 14/21; padding 9/11 per R9d3.md:64.
 out+=box('income',[964,134,303,88],'income',`<div class="metric" style="top:${bb(9)}px;height:24px;left:${bb(11)}px;right:${bb(11)}px">${line('当前收入',14,24,'','income-title',true)}<span class="money-group">${money('—',16,16,24,'income-current',true)}${line('/秒',12,18,'','income-unit')}</span></div><div class="metric" style="top:${bb(35)}px;height:24px;left:${bb(11)}px;right:${bb(11)}px">${line('累计收入 · 近60秒',12,18,'','income-total-label')}${money('0.00',16,16,24,'income-total',true)}</div><div class="metric" style="top:${bb(61)}px;height:20px;left:${bb(11)}px;right:${bb(11)}px">${line('等待首次结算 · 尚无收入记录',12,18,'','income-state')}</div>`,incomeGradient(303,88));
 out+=route([964,232,303,164]);out+=box('summary',[964,406,303,164],'card',`<h3 style="left:${bb(12)}px;top:${bb(12)}px">${line('经营概况',14,24,'','',true)}</h3>${[['设备','8 台'],['经营策略','售电优先'],['研究点','0']].map(([k,v],i)=>`<div class="metric" style="top:${bb(44+i*36)}px;height:32px;left:${bb(12)}px;right:${bb(12)}px">${line(k,14,21)}${line(v,14,21,'','',true)}</div>`).join('')}`);
 // b11 item 1 (decision 2026-11-08 §11.3, R9d8-B10-R04): overview values at 100% now 600 = Medium, same as 125/150 (R9d4.md:52); labels stay 400.
 // b07 R06: fixed-action upper divider y621 (R9d3.md:49), aside content width x964..1267
 out+=box('aside-action-divider',[964,621,303,1],'divider','');
 out+=button('operations','查看运营',[964,632,148,35],'',14)+button('expand','扩建土地',[1120,632,147,35],'primary',14);
 if(guide)out+=box('guide',[64,564,886,116],'guide',`<div style="position:absolute;left:16px;top:10px">${line('新手教程',14,21,'','',true)}</div><div style="position:absolute;left:16px;top:35px">${line('先建造风力发电机，再补齐供电路径。',12,18)}</div><div style="position:absolute;left:16px;top:56px">${line('打开入门教程，了解建造与供电步骤。',12,18)}</div>${button('skip','跳过',[638,79,64,28],'',12)}${button('tutorial','查看入门教程',[710,79,156,28],'primary',12)}`);
 window.GEOMETRY.condition={page:'A-INCOME-PENDING',window:[1280,720],ui:100,theme,guideConsumer:guide?'active':'inactive',fixture:'8-device demo, no saved settlement yet; design snapshot',current:null,total:0,recordedSeconds:0,balance:980,clock:'06:00',state:'waiting',notOriginalA3ConsumerIdentityProof:true};return out;
}
// b08 item 7: A-01 main interface at 1280@UI125/150, evidence object = the path card (R9d4.md:51). b09 R03 citation fix (B8 cited ':22-36' / ':24' / ':38'):
//  shell top 56, nav 64, status 32, tool bar 52 = R9d4.md:15; map column + right column rects = R9d4.md:19-20 (A-01 rows of the §1.1 table :17-28);
//  tool bar inner layout = R9d4.md:32; inner card x954/w316, x946/w324 = R9d4.md:36; §1.2 cards (income y128/h128, path y266/h176, overview y452/h184,
//  actions y644/h36) = R9d4.md:40; row frames = R9d4.md:50-52.
//  Everything except the path card is context only (not a new design proposal): same copy as the A-INCOME-PENDING page, roles from R9d4.md:118-126.
function mainHi(){
 const high=ui===150,mapW=high?872:880,asideX=high?936:944,asideW=high?344:336,cx=high?946:954,cw=high?324:316;
 const body=high?18:16,bodyLh=high?28:24,sec=high?16:14,secLh=high?24:20,title=high?20:18,key=high?20:18,coin=high?20:18,btn=high?18:16,btnLh=high?28:24;
 let out=chrome('mainhi');
 // tool bar 52: left info padding12, row1 24 + row2 20, 4 top/bottom (R9d4.md:32); land note moves into row 2. Buttons 30/72/30/58 h36 gap 8, right 12.
 const gx=mapW-12-214;
 out+=box('tools',[64,56,mapW,52],'tools hi',`<div class="toolinfo" style="left:12px;top:4px;width:${gx-24}px">${line('F01 平原试验站 · 75%',sec,24,'','main-tool-title')}${line('已购 8×8 · 64 格 · 外围为永久地貌',high?14:12,20,'color:#c9d8c4','main-land-note')}</div>`+button('minus','−',[gx,8,30,36],'tight',14)+button('fit','场地总览',[gx+38,8,72,36],'tight',14)+button('plus','+',[gx+118,8,30,36],'tight',14)+button('layout','布局…',[gx+156,8,58,36],'tight',14));
 out+=mapView('main-map',[64,108,mapW,580]);
 out+=box('aside',[asideX,56,asideW,632],'aside',`<div class="aside-title hi" style="left:${cx-asideX-1}px;width:${cw}px">${line('收入与供电',title,28,'','',true)}${line('平原试验站',sec,24,'color:#a2bcc6')}</div>`);
 // income 128: padding 8; current y8/h28, cumulative y36/h28, state y72/h48 (two 24 lines) (R9d4.md:50)
 out+=box('income',[cx,128,cw,128],'income',`<div class="metric" style="top:${bb(8)}px;height:28px">${line('当前收入',title,28,'','income-title',true)}<span class="money-group">${money('—',coin,key,28,'income-current',true)}${line('/秒',sec,secLh,'','income-unit')}</span></div><div class="metric" style="top:${bb(36)}px;height:28px">${line('累计收入 · 近60秒',body,bodyLh,'','income-total-label')}${money('0.00',coin,key,28,'income-total',true)}</div><div class="metric" style="top:${bb(72)}px;height:48px;align-items:flex-start;white-space:normal">${line('等待首次结算 · 尚无收入记录',sec,24,'','income-state')}</div>`,incomeGradient(cw,128));
 out+=route([cx,266,cw,176],false,'健康','mainhi');
 // overview 184: title y8/h28; rows y40/72/104 h32; label and value same size (R9d4.md:52)
 out+=box('summary',[cx,452,cw,184],'card',`<h3 style="left:${bb(8)}px;top:${bb(8)}px">${line('经营概况',title,28,'','',true)}</h3>${[['设备','8 台'],['经营策略','售电优先'],['研究点','0']].map(([k,v],i)=>`<div class="metric" style="top:${bb(40+i*32)}px;height:32px">${line(k,body,bodyLh)}${line(v,body,bodyLh,'','',true)}</div>`).join('')}`);
 // fixed actions y644/h36, two equal (W-8)/2, gap 8 (R9d4.md:40)
 const bw=(cw-8)/2;out+=button('operations','查看运营',[cx,644,bw,36],'',btn)+button('expand','扩建土地',[cx+bw+8,644,bw,36],'primary',btn);
 window.GEOMETRY.condition={page:'A-01-ROUTE (main interface, path card evidence)',window:[1280,720],ui,theme,shell:{top:56,nav:64,status:32,tools:52,map:[64,108,mapW,580],aside:[asideX,56,asideW,632],innerCard:[cx,cw]},cards:{income:[cx,128,cw,128],path:[cx,266,cw,176],summary:[cx,452,cw,184],actions:[cx,644,cw,36]},source:'R9d4.md:15 (shell), :19-20 (A-01 map/aside rects), :32 (tool bar), :36 (inner card), :40 (card rows), :50-52 (row frames)',evidenceObject:'path card only; other areas are context, not new design proposals',approved:false};
 return out;
}
function dev(){
 const high=ui===150,s=high?18:16,small=high?17:15,top=high?84:70,nav=high?80:72,foot=high?54:48;
 // b07 B5: repair amount uses the key amount/number role, R9d4.md:124 (UI125 18/28, UI150 20/28, 600 tabular; b10: 600 now rendered with the Medium face)
 const keyFs=high?20:18,keyLh=28;
 // b08 item 3: repair label "热修" and the rest text use the body/data-label role R9d4.md:120 (UI125 16/24, UI150 18/28); B7 used the unlocked 17/15 'small' value.
 const bodyFs=high?18:16,bodyLh=high?28:24;
 // b07 B4: secondary description role for the disabled reason, R9d4.md:121 (UI125 14/20, UI150 16/24)
 const descFs=high?16:14,descLh=high?24:20;
 // Preserve original authoring outer chrome. Reconcile candidate dock to its status top minus 8px. b07: x/right margin kept for 1920 (same tokens, wider body).
 const x=high?98:93,w=VW-x-(high?34:29),ah=high?45:40,statusTop=VH-foot,ay=statusTop-8-ah,bottom=ay-8;
 const titleY=high?104:90,subY=high?150:131,divider=high?184:163,tabsY=high?200:179,alertY=high?260:235,alertH=high?84:76,filterY=high?360:327,filterH=high?36:32;
 const filterInScroll=variant==='filterscroll';
 const by=filterInScroll?filterY:(high?412:375);
 let out=chrome('dev');out+=box('information-stage',[nav,top,VW-nav,VH-top-foot],'stage','');
 out+=box('page-title',[x,titleY,w-220,high?46:39],'plain',line('设备 · 告警',high?32:27,high?46:39,'','',true));
 out+=box('subtitle',[x,subY,w-220,26],'plain',line('F01 平原试验站 · 信息与操作',s,26,'color:#9eb8c3'));
 out+=button('return','返回地图（Esc）',[x+w-190,titleY+4,190,high?45:40],'primary',s);
 out+=box('divider',[x,divider,w,1],'divider','');
 out+=box('info-tabs',[x,tabsY,w,high?44:40],'tabrow', ['区域','运营','研究','设备'].map(t=>`<button class="${t==='设备'?'chosen':''}">${line(t,s,high?28:24)}</button>`).join(''));
 out+=box('alert',[x,alertY,w,alertH],'alert',`<div style="position:absolute;left:16px;top:8px">${line('热损坏 · 需要热修',s,high?27:24,'','dev-alert-title',true)}</div><div id="alert-repair-line" style="position:absolute;left:16px;top:${high?37:35}px;height:${keyLh}px;display:flex;align-items:center;gap:4px">${line('热修',bodyFs,bodyLh,'','dev-repair-label')}${money(120,high?20:18,keyFs,keyLh,'dev-repair-amount',true)}${line('/ 10 秒；修完暂停；维修不降温。',bodyFs,bodyLh,'','dev-repair-rest')}</div>`);
 const filterHtml=['全部22类','风险设备','清除筛选','1–8 / 8台'].map(v=>`<button>${line(v,small,high?25:23)}</button>`).join('');
 if(!filterInScroll)out+=box('filter',[x,filterY,w,filterH],'filters',filterHtml);
 let table=`<div class="thead">${line('设备',s,28)}<span class="spacer"></span>${line('占地',s,28)}${line('状态',s,28)}</div>`;
 for(const d of D.devices){table+=`<div class="device-row ${d.id===1?'chosen':''}">${image(D.menus[d.kind][theme],'width:32px;height:32px;')}<span>${line(`#${d.id} ${B[d.kind].name}`,s,28)}</span><span class="spacer"></span>${line(window.FOOTPRINT_LABELS[d.kind],s,28)}${line(d.id===1?'热损坏':'已建',s,28)}</div>`;}
 let details=`<div class="detail-name">${line('设备编号 1 · 风力发电机',s,28,'','',true)}</div><div class="detail-art">${image(D.menus.G1[theme],'width:52px;height:52px;')}${line('占地 '+window.FOOTPRINT_LABELS.G1,high?24:21,34)}</div>`;
 [['等级','等级 0'],['热量','120 热量（超温）'],['剩余寿命','0 秒'],['升级资格','科技未解锁：单座一级改良']].forEach(([k,v])=>details+=`<div class="detailrow">${line(k,s,high?28:26)}<span style="max-width:70%">${line(v,s,high?28:26)}</span></div>`);
 details+=`<div class="secondary-actions"><button>${line('恢复发电',s,high?28:26)}</button><button>${line('出售…',s,high?28:26)}</button></div><p>${line('热修完成后保持暂停；维修不降低热量。',small,high?25:23)}</p><p>${line('操作前按真实状态核对条件；不自动恢复发电。',small,high?25:23)}</p>`;
 // b07 R01: columns are flex shares of the scroll client width (gutter excluded) -> no horizontal overflow; B6 used fixed widths summing to the outer width.
 const filterRow=filterInScroll?`<div id="filter" data-rect="filter" class="filters inscroll" style="height:${filterH}px">${filterHtml}</div>`:'';
 out+=box('device-scroll',[x,by,w,bottom-by],'scroll',`${filterRow}<div class="devcolumns"><div class="devlist">${table}</div><div class="card device-detail">${details}</div></div>`);
 // b07 B4: button text "逐座升级" (A-03 rule R9d3.md:55), disabled; real reason visible next to it on the same dock row (lock icon + reason, secondary description role).
 const widths=high?[104,68,108,87]:[92,60,96,78],texts=['地图定位','移动','逐座升级','热修…'];let bx=0;
 // b08 item 6: B4 grouping. reasonGap = 6 (A-03 button spacing token, R9d3.md:53 / R9d4.md:42 "间距6": the reason sits as close to its button as two adjacent A-03 buttons);
 //  groupGap = 16 = 2 x dock button spacing 8 (R9d4.md:41/44 "间距8"), and > 12 (R9d4.md:32 info-to-button-group gap). Ratio 16:6 makes the (button + reason) pair read as one group.
 const DOCK_GAP=8,REASON_GAP=6,GROUP_GAP=16;
 let actions='';texts.forEach((t,i)=>{const id=['locate','move','upgrade','repair'][i];actions+=button(id,t,[bx,0,widths[i],ah],i===3?'primary':i===2?'disabled':'',s,i===2?' disabled aria-disabled="true" aria-describedby="upgrade-reason"':'');bx+=widths[i]+DOCK_GAP;
  if(i===2){bx-=DOCK_GAP-REASON_GAP;const iconN=high?18:16,rw=iconN+6+12*descFs;actions+=`<div id="upgrade-reason" data-rect="upgrade-reason" class="dockreason" style="left:${bx}px;top:0;width:${rw}px;height:${ah}px">${ic('lock',iconN)}${line('科技未解锁：单座一级改良',descFs,descLh,'color:#c4b28e','upgrade-reason')}</div>`;bx+=rw+GROUP_GAP;}});
 out+=box('device-action-dock',[x,ay,w,ah],'dock',actions);
 window.GEOMETRY.candidate={type:filterInScroll?'DEV-fixed-dock+filter-in-scroll (B1 comparison)':'DEV-fixed-dock',variant,window:[VW,VH],ui,requestedDock:VW===1280?(high?[98,627,1148,45]:[93,634,1158,40]):null,proposedDock:[x,ay,w,ah],scrollDesign:[x,by,w,bottom-by],scrollEnd:bottom,scrollDockGap:8,statusTop,statusGap:8,widths,order:['locate','move','upgrade','repair'],alert:[x,alertY,w,alertH],filter:filterInScroll?'inside scroll body (first row)':[x,filterY,w,filterH],outerChrome:{top,nav,footer:foot,source:'original scene.css high-scale tokens; R9d4 high A-only layout not silently applied to info page'},repairAmountRole:{fontSize:keyFs,lineHeight:keyLh,source:'R9d4.md:124 关键金额/数值'},upgrade:{text:'逐座升级',disabled:true,reason:'科技未解锁：单座一级改良',reasonPlacement:'same dock row, immediately right of the button',spacing:{buttonGap:8,reasonGap:6,groupGap:16,source:'b08 item 6: R9d3.md:53 / R9d4.md:42 (6), R9d4.md:41/44 (8), R9d4.md:32 (12)'}},repairTextRole:{fontSize:bodyFs,lineHeight:bodyLh,source:'R9d4.md:120 正文/数据标签'},approved:false};
 return out;
}
// b07 R01/R05: scroll viewport bottom snaps up to the nearest position that does not cut a text line (whole-line rule); slack goes to the scroll/dock gap.
function snapScroll(){const e=document.getElementById('device-scroll');if(!e)return;const r=e.getBoundingClientRect(),top=r.top+e.clientTop;let h=e.clientHeight;const lines=[];
 for(const s of e.querySelectorAll('[data-ink]')){for(const q of s.getClientRects())lines.push([q.top,q.bottom]);}
 const orig=h;for(let guard=0;guard<200;guard++){const edge=top+h;const cut=lines.find(([a,b])=>a<edge-0.01&&b>edge+0.01);if(!cut)break;h=Math.floor(cut[0]-top);}
 const shrink=orig-h;if(shrink>0)e.style.height=(parseFloat(e.style.height)-shrink)+'px';window.GEOMETRY.candidate.scrollSnap={designHeight:orig,snappedClientHeight:h,shrinkPx:shrink,rule:'viewport bottom never cuts a text line on the first screen; slack added to scroll/dock gap'};
 const q=e.getBoundingClientRect();window.GEOMETRY.candidate.scroll=[q.x,q.y,q.width,q.height];}
// ===== b11 item 2: EXP-04 "扩建 · 资金不足" design candidate (review-candidate, not approved) =====
// Geometry = R9d4.md §5 table :156-163 (modal [x,y,w,h] incl. border, head/foot, column width, preview); right column order and frames :169;
// head/foot/buttons :171; states :177 (EXP-04 = coins short, technology satisfied); surface.modal + mask :137/:154; disabled primary token :146;
// fonts :118-125 and 1920 rule :128; coin icon rule :150; note copy = R9d2.md:39 (approved). Content values from the read-only content contract (inputs.json exp04).
// Card-border convention (b09): absolute children use CSS = spec - CARD_BORDER.
const EXP_G={1280:{100:[120,80,1040,560,64,68,484],125:[80,40,1120,640,72,76,524],150:[40,24,1200,672,80,84,564]},
 1920:{100:[340,180,1240,720,64,68,584],125:[280,140,1360,800,72,76,644],150:[220,100,1480,880,80,84,704]}};
function expPreview(r){
 // b11: layers are placed directly at the final preview scale (one resampling from the 2000x1200 production canvas; cover fit, centred).
 // Map space here = the b10 map space (1440x864 = production canvas x0.72; origin (144,108) = production (200,150); cell 72x54 = 100x75).
 const [x,y,w,h]=r,s=Math.max(w/1440,h/864),ox=(w-1440*s)/2,oy=(h-864*s)/2,E=D.exp04,S=a=>[ox+a[0]*s,oy+a[1]*s,a[2]*s,a[3]*s];
 // terrain: the complementary hard-edged layers (base / permanent inner / outer / obstacle packs) are composited at native 2000x1200 first and
 // downscaled once (drawExpPreview); downscaling each layer separately leaks the backdrop at the joins (alpha conflation seams, seen in run3/run4).
 const tr=S([0,0,1440,864]);window.EXP_PREVIEW={rect:tr,layers:D.terrain[theme]};
 let body=`<canvas id="exp-terrain" width="${Math.round(tr[2])}" height="${Math.round(tr[3])}" style="position:absolute;${px(tr)}"></canvas>`;
 const origin=[144,108];
 for(const d of D.devices){let sp=D.sprites[d.kind][theme],g=sp.geom;let sr;
  if(d.kind==='G1')sr=[origin[0]+(d.x+.5)*72-62*.72,origin[1]+(d.y+.5)*54-219*.72,124*.72,321*.72];else sr=[origin[0]+d.x*72-g[2]*.72,origin[1]+d.y*54-g[3]*.72,g[0]*.72,g[1]*.72];
  body+=image(sp.url,px(S(sr))+`z-index:${20+d.y};`,'sprite');}
 // target pack: real E1 owner cells (mask zone '1'), 2px gold outline on the outer edges of the part + fill alpha 0.08 (R9d4.md:167)
 const set=new Set(E.zoneCells.map(c=>c.join(','))),sw=2/s;let fill='',edges='';
 for(const [cx,cy] of E.zoneCells){const X=origin[0]+cx*72,Y=origin[1]+cy*54;fill+=`M${X} ${Y}h72v54h-72z`;
  if(!set.has(`${cx},${cy-1}`))edges+=`M${X} ${Y}h72`;if(!set.has(`${cx},${cy+1}`))edges+=`M${X} ${Y+54}h72`;if(!set.has(`${cx-1},${cy}`))edges+=`M${X} ${Y}v54`;if(!set.has(`${cx+1},${cy}`))edges+=`M${X+72} ${Y}v54`;}
 body+=`<svg style="position:absolute;${px(S([0,0,1440,864]))}z-index:90" viewBox="0 0 1440 864" data-vicon="pack-outline"><path d="${fill}" fill="#EDBA70" fill-opacity="0.08"/><path d="${edges}" fill="none" stroke="#EDBA70" stroke-width="${sw}" stroke-linecap="square"/></svg>`;
 return `<div id="exp-preview" data-rect="exp-preview" class="box exp-preview" style="${px(r)}">${body}</div>`;
}
async function drawExpPreview(){
 const P=window.EXP_PREVIEW;if(!P)return;const imgs=await Promise.all(P.layers.map(src=>new Promise((ok,no)=>{const im=new Image();im.onload=()=>ok(im);im.onerror=()=>no(src);im.src=src;})));
 const off=document.createElement('canvas');off.width=imgs[0].naturalWidth;off.height=imgs[0].naturalHeight;const g=off.getContext('2d');for(const im of imgs)g.drawImage(im,0,0);
 const c=document.getElementById('exp-terrain'),x=c.getContext('2d');x.imageSmoothingEnabled=true;x.imageSmoothingQuality='high';x.drawImage(off,0,0,c.width,c.height);
 window.GEOMETRY.exp.terrainComposite={nativeSize:[off.width,off.height],drawnSize:[c.width,c.height],layers:P.layers.length,method:'native-resolution composite, single high-quality downscale'};
}
function exp04(){
 const E=D.exp04,X=E.expansion,bal=E.fixture.balance,short=X.cost_C-bal,i=[100,125,150].indexOf(ui),wide=VW===1920;
 const g=EXP_G[VW][ui],[mx,my,mw,mh,hh,fh,cw]=g;
 const body=wide?[16,18,20][i]:[14,16,18][i];          // R9d4.md:120 / :128
 // b12 EXP-m (decision §13.4, V11 R01): status line = product role 'body + 2', 600 (Medium); not the card-title role
 const stfs=body+2;                                      // 1280 16/18/20, 1920 18/20/22
 const sec=wide?[14,16,18][i]:[12,14,16][i];           // secondary (R9d4.md:121); b12 EXP-d2 decided §13.2: 1920 14/16/18, 1280 12/14/16
 const RED='#ff8a7a';                                   // b12 EXP-k: reason colour = product REASON_RED (batch-9 X5); #efb5a6 not used, see report
 const mtitle=[18,22,24][i],mtLh=[28,30,32][i];        // page/modal title 600 (R9d4.md:123)
 const lh=[24,26,28][i],rowH=[36,40,44][i],sumH=[28,30,32][i],coin=[16,18,20][i],hic=[28,32,36][i];
 const btnH=[36,44,48][i],backW=[96,112,128][i],buyW=[240,264,288][i],btnFs=wide?[16,18,20][i]:[14,16,18][i];
 const ph=Math.ceil(cw*1200/2000),colY=hh+24,lx=24,rx=24+cw+24;
 // background = real call site (R9d4.md:180): 1280@100 = A-INCOME-PENDING main interface (guide on, as the product EXP-04 call site), 1280@125/150 = A-01 hi shell;
 // 1920 has no main-interface design in this system -> background left empty under the mask (no fake background).
 let out=VW===1280?(ui===100?pending():mainHi()):'';
 out+=`<div id="exp-mask" class="box" style="${px([0,0,VW,VH])}background:#030C12B8;z-index:200"></div>`;
 let m='';
 // head: icon left 24 (28/32/36), gap 12, title 600; right 24 'Esc 返回' (secondary); 1px rule (R9d4.md:171)
 // head strip = outer y 1..hh (the 1px rule is its bottom row); CSS left/top 0 = first pixel inside the border
 m+=`<div id="exp-head" data-rect="exp-head" class="box" style="${px([0,0,mw-2,hh-1])}border-bottom:1px solid #344D58"></div>`;
 m+=`<div class="box" style="${px([bb(24),bb((hh-hic)/2),hic,hic])}">${ic('help',hic)}</div>`;
 m+=`<div id="exp-title" data-rect="exp-title" class="box expline" style="${px([bb(24+hic+12),bb((hh-mtLh)/2),mw-24-hic-12-24-140,mtLh])}">${line(`扩建 ${X.id.split('-')[1]} · 资金不足`,mtitle,mtLh,'color:#e8edf0','exp-title',true)}</div>`;
 m+=`<div id="exp-esc" data-rect="exp-esc" class="box expline" style="${px([bb(mw-24-120),bb((hh-lh)/2),120,lh])}justify-content:flex-end">${line('Esc 返回',sec,lh,'color:#a2bcc6','exp-esc')}</div>`;
 // left column: preview (real production terrain + devices + E1 outline), 8 gap, two caption frames
 m+=expPreview([bb(lx),bb(colY),cw,ph]);
 const coord=([x,y])=>String.fromCharCode(65+x)+(y+1);const xs=E.zoneCells.map(c=>c[0]),ys=E.zoneCells.map(c=>c[1]);
 const span=`${coord([Math.min(...xs),Math.min(...ys)])}–${coord([Math.max(...xs),Math.max(...ys)])}`;
 m+=`<div id="exp-caption" data-rect="exp-caption" class="box" style="${px([bb(lx),bb(colY+ph+8),cw,2*lh])}">`+
   `<div class="expline" style="height:${lh}px">${line(`${E.field.id} ${E.field.name} · 扩建 ${X.id.split('-')[1]} · 新增 ${X.new_buildable_cells} 格（金色轮廓）`,sec,lh,'color:#a2bcc6','exp-caption-1')}</div>`+
   `<div class="expline" style="height:${lh}px">${line(`新增轮廓：共 1 块，${X.new_buildable_cells} 格（${span} 范围内）`,sec,lh,'color:#a2bcc6','exp-caption-2')}</div></div>`;
 // right column (R9d4.md:169): status 28/30/32; two money lines; reason (max 2 extra lines); 12; table 4 x 36/40/44; 12; note
 let y=colY;const mline=(id,html,hgt=lh,extra='')=>{const s=`<div id="${id}" data-rect="${id}" class="box expline" style="${px([bb(rx),bb(y),cw,hgt])}${extra}">${html}</div>`;y+=hgt;return s;};
 m+=mline('exp-status',line('金币不足，暂不能购买',stfs,sumH,'color:#e8edf0','exp-status',true),sumH);
 m+=mline('exp-cost',line('费用：',body,lh)+money(X.cost_C,coin,body,lh,'exp-cost-amount')+line(` = ${X.new_buildable_cells} 格 × `,body,lh,'white-space:pre')+money(X.unit_C,coin,body,lh,'exp-unit'));
 m+=mline('exp-balance',line('当前余额 ',body,lh,'white-space:pre')+money(bal,coin,body,lh,'exp-balance-amount')+line('，还差 ',body,lh,'white-space:pre')+money(short,coin,body,lh,'exp-short')+line('；未执行购买，土地保持未购',body,lh));
 m+=mline('exp-reason-1',line('无法购买：',body,lh,'color:'+RED,'exp-reason-head'));
 m+=mline('exp-reason-2',line('· 金币不足，还差 ',body,lh,'color:'+RED+';white-space:pre','exp-reason')+`<span style="color:${RED}">${money(short,coin,body,lh,'exp-reason-amount')}</span>`);
 y+=12;const tY=y;let t='';
 [['土地包',X.id.split('-')[1]],['新增格数',`${X.new_buildable_cells} 格`],['总价',null],['科技条件',`已研究（${E.tech.name}）`]].forEach(([k,v],r)=>{
  t+=`<div class="exprow" style="top:${r*rowH}px;height:${rowH}px;${r<3?'border-bottom:1px solid #344D58;':''}"><span class="expcap">${line(k,body,lh,'color:#deeaed','exp-cap-'+r)}</span><span class="expval">${v===null?money(X.cost_C,coin,body,lh,'exp-total',true):line(v,body,lh,'color:#e8edf0','exp-val-'+r,true)}</span></div>`;});
 m+=`<div id="exp-table" data-rect="exp-table" class="box" style="${px([bb(rx),bb(tY),cw,4*rowH])}">${t}</div>`;y=tY+4*rowH+12;
 m+=`<div id="exp-note" data-rect="exp-note" class="box" style="${px([bb(rx),bb(y),cw,lh])}">${line('购买并保存成功后，仅清除本次扩建范围内的可移除障碍，永久地形保留。',sec,lh,'color:#a2bcc6','exp-note')}</div>`;y+=lh;
 // foot: 1px rule, buttons right 24, gap 8, height 36/44/48 centred; 返回 = normal + default focus ring (R9d4.md:146); 确认购买 = disabled dark-gold primary, text 600, （不可用） after (decision §10.5 style)
 const fy=mh-fh,by=fy+(fh-btnH)/2;
 m+=`<div id="exp-foot" data-rect="exp-foot" class="box" style="${px([0,bb(fy),mw-2,fh-1])}border-top:1px solid #344D58"></div>`;
 m+=button('exp-back','返回',[bb(mw-24-buyW-8-backW),bb(by),backW,btnH],'focusring',btnFs);
 m+=button('exp-buy','确认购买（不可用）',[bb(mw-24-buyW),bb(by),buyW,btnH],'primary primary-off',btnFs,' disabled');
 out+=`<section id="exp-modal" data-rect="exp-modal" class="box exp-modal" style="${px([mx,my,mw,mh])}z-index:210">${m}</section>`;
 window.GEOMETRY.exp={table:'R9d4.md:156-163',modal:[mx,my,mw,mh],head:hh,foot:fh,col:cw,preview:[cw,ph],leftCol:[24,colY],rightCol:[rx,colY],usableH:mh-hh-fh-48,rightContentH:y-colY,leftContentH:ph+8+2*lh,fonts:{body,status:stfs,statusWeight:600,sec,mtitle,btnFs,coin},reasonColor:RED,tableLabel:{color:'#deeaed',weight:400},
  topBarOverlap:VW===1280?Math.max(0,56-my):0,
  // b12 EXP-g2 (decision §13.3, V11 R02): R9d4 §5 values kept; status bar top = y688 at 1280 (R9d4.md:15) -> 1280@150 bottom 696 overlaps it by 8px (accepted)
  statusBarOverlap:VW===1280?Math.max(0,my+mh-688):null,modalBottom:my+mh,sizeDecision:'R9d4 §5 values kept (decision §13.3); top-bar / 150% status-bar overlap accepted'};
 window.GEOMETRY.condition={page:'EXP-04',window:[VW,VH],ui,theme,state:E.fixture.state,balance:bal,cost:X.cost_C,shortfall:short,tech:E.tech,background:VW===1280?(ui===100?'A-INCOME-PENDING 1280@100 (guide on), wallet 400':'A-01 hi shell 1280@'+ui+', wallet 400'):'none (no 1920 main-interface design in this system; empty canvas under the mask)',approved:false};
 return out;
}
window.GEOMETRY={version:D.version,revisions:['b12-EXP-m-status-body+2','b12-EXP-k-reason-ff8a7a','b12-EXP-g2-statusbar-overlap-measured','b11-item1-overview-values-600-at-100','b11-item2-EXP04-candidate','b06-F01-nav','b06-F01-income-gradient','b06-F01-route-state','b06-F02-dev-repair-amount-explicit','b07-R01-dev-columns','b07-R02-card-status','b07-R03-footprint-shape','b07-R05-scrollbar','b07-R06-pending','b07-B1-filterscroll-variant','b07-B3-vector-check','b07-B4-upgrade-reason','b07-B5-key-amount','b07-B7-arrow-rule','b08-3-repair-body-role','b08-4-income-total-key-amount','b08-6-b4-group-spacing','b08-7-main-route-hi','b08-R04-card-wrap','b09-1-main-state-healthy','b09-2-outer-box-offsets','b09-3-long-name-fixture','b10-1-source-han-sans-cn-regular-medium'],cardConvention:'outer box incl. 1px border; spec offsets from outer edge; CSS = spec - 1',kind,ui,theme,chosen,window:[VW,VH],variant,sourceMode:'design synthesis, not product execution'};
const cv=document.getElementById('canvas');cv.style.width=VW+'px';cv.style.height=VH+'px';
cv.innerHTML=kind==='LAY'?layout():kind==='DEV'?dev():kind==='MAIN'?mainHi():kind==='EXP'?exp04():pending();
document.fonts.ready.then(async()=>{if(kind==='DEV')snapScroll();if(kind==='EXP')await drawExpPreview();document.documentElement.dataset.ready='1';});
