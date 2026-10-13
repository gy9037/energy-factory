extends SceneTree
# E1-06 r2b (round 2 batch 2, A6). Copy of e1/run-20261012T1543Z/drivers/e1_06_v2.gd (sha256
# e9fd73f0cbcee791f22b98df3644c6839200451ac26cd34b3eb2116ee788131b); v2 and its evidence are kept unchanged.
# v2 header: E1-06 v2 (E1 fix recheck: F5 + PM item L2). The shared helper block of run-20261012T1056Z drivers
# follows unchanged; then the case body (from e1_06_v1.gd + v2 L2/combination sampling; T2: synthetic input,
# not the template binary, not a human).
# r2b changes (marked "r2b"), A6 only; no theme colour, threshold or sampling change:
# - After each theme's 重试保存 the retry's own offline settlement may open the result card (a net loss over the
#   halted seconds is never exempt). On v2's code path nothing closed it, so it covered the next steps. It is
#   now recorded and closed with a click on 知道了 (no save change).
# - Then, per theme, one result card is opened on purpose with a real session.resume whose wall time is 60 s
#   behind the boundary (clock moved back: 0 s processed, state unchanged, one checkpoint), so the card's
#   text, notes line, risk line and 知道了 button go through the same live contrast harvest as every other
#   control; then closed by click.

const View=preload("res://src/p5_view.gd")
var ui
var steps:Array=[]
var fails:=0
var vdir:=""
var fixture:={}
func _init()->void:call_deferred("run")

func check(name:String,ok:bool,detail="")->void:
	print("E1CHK %s %s %s"%["PASS" if ok else "FAIL",name,str(detail)])
	if not ok:fails+=1
func freeze()->void:ui.session.last_mono=Time.get_ticks_msec()+100000000
func tick(n:int)->void:
	var s=ui.session;s.last_mono=0;s.advance(n*1000);freeze();ui.refresh()
func push(e:InputEvent)->void:freeze();root.push_input(e)
func click_at(p:Vector2,button:=MOUSE_BUTTON_LEFT)->void:
	var q:Vector2=root.get_final_transform()*p
	var mm:=InputEventMouseMotion.new();mm.position=q;mm.global_position=q;push(mm)
	var mb:=InputEventMouseButton.new();mb.button_index=button;mb.pressed=true;mb.position=q;mb.global_position=q;push(mb)
	var mr:InputEventMouseButton=mb.duplicate();mr.pressed=false;push(mr)
func pos_of(c:Control)->Vector2:
	var p:=c.get_global_rect().get_center()
	var w:=c.get_window()
	if w!=root:p+=Vector2(w.position)
	return p
func click(c:Control)->void:click_at(pos_of(c))
func move_to(c:Control)->void:
	var q:Vector2=root.get_final_transform()*pos_of(c)
	var mm:=InputEventMouseMotion.new();mm.position=q;mm.global_position=q;push(mm)
func key(code:int)->void:
	var k:=InputEventKey.new();k.keycode=code;k.physical_keycode=code;k.pressed=true;push(k)
	var kr:InputEventKey=k.duplicate();kr.pressed=false;push(kr)
func frames(n:int=2)->void:
	for i in range(n):await process_frame
	freeze()
func shot(name:String)->void:
	await RenderingServer.frame_post_draw
	var err:int=root.get_texture().get_image().save_png(vdir.path_join(name+".png"))
	print("E1SHOT ",name," err=",err)
func rects()->Array:
	var r:=[]
	for y in range(ui.map.rows()):
		for x in range(6):r.append(ui.map.cell(x,y).get_global_rect())
	return r
func bid(x:int,y:int)->int:
	var b=View.building_at(ui.game(),ui.field,x,y)
	return int(b.id) if not b.is_empty() else -1
func snap(label:String)->Dictionary:
	var s=ui.session;var f=root.gui_get_focus_owner()
	var g=ui.game()
	var d:={"step":label,"selected":ui.selected,"focus":str(f.name) if f!=null else "","hover":str(ui.map.hover_cell.name) if ui.map.hover_cell!=null else "",
		"event_id":int(s.state.event_id),"revision":int(s.store.revision),"ticks":int(g.core.ticks),"coins":int(g.core.coins),
		"field":ui.field,"page":ui.page_name,"halted":s.halted,"repairs":g.repairs.duplicate(true),
		"detail":ui.detail.name.text,"state":ui.detail.state.text if ui.detail.state.visible else "",
		"risk":ui.detail.risk.text if ui.detail.risk.visible else "","rep":ui.detail.rep_text.text if ui.detail.rep_text.visible else "",
		"alert_title":ui.alert_title.text if ui.alert_box.visible else "","alert_text":ui.alert_text.text if ui.alert_box.visible else "",
		"confirm_visible":ui.confirmation.visible,"confirm_title":ui.confirmation.title,"mode_label":ui.mode_label.text,
		"cells":[]}
	for b in g.core.fields[ui.field].buildings:
		var st=View.status(g,ui.field,b)
		d.cells.append({"id":int(b.id),"kind":b.kind,"x":int(b.x),"y":int(b.y),"heat":int(b.heat),"dur":int(b.durability),"damage":b.damage,"paused":b.paused,"label":st.label,"tl":st.tl})
	steps.append(d);print("E1STEP ",JSON.stringify(d))
	return d

func boot(w:int,h:int,theme:String="day")->void:
	root.size=Vector2i(w,h)
	ui=load("res://p5.tscn").instantiate();root.add_child(ui)
	await process_frame
	ui.set_process(false)
	vdir=ui.session.store.directory
	freeze()
	if theme!="":ui.set_theme_pref(theme)
	root.mouse_entered.connect(func():print("E1WM mouse_entered steps=",steps.size()," real=",root.get_mouse_position()))
	root.mouse_exited.connect(func():print("E1WM mouse_exited steps=",steps.size()," real=",root.get_mouse_position()))
	for i in range(30):await process_frame
	freeze()
	root.notification(Window.NOTIFICATION_WM_MOUSE_ENTER)
func inject(desc:Dictionary,fn:Callable)->void:
	# Documented fixture: direct in-memory edit of the independent save's state, then a real
	# checkpoint so the save on disk carries it. Recorded with the resulting save hash.
	fn.call(ui.game())
	var ok:bool=ui.session.checkpoint()
	var rec:={"desc":desc,"checkpoint":ok,"revision":int(ui.session.store.revision),"ticks":int(ui.game().core.ticks),
		"save_sha":FileAccess.get_sha256(vdir.path_join("save.json"))}
	fixture[str(fixture.size())]=rec
	print("E1FIXTURE ",JSON.stringify(rec))
	ui.sig="";ui.refresh()
func build_at(kind:String,cells:Array)->void:
	click(ui.build_btns[kind])
	for c in cells:click(ui.map.cell(c[0],c[1]))
	key(KEY_ESCAPE)
