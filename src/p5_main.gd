extends "res://src/p4_main.gd"
# P5 visual demo shell. Same P4 session, model and save; this file only lays out the two
# views (区域选择 / 场地图) and routes input. Every "can this be done here" answer is the
# real p4_model.command run on the live state (commands never mutate their input) or on a
# discarded copy; terrain art never takes part in any rule.
const P5Theme=preload("res://src/p5_theme.gd")
const View=preload("res://src/p5_view.gd")
const FieldMap=preload("res://src/p5_field_map.gd")
const Region=preload("res://src/p5_region.gd")
const Growth=preload("res://src/p4_model.gd")
const Recovery=preload("res://src/p2_model.gd")
# 400 (was 360): the info-layer batch (U-04/U-10) adds a long upgrade button; at 400 the five
# detail actions wrap to two rows again and the 1280x720 side column still fits without scrolling.
const SIDE_W:=400.0
const GAP:=12.0
const WIDE:=Vector2(1240,700)
const MAX_W:=1440.0
const HEADER_H:=64.0
const BAR_H:=48.0
const FOOT_H:=24.0
const SIDE_GAP:=8.0

var th
var page_name:="region"
var build_kind:=""
var move_id:=-1
var compact:=false
var margin:=28.0
var sig:=""
var hint_key:=""
var hints:Dictionary={}
var cost_cache:Dictionary={}
var block_key:=""
var blocks:Dictionary={}
var flash_text:=""
var flash_until:=0
# Which block was up when the flash was raised ("halted" / "settlement" / ""); the flash goes
# as soon as that block lifts, e.g. a save-failure flash on a successful retry even if an offline
# settlement starts right after it.
var flash_lock:=""
# The store message that halted saving; later notices (e.g. an export while halted) overwrite
# session.message but are not the reason.
var halt_msg:=""
var layout_queued:=false
var scroller:ScrollContainer
var page:Control
var region
var map
var header:PanelContainer
var back_btn:Button
var title_label:Label
var coins_label:Label
var research_label:Label
var round_label:Label
var side_scroll:ScrollContainer
var side:VBoxContainer
var detail:Dictionary={}
var build_card:PanelContainer
var build_title:Label
var build_text:Label
var alert_box:PanelContainer
var alert_title:Label
var alert_text:Label
var alert_btn:Button
var ops:Dictionary={}
var build_bar:PanelContainer
var build_btns:Dictionary={}
var mode_label:Label
var end_mode_btn:Button
var footer:HBoxContainer
var save_label:Label
var save_btn:Button
var busy:CenterContainer
var busy_card:PanelContainer
var busy_title:Label
var busy_text:Label
var busy_bar:ProgressBar
# A6 offline result (PM 2026-10-13, 方案a): the settlement card turns into "离线结算结果" in
# place. All of it lives in this process only; nothing is saved or sent to the model.
var result_box:VBoxContainer
var result_lines:Dictionary={}
var result_ok:Button
# The last session.report instance taken. Each finished settlement and each import makes a new
# one, so every completion is taken exactly once however often refresh runs.
var report_seen=null
# Finished offline reports that want the card, oldest first.
var results:Array=[]
var result_open:=false
# Focus owner before the card opened; given back when the last result is closed. Untyped: the
# control may have been freed by then.
var result_focus=null
var info_dialog:AcceptDialog
# A spec §6.5 day/night: visual only, never sends commands or touches the save. The
# preference lives in this process only ("auto" | "day" | "night"); restart = auto.
const THEME_CHECK_MS:=60000
var theme_pref:="auto"
var clock_source:Callable=func()->Dictionary:return Time.get_datetime_dict_from_system()
var foreground:=true
var next_theme_check:=0
var theme_btn:Button
# D1 light motion: session-only switch (never saved or written to config). Off = static path.
var motion:=true
var motion_btn:Button
# Side panel pages so 科技研究 is reachable without scrolling at 1280x720 (D1).
var side_page:="device"
var side_tabs:Dictionary={}
var detail_card:PanelContainer
var ops_card:PanelContainer
# A spec §3 150% row: in the compact column a strip pinned to the window bottom keeps the
# top alert and the save status visible while the page scrolls.
var status_strip:PanelContainer
var strip_alert:Label
var strip_save:Label

func _ready()->void:
	get_tree().auto_accept_quit=false
	var location:="user://"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--verification-dir="):location=arg.trim_prefix("--verification-dir=")
		if arg.begins_with("--verification-seconds="):duration=int(arg.trim_prefix("--verification-seconds="))
	session=create_session(location);started=Time.get_ticks_msec();last_frame=started
	session.open(wall(),started,true)
	th=P5Theme.new()
	var initial:=local_theme()
	if initial!="":th.mode=initial
	theme=th.make_theme();next_theme_check=Time.get_ticks_msec()+THEME_CHECK_MS
	_build()
	resized.connect(relayout)
	print("P5_READY ticks=%d revision=%d anchor_ms=%d report=%s"%[session.state.game.core.ticks,session.store.revision,session.store.anchor,JSON.stringify(session.report)])
	relayout();refresh()

func _label(parent:Node,variation:String,text:String)->Label:
	var l:=Label.new();l.theme_type_variation=variation;l.text=text;parent.add_child(l);return l

func _btn(parent:Node,text:String,fn:Callable,variation:String="")->Button:
	var b:=Button.new();b.text=text;b.theme_type_variation=variation;b.pressed.connect(fn);parent.add_child(b);return b

func _flow(parent:Node)->HFlowContainer:
	var f:=HFlowContainer.new();f.add_theme_constant_override("h_separation",8);f.add_theme_constant_override("v_separation",8);parent.add_child(f);return f

func _bar(parent:Node)->ProgressBar:
	var b:=ProgressBar.new();b.show_percentage=false;b.custom_minimum_size=Vector2(0,6);parent.add_child(b);return b

func _build()->void:
	scroller=ScrollContainer.new();scroller.name="Scroller";scroller.follow_focus=true
	scroller.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(scroller)
	page=Control.new();page.name="Page";page.mouse_filter=Control.MOUSE_FILTER_PASS
	page.size_flags_horizontal=Control.SIZE_EXPAND_FILL;page.size_flags_vertical=Control.SIZE_EXPAND_FILL;scroller.add_child(page)
	region=Region.new();region.name="Region";page.add_child(region);region.setup(self)
	map=FieldMap.new();map.name="FieldMap";page.add_child(map);map.setup(self)
	_build_side();_build_bar();_build_footer();_build_header();_build_strip();_build_busy()
	confirmation=ConfirmationDialog.new();confirmation.name="Confirm";add_child(confirmation)
	confirmation.get_cancel_button().text="取消"
	confirmation.confirmed.connect(_confirmed)
	confirmation.canceled.connect(func():pending={};import_data=PackedByteArray())
	_install_dialog_text()
	picker=FileDialog.new();picker.name="Picker";picker.access=FileDialog.ACCESS_FILESYSTEM;picker.use_native_dialog=false
	picker.mode_overrides_title=false;picker.get_cancel_button().text="取消"
	# The engine dialog can delete arbitrary files; that is not a game function.
	picker.set_customization_flag_enabled(FileDialog.CUSTOMIZATION_DELETE,false)
	# Engine renders "<desc> (<pattern>)", so the description must not repeat the pattern.
	picker.filters=PackedStringArray(["*.json ; 能源工厂存档"]);add_child(picker);picker.file_selected.connect(file_selected)
	# Start in the user's home, not the game folder (an install dir is the wrong place for
	# exports, and Godot 4.7 falsely reports "no permission" for non-ASCII paths).
	var home:=OS.get_environment("HOME") if OS.get_environment("HOME")!="" else OS.get_environment("USERPROFILE")
	if home!="" and DirAccess.dir_exists_absolute(home):picker.current_dir=home
	info_dialog=AcceptDialog.new();info_dialog.name="Info";info_dialog.ok_button_text="知道了";add_child(info_dialog)

# Chinese for the engine's built-in FileDialog/AcceptDialog strings (source strings taken
# from the Godot 4.7.2 binary). Runtime-only translation; nothing is written to disk.
const DIALOG_ZH:={"Path:":"路径：","Drive":"驱动器","Favorites:":"收藏：","Recent:":"最近：",
	"Directories & Files:":"文件夹和文件：","File:":"文件名：","Filter:":"筛选：","Filename Filter:":"文件名筛选：",
	"Go to previous folder.":"返回上一个文件夹。","Go to next folder.":"前进到下一个文件夹。","Go to parent folder.":"转到上级文件夹。",
	"Refresh files.":"刷新文件列表。","(Un)favorite current folder.":"收藏或取消收藏当前文件夹。","Create a new folder.":"新建文件夹。",
	"Toggle the visibility of hidden files.":"显示或隐藏隐藏文件。","View items as a grid of thumbnails.":"以缩略图显示。",
	"View items as a list.":"以列表显示。","Toggle the visibility of the filter for file names.":"显示或隐藏文件名筛选。",
	"Sort files":"排序","Sort by Name (Ascending)":"按名称（升序）","Sort by Name (Descending)":"按名称（降序）",
	"Sort by Type (Ascending)":"按类型（升序）","Sort by Type (Descending)":"按类型（降序）",
	"Sort by Modified Time (Newest First)":"按修改时间（最新在前）","Sort by Modified Time (Oldest First)":"按修改时间（最早在前）",
	"File \"%s\" already exists.":"文件「%s」已存在。","Do you want to overwrite it?":"要覆盖它吗？",
	"Select Current Folder":"选择当前文件夹","Select This Folder":"选择此文件夹","Copy Path":"复制路径",
	"New Folder...":"新建文件夹…","Show in File Manager":"在文件管理器中显示","Show Package Contents":"显示包内容",
	"You don't have permission to access contents of this folder.":"无法读取此文件夹的内容。",
	"All Recognized":"所有可识别文件","All Files":"所有文件","Network":"网络","Create Folder":"新建文件夹",
	"Name:":"名称：","Could not create folder.":"无法创建文件夹。","Invalid extension, or empty filename.":"扩展名无效或文件名为空。",
	"Open a File":"打开文件","Open File(s)":"打开文件","Open a Directory":"打开文件夹","Open a File or Directory":"打开文件或文件夹",
	"Save a File":"保存文件","Save":"保存","Open":"打开","OK":"确定","Cancel":"取消","Alert!":"提示","Please Confirm...":"请确认"}

