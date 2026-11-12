extends "res://tests/formal/ui_r3_s1_runner.gd"
func case_terrain() -> void:
	cur="R9g11-cleared-capture"
	# 3) F01 / F02 purchase: success clears only that pack (fade), failure clears nothing, re-entry rebuilds.
	for f in ["F01", "F02"]:
		var eid: String = cat.fields[f]["expansions"][0]
		var tagp := "TERRAIN-BUY-%s-1280x720-100-day" % f
		await mount_world("t-" + tagp, terrain_world(), Vector2i(1280, 720), 100)
		if f != "F01":
			fm._switch_field(f)
			await still_frames(3)
		var v = fm.view
		# Whole-field fit so the pack being bought is on screen (a user view: kept across redraws).
		v._user_view = true
		v._refit()
		v.queue_redraw()
		await still_frames(2)
		await shot(tagp + "-0-before")
		# R9b (A2-P2-01): through the real purchase handler (dialog confirm path) so the feedback is checked too.
		fm._on_buy(eid)
		await still_frames(3)
		eq(tagp + ": A2-P2-01 feedback while the obstacles fade", fm.notice.ends_with(fm.EXP_CLEARING), true)
		ok(tagp + ": bought fact published", eid in World.field_rec(fm.session.world, f)["expansions_bought"])
		var a0: float = v.obstacle_alphas()[eid]
		ok(tagp + ": the bought pack fades (ghost) instead of vanishing", a0 > 0.0 and a0 <= 1.0, a0)
		v.fog_fade_tick(v.FOG_FADE_S * 0.5)
		var a1: float = v.obstacle_alphas()[eid]
		ok(tagp + ": fading", a1 < a0 and a1 > 0.0, [a0, a1])
		var fading_shot: Dictionary = await shot(tagp + "-1-fading")
		v.fog_fade_tick(v.FOG_FADE_S)
		eq(tagp + ": cleared", v.obstacle_alphas()[eid], 0.0)
		eq(tagp + ": A2-P2-01 completed sentence only after the fade ends", [fm.notice.ends_with(fm.EXP_CLEARED), fm.notice.contains("迷雾")], [true, false])
		var others: Array = Array(cat.fields[f]["expansions"]).filter(func(x): return x != eid)
		eq(tagp + ": other packs untouched", others.map(func(x): return v.obstacle_alphas()[x]), others.map(func(_x): return 1.0))
		var cleared_shot: Dictionary = await shot(tagp + "-2-cleared")
		ok(tagp + ": completed frame differs from transitional frame",cleared_shot.get("sha256")!=fading_shot.get("sha256"),[fading_shot,cleared_shot])
		eq(tagp + ": captured visible notice is cleared",String(cleared_shot.get("notice", "")).ends_with(fm.EXP_CLEARED),true)
		r3_records.append({"transition":tagp,"fading":fading_shot,"cleared":cleared_shot,"alphas":v.obstacle_alphas(),"notice":fm.notice_label.text,"world_t":fm.session.world["t"]})
		# A purchase that fails (prerequisite missing / coins short) changes nothing.
		if others.size() > 0:
			var o2: String = others[-1]
			var before: Dictionary = v.obstacle_alphas()
			var rf: Dictionary = fm.session.submit("buy_expansion", [f, o2]) if not Commands.expansion_reasons(cat, fm.session.world, f, o2).is_empty() else {"ok": true, "skipped": true}
			await still_frames(2)
			if not rf.get("skipped", false):
				ok(tagp + ": refused purchase not committed", not rf.get("ok", true), rf)
				eq(tagp + ": refused purchase clears nothing", v.obstacle_alphas(), before)
		var saved: Dictionary = fm.session.world.duplicate(true)
		await unmount_fm()
		# Re-entry from the bought facts: no ghost, the pack stays cleared, no second charge.
		await mount_world("t-" + tagp + "-reenter", saved, Vector2i(1280, 720), 100)
		if f != "F01":
			fm._switch_field(f)
			await still_frames(3)
		eq(tagp + ": re-entry: pack cleared without a fade", [fm.view.obstacle_alphas()[eid], fm.view._fog_ghost.size()], [0.0, 0])
		eq(tagp + ": re-entry: coins unchanged", fm.session.world["coins_uC"], saved["coins_uC"])
		await shot(tagp + "-3-reentered")
		await unmount_fm()
	# Coins short: nothing clears.
	var wpoor := terrain_world([], 1)
	await mount_world("t-TERRAIN-POOR", wpoor, Vector2i(1280, 720), 100)
	fm._on_buy("F01-E1")
	await still_frames(2)
	ok("coins short: refused (nothing bought)", not "F01-E1" in World.field_rec(fm.session.world, "F01")["expansions_bought"])
	eq("coins short: obstacle stays", fm.view.obstacle_alphas()["F01-E1"], 1.0)
	ok("A2-P2-01 refusal: 未生效 sentence, no fog wording", fm.notice.ends_with(fm.EXP_NOT_APPLIED) and not fm.notice.contains("迷雾"), fm.notice)
	fm.view.expansion_clicked.emit("F01-E1")
	await still_frames(2)
	eq("A2-P2-01 pre-purchase note (EXP-01/02/04)", [fm.dialog.visible, fm.dialog.note.text], [true, "购买并保存成功后，仅清除本次扩建范围内的可移除障碍，永久地形保留。"])
	await unmount_fm()

	for win in A1_WINDOWS:
		for pct in A1_SCALES:
			for th in ["day","night"]:
				var tag:="A-01-identity-%dx%d-%d-%s"%[win.x,win.y,pct,th]
				var fixture:String=await stage_page("A-01",win,pct,th)
				await still_frames(3)
				shot_checks(tag,"A-01")
				eq(tag+": ten online ticks",fm.session.world["t"],10)
				eq(tag+": no offline report in online fixture",fm.session.world.get("last_report"),null)
				var shot_rec:Dictionary=await shot(tag)
				r3_records.append({"identity":tag,"fixture":fixture,"world_t":fm.session.world["t"],"last_report":fm.session.world.get("last_report"),"catchup":fm.session.world.get("catchup"),"shot":shot_rec})
				await unmount_fm();_release_holder()
