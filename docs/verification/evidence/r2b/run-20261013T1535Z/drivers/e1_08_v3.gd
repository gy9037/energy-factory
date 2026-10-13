extends SceneTree
# E1-08 v3 (round 2 batch 2, A7). Copy of e1/run-20261012T1543Z/drivers/e1_08_v2.gd (sha256 153fb57dd8663030cf0b42e6f579bfcbd28a805524e7b9ea77d66c22a719365a);
# v2 and its evidence are kept unchanged. Lines 6-104 are v2's lines 5-103 (shared helper block), copied unchanged;
# failures via the existing store.failure_stage test seam. T2 (synthetic input via Viewport.push_input), not a human.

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

# ==== E1-08 v2: same flow as e1_08_v1.gd, re-checked for the fix ====
# Changed vs v1 (only these):
# - F3: every player-facing failure text (import-failed dialog, 尚未保存 flash, footer notice,
#   retry tooltip) is Chinese; English store text may only appear after "技术详情：" in a tooltip.
#   Three more invalid imports reach the remaining validator messages (structure, payload, numbers).
# - F10: per stage, failure -> retry success (settlement running) -> settlement done, with the
#   flash / footer / alert checked at each step; each later stage is a new failure after a recovery
#   and must show 尚未保存 again. A real alert that is still true may not be hidden.
# - After each 重试保存 click the driver calls ui.refresh() once: T2 drivers run with _process off
#   (business time frozen), and the game's _process refreshes every frame, so this is that frame.
# ==== v3 changes vs v2 (A7 only; everything else is v2) ====
# - The footer now reads "已保存 · HH:MM:SS" (local time of the last confirmed save's anchor) and the
#   revision moved to its tooltip "保存版本 N". F10_<stage>_settled_* now expects that text instead of
#   "已保存 · 第 N 版" and, independently of the UI, reads utc_anchor and revision back from save.json.
# - New A7 checks: a7_text_and_tooltip_follow_commits (two real builds, each one revision; the tooltip
#   follows the store and the file), a7_<stage>_failed_keeps_reason (no time / version on failure,
#   reason + technical detail kept), a7_<stage>_retry_moves_revision (the retry's commits move the
#   tooltip to the file's revision). save_ui() also records the tooltip, anchor and file values.
var files_dir:=""
# Independent of p5_main: utc_anchor and revision as written in save.json, and the local clock of
# that anchor (system time-zone bias, as the A spec asks for local time).
func file_rev_anchor()->Array:
	var d:Dictionary=ui.session.store.decode_file(vdir.path_join("save.json"))
	if d.status!="valid":return [-1,-1]
	return [int(d.payload.revision),int(d.payload.utc_anchor)]
func local_hms(utc_ms:int)->String:
	var bias:=int(Time.get_time_zone_from_system().get("bias",0))*60
	return Time.get_time_string_from_unix_time(utc_ms/1000+bias)
func a7_saved_ok(d:Dictionary)->bool:
	return String(d.save_label)=="已保存 · "+local_hms(int(d.file_anchor)) and String(d.save_tooltip)=="保存版本 %d"%int(d.file_revision) and int(d.file_revision)==int(d.revision)
var rec:={}
var f3:={}
var f10:={}
# Latin words a Chinese player may see in this UI: file-format / unit tokens only.
const ALLOWED_LATIN:=["JSON","KB","Esc"]
func latin_words(s:String)->Array:
	var re:=RegEx.create_from_string("[A-Za-z][A-Za-z]+")
	var out:=[]
	for m in re.search_all(s):
		if not ALLOWED_LATIN.has(m.get_string()):out.append(m.get_string())
	return out
# Player-facing text: no Latin words, except in a "技术详情：" line (technical detail, A spec line 128).
func zh_ok(s:String)->bool:
	var lines:=[]
	for l in s.split("\n"):
		if not l.begins_with("技术详情："):lines.append(l)
	return latin_words("\n".join(lines)).is_empty()
