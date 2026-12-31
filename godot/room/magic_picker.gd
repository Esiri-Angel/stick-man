class_name MagicPicker
extends PanelContainer
## The magic screen: one button for each of Magic.LIST.

signal picked(magic: Dictionary)

var _buttons: Array[Button] = []


func _ready() -> void:
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.04, 0.055, 0.13, 0.95)
	back.border_color = Color(0.27, 0.9, 0.82, 0.6)
	back.set_border_width_all(1)
	back.border_width_top = 3
	back.set_corner_radius_all(8)
	back.set_content_margin_all(8)
	add_theme_stylebox_override(&"panel", back)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override(&"h_separation", 8)
	grid.add_theme_constant_override(&"v_separation", 6)
	add_child(grid)
	for magic in Magic.LIST:
		grid.add_child(_make_button(magic))


func show_held(magic: Dictionary) -> void:
	for i in _buttons.size():
		_buttons[i].button_pressed = Magic.LIST[i].key == magic.key


func _make_button(magic: Dictionary) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(240, 46)
	button.toggle_mode = true
	button.focus_mode = Control.FOCUS_NONE
	for state: Array in [[&"normal", Color("131a33"), 0], [&"hover", Color("1d274a"), 0], [&"pressed", Color("22406a"), 2], [&"hover_pressed", Color("22406a"), 2]]:
		var box := StyleBoxFlat.new()
		box.bg_color = state[1]
		box.border_color = magic.colour
		box.set_border_width_all(state[2])
		box.set_corner_radius_all(6)
		button.add_theme_stylebox_override(state[0], box)
	button.pressed.connect(func() -> void: picked.emit(magic))
	button.draw.connect(_draw_button.bind(button, magic))
	_buttons.append(button)
	return button


func _draw_button(button: Button, magic: Dictionary) -> void:
	var at := Vector2(26, button.size.y / 2.0)
	var colour: Color = magic.colour
	button.draw_circle(at, 15.0, Color(colour, 0.28), true, -1.0, true)
	match magic.key:
		&"magic_fire":
			button.draw_colored_polygon(PackedVector2Array([at + Vector2(-8, 5), at + Vector2(-5, -5), at + Vector2(-2, -1), at + Vector2(2, -13), at + Vector2(9, 2), at + Vector2(5, 10), at + Vector2(-3, 10)]), colour)
		&"magic_time":
			button.draw_arc(at, 11.0, 0, TAU, 28, colour, 2.0, true)
			button.draw_line(at, at + Vector2(0, -8), colour, 2.0, true)
			button.draw_line(at, at + Vector2(6, 2), colour, 2.0, true)
		&"magic_bless":
			button.draw_rect(Rect2(at + Vector2(-2.5, -12), Vector2(5, 24)), colour)
			button.draw_rect(Rect2(at + Vector2(-9, -6), Vector2(18, 5)), colour)
		&"magic_clone", &"magic_raise":
			for x: float in [-7.0, 7.0, 0.0]:
				button.draw_circle(at + Vector2(x, -6), 3.6, colour if x == 0.0 else Color(colour, 0.6), true, -1.0, true)
				button.draw_line(at + Vector2(x, -2), at + Vector2(x, 10), colour if x == 0.0 else Color(colour, 0.6), 4.0, true)
		&"magic_void":
			button.draw_circle(at, 7.0, Color.BLACK, true, -1.0, true)
			for i in 3:
				button.draw_arc(at, 10.0 + i * 1.6, i * 2.1, i * 2.1 + 2.0, 12, colour, 2.0, true)
		&"magic_wind":
			for i in 3:
				button.draw_arc(at + Vector2(i * 2.0 - 3.0, (i - 1) * 7.0), 7.0, -1.4, 1.4, 12, colour, 2.0, true)
		&"magic_lightning":
			button.draw_colored_polygon(PackedVector2Array([at + Vector2(2, -13), at + Vector2(-7, 2), at + Vector2(-1, 2), at + Vector2(-3, 13), at + Vector2(8, -3), at + Vector2(1, -3)]), colour)
	var font := get_theme_default_font()
	button.draw_string(font, Vector2(52, at.y + 5), magic.name, HORIZONTAL_ALIGNMENT_LEFT, button.size.x - 56, 13, Color("f1eff8"))
