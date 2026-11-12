extends "res://tests/formal/ft08_pub_d_runner.gd"
## IR-PUBD-01: equivalent containers in a copy of a real report; no replacement DTO.


func _main(out: String) -> void:
	if job!="packed":
		await super._main(out)
		return
	var started := Time.get_ticks_msec()
	record_dir=out.get_base_dir(); cur="IR-PUBD-01 setup"
	if not ok("isolated paths",scratch.is_absolute_path() and screens.is_absolute_path() and screens.begins_with(record_dir+"/") and oracle_path.is_absolute_path()): _finish(out,started); return
	var loaded: Dictionary=Catalog.load_dir()
	if not ok("fixed catalog",loaded["ok"]): _finish(out,started); return
	cat=loaded["catalog"]; DirAccess.make_dir_recursive_absolute(screens)
	if await pub_mount("IR-PUBD-01",pub_seed()):
		if await d3_step():
			var original: Dictionary=m.session.last_step.duplicate(true)
			var world: Dictionary=m.session.world.duplicate(true)
			var source: Dictionary=pub_probe.projection.source.duplicate(true)
			var expected: Dictionary=pub_probe.projection.selected(cat,m.session.eco,m.session.world,"F01",1,pub_probe.configs["F01"],pub_probe.rates_version)
			for kind in ["Array","PackedInt32Array","PackedInt64Array","PackedStringArray"]:
				cur="IR-PUBD-01 "+kind
				if not packed_case(kind,original,expected): break
			eq("adapter tests never change real report",m.session.last_step,original)
			eq("adapter tests never change real world",m.session.world,world)
			eq("adapter tests never change real sealed source",pub_probe.projection.source,source)
			ok("transparent capture bounded",not pub_probe.pub_overflow and pub_probe.pub_log.size()<128)
			ok("unchanged main probe bounded",not m.pub_delivery_overflow and m.pub_delivery.size()<30)
	await unmount(); cur="IR-PUBD-01 completion"
	eq("all four container cases completed",done,["Array","PackedInt32Array","PackedInt64Array","PackedStringArray"])
	_finish(out,started)


func packed_case(kind: String,original: Dictionary,expected: Dictionary) -> bool:
	var report: Dictionary=original.duplicate(true)
	var h: Dictionary=report["fields"][0]["heat"]
	var key := "status" if kind=="PackedStringArray" else "ids"
	var type_: int=TYPE_ARRAY
	match kind:
		"PackedInt32Array": h[key]=PackedInt32Array(h[key]); type_=TYPE_PACKED_INT32_ARRAY
		"PackedInt64Array": h[key]=PackedInt64Array(h[key]); type_=TYPE_PACKED_INT64_ARRAY
		"PackedStringArray": h[key]=PackedStringArray(h[key]); type_=TYPE_PACKED_STRING_ARRAY
	if not ok("nonempty real generator slot",h[key].size()>0): return false
	eq("adapter container type",typeof(h[key]),type_)
	eq("conversion preserves all report values",JSON.stringify(report,"",false),JSON.stringify(original,"",false))
	var p=DProjection.new()
	var sealed: Dictionary=p.try_seal(m.session.world,report,pub_probe.configs,pub_probe.rates_version)
	if not ok("real try_seal succeeds",sealed["ok"],sealed): return false
	var copy: Dictionary=sealed["value"]["fields"]["F01"]["h"]
	eq("seal preserves container type",typeof(copy[key]),type_)
	eq("seal preserves container values",copy[key],h[key])
	var sealed_before: Dictionary=sealed.duplicate(true)
	var boundary: Dictionary=pub_probe.projection._published_boundary.duplicate()
	eq("real standalone publish succeeds",p.publish(sealed,"online",boundary),{"ok":true,"value":null,"error":""})
	eq("real selected projection has unchanged public DTO",p.selected(cat,m.session.eco,m.session.world,"F01",1,pub_probe.configs["F01"],pub_probe.rates_version),expected)
	var initial=h[key][0]
	h[key][0]="SOURCE" if key=="status" else 900001
	eq("changing adapter source does not change sealed copy",copy[key][0],initial)
	copy[key][0]="COPY" if key=="status" else 900002
	eq("changing sealed copy does not change adapter source",h[key][0],"SOURCE" if key=="status" else 900001)
	var nested := {}
	if kind=="Array":
		if not ok("real cooler adjacency is nested Array",h["c_adj"] is Array and h["c_adj"].size()>0 and h["c_adj"][0] is Array and h["c_adj"][0].size()>0): return false
		var first=h["c_adj"][0][0]
		h["c_adj"][0][0]=900003
		eq("Array deep copy isolates nested source mutation",copy["c_adj"][0][0],first)
		copy["c_adj"][0][0]=900004
		eq("Array deep copy isolates nested copy mutation",h["c_adj"][0][0],900003)
		nested={"initial":first,"source":h["c_adj"][0][0],"copy":copy["c_adj"][0][0]}
	# A fresh equivalent adapter is used for each validator negative control.
	var bad: Dictionary=original.duplicate(true)
	bad["fields"][0]["heat"].erase("out")
	var missing: Dictionary=p.try_seal(m.session.world,bad,pub_probe.configs,pub_probe.rates_version)
	eq("missing required slot returns failure Result",missing,{"ok":false,"value":null,"error":"SEAL_INPUT_INVALID"})
	var valid: Dictionary=p.try_seal(m.session.world,original,pub_probe.configs,pub_probe.rates_version)
	if not ok("fresh real report seals after negative control",valid["ok"]): return false
	p.publish(valid,"online",boundary)
	p.source["fields"]["F01"]["h"]["out"]=[]
	var bad_index: Dictionary=p.selected(cat,m.session.eco,m.session.world,"F01",1,pub_probe.configs["F01"],pub_probe.rates_version)
	eq("short selected array returns failure Result",bad_index,{"ok":false,"value":null,"error":"PROJECT_INPUT_INVALID"})
	eq("original report unchanged after both mutation directions",m.session.last_step,original)
	pub_store({"scope":"standalone equivalent adapter of a real Session report; not a live-world fault","container":kind,"container_type":type_,"slot":key,"original_report":original,"sealed_before_mutation":sealed_before,"source_after_mutation":h[key],"copy_after_mutation":copy[key],"nested_alias_check":nested,"expected_selected":expected,"missing_result":missing,"bad_index_result":bad_index})
	done.append(kind)
	return true
