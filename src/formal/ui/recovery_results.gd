extends "res://src/formal/ui/confirm_dialog.gd"
## Read-only recovery receipt. Acknowledgement never calls any economic command.

func _ready() -> void:
	super._ready()
	info.name = "RecoveryInfo"
	cancel_btn.hide()
	confirmed.connect(func(_tag): close())

func show_report(lines: PackedStringArray) -> void:
	var was_open := visible
	open("recovery","离线经营结果（已计入存档）",lines,"知道了")
	if not was_open: ok_btn.grab_focus()
