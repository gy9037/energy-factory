extends RefCounted
## FT-06 business progress (FT06/FT10 contract v0.2.1 §3.1, §3.2, §4; K3a). Three sub-protocols inside
## the existing schema-1 containers, each v = 1: world.achievements, every fields[i].ach, world.tutorial.
## No new top-level key, no change to coins / RP / t / devices / land / research.
## Shapes (classify):
##   v1      every container is the exact v1 structure below and all relations hold;
##   legacy  exactly the old shipped shapes: achievements = {}, tutorial = {}, every ach the three keys
##           {a03_pending: bool, a04_streak: 0..300, a05_streak: 0..60} (narrow, approved compatibility);
##   future  any container is a Dictionary whose v is an int above 1 (PROGRESS_FUTURE, read-only block);
##   invalid anything else, including a mix of legacy and v1 containers (PROGRESS_INVALID).
## A legacy world is read and kept byte for byte; it becomes v1 only in memory, on the first real business
## candidate (normalize_v1 / advance_candidate), with unfinished counts 0 / false (never inferred).
## K3a: advance_candidate normalizes, resets a new round (§4) and keeps the FT-07 layout pending mark
## (now with its a03_t). K4a: a real tick step counts A01 / A02 from its own per-field report (§3.3);
## K4b: the same step consumes a field's A03 pending mark. K4c: A04 / A05 streaks and A06 repair rows
## (manual / auto source, completion, same-id output). K4e: the TUT-07 layout_flow chain S -> A -> E per
## field (blueprint_save receipt, a new moving layout_apply, a later selling tick) and TUT-07 completion.
## FT-10 T1a: the four tutorial metadata actions (tutorial_action, §5.1 action table), the R1–R4 recommendation
## (recommended) and the "tutorial" kind (metadata only); TUT-01 at the A01 sale truth point, TUT-02 at the
## A06 same-id output point (both through _complete, presented only by the K4f saved delta).
## FT-10 T2 (§5.2): the facts of TUT-03..06 / 08 only at real truth points of this candidate (_command_facts,
## _land_use, _tick_facts; never a preview, a quote, a UI or a page) and their completion (_tut_t2) after every
## business candidate and after a seen_help action. The facts are the current round's bounded evidence.

const Dec = preload("res://src/formal/model/dec.gd")

const V := 1
const ACH_IDS := ["A01", "A02", "A03", "A04", "A05", "A06"]
const TUT_IDS := ["TUT-01", "TUT-02", "TUT-03", "TUT-04", "TUT-05", "TUT-06", "TUT-07", "TUT-08"]
const HELP_IDS := ["H01", "H02", "H03", "H04", "H05", "H06", "H07", "H08", "H09", "H10", "H11", "H12", "H13", "H14"]
## Key sets, sorted (compared with a sorted keys() list).
const ACH_KEYS := ["earned", "v"]
const FIELD_KEYS := ["a02_sold", "a03_pending", "a03_t", "a04_streak", "a05_streak", "a06", "round_index", "sale_uC", "v"]
const LEGACY_FIELD_KEYS := ["a03_pending", "a04_streak", "a05_streak"]
const TUT_KEYS := ["completed", "facts", "guided", "resume_id", "seen_help", "skipped", "v"]
const FACT_KEYS := ["auto_enabled", "blueprint_fields", "charge_seen", "discharge_seen", "expanded_used",
	"land_marks", "layout_flow", "layout_sale_fields", "phase_mask", "rp_seen", "stock_changed", "upgrade_seen"]
const FACT_BOOLS := ["auto_enabled", "charge_seen", "discharge_seen", "expanded_used", "rp_seen", "stock_changed", "upgrade_seen"]
const FACT_MASKS := ["blueprint_fields", "layout_sale_fields", "phase_mask"]
const FLOW_KEYS := ["apply_ref", "field", "round_index", "save_ref", "stage"]
const SAVE_REF_KEYS := ["blueprint_id", "gen", "sha256"]
const APPLY_REF_KEYS := ["nonce", "quote_key", "t"]
const FLOW_STAGES := ["idle", "saved", "applied", "sold"]
const A06_SOURCES := ["manual", "auto"]
## FT-10 T1a (§5.1): Session.submit("tutorial", [action, subject]); skip_all takes the empty string.
const TUT_ACTIONS := ["skip_step", "skip_all", "resume_step", "seen_help"]
const A06_STAGES := ["repairing", "await_output"]
const SALE_CAP_UC := 1000000
const A04_MAX := 300
const A05_MAX := 60
const MASK_MAX := 63
const LAND_MARKS_MAX := 17
## FT-10 T2: 1 RP (Tech.URP_PER_RP), the six operating phases (phase_mask bits) and TUT-06's help.
const URP_PER_RP := 1000000
const PHASES := 6
const TUT06_HELP := ["H07", "H08", "H12"]
## Canonical JSON (sorted keys, as Codec) byte limits: all three containers, one tutorial, achievements.
const MAX_TOTAL := 262144
const MAX_TUTORIAL := 8192
const MAX_EARNED := 1024


static func _r(code: String, arg = null) -> Dictionary:
	return {"code": code, "arg": arg}


static func default_achievements() -> Dictionary:
	return {"v": V, "earned": []}


static func default_field_ach(round_index: int) -> Dictionary:
	return {"v": V, "round_index": round_index, "sale_uC": "0", "a02_sold": false, "a03_pending": false,
		"a03_t": null, "a04_streak": 0, "a05_streak": 0, "a06": []}


## field_ids: the six field ids in catalog order (cat.field_order, or a valid world's fields).
static func default_facts(field_ids: Array, round_index: int) -> Dictionary:
	var flow: Array = []
	for fid in field_ids:
		flow.append({"field": fid, "round_index": round_index, "stage": "idle", "save_ref": null, "apply_ref": null})
	return {"rp_seen": false, "upgrade_seen": false, "auto_enabled": false, "stock_changed": false,
		"charge_seen": false, "discharge_seen": false, "phase_mask": 0, "land_marks": [], "expanded_used": false,
		"blueprint_fields": 0, "layout_sale_fields": 0, "layout_flow": flow}


static func default_tutorial(field_ids: Array, round_index: int) -> Dictionary:
	return {"v": V, "completed": [], "skipped": [], "seen_help": [], "guided": false, "resume_id": null,
		"facts": default_facts(field_ids, round_index)}


