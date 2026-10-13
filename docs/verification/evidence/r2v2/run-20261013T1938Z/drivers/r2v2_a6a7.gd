extends SceneTree
# R2V2-A6A7: version 2 of evidence/r2b/run-20261013T1535Z/drivers/r2b_a6a7.gd (that file is not changed),
# for the two fixes of research/2026-10-14-P5-package-pm-check.md §4. Everything of r2b is kept; added
# (each addition is marked "R2V2" below):
# - Fix 1 (settlement progress): every settlement is traced, one sample before the first pump and one
#   after every pump (matrix / flows: the driver's own pump + refresh) or every frame (live cases: the
#   product's own _process pumps): the job's processed / steps against the busy card's text and bar,
#   the result card and the revision. Checked: 0 first, then several non-zero batches (long gaps),
#   text and bar equal to the job, strictly increasing and <= total, result card only once the job is
#   gone and its commit made. Busy shots at 0, after pump 3 and at half (cap8, every scale).
# - Fix 2 (notice when the result appears): live cases with _process on (offline 1 h, and a failed
#   commit then a real 重试保存 click), plus the 9 h launch: the footer notice and save status at the
#   last settling frame, the first frame with the card, the next frame and after closing; no
#   settlement / revision text may remain in the notice, the save failure (label + reason/detail
#   tooltip) keeps priority while halted, the revision stays in the 保存版本 tooltip.
# - shot names start with r2v2_; the result file is r2v2_a6a7_result.json.
# - the launch fixture comment said "2 h"; the save is written 9 h old (unchanged code), see below.
# Below is the r2b header, unchanged except that comment.
# R2B-A6A7 (round 2 batch 2): windowed matrix for the A6 offline result card and the A7 save status,
# per research/2026-10-13-iteration-fix-list.md (A6/A7 sections) and research/2026-10-13-A6A7-pm-decisions.md.
# Input source: P5 source at the commit named in RUN-LOG.txt (git archive copy, run with --path; never the
# repo), Godot 4.7.2 editor binary, own --verification-dir and isolated HOME (run3.sh). The helper block
# below (check .. finish) is e1/run-20261012T1543Z/drivers/lib.part (sha256
# 85020d940ec27aadbc2a51f580bc444dad3877efcaa5cfb8bb7b18e8b92b81e2), copied unchanged.
# Tier: T2 = real engine window, real p5.tscn, real session / store / settlement code; input is synthetic
# (mouse button and key events through Viewport.push_input into the GUI). Not OS-level input, not a
# human, not the export template. Real-input checks (M-01..M-05) are not part of this driver.
# Fixtures (each recorded in the result file):
# - live state := earning() / aid_state() / cap12 (real p3_model build commands, same as
#   tests/p5_d1_runner.gd), then a real checkpoint;
# - an offline gap = the session boundary put `ms` before now, then the session's own batched resume and
#   pump_settlement with a refresh after each pump and frames drawn (what _ready / _process do after a
#   sleep or a closed game); the clock-back case resumes 60 s before the boundary instead;
# - focus placed on a footer button with grab_focus (stands for Tab) before a keyboard close;
# - the file picker's choice: export = current_dir / current_file set, then its own OK button clicked;
#   import = picker hidden, then file_selected emitted (its file list is not driven; same order as the
#   engine's FileDialog); the other dialogs' buttons are clicked;
# - _process is off while a case is driven (as in the E1 drivers); ui.refresh() after a click stands
#   for the per-frame refresh; the launch case (and the R2V2 live cases) turns it on;
# - the launch case moves the matrix save files aside (kept in ../matrix_saves), writes a save 9 h old
#   with the product's own p4_session store, and boots a new p5.tscn on it.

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

# ==== R2B-A6A7 body ====
const Offline=preload("res://src/p3_model.gd")
const GSession=preload("res://src/p4_session.gd")
const CAPPED:="离线时长超过本次上限，超过上限部分不再结算"
const CLOCK:="系统时间早于上次保存，本次未补算"
const BANKRUPT:="本轮已破产，需确认重开；未处理部分未继续模拟"
# [case, fixture, offline ms (-1 = clock 60 s before the save), card expected, processed seconds expected]
const CASES:=[["n26s","earning",26000,false,-1],["n59999ms","earning",59999,false,-1],["n60s","earning",60000,true,60],
	["n1h","earning",3600000,true,3600],["cap8","earning",30000000,true,28800],["cap12","cap12",50000000,true,43200],
	["clock_back","earning",-1,true,0],["net_loss","aid",1000,true,1],["bankrupt","aid_used",10000,true,1],
	["expire233","expire105",233000,true,233]]
# Close methods, rotated per opened card and per scale so every method meets several cases.
const HOW:=["click","enter","space","esc"]
var cards:={}
var closes:={}
var a7s:={}
var flow_rec:={}
var busy_seen:={}

func r4(r:Rect2)->Array:return [r.position.x,r.position.y,r.size.x,r.size.y]
func wall_now()->int:return int(Time.get_unix_time_from_system()*1000)
# Local wall-clock time of a UTC ms value (system time zone), computed here, not with the product's helper.
func local_hms(utc_ms:int)->String:
	var bias:=int(Time.get_time_zone_from_system().get("bias",0))*60
	return Time.get_time_string_from_unix_time(utc_ms/1000+bias)
func fname()->String:
	var f:=root.gui_get_focus_owner()
	return str(f.name) if f!=null else ""
func text_w(l:Label)->float:
	return l.get_theme_font("font").get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,l.get_theme_font_size("font_size")).x
func file_rev()->int:
	var f:Dictionary=ui.session.store.decode_file(vdir.path_join("save.json"))
	return int(f.payload.revision) if String(f.get("status",""))=="valid" else -1
# Everything a pass-through could change: the save on disk, the session, open dialogs and the
# pending command, and the UI mode / selection / page.
func world()->Dictionary:
	var s=ui.session
	return {"save":FileAccess.get_sha256(vdir.path_join("save.json")),"revision":int(s.store.revision),"anchor":int(s.store.anchor),"event_id":int(s.state.event_id),
		"state":JSON.stringify(s.state).sha256_text(),"halted":bool(s.halted),"settling":not s.settlement.is_empty(),"pending":ui.pending.duplicate(),
		"build_kind":String(ui.build_kind),"move_id":int(ui.move_id),"selected":int(ui.selected),"page":String(ui.page_name),"field":int(ui.field),
		"confirm":ui.confirmation.visible,"picker":ui.picker.visible,"info":ui.info_dialog.visible}

# ---- fixtures (same commands as tests/p5_d1_runner.gd) ----
func earning()->Dictionary:
	var st:=Offline.initial();st.game.core.coins=1000000
	for c in [{"action":"build","field":0,"kind":"g1","x":0,"y":0},{"action":"build","field":0,"kind":"seller","x":1,"y":0}]:st=Offline.command(st,c).state
	return st
