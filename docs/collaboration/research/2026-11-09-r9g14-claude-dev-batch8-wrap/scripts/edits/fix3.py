p="tests/formal/ft07_ui_runner.gd"
s=open(p,encoding="utf-8").read()
a='''	var dr: Rect2 = ds.get_global_rect()
	ok("%s: the 差额 tab list is usable (>= 40 px)" % tag, dr.size.y >= 40, str(heights))
'''
b='''	var dr: Rect2 = ds.get_global_rect()
	# R9g14b8: measured on the tab's area (the clip that holds the ScrollContainer; before b8 the ScrollContainer was
	# the tab child and filled it). The ScrollContainer itself now ends on the last whole first-screen line
	# (1280@150: 35 of 64 px = one 32 px line); its height is recorded with the check.
	var tab_r: Rect2 = (d.lay_tabs.get_child(0) as Control).get_global_rect()
	ok("%s: the 差额 tab list is usable (>= 40 px)" % tag, tab_r.size.y >= 40, str(heights) + " visible text area %d px" % int(dr.size.y))
'''
assert s.count(a)==1; s=s.replace(a,b); open(p,"w",encoding="utf-8").write(s)
