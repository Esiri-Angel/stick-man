extends Node2D
## Sparks, numbers, rings, sounds, the short freeze on a hit and the impact picture.
## This is always loaded, so any level can use it as "Effects".

const TEAL := Color("46e6d1")

## While this is above zero, everybody freezes. It makes hits feel strong.
var hitstop := 0.0
var shake := 0.0
var zoom := 0.0
## Where the camera should lean in.
var focus := Vector2.ZERO
## Overall game speed. The training room changes it for slow motion practice.
var base_speed := 1.0

## Colour of sparks and rings. Weapons bring their own.
var accent := TEAL

var _bolts: Array[Dictionary] = []
var _waves: Array[Dictionary] = []
var _impact := 0.0
var _big_impact := false
var _slow := 0.0
var _slow_speed := 1.0
var _glow: Node2D
var _rocks: Array[Dictionary] = []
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
	for key: StringName in [&"whoosh", &"hit", &"heavy", &"jump", &"land", &"finisher", &"slash", &"spark"]:
		var speaker := AudioStreamPlayer.new()
		speaker.stream = load("res://sounds/%s.wav" % key)
		speaker.volume_db = -4.0
		speaker.max_polyphony = 3
		add_child(speaker)
		_sounds[key] = speaker
	_glow = Node2D.new()
	var shine := CanvasItemMaterial.new()
	shine.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = shine
	_glow.draw.connect(_draw_glow)
	add_child(_glow)


## Slow motion for a moment, in real seconds.
func slow_motion(speed: float, seconds: float) -> void:
	_slow = seconds
	_slow_speed = speed


func _process(delta: float) -> void:
	_slow -= delta / maxf(Engine.time_scale, 0.01)
	var speed := base_speed * (_slow_speed if _slow > 0.0 and hitstop <= 0.0 else 1.0)
	if not is_equal_approx(speed, Engine.time_scale):
		# More, smaller steps keep slow motion smooth.
		Engine.time_scale = speed
		Engine.physics_ticks_per_second = roundi(60.0 / speed)


func clear() -> void:
	hitstop = 0.0
	_impact = 0.0
	_slow = 0.0
	shake = 0.0
	zoom = 0.0
	for list: Array in [_bits, _rings, _flares, _numbers, _rocks, _bolts, _waves]:
		list.clear()


func sound(key: StringName) -> void:
	_sounds[key].pitch_scale = randf_range(0.93, 1.07)
	_sounds[key].play()


func _physics_process(delta: float) -> void:
	_impact -= delta
	queue_redraw()
	_glow.queue_redraw()
	if hitstop > 0.0:
		hitstop -= delta
		return
	shake = maxf(0.0, shake - delta * 30.0)
	zoom = maxf(0.0, zoom - delta * 0.45)
	for bit in _bits:
		bit.at += bit.speed * delta
		bit.speed.x *= pow(0.96, delta * 60.0)
	for rock in _rocks:
		rock.speed.y += 900.0 * delta
		rock.at += rock.speed * delta
		rock.angle += rock.spin * delta
		if rock.at.y > rock.floor and rock.speed.y > 0.0:
			rock.at.y = rock.floor
			rock.speed *= Vector2(0.5, -0.3)
			rock.spin *= 0.4
	for wave in _waves:
		wave.at.x += wave.way * wave.speed * delta
	for number in _numbers:
		number.at.y -= 40.0 * delta
	for circle in _rings:
		circle.size = lerpf(circle.size, circle.full_size, 1.0 - exp(-8.0 * delta))
	for list: Array in [_bits, _rings, _flares, _numbers, _rocks, _bolts, _waves]:
		for item: Dictionary in list:
			item.life -= delta
		list.assign(list.filter(func(item: Dictionary) -> bool: return item.life > 0.0))


## Everything that happens when a strike lands.
func hit(attacker: Captain, target: Node2D, damage: int, way: float, heavy: bool, point: Vector2, angle: float, finisher := false, flurry := false) -> void:
	var at := target.global_position
	hitstop = 0.17 if finisher else (0.1 if heavy else (0.022 if flurry else 0.052))
	shake = maxf(shake, 13.0 if finisher else (7.5 if heavy else 3.2))
	focus = point
	sound(&"finisher" if finisher else (&"heavy" if heavy else &"hit"))
	var colour := Color("ffd76a") if finisher else (Color("7ef9e5") if heavy else Color.WHITE)
	_numbers.append({at = at - Vector2(randf_range(-14, 14) if flurry else 0.0, 74), text = str(damage), colour = colour, life = 1.1 if finisher else 0.8, size = 24 if finisher else (17 if heavy else 13)})
	_flare(point, angle + randf_range(-0.18, 0.18), 170.0 if finisher else (130.0 if heavy else 62.0), 13.0 if finisher else (14.0 if heavy else 7.0), Color("ffefb0"), 0.15 if finisher else (0.32 if heavy else 0.24), false)
	_spark(point, accent if heavy else Color("e9e4ff"), 30 if finisher else (13 if heavy else 7))
	for i in 9 if finisher else (4 if heavy else 2):
		_bits.append({at = point, speed = Vector2(way * randf_range(160, 420), randf_range(-120, 90)), life = 0.2, full = 0.2, colour = Color("7ef9e5"), size = 2.2, line = true})
	if heavy:
		_flare(point, 0.2, 58.0, 9.0, Color.WHITE, 0.3, true)
		ring(point, 48.0, 0.24, accent)
		_impact = 0.075
		_big_impact = finisher
		_impact_at = point
		_attacker = attacker
		_target = target
		zoom = maxf(zoom, 0.07)
	if finisher:
		_impact = 0.15
		zoom = 0.4
		slow_motion(0.3, 0.75)
		ring(point, 110.0, 0.26, Color("ffd76a"))
		ring(point, 72.0, 0.3, Color("c084fc"))
		_break_ground(attacker.global_position + Vector2(way * 24.0, 0))


