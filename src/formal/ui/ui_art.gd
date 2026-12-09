extends RefCounted
## Display-only skin. SVGs are sampled once per supported UI scale, never per frame.
## Texture pixel slices = source slices * scale; node.scale stays ONE; no expand-margin trick.
const ROOT := "res://assets/formal/ui-remainder-v1/efui-"
static var _textures: Dictionary = {}
static var _styles: Dictionary = {}


static func texture(id: String, s: float) -> Texture2D:
	var key := "%s@%d" % [id, roundi(s * 100)]
	if not _textures.has(key):
		var raw := FileAccess.get_file_as_string(ROOT + id + ".svg")
		if raw.is_empty():
			# Exported packages carry the imported texture, not the raw SVG source. Use it as a
			# packaging fallback so the shipped UI keeps its icons/styles; the editor path below
			# still rasterizes at the requested UI scale for crisp 125/150 output.
			var imported := load(ROOT + id + ".svg") as Texture2D
			if imported != null:
				_textures[key] = imported
				return imported
			push_error("UI art SVG missing: " + key)
			return null
		var image := Image.new()
		var err := image.load_svg_from_string(raw, s)
		if err != OK:
			push_error("UI art SVG failed: " + key)
			return null
		_textures[key] = ImageTexture.create_from_image(image)
	return _textures[key]


static func slices(id: String) -> Vector4:
	if id == "divider": return Vector4.ZERO
	if id == "page-header": return Vector4(32, 12, 12, 12)
	# This short notice carries a vertical accent in its centre slice. Twelve-pixel top/bottom
	# slices squash it to a tiny dash on a single text row; eight preserves the rounded corners
	# while leaving enough centre height for the full accent to remain visible.
	if id == "notice-error": return Vector4(12, 8, 12, 8)
	if id in ["panel", "dialog", "card", "card-inset"]: return Vector4(16, 16, 16, 16)
	return Vector4(12, 12, 12, 12)


static func style(id: String, s: float, content := Vector4(8, 4, 8, 4)) -> StyleBoxTexture:
	var key := "%s@%d/%s" % [id, roundi(s * 100), str(content)]
	if not _styles.has(key):
		var box := StyleBoxTexture.new()
		box.texture = texture(id, s)
		var edge := slices(id)
		for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			box.set_texture_margin(side, edge[side] * s)
			box.set_content_margin(side, content[side] * s)
		box.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		box.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		_styles[key] = box
	return _styles[key]


static func apply_theme(t: Theme, s: float) -> void:
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		t.set_stylebox(state, "Button", style("button-" + state, s))
	t.set_stylebox("hover_pressed", "Button", style("button-pressed", s))
	t.set_stylebox("separator", "HSeparator", style("divider", s, Vector4(0, 2, 0, 2)))
	t.set_constant("separation", "HSeparator", roundi(4 * s))


static func panel(node: Control, id: String, s: float, content := Vector4(4, 2, 4, 2)) -> void:
	node.add_theme_stylebox_override("panel", style(id, s, content))


static func label(node: Label, id: String, s: float, content := Vector4(4, 1, 4, 1)) -> void:
	node.add_theme_stylebox_override("normal", style(id, s, content))


static func selected(button: Button, active: bool, s: float) -> void:
	# Does not touch toggle_mode, disabled, focus, icon, text, tooltip or signals.
	if active:
		for slot in ["normal", "hover", "pressed", "hover_pressed"]:
			button.add_theme_stylebox_override(slot, style("selection", s))
	else:
		for slot in ["normal", "hover", "pressed", "hover_pressed"]:
			button.remove_theme_stylebox_override(slot)


static func button_icon(button: Button, id: String, s: float) -> void:
	button.icon = texture("icon-" + id, s) if id != "" else null
	button.set_meta("ui_icon", id)
	button.add_theme_constant_override("icon_max_width", roundi(32*s))


static func label_icon(node: Label, id: String, s: float, background := "") -> void:
	label_symbol(node, "icon-" + id if id != "" else "", s, background)
	node.set_meta("ui_icon", id)


static func label_symbol(node: Label, asset: String, s: float, background := "") -> void:
	# Keep Label identity, text, parent path and focus anchor. A noninteractive child occupies
	# the style's left content margin; it cannot intercept mouse or enter the focus chain.
	var icon := node.get_node_or_null("UIResourceIcon") as TextureRect
	if icon == null:
		icon = TextureRect.new()
		icon.name = "UIResourceIcon"
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.focus_mode = Control.FOCUS_NONE
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		node.add_child(icon)
		icon.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	icon.visible = asset != ""
	icon.texture = texture(asset, s) if asset != "" else null
	icon.offset_left = 0
	icon.offset_right = 32*s
	icon.offset_top = -16*s
	icon.offset_bottom = 16*s
	node.set_meta("ui_symbol", asset)
	var margin := 36*s if asset != "" else 0.0
	var box: StyleBox
	if background != "": box = style(background, s, Vector4(margin/s, 0, 0, 0))
	else:
		box = StyleBoxEmpty.new()
		box.content_margin_left = margin
	node.add_theme_stylebox_override("normal", box)
	# Icons are 32*s; native text and wrapping continue to own the remaining height.
	node.custom_minimum_size.y = 32*s if asset != "" else 0.0


static func optional_header(title: Label, s: float) -> bool:
	# Do not force an extra title row/height to accommodate the 24*s top+bottom slices.
	var owned: StyleBox = title.get_meta("ui_header_owned") if title.has_meta("ui_header_owned") else null
	var current: StyleBox = title.get_theme_stylebox("normal") if title.has_theme_stylebox_override("normal") else null
	if title.size.y < 24*s:
		# Only withdraw our own override. Another caller may have replaced it since apply.
		if owned != null and current == owned:
			var previous: StyleBox = title.get_meta("ui_header_previous") if title.has_meta("ui_header_previous") else null
			if previous != null:
				title.add_theme_stylebox_override("normal", previous)
			else:
				title.remove_theme_stylebox_override("normal")
		for key in ["ui_header_owned", "ui_header_previous"]:
			if title.has_meta(key): title.remove_meta(key)
		title.set_meta("ui_header_status", "deferred: existing title shorter than slice minimum")
		return false
	if owned == null or current != owned:
		# Capture the local override, not the inherited Theme (which may change with scale).
		if current != null: title.set_meta("ui_header_previous", current)
		elif title.has_meta("ui_header_previous"): title.remove_meta("ui_header_previous")
	var header := style("page-header", s, Vector4(36, 0, 12, 0))
	title.add_theme_stylebox_override("normal", header)
	title.set_meta("ui_header_owned", header)
	title.set_meta("ui_header_status", "applied")
	return true
