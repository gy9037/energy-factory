extends SceneTree
# P5 layout evidence (windowed; needs a real renderer). Builds a demo layout through real
# commands, then applies clearly-marked synthetic status fixtures so every status layer is
# visible. Writes PNGs plus layout.json (cell rects, section rects, overlap checks) into
# the --verification-dir. Never touches any other save.
const View=preload("res://src/p5_view.gd")
const Base=preload("res://src/p1_model.gd")
const FieldMap=preload("res://src/p5_field_map.gd")
var ui
var out:={"shots":{},"failures":[],"side_fit":{},"d1":{"bubbles":{}}}

func _init()->void:call_deferred("run")
func g()->Dictionary:return ui.session.state.game

func cmd(c:Dictionary)->void:
	ui.send(c)
	if ui.flash_text!="":out.failures.append("%s -> %s"%[JSON.stringify(c),ui.flash_text]);ui.flash_text=""

func rect_of(c:Control)->Array:
	var r:=c.get_global_rect();return [r.position.x,r.position.y,r.size.x,r.size.y]

func shot(name:String,window:Vector2i,scale:float)->void:
	root.size=window;root.content_scale_factor=scale
	for i in range(4):await process_frame
	ui.sig="";ui.refresh();ui.map.sync()
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	var file:String=ui.session.store.path_for(name+".png")
	var saved:=img.save_png(file)
	var cells:=[]
	for c in ui.map.cells:
		if c.visible and ui.map.is_visible_in_tree():cells.append([c.gx,c.gy]+rect_of(c))
	var sections:={}
	for n in ["header","map","side_scroll","build_bar","footer"]:
		var c:Control=ui.get(n)
		if c.is_visible_in_tree():sections[n]=rect_of(c)
	var overlaps:=[]
	var keys:=sections.keys()
	for i in range(keys.size()):
		for j in range(i+1,keys.size()):
			var a:Array=sections[keys[i]];var b:Array=sections[keys[j]]
			if Rect2(a[0],a[1],a[2],a[3]).grow(-0.5).intersects(Rect2(b[0],b[1],b[2],b[3]).grow(-0.5)):overlaps.append([keys[i],keys[j]])
	var sizes_ok:=true
	for c in cells:sizes_ok=sizes_ok and absf(c[4]-View.CELL.x)<0.01 and absf(c[5]-View.CELL.y)<0.01
	out.shots[name]={"png":file.get_file(),"saved":saved==OK,"image":[img.get_width(),img.get_height()],"window":[window.x,window.y],
		"scale":scale,"logical":[ui.size.x,ui.size.y],"compact":ui.compact,"page":[ui.page.custom_minimum_size.x,ui.page.custom_minimum_size.y],
		"view":ui.page_name,"field":ui.field,"cells":cells,"cell_sizes_96x72":sizes_ok,"sections":sections,"overlaps":overlaps}
	if saved!=OK:out.failures.append(name+" png")
	if not sizes_ok:out.failures.append(name+" cell size")
	if not overlaps.is_empty():out.failures.append(name+" overlap "+str(overlaps))
	print("SHOT ",name," ",img.get_width(),"x",img.get_height()," compact=",ui.compact," overlaps=",overlaps.size())

func persisted()->String:
	var file:=FileAccess.get_file_as_bytes(ui.session.store.path_for("save.json"))
	return "%d|%d|%s|%s"%[ui.session.store.revision,ui.session.store.anchor,file.get_string_from_utf8().sha256_text(),JSON.stringify(ui.session.state).sha256_text()]

