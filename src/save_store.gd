class_name FactorySaveStore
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
	for key in ["revision", "utc_anchor"]:
		if not payload.has(key) or not (payload[key] is float or payload[key] is int):
			return {"status": "invalid"}
		var value: float = float(payload[key])
		if not is_finite(value) or value < 0 or value > 9_000_000_000_000 or value != floor(value):
			return {"status": "invalid"}
	if not state_validator.call(payload.get("state")):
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
		return {"status": "loaded", "state": selected.payload.state, "recovered": recovered}
	if primary.status == "absent" and backup.status == "absent":
		return {"status": "new", "state": Sim.initial()}
	writable = false
	return {"status": "blocked", "message": "No valid save. Files preserved; no automatic reset."}

func commit(state: Dictionary, utc_boundary: int) -> Dictionary:
	if not writable or not state_validator.call(state) or utc_boundary < anchor:
		return {"ok": false, "message": "Save blocked or clock moved backwards."}
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		return {"ok": false, "message": "Cannot create save directory."}
	var payload := {"format": format_name, "schema": schema_version, "revision": revision + 1, "utc_anchor": utc_boundary, "state": state.duplicate(true)}
	var text := JSON.stringify(payload, "", true)
	var encoded := JSON.stringify({"payload": text, "checksum": text.sha256_text()})
	if failure_stage == "write":
		return {"ok": false, "message": "Injected write failure."}
	var pending := path_for("pending.json")
	var file := FileAccess.open(pending, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "message": "Cannot write save."}
	file.store_string(encoded)
	file.flush()
	file.close()
	if failure_stage == "verify" or decode_file(pending).status != "valid":
		return {"ok": false, "message": "Save readback failed."}
	if failure_stage == "replace":
		return {"ok": false, "message": "Injected replacement failure."}
	var primary := path_for("save.json")
	var backup := path_for("backup.json")
	if FileAccess.file_exists(primary) and decode_file(primary).status == "valid":
		var copy_error := DirAccess.copy_absolute(primary, path_for("backup.pending"))
		if copy_error != OK or DirAccess.rename_absolute(path_for("backup.pending"), backup) != OK:
			return {"ok": false, "message": "Could not preserve previous revision."}
	if DirAccess.rename_absolute(pending, primary) != OK:
		return {"ok": false, "message": "Atomic save replacement failed."}
	if failure_stage == "postrename_readback" or decode_file(primary).status != "valid":
		writable = false
		return {"ok": false, "message": "Commit outcome uncertain; restart to recover."}
	revision += 1
	anchor = utc_boundary
	return {"ok": true, "revision": revision, "utc_anchor": anchor}
