extends "res://tests/formal/ft10_12slot_runner.gd"
## UI-LAYOUT-A A1/A2: the real formal main in a SubViewport against LayoutSpec (README table x s) at
## 1280x720 / 1920x1080 x 100 / 125 / 150 in the default / build / selected states.
## SPEC    Root/TopBar, Root/Body, Root/StatusBar kept; top / status heights, nav / build / map / inspector
##         columns = LayoutSpec.rects (D6 narrowing included); map >= 400x300; build column collapsed by
##         default; 本场概览 by default (five-stage flow, chain card, devices, progress); the selection panel
##         only when selected / building.
## ZOOM    D7: the main map opens at 75 %; 全场 fits the whole current field inside the map column less
##         the safe margin; − / + leave the fit step to the nearest fixed step.
## OVERLAY MOUSE_FILTER_IGNORE: a click on a device node through the overlay selects it on the map; the
##         wheel over a node zooms the map; the selected node is highlighted in the overlay model.
##         A3: round nodes / links are hidden by default — hover / selection show them; far view (below
##         MapOverlay.DOT_MIN_CELL px per cell) shows one small status dot per device instead.
## FOG     A3: unpurchased expansion zones carry soft programmatic fog (no corner brackets / 未购
##         outlines); a fogged cell shows a price chip on hover and opens the purchase dialog on click;
##         buying fades the fog; owned / central mask and buildability (World.land) never change.
## HUD     plan §4.2: tutorial card / toasts hidden (not dismissed) in build / selected, back after.
## SHOTS   --job=shots: one PNG per window x scale x state under --screens.

const LayoutSpec = preload("res://src/formal/ui/layout_spec.gd")
const A1_WINDOWS := [Vector2i(1280, 720), Vector2i(1920, 1080)]
const A1_SCALES := [100, 125, 150]
var a1_records: Array = []


func _initialize() -> void:
	var out := ""
	var job_ := "spec"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		elif a.begins_with("--scratch="): scratch = a.substr(10)
		elif a.begins_with("--screens="): screens = a.substr(10)
		elif a.begins_with("--job="): job_ = a.substr(6)
	_run_a1(out, job_)