func aid_state(used:bool)->Dictionary:
	var st:=earning();st.game.core.coins=5000
	var b:Dictionary=st.game.core.fields[0].buildings[0];b.durability=0;b.damage="normal_expired"
	if used:st.game.aid=1
	return st
# Fix list 2026-10-14 R-01: g1 with 105 s of life left, a cooler beside it (heat stays 0), the seller
# (1.00 coin per second), no battery / lab, automatic maintenance off, coins enough to repair.
func expire_state()->Dictionary:
	var st:=earning()
	st=Offline.command(st,{"action":"build","field":0,"kind":"cooler","x":0,"y":1}).state
	var b:Dictionary=st.game.core.fields[0].buildings[0];b.durability=105;b.heat=0
	return st
func fixture_state(kind:String)->Dictionary:
	var st:=earning()
	if kind=="cap12":st.cap=43200
	elif kind=="aid":st=aid_state(false)
	elif kind=="aid_used":st=aid_state(true)
	elif kind=="expire105":st=expire_state()
	return st
func set_state(desc:String,st:Dictionary)->void:
	var s=ui.session;s.state=st;var ok:bool=s.checkpoint()
	var rec:={"desc":desc,"checkpoint":ok,"revision":int(s.store.revision),"save_sha":FileAccess.get_sha256(vdir.path_join("save.json"))}
	fixture[str(fixture.size())]=rec;print("E1FIXTURE ",JSON.stringify(rec))
	ui.sig="";ui.refresh();await frames()

# ---- real batched settlements ----
# R2V2 Fix 1: traces[id] = {rev0, samples}; sample 0 is taken after the resume's refresh, before the
# first pump, then one per pump (here) or per frame (live cases); the last one after the closing
# refresh. A sample reads the job (session.settlement) and the busy card as shown.
var traces:={}
var trace_res:={}
func busy_sample(n:int)->Dictionary:
	var s=ui.session;var on:bool=not s.settlement.is_empty()
	return {"n":n,"settling":on,"processed":int(s.settlement.get("processed",-1)) if on else -1,"steps":int(s.settlement.get("steps",-1)) if on else -1,
		"text":ui.busy_text.text,"text_visible":ui.busy_text.is_visible_in_tree(),"bar_value":int(ui.busy_bar.value),"bar_max":int(ui.busy_bar.max_value),
		"bar_visible":ui.busy_bar.is_visible_in_tree(),"busy":ui.busy.visible,"title":ui.busy_title.text,"result_open":ui.result_open,
		"revision":int(s.store.revision),"halted":bool(s.halted)}
func busy_text_for(p:int,t:int)->String:return "已处理%d / %d秒，完成前暂不可操作。"%[p,t]
func pump(busy_shot:String="",trace_id:String="")->int:
	var s=ui.session;var n:=0
	# The refresh stands for the frame's refresh before the first pump (a click handler does not refresh).
	ui.refresh()
	var tr:=[busy_sample(0)];var rev0:int=int(s.store.revision);var half:=false
	if busy_shot!="":await shot("r2v2_a6_"+busy_shot+"_busy_p0")
	while not s.settlement.is_empty():
		s.pump_settlement();n+=1;ui.refresh()
		tr.append(busy_sample(n))
		if n==3 and busy_shot!="":
			busy_seen[busy_shot]={"busy":ui.busy.visible,"title":ui.busy_title.text,"text":ui.busy_text.text,"bar":ui.busy_bar.visible,"bar_value":ui.busy_bar.value,
				"result_box":ui.result_box.visible,"pumps":n,"settlement_processed":int(s.settlement.get("processed",0)),"settlement_steps":int(s.settlement.get("steps",0))}
			await shot("r2v2_a6_"+busy_shot+"_busy")
		if busy_shot!="" and not half and not s.settlement.is_empty() and int(s.settlement.processed)*2>=int(s.settlement.steps):
			half=true;busy_seen[busy_shot+"_half"]=tr[-1];await shot("r2v2_a6_"+busy_shot+"_busy_half")
		await process_frame
	ui.refresh();await frames()
	tr.append(busy_sample(-1))
	if trace_id!="":traces[trace_id]={"rev0":rev0,"samples":tr}
	return n
func offline(ms:int,busy_shot:String="",trace_id:String="")->Dictionary:
	var s=ui.session;var now:int=maxi(ui.wall(),int(s.store.anchor))
	s.boundary_ms=now-ms;s.resume(now,s.last_mono,true);ui.refresh()
	await pump(busy_shot,trace_id)
	return s.report.duplicate(true)
func clock_back(trace_id:String="")->Dictionary:
	var s=ui.session;s.resume(int(s.boundary_ms)-60000,s.last_mono,true);ui.refresh()
	await pump("",trace_id)
	return s.report.duplicate(true)

# R2V2 Fix 1: the busy card follows the job. Only the samples up to the first one without a job are
# the settlement; that first one is where the commit and the card are checked.
func trace_checks(id:String,want_card:bool,halt:=false)->void:
	var t:Dictionary=traces.get(id,{"rev0":-1,"samples":[]});var tr:Array=t.samples;var rev0:int=int(t.rev0)
	var on:=[];var done:=-1
	for i in range(tr.size()):
		if not tr[i].settling:done=i;break
		on.append(tr[i])
	# Monotonic = never decreasing. A sample may repeat the previous value when no pump ran between
	# them (live cases: the first frame after process is turned on resumes this script before the
	# product's _process); repeats are counted, distinct non-zero values are the batches seen.
	var bad:=[];var nonzero:=0;var repeats:=0;var prev:=-1;var steps0:int=int(on[0].steps) if not on.is_empty() else -1
	for x in on:
		var ok:bool=x.text==busy_text_for(x.processed,x.steps) and x.bar_value==x.processed and x.bar_max==maxi(1,x.steps) and x.steps==steps0 \
			and x.processed<=x.steps and x.processed>=prev and x.busy and x.text_visible and x.bar_visible and x.title=="正在结算离线进度" and not x.result_open
		if not ok:bad.append(x)
		if x.processed==prev:repeats+=1
		elif x.processed>0:nonzero+=1
		prev=int(x.processed)
	var fd:Dictionary=tr[done] if done>=0 else {}
	var sum:={"samples":tr.size(),"settling_samples":on.size(),"steps":steps0,"nonzero_batches":nonzero,"repeats":repeats,"rev0":rev0,
		"first":on[0] if not on.is_empty() else {},"last_settling":on[-1] if not on.is_empty() else {},"first_done":fd,"bad_count":bad.size(),"bad_first":bad.slice(0,5)}
	trace_res[id]=sum;print("R2V2TRACE ",id," ",JSON.stringify(sum))
	check(id+"_busy_starts_at_0",not on.is_empty() and on[0].n==0 and on[0].processed==0 and on[0].text==busy_text_for(0,steps0) and on[0].bar_value==0,sum.first)
	check(id+"_busy_text_bar_follow_job_monotonic_le_total",not on.is_empty() and bad.is_empty(),{"settling_samples":on.size(),"repeats":repeats,"bad_count":bad.size(),"bad_first":sum.bad_first})
	if steps0>=3600:
		check(id+"_busy_several_nonzero_batches",nonzero>=2 and int(on[-1].processed)>0 and int(on[-1].processed)<steps0,{"nonzero":nonzero,"last_settling":sum.last_settling,"steps":steps0})
	if halt:
		check(id+"_settled_commit_failed_no_card",done>=0 and fd.halted and not fd.result_open and int(fd.revision)==rev0,{"first_done":fd,"rev0":rev0})
	else:
		check(id+"_card_only_after_commit",done>=0 and not fd.halted and int(fd.revision)>rev0 and fd.result_open==want_card,{"first_done":fd,"rev0":rev0,"want_card":want_card})

