extends SceneTree
# P5 layout evidence (windowed; needs a real renderer). Builds a demo layout through real
# commands, then applies clearly-marked synthetic status fixtures so every status layer is
# visible. Writes PNGs plus layout.json (cell rects, section rects, overlap checks) into
# the --verification-dir. Never touches any other save.
const View=preload("res://src/p5_view.gd")
const Base=preload("res://src/p1_model.gd")
var ui
var out:={"shots":{},"failures":[]}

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
	root.size=Vector2i(1280,720);root.content_scale_factor=1.0
	var f:=FileAccess.open(ui.session.store.path_for("layout.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(out,"  ",false));f.close()
	print("P5_LAYOUT_RESULT failures=",out.failures.size()," ",out.failures)
	ui.queue_free();await process_frame
	quit(1 if out.failures.size()>0 else 0)