# Real windowed sizes of the file pickers and the repair confirm (headless sizes are meaningless).
func dialogs(theme:String,window:Vector2i,scale:float)->void:
	root.size=window;root.content_scale_factor=scale
	for i in range(4):await process_frame
	var vr:Rect2=ui.get_viewport_rect();var room:Vector2=vr.size-Vector2(32,32)
	var sizes:={}
	# Show the isolated verification dir, not the user's home listing, in committed evidence.
	ui.picker.current_dir=ui.session.store.directory
	for exporting in [false,true]:
		ui.choose(exporting)
		for i in range(4):await process_frame
		var s:Vector2i=ui.picker.size
		var name:="%s-%s-picker-%dpct"%[theme,"export" if exporting else "import",int(scale*100)]
		# Whole frame (8 px sides, title bar above, 8 px below) must stay >=16 px inside the window.
		var p:Vector2i=ui.picker.position
		var frame:=Rect2(p.x-8,p.y-ui.th.TITLE_H,s.x+16,s.y+ui.th.TITLE_H+8)
		var inside:=Rect2(Vector2(16,16),vr.size-Vector2(32,32)).grow(0.5).encloses(frame)
		sizes[name]={"size":[s.x,s.y],"frame":[frame.position.x,frame.position.y,frame.size.x,frame.size.y],"window":[vr.size.x,vr.size.y],"inside_16px":inside,"title":ui.picker.title,"ok":ui.picker.ok_button_text}
		if s.x>900 or s.y>600 or not inside:out.failures.append(name+" frame "+str(frame))
		await shot(name,window,scale)
		ui.picker.hide()
	ui.enter_field(0);ui.selected=int(View.building_at(g(),0,4,0).id);ui.ask_repair()
	for i in range(4):await process_frame
	var c:Vector2i=ui.confirmation.size
	sizes["%s-repair-confirm-%dpct"%[theme,int(scale*100)]]={"size":[c.x,c.y],"title":ui.confirmation.title,"room":[room.x,room.y]}
	if c.x>room.x or c.y>room.y:out.failures.append(theme+" repair confirm size "+str(c))
	await shot("%s-repair-confirm-%dpct"%[theme,int(scale*100)],window,scale)
	ui.confirmation.canceled.emit();ui.confirmation.hide()
	if not ui.pending.is_empty():out.failures.append(theme+" confirm cancel left pending")
	out.dialogs=out.get("dialogs",{});out.dialogs.merge(sizes)

func hover(x:int,y:int)->void:
	var c=ui.map.cell(x,y);ui.map.set_hover(c,true)

# D1: does the side column fit without inner scrolling? Wide layouts must (so 科技研究 is in view
# at 1280x720); compact layouts are one scrolling page by design (A spec §3.2) and are recorded only.
func side_fit(name:String,window:Vector2i,scale:float)->void:
	await shot(name,window,scale)
	var need:float=ui.side.get_combined_minimum_size().y;var have:float=ui.side_scroll.size.y
	var row:={"need":need,"have":have,"fits":need<=have+0.5,"compact":ui.compact,"page":ui.side_page,
		"alert_lines":ui.alert_text.text.split("\n").size() if ui.alert_box.visible else 0}
	if ui.side_page=="ops":
		var sv:Rect2=ui.side_scroll.get_global_rect()
		row["research_in_view"]=sv.encloses(ui.ops.tech_auto.get_global_rect()) and sv.encloses(ui.ops.offline.get_global_rect())
	out.side_fit[name]=row
	if not ui.compact and (not row.fits or not row.get("research_in_view",true)):out.failures.append(name+" side needs scroll "+str(row))

# One frame with the ring clock at t (map._process is off, so the runner owns the phase).
func frame_at(t:float)->Image:
	ui.map.anim_t=t;ui.map.tick_anim()
	for i in range(2):await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

# Pixels that differ between two ring phases (scale 1.0, so canvas = pixels). Every change must be
# in the ring band of a pulsing cell (ring rect, 2 px border, +-1 px antialiasing) and never in a
# status pill or repair bar; nothing outside pulsing cells may change.
func phase_diff(a:Image,b:Image)->Dictionary:
	var ring:=Rect2(Vector2.ZERO,View.CELL).grow(-FieldMap.RING_INSET)
	var rects:=[];var per:={};var stray:=0
	for c in ui.map.pulsing:
		var key:=View.coord(c.gx,c.gy);rects.append([key,c.get_global_rect()])
		per[key]={"changed":0,"off_band":0,"pill":0,"bar":0}
	for y in range(a.get_height()):
		for x in range(a.get_width()):
			if a.get_pixel(x,y)==b.get_pixel(x,y):continue
			var p:=Vector2(x+0.5,y+0.5);var hit:=false
			for e in rects:
				var r:Rect2=e[1]
				if not r.has_point(p):continue
				hit=true;var q:=p-r.position;var k:Dictionary=per[e[0]]
				k.changed+=1
				if not ring.grow(1).has_point(q) or ring.grow(-3).has_point(q):k.off_band+=1
				if FieldMap.PILL.has_point(q):k.pill+=1
				if FieldMap.BAR.has_point(q):k.bar+=1
				break
			if not hit:stray+=1
	return {"cells":per,"outside_pulsing_cells":stray}

