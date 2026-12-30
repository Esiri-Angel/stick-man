class_name AxeAnvil
extends WeaponPower
## Anvil Drop: he clangs the axes together and a forge anvil the size of a car falls
## on the enemy, then bounces them out from under it.

const FALL := 0.42
const LAND := 0.72
const LIFT := 1.02
const END := 1.45
const HEIGHT := 340.0

var _prey: Node2D
var _floor := Vector2.ZERO
var _landed := false
var _popped := false


func start() -> void:
	_prey = grab()
	var x := _prey.global_position.x if _prey else captain.global_position.x + way * 130.0
	_floor = Effects.ground_under(Vector2(x, captain.global_position.y - 20.0))
	Effects.sound(&"crack")
	Effects.sound(&"spark")


func run() -> void:
	if is_instance_valid(_prey) and not _popped:
		# Too busy looking up to move.
		_prey.velocity = Vector2.ZERO
		_prey.global_position = _floor
	if _age >= LAND and not _landed:
		_landed = true
		for foe: Node2D in captain.foes():
			if absf(foe.global_position.x - _floor.x) < 70.0:
				captain.rope_hit(foe, data.small.damage * 2, 0.0, 0.0, false)
		Effects.number(_floor - Vector2(0, 130), data.cheer, shades[0])
		Effects.quake(_floor)
		Effects.slam(_floor)
		Effects.ring(_floor, 130.0, 0.35, shades[1])
		Effects.shake = maxf(Effects.shake, 22.0)
		Effects.sound(&"finisher")
		Effects.sound(&"crack")
	if _age >= LIFT and not _popped:
		_popped = true
		for foe: Node2D in captain.foes():
			if absf(foe.global_position.x - _floor.x) < 70.0:
				captain.rope_hit(foe, data.damage, way * data.push, data.up, true)
	if _age >= END:
		queue_free()


func paint() -> void:
	var drop := pow(clampf((_age - FALL) / (LAND - FALL), 0.0, 1.0), 2.0)
	var warn := clampf(_age / LAND, 0.0, 1.0)
	var lift := clampf((_age - LIFT) / (END - LIFT), 0.0, 1.0)
	if not _landed:
		# A shadow swelling on the floor.
		draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(1.0, 0.22), 0.0, _floor))
		draw_circle(Vector2.ZERO, 20.0 + 55.0 * warn, Color(0, 0, 0, 0.35), true, -1.0, true)
		draw_set_transform_matrix(get_global_transform().affine_inverse())
	if _age < FALL:
		return
	var y := -HEIGHT * (1.0 - drop) - 190.0 * (1.0 - pow(1.0 - lift, 2.0))
	var alpha := 1.0 - clampf((lift - 0.55) / 0.45, 0.0, 1.0)
	var at := _floor + Vector2(0, y)
	if not _landed:
		for x: float in [-52.0, -18.0, 22.0, 56.0]:
			draw_line(at + Vector2(x, -96), at + Vector2(x, -96 - 140.0 * drop), Color(1, 1, 1, 0.6), 4.0, true)
	var shape := PackedVector2Array()
	# Flat face and horn on top, narrow waist, wide foot.
	for point: Vector2 in [Vector2(-46, 0), Vector2(-46, -14), Vector2(-22, -24), Vector2(-20, -48), Vector2(-52, -58), Vector2(-92, -84), Vector2(-48, -92), Vector2(64, -92), Vector2(64, -62), Vector2(24, -52), Vector2(22, -24), Vector2(48, -14), Vector2(48, 0)]:
		shape.append(at + Vector2(point.x * way, point.y))
	draw_colored_polygon(shape, Color(0.36, 0.41, 0.52, alpha))
	var rim := shape.duplicate()
	rim.append(shape[0])
	draw_polyline(rim, Color(0.06, 0.06, 0.1, alpha), 5.0, true)
	draw_line(at + Vector2(-58 * way, -88), at + Vector2(60 * way, -88), Color(0.78, 0.83, 0.92, alpha), 6.0, true)
	draw_line(at + Vector2(-16 * way, -46), at + Vector2(-16 * way, -18), Color(0.55, 0.6, 0.7, alpha), 6.0, true)
	draw_line(at + Vector2(-40, -5), at + Vector2(42, -5), Color(shades[1], alpha), 6.0, true)
	PowerUp.light(self, at + Vector2(0, -6), Vector2(100, 36), Color(shades[1], 0.55 * alpha))
	if _landed:
		var k := clampf(1.0 - (_age - LAND) / 0.3, 0.0, 1.0)
		for i in 9:
			var out := Vector2.from_angle(PI + i * PI / 8.0)
			draw_line(_floor + out * (80.0 + 40.0 * (1.0 - k)), _floor + out * (110.0 + 90.0 * (1.0 - k)), Color(1.0, 0.9, 0.55, k), 8.0 * k, true)
