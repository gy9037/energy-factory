extends RefCounted
## gridBasis (FT-03 checklist §6.1). The single place for cell size, zoom steps and every
## cell <-> view conversion. Grid lines, headers, buildings and hit-testing all go through here.
## Units are view-local logical px. Cell size 96x72 is the A-02 candidate value (not locked).

const CW := 96
const CH := 72
const ZOOMS := [75, 100, 125, 150]  # percent; cell px are integers at every step
const NONE := Vector2i(-1, -1)

var w := 0
var h := 0
## Zoom step index into ZOOMS; -1 = the 全场 / fit step whose percent is fit (UI-LAYOUT-A).
var zi := 1
var fit := 100
var origin := Vector2i.ZERO  # map origin O (pan included)


func _init(field_w: int, field_h: int) -> void:
	w = field_w
	h = field_h


func zoom_pct() -> int:
	return fit if zi < 0 else ZOOMS[zi]


func cell_size() -> Vector2i:
	var z := zoom_pct()
	return Vector2i(CW * z / 100, CH * z / 100)


## The step after the current one in direction dir (sign only from the fit step: the nearest fixed
## step above / below its percent; the fit step itself when there is none).
func next_zi(dir: int) -> int:
	if zi >= 0:
		return clampi(zi + dir, 0, ZOOMS.size() - 1)
	if dir > 0:
		for i in ZOOMS.size():
			if ZOOMS[i] > fit:
				return i
	elif dir < 0:
		for i in range(ZOOMS.size() - 1, -1, -1):
			if ZOOMS[i] < fit:
				return i
	return zi


func map_size() -> Vector2i:
	var cs := cell_size()
	return Vector2i(w * cs.x, h * cs.y)


## Top-left of cell (x, y): P = O + z*(x*cw, y*ch).
func cell_pos(x: int, y: int) -> Vector2i:
	var cs := cell_size()
	return origin + Vector2i(x * cs.x, y * cs.y)


func cell_rect(x: int, y: int) -> Rect2i:
	return Rect2i(cell_pos(x, y), cell_size())


## Unbounded cell under p (may be outside the field).
func cell_raw(p: Vector2) -> Vector2i:
	var cs := cell_size()
	return Vector2i(floori((p.x - origin.x) / cs.x), floori((p.y - origin.y) / cs.y))


## Cell under p, or NONE outside [0,w)x[0,h).
func cell_at(p: Vector2) -> Vector2i:
	var c := cell_raw(p)
	if c.x < 0 or c.y < 0 or c.x >= w or c.y >= h:
		return NONE
	return c


func col_center(x: int) -> float:
	return origin.x + (x + 0.5) * cell_size().x


func row_center(y: int) -> float:
	return origin.y + (y + 0.5) * cell_size().y


## 0 -> A, 25 -> Z, 26 -> AA, 35 -> AJ.
static func col_label(x: int) -> String:
	var s := ""
	var n := x + 1
	while n > 0:
		n -= 1
		s = String.chr(65 + n % 26) + s
		n /= 26
	return s


static func row_label(y: int) -> String:
	return str(y + 1)


## Player coordinate of a cell, e.g. (2,2) -> "C3".
static func coord(x: int, y: int) -> String:
	return col_label(x) + row_label(y)


## Zoom to step new_zi keeping the world point under p fixed: O' = round(p - (p - O) * z'/z).
func zoom_at(p: Vector2, new_zi: int) -> void:
	new_zi = clampi(new_zi, -1, ZOOMS.size() - 1)
	if new_zi == zi:
		return
	var r := float(fit if new_zi < 0 else ZOOMS[new_zi]) / float(zoom_pct())
	origin = Vector2i(roundi(p.x - (p.x - origin.x) * r), roundi(p.y - (p.y - origin.y) * r))
	zi = new_zi


## Keep the map inside view: a map smaller than view on an axis is centred on that axis;
## a larger one may show at most one empty cell beyond its edge.
func clamp_to(view: Rect2i) -> void:
	var ms := map_size()
	var cs := cell_size()
	var o := origin
	if ms.x <= view.size.x:
		o.x = view.position.x + (view.size.x - ms.x) / 2
	else:
		o.x = clampi(o.x, view.end.x - ms.x - cs.x, view.position.x + cs.x)
	if ms.y <= view.size.y:
		o.y = view.position.y + (view.size.y - ms.y) / 2
	else:
		o.y = clampi(o.y, view.end.y - ms.y - cs.y, view.position.y + cs.y)
	origin = o


## Centre the given cell rectangle inside view, then clamp.
func center_on(cells: Rect2i, view: Rect2i) -> void:
	var cs := cell_size()
	var mid := Vector2(cells.position.x + cells.size.x * 0.5, cells.position.y + cells.size.y * 0.5)
	var vc := Vector2(view.position) + Vector2(view.size) * 0.5
	origin = Vector2i(roundi(vc.x - mid.x * cs.x), roundi(vc.y - mid.y * cs.y))
	clamp_to(view)