# Hover a build target and record where the hint bubble went (or that it was left to the bar).
func bubble_at(fi:int,x:int,y:int)->void:
	ui.enter_field(fi);ui.choose_build("g1");hover(x,y)
	var name:="d1-bubble-%s-%s-1280x720"%["a" if fi==0 else "b",View.coord(x,y)]
	await shot(name,Vector2i(1280,720),1.0)
	var bub:Dictionary=ui.map.bubble();var box:Rect2=bub.get("rect",Rect2())
	var bad:=[]
	if not bub.is_empty():
		for b in g().core.fields[fi].buildings:
			if (int(b.x)!=x or int(b.y)!=y) and ui.map.cell_rect(int(b.x),int(b.y)).intersects(box):bad.append(View.coord(int(b.x),int(b.y)))
		if box.position.y<ui.map.origin.y:bad.append("column letters")
		for t in ui.map.tags():
			if t.rect.intersects(box):bad.append("tag "+t.lines[0])
	var side:="none"
	if not bub.is_empty():side="above" if box.position.y<ui.map.cell_rect(x,y).position.y else "below"
	out.d1.bubbles[name]={"placed":side,"rect":[box.position.x,box.position.y,box.size.x,box.size.y],"bar":ui.mode_label.text,"covers":bad}
	if not bad.is_empty() or not ui.mode_label.text.contains(ui.cell_hint(x,y).get("text","")):out.failures.append(name+" bubble "+str(bad))
	ui.map.set_hover(ui.map.cell(x,y),false);ui.cancel_mode()