## The v1 containers of a new world: {achievements, tutorial, ach} (ach is the per-field record).
static func default_world_parts(cat, round_index: int) -> Dictionary:
	return {"achievements": default_achievements(), "tutorial": default_tutorial(cat.field_order, round_index),
		"ach": default_field_ach(round_index)}


## "v1" | "legacy" | "future" | "invalid" (see the header).
static func classify(cat, w: Dictionary) -> String:
	if _future(w):
		return "future"
	if _legacy(w):
		return "legacy"
	return "v1" if _v1_problems(cat, w).is_empty() else "invalid"


## World.validate part: [] for a legal v1 or legacy world, else the problems (first names the rule).
static func validate(cat, w: Dictionary) -> Array:
	if _future(w):
		return ["progress PROGRESS_FUTURE"]
	if _legacy(w):
		return []
	var out: Array = []
	for p in _v1_problems(cat, w):
		out.append("progress PROGRESS_INVALID " + p)
	return out


## Legacy -> v1 in place (memory only; the caller commits or drops it). true when w is v1 afterwards.
## A future or invalid world is left unchanged (false): it is never "repaired" into v1.
static func normalize_v1(cat, w: Dictionary) -> bool:
	if _legacy(w):
		legacy_to_v1(w)
		return true
	return not _future(w) and _v1_problems(cat, w).is_empty()


## The single internal progress entry for one real private candidate (§3.2), called once per real path
## before that candidate's last World.validate. candidate is changed in place (it is the caller's private
## copy) and returned as world; before is never changed. Only the three containers change.
## facts.kind: "command" | "tick" {report} | "layout_apply" {field, moved[], t, nonce, quote_key} | "new_round"
## | "blueprint_save" {receipt {field, id, gen, sha256}} (K4e: the Session bridge of a real blueprint save)
## | "tutorial" {action, subject} (FT-10 T1a: one explicit metadata action, already checked by the Session).
## A tick's report is that real step's Tick.step / OperatingStep result (ok, fields[{in, out}]), read once
## per step; a tick without one is refused (TICK_REPORT_MISSING), never counted as zero.
## Cheap shape test only (no full validation per tick, decision Q2): the following World.validate judges.
static func advance_candidate(cat, before: Dictionary, candidate: Dictionary, facts: Dictionary) -> Dictionary:
	var out := {"ok": false, "world": candidate, "reasons": [], "earned_delta": [], "completed_delta": []}
	if _legacy(candidate):
		legacy_to_v1(candidate)
	elif _future(candidate):
		out["reasons"] = [_r("PROGRESS_FUTURE")]
		return out
	elif not _v1_marked(candidate):
		out["reasons"] = [_r("PROGRESS_INVALID")]
		return out
	match facts.get("kind", ""):
		"tutorial":
			# Metadata only (§5.1): completed / skipped / seen_help / guided / resume_id of world.tutorial. It
			# returns before the common tail below: no business event, so no a06 clean-up and no TUT-07 check
			# (a tutorial button never completes a step). The Session sends only a checked, changing action;
			# anything else here is a fault.
			var why := tutorial_action(candidate["tutorial"], facts.get("action"), facts.get("subject"))
			out["reasons"] = why
			out["ok"] = why.is_empty()
			# FT-10 T2 (§5.1 seen_help row): a reading confirmation may complete TUT-06 / TUT-08 by their real
			# predicate (the other actions never complete a step).
			if out["ok"] and facts.get("action") == "seen_help":
				_tut_t2(candidate, out["completed_delta"])
			return out
		"new_round":
			# §4: earned / completed / skipped / seen_help / guided / resume_id kept; every unfinished
			# per-round count, mark, a06 row and fact (layout_flow included) back to the new round's default.
			for f in candidate["fields"]:
				f["ach"] = default_field_ach(candidate["round_index"])
			candidate["tutorial"]["facts"] = default_facts(_field_ids(candidate), candidate["round_index"])
		"layout_apply":
			# FT-07 behaviour kept: a successful apply with a matched row whose anchor or rot changed sets
			# the field's pending mark (never cleared here); v1 also records the apply's operating second.
			if not facts.get("moved", []).is_empty():
				for f in candidate["fields"]:
					if f["id"] == facts["field"]:
						f["ach"]["a03_pending"] = true
						f["ach"]["a03_t"] = facts["t"]
				_flow_apply(before, candidate, facts)
			_land_use(cat, before, candidate)
		"blueprint_save":
			if not _flow_save(candidate, facts.get("receipt")):
				out["reasons"] = [_r("BAD_BLUEPRINT_RECEIPT")]
				return out
		"tick":
			var rep = facts.get("report")
			if typeof(rep) != TYPE_DICTIONARY or rep.get("ok") != true or typeof(rep.get("fields")) != TYPE_ARRAY:
				out["reasons"] = [_r("TICK_REPORT_MISSING")]
				return out
			_count_sales(candidate, rep, out["earned_delta"], out["completed_delta"])
			_count_streaks(candidate, rep, out["earned_delta"])
			_a06_tick(candidate, rep, out["earned_delta"], out["completed_delta"])
			_tick_facts(candidate, rep)
		"command":
			_a04_pause(before, candidate)
			_a06_manual(before, candidate)
			_command_facts(cat, before, candidate, facts.get("cmd"))
		_:
			out["reasons"] = [_r("UNKNOWN_PROGRESS_FACT", facts.get("kind"))]
			return out
	_a06_clean(cat, candidate)
	_tut07(candidate, out["completed_delta"])
	_tut_t2(candidate, out["completed_delta"])
	out["ok"] = true
	return out


