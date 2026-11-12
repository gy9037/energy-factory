extends SceneTree
## Batch10 D2/E2 probe (from batch-8 w3_probe): each batch-7 A4 copy tweak restored to the design original, measured with the b8 R3.cjk at the
## help body widths / sizes (B7_COMBOS) under the §12.2 standard (line start, number + unit, Latin / digit run,
## ≥ 2 em tail on a non-last line; orphans reported but not a rule). Args: ++ --out=FILE

const COMBOS := [[788, 15], [897, 16], [920, 18], [889, 17], [1041, 20]]
const BAD_START := "^[×→，。；：、）》」』”’！？%…–]"
const W := "⁠"
const ITEMS := [
	["H01", "最后再由客户接入站", "再由客户接入站"],
	["H02", "列是 A–Z 和 AA–AJ", "列是 A–Z，之后是 AA–AJ"],
	["H03", "钱不够时就跳过", "钱不够就跳过"],
	["H04", "科研也不会让你少⁠赚", "科研不会让你少赚"],
	["H04", "只表示已开始产点：有 1 研究点时", "只表示开始产点：1 研究点时"],
	["H05", "每座设备需单独付费升级", "每座设备单独付费升级"],
	["H05", "需要升级两次", "需要两次"],
	["H05", "，向上取整。", "（向上取整）。"],
	["H09", "不保存金币", "不保存钱"],
	["H10", "按该台实际建造价×10%×剩余寿命／寿命上限重新计算（向下取整）", "重新计算：该台实际建造价×10%×剩余寿命／寿命上限（向下取整）"],
	["H10", "现金明细分别列出", "现金明细列出"],
	["H12", "首次新档从经营时间 06:00", "首次新档从经营 06:00"],
	["H13", "按 R 旋转，Enter 确认", "R 旋转，Enter 确认"],
	["H14", "明确的阅读确认", "明确阅读确认"],
	["H14", "只表示导览已阅，", "只表示“导览已阅”，"]]


static func lines(text_: String, font: Font, fs: int, width: float) -> Array:
	var ts := TextServerManager.get_primary_interface()
	var out: Array = []
	var base := 0
	for para in text_.split("\n"):
		var rid := ts.create_shaped_text()
		ts.shaped_text_add_string(rid, para, font.get_rids(), fs, font.get_opentype_features())
		var br := ts.shaped_text_get_line_breaks(rid, width, 0, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE)
		ts.free_rid(rid)
		for k in range(0, br.size(), 2):
			out.append([base + br[k], base + br[k + 1], k + 2 >= br.size()])
		base += para.length() + 1
	return out


static func problems(R3, text_: String, font: Font, fs: int, width: float) -> Array:
	var bad: Array = []
	var ls := lines(text_, font, fs, width)
	var starts: Array = []
	for ln in ls:
		if ln[0] > 0 and text_[ln[0] - 1] != "\n": starts.append(ln[0])
	for m in RegEx.create_from_string(R3.unit_pattern()).search_all(text_):
		for st in starts:
			if st > m.get_start() and st < m.get_end(): bad.append(["number+unit", R3.plain(m.get_string())])
	for m in RegEx.create_from_string("[A-Za-z0-9](?:[A-Za-z0-9:.,%\\-–\\x{2060}]*[A-Za-z0-9%])?").search_all(text_):
		for st in starts:
			if st > m.get_start() and st < m.get_end(): bad.append(["latin/digit", R3.plain(m.get_string())])
	var rx := RegEx.create_from_string(BAD_START)
	for st in starts:
		if rx.search(text_.substr(st, 3).replace(W, "").replace("​", "").strip_edges()) != null: bad.append(["line start", R3.plain(text_.substr(st, 6))])
	for ln in ls:
		var seg: String = text_.substr(ln[0], ln[1] - ln[0])
		if not ln[2]:
			var tail: float = (width - font.get_string_size(seg.strip_edges(false, true), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x) / fs
			if tail >= 2.0: bad.append(["tail %.2f em" % tail, R3.plain(seg.right(8))])
		elif ln[0] > 0 and text_[ln[0] - 1] != "\n" and RegEx.create_from_string("[\\s\\x{2060}\\x{00a0}\\x{200b}，。；：、（）“”…]").sub(seg, "", true).length() <= 1:
			bad.append(["orphan(info)", R3.plain(seg)])
	return bad


func _init() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
	var R3 = load("res://src/formal/ui/r3_style.gd")
	var HP = load("res://src/formal/ui/help_panel.gd")
	var font: Font = R3.regular()
	var res := {"pages": {}, "h02": {}, "exceptions": {}}
	for hid in HP.BODY_COPY:
		var t: String = R3.cjk(HP.BODY_COPY[hid])
		var pr: Array = []
		for c in COMBOS: for b in problems(R3, t, font, c[1], c[0]): pr.append([c, b])
		res["pages"][hid] = pr
		res["exceptions"][hid] = R3.tail_exceptions(t)
	var h02: String = HP.BODY_COPY["H02"]
	for cand in [["current", h02], ["D2", h02.replace("列是 A–Z 和 AA–AJ", "列依次是 A–Z、AA–AJ")], ["design", h02.replace("列是 A–Z 和 AA–AJ", "列是 A–Z，之后是 AA–AJ")]]:
		var t: String = R3.cjk(cand[1])
		var rows: Array = []
		for c in COMBOS:
			var ls := lines(t, font, c[1], c[0])
			var last_para: Array = []
			for ln in ls:
				var seg: String = t.substr(ln[0], ln[1] - ln[0])
				last_para.append([R3.plain(seg), snappedf((c[0] - font.get_string_size(seg.strip_edges(false, true), HORIZONTAL_ALIGNMENT_LEFT, -1, c[1]).x) / c[1], 0.01), ln[2]])
			rows.append({"combo": c, "problems": problems(R3, t, font, c[1], c[0]), "lines": last_para.slice(-3)})
		res["h02"][cand[0]] = {"found": cand[1] != h02 or cand[0] == "current", "rows": rows}
	res["idempotent"] = R3.cjk(R3.cjk(HP.BODY_COPY["H04"])) == R3.cjk(HP.BODY_COPY["H04"])
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify(res, " "))
	f.close()
	quit(0)