func run()->void:
	root.size=Vector2i(1280,720)
	ui=load("res://p5.tscn").instantiate();root.add_child(ui)
	await process_frame
	ui.set_process(false)
	if int(g().core.ticks)!=0:out.failures.append("verification dir not fresh")
	# Synthetic fixture: funds and research so the demo layout can be bought through real commands.
	g().core.coins=Base.LIMIT/2;g().core.research=2000000;ui.session.checkpoint()
	for c in [{"action":"expand"},{"action":"research","kind":"auto"},{"action":"research","kind":"g2"},
			{"action":"research","kind":"battery"},{"action":"research","kind":"field_b"},{"action":"activate"}]:cmd(c)
	ui.enter_field(0)
	for b in [["g1",0,0],["cooler",1,0],["g1",2,0],["g2",0,1],["cooler",1,1],["g1",3,1],["seller",0,3],["battery",1,3],["lab",2,3],["g2",4,0],["g1",5,2],["seller",4,3]]:
		cmd({"action":"build","kind":b[0],"x":b[1],"y":b[2]})
	ui.enter_field(1)
	for b in [["g2",0,0],["cooler",1,0],["g1",4,1],["cooler",4,2],["seller",0,5],["lab",5,5],["battery",1,5],["g1",2,0]]:
		cmd({"action":"build","kind":b[0],"x":b[1],"y":b[2]})
	cmd({"action":"device_pause","id":int(View.building_at(g(),1,2,0).id)})
	# Synthetic status fixtures (display only): overheat, heat damage, expiry, then a real repair.
	View.building_at(g(),0,2,0).heat=72000
	var hb:=View.building_at(g(),0,4,0);hb.durability=0;hb.damage="heat_broken";hb.heat=64000
	var ex:=View.building_at(g(),0,3,1);ex.durability=0;ex.damage="normal_expired"
	var rp:=View.building_at(g(),0,5,2);rp.durability=0;rp.damage="normal_expired"
	View.building_at(g(),1,4,1).heat=61000
	ui.session.checkpoint()
	ui.enter_field(0)
	cmd({"action":"repair","id":int(rp.id),"confirmed":true})
	ui.go_region()
	await shot("region-1280x720",Vector2i(1280,720),1.0)
	ui.enter_field(0);ui.selected=int(View.building_at(g(),0,0,0).id)
	await shot("field-a-selected-1280x720",Vector2i(1280,720),1.0)
	ui.enter_field(1);ui.choose_build("g1");hover(3,1)
	await shot("field-b-build-ok-1280x720",Vector2i(1280,720),1.0)
	ui.map.set_hover(ui.map.cell(3,1),false);hover(2,2)
	await shot("field-b-build-blocked-1280x720",Vector2i(1280,720),1.0)
	ui.map.set_hover(ui.map.cell(2,2),false);ui.cancel_mode()
	ui.enter_field(0);ui.choose_build("g2");hover(3,2)
	await shot("field-a-build-g2-125pct",Vector2i(1280,720),1.25)
	ui.map.set_hover(ui.map.cell(3,2),false);ui.cancel_mode()
	ui.selected=int(View.building_at(g(),0,4,0).id)
	await shot("field-a-150pct",Vector2i(1280,720),1.5)
	ui.go_region()
	await shot("region-150pct",Vector2i(1280,720),1.5)
	ui.enter_field(1);ui.selected=int(View.building_at(g(),1,4,1).id)
	await shot("field-b-1920x1080",Vector2i(1920,1080),1.0)
	await shot("field-b-1920x1080-125pct",Vector2i(1920,1080),1.25)
	await shot("field-b-1920x1080-150pct",Vector2i(1920,1080),1.5)
	await dialogs("day",Vector2i(1280,720),1.0)
	# Night pass (session override, visual only): state/save must not change.
	var before:=persisted()
	ui.set_theme_pref("night")
	out["theme_switch"]={"before":before,"after":persisted(),"mode":ui.th.mode}
	if persisted()!=before or ui.th.mode!="night":out.failures.append("theme switch changed state/save")
	ui.go_region()
	await shot("night-region-1280x720",Vector2i(1280,720),1.0)
	await shot("night-region-1920x1080",Vector2i(1920,1080),1.0)
	ui.enter_field(0);ui.selected=int(View.building_at(g(),0,0,0).id)
	for w in [Vector2i(1280,720),Vector2i(1920,1080)]:
		for s in [1.0,1.25,1.5]:
			await shot("night-field-a-%dx%d-%dpct"%[w.x,w.y,int(s*100)],w,s)
	ui.enter_field(1);ui.choose_build("g1");hover(2,2)
	await shot("night-field-b-build-blocked-1280x720",Vector2i(1280,720),1.0)
	ui.map.set_hover(ui.map.cell(2,2),false);ui.cancel_mode()
	await dialogs("night",Vector2i(1280,720),1.5)
	ui.set_theme_pref("auto")
	if persisted()!=before:out.failures.append("night pass changed state/save")
	# D1 pass (day pinned for repeatable shots; session-only like every theme/motion switch).
	ui.set_theme_pref("day");ui.enter_field(0)
	# Worst-case side columns at 1280x720: each device-detail variant with the full alert card, then
	# the ops page (科技研究). Plus 1920 and one compact (150%) data point.
	for sel in [[4,0,"heat-broken"],[5,2,"repairing"],[2,0,"overheat"]]:
		ui.selected=int(View.building_at(g(),0,sel[0],sel[1]).id);ui.set_side_page("device")
		await side_fit("d1-side-device-%s-1280x720"%sel[2],Vector2i(1280,720),1.0)
	ui.selected=int(View.building_at(g(),0,4,0).id)
	await side_fit("d1-side-device-heat-broken-1920x1080",Vector2i(1920,1080),1.0)
	ui.set_side_page("ops")
	await side_fit("d1-side-ops-1280x720",Vector2i(1280,720),1.0)
	await side_fit("d1-side-ops-1920x1080",Vector2i(1920,1080),1.0)
	await side_fit("d1-side-ops-1280x720-150pct",Vector2i(1280,720),1.5)
	ui.set_side_page("device");ui.selected=-1
	# Light motion: exact phases, pixel diff, then the no-motion path.
	ui.map.set_process(false)
	await shot("d1-rings-1280x720",Vector2i(1280,720),1.0)
	var hi:Image=await frame_at(0.3);var lo:Image=await frame_at(0.9)
	hi.save_png(ui.session.store.path_for("d1-rings-phase-a-1280x720.png"));lo.save_png(ui.session.store.path_for("d1-rings-phase-b-1280x720.png"))
	var d:Dictionary=phase_diff(hi,lo);out.d1["rings_phase_diff"]=d
	var ring_ok:bool=d.outside_pulsing_cells==0 and d.cells.size()>=2
	for k in d.cells:ring_ok=ring_ok and d.cells[k].changed>0 and d.cells[k].off_band==0 and d.cells[k].pill==0 and d.cells[k].bar==0
	if not ring_ok:out.failures.append("ring phase diff "+str(d))
	ui.set_motion(false)
	var s1:Image=await frame_at(0.3);var s2:Image=await frame_at(0.9)
	s1.save_png(ui.session.store.path_for("d1-rings-motion-off-1280x720.png"))
	out.d1["motion_off_frames_identical"]=s1.get_data()==s2.get_data()
	if not out.d1.motion_off_frames_identical:out.failures.append("motion off frames differ")
	ui.set_motion(true)
	ui.set_theme_pref("night")
	await shot("d1-night-rings-1280x720",Vector2i(1280,720),1.0)
	ui.set_theme_pref("day")
	# Hint bubbles: under a building (goes below), row 1 (never over the column letters), next to
	# the field-B 禁建 tag (must not cover it).
	for p in [[0,2,1],[0,3,0],[0,4,1],[0,3,2],[1,3,4],[1,2,1]]:await bubble_at(p[0],p[1],p[2])
	ui.set_theme_pref("auto")
	out.d1["state_unchanged"]=persisted()==before
	if persisted()!=before:out.failures.append("D1 pass changed state/save")
	root.size=Vector2i(1280,720);root.content_scale_factor=1.0
	var f:=FileAccess.open(ui.session.store.path_for("layout.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(out,"  ",false));f.close()
	print("P5_LAYOUT_RESULT failures=",out.failures.size()," ",out.failures)
	ui.queue_free();await process_frame
	quit(1 if out.failures.size()>0 else 0)
