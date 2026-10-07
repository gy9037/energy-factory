class_name FactorySimulation
extends RefCounted

const MAX_VALUE: int = 1_000_000_000
const BUILD_COST: int = 40
const ENERGY_PER_TICK: int = 4
const SALE_PER_TICK: int = 3

static func initial() -> Dictionary:
	return {"ticks": 0, "coins": 100, "energy": 0, "sold": 0, "built": false}

static func is_valid(s: Variant) -> bool:
	if not s is Dictionary or s.size() != 5:
		return false
	for key in ["ticks", "coins", "energy", "sold"]:
		if not s.has(key) or not (s[key] is int or s[key] is float):
			return false
		var n: float = float(s[key])
		if not is_finite(n) or n < 0 or n > MAX_VALUE or n != floor(n):
			return false
	return s.has("built") and s.built is bool

static func build(s: Dictionary) -> Dictionary:
	var result: Dictionary = s.duplicate(true)
	if result.built or result.coins < BUILD_COST:
		return result
	result.coins -= BUILD_COST
	result.built = true
	return result

static func advance(s: Dictionary, ticks: int) -> Dictionary:
	assert(is_valid(s) and ticks >= 0 and ticks <= 86400)
	var result: Dictionary = s.duplicate(true)
	for unused in range(ticks):
		if result.ticks >= MAX_VALUE:
			break
		result.ticks += 1
		if result.built:
			result.energy = mini(MAX_VALUE, int(result.energy) + ENERGY_PER_TICK)
			var sold_now: int = mini(SALE_PER_TICK, int(result.energy))
			result.energy -= sold_now
			result.coins = mini(MAX_VALUE, int(result.coins) + sold_now)
			result.sold = mini(MAX_VALUE, int(result.sold) + sold_now)
	return result

static func canonical(s: Dictionary) -> String:
	return "%d|%d|%d|%d|%s" % [s.ticks, s.coins, s.energy, s.sold, str(s.built)]
