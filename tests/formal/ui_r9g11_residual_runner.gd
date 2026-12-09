extends "res://tests/formal/ui_r3_s1_runner.gd"
## R9g11 real visible consumer preflight; synthetic pinned-clock page fixtures, not native paths.
const FULL_LEGEND := "✓ 可规划；应用时核对资金、科技与土地。"
const NO_LEGEND := "先选建筑，查看可规划位置。"
func _label_measure(l:Label) -> Dictionary:
	var f:Font=l.get_theme_font("font");var fs:int=l.get_theme_font_size("font_size")
	return {"text":l.text,"rect":_g4_rect(l),"font_size":fs,"advance":f.get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x,"full_legend_advance":f.get_string_size(FULL_LEGEND,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x,"height":f.get_height(fs),"visible":l.is_visible_in_tree()}
func case_terrain() -> void:
	cur="R9g11-preflight"
	for pid in ["LAY-01","DEV-ALERT","OPS-DETAIL"]:
		for win in A1_WINDOWS:
			for pct in A1_SCALES:
				for th in ["day","night"]:
					var tag:="%s-%dx%d-%d-%s"%[pid,win.x,win.y,pct,th]
					var fixture:String=await stage_page(pid,win,pct,th)
					if pid!="LAY-01":fm.information.scroll.scroll_vertical=0
					await still_frames(3)
					shot_checks(tag,pid)
					var rec:Dictionary={"tag":tag,"fixture":fixture,"window":[win.x,win.y],"actual_ui_percent":fm.ui_pct,"typography_scale":fm.ui_scale,"theme":th,"world_t":fm.session.world["t"],"last_report":fm.session.world.get("last_report"),"checks_scope":"new approved visible requirements; no model writes beyond existing fixture"}
					if pid=="LAY-01":
						var d=fm.layout_dlg
						eq(tag+": exact full selected legend",d.mark_caption.text,FULL_LEGEND)
						var lm:Dictionary=_label_measure(d.mark_caption)
						ok(tag+": full legend fits visible width",lm["full_legend_advance"]<=d.mark_caption.size.x,lm)
						rec["caption"]=lm;rec["head"]=_g4_rect(d.center_head);rec["title"]=_label_measure(d.center_title);rec["meta"]=_g4_rect(d.center_meta);rec["map"]=_g4_rect(d.dview)
						rec["head_children"]=[]
						for n in d.center_head.get_children():rec["head_children"].append({"name":n.name,"rect":_g4_rect(n),"visible":n.visible})
					else:
						var p=fm.information
						rec["title"]=_label_measure(p.page_title);rec["scroll"]=_g4_rect(p.scroll);rec["alert_title"]=_label_measure(p.alert_title);rec["alert_body"]=_label_measure(p.alert_body)
						if pid=="DEV-ALERT":
							eq(tag+": alert page title",p.page_title.text,"设备 · 告警")
							var desc:PackedStringArray=[]
							for n in _all_nodes(p.alert_box):
								if n is Label and n.is_visible_in_tree():desc.append(n.text)
							var d:Dictionary=World.device(fm.session.world,p.device_id);var q:Dictionary=Commands.repair_quote(cat,d)
							var body:String=" ".join(desc)
							ok(tag+": visible actual repair fee/time",body.contains(str(q["fee_C"])) and body.contains(str(q["dur_s"])),[body,q])
							ok(tag+": complete repair condition",not p.device_detail.text.contains("维修条件：\n") and not p.device_detail.text.ends_with("维修条件："),p.device_detail.text)
							rec["primary_actions"]=[]
							var prior_x:float=-INF;var prior_y:float=-INF
							for k in ["locate","move","upgrade","repair"]:
								var b:Button=p.device_actions[k];var r:Rect2=b.get_global_rect()
								ok(tag+": first-screen "+k,b.is_visible_in_tree() and p.scroll.get_global_rect().encloses(r),r)
								ok(tag+": action order "+k,r.position.y>prior_y+1 or (absf(r.position.y-prior_y)<=1 and r.position.x>prior_x),[prior_x,prior_y,r])
								prior_x=r.position.x;prior_y=r.position.y
								rec["primary_actions"].append({"key":k,"text":b.text,"rect":_g4_rect(b),"disabled":b.disabled})
							rec["card"]=_g4_rect(p.dev_card);rec["rows"]={}
							for k in p.dev_rows:rec["rows"][k]=_label_measure(p.dev_rows[k])
						else:
							eq(tag+": operations detail title",p.page_title.text,"运营 · 详情")
							var cols:HBoxContainer=p.panels["operations"].get_node("Columns")
							rec["columns"]=[_g4_rect(cols.get_child(0)),_g4_rect(cols.get_child(1))]
							if win.x==1280 and pct==100:
								ok(tag+": locked 658/488 columns",absf(cols.get_child(0).size.x-658)<=1 and absf(cols.get_child(1).size.x-488)<=1,rec["columns"])
							var labels:PackedStringArray=[]
							for n in _all_nodes(cols.get_child(0)):
								if n is Label and n.is_visible_in_tree():labels.append(n.text)
							ok(tag+": resident demand factor visible","\n".join(labels).contains("居民需求倍率"),labels)
							rec["market_labels"]=labels
					r3_records.append(rec)
					await shot(tag)
					if pid=="LAY-01":
						fm.layout_dlg.dinput.end_build();fm.layout_dlg._refresh_lay01();await still_frames(3)
						eq(tag+": exact no-selection hint",fm.layout_dlg.mark_caption.text,NO_LEGEND)
						r3_records.append({"tag":tag+"-unselected","caption":_label_measure(fm.layout_dlg.mark_caption)})
						await shot(tag+"-unselected")
						# All currently selectable draft kinds use this same visible legend consumer.
						for kind in fm.cat.kind_order:
							fm.layout_dlg._on_kind(kind)
							await still_frames(2)
							var sample:Dictionary=_label_measure(fm.layout_dlg.mark_caption)
							sample["kind"]=kind;sample["title"]=_label_measure(fm.layout_dlg.center_title);sample["meta"]=_g4_rect(fm.layout_dlg.center_meta)
							r3_records.append({"legend_kind":tag,"sample":sample,"actual_kind":fm.layout_dlg.building_kind()})
							if fm.layout_dlg.building_kind()==kind:
								eq(tag+": full semantic legend for "+kind,fm.layout_dlg.mark_caption.text,FULL_LEGEND)
								if fm.layout_dlg.mark_caption.text!=FULL_LEGEND: await shot(tag+"-kind-"+kind)
					await unmount_fm();_release_holder()

	# Real repair consumer, followed by display refresh without another transaction.
	await stage_page("DEV-ALERT",Vector2i(1280,720),100,"day")
	var info=fm.information
	var selected_id:int=info.device_id
	var original:Dictionary=World.device(fm.session.world,selected_id)
	var quote:Dictionary=Commands.repair_quote(cat,original)
	ok("actual thermal repair submitted",fm.session.submit("repair",[selected_id,original["status"]])["ok"])
	var saved:Dictionary=fm.session.world.duplicate(true)
	info.invalidate();info._process(0.21);await still_frames(3)
	var repair:Dictionary=World.device(fm.session.world,selected_id)["repair"]
	eq("paid repair retains real quote",repair["paid_C"],quote["fee_C"])
	ok("repair in progress shows paid fee and completion",info.alert_body.text.contains("已付 %d 金币"%repair["paid_C"]) and info.alert_body.text.contains("t=%d"%repair["end_t"]),info.alert_body.text)
	ok("active repair does not offer another payment",info.device_actions["repair"].disabled)
	eq("information refresh does not write world",fm.session.world,saved)
	r3_records.append({"repair_consumer":"real submit after pinned alert fixture","quote":quote,"repair":repair,"visible_body":info.alert_body.text})
	await shot("DEV-ALERT-repairing-1280x720-100-day")
	await unmount_fm();_release_holder()
