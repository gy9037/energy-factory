extends RefCounted
const M=preload("res://src/p2_model.gd")
const B=preload("res://src/p1_model.gd")
const RULES="p3-1"

static func initial()->Dictionary:
	return {"game":M.initial(),"cap":28800,"event_id":0,"remainder_ms":0,"rules":RULES}

static func valid(s:Variant)->bool:
	if not s is Dictionary or s.size()!=5:return false
	return M.valid(s.get("game")) and B.integer(s.get("cap")) and int(s.cap) in [28800,43200,86400] and B.integer(s.get("event_id")) and B.integer(s.get("remainder_ms"),999) and s.get("rules")==RULES

static func command(state:Dictionary,cmd:Dictionary)->Dictionary:
	var s:=state.duplicate(true)
	if cmd.get("action")=="offline_research":
		var cost:=100000 if s.cap==28800 else 300000
		if s.game.bankrupt or not s.game.active_b or s.cap==86400 or s.game.core.research<cost:
			return {"ok":false,"reason":"离线科技条件不足","state":state}
		s.game.core.research-=cost;s.cap=43200 if s.cap==28800 else 86400
	else:
		var result:=M.command(s.game,cmd)
		if not result.ok:return {"ok":false,"state":state,"reason":result.reason}
		s.game=result.state
	s.event_id+=1
	return {"ok":true,"state":s}

static func step(state:Dictionary)->Dictionary:
	# All wrapper fields are scalars; P2 returns a fresh deep game snapshot.
	var s:=state.duplicate(false)
	s.game=M.step(state.game)
	# Starts/completions, new damage, aid and bankruptcy are checkpoint boundaries.
	var important:bool=s.game.aid!=state.game.aid or s.game.bankrupt!=state.game.bankrupt
	if s.game.repairs.keys()!=state.game.repairs.keys():important=true
	for fi in range(2):
		for i in range(s.game.core.fields[fi].buildings.size()):
			if s.game.core.fields[fi].buildings[i].damage!=state.game.core.fields[fi].buildings[i].damage:important=true
	if important:s.event_id+=1
	return s

static func settle(state:Dictionary,elapsed_ms:int)->Dictionary:
	var job:=begin_settlement(state,elapsed_ms)
	while not pump(job,512):pass
	return finish_settlement(job)

static func begin_settlement(state:Dictionary,elapsed_ms:int)->Dictionary:
	var accepted:=mini(maxi(0,elapsed_ms),int(state.cap)*1000)
	var total:=accepted+int(state.remainder_ms)
	return {"state":state.duplicate(true),"steps":total/1000,"processed":0,"remainder":total%1000,
		"coins":state.game.core.coins,"research":state.game.core.research,
		"report":{"kind":"offline","elapsed_ms":maxi(0,elapsed_ms),"accepted_ms":accepted,
		"cap":state.cap,"capped":elapsed_ms>int(state.cap)*1000,"clock_backwards":elapsed_ms<0,
		"tick_from":state.game.core.ticks,"event_from":state.event_id}}

static func pump(job:Dictionary,max_steps:int)->bool:
	for i in range(mini(max_steps,int(job.steps)-int(job.processed))):
		if job.state.game.bankrupt:break
		job.state=step(job.state);job.processed+=1
	return job.processed>=job.steps or job.state.game.bankrupt

static func finish_settlement(job:Dictionary)->Dictionary:
	assert(job.processed>=job.steps or job.state.game.bankrupt)
	var s:Dictionary=job.state
	s.remainder_ms=0 if s.game.bankrupt else job.remainder
	var r:Dictionary=job.report
	r.processed_seconds=job.processed;r.bankrupt=s.game.bankrupt;r.tick_to=s.game.core.ticks
	r.coins_delta=s.game.core.coins-job.coins;r.research_delta=s.game.core.research-job.research;r.event_to=s.event_id
	return {"state":s,"report":r}
