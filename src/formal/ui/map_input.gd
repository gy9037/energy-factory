extends RefCounted
## Map input state machine (FT-01 §8.1; FT-03 checklist §5.3). Pure logic: the view turns real
## events into these calls and the host implements the h_* callbacks. Time comes from `clock`
## (ms) so tests can drive the 350 ms threshold without waiting.
## Interpretations used (proposals, PM to confirm): Q-07 hold time and 6 px may be met in either
## order; Q-06 R keeps the anchor; 6 px is measured in view logical px; wheel does not zoom while a
## device is pressed or previewed (R-05); a click on empty ground clears the selection.

enum { IDLE, PRESS_DEVICE, MOVE_PREVIEW, KEY_MOVE, BUILD, PAN }
const NAMES := ["IDLE", "PRESS_DEVICE", "MOVE_PREVIEW", "KEY_MOVE", "BUILD", "PAN"]
const HOLD_MS := 350
const DRAG_PX := 6.0
const NONE := Vector2i(-1, -1)

var host
var clock: Callable
var st := IDLE
var build_kind := ""
var rot := 0
var anchor := Vector2i.ZERO
var dev := {}  # snapshot {id, kind, x, y, rot} of the device being moved
var press_t := 0
var press_p := Vector2.ZERO
var press_off := Vector2i.ZERO
var pan_last := Vector2.ZERO
var pan_back := IDLE
var pan_button := 0
var space := false


func _init(h) -> void:
	host = h
	clock = Callable(Time, "get_ticks_msec")


func state_name() -> String:
	return NAMES[st]


func _now() -> int:
	return clock.call()


func _snap(d: Dictionary) -> Dictionary:
	return {"id": d["id"], "kind": d["kind"], "x": d["x"], "y": d["y"], "rot": d["rot"]}


func _preview() -> void:
	match st:
		MOVE_PREVIEW, KEY_MOVE:
			host.h_preview({"kind": dev["kind"], "x": anchor.x, "y": anchor.y, "rot": rot, "self_id": dev["id"], "from": dev})
		BUILD:
			host.h_preview({"kind": build_kind, "x": anchor.x, "y": anchor.y, "rot": rot, "self_id": 0})
		_:
			host.h_preview({})


func left_down(p: Vector2) -> void:
	if st == PAN or st == MOVE_PREVIEW or st == PRESS_DEVICE:
		return
	if space:
		_begin_pan(p, MOUSE_BUTTON_LEFT)
		return
	match st:
		IDLE:
			var c: Vector2i = host.h_cell_at(p)
			var id: int = 0 if c == NONE else host.h_occupant(c)
			host.h_select(id)
			if id == 0:
				return
			dev = _snap(host.h_device(id))
			st = PRESS_DEVICE
			press_t = _now()
			press_p = p
			press_off = c - Vector2i(dev["x"], dev["y"])
		BUILD:
			var c: Vector2i = host.h_cell_at(p)
			if c == NONE:
				return
			anchor = c
			_preview()
			host.h_build(build_kind, anchor, rot)
			_preview()


func motion(p: Vector2) -> void:
	match st:
		PAN:
			host.h_pan(p - pan_last)
			pan_last = p
		PRESS_DEVICE:
			_check_hold(p)
		MOVE_PREVIEW:
			var a: Vector2i = host.h_cell_raw(p) - press_off
			if a != anchor:
				anchor = a
				_preview()
		BUILD:
			if host.h_cell_at(p) != NONE:
				var a: Vector2i = host.h_cell_raw(p)
				if a != anchor:
					anchor = a
					_preview()


## Called every frame with the last pointer position, so holding still past 350 ms after
## already moving 6 px still enters the preview.
func tick(p: Vector2) -> void:
	if st == PRESS_DEVICE:
		_check_hold(p)


func _check_hold(p: Vector2) -> void:
	if _now() - press_t < HOLD_MS or p.distance_to(press_p) < DRAG_PX:
		return
	if not host.h_can_edit():
		st = IDLE
		return
	st = MOVE_PREVIEW
	rot = dev["rot"]
	anchor = host.h_cell_raw(p) - press_off
	_preview()


func left_up(p: Vector2) -> void:
	match st:
		PAN:
			if pan_button == MOUSE_BUTTON_LEFT:
				_end_pan()
		PRESS_DEVICE:
			st = IDLE  # click: selection only
		MOVE_PREVIEW:
			motion(p)
			_commit_move()