# ---- the card ----
func measure(id:String,r:Dictionary)->Dictionary:
	ui.refresh();await frames()
	var vp:=Rect2(Vector2.ZERO,ui.get_viewport_rect().size)
	var d:={"open":ui.result_open,"wanted":View.offline_result_wanted(r),"queued":ui.results.size(),"busy":ui.busy.visible,"halted":bool(ui.session.halted),
		"report":r,"viewport":[vp.size.x,vp.size.y],"window":[root.size.x,root.size.y],"scale":root.content_scale_factor,"compact":ui.compact,"theme":ui.th.mode}
	if ui.result_open:
		var crd:Rect2=ui.busy_card.get_global_rect();var lines:={};var cut:=[];var counts:={}
		for k in ui.result_lines:
			var l:Label=ui.result_lines[k]
			if not l.is_visible_in_tree():continue
			lines[k]=l.text;counts[k]=[l.get_visible_line_count(),l.get_line_count()]
			if l.get_visible_line_count()<l.get_line_count() or not crd.grow(0.5).encloses(l.get_global_rect()):cut.append(k)
		if not crd.grow(0.5).encloses(ui.busy_title.get_global_rect()):cut.append("title")
		var okr:Rect2=ui.result_ok.get_global_rect()
		if not crd.grow(0.5).encloses(okr) or ui.result_ok.size.x+0.5<ui.result_ok.get_combined_minimum_size().x:cut.append("ok")
		d.merge({"title":ui.busy_title.text,"lines":lines,"line_counts":counts,"cut":cut,"card_rect":r4(crd),"inside_window":vp.grow(0.5).encloses(crd),
			"ok_rect":r4(okr),"ok_text":ui.result_ok.text,"focus":fname(),"notes_variation":String(ui.result_lines.notes.theme_type_variation),
			"alerts":ui.current_alerts().size(),"strip_rect":r4(ui.status_strip.get_global_rect()) if ui.status_strip.visible else [],
			"card_over_strip":ui.status_strip.visible and crd.intersects(ui.status_strip.get_global_rect())})
		await shot("r2v2_a6_"+id)
	cards[id]=d;print("R2BCARD ",id," ",JSON.stringify(d))
	return d

# The alert card and (compact) strip as shown, and as expected from current_alerts() in its own
# (priority) order: card title = first alert of this field, up to 3 lines in order; strip = list[0].
func alerts_view()->Dictionary:
	var list:Array=ui.current_alerts();var mine:=[];var other:=0;var order:=[]
	for a in list:
		order.append([int(a.field),String(a.title)])
		if a.field<0 or a.field==ui.field:mine.append(a)
		else:other+=1
	var lines:=[]
	for i in range(mini(3,mine.size())):lines.append("%s：%s"%[mine[i].title,mine[i].get("short",mine[i].text)])
	var ex:={"box":not mine.is_empty() or other>0}
	if ex.box:
		ex["title"]="△ "+(mine[0].title if not mine.is_empty() else "其他场地告警");ex["first_lines"]=lines
	if ui.status_strip.visible:
		ex["strip_head"]="无告警" if list.is_empty() else "△ %s%s："%["" if list[0].field<0 or list[0].field==ui.field else "另一场地 · ",list[0].title]
	var sh:={"box":ui.alert_box.visible}
	if sh.box:
		sh["title"]=ui.alert_title.text
		sh["first_lines"]=Array(ui.alert_text.text.split("\n")).slice(0,lines.size())
	if ui.status_strip.visible:
		sh["strip_head"]=ui.strip_alert.text if list.is_empty() else ui.strip_alert.text.substr(0,String(ex.strip_head).length())
	return {"order":order,"expected":ex,"shown":sh,"strip":ui.strip_alert.text if ui.status_strip.visible else ""}

# Expected lines from the report's own fields, per the PM text (fix list A6).
func expect_lines(r:Dictionary)->Dictionary:
	var dc:int=int(r.get("coins_delta",0));var rd:int=int(r.get("research_delta",0))
	var notes:=[]
	if bool(r.get("bankrupt",false)):notes.append(BANKRUPT)
	if bool(r.get("clock_backwards",false)):notes.append(CLOCK)
	if bool(r.get("capped",false)):notes.append(CAPPED)
	return {"main":"实际处理 %d 秒 · 本次上限 %d 小时"%[int(r.get("processed_seconds",-1)),int(r.get("cap",0))/3600],
		"coins":"金币变化 "+("+" if dc>0 else "")+View.money(dc),"research":"研究点变化 "+("+" if rd>0 else "")+View.money(rd),"notes":"\n".join(notes)}

func card_checks(id:String,d:Dictionary,want:bool,secs:int)->void:
	check(id+"_card_as_specified",d.open==want and d.wanted==want and (want or (not d.busy and d.queued==0)),
		{"open":d.open,"want":want,"rule":d.wanted,"busy":d.busy,"queued":d.queued,"report":d.report})
	if not d.open:return
	var r:Dictionary=d.report;var x:=expect_lines(r)
	check(id+"_lines_from_report",d.title=="离线结算结果" and int(r.get("processed_seconds",-1))==secs and d.lines.main==x.main and d.lines.coins==x.coins
		and d.lines.research==x.research and String(d.lines.get("notes",""))==x.notes and d.ok_text=="知道了",
		{"lines":d.lines,"expected":x,"processed":int(r.get("processed_seconds",-1)),"secs":secs})
	var risk_ok:bool=(d.alerts==0 and not d.lines.has("risk")) or (d.alerts>0 and String(d.lines.get("risk","")).begins_with("当前最高风险 · "))
	var tone_ok:bool=not d.lines.has("notes") or d.notes_variation==("DangerTitle" if bool(r.get("bankrupt",false)) else "WarnTitle")
	check(id+"_risk_line_and_tone",risk_ok and tone_ok,{"alerts":d.alerts,"risk":d.lines.get("risk",""),"notes_variation":d.notes_variation})
	check(id+"_inside_window_not_cut",d.inside_window and d.cut.is_empty(),{"card":d.card_rect,"cut":d.cut,"ok":d.ok_rect,"viewport":d.viewport,"line_counts":d.line_counts})
	check(id+"_focus_on_ok",d.focus=="ResultOk",d.focus)

