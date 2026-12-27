extends Node2D
## Sparks, numbers, rings, sounds, the short freeze on a hit and the impact picture.
## This is always loaded, so any level can use it as "Effects".

const TEAL := Color("46e6d1")

## While this is above zero, everybody freezes. It makes hits feel strong.
var hitstop := 0.0
var shake := 0.0
var zoom := 0.0

var _impact := 0.0
var _attacker: Captain
var _target: Node2D
var _impact_at := Vector2.ZERO
var _bits: Array[Dictionary] = []
var _rings: Array[Dictionary] = []
var _flares: Array[Dictionary] = []
var _numbers: Array[Dictionary] = []
var _sounds: Dictionary[StringName, AudioStreamPlayer] = {}


func _ready() -> void:
	z_index = 100
	for key: StringName in [&"whoosh", &"hit", &"heavy", &"jump", &"land"]:
		var speaker := AudioStreamPlayer.new()
		speaker.stream = load("res://sounds/%s.wav" % key)
		speaker.volume_db = -4.0
		speaker.max_polyphony = 3
		add_child(speaker)
		_sounds[key] = speaker


func clear() -> void:
	hitstop = 0.0
	_impact = 0.0
	shake = 0.0
	zoom = 0.0
	for list: Array in [_bits, _rings, _flares, _numbers]:
		list.clear()


func sound(key: StringName) -> void:
	_sounds[key].pitch_scale = randf_range(0.93, 1.07)
	_sounds[key].play()


func _physics_process(delta: float) -> void:
	_impact -= delta
	queue_redraw()
	if hitstop > 0.0:
		hitstop -= delta
		return
	shake = maxf(0.0, shake - delta * 30.0)
	zoom = maxf(0.0, zoom - delta * 0.28)
	for bit in _bits:
		bit.at += bit.speed * delta
		bit.speed.x *= pow(0.96, delta * 60.0)
	for number in _numbers:
		number.at.y -= 40.0 * delta
	for circle in _rings:
		circle.size = lerpf(circle.size, circle.full_size, 1.0 - exp(-8.0 * delta))
	for list: Array in [_bits, _rings, _flares, _numbers]:
		for item: Dictionary in list:
			item.life -= delta
		list.assign(list.filter(func(item: Dictionary) -> bool: return item.life > 0.0))


## Everything that happens when a strike lands.
func hit(attacker: Captain, target: Node2D, damage: int, way: float, heavy: bool, angle: float) -> void:
	var at := target.global_position
	hitstop = 0.115 if heavy else 0.052
	shake = maxf(shake, 7.5 if heavy else 3.2)
	sound(&"heavy" if heavy else &"hit")
	_numbers.append({at = at - Vector2(0, 70), text = str(damage), colour = Color("7ef9e5") if heavy else Color.WHITE, life = 0.8})
	var point := at - Vector2(way * 6.0, randf_range(32, 46))
	_flare(point, angle + randf_range(-0.18, 0.18), 150.0 if heavy else 100.0, 16.0 if heavy else 11.0, Color("ffefb0"), 0.32 if heavy else 0.24, false)
	_spark(point, TEAL if heavy else Color("e9e4ff"), 13 if heavy else 9)
	for i in 4 if heavy else 2:
		_bits.append({at = point, speed = Vector2(way * randf_range(160, 340), randf_range(-90, 90)), life = 0.16, full = 0.16, colour = Color("7ef9e5"), size = 2.2, line = true})
	if heavy:
		_flare(at - Vector2(way * 5.0, 38), 0.2, 58.0, 9.0, Color.WHITE, 0.3, true)
		ring(at - Vector2(0, 34), 48.0, 0.24, TEAL)
		_impact = 0.075
		_impact_at = at - Vector2(0, 36)
		_attacker = attacker
		_target = target
		zoom = 0.05


func ring(at: Vector2, size: float, life: float, colour: Color, flat := false) -> void:
	_rings.append({at = at, size = 5.0, full_size = size, life = life, colour = colour, flat = flat})


func dust(at: Vector2) -> void:
	for i in 6:
		_puff(at + Vector2(randf_range(-8, 8), -2), Vector2(randf_range(-70, 70), randf_range(-50, -10)), 0.4)