## A01 / A02 from one real step (§3.3, FT-01 §7): per field, a step whose four net segments are all
## present (out.connected) and that actually sold (out.income_uC > 0) adds that income to the field's
## round sale_uC, saturated at SALE_CAP_UC, and marks a02_sold. Only the step's own sale income counts:
## refunds, first aid, RP and single sales are not in it, and fields are never added together.
## A01 when this step reaches the cap; A02 when F02 is enabled (only a paid enable_field sets it) and
## both F01 and F02 carry a02_sold. earned stays in ACH_IDS order; delta lists the newly earned ids.
## A03 (K4b): a field whose pending mark was set by a real layout_apply at operating second a03_t, and
## that sells in this step ending at t_end = w.t > a03_t, earns A03 (once), clears the mark and sets the
## field's layout_sale_fields bit (F01 = bit 0, field order); already earned still clears and sets the bit.
## TUT-01 (FT-10 T1a, §5.2): the same truth point, the first field step that is connected and sold, any
## field, any legal build order; it does not wait for the 1C of A01.
static func _count_sales(w: Dictionary, rep: Dictionary, delta: Array, cdelta: Array) -> void:
	var by_id := {}
	for f in w["fields"]:
		by_id[f["id"]] = f
	var a01 := false
	for fr in rep["fields"]:
		var o: Dictionary = fr["out"]
		var inc: int = o["income_uC"]
		if not o["connected"] or inc <= 0:
			continue
		_complete(w, "TUT-01", cdelta)
		var a: Dictionary = by_id[fr["in"]["field"]]["ach"]
		var s: int = mini(SALE_CAP_UC, Dec.parse(a["sale_uC"])["v"] + mini(inc, SALE_CAP_UC))
		a["sale_uC"] = Dec.fmt(s)
		a["a02_sold"] = true
		if s == SALE_CAP_UC:
			a01 = true
		_flow_sell(w, fr["in"]["field"])
		if a["a03_pending"] and int(w["t"]) > int(a["a03_t"]):
			a["a03_pending"] = false
			a["a03_t"] = null
			var facts: Dictionary = w["tutorial"]["facts"]
			facts["layout_sale_fields"] = int(facts["layout_sale_fields"]) | (1 << _field_ids(w).find(fr["in"]["field"]))
			_earn(w, "A03", delta)
	if a01:
		_earn(w, "A01", delta)
	var f02 = by_id.get("F02")
	if f02 != null and f02["enabled"] and by_id["F01"]["ach"]["a02_sold"] and f02["ach"]["a02_sold"]:
		_earn(w, "A02", delta)


## TUT-07 layout_flow (contract §3.1, §5.2 state machine). One record per field, stage idle / saved /
## applied / sold; only the order S -> A -> E reaches sold, and A03, the diagnostic bits, an old pending
## or a replayed receipt never stand in for a step.


## The field's layout_flow record (the same dictionary as in w), {} when w has none.
static func _flow_row(w: Dictionary, fid: String) -> Dictionary:
	var t = w.get("tutorial")
	if typeof(t) != TYPE_DICTIONARY or typeof(t.get("facts")) != TYPE_DICTIONARY:
		return {}
	for e in t["facts"].get("layout_flow", []):
		if e["field"] == fid:
			return e
	return {}


## S: a real, read-back-verified blueprint save of field (receipt from the Session bridge). idle -> saved,
## saved -> saved with the new save_ref; applied / sold keep their first legal chain (no-op). The field's
## blueprint_fields diagnostic bit is set. false for a malformed receipt (never repaired).
static func _flow_save(w: Dictionary, rc) -> bool:
	if typeof(rc) != TYPE_DICTIONARY or typeof(rc.get("field")) != TYPE_STRING or not _hex(rc.get("id"), 32) \
			or not _int_in(rc.get("gen"), 1, Dec.MAX_JSON_INT) or not _hex(rc.get("sha256"), 64):
		return false
	var e := _flow_row(w, rc["field"])
	if e.is_empty():
		return false
	var facts: Dictionary = w["tutorial"]["facts"]
	facts["blueprint_fields"] = int(facts["blueprint_fields"]) | (1 << _field_ids(w).find(rc["field"]))
	if e["stage"] in ["idle", "saved"]:
		e["stage"] = "saved"
		e["save_ref"] = {"blueprint_id": rc["id"], "gen": rc["gen"], "sha256": rc["sha256"]}
		e["apply_ref"] = null
	return true


## A: a new (not replayed) layout_apply with at least one matched id moved / rotated, on a field whose
## stage was already saved in the published world before it -> applied with the apply's nonce, quote key
## and operating second. Any other stage is unchanged (idle + A, applied / sold + A).
static func _flow_apply(before: Dictionary, w: Dictionary, facts: Dictionary) -> void:
	var b := _flow_row(before, facts["field"])
	var e := _flow_row(w, facts["field"])
	if b.is_empty() or e.is_empty() or b["stage"] != "saved" or not _hex(facts.get("nonce"), 32) \
			or not _hex(facts.get("quote_key"), 64):
		return
	e["stage"] = "applied"
	e["apply_ref"] = {"nonce": facts["nonce"], "quote_key": facts["quote_key"], "t": facts["t"]}


## E: this real step sold on fid (caller's predicate) and ends after the apply (t_end = w.t > apply_ref.t)
## -> applied becomes sold, once.
static func _flow_sell(w: Dictionary, fid: String) -> void:
	var e := _flow_row(w, fid)
	if not e.is_empty() and e["stage"] == "applied" and int(w["t"]) > int(e["apply_ref"]["t"]):
		e["stage"] = "sold"


## TUT-07 (§5.2): F02 enabled, F01 and F02 both really sold this round (a02_sold) and at least one field's
## flow sold -> completed (TUT order, once); a resume_id on it is cleared (completing the current resume).
static func _tut07(w: Dictionary, delta: Array) -> void:
	var t: Dictionary = w["tutorial"]
	if "TUT-07" in t["completed"]:
		return
	var f01 = null
	var f02 = null
	for f in w["fields"]:
		if f["id"] == "F01": f01 = f
		if f["id"] == "F02": f02 = f
	if f01 == null or f02 == null or not f02["enabled"] or not f01["ach"]["a02_sold"] or not f02["ach"]["a02_sold"]:
		return
	if not t["facts"]["layout_flow"].any(func(e): return e["stage"] == "sold"):
		return
	_complete(w, "TUT-07", delta)


## FT-10 T2 facts (§5.2). Each is set only from this real candidate: the Session's successful command
## (before -> candidate of that command), the layout_apply candidate, or a real tick step's own report.


