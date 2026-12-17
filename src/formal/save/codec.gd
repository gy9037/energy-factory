extends RefCounted
## Schema 1 codec (FT-02 §3.2, §4.3, §9.2, §9.6; K-01, K-04, K-14). Payload text is JSON with sorted
## keys; devices are stored column-wise {"cols": [...], "rows": [[...]]}. The envelope is
## {"payload": "<text>", "sha256": "<sha256 of that text>"}. Size is checked on the envelope bytes
## before any parse. Decoding never repairs: anything unexpected makes the file invalid.

const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Catalog = preload("res://src/formal/content/catalog.gd")
const Progress = preload("res://src/formal/model/progress.gd")

const MAX_BYTES := 1048576  # U-08: 1 MiB, whole envelope
const DEMO_FORMATS := ["energy-factory-p0", "energy-factory-p1", "energy-factory-p2",
	"energy-factory-p3", "energy-factory-p4"]
const WORLD_KEYS := ["achievements", "bankrupt", "catalog_sha256", "catchup", "coins_uC", "content",
	"devices", "fields", "first_aid_used", "format", "last_report", "layout_txn_log", "next_device_id",
	"next_job", "researched", "round_index", "rp_uRP", "rules", "schema", "seq", "t", "tutorial",
	"wall_consumed_ms"]
const OPTIONAL_WORLD_KEYS := ["claimed_rewards", "onboarding"]
const FIELD_KEYS := ["ach", "auto_maint", "enabled", "expansions_bought", "field_rev", "id", "paused",
	"priority"]


static func payload_text(w: Dictionary) -> String:
	var p := w.duplicate(true)
	var rows: Array = []
	for d in w["devices"]:
		var r: Array = []
		for c in World.COLS:
			r.append(d[c])
		rows.append(r)
	p["devices"] = {"cols": World.COLS.duplicate(), "rows": rows}
	return JSON.stringify(p, "", true)


static func envelope_bytes(w: Dictionary) -> PackedByteArray:
	var txt := payload_text(w)
	return JSON.stringify({"payload": txt, "sha256": txt.sha256_text()}, "", true).to_utf8_buffer()


