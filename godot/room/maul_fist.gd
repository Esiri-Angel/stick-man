class_name MaulFist
extends WeaponPower
## Stone Colossus: a giant arm of molten rock climbs out of the floor and uppercuts them
## high into the air, to come crashing back down.

const PUNCH := 0.34
const END := 1.25

var _floor := Vector2.ZERO
var _punched := false


func start() -> void:
	var prey := nearest(float(data.reach))
	var x := prey.global_position.x if prey else captain.global_position.x + way * 120.0
	_floor = Effects.ground_under(Vector2(x, captain.global_position.y - 20.0))
	Effects.quake(_floor)
	Effects.sound(&"heavy")
	Effects.shake = maxf(Effects.shake, 12.0)
	for foe: Node2D in captain.foes():
		if _over(foe):
			captain.rope_hit(foe, data.small.damage, 0.0, 130.0, false)


func run() -> void:
	if _age >= PUNCH and not _punched:
		_punched = true
		for foe: Node2D in captain.foes():
			if _over(foe):
				captain.rope_hit(foe, data.damage, way * data.push, data.up, true)
				Effects.number(foe.global_position - Vector2(0, 100), data.cheer, shades[0])
		Effects.quake(_floor)
		Effects.shake = maxf(Effects.shake, 20.0)
		Effects.sound(&"finisher")
		Effects.ring(_floor - Vector2(0, 120), 90.0, 0.35, shades[1])
		Effects.ring(_floor - Vector2(0, 120), 55.0, 0.3, shades[0])
	if _age >= END:
		queue_free()


func _over(foe: Node2D) -> bool:
	return absf(foe.global_position.x - _floor.x) < 70.0 and _floor.y - foe.global_position.y < float(data.high)


func paint() -> void:
	# It gathers itself low, then drives straight up.
	var peek := 30.0 * minf(1.0, _age / 0.18)
	var drive := 1.0 - pow(1.0 - clampf((_age - PUNCH + 0.07) / 0.1, 0.0, 1.0), 3.0)
	var sink := clampf((_age - (END - 0.3)) / 0.3, 0.0, 1.0)
	var tall := lerpf(peek, 132.0, drive) * (1.0 - sink)
	var open := minf(1.0, _age / 0.1) * (1.0 - sink)
	draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(1.0, 0.22), 0.0, _floor))
	draw_circle(Vector2.ZERO, 66.0 * open, Color(shades[2], 0.85 * open), true, -1.0, true)
	draw_circle(Vector2.ZERO, 40.0 * open, Color(shades[0], open), true, -1.0, true)
	draw_set_transform_matrix(get_global_transform().affine_inverse())
	if tall < 6.0:
		return
	var head := _floor - Vector2(0, tall)
	PowerUp.light(self, head, Vector2(84, 84), Color(shades[1], 0.55 * (1.0 - sink)))
	# Forearm in three blocks, each a little wider.
	var y := 0.0
	for i in 3:
		var high := tall / 3.0
		var low := 19.0 + i * 4.0
		var block := PackedVector2Array([_floor + Vector2(-low, -y), _floor + Vector2(-low - 7, -y - high * 0.6), _floor + Vector2(-low - 1, -y - high), _floor + Vector2(low + 1, -y - high), _floor + Vector2(low + 7, -y - high * 0.5), _floor + Vector2(low, -y)])
		_stone(block)
		y += high
	var fist := PackedVector2Array()
	for point: Vector2 in [Vector2(-32, 8), Vector2(-42, -16), Vector2(-36, -40), Vector2(-22, -46), Vector2(-14, -40), Vector2(-4, -50), Vector2(10, -42), Vector2(20, -48), Vector2(34, -36), Vector2(42, -14), Vector2(32, 8)]:
		fist.append(head + Vector2(point.x * way, point.y))
	_stone(fist)
	# Knuckle lines and the thumb.
	for x: float in [-14.0, 3.0, 20.0]:
		draw_line(head + Vector2(x * way, -40), head + Vector2(x * way, -20), Color("12090f"), 4.0, true)
		draw_line(head + Vector2(x * way, -40), head + Vector2(x * way, -20), shades[1], 1.6, true)
	_stone(PackedVector2Array([head + Vector2(-40 * way, -14), head + Vector2(-6 * way, -18), head + Vector2(6 * way, -6), head + Vector2(-8 * way, 4), head + Vector2(-34 * way, 2)]))


## A lump of black rock with fire in its cracks.
func _stone(shape: PackedVector2Array) -> void:
	draw_colored_polygon(shape, Color("3a2730"))
	var rim := shape.duplicate()
	rim.append(shape[0])
	draw_polyline(rim, shades[2], 6.0, true)
	draw_polyline(rim, shades[0], 1.8, true)
