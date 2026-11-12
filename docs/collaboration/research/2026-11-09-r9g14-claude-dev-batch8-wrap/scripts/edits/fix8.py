p="tests/formal/ui_r3_s1_runner.gd"
s=open(p,encoding="utf-8").read()
a='''		ok(tag+": G4 detail retains threshold and loss",fm.confirm.info.text.contains("100 热量") and'''
b='''		# R9g14b8 (W2): the no-cooler copy says "热量超过 100 后" (was "超过 100 热量后"); the threshold is still there.
		ok(tag+": G4 detail retains threshold and loss",(fm.confirm.info.text.contains("100 热量") or R3S.plain(fm.confirm.info.text).contains("热量超过 100")) and'''
assert s.count(a)==1; s=s.replace(a,b); open(p,"w",encoding="utf-8").write(s)
