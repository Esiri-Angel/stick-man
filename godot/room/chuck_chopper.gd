class_name ChuckChopper
extends WeaponPower
## Sky Chopper: he whirls them overhead like rotor blades, takes off with the enemy
## dangling in the wind below, and slams them both down, bouncing them back up to be hit again.

const UP := 0.55
const HANG := 0.9
const LAND := 1.04
const END := 1.45
const HEIGHT := 150.0

var _prey: Node2D
var _floor := Vector2.ZERO
var _next := 0.12
var _landed := false


func start() -> void:
	_prey = nearest(float(data.reach))
	if _prey and _prey.is_frozen():
		_prey = null
	_floor = Effects.ground_under(captain.global_position - Vector2(0, 10))
	if _prey:
		var side := signf(_prey.global_position.x - _floor.x)
		if side:
			way = side
			captain.facing = side
		# Over to where they stand, if no wall is in the way.
		if not captain._wall_between(_floor, _prey.global_position):
			_floor.x = _prey.global_position.x - way * 20.0
	Effects.sound(&"whoosh")


func run() -> void:
	if not _landed:
		var rise := 1.0 - pow(1.0 - clampf(_age / UP, 0.0, 1.0), 2.0)
		var drop := pow(clampf((_age - HANG) / (LAND - HANG), 0.0, 1.0), 2.0)
		var spot := Vector2(lerpf(captain.global_position.x, _floor.x, 0.18), _floor.y - HEIGHT * rise * (1.0 - drop))
		captain.global_position = spot
		captain.velocity = Vector2.ZERO
		if is_instance_valid(_prey):
			var under := Vector2(spot.x + way * 24.0 + sin(_age * 14.0) * 18.0 * (1.0 - drop), lerpf(_floor.y, spot.y + 66.0, clampf(rise * 1.3 - 0.3, 0.0, 1.0)))
			under.y = minf(_floor.y, lerpf(under.y, _floor.y, drop))
			_prey.velocity = Vector2.ZERO
			_prey.global_position = under
	if _age >= _next and _age < HANG:
		_next += 0.13
		Effects.sound(&"whoosh")
		Effects.kick_dust(_floor, 2.0, 4)
		Effects.kick_dust(_floor, -2.0, 4)
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.small.damage, 0.0, 120.0, false)
	if _age >= LAND and not _landed:
		_landed = true
		for foe: Node2D in captain.foes():
			if foe == _prey or absf(foe.global_position.x - _floor.x) < float(data.blast):
				var away := signf(foe.global_position.x - _floor.x)
				captain.rope_hit(foe, data.damage, (away if away else way) * data.push, data.up, true)
				Effects.number(foe.global_position - Vector2(0, 100), data.cheer, shades[1])
		Effects.quake(_floor)
		Effects.slam(_floor)
		Effects.shake = maxf(Effects.shake, 20.0)
		Effects.sound(&"finisher")
		Effects.ring(_floor, 110.0, 0.35, shades[1])
	if _age >= END:
		queue_free()


func paint() -> void:
	var head := captain.global_position + Vector2(0, -86)
	if not _landed:
		var spin := clampf(_age / 0.2, 0.0, 1.0)
		var turn := _age * 38.0
		draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(1.0, 0.26), 0.0, head))
		draw_circle(Vector2.ZERO, 84.0 * spin, Color(shades[1], 0.22), true, -1.0, true)
		for i in 4:
			var a := turn + i * PI / 2.0
			draw_arc(Vector2.ZERO, 78.0 * spin, a, a + 1.2, 18, Color(shades[1], 0.9), 15.0, true)
			draw_arc(Vector2.ZERO, 78.0 * spin, a + 0.3, a + 1.2, 14, Color(1, 1, 1, 0.95), 5.0, true)
			draw_line(Vector2.ZERO, Vector2.from_angle(a + 1.2) * 74.0 * spin, Color(1, 1, 1, 0.5), 3.0, true)
		draw_set_transform_matrix(get_global_transform().affine_inverse())
		# Wind rushing down.
		for i in 6:
			var fall := fposmod(_age * 3.0 + i * 0.37, 1.0)
			var x := (i - 2.5) * 24.0
			draw_line(head + Vector2(x, 16.0 + fall * 80.0), head + Vector2(x * 1.25, 40.0 + fall * 80.0), Color(1, 1, 1, 0.5 * (1.0 - fall) * spin), 2.4, true)
		return
	var time := _age - LAND
	var k := clampf(1.0 - time / (END - LAND), 0.0, 1.0)
	var wide := 40.0 + 190.0 * (1.0 - pow(k, 2.0))
	for side: float in [-1.0, 1.0]:
		draw_colored_polygon(PackedVector2Array([_floor + Vector2(side * wide, 0), _floor + Vector2(side * wide * 0.55, -52.0 * k), _floor + Vector2(side * wide * 0.3, 0)]), Color(shades[1], k))
		draw_colored_polygon(PackedVector2Array([_floor + Vector2(side * wide * 0.85, 0), _floor + Vector2(side * wide * 0.55, -30.0 * k), _floor + Vector2(side * wide * 0.4, 0)]), Color(1, 1, 1, k))
