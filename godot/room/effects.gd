extends Node2D
## Sparks, numbers, rings, sounds, the short freeze on a hit and the impact picture.
## This is always loaded, so any level can use it as "Effects".

const TEAL := Color("46e6d1")
## The slow motion final hit stays special: at most once in this many seconds.
const SHOW_EVERY := 45.0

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
var _spikes: Array[Dictionary] = []
var _fires: Array[Dictionary] = []
var _tornados: Array[Dictionary] = []
var _blossoms: Array[Dictionary] = []
var _moons: Array[Dictionary] = []
var _daisies: Array[Dictionary] = []
var _clock := 0.0
var _impact := 0.0
var _big_impact := false
var _slow := 0.0
## Seconds until a final hit may get slow motion again.
var _show_wait := 0.0
var _slow_speed := 1.0
var _glow: Node2D
var _rocks: Array[Dictionary] = []
var _attacker: Captain
var _target: Node2D
var _impact_at := Vector2.ZERO
var _bits: Array[Dictionary] = []
var _rings: Array[Dictionary] = []
var _flares: Array[Dictionary] = []
## The explosion of light where a hit lands.
var _blasts: Array[Dictionary] = []
var _numbers: Array[Dictionary] = []
var _sounds: Dictionary[StringName, AudioStreamPlayer] = {}


func _ready() -> void:
	z_index = 100
	for key: StringName in [&"whoosh", &"hit", &"heavy", &"jump", &"land", &"finisher", &"slash", &"spark", &"crack", &"twinkle", &"cheer"]:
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
	_show_wait -= delta / maxf(Engine.time_scale, 0.01)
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
	for list: Array in [_bits, _rings, _flares, _numbers, _rocks, _bolts, _waves, _spikes, _fires, _tornados, _moons, _daisies, _blossoms, _blasts]:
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
		bit.speed.y += bit.get("fall", 0.0) * delta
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
	_clock += delta
	for daisy in _daisies:
		if daisy.wait > 0.0:
			daisy.wait -= delta
			daisy.life += delta
			if daisy.wait <= 0.0:
				_burst(daisy)
	for spike in _spikes:
		if spike.wait > 0.0:
			spike.wait -= delta
			spike.life += delta
			if spike.wait <= 0.0:
				kick_dust(spike.at, randf_range(-1, 1), 3)
	for fire in _fires:
		fire.wait -= delta
		if fire.wait < 0.0:
			for i in 2:
				_bits.append({at = fire.at + Vector2(randf_range(-7, 7), 0), speed = Vector2(randf_range(-14, 14), -randf_range(90, 260)), life = randf_range(0.16, 0.34), full = 0.34, colour = [Color("fff0a3"), Color("ffb347"), Color("ff5a2e")][randi() % 3], size = randf_range(4.0, 9.0), line = false})
	for storm in _tornados:
		if is_instance_valid(storm.foe):
			storm.at = storm.foe.global_position
	for leaf in _blossoms:
		leaf.at += leaf.speed * delta
		leaf.speed = leaf.speed * exp(-1.6 * delta) + Vector2(0, 60.0 * delta)
		leaf.turn += 7.0 * delta
	for wave in _waves:
		wave.at.x += wave.way * wave.speed * delta
	for number in _numbers:
		number.at.y -= 40.0 * delta
	for circle in _rings:
		circle.size = lerpf(circle.size, circle.full_size, 1.0 - exp(-8.0 * delta))
	for list: Array in [_bits, _rings, _flares, _numbers, _rocks, _bolts, _waves, _spikes, _fires, _tornados, _moons, _daisies, _blossoms, _blasts]:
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
	_blast(point, way, attacker.weapon, 2 if finisher else (1 if heavy else 0), flurry)
	for i in 9 if finisher else (4 if heavy else 2):
		_bits.append({at = point, speed = Vector2(way * randf_range(160, 420), randf_range(-120, 90)), life = 0.2, full = 0.2, colour = Color("7ef9e5"), size = 2.2, line = true})
	if heavy:
		_flare(point, 0.2, 58.0, 9.0, Color.WHITE, 0.3, true)
		ring(point, 48.0, 0.24, accent)
		_impact = 0.075
		_big_impact = false
		_impact_at = point
		_attacker = attacker
		_target = target
		zoom = maxf(zoom, 0.07)
	if finisher:
		# Most final hits keep the game at full speed. Now and then one gets the whole show.
		if _show_wait <= 0.0:
			_show_wait = SHOW_EVERY
			_big_impact = true
			_impact = 0.15
			zoom = 0.4
			slow_motion(0.3, 0.75)
		else:
			zoom = maxf(zoom, 0.12)
		ring(point, 110.0, 0.26, Color("ffd76a"))
		ring(point, 72.0, 0.3, Color("c084fc"))
		_break_ground(attacker.global_position + Vector2(way * 24.0, 0))