func _install_dialog_text()->void:
	var tr:=Translation.new();tr.locale="zh_CN"
	for k in DIALOG_ZH:tr.add_message(k,DIALOG_ZH[k])
	TranslationServer.add_translation(tr);TranslationServer.set_locale("zh_CN")

func _build_header()->void:
	header=PanelContainer.new();header.name="Header";header.theme_type_variation="HeaderPanel";page.add_child(header)
	var row:=HBoxContainer.new();row.add_theme_constant_override("separation",12);header.add_child(row)
	back_btn=_btn(row,"‹ 区域选择",go_region,"NavButton");back_btn.name="BackButton"
	title_label=_label(row,"TitleLabel","区域选择")
	var spacer:=Control.new();spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL;spacer.mouse_filter=Control.MOUSE_FILTER_IGNORE;row.add_child(spacer)
	# U-03: each resource is its own group, name and value 4 px apart, the groups 24 px apart,
	# so a value is never read against the other resource's name.
	var res:=HBoxContainer.new();res.name="Resources";res.add_theme_constant_override("separation",24);row.add_child(res)
	coins_label=_res_group(res,"Coins","金币","BalanceLabel")
	research_label=_res_group(res,"Research","研究点","PanelTitle")
	round_label=_label(row,"MutedLabel","")
	for c in row.get_children():
		if c is Control:c.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	_fix_value_widths()

func _res_group(parent:HBoxContainer,id:String,name_text:String,variation:String)->Label:
	var grp:=HBoxContainer.new();grp.name=id;grp.add_theme_constant_override("separation",4);parent.add_child(grp)
	var n:=_label(grp,"MutedLabel",name_text);n.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var v:=_label(grp,variation,"");v.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	return v

# A spec §3.1: resource values sit in fixed slots sized for the largest legal value, so growing
# balances never shift the header and amounts are never cut. U-03: a value starts right after
# its own name (the slot's spare width trails it, before the next group); the round stays
# right-aligned at the end of the row.
func _fix_value_widths()->void:
	for pair in [[coins_label,View.money(B.LIMIT)],[research_label,View.money(B.LIMIT)],[round_label,"第 9999 轮"]]:
		var l:Label=pair[0]
		var w:float=l.get_theme_font("font").get_string_size(pair[1],HORIZONTAL_ALIGNMENT_LEFT,-1,l.get_theme_font_size("font_size")).x
		l.custom_minimum_size.x=ceilf(w)+2
		l.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT if l==round_label else HORIZONTAL_ALIGNMENT_LEFT

func _build_side()->void:
	side_scroll=ScrollContainer.new();side_scroll.name="Side";side_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;page.add_child(side_scroll)
	side=VBoxContainer.new();side.size_flags_horizontal=Control.SIZE_EXPAND_FILL;side.add_theme_constant_override("separation",8);side_scroll.add_child(side)
	var tabs:=HBoxContainer.new();tabs.name="SideTabs";tabs.add_theme_constant_override("separation",8);side.add_child(tabs)
	var group:=ButtonGroup.new()
	for p in [["device","设备"],["ops","运营与研究"]]:
		var key:String=p[0]
		var t:=_btn(tabs,p[1],func():set_side_page(key),"BuildButton");t.name="Tab_"+key
		t.toggle_mode=true;t.button_group=group;t.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		side_tabs[key]=t
	# U-04: in build mode the chosen type's rated figures (this field's level applied) sit on top
	# of the device page; the selected device keeps its own card below. Hidden on the ops page.
	build_card=PanelContainer.new();build_card.name="BuildPreview";side.add_child(build_card)
	var bv:=VBoxContainer.new();bv.add_theme_constant_override("separation",4);build_card.add_child(bv)
	build_title=_label(bv,"PanelTitle","")
	build_text=_label(bv,"AuxLabel","");build_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	build_card.visible=false
	var card:=PanelContainer.new();card.name="DetailCard";side.add_child(card);detail_card=card
	var v:=VBoxContainer.new();v.add_theme_constant_override("separation",4);card.add_child(v)
	# The 设备 tab names this page, so the card has no separate title; the device name leads.
	detail.name=_label(v,"","");detail.name.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	# A1: the actions sit right under the name, which only changes with the selection, so the
	# lines below (risk, repair, cooling) can appear or vanish without moving them. Buttons whose
	# text changes get the width of their widest text, so the row always wraps the same way.
	detail.row=_flow(v)
	detail.pause=_btn(detail.row,"暂停发电",func():send({"action":"device_pause","id":selected}))
	detail.move=_btn(detail.row,"移动",start_move)
	detail.remove=_btn(detail.row,"拆除",func():send({"action":"remove","id":selected}))
	detail.repair=_btn(detail.row,"维修…",ask_repair)
	detail.upgrade=_btn(detail.row,"升级类型",upgrade_selected)
	_fit_btn(detail.pause,["暂停发电","恢复发电"]);_fit_btn(detail.repair,["维修…","维修中","热损坏维修…"])
	detail.state=_label(v,"MutedLabel","");detail.state.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	detail.risk=_label(v,"WarnTitle","");detail.risk.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	detail.rep_text=_label(v,"AuxLabel","");detail.rep_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;detail.rep=_bar(v)
	# Meter rows: value and bar side by side (one line each) so the detail card fits 1280x720.
	for k in ["dur","heat"]:
		var row:=HBoxContainer.new();row.add_theme_constant_override("separation",8);v.add_child(row);detail[k+"_row"]=row
		var l:=_label(row,"AuxLabel","");l.custom_minimum_size.x=150;detail[k+"_text"]=l
		var bar:=_bar(row);bar.size_flags_horizontal=Control.SIZE_EXPAND_FILL;bar.size_flags_vertical=Control.SIZE_SHRINK_CENTER;detail[k]=bar
	# U-04/U-09: rated figures (this field's level applied; for a battery also the field's
	# storage and its role), then U-07 cooling, then U-10 the scope of the type upgrade.
	detail.spec=_label(v,"AuxLabel","");detail.spec.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	detail.cool=_label(v,"AuxLabel","");detail.cool.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	detail.level=_label(v,"AuxLabel","");detail.level.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var opc:=PanelContainer.new();opc.name="OpsCard";side.add_child(opc);ops_card=opc
	var ov:=VBoxContainer.new();ov.add_theme_constant_override("separation",4);opc.add_child(ov)
	_label(ov,"PanelTitle","场地运营")
	var f1:=_flow(ov)
	ops.expand=_btn(f1,"",func():send({"action":"expand"}))
	ops.sale=_btn(f1,"售电优先",func():send({"action":"priority","value":"sale"}),"BuildButton")
	ops.research=_btn(f1,"科研优先",func():send({"action":"priority","value":"research"}),"BuildButton")
	ops.sale.toggle_mode=true;ops.research.toggle_mode=true
	ops.field_pause=_btn(f1,"",func():send({"action":"field_pause"}))
	ops.auto=_btn(f1,"",func():send({"action":"auto"}))
	_label(ov,"PanelTitle","科技研究")
	var f2:=_flow(ov)
	for k in ["auto","g2","battery","field_b"]:
		var key:String=k;ops["tech_"+k]=_btn(f2,"",func():send({"action":"research","kind":key}))
	ops.offline=_btn(f2,"",func():send({"action":"offline_research"}))
	# U-08: unmet prerequisites of each locked item and one next step, always shown (not only
	# in the disabled buttons' tooltips).
	ops.prereq=_label(ov,"AuxLabel","");ops.prereq.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	# A spec §3.1: alerts stay visible under either page and are pinned below the side panel
	# (outside its scroll), so an over-tall detail scrolls by itself instead of pushing them out.
	alert_box=PanelContainer.new();alert_box.name="AlertCard";alert_box.theme_type_variation="WarnCard";page.add_child(alert_box)
	var av:=VBoxContainer.new();av.add_theme_constant_override("separation",4);alert_box.add_child(av)
	alert_title=_label(av,"WarnTitle","");alert_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	alert_text=_label(av,"AuxLabel","");alert_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	alert_btn=_btn(av,"确认重开本轮…",ask_restart,"PrimaryButton")
	# Wrapped labels and flow rows settle their height only after the containers sort, which
	# can be frames after the change that caused it; lay out again whenever that happens.
	side.minimum_size_changed.connect(_queue_layout)
	alert_box.minimum_size_changed.connect(_queue_layout)
	alert_box.visibility_changed.connect(_queue_layout)
	set_side_page("device")