func key_hold(code:int)->void:
	var k:=InputEventKey.new();k.keycode=code;k.physical_keycode=code;k.pressed=true;push(k)
	await frames(2)
	var kr:InputEventKey=k.duplicate();kr.pressed=false;push(kr)

# While the card is up: Tab keeps focus on 知道了 and a click outside the card is swallowed. Then the
# card is closed with `how` (key held 2 frames, so the release lands after any focus change). Nothing in
# world() may change; focus goes back to where it was before the card opened.
func close_card(id:String,how:String,prev:String)->Dictionary:
	var before:=world()
	key(KEY_TAB);await frames()
	var tab_focus:=fname()
	var vp:=Rect2(Vector2.ZERO,ui.get_viewport_rect().size)
	# Background target: a map cell on the field page (would select / build), field A's entry button
	# on the region page (would open the field); otherwise a point at the window's left edge.
	var bg:=Vector2(vp.size.x*0.1,vp.size.y*0.5);var bg_on:="window_left"
	if ui.page_name=="field":
		var cc:Vector2=ui.map.cell(4,1).get_global_rect().get_center()
		if vp.grow(-2).has_point(cc):bg=cc;bg_on="map_cell_E2"
	else:
		var rc:Vector2=ui.region.card_btn[0].get_global_rect().get_center()
		if vp.grow(-2).has_point(rc):bg=rc;bg_on="region_entry_A"
	click_at(bg);await frames()
	var mid:=world();var open_mid:bool=ui.result_open
	match how:
		"click":click(ui.result_ok)
		"enter":await key_hold(KEY_ENTER)
		"space":await key_hold(KEY_SPACE)
		"esc":await key_hold(KEY_ESCAPE)
	await frames(3)
	var after:=world()
	var d:={"how":how,"tab_focus":tab_focus,"bg_click":[bg.x,bg.y,bg_on],"open_after_bg_click":open_mid,"open":ui.result_open,"busy":ui.busy.visible,
		"queued":ui.results.size(),"focus_before":prev,"focus_after":fname(),"before":before,"mid":mid,"after":after}
	closes[id]=d;print("R2BCLOSE ",id," ",JSON.stringify(d))
	check(id+"_open_card_keeps_focus_and_swallows_click",tab_focus=="ResultOk" and open_mid and mid==before,{"tab_focus":tab_focus,"open_after_bg_click":open_mid,"bg":d.bg_click,"before":before,"mid":mid})
	check(id+"_closed_by_"+how+"_no_command_no_revision",not d.open and not d.busy and after==before,{"open":d.open,"busy":d.busy,"before":before,"after":after})
	check(id+"_focus_back",prev=="" or d.focus_after==prev,{"before":prev,"after":d.focus_after})
	return d

# The file picker's choice. Export (save mode): its directory and file name set, then its own OK
# button clicked. Import (open mode): its OK button stays disabled until a file is selected in its
# list, which is not driven, so it is hidden and file_selected emitted, the order Godot 4.7.2's own
# FileDialog uses (hide, then emit; dev-scratch/fd_order.gd) and the E1 drivers' convention.
var picks:=[]
func pick(path:String)->void:
	ui.picker.current_dir=path.get_base_dir();ui.picker.current_file=path.get_file();await frames()
	var ok_btn:Button=ui.picker.get_ok_button()
	var rec:={"path":path,"save_mode":ui.picker.file_mode==FileDialog.FILE_MODE_SAVE_FILE,"ok_text":ok_btn.text,"ok_disabled":ok_btn.disabled}
	if rec.save_mode:
		rec["via"]="ok_button_click";click(ok_btn)
	else:
		rec["via"]="hide_then_emit";ui.picker.hide();ui.picker.file_selected.emit(path)
	await frames(3)
	rec["picker_visible_after"]=ui.picker.visible;picks.append(rec);print("R2BPICK ",JSON.stringify(rec))
func footer_btn(text:String)->Button:
	for c in ui.footer.get_children():
		if c is Button and (c as Button).text==text:return c
	return null
func show_ctl(c:Control)->void:
	ui.scroller.ensure_control_visible(c);await frames()
func ensure_field()->void:
	if ui.page_name=="field" and ui.field==0:return
	if ui.page_name=="field":click(ui.back_btn);await frames()
	click(ui.region.card_btn[0]);await frames()
# What a pass-through of each close would hit: click -> 导入存档… focused (would open the picker),
# Return -> 重开本轮… focused (would open the restart confirmation), Space -> 保存 focused (would
# commit a revision), Esc -> build mode g1 on (Esc would end it). Focus by grab_focus (stands for Tab).
func probe(how:String)->String:
	match how:
		"click":
			var bi:=footer_btn("导入存档…");await show_ctl(bi);bi.grab_focus()
		"enter":
			var br:=footer_btn("重开本轮…");await show_ctl(br);br.grab_focus()
		"space":
			await show_ctl(ui.save_btn);ui.save_btn.grab_focus()
		"esc":
			if ui.build_kind!="":key(KEY_ESCAPE);await frames()
			var bg1:Button=ui.build_btns["g1"];await show_ctl(bg1);click(bg1)
	await frames()
	return fname()

