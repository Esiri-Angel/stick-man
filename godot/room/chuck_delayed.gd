class_name ChuckDelayed
extends WeaponPower
## Delayed Thunder: one lazy flick, and he turns his back. They freeze. Three, two, one,
## and every hit he never seemed to throw lands at once.

const FLICK := 0.02
const COUNT := [0.4, 0.66, 0.92]
const BURST := 1.18
const STEP := 0.035
const HITS := 8
const END := 1.95

var _prey: Node2D
var _spot := Vector2.ZERO
var _flicked := false
var _count := 0
var _landed := 0
var _stars: Array[Dictionary] = []


func start() -> void:
	_prey = nearest(float(data.reach))
	if _prey and _prey.is_frozen():
		_prey = null
	if _prey:
		var side := signf(_prey.global_position.x - captain.global_position.x)
		if side:
			way = side
			captain.facing = side
	_spot = _prey.global_position if _prey else captain.global_position + Vector2(way * 120.0, 0)


func run() -> void:
	if _age >= FLICK and not _flicked:
		_flicked = true
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.small.damage, 0.0, 0.0, false)
		Effects.number(_spot - Vector2(0, 84), "tap", Color.WHITE)
		Effects.sound(&"hit")
	if is_instance_valid(_prey) and _landed < HITS:
		# Stuck stiff, shivering harder as the count runs down.
		_prey.velocity = Vector2.ZERO
		_prey.global_position = _spot + Vector2(sin(_age * 90.0) * 1.6 * _count, 0)
	if _count < COUNT.size() and _age >= COUNT[_count]:
		Effects.number(_spot - Vector2(0, 92 + _count * 6), str(3 - _count) + "...", shades[1])
		Effects.sound(&"spark")
		_count += 1
	if _landed < HITS and _age >= BURST + _landed * STEP:
		_landed += 1
		var at := _spot + Vector2(randf_range(-28, 28), -34.0 + randf_range(-34, 30))
		_stars.append({at = at, born = _age, turn = randf() * TAU, size = 24.0 + _landed * 4.0})
		Effects.sound(&"heavy")
		Effects.shake = maxf(Effects.shake, 6.0 + _landed)
		if is_instance_valid(_prey):
			if _landed < HITS:
				captain.rope_hit(_prey, data.small.damage, 0.0, 0.0, false)
			else:
				captain.rope_hit(_prey, data.damage, way * data.push, data.up, true)
				_prey.to_the_sky(way, data.cheer)
				Effects.quake(Effects.ground_under(_spot - Vector2(0, 10)))
				Effects.shake = maxf(Effects.shake, 20.0)
				Effects.sound(&"finisher")
				Effects.sound(&"crack")
	if _age >= END:
		queue_free()


func paint() -> void:
	var middle := _spot - Vector2(0, 36)
	if _flicked and _landed < 1:
		# The clock ticking round them.
		var s := clampf((_age - COUNT[0]) / (BURST - COUNT[0]), 0.0, 1.0)
		draw_arc(middle, 52.0, 0, TAU, 48, Color(shades[2], 0.5), 7.0, true)
		draw_arc(middle, 52.0, -PI / 2.0, -PI / 2.0 + TAU * s, 48, Color.WHITE, 5.0, true)
	for star in _stars:
		var time: float = _age - float(star.born)
		var k := clampf(1.0 - time / 0.4, 0.0, 1.0)
		if k <= 0.0:
			continue
		var at: Vector2 = star.at
		var size: float = star.size
		var shape := PackedVector2Array()
		for i in 14:
			shape.append(at + Vector2.from_angle(float(star.turn) + i * TAU / 14.0) * size * (1.0 if i % 2 == 0 else 0.42) * (0.6 + 0.4 * k))
		draw_colored_polygon(shape, Color(shades[1], k))
		var rim := shape.duplicate()
		rim.append(shape[0])
		draw_polyline(rim, Color(1, 1, 1, k), 2.6, true)
		draw_circle(at, size * 0.28 * k, Color(1, 1, 1, k), true, -1.0, true)