func _fit_btn(b:Button,texts:Array)->void:
	var keep:=b.text;var w:=0.0
	for t in texts:b.text=t;w=maxf(w,b.get_combined_minimum_size().x)
	b.text=keep;b.custom_minimum_size.x=ceilf(w)

func _build_bar()->void:
	build_bar=PanelContainer.new();build_bar.name="BuildBar";build_bar.theme_type_variation="BarPanel";page.add_child(build_bar)
	var row:=HBoxContainer.new();row.add_theme_constant_override("separation",8);build_bar.add_child(row)
	for k in B.TYPES:
		var value:String=k
		var b:=_btn(row,View.NAMES[k],func():choose_build(value),"BuildButton");b.name="Build_"+k;b.toggle_mode=true
		b.icon=th.building(k);b.expand_icon=true;b.add_theme_constant_override("icon_max_width",24);b.custom_minimum_size=Vector2(0,32)
		build_btns[k]=b
	mode_label=_label(row,"AuxLabel","");mode_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	mode_label.size_flags_vertical=Control.SIZE_SHRINK_CENTER;mode_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;mode_label.clip_text=true
	# The line switches between 12 px hints and 14 px warnings; reserve the taller line so the
	# row never moves.
	mode_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	mode_label.custom_minimum_size.y=_alert_line_h(mode_label)
	# A2: a visible way out of build / move mode at the end of the line. Its slot is always
	# reserved, so the mode line keeps one width in and out of a mode (E1-02 F2: it may not move).
	var slot:=Control.new();slot.name="EndModeSlot";slot.size_flags_vertical=Control.SIZE_SHRINK_CENTER;row.add_child(slot)
	end_mode_btn=_btn(slot,"结束建造",cancel_mode,"SmallButton");end_mode_btn.name="EndMode";end_mode_btn.visible=false
	_fit_btn(end_mode_btn,["结束建造","取消移动"])
	end_mode_btn.size=end_mode_btn.get_combined_minimum_size();slot.custom_minimum_size=end_mode_btn.size

# One 14 px line, measured on Chinese text so the system CJK fallback font is included.
func _alert_line_h(l:Label)->float:
	var f:=l.get_theme_font("font")
	return ceilf(maxf(f.get_height(P5Theme.FONT.alert),f.get_string_size("尚未保存Ag",HORIZONTAL_ALIGNMENT_LEFT,-1,P5Theme.FONT.alert).y))

func _build_footer()->void:
	footer=HBoxContainer.new();footer.name="Footer";footer.add_theme_constant_override("separation",4);page.add_child(footer)
	save_label=_label(footer,"BgMutedLabel","")
	# A7: the save version (and, when halted, the reason) is in the tooltip, so the label takes
	# hover (a Label ignores the mouse by default).
	save_label.mouse_filter=Control.MOUSE_FILTER_PASS
	notice=_label(footer,"BgMutedLabel","");notice.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	notice.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;notice.clip_text=true
	theme_btn=_btn(footer,"",cycle_theme,"SmallButton");theme_btn.name="ThemeButton"
	motion_btn=_btn(footer,"",func():set_motion(not motion),"SmallButton");motion_btn.name="MotionButton";_sync_motion_btn()
	save_btn=_btn(footer,"保存",save_now,"SmallButton")
	_btn(footer,"导出存档…",func():choose(true),"SmallButton")
	_btn(footer,"导入存档…",func():choose(false),"SmallButton")
	_btn(footer,"重开本轮…",ask_restart,"SmallButton")
	_btn(footer,"保存并退出",quit_saved,"SmallButton")
	for c in footer.get_children():c.size_flags_vertical=Control.SIZE_SHRINK_CENTER

func _build_strip()->void:
	status_strip=PanelContainer.new();status_strip.name="StatusStrip";status_strip.theme_type_variation="StatusStrip";add_child(status_strip)
	var row:=HBoxContainer.new();row.add_theme_constant_override("separation",12);status_strip.add_child(row)
	strip_alert=_label(row,"WarnTitle","");strip_alert.name="StripAlert";strip_alert.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	strip_alert.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;strip_alert.clip_text=true;strip_alert.mouse_filter=Control.MOUSE_FILTER_PASS
	strip_save=_label(row,"MutedLabel","");strip_save.name="StripSave";strip_save.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	strip_save.mouse_filter=Control.MOUSE_FILTER_PASS
	for l in [strip_alert,strip_save]:
		l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;l.custom_minimum_size.y=_alert_line_h(l)
	status_strip.visible=false

func _build_busy()->void:
	busy=CenterContainer.new();busy.name="Settlement";busy.mouse_filter=Control.MOUSE_FILTER_STOP
	busy.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(busy)
	busy_card=PanelContainer.new();busy_card.name="SettlementCard";busy_card.theme_type_variation="InfoCard";busy_card.custom_minimum_size=Vector2(420,0);busy.add_child(busy_card)
	var v:=VBoxContainer.new();v.add_theme_constant_override("separation",8);busy_card.add_child(v)
	busy_title=_label(v,"PanelTitle","正在结算离线进度");busy_title.name="SettlementTitle"
	busy_text=_label(v,"AuxLabel","");busy_bar=_bar(v)
	# A6: the same card turns into the result in place.
	result_box=VBoxContainer.new();result_box.name="Result";result_box.add_theme_constant_override("separation",4);v.add_child(result_box)
	for k in ["main","coins","research","notes","risk"]:
		var l:=_label(result_box,"","");l.name="Result_"+k;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;result_lines[k]=l
	var row:=HBoxContainer.new();row.alignment=BoxContainer.ALIGNMENT_END;result_box.add_child(row)
	result_ok=_btn(row,"知道了",close_result,"PrimaryButton");result_ok.name="ResultOk"
	# Focus stays on the button while the card is up: the card blocks the page, so Tab, Shift+Tab
	# and the arrows may not reach a control behind it.
	for s in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:result_ok.set_focus_neighbor(s,NodePath("."))
	result_ok.focus_next=NodePath(".");result_ok.focus_previous=NodePath(".")
	result_box.visible=false
	busy.visible=false

# A spec §3.1/§3.2: side-by-side at logical >=1240x700, otherwise one scrolling column.
# Cells are always 96x72; only the surrounding layout changes.
func relayout()->void:
	if page==null:return
	var vs:=size
	var was:=compact
	compact=vs.x<WIDE.x or vs.y<WIDE.y
	# The mode line's wording depends on compact (A5); redo it on the next refresh.
	if compact!=was:sig=""
	margin=16.0 if compact else 28.0
	var top:=12.0 if compact else 24.0
	var mapmin:Vector2=map.min_size()
	var w:=minf(maxf(vs.x-2*margin,mapmin.x),MAX_W)
	var x0:=maxf(margin,(vs.x-w)/2)
	var on_field:=page_name=="field"
	region.visible=not on_field
	for n in [map,side_scroll,build_bar]:n.visible=on_field
	if not on_field:alert_box.visible=false
	status_strip.visible=on_field and compact
	if status_strip.visible and save_label.text!="":_sync_strip()
	var strip_h:=status_strip.get_combined_minimum_size().y if status_strip.visible else 0.0
	status_strip.position=Vector2(0,vs.y-strip_h);status_strip.size=Vector2(vs.x,strip_h)
	scroller.offset_bottom=-strip_h
	header.position=Vector2(x0,top);header.size=Vector2(w,HEADER_H)
	var page_size:=vs
	var alert_h:=alert_box.get_combined_minimum_size().y if alert_box.visible else 0.0
	if not on_field:
		region.position=Vector2.ZERO;region.size=vs
		footer.position=Vector2(x0,vs.y-8-FOOT_H);footer.size=Vector2(w,FOOT_H)
	elif not compact:
		var main_top:=top+HEADER_H+GAP
		var foot_y:=vs.y-8-FOOT_H;var bar_y:=foot_y-8-BAR_H
		var main_h:=maxf(bar_y-GAP-main_top,mapmin.y)
		map.position=Vector2(x0,main_top);map.size=Vector2(w-SIDE_W-GAP,main_h)
		var sx:=x0+w-SIDE_W
		var side_h:=maxf(0.0,main_h-(alert_h+SIDE_GAP if alert_box.visible else 0.0))
		side_scroll.position=Vector2(sx,main_top);side_scroll.size=Vector2(SIDE_W,side_h)
		alert_box.position=Vector2(sx,main_top+side_h+SIDE_GAP);alert_box.size=Vector2(SIDE_W,alert_h)
		build_bar.position=Vector2(x0,main_top+main_h+GAP);build_bar.size=Vector2(w,BAR_H)
		footer.position=Vector2(x0,build_bar.position.y+BAR_H+8);footer.size=Vector2(w,FOOT_H)
		page_size.y=maxf(vs.y,footer.position.y+FOOT_H+8)
	else:
		var y:=top+HEADER_H+GAP
		map.position=Vector2(x0,y);map.size=Vector2(w,mapmin.y);y+=mapmin.y+GAP
		build_bar.position=Vector2(x0,y);build_bar.size=Vector2(w,BAR_H);y+=BAR_H+GAP
		var side_h:=side.get_combined_minimum_size().y
		side_scroll.position=Vector2(x0,y);side_scroll.size=Vector2(w,side_h);y+=side_h+SIDE_GAP
		if alert_box.visible:alert_box.position=Vector2(x0,y);alert_box.size=Vector2(w,alert_h);y+=alert_h+SIDE_GAP
		y+=GAP-SIDE_GAP
		footer.position=Vector2(x0,y);footer.size=Vector2(w,FOOT_H);y+=FOOT_H+8
		page_size=Vector2(maxf(vs.x,w+2*margin),maxf(vs.y-strip_h,y))
	page.custom_minimum_size=page_size
	map.arrange();region.arrange()
	queue_redraw()