func matrix(tag:String,si:int)->void:
	await ensure_field()
	var opened:=0
	for c in CASES:
		var id:String=tag+"_"+String(c[0]);var want:bool=c[3]
		await set_state(String(c[0]),fixture_state(String(c[1])))
		var how:String=""
		var prev:=fname()
		if want:
			how=HOW[(opened+si)%4];prev=await probe(how)
		var r:Dictionary
		# R2V2: every matrix settlement is traced (Fix 1).
		if int(c[2])<0:r=await clock_back(id)
		else:r=await offline(int(c[2]),id if String(c[0])=="cap8" else "",id)
		trace_checks(id,want)
		var d:=await measure(id,r)
		card_checks(id,d,want,int(c[4]))
		if String(c[0])=="expire233":
			# Production stopped at life end, the simulation did not: 233 s processed, +105.00 coins,
			# research 0, not capped; the card keeps the current 寿命耗尽 alert and claims nothing more.
			var g1:Dictionary=ui.game().core.fields[0].buildings[0]
			var x:={"processed":int(r.get("processed_seconds",-1)),"ticks":[int(r.get("tick_from",-1)),int(r.get("tick_to",-1))],"coins_delta":int(r.get("coins_delta",0)),
				"research_delta":int(r.get("research_delta",0)),"capped":bool(r.get("capped",true)),"g1":{"damage":g1.damage,"durability":int(g1.durability),"heat":int(g1.heat)},
				"auto":ui.game().get("auto",null),"risk":String(d.get("lines",{}).get("risk","")),"notes":String(d.get("lines",{}).get("notes",""))}
			check(id+"_r01_life_end_stops_output_not_simulation",x.processed==233 and x.ticks[1]-x.ticks[0]==233 and x.coins_delta==105000 and x.research_delta==0
				and not x.capped and x.g1.damage=="normal_expired" and x.g1.heat==0 and x.risk.begins_with("当前最高风险 · 寿命耗尽") and x.notes=="",x)
		if d.open:
			var mode_before:String=ui.build_kind
			var av_open:=alerts_view()
			await close_card(id,how,prev)
			opened+=1
			ui.refresh();await frames()
			var av:=alerts_view()
			check(id+"_alerts_after_close_in_priority_order",av.shown==av.expected and av.shown==av_open.shown,{"open":av_open,"after":av})
			if how=="esc":
				# The Esc that closed the card did not end build mode; the next Esc does.
				var kept:String=ui.build_kind;key(KEY_ESCAPE);await frames()
				check(id+"_esc_probe_mode_kept_then_ended",mode_before=="g1" and kept=="g1" and ui.build_kind=="",[mode_before,kept,ui.build_kind])
		# Taken once: more refreshes do not bring it back.
		for i in range(3):ui.sig="";ui.refresh()
		await frames()
		check(id+"_not_shown_again",not ui.result_open and ui.results.is_empty(),{"open":ui.result_open,"queued":ui.results.size()})
	if tag=="s100":
		# The busy card turned into the result in place (same card, title changed).
		check("cap8_busy_card_seen_during_settlement",busy_seen.has("s100_cap8") and busy_seen.s100_cap8.busy and busy_seen.s100_cap8.title=="正在结算离线进度" and not busy_seen.s100_cap8.result_box,busy_seen)

# ---- A7 ----
func a7_case(tag:String)->void:
	await set_state("a7_earning",earning())
	var rev0:int=file_rev()
	# refresh() after the click stands for the product's per-frame refresh (_process is off here).
	await show_ctl(ui.save_btn);click(ui.save_btn);ui.refresh();await frames()
	ui.scroller.scroll_vertical=0;await frames()
	var f:Dictionary=ui.session.store.decode_file(vdir.path_join("save.json"))
	var anchor:int=int(f.payload.utc_anchor)
	var vp:=Rect2(Vector2.ZERO,ui.get_viewport_rect().size)
	var st:Rect2=ui.status_strip.get_global_rect()
	var d:={"label":ui.save_label.text,"tooltip":ui.save_label.tooltip_text,"strip_visible":ui.status_strip.visible,"strip":ui.strip_save.text,"strip_tooltip":ui.strip_save.tooltip_text,
		"revision":int(ui.session.store.revision),"rev0":rev0,"file_revision":int(f.payload.revision),"file_anchor":anchor,"anchor_local":local_hms(anchor),"compact":ui.compact,
		"viewport":[vp.size.x,vp.size.y],"strip_rect":r4(st),"strip_full_top":ui.status_strip.visible and vp.grow(0.5).encloses(st),
		"strip_save_fits":ui.strip_save.size.x+0.5>=text_w(ui.strip_save),"label_fits":ui.save_label.size.x+0.5>=text_w(ui.save_label)}
	await shot("r2v2_a7_"+tag+"_saved")
	if ui.status_strip.visible:
		ui.scroller.scroll_vertical=int(ui.scroller.get_v_scroll_bar().max_value);await frames()
		var st2:Rect2=ui.status_strip.get_global_rect()
		d["at_page_end"]={"scroll":ui.scroller.scroll_vertical,"strip_rect":r4(st2),"full":vp.grow(0.5).encloses(st2),"save_full":vp.grow(0.5).encloses(ui.strip_save.get_global_rect())}
		await shot("r2v2_a7_"+tag+"_page_end")
		ui.scroller.scroll_vertical=0;await frames()
	a7s[tag]=d;print("R2BA7 ",tag," ",JSON.stringify(d))
	check(tag+"_a7_time_and_revision",d.label=="已保存 · "+d.anchor_local and d.tooltip=="保存版本 %d"%d.file_revision and d.file_revision==rev0+1
		and d.revision==d.file_revision and not String(d.label).contains("版") and d.label_fits,d)
	if root.content_scale_factor>1.0:
		var pe:Dictionary=d.get("at_page_end",{})
		check(tag+"_a7_strip_fixed_bottom_mirrors_footer",d.strip_visible and d.strip==d.label and d.strip_tooltip==d.tooltip and d.strip_save_fits and d.strip_full_top
			and absf(st.end.y-vp.size.y)<=0.5 and bool(pe.get("full",false)) and bool(pe.get("save_full",false))
			and absf(float(pe.strip_rect[1])+float(pe.strip_rect[3])-vp.size.y)<=0.5,d)
	else:check(tag+"_a7_no_strip_when_wide",not d.strip_visible,d.strip_visible)

