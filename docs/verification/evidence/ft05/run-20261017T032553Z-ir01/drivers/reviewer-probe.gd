extends SceneTree
const Catalog = preload('res://src/formal/content/catalog.gd')
const Econ = preload('res://src/formal/model/econ.gd')
const World = preload('res://src/formal/model/world.gd')
const Commands = preload('res://src/formal/model/commands.gd')
const Codec = preload('res://src/formal/save/codec.gd')
const Step = preload('res://src/formal/model/operating_step.gd')
const Store = preload('res://src/formal/save/world_store.gd')
const Session = preload('res://src/formal/session/session.gd')
const Feedback = preload('res://src/formal/ui/operating_feedback.gd')
var out := ''
var scratch := ''
var wall: int = 1792180000000
var mono: int = 1000000
var results: Array = []
var records: Array = []
func _initialize():
	for a in OS.get_cmdline_user_args():
		if a.begins_with('--out='):out=a.substr(6)
		if a.begins_with('--scratch='):scratch=a.substr(10)
	call_deferred('run')
func check(n: String, yes: bool, detail):
	results.append({'name':n,'ok':yes,'detail':str(detail)})
func run():
	var cat=Catalog.load_dir()['catalog']
	var eco=Econ.load_dir()['eco']
	var base=World.new_world(cat,wall)
	for b in [['G1',2,2],['C1',3,3],['N1',4,2],['N2',6,2],['N3',7,2],['N4',4,5],['U1',6,5],['R1',7,5]]:
		base=Commands.build(cat,base,'F01',b[0],b[1],b[2],0)['world']
	for money in ['0','-1','-9223372036809775808','-9223372036854775808']:
		var w: Dictionary=base.duplicate(true)
		w['coins_uC']=money
		w['devices'][0]['status']='normal_expired'
		w['devices'][0]['life_ms']=0
		w['devices'][0]['expired_t']=0
		check('input accepted '+money,World.validate(cat,w).is_empty(),World.validate(cat,w))
		check('codec accepted '+money,Codec.decode(cat,Codec.envelope_bytes(w))['kind']=='valid',Codec.decode(cat,Codec.envelope_bytes(w))['kind'])
		var have: int=World.coins_uC(w)
		var fee: int=Commands.repair_quote(cat,w['devices'][0])['fee_C']*1000000
		var arithmetic= {'input_money':money,'fee_uC':fee,'raw_subtract':str(have-fee),'raw_grant':str(fee-have)}
		var healthy: Dictionary=base.duplicate(true)
		healthy['coins_uC']=money
		healthy['researched'].append('T1-01')
		var reasons: Array=Commands.upgrade_reasons(cat,healthy,1,0)
		arithmetic['upgrade_input_legal']=World.validate(cat,healthy)
		arithmetic['upgrade_reasons']=reasons
		var shortage: int=0
		for reason in reasons:
			if reason['code']=='COINS_SHORT':shortage=reason['arg']
		check('upgrade shortage nonnegative '+money,shortage>=0,shortage)
		var c: Dictionary=w.duplicate(true)
		var op=Step.new()
		var r: Dictionary=op.step(cat,eco,c)
		check('step succeeds '+money,r['ok'],r.get('errors'))
		check('aid grant nonnegative '+money,r.get('aid_grant_uC',0)>=0,r.get('aid_grant_uC',0))
		arithmetic['report']=r
		arithmetic['output_coins']=c['coins_uC']
		arithmetic['output_first_aid']=c['first_aid_used']
		arithmetic['output_legal']=World.validate(cat,c)
		# A separately committed/loaded legal generation, then the actual online save path.
		var dir_: String=scratch.path_join('money'+str(records.size()))
		DirAccess.make_dir_recursive_absolute(dir_)
		var st=Store.new(cat,dir_)
		st.open()
		check('input committed '+money,st.commit(w)['ok'],'')
		st.close()
		var ns=Session.new()
		ns.wall_clock=func():return wall
		ns.mono_clock=func():return mono
		ns.start(PackedStringArray(['--verification-dir='+dir_]))
		check('session loads ready '+money,ns.state=='ready',ns.state)
		wall+=1000
		mono+=1000000
		ns.frame()
		arithmetic['session']={'state':ns.state,'world_coins':ns.world['coins_uC'],'first_aid_used':ns.world['first_aid_used'],'seq':ns.world['seq'],'step_grant':str(ns.last_step.get('aid_grant_uC','NONE')),'display_grant_C':Feedback.amount(ns.last_step.get('aid_grant_uC',0),6)}
		ns.shutdown()
		records.append(arithmetic)
		wall=base['wall_consumed_ms']
		mono=1000000
	var fails: int=results.filter(func(x):return not x['ok']).size()
	var f=FileAccess.open(out,FileAccess.WRITE)
	f.store_string(JSON.stringify({'checks':results.size(),'failures':fails,'method':'independent accepted-int64 input boundary; real Codec/World/OperatingStep/Session, temporary saves only','results':results,'records':records},'  '))
	f.close()
	print('REVIEW_INT64 checks=',results.size(),' failures=',fails)
	quit(0 if fails==0 else 1)
