extends RefCounted
## Map input state machine (FT-01 §8.1; FT-03 checklist §5.3). Pure logic: the view turns real
## events into these calls and the host implements the h_* callbacks. Time comes from `clock`
## (ms) so tests can drive the 350 ms threshold without waiting.
## Interpretations (L-09): hold time and 6 px may be met in either order; R keeps the anchor; 6 px
## is measured in view logical px; wheel does not zoom while a device is pressed or previewed (R-05);
## a click on empty ground clears the selection; a release off the map returns the device (no command).
## Keyboard grid cursor (L-08): while the map has focus, arrows move `cursor` one cell (clamped to the
## field), Enter selects the occupant (the whole machine, from any of its cells) or clears on empty
## ground, M moves the selection. The cursor is drawn after keyboard use and hidden by a mouse press.
## While placing, arrows keep the anchor on a field cell, so the preview can always be brought into
## view; the host keeps the keyboard focus on screen (h_follow). Tab is not a map key.

enum { IDLE, PRESS_DEVICE, MOVE_PREVIEW, KEY_MOVE, BUILD, PAN, PRESS_GROUND }
const NAMES := ["IDLE", "PRESS_DEVICE", "MOVE_PREVIEW", "KEY_MOVE", "BUILD", "PAN", "PRESS_GROUND"]
const HOLD_MS := 350
const DRAG_PX := 6.0
const NONE := Vector2i(-1, -1)

var host
var clock: Callable
var st := IDLE
var build_kind := ""
var build_paused := false  # UI intent only: no preview, placement or queued input while recovering.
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
var cursor := NONE  # keyboard grid cursor; NONE until first placed (the host shows the view centre)
var cursor_back := NONE  # cursor before a keyboard move, restored when the move does not happen
var cursor_rides := false  # the cursor was on the machine being key-moved, so it travels with it
var cursor_shown := false  # last map use was the keyboard: the host draws the cursor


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
	if build_paused:
		host.h_preview({})
		return
	match st:
		MOVE_PREVIEW, KEY_MOVE:
			host.h_preview({"kind": dev["kind"], "x": anchor.x, "y": anchor.y, "rot": rot, "self_id": dev["id"], "from": dev})
		BUILD:
			host.h_preview({"kind": build_kind, "x": anchor.x, "y": anchor.y, "rot": rot, "self_id": 0})
		_:
			host.h_preview({})


func left_down(p: Vector2) -> void:
	if build_paused:
		return
	if st == PAN or st == MOVE_PREVIEW or st == PRESS_DEVICE:
		return
	cursor_shown = false
	if space:
		_begin_pan(p, MOUSE_BUTTON_LEFT)
		return
	match st:
		IDLE:
			var c: Vector2i = host.h_cell_at(p)
			var id: int = 0 if c == NONE else host.h_occupant(c)
			if c != NONE:
				cursor = c
			if id == 0 and c != NONE:
				press_p = p
				st = PRESS_GROUND
				return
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
			cursor = c
			_preview()
			host.h_build(build_kind, anchor, rot)
			_preview()


func motion(p: Vector2) -> void:
	if build_paused:
		return
	if st == PRESS_GROUND and p.distance_to(press_p) > DRAG_PX:
		_begin_pan(press_p, MOUSE_BUTTON_LEFT)
	match st:
		PAN:
			host.h_pan(p - pan_last)
			pan_last = p
		PRESS_DEVICE:
			_check_hold(p)
		MOVE_PREVIEW:
			var c: Vector2i = host.h_cell_at(p)
			if c == NONE:
				return  # off the map (headers, outside the view or the field): the preview stays
			var a: Vector2i = c - press_off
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
	# Pointer off the map when the hold completes: the preview starts at the device's own place.
	var c: Vector2i = host.h_cell_at(p)
	anchor = Vector2i(dev["x"], dev["y"]) if c == NONE else c - press_off
	_preview()


func left_up(p: Vector2) -> void:
	match st:
		PRESS_GROUND:
			st = IDLE
			host.h_select(0)
		PAN:
			if pan_button == MOUSE_BUTTON_LEFT:
				_end_pan()
		PRESS_DEVICE:
			st = IDLE  # click: selection only
		MOVE_PREVIEW:
			var c: Vector2i = host.h_cell_at(p)
			if c == NONE:
				cancel("在地图外松开，已取消移动，设备留在原位")
				return
			motion(p)
			if _commit_move():
				cursor = c


