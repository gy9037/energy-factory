extends Control
## FT-10 T1b tutorial panel (contract v0.2.1 §5.1 tutorial_view / submit("tutorial") / TutorialUI.review).
## Modal overlay like ConfirmDialog. Shows one Session.tutorial_view() given by the host: guided, the R1–R4
## recommendation, resume_id, completed (saved or waiting for a save) / skipped / seen_help, storage state.
## The four actions are only requested (action_requested); the host submits them and shows the result
## (show_result). An action button is disabled with the reason T1a's Progress.tutorial_action gives for
## that view (dry run on a copy of the view, nothing written), or with the host's blocked text (not ready /
## a tutorial action queued). Review (复看) is UI memory only: it shows a step's goal and help titles,
## never submits, never changes guided or the world. Goals are shown only for completed, skipped or current
## steps (not for steps not reached). Help bodies are in the help panel (FT-10 H): a help row has its
## title and 阅读… (opens that topic); the "已阅读" confirmation (seen_help) is only in the help panel,
## next to the body (FT-10 H-fix P2-1: no confirming here without opening the body).
## FT-10 T2: every step's completion is wired (no 未接入 note any more). TUT-08 completed reads 导览已阅 (not
## everything unlocked or mastered); its review shows the host's tour (tour, set before open / refresh: the
## real 22 / 16 / 6 counts and each field's next qualification from the published world) with one 定位 per
## field (locate_requested; the host closes this panel and locates through the help anchor table, nothing is
## bought or granted).

signal action_requested(action: String, subject: String)
## FT-10 H: 阅读… of a help row opens that help topic (the host's HelpUI, over this panel).
signal help_requested(help_id: String)
## FT-10 T2: 定位 of a TUT-08 tour row (a help anchor, region.field/Fxx); the host locates it.
signal locate_requested(anchor: String)
signal goal_tracked(goal_id: String)
signal closed

const Progress = preload("res://src/formal/model/progress.gd")
const TaskSystem = preload("res://src/formal/ui/task_system.gd")
const Reasons = preload("res://src/formal/ui/reasons.gd")
const UIArt = preload("res://src/formal/ui/ui_art.gd")
const R3 = preload("res://src/formal/ui/r3_style.gd")
var art_scale := 1.0

## Player-facing goal of each step (contract v0.2.1 §5.2 完成条件, in short).
const GOALS := {
	"TUT-01": "接通发电、四段电网和客户，让本场第一次真实售电；任意合法建造顺序和位置都可以。",
	"TUT-02": "发电设备寿命耗尽后自费维修（手动或自动维护），修完的同一台再次真实发电。",
	"TUT-03": "产出科研点并研究 T1-01，再把一台选中的设备真实升级到等级 1。",
	"TUT-04": "购买一块扩建土地，再通过建造、移动或布局让设备占用新增的格子。",
	"TUT-05": "研究 T2-01 后开启本场自动维护，并让储能的库存真实变化。",
	"TUT-06": "经历至少两个经营时段，储能各有一次实际充电和放电，并确认已阅读 H07、H08、H12。",
	"TUT-07": "启用 F02 且两场都真实售电；在布局里先保存图纸，再应用新布局，之后本场再售电。",
	"TUT-08": "确认已阅读 H14；只表示导览已阅，不代表全部解锁或已掌握。"}
## Related help per step (§5.2) and help titles (§6).
const STEP_HELP := {"TUT-01": ["H01", "H02"], "TUT-02": ["H03"], "TUT-03": ["H04", "H05"], "TUT-04": ["H06"],
	"TUT-05": ["H03", "H07"], "TUT-06": ["H07", "H08", "H12"], "TUT-07": ["H09", "H10"], "TUT-08": ["H14"]}
const HELP_TITLES := {"H01": "供电链", "H02": "占地与建造", "H03": "热／维护／救助", "H04": "科研与优先",
	"H05": "单座升级", "H06": "土地与启用", "H07": "储能", "H08": "需求／电价", "H09": "图纸与布局",
	"H10": "出售与资金", "H11": "保存与恢复", "H12": "两个时钟", "H13": "操作与辅助", "H14": "内容与版本"}