# Coalesces layout requests from size signals into one relayout after the current batch of
# container sorts, so a page switch or new alert lays out without waiting for a game tick.
func _queue_layout()->void:
	if layout_queued:return
	layout_queued=true
	_do_layout.call_deferred()

func _do_layout()->void:
	layout_queued=false;relayout()

func _draw()->void:
	if th!=null:draw_rect(Rect2(Vector2.ZERO,size),th.c("bg"))

# ---- interface used by p5_field_map.gd / p5_region.gd ----
func game()->Dictionary:return session.state.game
func locked()->bool:return session.halted or not session.settlement.is_empty()
func page_margin()->float:return margin
func content_top()->float:return header.position.y+header.size.y+GAP if header!=null else 96.0
func current_alerts()->Array:return View.alerts(game(),session.halted)
func site_open(fi:int)->bool:return fi==0 or bool(game().active_b)
func cell_hint(x:int,y:int)->Dictionary:return mode_hints().get(Vector2i(x,y),{})

func lock_text()->String:
	return "尚未保存，经营已暂停：请先重试保存" if session.halted else "正在结算离线进度，完成前暂不可操作"

# Real rule answer for a command on the live state (p4_model.command duplicates its input).
func dry(cmd:Dictionary)->Dictionary:
	var c:=cmd.duplicate();if not c.has("field"):c.field=field
	var r:Dictionary=Growth.command(session.state,c)
	return {"ok":bool(r.ok),"reason":String(r.get("reason",""))}

# Coin change of a command, read by running the real rule on a discarded copy holding a
# full wallet; null when the rule rejects it for a reason other than coins.
func coin_delta(cmd:Dictionary):
	var probe:Dictionary=session.state.duplicate(true);probe.game.core.coins=B.LIMIT
	var c:=cmd.duplicate();if not c.has("field"):c.field=field
	var r:Dictionary=Growth.command(probe,c)
	if not r.ok:return null
	return int(r.state.game.core.coins)-B.LIMIT

func cost_text(action:String)->String:
	var key:="%d|%s"%[int(session.state.event_id),action]
	if not cost_cache.has(key):
		cost_cache.clear()
		var d=coin_delta({"action":action,"field":0})
		cost_cache[key]=View.money(-int(d)) if d!=null else "—"
	return cost_cache[key]

func reason_text(reason:String,cmd:Dictionary)->String:
	var g:=game();var k:String=cmd.get("kind","")
	match reason:
		"不可建格":return "禁建格（场地原有地形）"
		"格位占用":return "此格已有设备，结束建造后可查看" if cmd.get("action","")=="build" else "此格已有设备"
		"右侧两列需扩建","未扩建格":return "需先扩建场地A（%s 金币）"%cost_text("expand")
		"金币不足或类型无效":return "金币不足（需 %s）"%View.money(int(B.COST.get(k,0)))
		"科技未解锁":return "需先研究%s科技"%View.NAMES.get(k,"")
		"场地启用条件不足":
			if not g.eligible_b:return "需研究场地B科技"
			return "场地B已启用" if g.active_b else "金币不足（需 %s）"%cost_text("activate")
		"扩建条件不足":return "场地A已扩建" if g.expanded else "金币不足（需 %s）"%cost_text("expand")
		"金币不足或已升级":
			var w:=upgrade_why(g,g.core.fields[field],k,upgrade_price(k))
			if w!="":return w
		"离线科技条件不足":
			if g.bankrupt:return "本轮已破产，请确认重开"
			if int(session.state.cap)==86400:return "离线上限已满"
			if not g.active_b:return "需先研究并启用场地B" if not g.eligible_b else "需先在区域选择启用场地B"
			return "研究点不足"
	return zh_message(reason)

# F3: Chinese for the save store's messages (p3_store.gd, unchanged). The original text stays
# in session.message and is shown as the technical detail in the save status tooltip.
const STORE_ZH:={
	"Save blocked or clock moved backwards.":"存档写入已停止，或系统时间早于上次保存",
	"Cannot create save directory.":"无法创建存档文件夹",
	"Injected write failure.":"写入存档失败（测试注入）",
	"Cannot write save.":"无法写入存档文件",
	"Save readback failed.":"存档写入后校验失败",
	"Injected replacement failure.":"替换存档失败（测试注入）",
	"Could not preserve previous revision.":"无法保留上一版存档备份",
	"Atomic save replacement failed.":"替换存档文件失败",
	"Commit outcome uncertain; restart to recover.":"无法确认是否已保存，请重新启动游戏以恢复",
	"Unsupported save version. Original files preserved.":"存档版本不受支持，原文件已保留",
	"No valid save. Files preserved; no automatic reset.":"没有可用的存档，原文件已保留，不会自动重置",
	"导入payload无效":"导入文件内容无效"}

func zh_message(m:String)->String:
	var head:="尚未保存：" if m.begins_with("尚未保存：") else ""
	var body:=m.trim_prefix(head)
	return head+String(STORE_ZH.get(body,body))

# The untranslated store text, for the technical-detail tooltip; "" when already Chinese.
func store_detail(m:String)->String:
	var body:=m.trim_prefix("尚未保存：")
	return "技术详情：%s"%body if STORE_ZH.has(body) else ""

# Build / move hints for every visible cell, one real dry run each; cached per tick.
func mode_hints()->Dictionary:
	if build_kind=="" and move_id<0:return {}
	var key:="%d|%d|%d|%s|%d|%s"%[int(game().core.ticks),int(session.state.event_id),field,build_kind,move_id,session.halted]
	if key==hint_key:return hints
	hint_key=key;hints={}
	for y in range(View.rows(field)):
		for x in range(6):hints[Vector2i(x,y)]=_hint(x,y)
	return hints

func _hint(x:int,y:int)->Dictionary:
	var at:=View.coord(x,y)
	if move_id>=0:
		var m:=View.find(game(),field,move_id)
		if int(m.get("x",-1))==x and int(m.get("y",-1))==y:return {"ok":false,"same":true,"text":at+" · 原位置（点击取消移动）"}
		var r:=dry({"action":"move","id":move_id,"x":x,"y":y})
		return {"ok":r.ok,"text":at+(" · 移到此处" if r.ok else " · "+reason_text(r.reason,{"action":"move"}))}
	var r:=dry({"action":"build","kind":build_kind,"x":x,"y":y})
	if r.ok:return {"ok":true,"text":"%s · 建造%s %s 金币"%[at,View.NAMES[build_kind],View.money(int(B.COST[build_kind]))]}
	return {"ok":false,"text":at+" · "+reason_text(r.reason,{"action":"build","kind":build_kind})}

# A5: the first unmet condition for building k on this field, "" when some cell takes it. Read
# by dry-running the real build rule on each empty cell (stopping at the first ok); a field-wide
# answer (coins, tech, lab before expansion) wins over the locked-columns one. Terrain cells
# (p1_model.valid_cell) and occupied cells are skipped without a dry run: the rule can only
# reject them, and a dry run copies the whole state. Cached per tick like mode_hints.
func build_block(k:String)->String:
	var key:="%d|%d|%d"%[int(game().core.ticks),int(session.state.event_id),field]
	if key!=block_key:block_key=key;blocks={}
	if not blocks.has(k):blocks[k]=_build_block(k)
	return blocks[k]

func _build_block(k:String)->String:
	var cols:=false
	for y in range(View.rows(field)):
		for x in range(6):
			if not B.valid_cell(field,x,y) or not View.building_at(game(),field,x,y).is_empty():continue
			var r:=dry({"action":"build","kind":k,"x":x,"y":y})
			if r.ok:return ""
			if r.reason=="右侧两列需扩建":cols=true
			else:return "金币不足" if r.reason=="金币不足或类型无效" else reason_text(r.reason,{"action":"build","kind":k})
	return reason_text("右侧两列需扩建",{}) if cols else "本场地没有空格"

# ---- view switching and modes ----
func site_action(fi:int)->void:
	if site_open(fi):enter_field(fi)
	else:send({"action":"activate","field":0})

func enter_field(fi:int)->void:
	_clear_mode();field=fi;page_name="field"
	if View.find(game(),field,selected).is_empty():selected=-1
	sig="";relayout();refresh()

