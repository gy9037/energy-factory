p="tests/formal/ui_r3_s1_runner.gd"
s=open(p,encoding="utf-8").read()
a='		eq(tag + ": R9g14b5 help no single-character last line", _orphan_lines(bl.text, font, fs, wdt), [])'
b='''		# R9g14b8 (W3, §12.2): was "no single-character last line"; the design-wording paragraph ends H04 "赚。" and
		# H05 "整。" are allowed (not one of the four rules); any other one-character line still fails.
		eq(tag + ": R9g14b5/b8 help no single-character last line (except the design-wording ends H04 赚。 / H05 整。)", _orphan_lines(bl.text, font, fs, wdt).filter(func(o): return not ((pid == "H04" and str(o) == "赚。") or (pid == "H05" and str(o) == "整。"))), [])'''
assert s.count(a)==1; s=s.replace(a,b); open(p,"w",encoding="utf-8").write(s)
