extends "m1_package_probe.gd"
## Replay the captured late first-focus notification immediately before the startup gate.
## Uses the actual Main -> Session -> input cancellation path and all normal package checks.
var saw_recovery := false


func await_interactive() -> bool:
	m.session.changed.connect(func():
		if m.session.state == "recovering":
			saw_recovery = true)
	m._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	ok("startup replay leaves a pending focus recovery", m.session.resume_hint)
	var ready: bool = await super.await_interactive()
	ok("startup gate processes real recovery before menu intent", saw_recovery and not m.session.resume_hint)
	return ready
