extends SceneTree
# E1-08 save failure / import / export driver (T2: package pck + editor engine 4.7.2,
# synthetic input via Viewport.push_input; failures via the existing store.failure_stage test seam).
const View=preload("res://src/p5_view.gd")
var ui
var steps:Array=[]
var fails:=0
var vdir:=""
var fixture:={}
func _init()->void:call_deferred("run")

func check(name:String,ok:bool,detail="")->void:
	print("E1CHK %s %s %s"%["PASS" if ok else "FAIL",name,str(detail)])
	if not ok:fails+=1
func freeze()->void:ui.session.last_mono=Time.get_ticks_msec()+100000000
func tick(n:int)->void:
	var s=ui.session;s.last_mono=0;s.advance(n*1000);freeze();ui.refresh()
func push(e:InputEvent)->void:freeze();root.push_input(e)
func click_at(p:Vector2,button:=MOUSE_BUTTON_LEFT)->void:
	var q:Vector2=root.get_final_transform()*p
	var mm:=InputEventMouseMotion.new();mm.position=q;mm.global_position=q;push(mm)
	var mb:=InputEventMouseButton.new();mb.button_index=button;mb.pressed=true;mb.position=q;mb.global_position=q;push(mb)
	var mr:InputEventMouseButton=mb.duplicate();mr.pressed=false;push(mr)
func pos_of(c:Control)->Vector2:
	var p:=c.get_global_rect().get_center()
	var w:=c.get_window()
	if w!=root:p+=Vector2(w.position)
	return p
func click(c:Control)->void:click_at(pos_of(c))
func move_to(c:Control)->void:
	var q:Vector2=root.get_final_transform()*pos_of(c)
	var mm:=InputEventMouseMotion.new();mm.position=q;mm.global_position=q;push(mm)
func key(code:int)->void:
	var k:=InputEventKey.new();k.keycode=code;k.physical_keycode=code;k.pressed=true;push(k)
	var kr:InputEventKey=k.duplicate();kr.pressed=false;push(kr)
func frames(n:int=2)->void:
	for i in range(n):await process_frame
	freeze()
func shot(name:String)->void:
	await RenderingServer.frame_post_draw
	var err:int=root.get_texture().get_image().save_png(vdir.path_join(name+".png"))
	print("E1SHOT ",name," err=",err)
func rects()->Array:
	var r:=[]
	for y in range(ui.map.rows()):
		for x in range(6):r.append(ui.map.cell(x,y).get_global_rect())
	return r
func bid(x:int,y:int)->int:
	var b=View.building_at(ui.game(),ui.field,x,y)
	return int(b.id) if not b.is_empty() else -1
func snap(label:String)->Dictionary:
	var s=ui.session;var f=root.gui_get_focus_owner()
	var g=ui.game()
	var d:={"step":label,"selected":ui.selected,"focus":str(f.name) if f!=null else "","hover":str(ui.map.hover_cell.name) if ui.map.hover_cell!=null else "",
		"event_id":int(s.state.event_id),"revision":int(s.store.revision),"ticks":int(g.core.ticks),"coins":int(g.core.coins),
		"field":ui.field,"page":ui.page_name,"halted":s.halted,"repairs":g.repairs.duplicate(true),
		"detail":ui.detail.name.text,"state":ui.detail.state.text if ui.detail.state.visible else "",
		"risk":ui.detail.risk.text if ui.detail.risk.visible else "","rep":ui.detail.rep_text.text if ui.detail.rep_text.visible else "",
		"alert_title":ui.alert_title.text if ui.alert_box.visible else "","alert_text":ui.alert_text.text if ui.alert_box.visible else "",
		"confirm_visible":ui.confirmation.visible,"confirm_title":ui.confirmation.title,"mode_label":ui.mode_label.text,
		"cells":[]}
	for b in g.core.fields[ui.field].buildings:
		var st=View.status(g,ui.field,b)
		d.cells.append({"id":int(b.id),"kind":b.kind,"x":int(b.x),"y":int(b.y),"heat":int(b.heat),"dur":int(b.durability),"damage":b.damage,"paused":b.paused,"label":st.label,"tl":st.tl})
	steps.append(d);print("E1STEP ",JSON.stringify(d))
	return d

