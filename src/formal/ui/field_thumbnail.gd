extends Control
## Read-only catalog mask thumbnail; uses the already adopted terrain art, no candidate masks.
## FT-10 art v2: follows the host art theme. A whole-composite field takes its night composite when the
## theme is night and WHOLE_NIGHT has it (otherwise the day composite); a per-cell field takes the
## matching -<theme>-v004.svg components. Switching the theme reloads and redraws; nothing is rebuilt.
const Art = preload("res://src/formal/ui/art_v004.gd")
const FieldArt = preload("res://src/formal/ui/field_art.gd")
## UI-IMPL-R3 R7 / R9a: terrain thumbnail (initial state, map rect, derived by the importer) first; R9a draws
## terrain-production-v3 (terrain_v3_import.py; candidate, not user-approved).
const Terrain = preload("res://src/formal/ui/terrain_v3.gd")
var cat
var fid := ""
var art_theme := "day"
var whole: Texture2D
var meadow: Texture2D
var rock: Texture2D
var grass: Texture2D
## UI-IMPL-R3 S4: fill the control (crop the overflow; the parent clips) instead of letterboxing.
var cover := false


func setup(c,f: String) -> void:
	cat=c; fid=f
	custom_minimum_size=Vector2(150,112)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	_load_art()
	queue_redraw()


func set_art_theme(t: String) -> void:
	art_theme=t
	if fid != "":
		_load_art()
	queue_redraw()


func _load_art() -> void:
	whole=null; meadow=null; rock=null; grass=null
	if fid == "": return
	if Terrain.FIELDS.has(fid):
		whole=load(Terrain.FIELDS[fid][art_theme]["thumb"])
	elif FieldArt.WHOLE.has(fid):
		if art_theme == "night" and FieldArt.WHOLE_NIGHT.has(fid):
			whole=load(FieldArt.WHOLE_NIGHT[fid])
		else:
			whole=load(FieldArt.WHOLE[fid])
	else:
		meadow=load("%sterrain/meadow-floor-%s-v004.svg" % [Art.DIR, art_theme])
		rock=load("%sterrain/rock-outcrop-%s-v004.svg" % [Art.DIR, art_theme])
		grass=load("%sterrain/grass-cluster-%s-v004.svg" % [Art.DIR, art_theme])


func _draw() -> void:
	if cat==null: return
	var f: Dictionary=cat.fields[fid]
	var z := maxf(size.x/f["w"],size.y/(f["h"]*0.75)) if cover else minf(size.x/f["w"],size.y/(f["h"]*0.75))
	var cell_size := Vector2(z,z*0.75)
	var rect := Rect2((size-Vector2(f["w"],f["h"])*cell_size)/2,Vector2(f["w"],f["h"])*cell_size)
	if whole!=null: draw_texture_rect(whole,rect,false); return
	for y in f["h"]:
		for x in f["w"]:
			var c: String=String(f["rows"][y]).substr(x,1)
			if c==" ": continue
			var cell := Rect2(rect.position+Vector2(x,y)*cell_size,cell_size)
			draw_texture_rect(meadow,cell,false)
			if c=="^": draw_texture_rect(rock,cell,false)
			elif c=="t": draw_texture_rect(grass,cell,false)
			elif c=="~": draw_rect(cell,Color("#4f7fa6"))
