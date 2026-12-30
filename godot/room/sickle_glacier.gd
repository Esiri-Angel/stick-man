class_name SickleGlacier
extends WeaponPower
## Glacier Lift: he stabs the floor, a pillar of ice shoulders up under them and keeps
## going, then he yanks the chain and the whole thing bursts.

const RISE := 0.2
const TOP := 0.68
const BREAK := 0.92
const END := 1.35
const HEIGHT := 162.0

var _prey: Node2D
var _floor := Vector2.ZERO
var _broken := false
var _next := 0.0


func start() -> void:
	_prey = grab()
	var x := _prey.global_position.x if _prey else captain.global_position.x + way * 130.0
	_floor = Effects.ground_under(Vector2(x, captain.global_position.y - 20.0))
	Effects.sound(&"crack")
	Effects.shake = maxf(Effects.shake, 8.0)


func _tall() -> float:
	var s := clampf((_age - RISE) / (TOP - RISE), 0.0, 1.0)
	return HEIGHT * (1.0 - pow(1.0 - s, 2.0))


func run() -> void:
	if is_instance_valid(_prey) and not _broken:
		_prey.velocity = Vector2.ZERO
		_prey.global_position = _floor - Vector2(0, _tall())
	if _age >= _next and _age > RISE and _age < TOP:
		_next = _age + 0.08
		Effects.ice_chips(_floor - Vector2(30, 6), -1.0, 5)
		Effects.ice_chips(_floor + Vector2(30, -6), 1.0, 5)
		Effects.shake = maxf(Effects.shake, 7.0)
		Effects.sound(&"crack")
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.small.damage / 2, 0.0, 0.0, false)
	if _age >= BREAK and not _broken:
		_broken = true
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.damage, way * data.push, data.up, true)
			Effects.number(_prey.global_position - Vector2(0, 90), data.cheer, shades[1])
		for i in 4:
			Effects.shatter(_floor - Vector2(0, 24 + i * 48.0))
		Effects.quake(_floor)
		Effects.shake = maxf(Effects.shake, 20.0)
		Effects.sound(&"finisher")
	if _age >= END:
		queue_free()


func paint() -> void:
	var tall := _tall()
	if not _broken:
		cord(hand(), _floor - Vector2(way * 30.0, 6), 8.0)
	if _broken or tall < 4.0:
		var k := clampf(1.0 - (_age - BREAK) / 0.3, 0.0, 1.0)
		if _broken and k > 0.0:
			Shine.sparkle(self, _floor - Vector2(0, HEIGHT), 100.0 * k, Color(1, 1, 1, k), 0.3)
		return
	PowerUp.light(self, _floor - Vector2(0, tall / 2.0), Vector2(100, tall * 0.7 + 30.0), Color(shades[1], 0.4))
	# Side spikes, then the pillar with its flat top.
	for side: float in [-1.0, 1.0]:
		var spike := PackedVector2Array([_floor + Vector2(side * 30, 0), _floor + Vector2(side * 66, -tall * 0.42), _floor + Vector2(side * 56, 0)])
		draw_colored_polygon(spike, Color(shades[2], 0.9))
		draw_line(spike[0], spike[1], Color.WHITE, 2.6, true)
	var shape := PackedVector2Array([_floor + Vector2(-46, 0), _floor + Vector2(-32, -tall * 0.5), _floor + Vector2(-38, -tall), _floor + Vector2(38, -tall), _floor + Vector2(30, -tall * 0.55), _floor + Vector2(46, 0)])
	draw_colored_polygon(shape, Color(shades[1], 0.85))
	var rim := shape.duplicate()
	rim.append(shape[0])
	draw_polyline(rim, Color.WHITE, 4.0, true)
	draw_line(_floor + Vector2(-24, -8), _floor + Vector2(-18, -tall * 0.5), Color(1, 1, 1, 0.9), 8.0, true)
	draw_line(_floor + Vector2(-18, -tall * 0.5), _floor + Vector2(-26, -tall + 8.0), Color(1, 1, 1, 0.9), 8.0, true)
	draw_line(_floor + Vector2(20, -10), _floor + Vector2(12, -tall * 0.7), Color(shades[2], 0.9), 4.0, true)