func go_region()->void:
	_clear_mode();page_name="region";sig="";relayout();refresh()

func _clear_mode()->void:
	build_kind="";move_id=-1;hint_key="";hints={}

func cancel_mode()->void:
	if build_kind=="" and move_id<0:return
	_clear_mode();sig="";refresh()

func choose_build(k:String)->void:
	if build_kind==k:cancel_mode();return
	_clear_mode();build_kind=k
	# The build preview sits on top of the device page (the ops page keeps its research in view).
	if side_page!="device":set_side_page("device")
	side_scroll.scroll_vertical=0
	sig="";refresh()

func start_move()->void:
	if selected<0:return
	if locked():flash(lock_text());return
	_clear_mode();move_id=selected;sig="";refresh()

func on_target_changed()->void:_sync_mode_label()

# Click / Enter on a cell. Focus alone never selects; only this does.
func activate_cell(x:int,y:int)->void:
	if build_kind!="" or move_id>=0:
		if locked():flash(lock_text());return
		var h:=cell_hint(x,y)
		if h.get("same",false):cancel_mode();return
		if not h.get("ok",false):flash(h.get("text","此格不可用"));return
		if build_kind!="":send({"action":"build","kind":build_kind,"x":x,"y":y})
		else:
			var id:=move_id;_clear_mode()
			send({"action":"move","id":id,"x":x,"y":y})
		return
	var b:=View.building_at(game(),field,x,y)
	selected=int(b.id) if not b.is_empty() else -1
	# Picking a device on the map shows its details even if the ops page was open.
	if selected>=0 and side_page!="device":set_side_page("device")
	sig="";refresh()

func flash(text:String)->void:
	flash_text=text;flash_until=Time.get_ticks_msec()+4000;flash_lock=_lock_kind();sig="";refresh()

func _lock_kind()->String:
	if session.halted:return "halted"
	return "" if session.settlement.is_empty() else "settlement"

func send(cmd:Dictionary)->void:
	if not cmd.has("field"):cmd.field=field
	if locked():flash(lock_text());return
	var before:String=session.message
	if not session.send(cmd,Time.get_ticks_msec()):
		var reason:String=session.message
		# A rejected command leaves the save untouched; keep the footer on the save status.
		if not session.halted:session.message=before
		flash(reason_text(reason,cmd))
	sig="";hint_key="";refresh()

func upgrade_selected()->void:
	var b:=View.find(game(),field,selected)
	if not b.is_empty():send({"action":"upgrade","kind":String(b.kind)})

func confirm(cmd:Dictionary,title:String,text:String,ok:String)->void:
	pending=cmd;if not pending.has("field"):pending.field=field
	confirmation.title=title;confirmation.dialog_text=text;confirmation.get_ok_button().text=ok
	confirmation.reset_size();confirmation.popup_centered()

func ask(cmd:Dictionary,text:String)->void:confirm(cmd,"请确认",text,"确认")

func _confirmed()->void:
	if pending.get("action")=="import":
		session.import_save(import_data,true,wall(),Time.get_ticks_msec());sig=""
	elif not pending.is_empty():send(pending)
	pending={};import_data=PackedByteArray()

func ask_repair()->void:
	var g:=game();var b:=View.find(g,field,selected)
	if b.is_empty():return
	var cmd:={"action":"repair","id":selected,"confirmed":true}
	var d=coin_delta(cmd)
	if d==null:flash(reason_text(dry(cmd).reason,cmd));return
	var cost:=View.money(-int(d));var total:=View.repair_total(g,field,selected)
	var warn:=heat_warning(g,b)
	if b.damage=="heat_broken":
		confirm(cmd,"确认热损坏维修","需手动确认。花费%s金币，预计%d秒。完成后保持暂停，请确认散热后再启动。"%[cost,total]+warn,"确认维修")
	else:
		confirm(cmd,"确认付费维修","维修%s%s将花费%s金币，预计%d秒。"%[View.field_name(field),View.NAMES[b.kind],cost,total]+warn,"确认维修")

# A repair only resets durability (p2_model), so a device still above the overheat line keeps
# losing it afterwards; without an adjacent cooler its heat never falls. Short lines keep the
# dialog as wide as before.
# A4: an adjacent cooler does not mean the heat is falling: a running g2 makes 14000 a tick and
# one cooler removes at most 10000, and opening this dialog pauses nothing (the repair pauses the
# device only once confirmed, p2_model.start_repair). So "falling" is the real rule's answer for
# the next tick: one p1_model.step on a copy (step duplicates its input).
func heat_warning(g:Dictionary,b:Dictionary)->String:
	if int(b.heat)<=View.OVERHEAT:return ""
	var line:=View.OVERHEAT/1000
	var text:="\n当前温度 %.1f，高于超温线 %d。"%[int(b.heat)/1000.0,line]
	if View.cooling_partners(g,field,b).is_empty():
		return text+"\n无相邻散热，温度不会下降，修好后仍会损耗直至热损坏。\n建议先在上下左右相邻格建散热单元，降到 %d 或以下再维修。"%line
	if int(Recovery.find(B.step(g.core),field,int(b.id)).heat)<int(b.heat):
		return text+"\n相邻散热正在降温，建议降到 %d 或以下再维修。"%line
	if b.damage=="none" and not b.paused and not g.core.fields[field].paused:
		return text+"\n仍在发电，相邻散热不足以降温。\n建议先暂停发电，降到 %d 或以下再维修。"%line
	return text+"\n相邻散热当前未使温度下降，修好后仍会损耗。"

func set_side_page(p:String)->void:
	side_page=p
	detail_card.visible=p=="device";ops_card.visible=p=="ops"
	for k in side_tabs:side_tabs[k].set_pressed_no_signal(k==p)
	side_scroll.scroll_vertical=0
	_queue_layout()
	if header!=null:sig="";refresh()

# Session-only; turning motion off stops per-frame repaints and draws the static ring.
func set_motion(on:bool)->void:
	motion=on;_sync_motion_btn()
	if map!=null:map.sync();map.tick_anim()

func _sync_motion_btn()->void:
	if motion_btn!=null:
		motion_btn.text="动效：开" if motion else "动效：关"
		motion_btn.tooltip_text="仅本次运行有效，不写入存档或配置"

func ask_restart()->void:
	confirm({"action":"restart","confirmed":true},"确认重开本轮","清除本轮金币、设备、建筑类型等级及场地投入；保留长期科技、研究点和场地解锁资格。场地启用/扩建需重新购买。","确认重开")

func _unhandled_input(event:InputEvent)->void:
	# A6: Esc closes the result card like the other 知道了 notices, and never reaches the mode
	# behind it.
	if result_open and event.is_action_pressed("ui_cancel"):close_result();return
	if event.is_action_pressed("ui_cancel") and (build_kind!="" or move_id>=0):
		cancel_mode();get_viewport().set_input_as_handled()

func _process(dt:float)->void:
	var settling:bool=not session.settlement.is_empty()
	super._process(dt)
	# p3 writes its own settlement notice after every pump, the last one included. P5 shows the
	# progress on the busy card, so the footer stays empty while it runs; once the last pump has
	# committed, the footer is synced at once (as in refresh: a save failure and its detail
	# first), so the result card never opens beside the expired settlement / revision text.
	if notice!=null and settling:
		if session.settlement.is_empty():_sync_footer()
		else:notice.text=""
	if foreground and Time.get_ticks_msec()>=next_theme_check:check_theme()

# GDScript runs _notification for every script in the chain, so p3's close handling still runs.
func _notification(what:int)->void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_IN,NOTIFICATION_APPLICATION_RESUMED:
			foreground=true
			if th!=null:check_theme()
		NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED:foreground=false

# ---- day / night (A spec §6.5) ----
# Local system time only: 06:00 (inclusive) to 18:00 (exclusive) is day. "" = unreadable.
func local_theme()->String:
	var t=clock_source.call()
	if not t is Dictionary or not t.has("hour"):return ""
	var h:=int(t.hour)
	if h<0 or h>23:return ""
	return "day" if h>=6 and h<18 else "night"

# Picks the wanted theme and applies it only when the class changes. An unreadable clock
# keeps whatever is showing (the very first fallback is day, the P5Theme default).
func check_theme(now:int=-1)->void:
	next_theme_check=(Time.get_ticks_msec() if now<0 else now)+THEME_CHECK_MS
	var want:String=theme_pref if theme_pref!="auto" else local_theme()
	if want!="" and want!=th.mode:apply_theme(want)
	elif theme_btn!=null:_sync_theme_btn()

# Swaps colours and textures in place: no node is rebuilt, so selection, build/move mode,
# hover, focus and any open dialog (with its pending command) are untouched.
func apply_theme(m:String)->void:
	print("P5_THEME mode=%s pref=%s at=%s"%[m,theme_pref,Time.get_time_string_from_system()])
	th.mode=m;theme=th.make_theme()
	for k in build_btns:build_btns[k].icon=th.building(k)
	map.retheme();map.queue_redraw();region.sig="";region.queue_redraw()
	sig="";queue_redraw();refresh()

func set_theme_pref(p:String)->void:
	theme_pref=p;check_theme()