## A flash, a shock ring, spikes of light and embers in the weapon's colour. power: 0 light, 1 heavy, 2 finisher.
func _blast(at: Vector2, way: float, weapon: Dictionary, power: int, flurry: bool) -> void:
	var shades := Shine.of(weapon, &"blade_f" if weapon.kind != &"none" else &"hand_f")
	var life: float = [0.18, 0.24, 0.32][power]
	var size: float = [20.0, 32.0, 46.0][power] * (0.7 if flurry else 1.0)
	# Explosions on top of each other would turn into one white patch.
	for other in _blasts:
		if other.life > other.full * 0.35 and other.at.distance_to(at) < 45.0:
			size *= 0.6
			break
	_blasts.append({at = at, shades = shades, size = size, spikes = [6, 9, 12][power], angle = randf() * TAU, life = life, full = life})
	for i: int in [3, 6, 10][power]:
		var speed := Vector2(way * randf_range(-40, 260), randf_range(-260, 80)) * (1.0 + 0.3 * power)
		var time := randf_range(0.25, 0.6)
		_bits.append({at = at, speed = speed, fall = 620.0, life = time, full = time, colour = shades[1] if i % 3 else shades[0], size = randf_range(1.4, 2.8), line = true})


func _draw_blast(b: Dictionary) -> void:
	var k: float = b.life / b.full
	var open := 1.0 - k * k * k
	var shades: Array[Color] = b.shades
	var size: float = b.size
	PowerUp.light(_glow, b.at, Vector2.ONE * size * (0.75 + open * 0.3), Color(shades[1], 0.42 * k * k))
	PowerUp.light(_glow, b.at, Vector2.ONE * size * 0.3 * k, Color(1, 1, 1, k * 0.55))
	for i in int(b.spikes):
		var turn: float = b.angle + i * TAU / b.spikes + sin(i * 7.3) * 0.22
		var long := size * (1.0 + 0.55 * fposmod(i * 0.618, 1.0))
		var out := Vector2.from_angle(turn)
		Shine.streak(_glow, b.at + out * long * open * 0.55, b.at + out * long * (0.35 + 0.95 * open), size * 0.045 * k, Color(shades[0] if i % 2 else shades[1], k * 0.85))
	Shine.ring(_glow, b.at, size * (0.25 + 0.95 * open), Color(shades[1], k * 0.8), maxf(0.6, size * 0.055 * k))
	Shine.sparkle(_glow, b.at, size * 0.8 * k * k, Color(1, 1, 1, k * 0.8), b.angle)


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


## A bolt of lightning with forks.
func lightning(from: Vector2, to: Vector2, colour: Color) -> void:
	_bolt(from, to, 2.4, 0.3, 5, colour)
	_flares.append({at = to, angle = PI / 2.0, length = 120.0, width = 16.0, colour = colour, life = 0.16, full = 0.16, star = true})
	_spark(to, colour, 14)
	shake = maxf(shake, 7.0)
	sound(&"spark")


func _bolt(from: Vector2, to: Vector2, wide: float, life: float, forks: int, colour: Color) -> void:
	_bolts.append({from = from, to = to, colour = colour, life = life, full = life, wide = wide, forks = forks, salt = randi() % 9999})


## Short arcs that jump off a hit.
func zap(at: Vector2, way: float) -> void:
	for i in 3:
		var end := at + Vector2(way * randf_range(4, 38), randf_range(-36, 34))
		_bolt(at + Vector2(0, randf_range(-8, 8)), end, 0.9, randf_range(0.1, 0.2), 0, Electric.BLUE)
	_spark(at, Electric.BLUE.lightened(0.5), 4)