# ---- A6 flows: save failure first, dialogs / picker / notice first, import, repeat ----
func flow_cases(tag:String)->void:
	await ensure_field()
	var s=ui.session
	# F1: the commit after the settlement fails: the save barrier shows, the result waits; after a real
	# retry (the footer button) it is shown once, then refreshes and a short resume do not repeat it.
	await set_state("fail_earning",earning())
	s.configure_failure("write")
	var r1:=await offline(70000,"",tag+"_fail")
	trace_checks(tag+"_fail",false,true)
	var h:={"halted":bool(s.halted),"open":ui.result_open,"queued":ui.results.size(),"busy":ui.busy.visible,"label":ui.save_label.text,"tooltip":ui.save_label.tooltip_text,
		"strip_visible":ui.status_strip.visible,"strip":ui.strip_save.text,"strip_tooltip":ui.strip_save.tooltip_text,"save_btn":ui.save_btn.text,"file_revision":file_rev()}
	await shot("r2v2_a6_"+tag+"_fail_first")
	check(tag+"_fail_first_card_waits",h.halted and not h.open and h.queued==1 and not h.busy and h.label=="尚未保存 · 经营已暂停" and String(h.tooltip).begins_with("原因：")
		and String(h.tooltip).contains("技术详情") and (not h.strip_visible or (h.strip==h.label and h.strip_tooltip==h.tooltip)),h)
	s.configure_failure("")
	await show_ctl(ui.save_btn);click(ui.save_btn);await frames()
	var pf1:=fname()
	await pump("",tag+"_retry")
	trace_checks(tag+"_retry",true)
	var d1:=await measure(tag+"_after_retry",r1)
	var after_retry:={"open":d1.open,"halted":d1.halted,"queued":d1.queued,"main":d1.get("lines",{}).get("main",""),"file_revision":file_rev(),"revision":int(s.store.revision),
		"retry_report":s.report.duplicate(true)}
	check(tag+"_retry_then_card_once",d1.open and not d1.halted and d1.queued==1 and after_retry.main=="实际处理 70 秒 · 本次上限 8 小时" and after_retry.file_revision>int(h.file_revision)
		and after_retry.revision==after_retry.file_revision and not View.offline_result_wanted(after_retry.retry_report),{"halted":h,"after_retry":after_retry})
	await close_card(tag+"_after_retry","space",pf1)
	for i in range(5):ui.sig="";ui.refresh()
	var r6:=await offline(6000)
	var rep:={"open":ui.result_open,"queued":ui.results.size(),"short_report":r6}
	check(tag+"_refresh_and_short_resume_no_repeat",not ui.result_open and ui.results.is_empty() and not View.offline_result_wanted(r6),rep)
	flow_rec[tag+"_fail_retry"]={"halted":h,"after_retry":after_retry,"repeat":rep}
	# F2: behind the file picker, then behind the export notice; opens after the notice's 知道了.
	await set_state("export_earning",earning())
	var exp_path:String=vdir.get_base_dir().path_join("r2v2_a6_export_%s.json"%tag)
	var eb:=footer_btn("导出存档…");await show_ctl(eb);click(eb);await frames(3)
	var r2:=await offline(65000)
	var q1:={"picker":ui.picker.visible,"picker_title":ui.picker.title,"open":ui.result_open,"queued":ui.results.size(),"busy":ui.busy.visible}
	await pick(exp_path)
	ui.refresh();await frames()
	var q2:={"info":ui.info_dialog.visible,"info_title":ui.info_dialog.title,"open":ui.result_open,"queued":ui.results.size(),"exported":FileAccess.file_exists(exp_path)}
	await shot("r2v2_a6_"+tag+"_behind_notice")
	click(ui.info_dialog.get_ok_button());await frames(3)
	var pf2:=fname()
	var d2:=await measure(tag+"_after_notice",r2)
	check(tag+"_queues_behind_picker_and_notice",q1.picker and not q1.open and q1.queued==1 and q2.info and q2.info_title=="已导出最后确认快照" and not q2.open and q2.queued==1
		and q2.exported and d2.open and d2.get("lines",{}).get("main","")=="实际处理 65 秒 · 本次上限 8 小时" and d2.get("focus","")=="ResultOk",{"picker_up":q1,"notice_up":q2,"card":d2.get("lines",{})})
	if d2.open:await close_card(tag+"_after_notice","enter",pf2)
	flow_rec[tag+"_picker_notice"]={"picker_up":q1,"notice_up":q2}
	# F3: import of that file; a result waiting behind the import confirmation is dropped, no card.
	var ib:=footer_btn("导入存档…");await show_ctl(ib);click(ib);await frames(3)
	var pk:={"picker":ui.picker.visible,"open_mode":ui.picker.file_mode==FileDialog.FILE_MODE_OPEN_FILE}
	await pick(exp_path)
	var cf:={"confirm":ui.confirmation.visible,"title":ui.confirmation.title,"pending":ui.pending.duplicate()}
	var r3:=await offline(65000)
	var q3:={"open":ui.result_open,"queued":ui.results.size(),"confirm":ui.confirmation.visible,"report_wanted":View.offline_result_wanted(r3)}
	var rev3:int=file_rev()
	click(ui.confirmation.get_ok_button());await frames(3);ui.refresh();await frames()
	var im:={"open":ui.result_open,"queued":ui.results.size(),"busy":ui.busy.visible,"kind":String(s.report.get("kind","")),"file_revision":file_rev(),"rev_before":rev3}
	await shot("r2v2_a6_"+tag+"_after_import")
	# import_save commits twice (the current world as backup, then the imported one): +2.
	check(tag+"_import_drops_waiting_result_no_card",pk.picker and pk.open_mode and cf.confirm and cf.title=="确认替换当前存档" and q3.report_wanted and not q3.open and q3.queued==1
		and q3.confirm and im.kind=="import" and not im.open and im.queued==0 and not im.busy and im.file_revision==rev3+2,{"picker":pk,"confirm":cf,"waiting":q3,"imported":im})
	flow_rec[tag+"_import"]={"picker":pk,"confirm":cf,"waiting":q3,"imported":im}
	# F4: behind the picker; the picker's 取消 lets it open.
	await ensure_field()
	await set_state("picker_cancel_earning",earning())
	var eb2:=footer_btn("导出存档…");await show_ctl(eb2);click(eb2);await frames(3)
	var rp:=await offline(65000)
	var q4:={"picker":ui.picker.visible,"open":ui.result_open,"queued":ui.results.size()}
	click(ui.picker.get_cancel_button());await frames(3)
	var pf4:=fname()
	var d4:=await measure(tag+"_after_picker_cancel",rp)
	check(tag+"_queues_behind_picker_cancel",q4.picker and not q4.open and q4.queued==1 and not ui.picker.visible and d4.open,{"picker_up":q4,"card":d4.get("lines",{})})
	if d4.open:await close_card(tag+"_after_picker_cancel","click",pf4)
	# F5: behind the restart confirmation, which keeps its pending command; after 取消 the card opens;
	# closing it with Return (focus then back on 重开本轮…) does not restart.
	await set_state("restart_cancel_earning",earning())
	var round0:int=int(s.state.game.round)
	var rb:=footer_btn("重开本轮…");await show_ctl(rb);click(rb);await frames(3)
	var c5:={"confirm":ui.confirmation.visible,"title":ui.confirmation.title,"pending":ui.pending.duplicate()}
	var r5:=await offline(65000)
	var q5:={"open":ui.result_open,"queued":ui.results.size(),"confirm":ui.confirmation.visible,"pending_kept":ui.pending==c5.pending}
	click(ui.confirmation.get_cancel_button());await frames(3)
	var pf5:=fname()
	var d5:=await measure(tag+"_after_restart_cancel",r5)
	check(tag+"_queues_behind_restart_confirm",c5.confirm and c5.title=="确认重开本轮" and String(c5.pending.get("action",""))=="restart" and not q5.open and q5.queued==1
		and q5.confirm and q5.pending_kept and d5.open and ui.pending.is_empty(),{"confirm":c5,"waiting":q5,"card":d5.get("lines",{})})
	if d5.open:await close_card(tag+"_after_restart_cancel","enter",pf5)
	check(tag+"_restart_not_triggered",int(s.state.game.round)==round0 and not ui.confirmation.visible and ui.pending.is_empty(),[round0,int(s.state.game.round),ui.confirmation.visible])
	flow_rec[tag+"_restart"]={"confirm":c5,"waiting":q5}