## Classifies raw file bytes. Returns {kind, world, error} where kind is one of
## valid | invalid | demo | future | mismatch. Only "valid" carries a world.
static func decode(cat, bytes: PackedByteArray) -> Dictionary:
	if bytes.size() > MAX_BYTES:
		return _res("invalid", "超过 1 MiB 上限")
	var env = JSON.parse_string(bytes.get_string_from_utf8())
	if typeof(env) != TYPE_DICTIONARY:
		return _res("invalid", "信封无法解析")
	if env.has("format") and env["format"] in DEMO_FORMATS:
		return _res("demo", "旧 demo 存档")
	# The demo save_store envelope (p0–p4): {"checksum": <sha256>, "payload": "<text>"}, format inside the
	# payload. Classified by that format alone: a demo save is never read, so its checksum is not judged
	# and it is never treated as damaged (FT-02 §1.2). Quiet parse: a non-JSON payload falls through to invalid.
	if env.size() == 2 and typeof(env.get("checksum")) == TYPE_STRING and typeof(env.get("payload")) == TYPE_STRING:
		var dj := JSON.new()
		if dj.parse(env["payload"]) == OK and typeof(dj.data) == TYPE_DICTIONARY \
				and dj.data.get("format") in DEMO_FORMATS:
			return _res("demo", "旧 demo 存档")
	if env.size() != 2 or typeof(env.get("payload")) != TYPE_STRING or typeof(env.get("sha256")) != TYPE_STRING:
		return _res("invalid", "信封结构不符")
	var txt: String = env["payload"]
	if txt.sha256_text() != env["sha256"]:
		return _res("invalid", "信封哈希不符")
	var raw = JSON.parse_string(txt)
	if typeof(raw) != TYPE_DICTIONARY:
		return _res("invalid", "payload 无法解析")
	if raw.get("format") in DEMO_FORMATS:
		return _res("demo", "旧 demo 存档")
	if raw.get("format") != World.FORMAT:
		return _res("invalid", "format 不符")
	# Minimal identity first (FT-02 §1.2): a newer schema or other rules/content is classified
	# before any schema-1 rule runs, because a newer payload may legitimately break them.
	var sch := Dec.json_int(raw.get("schema"))
	if not sch["ok"]:
		return _res("invalid", "schema 不是整数")
	if sch["v"] > World.SCHEMA:
		return _res("future", "存档来自更新版本（schema %d）" % sch["v"])
	if sch["v"] != World.SCHEMA:
		return _res("invalid", "schema 不符")
	if raw.get("rules") != World.RULES or raw.get("content") != Catalog.CONTENT_ID \
			or raw.get("catalog_sha256") != cat.catalog_sha256:
		return _res("mismatch", "规则或内容版本不符")
	# A newer progress sub-version is future before any schema-1 number rule, exactly like schema above:
	# its payload may legitimately contain a number this schema rejects.
	if Progress.future_raw(raw):
		return _res("future", "存档进度来自更新版本（PROGRESS_FUTURE）")
	var lit := _bad_number_literal(txt)
	if lit != "":
		return _res("invalid", "数值不是范围内的整数：" + lit)
	var conv := _ints(raw)
	if not conv["ok"]:
		return _res("invalid", "数值不是整数：" + conv["at"])
	var p: Dictionary = conv["v"]
	# FT-06 progress sub-version, like the schema above: a newer achievements / tutorial / ach is
	# classified future before any v1 or schema-1 rule runs (generation selection keeps the original).
	if Progress.classify(cat, p) == "future":
		return _res("future", "存档进度来自更新版本（PROGRESS_FUTURE）")
	var req_keys: Array = []
	for k in p.keys():
		if k in OPTIONAL_WORLD_KEYS:
			continue
		req_keys.append(k)
	req_keys.sort()
	if req_keys != WORLD_KEYS:
		return _res("invalid", "payload 字段集不符")
	if typeof(p["fields"]) != TYPE_ARRAY:
		return _res("invalid", "fields 不是数组")
	for f in p["fields"]:
		if typeof(f) != TYPE_DICTIONARY:
			return _res("invalid", "field 记录类型不符")
		var fk: Array = f.keys()
		fk.sort()
		if fk != FIELD_KEYS:
			return _res("invalid", "field 记录字段集不符")
	for k in ["researched", "layout_txn_log"]:
		if typeof(p[k]) != TYPE_ARRAY:
			return _res("invalid", k + " 不是数组")
	var dv = p["devices"]
	if typeof(dv) != TYPE_DICTIONARY or dv.size() != 2 or dv.get("cols") != World.COLS \
			or typeof(dv.get("rows")) != TYPE_ARRAY:
		return _res("invalid", "设备列名表不符")
	var devs: Array = []
	for r in dv["rows"]:
		if typeof(r) != TYPE_ARRAY or r.size() != World.COLS.size():
			return _res("invalid", "设备行长度不符")
		var d := {}
		for i in World.COLS.size():
			d[World.COLS[i]] = r[i]
		devs.append(d)
	p["devices"] = devs
	var bad := World.validate(cat, p)
	if not bad.is_empty():
		return _res("invalid", "不变量：" + str(bad[0]))
	return {"kind": "valid", "world": p, "error": ""}


static func _res(kind: String, err: String) -> Dictionary:
	return {"kind": kind, "world": null, "error": err}


## Schema 1 writes every number as a plain integer literal. The parser turns numbers into floats,
## which would silently round e.g. 9007199254740990.6 or 9007199254740993, so the literals are
## checked on the text: no fraction, exponent or leading zero, |v| <= 2^53 - 1 (K-04, §10.1 item 1).
## Returns the first offending literal, or "".
static func _bad_number_literal(txt: String) -> String:
	var strings := RegEx.create_from_string("\"(?:[^\"\\\\]++|\\\\.)*+\"")
	var numbers := RegEx.create_from_string("-?[0-9][-+.eE0-9]*")
	for m in numbers.search_all(strings.sub(txt, "\"\"", true)):
		var tok := m.get_string()
		var digits := tok.trim_prefix("-")
		var ok := digits.length() <= 16 and (digits == "0" or not digits.begins_with("0"))
		for ch in digits:
			if ch < "0" or ch > "9":
				ok = false
		if not ok or digits.to_int() > Dec.MAX_JSON_INT:
			return tok
	return ""


## JSON numbers arrive as float: every number must be an integer within ±(2^53 - 1) (K-04, K-19).
static func _ints(v, at: String = "$") -> Dictionary:
	match typeof(v):
		TYPE_FLOAT, TYPE_INT:
			var r := Dec.json_int(v)
			return {"ok": r["ok"], "v": r["v"], "at": at}
		TYPE_ARRAY:
			var out: Array = []
			for i in v.size():
				var r := _ints(v[i], "%s[%d]" % [at, i])
				if not r["ok"]:
					return r
				out.append(r["v"])
			return {"ok": true, "v": out, "at": at}
		TYPE_DICTIONARY:
			var out := {}
			for k in v:
				var r := _ints(v[k], at + "." + str(k))
				if not r["ok"]:
					return r
				out[k] = r["v"]
			return {"ok": true, "v": out, "at": at}
	return {"ok": true, "v": v, "at": at}