## Electricity bursts out in every direction.
func discharge(at: Vector2) -> void:
	for i in 8:
		var way := Vector2.from_angle(i * TAU / 8.0 + randf_range(-0.3, 0.3))
		_bolt(at + way * 6.0, at + way * randf_range(36, 66), 1.3, randf_range(0.18, 0.32), 1, Electric.BLUE)
	ring(at, 70.0, 0.3, Electric.BLUE)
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


## The floor under a point.
func ground_under(at: Vector2) -> Vector2:
	var ray := PhysicsRayQueryParameters2D.create(at - Vector2(0, 6), at + Vector2(0, 500), 1)
	var found := get_world_2d().direct_space_state.intersect_ray(ray)
	return found.position if found else at


## A row of stone or ice spikes that burst out of the ground.
func spikes(at: Vector2, way: float, colour: Color, ice: bool) -> void:
	var floor_at := ground_under(at)
	shake = maxf(shake, 11.0)
	sound(&"heavy")
	for i in 6:
		var tall: float = [20.0, 34.0, 52.0, 44.0, 30.0, 18.0][i]
		_spikes.append({at = floor_at + Vector2(way * i * 15.0, 1), wait = i * 0.028, tall = tall * randf_range(0.9, 1.15), wide = randf_range(6.0, 9.0), lean = way * randf_range(2.0, 12.0), colour = colour, ice = ice, life = 0.8, full = 0.8})
	pebbles(floor_at + Vector2(way * 30.0, 0), 4 if ice else 12)


func pebbles(at: Vector2, amount: int) -> void:
	var floor_at := ground_under(at)
	for i in amount:
		_rocks.append({at = floor_at + Vector2(randf_range(-20, 20), -2), floor = floor_at.y - 1.5, speed = Vector2(randf_range(-130, 130), randf_range(-300, -90)), angle = randf() * TAU, spin = randf_range(-14, 14), size = randf_range(1.5, 4.0), life = randf_range(0.5, 1.0)})


## Flames that run along the ground.
func blaze(at: Vector2, way: float) -> void:
	var floor_at := ground_under(at)
	shake = maxf(shake, 9.0)
	for i in 7:
		_fires.append({at = floor_at + Vector2(way * i * 17.0, 0), wait = i * 0.035, life = 0.32 + i * 0.035})


## A small puff of wind on a hit.
func gust(at: Vector2, way: float, colour: Color) -> void:
	for i in 5:
		_bits.append({at = at + Vector2(0, randf_range(-20, 20)), speed = Vector2(way * randf_range(160, 340), randf_range(-30, 10)), life = 0.3, full = 0.3, colour = Color(colour, 0.7), size = randf_range(1.2, 2.2), line = true})


## Solid ones have a body of cloud. The others are only rings of wind.
func tornado(foe: Node2D, seconds: float, size := 1.0, solid := true) -> void:
	_tornados.append({foe = foe, at = foe.global_position, floor = ground_under(foe.global_position).y, life = seconds, full = seconds, size = size, solid = solid})


func snow(at: Vector2) -> void:
	_bits.append({at = at, speed = Vector2(randf_range(-10, 10), randf_range(8, 26)), life = 0.6, full = 0.6, colour = Color(0.9, 0.98, 1.0, 0.9), size = randf_range(1.4, 2.8), line = false})


func ice_chips(at: Vector2, way: float, amount: int) -> void:
	for i in amount:
		_bits.append({at = at + Vector2(randf_range(-6, 6), randf_range(-10, 10)), speed = Vector2(way * randf_range(20, 200), randf_range(-170, 60)), life = 0.4, full = 0.4, colour = Color("d8f6ff") if i % 2 else Color("8fdcff"), size = randf_range(1.6, 3.0), line = true})
		snow(at + Vector2(randf_range(-12, 12), randf_range(-14, 14)))


func freeze(at: Vector2) -> void:
	sound(&"spark")
	number(at - Vector2(0, 52), "FROZEN", Color("b8ecff"))
	ring(at, 62.0, 0.35, Color("9fe3ff"))
	ice_chips(at, 0.4, 8)
	ice_chips(at, -0.4, 8)


