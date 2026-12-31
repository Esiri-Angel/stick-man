extends Node2D
## The practice room: plain floor, a dummy, slow motion and the names of your moves.

const SPEEDS := {"normal": 1.0, "half": 0.5, "slow": 0.2}
const LEFT := 350.0
const RIGHT := 1250.0
const WALL_TOP := -420.0
## Words for long combos: hits needed, word, colour.
const RANKS := [[5, "NICE", "7ef9e5"], [10, "GREAT", "c084fc"], [15, "EPIC", "ffd76a"], [25, "LEGENDARY", "ff7a86"]]

var _speed := 0
var _hits := 0
var _hit_time := 0.0
var _trail: PackedStringArray = []
var _repeat := 1
var _trail_time := 0.0
var _tip_time := 0.0
var _magic: Dictionary = Magic.LIST[0]
var _magic_button: Button
var _magic_picker: MagicPicker
var _graphics := Graphics.new()

@onready var captain: Captain = $Captain
@onready var dummy: PracticeDummy = $Dummy
@onready var _captain_start := captain.position
@onready var _dummy_start := dummy.position


func _ready() -> void:
	%Speed.pressed.connect(_change_speed)
	%DummyButton.pressed.connect(_toggle_dummy)
	%Reset.pressed.connect(_reset)
	%CombosButton.pressed.connect(func() -> void: _open(%Combos))
	%PalmButton.pressed.connect(func() -> void: _set_palm(not captain.knows(&"giant_palm")))
	%WeaponButton.pressed.connect(func() -> void: _open(%Picker))
	%Picker.picked.connect(_on_weapon_picked)
	captain.weapon_changed.connect(_on_weapon_changed)
	_add_magic()
	# Everything can be tried in the training room, even moves the story teaches later.
	_set_palm(true)
	_on_weapon_changed(captain.weapon)
	%Keys.visible = not DisplayServer.is_touchscreen_available()
	captain.move_started.connect(_on_move_started)
	captain.hit_landed.connect(_on_hit_landed)
	_set_speed(0)
	_graphics.room = self
	add_child(_graphics)


## The magic button sits under the bar, with its own screen like the weapons have.
func _add_magic() -> void:
	_magic_button = Button.new()
	_magic_button.focus_mode = Control.FOCUS_NONE
	_magic_button.add_theme_font_size_override(&"font_size", 13)
	_magic_button.position = Vector2(10, 40)
	%Speed.get_parent().get_parent().add_child(_magic_button)
	_magic_button.pressed.connect(func() -> void: _open(_magic_picker))
	_magic_picker = MagicPicker.new()
	_magic_picker.visible = false
	_magic_picker.position = Vector2(70, 72)
	%Speed.get_parent().get_parent().add_child(_magic_picker)
	_magic_picker.picked.connect(func(magic: Dictionary) -> void:
		_choose_magic(magic)
		_open(null))
	_choose_magic(Magic.LIST[0], false)


func _choose_magic(magic: Dictionary, tell := true) -> void:
	_magic = magic
	_magic_button.text = "Magic: " + (magic.name as String)
	_magic_picker.show_held(magic)
	if tell:
		%Tip.text = "%s. %s\nPress MAGIC (I on a keyboard) to cast it." % [magic.name, magic.about]
		_tip_time = 7.0


## Opens one screen and closes the others. Pressing the same button again closes it.
func _open(screen: Control) -> void:
	for other: Control in [%Combos, %Picker, _magic_picker, _graphics.menu]:
		other.visible = other == screen and not other.visible
	%TouchControls.set_active(not %Combos.visible and not %Picker.visible and not _magic_picker.visible and not _graphics.menu.visible)


func _on_weapon_picked(weapon: Dictionary) -> void:
	captain.equip(weapon)
	_open(null)


func _on_weapon_changed(weapon: Dictionary) -> void:
	%Picker.show_held(weapon)
	%WeaponButton.text = "Weapon: " + (weapon.name as String)
	%ComboText.text = _combo_list()
	if captain.armed():
		%Tip.text = "%s%s. %s\n%s" % [Weapons.STYLES[weapon.kind].title, ", " + (weapon.element as String).to_lower() if weapon.has("element") else "", weapon.about, Weapons.STYLES[weapon.kind].tip]
		_tip_time = 7.0
	else:
		_tip_time = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"next_magic"):
		_choose_magic(Magic.LIST[(Magic.LIST.find(_magic) + 1) % Magic.LIST.size()])
	if event.is_action_pressed(&"next_weapon"):
		captain.equip(Weapons.LIST[(Weapons.LIST.find(captain.weapon) + 1) % Weapons.LIST.size()])


