class_name WeaponPicker
extends PanelContainer
## The weapon screen: one button for every weapon in Weapons.LIST.

signal picked(weapon: Dictionary)

const COLUMNS := 4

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
	grid.columns = COLUMNS
	grid.add_theme_constant_override(&"h_separation", 6)
	grid.add_theme_constant_override(&"v_separation", 5)
	add_child(grid)
	for weapon in Weapons.LIST:
		grid.add_child(_make_button(weapon))
	show_held(Weapons.LIST[0])


func show_held(weapon: Dictionary) -> void:
	for i in _buttons.size():
		_buttons[i].button_pressed = Weapons.LIST[i] == weapon


func _make_button(weapon: Dictionary) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(0, 50)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.toggle_mode = true
	button.focus_mode = Control.FOCUS_NONE
	button.tooltip_text = weapon.about
	for state: Array in [[&"normal", Color("131a33"), 0], [&"hover", Color("1d274a"), 0], [&"pressed", Color("22406a"), 2], [&"hover_pressed", Color("22406a"), 2]]:
		var box := StyleBoxFlat.new()
		box.bg_color = state[1]
		box.border_color = weapon.colour
		box.set_border_width_all(state[2])
		box.set_corner_radius_all(6)
		button.add_theme_stylebox_override(state[0], box)
	button.pressed.connect(func() -> void: picked.emit(weapon))
	button.draw.connect(_draw_button.bind(button, weapon))
	_buttons.append(button)
	return button


func _draw_button(button: Button, weapon: Dictionary) -> void:
	var middle := button.size.y / 2.0
	# Icons are drawn a little smaller so every weapon fits.
	button.draw_set_transform(Vector2(2, middle * 0.2), 0.0, Vector2(0.8, 0.8))
	if weapon.kind != &"none":
		# A pair of hands holding the weapon diagonally.
		var way := Vector2(1, -1).normalized()
		var paired: bool = weapon.kind in WeaponArt.PAIRED
		var hold := {
			&"hand_f": Vector2(20, middle + 12), &"hand_b": Vector2(30, middle + 14), &"line": Vector2(20, 0),
			&"grip_f": way, &"grip_b": Vector2(0.9, -0.44) if weapon.kind == &"nunchaku" else way,
		}
		if weapon.kind == &"staff":
			hold.hand_f = Vector2(26, middle + 3)
		elif weapon.kind == &"maul":
			hold.hand_f = Vector2(20, middle + 14)
		elif weapon.kind in [&"rope", &"sickle"]:
			hold.hand_f = Vector2(24, middle + 4)
			hold.hand_b = Vector2(14, middle + 14)
		elif not paired:
			hold.hand_f = Vector2(17, middle + 13)
		var j: Dictionary[StringName, Vector2] = {}
		j.assign(hold)
		var still := weapon.duplicate()
		still.power = weapon.power if weapon.power == &"ember" else &""
		if paired:
			WeaponArt.paint(button, j, still, true, Color.WHITE, false, 0.0, 0.0)
		WeaponArt.paint(button, j, still, false, Color.WHITE, false, 0.0, 0.0)
	else:
		button.draw_circle(Vector2(28, middle), 10.0, Color("e4dccf"), true, -1.0, true)
		for i in 3:
			button.draw_line(Vector2(21, middle - 4 + i * 4), Vector2(35, middle - 4 + i * 4), Color("9b9387"), 1.0, true)
	button.draw_set_transform(Vector2.ZERO)
	var font := get_theme_default_font()
	var words: PackedStringArray = (weapon.name as String).split(" ")
	var last := words[-1]
	words.remove_at(words.size() - 1)
	var lines := PackedStringArray([last])
	if not words.is_empty():
		lines.insert(0, " ".join(words))
	var y := middle - 6.5 * (lines.size() - 1)
	for text in lines:
		button.draw_string(font, Vector2(54, y), text, HORIZONTAL_ALIGNMENT_LEFT, button.size.x - 56, 12, Color("f1eff8"))
		y += 13.0
	var grade: String = weapon.grade + (" · " + weapon.element if weapon.has("element") else "")
	var small := 9 if grade.length() > 16 else 10
	button.draw_string(font, Vector2(54, y + 1), grade, HORIZONTAL_ALIGNMENT_LEFT, button.size.x - 56, small, weapon.colour)
