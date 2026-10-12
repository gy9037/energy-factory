extends SceneTree
# E1-06 V5 contrast driver (T2). Body sha in drivers/SHA256SUMS.txt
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

func run_mode(m:String,free_cell:Array)->void:
	live_seen={}
	cur={"mode":m,"pairs":[],"shots":[],"samples":{}}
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
	# build hint: valid frames + snap target, then an occupied target
	click(ui.build_btns["g1"]);await frames();move_to(ui.map.cell(4,1));await frames(3)
	img=await grab("e1_06_%s_build_hint"%m);harvest(img,"e1_06_%s_build_hint"%m)
	cur.samples.build_hint={"C2_valid_border":cell_px(2,1,Vector2(1,36),img),"C2_valid_fill":cell_px(2,1,Vector2(14,14),img),"E2_target_border":cell_px(4,1,Vector2(1.5,36),img)}
	move_to(ui.map.cell(1,0));await frames(3)
	img=await grab("e1_06_%s_build_bad"%m);harvest(img,"e1_06_%s_build_bad"%m)
	key(KEY_ESCAPE);await frames()
	# heat repair dialog
	click(ui.map.cell(3,2));await frames();click(ui.detail.repair);await frames(3)
	check("%s_dialog_open"%m,ui.confirmation.visible,ui.confirmation.title)
	img=await grab("e1_06_%s_dialog"%m);harvest(img,"e1_06_%s_dialog"%m)
	click(ui.confirmation.get_cancel_button());await frames()
	# motion on/off
	cur.motion=await motion_probe(m)
	# halted (approved store.failure_stage seam), then retry
	ui.session.store.failure_stage="write"
	ui.send({"action":"build","kind":"cooler","x":free_cell[0],"y":free_cell[1]});await frames(3)
	check("%s_halted"%m,ui.session.halted,ui.session.message)
	img=await grab("e1_06_%s_halted"%m);harvest(img,"e1_06_%s_halted"%m)
	ui.session.store.failure_stage=""
	click(ui.save_btn);await frames()
	var n:=0
	while not ui.session.settlement.is_empty() and n<2000:ui.session.pump_settlement();n+=1
	freeze();ui.sig="";ui.refresh();await frames()
	check("%s_retry_ok"%m,not ui.session.halted,ui.session.message)
	# theme tables + icons
	theme_tables(sf,sf)
	cur.icons=await icon_sheet("e1_06_%s_icons"%m)
	rec.modes[m]=cur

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
	# Summary checks
	for m in ["day","night"]:
		var bad_text:=[];var bad_key:=[];var dis:=[];var faint:=[]
		for r in rec.modes[m].pairs:
			if r.cat in ["text","large"] and not r.pass:bad_text.append([r.id,r.ratio,r.get("fg",""),r.get("bg",""),r.get("examples",[]).slice(0,2)])
			if r.cat=="key" and not r.pass:bad_key.append([r.id,r.ratio])
			if r.cat=="disabled":dis.append([r.id,r.ratio])
			if r.cat in ["faint","aux_hover","aux_motion"]:faint.append([r.id,r.ratio])
		rec.modes[m].summary={"text_fail":bad_text,"key_fail":bad_key,"disabled":dis,"faint_aux":faint,"pairs":rec.modes[m].pairs.size()}
		print("E1SUM %s %s"%[m,JSON.stringify(rec.modes[m].summary)])
		check("%s_text_contrast"%m,bad_text.is_empty(),bad_text)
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
	finish("E1-06",{"record":rec})
