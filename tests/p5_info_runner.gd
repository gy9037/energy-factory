extends SceneTree
# P5 info-layer checks (PM triage research/2026-10-14-user-playtest-feedback-triage.md §3: U-10,
# U-04, U-09, U-07, U-08, U-03), run headless against a fresh --verification-dir. Drives the real
# p5.tscn; levels, prices and refusals are the real rules' answers read back from the session, and
# the rated figures are measured with p1_model.step on small cores. Fixtures are marked where they
# are applied: a synthetic wallet / research balance (checkpointed, as in the other P5 runners) and
# in-memory display fixtures (coins short, bankrupt flag, a tech removed) that are put back before
# anything is saved. The save lock is a real failed write (configure_failure) and a real retry.
# Layout figures here are headless; the windowed layout runner and 125/150% screenshots are separate.
# Writes p5-info-report.json into --verification-dir.
const View=preload("res://src/p5_view.gd")
const Base=preload("res://src/p1_model.gd")
const Recovery=preload("res://src/p2_model.gd")
const Growth=preload("res://src/p4_model.gd")
var ui
var failures:=0
var report:={"fixtures":"synthetic coins/research (checkpointed); in-memory coins-short, bankrupt, tech-removed display fixtures restored before any save; save lock via configure_failure(write) + real retry; upgrade presses with the runner clock held (no tick between read and press)"}
var fits:={}

# Expected texts written out from the PM wording (not read from p5_view.gd). Rated figures are
# per device per second, this field's type level applied; [level 0, level 1].
const SPEC:={
	"g1":["额定（每台）：发电 10/秒 · 产热 4/秒","额定（每台）：发电 12.5/秒 · 产热 5/秒"],
	"g2":["额定（每台）：发电 30/秒 · 产热 14/秒","额定（每台）：发电 37.5/秒 · 产热 17.5/秒"],
	"cooler":["额定散热 10/秒（每台）：按相邻机组当前热量比例分配，用不完的再分给仍有热量的相邻机组；机组只靠相邻散热单元降温",
		"额定散热 12.5/秒（每台）：按相邻机组当前热量比例分配，用不完的再分给仍有热量的相邻机组；机组只靠相邻散热单元降温"],
	"seller":["额定（每台）：有电时最多售电 20/秒，每单位 0.10 金币（最多 2.00 金币/秒）","额定（每台）：有电时最多售电 25/秒，每单位 0.10 金币（最多 2.50 金币/秒）"],
	"lab":["额定（每台）：有电时最多用电 2/秒，每单位得 0.10 研究点（最多 0.20/秒）","额定（每台）：有电时最多用电 2.5/秒，每单位得 0.10 研究点（最多 0.25/秒）"],
	"battery":["本柜额定：容量 600 · 充电、放电各最多 10/秒","本柜额定：容量 750 · 充电、放电各最多 12.5/秒"]}
# The same figures in model units, as p1_model.step must produce them (battery: capacity, charge, discharge).
const MEASURED:={"g1":[[10000,4000],[12500,5000]],"g2":[[30000,14000],[37500,17500]],"cooler":[[10000],[12500]],
	"seller":[[20000],[25000]],"lab":[[2000],[2500]],"battery":[[600000,10000,10000],[750000,12500,12500]]}
const EFFECT:={"g1":"发电和产热","g2":"发电和产热","cooler":"散热量","seller":"售电吞吐（电价不变）","battery":"容量和充放电速率","lab":"用电上限"}
const ROLE:="满足售电和科研后，余电自动存入；发电不足时自动放电，仍按本场地优先级分配，可缓冲停机维修。容量和充放速率有限，充满后的余电仍会浪费。储能本身不产生电能。"
# Device positions (real builds): A has two g1 (one upgrade covers both), a cooler shared by g1+g2,
# two batteries (field totals); B has an exclusive cooler and a g2 without one.
const LAYOUT_A:=[["g1",0,0],["cooler",1,0],["g2",2,0],["g1",5,1],["seller",0,3],["battery",1,3],["lab",2,3],["battery",3,3]]
const LAYOUT_B:=[["g1",0,0],["cooler",1,0],["g2",4,0],["seller",0,5],["battery",1,5],["lab",5,5]]

func check(ok:bool,label:String,extra=null)->void:
	print("PASS " if ok else "FAIL ",label,"" if extra==null else " "+str(extra))
	report[label]=ok if extra==null else {"ok":ok,"detail":extra}
	if not ok:failures+=1

