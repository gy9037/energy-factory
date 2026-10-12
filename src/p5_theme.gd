extends RefCounted
# P5 visual tokens. Values are copied from research/RI-P5-assets-draft/tokens.json
# (p5-b-assets-draft v0.2) and A spec v0.9 §2/§6.7. Visual only: no rule data here.
const UI:={
	"day":{"bg":"#e7edf3","panel":"#f9fafc","ink":"#23312e","muted":"#64726d","line":"#d7ded9","cell":"#f6f8f5",
		"accent":"#315e9a","soft":"#dbe6f1","onAccent":"#ffffff","warning":"#8c4d08","warnsoft":"#fff3dd",
		"danger":"#a83736","dangerSoft":"#fff0ed","onWarning":"#ffffff","onDanger":"#ffffff","mutedOnBg":"#5d6a66"},
	"night":{"bg":"#191e25","panel":"#222932","ink":"#e9edf3","muted":"#a3afbe","line":"#3e4a5a","cell":"#29313b",
		"accent":"#91b7ed","soft":"#303f54","onAccent":"#182534","warning":"#edbc75","warnsoft":"#382e22",
		"danger":"#ef9893","dangerSoft":"#3e2a2c","onWarning":"#382e22","onDanger":"#3e2a2c","mutedOnBg":"#a3afbe"}}
const MATERIAL:={
	"day":{"ground":"#bcc8b6","side":"#526b7e","gridLine":"#809a7e","gridOpacity":0.38,"anchorOpacity":0.35},
	"night":{"ground":"#35434a","side":"#54758a","gridLine":"#9fb2b8","gridOpacity":0.30,"anchorOpacity":0.40}}
const TERRAIN:={
	"day":{"soil":"#aeb193","rockShadow":"#a8b097","patch":"#bfd0b5","outside":"#d5dfd1","slopeLight":"#b5c4ae","slopeDark":"#a0b39c","water":"#76a99d","bank":"#99ad89"},
	"night":{"soil":"#404c47","rockShadow":"#2c3a3f","patch":"#3c5350","outside":"#35434a","slopeLight":"#29393e","slopeDark":"#243339","water":"#4f778b","bank":"#44574c"}}
const KINDS:=["g1","g2","cooler","seller","battery","lab"]
const OVERLAYS:=["auto_maint","expired","heat_broken","overheat","paused","repairing","selected"]
const TERRAIN_FILES:=["center-rock-soil-2x2","ground-grass-soil-tile","river-bank","rock-cluster-a","rock-cluster-b","rock-cluster-c","vegetation-grove","vegetation-shrubs","vegetation-tree"]
const FONT:={"title":24,"panelTitle":18,"body":14,"aux":12,"balance":24,"alert":14}

var mode:="day"
var textures:={}

func _init()->void:
	for m in ["day","night"]:
		var set:={"buildings":{},"overlays":{},"terrain":{}}
		for k in KINDS:set.buildings[k]=load("res://assets/p5/buildings/%s/%s.svg"%[m,k])
		for o in OVERLAYS:set.overlays[o]=load("res://assets/p5/overlays/%s/%s.svg"%[m,o])
		for t in TERRAIN_FILES:set.terrain[t]=load("res://assets/p5/terrain/%s/%s.svg"%[m,t])
		set.focus=load("res://assets/p5/controls/%s/focus-ring-dashed.svg"%m)
		textures[m]=set

func c(key:String)->Color:return Color(UI[mode][key])
func mat(key:String)->Color:return Color(MATERIAL[mode][key])
func mat_value(key:String)->float:return float(MATERIAL[mode][key])
func ter(key:String)->Color:return Color(TERRAIN[mode][key])
func building(kind:String)->Texture2D:return textures[mode].buildings[kind]
func overlay(name:String)->Texture2D:return textures[mode].overlays[name]
func terrain(name:String)->Texture2D:return textures[mode].terrain[name]
func focus_ring()->StyleBoxTexture:
	var s:=StyleBoxTexture.new();s.texture=textures[mode].focus
	s.texture_margin_left=8;s.texture_margin_right=8;s.texture_margin_top=8;s.texture_margin_bottom=8
	s.axis_stretch_horizontal=StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT;s.axis_stretch_vertical=StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	s.expand_margin_left=3.5;s.expand_margin_right=3.5;s.expand_margin_top=3.5;s.expand_margin_bottom=3.5
	return s

static func box(bg:Color,border:Color,width:int,radius:int,margin:Vector4=Vector4(16,8,16,8))->StyleBoxFlat:
	var s:=StyleBoxFlat.new();s.bg_color=bg;s.border_color=border
	s.set_border_width_all(width);s.set_corner_radius_all(radius)
	s.content_margin_left=margin.x;s.content_margin_top=margin.y;s.content_margin_right=margin.z;s.content_margin_bottom=margin.w
	return s

