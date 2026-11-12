extends StyleBox
## UI-IMPL-R3 R9g (R9d3 §1.3): rounded box with a vertical two-stop fill (top -> bottom) and a 1 px border.
## StyleBoxFlat has no gradient, so the design's cards / income card / buttons were drawn with the midpoint
## colour in R9c (A3a P2-01). Exposes the StyleBoxFlat-like fields the UI and tests read: bg_color (= top
## stop), bg_bottom, border_color, draw_center, corner radius / border width setters and getters.

@export var bg_color := Color.BLACK
@export var bg_bottom := Color.BLACK
@export var border_color := Color.TRANSPARENT
@export var draw_center := true
@export var radius := 0
@export var border := 0
@export var border_left_extra := 0  # extra left edge width (active nav), drawn in border_left_color
@export var border_left_color := Color.TRANSPARENT
## R9d4 §4: gradient endpoints in local unit coordinates (default vertical top -> bottom), clamped outside.
@export var grad_from := Vector2(0, 0)
@export var grad_to := Vector2(0, 1)
## Single-side edges (shell.top bottom line, shell.aside left line, surface.guide top + left): l, t, r, b px.
@export var side_widths := Vector4.ZERO
@export var side_colors: Array = [Color.TRANSPARENT, Color.TRANSPARENT, Color.TRANSPARENT, Color.TRANSPARENT]
## Focus ring drawn this many px outside the rect (R9d4 §4: 2 px outside).
@export var ring_outset := 0.0
## Hover / pressed overlays over the gradient (R9d4 §4: white 6 % / black 10 %).
@export var overlay := Color.TRANSPARENT
@export var modal_shadow := false
const SEG := 6


func set_corner_radius_all(r: int) -> void:
	radius = r


func set_border_width_all(w: int) -> void:
	border = w


func get_corner_radius(_corner: int) -> int:
	return radius


func get_border_width(_side: int) -> int:
	return border


func _shape(r: Rect2, rad: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	rad = clampf(rad, 0.0, minf(r.size.x, r.size.y) * 0.5)
	if rad <= 0.5:
		return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	var centers := [Vector2(r.end.x - rad, r.position.y + rad), Vector2(r.end.x - rad, r.end.y - rad),
		Vector2(r.position.x + rad, r.end.y - rad), Vector2(r.position.x + rad, r.position.y + rad)]
	var start := [-PI / 2, 0.0, PI / 2, PI]
	for i in 4:
		for k in SEG + 1:
			var a: float = start[i] + (PI / 2) * k / SEG
			pts.append(centers[i] + Vector2(cos(a), sin(a)) * rad)
	return pts


func _colors(pts: PackedVector2Array, r: Rect2) -> PackedColorArray:
	var cs := PackedColorArray()
	for p in pts:
		var u := Vector2((p.x - r.position.x) / maxf(r.size.x, 1.0), (p.y - r.position.y) / maxf(r.size.y, 1.0))
		var d := grad_to - grad_from
		var t := clampf((u - grad_from).dot(d) / maxf(d.length_squared(), 0.0001), 0.0, 1.0)
		var c := bg_color.lerp(bg_bottom, t)
		if overlay.a > 0.0:
			c = Color(c.r + (overlay.r - c.r) * overlay.a, c.g + (overlay.g - c.g) * overlay.a, c.b + (overlay.b - c.b) * overlay.a, c.a)
		cs.append(c)
	return cs


func _draw(ci: RID, rect: Rect2) -> void:
	if rect.size.x <= 0 or rect.size.y <= 0:
		return
	if modal_shadow:
		var shadow := StyleBoxFlat.new()
		shadow.bg_color = Color.TRANSPARENT
		shadow.set_corner_radius_all(radius)
		shadow.shadow_color = Color(0, 0, 0, 0.6)
		shadow.shadow_offset = Vector2(0, 24)
		shadow.shadow_size = 70
		shadow.draw(ci, rect)
	var rs := RenderingServer
	var outer := _shape(rect, radius)
	if not draw_center:
		# Outline only (focus ring): a closed polyline of the border width, ring_outset px outside the rect.
		if border > 0 and border_color.a > 0.0:
			var rr := rect.grow(ring_outset - border * 0.5)
			var ring := _shape(rr, maxf(0.0, radius + ring_outset - border * 0.5))
			ring.append(ring[0])
			rs.canvas_item_add_polyline(ci, ring, PackedColorArray([border_color]), float(border), true)
		return
	if border > 0 and border_color.a > 0.0:
		rs.canvas_item_add_polygon(ci, outer, PackedColorArray([border_color]))
	if draw_center:
		var inner_r := rect.grow(-border) if border > 0 and border_color.a > 0.0 else rect
		var inner := _shape(inner_r, maxf(0.0, radius - border))
		rs.canvas_item_add_polygon(ci, inner, _colors(inner, inner_r))
	var sw := side_widths
	if sw.x > 0: rs.canvas_item_add_rect(ci, Rect2(rect.position, Vector2(sw.x, rect.size.y)), side_colors[0])
	if sw.y > 0: rs.canvas_item_add_rect(ci, Rect2(rect.position, Vector2(rect.size.x, sw.y)), side_colors[1])
	if sw.z > 0: rs.canvas_item_add_rect(ci, Rect2(Vector2(rect.end.x - sw.z, rect.position.y), Vector2(sw.z, rect.size.y)), side_colors[2])
	if sw.w > 0: rs.canvas_item_add_rect(ci, Rect2(Vector2(rect.position.x, rect.end.y - sw.w), Vector2(rect.size.x, sw.w)), side_colors[3])
	if border_left_extra > 0:
		rs.canvas_item_add_rect(ci, Rect2(rect.position, Vector2(border_left_extra, rect.size.y)), border_left_color)
	# Anti-aliased outline over the polygon edge.
	if border > 0 and border_color.a > 0.0:
		var loop := outer.duplicate()
		loop.append(outer[0])
		rs.canvas_item_add_polyline(ci, loop, PackedColorArray([border_color]), 1.0, true)