## Rocks and a dust wave from the ground under a finisher.
func _break_ground(at: Vector2) -> void:
	_throw_rocks(Vector2(at.x, at.y + maxf(0.0, attacker_height())))


## An enemy driven into the ground.
func slam(at: Vector2) -> void:
	shake = 14.0
	zoom = maxf(zoom, 0.12)
	focus = at
	sound(&"heavy")
	ring(at - Vector2(0, 3), 90.0, 0.35, TEAL, true)
	_throw_rocks(at)


func _throw_rocks(at: Vector2) -> void:
	var ground := at.y
	ring(Vector2(at.x, ground - 2.0), 130.0, 0.45, Color("e9e4ff"), true)
	for i in 14:
		_rocks.append({at = Vector2(at.x + randf_range(-26, 26), ground - 2.0), floor = ground - 1.5, speed = Vector2(randf_range(-150, 150), randf_range(-330, -90)), angle = randf() * TAU, spin = randf_range(-14, 14), size = randf_range(1.5, 4.2), life = randf_range(0.7, 1.2)})
	for side: float in [-1.0, 1.0]:
		kick_dust(Vector2(at.x + side * 14.0, ground), side * 1.8, 9)


## How high the attacker is above the ground below.
func attacker_height() -> float:
	if not is_instance_valid(_attacker):
		return 0.0
	var ray := PhysicsRayQueryParameters2D.create(_attacker.global_position - Vector2(0, 4), _attacker.global_position + Vector2(0, 400), 1)
	var found := get_world_2d().direct_space_state.intersect_ray(ray)
	return found.position.y - _attacker.global_position.y if found else 0.0


## Extra damage from a weapon's power.
func number(at: Vector2, text: String, colour: Color) -> void:
	_numbers.append({at = at, text = text, colour = colour, life = 0.8, size = 12})


func lightning(from: Vector2, to: Vector2, colour: Color) -> void:
	_bolts.append({from = from, to = to, colour = colour, life = 0.26})
	_spark(to, colour, 9)
	sound(&"spark")


## A crescent of wind or sound that flies forward.
func wave(at: Vector2, way: float, colour: Color, size: float) -> void:
	_waves.append({at = at, way = way, speed = 380.0, colour = colour, size = size, life = 0.42})


func shards(at: Vector2, way: float, colour: Color) -> void:
	for i in 9:
		_bits.append({at = at, speed = Vector2(way * randf_range(60, 330), randf_range(-210, 120)), life = randf_range(0.25, 0.5), full = 0.5, colour = colour if i % 2 else Color.WHITE, size = randf_range(1.6, 3.4), line = true})


func flames(at: Vector2) -> void:
	for i in 3:
		_bits.append({at = at + Vector2(randf_range(-9, 9), randf_range(-22, 14)), speed = Vector2(randf_range(-12, 12), randf_range(-75, -30)), life = randf_range(0.2, 0.45), full = 0.45, colour = Color("ffb369") if randf() < 0.5 else Color("ff6a45"), size = randf_range(2.5, 5.0), line = false})


func quake(at: Vector2) -> void:
	shake = maxf(shake, 11.0)
	_throw_rocks(at)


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
	for bit in _bits:
		if not bit.line:
			var colour: Color = bit.colour
			colour.a *= clampf(bit.life / bit.full, 0.0, 1.0)
			draw_circle(bit.at, bit.size * 0.6, colour, true, -1.0, true)
	for rock in _rocks:
		draw_set_transform(rock.at, rock.angle)
		var s: float = rock.size
		draw_colored_polygon([Vector2(-s, -s * 0.5), Vector2(s * 0.3, -s), Vector2(s, s * 0.2), Vector2(-s * 0.2, s * 0.8)], Color(0.2, 0.21, 0.27, clampf(rock.life * 3.0, 0.0, 1.0)))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var font := ThemeDB.fallback_font
	for number in _numbers:
		var colour: Color = number.colour
		colour.a = minf(1.0, number.life * 2.0)
		var at: Vector2 = number.at - Vector2(30, 0)
		var size: int = number.size
		draw_string_outline(font, at, number.text, HORIZONTAL_ALIGNMENT_CENTER, 60, size, 4, Color(0.13, 0.14, 0.17, colour.a))
		draw_string(font, at, number.text, HORIZONTAL_ALIGNMENT_CENTER, 60, size, colour)