## FT-10 T2: TUT-08's completed wording (§5.2 导览已阅) and the note its review adds.
const TOUR_DONE := "导览已阅"
const TOUR_NOTE := "导览已阅只表示读过内容导览，不代表全部解锁或已掌握；不发放金币或科研点。"
const STORAGE_TEXT := {"saved": "教程进度已保存", "unsaved": "最近的经营进度尚未自动保存；在内存里完成的步骤保存后才提示",
	"pending": "保存故障：教程进度未保存，可重试（顶部“重试保存”）", "readonly": "只读：不能修改教程进度",
	"unavailable": "存档不可用：不能查看或修改教程进度"}

var cat = null
## id -> short name (the host's presentation names).
var names := {}
var view: Dictionary = {}
var blocked := ""
## The step under review (UI only), "" for none.
var review_id := ""
var title: Label
var task_tab := "main"
var tab_main_btn: Button
var tab_goals_btn: Button
var task_main_box: VBoxContainer
var task_goals_box: VBoxContainer
var task_rows := {}
var status: Label
var rows := {}
var review_title: Label
var review_text: Label
var help_rows := {}
## FT-10 T2: the host's TUT-08 tour, {lines: [String], fields: [fid]} ({} for none), and its box.
var tour: Dictionary = {}
var tour_box: VBoxContainer
var tour_text: Label
var tour_body: MarginContainer
var tour_buttons := {}
var result: Label
var skip_all_btn: Button
var close_btn: Button
var box: PanelContainer
var scroll: ScrollContainer
## R9g14b8 (B2b, C2-R9g14B7-g03-007): the host's left rail and right column; the box is centred between them when it
## fits there (it never half-covers the right column, as at 1920@150), else on the window as before.
var avoid_left: Control
var avoid_right: Control
## R9g14b9 (R2, C2-R9g14B8-FIRSTRUN-TUT-TITLE-SLIVER): the host's map tool row (map title, zoom, tool buttons) and the map
## area below it. When the placed box's top edge would fall inside the tool row (1280@100: box top 80 in the row 56–108,
## the title 71–93 showing only a 2–3 px sliver above the box), the box is centred on the map area instead when it fits
## there, so the whole row is on screen; elsewhere the box covers the row completely or stays clear of it (unchanged).
## cont1: place_area is the host's map column (MapStack); the box is centred in the column part below the tool row.
var avoid_top: Control
var place_area: Control
var _cc: CenterContainer
var last_closed_frame: int = -100
var last_close_click_msec: int = -10000


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton:
			dim.accept_event())
	add_child(dim)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cc)
	_cc = cc
	box = PanelContainer.new()
	box.name = "Box"
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#20262c")
	bg.content_margin_left = 12
	bg.content_margin_right = 12
	bg.content_margin_top = 8
	bg.content_margin_bottom = 8
	box.add_theme_stylebox_override("panel", bg)
	cc.add_child(box)
	var v := VBoxContainer.new()
	box.add_child(v)
	title = Label.new()
	title.name = "Title"
	title.text = "任务"
	v.add_child(title)
	var th := HBoxContainer.new()
	th.name = "TaskTabs"
	th.add_theme_constant_override("separation", 8)
	v.add_child(th)
	tab_main_btn = _button(th, "TabMain", "新手主线", func(): _switch_task_tab("main"))
	tab_main_btn.toggle_mode = true
	tab_goals_btn = _button(th, "TabGoals", "经营/建筑目标", func(): _switch_task_tab("goals"))
	tab_goals_btn.toggle_mode = true
	scroll = ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	v.add_child(scroll)
	# R9g14b8 (B2b, 12SLOT-locate / -tutorial): the review's first screen ends on a whole line and its scroll end starts
	# on one (at 1280@150 / 1920@150 the bottom of the review cut its first line under the title).
	R3.whole_lines(scroll)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 0)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	task_main_box = VBoxContainer.new()
	task_main_box.name = "TaskMainBox"
	task_main_box.add_theme_constant_override("separation", 6)
	body.add_child(task_main_box)
	task_goals_box = VBoxContainer.new()
	task_goals_box.name = "TaskGoalsBox"
	task_goals_box.add_theme_constant_override("separation", 6)
	task_goals_box.visible = false
	body.add_child(task_goals_box)
	for t in TaskSystem.MAIN_TASKS:
		_add_task_row(task_main_box, t, false)
	for g in TaskSystem.GOAL_TASKS:
		_add_task_row(task_goals_box, g, true)
	var legacy_sep := _wrap(body, "LegacyTutHeader")
	legacy_sep.text = "── 进阶经营教程与帮助索引 ──"
	status = _wrap(body, "Status")
	_wrap(body, "Note").text = "引导只给建议，不锁建造；复看只读，不会重置进度、不改变引导，也不改动游戏。"
	# The review sits above the steps so it is in view at 1280x720 @150%.
	var rb := VBoxContainer.new()
	rb.add_theme_constant_override("separation", 0)
	rb.name = "ReviewBox"
	body.add_child(rb)
	review_title = _wrap(rb, "ReviewTitle")
	review_text = _wrap(rb, "ReviewText")
	for hid in Progress.HELP_IDS:
		var h := HBoxContainer.new()
		h.name = "Help_" + hid
		rb.add_child(h)
		var l := _wrap(h, "Text")
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var rd := _button(h, "ReadHelp", "阅读…", func(): help_requested.emit(hid))
		help_rows[hid] = {"row": h, "text": l, "read": rd}
	tour_box = VBoxContainer.new()
	tour_box.name = "Tour"
	rb.add_child(tour_box)
	# The tour changes with research / land ownership. Fit its current paragraphs inside the
	# existing scroll width instead of choosing a fixed inset that only fits a fresh save.
	tour_body = MarginContainer.new()
	tour_body.name = "TourBody"
	tour_body.add_theme_constant_override("margin_right", 0)
	tour_box.add_child(tour_body)
	tour_text = _wrap(tour_body, "TourText")
	var tf := HFlowContainer.new()
	tf.name = "TourLocate"
	tour_box.add_child(tf)
	for fid in ["F01", "F02", "F03", "F04", "F05", "F06"]:
		tour_buttons[fid] = _button(tf, "Locate_" + fid, "定位：区域页 · " + fid, func(): locate_requested.emit("region.field/" + fid))
	var end_review_btn := _button(rb, "EndReview", "结束复看", end_review)
	end_review_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	for id in Progress.TUT_IDS:
		var h := HBoxContainer.new()
		h.name = "Step_" + id
		body.add_child(h)
		var l := _wrap(h, "Text")
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var rv := _button(h, "Review", "复看", review.bind(id))
		var rs := _button(h, "Resume", "从这里开始", func(): action_requested.emit("resume_step", id))
		var sk := _button(h, "Skip", "跳过此步", func(): action_requested.emit("skip_step", id))
		rows[id] = {"text": l, "review": rv, "resume": rs, "skip": sk}
	result = _wrap(v, "Result")
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(hb)
	skip_all_btn = _button(hb, "SkipAll", "跳过全部引导", func(): action_requested.emit("skip_all", ""))
	close_btn = _button(hb, "Close", "关闭", close)
	close_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
	close_btn.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
			last_close_click_msec = Time.get_ticks_msec())
	resized.connect(_fit)
	_fit()


