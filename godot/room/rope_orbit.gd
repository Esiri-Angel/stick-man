class_name RopeOrbit
extends WeaponPower
## Star Orbit: the dart circles him faster and wider, a ring of comet light, then launches everyone.

const SPIN := 1.0
const HOME := 0.22

var _angle := PI
var _radius := 40.0
var _tail := PackedVector2Array()
var _next := 0.2
var _burst := false
var _at := Vector2.ZERO


func start() -> void:
	_at = hand()


func run() -> void:
	var middle := captain.global_position - Vector2(0, 38)
	var k := minf(1.0, _age / SPIN)
	_radius = lerpf(45.0, float(data.reach), k)
	# Several small steps each tick keep the circle round however fast it goes.
	for i in 4:
		if _burst:
			break
		_angle += way * lerpf(9.0, 30.0, k) / 240.0
		_at = middle + Vector2(cos(_angle) * _radius, sin(_angle) * _radius * 0.36)
		_tail.insert(0, _at)
	if _burst:
		_at = _at.lerp(hand(), clampf((_age - SPIN) / HOME, 0.0, 1.0))
		_tail.insert(0, _at)
	_tail.resize(mini(_tail.size(), 30))
	if _age >= _next and _age < SPIN:
		_next += 0.14
		Effects.sound(&"whoosh")
		for foe: Node2D in captain.foes():
			if _inside(foe):
				var inward := signf(captain.global_position.x - foe.global_position.x)
				captain.rope_hit(foe, data.small.damage, inward * 40.0, 130.0, false)
	if _age >= SPIN and not _burst:
		_burst = true
		for foe: Node2D in captain.foes():
			if _inside(foe):
				var away := signf(foe.global_position.x - captain.global_position.x)
				captain.rope_hit(foe, data.damage, away * data.push, data.up, true)
				Effects.number(foe.global_position - Vector2(0, 100), data.cheer, shades[0])
		Effects.shake = maxf(Effects.shake, 16.0)
		Effects.sound(&"crack")
		for i in 3:
			Effects.ring(middle, _radius * (0.7 + 0.3 * i), 0.3 + 0.08 * i, shades[1], true)
	if _age >= SPIN + HOME:
		queue_free()


func _inside(foe: Node2D) -> bool:
	var gap: Vector2 = foe.global_position - captain.global_position
	return absf(gap.x) <= _radius + 20.0 and absf(gap.y) <= float(data.high)


func paint() -> void:
	var middle := captain.global_position - Vector2(0, 38)
	var fade := clampf(1.0 - (_age - SPIN) / HOME, 0.0, 1.0)
	draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(1.0, 0.36), 0.0, middle))
	draw_circle(Vector2.ZERO, _radius, Color(shades[2], 0.14 * fade), true, -1.0, true)
	draw_arc(Vector2.ZERO, _radius, 0, TAU, 64, Color(shades[1], 0.45 * fade), 3.0, true)
	draw_set_transform_matrix(get_global_transform().affine_inverse())
	tail(_tail, 30.0)
	cord(hand(), _at, 0.0)
	dart(_at, (_tail[0] - _tail[mini(2, _tail.size() - 1)]) if _tail.size() > 2 else Vector2.RIGHT, 1.4)