## A successful command (cmd from the Session, the candidate is its result):
##   upgrade       T1-01 already researched before it and a device of before has a higher level now -> upgrade_seen
##                 (a device that already had L1 / L2 never counts: only this real upgrade);
##   buy_expansion every pack bought by it -> land_marks [fid, eid] (catalog order, unique, this round only);
##   build / move  _land_use;
##   auto_maint    T2-01 researched and a field's auto_maint false -> true -> auto_enabled (the switch only, not
##                 a running repair).
static func _command_facts(cat, before: Dictionary, w: Dictionary, cmd) -> void:
	var facts: Dictionary = w["tutorial"]["facts"]
	match cmd:
		"upgrade":
			if not "T1-01" in before.get("researched", []):
				return
			var lv := {}
			for d in before.get("devices", []):
				lv[d["id"]] = int(d["level"])
			for d in w["devices"]:
				if lv.has(d["id"]) and int(d["level"]) > lv[d["id"]] and int(d["level"]) >= 1:
					facts["upgrade_seen"] = true
		"buy_expansion":
			var had := {}
			for f in before.get("fields", []):
				for eid in f["expansions_bought"]:
					had[eid] = true
			var marks: Array = facts["land_marks"]
			for f in w["fields"]:
				for eid in f["expansions_bought"]:
					var m := [f["id"], eid]
					if not had.has(eid) and not m in marks:
						marks.append(m)
			var order := _expansion_order(cat)
			marks.sort_custom(func(x, y): return order.find(x[1]) < order.find(y[1]))
		"build", "move":
			_land_use(cat, before, w)
		"auto_maint":
			if not "T2-01" in w["researched"]:
				return
			var was := {}
			for f in before.get("fields", []):
				was[f["id"]] = f["auto_maint"]
			for f in w["fields"]:
				if f["auto_maint"] == true and was.get(f["id"], true) == false:
					facts["auto_enabled"] = true


## Every expansion id in catalog order (fields in field_order, each field's packs in order).
static func _expansion_order(cat) -> Array:
	var order: Array = []
	for fid in cat.field_order:
		order.append_array(cat.fields[fid]["expansions"])
	return order


## TUT-04 落位 (build / move / layout_apply candidate): a device that is new or whose anchor / rotation changed
## in this candidate and now covers a cell of a pack in land_marks (bought this round) -> expanded_used. A
## device left where it was, a failed / previewed placement (no candidate) or a pack not marked never counts.
static func _land_use(cat, before: Dictionary, w: Dictionary) -> void:
	var facts: Dictionary = w["tutorial"]["facts"]
	if facts["expanded_used"] or facts["land_marks"].is_empty():
		return
	var marked := {}
	for m in facts["land_marks"]:
		marked[m[1]] = m[0]
	var was := {}
	for d in before.get("devices", []):
		was[d["id"]] = [d["field"], d["x"], d["y"], d["rot"]]
	for d in w["devices"]:
		if was.get(d["id"]) == [d["field"], d["x"], d["y"], d["rot"]]:
			continue
		var zones: Dictionary = cat.fields[d["field"]]["zone_eid"]
		for c in cat.cells(d["kind"], d["rot"]):
			var eid: String = zones.get(cat.zone(d["field"], int(d["x"]) + c.x, int(d["y"]) + c.y), "")
			if marked.get(eid) == d["field"]:
				facts["expanded_used"] = true
				return


## One real step's own report (Tick.step / OperatingStep): rp_seen when it produced RP (rp_uRP > 0) and the
## balance after it is at least 1 RP; its phase into phase_mask; a field that charged (ch > 0) / discharged
## (dis > 0) its storage -> charge_seen / discharge_seen; a storage whose stock changed (charge != discharge
## of that unit) -> stock_changed. Missing report parts count as nothing (never as an event).
static func _tick_facts(w: Dictionary, rep: Dictionary) -> void:
	var facts: Dictionary = w["tutorial"]["facts"]
	if int(rep.get("rp_uRP", 0)) > 0 and Dec.parse(w["rp_uRP"])["v"] >= URP_PER_RP:
		facts["rp_seen"] = true
	var ph = rep.get("phase")
	if typeof(ph) == TYPE_INT and ph >= 0 and ph < PHASES:
		facts["phase_mask"] = int(facts["phase_mask"]) | (1 << ph)
	for fr in rep["fields"]:
		var o: Dictionary = fr["out"]
		if int(o.get("ch", 0)) > 0:
			facts["charge_seen"] = true
		if int(o.get("dis", 0)) > 0:
			facts["discharge_seen"] = true
		var sc: Array = o.get("s_ch", [])
		var sd: Array = o.get("s_dis", [])
		for i in mini(sc.size(), sd.size()):
			if int(sc[i]) != int(sd[i]):
				facts["stock_changed"] = true


static func _bits(m: int) -> int:
	var n := 0
	while m > 0:
		n += m & 1
		m >>= 1
	return n


## FT-10 T2 completions (§5.2), each once through _complete, from the current round's facts and seen_help:
## TUT-03 rp_seen + upgrade_seen; TUT-04 land_marks + expanded_used; TUT-05 auto_enabled + stock_changed;
## TUT-06 two phases + charge + discharge + H07 / H08 / H12 confirmed read; TUT-08 H14 confirmed read (导览已阅:
## not everything unlocked or mastered). No resource is given.
static func _tut_t2(w: Dictionary, delta: Array) -> void:
	var t: Dictionary = w["tutorial"]
	var fa: Dictionary = t["facts"]
	var seen: Array = t["seen_help"]
	if fa["rp_seen"] and fa["upgrade_seen"]:
		_complete(w, "TUT-03", delta)
	if not fa["land_marks"].is_empty() and fa["expanded_used"]:
		_complete(w, "TUT-04", delta)
	if fa["auto_enabled"] and fa["stock_changed"]:
		_complete(w, "TUT-05", delta)
	if _bits(int(fa["phase_mask"])) >= 2 and fa["charge_seen"] and fa["discharge_seen"] \
			and TUT06_HELP.all(func(h): return h in seen):
		_complete(w, "TUT-06", delta)
	if "H14" in seen:
		_complete(w, "TUT-08", delta)


## A step completed by a real event (§5.1 正常完成当前resume): id joins completed (TUT order, once) and a
## resume_id on it is cleared; guided, skipped and the other ids are unchanged.
static func _complete(w: Dictionary, id: String, delta: Array) -> void:
	var t: Dictionary = w["tutorial"]
	if id in t["completed"]:
		return
	t["completed"].append(id)
	t["completed"].sort_custom(func(x, y): return TUT_IDS.find(x) < TUT_IDS.find(y))
	if t["resume_id"] == id:
		t["resume_id"] = null
	delta.append(id)