## Light: flashes, sparks and rings.
func _draw_glow() -> void:
	if _impact > 0.0:
		return
	for f in _flares:
		_draw_flare(f)
	for bit in _bits:
		if bit.line:
			var colour: Color = bit.colour
			colour.a *= clampf(bit.life / bit.full, 0.0, 1.0)
			_glow.draw_line(bit.at, bit.at - bit.speed * 0.03, colour, bit.size, true)
	for bolt in _bolts:
		var points := PackedVector2Array()
		for i in 9:
			var bend := 0.0 if i in [0, 8] else randf_range(-7, 7)
			points.append((bolt.from as Vector2).lerp(bolt.to, i / 8.0) + Vector2(bend, bend * 0.8))
		_glow.draw_polyline(points, Color(bolt.colour, minf(1.0, bolt.life * 6.0) * 0.5), 6.0, true)
		_glow.draw_polyline(points, Color(1, 1, 1, minf(1.0, bolt.life * 6.0)), 1.8, true)
	for w in _waves:
		var fade: float = clampf(w.life * 3.0, 0.0, 1.0)
		for i in 3:
			var middle: float = 0.0 if w.way > 0.0 else PI
			_glow.draw_arc(w.at - Vector2(w.way * i * 9.0, 0), w.size, middle - 1.0, middle + 1.0, 20, Color(w.colour, fade * (0.9 - i * 0.28)), 4.0 - i, true)
	for circle in _rings:
		var colour: Color = circle.colour
		colour.a = clampf(circle.life * 2.0, 0.0, 1.0)
		_glow.draw_set_transform(circle.at, 0.0, Vector2(1.0, 0.18 if circle.flat else 1.0))
		_glow.draw_arc(Vector2.ZERO, circle.size, 0.0, TAU, 48, colour, 3.0, true)
	_glow.draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_flare(f: Dictionary) -> void:
	var k: float = f.life / f.full
	var length: float = f.length * (1.25 - 0.25 * k) * 0.5
	var width: float = f.width * k * k * 0.5
	var alpha := minf(1.0, k * 2.0)
	_glow.draw_set_transform(f.at, f.angle)
	_needle(length, width, Color(f.colour, alpha))
	if f.star:
		_glow.draw_set_transform(f.at, f.angle + PI / 2.0)
		_needle(length * 0.6, width, Color(f.colour, alpha))
	else:
		_needle(length * 0.7, width * 0.4, Color(1, 1, 1, alpha))
	_glow.draw_set_transform_matrix(Transform2D.IDENTITY)


func _needle(length: float, width: float, colour: Color) -> void:
	_glow.draw_primitive([Vector2(-length, 0), Vector2(0, -width), Vector2(length, 0), Vector2(0, width)], [colour, colour, colour, colour], PackedVector2Array())


## The one-moment picture on big hits: black background, speed lines and two silhouettes.
## Finishers flip to a bright picture halfway.
func _draw_impact() -> void:
	var bright := _big_impact and _impact < 0.07
	draw_rect(Rect2(_impact_at - Vector2(3000, 3000), Vector2(6000, 6000)), Color("d9cff5") if bright else Color("0c0e1a"))
	for i in 58 if not _big_impact else 90:
		var way := Vector2.from_angle(randf() * TAU)
		var first := i % 5 < 3
		var start := randf_range(20, 46) if first else randf_range(32, 70)
		var colour := TEAL if first else Color("f8fafc")
		if bright:
			colour = Color("4c2f7d") if first else Color("0c0e1a")
		var side := way.orthogonal() * (randf_range(3, 9) if _big_impact else randf_range(1.5, 3.5))
		draw_primitive([_impact_at + way * start, _impact_at + way * 700.0 + side * 3.0, _impact_at + way * 700.0 - side * 3.0], [colour, colour, colour], PackedVector2Array())
	_silhouette(_attacker.figure, Color("0c0e1a") if bright else Color("f8fafc"), TEAL)
	_silhouette(_target.get_node(^"Stickman") as Stickman, Color("e23d57") if bright else Color("ff6b7a"), Color.WHITE)


func _silhouette(figure: Stickman, colour: Color, rim: Color) -> void:
	var pose := figure.read_pose()
	if figure == _attacker.figure and Weapons.MOVES.has(_attacker.move):
		# Show the finished strike, with the weapon fully out.
		pose = figure.pose_at(_attacker.move, figure.marker(_attacker.move, &"hit_end"))
	var xf := Transform2D(0.0, figure.global_position) * figure.figure_transform(pose[&"turn"])
	figure.paint(self, Stickman.solve(pose), xf, colour, Color(rim, 0.55))
