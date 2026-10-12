extends SceneTree
# E1-05 v2 (E1 fix recheck: F3). Lines 5-103 are the shared helper block of run-20261012T1056Z drivers,
# copied unchanged; the case body follows (from e1_05_v1.gd + v2 changes; T2: synthetic input, not the template binary, not a human).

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
var rec:={}
var ts:TextServer
var harvested:={}   # text -> {"where":[...],"font":Font,"size":int,"cat":String}
var en_re:=RegEx.create_from_string("[A-Za-z][A-Za-z_]{2,}")
var id_re:=RegEx.create_from_string("\\b(g1|g2|seller|cooler|battery|lab|heat_broken|normal_expired|field_b|auto_unlocked|null|true|false|NaN|inf)\\b")
func sha(p:String)->String:return FileAccess.get_sha256(p) if FileAccess.file_exists(p) else ""
func ok_info()->void:
	if ui.info_dialog.visible:click(ui.info_dialog.get_ok_button());await frames()
func add(text:String,where:String,font:Font,size:int,cat:String="product")->void:
	if text.strip_edges()=="":return
	if not harvested.has(text):harvested[text]={"where":[],"font":font,"size":size,"cat":cat}
	var h:Dictionary=harvested[text]
	if h.where.size()<5 and not h.where.has(where):h.where.append(where)
	if cat!="product":h.cat=cat
func walk(n:Node,where:String,cat:String="product")->void:
	var c:=cat
	if n==ui.picker:c="engine_filedialog"
	if n is Window:
		if not n.visible:return
		if n.title!="":add(n.title,where+"/"+str(n.name)+":title",n.get_theme_font("title_font"),n.get_theme_font_size("title_font_size"),c if n!=root else "os_window_title")
	elif n is Control:
		if not n.is_visible_in_tree():return
		var f:Font=n.get_theme_font("font");var sz:int=n.get_theme_font_size("font_size")
		var w:=where+"/"+str(n.name)
		if n is Label:add(n.text,w,f,sz,c)
		elif n is Button:add(n.text,w,f,sz,c)
		elif n is LineEdit:add(n.text,w+":text",f,sz,"os_path" if c!="product" else c);add(n.placeholder_text,w+":ph",f,sz,c)
		elif n is ItemList:
			for i in n.item_count:add(n.get_item_text(i),w+":item",f,sz,"os_file")
		elif n is Tree:
			var it:TreeItem=n.get_root()
			while it!=null:
				add(it.get_text(0),w+":tree",f,sz,"os_file");it=it.get_next_in_tree()
		if n is OptionButton:
			for i in n.item_count:add(n.get_item_text(i),w+":opt",f,sz,c)
		if n.tooltip_text!="":add(n.tooltip_text,w+":tooltip",f,sz,c)
	for ch in n.get_children(true):walk(ch,where,c)
func harvest(tag:String)->void:
	walk(root,tag)
	# Text drawn straight onto the map canvas (not held by any Control).
	if ui.page_name=="field":
		var lf:Font=ui.map.get_theme_font("font","Label")
		for x in range(6):add(View.COLS[x],tag+"/map:col",lf,12)
		for b in ui.game().core.fields[ui.field].buildings:
			var s:=View.status(ui.game(),ui.field,b)
			if s.label!="":add(s.label,tag+"/map:cell_label",lf,12)
		for t in ui.map.tags():
			for line in t.lines:add(line,tag+"/map:tag",lf,12)
		var bub:Dictionary=ui.map.bubble()
		if not bub.is_empty():add(bub.text,tag+"/map:bubble",lf,12)
	rec.states.append(tag)
func analyze(text:String,font:Font,size:int)->Dictionary:
	var hits:={};var missing:=[];var prim:Array=font.get_rids()
	for part in text.split("\n"):
		if part=="":continue
		var line:=TextLine.new();line.add_string(part,font,size)
		for g in ts.shaped_text_get_glyphs(line.get_rid()):
			var ch:=part.substr(int(g.start),int(g.end)-int(g.start))
			if ch=="":continue
			var fr:RID=g.font_rid
			var valid:bool=(int(g.flags)&TextServer.GRAPHEME_IS_VALID)!=0
			if not fr.is_valid() or not valid:
				if ch.strip_edges()!="" or not fr.is_valid():missing.append(ch)
				continue
			var nm:String="%s %s%s"%[ts.font_get_name(fr),ts.font_get_style_name(fr)," [primary]" if prim.has(fr) else " [fallback]"]
			var cls:="cjk" if ch.unicode_at(0)>=0x2E80 else ("ascii" if ch.unicode_at(0)<128 else "punct_other")
			var k:=nm+"|"+cls
			hits[k]=int(hits.get(k,0))+1
	return {"hits":hits,"missing":missing}

