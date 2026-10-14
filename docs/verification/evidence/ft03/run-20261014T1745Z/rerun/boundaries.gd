extends SceneTree

const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Session = preload("res://src/formal/session/session.gd")

func _initialize() -> void:
	var label := "boundary-source"
	if "--boundary-package" in OS.get_cmdline_user_args():
		label = "boundary-package"
	var root := "/private/tmp/ft03-fixrerun-20261015T0200/".path_join(label)
	var data := root.path_join("generation-case")
	DirAccess.make_dir_recursive_absolute(data)
	var cat = Catalog.load_dir()["catalog"]
	var w := World.new_world(cat, 0)
	var report := {"json_int_2pow53":Dec.json_int(9007199254740992)}
	w["t"] = 9007199254740993
	var bytes := Codec.envelope_bytes(w)
	var decoded := Codec.decode(cat, bytes)
	report["unsafe_t_roundtrip"] = {"input_t":str(w["t"]),"codec_kind":decoded["kind"],"decoded_t":str((decoded.get("world") if decoded.get("world") != null else {}).get("t")),"decode_keys":Array(decoded.keys())}
	w = World.new_world(cat, 0)
	w["seq"] = 1000000000000000
	bytes = Codec.envelope_bytes(w)
	decoded = Codec.decode(cat,bytes)
	var path := data.path_join("world-1000000000000000.json")
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_buffer(bytes)
	f.close()
	var s = Session.new()
	s.start(PackedStringArray(["--verification-dir="+data]))
	report["sixteen_digit_generation"] = {"codec_kind":decoded["kind"],"session_state":s.state,"message":s.message,"loaded_seq":str(s.world.get("seq")),"seq_hw":str(s.store.seq_hw),"files":Array(DirAccess.get_files_at(data)),"original_unchanged":FileAccess.get_file_as_bytes(path)==bytes}
	s.shutdown()
	f = FileAccess.open(root.path_join("result.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(report," ",true))
	f.close()
	print("INDEPENDENT_BOUNDARIES "+JSON.stringify(report))
	quit()