func _physics_process(delta: float) -> void:
	_tip_time -= delta / Engine.time_scale
	if Input.is_action_just_pressed(&"magic"):
		captain.cast(_magic.key)
	%Tip.visible = _tip_time > 0.0 and _trail_time <= 0.0 and not %Combos.visible and not %Picker.visible and not _magic_picker.visible and not _graphics.menu.visible
	_hit_time -= delta
	if _hit_time <= 0.0:
		_hits = 0
	if not captain.move and not captain.air_move:
		_trail_time -= delta
	%Moves.text = "  ›  ".join(_trail) if _trail_time > 0.0 else ""
	%Hits.text = "%d hits" % _hits if _hits > 1 else ""
	%Rank.text = _rank()[1]
	%Rank.modulate = Color(_rank()[2])
	for label: Label in [%Hits, %Rank]:
		label.pivot_offset = label.size / 2.0
		label.scale = label.scale.lerp(Vector2.ONE, 1.0 - exp(-12.0 * delta / Engine.time_scale))


func _on_move_started(title: String) -> void:
	if _trail_time <= 0.0:
		_trail.clear()
	# The same move again and again shows as one name with a number.
	var last := _trail[-1] if not _trail.is_empty() else ""
	if last == title or last.begins_with(title + " ×"):
		_repeat += 1
		_trail[-1] = "%s ×%d" % [title, _repeat]
		_trail_time = 1.6
		return
	_repeat = 1
	_trail.append(title)
	if _trail.size() > 6:
		_trail.remove_at(0)
	_trail_time = 1.6


func _on_hit_landed() -> void:
	_hits += 1
	_hit_time = 1.6
	%Hits.scale = Vector2.ONE * 1.35
	for rank: Array in RANKS:
		if rank[0] == _hits:
			%Rank.scale = Vector2.ONE * 2.2


func _rank() -> Array:
	var best := [0, "", "ffffff"]
	for rank: Array in RANKS:
		if _hits >= rank[0]:
			best = rank
	return best


## Built from moves.gd, so it is always up to date.
func _combo_list() -> String:
	var titles := {
		&"punch": "Punch", &"punch_front": "Toward + Punch", &"punch_back": "Away + Punch",
		&"kick": "Kick", &"kick_front": "Toward + Kick", &"kick_back": "Away + Kick",
		&"mix": "Punch, then Kick", &"mix_kick": "Kick, then Punch",
	}
	var combos := Weapons.combos(captain.weapon.kind)
	var air := Weapons.air_combos(captain.weapon.kind)
	var lines := PackedStringArray()
	for key: StringName in titles:
		lines.append("[color=#7ef9e5]%s[/color]  %s" % [titles[key], _names(combos[key].quick)])
		if combos[key].slow != combos[key].quick and (captain.armed() or not key.begins_with("mix")):
			var slow := "[color=#c084fc]   pause after 2[/color]  %s" % _names(combos[key].slow.slice(2))
			if captain.armed() and key.begins_with("kick"):
				# Weapons have more to list, and these are short.
				lines[-1] += slow
			else:
				lines.append(slow)
	lines.append("[color=#ffd76a]In the air (punch)[/color]  %s" % _names(air[&"punch"]))
	lines[-1] += "   [color=#ffd76a](kick)[/color]  %s" % _names(air[&"kick"])
	var hold := func(way: String, key: StringName) -> String:
		var next := Captain.second_of(key, captain.knows(&"giant_palm"))
		var more: String = Weapons.AGAIN[key].name if Weapons.AGAIN.has(key) else _names([next]) if next else ""
		return "[color=#ff9d5c]%s[/color]  %s" % [way, _names([key])] + ("  [color=#e29bff]tap again[/color] " + more if more else "")
	if captain.armed():
		var charged: StringName = combos[&"punch"].quick[-1]
		for row: Array in [["Hold", &"hold", &"crescent_moon"], ["Toward + hold", &"front", &"dragon_kick"], ["Down + hold", &"down", &"hailstorm"], ["Away + hold", &"back", &"rain_typhoon"]]:
			var power := Weapons.power_of(captain.weapon.kind, row[1])
			if not power:
				power = &"skybreaker" if row[1] == &"down" else charged
			lines.append(hold.call(row[0] + " Punch", power) + "   " + hold.call("Kick", row[2]))
	else:
		for row: Array in [["Hold", &"daisy_cutter", &"golden_goal"], ["Toward + hold", &"cloudburst", &"dragon_kick"], ["Down + hold", &"skybreaker", &"hailstorm"], ["Away + hold", &"home_run", &"rain_typhoon"]]:
			lines.append(hold.call(row[0] + " Punch", row[1]) + "   " + hold.call(row[0] + " Kick", row[2]))
	if not captain.armed():
		lines.append("[color=#7ef9e5]In the air fight:[/color] [color=#7ef9e5]Away + Punch or Kick[/color] to teleport, [color=#7ef9e5]Toward + Kick[/color] for the roundhouse.   [color=#ffd76a]Wall:[/color] Jump or Kick off it.")
	return "\n".join(lines)