# ---- R2V2 Fix 2: live settlements, pumped by the product's own _process ----
# After `await process_frame` the state is the one the previous frame processed and drew, so the image
# read back right then is that frame. The image of the last settling frame is kept; at the first frame
# without a job, that frame's image is saved ("first_done"), then one more frame is taken ("next").
var lives:={}
const STALE:=["正在结算","暂不可用","revision"]
func stale(t:String)->Array:return STALE.filter(func(w):return t.contains(w))
func footer_view()->Dictionary:
	var s=ui.session
	return {"notice":ui.notice.text,"notice_tooltip":ui.notice.tooltip_text,"label":ui.save_label.text,"label_tooltip":ui.save_label.tooltip_text,
		"strip_visible":ui.status_strip.visible,"strip":ui.strip_save.text,"strip_tooltip":ui.strip_save.tooltip_text,"save_btn":ui.save_btn.text,
		"message":String(s.message),"revision":int(s.store.revision),"anchor":int(s.store.anchor),"halted":bool(s.halted),
		"settling":not s.settlement.is_empty(),"open":ui.result_open,"queued":ui.results.size()}
func save_img(img:Image,name:String)->void:
	var err:int=img.save_png(vdir.path_join(name+".png")) if img!=null else -1
	print("E1SHOT ",name," err=",err)
func live_frames(id:String,max_frames:int,stop:=true)->Dictionary:
	var s=ui.session;var rev0:int=int(s.store.revision)
	# The refresh stands for the frame's refresh before the first pump (a click handler does not refresh).
	ui.refresh()
	var tr:=[busy_sample(0)];var fv:=[footer_view()];var last_img:Image=null;var n:=0
	ui.set_process(true)
	while n<max_frames:
		await process_frame;n+=1
		tr.append(busy_sample(n));fv.append(footer_view())
		if tr[-1].settling:last_img=root.get_texture().get_image()
		else:break
	var first_img:=root.get_texture().get_image()
	await process_frame
	var nx:={"busy":busy_sample(n+1),"footer":footer_view()};var next_img:=root.get_texture().get_image()
	if stop:
		ui.set_process(false);freeze()
	save_img(last_img,"r2v2_a6_"+id+"_last_busy");save_img(first_img,"r2v2_a6_"+id+"_first_done");save_img(next_img,"r2v2_a6_"+id+"_next")
	traces[id]={"rev0":rev0,"samples":tr}
	var k:=fv.size()-1;var during:=[]
	for i in range(k):
		if fv[i].settling and not during.has(fv[i].notice):during.append(fv[i].notice)
	var rec:={"frames":n,"rev0":rev0,"done":not tr[-1].settling,"settling_notices":during,"last_settling":fv[k-1] if k>=1 else {},"first_done":fv[k],"next":nx.footer,"next_busy":nx.busy}
	lives[id]=rec;print("R2V2LIVE ",id," ",JSON.stringify(rec))
	return rec
func notice_checks(id:String,L:Dictionary,halt:bool)->void:
	check(id+"_notice_empty_while_settling",L.done and L.settling_notices==[""],{"done":L.done,"distinct":L.settling_notices,"last_settling":L.last_settling})
	var ok:=true
	for f in [L.first_done,L.next]:
		var good:bool=f.notice=="" and stale(f.notice).is_empty() and not f.settling
		if halt:
			good=good and f.halted and not f.open and f.label=="尚未保存 · 经营已暂停" and String(f.label_tooltip).begins_with("原因：") and String(f.label_tooltip).contains("技术详情") \
				and String(f.notice_tooltip).begins_with("技术详情") and f.save_btn=="重试保存" and String(f.message).begins_with("尚未保存")
		else:
			good=good and not f.halted and f.open and String(f.message).begins_with("已保存") and f.label=="已保存 · "+local_hms(int(f.anchor)) \
				and f.label_tooltip=="保存版本 %d"%int(f.revision) and int(f.revision)>int(L.rev0)
		if f.strip_visible:good=good and f.strip==f.label and f.strip_tooltip==f.label_tooltip
		ok=ok and good
	check(id+("_save_failure_kept_no_stale_notice" if halt else "_no_stale_notice_when_card_appears"),ok,{"last_settling":L.last_settling,"first_done":L.first_done,"next":L.next})
	if not halt:check(id+"_revision_on_disk",file_rev()==int(L.next.revision),[file_rev(),L.next.revision])
func after_close(id:String)->void:
	ui.refresh();await frames()
	var f:=footer_view();lives[id]["after_close"]=f
	await shot("r2v2_a6_"+id+"_after_close")
	check(id+"_after_close_no_stale_notice",not f.open and f.notice=="" and stale(f.notice).is_empty() and String(f.label).begins_with("已保存 · ")
		and f.label_tooltip=="保存版本 %d"%int(f.revision),f)
func live_cases(tag:String)->void:
	await ensure_field()
	var s=ui.session
	# L1: offline 1 h, the product's own _process pumping.
	await set_state("live_earning",earning())
	var prev:=fname()
	var now:int=maxi(ui.wall(),int(s.store.anchor))
	s.boundary_ms=now-3600000;s.resume(now,s.last_mono,true);ui.refresh()
	await shot("r2v2_a6_"+tag+"_live_1h_busy_p0")
	var id:=tag+"_live_1h"
	var L:=await live_frames(id,1200)
	trace_checks(id,true)
	notice_checks(id,L,false)
	var d:=await measure(id,s.report.duplicate(true))
	card_checks(id,d,true,3600)
	if d.open:await close_card(id,"click",prev)
	await after_close(id)
	# L2: the commit after a live 1 h settlement fails: the save failure shows and the card waits.
	await set_state("live_fail_earning",earning())
	s.configure_failure("write")
	now=maxi(ui.wall(),int(s.store.anchor))
	s.boundary_ms=now-3600000;s.resume(now,s.last_mono,true);ui.refresh()
	var idf:=tag+"_live_fail"
	var F:=await live_frames(idf,1200)
	var rf:Dictionary=s.report.duplicate(true)
	trace_checks(idf,false,true)
	notice_checks(idf,F,true)
	check(idf+"_card_waits",not ui.result_open and ui.results.size()==1 and not ui.busy.visible,{"open":ui.result_open,"queued":ui.results.size(),"busy":ui.busy.visible})
	# L3: then a real 重试保存 click; the retry's own short settlement runs in _process and the card opens.
	s.configure_failure("")
	await show_ctl(ui.save_btn);click(ui.save_btn)
	var pf:=fname()
	var idr:=tag+"_live_retry"
	var R:=await live_frames(idr,600)
	trace_checks(idr,true)
	notice_checks(idr,R,false)
	var d3:=await measure(idr,rf)
	card_checks(idr,d3,true,3600)
	if d3.open:await close_card(idr,"space",pf)
	await after_close(idr)

