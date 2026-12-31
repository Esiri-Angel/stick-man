class_name MacheteFireworks
extends WeaponPower
## Fireworks: a flick of his blades lights their fuse. It fizzes, up they go, and the
## whole sky goes off.

const LIT := 0.14
const LAUNCH := 0.66
const BANG := 1.12
const END := 2.0
const HUES := [Color("ff5470"), Color("ffd23f"), Color("47e5bc"), Color("6fa8ff"), Color("d98cff")]

var _prey: Node2D
var _spot := Vector2.ZERO
var _lit := false
var _up := false
var _gone := false
var _bursts: Array[Dictionary] = []
var _tail := PackedVector2Array()


func start() -> void:
	_prey = grab()
	_spot = _prey.global_position if _prey else captain.global_position + Vector2(way * 140.0, 0)
	Effects.sound(&"spark")


func _rocket() -> Vector2:
	var s := pow(clampf((_age - LAUNCH) / (BANG - LAUNCH), 0.0, 1.0), 2.0)
	return _spot + Vector2(way * 40.0 * s + sin(_age * 34.0) * 14.0 * s, -150.0 * s)


func run() -> void:
	if is_instance_valid(_prey) and not _gone:
		_prey.velocity = Vector2.ZERO
		_prey.global_position = _rocket() + Vector2(sin(_age * 80.0) * 2.5 * float(_lit), 0)
	if _age >= LIT and not _lit:
		_lit = true
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.small.damage, 0.0, 0.0, false)
		Effects.number(_spot - Vector2(0, 96), "fssss...", shades[0])
	if _age >= LAUNCH and not _up:
		_up = true
		Effects.sound(&"whoosh")
		Effects.sound(&"heavy")
		Effects.blaze(_spot - Vector2(way * 30.0, 0), way)
		Effects.shake = maxf(Effects.shake, 12.0)
	if _up and not _gone:
		_tail.insert(0, _rocket())
		_tail.resize(mini(_tail.size(), 12))
	if _age >= BANG and not _gone:
		_gone = true
		var at := _rocket() - Vector2(0, 36)
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.damage, way * data.push, data.up, true)
			_prey.to_the_sky(way, data.cheer)
		_bang(at, 0)
	# Two smaller ones after the big one.
	var extra := _bursts.size()
	if _gone and extra < 3 and _age >= BANG + extra * 0.17:
		var first: Vector2 = _bursts[0].at
		_bang(first + Vector2((-1.0 if extra == 1 else 1.0) * 120.0, 40.0 if extra == 1 else 12.0), extra)
	if _age >= END:
		queue_free()


func _bang(at: Vector2, n: int) -> void:
	_bursts.append({at = at, born = _age, size = 140.0 if n == 0 else 85.0, hue = n * 2})
	Effects.sound(&"finisher" if n == 0 else &"crack")
	Effects.sound(&"twinkle")
	Effects.shake = maxf(Effects.shake, 20.0 if n == 0 else 9.0)


func paint() -> void:
	var at := _spot - Vector2(0, 8)
	if _lit and not _up:
		# The fuse burning down towards them.
		var s := (_age - LIT) / (LAUNCH - LIT)
		var from := at - Vector2(way * 60.0, -6)
		var spark := from.lerp(at, s)
		draw_line(spark, at, Color(0.2, 0.12, 0.1), 4.0, true)
		Shine.sparkle(self, spark, 20.0 + 6.0 * sin(_age * 50.0), Color(1.0, 0.85, 0.35), _age * 18.0)
		for i in 6:
			var out := Vector2.from_angle(randf() * TAU)
			draw_line(spark + out * 5.0, spark + out * randf_range(10.0, 24.0), Color(1.0, 0.7, 0.2, 0.9), 2.0, true)
	if _up and not _gone:
		tail(_tail, 46.0)
		PowerUp.light(self, _rocket(), Vector2(46, 60), Color(1.0, 0.5, 0.1, 0.8))
		for i in 3:
			draw_line(_rocket(), _rocket() + Vector2((i - 1) * 9.0, 26.0 + randf() * 30.0), Color(1.0, 0.9, 0.4), 6.0, true)
	for burst in _bursts:
		var time: float = _age - float(burst.born)
		var k := clampf(1.0 - time / 0.7, 0.0, 1.0)
		if k <= 0.0:
			continue
		var centre: Vector2 = burst.at
		var wide: float = float(burst.size) * (1.0 - pow(1.0 - clampf(time / 0.3, 0.0, 1.0), 3.0))
		PowerUp.light(self, centre, Vector2.ONE * wide, Color(HUES[int(burst.hue) % HUES.size()], 0.45 * k))
		for i in 18:
			var out := Vector2.from_angle(i * TAU / 18.0 + float(burst.hue))
			var hue: Color = HUES[(int(burst.hue) + i % 3) % HUES.size()]
			hue.a = k
			var tip := centre + out * wide + Vector2(0, time * time * 70.0)
			draw_line(centre.lerp(tip, 0.55), tip, hue, 6.0 * k + 1.0, true)
			draw_circle(tip, 6.0 * k + 1.0, hue, true, -1.0, true)
			draw_circle(centre.lerp(tip, 0.45), 3.0 * k, Color(1, 1, 1, k), true, -1.0, true)
		Shine.sparkle(self, centre, 60.0 * k * k, Color(1, 1, 1, k), 0.3)
