extends "res://tests/formal/ui_r3_s1_runner.gd"
## R9g6 missing evidence: actual scroll positions with overlapping viewports, unchanged world/quote.
## Run --job=terrain with independent --scratch/--out/--screens; this adds to, never replaces, the base matrix.
func case_terrain() -> void:
	cur = "R9g6-coverage"
	for rot in [1, 2, 3]:
		await _badge_case("ZH-G1BADGE-R%d-1920x1080-100-night" % rot, rot, "night", "normal", "", Vector2i(1920,1080))
		_release_holder()
	for pid in ["REG-LIST", "LAY-02", "DEV-ALERT", "OPS-DETAIL"]:
		for win in A1_WINDOWS:
			for pct in A1_SCALES:
				for th in ["day", "night"]:
					var tag := "%s-%dx%d-%d-%s" % [pid,win.x,win.y,pct,th]
					var fixture: String = await stage_page(pid,win,pct,th)
					await still_frames(3)
					shot_checks(tag,pid)
					var sc: ScrollContainer = fm.layout_dlg.ask._scroll if pid=="LAY-02" else fm.information.scroll
					var world_before: Dictionary = fm.session.world.duplicate(true)
					var frozen: Dictionary = fm.layout_dlg._shown.duplicate(true) if pid=="LAY-02" else {}
					var sb: VScrollBar = sc.get_v_scroll_bar()
					var limit := maxi(0,ceili(sb.max_value-sb.page))
					var step := maxi(1,floori(sb.page*0.8))
					var positions: Array = [0]
					while positions[-1]<limit:
						positions.append(mini(limit,positions[-1]+step))
					var spans: Array = []
					for i in positions.size():
						sc.scroll_vertical = positions[i]
						await still_frames(3)
						var visible_controls: Array = []
						var clip: Rect2 = sc.get_global_rect()
						for n in _all_nodes(sc):
							if n is Control and n.is_visible_in_tree() and clip.intersects(n.get_global_rect()):
								if n is Label or n is Button:
									visible_controls.append({"path":str(sc.get_path_to(n)),"text":n.text,"rect":_g4_rect(n),"fully_in_scroll":clip.encloses(n.get_global_rect())})
						var shot_tag := tag+"-SCROLL-%02d"%i
						spans.append([sc.scroll_vertical,sc.scroll_vertical+sb.page])
						r3_records.append({"coverage":shot_tag,"base_tag":tag,"fixture":fixture,"window":[win.x,win.y],"ui_percent":pct,"theme":th,
							"scroll":_g4_rect(sc),"offset":sc.scroll_vertical,"page":sb.page,"max":sb.max_value,"visible_controls":visible_controls,
							"world_t":fm.session.world["t"],"save_seq":fm.session.last_saved_seq,"quote":frozen})
						await shot(shot_tag)
						eq(shot_tag+": scroll is read-only",fm.session.world,world_before)
						if pid=="LAY-02": eq(shot_tag+": frozen quote unchanged",fm.layout_dlg._shown,frozen)
					ok(tag+": starts at content top",spans[0][0]==0,spans)
					ok(tag+": reaches content bottom",spans[-1][1]>=sb.max_value,spans)
					for i in range(1,spans.size()):
						ok(tag+": no uncovered vertical gap %d"%i,spans[i][0]<=spans[i-1][1],spans)
					r3_records.append({"coverage_union":tag,"spans":spans,"content_height":sb.max_value,"count":positions.size()})
					await unmount_fm()
					_release_holder()