func shatter(at: Vector2) -> void:
	sound(&"finisher")
	number(at - Vector2(0, 58), "SHATTER", Color("d8f6ff"))
	shake = maxf(shake, 12.0)
	ring(at, 95.0, 0.4, Color("9fe3ff"))
	for i in 22:
		_rocks.append({at = at + Vector2(randf_range(-14, 14), randf_range(-26, 26)), floor = ground_under(at).y - 1.5, speed = Vector2(randf_range(-240, 240), randf_range(-330, 40)), angle = randf() * TAU, spin = randf_range(-16, 16), size = randf_range(2.0, 6.0), life = randf_range(0.6, 1.2), colour = Color("c4efff") if i % 2 else Color("86d4f7")})


func petals(at: Vector2, way: float) -> void:
	_bits.append({at = at, speed = Vector2(way * randf_range(10, 110), randf_range(-50, 30)), life = 0.4, full = 0.4, colour = Color("fff6dc") if randf() < 0.65 else Color("ffd76a"), size = randf_range(1.8, 3.6), line = false})


## Pink petals that blow away in the wind.
func blossom(at: Vector2, way: float) -> void:
	_blossoms.append({at = at, speed = Vector2(way * randf_range(60, 420), randf_range(-190, 40)), turn = randf() * TAU, size = randf_range(3.0, 6.5), life = randf_range(0.6, 1.3), colour = GiantFan.PINKS[randi() % 4]})


## Daisies made of light: one big one, and more round it the longer the punch was charged.
func firework(at: Vector2, power: float) -> void:
	for i in 2 + roundi(3.0 * power):
		var off := Vector2.ZERO if i == 0 else Vector2.from_angle(i * 2.2 - 1.2) * randf_range(34, 52)
		_daisies.append({at = at + off, wait = 0.001 + i * 0.09, life = 0.75, full = 0.75, size = (58.0 + 16.0 * power) if i == 0 else randf_range(26, 38), angle = randf() * TAU, colour = [Color("fff6dc"), Color("ff9ecb"), Color("8fd8ff"), Color("ffd76a"), Color("b9a2ff")][i % 5]})


func _burst(daisy: Dictionary) -> void:
	sound(&"finisher" if daisy.size > 50.0 else &"spark")
	shake = maxf(shake, daisy.size * 0.2)
	for i in 14:
		var way := Vector2.from_angle(i * TAU / 14.0 + daisy.angle)
		_bits.append({at = daisy.at + way * 8.0, speed = way * daisy.size * randf_range(3.6, 5.0), life = 0.55, full = 0.55, colour = daisy.colour, size = 1.8, line = true})


func _draw_daisy(d: Dictionary) -> void:
	if d.wait > 0.0:
		return
	var age: float = 1.0 - d.life / d.full
	var open := 1.0 - pow(1.0 - minf(1.0, age / 0.4), 3.0)
	var fade := clampf(d.life / d.full * 1.6, 0.0, 1.0)
	var long: float = d.size * open
	for i in 12:
		var way := Vector2.from_angle(i * TAU / 12.0 + d.angle + age * 0.5)
		var side := way.orthogonal() * long * 0.13
		var from: Vector2 = d.at + way * long * 0.22
		var c := Color(d.colour, 0.6 * fade)
		var dim := Color(d.colour, 0.12 * fade)
		_glow.draw_primitive([from, d.at + way * long * 0.72 + side, d.at + way * long, d.at + way * long * 0.72 - side], [dim, c, c, c], PackedVector2Array())
	_glow.draw_circle(d.at, long * 0.2, Color(1.0, 0.8, 0.3, 0.8 * fade), true, -1.0, true)


## The blur left when the Captain teleports: his shape breaks up into sideways streaks.
func vanish(at: Vector2) -> void:
	ring(at, 34.0, 0.18, TEAL)
	for i in 14:
		var side := -1.0 if i % 2 else 1.0
		_bits.append({at = at + Vector2(randf_range(-8, 8), -34.0 + i * 5.0), speed = Vector2(side * randf_range(120, 420), 0), life = 0.22, full = 0.22, colour = Color.WHITE if i % 3 == 0 else Color("7ef9e5"), size = randf_range(1.4, 2.8), line = true})