func run()->void:
	ts=TextServerManager.get_primary_interface()
	var spath:=""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--strings="):spath=a.trim_prefix("--strings=")
	rec.states=[]
	await boot(1280,720)
	var fb:Font=ThemeDB.fallback_font
	var tf:Font=ui.get_theme_font("font","Label")
	rec.font_config={"text_server":ts.get_name(),"fallback_font_class":fb.get_class(),"fallback_font_name":fb.get_font_name(),"fallback_font_style":fb.get_font_style_name(),
		"fallback_font_path":fb.resource_path,"label_font_same_as_fallback":tf==fb,"label_font_name":tf.get_font_name(),"label_font_rids":tf.get_rids().size(),
		"fallbacks":(fb.fallbacks.size() if "fallbacks" in fb else -1),"custom_font_setting":str(ProjectSettings.get_setting("gui/theme/custom_font","")),
		"custom_theme_setting":str(ProjectSettings.get_setting("gui/theme/custom","")),"allow_system_fallback":(fb.allow_system_fallback if "allow_system_fallback" in fb else null),
		"locale":TranslationServer.get_locale(),"window_title":root.title,"project_name":str(ProjectSettings.get_setting("application/config/name",""))}
	print("E1FONT ",JSON.stringify(rec.font_config))
	# ---- region / empty field ----
	harvest("region")
	await shot("e1_05_region")
	ui.enter_field(0);await frames()
	harvest("field_empty")
	# ---- six buildings + damage states (fixture coins/research, all commands via ui.send) ----
	inject({"game.core.coins":50000000,"game.core.research":5000000},func(g):g.core.coins=50000000;g.core.research=5000000)
	for c in [{"action":"research","kind":"auto"},{"action":"research","kind":"g2"},{"action":"research","kind":"battery"},{"action":"expand"},
			{"action":"build","kind":"seller","x":0,"y":0},{"action":"build","kind":"g1","x":1,"y":0},{"action":"build","kind":"g2","x":2,"y":0},
			{"action":"build","kind":"cooler","x":1,"y":1},{"action":"build","kind":"battery","x":3,"y":0},{"action":"build","kind":"lab","x":4,"y":0},
			{"action":"build","kind":"g1","x":0,"y":2},{"action":"build","kind":"g1","x":3,"y":2},{"action":"build","kind":"g1","x":5,"y":3}]:
		ui.send(c)
	await frames()
	var kinds:=[]
	for b in ui.game().core.fields[0].buildings:kinds.append(b.kind)
	rec.setup={"kinds":kinds,"event_id":int(ui.session.state.event_id)}
	check("six_kinds_built",["g1","g2","cooler","seller","battery","lab"].all(func(k):return kinds.has(k)),kinds)
	inject({"g1@A3":"normal_expired dur 0","g1@D3":"heat_broken dur 0 heat 70000","g2@C1":"heat 70000"},func(g):
		var e=View.building_at(g,0,0,2);e.durability=0;e.damage="normal_expired";g.expired[str(int(e.id))]=int(g.core.ticks)
		var h=View.building_at(g,0,3,2);h.durability=0;h.damage="heat_broken";h.heat=70000
		var o=View.building_at(g,0,2,0);o.heat=70000)
	tick(1);await frames()
	for xy in [[0,0],[1,0],[2,0],[1,1],[3,0],[4,0],[0,2],[3,2]]:
		click(ui.map.cell(xy[0],xy[1]));await frames()
		harvest("detail_%s%d"%[View.COLS[xy[0]],xy[1]+1])
	await shot("e1_05_detail_heat_broken")
	ui.set_side_page("ops");await frames()
	harvest("ops")
	await shot("e1_05_ops")
	ui.set_side_page("device");await frames()
	# build/move hint bubbles
	click(ui.build_btns["g1"]);await frames();move_to(ui.map.cell(1,0));await frames();harvest("build_hint_occupied")
	move_to(ui.map.cell(5,0));await frames();harvest("build_hint_ok");key(KEY_ESCAPE);await frames()
	# ---- repair dialogs / in-progress ----
	click(ui.map.cell(0,2));await frames();click(ui.detail.repair);await frames()
	harvest("dlg_repair_normal");click(ui.confirmation.get_ok_button());await frames()
	tick(1);click(ui.map.cell(0,2));await frames();harvest("repairing")
	click(ui.map.cell(3,2));await frames();click(ui.detail.repair);await frames()
	harvest("dlg_repair_heat");await shot("e1_05_dlg_repair_heat");click(ui.confirmation.get_cancel_button());await frames()
	# ---- restart dialog ----
	click(ui.footer.get_child(7));await frames();harvest("dlg_restart");click(ui.confirmation.get_cancel_button());await frames()
	# ---- export picker + info ----
	var outdir:=vdir.get_base_dir()
	ui.choose(true);await frames();harvest("picker_export");await shot("e1_05_picker_export")
	ui.picker.hide();ui.picker.file_selected.emit(outdir.path_join("e1_05_export.json"));await frames()
	harvest("info_export");await ok_info()
	# ---- import: picker, every invalid file kind, then valid confirm ----
	var good:=FileAccess.get_file_as_string(outdir.path_join("e1_05_export.json"))
	var outer:Dictionary=JSON.parse_string(good)
	var bad:={"not_json":"{oops","structure":JSON.stringify({"x":1}),"checksum":JSON.stringify({"payload":outer.payload,"checksum":"00"}),
		"payload_json":JSON.stringify({"payload":"{bad","checksum":"{bad".sha256_text()})}
	var pl:Dictionary=JSON.parse_string(String(outer.payload))
	var p2:=pl.duplicate(true);p2.format="other";bad["format"]=JSON.stringify({"payload":JSON.stringify(p2),"checksum":JSON.stringify(p2).sha256_text()})
	var p3:=pl.duplicate(true);p3.schema=999;bad["schema"]=JSON.stringify({"payload":JSON.stringify(p3),"checksum":JSON.stringify(p3).sha256_text()})
	var p4:=pl.duplicate(true);p4.state.game.core.coins=-1;bad["state"]=JSON.stringify({"payload":JSON.stringify(p4),"checksum":JSON.stringify(p4).sha256_text()})
	bad["too_big"]="x".repeat(70000)
	ui.choose(false);await frames();harvest("picker_import");ui.picker.hide();await frames()
	rec.import_errors={}
	for k in bad:
		var p:=outdir.path_join("e1_05_bad_%s.json"%k)
		var f:=FileAccess.open(p,FileAccess.WRITE);f.store_string(bad[k]);f.close()
		ui.choose(false);await frames();ui.picker.hide();ui.picker.file_selected.emit(p);await frames()
		rec.import_errors[k]={"title":ui.info_dialog.title,"text":ui.info_dialog.dialog_text,"visible":ui.info_dialog.visible}
		harvest("import_err_"+k)
		if k=="payload_json":await shot("e1_05_import_err_payload")
		await ok_info()
	ui.choose(false);await frames();ui.picker.hide();ui.picker.file_selected.emit(outdir.path_join("e1_05_export.json"));await frames()
	harvest("dlg_import_confirm");click(ui.confirmation.get_cancel_button());await frames()
	# ---- save failure, all three injectable stages (approved test seam session.configure_failure) ----
	# v2 (F3): each stage halts saving; the flash, notice, alert, save-status tooltip and disabled
	# build-button tooltip are harvested while halted, then a retry clears it before the next stage.
	rec.halted={}
	var fail_cells:={"write":[5,1],"verify":[4,1],"replace":[2,1]}
	for stage in ["write","verify","replace"]:
		ui.session.configure_failure(stage)
		ui.send({"action":"build","kind":"cooler","x":fail_cells[stage][0],"y":fail_cells[stage][1]});await frames()
		ui.sig="";ui.refresh();await frames()
		rec.halted[stage]={"halted":ui.session.halted,"flash":ui.mode_label.text,"notice":ui.notice.text,"save_label":ui.save_label.text,
			"save_tooltip":ui.save_label.tooltip_text,"alert_title":ui.alert_title.text,"alert_text":ui.alert_text.text,
			"build_tooltip":ui.build_btns["g1"].tooltip_text,"message":ui.session.message}
		check("halted_%s"%stage,ui.session.halted,rec.halted[stage])
		harvest("halted_"+stage);await shot("e1_05_halted_"+stage)
		ui.session.configure_failure("")
		click(ui.save_btn);await frames()
		var n:=0
		while not ui.session.settlement.is_empty() and n<2000:ui.session.pump_settlement();n+=1
		freeze();ui.sig="";ui.refresh();await frames()
		check("retry_ok_%s"%stage,not ui.session.halted,{"halted":ui.session.halted,"message":ui.session.message})
		harvest("after_retry_"+stage)
	# ---- numbers / punctuation probe (rendered with the Label font at body and aux sizes) ----
	var nums:=[View.money(0),View.money(5),View.money(-5),View.money(999),View.money(1000),View.money(123456789),View.money(-123456789),View.money(1000000000000),
		"+1,234.50","-0.50","第 12 轮","离线上限 8h→12h 60 RP","剩余 4 / 5 秒","温度 154.0 · 超温线 60","耐久 0 / 300","50%","×","…","△ ","‹ ","「」（）：；，。？！、—"]
	for s in nums:add(s,"probe:numbers",tf,14);add(s,"probe:numbers_aux",tf,12)
	# ---- analysis ----
	var static_list:Array=JSON.parse_string(FileAccess.get_file_as_string(spath)) if spath!="" else []
	var res:=[];var font_hits:={};var missing_all:=[];var english:=[];var internal:=[]
	for text in harvested:
		var h:Dictionary=harvested[text]
		var a:=analyze(text,h.font,h.size)
		for k in a.hits:font_hits[k]=int(font_hits.get(k,0))+int(a.hits[k])
		if not a.missing.is_empty():missing_all.append({"text":text,"missing":a.missing,"where":h.where,"cat":h.cat})
		var words:=[]
		for m in en_re.search_all(text):words.append(m.get_string())
		if not words.is_empty():english.append({"text":text,"words":words,"cat":h.cat,"where":h.where})
		var ids:=[]
		for m in id_re.search_all(text):ids.append(m.get_string())
		if not ids.is_empty() and h.cat=="product":internal.append({"text":text,"ids":ids,"where":h.where})
		res.append({"text":text,"cat":h.cat,"where":h.where,"size":h.size,"hits":a.hits,"missing":a.missing})
	var static_res:=[];var static_missing:=[]
	for s in static_list:
		var a:=analyze(String(s.text),tf,14)
		for k in a.hits:font_hits["static:"+k]=int(font_hits.get("static:"+k,0))+int(a.hits[k])
		if not a.missing.is_empty():static_missing.append({"text":s.text,"src":s.src,"missing":a.missing})
		static_res.append({"text":s.text,"src":s.src,"english":s.english,"hits":a.hits,"missing":a.missing})
	rec.analysis={"runtime_strings":res.size(),"static_strings":static_res.size(),"font_hits":font_hits,"missing_runtime":missing_all,"missing_static":static_missing,
		"english_runtime":english,"internal_id_runtime":internal}
	rec.runtime=res;rec.static=static_res
	check("static_list_loaded",static_res.size()>=250,static_res.size())
	check("no_missing_glyph_runtime",missing_all.is_empty(),missing_all)
	check("no_missing_glyph_static",static_missing.is_empty(),static_missing)
	check("no_internal_id_in_product_text",internal.is_empty(),internal)
	var prod_en:=[]
	for e in english:
		if e.cat=="product":prod_en.append(e)
	rec.analysis.english_product=prod_en
	# v2 (F3): product text may keep only the key name Esc and the units JSON / KB in Latin letters.
	# Excluded by line: "技术详情：" lines (the original store / OS text, allowed by the A spec) and
	# lines that are absolute file paths (the export target, not translated).
	var allowed:=["Esc","JSON","KB"];var prod_bad:=[];var excluded:=[]
	for e in prod_en:
		for line in String(e.text).split("\n"):
			var off:=[]
			for m in en_re.search_all(line):
				if not allowed.has(m.get_string()):off.append(m.get_string())
			if off.is_empty():continue
			if line.begins_with("技术详情：") or line.begins_with("/"):excluded.append({"line":line,"words":off,"where":e.where})
			else:prod_bad.append({"line":line,"words":off,"where":e.where})
	rec.analysis.english_product_excluded=excluded
	check("F3_no_english_in_product_text",prod_bad.is_empty(),prod_bad)
	check("F3_technical_detail_seen_for_each_stage",["Injected write failure.","Save readback failed.","Injected replacement failure."].all(func(t):return excluded.any(func(x):return String(x.line)=="技术详情："+t)),excluded)
	# v2 (F3): every English store message in the source (p3_store.gd / p3_session.gd, unchanged)
	# has a Chinese mapping in the P5 UI, both as a halted reason and on its own.
	var unmapped:=[];var mapped:=[]
	for s in static_list:
		var t:=String(s.text)
		if not String(s.src).begins_with("src/p3_s"):continue
		if not (bool(s.english) and t.find(" ")>=0) and t.find("payload")<0:continue
		for m in ["尚未保存："+t,t]:
			var zh:String=ui.zh_message(m)
			var latin:=[]
			for w in en_re.search_all(zh):latin.append(w.get_string())
			mapped.append({"src":s.src,"in":m,"out":zh,"detail":ui.store_detail(m)})
			if zh==m or not latin.is_empty() or ui.store_detail(m)!="技术详情："+t:unmapped.append({"src":s.src,"in":m,"out":zh,"latin":latin})
	rec.analysis.store_message_mapping=mapped
	check("F3_store_messages_all_mapped",mapped.size()>=24 and unmapped.is_empty(),{"mapped":mapped.size(),"unmapped":unmapped})
	print("E1FONTHITS ",JSON.stringify(font_hits))
	print("E1ENGLISH ",JSON.stringify(prod_en))
	print("E1ENGLISH_BAD ",JSON.stringify(prod_bad))
	finish("E1-05",{"record":rec})