static func _wrap(parent: Node, n: String) -> Label:
	var l := Label.new()
	l.name = n
	R3.cjk_wrap(l)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(l)
	return l


static func _button(parent: Node, n: String, t: String, f: Callable) -> Button:
	var b := Button.new()
	b.name = n
	b.text = t
	b.pressed.connect(f)
	parent.add_child(b)
	return b


func apply_compact_skin(s: float) -> void:
	var art = preload("res://src/formal/ui/ui_art.gd")
	# Preserve the pre-skin 12/8 absolute dialog padding and compact tutorial-only buttons.
	art.panel(box, "dialog", s, Vector4(12/s, 8/s, 12/s, 8/s))
	var local_theme := Theme.new()
	local_theme.default_font_size = roundi(16*s)
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		local_theme.set_stylebox(state, "Button", art.style("button-"+state, s, Vector4(4,2/s,4,2/s)))
	local_theme.set_stylebox("hover_pressed", "Button", art.style("button-pressed", s, Vector4(4,2/s,4,2/s)))
	theme = local_theme
	art_scale = s
	_refresh_symbols()


func _fit() -> void:
	if box == null:
		return
	var scale_ := get_theme_default_font_size() / 16.0
	box.custom_minimum_size = Vector2(minf(860 * scale_, maxf(0, size.x - 48)), minf(560 * scale_, maxf(0, size.y - 48)))
	var lo := 0.0
	var hi := size.x
	var x0: float = get_global_rect().position.x
	if is_instance_valid(avoid_left) and avoid_left.is_visible_in_tree():
		lo = avoid_left.get_global_rect().end.x - x0
	if is_instance_valid(avoid_right) and avoid_right.is_visible_in_tree():
		hi = avoid_right.get_global_rect().position.x - x0
	var bw: float = maxf(box.custom_minimum_size.x, box.get_combined_minimum_size().x)
	var left := (size.x - bw) / 2.0
	var inside := hi - lo >= bw and lo >= 0.0 and hi <= size.x
	# R9g14b10 (C1, batch-12 c / decision §16-3; B12 report.md:156-160): when the box does not fit between the rail and
	# the right column (1280@125 / 150), it goes into the map column instead of the window centre: free area = rail
	# right +8 … right column left −8, tool row bottom +8 … status bar top −8; width = min(its width, free width), height
	# = min(its height, free height); font sizes unchanged, the review scrolls inside (whole-line rule). Non-modal as
	# before. 1280@100 and 1920 (they fit) keep the batch-9 placement.
	var free := c1_area()
	if not inside and free.size.x > 0.0 and free.size.y > 0.0:
		box.custom_minimum_size = Vector2(minf(box.custom_minimum_size.x, free.size.x), minf(box.custom_minimum_size.y, free.size.y))
		var y0c: float = get_global_rect().position.y
		_cc.offset_left = free.position.x - x0
		_cc.offset_right = free.end.x - x0 - size.x
		_cc.offset_top = free.position.y - y0c
		_cc.offset_bottom = free.end.y - y0c - size.y
		c1_placed = true
		return
	c1_placed = false
	if inside and (left < lo - 0.5 or left + bw > hi + 0.5):
		_cc.offset_left = lo
		_cc.offset_right = hi - size.x
	else:
		_cc.offset_left = 0
		_cc.offset_right = 0
	# R9g14b9 (R2): vertical — never cut through the map tool row.
	_cc.offset_top = 0
	_cc.offset_bottom = 0
	var bh: float = maxf(box.custom_minimum_size.y, box.get_combined_minimum_size().y)
	var top := (size.y - bh) / 2.0
	var y0: float = get_global_rect().position.y
	if is_instance_valid(avoid_top) and avoid_top.is_visible_in_tree() and is_instance_valid(place_area) and place_area.is_visible_in_tree():
		var row := avoid_top.get_global_rect()
		var col := place_area.get_global_rect()
		# R9g14b9 cont1 (R2): the free band is the map column below the tool row (row bottom → column bottom: 1280@100
		# 108–680 = 572 px for the 560 px box, also at first run with the entry strip docked at the column bottom).
		var band_top: float = row.end.y
		var band_bot: float = col.end.y
		var cuts_row: bool = top + y0 > row.position.y + 0.5 and top + y0 < row.end.y - 0.5
		if cuts_row and bh <= band_bot - band_top and band_bot <= y0 + size.y + 0.5:
			_cc.offset_top = band_top - y0
			_cc.offset_bottom = band_bot - y0 - size.y


