extends SceneTree
# P5 C2 checks (headless): day/night rule with an injected clock (the system clock is never
# changed), session-only override, theme switch leaves game/save/UI state alone, Chinese
# file pickers and import/export copy, fixed resource slots. Writes p5-theme-report.json
# into --verification-dir. Never touches any other save.
const View=preload("res://src/p5_view.gd")
const Base=preload("res://src/p1_model.gd")
var ui
var failures:=0
var report:={}

func check(ok:bool,label:String,extra=null)->void:
	print("PASS " if ok else "FAIL ",label,"" if extra==null else " "+str(extra))
	report[label]=ok if extra==null else {"ok":ok,"detail":extra}
	if not ok:failures+=1

func clock(h:int,m:int=0)->Callable:return func()->Dictionary:return {"year":2026,"month":10,"day":12,"hour":h,"minute":m,"second":0}
func broken()->Callable:return func()->Dictionary:return {}
func g()->Dictionary:return ui.session.state.game
# Displayed (translated) text of visible labels/buttons/tooltips that still contains English words.
# The filter dropdown is skipped: its "(*.json)" pattern suffix is engine-formatted.
func english_in(w:Window)->Array:
	var re:=RegEx.create_from_string("[A-Za-z]{2,}")
	var found:=[]
	for n in w.find_children("*","Control",true,false):
		if not n.is_visible_in_tree() or n is OptionButton or n is LineEdit:continue
		var texts:=[String(n.tooltip_text)]
		if n is Label or n is Button:texts.append(String(n.text))
		for t in texts:
			if t!="" and re.search(n.atr(t))!=null:found.append(n.atr(t))
	return found

func snapshot()->String:
	var f:=FileAccess.open(ui.session.store.path_for("save.json"),FileAccess.READ)
	var bytes:=f.get_buffer(f.get_length()) if f else PackedByteArray()
	return "%s|%d|%d|%s|%d|%s|%d|%d"%[JSON.stringify(ui.session.state),ui.session.store.revision,ui.session.store.anchor,
		bytes.hex_encode().sha256_text(),ui.selected,ui.build_kind,ui.move_id,ui.field]

func _init()->void:call_deferred("run")