## The moment a charge is full.
func power_burst(at: Vector2, colour: Color) -> void:
	shake = maxf(shake, 7.0)
	ring(at - Vector2(0, 2), 120.0, 0.45, colour, true)
	ring(at - Vector2(0, 38), 74.0, 0.22, colour.lightened(0.6))
	_flares.append({at = at - Vector2(0, 38), angle = PI / 2.0, length = 120.0, width = 6.0, colour = colour, life = 0.16, full = 0.16, star = true})
	for side: float in [-1.0, 1.0]:
		kick_dust(at + Vector2(side * 14.0, 0), side * 1.8, 9)
	for i in 18:
		var way := Vector2.from_angle(randf_range(-PI, 0.0))
		_bits.append({at = at + way * 16.0 - Vector2(0, 20), speed = way * randf_range(160, 420), life = 0.35, full = 0.35, colour = colour, size = 2.0, line = true})


## The star left in the sky after a home run, and the crowd that saw it.
func twinkle(at: Vector2, way: float, text: String) -> void:
	sound(&"twinkle")
	sound(&"cheer")
	_flares.append({at = at, angle = PI / 2.0, length = 150.0, width = 9.0, colour = Color("fff3c4"), life = 0.6, full = 0.6, star = true})
	_flares.append({at = at, angle = PI / 4.0, length = 60.0, width = 6.0, colour = Color.WHITE, life = 0.45, full = 0.45, star = true})
	ring(at, 40.0, 0.4, Color("ffd76a"))
	_numbers.append({at = at + Vector2(-way * 95.0, 66), text = text, colour = Color("ffd76a"), life = 1.7, size = 22, wide = 300.0})


## Someone hits something hard, far up in the sky.
func clang(at: Vector2) -> void:
	sound(&"crack")
	_flares.append({at = at, angle = 0.3, length = 70.0, width = 8.0, colour = Color.WHITE, life = 0.3, full = 0.3, star = true})
	ring(at, 26.0, 0.25, Color.WHITE)
	number(at + Vector2(0, 22), "CLANG!", Color.WHITE)


## The enemy is in the net.
func goal(at: Vector2, way: float) -> void:
	sound(&"cheer")
	ring(at + Vector2(way * 12.0, 40), 70.0, 0.4, Color("ffd76a"))
	_numbers.append({at = at + Vector2(-way * 40.0, -14), text = "GOOOAL!", colour = Color("ffd76a"), life = 1.5, size = 24, wide = 200})
	for i in 26:
		_bits.append({at = at + Vector2(randf_range(-50, 50), randf_range(-6, 30)), speed = Vector2(randf_range(-150, 150), randf_range(-260, -40)), life = 0.8, full = 0.8, colour = [Color("ffd76a"), Color("5eead4"), Color("ff7ab8"), Color.WHITE][i % 4], size = randf_range(1.6, 3.0), line = false})


## Speed lines behind someone flying fast.
func streak(at: Vector2, speed: Vector2) -> void:
	_bits.append({at = at, speed = speed * 0.5, life = 0.2, full = 0.2, colour = Color("e9e4ff"), size = 1.6, line = true})


## Broken pieces and dust flying off a wall.
func wall_dust(at: Vector2, side: float) -> void:
	for i in 12:
		_rocks.append({at = at + Vector2(0, randf_range(-34, 30)), floor = ground_under(at - Vector2(side * 14.0, 0)).y - 1.5, speed = Vector2(-side * randf_range(30, 260), randf_range(-280, 40)), angle = randf() * TAU, spin = randf_range(-14, 14), size = randf_range(2.0, 5.0), life = randf_range(0.6, 1.1), colour = Color("6b7184")})
	for i in 6:
		_puff(at + Vector2(-side * 4.0, randf_range(-26, 26)), Vector2(-side * randf_range(20, 90), randf_range(-60, 30)), 0.5)


## Someone hits a wall hard: a ring, cracks and broken pieces.
func wall_crash(at: Vector2, side: float) -> void:
	sound(&"finisher")
	shake = maxf(shake, 16.0)
	number(at - Vector2(side * 26.0, 44), "WALL 12", Color("ffd76a"))
	ring(at, 80.0, 0.35, Color("ffd76a"))
	_flares.append({at = at, angle = PI / 2.0, length = 190.0, width = 18.0, colour = Color("fff3c4"), life = 0.2, full = 0.2, star = true})
	for i in 14:
		_rocks.append({at = at + Vector2(0, randf_range(-24, 20)), floor = ground_under(at - Vector2(side * 14.0, 0)).y - 1.5, speed = Vector2(-side * randf_range(30, 260), randf_range(-280, 40)), angle = randf() * TAU, spin = randf_range(-14, 14), size = randf_range(2.0, 5.5), life = randf_range(0.6, 1.2), colour = Color("6b7184") if i % 2 else Color("4b5060")})
	for i in 6:
		_puff(at + Vector2(-side * 4.0, randf_range(-26, 26)), Vector2(-side * randf_range(20, 90), randf_range(-60, 30)), 0.5)


