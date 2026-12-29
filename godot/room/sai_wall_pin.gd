class_name SaiWallPin
extends WeaponPower
## Wall Pin: a thrown sai picks the enemy up and nails them to the wall. He dashes
## over and boots them loose, and they come flying back.

const THROW := 0.1
const SPEED := 1700.0
const DASH := 0.72
const KICK := 0.9
const END := 1.35

var _prey: Node2D
var _from := Vector2.ZERO
var _pin := Vector2.ZERO
var _travel := 0.2
var _pinned := false
var _kicked := false
var _home := 0.0


func start() -> void:
	_prey = nearest(float(data.reach))
	if _prey and _prey.is_frozen():
		_prey = null
	if _prey:
		var side := signf(_prey.global_position.x - captain.global_position.x)
		if side:
			way = side
			captain.facing = side
	var chest := captain.global_position - Vector2(0, 40)
	var wall := chest.x + way * 270.0
	var hit := captain.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(chest, Vector2(wall, chest.y), 1))
	if hit:
		wall = hit.position.x
	_from = _prey.global_position if _prey else chest + Vector2(way * 60.0, 40.0)
	_pin = Vector2(wall - way * 14.0, Effects.ground_under(chest).y - 46.0)
	if (_pin.x - _from.x) * way < 0.0:
		_pin.x = _from.x
	_travel = maxf(0.08, absf(_pin.x - _from.x) / SPEED)


func run() -> void:
	var s := clampf((_age - THROW) / _travel, 0.0, 1.0)
	if is_instance_valid(_prey) and not _kicked and _age >= THROW:
		_prey.velocity = Vector2.ZERO
		_prey.global_position = _from.lerp(_pin, s)
	if s >= 1.0 and not _pinned:
		_pinned = true
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.small.damage * 2, 0.0, 0.0, false)
			Effects.number(_pin - Vector2(0, 66), data.cheer, shades[1])
		Effects.wall_crash(_pin + Vector2(way * 10.0, -26), way)
	if _age >= DASH and _age < KICK:
		if _home == 0.0:
			_home = captain.global_position.x
		var to := _pin.x - way * 44.0
		if (to - _home) * way > 0.0:
			captain.global_position.x = lerpf(_home, to, clampf((_age - DASH) / 0.14, 0.0, 1.0))
			captain._ghost(shades[1], 0.3, 0.16)
	if _age >= KICK and not _kicked:
		_kicked = true
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.damage, -way * data.push, data.up, true)
		Effects.shake = maxf(Effects.shake, 16.0)
		Effects.sound(&"finisher")
	if _age >= END:
		queue_free()


func paint() -> void:
	var dir := Vector2(way, 0)
	var s := clampf((_age - THROW) / _travel, 0.0, 1.0)
	var at := (_from.lerp(_pin, s) - Vector2(0, 36)) if _age >= THROW else hand().lerp(_from - Vector2(0, 36), _age / THROW)
	if not _pinned:
		for i in 3:
			var y := Vector2(0, (i - 1) * 11.0)
			draw_line(at - dir * 130.0 + y, at + y, Color(shades[1], 0.55), 6.0, true)
			draw_line(at - dir * 80.0 + y, at + y, Color(1, 1, 1, 0.8), 2.0, true)
		sai(at + dir * 8.0, dir, 1.7)
		return
	var fade := 1.0 - clampf((_age - KICK) / 0.3, 0.0, 1.0)
	var spot := _pin - Vector2(0, 36)
	# The cracked wall and the sai holding them to it.
	for i in 7:
		var out := Vector2.from_angle(PI / 2.0 + way * (PI / 2.0 + (i - 3) * 0.42))
		var bend := spot + Vector2(way * 16.0, 0) + out * 30.0 + out.orthogonal() * (8.0 if i % 2 else -8.0)
		draw_polyline(PackedVector2Array([spot + Vector2(way * 16.0, 0), bend, bend + out * 26.0]), Color(1, 1, 1, 0.8 * fade), 2.6, true)
	for y: float in [-20.0, 22.0]:
		sai(spot + Vector2(way * 6.0, y), Vector2(way, -y * 0.012), 1.5, fade)
