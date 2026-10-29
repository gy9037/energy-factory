extends SceneTree
const P=preload("res://src/p3_model.gd")
const R=preload("res://src/p2_model.gd")
func _init()->void:
	var s:=P.initial();s.game.core.coins=10000000;s.cap=86400
	for c in [{"action":"build","field":0,"kind":"g1","x":0,"y":0},{"action":"build","field":0,"kind":"cooler","x":1,"y":0},{"action":"build","field":0,"kind":"seller","x":2,"y":0}]:s=P.command(s,c).state
	s.game.expired["auto_unlocked"]=0;s.game.auto[0]=true
	var t:=Time.get_ticks_usec();var g:Dictionary=s.game
	for i in range(86400):g=R.step(g)
	print("P2_BASE_US=",Time.get_ticks_usec()-t)
	t=Time.get_ticks_usec();var job:=P.begin_settlement(s,86400000);var longest:=0
	while true:
		var b:=Time.get_ticks_usec();var done:=P.pump(job,64);longest=maxi(longest,Time.get_ticks_usec()-b)
		if done:break
	print("P3_TOTAL_US=",Time.get_ticks_usec()-t," MAX_BATCH_US=",longest)
	var result:=P.finish_settlement(job)
	assert(result.state.game==g);assert(s.game.core.ticks==0)
	print("PROFILE_EQUIVALENT=true");quit()