## A big glowing crescent that hangs in the air behind a moon kick.
func moon(at: Vector2, way: float) -> void:
	_moons.append({at = at, way = way, life = 0.45, full = 0.45})
	shake = maxf(shake, 8.0)
	for i in 10:
		var out := Vector2.from_angle(randf_range(-1.6, 1.2)) * Vector2(way, 1.0)
		_bits.append({at = at + out * 42.0, speed = out * randf_range(30, 120) - Vector2(0, 40), life = 0.5, full = 0.5, colour = Color("fff3c4"), size = randf_range(1.2, 2.4), line = true})


func _draw_moon(m: Dictionary) -> void:
	var age: float = 1.0 - m.life / m.full
	# The tip races round first, then the whole crescent fades.
	var reach := minf(1.0, age / 0.3)
	var fade := clampf(m.life / m.full * 1.7, 0.0, 1.0)
	var size := 46.0 + 10.0 * age
	for layer: Array in [[1.25, Color("7fa8ff"), 0.25], [1.0, Color("ffd873"), 0.7], [0.4, Color("fff4cf"), 0.6]]:
		var outer := PackedVector2Array()
		var inner := PackedVector2Array()
		for i in 25:
			var t := i / 24.0 * reach
			var angle := lerpf(1.25, -2.35, t)
			var thick: float = sin(PI * i / 24.0) * 15.0 * layer[0]
			var way := Vector2(cos(angle) * m.way, sin(angle))
			outer.append(m.at + way * (size + thick * 0.35))
			inner.append(m.at + way * (size - thick * 0.65))
		for i in 24:
			var c := Color(layer[1], layer[2] * fade)
			_glow.draw_primitive([outer[i], outer[i + 1], inner[i + 1], inner[i]], [c, c, c, c], PackedVector2Array())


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
	for storm in _tornados:
		if storm.solid:
			_draw_funnel(storm)
	for leaf in _blossoms:
		GiantFan.petal(self, leaf.at, leaf.turn, leaf.size, sin(leaf.turn * 1.7), Color(leaf.colour, minf(1.0, leaf.life * 2.5)))
	for spike in _spikes:
		_draw_spike(spike)
	for rock in _rocks:
		draw_set_transform(rock.at, rock.angle)
		var s: float = rock.size
		draw_colored_polygon([Vector2(-s, -s * 0.5), Vector2(s * 0.3, -s), Vector2(s, s * 0.2), Vector2(-s * 0.2, s * 0.8)], Color(rock.get("colour", Color(0.2, 0.21, 0.27)), clampf(rock.life * 3.0, 0.0, 1.0)))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var font := ThemeDB.fallback_font
	for number in _numbers:
		var colour: Color = number.colour
		colour.a = minf(1.0, number.life * 2.0)
		var wide: float = number.get("wide", 60.0)
		# The number jumps out big and settles.
		if not number.has("born"):
			number.born = number.life
		var pop: float = 1.0 + 0.8 * clampf(1.0 - (number.born - number.life) / 0.12, 0.0, 1.0)
		var size: int = roundi(number.size * pop)
		wide *= pop
		var at: Vector2 = number.at - Vector2(wide / 2.0, 0)
		draw_string_outline(font, at, number.text, HORIZONTAL_ALIGNMENT_CENTER, wide, size, 6, Color(0.09, 0.08, 0.14, colour.a))
		draw_string(font, at, number.text, HORIZONTAL_ALIGNMENT_CENTER, wide, size, colour)