func finish(case_id:String,extra:Dictionary)->void:
	var out:={"case":case_id,"fixture":fixture,"steps":steps,"fails":fails,"window":[root.size.x,root.size.y],
		"content_scale":root.content_scale_factor,"theme":ui.th.mode,"theme_pref":ui.theme_pref}
	out.merge(extra)
	var f:=FileAccess.open(vdir.path_join(case_id.to_lower().replace("-","_")+"_result.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(out,"\t"));f.close()
	print("E1RESULT case=",case_id," fails=",fails)
	quit(0 if fails==0 else 1)
const FM=preload("res://src/p5_field_map.gd")
const TH=preload("res://src/p5_theme.gd")
var rec:={"modes":{}}
var cur:={}
var ground:Array=[]   # rendered ground samples (Color) from empty cells of the current mode
func lin(v:float)->float:return v/12.92 if v<=0.04045 else pow((v+0.055)/1.055,2.4)
func lum(c:Color)->float:return 0.2126*lin(c.r)+0.7152*lin(c.g)+0.0722*lin(c.b)
func cr(a:Color,b:Color)->float:
	var la:=lum(a);var lb:=lum(b)
	return (maxf(la,lb)+0.05)/(minf(la,lb)+0.05)
func over(fg:Color,bg:Color)->Color:
	var a:=fg.a
	return Color(fg.r*a+bg.r*(1.0-a),fg.g*a+bg.g*(1.0-a),fg.b*a+bg.b*(1.0-a),1.0)
func hx(c:Color)->String:return "#"+c.to_html(c.a<0.999)
func thr_of(cat:String)->float:
	if cat=="text":return 4.5
	if cat=="large" or cat=="key":return 3.0
	return 0.0
func add_row(row:Dictionary)->void:
	var t:=thr_of(row.cat);row.threshold=t
	row.pass=(float(row.ratio)>=t) if t>0 else null
	cur.pairs.append(row)
# Fixed pair: fg (may carry alpha) composited over an opaque bg.
func pair(id:String,cat:String,fg:Color,bg:Color,shot_name:String,note:String="")->void:
	var comp:=over(fg,bg)
	add_row({"id":id,"cat":cat,"fg":hx(fg),"bg":hx(bg),"fg_composite":hx(comp),"ratio":snappedf(cr(comp,bg),0.01),"shot":shot_name,"note":note})
# Ground-dependent pair: fg_fn/bg_fn map a rendered ground sample to opaque colours; min over samples.
func pair_g(id:String,cat:String,fg_fn:Callable,bg_fn:Callable,shot_name:String,note:String="",desc:String="")->void:
	var lo:=1e9;var hi:=0.0;var worst:={}
	for gs in ground:
		var f:Color=fg_fn.call(gs);var b:Color=bg_fn.call(gs);var r:=cr(f,b)
		if r<lo:lo=r;worst={"ground":hx(gs),"fg_composite":hx(f),"bg_composite":hx(b)}
		hi=maxf(hi,r)
	add_row({"id":id,"cat":cat,"desc":desc,"ratio":snappedf(lo,0.01),"ratio_max":snappedf(hi,0.01),"worst":worst,"shot":shot_name,"note":note})
func style_bg(sb:StyleBox)->Color:
	if sb is StyleBoxFlat and sb.draw_center:return sb.bg_color
	return Color(0,0,0,0)
func img_px(img:Image,p:Vector2)->Color:
	var q:=Vector2i(clampi(int(p.x),0,img.get_width()-1),clampi(int(p.y),0,img.get_height()-1))
	return img.get_pixelv(q)
func median(img:Image,r:Rect2)->Color:
	var rs:=[];var gs:=[];var bs:=[]
	for y in range(int(r.position.y),int(r.end.y)):
		for x in range(int(r.position.x),int(r.end.x)):
			var c:=img.get_pixel(x,y);rs.append(c.r);gs.append(c.g);bs.append(c.b)
	rs.sort();gs.sort();bs.sort();var m:=rs.size()/2
	return Color(rs[m],gs[m],bs[m],1)
func mode_color(img:Image,r:Rect2)->Color:
	var h:={};var best:="";var bn:=0
	var rr:=r.intersection(Rect2(Vector2.ZERO,Vector2(img.get_size())))
	for y in range(int(rr.position.y),int(rr.end.y)):
		for x in range(int(rr.position.x),int(rr.end.x)):
			var k:=img.get_pixel(x,y).to_html(false);var n:int=int(h.get(k,0))+1;h[k]=n
			if n>bn:bn=n;best=k
	return Color.html(best) if best!="" else Color(0,0,0,0)
func grab(name:String)->Image:
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	img.save_png(vdir.path_join(name+".png"));cur.shots.append(name+".png");print("E1SHOT ",name)
	return img
func global_rect(c:Control)->Rect2:
	var r:=c.get_global_rect();var w:=c.get_window()
	if w!=root:r.position+=Vector2(w.position)
	return r
# ---- live controls: theme colour chain from the actual Theme, cross-checked against the render ----
func bg_chain(n)->Dictionary:
	var layers:=[];var p=n;var src:="theme"
	while p!=null:
		if p is Window:
			if p!=root:layers.append(style_bg(p.get_theme_stylebox("panel")))
			break
		if p==ui.map or p==ui.region:src="rendered";break
		if p is Button and p==n:
			var st:="disabled" if p.disabled else ("pressed" if p.toggle_mode and p.button_pressed else "normal")
			layers.append(style_bg(p.get_theme_stylebox(st)))
		elif p is PanelContainer:layers.append(style_bg(p.get_theme_stylebox("panel")))
		if not layers.is_empty() and layers[-1].a>=0.999:break
		p=p.get_parent()
	var c:Color=ui.th.c("bg")
	for i in range(layers.size()-1,-1,-1):
		if layers[i].a>0:c=over(layers[i],c)
	return {"bg":c,"src":src}
var live_seen:={}
func live(n,img:Image,shot_name:String,where:String)->void:
	var text:String=n.text;var dis:bool=n is Button and n.disabled
	var fg:Color
	if n is Button:
		if dis:fg=n.get_theme_color("font_disabled_color")
		elif n.toggle_mode and n.button_pressed:fg=n.get_theme_color("font_pressed_color")
		elif n.has_focus():fg=n.get_theme_color("font_focus_color")
		else:fg=n.get_theme_color("font_color")
	else:fg=n.get_theme_color("font_color")
	var a:=1.0;var q=n
	while q is CanvasItem:
		a*=q.modulate.a;q=q.get_parent()
	fg.a*=a*n.self_modulate.a
	var size:int=n.get_theme_font_size("font_size")
	var ch:=bg_chain(n);var rr:=global_rect(n)
	var rb:=mode_color(img,rr)
	var bg:Color=ch.bg if ch.src=="theme" else rb
	var cat:="disabled" if dis else ("large" if size>=24 else "text")
	var key:="%s|%s|%s|%d|%s"%[cur.mode,hx(fg),hx(bg),size,cat]
	var comp:=over(fg,bg);var r:=cr(comp,bg)
	var rrat:=cr(over(fg,rb),rb)
	if live_seen.has(key):
		var row:Dictionary=live_seen[key]
		if row.examples.size()<6:row.examples.append({"where":where,"text":text.left(30),"shot":shot_name})
		return
	var row:={"id":"live:"+str(n.name),"cat":cat,"variation":str(n.theme_type_variation),"class":n.get_class(),"size":size,"fg":hx(fg),"bg":hx(bg),"bg_source":ch.src,
		"fg_composite":hx(comp),"ratio":snappedf(r,0.01),"rendered_bg":hx(rb),"rendered_bg_delta":snappedf(maxf(maxf(absf(rb.r-bg.r),absf(rb.g-bg.g)),absf(rb.b-bg.b))*255.0,0.1),
		"ratio_vs_rendered_bg":snappedf(rrat,0.01),"shot":shot_name,"examples":[{"where":where,"text":text.left(30),"shot":shot_name}]}
	if dis:row.note="禁用控件：WCAG 1.4.3 对不可用控件豁免；列出实际比值供统筹判定"
	live_seen[key]=row;add_row(row)
func walk(n,img:Image,shot_name:String,where:String)->void:
	if n is Window:
		if n!=root and not n.visible:return
		if n!=root and n.title!="":
			var fg:Color=n.get_theme_color("title_color");var bg:Color=style_bg(n.get_theme_stylebox("embedded_border"))
			var key:="%s|title|%s|%s"%[cur.mode,hx(fg),hx(bg)]
			if not live_seen.has(key):
				var row:={"id":"live:%s:title"%n.name,"cat":"text","size":n.get_theme_font_size("title_font_size"),"fg":hx(fg),"bg":hx(bg),"bg_source":"theme",
					"fg_composite":hx(fg),"ratio":snappedf(cr(fg,bg),0.01),"shot":shot_name,"examples":[{"where":where,"text":n.title,"shot":shot_name}]}
				live_seen[key]=row;add_row(row)
	elif n is Control:
		if not n.is_visible_in_tree():return
		if n==ui.picker:return
		if (n is Label or n is Button) and String(n.text).strip_edges()!="":live(n,img,shot_name,where+"/"+str(n.name))
	for c in n.get_children(true):walk(c,img,shot_name,where)
func harvest(img:Image,shot_name:String)->void:walk(root,img,shot_name,shot_name)
func sample_ground(img:Image)->void:
	ground=[]
	for xy in [[2,1],[3,1],[4,1],[1,2],[2,2],[4,2],[0,3],[1,3],[2,3],[3,3]]:
		var c=ui.map.cell(xy[0],xy[1])
		if bid(xy[0],xy[1])>=0:continue
		var r:=global_rect(c)
		ground.append(median(img,Rect2(r.position+Vector2(6,6),Vector2(14,14))))
		ground.append(median(img,Rect2(r.position+Vector2(r.size.x-22,r.size.y-22),Vector2(14,14))))
	var hs:=[]
	for gs in ground:hs.append(hx(gs))
	cur.ground_samples=hs
func cell_px(x:int,y:int,local:Vector2,img:Image)->String:
	return hx(img_px(img,global_rect(ui.map.cell(x,y)).position+local))
# Opaque colour clusters of an imported texture (overlay badge colours as rendered from the asset).
func clusters(tex:Texture2D)->Array:
	var img:=tex.get_image();if img.is_compressed():img.decompress()
	var h:={};var tot:=0
	for y in img.get_height():
		for x in img.get_width():
			var c:=img.get_pixel(x,y)
			if c.a<0.95:continue
			var k:=Color(snappedf(c.r,1.0/16),snappedf(c.g,1.0/16),snappedf(c.b,1.0/16)).to_html(false)
			if not h.has(k):h[k]={"n":0,"r":0.0,"g":0.0,"b":0.0}
			var e:Dictionary=h[k];e.n+=1;e.r+=c.r;e.g+=c.g;e.b+=c.b;tot+=1
	var arr:=[]
	for k in h:
		var e:Dictionary=h[k];arr.append({"color":Color(e.r/e.n,e.g/e.n,e.b/e.n),"n":int(e.n),"share":float(e.n)/maxf(1,tot)})
	arr.sort_custom(func(a,b):return a.n>b.n)
	return arr.slice(0,4)

func theme_tables(shot_field:String,shot_ui:String)->void:
	var T:Theme=ui.theme;var th=ui.th
	var bg:Color=th.c("bg");var panel:=style_bg(T.get_stylebox("panel","PanelContainer"))
	# Theme types (static table from the live Theme object of this mode)
	pair("theme:Label/PanelContainer","text",T.get_color("font_color","Label"),panel,shot_ui)
	pair("theme:MutedLabel/PanelContainer","text",T.get_color("font_color","MutedLabel"),panel,shot_ui)
	pair("theme:MutedLabel/InfoCard","text",T.get_color("font_color","MutedLabel"),style_bg(T.get_stylebox("panel","InfoCard")),shot_ui)
	pair("theme:BgMutedLabel/bg","text",T.get_color("font_color","BgMutedLabel"),bg,shot_ui)
	pair("theme:WarnTitle/WarnCard","text",T.get_color("font_color","WarnTitle"),style_bg(T.get_stylebox("panel","WarnCard")),shot_ui)
	pair("theme:Label/WarnCard","text",T.get_color("font_color","Label"),style_bg(T.get_stylebox("panel","WarnCard")),shot_ui)
	pair("theme:WarnTitle/PanelContainer","text",T.get_color("font_color","WarnTitle"),panel,shot_ui)
	pair("theme:DangerTitle/DangerCard","text",T.get_color("font_color","DangerTitle"),style_bg(T.get_stylebox("panel","DangerCard")),shot_ui)
	pair("theme:Label/DangerCard","text",T.get_color("font_color","Label"),style_bg(T.get_stylebox("panel","DangerCard")),shot_ui)
	pair("theme:DangerTitle/BarPanel","text",T.get_color("font_color","DangerTitle"),style_bg(T.get_stylebox("panel","BarPanel")),shot_ui)
	pair("theme:DangerTitle/bg","text",T.get_color("font_color","DangerTitle"),bg,shot_ui,"页脚 save_label 尚未保存")
	pair("theme:AccentLabel/PanelContainer","text",T.get_color("font_color","AccentLabel"),panel,shot_ui)
	pair("theme:Label/InfoCard","text",T.get_color("font_color","Label"),style_bg(T.get_stylebox("panel","InfoCard")),shot_ui)
	for st in ["normal","hover","pressed"]:
		var fk:="font_color" if st=="normal" else "font_%s_color"%st
		pair("theme:Button.%s"%st,"text",T.get_color(fk,"Button"),style_bg(T.get_stylebox(st,"Button")),shot_ui)
		pair("theme:PrimaryButton.%s"%st,"text",T.get_color(fk,"PrimaryButton"),style_bg(T.get_stylebox(st,"PrimaryButton")),shot_ui)
		pair("theme:BuildButton.%s"%st,"text",T.get_color(fk,"Button"),style_bg(T.get_stylebox(st,"BuildButton")),shot_ui)
	pair("theme:Button.disabled","disabled",T.get_color("font_disabled_color","Button"),style_bg(T.get_stylebox("disabled","Button")),shot_ui,"禁用：WCAG 1.4.3 豁免，列比值")
	pair("theme:PrimaryButton.disabled","disabled",T.get_color("font_disabled_color","PrimaryButton"),style_bg(T.get_stylebox("disabled","PrimaryButton")),shot_ui,"禁用：WCAG 1.4.3 豁免，列比值")
	pair("theme:SmallButton.disabled/bg","disabled",T.get_color("font_disabled_color","Button"),bg,"","结算中页脚按钮（SmallButton 禁用底透明→页面底）；WCAG 1.4.3 豁免，列比值")
	pair("theme:SmallButton.normal/bg","text",T.get_color("font_color","SmallButton"),bg,shot_ui)
	pair("theme:SmallButton.hover","text",T.get_color("font_hover_color","SmallButton"),style_bg(T.get_stylebox("hover","SmallButton")),shot_ui)
	pair("theme:NavButton.normal/HeaderPanel","text",T.get_color("font_color","Button"),style_bg(T.get_stylebox("panel","HeaderPanel")),shot_ui)
	pair("theme:NavButton.hover","text",T.get_color("font_hover_color","Button"),style_bg(T.get_stylebox("hover","NavButton")),shot_ui)
	pair("theme:Window.title","text",T.get_color("title_color","Window"),style_bg(T.get_stylebox("embedded_border","Window")),shot_ui)
	pair("theme:AcceptDialog.panel/Label","text",T.get_color("font_color","Label"),style_bg(T.get_stylebox("panel","AcceptDialog")),shot_ui)
	pair("theme:TooltipLabel/TooltipPanel","text",T.get_color("font_color","TooltipLabel"),style_bg(T.get_stylebox("panel","TooltipPanel")),"")
	pair("theme:ItemList/panel","text",T.get_color("font_color","ItemList"),style_bg(T.get_stylebox("panel","ItemList")),"")
	pair("theme:ItemList.selected","text",T.get_color("font_selected_color","ItemList"),over(style_bg(T.get_stylebox("selected","ItemList")),style_bg(T.get_stylebox("panel","ItemList"))),"")
	pair("theme:LineEdit","text",T.get_color("font_color","LineEdit"),style_bg(T.get_stylebox("normal","LineEdit")),"")
	# Key state boundaries (>=3)
	var fo:=T.get_stylebox("focus","Button") as StyleBoxFlat
	pair("key:Button.focus/panel","key",fo.border_color,panel,shot_ui,"焦点环在 3.5px 外扩处，背后为卡片底")
	pair("key:Button.focus/bg","key",fo.border_color,bg,shot_ui,"焦点环背后为页面底（页脚/标签）")
	pair("key:Button.focus/cell","key",fo.border_color,style_bg(T.get_stylebox("normal","Button")),shot_ui,"与按钮本体底色")
	var bp:=T.get_stylebox("pressed","BuildButton") as StyleBoxFlat
	pair("key:BuildButton.pressed border/BarPanel","key",bp.border_color,style_bg(T.get_stylebox("panel","BarPanel")),shot_ui,"当前建造类型/当前侧栏页（2px 强调边）")
	pair("key:BuildButton.pressed border/bg","key",bp.border_color,bg,shot_ui,"侧栏标签在页面底上")
	pair("key:BuildButton.pressed border/fill","key",bp.border_color,bp.bg_color,shot_ui)
	for v in ["ProgressBar","WarnBar","DangerBar"]:
		pair("key:%s.fill/track"%v,"key",style_bg(T.get_stylebox("fill",v)),style_bg(T.get_stylebox("background",v)),shot_ui,"进度条填充与轨道")
	pair("faint:Button.normal border/cell","faint",(T.get_stylebox("normal","Button") as StyleBoxFlat).border_color,style_bg(T.get_stylebox("normal","Button")),shot_ui,"普通淡线（PM 已接受 1.22–1.67）；按钮另有文字")
	pair("faint:PanelContainer border/bg","faint",(T.get_stylebox("panel","PanelContainer") as StyleBoxFlat).border_color,bg,shot_ui,"卡片描边淡线")
	pair("aux:Button.hover border/bg","aux_hover",(T.get_stylebox("hover","Button") as StyleBoxFlat).border_color,style_bg(T.get_stylebox("hover","Button")),shot_ui,"hover 辅助")
	pair("info:disabled vs enabled text","info",T.get_color("font_color","Button"),T.get_color("font_disabled_color","Button"),shot_ui,"启用/禁用文字之间的区分度（非阈值项）")
	# ---- map canvas (ground = rendered samples incl. grass tile) ----
	var sb:Dictionary=ui.map.sb
	var ink:Color=th.c("ink");var accent:Color=th.c("accent");var danger:Color=th.c("danger");var warning:Color=th.c("warning");var line:Color=th.c("line")
	var id:=func(g:Color)->Color:return g
	pair_g("map:col/row labels","text",func(g):return ink,id,shot_field,"12px 坐标字直接画在地面上","ink on ground")
	for tone in ["ink","accent","warning","danger"]:
		pair("map:pill text "+tone,"text",th.c(tone),style_bg(sb.pill),shot_field,"格内状态短标签 12px，底为不透明 panel 药丸")
	pair_g("map:pill/ground","info",func(g):return style_bg(sb.pill),id,shot_field,"药丸与地面（文字对药丸已单独计）")
	pair("map:bubble ink","text",ink,style_bg(sb.bubble),"","建造提示气泡")
	pair("map:bubble danger","text",danger,style_bg(sb.bubble),"","不可建提示气泡")
	pair_g("map:tag text on block","text",func(g):return ink,func(g):return over(style_bg(sb.block),g),shot_field,"需扩建标签（panel .88 叠地面）")
	pair_g("faint:grid line","faint",func(g):return over(sb.grid.border_color,g),id,shot_field,"格线（PM 已接受淡线）","gridLine@gridOpacity over ground")
	pair_g("faint:anchor cross","faint",func(g):return over(Color(th.mat("side"),th.mat_value("anchorOpacity")),g),id,shot_field,"空格中心十字（装饰，非唯一提示）")
	pair_g("aux:hover border","aux_hover",func(g):return over(sb.hover.border_color,over(sb.hover.bg_color,g)),func(g):return over(sb.hover.bg_color,g),shot_field,"hover 辅助（PM 已接受 2.30/2.67 区间）")
	pair_g("aux:hover fill/ground","aux_hover",func(g):return over(sb.hover.bg_color,g),id,shot_field,"hover 填充 vs 地面")
	pair_g("key:valid build border/fill","key",func(g):return over(sb.valid.border_color,over(sb.valid.bg_color,g)),func(g):return over(sb.valid.bg_color,g),"build_hint","有效建造：边框 vs 格内填充")
	pair_g("key:valid build border/ground","key",func(g):return over(sb.valid.border_color,g),id,"build_hint","有效建造：边框 vs 无填充地面（相邻非有效格）")
	pair_g("info:valid fill/ground","info",func(g):return over(sb.valid.bg_color,g),id,"build_hint","有效格填充与普通地面区分度")
	pair_g("key:target ok frame/valid fill","key",func(g):return over(sb.ok.border_color,over(sb.valid.bg_color,g)),func(g):return over(sb.valid.bg_color,g),"build_hint","吸附目标 2px")
	pair_g("key:target ok frame/ground","key",func(g):return over(sb.ok.border_color,g),id,"build_hint","v2 F5：吸附目标框 vs 格间地面")
	pair_g("info:sel_bg/valid fill","info",func(g):return over(sb.sel_bg.bg_color,g),func(g):return over(sb.valid.bg_color,g),"move_hint","v2 F5：选中底 vs 有效格填充（选中另有 2px 边/图标，非阈值项）")
	pair_g("key:target bad frame/fill","key",func(g):return over(sb.bad.border_color,over(sb.bad.bg_color,g)),func(g):return over(sb.bad.bg_color,g),"build_bad","不可建目标 2px")
	pair_g("key:selected border/sel_bg","key",func(g):return over(sb.sel.border_color,over(sb.sel_bg.bg_color,g)),func(g):return over(sb.sel_bg.bg_color,g),shot_field,"选中 2px 边 vs 选中底")
	pair_g("key:selected border/ground","key",func(g):return over(sb.sel.border_color,g),id,shot_field,"选中边 vs 相邻格地面")
	pair_g("info:sel_bg/ground","info",func(g):return over(sb.sel_bg.bg_color,g),id,shot_field,"选中底 vs 地面")
	pair_g("key:heat frame/ground","key",func(g):return over(sb.heat.border_color,g),id,shot_field,"热损坏 2px 框（未选中）")
	pair_g("key:heat frame/sel_bg","key",func(g):return over(sb.heat.border_color,over(sb.sel_bg.bg_color,g)),func(g):return over(sb.sel_bg.bg_color,g),shot_field,"热损坏框（选中时）")
	pair_g("key:repair bar fill/track","key",func(g):return accent,func(g):return line,shot_field,"格内维修进度条")
	pair_g("info:repair bar track/ground","info",func(g):return line,id,shot_field,"进度条轨道 vs 地面")
	# Map focus ring texture colour (dashed asset)
	var fcl:=clusters(th.textures[th.mode].focus)
	var fcol:Color=fcl[0].color if not fcl.is_empty() else Color.MAGENTA
	cur.focus_ring_clusters=fcl.map(func(e):return {"color":hx(e.color),"share":snappedf(e.share,0.001)})
	pair_g("key:map focus ring/ground","key",func(g):return fcol,id,shot_field,"格焦点虚线环（资产主色）")
	pair_g("key:map focus ring/sel_bg","key",func(g):return fcol,func(g):return over(sb.sel_bg.bg_color,g),shot_field,"焦点环落在选中格上")
	pair_g("key:map focus ring/valid fill","key",func(g):return fcol,func(g):return over(sb.valid.bg_color,g),"build_focus","v2 F5：焦点环落在相邻有效格填充上")
	for al in [0.3,0.75,0.9]:
		pair_g("aux:motion ring warning a=%.2f"%al,"aux_motion",func(g):return over(Color(warning,al),g),id,"motion","脉冲环（辅助；超温另有药丸文字+图标）")
		pair_g("aux:motion ring accent a=%.2f"%al,"aux_motion",func(g):return over(Color(accent,al),g),id,"motion","脉冲环（辅助；维修另有药丸文字+进度条+图标）")
	# Overlay badges (from the imported textures)
	cur.overlays={}
	for o in TH.OVERLAYS:
		var cl:=clusters(th.overlay(o))
		var rows:=[]
		for e in cl:
			var lo:=1e9
			for gs in ground:lo=minf(lo,cr(e.color,gs))
			rows.append({"color":hx(e.color),"share":snappedf(e.share,0.001),"min_vs_ground":snappedf(lo,0.01)})
		var inner:=cr(cl[0].color,cl[1].color) if cl.size()>1 else 0.0
		var best:=0.0
		for r in rows:
			if r.share>=0.15:best=maxf(best,r.min_vs_ground)
		cur.overlays[o]={"clusters":rows,"top2_ratio":snappedf(inner,0.01),"badge_vs_ground":snappedf(best,0.01)}
		add_row({"id":"overlay:%s badge/ground"%o,"cat":"key","ratio":snappedf(best,0.01),"shot":"icons","note":"占比≥15% 的最强主色 vs 渲染地面最差样本"})
		add_row({"id":"overlay:%s glyph/badge"%o,"cat":"key","ratio":snappedf(inner,0.01),"shot":"icons","note":"前两主色之间（徽章底 vs 符号）"})

func icon_sheet(name:String)->Dictionary:
	var th=ui.th
	var layer:=CanvasLayer.new();layer.layer=100;root.add_child(layer)
	var g:Color=ground[0] if not ground.is_empty() else th.mat("ground")
	var bgc:=ColorRect.new();bgc.color=g;bgc.position=Vector2.ZERO;bgc.size=Vector2(root.size);layer.add_child(bgc)
	var cols:=[]
	for k in TH.KINDS:cols.append([k,""])
	for o in ["heat_broken","overheat","repairing","expired","paused","auto_maint","selected"]:cols.append(["g1",o])
	var placed:=[]
	var y:=16.0
	for sz in [32,48,64]:
		var x:=16.0
		for c in cols:
			var t:=TextureRect.new();t.texture=th.building(c[0]);t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;t.stretch_mode=TextureRect.STRETCH_SCALE
			t.position=Vector2(x,y);t.size=Vector2(sz,sz);layer.add_child(t)
			if c[1]!="":
				var o:=TextureRect.new();o.texture=th.overlay(c[1]);o.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;o.stretch_mode=TextureRect.STRETCH_SCALE
				o.position=t.position;o.size=t.size;layer.add_child(o)
			placed.append({"kind":c[0],"overlay":c[1],"size":sz,"rect":Rect2(x,y,sz,sz)})
			x+=sz+18
		y+=sz+40
	await frames(3)
	var img:Image=await grab(name)
	var out:=[]
	for p in placed:
		var r:Rect2=p.rect;var diff:=0;var strong:=0
		for yy in range(int(r.position.y),int(r.end.y)):
			for xx in range(int(r.position.x),int(r.end.x)):
				var c:=img.get_pixel(xx,yy)
				if absf(c.r-g.r)+absf(c.g-g.g)+absf(c.b-g.b)<0.03:continue
				diff+=1
				if cr(c,g)>=3.0:strong+=1
		out.append({"kind":p.kind,"overlay":p.overlay,"size":p.size,"drawn_px":diff,"strong_px":strong,"strong_share":snappedf(float(strong)/maxf(1,diff),0.001),"coverage":snappedf(float(diff)/(r.size.x*r.size.y),0.001)})
	layer.queue_free();await frames(2)
	return {"ground":hx(g),"items":out}

func motion_probe(m:String)->Dictionary:
	var map=ui.map;var out:={}
	ui.set_motion(true);ui.sig="";ui.refresh();await frames()
	var pulsing:=[]
	for c in map.pulsing:pulsing.append(str(c.name))
	out.pulsing=pulsing
	var a0:float=map.anim_t;await frames(6);var a1:float=map.anim_t
	out.motion_on_anim_advances=a1!=a0
	map.set_process(false)
	map.anim_t=0.9;map.tick_anim()
	out.alpha_phaseA={"hot":snappedf(map.pulse_alpha(FM.PULSE_HOT),0.001),"repair":snappedf(map.pulse_alpha(FM.PULSE_REPAIR),0.001)}
	var img_a:Image=await grab("e1_06_%s_motion_on_phaseA"%m)
	map.anim_t=0.3;map.tick_anim()
	out.alpha_phaseB={"hot":snappedf(map.pulse_alpha(FM.PULSE_HOT),0.001),"repair":snappedf(map.pulse_alpha(FM.PULSE_REPAIR),0.001)}
	var img_b:Image=await grab("e1_06_%s_motion_on_phaseB"%m)
	map.set_process(true)
	ui.set_motion(false);ui.sig="";ui.refresh();await frames(2)
	var s0:float=map.anim_t;await frames(6);var s1:float=map.anim_t
	out.motion_off_anim_frozen=s0==s1
	out.static_alpha=map.pulse_alpha(1.2)
	var img_c:Image=await grab("e1_06_%s_motion_off"%m)
	# Pixel diff on each pulsing cell: on-phase-A/B vs off. All differing pixels must lie in the ring band.
	var cells:={}
	for c in map.pulsing:
		var r:=global_rect(c);var inner:=r.grow(-FM.RING_INSET)
		var band_in:=inner.grow(-3.5);var band_out:=inner.grow(1.5)
		var res:={}
		for pr in [["A",img_a],["B",img_b]]:
			var d_in:=0;var d_out:=0
			for y in range(int(r.position.y),int(r.end.y)):
				for x in range(int(r.position.x),int(r.end.x)):
					var p1:Color=pr[1].get_pixel(x,y);var p2:=img_c.get_pixel(x,y)
					if absf(p1.r-p2.r)+absf(p1.g-p2.g)+absf(p1.b-p2.b)<0.02:continue
					var pt:=Vector2(x+0.5,y+0.5)
					if band_out.has_point(pt) and not band_in.has_point(pt):d_in+=1
					else:d_out+=1
			res[pr[0]]={"diff_in_ring_band":d_in,"diff_outside_band":d_out}
		var pill:=Rect2(r.position+FM.PILL.position,FM.PILL.size)
		var same_pill:=true
		for y in range(int(pill.position.y),int(pill.end.y)):
			for x in range(int(pill.position.x),int(pill.end.x)):
				if img_a.get_pixel(x,y)!=img_c.get_pixel(x,y) or img_b.get_pixel(x,y)!=img_c.get_pixel(x,y):same_pill=false
		res.pill_identical=same_pill
		var b:=View.building_at(ui.game(),0,c.gx,c.gy);var st:=View.status(ui.game(),0,b)
		res.label=st.label;res.tl=st.tl;res.hot=st.hot
		cells[str(c.name)]=res
	out.cells=cells
	ui.set_motion(true);ui.sig="";ui.refresh();await frames()
	return out

# ======== v2 (F5 recheck + PM item L2): rendered-pixel sampling around every valid build frame ========
# PM asked for the worst actual texture/combination in the buildable area, not the median ground.
# Everything below reads screenshot pixels at content scale 1.0 (1 logical px = 1 image px; cell rects
# are integer). Profile d = pixels inward from the cell edge, perpendicular to one straight side
# (corners excluded: 8 px from each end): d=-1 is the neighbour's last column/row and d=0 this cell's
# edge, i.e. the 2 px gap between cells; frames are drawn on rect.grow(-1), so the stroke is
# d=1..width and d=width+1 is the first pixel inside.
var lumc:={}
func lum_k(c:Color)->float:
	var k:=c.to_html(false)
	if not lumc.has(k):lumc[k]=lum(c)
	return lumc[k]
func crk(a:Color,b:Color)->float:
	var la:=lum_k(a);var lb:=lum_k(b)
	return (maxf(la,lb)+0.05)/(minf(la,lb)+0.05)
func dev(a:Color,b:Color)->float:return maxf(maxf(absf(a.r-b.r),absf(a.g-b.g)),absf(a.b-b.b))*255.0
func unfocus_cells()->void:
	var f=root.gui_get_focus_owner()
	if f!=null and f in ui.map.cells:f.release_focus()
func vis_region()->Rect2:
	return Rect2(Vector2.ZERO,Vector2(root.size)).intersection(global_rect(ui.scroller)).intersection(global_rect(ui.map))
# Things legitimately drawn over a frame edge on the map's top layer. Profiles/pixels touching them
# are skipped and counted by reason (never silently dropped).
func occluders()->Array:
	var out:=[];var mp:=global_rect(ui.map).position
	var b:Dictionary=ui.map.bubble()
	if not b.is_empty():out.append({"what":"hint bubble","rect":Rect2(b.rect.position+mp,b.rect.size).grow(2)})
	for t in ui.map.tags():out.append({"what":"map tag","rect":Rect2(t.rect.position+mp,t.rect.size).grow(2)})
	var g:Dictionary=ui.game();var sel:Dictionary=View.find(g,ui.field,ui.selected)
	if not sel.is_empty():
		for o in View.cooling_partners(g,ui.field,sel):
			var a:Vector2=ui.map.cell_rect(int(o.x),int(o.y)).get_center();var z:Vector2=ui.map.cell_rect(int(sel.x),int(sel.y)).get_center()
			out.append({"what":"cooling arrow","rect":Rect2((a+z)/2+mp-Vector2(16,16),Vector2(32,32))})
	var f=root.gui_get_focus_owner()
	if f!=null and f in ui.map.cells:out.append({"what":"keyboard focus ring","rect":global_rect(f).grow(6)})
	return out
func occ_list(occ:Array)->Array:
	return occ.map(func(o):return {"what":o.what,"rect":[o.rect.position.x,o.rect.position.y,o.rect.size.x,o.rect.size.y]})
func blocked_by(p:Vector2i,occ:Array,reg:Rect2)->String:
	var q:=Vector2(p)+Vector2(0.5,0.5)
	if not reg.has_point(q):return "outside the visible map"
	for o in occ:
		if o.rect.has_point(q):return o.what
	return ""
func profiles(c,sides:Array,width:int)->Array:
	var r:=global_rect(c);var x0:=int(r.position.x);var y0:=int(r.position.y);var w:=int(r.size.x);var h:=int(r.size.y)
	var out:=[]
	for s in sides:
		var n:int=h if s in ["left","right"] else w
		for t in range(8,n-8):
			var pts:=[]
			for d in range(-1,width+2):
				match s:
					"left":pts.append(Vector2i(x0+d,y0+t))
					"right":pts.append(Vector2i(x0+w-1-d,y0+t))
					"top":pts.append(Vector2i(x0+t,y0+d))
					_:pts.append(Vector2i(x0+t,y0+h-1-d))
			out.append({"side":s,"t":t,"pts":pts})
	return out
func coords(cells:Array)->Array:return cells.map(func(c):return View.coord(c.gx,c.gy))
# Frame stroke vs the pixels next to it: outside = both gap pixels (d=-1,0), inside = d=width+1.
# items = [[cell, [sides]], ...]; min over every profile. With ref (the same view rendered without
# the keyboard focus): a profile whose inside pixel differs from ref was painted there by the focus
# change itself (the preview icon, or a speck of the dashed ring texture), not the fill; it is
# skipped, counted by reason and listed (first 12), never silently dropped.
func frame_group(key:String,img:Image,shot_name:String,items:Array,width:int,occ:Array,use_out:bool,use_in:bool,ref:Image=null)->Dictionary:
	var reg:=vis_region();var accent:Color=ui.th.c("accent")
	var n:=0;var skipped:={};var maxdev:=0.0;var maxdev_at:=[];var used:={};var ref_list:=[]
	var lo_o:=1e9;var lo_i:=1e9;var wo:={};var wi:={};var cols_o:={};var cols_i:={}
	var icon:Rect2=FM.ICON
	for it in items:
		var c=it[0]
		for pr in profiles(c,it[1],width):
			var why:=""
			for p in pr.pts:
				why=blocked_by(p,occ,reg)
				if why!="":break
			if why=="" and ref!=null:
				var q:Vector2i=pr.pts[2+width]
				var now:=img.get_pixel(q.x,q.y);var was:=ref.get_pixel(q.x,q.y)
				if dev(now,was)>3.0:
					var local:=Vector2(q)+Vector2(0.5,0.5)-global_rect(c).position
					why="preview icon (inside pixel changed vs no-focus render)" if icon.has_point(local) else "focus ring texture inside the cell (inside pixel changed vs no-focus render)"
					if ref_list.size()<12:ref_list.append({"at":[View.coord(c.gx,c.gy),pr.side,pr.t,q.x,q.y],"now":hx(now),"no_focus":hx(was),"why":why})
			if why!="":
				skipped[why]=int(skipped.get(why,0))+1;continue
			n+=1;used[View.coord(c.gx,c.gy)]=true
			var col:=[]
			for p in pr.pts:col.append(img.get_pixel(p.x,p.y))
			var st:=col.slice(2,2+width)
			for si in range(st.size()):
				var dv:=dev(st[si],accent)
				if dv>maxdev:maxdev=dv;maxdev_at=[View.coord(c.gx,c.gy),pr.side,pr.t,pr.pts[2+si].x,pr.pts[2+si].y,hx(st[si])]
			var at:=[View.coord(c.gx,c.gy),pr.side,pr.t,pr.pts[0].x,pr.pts[0].y]
			if use_out:
				for o in [col[0],col[1]]:
					cols_o[o.to_html(false)]=true
					for s in st:
						var r:=crk(s,o)
						if r<lo_o:lo_o=r;wo={"at":at,"stroke":hx(s),"bg":hx(o)}
			if use_in:
				var i:Color=col[2+width];cols_i[i.to_html(false)]=true
				for s in st:
					var r:=crk(s,i)
					if r<lo_i:lo_i=r;wi={"at":at,"stroke":hx(s),"bg":hx(i)}
	var res:={"key":key,"shot":shot_name,"width":width,"profiles":n,"cells":used.keys(),"skipped":skipped,"occluders":occ_list(occ),"accent":hx(accent),
		"stroke_max_dev_255":snappedf(maxdev,0.1),"stroke_max_dev_at":maxdev_at}
	if ref!=null:res["ref_skipped_examples"]=ref_list
	if n==0:lo_o=0.0;lo_i=0.0   # nothing sampled must not read as a pass
	if use_out:res.merge({"min_vs_outside":snappedf(lo_o,0.01),"worst_outside":wo,"outside_colours":cols_o.size()})
	if use_in:res.merge({"min_vs_inside":snappedf(lo_i,0.01),"worst_inside":wi,"inside_colours":cols_i.size()})
	cur.l2[key]=res
	return res
# Every rendered pixel inside the listed cells (inset px from the edge) against the accent stroke
# colour: the worst texture pixel anywhere in the area. Not background, so excluded and counted:
# the centre anchor cross (+-6 px) and the four 8x8 corner squares, which hold the frame's own
# rounded arc (radius 6 on rect.grow(-1)) and its anti-aliasing - the same 8 px the straight-side
# profiles leave out. The corner squares lie on the same tiled grass texture as the rest.
func area_worst(key:String,img:Image,shot_name:String,cells:Array,inset:int,occ:Array,note:String)->Dictionary:
	var reg:=vis_region();var accent:Color=ui.th.c("accent")
	var hist:={};var first:={};var n:=0;var skipped:=0;var corner_px:=0;var cross_px:=0
	for c in cells:
		var r:=global_rect(c);var x0:=int(r.position.x);var y0:=int(r.position.y);var x1:=int(r.end.x);var y1:=int(r.end.y)
		var mx:=int(r.get_center().x);var my:=int(r.get_center().y)
		for y in range(y0+inset,y1-inset):
			for x in range(x0+inset,x1-inset):
				if absi(x-mx)<=6 and absi(y-my)<=6:
					cross_px+=1;continue
				if (x<x0+8 or x>=x1-8) and (y<y0+8 or y>=y1-8):
					corner_px+=1;continue
				if blocked_by(Vector2i(x,y),occ,reg)!="":
					skipped+=1;continue
				var k:=img.get_pixel(x,y).to_html(false)
				if not hist.has(k):
					hist[k]=0;first[k]=[View.coord(c.gx,c.gy),x,y]
				hist[k]+=1;n+=1
	var rows:=[]
	for k in hist:rows.append({"colour":"#"+k,"px":hist[k],"ratio":snappedf(crk(accent,Color.html(k)),0.01),"first_at":first[k]})
	rows.sort_custom(func(a,b):return a.ratio<b.ratio)
	var res:={"key":key,"shot":shot_name,"note":note,"cells":coords(cells),"inset":inset,"pixels":n,"skipped_px":skipped,"occluders":occ_list(occ),
		"excluded_px":{"corner_8x8_frame_arc":corner_px,"centre_anchor_cross":cross_px},
		"distinct_colours":rows.size(),"accent":hx(accent),"min_ratio":rows[0].ratio if not rows.is_empty() else 0.0,"worst_colours":rows.slice(0,6)}
	cur.l2[key]=res
	return res
# Keyboard focus ring (dashed accent texture) around one cell: pixels it changes against a render
# without it (same build mode, no hover). Core = changed pixels outside the cell within 8/255 of
# accent; the ring's anti-aliased edge pixels are changed but not core, so they count as neither
# ring nor neighbour. Neighbouring building cells' content area = their rect.grow(-2) (icon, status
# pill); the rest outside the cell is the 2 px gap, ground or a neighbour's valid fill/frame.
# Adjacent = every 4-neighbour of a core pixel that the ring did not change and is not accent-like
# (the dash ends and the ring's edges), in three classes:
# - gap / ground / valid fill (key row);
# - a neighbour cell's own faint frame line (sb.grid, d=1 of that cell), seen in a dash gap (faint/aux
#   row, no threshold, listed on its own so the result is not mixed into the ground figure);
# - neighbouring building content (observation row, not a frame contrast).
# Covered: what the core pixels hide, by class; covered_ink_px = covered building-content pixels
# with >=3:1 against the pill/panel colour (text or icon ink), i.e. whether the ring hides any.
# Inner specks: changed pixels inside the cell beyond the 2 px target frame and outside the
# preview icon (texture artefacts of the 9-patch ring), listed.
func content_of(p:Vector2i,bld:Array)->String:
	var q:=Vector2(p)+Vector2(0.5,0.5)
	for b in bld:
		if b.rect.has_point(q):return b.cell
	return ""
func frame_line_of(p:Vector2i)->String:
	var q:=Vector2(p)+Vector2(0.5,0.5)
	for o in ui.map.cells:
		if not o.visible:continue
		var gr:=global_rect(o)
		if not gr.has_point(q):continue
		var d:=mini(mini(p.x-int(gr.position.x),int(gr.end.x)-1-p.x),mini(p.y-int(gr.position.y),int(gr.end.y)-1-p.y))
		return View.coord(o.gx,o.gy) if d==1 else ""
	return ""
func ring_probe(key:String,img_f:Image,img_n:Image,shot_name:String,c,occ:Array)->Dictionary:
	var accent:Color=ui.th.c("accent");var panel:Color=ui.th.c("panel");var reg:=vis_region()
	var icon:Rect2=FM.ICON
	var r:=global_rect(c);var band:=r.grow(6)
	var bld:=[]
	for o in ui.map.cells:
		if o!=c and o.visible and bid(o.gx,o.gy)>=0:bld.append({"cell":View.coord(o.gx,o.gy),"rect":global_rect(o).grow(-2)})
	var changed:={};var core:=[];var specks:=[]
	for y in range(int(band.position.y),int(band.end.y)):
		for x in range(int(band.position.x),int(band.end.x)):
			var q:=Vector2(x+0.5,y+0.5)
			if blocked_by(Vector2i(x,y),occ,reg)!="":continue
			var a:=img_f.get_pixel(x,y);var b:=img_n.get_pixel(x,y)
			if dev(a,b)<=3.0:continue
			if r.has_point(q):
				var lp:=q-r.position
				if minf(minf(lp.x,r.size.x-lp.x),minf(lp.y,r.size.y-lp.y))>3.0 and not icon.has_point(lp):
					specks.append({"px":[x,y],"now":hx(a),"no_focus":hx(b),"vs_no_focus":snappedf(crk(a,b),0.01)})
				continue
			changed[Vector2i(x,y)]=true
			if dev(a,accent)<=8.0:core.append(Vector2i(x,y))
	var cov:={};var cov_content:={};var ink:=0;var lo_cg:=1e9;var wcg:={};var dmin:=99;var dmax:=-99
	var lo_g:=1e9;var wg:={};var adj_n:=0;var lo_l:=1e9;var wl:={};var adj_l:=0;var lo_b:=1e9;var wb:={};var adj_b:=0
	for p in core:
		var a:=img_f.get_pixel(p.x,p.y);var b:=img_n.get_pixel(p.x,p.y)
		var d:=mini(mini(p.x-int(r.position.x),int(r.end.x)-1-p.x),mini(p.y-int(r.position.y),int(r.end.y)-1-p.y))
		dmin=mini(dmin,d);dmax=maxi(dmax,d)
		var bc:=content_of(p,bld);var cls:=""
		if dev(b,accent)<=24.0:cls="accent-like (a neighbour's frame stroke)"
		elif bc!="":
			cls="building content: "+("status pill background" if dev(b,panel)<=3.0 else "other")
			cov_content[hx(b)]=int(cov_content.get(hx(b),0))+1
			if crk(b,panel)>=3.0:ink+=1
		else:
			cls="gap / ground / fill / faint frame line"
			var rc:=crk(a,b)
			if rc<lo_cg:lo_cg=rc;wcg={"px":[p.x,p.y],"ring":hx(a),"covered":hx(b)}
		cov[cls]=int(cov.get(cls,0))+1
		for dl in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
			var q:Vector2i=p+dl
			if changed.has(q) or r.has_point(Vector2(q)+Vector2(0.5,0.5)) or blocked_by(q,occ,reg)!="":continue
			var e:=img_f.get_pixel(q.x,q.y)
			if dev(e,accent)<=8.0:continue
			var r2:=crk(a,e);var qc:=content_of(q,bld);var ql:=frame_line_of(q)
			if qc!="":
				adj_b+=1
				if r2<lo_b:lo_b=r2;wb={"px":[q.x,q.y],"cell":qc,"ring":hx(a),"next_to":hx(e)}
			elif ql!="":
				adj_l+=1
				if r2<lo_l:lo_l=r2;wl={"px":[q.x,q.y],"cell":ql,"ring":hx(a),"next_to":hx(e)}
			else:
				adj_n+=1
				if r2<lo_g:lo_g=r2;wg={"px":[q.x,q.y],"ring":hx(a),"next_to":hx(e)}
	if adj_n==0:lo_g=0.0
	if adj_l==0:lo_l=0.0
	if adj_b==0:lo_b=-1.0
	if lo_cg>1e8:lo_cg=0.0
	var res:={"key":key,"shot":shot_name,"cell":View.coord(c.gx,c.gy),"changed_px":changed.size(),"core_px":core.size(),"core_d_range":[dmin,dmax],
		"occluders":occ_list(occ),"accent":hx(accent),"neighbour_buildings":bld.map(func(b):return b.cell),
		"adjacent_px":adj_n,"min_ring_vs_adjacent":snappedf(lo_g,0.01),"worst_adjacent":wg,
		"frame_line_adjacent_px":adj_l,"min_ring_vs_frame_line":snappedf(lo_l,0.01),"worst_frame_line":wl,
		"neighbour_content_adjacent_px":adj_b,"min_ring_vs_neighbour_content":snappedf(lo_b,0.01),"worst_neighbour_content":wb,
		"min_ring_vs_covered_ground":snappedf(lo_cg,0.01),"worst_covered_ground":wcg,
		"covered_by_class":cov,"covered_building_content_colours":cov_content,"covered_ink_px":ink,"inner_specks":specks.size(),"inner_speck_examples":specks.slice(0,12)}
	cur.l2[key]=res
	return res
func l2_row(id:String,ratio:float,shot_name:String,note:String)->void:
	add_row({"id":id,"cat":"key","ratio":ratio,"shot":shot_name,"note":note})
	print("E1L2 %s %.2f %s · %s"%[cur.mode,ratio,id,note])
# Terrain decoration must never sit inside a buildable cell (so the only art under a valid frame is
# the ground style + the grass tile).
func decor_check(tag:String)->Dictionary:
	var hits:=[];var seen:=[]
	for t in ui.map.decor+[ui.map.river,ui.map.center_rock]:
		if not t.is_visible_in_tree():continue
		var tr:=global_rect(t);seen.append([str(t.name),[tr.position.x,tr.position.y,tr.size.x,tr.size.y]])
		for c in ui.map.cells:
			if c.visible and View.mask(ui.game(),ui.field,c.gx,c.gy)!="blocked" and tr.intersects(global_rect(c)):hits.append([str(t.name),View.coord(c.gx,c.gy)])
	return {"where":tag,"decor_visible":seen,"inside_buildable":hits}

# Field A build mode (pointer on E2 = snap target) + the no-build ground reference.
func l2_build_hint(m:String,img:Image,img_ref:Image)->void:
	var sh:="e1_06_%s_build_hint"%m;var occ:=occluders()
	var tgt=ui.map.target();var sel=null
	if ui.selected>=0:
		var s:Dictionary=View.find(ui.game(),ui.field,ui.selected);sel=ui.map.cell(int(s.x),int(s.y))
	var vc:=valid_cells([tgt]);var items:=vc.map(func(c):return [c,["left","right","top","bottom"]])
	var g:=frame_group("A_valid_border",img,sh,items,1,occ,true,true)
	l2_row("L2:valid border/gap ground (A, all valid cells, rendered worst)",g.min_vs_outside,sh,"%d 条剖面 · %d 格"%[g.profiles,g.cells.size()])
	l2_row("L2:valid border/valid fill (A, all valid cells, rendered worst)",g.min_vs_inside,sh,"%d 条剖面"%g.profiles)
	var t:=frame_group("A_target_ok_hover",img,sh,[[tgt,["left","right","bottom"]]],2,occ,true,true)
	l2_row("L2:target ok frame/gap ground (hover E2, rendered)",t.min_vs_outside,sh,"2px 吸附框；上边被预览图标覆盖，取左/右/下")
	l2_row("L2:target ok frame/valid fill (hover E2, rendered)",t.min_vs_inside,sh,"")
	var a:=area_worst("A_valid_fill_area",img,sh,vc,2,occ,"有效格内全部像素（填充+草地纹理）")
	l2_row("L2:accent vs every valid-fill pixel (A)",a.min_ratio,sh,"%d px · %d 种颜色"%[a.pixels,a.distinct_colours])
	var gr:=area_worst("A_ground_texture",img_ref,"e1_06_%s_ground_ref"%m,empty_cells(),2,occluders(),"非建造模式下全部空格内部像素（地面+草地纹理，最不利纹理）")
	l2_row("L2:accent vs every ground-texture pixel (A, no build mode)",gr.min_ratio,"e1_06_%s_ground_ref"%m,"%d px · %d 种颜色"%[gr.pixels,gr.distinct_colours])
	cur.l2.A_build_hint_state={"target":View.coord(tgt.gx,tgt.gy) if tgt!=null else "","selected":View.coord(sel.gx,sel.gy) if sel!=null else "","valid_cells":coords(vc),"decor":decor_check("A")}
func valid_cells(exclude:Array)->Array:
	var out:=[]
	for c in ui.map.cells:
		if not c.visible or c in exclude or bid(c.gx,c.gy)>=0:continue
		if ui.cell_hint(c.gx,c.gy).get("ok",false):out.append(c)
	return out
func empty_cells()->Array:
	var out:=[]
	for c in ui.map.cells:
		if c.visible and bid(c.gx,c.gy)<0 and View.mask(ui.game(),ui.field,c.gx,c.gy)=="open":out.append(c)
	return out
# Field A build mode, pointer off the map: (a) no keyboard focus, (b) keyboard focus on valid C2.
# (a) also carries the selected heat-broken D3 next to valid cells.
func l2_focus(m:String,img_n:Image,img_f:Image,occ_n:Array,occ_f:Array)->void:
	var shn:="e1_06_%s_build_nofocus"%m;var shf:="e1_06_%s_build_focus"%m
	var s:Dictionary=View.find(ui.game(),ui.field,ui.selected);var sel=ui.map.cell(int(s.x),int(s.y))
	var g:=frame_group("A_selected_in_build_mode",img_n,shn,[[sel,["left","right"]]],2,occ_n,true,true)
	l2_row("L2:selected border/gap ground (D3 in build mode, rendered)",g.min_vs_outside,shn,"2px 选中边；上/下边有图标与状态药丸，取左/右")
	l2_row("L2:selected border/sel_bg (D3 in build mode, rendered)",g.min_vs_inside,shn,"")
	var fc=ui.map.cell(2,1)
	var occ_ring:=occ_f.filter(func(o):return o.what!="keyboard focus ring")
	var t:=frame_group("A_target_ok_focus",img_f,shf,[[fc,["left","right","top","bottom"]]],2,occ_ring,false,true,img_n)
	l2_row("L2:target ok frame/valid fill (keyboard focus C2, rendered)",t.min_vs_inside,shf,"外侧由焦点环覆盖，见 ring 项；内侧像素被预览图标/虚线环斑点改写的剖面单列跳过：%s"%JSON.stringify(t.skipped))
	var rg:=ring_probe("A_focus_ring_C2",img_f,img_n,shf,fc,occ_ring)
	l2_row("L2:focus ring/adjacent gap, ground, valid fill (C2, rendered)",rg.min_ring_vs_adjacent,shf,"%d 相邻像素（虚线端与边缘）；环替换的地面/格间像素 最低 %.2f"%[rg.adjacent_px,rg.min_ring_vs_covered_ground])
	# Ring vs a neighbour's faint grid line (sb.grid, itself 1.2-1.7 vs ground, PM-accepted faint line):
	# counted with the faint/aux rows (no threshold) under "普通淡格线接受边界不变"; value + pixels kept
	# and printed so the PM can rule on it.
	var fl:={"id":"faint:focus ring/neighbour faint frame line in dash gaps (C2, rendered)","cat":"faint","ratio":rg.min_ring_vs_frame_line,"shot":shf,
		"note":"%d 相邻像素；最不利 %s（相邻格 d=1 普通淡格线，经虚线间隙露出）；按普通淡格线归 faint/aux，不计阈值，交 PM 裁定"%[rg.frame_line_adjacent_px,JSON.stringify(rg.worst_frame_line)]}
	add_row(fl);print("E1FAINT %s %.2f %s · %s"%[m,fl.ratio,fl.id,fl.note])
	# Observation, not a frame-contrast row: the ring's 3.5 px expand reaches into a neighbouring
	# building cell's lower padding (status pill); ring vs the pixels of that content it touches.
	var ob:={"id":"obs:focus ring/neighbour building content (C2 ring vs %s)"%",".join(rg.neighbour_buildings),"cat":"obs","ratio":rg.min_ring_vs_neighbour_content,"shot":shf,
		"note":"%d 相邻像素；最不利 %s；环覆盖的相邻设备内容像素 %s，其中文字/图标墨色像素 %d"%[rg.neighbour_content_adjacent_px,JSON.stringify(rg.worst_neighbour_content),JSON.stringify(rg.covered_building_content_colours),rg.covered_ink_px]}
	add_row(ob);print("E1OBS %s %.2f %s · %s"%[m,ob.ratio,ob.id,ob.note])
	add_row({"id":"info:focus ring covered pixels by class (C2)","cat":"info","ratio":0.0,"shot":shf,"note":JSON.stringify(rg.covered_by_class)})
# Field A move mode on cooler B2: the moved (selected) cell among valid destination cells.
func l2_move(m:String,img:Image)->void:
	var sh:="e1_06_%s_move_hint"%m;var occ:=occluders()
	var s:Dictionary=View.find(ui.game(),ui.field,ui.selected);var sel=ui.map.cell(int(s.x),int(s.y))
	var vc:=valid_cells([]);var items:=vc.map(func(c):return [c,["left","right","top","bottom"]])
	var g:=frame_group("A_valid_border_move_mode",img,sh,items,1,occ,true,true)
	l2_row("L2:valid border/gap ground (move mode, rendered worst)",g.min_vs_outside,sh,"%d 条剖面 · %d 格"%[g.profiles,g.cells.size()])
	l2_row("L2:valid border/valid fill (move mode, rendered worst)",g.min_vs_inside,sh,"")
	var sg:=frame_group("A_selected_in_move_mode",img,sh,[[sel,["left","right"]]],2,occ,true,true)
	l2_row("L2:selected border/gap ground (moved B2, rendered)",sg.min_vs_outside,sh,"被移动设备所在格（选中）紧邻有效格")
	l2_row("L2:selected border/sel_bg (moved B2, rendered)",sg.min_vs_inside,sh,"")
	# Selected cell vs a valid cell: fill medians (info only; the selection also has a 2px frame + icon).
	var r:=global_rect(sel);var sel_med:=median(img,Rect2(r.position+Vector2(4,20),Vector2(12,24)))
	var vr:=global_rect(vc[0]);var val_med:=median(img,Rect2(vr.position+Vector2(4,20),Vector2(12,24)))
	add_row({"id":"info:rendered sel_bg vs valid fill (move mode)","cat":"info","ratio":snappedf(crk(sel_med,val_med),0.01),"shot":sh,"note":"%s vs %s"%[hx(sel_med),hx(val_med)]})
	cur.l2.A_move_state={"moving":View.coord(sel.gx,sel.gy),"valid_cells":coords(vc)}

# r2b (A6): record the result card if it is up and close it with a click on 知道了.
var cards:={}
func card_close(tag:String)->void:
	var r:Dictionary=ui.session.report
	var d:={"open":ui.result_open,"wanted":View.offline_result_wanted(r),"queued":ui.results.size(),"report":r.duplicate(true)}
	if ui.result_open:
		var lines:={}
		for k in ui.result_lines:
			if ui.result_lines[k].is_visible_in_tree():lines[k]=ui.result_lines[k].text
		d.lines=lines
		var rev:=int(ui.session.store.revision);var sha:=FileAccess.get_sha256(vdir.path_join("save.json"))
		click(ui.result_ok);await frames()
		d.closed=not ui.result_open and not ui.busy.visible
		d.unchanged=rev==int(ui.session.store.revision) and sha==FileAccess.get_sha256(vdir.path_join("save.json"))
		check("%s_card_closed_no_save_change"%tag,d.closed and d.unchanged,{"closed":d.closed,"unchanged":d.unchanged,"lines":lines})
	check("%s_card_follows_rule"%tag,d.open==d.wanted and d.queued<=1,{"open":d.open,"wanted":d.wanted,"queued":d.queued,"report":d.report})
	cards[tag]=d;print("E1CARD ",tag," ",JSON.stringify(d))

func run_mode(m:String,free_cell:Array)->void:
	live_seen={}
	cur={"mode":m,"pairs":[],"shots":[],"samples":{},"l2":{}}
	ui.set_theme_pref(m);await frames(3)
	check("%s_theme_applied"%m,ui.th.mode==m,ui.th.mode)
	# region page
	click(ui.back_btn);await frames(3)
	var img:Image=await grab("e1_06_%s_region"%m)
	harvest(img,"e1_06_%s_region"%m)
	# field: D3 selected (heat-broken), focus ring on F2, pointer parked on the header
	ui.enter_field(0);await frames()
	click(ui.map.cell(3,2));await frames()
	move_to(ui.header);await frames()
	ui.map.cell(5,1).grab_focus();await frames(3)
	img=await grab("e1_06_%s_field"%m)
	sample_ground(img)
	harvest(img,"e1_06_%s_field"%m)
	var sf:="e1_06_%s_field"%m
	cur.samples.field={"bg":hx(img_px(img,Vector2(12,360))),"theme_bg":hx(ui.th.c("bg")),
		"header_panel":hx(img_px(img,global_rect(ui.header).position+Vector2(8,global_rect(ui.header).size.y/2))),"theme_panel":hx(ui.th.c("panel")),
		"D3_heat_frame_left":cell_px(3,2,Vector2(5,36),img),"D3_sel_border_left":cell_px(3,2,Vector2(1.5,36),img),"theme_danger":hx(ui.th.c("danger")),"theme_accent":hx(ui.th.c("accent")),
		"F2_focus_ring_left":[cell_px(5,1,Vector2(-2,36),img),cell_px(5,1,Vector2(-1,36),img),cell_px(5,1,Vector2(0,36),img),cell_px(5,1,Vector2(1,36),img)],
		"A3_repair_bar_fill":cell_px(0,2,Vector2(26,51),img),"A3_repair_bar_track":cell_px(0,2,Vector2(70,51),img),"theme_line":hx(ui.th.c("line"))}
	var dbg:Color=img_px(img,Vector2(12,360))
	check("%s_render_bg_matches_theme"%m,maxf(maxf(absf(dbg.r-ui.th.c("bg").r),absf(dbg.g-ui.th.c("bg").g)),absf(dbg.b-ui.th.c("bg").b))*255<=2.5,[hx(dbg),hx(ui.th.c("bg"))])
	# button focus ring (keyboard focus on the repair button)
	ui.detail.repair.grab_focus();await frames(2)
	img=await grab("e1_06_%s_focus_button"%m)
	var rr:=global_rect(ui.detail.repair)
	cur.samples.focus_button={"left_ring":[hx(img_px(img,rr.position+Vector2(-3,rr.size.y/2))),hx(img_px(img,rr.position+Vector2(-2,rr.size.y/2)))],"theme_focus":hx(ui.theme.get_stylebox("focus","Button").border_color)}
	harvest(img,"e1_06_%s_focus_button"%m)
	# ops page
	ui.set_side_page("ops");await frames(2)
	img=await grab("e1_06_%s_ops"%m);harvest(img,"e1_06_%s_ops"%m)
	ui.set_side_page("device");await frames()
	# v2 L2: ground reference = the same field view with no build mode, no hover, no map focus
	move_to(ui.header);unfocus_cells();await frames(3)
	var img_ref:Image=await grab("e1_06_%s_ground_ref"%m)
	# build hint: valid frames + snap target, then an occupied target
	click(ui.build_btns["g1"]);await frames();move_to(ui.map.cell(4,1));await frames(3)
	img=await grab("e1_06_%s_build_hint"%m);harvest(img,"e1_06_%s_build_hint"%m)
	cur.samples.build_hint={"C2_valid_border":cell_px(2,1,Vector2(1,36),img),"C2_valid_fill":cell_px(2,1,Vector2(14,14),img),"E2_target_border":cell_px(4,1,Vector2(1.5,36),img)}
	l2_build_hint(m,img,img_ref)
	move_to(ui.map.cell(1,0));await frames(3)
	img=await grab("e1_06_%s_build_bad"%m);harvest(img,"e1_06_%s_build_bad"%m)
	# v2 F5 combos: pointer off the map, build mode kept; no map focus, then keyboard focus on valid C2
	move_to(ui.header);unfocus_cells();await frames(3)
	var occ_n:=occluders()
	var img_n:Image=await grab("e1_06_%s_build_nofocus"%m)
	ui.map.cell(2,1).grab_focus();await frames(3)
	check("%s_build_focus_target_C2"%m,ui.build_kind=="g1" and ui.map.target()==ui.map.cell(2,1) and ui.map.hover_cell==null,[ui.build_kind,str(ui.map.target().name) if ui.map.target()!=null else ""])
	var occ_f:=occluders()
	var img_f:Image=await grab("e1_06_%s_build_focus"%m);harvest(img_f,"e1_06_%s_build_focus"%m)
	l2_focus(m,img_n,img_f,occ_n,occ_f)
	key(KEY_ESCAPE);await frames()
	check("%s_build_mode_left"%m,ui.build_kind=="",ui.build_kind)
	# v2 F5 combos: move mode on cooler B2 (selected, moved cell next to valid destinations)
	click(ui.map.cell(1,1));await frames();click(ui.detail.move);await frames()
	move_to(ui.header);unfocus_cells();await frames(3)
	check("%s_move_mode_B2"%m,ui.move_id>=0 and ui.move_id==bid(1,1) and ui.selected==bid(1,1),[ui.move_id,bid(1,1),ui.selected])
	img=await grab("e1_06_%s_move_hint"%m);harvest(img,"e1_06_%s_move_hint"%m)
	l2_move(m,img)
	key(KEY_ESCAPE);await frames()
	check("%s_move_mode_left"%m,ui.move_id<0,ui.move_id)
	# heat repair dialog
	click(ui.map.cell(3,2));await frames();click(ui.detail.repair);await frames(3)
	check("%s_dialog_open"%m,ui.confirmation.visible,ui.confirmation.title)
	img=await grab("e1_06_%s_dialog"%m);harvest(img,"e1_06_%s_dialog"%m)
	click(ui.confirmation.get_cancel_button());await frames()
	# motion on/off
	cur.motion=await motion_probe(m)
	# halted (approved test seam session.configure_failure -> store.failure_stage), then retry
	ui.session.configure_failure("write")
	ui.send({"action":"build","kind":"cooler","x":free_cell[0],"y":free_cell[1]});await frames(3)
	check("%s_halted"%m,ui.session.halted,ui.session.message)
	img=await grab("e1_06_%s_halted"%m);harvest(img,"e1_06_%s_halted"%m)
	ui.session.configure_failure("")
	click(ui.save_btn);await frames()
	var n:=0
	while not ui.session.settlement.is_empty() and n<2000:ui.session.pump_settlement();n+=1
	freeze();ui.sig="";ui.refresh();await frames()
	check("%s_retry_ok"%m,not ui.session.halted,ui.session.message)
	# r2b (A6): close a card the retry itself opened, then one clock-moved-back card for this theme.
	await card_close("%s_after_retry"%m)
	var tk:=int(ui.game().core.ticks);var sh0:=JSON.stringify(ui.session.state.game).sha256_text()
	ui.session.resume(ui.session.boundary_ms-60000,Time.get_ticks_msec(),true)
	n=0
	while not ui.session.settlement.is_empty() and n<2000:ui.session.pump_settlement();n+=1
	freeze();ui.sig="";ui.refresh();await frames(3)
	var rpt:Dictionary=ui.session.report
	check("%s_card_clock_back_open"%m,ui.result_open and bool(rpt.get("clock_backwards",false)) and int(rpt.get("processed_seconds",-1))==0 and ui.result_lines.notes.visible
		and int(ui.game().core.ticks)==tk and JSON.stringify(ui.session.state.game).sha256_text()==sh0 and not ui.session.halted,{"open":ui.result_open,"report":rpt,"halted":ui.session.halted})
	img=await grab("e1_06_%s_result_card"%m);harvest(img,"e1_06_%s_result_card"%m)
	await card_close("%s_clock_back"%m)
	# theme tables + icons
	theme_tables(sf,sf)
	cur.icons=await icon_sheet("e1_06_%s_icons"%m)
	rec.modes[m]=cur

# v2 L2, field B (6 rows; the blocked 2x2 centre carries the soil block + centre rock): research +
# activate once (real commands, recorded), then per theme a ground reference and a g1 build-mode
# render with the pointer off the map. All 32 buildable B cells are empty, so all are valid targets.
func l2_field_b()->void:
	ui.enter_field(0);await frames()
	var cmds:=[{"action":"research","kind":"field_b"},{"action":"activate","field":1}]
	for c in cmds:ui.send(c.duplicate())
	await frames()
	var g:Dictionary=ui.game()
	fixture["fieldB"]={"commands":cmds,"eligible_b":g.eligible_b,"active_b":g.active_b,"revision":int(ui.session.store.revision),"event_id":int(ui.session.state.event_id),"halted":ui.session.halted}
	print("E1FIXTURE ",JSON.stringify(fixture.fieldB))
	check("fieldB_active",bool(g.active_b) and not ui.session.halted,fixture.fieldB)
	for m in ["day","night"]:
		cur=rec.modes[m]
		ui.set_theme_pref(m);await frames(3)
		ui.enter_field(1);await frames()
		move_to(ui.header);unfocus_cells();await frames(3)
		var shr:="e1_06_%s_fieldB_ground_ref"%m
		var ref:Image=await grab(shr)
		var gr:=area_worst("B_ground_texture",ref,shr,empty_cells(),2,occluders(),"场地B非建造模式下全部空格内部像素（地面+草地纹理）")
		l2_row("L2:accent vs every ground-texture pixel (B, no build mode)",gr.min_ratio,shr,"%d px · %d 种颜色"%[gr.pixels,gr.distinct_colours])
		click(ui.build_btns["g1"]);await frames();move_to(ui.header);await frames(3)
		var sh:="e1_06_%s_fieldB_build"%m
		var img:Image=await grab(sh)
		var occ:=occluders();var vc:=valid_cells([])
		var fg:=frame_group("B_valid_border",img,sh,vc.map(func(c):return [c,["left","right","top","bottom"]]),1,occ,true,true)
		l2_row("L2:valid border/gap ground (B, all valid cells, rendered worst)",fg.min_vs_outside,sh,"%d 条剖面 · %d 格"%[fg.profiles,fg.cells.size()])
		l2_row("L2:valid border/valid fill (B, all valid cells, rendered worst)",fg.min_vs_inside,sh,"")
		var a:=area_worst("B_valid_fill_area",img,sh,vc,2,occ,"场地B有效格内全部像素（填充+草地纹理）")
		l2_row("L2:accent vs every valid-fill pixel (B)",a.min_ratio,sh,"%d px · %d 种颜色"%[a.pixels,a.distinct_colours])
		var vr:=vis_region()
		cur.l2.B_state={"field":ui.field,"build_kind":ui.build_kind,"valid_cells":coords(vc),"empty_cells":coords(empty_cells()),"decor":decor_check("B"),
			"visible_region":[vr.position.x,vr.position.y,vr.size.x,vr.size.y],"map_rect":[global_rect(ui.map).position.x,global_rect(ui.map).position.y,global_rect(ui.map).size.x,global_rect(ui.map).size.y]}
		key(KEY_ESCAPE);await frames()
	ui.enter_field(0);await frames()

func run()->void:
	await boot(1280,720,"day")
	ui.enter_field(0);await frames()
	inject({"game.core.coins":50000000,"game.core.research":5000000},func(g):g.core.coins=50000000;g.core.research=5000000)
	for c in [{"action":"research","kind":"auto"},{"action":"research","kind":"g2"},{"action":"research","kind":"battery"},{"action":"expand"},
			{"action":"build","kind":"seller","x":0,"y":0},{"action":"build","kind":"g1","x":1,"y":0},{"action":"build","kind":"g2","x":2,"y":0},
			{"action":"build","kind":"cooler","x":1,"y":1},{"action":"build","kind":"battery","x":3,"y":0},{"action":"build","kind":"lab","x":4,"y":0},
			{"action":"build","kind":"g1","x":0,"y":2},{"action":"build","kind":"g1","x":3,"y":2},{"action":"build","kind":"g1","x":5,"y":3}]:
		ui.send(c)
	await frames()
	inject({"g1@A3":"normal_expired dur 0","g1@F4":"normal_expired dur 0","g1@D3":"heat_broken dur 0 heat 70000","g2@C1":"heat 70000"},func(g):
		for xy in [[0,2],[5,3]]:
			var e=View.building_at(g,0,xy[0],xy[1]);e.durability=0;e.damage="normal_expired";g.expired[str(int(e.id))]=int(g.core.ticks)
		var h=View.building_at(g,0,3,2);h.durability=0;h.damage="heat_broken";h.heat=70000
		var o=View.building_at(g,0,2,0);o.heat=70000)
	ui.send({"action":"repair","id":bid(0,2)})
	ui.send({"action":"device_pause","id":bid(1,0)})
	tick(2)
	ui.send({"action":"auto"});await frames()
	var st:=snap("S0_states")
	var labels:={}
	for c in st.cells:labels["%s%d"%[View.COLS[c.x],c.y+1]]=[c.label,c.tl]
	rec.states=labels
	check("states_present",labels.get("A3",["",""])[1]=="repairing" and labels.get("D3",["",""])[1]=="heat_broken" and labels.get("F4",["",""])[1]=="expired" and labels.get("C1",["",""])[0]=="超温" and labels.get("B1",["",""])[1]=="paused",labels)
	await run_mode("day",[5,1])
	await run_mode("night",[5,2])
	await l2_field_b()
	# Summary checks
	# Known potential L1 from the f4e899a round (P5-E1.md L1): a Theme-only pair with no product
	# instance. It stays in text_fail and is listed; the text check passes only if it is the sole
	# failure AND no live (rendered) text pair fails.
	var known_l1:=["theme:MutedLabel/InfoCard"]
	for m in ["day","night"]:
		var bad_text:=[];var bad_key:=[];var dis:=[];var faint:=[];var obs:=[]
		for r in rec.modes[m].pairs:
			if r.cat in ["text","large"] and not r.pass:bad_text.append([r.id,r.ratio,r.get("fg",""),r.get("bg",""),r.get("examples",[]).slice(0,2)])
			if r.cat=="key" and not r.pass:bad_key.append([r.id,r.ratio])
			if r.cat=="disabled":dis.append([r.id,r.ratio])
			if r.cat in ["faint","aux_hover","aux_motion"]:faint.append([r.id,r.ratio])
			if r.cat=="obs":obs.append([r.id,r.ratio,r.note])
		rec.modes[m].summary={"text_fail":bad_text,"key_fail":bad_key,"disabled":dis,"faint_aux":faint,"observations":obs,"known_l1":known_l1,"pairs":rec.modes[m].pairs.size()}
		print("E1SUM %s %s"%[m,JSON.stringify(rec.modes[m].summary)])
		var new_text:=bad_text.filter(func(b):return not (b[0] in known_l1))
		var live_text:=bad_text.filter(func(b):return String(b[0]).begins_with("live:"))
		check("%s_text_contrast_except_known_L1"%m,new_text.is_empty() and live_text.is_empty(),{"fail":bad_text,"known_l1":known_l1,"new":new_text,"live":live_text})
		check("%s_key_state_contrast"%m,bad_key.is_empty(),bad_key)
		var mo:Dictionary=rec.modes[m].motion
		var conf:=true
		for k in mo.cells:
			var c:Dictionary=mo.cells[k]
			if c.A.diff_outside_band>0 or c.B.diff_outside_band>0 or not c.pill_identical or c.label=="":conf=false
		check("%s_motion_on_off_keeps_state"%m,mo.motion_on_anim_advances and mo.motion_off_anim_frozen and conf and mo.pulsing.size()>=2,mo)
		var weak:=[]
		for it in rec.modes[m].icons.items:
			if it.strong_px<20:weak.append(it)
		check("%s_icons_have_strong_pixels"%m,weak.is_empty(),weak)
		# ---- v2: F5 + L2 ----
		var l2:Dictionary=rec.modes[m].l2
		var thm:={}
		for r in rec.modes[m].pairs:
			if r.id in ["key:valid build border/ground","key:valid build border/fill","key:target ok frame/valid fill","key:target ok frame/ground","key:selected border/sel_bg",
					"key:selected border/ground","key:map focus ring/ground","key:map focus ring/valid fill","key:map focus ring/sel_bg"]:thm[r.id]=r.ratio
		check("%s_F5_theme_pairs_ge3"%m,thm.size()==9 and thm.values().all(func(v):return float(v)>=3.0),thm)
		var l2rows:Array=rec.modes[m].pairs.filter(func(r):return String(r.id).begins_with("L2:"))
		var l2bad:Array=l2rows.filter(func(r):return not r.pass).map(func(r):return [r.id,r.ratio])
		check("%s_F5_L2_rendered_worst_ge3"%m,l2rows.size()==18 and l2bad.is_empty(),{"rows":l2rows.size(),"fail":l2bad,"min":l2rows.map(func(r):return r.ratio).min()})
		var dev_bad:=[];var nprof:=0
		for k in l2:
			if l2[k].has("stroke_max_dev_255"):
				nprof+=int(l2[k].profiles)
				if float(l2[k].stroke_max_dev_255)>2.0 or int(l2[k].profiles)==0:dev_bad.append([k,l2[k].stroke_max_dev_255,l2[k].profiles])
		check("%s_F5_stroke_opaque_uniform"%m,dev_bad.is_empty() and nprof>0,{"profiles":nprof,"bad":dev_bad})
		var ring:Dictionary=l2.A_focus_ring_C2
		check("%s_F5_focus_ring_found"%m,int(ring.core_px)>=40 and int(ring.adjacent_px)>0,{"core":ring.core_px,"adjacent":ring.adjacent_px,"d":ring.core_d_range,"inner_specks":ring.inner_specks})
		check("%s_focus_ring_hides_no_neighbour_ink"%m,int(ring.covered_ink_px)==0,{"covered_by_class":ring.covered_by_class,"content_colours":ring.covered_building_content_colours,"ink":ring.covered_ink_px})
		# The focus combination row must rest on real profiles, with every skipped one accounted for.
		var tf:Dictionary=l2.A_target_ok_focus;var ns:=0
		for k in tf.skipped:ns+=int(tf.skipped[k])
		check("%s_F5_focus_ok_frame_sampled"%m,int(tf.profiles)>=200 and int(tf.profiles)+ns==272,{"profiles":tf.profiles,"skipped":tf.skipped,"examples":tf.ref_skipped_examples})
		var bs:Dictionary=l2.B_state
		var skipped_vis:=int(l2.B_valid_border.skipped.get("outside the visible map",0))
		check("%s_F5_fieldB_all_cells_sampled"%m,bs.valid_cells.size()==32 and bs.empty_cells.size()==32 and l2.B_valid_border.cells.size()==32 and skipped_vis==0,
			{"valid":bs.valid_cells.size(),"empty":bs.empty_cells.size(),"sampled":l2.B_valid_border.cells.size(),"skipped":l2.B_valid_border.skipped})
		var dec:=[l2.A_build_hint_state.decor,bs.decor]
		check("%s_decor_outside_buildable"%m,dec.all(func(d):return d.inside_buildable.is_empty()),dec)
	finish("E1-06",{"record":rec,"result_cards":cards})   # r2b: + result_cards
