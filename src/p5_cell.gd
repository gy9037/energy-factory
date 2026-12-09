extends Control
# One fixed logical cell (96x72) of the field map. It is the only hit/focus target for
# its grid position; terrain art lives in sibling nodes with mouse_filter=IGNORE.
# PASS (not STOP) so unhandled wheel events still reach the compact-layout scroller.
var map
var gx:=0
var gy:=0
var sig:=""

func _init()->void:
	focus_mode=Control.FOCUS_ALL
	mouse_filter=Control.MOUSE_FILTER_PASS
	mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_LEFT:map.activate(gx,gy);accept_event()
		elif event.button_index==MOUSE_BUTTON_RIGHT:map.ui.cancel_mode();accept_event()
	elif event.is_action_pressed("ui_accept"):
		map.activate(gx,gy);accept_event()

func _notification(what:int)->void:
	match what:
		NOTIFICATION_MOUSE_ENTER:map.set_hover(self,true)
		NOTIFICATION_MOUSE_EXIT:map.set_hover(self,false)
		NOTIFICATION_FOCUS_ENTER,NOTIFICATION_FOCUS_EXIT:map.focus_moved(self)

func _draw()->void:map.draw_cell(self)
