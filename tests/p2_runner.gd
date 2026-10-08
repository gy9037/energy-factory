extends SceneTree
const M=preload("res://src/p2_model.gd")
const B=preload("res://src/p1_model.gd")
const Store=preload("res://src/save_store.gd")
var failures:=0
func check(ok:bool,label:String)->void:
	if ok:print("PASS "+label)
	else:failures+=1;push_error(label)
func build(s:Dictionary,fi:int,k:String,x:int,y:int)->Dictionary:
	var r:=M.command(s,{"action":"build","field":fi,"kind":k,"x":x,"y":y});assert(r.ok);return r.state
func _init()->void:
	var s:=M.initial();s.core.coins=5000000;s.core.research=100000;s.core.tech=["g2","battery"];s.expired.auto_unlocked=0;s.eligible_b=true;s.active_b=true;s.expanded=true
	for fi in range(2):
		s=build(s,fi,"g1",0,0);s=build(s,fi,"cooler",1,0);s=build(s,fi,"seller",2,0)
	var g:Dictionary=M.find(s.core,0,1);g.durability=1
	s=M.step(s);g=M.find(s.core,0,1);check(g.damage=="normal_expired" and g.durability==0,"normal_expiry")
	var c:Dictionary=M.command(s,{"action":"repair","field":0,"id":1}).state;check(c.repairs.has("1") and c.core.coins<s.core.coins,"paid_repair")
	for i in range(5):c=M.step(c)
	g=M.find(c.core,0,1);check(g.damage=="none" and g.durability==300 and not g.paused,"repair_completes_and_resumes")
	var heat:=M.initial();heat.core.coins=5000000;heat.core.tech=["g2"];heat=build(heat,0,"g2",0,0);var hg:Dictionary=M.find(heat.core,0,1);hg.heat=70000;hg.durability=100
	hg.durability=11
	var heat2:=M.step(heat);hg=M.find(heat2.core,0,1);check(hg.damage=="heat_broken","heat_damage_class")
	var denied:=M.command(heat2,{"action":"repair","field":0,"id":1});check(not denied.ok,"heat_repair_requires_confirmation")
	var repaired:=M.command(heat2,{"action":"repair","field":0,"id":1,"confirmed":true});check(repaired.ok,"heat_repair_manual_confirmation")
	var aid:=M.initial();aid=build(aid,0,"g1",0,0);aid=build(aid,0,"seller",1,0);aid.core.coins=0;var ag:=M.find(aid.core,0,1);ag.durability=0;ag.damage="normal_expired";aid.expired["1"]=1
	var aid2:=M.step(aid);check(aid2.aid==1 and aid2.repairs.has("1"),"single_aid_repairs_normal")
	var aid3:=M.step(aid2);check(aid3.aid==1,"aid_not_repeated")
	aid3.core.coins=0;aid3.repairs={};aid3.core.fields[0].buildings[0].damage="normal_expired";aid3.core.fields[0].buildings[0].durability=0;aid3.core.fields[0].buildings[0].paused=false;aid3.expired["1"]=aid3.core.ticks
	var bankrupt:=M.step(aid3);check(bankrupt.bankrupt,"second_aid_bankrupt")
	var restarted:Dictionary=M.command(bankrupt,{"action":"restart","confirmed":true}).state;check(not restarted.bankrupt and restarted.aid==0 and restarted.core.tech==bankrupt.core.tech,"restart_retains_long_term")
	var path:=OS.get_environment("TMPDIR").path_join("energy-p2-"+str(Time.get_ticks_usec()));var store:=Store.new(path);store.state_validator=M.valid;store.format_name="energy-factory-p2";store.schema_version=3
	check(M.valid(restarted) and store.commit(restarted,1000).ok,"p2_save")
	var reload:=Store.new(path);reload.state_validator=M.valid;reload.format_name="energy-factory-p2";reload.schema_version=3;var loaded:=reload.load_state();check(loaded.status=="loaded" and M.valid(loaded.state),"p2_reload")
	check(not M.command(c,{"action":"repair","field":0,"id":1}).ok,"full_health_repair_rejected")
	var pending:Dictionary=M.command(s,{"action":"repair","field":0,"id":1}).state
	var original_money:int=pending.core.coins
	check(not M.command(pending,{"action":"repair","field":0,"id":1}).ok and pending.core.coins==original_money,"duplicate_repair_no_debit")
	var removed:Dictionary=M.command(pending,{"action":"remove","field":0,"id":1}).state
	for tick in range(6):removed=M.step(removed)
	check(M.find(removed.core,0,1).is_empty() and not removed.repairs.has("1"),"remove_cancels_no_ghost")
	var refund:=M.initial();refund=build(refund,0,"g1",0,0);refund.core.fields[0].buildings[0].durability=150
	var cash:int=refund.core.coins;refund=M.command(refund,{"action":"remove","field":0,"id":1}).state
	check(refund.core.coins==cash+5000 and not M.command(refund,{"action":"remove","field":0,"id":1}).ok,"refund_ratio_and_repeat")
	var mixed:Dictionary=aid.duplicate(true);mixed.core.coins=100000;mixed=build(mixed,0,"g1",2,0);mixed.core.coins=5000
	var broken:Dictionary=M.find(mixed.core,0,3);broken.durability=0;broken.damage="heat_broken"
	mixed=M.step(mixed)
	check(mixed.aid==1 and mixed.core.coins==0 and mixed.repairs.has("1") and not mixed.repairs.has("3"),"mixed_aid_only_normal_difference")
	var thermal:Dictionary=heat2.duplicate(true);thermal.core.coins=0;thermal.auto[0]=true;thermal.expired.auto_unlocked=0;thermal=M.step(thermal)
	check(thermal.aid==0 and not thermal.bankrupt and thermal.repairs.is_empty(),"heat_only_no_auto_aid_bankruptcy")
	var paused:Dictionary=aid.duplicate(true);paused.core.fields[0].paused=true;paused=M.step(paused)
	check(paused.aid==0,"paused_field_no_aid")
	var no_seller:Dictionary=aid.duplicate(true);no_seller.core.fields[0].buildings.remove_at(1);no_seller=M.step(no_seller)
	check(no_seller.aid==0,"no_sale_chain_no_aid")
	var battery:Dictionary=aid.duplicate(true);battery.core.coins=150000;battery.core.tech=["battery"];battery=build(battery,0,"battery",2,0);battery.core.fields[0].stored=10000;battery=M.step(battery)
	check(battery.aid==0 and battery.core.coins==1000,"stored_sale_defers_aid")
	var competition:Dictionary=s.duplicate(true);competition.core.coins=20000;competition.auto=[true,true]
	var second:Dictionary=M.find(competition.core,1,4);second.durability=0;second.damage="normal_expired";competition.expired["4"]=competition.core.ticks
	competition=M.step(competition)
	check(competition.repairs.has("1") and not competition.repairs.has("4") and competition.core.coins==0,"shared_funds_stable_order")
	var hot_during:=M.initial();hot_during.core.coins=500000;hot_during=build(hot_during,0,"g1",0,0);var vulnerable:Dictionary=M.find(hot_during.core,0,1);vulnerable.durability=5;vulnerable.heat=70000
	hot_during=M.command(hot_during,{"action":"repair","field":0,"id":1}).state;hot_during=M.step(hot_during)
	check(hot_during.repairs.is_empty() and M.find(hot_during.core,0,1).damage=="heat_broken","residual_heat_cancels_normal_repair")
	var retained:Dictionary=M.command(s,{"action":"restart","confirmed":true}).state
	check(retained.eligible_b and not retained.active_b and not retained.expanded and retained.core.research==s.core.research and retained.core.coins==500000 and retained.auto==[false,false],"restart_reset_retention_matrix")
	check(not M.command(s,{"action":"restart"}).ok,"restart_requires_confirmation")
	var inrepair:Dictionary=aid2
	check(M.valid(inrepair) and store.commit(inrepair,1001).ok,"save_in_repair")
	var readback:=Store.new(path);readback.state_validator=M.valid;readback.format_name="energy-factory-p2";readback.schema_version=3
	var resumed:Dictionary=readback.load_state().state
	check(resumed==JSON.parse_string(JSON.stringify(inrepair)),"repair_state_roundtrip")
	store.failure_stage="replace";check(not store.commit(inrepair,1002).ok and store.anchor==1001,"save_failure_anchor_retained")
	var malformed:Dictionary=inrepair.duplicate(true);malformed.repairs["999"]={"field":0,"left":5,"hot":false,"paused":false}
	check(not M.valid(malformed),"reject_orphan_repair")
	malformed=inrepair.duplicate(true);malformed.repairs["1"].left=0
	check(not M.valid(malformed),"reject_zero_repair_timer")
	var moved:Dictionary=M.command(inrepair,{"action":"move","field":0,"id":1,"x":0,"y":1}).state
	check(moved.repairs==inrepair.repairs and M.find(moved.core,0,1).durability==0 and M.find(moved.core,0,1).heat==0,"move_during_repair_keeps_state")
	var research_only:Dictionary=aid.duplicate(true);research_only.core.coins=1000000
	for x in range(4):research_only=build(research_only,0,"lab",x,1)
	research_only=build(research_only,0,"lab",0,2);research_only.core.coins=0;research_only.core.fields[0].priority="research"
	research_only=M.step(research_only);check(research_only.aid==0,"research_priority_no_fake_sale_rescue")
	var active_income:Dictionary=aid.duplicate(true);active_income.core.coins=1000000;active_income.eligible_b=true;active_income.active_b=true
	active_income=build(active_income,1,"g1",0,0);active_income=build(active_income,1,"seller",1,0);active_income.core.coins=0
	active_income=M.step(active_income);check(active_income.aid==0 and active_income.core.coins==1000,"other_field_income_blocks_aid")
	var hot_repair:Dictionary=repaired.state
	for i in range(10):hot_repair=M.step(hot_repair)
	check(M.find(hot_repair.core,0,1).paused and M.find(hot_repair.core,0,1).durability==300 and M.find(hot_repair.core,0,1).heat==84000,"manual_hot_repair_preserves_heat_and_pauses")
	var locked:=M.initial();check(not M.command(locked,{"action":"auto","field":0}).ok,"auto_requires_technology")
	locked.core.research=60000;locked=M.command(locked,{"action":"research","kind":"auto"}).state
	check(locked.auto==[false,false] and locked.core.research==0,"auto_unlock_stays_off")
	locked=M.command(locked,{"action":"auto","field":0}).state;check(locked.auto==[true,false],"auto_switch_is_local")
	check(M.valid(locked),"auto_unlocked_state_valid")
	print("P2_TEST_RESULT failures=%d"%failures);quit(1 if failures else 0)
