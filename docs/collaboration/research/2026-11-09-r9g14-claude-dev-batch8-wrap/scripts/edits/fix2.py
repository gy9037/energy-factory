p="tests/formal/ui_r3_s1_runner.gd"
s=open(p,encoding="utf-8").read()
a='	eq("R9g14b5 help: no single-character last line in H01–H14 at the six real widths", orphans.slice(0, 5), [])'
b='''	# R9g14b8 (W3, §12.2): a one-character paragraph end is not one of the four rules; H04 "少赚。" and H05 "（向上取整）"
	# went back to the design wording, which ends 赚。 / 整。 alone at 920 / 18 (no line-start mark, no ≥ 2 em tail).
	# Was: no single-character last line at all; now: exactly these two, any other still fails.
	eq("R9g14b5/b8 help: single-character last lines in H01–H14 at the six real widths = only the two design-wording ends (H04 赚。, H05 整。 at 920/18)", orphans.slice(0, 5).map(func(o): return [o[0], o[1], str(o[2])]), [["H04", [920, 18], "赚。"], ["H05", [920, 18], "整。"]])'''
assert s.count(a)==1; s=s.replace(a,b); open(p,"w",encoding="utf-8").write(s)
