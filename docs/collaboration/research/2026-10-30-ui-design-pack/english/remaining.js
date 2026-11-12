const REMAINING_IDS=['B-01','CONTROL-LOCKED','REG-ALERT','FLOW-IMPORT','FLOW-EXPORT','FLOW-IMPORT-ERROR','A-RISK','LAY-BROKEN'];
window.ENGLISH_READY=false;
function remainingFinish(){
 if(!REMAINING_IDS.includes(page.id))return;
 document.body.dataset.remaining=page.id;
 const b=page.id==='B-01',risk=page.id==='A-RISK';
 if(b||risk){const inc=document.querySelector('.income-strip');if(inc)inc.innerHTML=`<div class="remaining-income"><div class="row"><span>Current income</span><strong>— /s</strong></div><div class="row"><span>Total income · Last 60 seconds</span><strong>${coin('0.00')}</strong></div><p>${risk?'No settled income recorded yet · Inspect the turbine at risk.':'No income recorded yet · Waiting for the first settlement.'}</p></div>`;}
 if(b||risk){let cards=document.querySelectorAll('.asidebody>.card');let summary=[...cards].find(c=>c.textContent.includes('Operations summary'));if(summary)summary.innerHTML='<h4>Operations summary</h4><div class="summary-inline"><div><small>Devices</small><b>8</b></div><div><small>Strategy</small><b>Sales first</b></div><div><small>Research</small><b>0 points</b></div></div>';}
 if(risk){const alert=document.querySelector('.asidebody>.alert');if(alert){document.querySelector('.income-strip').append(alert);alert.style.marginTop='8px';}}
 if(page.id==='FLOW-IMPORT')document.querySelector('.modalbody p').textContent='Choose a local save file.\n\nIts format, content version and integrity must be checked before you review the progress preview.\n\nSelecting a file does not replace your current progress.';
 if(page.id==='FLOW-EXPORT')document.querySelector('.modalbody p').textContent='Export a copy of successfully saved progress.\n\nContent version: 1.0.1\nSave generation: 1\n\nChoose where to save the copy.';
 if(page.id==='FLOW-IMPORT-ERROR')document.querySelector('.modalbody p').textContent='Cannot import: the content versions do not match.\n\nYour current progress has not been replaced.\n\nGo back and choose another file.';
 document.title=page.id+' · English proposal · EN-remaining1';
 document.fonts.ready.then(()=>{positionWorld();for(const el of document.querySelectorAll('.maptools button'))el.childNodes.forEach(n=>{if(n.nodeType===3)n.textContent=englishText(n.textContent)});requestAnimationFrame(()=>requestAnimationFrame(()=>{window.ENGLISH_READY=true;window.REMAINING_READY=true}))});
}
remainingFinish();