func boot(w:int,h:int,theme:String="day")->void:
	root.size=Vector2i(w,h)
	ui=load("res://p5.tscn").instantiate();root.add_child(ui)
	await process_frame
	ui.set_process(false)
	vdir=ui.session.store.directory
	freeze()
	if theme!="":ui.set_theme_pref(theme)
	root.mouse_entered.connect(func():print("E1WM mouse_entered steps=",steps.size()," real=",root.get_mouse_position()))
	root.mouse_exited.connect(func():print("E1WM mouse_exited steps=",steps.size()," real=",root.get_mouse_position()))
	for i in range(30):await process_frame
	freeze()
	root.notification(Window.NOTIFICATION_WM_MOUSE_ENTER)
func inject(desc:Dictionary,fn:Callable)->void:
	# Documented fixture: direct in-memory edit of the independent save's state, then a real
	# checkpoint so the save on disk carries it. Recorded with the resulting save hash.
	fn.call(ui.game())
	var ok:bool=ui.session.checkpoint()
	var rec:={"desc":desc,"checkpoint":ok,"revision":int(ui.session.store.revision),"ticks":int(ui.game().core.ticks),
		"save_sha":FileAccess.get_sha256(vdir.path_join("save.json"))}
	fixture[str(fixture.size())]=rec
	print("E1FIXTURE ",JSON.stringify(rec))
	ui.sig="";ui.refresh()
func build_at(kind:String,cells:Array)->void:
	click(ui.build_btns[kind])
	for c in cells:click(ui.map.cell(c[0],c[1]))
	key(KEY_ESCAPE)