func cycle_theme()->void:
	set_theme_pref({"auto":"day","day":"night","night":"auto"}[theme_pref])

func _sync_theme_btn()->void:
	var now:String="白天" if th.mode=="day" else "夜晚"
	theme_btn.text="主题：自动（%s）"%now if theme_pref=="auto" else "主题：%s"%now
	theme_btn.tooltip_text="切换 自动 / 白天 / 夜晚，只在本次运行有效。自动：本机时间 06:00–18:00 为白天，其余为夜晚。"

# ---- file pickers and import / export copy (A spec §5.2) ----
func choose(exporting:bool)->void:
	if not session.settlement.is_empty():return
	picker.file_mode=FileDialog.FILE_MODE_SAVE_FILE if exporting else FileDialog.FILE_MODE_OPEN_FILE
	picker.title="导出经营存档" if exporting else "导入经营存档"
	picker.ok_button_text="保存文件" if exporting else "选择文件"
	var s:=dialog_size(Vector2(900,600));var vp:=get_viewport_rect().size
	# Centre the whole frame (title bar above the content, border below), not just the content.
	picker.popup(Rect2i(Vector2i(int((vp.x-s.x)/2),int((vp.y-s.y-FRAME_EXTRA.y)/2+P5Theme.TITLE_H)),s))

# Embedded frame around a dialog's content: 8+8 px sides, title bar + 8 px bottom.
const FRAME_EXTRA:=Vector2(16,P5Theme.TITLE_H+8)
# Content size of at most `want` whose frame fits the window minus a 32 px margin.
func dialog_size(want:Vector2)->Vector2i:
	var room:=get_viewport_rect().size-Vector2(32,32)-FRAME_EXTRA
	return Vector2i(int(minf(want.x,room.x)),int(minf(want.y,room.y)))

func inform(title:String,text:String)->void:
	info_dialog.title=title;info_dialog.dialog_text=text
	# F9: a long path wraps inside a dialog that fits the window instead of widening it.
	var label:=info_dialog.get_label();label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var font:=label.get_theme_font("font");var fs:=label.get_theme_font_size("font_size");var natural:=0.0
	for line in text.split("\n"):natural=maxf(natural,font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x)
	label.custom_minimum_size.x=minf(ceilf(natural)+2,dialog_size(Vector2(560,0)).x-32)
	info_dialog.reset_size();info_dialog.popup_centered()

func file_selected(path:String)->void:
	if picker.file_mode==FileDialog.FILE_MODE_SAVE_FILE:
		if path.get_base_dir().simplify_path()==session.store.directory.simplify_path():
			inform("导出失败","请选择游戏存档目录以外的位置。");return
		if not session.halted:save_now()
		var bytes:PackedByteArray=session.store.export_bytes()
		if bytes.is_empty():inform("导出失败","没有可导出的已确认快照。");return
		var out:=FileAccess.open(path,FileAccess.WRITE)
		if out==null:
			inform("导出失败","无法写入所选位置。请选择可写位置。\n技术详情：%s"%error_string(FileAccess.get_open_error()));return
		out.store_buffer(bytes);out.flush()
		var err:=out.get_error();out.close()
		if err!=OK:inform("导出失败","无法写入所选位置。请选择可写位置。\n技术详情：%s"%error_string(err));return
		session.message="已导出最后确认快照"
		inform("已导出最后确认快照","此文件不包含尚未保存的内存进度。\n"+path)
	else:
		var file:=FileAccess.open(path,FileAccess.READ)
		if file==null or file.get_length()>65536:inform("导入失败","无法读取所选文件，或文件超过 64 KB。");return
		import_data=file.get_buffer(file.get_length())
		var checked:Dictionary=session.store.validate_import_bytes(import_data)
		if not checked.ok:import_data=PackedByteArray();inform("导入失败",zh_message(String(checked.message)));return
		confirm({"action":"import"},"确认替换当前存档","将替换当前经营档并备份旧档。导入不会按文件年代追加离线进度。","确认替换")
	sig="";refresh()

# ---- refresh (replaces p3/p4 refresh entirely; the P5 tree has no 36-button grid) ----
func refresh()->void:
	if session==null or map==null:return
	_sync_result()
	# The settlement's progress is not in the signature below (the world does not move while it
	# runs), so the busy card reads it on every refresh, i.e. after every pump.
	if not session.settlement.is_empty():
		var s:Dictionary=session.settlement
		busy_text.text="已处理%d / %d秒，完成前暂不可操作。"%[int(s.get("processed",0)),int(s.get("steps",0))]
		busy_bar.max_value=maxi(1,int(s.get("steps",0)));busy_bar.value=int(s.get("processed",0))
	var g:=game()
	coins_label.text=View.money(int(g.core.coins))
	research_label.text=View.money(int(g.core.research))
	round_label.text="第 %d 轮"%int(g.round)
	# F10: a save-failure / "please retry" flash belongs to the lock and must not outlive it.
	if flash_text!="" and (Time.get_ticks_msec()>flash_until or (flash_lock!="" and _lock_kind()!=flash_lock)):flash_text=""
	var key:="%d|%d|%d|%d|%s|%s|%d|%s|%s|%s|%d|%s|%s"%[int(g.core.ticks),int(session.state.event_id),field,selected,page_name,build_kind,move_id,
		session.halted,session.settlement.is_empty(),th.mode,session.store.revision,flash_text,session.message]
	if key==sig:return
	sig=key
	if page_name=="field" and not site_open(field):
		_clear_mode();page_name="region";relayout()
	if View.find(g,field,selected).is_empty():selected=-1
	if move_id>=0 and View.find(g,field,move_id).is_empty():_clear_mode()
	back_btn.visible=page_name=="field"
	title_label.text="区域选择" if page_name=="region" else "/ "+View.field_name(field).replace("场地","场地 ")
	if page_name=="region":region.sync()
	else:
		map.sync();_sync_detail();_sync_alerts();_sync_ops();_sync_build();_sync_mode_label()
	_sync_footer();_sync_strip()
	if result_open:_sync_result_risk()

# ---- A6 offline result card ----
# Takes each new report once. A finished offline report that wants the card (View rules) waits
# in `results`; an import drops them all, since they describe the world it replaced. The card
# opens only when nothing outranks it: no settlement running, the save not halted (p4_session
# clears the settlement before its checkpoint, so a failed commit is shown first and a result
# only once its state is saved, e.g. after a successful retry), and no confirmation / file
# picker / notice up (it queues behind them and takes neither their focus nor their pending).
func _sync_result()->void:
	if result_ok==null or confirmation==null:return
	if not is_same(session.report,report_seen):
		report_seen=session.report
		var r:Dictionary=session.report
		match String(r.get("kind","")):
			"import":results.clear();result_focus=null
			"offline":
				if View.offline_result_wanted(r):results.append(r.duplicate(true))
	var up:bool=not results.is_empty() and session.settlement.is_empty() and not session.halted and not _dialog_up()
	var opening:bool=up and not result_open
	result_open=up
	busy.visible=not session.settlement.is_empty() or result_open
	busy_title.text="离线结算结果" if result_open else "正在结算离线进度"
	busy_text.visible=not result_open;busy_bar.visible=not result_open;result_box.visible=result_open
	if opening:_show_result()

func _dialog_up()->bool:return confirmation.visible or picker.visible or info_dialog.visible

func _show_result()->void:
	var f:=get_viewport().gui_get_focus_owner()
	if f!=null and f!=result_ok:result_focus=f
	var x:Dictionary=View.offline_result(results[0])
	result_lines.main.text=x.main;result_lines.coins.text=x.coins;result_lines.research.text=x.research
	result_lines.notes.text="\n".join(x.notes);result_lines.notes.visible=not x.notes.is_empty()
	result_lines.notes.theme_type_variation="DangerTitle" if x.danger else "WarnTitle"
	_sync_result_risk()
	result_ok.grab_focus()

# The current top alert stays on the card beside the result. It is labelled 当前: it is the state
# now, not necessarily something that happened while offline. Same source and order as the
# alert card and the compact strip, which keep their order after the card closes.
func _sync_result_risk()->void:
	var l:Label=result_lines.risk;var list:=current_alerts()
	l.visible=not list.is_empty()
	if list.is_empty():return
	var a:Dictionary=list[0]
	l.theme_type_variation="DangerTitle" if a.tone=="danger" else "WarnTitle"
	l.text="当前最高风险 · %s：%s"%[a.title,a.text]+("（另有 %d 项）"%(list.size()-1) if list.size()>1 else "")

# Closing only hides the card: no model command, no checkpoint, no revision. The press is
# consumed here, so the same Return or click cannot reach the map or a button behind the card.
# The next waiting result, if any, opens in its place; after the last one focus goes back to
# where it was (after this event).
func close_result()->void:
	if not result_open:return
	get_viewport().set_input_as_handled()
	results.pop_front();result_open=false
	_sync_result()
	if results.is_empty():
		var f=result_focus;result_focus=null
		if is_instance_valid(f) and f.is_visible_in_tree() and f.focus_mode!=Control.FOCUS_NONE:f.grab_focus.call_deferred()

func _gate(b:Button,cmd:Dictionary)->void:
	var r:=dry(cmd)
	b.disabled=locked() or not r.ok
	b.tooltip_text=lock_text() if locked() else ("" if r.ok else reason_text(r.reason,cmd))

