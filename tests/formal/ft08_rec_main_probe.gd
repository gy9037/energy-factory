extends "res://tests/formal/ft08_pub_main_probe.gd"
## Observe platform signals without suppressing the real Main's resume handling.
var rec_notifications: Array = []
var rec_notification_overflow := false


func _notification(what: int) -> void:
	var interesting: bool=what in [NOTIFICATION_APPLICATION_RESUMED,NOTIFICATION_APPLICATION_FOCUS_IN]
	var before = null if session==null else {"state":session.state,"t":session.world.get("t"),"hint":session.resume_hint}
	super._notification(what)
	if interesting:
		if rec_notifications.size()>=16: rec_notification_overflow=true
		else: rec_notifications.append({"what":what,"frame":Engine.get_process_frames(),"before":before,
			"after":null if session==null else {"state":session.state,"t":session.world.get("t"),"hint":session.resume_hint}})
