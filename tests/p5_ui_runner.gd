extends SceneTree
# P5 UI checks, run headless against a fresh --verification-dir. Drives the real p5.tscn;
# every "built / not built" result is read back from the real session state. Synthetic
# fixtures (rich wallet, eligible_b, broken machines) are marked where they are applied.
const View=preload("res://src/p5_view.gd")
const Base=preload("res://src/p1_model.gd")
const Recovery=preload("res://src/p2_model.gd")
var failures:=0
var ui
var report:={}

func check(ok:bool,label:String)->void:
	print("PASS " if ok else "FAIL ",label)
	report[label]=ok
	if not ok:failures+=1

func _init()->void:call_deferred("run")
func g()->Dictionary:return ui.session.state.game
func count(fi:int)->int:return g().core.fields[fi].buildings.size()

func click(target:Control,p:Vector2)->void:
	var ev:=InputEventMouseButton.new();ev.button_index=MOUSE_BUTTON_LEFT;ev.pressed=true;ev.position=p
	target._gui_input(ev)

func action(target,name:String)->void:
	var ev:=InputEventAction.new();ev.action=name;ev.pressed=true
	if target is Control and target!=ui:target._gui_input(ev)
	else:ui._unhandled_input(ev)

# Sweep every visible cell in build mode: the hint must equal the real outcome of the click,
# and a successful click must add exactly one model event.
func sweep(kind:String)->Dictionary:
	var fi:int=ui.field;var out:={"hint_ok":0,"built":0,"mismatch":[],"open":0,"cells":0,"events_extra":0}
	ui.choose_build(kind)
	for y in range(View.rows(fi)):
		for x in range(6):
			var h:Dictionary=ui.cell_hint(x,y);var before:=count(fi);var ev:int=ui.session.state.event_id
			var open:bool=View.mask(g(),fi,x,y)=="open" and View.building_at(g(),fi,x,y).is_empty()
			ui.activate_cell(x,y)
			var built:=count(fi)==before+1
			out.cells+=1;out.hint_ok+=int(h.get("ok",false));out.built+=int(built);out.open+=int(open)
			if bool(h.get("ok",false))!=built:out.mismatch.append(View.coord(x,y))
			if int(ui.session.state.event_id)-ev!=int(built):out.events_extra+=1
	ui.cancel_mode()
	return out

func clear_field(fi:int)->void:
	# Synthetic fixture: empty the field so each phase sweeps the whole mask.
	g().core.fields[fi].buildings=[];ui.session.checkpoint();ui.sig="";ui.refresh()

