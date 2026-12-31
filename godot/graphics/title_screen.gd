class_name TitleScreen
extends CanvasLayer
## The way in: the Captain in the moonlight, where you choose what he carries.

signal started

var room: Node2D
var _figure: Stickman
var _stand := Node2D.new()
var _art := Control.new()
var _weapon_text := Label.new()
var _magic_text := Label.new()
var _about := Label.new()
var _weapon := 0
var _magic := 0
var _age := 0.0
var _swap := 0.0
var _leaving := false


func _ready() -> void:
	layer = 5
	_art.set_anchors_preset(Control.PRESET_FULL_RECT)
	_art.draw.connect(_paint)
	add_child(_art)
	_figure = preload("res://characters/stickman.tscn").instantiate()
	_figure.has_armour = true
	_figure.lit = Color(0.62, 0.76, 1.0, 0.9)
	_stand.add_child(_figure)
	add_child(_stand)
	var box := VBoxContainer.new()
	box.theme = UITheme.make()
	box.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	box.offset_left = 40
	box.offset_top = -26
	box.custom_minimum_size = Vector2(290, 0)
	box.add_theme_constant_override(&"separation", 7)
	add_child(box)
	box.add_child(_row("WEAPON", _weapon_text, _turn_weapon))
	box.add_child(_row("MAGIC", _magic_text, _turn_magic))
	_about.add_theme_font_size_override(&"font_size", 11)
	_about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_about.custom_minimum_size = Vector2(290, 46)
	_about.modulate = Color(0.8, 0.87, 1.0)
	box.add_child(_about)
	var go := Button.new()
	go.text = "FIGHT"
	go.focus_mode = Control.FOCUS_NONE
	go.custom_minimum_size = Vector2(290, 40)
	go.add_theme_font_override(&"font", UITheme.heading())
	go.add_theme_font_size_override(&"font_size", 20)
	UITheme.strong(go)
	go.pressed.connect(close)
	box.add_child(go)
	visible = false


func _row(title: String, text: Label, turn: Callable) -> Control:
	var row := HBoxContainer.new()
	var name_label := Label.new()
	name_label.text = title
	name_label.custom_minimum_size = Vector2(56, 0)
	name_label.add_theme_font_size_override(&"font_size", 10)
	name_label.modulate = Color("46e6d1")
	row.add_child(name_label)
	for way: int in [-1, 1]:
		var button := Button.new()
		button.text = "‹" if way < 0 else "›"
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(38, 34)
		button.add_theme_font_size_override(&"font_size", 20)
		button.pressed.connect(turn.bind(way))
		if way > 0:
			text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			text.add_theme_font_override(&"font", UITheme.heading())
			text.add_theme_font_size_override(&"font_size", 14)
			row.add_child(text)
		row.add_child(button)
	return row


func open() -> void:
	_leaving = false
	_age = 0.0
	_weapon = Weapons.LIST.find(room.captain.weapon)
	_magic = Magic.LIST.find(room._magic)
	visible = true
	_hold(true)
	_show()


func _hold(still: bool) -> void:
	room.captain.set_physics_process(not still)
	room.set_physics_process(not still)
	room.set_process_unhandled_input(not still)
	room.get_node(^"%TouchControls").set_active(not still)
	(room.get_node(^"Screen") as CanvasLayer).visible = not still


func _turn_weapon(way: int) -> void:
	_weapon = posmod(_weapon + way, Weapons.LIST.size())
	_swap = 1.0
	Effects.sound(&"whoosh")
	_show()


func _turn_magic(way: int) -> void:
	_magic = posmod(_magic + way, Magic.LIST.size())
	Effects.sound(&"spark")
	_show()


func _show() -> void:
	var weapon: Dictionary = Weapons.LIST[_weapon]
	_weapon_text.text = weapon.name
	_weapon_text.modulate = (weapon.colour as Color).lightened(0.25)
	_magic_text.text = Magic.LIST[_magic].name
	_magic_text.modulate = (Magic.LIST[_magic].colour as Color).lightened(0.25)
	_about.text = "%s · %s" % [weapon.grade, weapon.about]
	_figure.weapon = weapon
	_figure.play(StringName("guard_" + weapon.kind) if weapon.kind != &"none" else &"idle", 0.2)


func _unhandled_input(event: InputEvent) -> void:
	if not visible or _leaving:
		return
	if event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"punch"):
		close()
	elif event.is_action_pressed(&"right") or event.is_action_pressed(&"next_weapon"):
		_turn_weapon(1)
	elif event.is_action_pressed(&"left"):
		_turn_weapon(-1)
	elif event.is_action_pressed(&"next_magic"):
		_turn_magic(1)
	else:
		return
	get_viewport().set_input_as_handled()


