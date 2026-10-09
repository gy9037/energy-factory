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
	var s:=state.duplicate(true)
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
	var s:=state.duplicate(true)
	var accepted:=mini(maxi(0,elapsed_ms),int(s.cap)*1000)
	var total:=accepted+int(s.remainder_ms)
	var steps:int=total/1000
	var processed:=0
	var start_tick:int=s.game.core.ticks
	var start_coins:int=s.game.core.coins
	var start_rp:int=s.game.core.research
	for i in range(steps):
		if s.game.bankrupt:break
		s=step(s);processed+=1
	s.remainder_ms=0 if s.game.bankrupt else total%1000
	return {"state":s,"report":{"kind":"offline","elapsed_ms":maxi(0,elapsed_ms),"accepted_ms":accepted,"processed_seconds":processed,"cap":state.cap,"capped":elapsed_ms>int(state.cap)*1000,"clock_backwards":elapsed_ms<0,"bankrupt":s.game.bankrupt,"tick_from":start_tick,"tick_to":s.game.core.ticks,"coins_delta":s.game.core.coins-start_coins,"research_delta":s.game.core.research-start_rp,"event_from":state.event_id,"event_to":s.event_id}}