func _sync_detail()->void:
	var g:=game();var b:=View.find(g,field,selected);var has:=not b.is_empty()
	for k in ["state","risk","rep_text","rep","dur_row","heat_row","spec","cool","level","row"]:detail[k].visible=has
	if not has:detail.name.text="未选择设备 · 点击地图上的设备查看详情";return
	var s:=View.status(g,field,b);var gen:=View.generator(b);var id:=int(b.id)
	detail.name.text="%s #%d · %s %s"%[View.NAMES[b.kind],id,View.field_name(field),View.coord(int(b.x),int(b.y))]
	detail.state.text=s.detail
	detail.risk.visible=s.risk!="";detail.risk.text="△ "+s.risk
	_sync_repair(g,b,gen)
	for k in ["dur_row","heat_row"]:detail[k].visible=gen
	detail.dur_text.text="耐久 %d / 300"%int(b.durability)
	detail.dur.max_value=300;detail.dur.value=int(b.durability)
	detail.dur.theme_type_variation="DangerBar" if int(b.durability)<=60 else ""
	detail.heat_text.text="温度 %.1f · 超温线 %d"%[int(b.heat)/1000.0,View.OVERHEAT/1000]
	detail.heat.max_value=View.OVERHEAT*3/2;detail.heat.value=mini(int(b.heat),View.OVERHEAT*3/2)
	detail.heat.theme_type_variation="DangerBar" if s.hot else ("WarnBar" if int(b.heat)>View.OVERHEAT*4/5 else "")
	var f:Dictionary=g.core.fields[field]
	var spec:=View.spec_text(f,b.kind)
	if b.kind=="battery":spec+="\n"+View.storage_text(f)+"\n"+View.BATTERY_ROLE
	detail.spec.text=spec
	detail.cool.visible=gen or b.kind=="cooler"
	if detail.cool.visible:detail.cool.text=View.cooling_text(g,field,b)
	detail.pause.visible=gen;detail.repair.visible=gen
	detail.pause.text="恢复发电" if b.paused else "暂停发电"
	_gate(detail.pause,{"action":"device_pause","id":id})
	detail.move.disabled=locked()
	var refund=coin_delta({"action":"remove","id":id})
	detail.remove.text="拆除（退 %s）"%View.money(int(refund)) if refund!=null else "拆除"
	_gate(detail.remove,{"action":"remove","id":id})
	if gen:
		var rcmd:={"action":"repair","id":id,"confirmed":true}
		detail.repair.text="维修中" if not s.repair.is_empty() else ("热损坏维修…" if b.damage=="heat_broken" else "维修…")
		_gate(detail.repair,rcmd)
		var d=coin_delta(rcmd)
		if d!=null and not detail.repair.disabled:detail.repair.tooltip_text="花费 %s 金币"%View.money(-int(d))
	_sync_upgrade(g,f,String(b.kind))

# U-10 (PM triage 2026-10-14 §3): the upgrade is per field and per kind (p1_model writes
# fields[fi].levels[kind] only, no device id). The level is read from levels, never inferred from
# a failed dry run; the price is the real rule's charge (upgrade_price); enabled is the real dry
# run; a disabled button names every unmet fact, on the card itself and in the tooltip.
func _sync_upgrade(g:Dictionary,f:Dictionary,kind:String)->void:
	var price:=upgrade_price(kind);var cost:=View.money(price)
	var texts:=["本场地%s类型：已升级"%View.NAMES[kind],"本场地同类升级（%s 金币）"%cost,"同类升级（需 %s 金币）"%cost]
	var lv:=View.level(f,kind);var short:bool=int(g.core.coins)<price
	detail.upgrade.text=texts[0] if lv==1 else (texts[2] if short else texts[1])
	_fit_btn(detail.upgrade,texts)
	var r:=dry({"action":"upgrade","kind":kind})
	var why:="" if r.ok and not locked() else upgrade_why(g,f,kind,price)
	if why=="" and not r.ok:why=reason_text(r.reason,{"action":"upgrade","kind":kind})
	detail.upgrade.disabled=why!=""
	detail.upgrade.tooltip_text=why
	detail.level.text=View.level_text(f,field,kind)+("\n当前不可升级：%s"%why if why!="" and lv==0 else "")

# Coins the real upgrade rule charges for this kind on this field: run on a discarded copy with
# a full wallet and every other blocker lifted (level 0, tech owned, not bankrupt, B active).
func upgrade_price(kind:String)->int:
	var probe:Dictionary=session.state.duplicate(true);var pg:Dictionary=probe.game
	pg.core.coins=B.LIMIT;pg.bankrupt=false;pg.active_b=true;pg.core.fields[field].levels[kind]=0
	if kind in B.TECH and not kind in pg.core.tech:pg.core.tech.append(kind)
	var r:Dictionary=Growth.command(probe,{"action":"upgrade","kind":kind,"field":field})
	return B.LIMIT-int(r.state.game.core.coins) if r.ok else 0

# Why the upgrade is refused, in the rules' own order (save lock, p2 bankruptcy, p2 field B, p1
# level / coins / tech), split where the model joins them: "金币不足或已升级" is told apart by the
# stored level, and a missing tech is named even when coins are short too. "" = allowed.
func upgrade_why(g:Dictionary,f:Dictionary,kind:String,price:int)->String:
	if locked():return lock_text()
	if g.bankrupt:return "本轮已破产，请确认重开"
	if field==1 and not g.active_b:return "场地B未启用"
	if View.level(f,kind)==1:return "本场地%s已是等级 1，每个场地每类只能升级一次"%View.NAMES[kind]
	var why:=[]
	if int(g.core.coins)<price:why.append("金币不足（需 %s，还差 %s）"%[View.money(price),View.money(price-int(g.core.coins))])
	if kind in B.TECH and not kind in g.core.tech:why.append("需先研究%s科技"%View.NAMES[kind])
	return "；".join(why)

# A spec §4/§5.2 repair facts, all from the model: in progress -> "剩余 X / T 秒" with X =
# repairs.left and T from the rule; not started -> cost from a dry run of the real command (or
# p2_model.repair_cost when the command is currently rejected) and T from the rule.
func _sync_repair(g:Dictionary,b:Dictionary,gen:bool)->void:
	var id:=int(b.id);var ri:=View.repair_info(g,field,b)
	detail.rep.visible=not ri.is_empty()
	detail.rep_text.visible=gen and (not ri.is_empty() or b.damage!="none")
	if not ri.is_empty():
		var after:="完成后保持暂停，请确认散热后再启动" if ri.hot else ("完成后保持暂停（维修前已暂停）" if ri.paused_before else "完成后恢复发电")
		detail.rep_text.text="剩余 %d / %d 秒 · 费用 %s 金币（开始时已扣）\n%s"%[ri.left,ri.total,View.money(ri.cost),after]
		detail.rep.max_value=maxi(1,ri.total);detail.rep.value=clampi(ri.total-ri.left,0,ri.total)
		return
	if not detail.rep_text.visible:return
	var rcmd:={"action":"repair","id":id,"confirmed":true}
	var d=coin_delta(rcmd);var total:=View.repair_total(g,field,id)
	var cost:=View.money(-int(d)) if d!=null else View.money(Recovery.repair_cost(b))
	if b.damage=="heat_broken":
		# "须手动确认" is already on the state line, the button (热损坏维修…) and the dialog.
		detail.rep_text.text="维修：花费 %s 金币 · 预计 %d 秒 · 完成后保持暂停"%[cost,total]
	else:
		detail.rep_text.text="维修：花费 %s 金币 · 预计 %d 秒"%[cost,total]
		if g.expired.has("auto_unlocked"):
			detail.rep_text.text+="\n自动维护：%s"%("已开启，金币足够时自动开始维修" if g.auto[field] else "未开启")
	if d==null:detail.rep_text.text+="\n当前不可维修：%s"%reason_text(dry(rcmd).reason,rcmd)

func _sync_alerts()->void:
	var list:=current_alerts();var mine:=[];var other:=0
	for a in list:
		if a.field<0 or a.field==field:mine.append(a)
		else:other+=1
	alert_box.visible=not mine.is_empty() or other>0
	alert_btn.visible=bool(game().bankrupt)
	if not alert_box.visible:return
	var danger:=false
	for a in mine:danger=danger or a.tone=="danger"
	alert_box.theme_type_variation="DangerCard" if danger else ("WarnCard" if not mine.is_empty() else "InfoCard")
	alert_title.theme_type_variation="DangerTitle" if danger else "WarnTitle"
	# One short line per device alert (location + key fact); full sentences in the tooltip and
	# in the device detail, so the card stays small enough for both side pages at 1280x720.
	var lines:=[];var full:=[]
	for i in range(mini(3,mine.size())):lines.append("%s：%s"%[mine[i].title,mine[i].get("short",mine[i].text)])
	for a in mine:full.append("%s：%s"%[a.title,a.text])
	var more:=[]
	if mine.size()>3:more.append("另有 %d 项"%(mine.size()-3))
	if other>0:more.append("另一场地 %d 项（见区域选择）"%other);full.append("另一场地有 %d 项告警，可返回区域选择查看"%other)
	if not more.is_empty():lines.append(" · ".join(more))
	alert_title.text="△ "+(mine[0].title if not mine.is_empty() else "其他场地告警")
	alert_text.text="\n".join(lines);alert_box.tooltip_text="\n".join(full)

