extends Control
## Four-page navigation context only. Business ownership and queue consumption remain in the host.
## UI-IMPL-R3 S4 (REG / OPS / RES / DEV): the page sits inside the main chrome (below the top bar, right of
## the rail, above the status bar) with an R3 header (title, subtitle, gold 返回地图（Esc）), four tabs and
## cards. Region: map cards (list) -> region detail / 启用条件; research: tech cards -> detail with every
## prerequisite and shortfall; operations: 实时流向 / 经营时段 / 本场策略 / 现金与研究点明细; devices: filter
## chips, a table and a detail card. Alerts carry a locate entry; empty states say why and offer the way
## out. Every value is read from the catalog / published world / Session DTOs; nothing is simulated or
## written here, and the commands, confirmations and node names (Card_ / Research_ / Locate_ / Field_ /
## Risks / OperationsFlow / Events* / TypeFilter / StateFilter / ClearFilter / Select_ / Device_ / Previous /
## Next / Back / RetrySave / State / Message / FieldChoice) are the existing ones.
const NavigationProgress = preload("res://src/formal/ui/navigation_progress.gd")
const World = preload("res://src/formal/model/world.gd")
const MapOverlay = preload("res://src/formal/ui/map_overlay.gd")
const Tech = preload("res://src/formal/model/tech.gd")
const Reasons = preload("res://src/formal/ui/reasons.gd")
const Big = preload("res://src/formal/session/view_numbers.gd")
const InfoProjection = preload("res://src/formal/ui/information_projection.gd")
const Thumbnail = preload("res://src/formal/ui/field_thumbnail.gd")
const Confirmation = preload("res://src/formal/ui/confirm_dialog.gd")
const Text = preload("res://src/formal/ui/information_text.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const R3 = preload("res://src/formal/ui/r3_style.gd")
const UIArt = preload("res://src/formal/ui/ui_art.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const IncomeSummary = preload("res://src/formal/ui/income_summary.gd")
const SupplyPath = preload("res://src/formal/ui/supply_path.gd")
const MenuArt = preload("res://src/formal/ui/menu_art.gd")
const Catalog = preload("res://src/formal/content/catalog.gd")
const MoneyLabel = preload("res://src/formal/ui/money_label.gd")
var _market_display_phases: Array = []
signal closed
const PAGES := ["region","operations","research","devices"]
const TITLES := ["区域","运营","研究","设备"]
const NOTE_FULL := "满足条件后一次扣研究点并立即生效，没有倒计时；重复点击不会重复扣。研究成功后必须保存成功，再显示完成。"
## R9g14b2 (pages-r3/RES-DETAIL): the level-tech explanation and its gray note, as designed.
const LEVEL_TECH_TEXT := "等级科技只取得逐座升级资格，不批量升级，不改变占地。满足条件后一次扣 研究点 并立即生效，没有倒计时。"
const LEVEL_TECH_NOTE := "研究成功后必须保存成功，再显示完成。"
## Permanent terrain of the field mask (fields.json legend), named in the card art caption.
const TERRAIN := {"~": "河道水域", "^": "岩峡崖壁", "t": "林地"}
const RISK_HEAT_MH := 100000
var host
var page := "region"
var field_id := "F01"
var device_id := 0
var viewport_by_field := {}
var focus_key := ""
var filter := "all"
var panels := {}
var nav := {}
var region_cards := {}
var region_thumbs := {}
var research_cards := {}
var _art_theme := "day"
var state_label: Label
var message: Label
var scroll: ScrollContainer
var scroll_frame: Control
var page_box: VBoxContainer
var back: Button
var field_choice: OptionButton
var field_options: Array = []
var confirmation
var request: Dictionary = {}
var _request_serial := 0
var _built := false
const DeviceColumnClip=preload("res://src/formal/ui/device_column_clip.gd")
var device_columns:Array=[]
var _dirty := true
var _acc := 0.0
var _region_next := 0
var _region_left := 0
var work_us: Array = []
var market_text: Label
var operations_text: Label
var round_note: Label
var round_button: Button
var event_text: Label
var operation_buttons := {}
var type_filter: OptionButton
var state_filter: OptionButton
var device_detail: Label
var catalog_detail: Label
var selection_notice: Label
var device_list: VBoxContainer
var device_buttons := {}
var device_actions := {}
var device_filter_bar: VBoxContainer
var device_action_dock: HFlowContainer
var _listed_ids: Array = []
var _page_index := 0
var _list_count := 0
var event_cursor = null
var _event_next = null
var _sale: Dictionary = {}
var expansion_buttons := {}
var retry_save: Button
## R3 S4 structure.
var page_title: Label
var page_sub: Label
var alert_box: PanelContainer
var alert_title: Label
var alert_body: Label
var alert_btn: Button
var _alert_action := Callable()
## Region: "" = list, else the field shown in detail (REG-DETAIL / REG-LOCKED).
var region_detail := ""
var region_grid: GridContainer
var _wide_state := false
var region_view: VBoxContainer
var rd_thumb
var rd_caption: Label
var rd_name: Label
var rd_sub: Label
var rd_card_btn: Button
var rd_terrain: Label
var rd_next_title: Label
var rd_rows: Dictionary = {}
var rd_reasons: Label
var rd_enter: Button
var rd_expand: Button
var rd_research: Button
var rd_enable: Button
var rd_ops_title: Label
var rd_ops: Label
var rd_stats: Label
## Research: "" = card grid, else the node in detail (RES-DETAIL / RES-LOCKED).
var tech_detail := ""
var research_grid: GridContainer
var research_view: VBoxContainer
var rs_title: Label
var rs_rows: Dictionary = {}
var rs_reasons: Label
var rs_locates: HFlowContainer
var research_go: Button
var rs_effects: Label
## R9g14b2: the gray save note under 研究说明 (shortened for level techs, RES-DETAIL design).
var rs_note: Label
var rs_all: Button
## Operations.
var ops_path
var ops_path_note: Label
var ops_rows: Dictionary = {}
var policy_rows: Dictionary = {}
var cash_rows: Dictionary = {}
## R9g14b2 (OPS-LIST / OPS-DETAIL design): 运营 · 列表 by default; 运营 · 详情 once the player opens the
## settled detail (show_ops_detail, focus on the 经营明细 text, 最新 / 更早明细). Display only.
var ops_detail := false
var cash_title: Label
var risk_button: Button
## Devices.
var dev_body: HBoxContainer
var dev_empty: PanelContainer
var dev_empty_title: Label
var dev_empty_body: Label
var dev_empty_btn: Button
var _dev_empty_action := Callable()
var dev_title: Label
var dev_icon: TextureRect
var dev_size: Label
var dev_rows: Dictionary = {}
var dev_card: PanelContainer
var dev_full: PanelContainer
var dev_rows_panel: Dictionary = {}
var paging: HBoxContainer
var filter_note: Label
var catalog_card: PanelContainer
var _ui_s := 1.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	visible=false
	var bg := ColorRect.new()
	bg.name="Background"
	bg.color=R3.C_BG; bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter=Control.MOUSE_FILTER_STOP; add_child(bg)
	var margins := MarginContainer.new()
	margins.name="Margins"
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(margins)
	var root := VBoxContainer.new(); root.name="Root"; margins.add_child(root)
	root.add_theme_constant_override("separation",12)
	# Header: title + subtitle, then 重试保存 (halted only) and the gold 返回地图（Esc）.
	var head := HBoxContainer.new(); head.name="Head"; root.add_child(head)
	var titles := VBoxContainer.new(); titles.size_flags_horizontal=Control.SIZE_EXPAND_FILL; head.add_child(titles)
	titles.add_theme_constant_override("separation",2)
	page_title=_tag(_label(titles,""),"h1"); page_title.name="PageTitle"
	page_title.autowrap_mode=TextServer.AUTOWRAP_OFF
	page_sub=_tag(_label(titles,""),"sub"); page_sub.name="PageSub"
	retry_save=_tag(_button(head,"RetrySave","重试保存","page/retry",func(): host._on_retry()),"btn")
	retry_save.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	# R9g (R9d3 §3 / R9d4 §8 needs-fix): the back button top is y86 at 1280 / 100 (title top 74 + 12).
	var bw := VBoxContainer.new(); bw.name="BackCol"; bw.add_theme_constant_override("separation",0); head.add_child(bw)
	var bsp := Control.new(); bsp.name="BackGap"; bsp.set_meta("r3_h",12); bsp.mouse_filter=Control.MOUSE_FILTER_IGNORE; bw.add_child(bsp)
	back=_tag(_button(bw,"Back","返回地图（Esc）","page/back",close),"gold")
	back.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	var line := HSeparator.new(); line.name="Line"; root.add_child(line)
	# Tabs, then the field choice at the right end.
	var bar := HBoxContainer.new(); bar.name="Tabs"; root.add_child(bar)
	bar.add_theme_constant_override("separation",8)
	for i in 4: nav[PAGES[i]]=_tag(_button(bar,"Nav_"+PAGES[i],TITLES[i],"page/"+PAGES[i],_tab.bind(PAGES[i])),"tab")
	var gap := Control.new(); gap.size_flags_horizontal=Control.SIZE_EXPAND_FILL; bar.add_child(gap)
	field_choice=OptionButton.new(); field_choice.name="FieldChoice"; bar.add_child(field_choice)
	_tag(field_choice,"chip")
	field_choice.item_selected.connect(func(i): change_field(field_choice.get_item_metadata(i)))
	# Alert banner (session state / risk devices / save failure) with its locate entry.
	alert_box=_tag(PanelContainer.new(),"alert"); alert_box.name="Alert"; root.add_child(alert_box)
	var ah := HBoxContainer.new(); alert_box.add_child(ah)
	var av := VBoxContainer.new(); av.size_flags_horizontal=Control.SIZE_EXPAND_FILL; ah.add_child(av)
	alert_title=_tag(_label(av,""),"alert_title"); alert_title.name="AlertTitle"
	alert_body=MoneyLabel.new(); av.add_child(alert_body); _tag(alert_body,"alert_body"); alert_body.name="AlertBody"
	alert_body.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY
	alert_body.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	alert_btn=_tag(_button(ah,"AlertAction","","page/alert",func(): if _alert_action.is_valid(): _alert_action.call()),"btn")
	alert_btn.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	alert_box.visible=false
	state_label=_tag(_label(root,""),"muted"); state_label.name="State"
	message=_tag(_label(root,""),"notice"); message.name="Message"
	scroll=ScrollContainer.new(); scroll.name="Scroll"
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	# Keep the approved operations content width; the vertical bar occupies the
	# existing right margin instead of subtracting pixels from the 658/488 columns.
	scroll_frame=Control.new(); scroll_frame.name="ScrollFrame"
	scroll_frame.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll_frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
	root.add_child(scroll_frame); scroll_frame.add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page_box=VBoxContainer.new(); page_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL; scroll.add_child(page_box)
	page_box.add_theme_constant_override("separation",14)
	scroll_frame.resized.connect(_fit_device_scroll, CONNECT_DEFERRED)
	scroll.sort_children.connect(_fit_device_scroll, CONNECT_DEFERRED)
	scroll.get_v_scroll_bar().value_changed.connect(func(_value): _fit_device_scroll.call_deferred())
	visibility_changed.connect(_fit_device_scroll, CONNECT_DEFERRED)
	confirmation=Confirmation.new(); confirmation.name="ActionConfirmation"; add_child(confirmation)
	confirmation.confirmed.connect(_confirmed)
	confirmation.closed.connect(_confirmation_closed)
	resized.connect(_columns)



func _tag(n: Node, role: String):
	n.set_meta("r3",role)
	return n


static func _label(parent: Node,text_: String) -> Label:
	var l := Label.new(); l.text=text_; l.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY
	l.size_flags_horizontal=Control.SIZE_EXPAND_FILL; parent.add_child(l); return l


## R9g14: a label whose "N 金币" amounts draw as coin icon + N in the label's own colour / alignment.
## R9g14b4: body (default) = prose drawn in the regular body face; value rows pass false (bold key values).
static func _money_label(parent: Node,text_: String,body := true) -> Label:
	var l: Label=MoneyLabel.new(); l.set("follow_label",true); l.set("body_text",body); l.text=text_; l.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY
	l.size_flags_horizontal=Control.SIZE_EXPAND_FILL; parent.add_child(l); return l


static func _button(parent: Node,name_: String,text_: String,key: String,action: Callable) -> Button:
	var b := Button.new(); b.name=name_; b.text=text_; b.set_meta("focus_key",key)
	b.pressed.connect(action); parent.add_child(b); return b


func _section(name_: String) -> VBoxContainer:
	var v := VBoxContainer.new(); v.name=name_; v.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation",14)
	page_box.add_child(v); return v


## A card (PanelContainer, R3 card style) with a title; returns its content column.
func _card(parent: Node, name_: String, title_: String, role := "card") -> VBoxContainer:
	var p := PanelContainer.new(); p.name=name_; _tag(p,role); parent.add_child(p)
	p.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new(); v.name="V"; p.add_child(v)
	v.add_theme_constant_override("separation",4)
	if title_!="":
		var t = _tag(_label(v,title_),"ctitle"); t.name="CardTitle"
	return v


## A key / value row with a hairline under it; returns the value label.
## money (R9g14): the value draws "N 金币" as coin icon + N (MoneyLabel), text kept as is.
func _row(parent: Node, key: String, money := false) -> Label:
	var p := PanelContainer.new(); _tag(p,"row"); parent.add_child(p)
	var h := HBoxContainer.new(); p.add_child(h)
	var k = _tag(_label(h,key),"key"); k.name="Key"
	var v = _tag(_money_label(h,"",false) if money else _label(h,""),"val"); v.name="Value"
	v.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	v.set_meta("row",p)
	return v


## A transparent button over a whole card (the card stays the layout; the button takes clicks / focus).
func _overlay(parent: Node, name_: String, key: String, action: Callable) -> Button:
	var b := _button(parent,name_,"",key,action)
	_tag(b,"overlay")
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	if not parent is Container: b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return b


func _two_columns(parent: Node, name_: String) -> Array:
	var h := HBoxContainer.new(); h.name=name_; parent.add_child(h)
	h.add_theme_constant_override("separation",18)
	var a := VBoxContainer.new(); a.name="Left"; a.size_flags_horizontal=Control.SIZE_EXPAND_FILL; h.add_child(a)
	var b := VBoxContainer.new(); b.name="Right"; b.size_flags_horizontal=Control.SIZE_EXPAND_FILL; h.add_child(b)
	a.add_theme_constant_override("separation",14); b.add_theme_constant_override("separation",14)
	return [a,b,h]


func _build() -> void:
	_build_region()
	_build_research()
	_build_operations()
	_build_devices()
	_built=true
	apply_ui_skin(get_theme_default_font_size() / 16.0)


func _build_region() -> void:
	panels["region"]=_section("Region")
	region_grid=GridContainer.new(); region_grid.name="RegionGrid"; region_grid.columns=3
	region_grid.set_meta("r3_gap",14)  # R9d3 §3: column / row gap 14
	panels["region"].add_child(region_grid)
	for f in host.cat.field_order:
		var card := PanelContainer.new(); card.name="Card_"+f; _tag(card,"rcard"); region_grid.add_child(card)
		card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		card.clip_children=CanvasItem.CLIP_CHILDREN_AND_DRAW  # image clipped to the rounded top (R9d3 §3)
		var col := VBoxContainer.new(); col.add_theme_constant_override("separation",0); card.add_child(col)
		var cover := _cover(col,f)
		cover["box"].set_meta("r3_h",154); cover["box"].set_meta("r3_h_wide",260)
		region_thumbs[f]=cover["thumb"]; cover["thumb"].set_art_theme(_art_theme)
		_overlay(cover["box"],"Detail_"+f,"page/region/"+f+"/detail",show_region.bind(f))
		var foot := PanelContainer.new(); foot.name="Foot"; _tag(foot,"rfoot"); col.add_child(foot)
		foot.set_meta("r3_h",60); foot.set_meta("r3_h_wide",68)
		var fh := HBoxContainer.new(); foot.add_child(fh)
		var fv := VBoxContainer.new(); fv.size_flags_horizontal=Control.SIZE_EXPAND_FILL; fh.add_child(fv)
		fv.add_theme_constant_override("separation",1); fv.alignment=BoxContainer.ALIGNMENT_CENTER
		var name_ = _tag(_label(fv,_fname(f)),"rname"); name_.name="Name"
		# R9g (A3a REG-LIST): the fee is a coin icon + amount, not the word 金币.
		var line := HBoxContainer.new(); line.name="Line"; fv.add_child(line)
		line.add_theme_constant_override("separation",3)
		var details = _tag(_label(line,""),"rstat_w"); details.name="Details"
		details.size_flags_horizontal=Control.SIZE_FILL
		var fee_coin := TextureRect.new(); fee_coin.name="FeeCoin"; fee_coin.set_meta("r3","fee_coin"); line.add_child(fee_coin)
		fee_coin.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; fee_coin.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		fee_coin.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		var fee = _tag(_label(line,""),"rstat"); fee.name="Fee"; fee.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var b = _tag(_button(fh,"Card_"+f,"","page/region/"+f,_card_action.bind(f)),"gold_r")
		b.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		var stats := Label.new(); stats.name="Stats"; stats.text="实绩：待统计"; stats.visible=false; card.add_child(stats)
		region_cards[f]={"container":card,"name":name_,"button":b,"details":details,"fee":fee,"fee_coin":fee_coin,"stats":stats,"caption":cover["caption"],"foot":foot,"cover":cover["box"]}
	# Detail / 启用条件 (one field at a time).
	region_view=VBoxContainer.new(); region_view.name="RegionDetail"; panels["region"].add_child(region_view)
	var cols := _two_columns(region_view,"Columns")
	var big := PanelContainer.new(); big.name="RegionCard"; _tag(big,"card0"); cols[0].add_child(big)
	var bv := VBoxContainer.new(); bv.add_theme_constant_override("separation",0); big.add_child(bv)
	var cover := _cover(bv,host.cat.field_order[0])
	rd_thumb=cover["thumb"]; rd_caption=cover["caption"]
	cover["box"].set_meta("r3_h",260)
	var foot := PanelContainer.new(); _tag(foot,"foot"); bv.add_child(foot)
	var fh := HBoxContainer.new(); foot.add_child(fh)
	var fv := VBoxContainer.new(); fv.size_flags_horizontal=Control.SIZE_EXPAND_FILL; fh.add_child(fv)
	rd_name=_tag(_label(fv,""),"name"); rd_sub=_tag(_money_label(fv,""),"small")
	rd_card_btn=_tag(_button(fh,"RegionCardAction","","page/region/detail/card",func():
		var q: Dictionary=host.session.field_enable_quote(region_detail)
		if World.field_rec(host.session.world,region_detail)["enabled"] or q["ok"]: _card_action(region_detail)
		else: show_tech(host.cat.fields[region_detail]["unlock"])),"gold_s")
	rd_card_btn.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var terrain := _card(cols[0],"Terrain","地形与建设空间")
	rd_terrain=_tag(R3.cjk_wrap(_label(terrain,"")),"body")  # R9g14b7 (B1): word-bound wrapping + R3.cjk line-break protection (REG-LOCKED 110 / REG-DETAIL 。)
	var next := _card(cols[1],"Next","")
	rd_next_title=_tag(_label(next,""),"ctitle")
	for k in ["a","b","c"]: rd_rows[k]=_row(next,"",true)
	rd_reasons=_tag(_money_label(next,""),"muted"); rd_reasons.name="Reasons"
	var acts := HFlowContainer.new(); acts.name="Actions"; next.add_child(acts)
	acts.add_theme_constant_override("h_separation",8)
	rd_enter=_tag(_button(acts,"EnterField","进入场地","page/region/detail/enter",func(): enter_field(region_detail)),"btn")
	rd_research=_tag(_button(acts,"ShowUnlock","查看研究条件","page/region/detail/research",func(): show_tech(host.cat.fields[region_detail]["unlock"])),"btn")
	rd_expand=_tag(_button(acts,"ShowExpansion","查看扩建条件","page/region/detail/expand",_detail_expand),"gold")
	rd_enable=_tag(_button(acts,"Enable","启用…","page/region/detail/enable",func(): activate_card(region_detail)),"gold")
	var ops := _card(cols[1],"RegionOps","")
	rd_ops_title=_tag(_label(ops,""),"ctitle")
	rd_ops=_tag(R3.cjk_wrap(_label(ops,"")),"body")  # R9g14b7 (B1): word-bound wrapping + R3.cjk line-break protection (REG-LOCKED 。)
	rd_stats=_tag(_money_label(ops,""),"small"); rd_stats.name="RegionStats"
	region_view.visible=false


## Field art with the terrain caption over its lower edge.
func _cover(parent: Node, f: String) -> Dictionary:
	var box := Control.new(); box.name="Cover"; box.clip_contents=true; parent.add_child(box)
	box.set_meta("r3_h",150)
	var bgc := ColorRect.new(); bgc.color=Color("#0f1a1f"); bgc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bgc.mouse_filter=Control.MOUSE_FILTER_IGNORE; box.add_child(bgc)
	var thumb := Thumbnail.new(); thumb.cover=true; box.add_child(thumb); thumb.setup(host.cat,f)
	thumb.custom_minimum_size=Vector2.ZERO
	thumb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cap := Label.new(); cap.name="Caption"; box.add_child(cap)
	cap.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	cap.grow_vertical=Control.GROW_DIRECTION_BEGIN
	cap.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_tag(cap,"caption")
	cap.text=_terrain_text(f)
	return {"box":box,"thumb":thumb,"caption":cap}


func _build_research() -> void:
	panels["research"]=_section("Research")
	research_grid=GridContainer.new(); research_grid.name="ResearchGrid"; research_grid.columns=4
	research_grid.add_theme_constant_override("h_separation",12); research_grid.add_theme_constant_override("v_separation",12)
	panels["research"].add_child(research_grid)
	for nid in host.cat.node_order:
		var n: Dictionary=host.cat.nodes[nid]
		var card := PanelContainer.new(); card.name="Tech_"+nid; _tag(card,"card"); research_grid.add_child(card)
		card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var v := VBoxContainer.new(); v.add_theme_constant_override("separation",2); card.add_child(v)
		_tag(_label(v,"T%d 阶段 · %s" % [n["stage"],nid]),"small").name="Kicker"
		_tag(_label(v,n["name"]),"name").name="Name"
		var status = _tag(_label(v,""),"research_status"); status.name="Status"
		_tag(_label(v,"前置："+("无" if n["prereqs"].is_empty() else "、".join(n["prereqs"]))),"small").name="Pre"
		var info = _tag(_label(v,""),"small"); info.name="Info"
		var b := _overlay(card,"Research_"+nid,"page/research/"+nid,show_tech.bind(nid))
		b.tooltip_text=nid+" "+n["name"]
		research_cards[nid]={"button":b,"info":info,"status":status,"container":card}
	research_view=VBoxContainer.new(); research_view.name="ResearchDetail"; panels["research"].add_child(research_view)
	var top := HBoxContainer.new(); research_view.add_child(top)
	rs_all=_tag(_button(top,"AllTech","‹ 全部科技","page/research/all",show_tech.bind("")),"chip")
	var cols := _two_columns(research_view,"Columns")
	var left := _card(cols[0],"TechCard","")
	rs_title=_tag(_label(left,""),"ctitle")
	for k in [["need","需要研究点"],["have","当前研究点"],["short","缺额"],["pre","全部前置"]]: rs_rows[k[0]]=_row(left,k[1])
	rs_reasons=_tag(_label(left,""),"muted"); rs_reasons.name="Reasons"
	var acts := HFlowContainer.new(); acts.name="Actions"; left.add_child(acts)
	acts.add_theme_constant_override("h_separation",8)
	rs_locates=HFlowContainer.new(); rs_locates.name="Locates"; acts.add_child(rs_locates)
	rs_locates.add_theme_constant_override("h_separation",8)
	research_go=_tag(_button(acts,"ResearchGo","研究…","page/research/go",func(): research_request(tech_detail)),"gold")
	var right := _card(cols[1],"TechNotes","研究说明")
	rs_effects=_tag(R3.cjk_wrap(_label(right,"")),"body"); rs_effects.name="Effects"  # R9g14b7 (B1): word-bound wrapping + R3.cjk line-break protection (RES-DETAIL 倒计时)
	rs_note=_tag(R3.cjk_wrap(_label(right,R3.cjk(NOTE_FULL))),"note_body")  # R9g14b3: body size, muted colour (RES-DETAIL); b7: B1 (RES-LOCKED 显示)
	rs_note.name="SaveNote"
	research_view.visible=false


func _build_operations() -> void:
	panels["operations"]=_section("Operations")
	var cols := _two_columns(panels["operations"],"Columns")
	cols[0].size_flags_stretch_ratio=658.0/488.0
	# Display-only copy of the existing hash-checked fixed market table; no economy changes.
	var market_path: String=Catalog.DEFAULT_DIR.path_join("economy-time.json")
	if FileAccess.get_sha256(market_path)==Catalog.FILE_SHA["economy-time.json"]:
		var table=JSON.parse_string(FileAccess.get_file_as_string(market_path))
		if table is Dictionary: _market_display_phases=table.get("phases",[])
	ops_path=SupplyPath.new(); ops_path.name="FlowPath"; cols[0].add_child(ops_path)
	ops_path.title.text="实时流向"
	ops_path_note=Label.new(); ops_path_note.name="PathNote"; ops_path_note.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY
	ops_path.get_node("V").add_child(ops_path_note); _tag(ops_path_note,"body")
	var market := _card(cols[0],"Market","经营时段")
	# Keep current market facts in the first viewport even when an alert is present.
	cols[0].move_child(market.get_parent(),0)
	for k in [["clock","当前经营时间"],["phase","时段"],["p0","居民电价"],["demand0","居民需求倍率"],["next","下一时段"],["p1","商业电价"],["p2","工业电价"],["sun","日照系数"]]:
		ops_rows[k[0]]=_row(market,k[1],k[0] in ["p0","p1","p2"])
	market_text=_label(market,""); market_text.name="FixedMarket"; market_text.visible=false
	var policy := _card(cols[1],"Policy","本场策略")
	for k in [["priority","优先级"],["auto","自动维护"],["paused","本场发电"]]: policy_rows[k[0]]=_row(policy,k[1])
	var controls := HFlowContainer.new(); controls.name="Controls"; policy.add_child(controls)
	controls.add_theme_constant_override("h_separation",8); controls.add_theme_constant_override("v_separation",8)
	for cmd in ["priority","auto_maint","paused"]:
		operation_buttons[cmd]=_tag(_button(controls,"Field_"+cmd,cmd,"page/operations/"+cmd,field_action.bind(cmd)),"gold" if cmd=="paused" else "btn")
	risk_button=_tag(_button(controls,"Risks","定位风险设备","page/operations/risks",show_risks),"btn")
	var cash := _card(cols[1],"Cash","当前经营结果")
	cash_title=cash.get_node("CardTitle")
	for k in [["coins","资金"],["rp","研究点"]]: cash_rows[k[0]]=_row(cash,k[1],k[0]=="coins")
	event_text=_tag(_money_label(cash,""),"small"); event_text.name="Events"
	var event_nav := HFlowContainer.new(); cash.add_child(event_nav)
	event_nav.add_theme_constant_override("h_separation",8)
	_tag(_button(event_nav,"EventsLatest","最新明细","page/operations/events/latest",events_latest),"btn")
	_tag(_button(event_nav,"EventsOlder","更早明细","page/operations/events/older",events_older),"btn")
	var detail := _card(panels["operations"],"FlowDetail","经营明细（最近一经营秒与近 60 秒实绩）")
	operations_text=_tag(_money_label(detail,""),"small")
	# FT-10 H: the flow section anchor (ops.field/Fxx/flow). Click focus only: not in the Tab ring; shown
	# highlighted while it holds the focus (the help resolver focuses it).
	operations_text.name="OperationsFlow"; operations_text.set_meta("focus_key","page/operations/flow")
	operations_text.focus_mode=Control.FOCUS_CLICK
	var flow_focus := StyleBoxFlat.new()
	flow_focus.bg_color=Color(0,0,0,0); flow_focus.draw_center=false; flow_focus.border_color=R3.C_GOLD
	flow_focus.set_border_width_all(2)
	operations_text.focus_entered.connect(func(): operations_text.add_theme_stylebox_override("normal",flow_focus); ops_detail=true; invalidate())
	operations_text.focus_exited.connect(func(): operations_text.remove_theme_stylebox_override("normal"))
	# UI-IMPL-R3 S1b: the round entry. It closes this page and opens the existing new-round confirmation.
	var round_ := _card(panels["operations"],"Round","本轮")
	round_note=_tag(_label(round_,"结束后金币重置，清除设备、已购土地、已付费启用的场地和各场开关；保留科技、研究点、成就和图纸。确认框会逐项说明。"),"muted")
	round_note.name="RoundNote"
	var rh := HBoxContainer.new(); round_.add_child(rh)
	round_button=_tag(_button(rh,"EndRound","结束本轮…","page/operations/round",func():
		close()
		host._open_new_round()),"btn")


func _build_devices() -> void:
	panels["devices"]=_section("Devices")
	# Isolated review candidate: approved outside-scroll filter choice; reserve actual row height.
	var page_root := get_node("Margins/Root")
	device_filter_bar=VBoxContainer.new(); device_filter_bar.name="DeviceFilters"
	device_filter_bar.add_theme_constant_override("separation",6)
	page_root.add_child(device_filter_bar); page_root.move_child(device_filter_bar,scroll_frame.get_index())
	var filters := HFlowContainer.new(); filters.name="Filters"; device_filter_bar.add_child(filters)
	filters.add_theme_constant_override("h_separation",6); filters.add_theme_constant_override("v_separation",6)
	type_filter=OptionButton.new(); type_filter.name="TypeFilter"; filters.add_child(type_filter); _tag(type_filter,"chip_on")
	type_filter.add_item("全部 %d 类" % host.cat.kind_order.size())
	for k in host.cat.kind_order: type_filter.add_item(k+" "+host.cat.kinds[k]["name"])
	type_filter.item_selected.connect(func(_i): _page_index=0; invalidate())
	state_filter=OptionButton.new(); state_filter.name="StateFilter"; filters.add_child(state_filter); _tag(state_filter,"chip")
	for text_ in ["全部状态","正常","正常耗尽","热损坏","维修中","风险设备"]: state_filter.add_item(text_)
	state_filter.item_selected.connect(func(_i): _page_index=0; invalidate())
	_tag(_button(filters,"ClearFilter","清除筛选","page/devices/filter/clear",clear_filters),"chip")
	selection_notice=_tag(Label.new(),"chiplabel"); selection_notice.name="Count"; filters.add_child(selection_notice)
	paging=HBoxContainer.new(); paging.name="Paging"; filters.add_child(paging)
	_tag(_button(paging,"Previous","上一页","page/devices/previous",device_page.bind(-1)),"chip")
	_tag(_button(paging,"Next","下一页","page/devices/next",device_page.bind(1)),"chip")
	filter_note=_tag(_label(device_filter_bar,""),"muted"); filter_note.name="FilterNote"
	catalog_card=PanelContainer.new(); catalog_card.name="Catalog"; _tag(catalog_card,"card"); panels["devices"].add_child(catalog_card)
	catalog_detail=_tag(_money_label(catalog_card,""),"small")
	dev_empty=PanelContainer.new(); dev_empty.name="Empty"; _tag(dev_empty,"empty"); panels["devices"].add_child(dev_empty)
	var ev := VBoxContainer.new(); ev.alignment=BoxContainer.ALIGNMENT_CENTER; dev_empty.add_child(ev)
	ev.add_theme_constant_override("separation",12)
	var eicon := TextureRect.new(); eicon.name="Icon"; ev.add_child(eicon); _tag(eicon,"empty_icon")
	eicon.set_meta("icon","devices")
	eicon.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	dev_empty_title=_tag(_label(ev,""),"empty_title")
	dev_empty_body=_tag(_money_label(ev,""),"empty_body")  # R9g14b3: "（360 金币，1×1）" draws as coin icon + 360
	var eh := HBoxContainer.new(); eh.alignment=BoxContainer.ALIGNMENT_CENTER; ev.add_child(eh)
	dev_empty_btn=_tag(_button(eh,"EmptyAction","","page/devices/empty",func(): if _dev_empty_action.is_valid(): _dev_empty_action.call()),"gold")
	dev_body=HBoxContainer.new(); dev_body.name="Table"; panels["devices"].add_child(dev_body)
	dev_body.add_theme_constant_override("separation",18)
	var left_clip:=DeviceColumnClip.new(); left_clip.size_flags_horizontal=Control.SIZE_EXPAND_FILL; left_clip.size_flags_stretch_ratio=1.35
	dev_body.add_child(left_clip); device_columns.append(left_clip)
	var left:VBoxContainer=left_clip.body
	var head := PanelContainer.new(); head.name="Head"; _tag(head,"thead"); left.add_child(head)
	var hh := HBoxContainer.new(); head.add_child(hh)
	for c in [["设备",3.2],["占地",1.0],["状态",1.2]]:
		var l = _tag(_label(hh,c[0]),"key"); l.size_flags_stretch_ratio=c[1]
	device_list=VBoxContainer.new(); device_list.name="DeviceList"; left.add_child(device_list)
	device_list.add_theme_constant_override("separation",0)
	device_list.sort_children.connect(_fit_device_scroll, CONNECT_DEFERRED)
	dev_body.sort_children.connect(_fit_device_scroll, CONNECT_DEFERRED)
	var right_clip:=DeviceColumnClip.new(); right_clip.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	dev_body.add_child(right_clip); device_columns.append(right_clip)
	var right:VBoxContainer=right_clip.body
	right.add_theme_constant_override("separation",14)
	var card := _card(right,"DeviceCard","")
	dev_card=card.get_parent()
	dev_title=_tag(_label(card,""),"ctitle"); dev_title.name="DeviceTitle"
	var hero := HBoxContainer.new(); card.add_child(hero)
	hero.add_theme_constant_override("separation",12)
	dev_icon=TextureRect.new(); dev_icon.name="Icon"; dev_icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	dev_icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED; hero.add_child(dev_icon); _tag(dev_icon,"hero_icon")
	dev_size=_tag(_label(hero,""),"hero"); dev_size.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	for k in [["level","等级"],["state","状态"],["heat","热量"],["life","剩余寿命"],["stock","库存"],["upgrade","升级资格"]]:
		dev_rows[k[0]]=_row(card,k[1])
	var actions := HFlowContainer.new(); actions.name="DeviceActionDock"; page_root.add_child(actions)
	device_action_dock=actions
	actions.add_theme_constant_override("h_separation",8); actions.add_theme_constant_override("v_separation",8)
	for a in [["locate","地图定位"],["move","移动"],["upgrade","逐座升级…"],["gen_on","切换发电"],["repair","维修…"],["cancel_repair","取消维修…"],["sell","出售…"]]:
		device_actions[a[0]]=_tag(_button(actions,"Device_"+a[0],a[1],"page/devices/action/"+a[0],device_action.bind(a[0])),"btn")
	var full := _card(right,"DeviceFull","完整详情")
	dev_full=full.get_parent()
	device_detail=_tag(_money_label(full,""),"small"); device_detail.name="DeviceDetails"


func apply_ui_skin(s: float) -> void:
	_ui_s=s
	var m: MarginContainer=get_node_or_null("Margins")
	if m!=null:
		for side in ["left","right"]: m.add_theme_constant_override("margin_"+side,roundi(26*s))
		m.add_theme_constant_override("margin_top",roundi(18*s)); m.add_theme_constant_override("margin_bottom",roundi(12*s))
	_skin(self,s)
	# R9d3 §3 header geometry (1280 @100: separator y144, tabs y161 h37, back h35, grid rows from y214).
	var bar: Control=get_node_or_null("Margins/Root/Tabs")
	if bar!=null:
		bar.custom_minimum_size.y=42 if _wide() and is_equal_approx(s,1.0) else roundi(44*s)  # 37 tab + 3 / 4 so the tabs sit at y161 and the grid at y214
		for i in 4:
			nav[PAGES[i]].custom_minimum_size.y=roundi(37*s); nav[PAGES[i]].size_flags_vertical=Control.SIZE_SHRINK_CENTER
	if back!=null: back.custom_minimum_size.y=roundi(35*s)
	if ops_path!=null:
		ops_path.set_skin(s,false); ops_path.title.text="实时流向"
	_columns()
	_refresh_tabs()
	invalidate()


## R3 look by role meta (set at build time); re-run when the UI scale or the page changes.
func _skin(n: Node, s: float) -> void:
	var role: String=n.get_meta("r3","")
	var body_fs := (20 if s > 1.2 else (18 if s > 1.05 else 16)) if _wide() else roundi(14 * s)
	match role:
		"h1":  # R9d3 §3: 24 / 600 at 1280, 26 at the 1920 layout
			n.add_theme_font_override("font",R3.bold(get_theme_default_font())); n.add_theme_font_size_override("font_size",roundi((26 if _wide() else 24)*s))
			n.add_theme_color_override("font_color",R3.C_TEXT)
		"sub","muted": R3.muted(n,s,13)
		"small": R3.muted(n,s,12)
		"notice":
			n.add_theme_font_size_override("font_size",roundi(13*s)); n.add_theme_color_override("font_color",R3.C_GOLD)
		"ctitle":
			n.add_theme_font_override("font",R3.bold(get_theme_default_font())); n.add_theme_font_size_override("font_size",body_fs)
			n.add_theme_color_override("font_color",Color("#c9d3da"))
		"name":
			n.add_theme_font_override("font",R3.bold(get_theme_default_font())); n.add_theme_font_size_override("font_size",roundi(15*s))
			n.add_theme_color_override("font_color",R3.C_TEXT)
		"note_body":  # R9g14b3 RES-DETAIL grey note: same size as the body text, only the colour is muted
			n.add_theme_font_size_override("font_size",body_fs); n.add_theme_color_override("font_color",R3.C_MUTED)
		"key","body":
			n.add_theme_font_size_override("font_size",body_fs); n.add_theme_color_override("font_color",R3.C_TEXT)
		"research_status":
			var tone: String=n.get_meta("tone","idle")
			n.add_theme_font_override("font",R3.bold(get_theme_default_font()))
			n.add_theme_font_size_override("font_size",body_fs)
			n.add_theme_color_override("font_color",R3.TONE_TEXT[tone])
			n.add_theme_stylebox_override("normal",R3.flat(R3.TONE_BG[tone],R3.TONE_EDGE[tone],s,5,Vector4(8,3,8,3)))
		"val","status":
			n.add_theme_font_override("font",R3.bold(get_theme_default_font())); n.add_theme_font_size_override("font_size",body_fs)
			n.add_theme_color_override("font_color",R3.C_TEXT)
		"hero":
			n.add_theme_font_override("font",R3.bold(get_theme_default_font())); n.add_theme_font_size_override("font_size",roundi(17*s))
			n.add_theme_color_override("font_color",R3.C_TEXT)
		"caption":  # R9d3 §3: 12 px / 400 on a dark bottom gradient (R9g: real gradient; end alphas needs-design)
			n.add_theme_font_size_override("font_size",roundi(12*s))
			n.add_theme_color_override("font_color",Color("#f4f1e8"))
			# R9d4 §4 caption.scrim: #0A1A1B00 -> #0A1A1BD9, band 48 / 56 / 64 high (UI 100 / 125 / 150), text at its foot.
			var cb = R3.grad(Color("#0A1A1B00"),Color("#0A1A1BD9"),Color(0,0,0,0),s,0,Vector4.ZERO,0)
			n.custom_minimum_size.y=64 if s>=1.4 else (56 if s>=1.2 else 48)
			n.vertical_alignment=VERTICAL_ALIGNMENT_BOTTOM
			cb.border=0
			cb.content_margin_left=roundi(12*s); cb.content_margin_top=roundi(6*s); cb.content_margin_bottom=roundi(6*s)
			n.add_theme_stylebox_override("normal",cb)
		"alert_title":
			n.add_theme_font_override("font",R3.bold(get_theme_default_font())); n.add_theme_font_size_override("font_size",body_fs)
			n.add_theme_color_override("font_color",Color("#f6b3aa"))
		"alert_body":
			n.add_theme_font_size_override("font_size",roundi(13*s)); n.add_theme_color_override("font_color",Color("#ecc9c3"))
		"empty_title":
			n.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			n.add_theme_font_override("font",R3.bold(get_theme_default_font())); n.add_theme_font_size_override("font_size",roundi(17*s))
			n.add_theme_color_override("font_color",R3.C_TEXT)
		"empty_body":
			n.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; R3.muted(n,s,14)
		"empty_icon":
			n.texture=UIArt.texture("icon-"+String(n.get_meta("icon","empty")),s*2.0)
			n.custom_minimum_size=Vector2.ONE*roundi(48*s); n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			n.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		"hero_icon": n.custom_minimum_size=Vector2.ONE*roundi(52*s)
		"chiplabel":
			n.add_theme_font_size_override("font_size",roundi(13*s)); n.add_theme_color_override("font_color",R3.C_TEXT)
			n.add_theme_stylebox_override("normal",R3.flat(R3.C_CARD,Color("#3a4a54"),s,4,Vector4(8,4,8,4)))
		"card": n.add_theme_stylebox_override("panel",R3.flat(R3.C_CARD,R3.C_CARD_EDGE,s,10,Vector4(14,12,14,14)))
		"card0": n.add_theme_stylebox_override("panel",R3.flat(R3.C_CARD,R3.C_CARD_EDGE,s,10,Vector4(0,0,0,0)))
		"rcard":  # R9d3 §3 REG-LIST card: radius 10, 1 px #35515C, #162831
			var rc := StyleBoxFlat.new(); rc.bg_color=Color("#162831"); rc.border_color=Color("#35515C")
			rc.set_border_width_all(maxi(1,roundi(s))); rc.set_corner_radius_all(roundi(10*s)); rc.anti_aliasing=true
			for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: rc.set_content_margin(side,maxi(1,roundi(s)))
			n.add_theme_stylebox_override("panel",rc)
		"rfoot": n.add_theme_stylebox_override("panel",_pad_box(s,Vector4(12,10,12,10)))
		"rname":  # R9d3 §3: 14 / 600 at 1280, 16 at the 1920 layout
			n.add_theme_font_override("font",R3.bold(get_theme_default_font())); n.add_theme_font_size_override("font_size",roundi((16 if _wide() else 14)*s))
			n.add_theme_color_override("font_color",R3.C_TEXT)
		"fee_coin":
			n.texture=UIArt.texture("icon-coins",s); n.custom_minimum_size=Vector2.ONE*(20 if s>1.2 else (18 if s>1.05 else 16))
		"rstat_w":  # the status text before the fee icon: whole width, one line, never clipped
			R3.muted(n,s,11); n.autowrap_mode=TextServer.AUTOWRAP_OFF
		"rstat":
			R3.muted(n,s,11); n.autowrap_mode=TextServer.AUTOWRAP_OFF; n.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
			n.clip_text=true
		"foot": n.add_theme_stylebox_override("panel",_pad_box(s,Vector4(14,10,12,12)))
		"row":
			var rb := StyleBoxFlat.new(); rb.bg_color=Color(0,0,0,0); rb.border_color=Color("#2b3a44")
			rb.border_width_bottom=maxi(1,roundi(s)); rb.content_margin_top=roundi(8*s); rb.content_margin_bottom=roundi(8*s)
			n.add_theme_stylebox_override("panel",rb)
		"alert": n.add_theme_stylebox_override("panel",R3.flat(Color("#3f2427"),Color("#a5524d"),s,8,Vector4(14,10,14,10)))
		"empty": n.add_theme_stylebox_override("panel",R3.flat(Color("#16232b"),Color("#3a4a54"),s,10,Vector4(24,48,24,48)))
		"thead": n.add_theme_stylebox_override("panel",R3.flat(Color("#1d2c36"),Color("#1d2c36"),s,0,Vector4(12,10,12,10)))
		"gold","gold_s": _gold(n,s,role=="gold_s")
		"gold_r":  # R9d3 §3 card button 74x29, 12 px / 600
			_gold(n,s,true); n.add_theme_font_size_override("font_size",roundi(12*s))
			n.custom_minimum_size=Vector2(roundi(74*s),roundi(29*s))
			for slot in ["normal","hover","pressed","hover_pressed","disabled"]:
				var st: StyleBox=n.get_theme_stylebox(slot); if st!=null: st.content_margin_top=0; st.content_margin_bottom=0
		"btn": _secondary(n,s)
		"tab": _secondary(n,s,Vector4(16,7,16,7))
		"chip","chip_on": _chip(n,s,role=="chip_on")
		"overlay": _overlay_skin(n,s)
	if n.has_meta("r3_h") and n is Control:
		var hh: int=int(n.get_meta("r3_h_wide")) if n.has_meta("r3_h_wide") and _wide() else int(n.get_meta("r3_h"))
		n.custom_minimum_size.y=roundi(hh*s)
	if n.has_meta("r3_gap") and n is GridContainer:
		n.add_theme_constant_override("h_separation",roundi(int(n.get_meta("r3_gap"))*s)); n.add_theme_constant_override("v_separation",roundi(int(n.get_meta("r3_gap"))*s))
	for c in n.get_children(): _skin(c,s)


static func _pad_box(s: float, pad: Vector4) -> StyleBoxEmpty:
	var b := StyleBoxEmpty.new()
	b.content_margin_left=roundi(pad.x*s); b.content_margin_top=roundi(pad.y*s)
	b.content_margin_right=roundi(pad.z*s); b.content_margin_bottom=roundi(pad.w*s)
	return b


func _gold(b: Button, s: float, small := false) -> void:
	R3.primary(b, s, Vector4(10, 5, 10, 5) if small else Vector4(14, 7, 14, 7))
	b.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	b.add_theme_font_size_override("font_size", roundi((13 if small else 14) * s))


func _secondary(b: Button, s: float, pad := Vector4(12,6,12,6)) -> void:
	for slot in ["normal","hover","pressed","hover_pressed","focus"]:
		var st := R3.flat(Color("#22313b") if slot=="hover" else Color("#18242c"),Color("#3a4a54"),s,6,pad)
		if slot=="focus": st.draw_center=false; st.border_color=R3.C_GOLD
		b.add_theme_stylebox_override(slot,st)
	b.add_theme_stylebox_override("disabled",R3.flat(Color("#151f26"),Color("#2b3a44"),s,6,pad))
	for k in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
		b.add_theme_color_override(k,R3.C_TEXT)
	b.add_theme_color_override("font_disabled_color",Color("#77858f"))
	b.add_theme_font_size_override("font_size",roundi(14*s))


func _selected_tab(b: Button, s: float) -> void:
	var st := R3.flat(Color("#2e2c22"),Color("#a8864a"),s,6,Vector4(16,7,16,7))
	for slot in ["normal","hover","pressed","hover_pressed"]: b.add_theme_stylebox_override(slot,st)
	for k in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
		b.add_theme_color_override(k,R3.C_GOLD)


func _chip(b: Control, s: float, on: bool) -> void:
	var bg := Color("#3a3220") if on else R3.C_CARD
	var edge := Color("#8a6d3a") if on else Color("#3a4a54")
	for slot in ["normal","hover","pressed","hover_pressed","focus","disabled"]:
		var st := R3.flat(bg.lightened(0.06) if slot=="hover" else bg,R3.C_GOLD if slot=="focus" else edge,s,4,Vector4(8,4,8,4))
		b.add_theme_stylebox_override(slot,st)
	for k in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
		b.add_theme_color_override(k,R3.C_GOLD if on else R3.C_TEXT)
	b.add_theme_font_size_override("font_size",roundi(13*s))


func _overlay_skin(b: Button, s: float) -> void:
	b.flat=true
	b.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	b.add_theme_stylebox_override("pressed",StyleBoxEmpty.new())
	b.add_theme_stylebox_override("disabled",StyleBoxEmpty.new())
	var hv := StyleBoxFlat.new(); hv.bg_color=Color(1,1,1,0.04); hv.set_corner_radius_all(roundi(10*s))
	b.add_theme_stylebox_override("hover",hv); b.add_theme_stylebox_override("hover_pressed",hv)
	var fc := StyleBoxFlat.new(); fc.draw_center=false; fc.border_color=R3.C_GOLD; fc.set_border_width_all(maxi(1,roundi(2*s)))
	fc.set_corner_radius_all(roundi(10*s))
	b.add_theme_stylebox_override("focus",fc)


## Grid columns follow the content width (3 region / 4 research cards at 1280 x 100 %).
## R9d3 §3: the 1920 REG-LIST layout (image 260 / copy 68) applies when the page is wide at this UI scale.
func _wide() -> bool:
	return size.x/maxf(_ui_s,0.01) >= 1600.0


func _columns() -> void:
	if not _built: return
	var w: float=size.x-52.0*_ui_s
	if _wide()!=_wide_state:
		_wide_state=_wide()
		for f in region_cards:
			region_cards[f]["name"].add_theme_font_size_override("font_size",roundi((16 if _wide_state else 14)*_ui_s))
			page_title.add_theme_font_size_override("font_size",roundi((26 if _wide_state else 24)*_ui_s))
			for n in [region_cards[f]["foot"],region_cards[f]["cover"]]:
				var hh: int=int(n.get_meta("r3_h_wide")) if _wide_state else int(n.get_meta("r3_h"))
				n.custom_minimum_size.y=roundi(hh*_ui_s)
	region_grid.columns=clampi(int(w/(340.0*_ui_s)),1,3)
	research_grid.columns=clampi(int(w/(250.0*_ui_s)),1,4)


func set_art_theme(t: String) -> void:
	_art_theme=t
	for f in region_thumbs: region_thumbs[f].set_art_theme(t)
	if rd_thumb!=null: rd_thumb.set_art_theme(t)


func open(owner,page_: String) -> void:
	host=owner
	if not _built: _build()
	set_art_theme(host.view.art_theme)
	field_id=host.fid; device_id=host.selected
	# UI-IMPL-R3 R2: a result line of an earlier visit (e.g. 本场设置已保存) does not carry over.
	message.text=""; message.visible=false
	_sync_rect()
	visible=true; show_page(page_)


## The page sits inside the main chrome: below the top bar, right of the rail, above the status bar.
func _sync_rect() -> void:
	if host==null: return
	var top: Control=host.get_node_or_null("Root/TopBar")
	var bar: Control=host.get_node_or_null("Root/StatusBar")
	var origin: Vector2=get_parent().get_global_rect().position if get_parent() is Control else Vector2.ZERO
	var l := 0.0
	if host.get("nav_rail")!=null and host.nav_rail.visible: l=host.nav_rail.get_global_rect().end.x-origin.x
	var t: float=top.get_global_rect().end.y-origin.y if top!=null else 0.0
	var b: float=0.0
	if bar!=null and get_parent() is Control: b=-(get_parent().get_global_rect().end.y-bar.get_global_rect().position.y)
	if not is_equal_approx(offset_left,l) or not is_equal_approx(offset_top,t) or not is_equal_approx(offset_bottom,b):
		offset_left=l; offset_top=t; offset_right=0; offset_bottom=b


func _tab(p: String) -> void:
	# The current tab again goes back from a detail to its list.
	if p==page:
		region_detail=""; tech_detail=""
		invalidate(); return
	show_page(p)


func show_page(p: String) -> void:
	if not PAGES.has(p) or not host.navigation_pages.has(p) or confirmation.visible: return
	page=p; _request_serial+=1
	region_detail=""; tech_detail=""; ops_detail=false
	for k in panels: panels[k].visible=k==page
	device_filter_bar.visible=page=="devices"
	device_action_dock.visible=page=="devices"
	for k in nav:
		nav[k].visible = host.navigation_pages.has(k)
		nav[k].button_pressed=k==page
	apply_ui_skin(get_theme_default_font_size() / 16.0)
	_refresh_tabs()
	scroll.scroll_vertical=0; nav[page].grab_focus()
	if page in ["region","research"]:
		_refresh()
		_dirty=false
	else: invalidate()


func _refresh_tabs() -> void:
	for k in nav:
		if k==page: _selected_tab(nav[k],_ui_s)
		else: _secondary(nav[k],_ui_s,Vector4(16,7,16,7))


## Help anchors land on list controls: leave a detail view first.
func prepare_anchor(key: String) -> void:
	if key.begins_with("page/region/") or key.begins_with("page/research/"):
		region_detail=""; tech_detail=""


func show_region(f: String) -> void:
	if confirmation.visible: return
	region_detail=f
	if rd_thumb.fid!=f: rd_thumb.setup(host.cat,f); rd_thumb.custom_minimum_size=Vector2.ZERO; rd_thumb.set_art_theme(_art_theme)
	rd_caption.text=_terrain_text(f)
	scroll.scroll_vertical=0
	_refresh(); _dirty=false
	for c in [rd_enter,rd_expand,rd_research,rd_enable,rd_card_btn]:
		if c.visible and not c.disabled: c.grab_focus(); return
	nav[page].grab_focus()


func show_tech(nid: String) -> void:
	if confirmation.visible or not host.navigation_pages.has("research"): return
	if nid!="" and not NavigationProgress.research_visible(host.cat, host.session.world["researched"], nid): return
	if page!="research": show_page("research")
	tech_detail=nid
	scroll.scroll_vertical=0
	_refresh(); _dirty=false
	if nid!="": (research_go if not research_go.disabled else rs_all).grab_focus()
	elif research_cards.has(focus_key.get_slice("/",2)): research_cards[focus_key.get_slice("/",2)]["button"].grab_focus()


func change_field(f: String) -> void:
	if confirmation.visible: return
	field_id=f
	var d: Dictionary=World.device(host.session.world,device_id)
	if d.get("field")!=f: device_id=0
	_page_index=0
	if World.field_rec(host.session.world,f)["enabled"]: _set_map_field(f)
	invalidate()


func invalidate() -> void:
	_dirty=true
	_sync_operation_gates()


## Gate commands immediately when entering or invalidating the page. Expensive
## informational refresh still uses the existing 0.2 second cadence.
func _sync_operation_gates() -> void:
	if not _built or host==null or host.session.world.is_empty(): return
	var s=host.session
	var fr: Dictionary=World.field_rec(s.world,field_id)
	var editable: bool=s.state=="ready" and fr.get("enabled",false)
	for k in operation_buttons: operation_buttons[k].disabled=not editable
	operation_buttons["auto_maint"].disabled=not editable or not "T2-01" in s.world["researched"]
	round_button.disabled=not (s.state=="ready" or s.state=="bankrupt")


func _process(dt: float) -> void:
	if not visible or host==null or host.session.world.is_empty(): return
	var start := Time.get_ticks_usec()
	_sync_rect()
	var bar := scroll.get_v_scroll_bar()
	scroll.offset_right=bar.get_combined_minimum_size().x if page=="operations" and bar.visible else 0.0
	_acc+=dt
	if _acc>=0.2:
		_acc=0
		if _dirty or confirmation.visible: _refresh(); _dirty=false
	if page=="region" and _region_left>0:
		var f: String=host.cat.field_order[_region_next]
		var v: Dictionary=host.session.observation_view(f)
		var s = v["latest_step"]
		region_cards[f]["stats"].text="实绩：待统计" if s==null else "实绩 [%s，t=%d→%d] 售电 %s 电量 · 收入 %s 金币；%s" % [Text.SOURCE[s["source"]],s["t_begin"],s["t_end"],Big.fixed(s["metrics"]["sold"],3),Big.fixed(s["metrics"]["income_uC"],6),Text.COMPLETE[v["completeness"]["status"]]]
		if f==region_detail: rd_stats.text=region_cards[f]["stats"].text
		_region_next=(_region_next+1)%6; _region_left-=1
	work_us.append(Time.get_ticks_usec()-start)
	if work_us.size()>256: work_us.pop_front()


func _fname(f: String) -> String:
	return String(host.cat.fields[f].get("name",InfoProjection.ALIASES.get(f,f)))


## UI-IMPL-R3 R9b (R9d §4, user decision 2026-11-02): F01's approved UI caption. Only F01 is overridden (UI text
## only); content name / mask / terrain kinds unchanged, other fields keep the legend-derived caption.
const TERRAIN_CAPTION := {"F01": "开阔草甸 · 林丘环绕"}


## "湖岸…" style caption from the mask: the permanent terrain kinds present (fields.json legend); F01: the
## approved caption (TERRAIN_CAPTION). Used by the region card, the detail cover and the detail terrain sentence.
func _terrain_text(f: String) -> String:
	if TERRAIN_CAPTION.has(f): return TERRAIN_CAPTION[f]
	var fd: Dictionary=host.cat.fields[f]
	var found: PackedStringArray=[]
	for ch in ["~","^","t"]:
		for row in fd["rows"]:
			if String(row).contains(ch): found.append(TERRAIN[ch]); break
	return "开阔平地" if found.is_empty() else " · ".join(found)


static func _coins(c: int) -> String:
	return IncomeSummary.coins_int(c)+" 金币"


func _refresh() -> void:
	var s=host.session; var w: Dictionary=s.world
	state_label.text="%s · 当前配置 t=%d · 已保存检查点 t=%d · %s" % [field_id,w["t"],s.ckpt_t,Text.STATES.get(s.state,s.state)]
	retry_save.visible=s.state=="halted"
	var abnormal: bool=s.state in ["halted","recovering","readonly","bankrupt"]
	if abnormal: state_label.text+="\n"+s.message
	# The state is shown by the alert banner (title = state, body = message); the line keeps the text.
	state_label.visible=false
	message.visible=message.text!=""
	var available_fields: Array = host.cat.field_order.filter(func(f): return World.field_rec(w, f)["enabled"])
	if field_options != available_fields:
		field_options = available_fields
		field_choice.clear()
		for f in field_options:
			field_choice.add_item(f+" · "+_fname(f))
			field_choice.set_item_metadata(field_choice.item_count - 1, f)
	field_choice.select(field_options.find(field_id))
	for tab in nav:
		nav[tab].visible = host.navigation_pages.has(tab)
	field_choice.visible=page in ["operations","devices"]
	_alert("","",Callable(),"")
	if abnormal: _alert(Text.STATES.get(s.state,s.state),s.message,Callable(),"")
	if page=="region": _refresh_region()
	elif page=="research": _refresh_research()
	elif page=="operations": _refresh_operations()
	elif page=="devices": _refresh_devices()
	_refresh_titles()
	if not _sale.is_empty() and confirmation.visible: _refresh_sale()
	_fit_device_scroll.call_deferred()


func _alert(title_: String, body: String, action: Callable, action_text: String) -> void:
	alert_box.visible=title_!=""
	alert_title.text=title_; alert_body.text=body; alert_body.visible=body!=""
	_alert_action=action
	alert_btn.visible=action.is_valid(); alert_btn.text=action_text


func _refresh_titles() -> void:
	var sub: String=field_id+" "+_fname(field_id)+" · 信息与操作"
	match page:
		"region":
			if region_detail=="":
				page_title.text="区域总览"; sub="选择在哪里经营 · 场地预览保留各自地貌"
			else:
				var on: bool=World.field_rec(host.session.world,region_detail)["enabled"]
				page_title.text=_fname(region_detail)+(" · 区域详情" if on else " · 启用条件")
				sub=region_detail+" "+_fname(region_detail)+" · 信息与操作"
		"operations":
			# R9g14b2 (pages-r3 OPS-LIST / OPS-DETAIL / OPS-ALERT): 列表 + 当前经营结果 by default, 详情 + 现金与研究点明细
			# after the player opens the settled detail; 告警 first.
			page_title.text="运营 · 告警" if _risk_count(field_id)>0 else ("运营 · 详情" if ops_detail else "运营 · 列表")
			cash_title.text="现金与研究点明细" if ops_detail else "当前经营结果"
		"research":
			# R9g14 (AUTHORING 页名): 研究 · 告警 / 列表 / 锁定 / 详情. 锁定 = a tech with an unfinished prerequisite.
			if host.session.state=="halted": page_title.text="研究 · 告警"
			elif tech_detail=="": page_title.text="研究 · 列表"
			else: page_title.text="研究 · 锁定" if _tech_locked(tech_detail) else "研究 · 详情"
		"devices":
			var selected_device: Dictionary=World.device(host.session.world,device_id)
			# R9g14: the list is 设备 · 列表; R9g14b2: the empty state is 设备 · 空态 (AUTHORING DEV-EMPTY).
			if selected_device.is_empty(): page_title.text="设备 · 空态" if dev_empty.visible else "设备 · 列表"
			else: page_title.text="设备 · 告警" if _risky(selected_device) else "设备 · 详情"
	page_sub.text=sub


func _refresh_region() -> void:
	var s=host.session; var w: Dictionary=s.world
	_region_left=6
	region_grid.visible=region_detail==""
	region_view.visible=region_detail!=""
	for f in host.cat.field_order:
		var q: Dictionary=s.field_enable_quote(f)
		var b: Button=region_cards[f]["button"]
		region_cards[f]["container"].visible = f == "F01" or q["enabled"] or q["ok"]
		if q["enabled"]:
			region_cards[f]["details"].text="%s · 已启用 · 可建 %d 格" % ["暂停发电" if World.field_rec(w,f)["paused"] else "经营中",World.land_cells(host.cat,w,f)]
			region_cards[f]["details"].set_meta("full",region_cards[f]["details"].text)
			region_cards[f]["fee"].text=""; region_cards[f]["fee_coin"].visible=false
			b.text="进入区域"
		else:
			var free: bool=q["fee_C"]==0
			region_cards[f]["details"].text="待启用 · 初始 %d 格 · 启用费%s" % [q["initial_cell_count"]," 免费" if free else ""]
			region_cards[f]["details"].set_meta("full","待启用 · 初始 %d 格 · 启用费 %s" % [q["initial_cell_count"],"免费" if free else _coins(q["fee_C"])])
			region_cards[f]["fee_coin"].visible=not free
			region_cards[f]["fee"].text="" if free else IncomeSummary.coins_int(q["fee_C"])
			b.text="免费解锁" if f=="F01" and free and q["ok"] else "查看条件"
	if region_detail!="": _refresh_region_detail(region_detail)


## REG-DETAIL (enabled) / REG-LOCKED (启用条件): what is next, every unmet reason, the way to it.
func _refresh_region_detail(f: String) -> void:
	var s=host.session; var w: Dictionary=s.world
	var q: Dictionary=s.field_enable_quote(f)
	var fd: Dictionary=host.cat.fields[f]
	var on: bool=q["enabled"]
	rd_name.text=_fname(f)
	rd_sub.text=String(region_cards[f]["details"].get_meta("full",region_cards[f]["details"].text))
	if not on:
		# R9g14b2 (pages-r3/REG-LOCKED): the card line ends with [coin] 2000 — no 启用费 word, no grouping; 免费 stays.
		rd_sub.text="待启用 · 初始 %d 格 · %s" % [q["initial_cell_count"],"免费" if q["fee_C"]==0 else "%d 金币" % q["fee_C"]]
	# R3 R3 (REG-LOCKED): the card's gold action is 启用… when it can be enabled, else 查看研究条件.
	rd_card_btn.text="进入区域" if on else ("启用…" if q["ok"] else "查看研究条件")
	rd_card_btn.disabled=not on and not q["ok"] and q["missing_tech"].is_empty()
	var blocked := 0
	for row in fd["rows"]:
		for ch in ["~","^","t"]: blocked+=String(row).count(ch)
	# R9g14b8 (W2): "扩建分 N 段，按顺序逐块开放" (was "…逐块开放（N 段）。": a 4-character unbreakable "（3 段）。" left a
	# 2.1 em line end at 1280@150 on REG-DETAIL / REG-LOCKED / FLOW-ACTIVATE).
	R3.cjk_text(rd_terrain, "%s。初始可建 %d 格；扩建分 %d 段，按顺序逐块开放。%s" % [_terrain_text(f).replace("岩峡崖壁", "岩峡崖壁地形"),q["initial_cell_count"],fd["expansions"].size(),"" if blocked==0 else "%d 格永久地形不可建造，扩建不为它们收费。" % blocked])
	var keys: Array=rd_rows.keys()
	rd_enter.visible=on; rd_expand.visible=on
	rd_research.visible=not on; rd_enable.visible=not on
	rd_reasons.text=""
	if on:
		rd_next_title.text="下一步可做什么"
		_set_row(rd_rows["a"],"已购土地","%d 格" % World.land_cells(host.cat,w,f))
		var nxt := ""
		for eid in fd["expansions"]:
			if not eid in World.field_rec(w,f)["expansions_bought"]: nxt=eid; break
		rd_expand.set_meta("eid",nxt)
		if nxt=="":
			_set_row(rd_rows["b"],"下一扩建","已全部扩建")
			_set_row(rd_rows["c"],"扩建费用","—")
			rd_expand.disabled=true
		else:
			var e: Dictionary=host.cat.expansions[nxt]
			_set_row(rd_rows["b"],"下一扩建","%s · 增加 %d 格" % [nxt.get_slice("-",1),e["cells"]])
			var need: PackedStringArray=[]
			if not e["tech"] in w["researched"]: need.append("需 "+e["tech"])
			for pre in e["prereqs"]:
				if not pre in World.field_rec(w,f)["expansions_bought"]: need.append("先购 "+pre.get_slice("-",1))
			_set_row(rd_rows["c"],"扩建费用",_coins(e["cost_C"])+("" if need.is_empty() else " · "+"、".join(need)))
			rd_expand.disabled=false
		rd_ops_title.text="区域经营"
		var m: Array=SupplyPath.states(host.cat,s.eco,w,f)
		var sm: Dictionary=SupplyPath.summary(m)
		R3.cjk_text(rd_ops, "供电路径：%s。进入场地查看设备，或到运营页查看实际收入。" % sm["text"])
		rd_stats.text=region_cards[f]["stats"].text
		rd_stats.visible=true
	else:
		rd_next_title.text="还差什么才能进入"
		var tech: String=fd["unlock"]
		_set_row(rd_rows["a"],"科技条件",("已完成 " if q["missing_tech"].is_empty() else "需完成 ")+tech)
		_set_row(rd_rows["b"],"启用资金","免费" if q["fee_C"]==0 else _coins(q["fee_C"]))
		var have: int=World.coins_uC(w)
		var short: int=q["fee_C"]*1000000-have
		_set_row(rd_rows["c"],"当前资金",_coins(Dec.coins_floor_C(have))+("" if short<=0 else " · 缺 "+_coins(ceili(short/1000000.0))))
		rd_reasons.text="" if q["ok"] else "未满足："+Reasons.join(host.cat,q["reasons"])
		rd_research.disabled=q["missing_tech"].is_empty()
		rd_enable.disabled=not q["ok"]
		rd_enable.text="启用…" if q["ok"] else "启用（不可用）"
		rd_ops_title.text="启用之后"
		R3.cjk_text(rd_ops, "进入独立新场地，只获得初始地块；需在当地建设供电链。不赠送设备，也不迁移其他场地的设备。")
		rd_stats.visible=false
	rd_reasons.visible=rd_reasons.text!=""
	for k in keys: rd_rows[k].get_meta("row").visible=true


static func _set_row(v: Label, key: String, value: String) -> void:
	var p: Control=v.get_meta("row")
	(p.get_child(0).get_node("Key") as Label).text=key
	v.text=value


func _detail_expand() -> void:
	var eid: String=rd_expand.get_meta("eid","")
	if eid!="": open_expansion(region_detail,eid)


## Card button: an enabled field enters the map; otherwise its 启用条件 page opens.
func _card_action(f: String) -> void:
	if World.field_rec(host.session.world,f)["enabled"]:
		focus_key="page/region/"+f
		enter_field(f)
	elif region_detail==f or (f=="F01" and host.session.field_enable_quote(f)["ok"]): activate_card(f)
	else:
		focus_key="page/region/"+f
		show_region(f)


## R9g14: RES-LOCKED = not researched and at least one prerequisite not researched yet.
func _tech_locked(nid: String) -> bool:
	var w: Dictionary=host.session.world
	if nid in w["researched"]: return false
	for pre in host.cat.nodes[nid]["prereqs"]:
		if not pre in w["researched"]: return true
	return false


## Display the exact fixed-point shortage. The command reports RP_SHORT rounded up to whole points.
func _research_blockers(why: Array, short_uRP: int) -> Array[String]:
	var blockers: Array[String] = []
	for reason in why:
		if reason.code=="PREREQ_MISSING":
			var nid: String=reason.arg
			blockers.append("需先研究 %s %s" % [nid,host.cat.nodes[nid].name])
		elif reason.code=="RP_SHORT":
			blockers.append("还差 %s 研究点" % Big.fixed(str(short_uRP),6))
	return blockers


func _refresh_research() -> void:
	var s=host.session; var w: Dictionary=s.world
	research_grid.visible=tech_detail==""
	research_view.visible=tech_detail!=""
	var have: int=Dec.parse(w["rp_uRP"])["v"]
	for nid in host.cat.node_order:
		var card: Dictionary=research_cards[nid]
		card.container.visible=NavigationProgress.research_visible(host.cat,w.researched,nid)
		var n: Dictionary=host.cat.nodes[nid]
		var why: Array=Tech.research_reasons(host.cat,w,nid)
		var blockers:=_research_blockers(why,n.cost_RP*Tech.URP_PER_RP-have)
		var tone: String
		var status: String
		var info: String
		if nid in w.researched:
			tone="idle"
			status="已研究"
			info="当前 %s 研究点 · %s" % [Big.fixed(str(have),6),"初始科技" if n.effects.get("initial",false) else "已生效"]
		elif not why.is_empty():
			var missing: bool=why.any(func(reason): return reason.code=="PREREQ_MISSING")
			tone="bad" if missing else "warn"
			status="缺少前置" if missing else "点数不足"
			info="；".join(blockers)
		elif s.state!="ready":
			tone="idle"
			status="暂不可研究"
			info="只读模式" if s.state=="readonly" else "当前无法执行研究"
		else:
			tone="ok"
			status="可研究"
			info="消耗 %d 研究点" % n.cost_RP
		var st: Label=card.status
		if st.get_meta("tone","")!=tone:
			st.set_meta("tone",tone)
			_skin(st,_ui_s)
		st.text=status
		card.info.text=info
	if tech_detail!="": _refresh_tech(tech_detail)
	if s.state=="halted":
		_alert("研究结果尚未保存","保存故障期间禁用研究，重试成功前不显示已解锁；请点右上角“重试保存”。",Callable(),"")


## RES-DETAIL / RES-LOCKED: cost, current, shortfall, every prerequisite and every unmet reason.
func _refresh_tech(nid: String) -> void:
	var s=host.session; var w: Dictionary=s.world
	var n: Dictionary=host.cat.nodes[nid]
	var done: bool=nid in w["researched"]
	var why: Array=Tech.research_reasons(host.cat,w,nid)
	var have: int=Dec.parse(w["rp_uRP"])["v"]
	var short: int=n["cost_RP"]*1000000-have
	rs_title.text="%s · %s" % [nid,n["name"]]
	rs_rows["need"].text="%d 研究点" % n["cost_RP"]
	rs_rows["have"].text="%s 研究点" % Big.fixed(str(have),6)
	rs_rows["short"].text="0 研究点" if short<=0 or done else "%s 研究点" % Big.fixed(str(short),6)
	rs_rows["pre"].text="无" if n["prereqs"].is_empty() else "、".join(n["prereqs"].map(func(p): return p+("（已完成）" if p in w["researched"] else "（未完成）")))
	rs_reasons.text="" if done or why.is_empty() else "未满足："+"；".join(_research_blockers(why,short))
	rs_reasons.visible=rs_reasons.text!=""
	research_go.text="已研究" if done else ("研究 · %d 研究点…" % n["cost_RP"] if why.is_empty() and s.state=="ready" else "研究（不可用）")
	research_go.disabled=done or s.state!="ready" or not why.is_empty()
	var want: Array=n["prereqs"]
	if rs_locates.get_meta("for","")!=nid:
		for c in rs_locates.get_children(): rs_locates.remove_child(c); c.queue_free()
		for pre in want: _tag(_button(rs_locates,"Locate_"+pre,"定位前置 "+pre,"page/research/"+nid+"/"+pre,locate_tech.bind(pre)),"btn")
		rs_locates.set_meta("for",nid)
		_skin(rs_locates,_ui_s)
	var effect: Array=[]
	# R9g14b4: the player sees the building name only (no kind code G4 / C2 / S1); fields keep "F02 河湾工厂".
	for k in n["unlock_buildings"]: effect.append("解锁 "+host.cat.kinds[k]["name"])
	for f in n["unlock_fields"]: effect.append("启用资格 "+f+" "+_fname(f)+("（已启用）" if World.field_rec(w,f)["enabled"] else "（仍需支付启用费）"))
	var ef: Dictionary=n["effects"]
	if ef.has("max_device_level"): effect.append(LEVEL_TECH_TEXT)
	for pair in [["network_factor","网络能力"],["cooling_factor","散热能力"],["storage_capacity_factor","储能容量"],["research_efficiency_factor","科研效率"],["generator_power_factor","发电能力"]]:
		if ef.has(pair[0]): effect.append(pair[1]+" ×"+str(ef[pair[0]]))
	if ef.has("offline_cap_s"): effect.append("离线有效上限 %d 秒" % int(ef["offline_cap_s"]))
	if ef.has("auto_normal_maintenance_unlocked"): effect.append("可开启自动正常维护（不自动热修）")
	R3.cjk_text(rs_effects, "\n".join(effect) if not effect.is_empty() else "基础科技：本轮起始即生效。")
	R3.cjk_text(rs_note, LEVEL_TECH_NOTE if ef.has("max_device_level") else NOTE_FULL)


func _refresh_operations() -> void:
	var s=host.session; var w: Dictionary=s.world
	var v: Dictionary=s.observation_view(field_id)
	market_text.text="\n".join(Text.market(v,s.eco))
	operations_text.text="\n\n".join(Text.operations(v,s.eco))
	var fr: Dictionary=World.field_rec(w,field_id)
	ops_path.refresh(host.cat,s.eco,w,field_id)
	var sm: Dictionary=SupplyPath.summary(ops_path.model)
	ops_path_note.text=sm["text"]+"；"+("实绩尚未产生，下一经营秒更新。" if v.get("latest_step")==null else "实绩见下方经营明细（已结算，非预测）。")
	# 经营时段 rows: the published market snapshot (same source as FixedMarket).
	var t = v.get("world_t")
	var ok_t: bool=v.get("current_config")!=null and typeof(t)==TYPE_INT and v["current_config"].get("world_t")==t and s.eco.phase_index(t)>=0
	for k in ops_rows: ops_rows[k].text="—"
	if ok_t:
		var idx: int=s.eco.phase_index(t)
		var cur: Dictionary=s.eco.phases[idx]
		var nx: Dictionary=s.eco.phases[(idx+1)%s.eco.phases.size()]
		var minute: int=(s.eco.offset_s+t)%s.eco.cycle_s
		ops_rows["clock"].text="第 %d 天 %02d:%02d" % [(s.eco.offset_s+t)/s.eco.cycle_s+1,minute/60,minute%60]
		ops_rows["phase"].text=cur["name"]
		ops_rows["next"].text="%s · 还有 %d 经营秒" % [nx["name"],cur["end_s"]-(s.eco.offset_s+t)%s.eco.cycle_s]
		for i in 3:
			var digits: String=str(cur["price_mC"][i]).pad_zeros(4)
			ops_rows["p%d" % i].text="%s.%s 金币/电量" % [digits.substr(0,digits.length()-3),digits.substr(digits.length()-3)]
		if idx<_market_display_phases.size() and _market_display_phases[idx].get("name")==cur["name"]:
			ops_rows["demand0"].text=str(_market_display_phases[idx]["demand_factor"]["resident"])
		var sun: String=str(cur["sun_factor"])
		ops_rows["sun"].text="0"+sun if sun.begins_with(".") else sun
	policy_rows["priority"].text="科研优先" if fr["priority"]=="research" else "售电优先"
	var auto_ok: bool="T2-01" in w["researched"]
	policy_rows["auto"].text=("开" if fr["auto_maint"] else "关") if auto_ok else "需 T2-01"
	policy_rows["paused"].text="已暂停" if fr["paused"] else "正常"
	operation_buttons["priority"].text="切换售电优先" if fr["priority"]=="research" else "切换科研优先"
	operation_buttons["paused"].text="恢复本场发电" if fr["paused"] else "暂停本场发电"
	operation_buttons["auto_maint"].text=("关闭自动维护" if fr["auto_maint"] else "开启自动维护") if auto_ok else "自动维护（不可用）"
	round_button.text="开始新一轮…" if s.state=="bankrupt" else "结束本轮…"
	_sync_operation_gates()
	operation_buttons["auto_maint"].tooltip_text="需T2-01；只自动正常维修，不自动热修"
	cash_rows["coins"].text=_coins(Dec.coins_floor_C(World.coins_uC(w)))
	cash_rows["rp"].text="%s 研究点" % IncomeSummary.coins_int(Dec.parse(w["rp_uRP"])["v"]/1000000)
	_refresh_events()
	var risks: int=_risk_count(field_id)
	if risks>0 and not alert_box.visible:
		_alert("发现 %d 台风险设备" % risks,"定位设备查看热量、寿命与散热；不把估计值当成实绩。",show_risks,"查看风险设备")


func _risk_count(f: String) -> int:
	var n := 0
	for d in host.session.world["devices"]:
		if d["field"]==f and _risky(d): n+=1
	return n


static func _risky(d: Dictionary) -> bool:
	return d["status"] in ["normal_expired","heat_broken"] or (d["heat_mH"]!=null and d["heat_mH"]>RISK_HEAT_MH)


func activate_card(f: String) -> void:
	focus_key="page/region/"+f
	var q: Dictionary=host.session.field_enable_quote(f)
	if q["enabled"]: enter_field(f); return
	if not q["ok"]: message.text=Reasons.join(host.cat,q["reasons"]); message.visible=true; return
	request={"kind":"enable","field":f,"identity":q["catalog_identity"].duplicate(true),"request":_request_serial}
	if f=="F01" and q["fee_C"]==0:
		confirmation.open("enable","免费解锁 · "+f+" "+_fname(f),PackedStringArray(["解锁后获得 %d 格初始土地，当前金币保持不变。" % q["initial_cell_count"],"解锁后选择「进入区域」即可开始建造。"]),"确认免费解锁")
		return
	confirmation.open("enable","场地启用确认 · "+f+" "+_fname(f),PackedStringArray(["启用费 %s；初始土地 %d 格。" % [_coins(q["fee_C"]),q["initial_cell_count"]],"建议另留约 1,020 金币作为基础链及维护储备（提示，不增加资金门槛）","启用只获得初始土地，不赠送设备、不购买扩建；执行时重新检查最新科技与余额。"]),"确认启用 · "+_coins(q["fee_C"]))


func research_request(nid: String) -> void:
	if nid=="": return
	focus_key="page/research/"+nid
	if nid in host.session.world["researched"]: message.text=nid+" 已研究；效果与资格可在本页查阅"; message.visible=true; return
	if host.session.state!="ready" or not Tech.research_reasons(host.cat,host.session.world,nid).is_empty():
		return
	request={"kind":"research","id":nid,"request":_request_serial}
	confirmation.open("research","研究 "+nid,PackedStringArray([host.cat.nodes[nid]["name"],"费用 %d 研究点；执行时重新检查最新前置与研究点，不重复扣费。" % host.cat.nodes[nid]["cost_RP"]]),"确认研究")


func locate_tech(nid: String) -> void:
	if not host.navigation_pages.has("research") or not NavigationProgress.research_visible(host.cat, host.session.world["researched"], nid): return
	tech_detail=""
	if page!="research": show_page("research")
	_refresh(); _dirty=false
	focus_key="page/research/"+nid
	scroll.ensure_control_visible(research_cards[nid]["container"])
	research_cards[nid]["button"].grab_focus()


func _confirmed(_tag_: String) -> void:
	if _tag_=="single_sale": _apply_sale(); return
	var r: Dictionary=request.duplicate(true)
	if r.is_empty(): return
	request={}; confirmation.close()
	var cmd: String="enable_field" if r["kind"]=="enable" else "research"
	var a: Array=[r["field"]] if r["kind"]=="enable" else [r["id"]]
	if r["kind"]=="enable" and host.session.field_enable_quote(r["field"])["catalog_identity"]!=r["identity"]:
		message.text="内容身份已变化，请重新确认"; return
	host._after(host.session.submit(cmd,a),cmd,func(result):
		host.notice="操作已保存" if result["ok"] else "未执行："+Reasons.join(host.cat,result["reasons"])
		message.text=host.notice; invalidate()
		if result["ok"] and r["kind"]=="enable" and visible and page=="region" and _request_serial==r["request"]:
			if r["field"]=="F01":
				host.notice="首个区域已解锁。选择「进入区域」开始建造。"
				message.text=host.notice
				message.visible=true
				_refresh()
			else: enter_field(r["field"]))


func _confirmation_closed() -> void:
	request={}
	if not _sale.is_empty():
		var r: Dictionary=host.session.sell_drop_nonce(_sale["nonce"])
		if not r["ok"]: message.text="关闭查看，操作仍在处理中："+Reasons.join(host.cat,r["reasons"])
		_sale={}
	if visible: restore_focus()


func enter_field(f: String) -> void:
	if f=="" or not World.field_rec(host.session.world,f)["enabled"]: return
	host.entered_region()
	_set_map_field(f)
	close(); host._refresh()


func _set_map_field(f: String) -> void:
	if host.fid==f: return
	viewport_by_field[host.fid]={"origin":host.view.basis.origin,"zi":host.view.basis.zi,"fit":host.view.basis.fit}
	host.fid=f; field_id=f
	if World.device(host.session.world,host.selected).get("field")!=f: host.h_select(0)
	host.view.setup(host.cat,f); host.view.set_world(host.session.world); host._build_exp_buttons()
	if viewport_by_field.has(f):
		host.view.basis.origin=viewport_by_field[f]["origin"]; host.view.basis.zi=viewport_by_field[f]["zi"]; host.view.basis.fit=viewport_by_field[f].get("fit",100)
		if host.view.basis.zi<0: host.view.fit_whole()
	host._refresh()


func open_expansion(f: String,eid: String) -> void:
	enter_field(f)
	host._open_expansion(eid)


func restore_focus() -> void:
	if not visible: return
	var controls: Array=[]
	host._focus_controls(self,controls)
	for c in controls:
		if c.get_meta("focus_key","")==focus_key: c.grab_focus(); return
	nav[page].grab_focus()


func field_action(cmd: String) -> void:
	var fr: Dictionary=World.field_rec(host.session.world,field_id)
	var value = ("sale" if fr["priority"]=="research" else "research") if cmd=="priority" else not fr[cmd]
	host._after(host.session.submit(cmd,[field_id,value]),"本场设置",func(r):
		host.notice="本场设置已保存" if r["ok"] else Reasons.join(host.cat,r["reasons"])
		message.text=host.notice; invalidate())


## R9g14b2: open the settled 经营明细 (运营 · 详情); the default operations page is 运营 · 列表.
func show_ops_detail() -> void:
	if page!="operations": show_page("operations")
	ops_detail=true
	scroll.ensure_control_visible(operations_text.get_parent().get_parent())
	_refresh_titles()
	invalidate()


func show_risks() -> void:
	show_page("devices"); state_filter.select(5); _page_index=0; invalidate()


func clear_filters() -> void:
	type_filter.select(0); state_filter.select(0); _page_index=0; invalidate()


func device_page(delta: int) -> void:
	_page_index=clampi(_page_index+delta,0,maxi(0,(_list_count-1)/64)); invalidate()


func _matches(d: Dictionary) -> bool:
	if d["field"]!=field_id: return false
	if type_filter.selected>0 and d["kind"]!=host.cat.kind_order[type_filter.selected-1]: return false
	match state_filter.selected:
		1: return d["status"]=="ok" or d["status"]==null
		2: return d["status"]=="normal_expired"
		3: return d["status"]=="heat_broken"
		4: return d["repair"]!=null
		5: return _risky(d)
	return true


## Table status words: 运行中 / 已暂停 / 维修中 / 热损坏 / 寿命耗尽 / 超温 for generators, 已建 otherwise.
func _status_word(d: Dictionary) -> String:
	if d["repair"]!=null: return "维修中"
	if d["status"] in ["normal_expired","heat_broken"]: return host.STATUS_TEXT[d["status"]]
	if d["heat_mH"]!=null and d["heat_mH"]>RISK_HEAT_MH: return "超温"
	if host.cat.kinds[d["kind"]]["role"]=="generator":
		if MapOverlay.round_stopped(host.session.world): return MapOverlay.STOPPED_TEXT  # R9b (A1-P2-01)
		return "运行中" if d["gen_on"] and not World.field_rec(host.session.world,d["field"])["paused"] else "已暂停"
	return "已建"


func _size_text(kind: String, rot: int) -> String:
	var sz: Vector2i=host.cat.kinds[kind]["size"][rot]
	return "%d×%d" % [sz.x,sz.y]


func _kind_texture(kind: String) -> Texture2D:
	var p: String=MenuArt.MAP.get("%s-%s" % [kind,_art_theme],"")
	return load(p) if p!="" else null


func _device_row(id: int) -> Button:
	var row := PanelContainer.new(); row.name="Row_"+str(id); _tag(row,"trow"); device_list.add_child(row)
	var h := HBoxContainer.new(); row.add_child(h)
	h.add_theme_constant_override("separation",10)
	var icon := TextureRect.new(); icon.name="Icon"; icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED; h.add_child(icon)
	icon.custom_minimum_size=Vector2.ONE*roundi(28*_ui_s)
	var nm = _tag(_label(h,""),"body"); nm.name="Name"; nm.size_flags_stretch_ratio=2.9
	nm.autowrap_mode=TextServer.AUTOWRAP_OFF; nm.clip_text=true
	var sz = _tag(_label(h,""),"body"); sz.name="Size"; sz.size_flags_stretch_ratio=1.0
	var st = _tag(_label(h,""),"body"); st.name="Status"; st.size_flags_stretch_ratio=1.2
	var b := _overlay(row,"Select_"+str(id),"page/devices/"+field_id+"/"+str(id),choose_device.bind(id))
	_skin(row,_ui_s)
	return b


func _row_skin(row: PanelContainer, chosen: bool) -> void:
	var rb := StyleBoxFlat.new(); rb.bg_color=Color("#3a3524") if chosen else Color(0,0,0,0)
	rb.border_color=Color("#2b3a44"); rb.border_width_bottom=maxi(1,roundi(_ui_s))
	rb.content_margin_left=roundi(12*_ui_s); rb.content_margin_right=roundi(12*_ui_s)
	rb.content_margin_top=roundi(10*_ui_s); rb.content_margin_bottom=roundi(10*_ui_s)
	row.add_theme_stylebox_override("panel",rb)


func _refresh_devices() -> void:
	var w: Dictionary=host.session.world
	var ids: Array=[]
	var in_field := 0
	for d in w["devices"]:
		if d["field"]==field_id: in_field+=1
		if _matches(d): ids.append(d["id"])
	_list_count=ids.size(); _page_index=clampi(_page_index,0,maxi(0,(ids.size()-1)/64))
	var visible_ids: Array=ids.slice(_page_index*64,(_page_index+1)*64)
	if _listed_ids!=visible_ids:
		# A changed result set starts at its first row, including the empty-state card.
		scroll.scroll_vertical=0
		for c in device_list.get_children(): device_list.remove_child(c); c.queue_free()
		device_buttons={}
		for id in visible_ids: device_buttons[id]=_device_row(id)
		_listed_ids=visible_ids
	var d: Dictionary=World.device(w,device_id)
	if d.is_empty() or d["field"]!=field_id: device_id=0; d={}
	for id in visible_ids:
		var row: Dictionary=World.device(w,id)
		var b: Button=device_buttons[id]
		var h: HBoxContainer=b.get_parent().get_child(0)
		var kd: Dictionary=host.cat.kinds[row["kind"]]
		(h.get_node("Icon") as TextureRect).texture=_kind_texture(row["kind"])
		(h.get_node("Name") as Label).text="#%d %s" % [id,kd["name"]]  # R9g14b2 (pages-r3/DEV-LIST): no level suffix
		(h.get_node("Size") as Label).text=_size_text(row["kind"],row["rot"])
		var word := _status_word(row)
		var sl: Label=h.get_node("Status")
		sl.text=word
		sl.add_theme_color_override("font_color",R3.TONE_TEXT["bad"] if word in ["热损坏","寿命耗尽","超温"] else (R3.TONE_TEXT["warn"] if word in ["维修中","已暂停"] else R3.C_TEXT))
		b.tooltip_text="#%d %s %s · 等级 %d · %s" % [id,row["kind"],kd["name"],row["level"],word]
		_row_skin(b.get_parent(),id==device_id)
	var first: int=_page_index*64+1 if not ids.is_empty() else 0
	selection_notice.text="%d–%d / %d 台" % [first,_page_index*64+visible_ids.size(),ids.size()]
	paging.visible=ids.size()>64
	filter_note.text=""
	if device_id!=0 and not ids.has(device_id): filter_note.text="当前选择被筛选隐藏；可清除筛选，选择不自动跳转。"
	filter_note.visible=filter_note.text!=""
	# DEV-EMPTY: a field with no device (the way to build) or a filter with no match (清除筛选).
	var empty: bool=ids.is_empty()
	dev_empty.visible=empty
	dev_body.visible=not empty
	if in_field==0:
		dev_empty_title.text="本场还没有设备"
		var k := _first_generator()
		dev_empty_body.text="这是本场的设备页。" + ("" if k=="" else "可去建造 %s（%s，%s）。" % [host.cat.kinds[k]["name"],_coins(host.cat.kinds[k]["purchase_C"]),_size_text(k,0)])
		dev_empty_btn.text="去建造"
		_dev_empty_action=func(): close(); host.set_build_open(true)
		dev_empty_btn.disabled=host.session.state!="ready"
	else:
		dev_empty_title.text="没有符合筛选的设备"
		dev_empty_body.text="本场共有 %d 台设备；清除筛选可看到全部。" % in_field
		dev_empty_btn.text="清除筛选"
		_dev_empty_action=clear_filters
		dev_empty_btn.disabled=false
	var v: Dictionary=host.session.observation_view(field_id,device_id)
	device_detail.text="\n\n".join(Text.device(host.cat,host.session.eco,w,d,v))
	dev_card.visible=not d.is_empty()
	device_action_dock.visible=page=="devices" and not d.is_empty() and not empty
	dev_full.visible=true
	var g: bool=not d.is_empty() and host.cat.kinds[d["kind"]]["role"]=="generator"
	for k in device_actions:
		device_actions[k].disabled=host.session.state!="ready" or d.is_empty()
		device_actions[k].visible=not k in ["gen_on","repair","cancel_repair"] or g
		if k=="cancel_repair": device_actions[k].visible=g and d["repair"]!=null
		device_actions[k].set_meta("focus_key","page/devices/"+field_id+"/"+str(device_id)+"/"+k)
	device_actions["locate"].disabled=d.is_empty()
	if not d.is_empty():
		var kd: Dictionary=host.cat.kinds[d["kind"]]
		dev_title.text="#%d %s" % [device_id,kd["name"]]
		dev_icon.texture=_kind_texture(d["kind"])
		dev_size.text="占地 "+_size_text(d["kind"],d["rot"])
		dev_rows["level"].text="%d" % d["level"]
		dev_rows["state"].text=_status_word(d)
		# The alert already names the risk; the locked DEV-ALERT summary has four essential rows.
		dev_rows["state"].get_meta("row").visible=not _risky(d)
		dev_rows["heat"].get_meta("row").visible=d["heat_mH"]!=null
		if d["heat_mH"]!=null: dev_rows["heat"].text="%s 热量%s" % [Big.fixed(str(d["heat_mH"]),3),"（超温）" if d["heat_mH"]>RISK_HEAT_MH else ""]
		dev_rows["life"].get_meta("row").visible=d["life_ms"]!=null and g
		if d["life_ms"]!=null: dev_rows["life"].text="%d 秒" % (int(d["life_ms"])/1000)
		dev_rows["stock"].get_meta("row").visible=d["stock_mE"]!=null
		if d["stock_mE"]!=null: dev_rows["stock"].text="%s mE" % str(d["stock_mE"])
		var up: Array=Commands.upgrade_reasons(host.cat,w,device_id,d["level"])
		dev_rows["upgrade"].text="可升到 等级 %d" % (d["level"]+1) if up.is_empty() else Reasons.join(host.cat,up.slice(0,1))
		device_actions["upgrade"].disabled=device_actions["upgrade"].disabled or not up.is_empty()
		device_actions["upgrade"].text="逐座升级…" if not device_actions["upgrade"].disabled else "逐座升级（不可用）"
		var can_repair := false
		if g:
			can_repair=Commands.repair_reasons(host.cat,w,device_id,d["status"]).is_empty()
			device_actions["repair"].disabled=device_actions["repair"].disabled or not can_repair
			device_actions["repair"].text="热修…" if d["status"]=="heat_broken" else "维修…"
			device_actions["cancel_repair"].disabled=device_actions["cancel_repair"].disabled or d["repair"]==null
			device_actions["gen_on"].text="暂停发电" if d["gen_on"] else "恢复发电"
		# The gold action: repair when it is possible, else sale.
		var repair_first: bool = can_repair and not device_actions["repair"].disabled
		_skin_action(device_actions["repair"],repair_first)
		_skin_action(device_actions["sell"],not repair_first)
		# R9g11 / DEV-ALERT: locked primary order; additional real operations stay available below.
		var action_order := ["locate","move","upgrade","repair","gen_on","cancel_repair","sell"]
		for index in action_order.size():
			var action: Button=device_actions[action_order[index]]
			if action.get_index()!=index: action.get_parent().move_child(action,index)
		if _risky(d):
			var repair_body := "维修前确认费用与时长；维修不降温。"
			if d["repair"]!=null:
				repair_body="维修中 · 已付 %d 金币 · 预计 t=%d 完成；维修不降温。" % [d["repair"]["paid_C"],d["repair"]["end_t"]]
			elif d["status"] in ["heat_broken","normal_expired"]:
				var rq: Dictionary=Commands.repair_quote(host.cat,d)
				repair_body="%s %d 金币 / %d 秒；%s维修不降温。" % ["热修" if rq["kind"]=="thermal" else "维修",rq["fee_C"],rq["dur_s"],"修完暂停；" if rq["kind"]=="thermal" else ""]
			_alert(_status_word(d)+" · "+("需要热修" if d["status"]=="heat_broken" and d["repair"]==null else ("需要维修" if d["status"]=="normal_expired" and d["repair"]==null else "注意散热")),repair_body,func(): state_filter.select(5); _page_index=0; invalidate(),"只看风险设备")
	if alert_box.visible==false and _risk_count(field_id)>0 and d.is_empty():
		_alert("本场有 %d 台风险设备" % _risk_count(field_id),"筛选风险设备逐台查看；维修前会显示费用与时长。",func(): state_filter.select(5); _page_index=0; invalidate(),"只看风险设备")
	catalog_card.visible=type_filter.selected>0
	if type_filter.selected>0:
		var kind: String=host.cat.kind_order[type_filter.selected-1]
		var k: Dictionary=host.cat.kinds[kind]
		catalog_detail.text="目录 %s %s（等级 0）· %s · 新建%d 金币 · 科技%s · 实际占地%d格\n%s" % [kind,k["name"],k["shape_name"],k["purchase_C"],k["unlock"],k["cells"][0].size(),Text.rated(host.cat,host.session.eco,w,kind,0)]
	else: catalog_detail.text="22类目录：可用类型筛选逐类查看功能、资格、等级 0 额定与价格；空列表不代表该类已解锁。"


func _skin_action(b: Button, gold: bool) -> void:
	if gold: _gold(b,_ui_s)
	else: _secondary(b,_ui_s)


func _first_generator() -> String:
	var w: Dictionary=host.session.world
	for k in host.cat.kind_order:
		var kd: Dictionary=host.cat.kinds[k]
		if kd["role"]=="generator" and (kd["unlock"]=="" or kd["unlock"] in w["researched"]): return k
	return ""


func choose_device(id: int) -> void:
	device_id=id
	if host.fid==field_id: host.h_select(id)
	invalidate(); scroll.scroll_vertical=0


func device_action(action: String) -> void:
	if device_id==0: return
	focus_key="page/devices/"+field_id+"/"+str(device_id)+"/"+action
	if action=="sell": open_sale(); return
	var id: int=device_id
	_set_map_field(field_id); host.h_select(id)
	match action:
		"upgrade": host._open_upgrade()
		"repair": host._on_repair()
		"gen_on": host._on_gen_toggle()
		"cancel_repair": host._open_cancel_repair()
		"move": close(); host._on_move_btn()
		"locate": close(); host._locate_selected()


func events_latest() -> void:
	event_cursor=null; ops_detail=true; invalidate()


func events_older() -> void:
	ops_detail=true
	if _event_next!=null: event_cursor=_event_next
	invalidate()


func _refresh_events() -> void:
	var result: Dictionary=host.session.cash_events(event_cursor,32)
	_event_next=result["next_cursor"]
	var lines: PackedStringArray=[]
	if not result["ok"]: lines.append(Reasons.join(host.cat,result["reasons"])+"；可返回最新明细")
	if result["truncated"]: lines.append("较早明细已裁剪／不在当前代次；分类合计未受影响。")
	for e in result["events"]:
		lines.append("[%d,%d) %s／%s · %s %s %s%s" % [e["t_begin"],e["t_end"],Text.SOURCE[e["source"]],e["scope"],Text.KINDS[e["kind"]],Text.fmt(e["amount"],6),"研究点" if e["unit"]=="uRP" else "金币"," · #"+str(e["device_id"]) if e["device_id"]!=null else ""])
	if lines.is_empty(): lines.append("暂无已结算秒；不代表从未产生收入。明细按最新在前显示，翻页不清除分类合计。")
	event_text.text="\n".join(lines)


func open_sale() -> void:
	var q: Dictionary=host.session.sell_quote(field_id,device_id)
	if not q["ok"]: message.text=Reasons.join(host.cat,q["reasons"]); message.visible=true; return
	var issued: Dictionary=host.session.sell_issue_nonce(field_id,device_id,q["quote"]["quote_key"])
	if not issued["ok"]: message.text=Reasons.join(host.cat,issued["reasons"]); message.visible=true; return
	_sale={"field":field_id,"device_id":device_id,"nonce":issued["nonce"],"quote_key":issued["quote"]["quote_key"],"summary":issued["target_summary"].duplicate(true)}
	_refresh_sale()


func _refresh_sale() -> void:
	var q: Dictionary=host.session.sell_quote(_sale["field"],_sale["device_id"])
	var lines: PackedStringArray=Text.sale_summary(_sale["summary"])
	lines.append("实时预览栏（不覆盖冻结快照）")
	if q["stock_current_mE"]!=null: lines.append("当前实际库存 %s mE；执行时丢弃当时实际库存。" % q["stock_current_mE"])
	if q["quote"]!=null: lines.append("当前预计退款 %d 金币；实际成交时重新计算。" % q["quote"]["refund_C"])
	lines.append("当前全局余额 "+Text.fmt(host.session.world["coins_uC"],6)+" 金币")
	if not q["ok"]: lines.append(Reasons.join(host.cat,q["reasons"]))
	confirmation.open("single_sale","出售设备确认 · #%d" % _sale["device_id"],lines,"确认出售")
	confirmation.ok_btn.disabled=host.session.state!="ready"


func _apply_sale() -> void:
	var sale: Dictionary=_sale.duplicate(true)
	var r: Dictionary=host.session.sell_apply(sale["field"],sale["device_id"],sale["nonce"],sale["quote_key"])
	# Closing cannot cancel an accepted queue/pending. Drop is attempted only by the close handler.
	if r.has("queued") or r["ok"]:
		_sale={}; confirmation.close()
		host._after(r,"独立出售 #%d" % sale["device_id"],func(result):
			host.notice="独立出售已保存" if result["ok"] else "独立出售未执行："+Reasons.join(host.cat,result["reasons"])
			message.text=host.notice; invalidate())
		message.text=host.notice
	else:
		message.text="未出售："+Reasons.join(host.cat,r["reasons"])
		var codes: Array=r["reasons"].map(func(e): return e["code"])
		if "NEEDS_RECONFIRM" in codes:
			_sale={}; confirmation.close()
			message.text+="；旧确认已结束，请再次点击出售，查看并确认新快照。"
		elif host.session.state!="ready":
			message.text+="；原交易待重试保存，关闭查看不会撤销。"
			_sale={}; confirmation.close()


func close() -> void:
	if confirmation.visible: confirmation.close(); return
	_request_serial+=1; visible=false; closed.emit()


## Leaves the page entirely (a confirmation first), e.g. when the rail opens another layer.
func close_all() -> void:
	if not visible: return
	if confirmation.visible: confirmation.close()
	close()


func key_input(ev: InputEventKey) -> bool:
	if not visible: return false
	if ev.pressed and not ev.echo and ev.keycode==KEY_ESCAPE: close()
	# All map hotkeys are swallowed; Tab/Enter remain native Control focus actions.
	return true


## Device endpoints share the existing whole-line/card measurement, applied to the real
## ScrollContainer edge inside its fixed frame. Mid-scroll stays continuous; fixed controls
## retain their geometry. Other information pages keep their original scroll styling.
func _fit_device_scroll() -> void:
	if not is_instance_valid(scroll) or not is_instance_valid(scroll_frame) or not is_visible_in_tree(): return
	if page!="devices":
		if scroll.has_meta("device_whole_lines"):
			scroll.offset_bottom=0.0
			scroll.remove_theme_stylebox_override("panel")
			scroll.remove_meta("device_whole_lines")
		return
	if scroll.get_child_count()==0 or scroll_frame.size.y<=0: return
	if dev_empty.is_visible_in_tree():
		# The fixed filters reduce available height. Spend empty-card whitespace before
		# clipping any icon, text or recovery action; typography and content stay intact.
		var inner: Control=dev_empty.get_child(0)
		var inset := minf(roundi(48*_ui_s),maxf(0,floorf((scroll_frame.size.y-inner.get_combined_minimum_size().y)*0.5)))
		var empty_style: StyleBox=dev_empty.get_theme_stylebox("panel")
		if absf(empty_style.get_margin(SIDE_TOP)-inset)>=0.5 or absf(empty_style.get_margin(SIDE_BOTTOM)-inset)>=0.5:
			var compact: StyleBox=empty_style.duplicate()
			compact.content_margin_top=inset;compact.content_margin_bottom=inset
			dev_empty.add_theme_stylebox_override("panel",compact)
	scroll.offset_bottom=0.0
	if scroll.has_theme_stylebox_override("panel"):scroll.remove_theme_stylebox_override("panel")
	if scroll.has_meta("device_whole_lines"):scroll.remove_meta("device_whole_lines")
	if not dev_body.is_visible_in_tree():return
	var bar:=scroll.get_v_scroll_bar()
	var endpoint:bool=scroll.scroll_vertical<=0 or scroll.scroll_vertical>=int(ceilf(maxf(0,bar.max_value-bar.page)))
	var rows:Array=[]
	for button in device_buttons.values():rows.append(button.get_parent())
	for i in device_columns.size():
		device_columns[i].fit_edges(scroll.get_global_rect(),endpoint,rows if i==0 else [])