## R9g14b10 (C1): the free area in the map column (global rect), or an empty rect when the host parts are not there.
const C1_GAP := 8.0
var avoid_bottom: Control
var c1_placed := false
func c1_area() -> Rect2:
	for c in [avoid_left, avoid_right, avoid_top, avoid_bottom]:
		if not is_instance_valid(c) or not c.is_visible_in_tree():
			return Rect2()
	var x0: float = avoid_left.get_global_rect().end.x + C1_GAP
	var x1: float = avoid_right.get_global_rect().position.x - C1_GAP
	var y0: float = avoid_top.get_global_rect().end.y + C1_GAP
	var y1: float = avoid_bottom.get_global_rect().position.y - C1_GAP
	if x1 <= x0 or y1 <= y0:
		return Rect2()
	return Rect2(x0, y0, x1 - x0, y1 - y0)


func setup(cat_, names_: Dictionary) -> void:
	cat = cat_
	names = names_


## Shows the panel on v (focus on Close), or only refreshes it when it is already open.
func open(v: Dictionary, blocked_: String) -> void:
	result.text = ""
	refresh(v, blocked_)
	_fit()
	if not visible:
		visible = true
		close_btn.grab_focus()


func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		accept_event()


func _unhandled_input(ev: InputEvent) -> void:
	if visible and ev is InputEventMouseButton:
		if get_viewport() != null:
			get_viewport().set_input_as_handled()


