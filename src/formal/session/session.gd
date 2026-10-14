extends RefCounted
## Session: the only path from player intent to the world (FT-02 §7, §9.5; K-11, K-15, U-13).
## Every command runs on a candidate copy, is fully validated, committed as a new generation,
## and only then swapped in. A failed commit enters HALTED: no swap, every command refused,
## the candidate is kept fixed for retry(). FT-03 has no tick; tick hooks belong to FT-04.

signal changed

const Catalog = preload("res://src/formal/content/catalog.gd")
const SaveRoot = preload("res://src/formal/save/save_root.gd")
const WorldStore = preload("res://src/formal/save/world_store.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")

## state: boot | error | blocked | readonly | ready | halted
var state := "boot"
var message := ""
var notes: Array = []
var cat = null
var store = null
var root := ""
var root_mode := ""
var world: Dictionary = {}
var pending: Dictionary = {}
var last_saved_seq := 0
## true when another writer holds the lock (readonly, or new-save blocked); takeover() applies.
var lock_conflict := false


func start(args: PackedStringArray, content_dir: String = Catalog.DEFAULT_DIR) -> void:
	var lr: Dictionary = Catalog.load_dir(content_dir)
	if not lr["ok"]:
		# Fail closed before the save root is even resolved.
		_to("error", "内容校验失败：%s：%s" % [lr["error_file"], lr["error"]])
		return
	cat = lr["catalog"]
	var rr := SaveRoot.resolve(args)
	if not rr["ok"]:
		_to("error", "存档目录无效：" + rr["error"])
		return
	root = rr["root"]
	root_mode = rr["mode"]
	store = WorldStore.new(cat, root)
	var o: Dictionary = store.open()
	notes = o["notes"]
	lock_conflict = not store.locked and store.ro_reason == ""
	match o["status"]:
		"new":
			if o["readonly"]:
				_to("blocked", "无法创建新档：" + store.ro_reason if store.ro_reason != "" \
					else "存档目录被另一个窗口占用，无法创建新档")
				return
			var w := World.new_world(cat, WorldStore._now_ms())
			var c: Dictionary = store.commit(w)
			if not c["ok"]:
				if store.ro_reason != "":
					_to("blocked", "无法创建新档：" + store.ro_reason)
					return
				pending = w
				_to("halted", "保存故障：" + c["error"])
				return
			world = c["world"]
			last_saved_seq = c["seq"]
			_to("ready", "新档已创建")
		"loaded", "recovered":
			world = o["world"]
			last_saved_seq = world["seq"]
			if o["readonly"]:
				_to("readonly", "只读：" + store.ro_reason if store.ro_reason != "" \
					else "只读：另一个窗口可能正在使用此存档")
			else:
				_to("ready", "已从上一份存档恢复" if o["status"] == "recovered" else "已加载存档")
		"blocked_future":
			_to("blocked", "存档来自更新版本，原文件已保留")
		"blocked_mismatch":
			_to("blocked", "存档的规则或内容版本不符，原文件已保留")
		_:
			_to("blocked", "存档全部无效，原文件全部保留")


func _to(s: String, msg: String) -> void:
	state = s
	message = msg
	changed.emit()


static func _r(code: String, arg = null) -> Dictionary:
	return {"code": code, "arg": arg}


## cmd: "build" [fid, kind, x, y, rot] | "move" [id, fx, fy, frot, tx, ty, trot] | "buy_expansion" [fid, eid]
## Returns {ok, reasons}.
func submit(cmd: String, a: Array) -> Dictionary:
	if state == "halted":
		return {"ok": false, "reasons": [_r("HALTED")]}
	if state != "ready":
		return {"ok": false, "reasons": [_r("READ_ONLY")]}
	var res: Dictionary
	match cmd:
		"build":
			res = Commands.build(cat, world, a[0], a[1], a[2], a[3], a[4])
		"move":
			res = Commands.move(cat, world, a[0], a[1], a[2], a[3], a[4], a[5], a[6])
		"buy_expansion":
			res = Commands.buy_expansion(cat, world, a[0], a[1])
		_:
			return {"ok": false, "reasons": [_r("UNKNOWN_COMMAND", cmd)]}
	if not res["ok"]:
		return {"ok": false, "reasons": res["reasons"]}
	var bad := World.validate(cat, res["world"])
	if not bad.is_empty():
		pending = {}
		_to("halted", "内部校验失败：" + str(bad[0]))
		return {"ok": false, "reasons": [_r("INVARIANT", str(bad[0]))]}
	return _commit(res["world"])


## A store that turned read-only during the commit (link found, seq bound reached) puts the
## session in "readonly": nothing more can be saved, so there is nothing to retry.
func _commit(w: Dictionary) -> Dictionary:
	var c: Dictionary = store.commit(w)
	if not c["ok"]:
		if store.ro_reason != "":
			pending = {}
			_to("readonly", "只读：" + store.ro_reason)
			return {"ok": false, "reasons": [_r("SAVE_FAILED", c["error"])]}
		pending = w
		_to("halted", "保存故障：" + c["error"])
		return {"ok": false, "reasons": [_r("SAVE_FAILED", c["error"])]}
	pending = {}
	world = c["world"]
	last_saved_seq = c["seq"]
	if store.ro_reason != "":
		_to("readonly", "已保存（第 %d 代）；只读：%s" % [c["seq"], store.ro_reason])
	else:
		_to("ready", "已保存（第 %d 代）" % c["seq"])
	return {"ok": true, "reasons": []}


## Retry the fixed candidate after a save fault. Only the seq changes (FT-02 §9.2).
func retry() -> Dictionary:
	if state != "halted" or pending.is_empty():
		return {"ok": false, "reasons": [_r("NOTHING_TO_RETRY")]}
	return _commit(pending)


## Explicit takeover of a stale writer lock, then reopen.
func takeover(args: PackedStringArray) -> void:
	if store == null or not lock_conflict or state != "readonly" and state != "blocked":
		return
	store.takeover()
	start(args)


func shutdown() -> void:
	if store != null:
		store.close()