func f3_check(name:String,texts:Dictionary)->void:
	var bad:={}
	for k in texts:
		if not zh_ok(String(texts[k])):bad[k]=texts[k]
	f3[name]=texts
	check(name,bad.is_empty(),{"texts":texts,"latin_outside_detail":bad})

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
# UI texts that tell the player about saving, at one moment.
func save_ui(tag:String)->Dictionary:
	var d:={"tag":tag,"halted":ui.session.halted,"settling":not ui.session.settlement.is_empty(),"busy_visible":ui.busy.visible,"busy_text":ui.busy_text.text,
		"mode_label":ui.mode_label.text,"mode_variation":ui.mode_label.theme_type_variation,"flash":ui.flash_text,"flash_ms_left":ui.flash_until-Time.get_ticks_msec(),
		"save_label":ui.save_label.text,"save_tooltip":ui.save_label.tooltip_text,"save_btn":ui.save_btn.text,"notice":ui.notice.text,"notice_tooltip":ui.notice.tooltip_text,
		"alert_title":ui.alert_title.text if ui.alert_box.visible else "","live_alerts":ui.current_alerts().map(func(a):return a.title),
		"message":ui.session.message,"revision":int(ui.session.store.revision)}
	var fa:=file_rev_anchor()
	d.merge({"store_anchor":int(ui.session.store.anchor),"file_revision":fa[0],"file_anchor":fa[1],"file_anchor_local":local_hms(fa[1]),
		"strip_save":ui.strip_save.text,"strip_tooltip":ui.strip_save.tooltip_text})
	print("E1SAVEUI ",JSON.stringify(d))
	return d
func no_unsaved(d:Dictionary)->bool:
	return String(d.mode_label).find("尚未保存")<0 and String(d.save_label).begins_with("已保存") and String(d.notice).find("尚未保存")<0 and String(d.alert_title).find("尚未保存")<0
# The alert card shows the top live alert (so a real risk stays visible after the save recovers).
func live_alert_shown(d:Dictionary)->bool:
	if d.live_alerts.is_empty():return d.alert_title==""
	return d.alert_title=="△ "+String(d.live_alerts[0])