func _init()->void:call_deferred("run")
func g()->Dictionary:return ui.session.state.game
func snapshot()->String:
	var f:=FileAccess.open(ui.session.store.path_for("save.json"),FileAccess.READ)
	var bytes:=f.get_buffer(f.get_length()) if f else PackedByteArray()
	return "%s|%d|%d|%s"%[JSON.stringify(ui.session.state),ui.session.store.revision,ui.session.store.anchor,bytes.hex_encode().sha256_text()]
func cmd(c:Dictionary)->void:
	ui.send(c)
	if ui.flash_text!="":print("CMD_REJECTED ",c," ",ui.flash_text);failures+=1;ui.flash_text=""
func redraw()->void:ui.sig="";ui.refresh()
func pos(fi:int,kind:String)->Array:
	for p in (LAYOUT_A if fi==0 else LAYOUT_B):if p[0]==kind:return [p[1],p[2]]
	return []
func show(fi:int,x:int,y:int)->void:
	if ui.page_name!="field" or ui.field!=fi:ui.enter_field(fi)
	ui.cancel_mode();ui.activate_cell(x,y)
func card()->Dictionary:
	var d:Dictionary=ui.detail
	return {"name":d.name.text,"spec":d.spec.text,"cool":d.cool.text if d.cool.visible else "","level":d.level.text,
		"up":d.upgrade.text,"up_off":d.upgrade.disabled,"up_tip":d.upgrade.tooltip_text}
func price(k:String)->int:return int(Base.COST[k])*2
func btn_ready(k:String)->String:return "本场地同类升级（%s 金币）"%View.money(price(k))
func btn_done(k:String)->String:return "本场地%s类型：已升级"%View.NAMES[k]
func btn_short(k:String)->String:return "同类升级（需 %s 金币）"%View.money(price(k))
func level0(fi:int,k:String)->String:
	return "同类等级 0：升级作用于本场地全部%s（含以后新建），%s提升 25%%；%s不变%s"%[View.NAMES[k],EFFECT[k],View.field_name(1-fi),"；不恢复耐久" if k in ["g1","g2"] else ""]
func level1(fi:int,k:String)->String:
	return "同类等级 1：本场地全部%s（含以后新建）%s已提升 25%%；%s不受影响"%[View.NAMES[k],EFFECT[k],View.field_name(1-fi)]
func prereq_lines()->Array:return Array(ui.ops.prereq.text.split("\n"))

# A small core holding only `blds` on field A, the type level of `kind` set to `lv`.
func core_with(lv:int,kind:String,blds:Array)->Dictionary:
	var c:=Base.initial();var f:Dictionary=c.fields[0];var id:=1
	if lv==1:f.levels[kind]=1
	for b in blds:
		f.buildings.append({"id":id,"kind":b[0],"x":b[1],"y":b[2],"heat":b[3] if b.size()>3 else 0,"durability":300,"paused":false,"damage":"none"});id+=1
	c.next_id=id
	return c

# One real p1_model.step per figure.
func measure(kind:String,lv:int)->Dictionary:
	match kind:
		"g1","g2":
			var s:=Base.step(core_with(lv,kind,[[kind,0,0]]))
			return {"fig":[int(s.fields[0].flow.produced),int(s.fields[0].buildings[0].heat)]}
		"cooler":
			var s:=Base.step(core_with(lv,kind,[["g1",0,0,50000],["cooler",1,0]]))
			return {"fig":[54000-int(s.fields[0].buildings[0].heat)]}
		"seller":
			var c:=core_with(lv,kind,[["g2",0,0],["seller",1,0]]);var s:=Base.step(c)
			return {"fig":[int(s.fields[0].flow.sold)],"gain":int(s.coins)-int(c.coins)}
		"lab":
			var c:=core_with(lv,kind,[["g1",0,0],["lab",1,0]]);var s:=Base.step(c)
			return {"fig":[int(s.fields[0].flow.researched)],"gain":int(s.research)-int(c.research)}
		"battery":
			var c:=core_with(lv,kind,[["g2",0,0],["battery",1,0]]);var s:=Base.step(c)
			var d:=core_with(lv,kind,[["g2",0,0],["battery",1,0],["seller",2,0]]);d.fields[0].buildings[0].paused=true
			d.fields[0].stored=Base.capacity(d.fields[0])
			var t:=Base.step(d)
			return {"fig":[Base.capacity(c.fields[0]),int(s.fields[0].flow.charged),int(t.fields[0].flow.discharged)]}
	return {}