func finish(case_id:String,extra:Dictionary)->void:
	var out:={"case":case_id,"fixture":fixture,"steps":steps,"fails":fails,"window":[root.size.x,root.size.y],
		"content_scale":root.content_scale_factor,"theme":ui.th.mode,"theme_pref":ui.theme_pref}
	out.merge(extra)
	var f:=FileAccess.open(vdir.path_join(case_id.to_lower().replace("-","_")+"_result.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(out,"\t"));f.close()
	print("E1RESULT case=",case_id," fails=",fails)
	quit(0 if fails==0 else 1)
const Base=preload("res://src/p1_model.gd")
var files_dir:=""
var rec:={}

func sha(p:String)->String:return FileAccess.get_sha256(p) if FileAccess.file_exists(p) else ""
func disk()->Dictionary:
	return {"save":sha(vdir.path_join("save.json")),"backup":sha(vdir.path_join("backup.json")),
		"pending":sha(vdir.path_join("pending.json")),"revision":int(ui.session.store.revision),"event_id":int(ui.session.state.event_id),
		"ticks":int(ui.game().core.ticks),"halted":ui.session.halted}
func saved_state(name:String)->Dictionary:
	var d:Dictionary=ui.session.store.decode_file(vdir.path_join(name))
	return d.payload.state if d.status=="valid" else {}
func kinds_at(s:Dictionary)->Array:
	var out:=[]
	if s.is_empty():return out
	for b in s.game.core.fields[0].buildings:out.append("%s@%d,%d"%[b.kind,int(b.x),int(b.y)])
	out.sort();return out
func write_file(name:String,data)->String:
	var p:=files_dir.path_join(name);var f:=FileAccess.open(p,FileAccess.WRITE)
	if data is PackedByteArray:f.store_buffer(data)
	else:f.store_string(String(data))
	f.close();return p
func repack(src:PackedByteArray,edit:Callable)->String:
	var outer:Dictionary=JSON.parse_string(src.get_string_from_utf8())
	var payload:Dictionary=JSON.parse_string(String(outer.payload))
	edit.call(payload)
	var text:=JSON.stringify(payload,"",true)
	return JSON.stringify({"payload":text,"checksum":text.sha256_text()})
func pick(exporting:bool,path:String)->void:
	ui.choose(exporting);await frames()
	ui.picker.hide();ui.picker.file_selected.emit(path);await frames()
func ok_info()->void:
	if ui.info_dialog.visible:click(ui.info_dialog.get_ok_button());await frames()
func settle_all()->int:
	var n:=0
	while not ui.session.settlement.is_empty() and n<2000:ui.session.pump_settlement();n+=1
	freeze();ui.sig="";ui.refresh();await frames()
	return n
func barrier_probe(tag:String)->Dictionary:
	# Every interactive route a player has while the save barrier is up; none may issue a command.
	var before:=disk()
	var r:={"build_btns_disabled":true}
	for k in ui.build_btns:r.build_btns_disabled=r.build_btns_disabled and ui.build_btns[k].disabled
	click(ui.build_btns["g1"]);await frames()
	r.build_mode_after_click=ui.build_kind
	click(ui.map.cell(0,0));await frames()
	r.selected_after_click=ui.selected
	r.detail_disabled={}
	for k in ["pause","remove","upgrade","move"]:r.detail_disabled[k]=ui.detail[k].disabled
	click(ui.detail.remove);await frames()
	key(KEY_DELETE);await frames()
	ui.set_side_page("ops");await frames()
	r.ops_disabled={"sale":ui.ops.sale.disabled,"research":ui.ops.research.disabled,"auto":ui.ops.auto.disabled,"field_pause":ui.ops.field_pause.disabled,"expand":ui.ops.expand.disabled}
	click(ui.ops.research);await frames()
	await shot("e1_08_"+tag+"_ops_barrier")
	ui.set_side_page("device");await frames()
	tick(5);await frames()
	r.alert_title=ui.alert_title.text;r.alert_text=ui.alert_text.text;r.alert_first=ui.alert_title.text=="△ 尚未保存"
	r.save_label=ui.save_label.text;r.save_btn=ui.save_btn.text;r.mode_label=ui.mode_label.text
	var after:=disk()
	r.no_command=after.event_id==before.event_id and after.ticks==before.ticks and after.revision==before.revision and after.save==before.save and after.backup==before.backup
	r.before=before;r.after=after
	return r

func run()->void:
	await boot(1280,720)
	files_dir=vdir.get_base_dir().path_join("files");DirAccess.make_dir_recursive_absolute(files_dir)
	inject({"game.core.coins":1000000},func(g):g.core.coins=1000000)
	ui.enter_field(0);await frames()
	build_at("seller",[[0,0]]);build_at("g1",[[1,0]]);await frames()
	snap("A0_built")
	# ---------- export (old snapshot) ----------
	var d0:=disk()
	var e_old:=vdir.get_base_dir().path_join("files/e1_08_export_old.json")
	await pick(true,e_old)
	var d1:=disk()
	var e_old_bytes:=FileAccess.get_file_as_bytes(e_old)
	check("export_ok_dialog",ui.info_dialog.title=="已导出最后确认快照",ui.info_dialog.title)
	check("export_equals_last_confirmed_save",sha(e_old)==d1.save and d1.save!="",{"export":sha(e_old),"save":d1.save,"rev_before":d0.revision,"rev_after":d1.revision})
	await ok_info()
	rec.export_old={"path":e_old,"sha":sha(e_old),"bytes":e_old_bytes.size(),"buildings":kinds_at(saved_state("save.json"))}
	# Current state moves on: a cooler that the old export does not have.
	build_at("cooler",[[2,0]]);await frames()
	var cur_kinds:=kinds_at(ui.session.state)
	# ---------- invalid imports: reason, no confirmation, nothing replaced ----------
	var bad:={
		"checksum":write_file("bad_checksum.json",e_old_bytes.get_string_from_utf8().replace("\"checksum\":\"","\"checksum\":\"0")),
		"not_json":write_file("bad_not_json.json","这不是存档 {"),
		"too_big":write_file("bad_too_big.json"," ".repeat(70000)),
		"format":write_file("bad_format.json",repack(e_old_bytes,func(p):p.format="energy-factory-p3")),
		"state":write_file("bad_state.json",repack(e_old_bytes,func(p):p.state.game.core.coins=-5)),
		"schema":write_file("bad_schema.json",repack(e_old_bytes,func(p):p.schema=99)),
	}
	rec.invalid={}
	for k in bad:
		var pre:=disk()
		await pick(false,bad[k])
		var post:=disk()
		var row:={"file_sha":sha(bad[k]),"dialog_title":ui.info_dialog.title,"dialog_text":ui.info_dialog.dialog_text,"info_visible":ui.info_dialog.visible,
			"confirm_visible":ui.confirmation.visible,"unchanged":pre.save==post.save and pre.backup==post.backup and pre.event_id==post.event_id and pre.revision==post.revision}
		rec.invalid[k]=row
		check("import_invalid_"+k,row.info_visible and row.dialog_title=="导入失败" and not row.confirm_visible and row.unchanged and ui.import_data.is_empty(),row)
		if k=="checksum":await shot("e1_08_import_invalid_checksum")
		await ok_info()
	# ---------- valid import: cancel ----------
	var pre_c:=disk()
	await pick(false,e_old)
	check("import_valid_confirm_shown",ui.confirmation.visible and ui.confirmation.title=="确认替换当前存档" and ui.confirmation.get_ok_button().text=="确认替换",[ui.confirmation.title,ui.confirmation.dialog_text])
	await shot("e1_08_import_confirm")
	click(ui.confirmation.get_cancel_button());await frames()
	var post_c:=disk()
	check("import_cancel_no_effect",not ui.confirmation.visible and ui.pending.is_empty() and ui.import_data.is_empty() and post_c.save==pre_c.save and post_c.backup==pre_c.backup and post_c.event_id==pre_c.event_id and kinds_at(ui.session.state)==cur_kinds,{"pre":pre_c,"post":post_c})
	# ---------- valid import: confirm (backup = latest acknowledged current) ----------
	await pick(false,e_old)
	var pre_i:=disk();var pre_state_kinds:=kinds_at(ui.session.state)
	click(ui.confirmation.get_ok_button());await frames()
	var post_i:=disk()
	var bk:=kinds_at(saved_state("backup.json"));var sv:=kinds_at(saved_state("save.json"))
	rec.import_confirm={"pre":pre_i,"post":post_i,"backup_buildings":bk,"save_buildings":sv,"pre_buildings":pre_state_kinds,"import_buildings":rec.export_old.buildings,"report":ui.session.report}
	check("import_confirm_replaces",sv==rec.export_old.buildings and kinds_at(ui.session.state)==rec.export_old.buildings and not ui.session.halted,rec.import_confirm)
	check("import_confirm_backup_is_previous_current",bk==pre_state_kinds and bk!=sv,{"backup":bk,"pre":pre_state_kinds})
	check("import_confirm_revision_steps",post_i.revision-pre_i.revision<=2 and post_i.revision>pre_i.revision,[pre_i.revision,post_i.revision])
	snap("A1_after_import")
	await shot("e1_08_after_import")
	# ---------- save failure stages: barrier, alert priority, retry, old save kept ----------
	rec.failures={}
	var cells:={"write":[3,0],"verify":[0,1],"replace":[1,1]}
	for stage in ["write","verify","replace"]:
		var row:={}
		var pre:=disk();var pre_saved:=kinds_at(saved_state("save.json"))
		ui.session.configure_failure(stage)
		build_at("g1",[cells[stage]]);await frames()
		var f1:=disk()
		row.after_fail=f1;row.flash=ui.mode_label.text;row.message=ui.session.message
		row.old_save_kept=f1.save==pre.save and f1.backup==pre.backup and kinds_at(saved_state("save.json"))==pre_saved
		row.memory_has_pending_build=kinds_at(ui.session.state).has("g1@%d,%d"%cells[stage])
		check("fail_%s_halted_old_save_kept"%stage,f1.halted and row.old_save_kept and row.memory_has_pending_build,row)
		check("fail_%s_alert_first"%stage,ui.alert_box.visible and ui.alert_title.text=="△ 尚未保存" and ui.save_label.text=="尚未保存 · 经营已暂停" and ui.save_btn.text=="重试保存",[ui.alert_title.text,ui.save_label.text,ui.save_btn.text])
		await shot("e1_08_fail_%s"%stage)
		var bp:=await barrier_probe(stage)
		row.barrier=bp
		check("fail_%s_barrier_no_command"%stage,bp.build_btns_disabled and bp.build_mode_after_click=="" and bp.no_command and bp.alert_first and not bp.detail_disabled.values().has(false) and not bp.ops_disabled.values().has(false),bp)
		if stage=="write":
			# Ordinary notices while halted: export works (last confirmed snapshot) but must not mask the barrier.
			var e_h:=vdir.get_base_dir().path_join("files/e1_08_export_while_halted.json")
			await pick(true,e_h)
			row.export_while_halted={"title":ui.info_dialog.title,"sha":sha(e_h),"save":disk().save,"notice":ui.notice.text}
			check("halted_export_is_last_confirmed",ui.info_dialog.title=="已导出最后确认快照" and sha(e_h)==disk().save,row.export_while_halted)
			await shot("e1_08_halted_export_notice")
			await ok_info()
			check("halted_notice_does_not_mask",ui.alert_title.text=="△ 尚未保存" and ui.save_label.text=="尚未保存 · 经营已暂停",{"alert":ui.alert_title.text,"save_label":ui.save_label.text,"notice":ui.notice.text})
			# Import / restart / quit while halted.
			var pre_x:=disk()
			await pick(false,e_old)
			row.import_while_halted={"confirm_visible":ui.confirmation.visible,"title":ui.confirmation.title}
			if ui.confirmation.visible:click(ui.confirmation.get_ok_button());await frames()
			var post_x:=disk()
			row.import_while_halted.result={"unchanged":post_x.save==pre_x.save and post_x.event_id==pre_x.event_id,"halted":ui.session.halted,"message":ui.session.message,"notice":ui.notice.text,"flash":ui.mode_label.text,"info_visible":ui.info_dialog.visible}
			check("halted_import_no_effect",post_x.save==pre_x.save and post_x.backup==pre_x.backup and post_x.event_id==pre_x.event_id,row.import_while_halted)
			await shot("e1_08_halted_import_confirmed")
			click(ui.footer.get_child(7));await frames()
			row.restart_while_halted={"confirm_visible":ui.confirmation.visible,"title":ui.confirmation.title}
			if ui.confirmation.visible:click(ui.confirmation.get_ok_button());await frames()
			var post_r:=disk()
			check("halted_restart_blocked",post_r.event_id==pre_x.event_id and post_r.save==pre_x.save and int(ui.game().round)==1,{"flash":ui.mode_label.text,"round":int(ui.game().round)})
			row.restart_while_halted.flash=ui.mode_label.text
			# Save-and-quit while the store still fails must not quit (unsaved progress).
			click(ui.footer.get_child(8));await frames(4)
			check("halted_quit_refused_still_running",ui.session.halted and disk().save==pre_x.save,{"halted":ui.session.halted})
		# Retry while still failing: one click, nothing written.
		var pr:=disk()
		click(ui.save_btn);await frames()
		var pr2:=disk()
		row.retry_still_failing=pr2
		check("fail_%s_retry_still_failing_kept"%stage,pr2.halted and pr2.save==pr.save and pr2.backup==pr.backup and pr2.revision==pr.revision,pr2)
		# Restore writes, retry exactly once.
		ui.session.configure_failure("")
		var r0:=disk()
		click(ui.save_btn);await frames()
		var r1:=disk();var busy:bool=ui.busy.visible
		row.retry_click={"before":r0,"after_click":r1,"settlement_started":not ui.session.settlement.is_empty(),"busy_visible":busy,"busy_text":ui.busy_text.text}
		if busy:await shot("e1_08_retry_settlement_%s"%stage)
		# A second click during the settlement barrier must not save again.
		click(ui.save_btn);await frames()
		var r2:=disk()
		row.second_click_during_settlement=r2
		var pumps:=await settle_all()
		var r3:=disk()
		row.after_settlement=r3;row.pumps=pumps
		var saved:=kinds_at(saved_state("save.json"));var bkk:=kinds_at(saved_state("backup.json"))
		row.saved_buildings=saved;row.backup_buildings=bkk
		check("fail_%s_retry_recovers_once"%stage,not r3.halted and r1.revision==r0.revision+1 and r2.revision==r1.revision and r3.revision==r1.revision+1 and saved.has("g1@%d,%d"%cells[stage]) and r3.save!=r0.save,row.retry_click)
		check("fail_%s_alert_cleared"%stage,not ui.alert_box.visible or ui.alert_title.text!="△ 尚未保存",[ui.alert_title.text,ui.save_label.text])
		rec.failures[stage]=row
		print("E1FAIL ",stage," ",JSON.stringify(row))
	await shot("e1_08_after_recovery")
	snap("A2_after_failures")
	# ---------- final export for the reopen run ----------
	var e_final:=vdir.get_base_dir().path_join("files/e1_08_export_final.json")
	await pick(true,e_final)
	var fin:=disk()
	check("final_export_equals_save",sha(e_final)==fin.save,{"export":sha(e_final),"save":fin.save})
	await ok_info()
	rec.final={"export":e_final,"export_sha":sha(e_final),"disk":fin,"buildings":kinds_at(saved_state("save.json")),"ticks":int(ui.game().core.ticks),"revision":int(ui.session.store.revision)}
	finish("E1-08",{"record":rec})
