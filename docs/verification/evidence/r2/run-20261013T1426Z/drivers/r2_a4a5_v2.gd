extends SceneTree
# R2 v2 (round-2 fixes A3/A4/A5, self-test). Lines 5-103 are the shared helper block of the E1 drivers
# (evidence/e1/run-20261012T1543Z/drivers/e1_cmp_v2.gd lines 5-103), copied unchanged; the case body follows.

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

# ==== R2 v2: A5 compact mode line matrix + A4 repair dialogs (100/125/150%) ====
# Source tier: editor engine 4.7.2 with --path on a git archive of the commit under test, this external
# SceneTree script, synthetic input via Viewport.push_input (T2-style). Not the exported package, not
# the template binary, not a human. Fixtures are in-memory edits of this run's own save, each followed
# by a real checkpoint and logged as E1FIXTURE (same helper as the E1 drivers).
# A5: every build type is chosen from the keyboard (focus on the build button + Enter) with the mouse
# parked on the header title, so no cell is hovered; then focus moves into the map with arrow keys.
# Each choice starts from the page top with nothing focused; moving focus onto the build button is
# the focus change Tab makes, and the scroller's follow_focus (p5_main) scrolls the page as it would
# for a keyboard user. For each line: text, the label's own font width at its own size, the label
# width, the page scroll, whether the mode line / end button / every field-A cell are inside the
# scroller's rect (i.e. not under the status strip), and whether the mode line, the end-button slot
# and map cell A1 keep their idle rects in page coordinates (global y + scroll: no wider cells, no
# moved row; a scroll alone is not a layout change).
# A4: the three heat branches of the normal repair dialog (running g2 + one cooler = net heating;
# paused g2 + one cooler; no cooler) and two of the heat-repair dialog (cooler; no cooler), opened
# by clicking the real repair button, measured like e1_cmp_v2 dlg_measure, then cancelled.
const Base=preload("res://src/p1_model.gd")
const Recovery=preload("res://src/p2_model.gd")
const SCALES:=[1.0,1.25,1.5]

# ---- fixtures (each applied through inj() -> inject(): in-memory edit + real checkpoint) ----
func fx_fill(g:Dictionary)->void:
	var c:Dictionary=g.core
	for y in range(4):
		for x in range(4):
			if View.building_at(g,0,x,y).is_empty():
				c.fields[0].buildings.append({"id":int(c.next_id),"kind":"cooler","x":x,"y":y,"heat":0,"durability":300,"paused":false,"damage":"none"})
				c.next_id=int(c.next_id)+1
func fx_undo_fill(g:Dictionary)->void:
	var keep:=[]
	for b in g.core.fields[0].buildings:
		if b.kind!="cooler":keep.append(b)
	g.core.fields[0].buildings=keep
func fx_a4_layout(g:Dictionary)->void:
	var c:Dictionary=g.core
	if not "g2" in c.tech:c.tech.append("g2")
	var list:=[]
	for d in [["g2",0,0,65000,250,false,"none"],["cooler",1,0,0,300,false,"none"],
			["g2",3,0,65000,250,true,"none"],["cooler",3,1,0,300,false,"none"],
			["g2",0,2,65000,250,false,"none"],
			["g2",1,3,72000,0,false,"heat_broken"],["cooler",2,3,0,300,false,"none"],
			["g2",0,3,72000,0,false,"heat_broken"]]:
		list.append({"id":int(c.next_id),"kind":d[0],"x":d[1],"y":d[2],"heat":d[3],"durability":d[4],"paused":d[5],"damage":d[6]})
		c.next_id=int(c.next_id)+1
	c.fields[0].buildings=list;c.fields[0].paused=false;g.repairs={}
# p5_main caches the per-cell hints and the first unmet condition on ticks|event_id|field; every real
# state change moves one of them, a fixture edit moves neither. So after each fixture the driver drops
# both caches (as tests/p5_d1_runner.gd does after its own fixtures). Try 1 of this matrix did not and
# read the pre-fixture condition; that was a driver fault, not a product one.
func inj(desc:Dictionary,fn:Callable)->void:
	inject(desc,fn);ui.hint_key="";ui.block_key="";ui.sig="";ui.refresh()