func _sync_ops()->void:
	var g:=game();var f:Dictionary=g.core.fields[field]
	ops.expand.visible=field==0 and not g.expanded
	ops.expand.text="扩建场地A（%s 金币）"%cost_text("expand");_gate(ops.expand,{"action":"expand"})
	ops.sale.set_pressed_no_signal(f.priority=="sale");ops.research.set_pressed_no_signal(f.priority=="research")
	for b in [ops.sale,ops.research]:b.disabled=locked() or bool(g.bankrupt)
	ops.field_pause.text="恢复本场地发电" if f.paused else "暂停本场地发电";_gate(ops.field_pause,{"action":"field_pause"})
	ops.auto.text="自动维护：%s"%("开" if g.auto[field] else "关");_gate(ops.auto,{"action":"auto"})
	var techs:={"auto":["自动维护",Recovery.TECH_COST.auto,g.expired.has("auto_unlocked")],"g2":["高载机组",Growth.PRICES.g2,"g2" in g.core.tech],
		"battery":["储能柜",Growth.PRICES.battery,"battery" in g.core.tech],"field_b":["场地B",Recovery.TECH_COST.field_b,bool(g.eligible_b)]}
	for k in techs:
		var b:Button=ops["tech_"+k];var t:Array=techs[k]
		if t[2]:b.text="%s 已研究"%t[0];b.disabled=true;b.tooltip_text=""
		else:b.text="研究%s %d RP"%[t[0],int(t[1])/1000];_gate(b,{"action":"research","kind":k})
	var hours:=int(session.state.cap)/3600
	var probe:Dictionary=session.state.duplicate(true);probe.game.core.research=B.LIMIT;probe.game.active_b=true;probe.game.bankrupt=false
	var r:Dictionary=Growth.command(probe,{"action":"offline_research","field":0})
	var offline_cost:=B.LIMIT-int(r.state.game.core.research) if r.ok else 0
	if r.ok:ops.offline.text="离线上限 %dh→%dh %d RP"%[hours,int(r.state.cap)/3600,offline_cost/1000];_gate(ops.offline,{"action":"offline_research"})
	else:ops.offline.text="离线上限 %dh（已满）"%hours;ops.offline.disabled=true;ops.offline.tooltip_text=""
	_sync_prereq(g,offline_cost)

# U-08 (PM triage §3): every locked research item's own unmet conditions and one next step, on
# the page (not only in tooltips); the disabled button's tooltip repeats its line. Bankruptcy and
# the save lock block every item whatever else is met, so they come first.
func _sync_prereq(g:Dictionary,offline_cost:int)->void:
	var needs:=View.tech_needs(g,offline_cost,cost_text("activate"))
	var blocked:bool=locked() or bool(g.bankrupt)
	var lines:=[]
	if locked():lines.append(lock_text())
	elif g.bankrupt:lines.append("本轮已破产：确认重开前不能研究（研究点和已研究科技保留）")
	for n in needs:
		lines.append("%s：%s"%[View.TECH_NAMES[n[0]],n[1]])
		var b:Button=ops["tech_"+n[0]] if n[0]!="offline" else ops.offline
		if not blocked:b.tooltip_text=n[1]
	if needs.is_empty():
		var done:bool=g.expired.has("auto_unlocked") and "g2" in g.core.tech and "battery" in g.core.tech and g.eligible_b and offline_cost==0
		if done:lines.append("科技已全部研究，离线上限已满")
		else:lines.append("未研究项目的其余前置均已满足" if blocked else "未研究项目的前置均已满足，可直接研究")
	ops.prereq.text="\n".join(lines)

func _sync_build()->void:
	# U-04: the chosen type's rated figures at this field's level, before it is placed.
	build_card.visible=build_kind!="" and side_page=="device"
	if build_kind!="":
		var f:Dictionary=game().core.fields[field]
		build_title.text="建造预览：%s（%s 金币）"%[View.NAMES[build_kind],View.money(int(B.COST[build_kind]))]
		build_text.text=View.spec_text(f,build_kind)+"\n"+View.level_short(f,build_kind)+("\n"+View.BATTERY_ROLE if build_kind=="battery" else "")
	for k in build_btns:
		var b:Button=build_btns[k];b.set_pressed_no_signal(build_kind==k);b.disabled=locked()
		# A disabled button says why, not just the price (F7).
		if locked():b.tooltip_text=lock_text();continue
		var why:=build_block(k)
		b.tooltip_text="建造%s · %s 金币"%[View.NAMES[k],View.money(int(B.COST[k]))]+("\n暂不可建：%s"%why if why!="" else "")

func _sync_mode_label()->void:
	if mode_label==null:return
	end_mode_btn.visible=build_kind!="" or move_id>=0
	end_mode_btn.text="结束建造" if build_kind!="" else "取消移动"
	if flash_text!="":mode_label.theme_type_variation="DangerTitle";mode_label.text=flash_text;return
	mode_label.theme_type_variation="AuxLabel"
	var t=map.target()
	var h:Dictionary=cell_hint(t.gx,t.gy) if t!=null else {}
	# A5: the compact column leaves this line 438 px (125%) / 267 px (150%), so it drops the
	# repeated 建造 and the shortcut tail (the end button sits right beside it) and keeps type,
	# price and the first unmet condition on one line. The expansion's own price is dropped there
	# too; it stays on the map's 需扩建 tag, the 扩建 button and the build button tooltip.
	var tail:="" if compact else " · 右键或 Esc 取消"
	if build_kind!="" and not h.is_empty():
		mode_label.text=h.text if compact else "建造%s：%s%s"%[View.NAMES[build_kind],h.text,tail]
	elif build_kind!="":
		# A5: before a cell is targeted, say the price and the first unmet condition.
		var why:=build_block(build_kind)
		if why=="":why="选择一个空格"
		var price:=View.money(int(B.COST[build_kind]))
		if compact:mode_label.text="%s %s 金币：%s"%[View.NAMES[build_kind],price,why.get_slice("（",0)]
		else:mode_label.text="建造%s（%s 金币）：%s%s"%[View.NAMES[build_kind],price,why,tail]
	elif move_id>=0:
		mode_label.text="移动 #%d：%s%s"%[move_id,h.get("text","选择目标空格"),tail]
	else:mode_label.text="选择建筑类型后点击空格建造；点击设备查看详情"

func _sync_footer()->void:
	if session.halted:
		save_label.theme_type_variation="DangerTitle";save_label.text="尚未保存 · 经营已暂停";save_btn.text="重试保存"
	else:
		# A7: the time of the last confirmed save (its anchor, local clock); the revision moves to
		# the tooltip.
		save_label.theme_type_variation="BgMutedLabel";save_btn.text="保存"
		save_label.text="已保存 · %s"%_clock(session.store.anchor)
	var m:String=session.message
	notice.text="" if m.begins_with("已保存") or m.begins_with("尚未保存") else zh_message(m)
	notice.tooltip_text=store_detail(m)
	save_label.tooltip_text="" if session.halted else "保存版本 %d"%session.store.revision
	if not session.halted:halt_msg=""
	elif m.begins_with("尚未保存：") or STORE_ZH.has(m):halt_msg=m
	if session.halted:
		var detail:=store_detail(halt_msg)
		var why:=zh_message(halt_msg).trim_prefix("尚未保存：") if halt_msg!="" else "存档未能写入"
		save_label.tooltip_text="原因：%s"%why+("\n"+detail if detail!="" else "")
	for b in footer.get_children():
		if b is Button and b!=save_btn and b!=theme_btn and b!=motion_btn:b.disabled=not session.settlement.is_empty()
	_sync_theme_btn()

# Compact column only: the top alert and the save status, pinned to the window bottom.
func _sync_strip()->void:
	if status_strip==null or not status_strip.visible:return
	var list:=current_alerts()
	if list.is_empty():
		strip_alert.theme_type_variation="MutedLabel";strip_alert.text="无告警";strip_alert.tooltip_text=""
	else:
		var a:Dictionary=list[0]
		strip_alert.theme_type_variation="DangerTitle" if a.tone=="danger" else "WarnTitle"
		var where:="" if a.field<0 or a.field==field else "另一场地 · "
		strip_alert.text="△ %s%s：%s"%[where,a.title,a.get("short",a.text)]+("（另有 %d 项）"%(list.size()-1) if list.size()>1 else "")
		var full:=[]
		for x in list:full.append("%s：%s"%[x.title,x.text])
		strip_alert.tooltip_text="\n".join(full)
	strip_save.theme_type_variation=save_label.theme_type_variation if session.halted else "MutedLabel"
	strip_save.text=save_label.text
	strip_save.tooltip_text=save_label.tooltip_text

func _clock(utc_ms:int)->String:
	var bias:=int(Time.get_time_zone_from_system().get("bias",0))*60
	var t:=Time.get_datetime_dict_from_unix_time(utc_ms/1000+bias)
	return "%02d:%02d:%02d"%[t.hour,t.minute,t.second]
