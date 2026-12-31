class_name MaulFault
extends WeaponPower
## Magma Fault: a crack races along the floor from his slam, fire stands up out of it,
## and whoever it catches is blasted across the room into the wall.

const STEP := 58.0
const EACH := 0.06
const HOLD := 0.34

var _floor := Vector2.ZERO
var _vents: Array[Dictionary] = []
var _hit: Array[Node2D] = []


func start() -> void:
	_floor = Effects.ground_under(captain.global_position + Vector2(way * 26.0, -20))
	for i in range(int(float(data.reach) / STEP)):
		var at := _floor + Vector2(way * i * STEP, 0)
		if i > 0 and captain._wall_between(_floor, at):
			break
		_vents.append({at = at, when = i * EACH, size = 0.75 + i * 0.075, up = false})
	Effects.quake(_floor)
	Effects.sound(&"finisher")
	Effects.shake = maxf(Effects.shake, 14.0)


func run() -> void:
	for vent in _vents:
		if vent.up or _age < vent.when:
			continue
		vent.up = true
		var at: Vector2 = vent.at
		Effects.kick_dust(at, way, 6)
		Effects.shake = maxf(Effects.shake, 7.0)
		for foe: Node2D in captain.foes():
			if foe in _hit or absf(foe.global_position.x - at.x) > STEP * 0.62 or at.y - foe.global_position.y > float(data.high):
				continue
			_hit.append(foe)
			captain.rope_hit(foe, data.damage, way * data.push, data.up, true)
			foe.into_the_wall(way)
			Effects.number(foe.global_position - Vector2(0, 100), data.cheer, shades[0])
	if _age > _vents.size() * EACH + HOLD + 0.45:
		queue_free()


func paint() -> void:
	var last := _vents.size() * EACH + HOLD + 0.45
	var cool := clampf((last - _age) / 0.3, 0.0, 1.0)
	var crack := PackedVector2Array([_floor + Vector2(-way * 12, -2)])
	for i in _vents.size():
		if _age < float(_vents[i].when):
			break
		var at: Vector2 = _vents[i].at
		crack.append(at + Vector2(way * STEP * 0.35, -6 if i % 2 else 1))
		crack.append(at + Vector2(way * STEP * 0.7, 2 if i % 2 else -7))
	if crack.size() > 1:
		draw_polyline(crack, Color(0.08, 0.03, 0.05, cool), 15.0, true)
		draw_polyline(crack, Color(shades[2], cool), 8.0, true)
		draw_polyline(crack, Color(shades[0], cool), 3.0, true)
	for vent in _vents:
		var time: float = _age - float(vent.when)
		if time < 0.0 or time > HOLD:
			continue
		var at: Vector2 = vent.at
		var size: float = vent.size
		var k := 1.0 - time / HOLD
		var tall := 150.0 * size * minf(1.0, time / 0.07) * (0.55 + 0.45 * k)
		PowerUp.light(self, at, Vector2(54, 30) * size, Color(shades[1], 0.7 * k))
		for layer: Array in [[24.0, shades[2], 1.0], [16.0, shades[1], 0.82], [7.0, shades[0], 0.6]]:
			var half: float = float(layer[0]) * size * sqrt(k)
			var high: float = tall * float(layer[2])
			if half < 1.0 or high < 4.0:
				continue
			var sway := sin(_age * 34.0 + at.x) * 6.0
			var shade: Color = layer[1]
			shade.a = minf(1.0, k * 2.2)
			draw_colored_polygon(PackedVector2Array([at + Vector2(-half, 0), at + Vector2(-half * 0.85 + sway, -high * 0.45), at + Vector2(sway * 1.6, -high), at + Vector2(half * 0.85 + sway, -high * 0.5), at + Vector2(half, 0)]), shade)
