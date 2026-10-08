extends SceneTree
const M=preload("res://src/p1_model.gd")
const Store=preload("res://src/save_store.gd")
var failures:=0
func check(ok:bool,name:String)->void:
	if ok:print("PASS "+name)
	else:failures+=1;push_error(name)
func put(s:Dictionary,fi:int,kind:String,x:int,y:int)->Dictionary:
	var r:=M.command(s,{"action":"build","field":fi,"kind":kind,"x":x,"y":y});assert(r.ok);return r.state
func _init()->void:
	var a:=M.route_energy(10000,5000,20000,4000,4000,8000,10000,"research")
	check(a.sold==4000 and a.researched==10000 and a.stored==1000,"research_priority")
	a=M.route_energy(10000,5000,20000,4000,4000,8000,10000,"sale")
	check(a.sold==8000 and a.researched==6000 and a.stored==1000,"sale_priority")
	a=M.route_energy(30000,0,4000,3000,3000,10000,0,"sale")
	check(a.charged==3000 and a.wasted==17000,"storage_caps_waste")
	var cooling:=M.cooling({1:12000,2:8000},[{"id":10,"capacity":10000,"targets":[1,2]}])
	check(cooling=={1:6000,2:4000},"proportional_cooling")
	cooling=M.cooling({1:3000,2:2000},[{"id":10,"capacity":10000,"targets":[1,2]}])
	check(cooling=={1:3000,2:2000},"low_demand")
	var coolers:=[{"id":10,"capacity":10000,"targets":[1,2]},{"id":11,"capacity":10000,"targets":[1,3]}]
	cooling=M.cooling({1:6000,2:7000,3:7000},coolers)
	check(cooling=={1:6000,2:7000,3:7000},"multi_cooler_reallocation")
	coolers.reverse();check(M.cooling({3:7000,2:7000,1:6000},coolers)==cooling,"cooler_order_independent")
	var rng:=RandomNumberGenerator.new();rng.seed=20261008
	for trial in range(100):
		var demands:Dictionary={};var machines:Array=[];var total_demand:=0;var total_cap:=0
		for id in range(1,9):demands[id]=rng.randi_range(0,50000);total_demand+=int(demands[id])
		for cid in range(20,25):
			var targets:Array=[]
			for id in demands:
				if rng.randi_range(0,1):targets.append(id)
			var cap:=rng.randi_range(0,20000);total_cap+=cap;machines.append({"id":cid,"capacity":cap,"targets":targets})
		var result:=M.cooling(demands,machines);var sum:=0
		for id in result:assert(result[id]>=0 and result[id]<=demands[id]);sum+=int(result[id])
		assert(sum<=total_cap and sum<=total_demand)
		machines.reverse();assert(M.cooling(demands,machines)==result)
	check(true,"100_seeded_cooling_graphs_bounds_order")
	for trial in range(1000):
		var cap:=rng.randi_range(0,50000);var stored:=rng.randi_range(0,cap)
		var flow:=M.route_energy(rng.randi_range(0,50000),stored,cap,rng.randi_range(0,20000),rng.randi_range(0,20000),rng.randi_range(0,20000),rng.randi_range(0,20000),"sale" if trial%2 else "research")
		assert(flow.produced+flow.discharged==flow.sold+flow.researched+flow.charged+flow.wasted)
		assert(flow.stored==stored+flow.charged-flow.discharged and flow.stored>=0 and flow.stored<=cap)
		assert(flow.charged==0 or flow.discharged==0)
	check(true,"1000_seeded_energy_conservation")
	var s:=M.initial();s.coins=5000000;s.tech=["g2","battery"]
	s=put(s,0,"g2",0,0);s.fields[0].buildings[0].heat=55000;s.fields[0].buildings[0].durability=100
	s=M.step(s);var g:Dictionary=s.fields[0].buildings[0]
	check(g.heat==69000 and g.durability==89 and s.fields[0].flow.produced==30000,"overheat_keeps_generating")
	s=M.command(s,{"action":"device_pause","field":0,"id":1}).state;s=put(s,0,"cooler",1,0)
	s=M.step(s);g=s.fields[0].buildings[0];check(g.heat==59000 and g.durability==89 and s.fields[0].flow.produced==0,"paused_cooling_stops_hot_wear")
	s.fields[0].buildings[0].heat=80000;s.fields[0].buildings[0].durability=5;s=M.step(s)
	check(s.fields[0].buildings[0].damage=="heat_broken" and s.fields[0].buildings[0].durability==0,"paused_residual_damage")
	var before:=JSON.stringify(s,"",true)
	check(not M.command(s,{"action":"build","field":0,"kind":"g1","x":0,"y":0}).ok and JSON.stringify(s,"",true)==before,"occupied_atomic_reject")
	var fixture:=M.initial();fixture.coins=5000000
	for fi in range(2):
		fixture=put(fixture,fi,"g1",0,0);fixture=put(fixture,fi,"cooler",1,0);fixture=put(fixture,fi,"seller",2,0);fixture=put(fixture,fi,"lab",3,0)
	var once:=M.step(fixture)
	check(once.coins-fixture.coins==2000 and once.research==0,"shared_coins_sale_first")
	fixture=M.command(fixture,{"action":"priority","field":0,"value":"research"}).state;once=M.step(fixture)
	check(once.research==200 and once.coins-fixture.coins==1800,"independent_priorities_shared_research")
	fixture.research=30000;fixture=M.command(fixture,{"action":"research","kind":"g2"}).state
	check("g2" in fixture.tech and fixture.research==10000,"shared_unlock")
	var d:int=fixture.fields[0].buildings[0].durability
	fixture=M.command(fixture,{"action":"upgrade","field":0,"kind":"g1"}).state
	check(fixture.fields[0].levels.g1==1 and fixture.fields[1].levels.is_empty() and fixture.fields[0].buildings[0].durability==d,"local_upgrade_no_repair")
	var moved:Dictionary=M.command(fixture,{"action":"move","field":0,"id":1,"x":0,"y":1}).state
	check(moved.fields[0].buildings[0].durability==d,"move_preserves_state")
	var paused:Dictionary=M.command(fixture,{"action":"field_pause","field":0}).state
	paused=M.step(paused)
	check(paused.fields[0].flow.produced==0 and paused.fields[1].flow.produced==10000,"field_pause_not_global")
	check(not M.command(fixture,{"action":"upgrade","field":0,"kind":"g1"}).ok,"duplicate_upgrade_reject")
	check(not M.command(fixture,{"action":"build","field":1,"kind":"g1","x":2,"y":2}).ok,"field_shape_reject")
	check(not M.command(M.initial(),{"action":"build","field":0,"kind":"g2","x":0,"y":0}).ok,"locked_build_reject")
	var expected:=""
	for trial in range(100):
		var run:Dictionary=fixture.duplicate(true)
		if trial%2:run.fields[0].buildings.reverse();run.fields[1].buildings.reverse()
		for tick in range(60):
			run=M.step(run)
			for f in run.fields:
				var flow:Dictionary=f.flow
				assert(flow.produced+flow.discharged==flow.sold+flow.researched+flow.charged+flow.wasted)
		for f in run.fields:f.buildings.sort_custom(func(x,y):return x.id<y.id)
		var hash:=JSON.stringify(run,"",true).sha256_text()
		if trial==0:expected=hash
		check(hash==expected,"deterministic_%d"%trial)
	var path:=OS.get_environment("TMPDIR").path_join("energy-p1-"+str(Time.get_ticks_usec()))
	var store=Store.new(path);store.state_validator=M.valid;store.format_name="energy-factory-p1";store.schema_version=2
	check(M.valid(fixture) and store.commit(fixture,1000).ok,"p1_commit")
	var restored=Store.new(path);restored.state_validator=M.valid;restored.format_name="energy-factory-p1";restored.schema_version=2
	var restored_state:Dictionary=restored.load_state()
	check(restored_state.state==JSON.parse_string(JSON.stringify(fixture)) and restored.anchor==1000,"p1_reopen_pair")
	print("P1_TEST_RESULT failures=%d"%failures);quit(1 if failures else 0)
