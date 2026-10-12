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
	root.size=Vector2i(1280,720);root.content_scale_factor=1.0
	var f:=FileAccess.open(ui.session.store.path_for("layout.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(out,"  ",false));f.close()
	print("P5_LAYOUT_RESULT failures=",out.failures.size()," ",out.failures)
	ui.queue_free();await process_frame
	quit(1 if out.failures.size()>0 else 0)
