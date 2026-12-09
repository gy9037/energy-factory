from pathlib import Path
O=Path(__file__).resolve().parents[1];s=(O.parent/'terrain-production-v2/index.html').read_text()
s=s.replace('terrain-production-v2','terrain-production-v3').replace('连续地貌生产层 · F01–F06','连续地貌 v3 · F01–F06')
a=s.index('<h1>');b=s.index('<nav>',a)
s=s[:a]+'''<h1>F01–F06 · 连续地貌 v3</h1><p>返工后的合格设计候选 · review · 未获用户视觉批准。自检与独立抽样记录在下方；这里展示设计合成，不是产品运行截图。</p><p class="notice"><strong>连续地面、自然林缘、独立障碍。</strong> 草地、河岸、海岸和峡谷先在同一画布连续绘制；购买时只移除对应的完整自然群落，不再换掉矩形地面。每次只加载一张960px预览，点击可看当前版本原尺寸。碰撞、可建与购买范围始终来自逻辑数据，不能由草地颜色或植被密度猜测。</p><p id="totals" aria-live="polite"></p>
''' +s[b:]
s=s.replace('96 项验收表 / F01 清单','验收表 / F01 清单').replace('视觉记录</a>','视觉记录</a> · <a href="independent-review.json">独立抽样复核</a>')
s=s.replace('<option value="v2">v2 返工</option><option value="v1">v1 对照（已撤出当前候选）</option>','<option value="v3">v3 当前候选</option><option value="v2">v2 失败历史对照</option>')
s=s.replace('当前地图的文件、尺寸、SHA256','当前 v3 地图的生产文件、源稿尺寸、SHA256')
s=s.replace('function key(){return $(\'version\').value+\'/\'+f.id+\'/\'+$(\'theme\').value}',"function key(){return $('version').value+'/'+f.id+'/'+$('theme').value+'/stage'+$('stage').value}")
s=s.replace("$('notes').value=r.notes||''}","$('notes').value=r.notes||'';stats()}")
old="if($('version').value==='v1')p='../terrain-production-v1/'+p;$('art').src=p;$('full').href=p;"
new="let preview=p;if($('version').value==='v2'){p='compare-v2/'+f.id+'-'+$('theme').value+'-stage-'+$('stage').value+'.png';preview=p}else if(l==='composite'){preview=f.id+'/thumbs/states-'+$('theme').value+'-stage-'+$('stage').value+'.png'}$('art').src=preview;$('full').href=p;let editable=$('version').value==='v3'&&l==='composite';$('review').disabled=$('notes').disabled=!editable;loadReview();"
assert old in s;s=s.replace(old,new)
s=s.replace("$('version').onchange=()=>{loadReview();show()}","$('version').onchange=()=>{if($('version').value==='v2')$('layer').value='composite';$('layer').disabled=$('version').value==='v2';loadReview();show()}")
s=s.replace("$('saved').textContent='已保存到当前浏览器'", "$('saved').textContent='已保存到当前浏览器';stats()")
s=s.replace("productIntegrated:false,review", "productIntegrated:false,userVisualApprovalOnlyByExplicitReview:true,review")
s=s.replace("a.download='terrain-production-review.json'", "a.download='terrain-production-v3-review.json'")
s=s.replace(";updateField();", ";updateField();")
insert='''
function stats(){let n={pending:0,confirmed:0,rejected:0,'needs-fix':0};for(const ff of TERRAIN.fields)for(const t of ['day','night'])for(let i=0;i<=ff.expansions.length;i++){let k='v3/'+ff.id+'/'+t+'/stage'+i,st=review[k]?.status||'pending';n[st]=(n[st]||0)+1}$('totals').textContent=`46个地图状态：确认 ${n.confirmed} · 待审 ${n.pending} · 驳回 ${n.rejected} · 需修 ${n['needs-fix']}。审核按地图/主题/扩建阶段保存，历史确认不继承。`}
document.addEventListener('keydown',e=>{if(!e.altKey||['TEXTAREA','INPUT'].includes(document.activeElement.tagName))return;if(e.key==='ArrowRight'||e.key==='ArrowLeft'){e.preventDefault();$('stage').selectedIndex=Math.max(0,Math.min($('stage').options.length-1,$('stage').selectedIndex+(e.key==='ArrowRight'?1:-1)));show()}if(['d','n'].includes(e.key.toLowerCase())){$('theme').value=e.key.toLowerCase()==='d'?'day':'night';show()}});
'''
s=s.replace('</script></html>',insert+'</script><p><small>键盘：Alt+←/→ 切换购买阶段；Alt+D/N 切换昼夜。图片为设计导出，真实产品验收另行记录。离线浏览：完整保留本文件夹，打开 index.html 即可；无需 CDN。</small></p></html>')
# stats is a hoisted declaration; updateField may invoke it before the literal script end.
(O/'index.html').write_text(s)
print('single-image review portal prepared')
