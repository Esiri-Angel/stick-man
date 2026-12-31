class_name StaffBell
extends WeaponPower
## Temple Bell: a great bell drops out of the sky over the enemy. He rings it three times
## from where he stands, and then it bursts.

const LAND := 0.18
const RINGS := [0.35, 0.58, 0.81]
const BURST := 1.1

var _floor := Vector2.ZERO
var _prey: Node2D
var _landed := false
var _rung := 0
var _burst := false
var _shake := 0.0
var _shards: Array[Dictionary] = []


func start() -> void:
	_prey = nearest(float(data.reach))
	if _prey and _prey.is_frozen():
		_prey = null
	var x := _prey.global_position.x if _prey else captain.global_position.x + way * 130.0
	_floor = Effects.ground_under(Vector2(x, captain.global_position.y - 30.0))
	Effects.sound(&"whoosh")


func run() -> void:
	_shake = maxf(0.0, _shake - 0.04)
	if _age >= LAND and not _landed:
		_landed = true
		Effects.quake(_floor)
		Effects.slam(_floor)
		Effects.shake = maxf(Effects.shake, 14.0)
		Effects.sound(&"heavy")
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.small.damage, 0.0, 0.0, false)
	if _landed and not _burst and is_instance_valid(_prey):
		# Trapped inside.
		_prey.velocity = Vector2.ZERO
		_prey.global_position = _floor + Vector2(sin(_age * 70.0) * 7.0 * _shake, 0)
	if _rung < RINGS.size() and _age >= RINGS[_rung]:
		_rung += 1
		_shake = 1.0
		var middle := _floor - Vector2(0, 46)
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.small.damage, 0.0, 0.0, false)
		for i in 3:
			Effects.ring(middle, 70.0 + i * 36.0 + _rung * 10.0, 0.3 + i * 0.08, shades[1] if i else Color.WHITE)
		Effects.number(middle - Vector2(0, 70 + _rung * 8), "BONG" + "!".repeat(_rung), shades[1])
		Effects.shake = maxf(Effects.shake, 8.0 + _rung * 3.0)
		Effects.sound(&"finisher")
	if _age >= BURST and not _burst:
		_burst = true
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.damage, way * data.push, data.up, true)
			_prey.into_the_wall(way, false)
			Effects.number(_prey.global_position - Vector2(0, 100), data.cheer, shades[0])
		for i in 16:
			var out := Vector2.from_angle(randf() * TAU)
			_shards.append({at = _floor - Vector2(0, 46) + out * 24.0, speed = out * randf_range(220, 460) - Vector2(0, 120), turn = randf() * TAU, size = randf_range(8, 17)})
		Effects.shake = maxf(Effects.shake, 18.0)
		Effects.sound(&"crack")
		Effects.quake(_floor)
	for shard in _shards:
		shard.speed += Vector2(0, 900.0 / 60.0)
		shard.at += shard.speed / 60.0
		shard.turn += 0.2
	if _age > BURST + 0.5:
		queue_free()


func paint() -> void:
	var gold := Color("ffd76a")
	if _burst:
		var fade := clampf(1.0 - (_age - BURST) / 0.5, 0.0, 1.0)
		for shard in _shards:
			var at: Vector2 = shard.at
			var size: float = shard.size
			var turn: float = shard.turn
			draw_colored_polygon(PackedVector2Array([at + Vector2.from_angle(turn) * size, at + Vector2.from_angle(turn + 2.2) * size * 0.8, at + Vector2.from_angle(turn + 4.1) * size * 0.6]), Color(gold, fade))
		return
	var drop := clampf(_age / LAND, 0.0, 1.0)
	var at := _floor - Vector2(0, 320.0 * (1.0 - drop * drop))
	var swing := sin(_age * 46.0) * 0.09 * _shake
	draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(swing, at))
	var outline := PackedVector2Array()
	for point: Vector2 in [Vector2(-52, 0), Vector2(-44, -14), Vector2(-38, -54), Vector2(-28, -80), Vector2(-10, -90), Vector2(10, -90), Vector2(28, -80), Vector2(38, -54), Vector2(44, -14), Vector2(52, 0)]:
		outline.append(point)
	PowerUp.light(self, Vector2(0, -44), Vector2(84, 76), Color(shades[1], 0.35 + 0.4 * _shake))
	# Nearly solid, so the one inside can just be seen rattling about.
	draw_colored_polygon(outline, Color(0.8, 0.6, 0.22, 0.8))
	draw_colored_polygon(PackedVector2Array([Vector2(8, -88), Vector2(28, -80), Vector2(38, -54), Vector2(44, -14), Vector2(52, 0), Vector2(24, 0), Vector2(20, -50)]), Color(0.45, 0.27, 0.1, 0.45))
	draw_polyline(outline, Color("2a1608"), 3.4, true)
	draw_line(Vector2(-52, 0), Vector2(52, 0), gold.lightened(0.4), 6.0, true)
	for y: float in [-14.0, -62.0]:
		var half := 44.0 if y > -30.0 else 35.0
		draw_line(Vector2(-half, y), Vector2(half, y), Color("2a1608"), 5.0, true)
		draw_line(Vector2(-half, y), Vector2(half, y), gold, 2.4, true)
	draw_line(Vector2(-26, -20), Vector2(-20, -74), Color(1, 1, 1, 0.65), 7.0, true)
	draw_arc(Vector2(0, -94), 10.0, 0, TAU, 20, Color("2a1608"), 8.0, true)
	draw_arc(Vector2(0, -94), 10.0, 0, TAU, 20, gold, 4.0, true)
	# The mark that glows brighter with every ring.
	var bright := 0.35 + 0.22 * _rung
	draw_circle(Vector2(0, -40), 13.0, Color(shades[0], bright), true, -1.0, true)
	draw_arc(Vector2(0, -40), 18.0, _age * 5.0, _age * 5.0 + 4.6, 24, Color(1, 1, 1, bright), 2.6, true)
	draw_set_transform_matrix(get_global_transform().affine_inverse())
	# His blows cross the room to strike it.
	for time: float in RINGS:
		var s := (_age - time + 0.08) / 0.08
		if s < 0.0 or s > 1.0:
			continue
		var from := hand()
		var spot := from.lerp(_floor - Vector2(0, 46), s)
		var angle := (_floor - Vector2(0, 46) - from).angle()
		draw_arc(spot, 24.0, angle - 1.2, angle + 1.2, 20, Color(shades[1], 0.8), 11.0, true)
		draw_arc(spot, 24.0, angle - 1.0, angle + 1.0, 20, Color.WHITE, 4.0, true)
