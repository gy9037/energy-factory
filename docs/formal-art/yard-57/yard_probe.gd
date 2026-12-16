extends "res://tests/formal/ft10_art_runner.gd"

func _initialize() -> void:
	_yards()

func _yards() -> void:
	var t0 := Time.get_ticks_msec()
	var out := ""
	var capture := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a == "--capture": capture = true
	if not scratch.is_absolute_path() or not out.is_absolute_path() or DirAccess.dir_exists_absolute(scratch):
		printerr("Pass a fresh, absolute --scratch and absolute --out")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(scratch)
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	await process_frame
	await process_frame
	for rot in 4:
		for theme in ["day","night"]:
			var tag := "yard-%s-%d" % [theme,rot*90]
			begin(tag)
			var w := World.new_world(cat,A0)
			w["researched"] = cat.node_order.duplicate()
			w["coins_uC"] = "1000000000000"
			var layout := [["N3",4,5],["N4",6,4]] if rot%2==0 else [["N3",4,5],["N4",4,4]]
			for b in layout:
				var built: Dictionary = Commands2.build(cat,w,"F01",b[0],b[1],b[2],rot)
				if not ok("build "+b[0],built["ok"],built.get("reasons")):
					_finish(out,t0)
					return
				w=built["world"]
			ok("legal world",World.validate(cat,w).is_empty())
			await mount_art(tag,w,theme,Vector2i(1600,1000))
			var v = fm.view
			v._user_view = true
			eq("theme",v.art_theme,theme)
			eq("device count",fm.session.world["devices"].size(),2)
			for z in 4:
				v.basis.zi=z
				v.basis.center_on(Rect2i(4,4,3,3),v.map_rect())
				v.queue_redraw()
				await process_frame
				var pct: int=v.basis.zoom_pct()
				eq("zoom",pct,[75,100,125,150][z])
				for d in fm.session.world["devices"]:
					var k:String=d["kind"]
					var key: String="%s-%d" % [k,pct]
					var art_texture:Texture2D=v.building_art(k,rot)
					var expected: String="res://assets/formal/art-v004/buildings/%s-r%d-%s-v004.svg" % [k.to_lower(),rot*90,theme]
					eq(key+" file",path_of(art_texture),expected)
					var geo:Array=ArtV004.GEOM[k][rot]
					eq(key+" texture",art_texture.get_size(),Vector2(geo[0]*2,geo[1]*2))
					var sr: Rect2=v.sprite_rect(k,d["x"],d["y"],rot)
					var orig: Vector2=Vector2(v.basis.cell_pos(d["x"],d["y"]))
					ok(key+" anchor",(sr.position+Vector2(12,30)*v.art_scale()).is_equal_approx(orig))
					ok(key+" outline",v._outline_rect(k,d["x"],d["y"],rot).is_equal_approx(sr))
					var num:=0
					var matches:=true
					for y in v.basis.h:
						for x in v.basis.w:
							var inside:=_in_fp(k,rot,d["x"],d["y"],x,y)
							if (v.occ_at(Vector2i(x,y))==d["id"]) != inside: matches=false
							if inside:
								num+=1
								var p:=Vector2(v.basis.col_center(x),v.basis.row_center(y))
								if v.occ_at(v.hit_cell(p))!=d["id"]: matches=false
					ok(key+" footprint and mouse hits",matches and num==(4 if k=="N3" else 3))
				if capture and (rot==0 or z==1):
					await process_frame
					await RenderingServer.frame_post_draw
					var im:Image=vp.get_texture().get_image()
					eq("screenshot",im.save_png(out.get_base_dir().path_join(tag+"-"+str(pct)+".png")),OK)
			await unmount_fm()
	_finish(out,t0)