func close() -> void:
	if _leaving or not visible:
		return
	_leaving = true
	Effects.sound(&"finisher")
	_hold(false)
	if room.captain.weapon != Weapons.LIST[_weapon]:
		room.captain.equip(Weapons.LIST[_weapon])
	room._choose_magic(Magic.LIST[_magic], false)
	_age = 0.0
	started.emit()


func _process(delta: float) -> void:
	if not visible:
		return
	_age += delta
	_swap = maxf(0.0, _swap - delta * 4.0)
	if _leaving and _age > 0.4:
		visible = false
		return
	_figure.advance(delta)
	var view := _art.size
	var enter := 1.0 - pow(1.0 - clampf(_age / 0.6, 0.0, 1.0), 3.0)
	if _leaving:
		enter = 1.0
	_stand.position = Vector2(view.x * 0.74 + (1.0 - enter) * 220.0 + (_age * _age * 2600.0 if _leaving else 0.0), view.y - 34.0)
	_stand.scale = Vector2.ONE * view.y / 360.0 * 3.7 * Vector2(-1, 1)
	for child in get_children():
		if child is VBoxContainer:
			child.modulate.a = 1.0 - clampf(_age / 0.2, 0.0, 1.0) if _leaving else clampf((_age - 0.15) / 0.35, 0.0, 1.0)
	_art.queue_redraw()


func _paint() -> void:
	var view := _art.size
	var out := 1.0 - clampf(_age / 0.4, 0.0, 1.0) if _leaving else 1.0
	# Dark on the left for the words, open on the right to the city.
	_art.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(view.x, 0), view, Vector2(0, view.y)]), PackedColorArray([Color(0.02, 0.03, 0.09, 0.97 * out), Color(0.03, 0.05, 0.16, 0.45 * out), Color(0.03, 0.03, 0.1, 0.85 * out), Color(0.02, 0.03, 0.09, 0.98 * out)]))
	var foot := Vector2(view.x * 0.74, view.y - 34.0)
	var colour: Color = Weapons.LIST[_weapon].colour
	for i in 5:
		# Slanted beams behind him, in the colour of the weapon.
		var x := view.x * 0.56 + i * 62.0 + sin(_age * 0.5 + i) * 10.0
		var clear := Color(colour, 0.0)
		var soft := Color(colour, (0.13 + 0.1 * _swap) * out)
		_art.draw_polygon(PackedVector2Array([Vector2(x + 90, 0), Vector2(x + 122, 0), Vector2(x + 32, view.y), Vector2(x, view.y)]), PackedColorArray([clear, clear, soft, soft]))
	PowerUp.light(_art, foot - Vector2(0, 110), Vector2(170, 190), Color(colour, (0.3 + 0.4 * _swap) * out))
	PowerUp.light(_art, foot, Vector2(130, 20), Color(colour.lightened(0.4), 0.7 * out))
	for i in 26:
		var t := fposmod(_age * (0.09 + i % 4 * 0.03) + i * 0.137, 1.0)
		var spot := Vector2(view.x * 0.5 + fposmod(i * 83.0, view.x * 0.5) + sin(_age + i) * 12.0, view.y * (1.05 - t))
		PowerUp.light(_art, spot, Vector2.ONE * (3.0 + i % 3 * 2.0), Color(colour.lightened(0.5), 0.7 * sin(PI * t) * out))
	var slide := (1.0 - (1.0 - pow(1.0 - clampf(_age / 0.5, 0.0, 1.0), 3.0))) * -120.0 if not _leaving else -_age * 500.0
	var font := UITheme.heading()
	var y := view.y / 2.0 - 100.0
	_art.draw_string_outline(font, Vector2(38 + slide, y), "RAINLIT", HORIZONTAL_ALIGNMENT_LEFT, -1, 44, 10, Color(0.02, 0.03, 0.1, out))
	_art.draw_string(font, Vector2(38 + slide, y), "RAINLIT", HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color(1, 1, 1, out))
	_art.draw_string_outline(font, Vector2(38 + slide * 1.4, y + 40), "ROOFTOPS", HORIZONTAL_ALIGNMENT_LEFT, -1, 44, 10, Color(0.02, 0.03, 0.1, out))
	_art.draw_string(font, Vector2(38 + slide * 1.4, y + 40), "ROOFTOPS", HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color("46e6d1") * Color(1, 1, 1, out))
	_art.draw_colored_polygon(PackedVector2Array([Vector2(40 + slide, y + 50), Vector2(290 + slide, y + 50), Vector2(280 + slide, y + 53), Vector2(38 + slide, y + 53)]), Color("ffd76a") * Color(1, 1, 1, out))
