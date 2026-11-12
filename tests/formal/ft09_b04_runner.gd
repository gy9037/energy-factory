extends SceneTree
## FT09 art batch D (B04 v004 state / motion layer) presentation checks. Real Session/store with
## controlled clocks and explicit, World.validate-legal fixtures on F01 (every node researched so S1
## and auto-maintenance exist; coins raised so the fixture builds are paid). Covers: every imported
## path loads; condition priority; badge level hysteresis; badge grouping invariants (each abnormal
## device once, most severe kept, fixed 22 px, no overlap) at the real zooms and on the compact
## bucket path; ground outline canvas = building canvas; rotor geometry, gate and frame offsets
## without advancing the model; detail-panel state rows (generator conditions, field pause,
## auto-maintenance, repair progress from the model, storage flow from the published delta).
## Run: HOME=/tmp/godot-home Godot --headless --path <worktree> --script tests/formal/ft09_b04_runner.gd \
##        ++ --scratch=<abs dir outside default user dirs> --out=<abs json path>
const Main = preload("res://src/formal/formal_main.gd")
const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Store = preload("res://src/formal/save/world_store.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Feedback = preload("res://src/formal/ui/operating_feedback.gd")
const FieldView = preload("res://src/formal/ui/field_view.gd")
const SelectionPanel = preload("res://src/formal/ui/selection_panel.gd")
const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
const ArtB04 = preload("res://src/formal/ui/art_b04.gd")
const ArtG1L = preload("res://src/formal/ui/art_g1_lower.gd")
const Thermal = preload("res://src/formal/model/thermal.gd")

## F01 initial land is x 2..9, y 2..9. Chain of bootstrap() then S1 (#9) and four G1 (#10..#13);
## #13 is healthy so three generating G1 (79.2 E/s) exceed the 66 E/s load and S1 really charges.
const CHAIN := [["G1",2,2],["C1",3,2],["N1",4,2],["N2",6,2],["N3",7,2],["N4",4,5],["U1",6,5],["R1",7,5]]
const EXTRA := [["S1",2,5],["G1",9,2],["G1",2,7],["G1",9,6],["G1",6,6]]

var cat
var m
var sv: SubViewport
var wall := 1780000000000
var mono := 1000000
var scratch := ""
var out := ""
var results: Array = []


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--out="): out = a.substr(6)
	call_deferred("run")


func ok(label: String, pass_: bool, detail = "") -> void:
	results.append({"name":label,"ok":pass_,"detail":str(detail) if not pass_ else ""})
	if not pass_: print("FAIL ",label," :: ",detail)


func eq(label: String, got, want) -> void:
	ok(label,got == want,[got,want])


func frames(n := 4) -> void:
	for i in n: await process_frame


func world_of(list: Array, rot := 0) -> Dictionary:
	var w := World.new_world(cat,wall)
	w["researched"] = cat.node_order.duplicate()
	w["coins_uC"] = str(1000000 * 1000000)
	for b in list:
		var r: Dictionary = Commands.build(cat,w,"F01",b[0],b[1],b[2],b[3] if b.size() > 3 else rot)
		ok("fixture build %s" % [b],r["ok"],r.get("reasons"))
		w = r["world"]
	return w


func expire(w: Dictionary, id: int, thermal: bool) -> void:
	var d := World.device(w,id)
	d["life_ms"] = 0
	d["status"] = "heat_broken" if thermal else "normal_expired"
	d["heat_mH"] = 200000 if thermal else 0
	d["expired_t"] = w["t"]


## #1 healthy G1; #9 S1 half full; #10 heat-broken + overheat + switched off; #11 normal-expired
## under a normal repair (5 s); #12 normal-expired without repair.
func state_world() -> Dictionary:
	var w := world_of(CHAIN + EXTRA)
	World.device(w,9)["stock_mE"] = 300000 # half of S1 L0 capacity_E 600
	expire(w,10,true)
	World.device(w,10)["gen_on"] = false
	expire(w,11,false)
	var q := Commands.repair_quote(cat,World.device(w,11))
	World.device(w,11)["repair"] = {"kind":"normal","end_t":w["t"]+q["dur_s"],"paid_C":q["fee_C"]}
	expire(w,12,false)
	return w


func unmount() -> void:
	if sv != null:
		sv.free()
		sv = null
		m = null
	await process_frame


func mount(w: Dictionary, name_: String, pct := 100) -> void:
	await unmount()
	var dir := scratch.path_join(name_)
	DirAccess.make_dir_recursive_absolute(dir)
	var store = Store.new(cat,dir)
	store.open()
	ok("fixture legal " + name_,World.validate(cat,w).is_empty(),World.validate(cat,w))
	ok("fixture committed " + name_,store.commit(w)["ok"])
	store.close()
	wall = w["wall_consumed_ms"]
	mono = 1000000
	sv = SubViewport.new()
	sv.size = Vector2i(1280,720)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	m = Main.new()
	m.autostart = false
	sv.add_child(m)
	m.set_process(false)
	m.session_hook = func(s):
		s.wall_clock = func(): return wall
		s.mono_clock = func(): return mono
	m.boot(PackedStringArray(["--verification-dir="+dir,"--ui-scale="+str(pct),"--theme=day"]))
	while m.session.state == "recovering": m._process(0)
	m._process(0)
	await frames()


func step() -> void:
	wall += 1000
	mono += 1000000
	m._process(0)


func row_texts() -> Array:
	var t: Array = []
	for r in m._panel_rows: t.append(r["text"])
	return t


func set_zoom(pct: int) -> void:
	m.view.basis.zi = GridBasis.ZOOMS.find(pct)
	m.view.basis.clamp_to(m.view.map_rect())
	m.view.queue_redraw()


## Grouping invariants on the current view: every visible abnormal device in exactly one group,
## group mode = most severe member condition, fixed 22 px badge, padded rects pairwise disjoint.
func group_invariants(tag: String) -> Array:
	var v = m.view
	var gs: Array = v.status_groups()
	var want: Array = []
	var mr := Rect2(v.map_rect())
	for d in m.session.world["devices"]:
		if d["field"] == "F01" and not FieldView.status_modes(d).is_empty() and mr.has_point(v.badge_center(d["kind"],d["x"],d["y"],d["rot"])):
			want.append(d["id"])
	want.sort()
	var got: Array = []
	var bad: Array = []
	for g in gs:
		got.append_array(g["ids"])
		var best := ArtB04.PRIORITY.size()
		for id in g["ids"]:
			var ms: Array = FieldView.status_modes(World.device(m.session.world,id))
			if ms != g["modes"][id]: bad.append(["modes",id])
			best = mini(best,ArtB04.PRIORITY.find(ms[0]))
		if g["mode"] != ArtB04.PRIORITY[best]: bad.append(["mode",g["ids"]])
		if g["badge"].size != Vector2.ONE * FieldView.badge_px(g["mode"]): bad.append(["size",g["badge"]])
		if not mr.encloses(g["badge"]): bad.append(["inside",g["badge"]])
		var txt: String = ("%d座" % g["n"]) if g["n"] > 1 else ("+%d" % (g["modes"][g["ids"][0]].size()-1) if g["modes"][g["ids"][0]].size() > 1 else "")
		# R9b (R9d §2): a docked group shows the device's short name (+N) or "N座" in the top-right dock row.
		if String(g.get("side","")).begins_with("dock"):
			var d0: Dictionary = World.device(m.session.world,g["ids"][0])
			var extra: int = g["modes"][g["ids"][0]].size()-1
			txt = ("%d座" % g["n"]) if g["n"] > 1 else "%s%s" % [FieldView.SHORT_NAME.get(d0["kind"],cat.kinds[d0["kind"]]["name"])," +%d" % extra if extra > 0 else ""]
			if g.get("side","") == "dock-summary": txt = g["text"]
		if g["text"] != txt: bad.append(["text",g["text"],txt])
		# R9b (R9d §2): every placed combo fully inside map_rect shrunk by 4 and 4 px clear of U / S / T (0 px²).
		if g.has("combo"):
			if not mr.grow(-4).encloses(g["combo"]): bad.append(["inside-4",g["ids"],g["combo"]])
			for k in v.badge_keepout():
				if k.grow(3.9).intersects(g["combo"]): bad.append(["keepout",g["ids"],g["combo"],k])
	got.sort()
	eq("groups cover each abnormal device once " + tag,got,want)
	for i in gs.size():
		for j in range(i+1,gs.size()):
			if gs[i]["rect"].intersects(gs[j]["rect"]): bad.append(["overlap",gs[i]["ids"],gs[j]["ids"]])
	eq("group mode/size/text/overlap " + tag,bad,[])
	return gs


func assets() -> void:
	var paths := {}
	for th in ["day","night"]:
		for md in ArtB04.PRIORITY + ["auto-maintenance"]: paths[ArtB04.badge(md,th)] = true
		for i in ArtB04.WIND_FRAMES: paths[ArtB04.rotor_frame(th,i)] = true
		for dir in ["charge","discharge"]:
			for i in ArtB04.STORAGE_FRAMES: paths[ArtB04.storage_frame(dir,th,i)] = true
		for i in ArtB04.REPAIR_FRACTIONS.size(): paths[ArtB04.repair_frame(th,i)] = true
	for k in ArtB04.ROTOR: paths[ArtB04.ROTOR[k][0]] = true
	for k in ArtB04.OVERLAY:
		for p in ArtB04.OVERLAY[k]: paths[p] = true
	eq("rotor body table: 4 rotations x 2 themes",ArtB04.ROTOR.size(),8)
	eq("overlay table: 22 kinds x 4 rotations x 2 themes",ArtB04.OVERLAY.size(),176)
	eq("distinct runtime paths = imported pairs",paths.size(),446)
	var missing: Array = []
	for p in paths:
		var t = load(p)
		if not (t is Texture2D) or t.get_width() <= 0: missing.append(p)
	eq("every runtime path loads as a texture",missing,[])


func static_rules() -> void:
	var base := {"status":"ok","repair":null,"heat_mH":0,"gen_on":true}
	var cases := [
		[{}, []],
		[{"status":null}, []],
		[{"heat_mH":Thermal.OVERHEAT_MH}, []],
		[{"heat_mH":Thermal.OVERHEAT_MH+1}, ["overheat"]],
		[{"gen_on":false}, ["paused"]],
		[{"status":"heat_broken","heat_mH":200000,"gen_on":false}, ["heat-broken","overheat","paused"]],
		[{"status":"normal_expired"}, ["normal-expired"]],
		[{"status":"normal_expired","repair":{"kind":"normal","end_t":5,"paid_C":1}}, ["repairing"]],
		[{"status":"heat_broken","repair":{"kind":"thermal","end_t":5,"paid_C":1},"heat_mH":150000,"gen_on":false}, ["overheat","repairing","paused"]],
	]
	for c in cases:
		var d: Dictionary = base.duplicate()
		d.merge(c[0],true)
		eq("status modes %s" % [c[0]],FieldView.status_modes(d),c[1])
	# Level hysteresis: [cell width, previous level, expected].
	var lv := [[96,-1,0],[72,-1,0],[71,-1,1],[48,-1,1],[47,-1,2],
		[68,0,0],[67,0,1],[44,0,1],[43,0,2],
		[76,1,1],[77,1,0],[44,1,1],[43,1,2],
		[52,2,2],[53,2,1],[76,2,1],[77,2,0]]
	for c in lv:
		eq("level_for %s" % [c],FieldView.level_for(c[0],c[1]),c[2])
	var prev := -1
	var seen: Array = []
	for pct in [100,75,150,125,75,100]:
		prev = FieldView.level_for(96.0 * pct / 100.0,prev)
		seen.append(prev)
	eq("real zooms 75..150 % (cell 72..144 px) always detail level",seen,[0,0,0,0,0,0])
	# Generator gate.
	var fr := {"paused":false}
	ok("generating: ok + on + no repair + field running",FieldView.generating(base,fr))
	ok("not generating: field paused",not FieldView.generating(base,{"paused":true}))
	for c in [{"gen_on":false},{"status":"normal_expired"},{"status":"heat_broken"},{"repair":{"kind":"normal","end_t":1,"paid_C":1}}]:
		var d: Dictionary = base.duplicate()
		d.merge(c,true)
		ok("not generating %s" % [c],not FieldView.generating(d,fr))


func storage_rules() -> void:
	var d := {"id":9,"kind":"S1"}
	var perf := {"in":{"s_ids":[4,9]},"out":{"s_ch":[0,1500],"s_dis":[700,0]}}
	var r: Array = Main.storage_state_rows(d,perf,"day")
	eq("storage charge row",[r[0]["text"],r[0]["icons"].size(),r[0]["icons"][0]],["充电 ↓ 1.5 电量/秒",8,ArtB04.storage_frame("charge","day",0)])
	perf["out"] = {"s_ch":[0,0],"s_dis":[700,250]}
	r = Main.storage_state_rows(d,perf,"night")
	eq("storage discharge row",[r[0]["text"],r[0]["icons"].size(),r[0]["icons"][7]],["放电 ↑ 0.25 电量/秒",8,ArtB04.storage_frame("discharge","night",7)])
	perf["out"] = {"s_ch":[0,300],"s_dis":[700,300]}
	r = Main.storage_state_rows(d,perf,"day")
	eq("storage zero net delta stops (no motion)",[r[0]["text"],r[0]["icons"]],["充放电：停止（本秒无净充放）",[]])
	r = Main.storage_state_rows(d,{},"day")
	eq("storage without a published second is pending",[r[0]["text"],r[0]["icons"]],["充放电：待下一经营秒",[]])
	r = Main.storage_state_rows({"id":4,"kind":"G1"},{"in":{"s_ids":[4]},"out":{"s_ch":[5],"s_dis":[0]}},"day")
	eq("flow never bound outside S1/S2/S3",r,[])


func repair_rules() -> void:
	var w := state_world()
	var d := World.device(w,11)
	var end_t: int = d["repair"]["end_t"]
	var dur: int = cat.repair_duration_s("G1",false)
	var last := -1
	for t in range(w["t"],end_t+1):
		w["t"] = t
		var rows: Array = Main.gen_state_rows(cat,w,d,"day")
		var rr: Dictionary = rows[rows.size()-1]
		var done := dur - (end_t - t)
		var fi := mini(7,done * 8 / dur)
		eq("repair row t+%d frame" % (t-end_t+dur),rr["icons"],[ArtB04.repair_frame("day",fi)])
		ok("repair row t+%d never full before the model finishes" % (t-end_t+dur),not rr["text"].contains("100%") and fi < 8,rr["text"])
		ok("repair frame monotone",fi >= last)
		last = fi
	ok("repair row at end waits for the finishing second",Main.gen_state_rows(cat,w,d,"day")[-1]["text"].ends_with("剩 0 秒（下一经营秒完成）"))


func run() -> void:
	cat = Catalog.load_dir()["catalog"]
	DirAccess.make_dir_recursive_absolute(scratch)
	assets()
	static_rules()
	storage_rules()
	repair_rules()
	# Live main view: map badges, groups, outlines, rotor and the detail panel.
	await mount(state_world(),"state")
	var v = m.view
	ok("the live map view may animate",v.live_motion)
	var gs := group_invariants("state 100%")
	var by := {}
	for g in gs: by[g["ids"][0]] = g
	eq("healthy #1 and S1 carry no badge; #10/#11/#12 one each",by.keys().map(func(k): return int(k)),[10,11,12])
	eq("#10 main badge = most severe, others as +N",[by[10]["mode"],by[10]["text"]],["heat-broken","+2"])
	eq("#11 repairing",[by[11]["mode"],by[11]["text"]],["repairing",""])
	eq("#12 normal-expired",[by[12]["mode"],by[12]["text"]],["normal-expired",""])
	for pct in GridBasis.ZOOMS:
		set_zoom(pct)
		group_invariants("state %d%%" % pct)
		eq("detail level at %d%%" % pct,v.map_level,0)
		for id in [10,11,12]:
			var d := World.device(m.session.world,id)
			ok("badge centre on the sprite #%d %d%%" % [id,pct],v.sprite_rect(d["kind"],d["x"],d["y"],d["rot"]).has_point(v.badge_center(d["kind"],d["x"],d["y"],d["rot"])))
	set_zoom(100)
	# A1 v005 adds 18 source pixels below the shared placement anchor. Its v004
	# outlines retain their own canvas; verify the actual draw rect, not equal file sizes.
	var bad: Array = []
	for th in ["day","night"]:
		v.set_art_theme(th)
		for kind in cat.kinds:
			for rot in 4:
				var bs: Vector2 = v.building_art(kind,rot).get_size()
				for k in 2:
					var os: Vector2 = load(v.overlay_path(kind,rot,k)).get_size()
					var legacy: bool = v._v005(kind,rot) != null and not v.overlay_path(kind,rot,k).ends_with("-v005-proposal.svg")
					var old: Array = FieldView.Art.GEOM[kind][rot]
					var expected := Vector2(old[0],old[1]) * FieldView.Art.SVG_SCALE if legacy else bs
					if os != expected: bad.append([kind,rot,th,k,os,expected])
					if kind != "G1": # G1 uses the independently checked procedural base frame.
						var sr: Rect2 = v.sprite_rect(kind,2,2,rot)
						var dr: Rect2 = v._outline_rect(kind,2,2,rot)
						if dr.position != sr.position or dr.size.distance_to(os / FieldView.Art.SVG_SCALE * v.art_scale()) > 0.001:
							bad.append(["draw registration",kind,rot,th,k,dr,sr,os])
						if legacy and (v.building_geom(kind,rot).slice(2,4) != old.slice(2,4) or bs-os != Vector2(0,36)):
							bad.append(["v005 anchor/canvas delta",kind,rot,th,k])
		for rot in 4:
			var body: Texture2D = load(ArtG1L.ROTOR[v.rotor_key(rot)][0])  # R7a: G1-lower-v1 rotorless body
			if body.get_size() != v.building_art("G1",rot).get_size(): bad.append(["rotor body",rot,th])
	v.set_art_theme("day")
	eq("outline canvas matches its draw rect and shared anchor; rotorless matches building",bad,[])
	# Hover outline only on a building, not while building/moving; selection uses its own outline.
	v.hover = Vector2i(2,2) # G1 is 1x1; (2,3) is empty, not the old 1x3 footprint.
	eq("hover over a building",v.hover_device(),1)
	v.hover = Vector2i(2,3)
	eq("old G1 footprint extension is empty",v.hover_device(),0)
	v.hover = Vector2i(2,2)
	v.build_mode = true
	eq("no hover outline while building",v.hover_device(),0)
	v.build_mode = false
	v.hover = Vector2i(5,8)
	eq("empty ground has no hover outline",v.hover_device(),0)
	# Rotor: geometry, gate, frame offset, model untouched by the visual clock.
	for rot in 4:
		var r: Rect2 = v.sprite_rect("G1",2,2,rot)
		# R7a (C-03): G1-lower-v1 pivots from the manifest geometry (base / split / canvas unchanged).
		var rt: Array = ArtG1L.ROTOR[v.rotor_key(rot)]
		eq("G1-lower pivot r%d" % (rot*90),[rt[1],rt[2]],[62,190] if rot % 2 == 0 else [162,115])
		var rr: Rect2 = v.rotor_rect(rot,r)
		ok("rotor frame centred on the pivot r%d" % (rot*90),rr.get_center().distance_to(r.position + Vector2(rt[1],rt[2]) * v.art_scale()) < 0.01)
		ok("rotor pivot inside the G1 sprite r%d" % (rot*90),r.has_point(rr.get_center()))
	eq("pose offsets r0/r90/r180/r270",[ArtB04.ROTOR["r0-day"][3],ArtB04.ROTOR["r90-day"][3],ArtB04.ROTOR["r180-day"][3],ArtB04.ROTOR["r270-day"][3]],[0,3,6,9])
	ok("field with a generating G1 spins",v._spinning)
	var fr := World.field_rec(m.session.world,"F01")
	var before := Codec.payload_text(m.session.world)
	var t0: int = m.session.world["t"]
	v.reduced_motion = true
	var wf: int = v.wind_frame
	v._process(1.0)
	eq("reduced motion freezes the rotor",v.wind_frame,wf)
	v.reduced_motion = false
	v.set_wind_frame(0)
	v._process(3.0 / ArtB04.WIND_FPS + 0.001)
	eq("visual clock: 12 fps",v.wind_frame,3)
	eq("rotor frame = (visual frame + offset) % 12 while generating",v.rotor_index(World.device(m.session.world,1),fr),3)
	var d10 := World.device(m.session.world,10)
	eq("stopped G1 keeps its pose (offset)",v.rotor_index(d10,fr),ArtB04.ROTOR[v.rotor_key(d10["rot"])][3])
	v._process(100.0)
	eq("visual clock never advances the model",[Codec.payload_text(m.session.world),m.session.world["t"]],[before,t0])
	# Detail panel rows.
	m.h_select(10)
	eq("#10 rows",row_texts(),["热损坏","超温","本设备已暂停"])
	eq("#10 row icons",m._panel_rows.map(func(r): return r["icons"][0]),[ArtB04.badge("heat-broken","day"),ArtB04.badge("overheat","day"),ArtB04.badge("paused","day")])
	ok("state rows shown",m.panel.states.visible and m.panel.states.get_child_count() == 3)
	m.theme_fixed = "night"
	m._apply_theme()
	eq("theme switch refreshes the row icons (no tick)",m._panel_rows.map(func(r): return r["icons"][0]),[ArtB04.badge("heat-broken","night"),ArtB04.badge("overheat","night"),ArtB04.badge("paused","night")])
	eq("theme switch: panel shows the night icon",m.panel.states.get_child(0).get_child(0).texture.resource_path,ArtB04.badge("heat-broken","night"))
	m.theme_fixed = "day"
	m._apply_theme()
	m.h_select(1)
	eq("healthy G1 has no state rows",row_texts(),[])
	ok("state rows hidden",not m.panel.states.visible)
	m.h_select(3)
	eq("network has no state rows",row_texts(),[])
	m.h_select(11)
	eq("#11 repair rows",row_texts(),["维修中","维修进度 0% · 剩 5 秒"])
	for i in 4: step()
	m.h_select(11)
	eq("#11 repair progress from the model after 4 s",[row_texts()[-1],m._panel_rows[-1]["icons"][0]],["维修进度 80% · 剩 1 秒",ArtB04.repair_frame("day",6)])
	step()
	step()
	var d11 := World.device(m.session.world,11)
	eq("repair finished by the model",[d11["repair"],d11["status"]],[null,"ok"])
	m.h_select(11)
	eq("finished repair: no progress row, healthy",row_texts(),[])
	# Storage flow rows from the real published delta.
	m.h_select(9)
	var seen := {}
	for i in 6:
		if i == 3:
			ok("pause G1 #1",m.session.submit("gen_on",[1,false])["ok"])
			ok("pause G1 #11",m.session.submit("gen_on",[11,false])["ok"])
			ok("pause G1 #13",m.session.submit("gen_on",[13,false])["ok"])
		step()
		m._refresh_panel()
		var perf := Feedback.field(m.session.last_step,"F01")
		var k: int = perf["in"]["s_ids"].find(9)
		var delta: int = perf["out"]["s_ch"][k] - perf["out"]["s_dis"][k]
		var want := "充放电：停止（本秒无净充放）" if delta == 0 else (("充电 ↓ %s 电量/秒" if delta > 0 else "放电 ↑ %s 电量/秒") % Feedback.amount(absi(delta)))
		eq("S1 row = real delta (second %d)" % i,row_texts(),[want])
		seen["charge" if delta > 0 else ("discharge" if delta < 0 else "stop")] = true
		if delta != 0:
			ok("S1 flow animates",m.panel._anim.size() == 1 and m._panel_rows[0]["icons"].size() == 8)
	ok("charge and discharge both observed",seen.has("charge") and seen.has("discharge"),seen)
	# Field pause and auto-maintenance rows (generator detail), and the map stays per-device.
	m.h_select(12)
	var before_modes := {}
	for dev in m.session.world["devices"]:
		before_modes[dev["id"]] = FieldView.status_modes(dev)
	var before_groups: Array = m.view.status_groups().map(func(g): return g["ids"].duplicate())
	ok("field pause",m.session.submit("paused",["F01",true])["ok"])
	ok("auto maintenance on",m.session.submit("auto_maint",["F01",true])["ok"])
	m.h_select(12)
	eq("#12 rows with field pause and auto-maintenance",row_texts(),["寿命耗尽","本场地已暂停发电（场地开关）","自动维护已开启（设置，不是正在维修）"])
	m.view.set_world(m.session.world)
	ok("paused field does not spin",not m.view._spinning)
	var ids: Array = []
	for g in m.view.status_groups(): ids.append_array(g["ids"])
	ids.sort()
	var before_ids: Array = []
	for group in before_groups: before_ids.append_array(group)
	before_ids.sort()
	eq("field pause adds no per-device badge in the same viewport",ids,before_ids)
	for dev in m.session.world["devices"]:
		eq("field pause preserves modes including offscreen #%d" % dev["id"],FieldView.status_modes(dev),before_modes[dev["id"]])
	group_invariants("paused field visible coverage")
	var font: Font = m.view.get_theme_default_font()
	ok("banner inside the map",Rect2(m.view.map_rect()).encloses(m.view.banner_rect(font,FieldView.FIELD_PAUSED_TEXT)))
	# SelectionPanel: same rows keep nodes; reduced motion shows frame 0.
	var p = m.panel
	var rows: Array = Main.storage_state_rows({"id":9,"kind":"S1"},{"in":{"s_ids":[9]},"out":{"s_ch":[1000],"s_dis":[0]}},"day")
	p.show_states(rows)
	var node: Node = p.states.get_child(0)
	p.show_states(rows.duplicate(true))
	ok("same rows keep the nodes",p.states.get_child(0) == node)
	p._anim_t = 0.0
	p._process(3.5 / 8.0)
	eq("panel flow frame at 8 fps",p._anim[0][0].texture.resource_path,ArtB04.storage_frame("charge","day",3))
	p.reduced_motion = true
	p._step_anim()
	eq("reduced motion: flow frame 0",p._anim[0][0].texture.resource_path,ArtB04.storage_frame("charge","day",0))
	p.reduced_motion = false
	await unmount()
	# Crowd: 16 expired G1 stacked r90. Real zooms: one badge each. Compact bucket path (level 1
	# held by hysteresis at 75 %; not reachable by zooming 75..150 %): grouped, invariants hold.
	var crowd: Array = []
	for y in range(2,10):
		crowd.append(["G1",2,y,1])
		crowd.append(["G1",6,y,1])
	var cw := world_of(crowd)
	for d in cw["devices"]: expire(cw,d["id"],d["id"] % 3 == 0)
	await mount(cw,"crowd")
	for pct in GridBasis.ZOOMS:
		set_zoom(pct)
		var g2 := group_invariants("crowd %d%%" % pct)
		ok("crowd one badge per device %d%%" % pct,not g2.is_empty() and g2.all(func(g): return g["n"] == 1),g2.size())
	set_zoom(75)
	m.view.map_level = 1
	var g1 := group_invariants("crowd compact buckets")
	eq("compact level held",m.view.map_level,1)
	ok("compact buckets group neighbours",g1.size() < 16 and g1.any(func(g): return g["n"] > 1 and g["text"] == "%d座" % g["n"]),g1.size())
	await unmount()
	var fail := results.filter(func(r): return not r["ok"]).size()
	var f := FileAccess.open(out,FileAccess.WRITE)
	f.store_string(JSON.stringify({"runner":"ft09_b04_runner.gd","checks":results.size(),"failures":fail,"input":"B04 tables + controlled-clock Session fixtures on F01, real main UI","results":results},"  "))
	f.close()
	print("FT09_B04 checks=%d failures=%d" % [results.size(),fail])
	quit(0 if fail == 0 else 1)