func is_close_click_guarded() -> bool:
	if visible:
		return true
	if Engine.get_process_frames() - last_closed_frame <= 3:
		return true
	if last_close_click_msec >= 0 and (Time.get_ticks_msec() - last_close_click_msec) < 500:
		return true
	return false


func close() -> void:
	if visible:
		last_closed_frame = Engine.get_process_frames()
		last_close_click_msec = Time.get_ticks_msec()
		if get_viewport() != null:
			get_viewport().set_input_as_handled()
		visible = false
		review_id = ""
		closed.emit()


func _add_task_row(parent: Node, t: Dictionary, is_goal: bool = false) -> void:
	var p := PanelContainer.new()
	p.name = "Task_" + t["id"]
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#182028")
	sb.set_border_width_all(1)
	sb.border_color = Color("#344454")
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	p.add_theme_stylebox_override("panel", sb)
	parent.add_child(p)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	p.add_child(vb)
	var top := HBoxContainer.new()
	vb.add_child(top)
	var tl := _wrap(top, "TaskTitle")
	var st := Label.new()
	st.name = "TaskState"
	top.add_child(st)
	var desc := _wrap(vb, "TaskDesc")
	var prog: Label = null
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	vb.add_child(foot)
	var rew := _wrap(foot, "TaskReward")
	var track_btn: Button = null
	if is_goal:
		prog = _wrap(vb, "TaskProgress")
		prog.add_theme_color_override("font_color", Color("#9fd4e8"))
		vb.move_child(prog, vb.get_child_count() - 2)
		var gid: String = t["id"]
		track_btn = _button(foot, "Track_" + gid, "追踪此目标", func(): goal_tracked.emit(gid))
		track_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
		track_btn.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
				last_close_click_msec = Time.get_ticks_msec())
		track_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	task_rows[t["id"]] = {"panel": p, "style": sb, "title": tl, "state": st, "desc": desc, "progress": prog, "reward": rew, "track": track_btn}


func _switch_task_tab(tab: String) -> void:
	task_tab = tab
	tab_main_btn.button_pressed = tab == "main"
	tab_goals_btn.button_pressed = tab == "goals"
	task_main_box.visible = tab == "main"
	task_goals_box.visible = tab == "goals"


func show_goals_tab() -> void:
	_switch_task_tab("goals")
	if scroll != null:
		scroll.scroll_vertical = 0


func first_uncompleted_goal_track_button() -> Button:
	for g in TaskSystem.GOAL_TASKS:
		var row: Dictionary = task_rows.get(g["id"], {})
		var tb: Button = row.get("track")
		if tb != null and tb.visible and not tb.disabled:
			return tb
	return null


