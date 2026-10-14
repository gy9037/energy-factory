extends SceneTree
# INFO-OPS-ALERT (run-20261014T0452Z): the ops page (U-08 prerequisite list, early game) at 1280x720 headless
# with 0, 1, 2 and 3 pinned alerts, through info1.sh against the aa84450 package pck. Records the side column's
# needed vs available height, whether the two research buttons (自动维护, 离线上限) are inside the scroll view,
# and how many px of the prerequisite list are visible.
# Checks of record (FAIL counts): no alert -> the ops page fits (need <= have); every alert state -> both
# research buttons are fully inside the visible side column and the alert card is inside the window.
# Recorded, not failed: with alerts the ops page is taller than the side column and scrolls (P5.md known
# limitation). Fixtures (marked where applied): heat / durability / damage set on real built g1 units, then
# session.checkpoint() into this run's --verification-dir. Builds are real commands (ui.send).
# Writes info-ops-alert-report.json into --verification-dir.
const View=preload("res://src/p5_view.gd")
var ui
var failures:=0
var report:={"fixtures":"real g1 builds via ui.send; heat/durability/damage set directly on those units (fixture) then session.checkpoint()"}
func g()->Dictionary:return ui.session.state.game
func _init()->void:call_deferred("run")
func check(ok:bool,label:String,extra=null)->void:
	print("PASS " if ok else "FAIL ",label,"" if extra==null else " "+str(extra))
	if not ok:failures+=1
func cmd(c:Dictionary)->void:
	ui.send(c)
	if ui.flash_text!="":print("CMD_REJECTED ",c," ",ui.flash_text);failures+=1;ui.flash_text=""
func meas(name:String)->Dictionary:
	for i in range(4):await process_frame
	ui.sig="";ui.refresh()
	for i in range(4):await process_frame
	var sv:Rect2=ui.side_scroll.get_global_rect()
	var pr:Rect2=ui.ops.prereq.get_global_rect()
	var vp:=Rect2(Vector2.ZERO,Vector2(root.size))
	var m:={"need":ui.side.get_combined_minimum_size().y,"have":ui.side_scroll.size.y,"scroll":ui.side_scroll.scroll_vertical,
		"alert":ui.alert_box.visible,"alert_h":ui.alert_box.size.y,
		"alert_in_window":(not ui.alert_box.visible) or vp.encloses(ui.alert_box.get_global_rect()),
		"tech_in_view":sv.encloses(ui.ops.tech_auto.get_global_rect()) and sv.encloses(ui.ops.offline.get_global_rect()),
		"prereq_visible_px":maxf(0,minf(pr.end.y,sv.end.y)-pr.position.y),"prereq_h":pr.size.y,
		"alert_title":ui.alert_title.text,"alert_text":ui.alert_text.text}
	m["fits"]=m.need<=m.have+0.5
	report[name]=m
	print("M ",name," need=",m.need," have=",m.have," scroll=",m.scroll," alert=",m.alert," alert_h=",m.alert_h,
		" tech_in_view=",m.tech_in_view," prereq_visible_px=",m.prereq_visible_px,"/",m.prereq_h)
	print("   alert: ",m.alert_title," | ",String(m.alert_text).replace("\n"," / "))
	return m
func run()->void:
	root.size=Vector2i(1280,720)
	ui=load("res://p5.tscn").instantiate();root.add_child(ui)
	await process_frame
	ui.set_process(false)
	check(not ui.session.halted and int(g().core.ticks)==0,"fresh_verification_dir")
	ui.enter_field(0);ui.set_side_page("ops")
	var m:Dictionary=await meas("no-alert")
	check(not m.alert and m.fits and m.tech_in_view,"ops_fits_without_alert",[m.need,m.have])
	cmd({"action":"build","kind":"g1","x":0,"y":0})
	View.building_at(g(),0,0,0).heat=72000;ui.session.checkpoint()  # fixture: overheat
	m=await meas("one-alert-overheat")
	check(m.alert and m.tech_in_view and m.alert_in_window,"tech_in_view_one_alert",[m.need,m.have])
	cmd({"action":"build","kind":"g1","x":2,"y":0})
	var b:Dictionary=View.building_at(g(),0,2,0);b.durability=0;b.damage="normal_expired";ui.session.checkpoint()  # fixture: worn out
	m=await meas("two-alerts-overheat-expired")
	check(m.alert and m.tech_in_view and m.alert_in_window,"tech_in_view_two_alerts",[m.need,m.have])
	cmd({"action":"build","kind":"g1","x":3,"y":2})
	var c:Dictionary=View.building_at(g(),0,3,2);c.durability=0;c.damage="heat_broken";c.heat=64000;ui.session.checkpoint()  # fixture: heat-broken
	m=await meas("three-alerts-overheat-expired-heatbroken")
	check(m.alert and m.tech_in_view and m.alert_in_window,"tech_in_view_three_alerts",[m.need,m.have])
	var scrolls:=[]
	for k in ["one-alert-overheat","two-alerts-overheat-expired","three-alerts-overheat-expired-heatbroken"]:
		if not report[k].fits:scrolls.append("%s %d/%d"%[k,report[k].need,report[k].have])
	report["known_limitation_ops_scrolls_with_alerts"]=scrolls
	print("RECORDED ops page scrolls with alerts (known limitation, not a failure): ",scrolls)
	var f:=FileAccess.open(ui.session.store.path_for("info-ops-alert-report.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(report,"  ",false));f.close()
	print("INFO_OPS_ALERT_RESULT failures=",failures)
	ui.queue_free();await process_frame
	quit(1 if failures>0 else 0)
