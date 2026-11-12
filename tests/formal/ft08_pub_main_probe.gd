extends "res://src/formal/formal_main.gd"
## The real main remains the only take owner. The callback only reads DTOs/notification arrays.
var pub_readers: Callable
var pub_delivery: Array = []
var pub_delivery_overflow := false
var pub_interesting := false


func _command_results() -> void:
	pub_interesting=not session._queue_results.is_empty() or not session._completed_recoveries.is_empty()
	if pub_interesting:
		if pub_delivery.size()>=32: pub_delivery_overflow=true
		else:
			pub_delivery.append({"stage":"before_main_take","frame_id":Engine.get_process_frames(),
				"commands":session._queue_results.duplicate(true),"recoveries":session._completed_recoveries.duplicate(true),
				"readers":pub_readers.call() if pub_readers.is_valid() else null})
	super._command_results()
	if pub_interesting and pub_delivery.size()<32:
		pub_delivery.append({"stage":"after_command_take","commands":session._queue_results.duplicate(true),
			"recoveries":session._completed_recoveries.duplicate(true),"notice":notice})


func _process(dt: float) -> void:
	super._process(dt)
	if pub_interesting and pub_delivery.size()<32:
		pub_delivery.append({"stage":"after_main_process","commands":session._queue_results.duplicate(true),
			"recoveries":session._completed_recoveries.duplicate(true),"notice":notice,
			"recovery_records":recovery_records.duplicate(true),"readers":pub_readers.call() if pub_readers.is_valid() else null})
	pub_interesting=false