func run()->void:
	root.size=Vector2i(1280,720)
	ui=load("res://p5.tscn").instantiate()
	ui.clock_source=broken()          # injected before _ready: first read fails
	root.add_child(ui)
	await process_frame
	ui.set_process(false)
	check(int(g().core.ticks)==0,"fresh_verification_dir")
	check(ui.th.mode=="day","first_read_failure_falls_back_to_day")
	# Boundaries (local time, 06:00 inclusive .. 18:00 exclusive).
	var cases:=[[5,59,"night"],[6,0,"day"],[17,59,"day"],[18,0,"night"],[23,59,"night"],[0,0,"night"],[12,0,"day"]]
	var bad:=[]
	for c in cases:
		ui.clock_source=clock(c[0],c[1]);ui.check_theme()
		if ui.th.mode!=c[2]:bad.append(c)
	check(bad.is_empty(),"boundaries_0559_0600_1759_1800_midnight",bad)
	# Read failure keeps the current theme in both directions.
	ui.clock_source=clock(20);ui.check_theme();ui.clock_source=broken();ui.check_theme()
	var keep_night:bool=ui.th.mode=="night"
	ui.clock_source=clock(9);ui.check_theme();ui.clock_source=broken();ui.check_theme()
	check(keep_night and ui.th.mode=="day","read_failure_keeps_current")
	# 60 s foreground cadence: a boundary crossing waits for the next check.
	ui.clock_source=clock(17,59);ui.check_theme()
	ui.clock_source=clock(18,0);ui._process(0.016)
	var waited:bool=ui.th.mode=="day"
	check(ui.next_theme_check-Time.get_ticks_msec()<=ui.THEME_CHECK_MS and ui.next_theme_check>Time.get_ticks_msec(),"next_check_within_60s")
	ui.next_theme_check=Time.get_ticks_msec()-1;ui._process(0.016)
	check(waited and ui.th.mode=="night","boundary_applies_at_next_60s_check")
	# Background: no polling; focus-in / resume re-checks immediately.
	ui.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	ui.clock_source=clock(7);ui.next_theme_check=Time.get_ticks_msec()-1;ui._process(0.016)
	var idle:bool=ui.th.mode=="night" and not ui.foreground
	ui.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	check(idle and ui.th.mode=="day" and ui.foreground,"background_no_poll_focus_in_rechecks")
	ui.notification(Node.NOTIFICATION_APPLICATION_PAUSED);ui.clock_source=clock(22)
	ui.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check(ui.th.mode=="night","resume_rechecks")
	# Session-only override: auto -> day -> night -> auto.
	ui.clock_source=clock(10);ui.check_theme()
	var seq:=[]
	for i in range(3):ui.cycle_theme();seq.append([ui.theme_pref,ui.th.mode,ui.theme_btn.text])
	check(seq==[["day","day","主题：白天"],["night","night","主题：夜晚"],["auto","day","主题：自动（白天）"]],"override_cycle",seq)
	ui.set_theme_pref("night");ui.clock_source=clock(11);ui.check_theme()
	var held:bool=ui.th.mode=="night"
	ui.set_theme_pref("auto")
	check(held and ui.th.mode=="day","override_holds_until_auto_then_follows_clock")
	var src:=FileAccess.get_file_as_string("res://src/p5_main.gd")
	check(src.find("theme_pref")>=0 and src.find("store_string(theme")<0 and JSON.stringify(ui.session.state).find("theme")<0,"override_not_persisted")
	# Theme switch keeps game, save and UI state (selection, build mode, open dialog).
	g().core.coins=Base.LIMIT/2;g().core.research=2000000;ui.session.checkpoint()
	ui.enter_field(0)
	ui.send({"action":"build","kind":"g1","x":0,"y":0});ui.send({"action":"build","kind":"g1","x":1,"y":0})
	var b:Dictionary=View.building_at(g(),0,0,0);b.durability=0;b.damage="normal_expired";ui.session.checkpoint()
	ui.selected=int(b.id);ui.choose_build("cooler");ui.map.set_hover(ui.map.cell(2,1),true)
	ui.ask_repair()
	var before:=snapshot();var pend:=JSON.stringify(ui.pending);var dlg:bool=ui.confirmation.visible
	var events:=int(ui.session.state.event_id)
	for m in ["night","day","night"]:ui.set_theme_pref(m)
	ui.clock_source=clock(3);ui.set_theme_pref("auto")
	check(dlg and ui.confirmation.visible and JSON.stringify(ui.pending)==pend,"open_dialog_and_pending_kept")
	check(snapshot()==before and int(ui.session.state.event_id)==events,"state_save_selection_mode_unchanged")
	check(ui.map.hover_cell==ui.map.cell(2,1),"hover_kept")
	var night_panel:Color=Color(ui.th.UI.night.panel)
	check(ui.theme.get_stylebox("panel","PanelContainer").bg_color==night_panel and ui.build_btns.g1.icon==ui.th.textures.night.buildings.g1,"night_tokens_and_textures_applied")
	check(ui.confirmation.get_theme_stylebox("panel").bg_color==night_panel,"dialog_inherits_theme")
	ui.confirmation.canceled.emit();ui.confirmation.hide();ui.cancel_mode()
	check(ui.pending.is_empty() and snapshot().begins_with(before.get_slice("|",0)),"cancel_after_switch_no_effect")
	# Chinese file pickers (A spec §5.2), sized within 900x600 and the window minus 32.
	ui.choose(false);await process_frame
	var imp:=[ui.picker.title,ui.picker.ok_button_text,ui.picker.get_cancel_button().text,ui.picker.filters,english_in(ui.picker)]
	ui.picker.hide()
	ui.choose(true);await process_frame
	var exp:=[ui.picker.title,ui.picker.ok_button_text,ui.picker.get_cancel_button().text,english_in(ui.picker)]
	ui.picker.hide()
	check(imp[0]=="导入经营存档" and imp[1]=="选择文件" and imp[2]=="取消" and imp[3]==PackedStringArray(["*.json ; 能源工厂存档"]) and imp[4].is_empty(),"import_picker_chinese",imp)
	check(exp[0]=="导出经营存档" and exp[1]=="保存文件" and exp[2]=="取消" and exp[3].is_empty(),"export_picker_chinese",exp)
	var home:=OS.get_environment("HOME")
	check(not ui.picker.is_customization_flag_enabled(FileDialog.CUSTOMIZATION_DELETE) and (home=="" or ui.picker.current_dir==home),"picker_no_delete_starts_home",ui.picker.current_dir)
	# Headless window sizes are not meaningful; real sizes are measured by p5_layout_runner.
	check(ui.dialog_size(Vector2(900,600))==Vector2i(900,600),"picker_request_900x600_at_1280")
	root.content_scale_factor=1.5
	for i in range(3):await process_frame
	var small:Vector2i=ui.dialog_size(Vector2(900,600))
	check(small.x<=int(ui.get_viewport_rect().size.x)-32 and small.y<=int(ui.get_viewport_rect().size.y)-32,"picker_fits_small_window",small)
	root.content_scale_factor=1.0
	for i in range(3):await process_frame
	# Export: success / unwritable / inside the save directory.
	var out:String=ui.session.store.path_for("exports").path_join("p5-export.json")
	DirAccess.make_dir_recursive_absolute(out.get_base_dir())
	ui.picker.file_mode=FileDialog.FILE_MODE_SAVE_FILE;ui.file_selected(out)
	var exported:=FileAccess.get_file_as_bytes(out)
	check(ui.info_dialog.title=="已导出最后确认快照" and ui.info_dialog.dialog_text.begins_with("此文件不包含尚未保存的内存进度。") and exported==ui.session.store.export_bytes(),"export_success_copy")
	ui.info_dialog.hide()
	ui.picker.file_mode=FileDialog.FILE_MODE_SAVE_FILE;ui.file_selected("/nonexistent-p5-dir/x.json")
	check(ui.info_dialog.title=="导出失败" and ui.info_dialog.dialog_text.begins_with("无法写入所选位置。请选择可写位置。"),"export_failure_copy",ui.info_dialog.dialog_text)
	ui.info_dialog.hide()
	ui.picker.file_mode=FileDialog.FILE_MODE_SAVE_FILE;ui.file_selected(ui.session.store.path_for("inside.json"))
	check(ui.info_dialog.title=="导出失败" and not FileAccess.file_exists(ui.session.store.path_for("inside.json")),"export_into_save_dir_refused")
	ui.info_dialog.hide()
	# Import: invalid file -> reason, no confirm; valid -> §5.2 confirm; cancel = no effect.
	var junk:String=out.get_base_dir().path_join("junk.json")
	var jf:=FileAccess.open(junk,FileAccess.WRITE);jf.store_string("{}");jf.close()
	var pre:=snapshot()
	ui.picker.file_mode=FileDialog.FILE_MODE_OPEN_FILE;ui.file_selected(junk)
	check(ui.info_dialog.title=="导入失败" and not ui.confirmation.visible and ui.import_data.is_empty(),"import_invalid_reason",ui.info_dialog.dialog_text)
	ui.info_dialog.hide()
	ui.picker.file_mode=FileDialog.FILE_MODE_OPEN_FILE;ui.file_selected(out)
	check(ui.confirmation.visible and ui.confirmation.title=="确认替换当前存档" and ui.confirmation.dialog_text=="将替换当前经营档并备份旧档。导入不会按文件年代追加离线进度。" and ui.confirmation.get_ok_button().text=="确认替换" and ui.confirmation.get_cancel_button().text=="取消","import_confirm_copy")
	ui.confirmation.canceled.emit();ui.confirmation.hide()
	check(snapshot()==pre and ui.pending.is_empty() and ui.import_data.is_empty(),"import_cancel_no_effect")
	ui.picker.file_mode=FileDialog.FILE_MODE_OPEN_FILE;ui.file_selected(out)
	var rev:int=ui.session.store.revision
	ui.confirmation.confirmed.emit();ui.confirmation.hide()
	check(ui.session.store.revision>rev and not ui.session.halted and int(g().core.coins)==Base.LIMIT/2-2*int(Base.COST.g1),"import_confirm_applies_once")
	# Fixed resource slots: max values fit the header at 1280 and at 150 %; the map does not move.
	ui.go_region();ui.enter_field(1)
	await process_frame
	var cell_before:Rect2=ui.map.cell(0,0).get_global_rect()
	var keep_coins:int=g().core.coins;var keep_rp:int=g().core.research
	var fits:={}
	for s in [1.0,1.5]:
		root.content_scale_factor=s
		for i in range(3):await process_frame
		for v in [0,Base.LIMIT]:
			g().core.coins=v;g().core.research=v;ui.sig="";ui.refresh()
			await process_frame
			fits["%s@%d"%[s,v]]=[ui.header.get_combined_minimum_size().x,ui.header.size.x,ui.coins_label.size.x]
	root.content_scale_factor=1.0
	for i in range(3):await process_frame
	g().core.coins=Base.LIMIT;ui.sig="";ui.refresh();await process_frame
	var cell_after:Rect2=ui.map.cell(0,0).get_global_rect()
	g().core.coins=keep_coins;g().core.research=keep_rp;ui.sig="";ui.refresh()
	var fit_ok:=true;var slot_ok:=true
	for k in fits:
		fit_ok=fit_ok and fits[k][0]<=fits[k][1]+0.5
	slot_ok=fits["1.0@0"][2]==fits["1.0@%d"%Base.LIMIT][2]
	check(fit_ok,"header_fits_max_values_1280_and_150pct",fits)
	check(slot_ok and cell_before==cell_after,"value_slot_fixed_map_unmoved")
	report.time_source="Time.get_datetime_dict_from_system() (OS local time / time zone); tests inject clock_source, the system clock is not changed"
	var f:=FileAccess.open(ui.session.store.path_for("p5-theme-report.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(report,"  ",false));f.close()
	print("P5_THEME_RESULT failures=",failures)
	ui.queue_free();await process_frame
	quit(1 if failures>0 else 0)
