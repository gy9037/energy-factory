class_name OfflineSaveStore
extends RefCounted

const Sim = preload("res://src/simulation.gd")
const MAX_BYTES: int = 65536
var directory: String
var revision: int = 0
var anchor: int = 0
var writable: bool = true
var failure_stage: String = "" # Test injection, never enabled by UI.
var state_validator: Callable = Sim.is_valid
var format_name: String = "energy-factory-p0"
var schema_version: int = 1
var rules_version: String = "p0"
var report: Dictionary = {}
var last_error: String = ""

func _init(location: String = "user://") -> void:
	directory = ProjectSettings.globalize_path(location)

func path_for(name: String) -> String:
	return directory.path_join(name)

func decode_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"status": "absent"}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > MAX_BYTES:
		return {"status": "invalid"}
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		return {"status": "invalid"}
	var outer: Variant = parser.data
	if not outer is Dictionary or not outer.get("payload") is String:
		return {"status": "invalid"}
	var text: String = outer.payload
	if outer.get("checksum", "") != text.sha256_text():
		return {"status": "invalid"}
	if parser.parse(text) != OK:
		return {"status": "invalid"}
	var payload: Variant = parser.data
	if not payload is Dictionary or payload.get("format") != format_name:
		return {"status": "invalid"}
	if payload.get("schema") != schema_version:
		return {"status": "unsupported"}
	if payload.get("rules") != rules_version:
		return {"status": "unsupported"}
	for key in ["revision", "utc_anchor"]:
		if not payload.has(key) or not (payload[key] is float or payload[key] is int):
			return {"status": "invalid"}
		var value: float = float(payload[key])
		if not is_finite(value) or value < 0 or value > 9_000_000_000_000 or value != floor(value):
			return {"status": "invalid"}
	if not payload.get("report") is Dictionary or not state_validator.call(payload.get("state")):
		return {"status": "invalid"}
	return {"status": "valid", "payload": payload}

func load_state() -> Dictionary:
	var primary := decode_file(path_for("save.json"))
	var backup := decode_file(path_for("backup.json"))
	# Never silently overwrite a future-version slot with an older valid backup.
	if primary.status == "unsupported" or backup.status == "unsupported":
		writable = false
		return {"status": "blocked", "message": "Unsupported save version. Original files preserved."}
	var selected := primary
	var recovered := false
	if primary.status != "valid" and backup.status == "valid":
		selected = backup
		recovered = true
	if selected.status == "valid":
		revision = int(selected.payload.revision)
		anchor = int(selected.payload.utc_anchor)
		report = selected.payload.get("report", {})
		return {"status": "loaded", "state": selected.payload.state, "recovered": recovered, "report": report}
	if primary.status == "absent" and backup.status == "absent":
		return {"status": "new", "state": Sim.initial()}
	writable = false
	return {"status": "blocked", "message": "No valid save. Files preserved; no automatic reset."}

func commit(state: Dictionary, utc_boundary: int) -> Dictionary:
	if not writable or not state_validator.call(state) or utc_boundary < anchor:
		last_error = "Save blocked or clock moved backwards."
		return {"ok": false, "message": last_error}
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		return {"ok": false, "message": "Cannot create save directory."}
	var payload := {"format": format_name, "schema": schema_version, "rules": rules_version, "revision": revision + 1, "utc_anchor": utc_boundary, "state": state.duplicate(true), "report": report.duplicate(true)}
	var text := JSON.stringify(payload, "", true)
	var encoded := JSON.stringify({"payload": text, "checksum": text.sha256_text()})
	if failure_stage == "write":
		last_error = "Injected write failure."
		return {"ok": false, "message": "Injected write failure."}
	var pending := path_for("pending.json")
	var file := FileAccess.open(pending, FileAccess.WRITE)
	if file == null:
		last_error = "Cannot write save."
		return {"ok": false, "message": "Cannot write save."}
	file.store_string(encoded)
	file.flush()
	file.close()
	if failure_stage == "verify" or decode_file(pending).status != "valid":
		last_error = "Save readback failed."
		return {"ok": false, "message": "Save readback failed."}
	if failure_stage == "replace":
		last_error = "Injected replacement failure."
		return {"ok": false, "message": "Injected replacement failure."}
	var primary := path_for("save.json")
	var backup := path_for("backup.json")
	if FileAccess.file_exists(primary) and decode_file(primary).status == "valid":
		var copy_error := DirAccess.copy_absolute(primary, path_for("backup.pending"))
		if copy_error != OK or DirAccess.rename_absolute(path_for("backup.pending"), backup) != OK:
			return {"ok": false, "message": "Could not preserve previous revision."}
	if DirAccess.rename_absolute(pending, primary) != OK:
		last_error = "Atomic save replacement failed."
		return {"ok": false, "message": "Atomic save replacement failed."}
	if failure_stage == "postrename_readback" or decode_file(primary).status != "valid":
		writable = false
		last_error = "Commit outcome uncertain; restart to recover."
		return {"ok": false, "message": "Commit outcome uncertain; restart to recover."}
	revision += 1
	anchor = utc_boundary
	last_error = ""
	return {"ok": true, "revision": revision, "utc_anchor": anchor}

func export_bytes() -> PackedByteArray:
	var primary := path_for("save.json")
	if not FileAccess.file_exists(primary): return PackedByteArray()
	var file := FileAccess.open(primary, FileAccess.READ)
	return file.get_buffer(file.get_length()) if file != null else PackedByteArray()

func validate_import_bytes(bytes: PackedByteArray) -> Dictionary:
	if bytes.is_empty() or bytes.size() > MAX_BYTES: return {"ok": false, "message": "导入文件为空或过大"}
	var text := bytes.get_string_from_utf8()
	var parser := JSON.new()
	if parser.parse(text) != OK: return {"ok": false, "message": "导入JSON无效"}
	var outer: Variant = parser.data
	if not outer is Dictionary or not outer.has("payload") or not outer.has("checksum"): return {"ok": false, "message": "导入包结构无效"}
	if outer.payload is not String or outer.checksum != outer.payload.sha256_text(): return {"ok": false, "message": "导入校验和错误"}
	if parser.parse(outer.payload) != OK: return {"ok": false, "message": "导入payload无效"}
	var payload: Variant = parser.data
	if not payload is Dictionary or payload.get("format") != format_name or payload.get("rules") != rules_version: return {"ok": false, "message": "导入格式或规则版本不支持"}
	if payload.get("schema") != schema_version: return {"ok": false, "message": "导入存档版本不支持"}
	for key in ["revision","utc_anchor"]:
		var v:Variant=payload.get(key)
		if not (v is int or v is float) or not is_finite(float(v)) or v<0 or v>9000000000000 or v!=floor(float(v)):return {"ok":false,"message":"导入时间或版本序号非法"}
	if not payload.get("report") is Dictionary or not state_validator.call(payload.get("state")): return {"ok": false, "message": "导入状态校验失败"}
	return {"ok": true, "payload": payload}

func import_bytes(bytes: PackedByteArray, new_anchor: int) -> Dictionary:
	var checked := validate_import_bytes(bytes)
	if not checked.ok or new_anchor < anchor: return {"ok": false, "message": checked.get("message", "导入失败")}
	report = {"kind": "import", "processed_seconds": 0, "message": "导入不补算文件年代"}
	var payload: Dictionary = checked.payload
	return commit(payload.state, new_anchor)
