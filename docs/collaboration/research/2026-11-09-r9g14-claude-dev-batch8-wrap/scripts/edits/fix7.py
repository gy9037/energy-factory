p="src/formal/ui/r3_style.gd"
s=open(p,encoding="utf-8").read()
a='''## R9g14b7 (B2): the text-line / button boxes of a scroll area's content, [top, bottom] from the content's top.
## b8: a label's lines are placed by its vertical alignment inside its box (centred chip labels).
static func whole_line_boxes(sc: ScrollContainer) -> Array:
	var out: Array = []
	if sc.get_child_count() == 0 or not sc.get_child(0) is Control:
		return out
	var content: Control = sc.get_child(0)
	var y0: float = content.get_global_rect().position.y
	for n in [content] + content.find_children("*", "", true, false):
		if not (n is Label or n is Button) or not n.is_visible_in_tree():
			continue
		var top: float = n.get_global_rect().position.y - y0
		if n is Button:'''
b='''## R9g14b7 (B2): the text-line / button boxes of a scroll area's content, [top, bottom] from the content's top.
## b8: a label's lines are placed by its vertical alignment inside its box (centred chip labels); a small leaf card
## (a PanelContainer with no nested panel and at most two text lines — the 供电路径 node chips) is one unit like a
## button, so a chip row is whole or hidden (FLOW-CANCEL-REPAIR 1920@150 cut the 接入 / 配电 / 降压 chips).
static func whole_line_boxes(sc: ScrollContainer) -> Array:
	var out: Array = []
	if sc.get_child_count() == 0 or not sc.get_child(0) is Control:
		return out
	var content: Control = sc.get_child(0)
	var y0: float = content.get_global_rect().position.y
	for n in [content] + content.find_children("*", "", true, false):
		if n is PanelContainer and n != content and n.is_visible_in_tree() and _leaf_chip(n):
			var pt: float = n.get_global_rect().position.y - y0
			out.append([pt, pt + n.size.y])
			continue
		if not (n is Label or n is Button) or not n.is_visible_in_tree():
			continue
		var top: float = n.get_global_rect().position.y - y0
		if n is Button:'''
assert s.count(a)==1; s=s.replace(a,b)
a='''## R9g14b7 / b8 (B2): apply the whole-line rule now;'''
b='''static func _leaf_chip(p: PanelContainer) -> bool:
	if p.find_children("*", "PanelContainer", true, false).any(func(c): return c.is_visible_in_tree()):
		return false
	var lines := 0
	for l in p.find_children("*", "Label", true, false):
		if l.is_visible_in_tree() and l.text != "":
			lines += maxi(1, l.get_visible_line_count())
	return lines >= 1 and lines <= 2


## R9g14b7 / b8 (B2): apply the whole-line rule now;'''
assert s.count(a)==1; s=s.replace(a,b)
open(p,"w",encoding="utf-8").write(s)