func _run_a1(out: String, job_: String) -> void:
	var t0 := Time.get_ticks_msec()
	cur = "A1-00"
	if not ok("absolute scratch", scratch.is_absolute_path(), scratch) or not ok("bounded job", job_ in ["spec", "shots"], job_):
		_finish(out, t0)
		return
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	await process_frame
	var take: bool = job_ == "shots"
	if take:
		ok("screens inside output", screens.is_absolute_path() and screens.begins_with(out.get_base_dir() + "/"), screens)
		DirAccess.make_dir_recursive_absolute(screens)
	for win in A1_WINDOWS:
		for pct in A1_SCALES:
			await a1_slot(win, pct, take)
	if not take:
		await a1_overlay()
		await a1_overlay_polish()
		await a1_fog()
		await a1_hud_cards()
		await a1_fields_fit()
	var f := FileAccess.open(out.get_base_dir().path_join("a1.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"slots": a1_records, "shots": shots}, "  "))
	f.close()
	await unmount_fm()
	_finish(out, t0)


func a1_world() -> Dictionary:
	var w := World.new_world(cat, A0)
	w["tutorial"]["guided"] = true
	w["coins_uC"] = str(100000 * 1000000)
	for b in [["G1", 2, 2, 0], ["C1", 3, 2, 0], ["N1", 4, 2, 0], ["N2", 6, 2, 0], ["U1", 6, 5, 0]]:
		var r: Dictionary = Commands.build(cat, w, "F01", b[0], b[1], b[2], b[3])
		ok("fixture build %s" % [b], r["ok"], r.get("reasons"))
		w = r["world"]
	ok("fixture valid", World.validate(cat, w).is_empty())
	return w


func near(a: float, b: float) -> bool:
	return absf(a - b) <= 1.0


func col_check(tag: String, state: Dictionary) -> Dictionary:
	var vs := Vector2(vp.size)
	var want: Dictionary = LayoutSpec.rects(vs, fm.ui_scale, state)
	var top: Control = fm.get_node("Root/TopBar")
	var status: Control = fm.get_node("Root/StatusBar")
	var body: Control = fm.get_node("Root/Body")
	var got := {"top": top.get_global_rect(), "status": status.get_global_rect(), "body": body.get_global_rect(),
		"nav": fm.nav_rail.get_global_rect(), "map": fm.map_stack.get_global_rect(),
		"inspector": fm.inspector.get_global_rect(), "build": fm.menu.get_global_rect() if fm.menu.visible else Rect2()}
	# A2 (ledger #11): the top bar no longer wraps at 1280@150 (compact row): it is exactly the spec height.
	ok(tag + ": top bar >= spec height", got["top"].size.y + 0.5 >= want["top"].size.y, [got["top"], want["top"]])
	ok(tag + ": top bar one row (= spec height)", near(got["top"].size.y, want["top"].size.y), [got["top"], want["top"]])
	ok(tag + ": status bar >= spec height", got["status"].size.y + 0.5 >= want["status"].size.y, [got["status"], want["status"]])
	ok(tag + ": top / body / status stack inside the window", near(got["top"].end.y, got["body"].position.y)
		and near(got["body"].end.y, got["status"].position.y) and near(got["status"].end.y, vs.y), got)
	eq(tag + ": nav width = spec", roundi(got["nav"].size.x), roundi(want["nav"].size.x))
	eq(tag + ": build column visible only in build", fm.menu.visible, state.get("build", false))
	if state.get("build", false):
		eq(tag + ": build width = spec", roundi(got["build"].size.x), roundi(want["build"].size.x))
	eq(tag + ": inspector width = spec (D6 narrowing)", roundi(got["inspector"].size.x), roundi(want["inspector"].size.x))
	ok(tag + ": map column fills the rest", near(got["map"].size.x, vs.x - got["nav"].size.x - got["build"].size.x - got["inspector"].size.x), got["map"])
	ok(tag + ": map view >= 400x300", fm.view.size.x >= 400 and fm.view.size.y >= 300, fm.view.size)
	var order := [got["nav"], got["build"], got["map"], got["inspector"]] if state.get("build", false) else [got["nav"], got["map"], got["inspector"]]
	var x := 0.0
	var tiled := true
	for r in order:
		tiled = tiled and near(r.position.x, x)
		x = r.end.x
	ok(tag + ": columns tile the body left to right", tiled and near(x, vs.x), order)
	ok(tag + ": overlay covers the map view", fm.overlay.get_global_rect().is_equal_approx(fm.view.get_global_rect()),
		[fm.overlay.get_global_rect(), fm.view.get_global_rect()])
	var bars := bars_record(tag)
	return {"tag": tag, "got": got.keys().map(func(k): return [k, rect_data(got[k])]),
		"want": want.keys().filter(func(k): return want[k] is Rect2).map(func(k): return [k, rect_data(want[k])]),
		"narrow_inspector": want["narrow_inspector"], "zoom": fm.view.basis.zoom_pct(), "bars": bars}


func a1_slot(win: Vector2i, pct: int, take: bool) -> void:
	var tag := "%dx%d@%d" % [win.x, win.y, pct]
	begin("A1-" + tag)
	var d := seed_dir("a1-" + tag, a1_world())
	await mount_args(d, win, pct, ["--theme=day"])
	fm.set_process(false)
	await still_frames(3)
	eq(tag + ": ready", fm.session.state, "ready")
	var rec := {"slot": tag}
	# default
	if win == Vector2i(1920, 1080) and pct == 100:
		# R9g-3 approved measured exception. This fixture has no tutorial strip:
		# V=1478x920; F01 at 80% has only 912 px of projected height (rounded cell).
		eq(tag + ": minimum supported cover zoom", fm.view.basis.zoom_pct(), 81)
		eq(tag + ": actual viewport-fit label", fm.zoom_label.text, "适配视口 · 81%")
		ok(tag + ": terrain covers viewport with sampling margin", fm.view.terrain_rect().encloses(Rect2(fm.view.map_rect()).grow(2)))
	else:
		eq(tag + ": main map opens at 75 % (D7)", fm.view.basis.zoom_pct(), 75)
		eq(tag + ": zoom label shows the opening 75 %", fm.zoom_label.text, "75%")
	ok(tag + ": default inspector = 本场概览", fm.overview.visible and not fm.panel.visible)
	eq(tag + ": overview five-stage flow from the world", fm.overview.data["flow"], [1, 1, 1, 0, 0])
	eq(tag + ": chain card names the missing stages", fm.overview.data["missing"], ["降压", "配电"])
	# UI-IMPL-R3 S1: the chain card became the 供电路径 card (six nodes) + the status-bar chain line.
	ok(tag + ": supply path names the missing stages",
		fm.overview.data["path"].map(func(e): return e["reason"]) == ["", "", "", "missing", "missing", ""]
		and fm.overview.path.node_states[3].text == "! 缺少" and fm.chain_status.text == "缺少降压站、配电站",
		[fm.overview.data["path"], fm.chain_status.text])
	ok(tag + ": priority / research / expansions / end round inside the overview",
		fm.overview.is_ancestor_of(fm.prio_btn) and fm.overview.is_ancestor_of(fm.research_btn)
		and fm.overview.is_ancestor_of(fm.exp_box) and fm.overview.is_ancestor_of(fm.round_btn))
	ok(tag + ": layout button in the map tools", fm.map_tools.is_ancestor_of(fm.layout_btn) and fm.layout_btn.is_visible_in_tree())
	rec["default"] = col_check(tag + " default", {})
	text_audit(tag + " default", [["topbar", fm.get_node("Root/TopBar")], ["status", fm.get_node("Root/StatusBar")], ["maptools", fm.map_tools]])
	a2_goal_and_tags(tag)
	ok(tag + ": 设置 reachable (button visible, tooltip kept)", fm.settings_btn.is_visible_in_tree() and fm.settings_btn.tooltip_text != "")
	if take: rec["default_shot"] = await shot("a1-%s-default" % tag)
	fm.fit_btn.pressed.emit()
	await still_frames(2)
	var ms: Vector2i = fm.view.basis.map_size()
	var mr: Rect2i = fm.view.map_rect()
	var mg: int = LayoutSpec.metrics(Vector2(vp.size), fm.ui_scale)["margin"]
	ok(tag + ": 全场 fits the whole field inside the map less the margin",
		ms.x <= mr.size.x - 2 * mg and ms.y <= mr.size.y - 2 * mg and fm.view.basis.zi == -1, [ms, mr, mg])
	eq(tag + ": zoom label shows the fit percent", fm.zoom_label.text, "%d%%" % fm.view.basis.zoom_pct())
	rec["fit_pct"] = fm.view.basis.zoom_pct()
	await still_frames(1)
	tags_disjoint(tag + " fit %d%%" % rec["fit_pct"])
	if fm.view.basis.cell_size().x < fm.overlay.TAG_MIN_CELL * fm.ui_scale:
		eq(tag + ": below the tag threshold no tags without a selection", fm.overlay.model.get("tags", []).size(), 0)
	if take: rec["fit_shot"] = await shot("a1-%s-fit" % tag)
	# build
	fm.nav_build_btn.pressed.emit()
	await still_frames(2)
	rec["build_open"] = col_check(tag + " build-open", {"build": true})
	fm.menu.button("G1").pressed.emit()
	await still_frames(2)
	ok(tag + ": building G1", fm.building_kind() == "G1" and fm.panel.visible and not fm.overview.visible)
	# UI-IMPL-R3 S1c ledger #17: R3 card model (was Button text "▶ G1 风力发电机\n360 C · 1x1 · 24 E/s").
	var g1c: Dictionary = fm.menu.card_model("G1")
	eq(tag + ": R3 build card G1", [g1c.get("name"), g1c.get("price"), g1c.get("bbox"), g1c.get("selected"), fm.menu.button("G1").text],
		["风力发电机", "360", "1×1", true, ""])
	ok(tag + ": card state from the world", g1c.get("state") in ["可建造", "金币不足"], g1c)
	rec["build"] = col_check(tag + " build", {"build": true, "selected": true})
	text_audit(tag + " build", [["menu", fm.menu]])
	a2_build_detail(tag)
	a2_locked_cards(tag)
	if take: rec["build_shot"] = await shot("a1-%s-build" % tag)
	fm.input.end_build()
	fm.nav_build_btn.pressed.emit()
	await still_frames(2)
	ok(tag + ": build column collapsed again", not fm.menu.visible)
	# selected
	fm.h_select(dev("G1"))
	await still_frames(2)
	ok(tag + ": selected: the selection panel", fm.panel.visible and not fm.overview.visible)
	rec["selected"] = col_check(tag + " selected", {"selected": true})
	ok(tag + ": overlay highlights the selected node", fm.overlay.selected == dev("G1"))
	await a2_selected_detail(tag)
	if take: rec["selected_shot"] = await shot("a1-%s-selected" % tag)
	# 定位 centres the map on the device (a view change only; nothing written).
	var w0: Dictionary = fm.session.world.duplicate(true)
	fm.panel.locate_btn.pressed.emit()
	await still_frames(2)
	var cells: Array = World.placed_cells(cat, "G1", 2, 2, 0)
	var r: Rect2 = Rect2(fm.view.basis.cell_rect(cells[0].x, cells[0].y))
	for c in cells:
		r = r.merge(Rect2(fm.view.basis.cell_rect(c.x, c.y)))
	ok(tag + ": 定位 brings G1 inside the map rect", Rect2(fm.view.map_rect()).grow(0.5).encloses(r), [r, fm.view.map_rect()])
	eq(tag + ": 定位 writes nothing", fm.session.world, w0)
	eq(tag + ": still selected after 定位", fm.selected, dev("G1"))
	fm.h_select(0)
	await still_frames(1)
	a1_records.append(rec)
	await unmount_fm()


## A2: 本场目标 card clear of the map's first row (and the column labels); drawn tags never overlap.
func a2_goal_and_tags(tag: String) -> void:
	var gr: Rect2 = fm.goal_card.get_global_rect()
	var vo: Vector2 = fm.view.get_global_rect().position
	var mr: Rect2i = fm.view.map_rect()
	var row0 := Rect2(vo + Vector2(mr.position), Vector2(mr.size.x, fm.view.basis.cell_size().y))
	var hdr := Rect2(vo, Vector2(fm.view.size.x, fm.view.hdr_h))
	# UI-IMPL-R3 S1b ledger #9: the main screen shows no 本场目标 card (text still computed).
	ok(tag + ": goal card hidden, goal text kept", not fm.goal_card.is_visible_in_tree() and fm.goal_label.text.begins_with("本场目标"))
	tags_disjoint(tag + " 75%")


func tags_disjoint(tag: String) -> void:
	var tags: Array = fm.overlay.model.get("tags", [])
	var hit: Array = []
	for i in tags.size():
		for j in range(i + 1, tags.size()):
			if tags[i]["box"].intersects(tags[j]["box"]):
				hit.append([tags[i]["id"], tags[j]["id"]])
	eq(tag + ": overlay tags do not overlap", hit, [])


## A2 build detail, R3 S1b (mockup A-02): title 建造<name> + coin price, 底座占地 / 设备参数 / 供电路径
## cards, the long text and rules only under the body (not shown), footer 取消 / 确认放置.
## (was: hero icon, 2x2 造价 / 占地 / 出力 / 热度, visible 放置规则 section; UI-IMPL-R3 S1b ledger #7)
func a2_build_detail(tag: String) -> void:
	var d: Dictionary = fm.panel.detail
	eq(tag + ": build title / price", [fm.panel.title.text, fm.panel.hero_sub.text, fm.panel.hero_coin.is_visible_in_tree()], ["建造风力发电机", "360", true])
	eq(tag + ": build cards", [fm.panel.foot_card.is_visible_in_tree(), fm.panel.foot_chip.text, fm.panel.params_card.is_visible_in_tree()], [true, "1×1", true])
	eq(tag + ": build params", d.get("params", []).map(func(x): return x[0]), ["额定出力", "热量", "寿命"])
	eq(tag + ": build params values", [d["params"][0][1], d["params"][2][1]], ["24 电量/秒", "%d 秒" % cat.kinds["G1"]["life_running_s"]])
	ok(tag + ": build heat value from the economy", String(d["params"][1][1]).begins_with("+") and String(d["params"][1][1]).ends_with("热量/秒"), d.get("params"))
	eq(tag + ": 放置规则 kept in the model, not shown", [fm.panel.section_title.text, fm.panel.section_title.is_visible_in_tree()], ["放置规则", false])
	ok(tag + ": build body keeps the price / footprint text", fm.panel.body.text.contains("价格 360 金币") and fm.panel.body.text.contains("占格 1 格"), fm.panel.body.text)
	ok(tag + ": build footer 取消 / 确认放置; no 定位 / move / clear",
		fm.panel.cancel_build_btn.is_visible_in_tree() and fm.panel.confirm_build_btn.is_visible_in_tree()
		and not fm.panel.locate_btn.visible and not fm.panel.move_btn.visible and not fm.panel.clear_btn.visible)
	text_audit(tag + " build detail", [["panel", fm.panel]])
	eq(tag + ": build detail: no clipped panel text", clipped_texts(fm.panel), [])
	# UI-IMPL-R3 S1c ledger #19: the R3 footer is its own area; key hints are in the status bar.
	ok(tag + ": build: no panel hint (keys in the status bar), footer separated", not fm.panel.hint.visible and fm.panel.footer_sep.is_visible_in_tree())


## A2 locked kinds: one disabled card per locked kind with its technology (no single paragraph).
func a2_locked_cards(tag: String) -> void:
	var locked: Array = []
	var fails: Array = []
	for k in cat.kind_order:
		var kd: Dictionary = cat.kinds[k]
		var lc: Button = fm.menu.locked_card(k)
		var unlocked: bool = kd["unlock"] in fm.session.world["researched"]
		if unlocked:
			if lc.visible: fails.append([k, "unlocked kind has a locked card"])
			continue
		locked.append(k)
		# UI-IMPL-R3 S1c ledger #18 (D2): the locked card's second line ends with "需 <tech>"; the tooltip
		# names the tech (was: Button text "G2 太阳能阵列\n需 T3-00 时段与容量管理").
		var cm: Dictionary = fm.menu.card_model(k)
		var line: String = fm.menu._cards[lc.name]["line"].text
		# UI-IMPL-R3 S3 ledger #28 (BUILD-LOCKED): the locked card opens its conditions, so it is not
		# disabled any more (was lc.disabled); it is dimmed and never builds.
		if not (lc.is_visible_in_tree() and not lc.disabled and lc.focus_mode == Control.FOCUS_NONE and cm.get("locked", false)
				and line.ends_with("需 " + kd["unlock"]) and lc.tooltip_text.contains(cat.nodes[kd["unlock"]]["name"]) and not fm.menu.button(k).visible):
			fails.append([k, lc.visible, lc.disabled, line, lc.tooltip_text])
	ok(tag + ": some kinds locked in the fixture", locked.size() >= 3, locked)
	eq(tag + ": each locked kind = its own disabled card with its tech", fails, [])
	eq(tag + ": locked heading only (no paragraph)", fm.menu._locked.text, "未解锁 · %d" % locked.size())
	ok(tag + ": locked cards show T2/T3 techs", locked.any(func(k): return String(cat.kinds[k]["unlock"]).begins_with("T2-"))
		and locked.any(func(k): return String(cat.kinds[k]["unlock"]).begins_with("T3-")), locked.map(func(k): return cat.kinds[k]["unlock"]))


## A2 selected detail, R3 S1b (mockup A-03): title <name>, 已建设 · level · status, 底座占地 / 设备参数 /
## 供电路径 cards, footer 移动 / 暂停发电 / 升级; 维修 only when it can be done; 定位 / 取消选中 / text under 更多.
## (was: hero icon, 2x2, visible 电网连接, grouped 6 actions; UI-IMPL-R3 S1b ledger #8)
func a2_selected_detail(tag: String) -> void:
	var d: Dictionary = fm.panel.detail
	var g1: Dictionary = World.device(fm.session.world, dev("G1"))
	eq(tag + ": selected title", fm.panel.title.text, "风力发电机")
	# R9g14 (r9-design-a3-response §7: L{n} -> 等级 {n}, real level; was "已建设 · L0 · ").
	# R9g14b2 (pages-r3/A-03, decision 7): 已建设 · <status> without the level (level 0 stays in the body, line below).
	ok(tag + ": selected sub 已建设 · status (no level)", fm.panel.hero_sub.is_visible_in_tree() and fm.panel.hero_sub.text.begins_with("已建设 · ") and not fm.panel.hero_sub.text.contains("等级"), fm.panel.hero_sub.text)
	eq(tag + ": selected params", d.get("params", []).map(func(x): return x[0]), ["额定出力", "热量", "剩余寿命"])
	ok(tag + ": selected params from the world", d["params"][1][1] == "%s 热量" % fm._h(g1["heat_mH"])
		and d["params"][2][1] == "%d 秒" % (g1["life_ms"] / 1000), d.get("params"))
	eq(tag + ": 电网连接 kept in the model, not shown in the panel", [fm.panel.section_title.text, fm.panel.section_title.is_visible_in_tree()], ["电网连接", false])
	ok(tag + ": footer 移动 / 暂停发电 / 升级", fm.panel.move_btn.is_visible_in_tree() and fm.panel.gen_btn.is_visible_in_tree()
		and fm.panel.upgrade_btn.is_visible_in_tree() and absf(fm.panel.move_btn.get_global_rect().position.y - fm.panel.upgrade_btn.get_global_rect().position.y) < 1)
	# UI-IMPL-R3 S2 ledger #24 (review S1c P2): no resident 更多 row; 设备详情… opens the 设备 page on
	# this device (was: 更多 ▾ expanding 定位 / 取消选中 / the long text in the panel).
	ok(tag + ": 维修 hidden while not needed; 定位 / 取消选中 / long text not in the panel; 设备详情… shown",
		not fm.panel.repair_btn.visible and not fm.panel.locate_btn.visible and not fm.panel.clear_btn.visible
		and not fm.panel.body.is_visible_in_tree() and fm.panel.detail_btn.is_visible_in_tree())
	eq(tag + ": gen button text", fm.panel.gen_btn.text, "暂停发电")
	ok(tag + ": detail text kept for the 设备 page (anchor / level / status)", fm.panel.body.text.contains("格锚 C3") and fm.panel.body.text.contains("等级 0 · 已付") and fm.panel.body.text.contains("状态 正常"), fm.panel.body.text)
	text_audit(tag + " selected detail", [["panel", fm.panel]])
	eq(tag + ": selected detail: no clipped panel text", clipped_texts(fm.panel), [])
	for b in [fm.panel.upgrade_btn, fm.panel.gen_btn, fm.panel.move_btn, fm.panel.detail_btn]:
		ok(tag + ": action inside the panel and window: " + b.name, fm.panel.get_global_rect().grow(0.5).encloses(b.get_global_rect()) and inside(b), b.get_global_rect())
	ok(tag + ": selected: no panel hint (keys in the status bar), footer separated", not fm.panel.hint.visible and fm.panel.footer_sep.is_visible_in_tree())
	var sel_id: int = fm.selected
	fm.panel.detail_btn.pressed.emit()
	await still_frames(2)
	eq(tag + ": 设备详情… opens the 设备 page on this device", [fm.information.visible, fm.information.page, fm.information.device_id], [true, "devices", sel_id])
	fm.information.close()
	await still_frames(1)
	if fm.selected != sel_id:
		fm.h_select(sel_id)
		await still_frames(1)


## The overlay never takes the pointer: a real click on the G1 node centre selects G1 through it, and a
## wheel over the node zooms the map.
func a1_overlay() -> void:
	begin("A1-overlay")
	var d := seed_dir("a1-overlay", a1_world())
	await mount_args(d, Vector2i(1280, 720), 100, ["--theme=day"])
	fm.set_process(false)
	await still_frames(3)
	eq("overlay mouse filter", fm.overlay.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	for n in [fm.map_hud, fm.goal_card, fm.toast_stack]:
		eq("HUD container passes the pointer: " + n.name, n.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	var node: Dictionary = {}
	for n in fm.overlay.model["nodes"]:
		if n["id"] == dev("G1"):
			node = n
	ok("overlay has a G1 node", not node.is_empty(), fm.overlay.model)
	eq("overlay nodes = the field's devices", fm.overlay.model["nodes"].size(), 5)
	ok("overlay marks the missing link stages", fm.overlay.model["missing"].has("降压") and fm.overlay.model["missing"].has("配电"))
	ok("overlay draws a broken link (未接通)", fm.overlay.model["links"].any(func(l): return l["broken"]))
	if node.is_empty():
		await unmount_fm()
		return
	var p: Vector2 = fm.overlay.get_global_transform() * node["center"]
	eq("hit test at the node: the map view, not the overlay", vp.gui_get_hovered_control() if false else _hit(p), fm.view)
	await click_at(p)
	await still_frames(2)
	eq("click through the overlay selects G1 on the map", fm.selected, dev("G1"))
	ok("selected node highlighted", fm.overlay.selected == dev("G1"))
	var z0: int = fm.view.basis.zoom_pct()
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_WHEEL_UP
	e.pressed = true
	e.position = p
	e.global_position = p
	vp.push_input(e, true)
	await still_frames(2)
	ok("wheel over the node zooms the map", fm.view.basis.zoom_pct() > z0, [z0, fm.view.basis.zoom_pct()])
	await unmount_fm()


func _hit(p: Vector2) -> Control:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	vp.push_input(e, true)
	return vp.gui_get_hovered_control()


## Plan §4.2: build / selection hide the entry card and toasts without dismissing them.
func a1_hud_cards() -> void:
	begin("A1-hud")
	var w := World.new_world(cat, A0)
	var d := seed_dir("a1-hud", w)
	await mount_args(d, Vector2i(1280, 720), 100, ["--theme=day"])
	fm.set_process(false)
	await still_frames(3)
	ok("entry card offered on a new save", fm.tutorial_card.visible)
	fm.completion_shown = {"achievements": ["A01"], "tutorials": []}
	fm._refresh_completions()
	await still_frames(1)
	ok("completion waiting behind 通知 (R9g-2: no card over the map)", (not fm.completion_bar.visible and fm.unread_notice != ""))
	# UI-IMPL-R3 S1b ledger #10: docked strip under the map, full map-column width (was: card over the map).
	var mr: Rect2 = fm.map_area.get_global_rect()
	var tr: Rect2 = fm.tutorial_card.get_global_rect()
	ok("tutorial strip docked under the map, full width, not over it", tr.position.y >= mr.end.y - 0.5
		and absf(tr.size.x - mr.size.x) < 1 and absf(tr.position.x - mr.position.x) < 1, [tr, mr])
	# R9g-2 (R9d4 §1.3): no notice card over the map; the 通知 entry shows the unread dot and the text.
	ok("no notice card over the map; 通知 unread dot + tooltip", not fm.completion_bar.is_visible_in_tree() and not fm.offline_toast.is_visible_in_tree()
		and fm.top_notify_btn.get_node("UnreadDot").visible and fm.top_notify_btn.tooltip_text.contains(fm.completion_label.text), fm.top_notify_btn.tooltip_text)
	fm.menu.button("G1").pressed.emit()
	await still_frames(2)
	# UI-IMPL-R3 S1b ledger #10: the docked tutorial strip stays while building (map size stable); toasts hide.
	ok("build: strip kept, toast hidden", fm.tutorial_card.visible and not fm.completion_bar.visible)
	ok("build: not dismissed", not fm._tut_card_dismissed and fm.completion_label.text != "")
	fm.input.end_build()
	await still_frames(2)
	ok("after build: card and the unread completion back", fm.tutorial_card.visible and (not fm.completion_bar.visible and fm.unread_notice != ""))
	fm.completion_close.pressed.emit()
	await still_frames(1)
	ok("知道了 dismisses the toast", not fm.completion_bar.visible and fm.completion_label.text == "")
	await unmount_fm()


## Every field fits at 全场 in the 1280 / 1920 default map column (LayoutSpec.fit_pct on the real view).
func a1_fields_fit() -> void:
	begin("A1-fields")
	var w := World.new_world(cat, A0)
	for f in cat.field_order:
		World.field_rec(w, f)["enabled"] = true
	for win in A1_WINDOWS:
		for pct in A1_SCALES:
			var d := seed_dir("a1-fields-%dx%d-%d" % [win.x, win.y, pct], w)
			await mount_args(d, win, pct, ["--theme=day"])
			fm.set_process(false)
			await still_frames(2)
			eq("fields tabs: six enabled fields", fm.field_tabs.get_child_count(), 6)
			for f in cat.field_order:
				fm._switch_field(f)
				await still_frames(1)
				fm.fit_btn.pressed.emit()
				await still_frames(1)
				var ms: Vector2i = fm.view.basis.map_size()
				var mr: Rect2i = fm.view.map_rect()
				var mg: int = LayoutSpec.metrics(Vector2(win), fm.ui_scale)["margin"]
				ok("%dx%d@%d %s whole field fits" % [win.x, win.y, pct, f], fm.fid == f and ms.x <= mr.size.x - 2 * mg
					and ms.y <= mr.size.y - 2 * mg and fm.view.basis.origin.x >= mr.position.x and fm.view.basis.origin.y >= mr.position.y,
					[fm.fid, ms, mr, fm.view.basis.zoom_pct()])
			await unmount_fm()


## A3: round nodes and power links hidden by default; hover / selection show them; far view (below
## DOT_MIN_CELL px per cell) shows one small status dot per device instead of round nodes.
func a1_overlay_polish() -> void:
	begin("A1-overlay-polish")
	var d := seed_dir("a1-overlay-polish", a1_world())
	await mount_args(d, Vector2i(1280, 720), 100, ["--theme=day"])
	fm.set_process(false)
	await still_frames(3)
	ok("default: no round nodes drawn", (fm.overlay.model.get("nodes_drawn", []) as Array).is_empty(), fm.overlay.model)
	eq("default: no power links drawn", fm.overlay.model.get("links_drawn", true), false)
	ok("default (near zoom): no far-view dots", (fm.overlay.model.get("dots", []) as Array).is_empty())
	var node: Dictionary = {}
	for n in fm.overlay.model["nodes"]:
		if n["id"] == dev("G1"):
			node = n
	# Synthetic motion events are not routed to _gui_input by SubViewport.push_input in this harness
	# (presses are; see a1_overlay), so the hover is driven the same way ft09 does: set the hover cell,
	# which emits hover_changed -> _refresh_status -> overlay.hover_id (the real signal chain).
	fm.view._set_hover(fm.view.basis.cell_at(node["center"]))
	await still_frames(2)
	eq("hover: the hovered device id reaches the overlay", fm.overlay.hover_id, dev("G1"))
	# UI-IMPL-R3 S3 ledger #29 (BUILD-HOVER): one name tip drawn by the FieldView (name · status) under the
	# footprint; the overlay draws no hover node / tag (was: round node + overlay tag).
	eq("hover: no overlay round node", fm.overlay.model.get("nodes_drawn", []), [])
	eq("hover: links still hidden (no build / selection)", fm.overlay.model.get("links_drawn", true), false)
	ok("hover: one name tip (name · status) from the FieldView", fm.view.hover_tag.begins_with("风力发电机 · ") and fm.overlay.model.get("tags", []).is_empty(), fm.view.hover_tag)
	var p: Vector2 = fm.overlay.get_global_transform() * node["center"]
	await click_at(p)
	await still_frames(2)
	eq("click still selects the device through the overlay", fm.selected, dev("G1"))
	# UI-IMPL-R3 S1b ledger #11: the selection is the FieldView footprint frame only (was: round node + links).
	eq("selected: no round node / tag (footprint frame instead)", [fm.overlay.model.get("nodes_drawn", []), fm.overlay.model.get("tags", []).size()], [[], 0])
	eq("selected: power links hidden", fm.overlay.model.get("links_drawn", true), false)
	eq("selected: footprint frame drawn on G1", fm.view.selection_model.get("id"), dev("G1"))
	ok("selected: the selection ring node is highlighted", fm.overlay.selected == dev("G1"))
	fm.h_select(0)
	await still_frames(2)
	eq("deselect: links hidden again", fm.overlay.model.get("links_drawn", true), false)
	# Far view: force a fit step below DOT_MIN_CELL and expect one status dot per device, no round nodes.
	fm.view.basis.zi = -1
	fm.view.basis.fit = 30
	fm.view.basis.clamp_to(fm.view.map_rect())
	fm.view.queue_redraw()
	await still_frames(2)
	var cw: float = fm.view.basis.cell_size().x
	if cw < fm.overlay.DOT_MIN_CELL * fm.ui_scale:
		eq("far view: one status dot per device", (fm.overlay.model.get("dots", []) as Array).size(), 5)
		ok("far view: no round nodes in dot mode", (fm.overlay.model.get("nodes_drawn", []) as Array).is_empty())
	else:
		ok("far view: no dots above the threshold", (fm.overlay.model.get("dots", []) as Array).is_empty())
	# Building shows the links (建造) without any selection.
	fm.nav_build_btn.pressed.emit()
	await still_frames(2)
	fm.menu.button("G1").pressed.emit()
	await still_frames(2)
	# UI-IMPL-R3 S1b ledger #11: no power links while building (A-02); the 电网 switch still shows them.
	eq("build: power links hidden", fm.overlay.model.get("links_drawn", true), false)
	fm.overlay.power_visible = true
	fm.overlay.queue_redraw()
	await still_frames(1)
	eq("电网 switch: power links drawn", fm.overlay.model.get("links_drawn", false), true)
	fm.overlay.power_visible = false
	fm.input.end_build()
	await unmount_fm()


## A3: unpurchased expansion zones carry soft fog (no corner brackets / 未购 outlines); hover shows a
## price chip and the status line price; a click opens the purchase dialog; buying fades the fog;
## owned / central mask and buildability (World.land) never change.
func a1_fog() -> void:
	begin("A1-fog")
	var w := a1_world()
	w["researched"].append("T1-01")  # E1 purchasable in this isolated fixture
	var d := seed_dir("a1-fog", w)
	await mount_args(d, Vector2i(1280, 720), 100, ["--theme=day"])
	fm.set_process(false)
	await still_frames(3)
	var f: Dictionary = cat.fields["F01"]
	# The fog covers exactly the unpurchased mask cells: never owned land, the central mask or terrain.
	var fog_cells := {}
	for e in fm.view.fog_model.get("fogged", []):
		for c in e["cells"]:
			fog_cells[c] = e["eid"]
	var unp := {}
	for y in f["h"]:
		for x in f["w"]:
			var l := World.land(cat, fm.session.world, "F01", x, y)
			if l["state"] == "unpurchased":
				unp[Vector2i(x, y)] = l["eid"]
	eq("fog covers exactly the unpurchased cells", fog_cells, unp)
	ok("both expansions fogged", (fm.view.fog_model["fogged"] as Array).any(func(e): return e["eid"] == "F01-E1")
		and (fm.view.fog_model["fogged"] as Array).any(func(e): return e["eid"] == "F01-E2"), fm.view.fog_model)
	# Hover a fogged cell: price chip + status line price.
	var e1_cells: Array = []
	for e in fm.view.fog_model["fogged"]:
		if e["eid"] == "F01-E1":
			e1_cells.append_array(e["cells"])
	var hc: Vector2i = e1_cells[0]
	# Hover driven directly (synthetic motion is not routed in this harness; presses are — see
	# a1_overlay_polish), through the real hover_changed -> _refresh_status chain.
	fm.view._set_hover(hc)
	await still_frames(2)
	var chips: Array = fm.view.fog_model.get("chips", [])
	ok("hover fog: price chip shown", chips.size() == 1 and chips[0]["eid"] == "F01-E1" and chips[0]["text"] == "E1 · 492 金币", chips)
	ok("hover fog: status line carries the price", fm.hover_label.text.contains("E1 · 492 金币"), fm.hover_label.text)
	# Click the fogged cell: the purchase dialog opens for that zone; no device gets selected.
	var hp: Vector2 = fm.view.get_global_transform() * Rect2(fm.view.basis.cell_rect(hc.x, hc.y)).get_center()
	await click_at(hp)
	await still_frames(2)
	ok("click fog: purchase dialog opens for the zone", fm.dialog.visible and fm.dialog.eid == "F01-E1")
	eq("click fog: no device selected", fm.selected, 0)
	fm.dialog.close()
	await still_frames(1)
	# Buy through the real dialog path: the fog fades out; E2 stays fogged; land truth unchanged.
	fm._open_expansion("F01-E1")
	await still_frames(1)
	ok("dialog confirm enabled (tech + coins)", not fm.dialog.ok_btn.disabled, fm.dialog.info.text)
	fm.dialog.ok_btn.pressed.emit()
	await still_frames(3)
	ok("purchase applied to the world", "F01-E1" in World.field_rec(fm.session.world, "F01")["expansions_bought"])
	ok("bought zone no longer fully fogged (only a fading ghost may remain)",
		not (fm.view.fog_model["fogged"] as Array).any(func(e): return e["eid"] == "F01-E1" and not e.get("ghost", false)), fm.view.fog_model)
	ok("E2 still fogged", (fm.view.fog_model["fogged"] as Array).any(func(e): return e["eid"] == "F01-E2"))
	fm.view.fog_fade_tick(fm.view.FOG_FADE_S)
	await still_frames(1)
	ok("fog fade removes the ghost", not ("F01-E1" in fm.view.fog_model.get("ghost_eids", [])), fm.view.fog_model)
	eq("bought zone cells now buildable", World.land(cat, fm.session.world, "F01", hc.x, hc.y)["state"], "buildable")
	eq("central mask still buildable", World.land(cat, fm.session.world, "F01", 2, 2)["state"], "buildable")
	eq("buildability source untouched: land cells grew by the expansion's cells only",
		World.land_cells(cat, fm.session.world, "F01"), World.land_cells(cat, w, "F01") + cat.expansions["F01-E1"]["cells"])
	await unmount_fm()