## Returns true if the device moved.
func _commit_move() -> bool:
	var same: bool = anchor == Vector2i(dev["x"], dev["y"]) and rot == dev["rot"]
	var moved := dev
	st = IDLE
	host.h_preview({})
	if same:
		return false  # no command, no save, field_rev unchanged
	var r: Dictionary = host.h_move(moved, anchor, rot)
	if not r["ok"]:
		host.h_rejected(r["reasons"])
	return r["ok"]


func middle_down(p: Vector2) -> void:
	if build_paused:
		return
	if st in [IDLE, PRESS_GROUND, BUILD, KEY_MOVE]:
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
		BUILD:
			end_build()
		MOVE_PREVIEW, KEY_MOVE:
			cancel()
		PRESS_DEVICE, PRESS_GROUND:
			st = IDLE


func cancel(why := "已取消移动，设备留在原位") -> void:
	if st == MOVE_PREVIEW or st == KEY_MOVE:
		if st == KEY_MOVE:
			cursor = cursor_back
		st = IDLE
		host.h_preview({})
		host.h_notice(why)


func begin_build(kind: String) -> void:
	# A new choice supersedes an old suspended intent even when editing is still unavailable.
	if build_paused:
		end_build()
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
	build_paused = false
	if st == PAN and pan_back == BUILD:
		pan_back = IDLE
	if st == BUILD:
		st = IDLE
	build_kind = ""
	host.h_preview({})
	host.h_build_ended()


func pause_build() -> void:
	# Release PAN/held modifiers; retain only the BUILD kind, anchor and orientation.
	focus_lost()
	if st == BUILD:
		build_paused = true
		_preview()


func resume_build() -> void:
	if not build_paused or st != BUILD or not host.h_can_edit():
		return
	build_paused = false
	_preview()  # The host recomputes conditions from the latest world; never submit a command.


func begin_key_move() -> void:
	var sel: int = host.h_selected()
	if st != IDLE or sel == 0 or not host.h_can_edit():
		return
	dev = _snap(host.h_device(sel))
	anchor = Vector2i(dev["x"], dev["y"])
	rot = dev["rot"]
	cursor_back = cursor
	cursor_rides = cursor != NONE and host.h_occupant(cursor) == sel
	st = KEY_MOVE
	_preview()
	host.h_follow()


## Returns true if the key was used by the map.
func key(code: int, pressed: bool, echo: bool = false) -> bool:
	if build_paused:
		if pressed and not echo and code == KEY_ESCAPE:
			end_build()
		return code in [KEY_ESCAPE, KEY_SPACE, KEY_R, KEY_ENTER, KEY_KP_ENTER, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]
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
		return _arrow(dir)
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
				PRESS_DEVICE, PRESS_GROUND:
					st = IDLE
			return true
		KEY_M:
			if st == IDLE and host.h_selected() != 0:
				begin_key_move()
				return true
		KEY_ENTER, KEY_KP_ENTER:
			if st == KEY_MOVE:
				cursor = host.h_cursor_clamp(cursor) if _commit_move() and cursor_rides else cursor_back
				return true
			if st == BUILD:
				host.h_build(build_kind, anchor, rot)
				_preview()
				return true
			if st == IDLE and host.h_cursor_ok():
				cursor = host.h_cursor_clamp(cursor)
				cursor_shown = true
				host.h_select(host.h_occupant(cursor))
				host.h_follow()
				return true
	return false


## Arrow keys. Placing (key move / build): the anchor moves one cell but stays on a field cell (a
## footprint may still reach past the right / bottom edge, and the preview says why that is illegal);
## the cursor travels along. Otherwise, while the map has focus, the cursor moves one cell inside the
## field (with no cursor yet, the first press only places it at the view centre); during a press or
## drag the key is swallowed so it cannot move UI focus away (which would cancel the drag).
func _arrow(dir: Vector2i) -> bool:
	if st == PAN and pan_back != IDLE:
		return true
	if st == KEY_MOVE or st == BUILD:
		var a: Vector2i = host.h_cursor_clamp(anchor + dir)
		if st == BUILD:
			cursor = a
		elif cursor_rides:
			cursor += a - anchor
		anchor = a
		cursor_shown = true
		_preview()
		host.h_follow()
		return true
	if not host.h_cursor_ok():
		return false
	if st == IDLE:
		cursor = host.h_cursor_clamp(cursor if cursor == NONE else cursor + dir)
		cursor_shown = true
		host.h_follow()
	return true


func focus_lost() -> void:
	space = false
	match st:
		PRESS_DEVICE, PRESS_GROUND:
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
