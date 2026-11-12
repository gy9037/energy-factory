extends SceneTree
## Three-piece S1 gate. Native renderer, bounded frame sync, nine-slice pixel checks and scale return.
const Art = preload("res://src/formal/ui/ui_art.gd")
var checks := 0
var failures: Array = []
var records: Array = []
var out := ""
var screens := ""

func check(tag: String, yes: bool) -> void:
	checks += 1
	if not yes: failures.append(tag)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="): out = arg.substr(6)
		if arg.begins_with("--screens="): screens = arg.substr(10)
	check("absolute output", out.is_absolute_path() and screens.is_absolute_path())
	if not failures.is_empty(): quit(1); return
	DirAccess.make_dir_recursive_absolute(screens)
	for s in [1.0, 1.25, 1.5, 1.0]:
		var vp := SubViewport.new()
		vp.size = Vector2i(1280, 720)
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(vp)
		var parent := Control.new()
		parent.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vp.add_child(parent)
		var theme_ := Theme.new()
		theme_.default_font_size = roundi(16 * s)
		Art.apply_theme(theme_, s)
		parent.theme = theme_
		var bg := ColorRect.new(); bg.color = Color("#101b23"); bg.size = Vector2(1280,720); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(bg)
		var pieces: Array = []
		for i in 3:
			var id: String = ["button-normal", "panel", "page-header"][i]
			var content: Vector4 = Vector4(16,8,16,8) if i == 0 else (Vector4(36,12,12,12) if i == 2 else Vector4(16,16,16,16))
			var box := Art.style(id, s, content)
			var edge := Art.slices(id)
			check("independent source slice contract", edge == (Vector4(32,12,12,12) if i==2 else (Vector4(16,16,16,16) if i==1 else Vector4(12,12,12,12))))
			for side in 4:
				check(id+" slice "+str(side), is_equal_approx(box.get_texture_margin(side),edge[side]*s))
				check(id+" expand zero", box.get_expand_margin(side)==0)
			check(id+" cached", box==Art.style(id,s,content))
			var row: Array = []
			for j in 2:
				var p := Panel.new();p.position=Vector2(24+j*620,24+i*220)
				p.size=Vector2((180 if j==0 else 360)*s,(96 if i==1 else 64)*s)
				p.mouse_filter=Control.MOUSE_FILTER_IGNORE;p.focus_mode=Control.FOCUS_NONE
				p.add_theme_stylebox_override("panel",box);parent.add_child(p)
				var text := Label.new();text.text=["按钮试片","面板试片","页头试片"][i]+" %d%%"%roundi(s*100)
				text.position=Vector2(content.x*s,content.y*s);text.mouse_filter=Control.MOUSE_FILTER_IGNORE;p.add_child(text)
				check("piece inside viewport",Rect2(Vector2.ZERO,Vector2(1280,720)).encloses(p.get_global_rect()))
				row.append(p)
			pieces.append(row)
		var b := Button.new();b.text="FOCUS_NONE";b.focus_mode=Control.FOCUS_NONE;b.position=Vector2(24,650);parent.add_child(b)
		check("focus preserved",b.focus_mode==Control.FOCUS_NONE)
		# 96x40 logical minimum applies to a short native label, not arbitrary long text.
		var minimum := Button.new();minimum.text="确定";minimum.focus_mode=Control.FOCUS_NONE
		minimum.position=Vector2(500,650);minimum.size=Vector2(96*s,40*s);parent.add_child(minimum)
		check("96 minimum contains native label",minimum.get_combined_minimum_size().x<=96*s and minimum.get_combined_minimum_size().y<=40*s)
		check("96 font not reduced",minimum.get_theme_font_size("font_size")==roundi(16*s))
		check("96 focus not stolen",minimum.focus_mode==Control.FOCUS_NONE)
		for state in ["normal","hover","pressed","disabled","focus"]:
			var sb:=minimum.get_theme_stylebox(state)
			check("96 text safe " + state,minimum.get_theme_font("font").get_string_size("确定",HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(16*s)).x+sb.get_minimum_size().x<=96*s)
		for state in ["normal","hover","pressed","disabled","focus"]:check("theme "+state,b.get_theme_stylebox(state) is StyleBoxTexture)
		await process_frame;await process_frame
		var sync := {"arrived":false}
		RenderingServer.frame_post_draw.connect(func():sync["arrived"]=true,CONNECT_ONE_SHOT)
		RenderingServer.force_draw()
		var waited := 0
		while not sync["arrived"] and waited<30:await process_frame;waited+=1
		check("frame sync",sync["arrived"])
		if sync["arrived"]:
			var image := vp.get_texture().get_image()
			for i in 3:
				var a: Panel=pieces[i][0];var z: Panel=pieces[i][1]
				var ac := image.get_region(Rect2i(Vector2i(a.position),Vector2i(8,8)))
				var zc := image.get_region(Rect2i(Vector2i(z.position),Vector2i(8,8)))
				check("same corner narrow/wide "+str(i),ac.get_data()==zc.get_data())
			var file := screens.path_join("probe-%d-%d.png"%[records.size(),roundi(s*100)])
			check("png saved",image.save_png(file)==OK)
			records.append({"scale":s,"viewport":[1280,720],"synced":sync["arrived"],"waited":waited,"png":file,"pieces":["button-normal","panel","page-header"]})
		vp.queue_free();await process_frame
	var f:=FileAccess.open(out,FileAccess.WRITE)
	f.store_string(JSON.stringify({"checks":checks,"failures":failures.size(),"failure_records":failures,"screenshots":records},"  "));f.close()
	quit(0 if failures.is_empty() else 1)
