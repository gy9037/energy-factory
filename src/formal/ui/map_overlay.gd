extends Control
## UI-LAYOUT-A map overlay (drawn above the FieldView, same rect, never takes input: MOUSE_FILTER_IGNORE).
## A3 (visual convergence): the round device nodes are NOT drawn by default. Near zoom, only the hovered
## / selected device gets its round node with the name / status tag and the selection ring; far zoom
## (cells below DOT_MIN_CELL px) draws one small status dot per device instead of nothing, so devices
## stay readable. The power links of the supply chain generator -> 升压 -> 输电 -> 降压 -> 配电 ->
## customer / research are drawn only while building, while a device is selected, or when a future 电网
## switch turns power_visible on. A link over a missing stage is dashed red with a "未接通" marker.
## Everything comes from the published world and the economy roles / network stages (no positions or
## values from the mockup). Presentation only; the model keeps every node/link for the host and tests.

const World = preload("res://src/formal/model/world.gd")
const FieldView = preload("res://src/formal/ui/field_view.gd")

const C_LINK := Color(0.98, 0.78, 0.36, 0.85)
const C_BROKEN := Color(0.93, 0.36, 0.33, 0.9)
const C_NODE := Color(0.07, 0.09, 0.11, 0.86)
const C_EDGE := {"ok": Color(0.55, 0.85, 0.6), "idle": Color(0.75, 0.8, 0.86), "warn": Color(0.98, 0.62, 0.3), "bad": Color(0.93, 0.36, 0.33)}
const C_SEL := Color(1.0, 0.82, 0.36)
const STAGE_NAMES := ["发电", "升压", "输电", "降压", "配电", "用户"]

var view = null
var cat = null
var eco = null
var world: Dictionary = {}
var fid := "F01"
var selected := 0
var hover_id := 0
## True while the host is in build mode: the power links show then (建造).
var build := false
## A future 电网 toggle for the links; off by default (links show on build / selection).
var power_visible := false
var ui_scale := 1.0
## UI-IMPL-R3 S1b (A-02 / A-03): the selected building is shown by the FieldView footprint frame only,
## so the overlay draws no round node, tag or power links for it, and no links while building. Hover
## keeps its node + tag; the far-zoom status dots stay. Links show only with the 电网 switch.
var r3_quiet := true
## A3: below this many view px per cell (zoomed far out) the building art is too small to read, so
## each device is shown as one small status dot instead of nothing.
const DOT_MIN_CELL := 36.0
## Last drawn model, for tests: {nodes: [{id, kind, stage, center, status}], links: [{from, to, broken}],
## missing: [stage names], dots: [{id, center, tone}] (far-view status dots), nodes_drawn: [id] (round
## nodes actually drawn), links_drawn: bool, tags: [..]}.
var model: Dictionary = {}


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE


## Chain class of a kind: 0 generator, 1..4 network stage, 5 customer / research, -1 none (cooler / storage).
static func chain_stage(cat_, eco_, kind: String) -> int:
	match cat_.kinds[kind]["role"]:
		"generator":
			return 0
		"network":
			return 1 + int(eco_.stage[kind])
		"customer", "research":
			return 5
	return -1


## Short status of a device row for the node tag and the overview list. R9b (A1-P2-01): stopped = the round
## ended (world bankrupt): a generator that would read 运行中 says 本轮已停止 instead (display only — the
## recorded B04 conditions stay as recorded; nothing in the model changes).
static func status_text(d: Dictionary, fr: Dictionary, stopped := false) -> Array:
	var ms: Array = FieldView.status_modes(d)
	if not ms.is_empty():
		return [FieldView.MODE_TEXT[ms[0]], "warn" if ms[0] in ["repairing", "paused"] else "bad"]
	if d["status"] != null:
		if stopped:
			return [STOPPED_TEXT, "idle"]
		return ["运行中", "ok"] if FieldView.generating(d, fr) else ["待机", "idle"]
	return ["已建", "idle"]


## R9b (A1-P2-01): status word of a generator once the round has ended (bankrupt).
const STOPPED_TEXT := "本轮已停止"


## R9b: true when the round has ended (the model's bankrupt flag); generators no longer run.
static func round_stopped(w: Dictionary) -> bool:
	return int(w.get("bankrupt", 0)) == 1


func build_model() -> Dictionary:
	var out := {"nodes": [], "links": [], "missing": []}
	if view == null or cat == null or eco == null or world.is_empty() or view.basis == null:
		return out
	var fr := World.field_rec(world, fid)
	var by_stage: Array = [[], [], [], [], [], []]
	for d in world["devices"]:
		if d["field"] != fid:
			continue
		var cells: Array = World.placed_cells(cat, d["kind"], d["x"], d["y"], d["rot"])
		var c := Vector2.ZERO
		for p in cells:
			var r: Rect2i = view.basis.cell_rect(p.x, p.y)
			c += Vector2(r.get_center())
		c /= maxf(cells.size(), 1)
		var st := chain_stage(cat, eco, d["kind"])
		var stx := status_text(d, fr, round_stopped(world))
		var n := {"id": d["id"], "kind": d["kind"], "stage": st, "center": c, "status": stx[0], "tone": stx[1]}
		out["nodes"].append(n)
		if st >= 0:
			by_stage[st].append(n)
	for i in 6:
		if by_stage[i].is_empty():
			out["missing"].append(STAGE_NAMES[i])
	if out["nodes"].is_empty():
		return out
	for i in 5:
		if by_stage[i].is_empty():
			continue
		var j := i + 1
		while j < 6 and by_stage[j].is_empty():
			j += 1
		if j >= 6:
			continue
		for a in by_stage[i]:
			var best = null
			var bd := INF
			for b in by_stage[j]:
				var dd: float = a["center"].distance_squared_to(b["center"])
				if dd < bd:
					bd = dd
					best = b
			out["links"].append({"from": a["id"], "to": best["id"], "a": a["center"], "b": best["center"], "broken": j != i + 1})
	return out


