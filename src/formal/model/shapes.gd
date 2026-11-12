extends RefCounted
## Shape rotation (FT-01 §2.1): x right, y down; r90 of a w×h shape maps (x,y) -> (h-1-y, x),
## then normalise to min x/y = 0. 90° steps, no mirroring. Pure functions, ints only.


static func normalize(cells: Array) -> Array:
	var mx := 1 << 30
	var my := 1 << 30
	for c in cells:
		mx = mini(mx, c.x)
		my = mini(my, c.y)
	var out: Array = []
	for c in cells:
		out.append(Vector2i(c.x - mx, c.y - my))
	out.sort_custom(func(a, b): return a.y < b.y or (a.y == b.y and a.x < b.x))
	return out


static func bbox(cells: Array) -> Vector2i:
	var w := 0
	var h := 0
	for c in cells:
		w = maxi(w, c.x + 1)
		h = maxi(h, c.y + 1)
	return Vector2i(w, h)


static func rot90(cells: Array) -> Array:
	var h := bbox(cells).y
	var out: Array = []
	for c in cells:
		out.append(Vector2i(h - 1 - c.y, c.x))
	return normalize(out)


## Returns [r0, r1, r2, r3], each a sorted, normalised Array[Vector2i].
static func four(r0: Array) -> Array:
	var res: Array = [normalize(r0)]
	for i in 3:
		res.append(rot90(res[i]))
	return res
