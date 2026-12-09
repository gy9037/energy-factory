extends RefCounted
## UI-IMPL-R3 S1: the main-screen income card as a pure read of Session.view() (observations DTO).
## Contract (R3-income1 handoff §5): current income = the latest settled second of this field,
## latest_step.metrics.income_uC; the total = window60.totals.income_uC, the gross sale income of
## the recorded operating seconds of this session in the last 60 (labelled "累计收入 · 近60秒"; under
## 60 recorded seconds the card says how many). It is not the wallet, net profit or a lifetime sum.
## Unknown is never shown as 0: no trusted view -> "—" / "—"; no settled second yet -> current "—".
## An empty field (no devices) has a structural 0 (A-05). A broken chain keeps the window total.
## Display only: nothing here simulates, writes or derives a price; values are the published ones.

const Big = preload("res://src/formal/session/view_numbers.gd")

const LABEL_TOTAL := "累计收入 · 近60秒"
const DASH := "—"


## µC integer string -> coins with exactly 2 decimals, truncated toward zero ("1200000" -> "1.20").
## Grouped by thousands ("12345670000" -> "12,345.67"). Invalid -> "".
static func coins2(uC: String) -> String:
	if not Big.valid(uC):
		return ""
	var neg := uC.begins_with("-")
	var hundredths := Big.divide(uC.substr(1) if neg else uC, 10000)
	if hundredths.is_empty():
		return ""
	hundredths = hundredths.lpad(3, "0")
	var whole := group(hundredths.left(hundredths.length() - 2))
	var out := whole + "." + hundredths.right(2)
	return ("-" + out) if neg and out != "0.00" else out


## Thousands grouping of a non-negative digit string ("2000" -> "2,000").
static func group(digits: String) -> String:
	var out := ""
	var n := digits.length()
	for i in n:
		out += digits[i]
		var left := n - 1 - i
		if left > 0 and left % 3 == 0:
			out += ","
	return out


## Whole coins for the top bar from a coin count (int) -> "2,000"; negative keeps its sign.
static func coins_int(c: int) -> String:
	return ("-" if c < 0 else "") + group(str(absi(c)))


## Energy mE string -> "24" / "1.5" (3 decimals, trailing zeros stripped).
static func energy(mE: String) -> String:
	return Big.fixed(mE, 3) if Big.valid(mE) else ""


## The card model. v = Session.view(fid, 0); devices = device count of the field; missing = the
## missing chain stage names (OverviewPanel.missing_stages) of the current world.
## -> {kind: earning|zero|disconnected|waiting|empty|unavailable, current: text, total: text,
##     n: int|null, current_uC: String|null, total_uC: String|null, sold_mE: String|null,
##     message: text, tone: ok|idle|warn|bad, stale: bool}
static func summarize(v: Dictionary, devices: int, missing: Array) -> Dictionary:
	var out := {"kind": "unavailable", "current": DASH, "total": DASH, "n": null, "current_uC": null,
		"total_uC": null, "sold_mE": null, "message": "收入数据暂不可用（等待可信存档）", "tone": "idle", "stale": false}
	if v.is_empty() or not v.get("ok", false) or typeof(v.get("window60")) != TYPE_DICTIONARY:
		return out
	var win: Dictionary = v["window60"]
	var n: int = int(win.get("n", 0))
	var totals: Dictionary = win.get("totals", {})
	var total: String = str(totals.get("income_uC", "0")) if n > 0 else "0"
	if not Big.valid(total):
		return out
	out["n"] = n
	out["total_uC"] = total
	out["total"] = coins2(total)
	var comp: Dictionary = v.get("completeness", {}) if typeof(v.get("completeness")) == TYPE_DICTIONARY else {}
	out["stale"] = comp.get("status", "") in ["stale", "gap"]
	var ls = v.get("latest_step")
	var m: Dictionary = {}
	if typeof(ls) == TYPE_DICTIONARY and typeof(ls.get("metrics")) == TYPE_DICTIONARY:
		m = ls["metrics"]
	var miss_text := "、".join(PackedStringArray(missing))
	if m.is_empty() or not Big.valid(str(m.get("income_uC", ""))):
		if devices == 0:
			# A-05: a field without any device sells nothing by construction (not an unknown).
			out.merge({"kind": "empty", "current": coins2("0"), "current_uC": "0",
				"message": "尚未产生收入 · 建造并接通供电路径", "tone": "idle"}, true)
		else:
			out.merge({"kind": "waiting", "message": "等待首次结算 · 尚无收入记录", "tone": "idle"}, true)
		return out
	var cur: String = str(m["income_uC"])
	var sold: String = str(m.get("sold", "0"))
	out["current_uC"] = cur
	out["current"] = coins2(cur)
	out["sold_mE"] = sold
	var rec := ("已记录 %d 秒" % n) if n < 60 else "近 60 秒"
	if devices == 0:
		out.merge({"kind": "empty", "message": "尚未产生收入 · 建造并接通供电路径", "tone": "idle"}, true)
	elif not missing.is_empty() or not m.get("connected", true):
		var why := (miss_text + "缺失") if miss_text != "" else "供电未接通"
		out.merge({"kind": "disconnected", "tone": "bad",
			"message": "%s · 当前售电为 %s" % [why, energy(sold)] if cur == "0" else "%s · %s" % [why, rec]}, true)
	elif cur == "0":
		out.merge({"kind": "zero", "tone": "warn", "message": "%s · 当前没有售电" % rec}, true)
	else:
		out.merge({"kind": "earning", "tone": "ok", "message": "%s · 售电 %s 电量/秒" % [rec, energy(sold)]}, true)
	if out["stale"]:
		out["message"] += " · 实绩早于当前配置，下一经营秒更新"
	return out