var a5:={}
var dlg:={}
var idle:={}
func r4(r:Rect2)->Array:return [r.position.x,r.position.y,r.size.x,r.size.y]
func text_w(l:Label)->float:
	return l.get_theme_font("font").get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,l.get_theme_font_size("font_size")).x
func set_scale(w:int,h:int,s:float)->void:
	root.size=Vector2i(w,h);root.content_scale_factor=s
	await frames(4);ui.sig="";ui.refresh();await frames(2)
func stag()->String:return "%d"%int(round(root.content_scale_factor*100))
func park()->void:
	move_to(ui.title_label);await frames()
func page_r(c:Control)->Array:
	var r:=c.get_global_rect();r.position+=Vector2(ui.scroller.scroll_horizontal,ui.scroller.scroll_vertical)
	return r4(r)
func rects_now()->Dictionary:
	return {"mode_label":page_r(ui.mode_label),"end_slot":page_r(ui.end_mode_btn.get_parent()),
		"cell_a1":page_r(ui.map.cell(0,0)),"build_bar":page_r(ui.build_bar)}
# Inside the scroller's rect: the page area the status strip does not cover.
func on_screen(c:Control)->bool:
	return c.is_visible_in_tree() and ui.scroller.get_global_rect().grow(0.5).encloses(c.get_global_rect())
func map_on_screen()->bool:
	for y in range(ui.map.rows()):
		for x in range(6):
			if not on_screen(ui.map.cell(x,y)):return false
	return true
func focus_name()->String:
	var f=root.gui_get_focus_owner()
	return str(f.name) if f!=null else ""

# One mode-line reading. want=="" only records (used for the idle reference). need_end: a mode is on,
# so the end button must be shown. need_seen: the mode line, the end button and every map cell must be
# inside the scroller's rect at this scroll; when false the same facts are only recorded.
func line(tag:String,want:String,need_end:bool=true,need_seen:bool=true)->Dictionary:
	await frames(3)
	var l:Label=ui.mode_label;var now:=rects_now();var ref:Dictionary=idle[stag()]
	var d:={"scale":root.content_scale_factor,"compact":ui.compact,"text":l.text,"variation":l.theme_type_variation,
		"font_px":l.get_theme_font_size("font_size"),"font_w":ceilf(text_w(l)),"label_w":l.size.x,"rects":now,
		"scroll":[ui.scroller.scroll_horizontal,ui.scroller.scroll_vertical],"scroller_rect":r4(ui.scroller.get_global_rect()),
		"mode_label_on_screen":on_screen(l),"end_btn_on_screen":on_screen(ui.end_mode_btn),"map_on_screen":map_on_screen(),
		"end_btn":[ui.end_mode_btn.visible,ui.end_mode_btn.text],"hover":str(ui.map.hover_cell.name) if ui.map.hover_cell!=null else "",
		"focus":focus_name(),"build_kind":ui.build_kind,"move_id":ui.move_id}
	a5[tag]=d;print("R2LINE ",tag," ",JSON.stringify(d))
	if want!="":check(tag+"_text",l.text==want,[l.text,want])
	check(tag+"_fits_one_line",d.font_w<=d.label_w,[d.font_w,d.label_w,d.font_px])
	check(tag+"_rects_unchanged",now.mode_label==ref.mode_label and now.end_slot==ref.end_slot and now.cell_a1==ref.cell_a1,{"now":now,"idle":ref})
	if need_end:check(tag+"_end_button_visible",ui.end_mode_btn.is_visible_in_tree(),d.end_btn)
	if need_seen:
		check(tag+"_line_and_end_on_screen",d.mode_label_on_screen and (d.end_btn_on_screen or not need_end),[d.scroll,now.mode_label,d.scroller_rect])
		check(tag+"_map_on_screen",d.map_on_screen,d.scroll)
	await shot("r2_a5_"+tag)
	return d

func kb_choose(k:String)->void:
	root.gui_release_focus();ui.scroller.scroll_vertical=0;await frames()
	ui.build_btns[k].grab_focus();await frames(2)
	key(KEY_ENTER);await frames(2)
	await park()