func refresh_tasks(eval: Dictionary) -> void:
	var cur = eval.get("current_step")
	var cur_id: String = cur["id"] if cur != null else ""
	var main_done := 0
	var main_arr: Array = eval.get("main", [])
	for r in main_arr:
		if r["done"]:
			main_done += 1
		var row: Dictionary = task_rows.get(r["id"], {})
		if row.is_empty():
			continue
		var active: bool = r["id"] == cur_id
		var main_total: int = maxi(1, main_arr.size())
		row["title"].text = "第 %d/%d 步 · %s" % [r["step"], main_total, r["title"]]
		row["desc"].text = r["desc"]
		row["reward"].text = "启动奖励：" + TaskSystem.reward_text(r)
		var sb: StyleBoxFlat = row["style"]
		if r["done"]:
			row["state"].text = "已完成 · 已领奖" if r.get("claimed", false) else "已完成"
			row["state"].add_theme_color_override("font_color", R3.TONE_TEXT["ok"])
			sb.border_color = Color("#3a6e4c")
		elif active:
			row["state"].text = "当前目标"
			row["state"].add_theme_color_override("font_color", R3.C_GOLD)
			sb.border_color = Color("#efb864")
		else:
			row["state"].text = "待解锁"
			row["state"].add_theme_color_override("font_color", Color("#9aa7b4"))
			sb.border_color = Color("#344454")
	var goal_done := 0
	var goal_arr: Array = eval.get("goals", [])
	for g in goal_arr:
		if g["done"]:
			goal_done += 1
		var row: Dictionary = task_rows.get(g["id"], {})
		if row.is_empty():
			continue
		row["title"].text = g["title"]
		row["desc"].text = g["desc"]
		if row.get("progress") != null:
			row["progress"].text = str(g.get("progress_text", ""))
		row["reward"].text = "目标奖励：" + TaskSystem.reward_text(g)
		var sb: StyleBoxFlat = row["style"]
		var tb: Button = row.get("track")
		if g["done"]:
			row["state"].text = "已完成 · 已领奖" if g.get("claimed", false) else "已完成"
			row["state"].add_theme_color_override("font_color", R3.TONE_TEXT["ok"])
			sb.border_color = Color("#3a6e4c")
			if tb != null:
				tb.visible = false
				tb.disabled = true
		elif g.get("tracked", false):
			row["state"].text = "追踪中"
			row["state"].add_theme_color_override("font_color", R3.C_GOLD)
			sb.border_color = Color("#efb864")
			if tb != null:
				tb.visible = true
				tb.disabled = true
				tb.text = "当前追踪中"
		else:
			row["state"].text = "进行中"
			row["state"].add_theme_color_override("font_color", Color("#b8c4d0"))
			sb.border_color = Color("#344454")
			if tb != null:
				tb.visible = true
				tb.disabled = false
				tb.text = "追踪此目标"
	tab_main_btn.text = "新手主线 (%d/%d)" % [main_done, main_arr.size()]
	tab_goals_btn.text = "经营/建筑目标 (%d/%d)" % [goal_done, goal_arr.size()]
	_switch_task_tab(task_tab)


func restore_focus() -> void:
	close_btn.grab_focus()


func show_result(t: String) -> void:
	R3.cjk_text(result, t)
	UIArt.label_icon(result, "info" if t != "" else "", art_scale)


## TutorialUI.review(step_id): UI memory only (no Session command, no write).
func review(id: String) -> void:
	review_id = id
	refresh(view, blocked)
	scroll.scroll_vertical = 0


func end_review() -> void:
	review_id = ""
	refresh(view, blocked)
	close_btn.grab_focus()


func _name(id: String) -> String:
	return id + " " + names[id] if names.has(id) else id


## Compatibility measurement entry for the existing tour probes; production uses the shared
## Label adapter, so the outer TourBody keeps zero inset and never compounds a second fit.
static func tour_inset(text_: String, font: Font, font_size: int, width: float) -> int:
	return R3.CjkLayout.measure(text_, font, font_size, width)["inset"]


## The reason T1a gives for action on this view ("" when it would change something); a dry run on a copy.
func reason(action: String, subject: String) -> String:
	if not view.get("ok", false):
		return ""
	var t := {"completed": view["completed"].duplicate(), "skipped": view["skipped"].duplicate(),
		"seen_help": view["seen_help"].duplicate(), "guided": view["guided"], "resume_id": view["resume_id"]}
	var why := Progress.tutorial_action(t, action, subject)
	return "" if why.is_empty() else Reasons.join(cat, why)


func _gate(b: Button, action: String, subject: String) -> void:
	var why := blocked if blocked != "" else reason(action, subject)
	if not view.get("ok", false):
		why = Reasons.tutorial_join(cat, view.get("reasons", []))
	b.disabled = why != ""
	b.tooltip_text = why