## A04 / A05 from one real step (§3.3, FT-01 §7), per field in the report, never across fields:
## A04 +1 (saturated 300) when the field generated (P = p0 + gas > 0), delivered or researched and wasted
## nothing; any other step (stock-only sale, no generation, waste, paused) resets it to 0. A05 +1
## (saturated 60) when the field sold (income > 0) and researched in the same step, else 0; a paused
## field whose storage still serves both keeps counting. 300 / 60 earn A04 / A05. A tick without a field
## in its report (not enabled) leaves that field's streaks alone (no tick, no change).
static func _count_streaks(w: Dictionary, rep: Dictionary, delta: Array) -> void:
	var by_id := {}
	for f in w["fields"]:
		by_id[f["id"]] = f
	for fr in rep["fields"]:
		var o: Dictionary = fr["out"]
		var a: Dictionary = by_id[fr["in"]["field"]]["ach"]
		var p: int = int(o.get("p0", 0)) + int(o.get("gas", 0))
		var used: bool = int(o.get("sold", 0)) > 0 or int(o.get("research", 0)) > 0
		if p > 0 and used and int(o.get("waste", 1)) == 0:
			a["a04_streak"] = mini(A04_MAX, int(a["a04_streak"]) + 1)
		else:
			a["a04_streak"] = 0
		if o["connected"] and int(o["income_uC"]) > 0 and int(o.get("research", 0)) > 0:
			a["a05_streak"] = mini(A05_MAX, int(a["a05_streak"]) + 1)
		else:
			a["a05_streak"] = 0
		if a["a04_streak"] == A04_MAX:
			_earn(w, "A04", delta)
		if a["a05_streak"] == A05_MAX:
			_earn(w, "A05", delta)


## A04 across a pause (FT-01 §7): a successful command that pauses a field clears its A04 streak in the
## same candidate, even if no tick runs before it is resumed. A05 is not cleared by a pause.
static func _a04_pause(before: Dictionary, w: Dictionary) -> void:
	var was := {}
	for f in before.get("fields", []):
		was[f["id"]] = f["paused"]
	for f in w["fields"]:
		if f["paused"] and not was.get(f["id"], true):
			f["ach"]["a04_streak"] = 0


## A06 manual source: a command candidate where a generator gained a normal repair it did not have
## (Commands.repair, the only command that starts one) opens a manual repairing row with the repair's
## end_t. A thermal repair opens nothing; _a06_clean drops the id's old row.
static func _a06_manual(before: Dictionary, w: Dictionary) -> void:
	var old := {}
	for d in before.get("devices", []):
		old[d["id"]] = d.get("repair")
	for d in w["devices"]:
		var r = d.get("repair")
		if typeof(r) == TYPE_DICTIONARY and r["kind"] == "normal" and old.has(d["id"]) and old[d["id"]] == null:
			_a06_put(w, d, [d["id"], int(w["t"]), int(r["end_t"]), "manual", "repairing"])


## A06 in one real step, in the step's own order: a normal repair finished at the step start
## (report.repaired) turns its repairing row into await_output; a generator of an await_output row with
## real output this step (heat.out > 0, same id) earns A06 and its row goes; the step's automatic repairs
## (report.auto_repairs) open auto rows; first aid (report.aid_device) opens none and drops the id's row.
## TUT-02 (FT-10 T1a, §5.2, Q2 manual | auto) at the same point: rows exist only for those two sources, and
## a row is followed after A06 is earned too, so a later repair still completes it.
static func _a06_tick(w: Dictionary, rep: Dictionary, delta: Array, cdelta: Array) -> void:
	var rows := _a06_rows(w)
	for x in rep.get("repaired", []):
		if x["kind"] == "normal" and rows.has(x["id"]) and rows[x["id"]][4] == "repairing":
			rows[x["id"]][4] = "await_output"
	for fr in rep["fields"]:
		var h: Dictionary = fr.get("heat", {})
		var ids: Array = h.get("ids", [])
		for i in ids.size():
			var id: int = ids[i]
			if h["out"][i] > 0 and rows.has(id) and rows[id][4] == "await_output":
				_a06_drop(w, id)
				_earn(w, "A06", delta)
				_complete(w, "TUT-02", cdelta)
	var devs := {}
	for d in w["devices"]:
		devs[d["id"]] = d
	for id in rep.get("auto_repairs", []):
		var d: Dictionary = devs[id]
		_a06_put(w, d, [id, int(w["t"]), int(d["repair"]["end_t"]), "auto", "repairing"])
	if int(rep.get("first_aid", 0)) == 1:
		_a06_drop(w, int(rep["aid_device"]))


## Every candidate (after its own updates): a row whose generator is gone (sold / deleted) or no longer
## matches its stage goes — repairing needs the same normal repair (end_t) still running (cancel / thermal
## drop it), await_output needs no repair running (a thermal or aid repair restarted drops it). Moves,
## rotations and upgrades keep the id and the row.
static func _a06_clean(cat, w: Dictionary) -> void:
	var devs := {}
	for d in w["devices"]:
		devs[d["id"]] = d
	for f in w["fields"]:
		var keep: Array = []
		for row in f["ach"]["a06"]:
			var d = devs.get(row[0])
			if d == null or d["field"] != f["id"] or cat.kinds[d["kind"]]["role"] != "generator":
				continue
			var r = d["repair"]
			if row[4] == "repairing" and (typeof(r) != TYPE_DICTIONARY or r["kind"] != "normal" or int(r["end_t"]) != int(row[2])):
				continue
			if row[4] == "await_output" and r != null:
				continue
			keep.append(row)
		f["ach"]["a06"] = keep


## id -> row over all fields (rows are the same arrays as in w).
static func _a06_rows(w: Dictionary) -> Dictionary:
	var out := {}
	for f in w["fields"]:
		for row in f["ach"]["a06"]:
			out[row[0]] = row
	return out


static func _a06_drop(w: Dictionary, id: int) -> void:
	for f in w["fields"]:
		f["ach"]["a06"] = f["ach"]["a06"].filter(func(row): return row[0] != id)


## Replaces the id's row (if any) with row on the device's field, kept in ascending id order.
static func _a06_put(w: Dictionary, d: Dictionary, row: Array) -> void:
	_a06_drop(w, d["id"])
	for f in w["fields"]:
		if f["id"] == d["field"]:
			var rows: Array = f["ach"]["a06"]
			rows.append(row)
			rows.sort_custom(func(x, y): return x[0] < y[0])


## The earned ids of a world (legacy / missing -> []), a copy.
static func earned_of(w: Dictionary) -> Array:
	var a = w.get("achievements")
	if typeof(a) != TYPE_DICTIONARY or typeof(a.get("earned")) != TYPE_ARRAY:
		return []
	return a["earned"].duplicate()


## Ids in now and not in saved, in ACH_IDS order (§3.2: the delta of a successful save, ≤ 6).
static func earned_delta(saved: Array, now: Array) -> Array:
	var out: Array = []
	for id in ACH_IDS:
		if id in now and not id in saved:
			out.append(id)
	return out