# ---- launch: a real p5.tscn _ready on a save 9 h old; then a second launch on the same save ----
func drop_ui()->void:
	ui.queue_free()
	for i in range(3):await process_frame
func launch_case()->void:
	await drop_ui()
	var keep:=vdir.path_join("matrix_saves");DirAccess.make_dir_recursive_absolute(keep)
	var moved:=[]
	for n in ["save.json","backup.json"]:
		if FileAccess.file_exists(vdir.path_join(n)):moved.append([n,DirAccess.rename_absolute(vdir.path_join(n),keep.path_join(n))])
	var gs=GSession.new(vdir);var t0:int=wall_now()-9*3600*1000
	gs.open(t0,0);gs.state=earning();var ok:bool=gs.checkpoint()
	var rec:={"desc":"launch: save written by p4_session with utc_anchor 9 h before now (earning state)","moved_aside":moved,"checkpoint":ok,
		"revision":int(gs.store.revision),"anchor":int(gs.store.anchor),"save_sha":FileAccess.get_sha256(vdir.path_join("save.json"))}
	fixture[str(fixture.size())]=rec;print("E1FIXTURE ",JSON.stringify(rec))
	gs=null
	# Process stays on: the product's own _process pumps the launch settlement.
	ui=load("res://p5.tscn").instantiate();root.add_child(ui)
	# R2V2: the launch settlement is traced frame by frame (Fix 1) and the footer is checked at the
	# last settling frame, the frame the card appears and the next one (Fix 2); process stays on.
	# (r2b waited here with `while not ui.result_open`; run0 below is now taken one frame later.)
	var LL:=await live_frames("launch_9h",3600,false)
	var n1:int=LL.frames
	trace_checks("launch_9h",true)
	notice_checks("launch_9h",LL,false)
	# The game keeps running under the card with _process on: online ticks go on and the online
	# autosave (p3_session: a checkpoint once 15 s are unsaved) still commits; the card stays, once.
	# Frames run until that autosave revision is seen (at least 90 frames, at most 25 s).
	var run0:={"notice":ui.notice.text,"ticks":int(ui.game().core.ticks),"open":ui.result_open,"queued":ui.results.size(),"revision":int(ui.session.store.revision)}
	var t_run:=Time.get_ticks_msec();var nf:=0
	while (nf<90 or int(ui.session.store.revision)==run0.revision) and Time.get_ticks_msec()-t_run<25000:
		await process_frame;nf+=1
	var run1:={"notice":ui.notice.text,"ticks":int(ui.game().core.ticks),"open":ui.result_open,"queued":ui.results.size(),"focus":fname(),
		"revision":int(ui.session.store.revision),"file_revision":int(ui.session.store.decode_file(vdir.path_join("save.json")).payload.revision),
		"frames":nf,"ms":Time.get_ticks_msec()-t_run}
	ui.set_process(false);freeze()
	print("R2BRUN launch_9h_under_card ",JSON.stringify({"at_open":run0,"after":run1}))
	check("launch_9h_card_stays_while_game_runs",run0.open and run1.open and run1.queued==1 and run1.focus=="ResultOk",{"at_open":run0,"after":run1})
	check("launch_9h_online_ticks_and_autosave_continue_under_card",run1.ticks>run0.ticks and run1.revision>run0.revision and run1.file_revision==run1.revision,{"at_open":run0,"after":run1})
	var d:=await measure("launch_9h",ui.session.report.duplicate(true))
	d["frames_to_card"]=n1;d["running"]={"at_open":run0,"after":run1}
	card_checks("launch_9h",d,true,28800)
	if d.open:await close_card("launch_9h","click","")
	# Second launch on the same save seconds later: a new offline report under 60 s, so no card, and
	# the 9 h result (seen only in the first process) is not shown again.
	await drop_ui()
	ui=load("res://p5.tscn").instantiate();root.add_child(ui)
	var n2:=0
	while n2<600 and (ui.session.settlement.size()>0 or ui.session.report.is_empty()):
		await process_frame;n2+=1
	for i in range(10):await process_frame
	ui.set_process(false);freeze()
	var d2:=await measure("relaunch",ui.session.report.duplicate(true))
	check("relaunch_short_gap_no_card_9h_result_not_repeated",not d2.open and d2.queued==0 and String(d2.report.get("kind",""))=="offline"
		and int(d2.report.get("elapsed_ms",-1))<60000 and not d2.wanted,{"open":d2.open,"queued":d2.queued,"report":d2.report,"frames":n2})

func set_scale(w:int,h:int,sc:float)->void:
	root.size=Vector2i(w,h);root.content_scale_factor=sc
	await frames(4);ui.sig="";ui.refresh();await frames(2)

func run()->void:
	await boot(1280,720)
	var d0:={"open":ui.result_open,"queued":ui.results.size(),"report":ui.session.report.duplicate(true),"revision":int(ui.session.store.revision)}
	check("new_save_launch_no_card",not d0.open and d0.queued==0 and String(d0.report.get("kind",""))=="",d0)
	await set_state("earning",earning())
	await ensure_field()
	check("on_field_a",ui.page_name=="field" and ui.field==0,[ui.page_name,ui.field])
	var scales:=[[1.0,"s100"],[1.25,"s125"],[1.5,"s150"]]
	for i in range(scales.size()):
		await set_scale(1280,720,float(scales[i][0]))
		var tag:String=scales[i][1]
		await matrix(tag,i)
		await a7_case(tag)
		await flow_cases(tag)
		await live_cases(tag)
	await launch_case()
	# R2V2: the per-pump / per-frame samples go to their own file (compact JSON); the result file keeps
	# the per-trace summaries and the live footer records.
	var tf:=FileAccess.open(vdir.path_join("r2v2_traces.json"),FileAccess.WRITE);tf.store_string(JSON.stringify(traces));tf.close()
	finish("R2V2-A6A7",{"tier":"T2 (real engine window, synthetic input via Viewport.push_input)","lib_part_sha256":"85020d940ec27aadbc2a51f580bc444dad3877efcaa5cfb8bb7b18e8b92b81e2",
		"cards":cards,"closes":closes,"a7":a7s,"flows":flow_rec,"busy":busy_seen,"picks":picks,"trace_summaries":trace_res,"live":lives})
