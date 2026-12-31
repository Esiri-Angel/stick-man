class_name UITheme
## Slanted glass buttons with a teal edge, in place of the plain grey ones.

static var _heading: FontVariation


## The game's own bold, leaning letters, made from the built-in font.
static func heading() -> Font:
	if not _heading:
		_heading = FontVariation.new()
		_heading.base_font = ThemeDB.fallback_font
		_heading.variation_embolden = 1.1
		_heading.variation_transform = Transform2D(Vector2(1, 0.22), Vector2(0, 1), Vector2.ZERO)
		_heading.spacing_glyph = 1
	return _heading


## The one button on a screen that matters most: solid teal.
static func strong(button: Button) -> void:
	for state: Array in [[&"normal", Color("15a394")], [&"hover", Color("1fc4b2")], [&"pressed", Color("0d7a70")]]:
		var box := StyleBoxFlat.new()
		box.bg_color = state[1]
		box.border_color = Color("b9fff4")
		box.border_width_bottom = 3
		box.set_corner_radius_all(6)
		box.skew = Vector2(0.16, 0)
		box.shadow_color = Color(0.15, 0.9, 0.8, 0.35)
		box.shadow_size = 7
		button.add_theme_stylebox_override(state[0], box)
	button.add_theme_color_override(&"font_color", Color.WHITE)


## Buttons give a little when pressed, and screens slide open.
static func bring_alive(on: Node) -> void:
	for child in on.get_children():
		if child is Button:
			child.button_down.connect(_squeeze.bind(child, 0.93))
			child.button_up.connect(_squeeze.bind(child, 1.0))
		bring_alive(child)


static func _squeeze(button: Button, size: float) -> void:
	button.pivot_offset = button.size / 2.0
	button.create_tween().tween_property(button, ^"scale", Vector2.ONE * size, 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


static func slide_open(panel: Control) -> void:
	panel.visibility_changed.connect(func() -> void:
		if not panel.is_visible_in_tree():
			return
		panel.modulate.a = 0.0
		panel.scale = Vector2(1.0, 0.9)
		var move := panel.create_tween().set_parallel()
		move.tween_property(panel, ^"modulate:a", 1.0, 0.14)
		move.tween_property(panel, ^"scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))


static func make() -> Theme:
	var theme := Theme.new()
	var looks := {
		&"normal": [Color(0.05, 0.07, 0.15, 0.74), Color(0.27, 0.9, 0.82, 0.5)],
		&"hover": [Color(0.09, 0.14, 0.27, 0.86), Color(0.27, 0.9, 0.82, 0.95)],
		&"pressed": [Color(0.12, 0.42, 0.42, 0.95), Color(0.75, 1.0, 0.95, 1.0)],
		&"disabled": [Color(0.05, 0.07, 0.15, 0.5), Color(0.5, 0.55, 0.65, 0.4)],
	}
	for key: StringName in looks:
		var box := StyleBoxFlat.new()
		box.bg_color = looks[key][0]
		box.border_color = looks[key][1]
		box.border_width_bottom = 2
		box.border_width_left = 1
		box.set_corner_radius_all(5)
		box.skew = Vector2(0.16, 0)
		box.shadow_color = Color(0, 0, 0, 0.35)
		box.shadow_size = 3
		box.content_margin_left = 9
		box.content_margin_right = 9
		box.content_margin_top = 4
		box.content_margin_bottom = 4
		theme.set_stylebox(key, &"Button", box)
	theme.set_color(&"font_color", &"Button", Color("e6f4ff"))
	theme.set_color(&"font_hover_color", &"Button", Color.WHITE)
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.04, 0.055, 0.13, 0.94)
	panel.border_color = Color(0.27, 0.9, 0.82, 0.6)
	panel.set_border_width_all(1)
	panel.border_width_top = 3
	panel.set_corner_radius_all(8)
	panel.set_content_margin_all(8)
	theme.set_stylebox(&"panel", &"PanelContainer", panel)
	theme.set_color(&"font_outline_color", &"Label", Color(0.03, 0.04, 0.1, 0.9))
	theme.set_constant(&"outline_size", &"Label", 4)
	return theme
