extends "res://src/formal/ui/confirm_dialog.gd"
## Read-only recovery receipt. Acknowledgement never calls any economic command.
## EF-OPS-02 Fix11: Title, body and retry action strictly reflect live durable-save state
## and distinguish a previously saved offline generation from a newer syncing/failed generation.

signal retry_requested

var retry_btn: Button
var _last_state := "saved"
var _last_seq := -1
var _last_prev_seq := -1
var _last_err := ""

func _ready() -> void:
	super._ready()
	if dim != null:
		dim.mouse_filter = Control.MOUSE_FILTER_STOP
	info.name = "RecoveryInfo"
	cancel_btn.hide()
	retry_btn = Button.new()
	retry_btn.name = "RecoveryRetry"
	retry_btn.text = "重试保存"
	retry_btn.visible = false
	retry_btn.pressed.connect(func(): retry_requested.emit())
	var footer := ok_btn.get_parent()
	if footer != null:
		footer.add_child(retry_btn)
		footer.move_child(retry_btn, ok_btn.get_index())
	confirmed.connect(func(_tag): close())

static func title_for_state(save_state: String, seq: int = -1, prev_saved_seq: int = -1) -> String:
	var has_prev := prev_saved_seq >= 0 and seq > prev_saved_seq
	if save_state == "syncing":
		if has_prev:
			return "离线经营结果（第 %d 代已保存，第 %d 代正在同步…）" % [prev_saved_seq, seq]
		return ("离线经营结果（第 %d 代正在同步保存…）" % seq) if seq >= 0 else "离线经营结果（正在同步保存…）"
	if save_state == "failed":
		if has_prev:
			return "离线经营结果（第 %d 代已保存，第 %d 代同步失败，请重试）" % [prev_saved_seq, seq]
		return ("离线经营结果（第 %d 代同步失败，请重试）" % seq) if seq >= 0 else "离线经营结果（同步失败，请重试）"
	return ("离线经营结果（已计入存档 · 第 %d 代）" % seq) if seq >= 0 else "离线经营结果（已计入存档）"

func show_report(lines: PackedStringArray, save_state: String = "saved", seq: int = -1, err: String = "", prev_saved_seq: int = -1) -> void:
	var was_open := visible
	_last_state = save_state
	_last_seq = seq
	_last_prev_seq = prev_saved_seq
	_last_err = err
	var hdr := title_for_state(save_state, seq, prev_saved_seq)
	open("recovery", hdr, lines, "知道了")
	if retry_btn != null:
		retry_btn.visible = save_state == "failed"
		retry_btn.disabled = false
	if not was_open:
		if save_state == "failed" and retry_btn != null:
			retry_btn.grab_focus()
		else:
			ok_btn.grab_focus()

func update_save_state(lines: PackedStringArray, save_state: String, seq: int = -1, err: String = "", prev_saved_seq: int = -1) -> void:
	if not visible:
		return
	if save_state == _last_state and seq == _last_seq and prev_saved_seq == _last_prev_seq and err == _last_err and info.text == "\n".join(lines):
		return
	_last_state = save_state
	_last_seq = seq
	_last_prev_seq = prev_saved_seq
	_last_err = err
	title.text = title_for_state(save_state, seq, prev_saved_seq)
	info.text = "\n".join(lines)
	if retry_btn != null:
		retry_btn.visible = save_state == "failed"
		retry_btn.disabled = false

