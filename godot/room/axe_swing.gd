class_name AxeSwing
extends WeaponPower
## Giant Swing: he catches them between the axe heads, whirls them round and round,
## faster each time, and lets go.

const HOOK := 0.14
const RELEASE := 1.34
const END := 1.7
const TURNS := 3.0

var _prey: Node2D
var _from := Vector2.ZERO
var _middle := Vector2.ZERO
var _hooked := false
var _gone := false
var _round := 0
var _tail := PackedVector2Array()


func start() -> void:
	_prey = grab()
	_middle = captain.global_position
	_from = _prey.global_position if _prey else _middle + Vector2(way * 70.0, 0)
	Effects.sound(&"whoosh")


## Where they are on the circle, flattened to look round him.
func _spot(s: float) -> Vector2:
	var angle := s * s * TURNS * TAU
	var lift := 34.0 * sin(minf(1.0, s * 2.0) * PI / 2.0)
	return _middle + Vector2(cos(angle) * way * 74.0, sin(angle) * 18.0 - lift)


func run() -> void:
	captain.velocity = Vector2.ZERO
	if _age >= HOOK and not _gone:
		var s := clampf((_age - HOOK) / (RELEASE - HOOK), 0.0, 1.0)
		var at := _from.lerp(_spot(s), clampf((_age - HOOK) / 0.12, 0.0, 1.0))
		if is_instance_valid(_prey):
			if not _hooked:
				_hooked = true
				captain.rope_hit(_prey, data.small.damage, 0.0, 0.0, false)
			_prey.velocity = Vector2.ZERO
			_prey.global_position = at
		_tail.insert(0, at - Vector2(0, 36))
		_tail.resize(mini(_tail.size(), 12))
		var done := int(s * s * TURNS)
		if done > _round and _round < 2:
			_round += 1
			if is_instance_valid(_prey):
				captain.rope_hit(_prey, data.small.damage, 0.0, 0.0, false)
			Effects.number(_middle - Vector2(0, 100 + _round * 8), str(_round) + "!", shades[1])
			Effects.sound(&"whoosh")
			Effects.kick_dust(_middle, 2.5, 8)
			Effects.kick_dust(_middle, -2.5, 8)
			Effects.shake = maxf(Effects.shake, 6.0 + _round * 4.0)
	if _age >= RELEASE and not _gone:
		_gone = true
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.damage, way * data.push, data.up, true)
			_prey.to_the_sky(way, data.cheer)
		Effects.ring(_middle - Vector2(0, 36), 130.0, 0.4, shades[1])
		Effects.shake = maxf(Effects.shake, 20.0)
		Effects.sound(&"finisher")
	if _age >= END:
		queue_free()


func paint() -> void:
	var fade := 1.0 - clampf((_age - RELEASE) / 0.25, 0.0, 1.0)
	var s := clampf((_age - HOOK) / (RELEASE - HOOK), 0.0, 1.0)
	if not _gone:
		tail(_tail, 50.0 * s + 12.0)
	if fade <= 0.0 or _age < HOOK:
		return
	# A whirlwind building round his feet.
	draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(1.0, 0.24), 0.0, _middle - Vector2(0, 4)))
	for i in 4:
		var turn := _age * (9.0 + i * 2.0) * (0.4 + s)
		var wide := (48.0 + i * 24.0) * (0.5 + 0.5 * s) * (1.0 + (1.0 - fade))
		draw_arc(Vector2.ZERO, wide, turn, turn + 2.6, 30, Color(shades[1], 0.8 * fade * s), 12.0, true)
		draw_arc(Vector2.ZERO, wide, turn + 0.8, turn + 2.6, 24, Color(1, 1, 1, 0.9 * fade * s), 4.0, true)
	draw_set_transform_matrix(get_global_transform().affine_inverse())