## A tornado you cannot see through: a body of cloud, bands of wind winding up it, dust and rubble at the foot.
func _draw_funnel(storm: Dictionary) -> void:
	const FLOORS := 18
	var fade: float = minf(1.0, storm.life * 4.0) * minf(1.0, (storm.full - storm.life) * 7.0)
	var foot := Vector2(storm.at.x, storm.floor)
	var rows: Array[Vector2] = []
	var wides := PackedFloat32Array()
	for i in FLOORS:
		var s := i / (FLOORS - 1.0)
		rows.append(foot + Vector2(sin(_clock * 6.0 + s * 5.0) * (2.0 + 9.0 * s), -s * 150.0 * storm.size))
		wides.append((8.0 + 40.0 * pow(s, 1.3)) * storm.size)
	for i in FLOORS - 1:
		# Thin in the middle, so whoever is inside can be seen, and gone at the top.
		var thin := minf(1.0, (FLOORS - 1.0 - i) / 5.0)
		var over := minf(1.0, (FLOORS - 2.0 - i) / 5.0)
		var low := Color(0.5, 0.48, 0.64, fade * 0.24 * thin)
		var edge := Color(0.8, 0.78, 0.95, fade * 0.62 * thin)
		var low_up := Color(low, fade * 0.24 * over)
		var edge_up := Color(edge, fade * 0.62 * over)
		for side: float in [-1.0, 1.0]:
			draw_primitive([rows[i], rows[i + 1], rows[i + 1] + Vector2(side * wides[i + 1], 0), rows[i] + Vector2(side * wides[i], 0)], [low, low_up, edge_up, edge], PackedVector2Array())
	# Bands of wind. Each one is thick in the middle and thin at the ends.
	for i in 15:
		var s := fposmod(i / 15.0 + _clock * 0.35, 1.0)
		var row := int(s * (FLOORS - 1))
		var from := fposmod(_clock * 15.0 + i * 2.1, TAU)
		var wide := wides[row] * 1.06
		var before := Vector2.ZERO
		var last := Vector2.ZERO
		for k in 13:
			var a := from + k * 0.2
			var thick := sin(PI * k / 13.0)
			var spot := rows[row] + Vector2(cos(a) * wide, sin(a) * wide * 0.24 - k * 0.7)
			var half := Vector2(0, (0.8 + 2.4 * s) * thick * storm.size)
			if k > 0 and sin(a) > -0.25:
				var shade := Color(1, 1, 1, fade * 0.85 * minf(1.0, (1.0 - s) * 4.0))
				draw_primitive([before - last, spot - half, spot + half, before + last], [shade, shade, shade, shade], PackedVector2Array())
			before = spot
			last = half
	# Dust at the foot, and stones and petals carried round.
	for i in 9:
		var a := _clock * 9.0 + i * TAU / 9.0
		draw_circle(foot + Vector2(cos(a) * 26.0 * storm.size, -4.0 + sin(a) * 5.0), 6.0 + 2.5 * sin(_clock * 13.0 + i * 2.0), Color(0.6, 0.6, 0.7, fade * 0.4), true, -1.0, true)
	for i in 14:
		var s := fposmod(i * 0.37 + _clock * 0.5, 1.0)
		var a := _clock * 12.0 + i * 1.9
		var row := int(s * (FLOORS - 1))
		if sin(a) < 0.0:
			continue
		var spot := rows[row] + Vector2(cos(a) * wides[row] * 1.1, sin(a) * wides[row] * 0.25)
		if i % 2:
			GiantFan.petal(self, spot, a, 5.0, sin(a * 1.3), Color(GiantFan.PINKS[i % 4], fade))
		else:
			draw_rect(Rect2(spot, Vector2.ONE * (2.0 + i % 3 * 1.4)), Color(0.24, 0.25, 0.32, fade))


func _draw_spike(spike: Dictionary) -> void:
	if spike.wait > 0.0:
		return
	var age: float = spike.full - spike.life
	var up := minf(1.0, age / 0.07) * clampf(spike.life / 0.22, 0.0, 1.0)
	if up <= 0.02:
		return
	var foot: Vector2 = spike.at
	var top := foot + Vector2(spike.lean, -spike.tall) * up
	var wide: float = spike.wide
	var main: Color = spike.colour
	if spike.ice:
		main.a = 0.85
	draw_colored_polygon([foot - Vector2(wide, 0), top, foot + Vector2(wide, 0)], main)
	draw_colored_polygon([foot + Vector2(wide * 0.1, 0), top, foot + Vector2(wide, 0)], main.darkened(0.3))
	draw_polyline([foot - Vector2(wide, 0), top, foot + Vector2(wide, 0)], Color.WHITE if spike.ice else Color("3a2d24"), 1.2, true)


