extends RefCounted
## Local, bounded paragraph layout. The host keeps its copy, font and outer geometry; only the
## copy candidate uses zero added margin and audits the original label width. An unresolved
## measurement is exposed, never called a pass.
const WJ := "\u2060"
const NBSP := "\u00a0"
const ZWSP := "\u200b"
const TAIL_SKIP := "，。；：、！？…）》」』〕】”’)]!?.,;: \t" + WJ + NBSP + ZWSP
const META := "cjk_layout_state"
static var _runs: RegEx = RegEx.create_from_string("[A-Za-z0-9](?:[A-Za-z0-9:.,%\\-–\u2060]*[A-Za-z0-9%])?")
static var _bad_start: RegEx = RegEx.create_from_string("^[×→，。；：、）》」』”’！？%…–]")


static func _han(c: String) -> bool:
	var u := c.unicode_at(0)
	return (u >= 0x4e00 and u <= 0x9fff) or (u >= 0x3400 and u <= 0x4dbf) or (u >= 0xf900 and u <= 0xfaff)


static func join_tail(text: String) -> String:
	var paragraphs := text.split("\n")
	for k in paragraphs.size():
		var p: String = paragraphs[k]
		var i := p.length() - 1
		while i >= 0 and TAIL_SKIP.contains(p[i]): i -= 1
		if i >= 1 and _han(p[i]) and _han(p[i - 1]):
			paragraphs[k] = p.substr(0, i) + WJ + p.substr(i)
	return "\n".join(paragraphs)


