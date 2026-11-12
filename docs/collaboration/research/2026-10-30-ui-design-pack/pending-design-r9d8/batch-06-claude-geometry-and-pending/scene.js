const D=window.INPUT, Q=new URLSearchParams(location.search), kind=Q.get('page')||'LAY', ui=+(Q.get('ui')||150), theme=Q.get('theme')||'night', guide=Q.get('guide')==='on', chosen=Q.get('kind')||'U3';
const B=Object.fromEntries(D.buildings.map(x=>[x.id,x]));
const esc=x=>String(x).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const px=r=>`left:${r[0]}px;top:${r[1]}px;width:${r[2]}px;height:${r[3]}px;`;
const image=(src,style='',cl='')=>`<img src="${src}" style="${style}" class="${cl}" draggable="false">`;
const ic=(name,n=20)=>image(D.icons['icon-'+name]||D.icons[name],`width:${n}px;height:${n}px;`,'icon');
const money=(v,n=20,fs=null,lh=null,tgt='')=>`<span class="money">${ic('coins',n)}<span data-ink${tgt?` data-target="${tgt}"`:''}${fs?` style="font-size:${fs}px;line-height:${lh}px"`:''}>${esc(v)}</span></span>`;
// b06 F01: R9d4 §4 surface.income — local endpoints (0,.32)->(1,.68), projected linear, clamped outside (CSS stops clamp natively).
const incomeGradient=(w,h)=>{const vx=w,vy=.36*h,len=Math.hypot(vx,vy),th=Math.atan2(vx,-vy),L=Math.abs(w*Math.sin(th))+Math.abs(h*Math.cos(th)),a=L/2-len/2,b=L/2+len/2;window.GEOMETRY.incomeGradient={rect:[w,h],p0:[0,.32*h],p1:[w,.68*h],cssAngleDeg:th*180/Math.PI,gradientLineLength:L,stopsPx:[a,b],colors:['#223C38','#172B30'],origin:'border-box'};return `background-image:linear-gradient(${(th*180/Math.PI).toFixed(4)}deg,#223C38 ${a.toFixed(3)}px,#172B30 ${b.toFixed(3)}px);`;};
const line=(text,size=18,lh=28,extra='',tgt='')=>`<span data-ink${tgt?` data-target="${tgt}"`:''} style="font-size:${size}px;line-height:${lh}px;${extra}">${esc(text)}</span>`;
const box=(id,r,cls,body,extra='')=>`<section id="${id}" data-rect="${id}" class="box ${cls}" style="${px(r)}${extra}">${body}</section>`;
const button=(id,text,r,cls='',size=18)=>`<button id="${id}" data-rect="${id}" class="${cls}" style="${px(r)}font-size:${size}px;line-height:${size+10}px;">${line(text,size,size+10,'','action-'+id)}</button>`;
const fsize=ui===150?18:ui===125?16:14;
// b06: 'build' icon key absent from inputs (B5 rendered a broken <img>); _authoring/scene.js navs uses 'land' for 建造 (R9d3 §1.2 叠层地块图标)
const navs=[['land','建造'],['region','区域'],['operations','运营'],['research','研究'],['devices','设备']];
function chrome(mode='main'){
 let top=56,nav=64,foot=40;
 if(mode==='dev'){top=ui===125?70:84;nav=ui===125?72:80;foot=ui===125?48:54;}
 let out=box('top',[0,0,1280,top],'top',`<div class="brand">${ic('energy',28)}<div>${line('能源工厂',18,24)}<small>经营与建设</small></div></div><div class="time">${ic('clock',18)}${line('第 1 天 · 06:00',14,24)}${line('早高峰',11,20)}</div><div class="wallet">${money(980,18)}</div><div class="rp">${ic('rp',18)}${line('0',14,24)}${line('研究点',12,20)}</div><div class="topright">${line('已保存',12,20)}${ic('notifications',20)}${ic('help',20)}${ic('settings',20)}</div>`);
 out+=box('nav',[0,top,nav,720-top-foot],'nav',navs.map(([k,t],i)=>`<div class="navitem ${mode==='dev'?i===4?'active':'':i===0?'active':''}">${ic(k,24)}${line(t,12,20)}</div>`).join('')+`<div class="navbottom">${ic('tutorial',24)}${line('教程',12,20)}${ic('settings',24)}${line('设置',12,20)}</div>`);
 out+=box('status',[0,720-foot,1280,foot],'status',`${line('供电链完整',12,20,'color:#a4dfb5')}${line(`主题：${theme==='night'?'手动夜晚':'白天'} · 演示布局`,12,20)}${line('鼠标悬停查看 · M 移动 · R 旋转 · Esc 返回',12,20)}<span class="spacer"></span>${line('教程　帮助　通知历史',12,20)}`);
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
 for(const [xx,yy] of legalCoords){let cx=origin[0]+(xx+.5)*72,cy=origin[1]+(yy+.5)*54;body+=`<span class="legal" style="left:${cx-8}px;top:${cy-8}px" data-legal="${xx},${yy}">✓</span>`;}}
 window.GEOMETRY.map={rect:r,I:[x+ix,y+iy,576,432],U:[x+ix+22.68,y+iy-7.2,26.64,26.64],E:[x+ix,y+iy-7.2,576,439.2],T:[x+ground[0],y+ground[1],1440,864],scale:75,cell:[72,54],initialComplete:true,legalOrigins:legalCoords,deviceCount:8,theme,artApproval:false};
 return box(id,r,'map',body);
}
function route(r,large=false,states='正常'){
 // b06: 100% main card (R9d3 §1.3 L66): text arrow 18px, horizontal slot widened 12->18 so 18px glyph ink (~17.2px) does not cross node borders (slot width not locked at 100%).
 // LAY draft card (R9d4 §3 L100 + R9d §3 L57): slot 12 / vertical arrow h8 locked, "矢量箭头…不用大字号文字挤入" -> vector arrows sized to the locked slots.
 const slot=large?12:18,cw=(r[2]-16-2*slot)/3,nh=large?52:43,ty=large?34:44,by=large?94:107;
 const names=['发电','升压','输电','降压','配电','接入'];let body=`<h3 style="left:12px;top:${large?6:12}px;">${line(large?'草稿供电路径':'供电路径',large?20:14,large?28:24)}</h3>`;
 names.forEach((name,i)=>{let col=i<3?i:5-i,row=i<3?ty:by;body+=`<div class="node" style="left:${8+col*(cw+slot)}px;top:${row}px;width:${cw}px;height:${nh}px">${line(name,large?20:12,large?26:20)}${line(states,large?18:11,large?26:18,'color:#A8D6B4')}</div>`;});
 const hx1=8+cw,hx2=8+2*cw+slot,vx=8+2*(cw+slot)+cw/2,vy=ty+nh,vh=by-ty-nh;
 if(!large){[[hx1,ty+nh/2-12,'→'],[hx2,ty+nh/2-12,'→'],[vx-9,vy+vh/2-12,'↓'],[hx2,by+nh/2-12,'←'],[hx1,by+nh/2-12,'←']].forEach(([x,y,c])=>body+=`<span class="arrow" data-ink data-arrow="1" style="left:${x}px;top:${y}px;width:${c==='↓'?18:slot}px">${c}</span>`);}
 else{const svg=(x,y,w,h,d,dir)=>`<svg class="varrow" data-varrow="${dir}" style="position:absolute;left:${x}px;top:${y}px;width:${w}px;height:${h}px" viewBox="0 0 ${w} ${h}"><path d="${d}" fill="none" stroke="#9fcab8" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>`;
  const H=(x,y,dir)=>svg(x,y-5,slot,10,dir>0?'M1 5H11M7 1L11 5L7 9':'M11 5H1M5 1L1 5L5 9',dir>0?'right':'left');
  body+=H(hx1,ty+nh/2,1)+H(hx2,ty+nh/2,1)+H(hx2,by+nh/2,-1)+H(hx1,by+nh/2,-1)+svg(vx-6,vy,12,vh,`M6 0V${vh-1}M2 ${vh-4}L6 ${vh-1}L10 ${vh-4}`,'down');}
 return box('path',r,'card',body);
}
function layout(){
 const s=150;let out=box('draftHead',[12,12,1256,56],'panel',`${line('布局草稿',27,36)}${line('草稿最新预览 · 未应用 · 经营继续',18,28,'color:#a2bcc6')}<span class="spacer"></span>${line('关闭　×',18,28)}`,'display:flex;align-items:center;padding:0 12px;gap:16px;');
 out+=box('palette',[12,76,288,400],'card',`<div class="palettehead">${line('选择建筑',20,28)}</div><div class="filters">${['全部','发电','散热','电网'].map((v,i)=>`<button class="${i===0?'chosen':''}">${line(v,18,28)}</button>`).join('')}</div><div id="building-list" class="buildscroll">${[chosen,...D.buildings.map(b=>b.id).filter(k=>k!==chosen)].map(k=>`<div class="buildcard ${k===chosen?'chosen':''}">${image(D.menus[k][theme],'width:42px;height:42px;')}<div style="flex:1;min-width:0"><div>${line(B[k].name,18,28)}</div><div>${money(B[k].purchase_C,20)} ${line(`${Math.max(...B[k].footprint_r0.map(c=>c[0]))+1}×${Math.max(...B[k].footprint_r0.map(c=>c[1]))+1}`,18,28)}</div><span class="lock">${B[k].unlock==='T1-00'?'可规划':'未解锁'}</span></div></div>`).join('')}</div><button class="endplace">${line('结束放置',18,28)}</button>`);
 out+=box('draft-list',[12,484,288,128],'card',`<div class="tabrow"><button>差额</button><button>图纸</button></div><div class="list64">${line('保留 8 台 · 尚未新增',16,26)}<br>${line('当前选择仅为放置预览',16,26)}</div><div class="lowerfixed"><button>详情</button><button disabled>载入</button><button disabled>删除</button></div>`);
 // Explicit candidate: 44 -> 68, 128 -> 152; right/left/footer stay fixed.
 let selected=B[chosen],fp=`${Math.max(...selected.footprint_r0.map(c=>c[0]))+1}×${Math.max(...selected.footprint_r0.map(c=>c[1]))+1}`;
 out+=box('draft-tools',[308,76,616,68],'panel',`<div class="draft-first"><span id="selected-title" data-ink data-target="lay-title">${esc(selected.name)}</span><span class="spacer"></span><span id="selected-footprint" data-ink data-target="lay-footprint">${fp}</span>${money(selected.purchase_C,20,null,null,'lay-price')}</div><div class="draft-second" id="full-legend">${line('✓ 可规划；应用时核对资金、科技与土地。',20,29,'','lay-legend')}</div>`);
 out+=mapView('draft-map',[308,152,616,460],{legal:true,preview:chosen==='U3'});
 out+=route([932,76,336,152],true,'齐全');
 const row=(y,label,value,amount=false)=>`<div class="metric" style="top:${y}px;height:26px">${line(label,18,26)}${amount?money(value,20):line(value,18,26)}</div>`;
 out+=box('forecast',[932,236,336,160],'card',`<h3 style="top:2px;left:8px">${line('预测产出',20,28)}</h3>${row(30,'预计发电','24 电量/秒')}${row(56,'预计售电','24 电量/秒')}${row(82,'预计收入','1.20 /秒',true)}${row(108,'科研用电 0','弃电 0')}<div class="metric" style="top:134px;height:24px">${line('非结算 · 零级健康估算',16,24)}${line('假设详情',16,24)}</div>`);
 let purchase=`<h3 style="top:2px;left:8px">${line('采购与余额',20,28)}</h3><div class="metric" style="top:30px;height:24px">${line('计划保留8 · 新增0 · 出售0',18,24)}</div>`;
 [['当前余额',980],['采购支出',0],['出售回收',0],['净支出',0],['应用后预计余额',980]].forEach(([k,v],i)=>purchase+=`<div class="metric" style="top:${54+24*i}px;height:24px">${line(k,18,24)}${money(v,20)}</div>`);
 purchase+=`<div class="metric" style="top:174px;height:24px;justify-content:flex-end">${line('撤销新增',16,24)}</div>`;out+=box('purchase',[932,404,336,200],'card',purchase);
 out+=box('bottom-actions',[12,620,1256,88],'panel',`<input style="${px([0,0,320,40])}" placeholder="图纸名称（1–40字）">${/* b06: right-aligned to the panel inner box (1256-2*1px border=1254), R9d §1 L30; B5 used outer width so apply overflowed the area by 1px */''}${button('save-as','另存为新图纸',[658,0,180,40],'',18)}${button('save','保存图纸',[846,0,224,40],'',18)}${button('apply','检查并应用',[1078,0,176,40],'primary',18)}<div style="position:absolute;left:10px;top:48px;height:40px;display:flex;align-items:center;gap:14px">${line('草稿预览 · 未应用',16,24)}${line('F01 初始 8×8 · 地图 75% · UI 150%',16,24)}${line('选择未落位，报价未变化',16,24)}</div>`);
 window.GEOMETRY.candidate={type:'LAY150-two-line',lockedHead:[308,76,616,44],proposedHead:[308,76,616,68],lockedMap:[308,128,616,484],proposedMap:[308,152,616,460],firstRow:[316,80,600,31],secondRow:[316,111,600,29],titleFont:21,legendFont:20,deltaHeight:24,source:'R9d §1 + R9d4 §3 + run972 two-row candidate; not approved',amountUnchanged:true};return out;
}
function pending(){
 let out=chrome();out+=box('tools',[64,56,886,52],'tools',line('F01 平原试验站 · 75%',12,24)+button('minus','−',[660,12,30,28],'',14)+button('fit','场地总览',[698,12,72,28],'',12)+button('plus','+',[778,12,30,28],'',14)+button('layout','布局…',[816,12,58,28],'',12));
 out+=mapView('main-map',[64,108,886,guide?456:572]);
 // Land note is a protected UI overlay; no ownership inferred from terrain.
 let noteY=guide?526:642;out+=box('land-note',[78,noteY,300,26],'land-note',line('已购 8×8 · 64 格 · 外围为永久地貌',11,16));
 out+=box('aside',[950,56,330,624],'aside',`<div class="aside-title">${line('收入与供电',16,24)}<br>${line('平原试验站',11,18)}</div>`);
 out+=box('income',[964,134,303,88],'income',`<div class="metric" style="top:8px;height:24px">${line('当前收入',12,18)}<span>${money('—',16)}${line('/秒',12,18)}</span></div><div class="metric" style="top:36px;height:18px">${line('累计收入 · 近60秒',11,18)}${money('0.00',14)}</div><div class="metric" style="top:60px;height:18px">${line('等待首次结算 · 尚无收入记录',12,18)}</div>`,incomeGradient(303,88));
 out+=route([964,232,303,164]);out+=box('summary',[964,406,303,164],'card',`<h3 style="left:12px;top:12px">${line('经营概况',14,24)}</h3>${[['设备','8 台'],['经营策略','售电优先'],['研究点','0']].map(([k,v],i)=>`<div class="metric" style="top:${44+i*36}px;height:32px;left:12px;right:12px">${line(k,14,21)}${line(v,14,21)}</div>`).join('')}`);
 out+=button('operations','查看运营',[964,632,148,35],'',14)+button('expand','扩建土地',[1120,632,147,35],'primary',14);
 if(guide)out+=box('guide',[64,564,886,116],'guide',`<div style="position:absolute;left:16px;top:10px">${line('新手教程',14,21)}</div><div style="position:absolute;left:16px;top:35px">${line('先建造风力发电机，再补齐供电路径。',12,18)}</div><div style="position:absolute;left:16px;top:56px">${line('打开入门教程，了解建造与供电步骤。',12,18)}</div>${button('skip','跳过',[638,79,64,28],'',12)}${button('tutorial','查看入门教程',[710,79,156,28],'primary',12)}`);
 window.GEOMETRY.condition={page:'A-INCOME-PENDING',window:[1280,720],ui:100,theme,guideConsumer:guide?'active':'inactive',fixture:'8-device demo, no saved settlement yet; design snapshot',current:null,total:0,recordedSeconds:0,balance:980,clock:'06:00',state:'waiting',notOriginalA3ConsumerIdentityProof:true};return out;
}
function dev(){
 const high=ui===150,s=high?18:16,small=high?17:15,top=high?84:70,nav=high?80:72,foot=high?54:48;
 // Preserve original authoring outer chrome. Reconcile candidate dock to its status top minus 8px.
 const x=high?98:93,w=high?1148:1158,ay=high?613:624,ah=high?45:40,by=high?412:375,bottom=ay-8,bh=bottom-by;
 const titleY=high?104:90,subY=high?150:131,divider=high?184:163,tabsY=high?200:179,alertY=high?260:235,alertH=high?84:76,filterY=high?360:327;
 let out=chrome('dev');out+=box('information-stage',[nav,top,1280-nav,720-top-foot],'stage','');
 out+=box('page-title',[x,titleY,w-220,high?46:39],'plain',line('设备 · 告警',high?32:27,high?46:39));
 out+=box('subtitle',[x,subY,w-220,26],'plain',line('F01 平原试验站 · 信息与操作',s,26,'color:#9eb8c3'));
 out+=button('return','返回地图（Esc）',[x+w-190,titleY+4,190,high?45:40],'primary',s);
 out+=box('divider',[x,divider,w,1],'divider','');
 out+=box('info-tabs',[x,tabsY,w,high?44:40],'tabrow', ['区域','运营','研究','设备'].map(t=>`<button class="${t==='设备'?'chosen':''}">${line(t,s,high?28:24)}</button>`).join(''));
 out+=box('alert',[x,alertY,w,alertH],'alert',`<div style="position:absolute;left:16px;top:8px">${line('热损坏 · 需要热修',s,high?27:24,'','dev-alert-title')}</div><div id="alert-repair-line" style="position:absolute;left:16px;top:${high?39:36}px;display:flex;align-items:center;gap:4px">${line('热修',small,high?25:23,'','dev-repair-label')}${money(120,high?20:18,small,high?25:23,'dev-repair-amount')}${line('/ 10 秒；修完暂停；维修不降温。',small,high?25:23,'','dev-repair-rest')}</div>`);
 out+=box('filter',[x,filterY,w,high?36:32],'filters', ['全部22类','风险设备','清除筛选','1–8 / 8台'].map(v=>`<button>${line(v,small,high?25:23)}</button>`).join(''));
 let listW=Math.floor((w-18)*.57),detailW=w-listW-18;
 let table=`<div class="thead">${line('设备',s,28)}<span class="spacer"></span>${line('占地',s,28)}${line('状态',s,28)}</div>`;
 for(const d of D.devices){let bb=B[d.kind],fw=Math.max(...bb.footprint_r0.map(c=>c[0]))+1,fh=Math.max(...bb.footprint_r0.map(c=>c[1]))+1;table+=`<div class="device-row ${d.id===1?'chosen':''}">${image(D.menus[d.kind][theme],'width:32px;height:32px;')}<span>${line(`#${d.id} ${bb.name}`,s,28)}</span><span class="spacer"></span>${line(`${fw}×${fh}`,s,28)}${line(d.id===1?'热损坏':'已建',s,28)}</div>`;}
 let details=`<div class="detail-name">${line('设备编号 1 · 风力发电机',s,28)}</div><div class="detail-art">${image(D.menus.G1[theme],'width:52px;height:52px;')}${line('占地 1×1',high?24:21,34)}</div>`;
 [['等级','等级 0'],['热量','120 热量（超温）'],['剩余寿命','0 秒'],['升级资格','科技未解锁：单座一级改良']].forEach(([k,v])=>details+=`<div class="detailrow">${line(k,s,high?28:26)}<span style="max-width:70%">${line(v,s,high?28:26)}</span></div>`);
 details+=`<div class="secondary-actions"><button>${line('恢复发电',s,high?28:26)}</button><button>${line('出售…',s,high?28:26)}</button></div><p>${line('热修完成后保持暂停；维修不降低热量。',small,high?25:23)}</p><p>${line('操作前按真实状态核对条件；不自动恢复发电。',small,high?25:23)}</p>`;
 out+=box('device-scroll',[x,by,w,bh],'scroll',`<div class="devcolumns"><div style="width:${listW}px;flex:none">${table}</div><div class="card device-detail" style="width:${detailW}px;flex:none">${details}</div></div>`);
 const widths=high?[104,68,194,87]:[92,60,172,78],texts=['地图定位','移动','逐座升级（不可用）','热修…'];let bx=0;
 let actions='';texts.forEach((t,i)=>{actions+=button(['locate','move','upgrade','repair'][i],t,[bx,0,widths[i],ah],i===3?'primary':i===2?'disabled':'',s);bx+=widths[i]+8;});
 out+=box('device-action-dock',[x,ay,w,ah],'dock',actions);
 window.GEOMETRY.candidate={type:'DEV-fixed-dock',ui,requestedDock:high?[98,627,1148,45]:[93,634,1158,40],proposedDock:[x,ay,w,ah],scroll:[x,by,w,bh],scrollEnd:bottom,scrollDockGap:8,statusTop:720-foot,statusGap:8,widths,order:['locate','move','upgrade','repair'],alert:[x,alertY,w,alertH],deltaFromExecutionCandidateY:high?-14:-10,outerChrome:{top,nav,footer:foot,source:'original scene.css high-scale tokens; R9d4 high A-only layout not silently applied to info page'},why:'Original authoring footer starts672/666. Requested dock bottom674/672 overlaps it by2/6. Candidate reserves8px: final bottom664/658.',detailOverflow:'Body scroll only; dock and warning fixed; sale/pause remain secondary in same detail content; no reordering business submissions',approved:false};return out;
}
window.GEOMETRY={version:D.version,revisions:['b06-F01-nav','b06-F01-income-gradient','b06-F01-route-state-arrow','b06-F02-dev-repair-amount-explicit'],kind,ui,theme,chosen,sourceMode:'design synthesis, not product execution'};
document.getElementById('canvas').innerHTML=kind==='LAY'?layout():kind==='DEV'?dev():pending();
document.documentElement.dataset.ready='1';