func kb_cell(x:int,y:int)->void:
	# Focus lands on the cell to the left, then a real arrow-key event moves it onto (x,y).
	ui.map.cell(x-1,y).grab_focus();await frames()
	key(KEY_RIGHT);await frames(2)

const NAMES:={"g1":"基础机组","g2":"高载机组","lab":"研究室"}
const PRICE:={"g1":"100.00","g2":"350.00","lab":"150.00"}
const TAIL:=" · 右键或 Esc 取消"
func want_kind(k:String,why_wide:String,why_compact:String)->String:
	if ui.compact:return "%s %s 金币：%s"%[NAMES[k],PRICE[k],why_compact]
	return "建造%s（%s 金币）：%s%s"%[NAMES[k],PRICE[k],why_wide,TAIL]
func want_cell(k:String,hint:String)->String:
	return hint if ui.compact else "建造%s：%s%s"%[NAMES[k],hint,TAIL]

# One condition at every scale: keyboard choice (no hover), then a keyboard-focused cell.
func condition(cond:String,k:String,why_wide:String,why_compact:String,cells:Array)->void:
	for sc in SCALES:
		await set_scale(1280,720,sc)
		await kb_choose(k)
		check("%s_%s_chosen_by_keyboard"%[cond,stag()],ui.build_kind==k and ui.map.hover_cell==null,[ui.build_kind,focus_name()])
		await line("%s_%s"%[cond,stag()],want_kind(k,why_wide,why_compact))
		for c in cells:
			await kb_cell(c[0],c[1])
			check("%s_%s_kb_%s_focus"%[cond,stag(),c[2]],root.gui_get_focus_owner()==ui.map.cell(c[0],c[1]) and ui.map.hover_cell==null,focus_name())
			await line("%s_%s_kb_%s"%[cond,stag(),c[2]],want_cell(k,c[3]))
		ui.build_btns[k].grab_focus();key(KEY_ESCAPE);await frames(2)
		check("%s_%s_esc_ends_mode"%[cond,stag()],ui.build_kind=="" and not ui.end_mode_btn.visible,ui.build_kind)

func dlg_measure(name:String,w:AcceptDialog)->Dictionary:
	await frames(4)
	var vr:Vector2=ui.get_viewport_rect().size
	var p:Vector2i=w.position;var s:Vector2i=w.size
	var frame:=Rect2(p.x-8,p.y-ui.th.TITLE_H,s.x+16,s.y+ui.th.TITLE_H+8)
	var okr:Rect2=w.get_ok_button().get_global_rect();okr.position+=Vector2(p)
	var d:={"visible":w.visible,"title":w.title,"text":w.dialog_text,"ok_text":w.get_ok_button().text,"size":[s.x,s.y],"pos":[p.x,p.y],"frame":r4(frame),
		"viewport":[vr.x,vr.y],"scale":root.content_scale_factor,"inside_window":Rect2(Vector2.ZERO,vr).grow(0.5).encloses(frame),
		"ok_rect":r4(okr),"ok_inside":Rect2(Vector2.ZERO,vr).grow(0.5).encloses(okr)}
	if w is ConfirmationDialog:
		var cr:Rect2=(w as ConfirmationDialog).get_cancel_button().get_global_rect();cr.position+=Vector2(p)
		d["cancel_rect"]=r4(cr);d["cancel_inside"]=Rect2(Vector2.ZERO,vr).grow(0.5).encloses(cr)
	dlg[name]=d;print("R2DLG ",name," ",JSON.stringify(d))
	await shot("r2_a4_"+name)
	return d
func disk()->Dictionary:
	return {"save":FileAccess.get_sha256(vdir.path_join("save.json")),"revision":int(ui.session.store.revision),"event_id":int(ui.session.state.event_id),
		"ticks":int(ui.game().core.ticks),"state":JSON.stringify(ui.session.state).sha256_text()}

