class_name RopeReel
extends WeaponPower
## Dragon's Tongue: the dart shoots across the room, bites, and drags them back to be launched.

const FLY := 0.12
const TAUT := 0.14
const REEL := 0.24
const HOME := 0.2

var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _at := Vector2.ZERO
var _prey: Node2D
var _bitten := false
var _launched := false
var _grab := Vector2.ZERO
var _tail := PackedVector2Array()


func start() -> void:
	_from = hand()
	_at = _from
	_prey = nearest(float(data.reach), true)
	_to = _prey.global_position - Vector2(0, 36) if _prey else _from + Vector2(way * 300.0, 0)
	Effects.sound(&"slash")


func run() -> void:
	var caught: bool = is_instance_valid(_prey) and not _prey.is_frozen()
	if _age < FLY:
		_at = _from.lerp(_to, _age / FLY)
	elif not _bitten:
		_bitten = true
		_at = _to
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.small.damage, 0.0, 120.0, false)
			_grab = _prey.global_position
			Effects.shake = maxf(Effects.shake, 9.0)
			Effects.ring(_to, 46.0, 0.25, shades[1])
	elif not _launched:
		var s := clampf((_age - FLY - TAUT) / REEL, 0.0, 1.0)
		if caught:
			var near := Vector2(captain.global_position.x + way * 46.0, captain.global_position.y - 14.0)
			_prey.velocity = Vector2.ZERO
			_prey.global_position = _grab.lerp(near, s * s) - Vector2(0, sin(PI * s) * 34.0)
			_at = _prey.global_position - Vector2(0, 34)
			if s > 0.0:
				Effects.streak(_at, Vector2(way * 420.0, 0))
		else:
			_at = _to.lerp(hand(), s)
		if s >= 1.0:
			_launched = true
			if is_instance_valid(_prey):
				captain.rope_hit(_prey, data.damage, way * data.push, data.up, true)
				_prey.into_the_wall(way, false)
				Effects.number(_prey.global_position - Vector2(0, 100), data.cheer, shades[0])
				Effects.quake(captain.global_position + Vector2(way * 40.0, 0))
				Effects.shake = maxf(Effects.shake, 16.0)
	else:
		_at = _at.lerp(hand(), 0.3)
	_tail.insert(0, _at)
	_tail.resize(mini(_tail.size(), 7))
	if _age >= FLY + TAUT + REEL + HOME:
		queue_free()


func paint() -> void:
	tail(_tail, 24.0)
	var pulling := _bitten and not _launched
	cord(hand(), _at, 0.0, 9.0 if _age < FLY + TAUT else 2.0)
	if pulling and is_instance_valid(_prey):
		# Coils of cord round them.
		for i in 3:
			draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(-0.2, Vector2(1.0, 0.34), 0.0, _at + Vector2(0, -12 + i * 12)))
			draw_arc(Vector2.ZERO, 17.0, 0, TAU, 28, shades[1], 6.0, true)
			draw_arc(Vector2.ZERO, 17.0, 0, TAU, 28, Color.WHITE, 2.0, true)
		draw_set_transform_matrix(get_global_transform().affine_inverse())
	else:
		dart(_at, Vector2(way, 0), 1.5)
