extends "res://tests/formal/ui_r3_s1_runner.gd"
## Synthetic Godot input through the real view handler; explicitly not OS-native mouse evidence.
func case_terrain() -> void:
	cur="R9g11-land-hover"
	for th in ["day","night"]:
		for mode in ["old-direct-fixture","input-pan75","input-zoom150-pan","input-lower-g1-pan"]:
			var tag := "LAND-EDGE-%s-1280x720-100-%s"%[mode,th]
			var w := demo_world()
			if mode=="input-lower-g1-pan":
				var moved: Dictionary=Commands.move(cat,w,1,2,2,0,2,7,0)
				# Fixture preparation uses the real legal move command, before the read-only camera checks.
				ok(tag+": legal lower G1 fixture",moved.get("ok",false),moved.get("reasons"))
				w=moved["world"]
			for d in w["devices"]:
				if d["kind"]=="G1":
					d["status"]="heat_broken";d["life_ms"]=0;d["heat_mH"]=150000;d["gen_on"]=false
			await mount_world(tag,w,Vector2i(1280,720),100,[] if th=="day" else ["--theme=night"])
			await still_frames(3)
			var v=fm.view
			var g=World.device(fm.session.world,dev_id("G1"))
			var before: Dictionary=fm.session.world.duplicate(true)
			var start: Vector2=v.map_rect().get_center()
			if mode.begins_with("input-zoom"):
				for zoom_attempt in 4:
					if v.basis.zoom_pct()>=150:break
					var wheel:=InputEventMouseButton.new()
					wheel.button_index=MOUSE_BUTTON_WHEEL_UP;wheel.position=start;wheel.pressed=true
					v._gui_input(wheel)
					await still_frames(2)
			var L: Rect2=v.basis.cell_rect(g["x"],g["y"])
			var target_y: float=v.map_rect().end.y-6-L.end.y
			var delta:=Vector2(0,target_y)
			if mode=="old-direct-fixture":
				v.basis.origin+=Vector2i(delta.round());v._user_view=true;v.queue_redraw()
			else:
				# At 150 map zoom, pan the main base under the existing bottom-left land chip.
				if mode.begins_with("input-zoom"):
					var base_before: Rect2=v.g1_frame_rect(g["x"],g["y"],g["rot"])
					delta=fm.land_chip.global_position+Vector2(100,8)-v.global_position-base_before.position
				var down:=InputEventMouseButton.new()
				down.button_index=MOUSE_BUTTON_MIDDLE;down.position=start;down.pressed=true
				v._gui_input(down)
				var motion:=InputEventMouseMotion.new()
				motion.position=start+delta;motion.relative=delta;motion.button_mask=MOUSE_BUTTON_MASK_MIDDLE
				v._gui_input(motion)
				var up:=down.duplicate();up.position=motion.position;up.pressed=false
				v._gui_input(up)
			await still_frames(4)
			var placed: Vector2i=v.basis.origin
			for state in ["idle","hover","selected"]:
				if state=="hover":
					var motion:=InputEventMouseMotion.new()
					motion.position=v.basis.cell_rect(g["x"],g["y"]).get_center()
					v._gui_input(motion)
				elif state=="selected":fm.h_select(g["id"])
				await still_frames(4)
				var base: Rect2=v.g1_frame_rect(g["x"],g["y"],g["rot"])
				base.position+=v.global_position
				var chip: Rect2=fm.land_chip.get_global_rect()
				var overlap: bool=fm.land_chip.is_visible_in_tree() and base.intersects(chip)
				var hover_box:=Rect2()
				if state=="hover":
					var logical:Rect2=v.basis.cell_rect(g["x"],g["y"])
					var font:Font=v.get_theme_default_font();var ts:Vector2=v._tag_size(font,cat.kinds[g["kind"]]["name"]+" · "+v.hover_status)
					var pos:=Vector2(logical.get_center().x-ts.x/2,logical.end.y+4).clamp(Vector2(v.map_rect().position),Vector2(v.map_rect().end)-ts)
					hover_box=Rect2(pos+v.global_position,ts)
				var subtag: String=tag+"-"+state
				ok(subtag+": land label does not cover G1 main base",not overlap,[base,chip])
				ok(subtag+": land note never covers hover text",not fm.land_chip.is_visible_in_tree() or not chip.intersects(hover_box),[chip,hover_box])
				ok(subtag+": land explanation remains readable",fm.land_chip.is_visible_in_tree() or fm.land_line.is_visible_in_tree())
				eq(subtag+": unchanged world",fm.session.world,before)
				eq(subtag+": overlay never pans camera",v.basis.origin,placed)
				eq(subtag+": toolbar remains52",fm.map_tools.size.y,52.0)
				if mode in ["old-direct-fixture","input-lower-g1-pan"] or (mode=="input-zoom150-pan" and state=="hover"):
					ok(subtag+": collision uses readable toolbar line",fm.land_line.is_visible_in_tree() and not fm.land_chip.visible and unclipped(fm.land_line) and fm.map_tools.get_global_rect().encloses(fm.land_line.get_global_rect()),_g4_rect(fm.land_line))
					eq(subtag+": explanation text retained",fm.land_line.text,fm.land_chip.text)
				else:
					ok(subtag+": noncollision retains normal chip",fm.land_chip.is_visible_in_tree())
					eq(subtag+": normal left14",fm.land_chip.global_position.x-fm.map_area.global_position.x,14.0)
					eq(subtag+": normal bottom12",fm.map_area.get_global_rect().end.y-fm.land_chip.get_global_rect().end.y,12.0)
				r3_records.append({"land_edge":subtag,"input_mode":mode,"native_reproduced":false,"state":state,"zoom":v.basis.zoom_pct(),"origin":v.basis.origin,
					"base":_g4_rect_from(base),"chip":_g4_rect(fm.land_chip),"chip_visible":fm.land_chip.is_visible_in_tree(),"line":_g4_rect(fm.land_line),"line_visible":fm.land_line.is_visible_in_tree(),"overlap":overlap,"hover_box":_g4_rect_from(hover_box),"world_t":fm.session.world["t"],"save_seq":fm.session.last_saved_seq})
				await shot(subtag)
			await unmount_fm()
			_release_holder()

func _g4_rect_from(r: Rect2) -> Array:
	return [r.position.x,r.position.y,r.size.x,r.size.y]
