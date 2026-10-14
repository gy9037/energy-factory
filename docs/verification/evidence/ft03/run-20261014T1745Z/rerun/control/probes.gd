extends SceneTree

const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Session = preload("res://src/formal/session/session.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Store = preload("res://src/formal/save/world_store.gd")

func write_bytes(p: String, b: PackedByteArray) -> void:
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_buffer(b)
	f.close()

func link(src: String, dst: String) -> int:
	return OS.execute("/bin/ln", PackedStringArray(["-s", src, dst]))

func _initialize() -> void:
	var base := "/private/tmp/ft03-fixrerun-20261015T0200/control/probe-data"
	var result_path := "/private/tmp/ft03-fixrerun-20261015T0200/control/probe-results.json"
	if "--package-probe" in OS.get_cmdline_user_args():
		base = "/private/tmp/ft03-fixrerun-20261015T0200/control/package-probe-data"
		result_path = "/private/tmp/ft03-fixrerun-20261015T0200/control/package-probe-results.json"
	DirAccess.make_dir_recursive_absolute(base)
	var cat = Catalog.load_dir()["catalog"]
	var report := {}
	# Hash-correct persisted jobs must be relation-checked, even before tick implementation.
	var w := World.new_world(cat, 0)
	w["catchup"] = {"start_t":0,"target_t":86400,"start_anchor_ms":0,"trunc_ms":0}
	var decode := Codec.decode(cat, Codec.envelope_bytes(w))
	report["incomplete_catchup"] = {"world_problems":World.validate(cat,w),"codec_kind":decode["kind"],"catchup":w["catchup"]}
	w["catchup"] = {"job":1,"start_t":0,"target_t":86400,"start_anchor_ms":0,"trunc_ms":0,"credit_ms":1000,"wall0_ms":1000,"rep_ticks":0,"rep_coins":"0"}
	w["next_job"] = 2
	report["credit_target_mismatch"] = {"world_problems":World.validate(cat,w),"codec_kind":Codec.decode(cat,Codec.envelope_bytes(w))["kind"]}
	# Non-narrowed valid schema ID becomes negative/empty in the derived int32 occupancy.
	var ids := []
	for id in [2147483648,4294967296]:
		w = World.new_world(cat,0)
		w["devices"].append(World.new_device(cat,id,"G1","F01",2,2,0))
		w["next_device_id"] = id+1
		ids.append({"id":id,"world_problems":World.validate(cat,w),"codec_kind":Codec.decode(cat,Codec.envelope_bytes(w))["kind"],
			"occupant":World.occupant(cat,w,"F01",2,2),"placement_reasons":Commands.placement_reasons(cat,w,"F01","C1",2,2,0),
			"self_move_reasons":Commands.move(cat,w,id,2,2,0,2,3,0)["reasons"]})
	report["id_narrowing"] = ids
	# Root-internal pre-existing links, entirely within artificial temporary directories.
	var root1 := base.path_join("link-read-root")
	var outside1 := base.path_join("link-read-outside")
	DirAccess.make_dir_recursive_absolute(root1)
	DirAccess.make_dir_recursive_absolute(outside1)
	w = World.new_world(cat,0)
	write_bytes(outside1.path_join("valid.json"),Codec.envelope_bytes(w))
	var lrc := link(outside1.path_join("valid.json"),root1.path_join("world-1.json"))
	var s = Session.new()
	s.start(PackedStringArray(["--verification-dir="+root1]))
	report["root_file_link"] = {"link_exit":lrc,"state":s.state,"message":s.message,"world_seq":s.world.get("seq"),"locked":s.store.locked}
	s.shutdown()
	var root2 := base.path_join("quarantine-root")
	var outside2 := base.path_join("quarantine-outside")
	DirAccess.make_dir_recursive_absolute(root2)
	DirAccess.make_dir_recursive_absolute(outside2)
	write_bytes(root2.path_join("world-1.json"),Codec.envelope_bytes(w))
	write_bytes(root2.path_join("world-2.json"),"{}".to_utf8_buffer())
	lrc = link(outside2,root2.path_join("quarantine"))
	s = Session.new()
	s.start(PackedStringArray(["--verification-dir="+root2]))
	report["quarantine_dir_link"] = {"link_exit":lrc,"state":s.state,"notes":s.notes,"outside_files":Array(DirAccess.get_files_at(outside2)),"locked":s.store.locked}
	s.shutdown()
	# New schema may legitimately add fractional data: classify it before current numeric codec.
	var root3 := base.path_join("future-schema-root")
	DirAccess.make_dir_recursive_absolute(root3)
	w = World.new_world(cat,0)
	write_bytes(root3.path_join("world-1.json"),Codec.envelope_bytes(w))
	w["seq"] = 2
	w["schema"] = 2
	w["new_ratio"] = 0.5
	var bytes := Codec.envelope_bytes(w)
	decode = Codec.decode(cat,bytes)
	write_bytes(root3.path_join("world-2.json"),bytes)
	s = Session.new()
	s.start(PackedStringArray(["--verification-dir="+root3]))
	var apply := s.submit("build",["F01","C1",3,3,0])
	report["future_schema_with_fraction"] = {"codec_kind":decode["kind"],"codec_error":decode["error"],"state_after_open":s.state,
		"notes":s.notes,"build_accepted":apply["ok"],"root_files":Array(DirAccess.get_files_at(root3)),"quarantined":Array(DirAccess.get_files_at(root3.path_join("quarantine")))}
	s.shutdown()
	# Actual fail-closed content mutation: no save directory may be created by the app.
	var bad_content := base.path_join("bad-content")
	DirAccess.make_dir_recursive_absolute(bad_content)
	for n in Catalog.FILE_SHA.keys():
		write_bytes(bad_content.path_join(n),FileAccess.get_file_as_bytes(Catalog.DEFAULT_DIR.path_join(n)))
	var b := FileAccess.get_file_as_bytes(bad_content.path_join("buildings.json"))
	b.append(32)
	write_bytes(bad_content.path_join("buildings.json"),b)
	var error_save := base.path_join("must-not-exist")
	s = Session.new()
	s.start(PackedStringArray(["--verification-dir="+error_save]),bad_content)
	report["fail_closed_content"] = {"state":s.state,"message":s.message,"save_created":DirAccess.dir_exists_absolute(error_save)}
	s.shutdown()
	write_bytes(result_path,JSON.stringify(report," ",true).to_utf8_buffer())
	print("INDEPENDENT_PROBES "+JSON.stringify(report))
	quit()