func step_state(id: String) -> String:
	if id in view["completed"]:
		var done := TOUR_DONE if id == "TUT-08" else "已完成"
		return done if id in view["saved_completed"] else done + "（待保存）"
	if id in view["skipped"]:
		return "已跳过"
	if id == view["recommended"]:
		return "当前推荐"
	return "未完成"


## Reached: completed, skipped or the current recommendation (only these show their goal).
func reached(id: String) -> bool:
	return id in view["completed"] or id in view["skipped"] or id == view["recommended"]


## Display only: same precedence as step_state; unavailable is not pending.
func step_symbol(id: String) -> String:
	if not view.get("ok", false): return ""
	if id in view["completed"]: return "icon-check"
	if id in view["skipped"]: return "step-skipped"
	if id == view["recommended"]: return "step-current"
	return "step-pending"


func _refresh_symbols() -> void:
	UIArt.label_icon(status, "tutorial", art_scale)
	for id in rows:
		UIArt.label_symbol(rows[id]["text"], step_symbol(id), art_scale)
	UIArt.label_symbol(review_title, step_symbol(review_id) if review_id in rows else "", art_scale)
	for hid in help_rows:
		UIArt.label_icon(help_rows[hid]["text"], "check" if view.get("ok", false) and hid in view["seen_help"] else "help", art_scale)
	UIArt.label_icon(result, "info" if result.text != "" else "", art_scale)


func refresh(v: Dictionary, blocked_: String) -> void:
	view = v.duplicate(true)
	blocked = blocked_
	var ok: bool = view.get("ok", false)
	if not ok:
		R3.cjk_text(status, "教程进度不可用：" + Reasons.tutorial_join(cat, view.get("reasons", [])))
	else:
		var lines: PackedStringArray = []
		lines.append("引导：" + ("开启" if view["guided"] else "关闭（可在下方选择从某一步开始）"))
		lines.append("当前推荐：" + (_name(view["recommended"]) if view["recommended"] != null else "无"))
		lines.append("已完成 %d／8 · 已跳过 %d · 已阅读帮助 %d／14" % [view["completed"].size(), view["skipped"].size(), view["seen_help"].size()])
		lines.append(STORAGE_TEXT.get(view["storage_state"], view["storage_state"]))
		if view.get("legacy", false):
			lines.append("旧版存档：教程记录按默认显示，第一次修改教程时转为新版记录")
		R3.cjk_text(status, "\n".join(lines))
	for id in rows:
		var r: Dictionary = rows[id]
		R3.cjk_text(r["text"], _name(id) + "：" + (step_state(id) if ok else "—"))
		r["review"].disabled = not ok
		_gate(r["resume"], "resume_step", id)
		_gate(r["skip"], "skip_step", id)
	_gate(skip_all_btn, "skip_all", "")
	var rid := review_id if ok and review_id in rows else ""
	review_title.get_parent().visible = rid != ""
	if rid != "":
		R3.cjk_text(review_title, "复看 %s（%s）" % [_name(rid), step_state(rid)])
		if reached(rid):
			R3.cjk_text(review_text, GOALS[rid] + ("\n" + TOUR_NOTE if rid == "TUT-08" else ""))
		else:
			review_text.text = "尚未到达这一步；选择“从这里开始”后显示目标。"
	tour_box.visible = rid == "TUT-08" and reached(rid) and not tour.is_empty()
	if tour_box.visible:
		R3.cjk_text(tour_text, "\n".join(PackedStringArray(tour.get("lines", []))))
		for fid in tour_buttons:
			tour_buttons[fid].visible = fid in tour.get("fields", [])
	for hid in help_rows:
		var hr: Dictionary = help_rows[hid]
		hr["row"].visible = rid != "" and reached(rid) and hid in STEP_HELP[rid]
		if hr["row"].visible:
			R3.cjk_text(hr["text"], "%s %s：%s（%s）" % [hid, HELP_TITLES[hid], "已阅读" if hid in view["seen_help"] else "未确认",
				"正文见“阅读…”" if hid in view["seen_help"] else "点“阅读…”看正文，读完在帮助里标记已阅读"])
	_refresh_symbols()