func _draw() -> void:
	model = build_model()
	if model["nodes"].is_empty():
		return
	var s := ui_scale
	var cw: float = view.basis.cell_size().x
	var font := get_theme_default_font()
	var fs := roundi(11 * s)
	# Links only while building / a device selected / the 电网 switch on (A3).
	var show_links: bool = power_visible if r3_quiet else (build or selected != 0 or power_visible)
	model["links_drawn"] = show_links
	if show_links:
		for l in model["links"]:
			var col: Color = C_BROKEN if l["broken"] else C_LINK
			if l["broken"]:
				draw_dashed_line(l["a"], l["b"], col, maxf(2.0 * s, 1.0), 8.0 * s, true)
				var mid: Vector2 = (l["a"] + l["b"]) * 0.5
				var t := "未接通"
				var tw := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
				var box := Rect2(mid - Vector2(tw * 0.5 + 6 * s, fs * 0.5 + 4 * s), Vector2(tw + 12 * s, fs + 8 * s))
				draw_rect(box, Color(0.25, 0.07, 0.07, 0.9))
				draw_rect(box, C_BROKEN, false, 1.0)
				draw_string(font, box.position + Vector2(6 * s, 4 * s + fs * 0.85), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 0.8, 0.78))
			else:
				draw_line(l["a"], l["b"], col, maxf(2.0 * s, 1.0), true)
	# A3: no round nodes by default. Far out (below DOT_MIN_CELL px per cell) one small status dot per
	# device; near, only the hovered / selected device gets the round node + name / status tag + ring.
	model["dots"] = []
	model["far_selected_ring"] = false
	model["nodes_drawn"] = []
	var far: bool = cw < DOT_MIN_CELL * s
	for n in model["nodes"]:
		var c: Vector2 = n["center"]
		var edge: Color = C_EDGE[n["tone"]]
		if far:
			var dr := clampf(cw * 0.10, 2.5 * s, 5.0 * s)
			# R3 S2: the FieldView footprint frame is the only selection mark (no extra far-view ring).
			if n["id"] == selected and not r3_quiet:
				model["far_selected_ring"] = true
				draw_circle(c, dr + 2.0 * s, Color(C_SEL, 0.4))
				draw_arc(c, dr + 2.0 * s, 0, TAU, 24, C_SEL, 2.0 * s, true)
			draw_circle(c, dr, edge)
			model["dots"].append({"id": n["id"], "center": c, "tone": n["tone"]})
			continue
		if n["id"] != selected and n["id"] != hover_id:
			continue
		if r3_quiet:
			continue  # R3 S2/S3: selection = FieldView frame; hover = one FieldView name tip
		var r := clampf(cw * 0.22, 8.0 * s, 18.0 * s)
		if n["id"] == selected:
			draw_circle(c, r + 5 * s, Color(C_SEL, 0.35))
			draw_arc(c, r + 4 * s, 0, TAU, 32, C_SEL, 2.5 * s, true)
		draw_circle(c, r, C_NODE)
		draw_arc(c, r, 0, TAU, 32, edge, 2.0 * s, true)
		draw_circle(c + Vector2(r * 0.72, -r * 0.72), 3.0 * s, edge)
		var k: String = n["kind"]
		var kw := font.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(font, c + Vector2(-kw * 0.5, fs * 0.35), k, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.93, 0.95, 0.97))
		model["nodes_drawn"].append(n["id"])
	# Name / status tags: only the hovered / selected device (A3), selected first.
	var tag_nodes: Array = []
	for n in model["nodes"]:
		if n["id"] == selected:
			if not r3_quiet:
				tag_nodes.push_front(n)
		elif n["id"] == hover_id and not r3_quiet:
			tag_nodes.append(n)
	model["tags"] = tag_boxes(tag_nodes, font, fs)
	for tg in model["tags"]:
		var box: Rect2 = tg["box"]
		draw_rect(box, Color(0.05, 0.06, 0.08, 0.82))
		draw_string(font, box.position + Vector2(5 * s, 3 * s + fs * 0.85), tg["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
			C_SEL if tg["id"] == selected else Color(0.9, 0.92, 0.95))


## A2/A3: name / status tags only where they fit. The caller passes the hovered / selected devices
## (selected first); below TAG_MIN_CELL px per cell (zoomed out) only the selected device keeps its
## tag, and a tag that would overlap an already placed tag or leave the overlay rect is dropped.
const TAG_MIN_CELL := 40.0


func tag_boxes(nodes: Array, font: Font, fs: int) -> Array:
	var s := ui_scale
	var cw: float = view.basis.cell_size().x
	var out: Array = []
	var bounds := Rect2(Vector2.ZERO, size)
	for n in nodes:
		if n["id"] != selected and cw < TAG_MIN_CELL * s:
			continue
		var t := "%s %s · %s" % [n["kind"], cat.kinds[n["kind"]]["name"], n["status"]]
		var tw := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var box := Rect2(n["center"] + Vector2(-tw * 0.5 - 5 * s, 11 * s + 6 * s), Vector2(tw + 10 * s, fs + 6 * s))
		if n["id"] != selected:
			if size.x > 0 and not bounds.encloses(box):
				continue
			var hit := false
			for o in out:
				if o["box"].grow(2.0 * s).intersects(box):
					hit = true
					break
			if hit:
				continue
		out.append({"id": n["id"], "text": t, "box": box})
	return out