func mix(a:Color,b:Color,t:float)->Color:return a.lerp(b,t)

const TITLE_H:=36
# Dialog close glyph in the theme ink (the engine default is white, invisible on the day panel).
static func close_icon(col:Color)->Texture2D:
	return DPITexture.create_from_string("<svg xmlns='http://www.w3.org/2000/svg' width='16' height='16'><path d='M4 4L12 12M12 4L4 12' stroke='#%s' stroke-width='2' stroke-linecap='round' fill='none'/></svg>"%col.to_html(false))

func make_theme()->Theme:
	var t:=Theme.new();t.default_font_size=FONT.body
	var ink:=c("ink");var accent:=c("accent")
	# Secondary (default) button.
	t.set_stylebox("normal","Button",box(c("cell"),c("line"),1,6))
	t.set_stylebox("hover","Button",box(c("soft"),accent,1,6))
	t.set_stylebox("pressed","Button",box(mix(c("soft"),accent,.18),accent,2,6))
	t.set_stylebox("disabled","Button",box(c("cell"),c("line"),1,6))
	var focus:=box(Color(0,0,0,0),accent,2,9);focus.draw_center=false
	focus.expand_margin_left=3.5;focus.expand_margin_right=3.5;focus.expand_margin_top=3.5;focus.expand_margin_bottom=3.5
	t.set_stylebox("focus","Button",focus)
	for k in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:t.set_color(k,"Button",ink)
	t.set_color("font_disabled_color","Button",c("muted"))
	t.set_constant("h_separation","Button",8)
	# Primary button variation.
	t.set_type_variation("PrimaryButton","Button")
	var dark:=Color.BLACK if mode=="day" else Color.WHITE
	t.set_stylebox("normal","PrimaryButton",box(accent,accent,0,6))
	t.set_stylebox("hover","PrimaryButton",box(mix(accent,dark,.12),accent,0,6))
	t.set_stylebox("pressed","PrimaryButton",box(mix(accent,Color.BLACK,.24 if mode=="day" else .16),accent,0,6))
	t.set_stylebox("disabled","PrimaryButton",box(c("line"),c("line"),0,6))
	for k in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:t.set_color(k,"PrimaryButton",c("onAccent"))
	t.set_color("font_disabled_color","PrimaryButton",c("muted"))
	# Flat link-like button for the back/navigation affordance.
	t.set_type_variation("NavButton","Button")
	t.set_stylebox("normal","NavButton",box(Color(0,0,0,0),Color(0,0,0,0),0,6,Vector4(6,4,8,4)))
	t.set_stylebox("hover","NavButton",box(c("soft"),Color(0,0,0,0),0,6,Vector4(6,4,8,4)))
	t.set_stylebox("pressed","NavButton",box(c("soft"),accent,1,6,Vector4(6,4,8,4)))
	t.set_font_size("font_size","NavButton",FONT.panelTitle)
	# Compact bar button (bottom status bar, 24px row).
	t.set_type_variation("SmallButton","Button")
	t.set_stylebox("normal","SmallButton",box(Color(0,0,0,0),Color(0,0,0,0),0,4,Vector4(8,1,8,1)))
	t.set_stylebox("hover","SmallButton",box(c("soft"),Color(0,0,0,0),0,4,Vector4(8,1,8,1)))
	t.set_stylebox("pressed","SmallButton",box(c("soft"),accent,1,4,Vector4(8,1,8,1)))
	t.set_stylebox("disabled","SmallButton",box(Color(0,0,0,0),Color(0,0,0,0),0,4,Vector4(8,1,8,1)))
	t.set_font_size("font_size","SmallButton",FONT.aux)
	for k in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:t.set_color(k,"SmallButton",accent)
	# Build bar type buttons (toggle: pressed = current build mode).
	t.set_type_variation("BuildButton","Button")
	t.set_stylebox("normal","BuildButton",box(c("cell"),c("line"),1,8,Vector4(8,4,10,4)))
	t.set_stylebox("hover","BuildButton",box(c("soft"),accent,1,8,Vector4(8,4,10,4)))
	t.set_stylebox("pressed","BuildButton",box(c("soft"),accent,2,8,Vector4(8,4,10,4)))
	t.set_stylebox("hover_pressed","BuildButton",box(c("soft"),accent,2,8,Vector4(8,4,10,4)))
	t.set_stylebox("disabled","BuildButton",box(c("cell"),c("line"),1,8,Vector4(8,4,10,4)))
	# Labels.
	t.set_color("font_color","Label",ink)
	for v in [["TitleLabel",FONT.title],["PanelTitle",FONT.panelTitle],["AuxLabel",FONT.aux],["BalanceLabel",FONT.balance],["MutedLabel",FONT.aux],["BgMutedLabel",FONT.aux],["WarnTitle",FONT.alert],["DangerTitle",FONT.alert],["AccentLabel",FONT.aux]]:
		t.set_type_variation(v[0],"Label");t.set_font_size("font_size",v[0],v[1])
	t.set_color("font_color","MutedLabel",c("muted"))
	t.set_color("font_color","BgMutedLabel",c("mutedOnBg"))
	t.set_color("font_color","WarnTitle",c("warning"))
	t.set_color("font_color","DangerTitle",c("danger"))
	t.set_color("font_color","AccentLabel",accent)
	# Panels.
	t.set_stylebox("panel","PanelContainer",box(c("panel"),c("line"),1,10,Vector4(16,16,16,16)))
	for v in [["HeaderPanel",box(c("panel"),c("line"),1,10,Vector4(20,8,20,8))],
			["BarPanel",box(c("panel"),c("line"),1,10,Vector4(16,8,16,8))],
			["WarnCard",box(c("warnsoft"),c("warning"),1,8,Vector4(16,10,16,10))],
			["DangerCard",box(c("dangerSoft"),c("danger"),1,8,Vector4(16,10,16,10))],
			["InfoCard",box(c("soft"),c("line"),1,8,Vector4(16,10,16,10))],
			["MapCard",box(c("panel"),c("line"),1,10,Vector4(16,10,16,10))]]:
		t.set_type_variation(v[0],"PanelContainer");t.set_stylebox("panel",v[0],v[1])
	# Compact-layout status strip pinned to the window bottom: panel colour, top rule only.
	var strip:=box(c("panel"),c("line"),0,0,Vector4(16,4,16,4));strip.border_width_top=1
	t.set_type_variation("StatusStrip","PanelContainer");t.set_stylebox("panel","StatusStrip",strip)
	t.set_stylebox("panel","PopupPanel",box(c("panel"),c("line"),1,10,Vector4(16,16,16,16)))
	# Square: the content viewport's corners would otherwise show its clear colour; the
	# embedded frame below provides the rounded outline.
	t.set_stylebox("panel","AcceptDialog",box(c("panel"),c("line"),0,0,Vector4(16,16,16,16)))
	# Embedded dialog frame: the title bar is drawn in the frame's expand margin, so the
	# margin (not the content margin) must cover title_height or the title floats unbacked.
	for s in ["embedded_border","embedded_unfocused_border"]:
		var f:=box(c("panel"),c("line"),1,10,Vector4(0,0,0,0))
		f.expand_margin_left=8;f.expand_margin_top=TITLE_H;f.expand_margin_right=8;f.expand_margin_bottom=8
		t.set_stylebox(s,"Window",f)
	t.set_constant("title_height","Window",TITLE_H)
	t.set_color("title_color","Window",ink)
	t.set_font_size("title_font_size","Window",FONT.panelTitle)
	# File list inside the picker: engine defaults are white-on-light in the day theme.
	for k in ["font_color","font_selected_color","font_hovered_color","font_hovered_selected_color"]:t.set_color(k,"ItemList",ink)
	for k in ["selected","selected_focus","hovered_selected","hovered_selected_focus"]:t.set_stylebox(k,"ItemList",box(c("soft"),accent,1,4,Vector4(4,4,4,4)))
	t.set_color("folder_icon_color","FileDialog",accent)
	t.set_color("file_icon_color","FileDialog",c("muted"))
	t.set_icon("close","Window",close_icon(ink))
	t.set_icon("close_pressed","Window",close_icon(accent))
	# Progress bars (durability / temperature / repair).
	t.set_stylebox("background","ProgressBar",box(c("line"),c("line"),0,3,Vector4(0,0,0,0)))
	t.set_stylebox("fill","ProgressBar",box(accent,accent,0,3,Vector4(0,0,0,0)))
	t.set_type_variation("WarnBar","ProgressBar")
	t.set_stylebox("fill","WarnBar",box(c("warning"),c("warning"),0,3,Vector4(0,0,0,0)))
	t.set_type_variation("DangerBar","ProgressBar")
	t.set_stylebox("fill","DangerBar",box(c("danger"),c("danger"),0,3,Vector4(0,0,0,0)))
	t.set_stylebox("panel","TooltipPanel",box(c("panel"),c("line"),1,6,Vector4(8,6,8,6)))
	t.set_color("font_color","TooltipLabel",ink)
	t.set_color("font_color","LineEdit",ink)
	t.set_color("font_color","ItemList",ink)
	t.set_stylebox("normal","LineEdit",box(c("cell"),c("line"),1,6,Vector4(8,4,8,4)))
	t.set_stylebox("panel","ItemList",box(c("cell"),c("line"),1,6,Vector4(4,4,4,4)))
	return t
