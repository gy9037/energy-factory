extends SceneTree
# INFO-GLYPHS (run-20261014T0452Z): headless part of E1-05 for the aa84450 string table, through info1.sh
# against the aa84450 package pck. The full E1-05 driver (e1_05_v2.gd: runtime harvest + screenshots) is
# windowed and is deferred in this run; this driver only repeats its static-table analysis:
# - every record of --strings=<static_strings_aa84450.json> shaped with the P5 Label theme font at 14 and
#   12 px (analyze() copied from e1_05_v2.gd unchanged); a glyph is missing when the shaped glyph has no
#   valid font RID or is not a valid grapheme (whitespace excepted, as there);
# - the F3 store-message mapping block of e1_05_v2.gd (p3_store.gd / p3_session.gd English messages ->
#   ui.zh_message / ui.store_detail), unchanged;
# - records in src/p5_main.gd and src/p5_view.gd (the two files changed in this batch) flagged english by
#   the generator (no CJK + a run of 3+ Latin letters) are listed; expected none.
# No input, no screenshots, no save change beyond the boot. Writes info-glyphs-report.json into
# --verification-dir.
var ui
var fails:=0
var ts:TextServer
var en_re:=RegEx.create_from_string("[A-Za-z][A-Za-z_]{2,}")
func _init()->void:call_deferred("run")
func check(name:String,ok:bool,detail="")->void:
	print("%s %s %s"%["PASS" if ok else "FAIL",name,str(detail)])
	if not ok:fails+=1
func analyze(text:String,font:Font,size:int)->Dictionary:
	var hits:={};var missing:=[];var prim:Array=font.get_rids()
	for part in text.split("\n"):
		if part=="":continue
		var line:=TextLine.new();line.add_string(part,font,size)
		for g in ts.shaped_text_get_glyphs(line.get_rid()):
			var ch:=part.substr(int(g.start),int(g.end)-int(g.start))
			if ch=="":continue
			var fr:RID=g.font_rid
			var valid:bool=(int(g.flags)&TextServer.GRAPHEME_IS_VALID)!=0
			if not fr.is_valid() or not valid:
				if ch.strip_edges()!="" or not fr.is_valid():missing.append(ch)
				continue
			var nm:String="%s %s%s"%[ts.font_get_name(fr),ts.font_get_style_name(fr)," [primary]" if prim.has(fr) else " [fallback]"]
			var cls:="cjk" if ch.unicode_at(0)>=0x2E80 else ("ascii" if ch.unicode_at(0)<128 else "punct_other")
			var k:=nm+"|"+cls
			hits[k]=int(hits.get(k,0))+1
	return {"hits":hits,"missing":missing}
func run()->void:
	ts=TextServerManager.get_primary_interface()
	var spath:=""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--strings="):spath=a.trim_prefix("--strings=")
	root.size=Vector2i(1280,720)
	ui=load("res://p5.tscn").instantiate();root.add_child(ui)
	await process_frame
	ui.set_process(false)
	var tf:Font=ui.get_theme_font("font","Label")
	var fb:Font=ThemeDB.fallback_font
	var rep:={"text_server":ts.get_name(),"label_font_name":tf.get_font_name(),"label_font_same_as_fallback":tf==fb,
		"fallback_font_path":fb.resource_path,"strings_file":spath,"strings_sha256":FileAccess.get_sha256(spath) if spath!="" else ""}
	print("FONT ",JSON.stringify(rep))
	var static_list:Array=JSON.parse_string(FileAccess.get_file_as_string(spath)) if spath!="" else []
	var hits:={};var missing:=[];var en_changed:=[]
	for s in static_list:
		for sz in [14,12]:
			var a:=analyze(String(s.text),tf,sz)
			for k in a.hits:hits[k]=int(hits.get(k,0))+int(a.hits[k])
			if not a.missing.is_empty():missing.append({"text":s.text,"src":s.src,"size":sz,"missing":a.missing})
		var f:=String(s.src).split(":")[0]
		if bool(s.english) and (f=="src/p5_main.gd" or f=="src/p5_view.gd"):en_changed.append({"text":s.text,"src":s.src})
	rep.static_strings=static_list.size();rep.font_hits=hits;rep.missing=missing;rep.english_in_changed_files=en_changed
	check("static_list_loaded",static_list.size()>=600,static_list.size())
	check("no_missing_glyph_static_14_12",missing.is_empty(),missing)
	check("no_english_record_in_p5_main_p5_view",en_changed.is_empty(),en_changed)
	# F3 store-message mapping (e1_05_v2.gd block, unchanged).
	var unmapped:=[];var mapped:=[]
	for s in static_list:
		var t:=String(s.text)
		if not String(s.src).begins_with("src/p3_s"):continue
		if not (bool(s.english) and t.find(" ")>=0) and t.find("payload")<0:continue
		for m in ["尚未保存："+t,t]:
			var zh:String=ui.zh_message(m)
			var latin:=[]
			for w in en_re.search_all(zh):latin.append(w.get_string())
			mapped.append({"src":s.src,"in":m,"out":zh,"detail":ui.store_detail(m)})
			if zh==m or not latin.is_empty() or ui.store_detail(m)!="技术详情："+t:unmapped.append({"src":s.src,"in":m,"out":zh,"latin":latin})
	rep.store_message_mapping=mapped
	check("F3_store_messages_all_mapped",mapped.size()>=24 and unmapped.is_empty(),{"mapped":mapped.size(),"unmapped":unmapped})
	print("FONTHITS ",JSON.stringify(hits))
	var fo:=FileAccess.open(ui.session.store.path_for("info-glyphs-report.json"),FileAccess.WRITE)
	fo.store_string(JSON.stringify(rep,"  ",false));fo.close()
	print("INFO_GLYPHS_RESULT failures=",fails)
	ui.queue_free();await process_frame
	quit(1 if fails>0 else 0)