# U-08: for every item not yet done, "listed in the prerequisites" must equal "the real rule
# refuses it now"; a listed item's button is disabled and its tooltip repeats its line.
func prereq_consistency()->Dictionary:
	var gg:=g();var out:={};var lines:=prereq_lines()
	for k in ["auto","g2","battery","field_b","offline"]:
		var done:bool
		match k:
			"auto":done=gg.expired.has("auto_unlocked")
			"g2","battery":done=k in gg.core.tech
			"field_b":done=bool(gg.eligible_b)
			"offline":done=int(ui.session.state.cap)==86400
		if done:continue
		var c:Dictionary={"action":"research","kind":k} if k!="offline" else {"action":"offline_research"}
		var line:="";var head:String=View.TECH_NAMES[k]+"："
		for l in lines:if String(l).begins_with(head):line=String(l).trim_prefix(head)
		var b:Button=ui.ops["tech_"+k] if k!="offline" else ui.ops.offline
		var refused:bool=not ui.dry(c).ok
		out[k]={"listed":line!="","refused":refused,"ok":(line!="")==refused and (line=="" or (b.disabled and b.tooltip_text==line))}
	return out
func consistent(r:Dictionary)->bool:
	for k in r:if not r[k].ok:return false
	return true

# Headless side-column fit at the current window (A spec: no scrolling at 1280x720).
func fit(name:String)->void:
	for i in range(3):await process_frame
	redraw()
	for i in range(3):await process_frame
	var need:float=ui.side.get_combined_minimum_size().y;var have:float=ui.side_scroll.size.y
	fits[name]={"need":need,"have":have,"compact":ui.compact,"ok":need<=have+0.5 and not ui.compact}

# U-03 header geometry: each value right after its own name, the two groups 24 apart.
func header_geo()->Dictionary:
	var cv:Label=ui.coins_label;var rv:Label=ui.research_label;var cn:Label=cv.get_parent().get_child(0);var rn:Label=rv.get_parent().get_child(0)
	var w:=func(l:Label)->float:return l.get_theme_font("font").get_string_size(View.money(Base.LIMIT),HORIZONTAL_ALIGNMENT_LEFT,-1,l.get_theme_font_size("font_size")).x
	var cr:=cv.get_global_rect();var rr:=rv.get_global_rect();var cnr:=cn.get_global_rect();var rnr:=rn.get_global_rect();var rd:Rect2=ui.round_label.get_global_rect()
	var geo:={"names":[cn.text,rn.text],"separate":cv.get_parent()!=rv.get_parent(),"name_to_value":[cr.position.x-cnr.end.x,rr.position.x-rnr.end.x],
		"group_gap":rnr.position.x-cr.end.x,"left":[cv.horizontal_alignment==HORIZONTAL_ALIGNMENT_LEFT,rv.horizontal_alignment==HORIZONTAL_ALIGNMENT_LEFT],
		"limit_fits":[cr.size.x>=w.call(cv),rr.size.x>=w.call(rv)],"before_round":rr.end.x<=rd.position.x+0.5}
	geo["ok"]=geo.names==["金币","研究点"] and geo.separate and absf(geo.name_to_value[0]-4)<=0.5 and absf(geo.name_to_value[1]-4)<=0.5 and geo.group_gap>=23.5 \
		and geo.left==[true,true] and geo.limit_fits==[true,true] and geo.before_round
	return geo

# 125/150%: the upgrade button keeps its whole text and stays inside the side column; the rated,
# cooling and scope lines wrap inside it with every line shown.
func readable()->Dictionary:
	var sv:Rect2=ui.side_scroll.get_global_rect();var vp:Rect2=ui.get_viewport_rect();var out:={}
	var b:Button=ui.detail.upgrade;var r:=b.get_global_rect()
	out["upgrade"]=[b.text,b.size.x+0.5>=b.get_combined_minimum_size().x and r.position.x>=sv.position.x-0.5 and r.end.x<=minf(sv.end.x,vp.end.x)+0.5]
	for k in ["spec","cool","level"]:
		var l:Label=ui.detail[k]
		if not l.visible:continue
		var lr:=l.get_global_rect()
		out[k]=[l.get_line_count(),lr.position.x>=sv.position.x-0.5 and lr.end.x<=minf(sv.end.x,vp.end.x)+0.5 and l.get_visible_line_count()>=l.get_line_count()]
	var ok:=true
	for k in out:ok=ok and out[k][1]
	out["ok"]=ok
	return out

func at_scale(s:float)->void:
	root.content_scale_factor=s
	for i in range(3):await process_frame
	redraw()
	for i in range(3):await process_frame

