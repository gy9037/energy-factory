extends RefCounted
## UI-LAYOUT-A: the A workbench geometry as pure functions (no nodes, no state). Values are the
## mockup README table (R/research/2026-10-29-ui-layout-mockups/README.md) in logical px at 100 %,
## multiplied by the UI scale s and rounded. "narrow" is the 1280x720 column, "wide" the 1920x1080
## column; a window at least WIDE_MIN_W wide uses the wide values.
## D6: when the map column would fall below NARROW_MAP_PX, the right inspector narrows to insp_narrow.
## UI-IMPL-R3 R9c (R9d3 §1.2 / §4.1): the build column is 230 px at 1280 and 260 px at 1920.
## UI-IMPL-R3 S1d: the inspector follows the R3 mockups (A-01 / A-03: 330 px at 1280, 370 px at 1920;
## was the A-layout README 300 / 320 and 340 / 360).

const BASE := {
	"narrow": {"top": 56, "nav": 64, "build": 230, "insp": 330, "insp_sel": 330, "insp_narrow": 240,
		"status": 40, "margin": 14},
	"wide": {"top": 64, "nav": 72, "build": 260, "insp": 370, "insp_sel": 370, "insp_narrow": 280,
		"status": 44, "margin": 18},
}
## UI-IMPL-R3 R9g-2 (R9d4 §1.1 / §4): at UI 125 / 150 the main window no longer multiplies everything by
## 1.25 / 1.5. Text and controls use the type scale (body 14 -> 16 / 18 = 8/7, 9/7) and the 1280 shell takes the
## explicit R9d4 values below (top 56, nav 64, status 32, build 240 / 248, right column 336 / 344); 1920 keeps
## the README values x the type scale except the right column (370 / 400 / 430, R9d4 §6).
const TYPE_SCALE := {100: 1.0, 125: 8.0 / 7.0, 150: 9.0 / 7.0}
const HZ_NARROW := {
	125: {"top": 56, "nav": 64, "build": 240, "insp": 336, "insp_sel": 336, "insp_narrow": 274, "status": 32, "margin": 14},
	150: {"top": 56, "nav": 64, "build": 248, "insp": 344, "insp_sel": 344, "insp_narrow": 309, "status": 32, "margin": 14},
}
const HZ_WIDE_INSP := {125: 400, 150: 430}
const WIDE_MIN_W := 1600


## UI percent (100 / 125 / 150) of a scale s — either the raw percent / 100 or the type scale above.
static func pct_of(s: float) -> int:
	return 100 if s < 1.07 else (125 if s < 1.27 else 150)


## The type scale of a UI percent (R9d4 §4: body 14 / 16 / 18).
static func type_scale(pct: int) -> float:
	return TYPE_SCALE.get(pct, pct / 100.0)
const MAP_MIN := Vector2(400, 300)
const NARROW_MAP_PX := 560


static func size_class(viewport: Vector2) -> String:
	return "wide" if viewport.x >= WIDE_MIN_W else "narrow"


## Every README value of this window class times s (rounded to whole px).
static func metrics(viewport: Vector2, s: float) -> Dictionary:
	var out := {}
	var cls := size_class(viewport)
	var pct := pct_of(s)
	if cls == "narrow" and HZ_NARROW.has(pct):
		return HZ_NARROW[pct].duplicate()
	var base: Dictionary = BASE[cls]
	for k in base:
		out[k] = roundi(base[k] * s)
	if cls == "wide" and HZ_WIDE_INSP.has(pct):
		out["insp"] = HZ_WIDE_INSP[pct]
		out["insp_sel"] = HZ_WIDE_INSP[pct]
	return out


## Columns of the body (body-local rects). state: {build: bool, selected: bool, has_world: bool}.
## No world: the map column takes the whole body (blocked / lock banner screen).
static func body_rects(body: Vector2, viewport: Vector2, s: float, state: Dictionary) -> Dictionary:
	var m := metrics(viewport, s)
	var has_world: bool = state.get("has_world", true)
	var build: bool = state.get("build", false) and has_world
	var nav := float(m["nav"]) if has_world else 0.0
	var bw := float(m["build"]) if build else 0.0
	var insp := 0.0
	if has_world:
		insp = float(m["insp_sel"] if state.get("selected", false) and not build else m["insp"])
	var narrow := false
	if has_world and body.x - nav - bw - insp < NARROW_MAP_PX:
		narrow = true
		insp = minf(insp, float(m["insp_narrow"]))
	var map_w := maxf(body.x - nav - bw - insp, 0.0)
	return {
		"nav": Rect2(0, 0, nav, body.y),
		"build": Rect2(nav, 0, bw, body.y),
		"map": Rect2(nav + bw, 0, map_w, body.y),
		"inspector": Rect2(nav + bw + map_w, 0, insp, body.y),
		"margin": m["margin"],
		"narrow_inspector": narrow,
	}


## The whole window at the spec heights (top / status bars at their README values).
static func rects(viewport: Vector2, s: float, state: Dictionary) -> Dictionary:
	var m := metrics(viewport, s)
	var top := Rect2(0, 0, viewport.x, m["top"])
	var status := Rect2(0, viewport.y - m["status"], viewport.x, m["status"])
	var body := Rect2(0, top.end.y, viewport.x, status.position.y - top.end.y)
	var cols := body_rects(body.size, viewport, s, state)
	var out := {"top": top, "status": status, "body": body, "margin": cols["margin"],
		"narrow_inspector": cols["narrow_inspector"]}
	for k in ["nav", "build", "map", "inspector"]:
		var r: Rect2 = cols[k]
		out[k] = Rect2(r.position + body.position, r.size)
	return out


## Largest whole zoom percent (capped at max_pct) at which a field of w x h cells of cw x ch px fits
## inside avail (logical px). Integer cell px are floor(cw * pct / 100), so the map never exceeds avail.
static func fit_pct(w: int, h: int, cw: int, ch: int, avail: Vector2, max_pct := 150, min_pct := 10) -> int:
	if w <= 0 or h <= 0 or avail.x <= 0 or avail.y <= 0:
		return min_pct
	var fits := func(q: int) -> bool: return w * (cw * q / 100) <= avail.x and h * (ch * q / 100) <= avail.y
	var p := clampi(mini(floori(avail.x * 100.0 / (w * cw)), floori(avail.y * 100.0 / (h * ch))), min_pct, max_pct)
	while p > min_pct and not fits.call(p):
		p -= 1
	# Integer cell px floor: a few percents above the real-valued bound may still fit.
	while p < max_pct and fits.call(p + 1):
		p += 1
	return p
