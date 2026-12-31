class_name RopeWreck
extends WeaponPower
## Wrecking Ball: he ties them up, swings them over his head from one side to the other,
## smashing them into the floor, and lets go on the third swing.

const TIE := 0.14
const SWING := 0.3
const REST := 0.08
const HIGH := 150.0

var _prey: Node2D
var _side := 1.0
var _wide := 110.0
var _start := Vector2.ZERO
var _at := Vector2.ZERO
var _swing := 0
var _slammed := false
var _tail := PackedVector2Array()
var _let_go := -1.0


func start() -> void:
	_prey = nearest(float(data.reach))
	if _prey and _prey.is_frozen():
		_prey = null
	_side = way
	if _prey:
		var gap := _prey.global_position.x - captain.global_position.x
		_side = signf(gap) if gap else way
		_wide = clampf(absf(gap), 80.0, 140.0)
		_start = _prey.global_position
		captain.rope_hit(_prey, data.small.damage, 0.0, 120.0, false)
	else:
		_start = captain.global_position + Vector2(way * _wide, 0)
	_at = _start
	Effects.sound(&"slash")


func run() -> void:
	if _let_go >= 0.0:
		_at = _at.lerp(hand(), 0.25)
		if _age - _let_go > 0.22:
			queue_free()
		return
	var time := _age - TIE - _swing * (SWING + REST)
	if _age < TIE:
		_carry(_start)
		return
	var s := clampf(time / SWING, 0.0, 1.0)
	var turn := PI * s * s * (3.0 - 2.0 * s)
	var from := _side * (1.0 if _swing % 2 == 0 else -1.0)
	var feet := Effects.ground_under(captain.global_position - Vector2(0, 10))
	var spot := Vector2(feet.x + from * cos(turn) * _wide, feet.y - sin(turn) * HIGH)
	if _swing == 0:
		spot = spot.lerp(_start, clampf(1.0 - s * 3.0, 0.0, 1.0))
	_carry(spot)
	if _swing == 2 and s >= 0.55:
		_let_go = _age
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.damage, -from * data.push, data.up, true)
			_prey.into_the_wall(-from, false)
			Effects.number(_prey.global_position - Vector2(0, 100), data.cheer, shades[0])
		Effects.shake = maxf(Effects.shake, 16.0)
		Effects.sound(&"crack")
		return
	if s >= 1.0 and not _slammed:
		_slammed = true
		var floor_at := Effects.ground_under(spot - Vector2(0, 10))
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.small.damage * 2, 0.0, 0.0, false)
		Effects.quake(floor_at)
		Effects.slam(floor_at)
		Effects.shake = maxf(Effects.shake, 15.0)
	if time >= SWING + REST:
		_swing += 1
		_slammed = false


func _carry(spot: Vector2) -> void:
	_at = spot
	# Walls stop them; they are not dragged through.
	var room := captain.get_world_2d().direct_space_state
	var ray := PhysicsRayQueryParameters2D.create(Vector2(captain.global_position.x, spot.y - 30.0), spot + Vector2(signf(spot.x - captain.global_position.x) * 12.0, -30.0), 1)
	var wall := room.intersect_ray(ray)
	if wall:
		_at.x = wall.position.x - signf(spot.x - captain.global_position.x) * 14.0
	if is_instance_valid(_prey):
		_prey.velocity = Vector2.ZERO
		_prey.global_position = _at
	_tail.insert(0, _at - Vector2(0, 34))
	_tail.resize(mini(_tail.size(), 14))


func paint() -> void:
	var body := _at - Vector2(0, 34)
	if _let_go < 0.0:
		tail(_tail, 40.0)
		cord(hand(), body, 0.0, 2.0)
		if is_instance_valid(_prey):
			for i in 3:
				draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.2 * i - 0.2, Vector2(1.0, 0.34), 0.0, body + Vector2(0, -12 + i * 12)))
				draw_arc(Vector2.ZERO, 17.0, 0, TAU, 28, shades[1], 6.0, true)
				draw_arc(Vector2.ZERO, 17.0, 0, TAU, 28, Color.WHITE, 2.0, true)
			draw_set_transform_matrix(get_global_transform().affine_inverse())
		else:
			dart(body, Vector2(_side, 0), 1.6)
	else:
		cord(hand(), _at, 14.0, 4.0)
		dart(_at, hand() - _at, 1.0)