func repair_dialog(name:String,x:int,y:int,title:String,heat_lines:String)->void:
	var before:=disk()
	ui.map.hover_cell=null;click(ui.map.cell(x,y));await frames()
	ui.scroller.ensure_control_visible(ui.detail.repair);ui.side_scroll.ensure_control_visible(ui.detail.repair);await frames()
	click(ui.detail.repair);await frames()
	var d:=await dlg_measure(name,ui.confirmation)
	var txt:String=d.text
	check(name+"_shown",d.visible and d.title==title,[d.visible,d.title])
	check(name+"_heat_lines",txt.substr(txt.find("\n")+1)==heat_lines,[txt,heat_lines])
	check(name+"_buttons_inside_window",d.ok_inside and d.get("cancel_inside",false),[d.ok_rect,d.get("cancel_rect",[]),d.viewport])
	check(name+"_frame_inside_window",d.inside_window,[d.frame,d.viewport])
	if ui.confirmation.visible:click(ui.confirmation.get_cancel_button());await frames()
	var after:=disk()
	check(name+"_cancel_no_effect",not ui.confirmation.visible and after==before,{"before":before,"after":after})
	ui.scroller.scroll_vertical=0;ui.side_scroll.scroll_vertical=0;await frames()

func run()->void:
	await boot(1280,720)
	inj({"game.core.coins":1000000000},func(g):g.core.coins=1000000000)
	click(ui.region.card_btn[0]);await frames()
	build_at("g1",[[0,0],[1,3],[3,3]]);await frames()
	check("setup_buildings",ui.game().core.fields[0].buildings.size()==3 and ui.page_name!="region",[ui.game().core.fields[0].buildings.size(),ui.page_name])
	# Idle reference rects and the idle line at each scale (no mode), page at its top. Whether the
	# mode line is on screen there is recorded only (at 150% the build bar starts under the strip).
	for sc in SCALES:
		await set_scale(1280,720,sc);root.gui_release_focus();ui.scroller.scroll_vertical=0;await park();await frames(2)
		idle[stag()]=rects_now()
		await line("idle_"+stag(),"选择建筑类型后点击空格建造；点击设备查看详情",false,false)
	# ---- A5: five conditions ----
	await condition("g1_ok","g1","选择一个空格","选择一个空格",[[1,1,"B2","B2 · 建造基础机组 100.00 金币"]])
	await condition("lab_unexpanded","lab","先扩建场地A，再建研究室","先扩建场地A，再建研究室",[[1,1,"B2","B2 · 先扩建场地A，再建研究室"]])
	await condition("g2_no_tech","g2","需先研究高载机组科技","需先研究高载机组科技",[[1,1,"B2","B2 · 需先研究高载机组科技"]])
	inj({"game.core.coins":0},func(g):g.core.coins=0)
	await condition("g1_no_coins","g1","金币不足","金币不足",[[1,1,"B2","B2 · 金币不足（需 100.00）"]])
	inj({"game.core.coins":1000000000},func(g):g.core.coins=1000000000)
	inj({"fill":"cooler on every empty cell of columns A-D of field A (ids from next_id)"},fx_fill)
	await condition("left_full_unexpanded","g1","需先扩建场地A（300.00 金币）","需先扩建场地A",
		[[1,1,"B2","B2 · 此格已有设备，结束建造后可查看"],[4,1,"E2","E2 · 需先扩建场地A（300.00 金币）"]])
	# Without hover or focus, the expansion price is on the map's 需扩建 tag (page at its top).
	for sc in SCALES:
		await set_scale(1280,720,sc);ui.scroller.scroll_vertical=0;await frames(2)
		var tags:Array=ui.map.tags();var vp:Rect2=ui.scroller.get_global_rect()
		var t:Dictionary=tags[0] if not tags.is_empty() else {}
		var tr:Rect2=ui.map.get_global_transform()*Rect2(t.get("rect",Rect2()))
		check("expand_tag_price_%s"%stag(),tags.size()==1 and Array(t.lines)==["需扩建","300.00 金币"] and vp.encloses(tr),[t,r4(tr),r4(vp)])
	# ---- A2 items kept at every scale: occupied hover + click flash, move mode ----
	inj({"undo_fill":"remove the coolers again"},fx_undo_fill)
	for sc in SCALES:
		await set_scale(1280,720,sc)
		await kb_choose("g1")
		move_to(ui.map.cell(1,3));await frames(2)
		await line("occupied_hover_%s"%stag(),want_cell("g1","B4 · 此格已有设备，结束建造后可查看"))
		click(ui.map.cell(1,3));await frames(2)
		var fl:=await line("occupied_click_flash_%s"%stag(),"B4 · 此格已有设备，结束建造后可查看")
		check("occupied_click_flash_%s_danger"%stag(),fl.variation=="DangerTitle" and fl.font_px==14,[fl.variation,fl.font_px])
		ui.flash_text="";click(ui.end_mode_btn);await frames(2)
		check("end_button_ends_mode_%s"%stag(),ui.build_kind=="" and not ui.end_mode_btn.visible,ui.build_kind)
		await park()
		click(ui.map.cell(1,3));await frames()
		var mid:int=ui.selected
		ui.scroller.ensure_control_visible(ui.detail.move);ui.side_scroll.ensure_control_visible(ui.detail.move);await frames()
		click(ui.detail.move);await frames()
		check("move_started_%s"%stag(),mid>=0 and ui.move_id==mid,[ui.move_id,mid])
		# The move button sits in the detail card, below the build bar on compact layouts. First the
		# page top (whole map in view; mode-row visibility there recorded only), then the page
		# scrolled just far enough to show the build bar, where the line is checked and the end
		# button clicked.
		var want_move:="移动 #%d：D4 · 此格已有设备%s"%[mid,"" if ui.compact else TAIL]
		ui.scroller.scroll_vertical=0;await frames()
		move_to(ui.map.cell(3,3));await frames(2)
		await line("move_occupied_%s_page_top"%stag(),want_move,true,false)
		ui.scroller.ensure_control_visible(ui.build_bar);await frames(2)
		move_to(ui.map.cell(3,3));await frames(2)
		await line("move_occupied_%s"%stag(),want_move)
		click(ui.end_mode_btn);await frames(2)
		check("end_button_cancels_move_%s"%stag(),ui.move_id<0,ui.move_id)
	# ---- A4: repair dialogs ----
	inj({"a4_layout":"field A replaced: g2 running 65.0 + cooler (A1,B1); g2 paused 65.0 + cooler (D1,D2); g2 running 65.0 no cooler (A3); heat_broken g2 72.0 + cooler (B4,C4); heat_broken g2 72.0 no cooler (A4); tech g2 added"},fx_a4_layout)
	check("a4_fixture_valid",Recovery.valid(ui.game()) and not ui.session.halted,ui.session.message)
	var nxt:Dictionary=Base.step(ui.game().core)
	var rule:={}
	for p in [[0,0],[3,0],[0,2],[1,3],[0,3]]:
		rule[View.coord(p[0],p[1])]=[int(View.building_at(ui.game(),0,p[0],p[1]).heat),int(View.building_at({"core":nxt},0,p[0],p[1]).heat)]
	print("R2RULE ",JSON.stringify(rule))
	check("a4_rule_next_tick",rule=={"A1":[65000,69000],"D1":[65000,55000],"A3":[65000,79000],"B4":[72000,62000],"A4":[72000,72000]},rule)
	var t65:="当前温度 65.0，高于超温线 60。\n";var t72:="当前温度 72.0，高于超温线 60。\n"
	var no_cool:="无相邻散热，温度不会下降，修好后仍会损耗直至热损坏。\n建议先在上下左右相邻格建散热单元，降到 60 或以下再维修。"
	var falling:="相邻散热正在降温，建议降到 60 或以下再维修。"
	for sc in SCALES:
		await set_scale(1280,720,sc)
		await repair_dialog("normal_running_g2_one_cooler_"+stag(),0,0,"确认付费维修",t65+"仍在发电，相邻散热不足以降温。\n建议先暂停发电，降到 60 或以下再维修。")
		await repair_dialog("normal_paused_g2_one_cooler_"+stag(),3,0,"确认付费维修",t65+falling)
		await repair_dialog("normal_running_g2_no_cooler_"+stag(),0,2,"确认付费维修",t65+no_cool)
		await repair_dialog("heat_broken_one_cooler_"+stag(),1,3,"确认热损坏维修",t72+falling)
		await repair_dialog("heat_broken_no_cooler_"+stag(),0,3,"确认热损坏维修",t72+no_cool)
	await set_scale(1280,720,1.0)
	finish("R2-A4A5",{"a5":a5,"dialogs":dlg,"idle_rects":idle,"a4_rule":rule})
