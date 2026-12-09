p="src/formal/ui/settings_panel.gd"
s=open(p,encoding="utf-8").read()
a='''	# R9g14b7 (B1): R3.cjk keeps 经营时间 / 当前 whole.
	status.text = preload("res://src/formal/ui/r3_style.gd").cjk("当前界面：%d%%（来源：%s）· 当前主题：%s（生效：%s；来源：%s）· 默认：界面 100%%、主题自动（经营时间）。" % ['''
b='''	# R9g14b7 (B1) / b8 (W2): R3.cjk (number + unit, ×/→, ranges; no word list since b8). b8: no final "。" — "间）。"
	# was the smallest unbreakable end (no break before ）/ 。) and left a 2.4 em ragged line after 主题自动（经营时 at
	# 1280@100 / 1920@100; "间）" keeps any such end under 2 em. The line is not in the SET-* design (product-only).
	status.text = preload("res://src/formal/ui/r3_style.gd").cjk("当前界面：%d%%（来源：%s）· 当前主题：%s（生效：%s；来源：%s）· 默认：界面 100%%、主题自动（经营时间）" % ['''
assert s.count(a)==1; s=s.replace(a,b); open(p,"w",encoding="utf-8").write(s)
p="tests/formal/ui_r3_s1_runner.gd"
s=open(p,encoding="utf-8").read()
a="			for wdt in range(fs * 3, fs * 16, 3):"
assert s.count(a)==1; s=s.replace(a,'			for wdt in range(fs * 8, fs * 16, 3):  # from 8 em: the widest unit (120 研究点) fits a line')
a='eq("R9g14b8 W1 number + unit never split (3–16 em, 12–21 px)"'
assert s.count(a)==1; s=s.replace(a,'eq("R9g14b8 W1 number + unit never split (8–16 em, 12–21 px)"')
a='areas.filter(func(c): return not (c.get_parent() is MarginContainer and c.get_parent().has_meta("whole_lines_clip") and c.get_parent().name == c.name))'
assert s.count(a)==1; s=s.replace(a,'areas.filter(func(c): return not (c.get_parent() is MarginContainer and c.get_parent().has_meta("whole_lines_clip") and (c.get_parent().name == c.name or str(c.name).begins_with("@"))))')
s=s.replace('"R9g14b8 B2 each whole-line area is inside its clip MarginContainer (named as the area)"','"R9g14b8 B2 each whole-line area is inside its clip MarginContainer (named as the area when the area has a set name)"')
a='默认：界面 100%、主题自动（经营时间）。",'
assert s.count(a)==1; s=s.replace(a,'默认：界面 100%、主题自动（经营时间）",  # b8: no final 。 (W2)')
open(p,"w",encoding="utf-8").write(s)