## Measure all paragraphs once, then try the smallest inset first. WORD_SMART may use an adaptive
## break for an oversized unit; explicitly reject such joins / Latin runs and illegal line starts.
static func measure(text: String, font: Font, fs: int, width: float, max_inset := -1) -> Dictionary:
	var ts := TextServerManager.get_primary_interface()
	var paragraphs: Array = []
	for p in text.split("\n"):
		var rid := ts.create_shaped_text()
		ts.shaped_text_add_string(rid, p, font.get_rids(), fs, font.get_opentype_features())
		paragraphs.append([p, rid, _runs.search_all(p)])
	var best := {"inset": 0, "resolved": false, "problems": ["no positive content width"], "max_gap": INF}
	var best_score := INF
	var limit := fs * 2 if max_inset < 0 else max_inset
	for inset in range(limit + 1):
		var available := width - inset
		if available <= 0.0: break
		var gap := 0.0
		var bad: Array = []
		for p in paragraphs:
			var text_: String = p[0]
			var br := ts.shaped_text_get_line_breaks(p[1], available, 0, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE)
			for i in range(0, br.size(), 2):
				var start: int = br[i]
				if i > 0:
					if text_[start - 1] in [WJ, NBSP] or (start < text_.length() and text_[start] in [WJ, NBSP]):
						bad.append("joined unit split")
					for run in p[2]:
						if start > run.get_start() and start < run.get_end(): bad.append("Latin/digit split")
					var rest := text_.substr(start).replace(WJ, "").replace(ZWSP, "").strip_edges()
					if _bad_start.search(rest) != null: bad.append("illegal line start")
				if i + 2 < br.size():
					var line := text_.substr(start, br[i + 1] - start).strip_edges(false, true)
					gap = maxf(gap, available - font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
		var score := bad.size() * (width + fs) + gap
		var resolved := bad.is_empty() and gap < 2.0 * fs
		if score < best_score or resolved:
			best_score = score
			best = {"inset": inset, "resolved": resolved, "problems": bad, "max_gap": gap}
		if resolved: break
	for p in paragraphs: ts.free_rid(p[1])
	if not best["resolved"] and best["max_gap"] >= 2.0 * fs:
		best["problems"].append("nonfinal gap >= 2 em")
	return best


static func attach(label: Label, formatter := Callable()) -> void:
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if label.has_meta(META):
		if formatter.is_valid(): label.get_meta(META)["formatter"] = formatter
		return
	label.set_meta(META, {"queued": false, "busy": false, "theme_dirty": true, "key": "", "owned": null, "formatter": formatter})
	for signal_ in [label.resized, label.visibility_changed, label.minimum_size_changed, label.tree_entered]:
		signal_.connect(request.bind(label))
	label.theme_changed.connect(request.bind(label, true))
	request(label)


static func set_text(label: Label, protected_text: String) -> void:
	attach(label)
	label.text = join_tail(protected_text)
	request(label)


static func request(label: Label, theme_dirty := false) -> void:
	if not is_instance_valid(label) or not label.has_meta(META): return
	var state: Dictionary = label.get_meta(META)
	if state["busy"]: return
	state["theme_dirty"] = state["theme_dirty"] or theme_dirty
	if state["queued"]: return
	state["queued"] = true
	_after_layout.call_deferred(label)


static func _after_layout(label) -> void:
	if not is_instance_valid(label): return
	if not label.is_inside_tree():
		label.get_meta(META)["queued"] = false
		return
	# A newly shown container may still have its provisional one-pixel width until its sort runs.
	await label.get_tree().process_frame
	if not is_instance_valid(label): return
	fit(label)


static func fit(label: Label) -> void:
	if not is_instance_valid(label) or not label.has_meta(META): return
	var state: Dictionary = label.get_meta(META)
	state["queued"] = false
	if not label.is_visible_in_tree() or label.size.x <= 0.0: return
	var font := label.get_theme_font("font")
	var fs := label.get_theme_font_size("font_size")
	var formatter: Callable = state["formatter"]
	var text := join_tail(formatter.call(label.text) if formatter.is_valid() else label.text)
	var key := "%s|%s|%d|%d" % [text, label.size.x, fs, font.get_instance_id()]
	if key == state["key"] and not state["theme_dirty"]: return
	state["busy"] = true
	# Temporarily restore the original style to resolve a changed inherited theme accurately. Signals
	# caused by our own override are ignored while busy; deferred size changes hit the cache above.
	if state["owned"] != null and label.get_theme_stylebox("normal") == state["owned"]:
		if state.get("explicit", false): label.add_theme_stylebox_override("normal", state["base"])
		else: label.remove_theme_stylebox_override("normal")
	var base := label.get_theme_stylebox("normal")
	state["explicit"] = label.has_theme_stylebox_override("normal")
	state["base"] = base
	state["owned"] = null
	label.text = text
	var base_right := base.get_margin(SIDE_RIGHT)
	var width := label.size.x - base.get_margin(SIDE_LEFT) - base_right
	# Budget from the original label box, including an existing right margin; never stack two fits.
	var result := measure(text, font, fs, width, 0)
	result["original_box_max_gap"] = result["max_gap"] + base_right
	if result["original_box_max_gap"] >= 2.0 * fs:
		result["resolved"] = false
		result["problems"].append("original box gap >= 2 em")
	result["base_right_margin"] = base_right
	result["total_right_margin"] = base_right + result["inset"]
	result["outer_width"] = label.size.x
	result["content_width"] = width - result["inset"]
	if result["inset"] > 0:
		var adjusted: StyleBox = base.duplicate()
		adjusted.content_margin_right = base.get_margin(SIDE_RIGHT) + result["inset"]
		state["owned"] = adjusted
		label.add_theme_stylebox_override("normal", adjusted)
	state["key"] = key
	state["theme_dirty"] = false
	state["busy"] = false
	state["measurement"] = result
	state["base_width"] = width
	state["fit_count"] = state.get("fit_count", 0) + 1
	if not result["resolved"]:
		_report_unresolved(label, key)


static func _report_unresolved(label: Label, key: String) -> void:
	# Keep the result immediately inspectable in metadata, but do not log a provisional container
	# width as a permanent failure. A genuinely unresolved stable consumer still produces a warning.
	for i in 2:
		if not is_instance_valid(label) or not label.is_inside_tree(): return
		await label.get_tree().process_frame
	if not is_instance_valid(label) or not label.is_visible_in_tree(): return
	var state: Dictionary = label.get_meta(META)
	if state["key"] == key and not state["measurement"]["resolved"]:
		push_warning("CJK layout unresolved at %s (width=%s): %s" % [label.get_path(), state["base_width"], state["measurement"]["problems"]])
