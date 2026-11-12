extends RefCounted
## Bounded exact presentation integers; never used for world arithmetic or persistence.
const Feedback = preload("res://src/formal/ui/operating_feedback.gd")
const LIMIT := 64


static func valid(v) -> bool:
	if typeof(v) != TYPE_STRING or v.is_empty(): return false
	var digits: String = v.substr(1) if v.begins_with("-") else v
	if digits.is_empty() or digits.length()>LIMIT or (digits.length()>1 and digits.begins_with("0")) or v=="-0": return false
	for c in digits:
		if c < "0" or c > "9": return false
	return true


static func add(a: String,b: String) -> String:
	if not valid(a) or not valid(b): return ""
	var value: String = Feedback.add(a,b)
	return value if valid(value) else ""


static func neg(a: String) -> String:
	return "0" if a=="0" else (a.substr(1) if a.begins_with("-") else "-"+a)


static func micro(coins: int, negative := false) -> String:
	var s := "0" if coins==0 else str(coins)+"000000"
	return neg(s) if negative else s


static func fixed(a: String, places: int) -> String:
	return Feedback.fixed(a,places) if valid(a) else "不可用"


static func divide(a: String,n: int) -> String:
	if n<=0 or not valid(a): return ""
	var minus := a.begins_with("-")
	var digits := a.substr(1) if minus else a
	var rem := 0
	var out := ""
	for c in digits:
		rem = rem*10+c.to_int()
		out += str(rem/n)
		rem %= n
	out = out.lstrip("0")
	if out.is_empty(): out="0"
	return ("-" if minus and out!="0" else "")+out
