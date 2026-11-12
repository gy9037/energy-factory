extends RefCounted
## Canonical decimal-string integers (FT-02 §4.3, K-04). Balances are stored as strings so that
## values above 2^53 survive JSON. A string is valid only if it is_valid_int() AND round-trips
## exactly through str(to_int()) (rejects "+5", "007", "-0", overflow wrap, "12a").

const UC_PER_C := 1000000
## Largest JSON-safe integer, 2^53 - 1 (FT-02 §10.1 item 1). Every saved JSON number, the
## generation seq and device ids share this bound.
const MAX_JSON_INT := 9007199254740991
## Largest canonical balance (int64). A sum that would pass it is rejected, never wrapped.
const INT64_MAX := 9223372036854775807


static func parse(s) -> Dictionary:
	if typeof(s) != TYPE_STRING:
		return {"ok": false, "v": 0}
	var t: String = s
	if not t.is_valid_int():
		return {"ok": false, "v": 0}
	var v := t.to_int()
	if str(v) != t:
		return {"ok": false, "v": 0}
	return {"ok": true, "v": v}


static func fmt(v: int) -> String:
	return str(v)


## JSON numbers arrive as float. Accept only integer-valued values within ±(2^53 - 1), and ints.
## A literal above the bound parses to a float >= 2^53 (round to nearest), so it is rejected here.
static func json_int(v) -> Dictionary:
	if typeof(v) == TYPE_INT:
		return {"ok": absi(v) <= MAX_JSON_INT, "v": v}
	if typeof(v) != TYPE_FLOAT:
		return {"ok": false, "v": 0}
	var f: float = v
	if is_nan(f) or is_inf(f) or f != floorf(f) or absf(f) > float(MAX_JSON_INT):
		return {"ok": false, "v": 0}
	return {"ok": true, "v": int(f)}


## Display only: whole coins, floor toward -inf, from µC. Exact for every int64 (no -uc: it wraps
## at -2^63).
static func coins_floor_C(uc: int) -> int:
	var q := uc / UC_PER_C
	if uc % UC_PER_C < 0:
		q -= 1
	return q


## COINS_SHORT: whole coins still missing to pay cost_uC from have_uC, ceil((cost - have) / 10^6).
## Exact for every int64 pair: it works on floor quotients and posmod remainders and never forms
## cost - have, which wraps when have is near -2^63 (FT05-IR-01).
static func short_C(cost_uC: int, have_uC: int) -> int:
	var d := coins_floor_C(cost_uC) - coins_floor_C(have_uC)
	return d + 1 if posmod(cost_uC, UC_PER_C) > posmod(have_uC, UC_PER_C) else d
