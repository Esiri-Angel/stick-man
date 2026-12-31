class_name SaiStar
extends WeaponPower
## Shooting Star: one blazing sai hooks the enemy and takes them up and away.

const THROW := 0.12
const HOOK := 0.3
const GONE := 0.9
const END := 1.25

var _prey: Node2D
var _spot := Vector2.ZERO
var _at := Vector2.ZERO
var _hooked := false
var _gone := false
var _tail := PackedVector2Array()
var _motes: Array[Dictionary] = []


func start() -> void:
	_prey = nearest(float(data.reach))
	if _prey and _prey.is_frozen():
		_prey = null
	if _prey:
		var side := signf(_prey.global_position.x - captain.global_position.x)
		if side:
			way = side
			captain.facing = side
	_spot = _prey.global_position if _prey else captain.global_position + Vector2(way * 160.0, 0)
	_at = captain.global_position - Vector2(0, 40)
	Effects.sound(&"spark")


func run() -> void:
	if _age < THROW:
		_at = hand()
		return
	var chest := _spot - Vector2(0, 36)
	if _age < HOOK:
		_at = hand().lerp(chest, (_age - THROW) / (HOOK - THROW))
	else:
		if not _hooked:
			_hooked = true
			if is_instance_valid(_prey):
				captain.rope_hit(_prey, data.small.damage, 0.0, 0.0, false)
			Effects.sound(&"heavy")
			Effects.shake = maxf(Effects.shake, 12.0)
		# Slow to lift, then off like a rocket.
		var s := pow(clampf((_age - HOOK) / (GONE - HOOK), 0.0, 1.0), 2.0)
		_at = chest + Vector2(way * 130.0 * s + sin(s * TAU * 2.0) * 26.0 * (1.0 - s), -250.0 * s)
		if is_instance_valid(_prey) and not _gone:
			_prey.velocity = Vector2.ZERO
			_prey.global_position = _at + Vector2(0, 36)
	if not _gone:
		_tail.insert(0, _at)
		_tail.resize(mini(_tail.size(), 16))
		_motes.append({at = _at + Vector2(randf_range(-14, 14), randf_range(-14, 14)), born = _age})
	if _age >= GONE and not _gone:
		_gone = true
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.damage, way * data.push, data.up, true)
			_prey.to_the_sky(way, data.cheer)
		Effects.ring(_at, 120.0, 0.4, shades[1])
		Effects.shake = maxf(Effects.shake, 18.0)
		Effects.sound(&"finisher")
	if _age >= END:
		queue_free()


func paint() -> void:
	if _age < THROW:
		var s := _age / THROW
		Shine.sparkle(self, _at, 40.0 * s, Color.WHITE, _age * 20.0)
		return
	for mote in _motes:
		var time: float = _age - float(mote.born)
		if time < 0.45:
			var k := 1.0 - time / 0.45
			Shine.sparkle(self, (mote.at as Vector2) + Vector2(0, time * 50.0), 9.0 * k, Color(1.0, 0.93, 0.6, k), time * 9.0)
	if not _gone:
		tail(_tail, 44.0)
		PowerUp.light(self, _at, Vector2.ONE * 70.0, Color(1.0, 0.85, 0.4, 0.7))
		var dir := (_tail[0] - _tail[1]) if _tail.size() > 1 else Vector2(way, 0)
		sai(_at, dir if dir.length() > 0.5 else Vector2(way, 0), 1.7)
		return
	var k := clampf(1.0 - (_age - GONE) / (END - GONE), 0.0, 1.0)
	var star := PackedVector2Array()
	for i in 10:
		star.append(_at + Vector2.from_angle(i * TAU / 10.0 - PI / 2.0 + _age * 3.0) * (60.0 + 40.0 * (1.0 - k)) * (1.0 if i % 2 == 0 else 0.42))
	draw_colored_polygon(star, Color(1.0, 0.85, 0.35, k))
	star.append(star[0])
	draw_polyline(star, Color(1, 1, 1, k), 4.0, true)
	Shine.sparkle(self, _at, 130.0 * k * k, Color(1, 1, 1, k), 0.1)
