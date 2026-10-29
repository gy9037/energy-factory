extends SceneTree
const UI=preload("res://src/p4_main.gd")
var ui
var activated:=-1
var built:=false
var duration:=2705
func _init()->void:call_deferred("run")
func issue(cmd:Dictionary)->void:
	var before:int=ui.session.store.revision
	ui.send(cmd)
	print("NATURAL_COMMAND tick=%d command=%s rev=%d->%d coins=%d rp=%d"%[ui.session.state.game.core.ticks,JSON.stringify(cmd),before,ui.session.store.revision,ui.session.state.game.core.coins,ui.session.state.game.core.research])
func run()->void:
	ui=UI.new();root.add_child(ui)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--verification-seconds="):duration=int(arg.trim_prefix("--verification-seconds="))
	await process_frame
	assert(ui.session.state.game.core.ticks==0)
	for c in [{"action":"build","kind":"g1","x":0,"y":0},{"action":"build","kind":"g1","x":2,"y":0},{"action":"build","kind":"cooler","x":1,"y":0},{"action":"build","kind":"seller","x":3,"y":0}]:issue(c)
	while is_instance_valid(ui):
		await create_timer(1).timeout
		var g:Dictionary=ui.session.state.game
		var tick:int=g.core.ticks
		ui.field=0
		if tick>=300:
			for b in g.core.fields[0].buildings:
				if b.damage=="normal_expired" and not g.repairs.has(str(int(b.id))) and not g.auto[0]:issue({"action":"repair","id":int(b.id)})
			if not g.expanded:issue({"action":"expand"})
			if not built:
				issue({"action":"build","kind":"lab","x":0,"y":1});issue({"action":"priority","value":"research"});built=true
		g=ui.session.state.game
		if not g.expired.has("auto_unlocked") and g.core.research>=60000:
			issue({"action":"research","kind":"auto"});issue({"action":"auto"})
		elif g.expired.has("auto_unlocked") and not "g2" in g.core.tech and g.core.research>=80000:issue({"action":"research","kind":"g2"})
		elif "g2" in g.core.tech and not "battery" in g.core.tech and g.core.research>=40000:issue({"action":"research","kind":"battery"})
		elif "battery" in g.core.tech and not g.eligible_b and g.core.research>=240000:issue({"action":"research","kind":"field_b"})
		elif g.eligible_b and not g.active_b and g.core.coins>=600000:
			issue({"action":"activate"});activated=tick;print("NATURAL_B_ACTIVATED tick=",tick)
		if tick%60==0:
			print("NATURAL_HEARTBEAT tick=%d coins=%d rp=%d B=%s"%[tick,g.core.coins,g.core.research,str(g.active_b)])
			ui.field=1 if tick%120==0 else 0
		if tick==2700:
			assert(activated>=1800 and activated<=3600)
			print("NATURAL_OBSERVATION_PASS activation_tick=",activated)
		if tick==3600:issue({"action":"field_pause"})
		if tick==3610:issue({"action":"field_pause"})
		if tick>=duration:
			ui.quit_saved();return