func run()->void:
	root.size=Vector2i(1280,720)
	ui=load("res://p5.tscn").instantiate();root.add_child(ui)
	await process_frame
	ui.set_process(false)
	check(not ui.session.halted and int(g().core.ticks)==0 and int(g().core.coins)==500000 and int(g().core.research)==0,"fresh_verification_dir")

	# 1. U-04 rated figures vs the real step (model only).
	var meas:={};var rated_ok:=true;var spec_ok:=true
	for k in Base.TYPES:
		meas[k]=[measure(k,0),measure(k,1)]
		for lv in [0,1]:
			rated_ok=rated_ok and meas[k][lv].fig==MEASURED[k][lv]
			spec_ok=spec_ok and View.spec_text({"levels":{k:lv}},k)==SPEC[k][lv]
		for i in range(View.RATED[k].size()):rated_ok=rated_ok and int(View.RATED[k][i])==int(MEASURED[k][0][i])
		rated_ok=rated_ok and View.upgrade_percent(k)==25 and int(MEASURED[k][1][0])*4==int(MEASURED[k][0][0])*5
	rated_ok=rated_ok and int(View.RATED.battery[1])==int(MEASURED.battery[0][2])
	var units_ok:bool=meas.seller[0].gain*View.PER_UNIT==meas.seller[0].fig[0] and meas.seller[1].gain*View.PER_UNIT==meas.seller[1].fig[0] \
		and meas.lab[0].gain*View.PER_UNIT==meas.lab[0].fig[0] and meas.lab[1].gain*View.PER_UNIT==meas.lab[1].fig[0]
	check(rated_ok and units_ok,"u04_rated_figures_match_model_step",meas)
	check(spec_ok,"u04_spec_text_levels_0_1")
	var share:=Base.cooling({1:30000,2:10000},[{"id":9,"capacity":10000,"targets":[1,2]}])
	check(int(share[1])==7500 and int(share[2])==2500,"u07_shared_cooler_split_by_heat_model",share)
	check(View.BATTERY_ROLE==ROLE,"u09_battery_role_text_pm_wording")

	# 2. Early game, field A, ops page: U-08 stage "fresh" (RP 0, nothing researched).
	ui.enter_field(0);ui.set_side_page("ops");redraw()
	var stage_a:=["自动维护：研究点 0/60 · 下一步：还差 60 研究点",
		"高载机组：未研究 自动维护 · 研究点 0/80 · 下一步：先研究自动维护",
		"储能柜：未研究 自动维护 · 研究点 0/40 · 下一步：先研究自动维护",
		"场地B：未完成 扩建场地A · 未研究 高载机组、储能柜 · 研究点 0/240 · 下一步：先扩建场地A",
		"离线上限：未完成 启用场地B · 研究点 0/100 · 下一步：先研究并启用场地B"]
	var cons:=prereq_consistency()
	check(prereq_lines()==stage_a and consistent(cons),"u08_fresh_rp_and_qualifications",{"lines":prereq_lines(),"consistency":cons})
	await fit("early-ops")
	report["u03_header_100%"]=header_geo()
	check(report["u03_header_100%"].ok,"u03_header_groups_1280x720",report["u03_header_100%"])

	# 3. U-04 build preview (nothing built yet): rated figures at this field's level, before placing.
	# Choosing a type from the ops page opens the device page, where the preview sits on top;
	# switching back to ops while building hides the preview so research stays in view.
	var snap:=snapshot();var prev:={};var prev_ok:=true
	for k in Base.TYPES:
		ui.set_side_page("ops");ui.choose_build(k)
		var want:String=SPEC[k][0]+"\n本场地同类等级 0（未升级）"+("\n"+ROLE if k=="battery" else "")
		prev[k]=[ui.side_page,ui.build_card.visible,ui.build_title.text,ui.build_text.text]
		prev_ok=prev_ok and ui.side_page=="device" and ui.build_card.visible and ui.build_title.text=="建造预览：%s（%s 金币）"%[View.NAMES[k],View.money(int(Base.COST[k]))] and ui.build_text.text==want
		if k=="battery":
			await fit("early-build-battery-device")
			ui.set_side_page("ops")
			prev["battery_then_ops_page"]=[ui.build_kind,ui.build_card.visible]
			prev_ok=prev_ok and ui.build_kind=="battery" and not ui.build_card.visible
			await fit("early-build-battery-ops")
	ui.cancel_mode();ui.set_side_page("ops")
	check(prev_ok and not ui.build_card.visible and snapshot()==snap,"u04_build_preview_level0_no_side_effect",prev)

	# 4. U-08 stages through real research commands (fixture: research / coins balances).
	g().core.research=1000000;ui.session.checkpoint();redraw()   # synthetic: 1000 RP
	var stage_b:=["高载机组：未研究 自动维护 · 下一步：先研究自动维护","储能柜：未研究 自动维护 · 下一步：先研究自动维护",
		"场地B：未完成 扩建场地A · 未研究 高载机组、储能柜 · 下一步：先扩建场地A","离线上限：未完成 启用场地B · 下一步：先研究并启用场地B"]
	cons=prereq_consistency()
	check(prereq_lines()==stage_b and consistent(cons),"u08_qualifications_only",{"lines":prereq_lines(),"consistency":cons})
	cmd({"action":"research","kind":"auto"})
	g().core.research=50000;ui.session.checkpoint();redraw()   # synthetic: 50 RP
	var stage_c:=["高载机组：研究点 50/80 · 下一步：还差 30 研究点",
		"场地B：未完成 扩建场地A · 未研究 高载机组、储能柜 · 研究点 50/240 · 下一步：先扩建场地A",
		"离线上限：未完成 启用场地B · 研究点 50/100 · 下一步：先研究并启用场地B"]
	cons=prereq_consistency()
	check(prereq_lines()==stage_c and consistent(cons) and not ui.ops.tech_battery.disabled,"u08_rp_only_and_several_missing",{"lines":prereq_lines(),"consistency":cons})
	# Bankrupt (in-memory display fixture): it comes first; the buttons keep the rule's refusal.
	snap=snapshot()
	g().bankrupt=true;redraw()
	var bk:=[prereq_lines(),ui.ops.tech_battery.disabled,ui.ops.tech_battery.tooltip_text]
	g().bankrupt=false;redraw()
	check(bk[0]==["本轮已破产：确认重开前不能研究（研究点和已研究科技保留）"]+stage_c and bk[1] and bk[2]=="本轮已破产，请确认重开" and snapshot()==snap,"u08_bankrupt_first",bk)
	# Save lock (real failed write, then a real retry).
	var s=ui.session
	s.configure_failure("write");ui.save_now();redraw()
	var lk:=[s.halted,prereq_lines(),ui.ops.tech_battery.disabled,ui.ops.tech_battery.tooltip_text,ui.lock_text()]
	s.configure_failure("");s.retry(maxi(ui.wall(),s.boundary_ms),s.last_mono);ui.refresh()
	while not s.settlement.is_empty():s.pump_settlement();ui.refresh()
	redraw()
	check(lk[0] and lk[1]==[lk[4]]+stage_c and lk[2] and lk[3]==lk[4] and not s.halted and prereq_lines()==stage_c,"u08_save_lock_first",lk)
	g().core.research=2000000;g().core.coins=Base.LIMIT/2;ui.session.checkpoint();redraw()   # synthetic: 2000 RP, 500,000,000.00 coins
	cmd({"action":"research","kind":"g2"});cmd({"action":"research","kind":"battery"});cmd({"action":"expand"})
	cons=prereq_consistency()
	check(prereq_lines()==["离线上限：未完成 启用场地B · 下一步：先研究并启用场地B"] and consistent(cons),"u08_offline_needs_b",{"lines":prereq_lines(),"consistency":cons})
	cmd({"action":"research","kind":"field_b"})
	cons=prereq_consistency()
	check(prereq_lines()==["离线上限：未启用 场地B（已研究） · 下一步：在区域选择启用场地B（600.00 金币）"] and consistent(cons),"u08_qualified_not_activated",{"lines":prereq_lines(),"consistency":cons})
	cmd({"action":"activate"});ui.enter_field(0);ui.set_side_page("ops")
	cons=prereq_consistency()
	check(prereq_lines()==["未研究项目的前置均已满足，可直接研究"] and consistent(cons) and not ui.ops.offline.disabled,"u08_all_met",{"lines":prereq_lines(),"consistency":cons})
	cmd({"action":"offline_research"});cmd({"action":"offline_research"})
	check(prereq_lines()==["科技已全部研究，离线上限已满"] and ui.ops.offline.text=="离线上限 24h（已满）" and int(ui.session.state.cap)==86400,"u08_full",prereq_lines())

	# 5. Real builds on both fields.
	for b in LAYOUT_A:cmd({"action":"build","kind":b[0],"x":b[1],"y":b[2]})
	ui.enter_field(1)
	for b in LAYOUT_B:cmd({"action":"build","kind":b[0],"x":b[1],"y":b[2]})
	ui.enter_field(0);await fit("ops-full")

	# 6. U-07 cooling texts (the same adjacency rule as p1_model.step).
	var cool:={}
	show(0,0,0);cool["A_g1"]=card().cool;show(0,1,0);cool["A_cooler"]=card().cool;show(0,5,1);cool["A_g1_far"]=card().cool
	show(1,0,0);cool["B_g1"]=card().cool;show(1,1,0);cool["B_cooler"]=card().cool;show(1,4,0);cool["B_g2"]=card().cool
	show(1,0,5);cool["B_seller"]=card().cool
	check(cool=={"A_g1":"相邻散热：右侧（2 台共享 10/秒） · 共享时按各机热量比例分配","A_cooler":"为相邻机组散热：左侧、右侧（2 台共享本台）",
		"A_g1_far":"相邻散热：无（散热单元需上下左右相邻）","B_g1":"相邻散热：右侧（独享 10/秒）","B_cooler":"为相邻机组散热：左侧（独享本台）",
		"B_g2":"相邻散热：无（散热单元需上下左右相邻）","B_seller":""},"u07_cooling_shared_or_exclusive",cool)

	# 7. U-10 level 0 on both fields, then every refusal reason.
	var l0:={};var l0_ok:=true
	for fi in [0,1]:
		for k in Base.TYPES:
			var p:=pos(fi,k);show(fi,p[0],p[1]);var c:=card()
			l0["%s_%s"%[View.field_name(fi),k]]=c
			l0_ok=l0_ok and c.spec.split("\n")[0]==SPEC[k][0] and c.up==btn_ready(k) and not c.up_off and c.up_tip=="" and c.level==level0(fi,k) and ui.upgrade_price(k)==price(k)
			await fit("device-%s-%s-lv0"%[View.field_name(fi),k])
	check(l0_ok,"u10_level0_text_scope_price_both_fields",l0)
	show(0,0,0);snap=snapshot();var coins:int=int(g().core.coins);var why:={}
	g().core.coins=price("g1")-10000;redraw()   # in-memory: 10.00 short
	why["short"]=card();why["short_dry"]=ui.reason_text(ui.dry({"action":"upgrade","kind":"g1"}).reason,{"action":"upgrade","kind":"g1"})
	g().bankrupt=true;redraw()   # in-memory: bankrupt (and still short)
	why["bankrupt"]=card();why["bankrupt_dry"]=ui.dry({"action":"upgrade","kind":"g1"}).reason
	g().bankrupt=false;g().core.coins=coins
	var keep:Array=g().core.tech.duplicate();g().core.tech.erase("g2")   # in-memory: 高载 tech removed
	var p2:=pos(0,"g2");show(0,p2[0],p2[1])
	why["tech"]=card();why["tech_dry"]=ui.reason_text(ui.dry({"action":"upgrade","kind":"g2"}).reason,{"action":"upgrade","kind":"g2"})
	g().core.coins=0;redraw()   # in-memory: no coins either
	why["tech_short"]=card();why["tech_short_dry"]=ui.reason_text(ui.dry({"action":"upgrade","kind":"g2"}).reason,{"action":"upgrade","kind":"g2"})
	g().core.coins=coins;g().core.tech=keep;redraw()
	why["restored"]=snapshot()==snap
	var short_tip:="金币不足（需 200.00，还差 10.00）"
	check(why.short.up==btn_short("g1") and why.short.up_off and why.short.up_tip==short_tip and why.short_dry==short_tip and why.short.level==level0(0,"g1")+"\n当前不可升级："+short_tip,"u10_reason_coins_short_with_gap",why.short)
	check(why.bankrupt.up_off and why.bankrupt.up_tip=="本轮已破产，请确认重开" and why.bankrupt_dry==why.bankrupt.up_tip,"u10_reason_bankrupt_first",why.bankrupt)
	check(why.tech.up==btn_ready("g2") and why.tech.up_off and why.tech.up_tip=="需先研究高载机组科技" and why.tech_dry==why.tech.up_tip,"u10_reason_missing_tech",why.tech)
	check(why.tech_short.up==btn_short("g2") and why.tech_short.up_tip=="金币不足（需 700.00，还差 700.00）；需先研究高载机组科技" and why.tech_short_dry==why.tech_short.up_tip,"u10_reason_missing_tech_and_coins",why.tech_short)
	check(why.restored,"u10_in_memory_fixtures_restored")
	# B inactive: the B page is left as soon as B is inactive, so this is checked on the rule and
	# the reason function (copies; the live state is not touched).
	show(1,0,0)
	var gc:Dictionary=g().duplicate(true);gc.active_b=false
	var sc:Dictionary=ui.session.state.duplicate(true);sc.game.active_b=false
	var rb:Dictionary=Growth.command(sc,{"action":"upgrade","kind":"g1","field":1})
	var wb:String=ui.upgrade_why(gc,gc.core.fields[1],"g1",ui.upgrade_price("g1"))
	check(wb=="场地B未启用" and not rb.ok and rb.reason=="场地B未启用" and ui.reason_text(rb.reason,{"action":"upgrade","kind":"g1"})==wb,"u10_reason_b_inactive",[wb,rb.get("reason","")])
	# Save lock on the device page (real failed write, real retry).
	show(0,0,0)
	s.configure_failure("write");ui.save_now();redraw()
	var lock_card:=card();var lt:String=ui.lock_text()
	s.configure_failure("");s.retry(maxi(ui.wall(),s.boundary_ms),s.last_mono);ui.refresh()
	while not s.settlement.is_empty():s.pump_settlement();ui.refresh()
	redraw()
	check(lock_card.up==btn_ready("g1") and lock_card.up_off and lock_card.up_tip==lt and lock_card.level==level0(0,"g1")+"\n当前不可升级："+lt and not s.halted and not card().up_off,"u10_reason_save_lock",lock_card)

	# 8. Viewing never changes the state or the save: every device on both fields, both pages,
	# every build preview, cancel.
	snap=snapshot()
	for fi in [0,1]:
		for b in (LAYOUT_A if fi==0 else LAYOUT_B):
			show(fi,b[1],b[2]);ui.set_side_page("ops");ui.set_side_page("device")
		for k in Base.TYPES:ui.choose_build(k)
		ui.cancel_mode()
	check(snapshot()==snap,"view_and_page_switch_no_state_or_save_change")

	# 9. 125% / 150%: readable upgrade texts and scope lines (headless geometry).
	var rd:={}
	for sc2 in [1.0,1.25,1.5]:
		await at_scale(sc2)
		show(0,0,0);await at_scale(sc2);rd["%d%%_ready"%int(sc2*100)]=readable()
		g().core.coins=price("g1")-10000;await at_scale(sc2);rd["%d%%_short"%int(sc2*100)]=readable()   # in-memory: 10.00 short
		g().core.coins=coins;redraw()
		var bp:=pos(0,"battery");show(0,bp[0],bp[1]);await at_scale(sc2);rd["%d%%_battery"%int(sc2*100)]=readable()
		report["u03_header_%d%%"%int(sc2*100)]=header_geo()
	await at_scale(1.0)
	var rd_ok:=true
	for k in rd:rd_ok=rd_ok and rd[k].ok
	check(rd_ok,"u10_u04_readable_100_125_150",rd)
	check(report["u03_header_125%"].ok and report["u03_header_150%"].ok,"u03_header_groups_125_150",[report["u03_header_125%"],report["u03_header_150%"]])

	# 10. U-09 battery: this battery's rating, the field's totals, the role; after a real tick the
	# totals follow the field's flow and the rated line does not move.
	var bpos:=pos(0,"battery");show(0,bpos[0],bpos[1])
	var before_tick:=card()
	ui.session.advance(ui.session.last_mono+1000);ui.refresh();redraw()
	var after_tick:=card();var fa:Dictionary=g().core.fields[0];var fl:Dictionary=fa.flow
	var lines:PackedStringArray=String(after_tick.spec).split("\n")
	var head:="本场地储能（2 柜合计）：已存 %s / 1200 · 上一秒"%View.num(int(fa.stored))
	var flow_ok:bool=(int(fl.charged)==0 or lines[1].contains("充电 %s/秒"%View.num(int(fl.charged)))) and (int(fl.discharged)==0 or lines[1].contains("放电 %s/秒"%View.num(int(fl.discharged)))) \
		and (int(fl.wasted)==0 or lines[1].contains("余电浪费 %s/秒"%View.num(int(fl.wasted))))
	check(lines.size()==3 and lines[0]==SPEC.battery[0] and lines[1].begins_with(head) and flow_ok and lines[2]==ROLE and after_tick.spec.count("本柜")==1
		and before_tick.spec.split("\n")[0]==lines[0] and Base.capacity(fa)==1200000,"u09_battery_rating_field_totals_role",{"before":before_tick.spec,"after":after_tick.spec,"flow":fl,"stored":fa.stored})
	var sp:String=after_tick.spec;ui.session.advance(ui.session.last_mono+1000);ui.refresh();redraw()
	check(card().spec.split("\n")[0]==sp.split("\n")[0],"u04_rated_line_constant_across_ticks")

	# 11. U-10 upgrades through the real button. A first: level, coins, durability, both g1 on A,
	# B unchanged; then the A previews; then B; then a later g1 on A.
	var ups:={};var up_ok:=true
	for fi in [0,1]:
		for k in Base.TYPES:
			var p:=pos(fi,k);show(fi,p[0],p[1])
			var b0:Dictionary=View.building_at(g(),fi,p[0],p[1]);var id:int=int(b0.id);var dur:int=int(b0.durability)
			var c0:int=int(g().core.coins);var t0:int=int(g().core.ticks);var other:int=int(g().core.fields[1-fi].levels.get(k,0))
			ui.session.last_mono=Time.get_ticks_msec()+60000   # runner clock held: no tick between read and press
			ui.detail.upgrade.pressed.emit();redraw()
			var c:=card();var b1:Dictionary=View.find(g(),fi,id)
			var row:={"flash":ui.flash_text,"level":int(g().core.fields[fi].levels.get(k,0)),"other_level":int(g().core.fields[1-fi].levels.get(k,0)),
				"coins_paid":c0-int(g().core.coins),"ticks":int(g().core.ticks)-t0,"durability":[dur,int(b1.durability)],"card":c}
			ups["%s_%s"%[View.field_name(fi),k]]=row
			up_ok=up_ok and row.flash=="" and row.level==1 and row.other_level==other and row.coins_paid==price(k) and row.ticks==0 and dur==int(b1.durability) \
				and c.spec.split("\n")[0]==SPEC[k][1] and c.up==btn_done(k) and c.up_off and c.up_tip=="本场地%s已是等级 1，每个场地每类只能升级一次"%View.NAMES[k] and c.level==level1(fi,k)
			await fit("device-%s-%s-lv1"%[View.field_name(fi),k])
		if fi==0:
			show(0,5,1);ups["A_second_g1"]=card()
			up_ok=up_ok and ups.A_second_g1.spec==SPEC.g1[1] and ups.A_second_g1.level==level1(0,"g1")
			var still:={}
			for k in Base.TYPES:
				var p:=pos(1,k);show(1,p[0],p[1]);var c:=card();still[k]=c
				up_ok=up_ok and c.spec.split("\n")[0]==SPEC[k][0] and c.up==btn_ready(k) and not c.up_off and c.level==level0(1,k)
			ups["B_before_its_upgrades"]=still
			var pv:={};ui.enter_field(0)
			for k in Base.TYPES:
				ui.choose_build(k);pv["A_"+k]=ui.build_text.text
				up_ok=up_ok and ui.build_text.text==SPEC[k][1]+"\n本场地同类等级 1：数值已含 +25%，新建同类同样生效"+("\n"+ROLE if k=="battery" else "")
			ui.cancel_mode();ui.enter_field(1)
			for k in Base.TYPES:
				ui.choose_build(k);pv["B_"+k]=ui.build_text.text
				up_ok=up_ok and ui.build_text.text==SPEC[k][0]+"\n本场地同类等级 0（未升级）"+("\n"+ROLE if k=="battery" else "")
			ui.cancel_mode();ups["previews_after_A"]=pv
	check(up_ok,"u10_upgrade_scope_per_field_kind_real_button",ups)
	ui.enter_field(0);cmd({"action":"build","kind":"g1","x":4,"y":0});show(0,4,0)
	var late:=card()
	check(late.spec==SPEC.g1[1] and late.level==level1(0,"g1") and late.up==btn_done("g1") and late.up_off,"u10_later_build_gets_level",late)
	var bat:=pos(0,"battery");show(0,bat[0],bat[1])
	check(card().spec.split("\n")[1].contains(" / 1500"),"u09_field_capacity_follows_level",card().spec)
	# Longest device-page combination: a level-1 battery selected plus the battery preview. The
	# device page may scroll (P5.md); the preview sits on top and must be fully in view unscrolled.
	var sel_id:int=ui.selected;var snap2:=snapshot()
	ui.choose_build("battery")
	for i in range(3):await process_frame
	redraw()
	for i in range(3):await process_frame
	var wc:={"need":ui.side.get_combined_minimum_size().y,"have":ui.side_scroll.size.y,"scroll":ui.side_scroll.scroll_vertical,
		"preview_in_view":ui.side_scroll.get_global_rect().encloses(ui.build_card.get_global_rect()),"selected_kept":ui.selected==sel_id and sel_id>=0}
	ui.cancel_mode()
	wc["no_state_change"]=snapshot()==snap2
	report["device_selected_battery_lv1_plus_battery_preview"]=wc
	check(wc.preview_in_view and wc.scroll==0 and wc.selected_kept and wc.no_state_change,"u04_preview_in_view_with_longest_selection",wc)
	ui.enter_field(0);ui.set_side_page("ops");await fit("ops-after-upgrades")

	var fit_ok:=true
	for k in fits:fit_ok=fit_ok and fits[k].ok
	check(fit_ok,"side_fits_1280x720_headless",fits)
	var f:=FileAccess.open(ui.session.store.path_for("p5-info-report.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(report,"  ",false));f.close()
	print("P5_INFO_RESULT failures=",failures)
	ui.queue_free();await process_frame
	quit(1 if failures>0 else 0)