func _commit_move() -> void:
	var same: bool = anchor == Vector2i(dev["x"], dev["y"]) and rot == dev["rot"]
	var moved := dev
	st = IDLE
	host.h_preview({})
	if same:
		return  # no command, no save, field_rev unchanged
	var r: Dictionary = host.h_move(moved, anchor, rot)
	if not r["ok"]:
		host.h_rejected(r["reasons"])


func middle_down(p: Vector2) -> void:
	if st == IDLE or st == BUILD or st == KEY_MOVE:
		_begin_pan(p, MOUSE_BUTTON_MIDDLE)


func middle_up(_p: Vector2) -> void:
	if st == PAN and pan_button == MOUSE_BUTTON_MIDDLE:
		_end_pan()


func _begin_pan(p: Vector2, b: int) -> void:
	pan_back = st if st == BUILD or st == KEY_MOVE else IDLE
	st = PAN
	pan_last = p
	pan_button = b


func _end_pan() -> void:
	st = pan_back
	pan_button = 0


func right_down() -> void:
	match st:
		MOVE_PREVIEW, KEY_MOVE:
			cancel()
		PRESS_DEVICE:
			st = IDLE


func cancel() -> void:
	if st == MOVE_PREVIEW or st == KEY_MOVE:
		st = IDLE
		host.h_preview({})
		host.h_notice("已取消移动，设备留在原位")


func begin_build(kind: String) -> void:
	if st == MOVE_PREVIEW or st == KEY_MOVE:
		cancel()
	if not host.h_can_edit():
		return
	st = BUILD
	build_kind = kind
	rot = 0
	anchor = host.h_build_start_anchor()
	host.h_select(0)
	_preview()


func end_build() -> void:
	if st == PAN and pan_back == BUILD:
		pan_back = IDLE
	if st == BUILD:
		st = IDLE
	build_kind = ""
	host.h_preview({})
	host.h_build_ended()


func begin_key_move() -> void:
	var sel: int = host.h_selected()
	if st != IDLE or sel == 0 or not host.h_can_edit():
		return
	dev = _snap(host.h_device(sel))
	anchor = Vector2i(dev["x"], dev["y"])
	rot = dev["rot"]
	st = KEY_MOVE
	_preview()


## Returns true if the key was used by the map.
func key(code: int, pressed: bool, echo: bool = false) -> bool:
	if code == KEY_SPACE:
		space = pressed
		return true
	if not pressed:
		return false
	var dir := Vector2i.ZERO
	match code:
		KEY_LEFT:
			dir = Vector2i.LEFT
		KEY_RIGHT:
			dir = Vector2i.RIGHT
		KEY_UP:
			dir = Vector2i.UP
		KEY_DOWN:
			dir = Vector2i.DOWN
	if dir != Vector2i.ZERO:
		if st == KEY_MOVE or st == BUILD:
			anchor += dir
			_preview()
			return true
		return false
	if echo:
		return false
	match code:
		KEY_R:
			if st == MOVE_PREVIEW or st == KEY_MOVE or st == BUILD:
				rot = (rot + 1) % 4
				_preview()
				return true
		KEY_ESCAPE:
			match st:
				MOVE_PREVIEW, KEY_MOVE:
					cancel()
				BUILD:
					end_build()
				IDLE:
					host.h_select(0)
				PRESS_DEVICE:
					st = IDLE
			return true
		KEY_M:
			if st == IDLE and host.h_selected() != 0:
				begin_key_move()
				return true
		KEY_ENTER, KEY_KP_ENTER:
			if st == KEY_MOVE:
				_commit_move()
				return true
			if st == BUILD:
				host.h_build(build_kind, anchor, rot)
				_preview()
				return true
	return false


func focus_lost() -> void:
	space = false
	match st:
		PRESS_DEVICE:
			st = IDLE
		MOVE_PREVIEW, KEY_MOVE:
			cancel()
		PAN:
			_end_pan()


## dir +1 = zoom in. Returns true if the map zoomed.
func wheel(p: Vector2, dir: int) -> bool:
	if st == PRESS_DEVICE or st == MOVE_PREVIEW:
		return false
	return host.h_zoom(p, dir)