func run()->void:
	# A -s run has no main-scene window sizing; use the A spec baseline window.
	root.size=Vector2i(1280,720)
	ui=load("res://p5.tscn").instantiate();root.add_child(ui)
	await process_frame
	ui.set_process(false)
	check(not ui.session.halted and int(g().core.ticks)==0 and int(g().core.coins)==500000,"fresh_verification_dir")
	check(ui.page_name=="region" and ui.title_label.text=="区域选择" and not ui.back_btn.visible,"starts_on_region_view")
	# Display constant vs. real overheat rule (paused g1, no coolers: heat is unchanged by step).
	var core:=Base.initial();core.fields[0].paused=true
	core.fields[0].buildings.append({"id":1,"kind":"g1","x":0,"y":0,"heat":View.OVERHEAT,"durability":300,"paused":true,"damage":"none"})
	var at:=Base.step(core)
	core.fields[0].buildings[0].heat=View.OVERHEAT+1
	var over:=Base.step(core)
	check(int(at.fields[0].buildings[0].durability)==300 and int(over.fields[0].buildings[0].durability)==290,"overheat_constant_matches_model")
	# Region view: B is locked, clicking its footprint pays nothing and changes nothing.
	ui.region.sync()
	var snap:=JSON.stringify(ui.session.state);var rev:int=ui.session.store.revision
	check(ui.region.site_at(ui.region.site_center(0))==0 and ui.region.site_at(ui.region.site_center(1))==1,"region_footprints_hit")
	check(not ui.site_open(1) and ui.region.card_btn[1].disabled and ui.region.card_btn[1].text=="启用场地 B","region_b_locked_card")
	click(ui.region,ui.region.site_center(1))
	check(ui.page_name=="region" and JSON.stringify(ui.session.state)==snap and ui.session.store.revision==rev,"region_locked_site_click_no_effect")
	click(ui.region,ui.region.site_center(0))
	check(ui.page_name=="field" and ui.field==0 and ui.back_btn.visible and ui.title_label.text=="/ 场地 A","region_click_enters_field_a")
	check(JSON.stringify(ui.session.state)==snap,"entering_site_pays_nothing")
	await process_frame
	# Fixed logical cells.
	var sizes_ok:=true;var visible:=0;var free_ok:=true
	for c in ui.map.cells:
		if c.visible:visible+=1;sizes_ok=sizes_ok and c.size==View.CELL
	for n in ui.map.get_children():
		if not n in ui.map.cells and n is Control:free_ok=free_ok and n.mouse_filter==Control.MOUSE_FILTER_IGNORE
	var o:Vector2=ui.map.cell(0,0).position
	check(sizes_ok and visible==24 and ui.map.cell(1,0).position-o==Vector2(96,0) and ui.map.cell(0,1).position-o==Vector2(0,72),"field_a_cells_fixed_96x72")
	check(free_ok,"terrain_decor_ignores_mouse")
	# Synthetic fixture: rich wallet, so coins never mask the cell rule.
	g().core.coins=Base.LIMIT/2;ui.session.checkpoint();ui.sig="";ui.refresh()
	var r:=sweep("lab")
	check(r.hint_ok==0 and r.built==0 and ui.flash_text.contains("先扩建场地A"),"a_lab_needs_expand_hint_and_model")
	r=sweep("g2")
	check(r.hint_ok==0 and r.built==0 and r.mismatch.is_empty(),"a_g2_needs_tech_hint_and_model")
	ui.choose_build("g1")
	check(String(ui.cell_hint(4,0).get("text","")).contains("需先扩建场地A") and not ui.cell_hint(4,0).ok,"a_locked_column_hint_text")
	ui.cancel_mode()
	r=sweep("g1");report["sweep_a_unexpanded"]=r
	check(r.cells==24 and r.hint_ok==16 and r.built==16 and r.open==16 and r.mismatch.is_empty() and r.events_extra==0,"a_unexpanded_16_hint_equals_model")
	ui.send({"action":"expand"})
	check(bool(g().expanded),"expand_command")
	clear_field(0)
	r=sweep("g1");report["sweep_a_expanded"]=r
	check(r.cells==24 and r.hint_ok==24 and r.built==24 and r.mismatch.is_empty() and r.events_extra==0,"a_expanded_24_hint_equals_model")
	r=sweep("seller")
	check(r.hint_ok==0 and r.built==0 and r.mismatch.is_empty(),"a_full_occupied_hint_equals_model")
	# Field B. Synthetic fixture: eligibility granted directly; activation is the real command.
	g().eligible_b=true;ui.session.checkpoint();ui.go_region();ui.region.sync()
	check(ui.page_name=="region" and not ui.region.card_btn[1].disabled,"region_b_activatable")
	var coins_before:int=g().core.coins
	ui.site_action(1)
	check(bool(g().active_b) and ui.page_name=="region" and coins_before-int(g().core.coins)==600000,"activate_b_explicit_button_only")
	ui.enter_field(1);await process_frame
	visible=0
	for c in ui.map.cells:visible+=int(c.visible)
	check(ui.field==1 and visible==36 and ui.title_label.text=="/ 场地 B","field_b_cells_visible")
	ui.choose_build("g1")
	check(String(ui.cell_hint(2,2).get("text","")).contains("禁建格") and not ui.cell_hint(3,3).ok,"b_centre_blocked_hint")
	var ev:int=ui.session.state.event_id
	ui.activate_cell(2,2)
	check(ui.flash_text.contains("禁建格") and int(ui.session.state.event_id)==ev and count(1)==0,"b_blocked_click_feedback_no_command")
	ui.cancel_mode()
	r=sweep("g1");report["sweep_b"]=r
	check(r.cells==36 and r.hint_ok==32 and r.built==32 and r.open==32 and r.mismatch.is_empty() and r.events_extra==0,"b_32_hint_equals_model")
	# Focus vs. selection: focus alone never selects; Enter (ui_accept) does.
	ui.selected=-1;ui.sig="";ui.refresh()
	var target=ui.map.cell(0,0);target.grab_focus();await process_frame
	check(ui.selected==-1 and ui.map.target()==target,"focus_does_not_select")
	action(target,"ui_accept")
	var picked:int=int(View.building_at(g(),1,0,0).id)
	check(ui.selected==picked,"enter_on_focused_cell_selects")
	ui.session.advance(ui.session.last_mono+3000);ui.refresh()
	check(ui.selected==picked and int(g().core.ticks)>=3,"selection_survives_ticks")
	# Move: same cell cancels; empty valid cell moves the same id; selection follows the id.
	clear_field(1);ui.send({"action":"build","kind":"g1","x":0,"y":0})
	picked=int(View.building_at(g(),1,0,0).id);ui.selected=picked
	ui.start_move();ev=ui.session.state.event_id
	ui.activate_cell(0,0)
	check(ui.move_id<0 and int(ui.session.state.event_id)==ev,"move_same_cell_cancels")
	ui.start_move();ui.activate_cell(1,0)
	var moved:=View.find(g(),1,picked)
	check(int(moved.x)==1 and int(moved.y)==0 and ui.selected==picked and ui.move_id<0,"move_keeps_id_and_selection")
	# Cancelling any mode, or switching layer, leaves no trace in the model or save.
	snap=JSON.stringify(ui.session.state);rev=ui.session.store.revision
	ui.choose_build("cooler");ui.cancel_mode()
	ui.choose_build("cooler");action(ui,"ui_cancel")
	ui.start_move();action(ui,"ui_cancel")
	ui.start_move();var rc:=InputEventMouseButton.new();rc.button_index=MOUSE_BUTTON_RIGHT;rc.pressed=true;ui.map.cell(3,0)._gui_input(rc)
	ui.choose_build("g1");ui.go_region()
	check(ui.build_kind=="" and ui.move_id<0 and JSON.stringify(ui.session.state)==snap and ui.session.store.revision==rev,"cancel_and_layer_switch_no_side_effect")
	ui.enter_field(1)
	# Repair confirmation (synthetic damage fixture): cancel is free, confirm pays once.
	var m:Dictionary=View.find(g(),1,picked);m.durability=0;m.damage="normal_expired";ui.session.checkpoint();ui.sig="";ui.refresh()
	ui.selected=picked;ui.ask_repair()
	var price:int=Recovery.repair_cost(m)
	check(ui.confirmation.title=="确认付费维修" and ui.confirmation.get_ok_button().text=="确认维修" and ui.confirmation.dialog_text.contains(View.money(price)),"repair_confirm_copy")
	var c0:int=g().core.coins
	ui.confirmation.canceled.emit()
	check(g().repairs.is_empty() and int(g().core.coins)==c0,"repair_cancel_no_effect")
	ui.ask_repair();ui.confirmation.confirmed.emit()
	check(g().repairs.has(str(picked)) and c0-int(g().core.coins)==price,"repair_confirm_paid_once")
	ui.send({"action":"build","kind":"g1","x":4,"y":0})
	var hot:=View.building_at(g(),1,4,0);hot.durability=0;hot.damage="heat_broken";ui.session.checkpoint()
	ui.selected=int(hot.id);ui.sig="";ui.refresh();ui.ask_repair()
	check(ui.confirmation.title=="确认热损坏维修" and ui.confirmation.dialog_text.contains("完成后保持暂停"),"heat_repair_confirm_copy")
	ui.confirmation.canceled.emit()
	check(not g().repairs.has(str(int(hot.id))),"heat_repair_cancel_no_effect")
	check(ui.picker.filters[0].contains("能源工厂存档"),"picker_chinese_filter")
	# Responsive layout: compact below 1240x700 (incl. 125%/150% scale), 1440 cap at 1920.
	var shapes:={}
	for spec in [[Vector2i(1280,720),1.0],[Vector2i(1280,720),1.25],[Vector2i(1280,720),1.5],[Vector2i(1920,1080),1.0]]:
		root.size=spec[0];root.content_scale_factor=spec[1];await process_frame;await process_frame
		var cells_ok:=true
		for c in ui.map.cells:cells_ok=cells_ok and c.size==View.CELL
		shapes["%dx%d@%s"%[spec[0].x,spec[0].y,spec[1]]]={"logical":ui.size,"compact":ui.compact,"header_w":ui.header.size.x,"page":ui.page.custom_minimum_size,"cells_ok":cells_ok}
	report["layouts"]=shapes
	var s:Dictionary=shapes
	check(not s["1280x720@1.0"].compact and s["1280x720@1.25"].compact and s["1280x720@1.5"].compact and not s["1920x1080@1.0"].compact,"compact_threshold")
	check(absf(s["1920x1080@1.0"].header_w-1440.0)<0.5,"content_capped_1440")
	var all_cells:=true
	for k in s:all_cells=all_cells and s[k].cells_ok
	check(all_cells,"cells_fixed_at_all_scales")
	root.size=Vector2i(1280,720);root.content_scale_factor=1.0
	var out:=FileAccess.open(ui.session.store.path_for("p5-ui-report.json"),FileAccess.WRITE)
	if out:out.store_string(JSON.stringify(report,"  ",false));out.close()
	ui.queue_free();await process_frame
	print("P5_UI_RESULT failures=",failures);quit(1 if failures else 0)