## FT-06 K4f: the completed tutorial ids of a world (legacy / missing -> []), a copy.
static func completed_of(w: Dictionary) -> Array:
	var t = w.get("tutorial")
	if typeof(t) != TYPE_DICTIONARY or typeof(t.get("completed")) != TYPE_ARRAY:
		return []
	return t["completed"].duplicate()


## Ids in now and not in saved, in TUT_IDS order (§3.2: the tutorial delta of a successful save, ≤ 8).
static func completed_delta(saved: Array, now: Array) -> Array:
	var out: Array = []
	for id in TUT_IDS:
		if id in now and not id in saved:
			out.append(id)
	return out


## FT-10 T1a: the tutorial of a trusted world as a private v1 copy: a legacy {} becomes the v1 default (the
## first explicit metadata candidate converts it, §3.1); {} when it is not v1-marked (never repaired).
static func tutorial_copy(w: Dictionary) -> Dictionary:
	if _legacy(w):
		return default_tutorial(_field_ids(w), w["round_index"])
	var t = w.get("tutorial")
	if typeof(t) != TYPE_DICTIONARY or typeof(t.get("v")) != TYPE_INT or t["v"] != V:
		return {}
	return t.duplicate(true)


## FT-10 T1a (§5.1 action table): applies one player action to t (a private v1 tutorial) in place.
## [] when t changed; else the reasons, t unchanged: TUTORIAL_BAD_ACTION (unknown action, or skip_all with a
## subject), UNKNOWN_TUTORIAL / UNKNOWN_HELP (subject not a fixed id), TUTORIAL_ALREADY_COMPLETE (resume a
## completed step: review only), TUTORIAL_NO_CHANGE (the state already says so). These are player input,
## never a fault. skip_step of a completed step is NO_CHANGE: history is not undone nor marked skipped.
static func tutorial_action(t: Dictionary, action, subject) -> Array:
	if typeof(action) != TYPE_STRING or not action in TUT_ACTIONS:
		return [_r("TUTORIAL_BAD_ACTION", action)]
	match action:
		"skip_all":
			if typeof(subject) != TYPE_STRING or subject != "":
				return [_r("TUTORIAL_BAD_ACTION", action)]
			if t["guided"] == false and t["resume_id"] == null:
				return [_r("TUTORIAL_NO_CHANGE")]
			# guided off only; completed / skipped / seen_help / facts are kept.
			t["guided"] = false
			t["resume_id"] = null
		"seen_help":
			if typeof(subject) != TYPE_STRING or not subject in HELP_IDS:
				return [_r("UNKNOWN_HELP", subject)]
			if subject in t["seen_help"]:
				return [_r("TUTORIAL_NO_CHANGE")]
			t["seen_help"].append(subject)
			t["seen_help"].sort_custom(func(x, y): return HELP_IDS.find(x) < HELP_IDS.find(y))
		_:
			if typeof(subject) != TYPE_STRING or not subject in TUT_IDS:
				return [_r("UNKNOWN_TUTORIAL", subject)]
			if action == "resume_step":
				if subject in t["completed"]:
					return [_r("TUTORIAL_ALREADY_COMPLETE", subject)]
				if t["guided"] == true and t["resume_id"] == subject:
					return [_r("TUTORIAL_NO_CHANGE")]
				t["guided"] = true
				t["resume_id"] = subject
				t["skipped"].erase(subject)
			else:
				if subject in t["completed"] or subject in t["skipped"]:
					return [_r("TUTORIAL_NO_CHANGE")]
				t["skipped"].append(subject)
				t["skipped"].sort_custom(func(x, y): return TUT_IDS.find(x) < TUT_IDS.find(y))
				if t["resume_id"] == subject:
					t["resume_id"] = null
	return []


## FT-10 T1a (§5.1 R2–R4) on a legal v1 tutorial; R1 (no trusted world / not legal) is the caller's.
## R2 guided = false -> null. R3 a resume_id -> it, even if its step lacks a condition now. R4 the first of
## TUT-01..08 in neither completed nor skipped, null when none is left. No other filter or priority.
static func recommended(t: Dictionary):
	if t["guided"] != true:
		return null
	if t["resume_id"] != null:
		return t["resume_id"]
	for id in TUT_IDS:
		if not id in t["completed"] and not id in t["skipped"]:
			return id
	return null


static func _earn(w: Dictionary, id: String, delta: Array) -> void:
	var e: Array = w["achievements"]["earned"]
	if id in e:
		return
	e.append(id)
	e.sort_custom(func(x, y): return ACH_IDS.find(x) < ACH_IDS.find(y))
	delta.append(id)


## Canonical JSON bytes of the three containers: {total, tutorial, achievements}.
static func sizes(w: Dictionary) -> Dictionary:
	var a := _bytes(w.get("achievements"))
	var t := _bytes(w.get("tutorial"))
	var total := a + t
	for f in w.get("fields", []):
		if typeof(f) == TYPE_DICTIONARY:
			total += _bytes(f.get("ach"))
	return {"total": total, "tutorial": t, "achievements": a}


# ---------------------------------------------------------------- shape tests


static func _bytes(v) -> int:
	return JSON.stringify(v, "", true).to_utf8_buffer().size()


static func _keys(d) -> Array:
	var k: Array = d.keys()
	k.sort()
	return k


static func _int_in(v, lo: int, hi: int) -> bool:
	return typeof(v) == TYPE_INT and v >= lo and v <= hi


## Raw-JSON future probe (before _ints): JSON numbers arrive as floats, so accept an integral v > 1.
## Codec.decode must run this before _bad_number_literal / _ints, as it already does for schema.
static func future_raw(w: Dictionary) -> bool:
	if _raw_v_future(w.get("achievements")) or _raw_v_future(w.get("tutorial")):
		return true
	if typeof(w.get("fields")) == TYPE_ARRAY:
		for f in w["fields"]:
			if typeof(f) == TYPE_DICTIONARY and _raw_v_future(f.get("ach")):
				return true
	return false


