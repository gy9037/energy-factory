extends "res://tests/formal/ui_r3_s1_runner.gd"
## Batch8 probe (headless, /tmp runtime only): every r3s1 / r3s4 page × 1280/1920 × 100/125/150 × day staged as in the
## shot jobs and checked with the same shot_checks (layout + b7/b8 line-break / whole-line checks), no PNG.
## Args: ++ --out=... --scratch=... [--pages=A,B] [--themes=day]


func _initialize() -> void:
	var out := ""
	var themes := ["day"]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		elif a.begins_with("--scratch="): scratch = a.substr(10)
		elif a.begins_with("--pages="): only_pages = a.substr(8).split(",")
		elif a.begins_with("--themes="): themes = Array(a.substr(9).split(","))
	var t0 := Time.get_ticks_msec()
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	await process_frame
	begin("b8-pages-probe")
	var list: Array = PAGES + PAGES_S4
	for pid in list:
		if not only_pages.is_empty() and not pid in only_pages:
			continue
		for win in A1_WINDOWS:
			for pct in A1_SCALES:
				for theme_ in themes:
					if not theme_ in page_themes(pid):
						continue
					await stage_page(pid, win, pct, theme_)
					await still_frames(3)
					var tag := "%s-%dx%d-%d-%s" % [pid, win.x, win.y, pct, theme_]
					shot_checks(tag, pid)
					await unmount_fm()
					_release_holder()
	_finish(out, t0)
