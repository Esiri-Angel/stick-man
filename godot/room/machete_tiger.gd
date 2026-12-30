class_name MacheteTiger
extends WeaponPower
## Tiger Pounce: a tiger of fire leaps off his blades, lands on the enemy and rakes
## them three times before it bursts.

const LEAP := 0.16
const LAND := 0.48
const RAKES := [0.56, 0.7, 0.84]
const BURST := 1.02
const END := 1.4

var _prey: Node2D
var _from := Vector2.ZERO
var _spot := Vector2.ZERO
var _raked := 0
var _done := false
var _marks: Array[Dictionary] = []


func start() -> void:
	_prey = grab()
	_from = captain.global_position + Vector2(way * 20.0, 0)
	_spot = _prey.global_position if _prey else captain.global_position + Vector2(way * 140.0, 0)
	Effects.sound(&"heavy")


func run() -> void:
	if is_instance_valid(_prey) and not _done:
		_prey.velocity = Vector2.ZERO
		_prey.global_position = _spot + Vector2(sin(_age * 60.0) * 3.0 * float(_raked > 0), 0)
	if _raked < RAKES.size() and _age >= RAKES[_raked]:
		_raked += 1
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.small.damage, 0.0, 0.0, false)
			_prey.set_alight()
		_marks.append({at = _spot - Vector2(0, 40), born = _age, turn = [0.75, -0.75, 0.25][_raked - 1]})
		Effects.sound(&"slash")
		Effects.sound(&"hit")
		Effects.shake = maxf(Effects.shake, 8.0 + _raked * 2.0)
		Effects.flames(_spot - Vector2(0, 30))
	if _age >= BURST and not _done:
		_done = true
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.damage, way * data.push, data.up, true)
			Effects.number(_spot - Vector2(0, 120), data.cheer, shades[0])
		Effects.blaze(_spot - Vector2(way * 40.0, 0), way)
		Effects.ring(_spot - Vector2(0, 40), 120.0, 0.35, shades[1])
		Effects.shake = maxf(Effects.shake, 20.0)
		Effects.sound(&"finisher")
	if _age >= END:
		queue_free()


func paint() -> void:
	if _age >= LEAP:
		var s := clampf((_age - LEAP) / (LAND - LEAP), 0.0, 1.0)
		var at := _from.lerp(_spot - Vector2(way * 88.0, 0), s) + Vector2(0, -sin(PI * s) * 95.0)
		var fade := 1.0 - clampf((_age - BURST) / 0.2, 0.0, 1.0)
		if fade > 0.0:
			_tiger(at, lerpf(-0.45, 0.4, s) if s < 1.0 else 0.08 * sin(_age * 26.0), minf(1.0, (_age - LEAP) / 0.08) * fade, s >= 1.0)
	for mark in _marks:
		var time: float = _age - float(mark.born)
		var k := clampf(1.0 - time / 0.4, 0.0, 1.0)
		if k <= 0.0:
			continue
		var along := Vector2.from_angle(PI / 2.0 + float(mark.turn))
		var across := along.orthogonal()
		var reach := 62.0 * clampf(time / 0.06, 0.2, 1.0)
		for i in 3:
			var mid: Vector2 = (mark.at as Vector2) + across * (i - 1) * 17.0
			var shape := PackedVector2Array([mid - along * reach, mid + across * 6.0 * k, mid + along * reach, mid - across * 1.5])
			draw_colored_polygon(shape, Color(shades[1], k))
			draw_line(mid - along * reach * 0.8, mid + along * reach * 0.8, Color(1.0, 0.95, 0.75, k), 2.6 * k, true)


## Nose along +x, feet at the origin.
func _tiger(at: Vector2, tilt: float, alpha: float, landed: bool) -> void:
	draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(tilt, Vector2(way, 1.0), 0.0, at))
	var orange := Color(1.0, 0.55, 0.12, alpha)
	var dark := Color(0.13, 0.06, 0.05, alpha)
	var cream := Color(1.0, 0.93, 0.76, alpha)
	PowerUp.light(self, Vector2(0, -48), Vector2(130, 85), Color(1.0, 0.4, 0.05, 0.55 * alpha))
	# Flames off its back.
	for i in 6:
		var x := -66.0 + i * 20.0
		var lick := 24.0 + 12.0 * sin(_age * 22.0 + i * 1.9)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 10, -66), Vector2(x - 26, -66 - lick), Vector2(x + 10, -68)]), Color(1.0, 0.82, 0.2, 0.9 * alpha))
	var wag := sin(_age * 14.0) * 12.0
	draw_polyline(PackedVector2Array([Vector2(-66, -56), Vector2(-92, -62 + wag), Vector2(-110, -86 + wag)]), orange, 11.0, true)
	draw_circle(Vector2(-110, -86 + wag), 6.0, dark, true, -1.0, true)
	var reach := 16.0 if landed else 40.0
	for leg: Array in [[-52.0, -22.0 if not landed else -4.0], [-34.0, -10.0], [30.0, reach * 0.6], [46.0, reach]]:
		var x: float = leg[0]
		var out: float = leg[1]
		draw_line(Vector2(x, -44), Vector2(x + out, -4), orange, 14.0, true)
		draw_circle(Vector2(x + out + 4, -4), 7.0, cream, true, -1.0, true)
	var body := PackedVector2Array([Vector2(-70, -52), Vector2(-58, -70), Vector2(-20, -68), Vector2(22, -76), Vector2(48, -68), Vector2(50, -42), Vector2(10, -36), Vector2(-36, -40), Vector2(-64, -36)])
	draw_colored_polygon(body, orange)
	for x: float in [-48.0, -24.0, 0.0, 24.0]:
		draw_colored_polygon(PackedVector2Array([Vector2(x, -70), Vector2(x + 13, -70), Vector2(x + 2, -46)]), dark)
	draw_line(Vector2(-50, -40), Vector2(30, -40), cream, 6.0, true)
	var head := Vector2(66, -72)
	for ear: Vector2 in [Vector2(-18, -18), Vector2(8, -23)]:
		draw_colored_polygon(PackedVector2Array([head + ear + Vector2(-9, 8), head + ear + Vector2(0, -12), head + ear + Vector2(11, 6)]), orange)
	draw_circle(head, 28.0, orange, true, -1.0, true)
	draw_circle(head + Vector2(13, 11), 15.0, cream, true, -1.0, true)
	# Mouth open in a roar.
	draw_colored_polygon(PackedVector2Array([head + Vector2(8, 10), head + Vector2(32, 6), head + Vector2(22, 28)]), dark)
	for tooth: Vector2 in [Vector2(14, 10), Vector2(25, 9)]:
		draw_colored_polygon(PackedVector2Array([head + tooth, head + tooth + Vector2(6, -1), head + tooth + Vector2(4, 8)]), Color(1, 1, 1, alpha))
	draw_circle(head + Vector2(30, 2), 5.0, dark, true, -1.0, true)
	draw_line(head + Vector2(0, -14), head + Vector2(17, -6), dark, 5.0, true)
	draw_circle(head + Vector2(9, -6), 4.6, Color(1.0, 1.0, 0.5, alpha), true, -1.0, true)
	for stripe: Array in [[Vector2(-6, -27), Vector2(-2, -15)], [Vector2(-24, -8), Vector2(-12, -5)], [Vector2(-24, 6), Vector2(-13, 4)]]:
		draw_line(head + (stripe[0] as Vector2), head + (stripe[1] as Vector2), dark, 5.0, true)
	draw_set_transform_matrix(get_global_transform().affine_inverse())