## Light: flashes, sparks and rings.
func _draw_glow() -> void:
	if _impact > 0.0:
		return
	for b in _blasts:
		_draw_blast(b)
	for f in _flares:
		_draw_flare(f)
	# The soft lights are all drawn together first, which is much quicker on a phone.
	for bit in _bits:
		if bit.line:
			PowerUp.light(_glow, bit.at, Vector2.ONE * bit.size * 2.6, Color(bit.colour, 0.2 * clampf(bit.life / bit.full, 0.0, 1.0)))
	for bit in _bits:
		if bit.line:
			var colour: Color = bit.colour
			colour.a *= clampf(bit.life / bit.full, 0.0, 1.0)
			_glow.draw_line(bit.at, bit.at - bit.speed * 0.034, colour, bit.size, true)
			_glow.draw_circle(bit.at, bit.size * 0.45, Color(1, 1, 1, colour.a), true, -1.0, true)
	for m in _moons:
		_draw_moon(m)
	for daisy in _daisies:
		_draw_daisy(daisy)
	for storm in _tornados:
		if storm.solid:
			continue
		var fade: float = minf(1.0, storm.life * 4.0) * minf(1.0, (storm.full - storm.life) * 9.0)
		var foot := Vector2(storm.at.x, storm.floor)
		for i in 13:
			var turn := _clock * 13.0 + i * 0.9
			var wide: float = (7.0 + i * 3.3) * storm.size
			_glow.draw_set_transform(foot + Vector2(sin(_clock * 6.0 + i * 0.55) * (2.0 + i * 0.5), -i * 11.0 * storm.size), 0.0, Vector2(1.0, 0.26))
			_glow.draw_arc(Vector2.ZERO, wide, turn, turn + 4.2, 26, Color(0.86, 0.8, 1.0, fade * (0.75 - i * 0.03)), 3.4, true)
			_glow.draw_arc(Vector2.ZERO, wide * 0.7, -turn, -turn + 2.0, 16, Color(1, 1, 1, fade * 0.4), 2.0, true)
		_glow.draw_set_transform_matrix(Transform2D.IDENTITY)
	for bolt in _bolts:
		var strong: float = clampf(bolt.life / bolt.full * 1.6, 0.0, 1.0)
		for spot: Vector2 in [bolt.from, bolt.to]:
			PowerUp.light(_glow, spot, Vector2.ONE * (6.0 + bolt.wide * 5.0), Color(bolt.colour, 0.28 * strong))
		# A new shape about 24 times a second.
		Electric.bolt(_glow, bolt.from, bolt.to, bolt.wide, clampf(bolt.life / bolt.full * 1.6, 0.0, 1.0), bolt.salt + int(bolt.life * 24.0) * 17, bolt.forks, bolt.colour)
	for w in _waves:
		var fade: float = clampf(w.life * 3.0, 0.0, 1.0)
		for i in 3:
			var middle: float = 0.0 if w.way > 0.0 else PI
			_glow.draw_arc(w.at - Vector2(w.way * i * 9.0, 0), w.size, middle - 1.0, middle + 1.0, 20, Color(w.colour, fade * (0.9 - i * 0.28)), 4.0 - i, true)
	for circle in _rings:
		var colour: Color = circle.colour
		colour.a = clampf(circle.life * 2.0, 0.0, 1.0)
		_glow.draw_set_transform(circle.at, 0.0, Vector2(1.0, 0.18 if circle.flat else 1.0))
		Shine.ring(_glow, Vector2.ZERO, circle.size, colour, 3.0)
	_glow.draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_flare(f: Dictionary) -> void:
	var k: float = f.life / f.full
	var length: float = f.length * (1.25 - 0.25 * k) * 0.5
	var width: float = f.width * k * k * 0.5
	var alpha := minf(1.0, k * 2.0)
	PowerUp.light(_glow, f.at, Vector2.ONE * minf(22.0, length * 0.3), Color(f.colour, alpha * 0.18))
	_glow.draw_set_transform(f.at, f.angle)
	_needle(length * 1.05, width * 1.7, Color(f.colour, alpha * 0.1))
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