func kick_dust(at: Vector2, way: float, amount: int) -> void:
	for i in amount:
		_puff(at + Vector2(randf_range(-3, 3), -1), Vector2(way * randf_range(20, 110), -randf_range(10, 60)), randf_range(0.2, 0.38))


func _puff(at: Vector2, speed: Vector2, life: float) -> void:
	_bits.append({at = at, speed = speed, life = life, full = 0.4, colour = Color(0.74, 0.77, 0.84, 0.5), size = randf_range(1.5, 3.4), line = false})


func _spark(at: Vector2, colour: Color, amount: int) -> void:
	for i in amount:
		_bits.append({at = at, speed = Vector2.from_angle(randf() * TAU) * randf_range(80, 300), life = randf_range(0.15, 0.35), full = 0.35, colour = colour, size = randf_range(1.5, 3.0), line = true})


func _flare(at: Vector2, angle: float, length: float, width: float, colour: Color, life: float, star: bool) -> void:
	_flares.append({at = at, angle = angle, length = length, width = width, colour = colour, life = life, full = life, star = star})


func _draw() -> void:
	if _impact > 0.0 and is_instance_valid(_attacker) and is_instance_valid(_target):
		_draw_impact()
		return
	for f in _flares:
		_draw_flare(f)
	for bit in _bits:
		var colour: Color = bit.colour
		colour.a *= clampf(bit.life / bit.full, 0.0, 1.0)
		if bit.line:
			draw_line(bit.at, bit.at - bit.speed * 0.03, colour, bit.size, true)
		else:
			draw_circle(bit.at, bit.size * 0.6, colour, true, -1.0, true)
	for circle in _rings:
		var colour: Color = circle.colour
		colour.a = clampf(circle.life * 2.0, 0.0, 1.0)
		draw_set_transform(circle.at, 0.0, Vector2(1.0, 0.18 if circle.flat else 1.0))
		draw_arc(Vector2.ZERO, circle.size, 0.0, TAU, 48, colour, 3.0, true)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var font := ThemeDB.fallback_font
	for number in _numbers:
		var colour: Color = number.colour
		colour.a = minf(1.0, number.life * 2.0)
		var at: Vector2 = number.at - Vector2(30, 0)
		draw_string_outline(font, at, number.text, HORIZONTAL_ALIGNMENT_CENTER, 60, 13, 3, Color(0.13, 0.14, 0.17, colour.a))
		draw_string(font, at, number.text, HORIZONTAL_ALIGNMENT_CENTER, 60, 13, colour)


func _draw_flare(f: Dictionary) -> void:
	var k: float = f.life / f.full
	var length: float = f.length * (1.25 - 0.25 * k) * 0.5
	var width: float = f.width * k * k * 0.5
	var alpha := minf(1.0, k * 2.0)
	draw_set_transform(f.at, f.angle)
	_needle(length, width, Color(f.colour, alpha))
	if f.star:
		draw_set_transform(f.at, f.angle + PI / 2.0)
		_needle(length * 0.6, width, Color(f.colour, alpha))
	else:
		_needle(length * 0.7, width * 0.4, Color(1, 1, 1, alpha))
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _needle(length: float, width: float, colour: Color) -> void:
	draw_primitive([Vector2(-length, 0), Vector2(0, -width), Vector2(length, 0), Vector2(0, width)], [colour, colour, colour, colour], PackedVector2Array())


## The one-moment picture on big hits: black background, speed lines and two silhouettes.
func _draw_impact() -> void:
	draw_rect(Rect2(_impact_at - Vector2(3000, 3000), Vector2(6000, 6000)), Color("0c0e1a"))
	for i in 58:
		var way := Vector2.from_angle(randf() * TAU)
		var teal := i < 36
		var start := randf_range(20, 46) if teal else randf_range(32, 70)
		draw_line(_impact_at + way * start, _impact_at + way * 1400.0, TEAL if teal else Color("f8fafc"), 2.2 if teal else 1.4, true)
	_silhouette(_attacker.figure, Color("f8fafc"), TEAL)
	_silhouette(_target.get_node(^"Stickman") as Stickman, Color("ff6b7a"), Color.WHITE)


func _silhouette(figure: Stickman, colour: Color, rim: Color) -> void:
	var xf := Transform2D(0.0, figure.global_position) * figure.figure_transform()
	figure.paint(self, Stickman.solve(figure.read_pose()), xf, colour, Color(rim, 0.55))