func barrier_probe(tag:String)->Dictionary:
	var before:=disk()
	var r:={"build_btns_disabled":true}
	for k in ui.build_btns:r.build_btns_disabled=r.build_btns_disabled and ui.build_btns[k].disabled
	r.build_tooltip=ui.build_btns["g1"].tooltip_text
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
	var a7_pre:=save_ui("a7_before_cooler")
	build_at("cooler",[[2,0]]);await frames()
	var a7_post:=save_ui("a7_after_cooler")
	rec.a7_commits={"before":a7_pre,"after":a7_post}
	check("a7_text_and_tooltip_follow_commits",a7_saved_ok(a7_pre) and a7_saved_ok(a7_post) and int(a7_post.file_revision)==int(a7_pre.file_revision)+1
		and String(a7_post.save_label).find("版")<0,rec.a7_commits)
	var cur_kinds:=kinds_at(ui.session.state)
	# ---------- invalid imports: Chinese reason, no confirmation, nothing replaced ----------
	var e_old_text:=e_old_bytes.get_string_from_utf8()
	var bad_payload_text:="{ not json"
	var bad:={
		"checksum":write_file("bad_checksum.json",e_old_text.replace("\"checksum\":\"","\"checksum\":\"0")),
		"not_json":write_file("bad_not_json.json","这不是存档 {"),
		"too_big":write_file("bad_too_big.json"," ".repeat(70000)),
		"format":write_file("bad_format.json",repack(e_old_bytes,func(p):p.format="energy-factory-p3")),
		"state":write_file("bad_state.json",repack(e_old_bytes,func(p):p.state.game.core.coins=-5)),
		"schema":write_file("bad_schema.json",repack(e_old_bytes,func(p):p.schema=99)),
		"structure":write_file("bad_structure.json",JSON.stringify({"payload":"x"})),
		"payload":write_file("bad_payload.json",JSON.stringify({"payload":bad_payload_text,"checksum":bad_payload_text.sha256_text()})),
		"numbers":write_file("bad_numbers.json",repack(e_old_bytes,func(p):p.revision=-1)),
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
		f3_check("F3_import_invalid_%s_chinese"%k,{"title":row.dialog_title,"text":row.dialog_text})
		if k=="checksum" or k=="payload":await shot("e1_08_import_invalid_"+k)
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
	var stages:=["write","verify","replace"]
	for si in range(stages.size()):
		var stage:String=stages[si]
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
		var s_fail:=save_ui("%s_failed"%stage)
		row.ui_failed=s_fail
		# F10 (stages 2, 3): a new failure after a recovery shows 尚未保存 again.
		check("F10_%s_failure_flash_shown%s"%[stage,"_after_recovery" if si>0 else ""],String(s_fail.mode_label).begins_with("尚未保存：") and s_fail.mode_variation=="DangerTitle",s_fail)
		f3_check("F3_fail_%s_chinese"%stage,{"flash":s_fail.mode_label,"notice":s_fail.notice,"save_tooltip":s_fail.save_tooltip,"alert_text":ui.alert_text.text,"build_tooltip":ui.build_btns["g1"].tooltip_text})
		check("F3_fail_%s_detail_keeps_original"%stage,String(s_fail.save_tooltip).begins_with("原因：") and String(s_fail.save_tooltip).find("技术详情：")>=0,s_fail.save_tooltip)
		# v3 A7: on failure the footer shows neither a save time nor a version; the old file is untouched.
		check("a7_%s_failed_keeps_reason"%stage,String(s_fail.save_label)=="尚未保存 · 经营已暂停" and String(s_fail.save_tooltip).find("保存版本")<0
			and int(s_fail.file_revision)==int(pre.revision) and int(s_fail.file_revision)==int(s_fail.revision),
			{"save_label":s_fail.save_label,"tooltip":s_fail.save_tooltip,"file_revision":s_fail.file_revision,"revision_before":pre.revision})
		await shot("e1_08_fail_%s"%stage)
		var bp:=await barrier_probe(stage)
		row.barrier=bp
		check("fail_%s_barrier_no_command"%stage,bp.build_btns_disabled and bp.build_mode_after_click=="" and bp.no_command and bp.alert_first and not bp.detail_disabled.values().has(false) and not bp.ops_disabled.values().has(false),bp)
		if stage=="write":
			var e_h:=vdir.get_base_dir().path_join("files/e1_08_export_while_halted.json")
			await pick(true,e_h)
			row.export_while_halted={"title":ui.info_dialog.title,"sha":sha(e_h),"save":disk().save,"notice":ui.notice.text}
			check("halted_export_is_last_confirmed",ui.info_dialog.title=="已导出最后确认快照" and sha(e_h)==disk().save,row.export_while_halted)
			await shot("e1_08_halted_export_notice")
			await ok_info()
			check("halted_notice_does_not_mask",ui.alert_title.text=="△ 尚未保存" and ui.save_label.text=="尚未保存 · 经营已暂停",{"alert":ui.alert_title.text,"save_label":ui.save_label.text,"notice":ui.notice.text})
			# The export notice replaced session.message; the retry tooltip must keep the real reason.
			check("halted_reason_survives_export_notice",ui.save_label.tooltip_text==String(s_fail.save_tooltip) and ui.save_label.tooltip_text.find("写入存档失败")>=0,
				{"before":s_fail.save_tooltip,"after":ui.save_label.tooltip_text,"message":ui.session.message})
			var pre_x:=disk()
			await pick(false,e_old)
			row.import_while_halted={"confirm_visible":ui.confirmation.visible,"title":ui.confirmation.title}
			if ui.confirmation.visible:click(ui.confirmation.get_ok_button());await frames()
			var post_x:=disk()
			row.import_while_halted.result={"unchanged":post_x.save==pre_x.save and post_x.event_id==pre_x.event_id,"halted":ui.session.halted,"message":ui.session.message,"notice":ui.notice.text,"flash":ui.mode_label.text,"info_visible":ui.info_dialog.visible}
			check("halted_import_no_effect",post_x.save==pre_x.save and post_x.backup==pre_x.backup and post_x.event_id==pre_x.event_id,row.import_while_halted)
			f3_check("F3_halted_import_chinese",{"flash":ui.mode_label.text,"notice":ui.notice.text})
			await shot("e1_08_halted_import_confirmed")
			click(ui.footer.get_child(7));await frames()
			row.restart_while_halted={"confirm_visible":ui.confirmation.visible,"title":ui.confirmation.title}
			if ui.confirmation.visible:click(ui.confirmation.get_ok_button());await frames()
			var post_r:=disk()
			check("halted_restart_blocked",post_r.event_id==pre_x.event_id and post_r.save==pre_x.save and int(ui.game().round)==1,{"flash":ui.mode_label.text,"round":int(ui.game().round)})
			row.restart_while_halted.flash=ui.mode_label.text
			click(ui.footer.get_child(8));await frames(4)
			check("halted_quit_refused_still_running",ui.session.halted and disk().save==pre_x.save,{"halted":ui.session.halted})
		var pr:=disk()
		click(ui.save_btn);ui.refresh();await frames()
		var pr2:=disk()
		row.retry_still_failing=pr2
		check("fail_%s_retry_still_failing_kept"%stage,pr2.halted and pr2.save==pr.save and pr2.backup==pr.backup and pr2.revision==pr.revision,pr2)
		var s_still:=save_ui("%s_retry_still_failing"%stage)
		check("F10_%s_still_failing_still_says_unsaved"%stage,s_still.halted and String(s_still.save_label)=="尚未保存 · 经营已暂停" and String(s_still.alert_title)=="△ 尚未保存",s_still)
		f3_check("F3_retry_still_failing_%s_chinese"%stage,{"flash":s_still.mode_label,"notice":s_still.notice,"save_tooltip":s_still.save_tooltip})
		# Restore writes, retry exactly once.
		ui.session.configure_failure("")
		var r0:=disk()
		click(ui.save_btn);ui.refresh();await frames()
		var r1:=disk();var busy:bool=ui.busy.visible
		row.retry_click={"before":r0,"after_click":r1,"settlement_started":not ui.session.settlement.is_empty(),"busy_visible":busy,"busy_text":ui.busy_text.text}
		var s_retry:=save_ui("%s_retry_ok_settling"%stage)
		row.ui_retry_ok=s_retry
		check("F10_%s_retry_ok_clears_unsaved"%stage,not s_retry.halted and no_unsaved(s_retry) and live_alert_shown(s_retry),s_retry)
		if busy:await shot("e1_08_retry_settlement_%s"%stage)
		click(ui.save_btn);ui.refresh();await frames()
		var r2:=disk()
		row.second_click_during_settlement=r2
		var s_mid:=save_ui("%s_settling_after_second_click"%stage)
		check("F10_%s_settling_no_unsaved"%stage,not s_mid.halted and no_unsaved(s_mid),s_mid)
		var pumps:=await settle_all()
		var r3:=disk()
		row.after_settlement=r3;row.pumps=pumps
		var s_done:=save_ui("%s_settled"%stage)
		row.ui_settled=s_done
		# v3 A7: was begins_with("已保存 · 第 %d 版"); now the save time of the file's anchor + tooltip version.
		check("F10_%s_settled_saved_and_live_alerts"%stage,not s_done.halted and not s_done.settling and no_unsaved(s_done) and live_alert_shown(s_done) and a7_saved_ok(s_done),s_done)
		check("a7_%s_retry_moves_revision"%stage,a7_saved_ok(s_retry) and a7_saved_ok(s_done) and int(s_retry.file_revision)==r0.revision+1 and int(s_done.file_revision)==r0.revision+2
			and int(s_done.file_anchor)>=int(s_retry.file_anchor),{"retry_ok":[s_retry.save_label,s_retry.save_tooltip,s_retry.file_revision,s_retry.file_anchor],
			"settled":[s_done.save_label,s_done.save_tooltip,s_done.file_revision,s_done.file_anchor],"revision_before_retry":r0.revision})
		var saved:=kinds_at(saved_state("save.json"));var bkk:=kinds_at(saved_state("backup.json"))
		row.saved_buildings=saved;row.backup_buildings=bkk
		check("fail_%s_retry_recovers_once"%stage,not r3.halted and r1.revision==r0.revision+1 and r2.revision==r1.revision and r3.revision==r1.revision+1 and saved.has("g1@%d,%d"%cells[stage]) and r3.save!=r0.save,row.retry_click)
		check("fail_%s_alert_cleared"%stage,not ui.alert_box.visible or ui.alert_title.text!="△ 尚未保存",[ui.alert_title.text,ui.save_label.text])
		rec.failures[stage]=row
		print("E1FAIL ",stage," ",JSON.stringify(row))
	await shot("e1_08_after_recovery")
	snap("A2_after_failures")
	var e_final:=vdir.get_base_dir().path_join("files/e1_08_export_final.json")
	await pick(true,e_final)
	var fin:=disk()
	check("final_export_equals_save",sha(e_final)==fin.save,{"export":sha(e_final),"save":fin.save})
	await ok_info()
	rec.final={"export":e_final,"export_sha":sha(e_final),"disk":fin,"buildings":kinds_at(saved_state("save.json")),"ticks":int(ui.game().core.ticks),"revision":int(ui.session.store.revision)}
	finish("E1-08",{"record":rec,"f3_texts":f3})
