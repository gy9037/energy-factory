extends SceneTree
## FT-02 proposal probe (non-shipping; docs/* is excluded from export).
## Checks JSON integer round-trip, var_to_bytes int64, decimal-string int64, SHA-256 and time APIs.
##   Godot --headless --path <tmp project> --script ft02_godot_probe.gd

func _init() -> void:
	var big := 9007199254740993
	var s := JSON.stringify({"v": big, "w": 123})
	print("stringify=", s)
	var back = JSON.parse_string(s)
	print("parsed v type=", typeof(back["v"]), " value=", back["v"], " exact=", int(back["v"]) == big)
	print("parsed w type=", typeof(back["w"]), " TYPE_INT=", TYPE_INT, " TYPE_FLOAT=", TYPE_FLOAT)
	var dec = JSON.parse_string("{\"x\": \"1.30\", \"y\": 0.9}")
	print("string kept=", dec["x"], " float=", dec["y"], " typeof y=", typeof(dec["y"]))
	var b := var_to_bytes({"v": big})
	print("var_to_bytes exact=", int(bytes_to_var(b)["v"]) == big)
	var bs := "9007199254740993"
	print("to_int exact=", bs.to_int() == big, " roundtrip=", str(bs.to_int()) == bs, " is_valid_int=", bs.is_valid_int())
	print("to_int int64max=", "9223372036854775807".to_int(), " overflow=", "9223372036854775808".to_int(), " junk=", "12a".to_int(), " junk_valid=", "12a".is_valid_int(), " plus_valid=", "+5".is_valid_int())
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update("abc".to_utf8_buffer())
	print("sha256(abc)=", h.finish().hex_encode())
	print("ticks_usec=", Time.get_ticks_usec(), " unix=", Time.get_unix_time_from_system())
	quit(0)