static func _raw_v_future(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	var r := Dec.json_int(d.get("v"))
	return r["ok"] and r["v"] > V


static func _is_v_future(d) -> bool:
	return typeof(d) == TYPE_DICTIONARY and typeof(d.get("v")) == TYPE_INT and d["v"] > V


static func _future(w: Dictionary) -> bool:
	if _is_v_future(w.get("achievements")) or _is_v_future(w.get("tutorial")):
		return true
	if typeof(w.get("fields")) == TYPE_ARRAY:
		for f in w["fields"]:
			if typeof(f) == TYPE_DICTIONARY and _is_v_future(f.get("ach")):
				return true
	return false


static func _legacy(w: Dictionary) -> bool:
	var a = w.get("achievements")
	var t = w.get("tutorial")
	if typeof(a) != TYPE_DICTIONARY or not a.is_empty() or typeof(t) != TYPE_DICTIONARY or not t.is_empty():
		return false
	if typeof(w.get("fields")) != TYPE_ARRAY:
		return false
	for f in w["fields"]:
		var c = f.get("ach") if typeof(f) == TYPE_DICTIONARY else null
		if typeof(c) != TYPE_DICTIONARY or _keys(c) != LEGACY_FIELD_KEYS:
			return false
		if typeof(c["a03_pending"]) != TYPE_BOOL or not _int_in(c["a04_streak"], 0, A04_MAX) \
				or not _int_in(c["a05_streak"], 0, A05_MAX):
			return false
	return true


## All three containers carry v = 1 (the cheap per-tick test; the full rules are in _v1_problems).
static func _v1_marked(w: Dictionary) -> bool:
	for d in [w.get("achievements"), w.get("tutorial")]:
		if typeof(d) != TYPE_DICTIONARY or typeof(d.get("v")) != TYPE_INT or d["v"] != V:
			return false
	for f in w["fields"]:
		var c = f.get("ach")
		if typeof(c) != TYPE_DICTIONARY or typeof(c.get("v")) != TYPE_INT or c["v"] != V:
			return false
	return true


static func _field_ids(w: Dictionary) -> Array:
	var ids: Array = []
	for f in w["fields"]:
		ids.append(f["id"])
	return ids


## Exactly the old shipped shapes (see the header).
static func is_legacy(w: Dictionary) -> bool:
	return _legacy(w)


## Legacy containers -> v1 defaults in place, unfinished counts 0 / false (nothing inferred). Needs no
## catalog: the field ids are those of the (already valid) world, so a caller can mirror a candidate.
static func legacy_to_v1(w: Dictionary) -> void:
	var ri: int = w["round_index"]
	w["achievements"] = default_achievements()
	w["tutorial"] = default_tutorial(_field_ids(w), ri)
	for f in w["fields"]:
		f["ach"] = default_field_ach(ri)


## Ordered unique subset of allowed (in allowed's order), at most max items.
static func _ordered_ids(v, allowed: Array, max_n: int) -> bool:
	if typeof(v) != TYPE_ARRAY or v.size() > max_n:
		return false
	var last := -1
	for x in v:
		if typeof(x) != TYPE_STRING:
			return false
		var i := allowed.find(x)
		if i <= last:
			return false
		last = i
	return true


static func _hex(v, n: int) -> bool:
	if typeof(v) != TYPE_STRING or v.length() != n:
		return false
	for ch in v:
		if not ch in "0123456789abcdef":
			return false
	return true


static func _v1_problems(cat, w: Dictionary) -> Array:
	var bad: Array = []
	var a = w.get("achievements")
	if typeof(a) != TYPE_DICTIONARY or _keys(a) != ACH_KEYS:
		bad.append("achievements keys")
	elif not _int_in(a["v"], V, V) or not _ordered_ids(a["earned"], ACH_IDS, ACH_IDS.size()):
		bad.append("achievements v/earned")
	if typeof(w.get("round_index")) != TYPE_INT or typeof(w.get("t")) != TYPE_INT \
			or typeof(w.get("fields")) != TYPE_ARRAY or typeof(w.get("devices")) != TYPE_ARRAY:
		bad.append("world shape")
		return bad
	var ri: int = w["round_index"]
	var wt: int = w["t"]
	var devs := {}
	for d in w["devices"]:
		if typeof(d) == TYPE_DICTIONARY:
			devs[d.get("id")] = d
	for f in w["fields"]:
		var fid = f.get("id") if typeof(f) == TYPE_DICTIONARY else null
		var c = f.get("ach") if typeof(f) == TYPE_DICTIONARY else null
		if typeof(c) != TYPE_DICTIONARY or _keys(c) != FIELD_KEYS:
			bad.append("%s ach keys" % str(fid))
			continue
		if not _int_in(c["v"], V, V):
			bad.append("%s ach v" % fid)
		if typeof(c["round_index"]) != TYPE_INT or c["round_index"] != ri:
			bad.append("%s ach round_index" % fid)
		var s := Dec.parse(c["sale_uC"])
		if not s["ok"] or s["v"] < 0 or s["v"] > SALE_CAP_UC:
			bad.append("%s ach sale_uC" % fid)
		if typeof(c["a02_sold"]) != TYPE_BOOL or typeof(c["a03_pending"]) != TYPE_BOOL:
			bad.append("%s ach bool" % fid)
		elif c["a03_pending"]:
			if not _int_in(c["a03_t"], 0, wt):
				bad.append("%s ach a03_t" % fid)
		elif c["a03_t"] != null:
			bad.append("%s ach a03_t not null" % fid)
		if not _int_in(c["a04_streak"], 0, A04_MAX) or not _int_in(c["a05_streak"], 0, A05_MAX):
			bad.append("%s ach streak" % fid)
		bad.append_array(_a06_problems(cat, fid, c["a06"], devs, wt))
	var t = w.get("tutorial")
	if typeof(t) != TYPE_DICTIONARY or _keys(t) != TUT_KEYS:
		bad.append("tutorial keys")
	else:
		bad.append_array(_tutorial_problems(cat, w, t, ri, wt))
	if bad.is_empty():
		var z := sizes(w)
		if z["total"] > MAX_TOTAL:
			bad.append("size total %d" % z["total"])
		if z["tutorial"] > MAX_TUTORIAL:
			bad.append("size tutorial %d" % z["tutorial"])
		if z["achievements"] > MAX_EARNED:
			bad.append("size achievements %d" % z["achievements"])
	return bad


## a06 rows [device_id, start_t, end_t, source, stage], ascending unique ids, one per existing generator of
## this field; repairing = the target's current normal repair with the same end_t, await_output = no repair.
static func _a06_problems(cat, fid, rows, devs: Dictionary, wt: int) -> Array:
	if typeof(rows) != TYPE_ARRAY:
		return ["%s a06 type" % fid]
	var bad: Array = []
	var last := 0
	for row in rows:
		if typeof(row) != TYPE_ARRAY or row.size() != 5:
			bad.append("%s a06 row shape" % fid)
			continue
		var id = row[0]
		if not _int_in(id, 1, Dec.MAX_JSON_INT) or id <= last:
			bad.append("%s a06 id order/dup %s" % [fid, str(id)])
			continue
		last = id
		var d = devs.get(id)
		if d == null or d.get("field") != fid or not cat.kinds.has(d.get("kind")) \
				or cat.kinds[d["kind"]]["role"] != "generator":
			bad.append("%s a06 target %d" % [fid, id])
			continue
		if not _int_in(row[1], 0, wt) or not _int_in(row[2], row[1] if typeof(row[1]) == TYPE_INT else 0, Dec.MAX_JSON_INT):
			bad.append("%s a06 times %d" % [fid, id])
			continue
		if not row[3] in A06_SOURCES or typeof(row[3]) != TYPE_STRING:
			bad.append("%s a06 source %d" % [fid, id])
			continue
		var rep = d.get("repair")
		match row[4] if typeof(row[4]) == TYPE_STRING else "":
			"repairing":
				if typeof(rep) != TYPE_DICTIONARY or rep.get("kind") != "normal" or rep.get("end_t") != row[2]:
					bad.append("%s a06 repairing %d" % [fid, id])
			"await_output":
				if rep != null:
					bad.append("%s a06 await_output %d" % [fid, id])
			_:
				bad.append("%s a06 stage %d" % [fid, id])
	return bad


static func _tutorial_problems(cat, w: Dictionary, t: Dictionary, ri: int, wt: int) -> Array:
	var bad: Array = []
	if not _int_in(t["v"], V, V):
		bad.append("tutorial v")
	if not _ordered_ids(t["completed"], TUT_IDS, TUT_IDS.size()) or not _ordered_ids(t["skipped"], TUT_IDS, TUT_IDS.size()):
		bad.append("tutorial completed/skipped")
	if not _ordered_ids(t["seen_help"], HELP_IDS, HELP_IDS.size()):
		bad.append("tutorial seen_help")
	if typeof(t["guided"]) != TYPE_BOOL:
		bad.append("tutorial guided")
	var rid = t["resume_id"]
	if rid != null:
		if typeof(rid) != TYPE_STRING or not rid in TUT_IDS or (typeof(t["completed"]) == TYPE_ARRAY and rid in t["completed"]) \
				or (typeof(t["skipped"]) == TYPE_ARRAY and rid in t["skipped"]):
			bad.append("tutorial resume_id")
		elif t["guided"] != true:
			bad.append("tutorial resume_id without guided")
	var fa = t["facts"]
	if typeof(fa) != TYPE_DICTIONARY or _keys(fa) != FACT_KEYS:
		bad.append("tutorial facts keys")
		return bad
	for k in FACT_BOOLS:
		if typeof(fa[k]) != TYPE_BOOL:
			bad.append("tutorial facts " + k)
	for k in FACT_MASKS:
		if not _int_in(fa[k], 0, MASK_MAX):
			bad.append("tutorial facts " + k)
	bad.append_array(_land_mark_problems(cat, w, fa["land_marks"]))
	bad.append_array(_flow_problems(cat, fa["layout_flow"], ri, wt))
	return bad


## ≤ 17 unique [fid, eid] in catalog order, each a pack bought this round on that field.
static func _land_mark_problems(cat, w: Dictionary, marks) -> Array:
	if typeof(marks) != TYPE_ARRAY or marks.size() > LAND_MARKS_MAX:
		return ["tutorial land_marks type"]
	var order: Array = []
	for fid in cat.field_order:
		for eid in cat.fields[fid]["expansions"]:
			order.append(eid)
	var last := -1
	for m in marks:
		if typeof(m) != TYPE_ARRAY or m.size() != 2 or typeof(m[0]) != TYPE_STRING or typeof(m[1]) != TYPE_STRING:
			return ["tutorial land_marks shape"]
		var i := order.find(m[1])
		if i <= last or cat.expansions[m[1]]["field"] != m[0]:
			return ["tutorial land_marks order/field %s" % str(m)]
		last = i
		var bought := false
		for f in w["fields"]:
			if f.get("id") == m[0] and typeof(f.get("expansions_bought")) == TYPE_ARRAY:
				bought = m[1] in f["expansions_bought"]
		if not bought:
			return ["tutorial land_marks not bought %s" % str(m)]
	return []


## Exactly six records in field order; stage idle / saved / applied / sold with the matching refs.
static func _flow_problems(cat, flow, ri: int, wt: int) -> Array:
	if typeof(flow) != TYPE_ARRAY or flow.size() != cat.field_order.size():
		return ["tutorial layout_flow size"]
	var bad: Array = []
	for i in flow.size():
		var e = flow[i]
		var fid: String = cat.field_order[i]
		if typeof(e) != TYPE_DICTIONARY or _keys(e) != FLOW_KEYS or e["field"] != fid:
			bad.append("layout_flow %s keys/field" % fid)
			continue
		if typeof(e["round_index"]) != TYPE_INT or e["round_index"] != ri:
			bad.append("layout_flow %s round_index" % fid)
		var sv = e["save_ref"]
		var ap = e["apply_ref"]
		var sv_ok := sv == null or (typeof(sv) == TYPE_DICTIONARY and _keys(sv) == SAVE_REF_KEYS \
			and _hex(sv["blueprint_id"], 32) and _int_in(sv["gen"], 1, Dec.MAX_JSON_INT) and _hex(sv["sha256"], 64))
		var ap_ok := ap == null or (typeof(ap) == TYPE_DICTIONARY and _keys(ap) == APPLY_REF_KEYS \
			and _hex(ap["nonce"], 32) and _hex(ap["quote_key"], 64) and _int_in(ap["t"], 0, wt))
		if not sv_ok or not ap_ok:
			bad.append("layout_flow %s ref" % fid)
			continue
		match e["stage"] if typeof(e["stage"]) == TYPE_STRING else "":
			"idle":
				if sv != null or ap != null:
					bad.append("layout_flow %s idle refs" % fid)
			"saved":
				if sv == null or ap != null:
					bad.append("layout_flow %s saved refs" % fid)
			"applied", "sold":
				if sv == null or ap == null:
					bad.append("layout_flow %s applied refs" % fid)
			_:
				bad.append("layout_flow %s stage" % fid)
	return bad
