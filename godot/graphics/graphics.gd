class_name Graphics
extends Node
## Puts the look of the game on the room: the city, the wet roof, rain, screen effects, the
## fight display, the screens and the menu. How anybody fights is not decided here.

const TRIAL_TIME := 45.0
const TRIAL_HEALTH := 2500.0

var room: Node2D
var menu := PanelContainer.new()
var title := TitleScreen.new()
var hud := HUD.new()
var result := ResultScreen.new()
var _backdrop := Backdrop.new()
var _ground := GroundFX.new()
var _scenery := Scenery.new()
var _front := Foreground.new()
var _rain := Rain.new()
var _post := PostFX.new()
var _level_button: Button
var _stage_button: Button
var _slow_button: Button
var _slow := 0.0
var _settled := 0.0
var _hush := 0.0
var _over := false


func _ready() -> void:
	GFX.load_settings()
	var camera: Camera2D = room.get_node(^"Camera")
	var screen: CanvasLayer = room.get_node(^"Screen")
	screen.layer = 2
	_backdrop.camera = camera
	_rain.camera = camera
	_front.camera = camera
	_ground.room = room
	_scenery.room = room
	hud.room = room
	title.room = room
	for part: Node in [_backdrop, _ground, _scenery, _rain, _front, _post, result, title]:
		room.add_child(part)
	# Over the floor, under the fighters.
	room.move_child(_ground, 0)
	room.move_child(_scenery, 1)
	screen.add_child(hud)
	screen.move_child(hud, 0)
	_dress(screen)
	Effects.impact.connect(_on_impact)
	hud.knocked_out.connect(func() -> void: _end_trial(true))
	result.again.connect(start_trial)
	result.leave.connect(_practise)
	_apply(false)
	# Tests drive the fight straight away, so they skip the title.
	if DisplayServer.get_name() != "headless":
		title.open.call_deferred()


## The buttons used all the time stay on top. The rest move into the menu.
func _dress(screen: CanvasLayer) -> void:
	var theme := UITheme.make()
	var bar: HBoxContainer = screen.get_node(^"Bar")
	var column := GridContainer.new()
	column.columns = 2
	column.add_theme_constant_override(&"h_separation", 10)
	column.add_theme_constant_override(&"v_separation", 8)
	menu.visible = false
	menu.position = Vector2(10, 44)
	menu.add_child(column)
	screen.add_child(menu)
	for old: Button in [room.get_node(^"%Speed"), room.get_node(^"%DummyButton"), room.get_node(^"%PalmButton")]:
		old.reparent(column)
	_stage_button = _menu_button(column, func() -> void:
		GFX.rooftops = not GFX.rooftops
		_apply(true))
	_level_button = _menu_button(column, func() -> void:
		GFX.level = (GFX.level + 1) % GFX.NAMES.size()
		GFX.chosen = true
		_apply(true))
	_slow_button = _menu_button(column, func() -> void:
		GFX.slow_finish = not GFX.slow_finish
		_apply(true))
	var trial := _menu_button(column, func() -> void: start_trial())
	trial.text = "K.O. trial"
	var loadout := _menu_button(column, func() -> void:
		room._open(null)
		title.open())
	loadout.text = "Title screen"
	for button: Button in column.get_children():
		button.custom_minimum_size = Vector2(176, 34)
	var magic: Button = room._magic_button
	magic.reparent(bar)
	bar.move_child(room.get_node(^"%WeaponButton"), 0)
	bar.move_child(magic, 1)
	var open_menu := Button.new()
	open_menu.text = "Menu"
	open_menu.focus_mode = Control.FOCUS_NONE
	open_menu.add_theme_font_size_override(&"font_size", 13)
	open_menu.pressed.connect(func() -> void: room._open(menu))
	bar.add_child(open_menu)
	room._magic_picker.position = Vector2(70, 46)
	# The fight display draws these itself now.
	room.get_node(^"%Hits").visible = false
	room.get_node(^"%Rank").visible = false
	(room.get_node(^"%Moves") as Label).offset_top = 84
	(room.get_node(^"%Tip") as Label).offset_top = 88
	for child in screen.get_children():
		if child is Control and child != hud:
			child.theme = theme
	for panel: Control in [menu, room.get_node(^"%Combos"), room.get_node(^"%Picker"), room._magic_picker]:
		UITheme.slide_open(panel)
	UITheme.bring_alive(screen)
	UITheme.bring_alive(title)
	UITheme.bring_alive(result)


func _menu_button(on: Control, press: Callable) -> Button:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override(&"font_size", 13)
	button.pressed.connect(press)
	on.add_child(button)
	return button


func _apply(keep: bool) -> void:
	_backdrop.visible = GFX.rooftops
	_scenery.visible = GFX.rooftops
	_front.visible = GFX.rooftops and GFX.level >= GFX.MEDIUM
	_rain.visible = GFX.rooftops and GFX.level > GFX.LOW
	_scenery.apply()
	_post.apply()
	_ground.apply()
	_level_button.text = "Graphics: " + GFX.NAMES[GFX.level]
	_stage_button.text = "Stage: " + ("Rooftops" if GFX.rooftops else "Grey room")
	_slow_button.text = "Slow finish: " + ("on" if GFX.slow_finish else "off")
	room.queue_redraw()
	if keep:
		GFX.save_settings()


func reset() -> void:
	_ground.clear()
	_scenery.reset()
	hud.refill()
	hud.clock = -1.0
	_over = false


## Knock the dummy out before the clock runs down.
func start_trial() -> void:
	room._open(null)
	room._reset()
	if not room.dummy.is_inside_tree():
		room._toggle_dummy()
	hud.refill(TRIAL_HEALTH)
	hud.clock = TRIAL_TIME
	_over = false
	Effects.number(room.captain.global_position + Vector2(85, -110), "FIGHT!", Color("ffd76a"))
	Effects.sound(&"finisher")


func _end_trial(won: bool) -> void:
	if hud.clock < 0.0 or _over:
		return
	_over = true
	var time := TRIAL_TIME - maxf(hud.clock, 0.0)
	# Let the last blow be seen first.
	await get_tree().create_timer(1.3 if won else 0.4, true, false, true).timeout
	if not _over:
		return
	room.get_node(^"%TouchControls").set_active(false)
	result.open(won, [["Time", "%.1f s" % time], ["Best combo", "%d hits" % hud.best], ["Damage", str(hud.damage)]])


func _practise() -> void:
	room._reset()
	room.get_node(^"%TouchControls").set_active(true)


func _on_impact(_at: Vector2, power: int, _way: float, damage: int, _who: Node2D) -> void:
	if GFX.slow_finish and power > 1 and damage > 0 and room._speed == 0:
		_hush = 0.22
		Effects.base_speed = 0.4


func _process(delta: float) -> void:
	var real := delta / maxf(Engine.time_scale, 0.01)
	if _hush > 0.0:
		_hush -= real
		if _hush <= 0.0:
			room._set_speed(room._speed)
	if hud.clock >= 0.0 and not _over:
		hud.clock = maxf(0.0, hud.clock - real)
		if hud.clock <= 0.0:
			_end_trial(false)
	hud.visible = not (menu.visible or room.get_node(^"%Combos").visible or room.get_node(^"%Picker").visible or room._magic_picker.visible)
	# A device that cannot keep up is stepped down, unless the player has picked a level.
	_settled += real
	if GFX.chosen or GFX.level == GFX.LOW or _settled < 5.0:
		return
	_slow = _slow + real if Engine.get_frames_per_second() < 45.0 else 0.0
	if _slow > 3.0:
		_slow = 0.0
		GFX.level -= 1
		_apply(false)