func _names(list: Array) -> String:
	return " › ".join(list.map(func(key: StringName) -> String: return Weapons.find(key).name))


func _change_speed() -> void:
	_set_speed((_speed + 1) % SPEEDS.size())


func _set_speed(index: int) -> void:
	_speed = index
	var title: String = SPEEDS.keys()[index]
	Effects.base_speed = SPEEDS[title]
	%Speed.text = "Speed: " + title


func _set_palm(known: bool) -> void:
	captain.learn(&"giant_palm", known)
	%PalmButton.text = "Palm: " + ("on" if known else "locked")
	%ComboText.text = _combo_list()


func _toggle_dummy() -> void:
	if dummy.is_inside_tree():
		remove_child(dummy)
		%DummyButton.text = "Dummy: off"
	else:
		add_child(dummy)
		dummy.position = _dummy_start
		%DummyButton.text = "Dummy: on"


func _reset() -> void:
	get_tree().call_group(&"blasts", &"queue_free")
	Effects.clear()
	_graphics.reset()
	captain.position = _captain_start
	captain.velocity = Vector2.ZERO
	dummy.position = _dummy_start
	dummy.reset()


func _exit_tree() -> void:
	Effects.base_speed = 1.0
	Effects.accent = Effects.TEAL
	if not dummy.is_inside_tree():
		dummy.queue_free()


func _draw() -> void:
	if GFX.rooftops:
		_draw_rooftop()
		return
	draw_rect(Rect2(-2000, 0, 5600, 2000), Color("3a3e4a"))
	# Walls to slide on, jump from and kick off.
	for side: float in [-1.0, 1.0]:
		var edge := LEFT if side < 0.0 else RIGHT
		draw_rect(Rect2(edge - 1200.0 if side < 0.0 else edge, WALL_TOP, 1200, -WALL_TOP), Color("3a3e4a"))
		draw_rect(Rect2(edge - (2.0 if side < 0.0 else 0.0), WALL_TOP, 2, -WALL_TOP), Color("6b7184"))
		for y in range(int(WALL_TOP), 0, 60):
			draw_rect(Rect2(edge - (14.0 if side < 0.0 else 0.0), y, 14, 1), Color("565b6b"))
	draw_rect(Rect2(LEFT, 0, RIGHT - LEFT, 1.5), Color("5b6070"))
	for x in range(400, int(RIGHT), 100):
		draw_rect(Rect2(x - 0.5, 0, 1, 12 if x % 500 == 0 else 6), Color("5b6070"))


## The wet rooftop under the fight, with a brick tower at each end to jump from.
func _draw_rooftop() -> void:
	var deep := Color("13172b")
	draw_rect(Rect2(LEFT - 1200.0, 0, RIGHT - LEFT + 2400.0, 2000), deep)
	draw_rect(Rect2(LEFT, 0, RIGHT - LEFT, 2.0), Color("8fa8e8"))
	draw_rect(Rect2(LEFT, 2, RIGHT - LEFT, 3.0), Color("2b3358"))
	for i in 3:
		var y := 14.0 + i * i * 9.0 + i * 8.0
		draw_rect(Rect2(LEFT, y, RIGHT - LEFT, 1), Color(0.35, 0.42, 0.7, 0.22))
		for x in range(int(LEFT) + 30 + i * 37, int(RIGHT), 110 + i * 26):
			draw_rect(Rect2(x, y, 1, 10 + i * 8), Color(0.35, 0.42, 0.7, 0.18))
	for side: float in [-1.0, 1.0]:
		var edge := LEFT if side < 0.0 else RIGHT
		var from := edge - 1200.0 if side < 0.0 else edge
		draw_rect(Rect2(from, WALL_TOP, 1200, -WALL_TOP), Color("181c33"))
		for y in range(int(WALL_TOP), 0, 14):
			draw_rect(Rect2(edge - (150.0 if side < 0.0 else 0.0), y, 150, 1), Color(0.02, 0.02, 0.06, 0.55))
			for x in range(0, 150, 30):
				var at := edge + side * (x + (15 if int(y / 14.0) % 2 else 0))
				draw_rect(Rect2(at, y, 1, 14), Color(0.02, 0.02, 0.06, 0.45))
		for y in range(int(WALL_TOP) + 40, -60, 76):
			var window := Rect2(edge + side * 46.0 - (26.0 if side < 0.0 else 0.0), y, 26, 34)
			draw_rect(window, Color("ffcf87") if (y / 76) % 3 == 0 else Color("253058"))
			draw_rect(window, Color("0a0c18"), false, 2.0)
			draw_rect(Rect2(window.position.x + 12, window.position.y, 2, 34), Color("0a0c18"))
		draw_rect(Rect2(edge - (3.0 if side < 0.0 else 0.0), WALL_TOP, 3, -WALL_TOP), Color("7f98d8"))
