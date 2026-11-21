extends Control
## Independent endpoint clipping of one DEV column. The shared scrolling geometry
## and full content height remain intact; only an incomplete edge unit is hidden.
const R3=preload("res://src/formal/ui/r3_style.gd")
var mask:Control
var body:VBoxContainer
var fit:=Vector2.ZERO
func _init()->void:
	mask=Control.new();mask.name="ColumnClip";mask.clip_contents=true;mask.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(mask)
	body=VBoxContainer.new();body.name="ColumnBody";mask.add_child(body)
	body.add_theme_constant_override("separation",0)
	body.minimum_size_changed.connect(update_minimum_size)
	resized.connect(_layout)
func _get_minimum_size()->Vector2:
	return body.get_combined_minimum_size() if is_instance_valid(body) else Vector2.ZERO
func _layout()->void:
	if not is_instance_valid(body):return
	body.size=size
	mask.position=Vector2.ZERO;mask.size=size;body.position=Vector2.ZERO
func fit_edges(view:Rect2,endpoint:bool,rows:Array)->void:
	_layout()
	var origin:float=body.get_global_rect().position.y
	# Once the short list reaches its last row, let the taller detail pane
	# keep scrolling while the tail of the list stays inside the viewport.
	var list_offset := 0.0
	if not rows.is_empty():
		var content_height := body.get_combined_minimum_size().y
		var list_scroll_limit := maxf(0.0, content_height - view.size.y)
		list_offset = clampf(view.position.y - origin - list_scroll_limit, 0.0, maxf(0.0, size.y - content_height))
		mask.position.y = list_offset
		origin += list_offset
	var available_height := size.y - list_offset
	var first:float=0.0;var last:float=available_height
	if endpoint:
		first=maxf(0,view.position.y-origin);last=minf(available_height,view.end.y-origin)
		var boxes:Array=R3.whole_line_boxes(mask)
		for row in rows:
			if row.is_visible_in_tree():
				var rr:Rect2=row.get_global_rect();boxes.append([rr.position.y-origin,rr.end.y-origin])
		for icon in body.find_children("*","TextureRect",true,false):
			if icon.is_visible_in_tree():
				var ir:Rect2=icon.get_global_rect();boxes.append([ir.position.y-origin,ir.end.y-origin])
		var changed:=true
		while changed:
			changed=false
			for b in boxes:
				if b[0]<first-.5 and b[1]>first+.5:first=b[1];changed=true
				if b[0]<last-.5 and b[1]>last+.5:last=b[0];changed=true
		# Finish a clipped card at its last complete ink/unit in this column only.
		for card in R3.whole_line_cards(mask):
			var cr:Rect2=card.get_global_rect()
			if cr.position.y-origin<last-.5 and cr.end.y-origin>last+.5:
				var ink_end:float=cr.position.y-origin
				for b in boxes:
					if b[1]<=last+.5 and b[1]>ink_end:ink_end=b[1]
				last=minf(last,ceilf(ink_end))
		# Card trim cannot expose only a fragment of a device row background.
		for row in rows:
			var rr:Rect2=row.get_global_rect()
			if rr.position.y-origin<last-.5 and rr.end.y-origin>last+.5:last=rr.position.y-origin
	first=clampf(first,0,available_height);last=clampf(last,first,available_height)
	fit=Vector2(first,last)
	mask.position=Vector2(0,list_offset+first);mask.size=Vector2(size.x,last-first)
	body.position=Vector2(0,-first)
