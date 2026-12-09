extends "res://tests/formal/ui_r3_s1_runner.gd"
## Verify both trailing devices against the actual left-column clip after layout settles.
var result_path := ""

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--scratch="): scratch = arg.trim_prefix("--scratch=")
		if arg.begins_with("--result="): result_path = arg.trim_prefix("--result=")
	if not scratch.is_absolute_path() or not result_path.is_absolute_path():
		quit(2)
		return
	call_deferred("check_device_list")

func check_device_list() -> void:
	var started := Time.get_ticks_msec()
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	await process_frame
	for width in [1280, 1920]:
		for pct in [100, 125, 150]:
			for theme in ["day", "night"]:
				begin("%d @ %d%% %s" % [width, pct, theme])
				await stage_page("DEV-ALERT", Vector2i(width, 720 if width == 1280 else 1080), pct, theme)
				await still_frames(6)
				var info = fm.information
				var bar: VScrollBar = info.scroll.get_v_scroll_bar()
				info.scroll.scroll_vertical = ceili(bar.max_value - bar.page)
				await still_frames(6)
				var expected_end := maxi(0, ceili(bar.max_value - bar.page))
				eq("scroll settled at the actual bottom", info.scroll.scroll_vertical, expected_end)
				var viewport_rect: Rect2 = info.scroll.get_global_rect()
				var mask: Control = info.device_columns[0].mask
				var visible_area := viewport_rect.intersection(mask.get_global_rect()).grow(0.5)
				for id in [7, 8]:
					var button: Button = info.device_buttons.get(id)
					var fully_visible := false
					if is_instance_valid(button) and button.is_visible_in_tree():
						fully_visible = visible_area.encloses(button.get_parent().get_global_rect())
					ok("device #%d fully visible at scroll end" % id, fully_visible)
				await unmount_fm()
				_release_holder()
	_finish(result_path, started)
