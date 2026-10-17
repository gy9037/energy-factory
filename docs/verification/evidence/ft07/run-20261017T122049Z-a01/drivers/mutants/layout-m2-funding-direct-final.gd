extends RefCounted
## FT-07 layout transactions, pure model (kickoff checklist v0.2 @ b697872, adopted baseline).
## Static functions only: they read the catalog and the given rows/values, never a Session, the UI
## or disk, and never change their inputs.
## §4.1 refund_C: what selling one device row returns, in whole coins.
## §4.2 sum_C / funding: C-level totals and the final balance of one net transaction, computed
## on the floor quotient and remainder of the coins so that no avoidable intermediate overflows.

const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")

const U := Dec.UC_PER_C
## INT64_MAX = Q_MAX * U + R_MAX.
const Q_MAX := 9223372036854
const R_MAX := 775807


static func _r(code: String, arg = null) -> Dictionary:
	return {"code": code, "arg": arg}


## §4.1 refund for selling row d, in C: {ok, C, err}. paid_C is the build price actually paid
## (upgrade and repair fees are not in it). Non-generators return floor(paid_C / 10); a broken
## generator (normal_expired / heat_broken, also while under repair) returns 0; a healthy one
## (status ok, on or paused) returns floor(paid_C * life_ms / (10 * lmax_ms)), computed as
## (p div D) * life + ((p mod D) * life) div D with D = 10 * lmax_ms so that p * life is never formed.
## Every term stays in int64: p <= 2^53 - 1, life <= lmax <= 2^53, (p mod D) * life < D * lmax.
## ok=false (C = 0) when the row is outside the loaded-save ranges; it is never clamped.
static func refund_C(cat, d: Dictionary) -> Dictionary:
	var kind = d.get("kind")
	if typeof(kind) != TYPE_STRING or not cat.kinds.has(kind):
		return {"ok": false, "C": 0, "err": "kind"}
	var p = d.get("paid_C")
	if typeof(p) != TYPE_INT or p < 0 or p > Dec.MAX_JSON_INT:
		return {"ok": false, "C": 0, "err": "paid_C"}
	var k: Dictionary = cat.kinds[kind]
	if k["role"] != "generator":
		return {"ok": true, "C": p / 10, "err": ""}
	var st = d.get("status")
	if typeof(st) != TYPE_STRING or not (st in World.G_STATUS):
		return {"ok": false, "C": 0, "err": "status"}
	if st != "ok":
		return {"ok": true, "C": 0, "err": ""}
	var lmax: int = k["life_running_s"] * 1000
	var life = d.get("life_ms")
	if lmax <= 0 or typeof(life) != TYPE_INT or life < 0 or life > lmax:
		return {"ok": false, "C": 0, "err": "life_ms"}
	var dd: int = 10 * lmax
	return {"ok": true, "C": (p / dd) * life + ((p % dd) * life) / dd, "err": ""}


## Checked sum of non-negative C amounts: {ok, v}. ok=false on a negative or non-int item or when
## the sum would pass INT64_MAX (it is never wrapped).
static func sum_C(values: Array) -> Dictionary:
	var s := 0
	for v in values:
		if typeof(v) != TYPE_INT or v < 0 or s > Dec.INT64_MAX - v:
			return {"ok": false, "v": 0}
		s += v
	return {"ok": true, "v": s}


## §4.2 funding of one transaction with net_C = B - R (positive = spend, negative = income) against
## the current balance coins_uC. Returns {ok, reason, short_C, est_coins_uC}:
## - ok: reason null, est_coins_uC = coins_uC - net_C * 10^6 (exact int64);
## - COINS_SHORT: the final balance would be negative (no overdraft), short_C whole coins missing;
## - AMOUNT_RANGE: the final balance is above INT64_MAX.
## est_coins_uC is null unless ok. Works on c = q * U + r (q floor, 0 <= r < U): only the final
## value decides, never coins + refund * 10^6 or net_C * 10^6. Exact for every int64 pair.
static func funding(coins_uC: int, net_C: int) -> Dictionary:
	var f: int = coins_uC - net_C * U
	if f < 0:
		var s: int = (-f + U - 1) / U
		return _funded(false, _r("COINS_SHORT", s), s, null)
	return _funded(true, null, 0, f)
	var q := Dec.coins_floor_C(coins_uC)
	var r := posmod(coins_uC, U)
	# q is in [-9223372036855, Q_MAX]. The two guards only matter beyond the current content bounds
	# (B <= 936 * 6800 C, R <= 936 * 900719925474099 C): q - net_C above INT64_MAX means a final
	# balance above INT64_MAX; q - net_C <= INT64_MIN means a shortfall that does not fit int64.
	if net_C < 0 and q > Dec.INT64_MAX + net_C:
		return _funded(false, _r("AMOUNT_RANGE"), 0, null)
	if net_C > 0 and q < -Dec.INT64_MAX + net_C:
		return _funded(false, _r("AMOUNT_RANGE"), 0, null)
	var qa: int = q - net_C
	if qa < 0:
		return _funded(false, _r("COINS_SHORT", -qa), -qa, null)
	if qa > Q_MAX or (qa == Q_MAX and r > R_MAX):
		return _funded(false, _r("AMOUNT_RANGE"), 0, null)
	# qa == Q_MAX gives Q_MAX * U + r = INT64_MAX - (R_MAX - r), the §4.2 form.
	return _funded(true, null, 0, qa * U + r)


static func _funded(ok: bool, reason, short: int, est) -> Dictionary:
	return {"ok": ok, "reason": reason, "short_C": short, "est_coins_uC": est}
