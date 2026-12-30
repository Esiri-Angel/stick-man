class_name AxeBull
extends WeaponPower
## Iron Bull: he drops his head and a bull of white-hot iron forms round him. It runs
## the enemy down and puts them through the wall.

const PAW := 0.26
const SPEED := 620.0
const END := 1.45

var _prey: Node2D
var _from := 0.0
var _stop := 0.0
var _crash := 0.6
var _caught := false
var _done := false
var _next := 0.0


func start() -> void:
	_prey = grab()
	_from = captain.global_position.x
	var wall := wall_x(way, 290.0)
	_stop = wall - way * 118.0
	if (_stop - _from) * way < 0.0:
		_stop = _from
	_crash = PAW + maxf(0.12, absf(_stop - _from) / SPEED)
	Effects.sound(&"heavy")
	Effects.shake = maxf(Effects.shake, 10.0)


func run() -> void:
	var s := clampf((_age - PAW) / (_crash - PAW), 0.0, 1.0)
	if _age < PAW and _age >= _next:
		_next += 0.08
		Effects.kick_dust(captain.global_position, -way * 2.5, 7)
	if _age >= PAW and not _done:
		captain.global_position.x = lerpf(_from, _stop, s)
		captain.velocity = Vector2.ZERO
		var nose := captain.global_position.x + way * 92.0
		if _age >= _next:
			_next += 0.05
			Effects.kick_dust(captain.global_position, -way * 3.0, 6)
			Effects.shake = maxf(Effects.shake, 9.0)
		if is_instance_valid(_prey):
			if not _caught and (nose - _prey.global_position.x) * way >= -14.0:
				_caught = true
				captain.rope_hit(_prey, data.small.damage, 0.0, 0.0, false)
				Effects.sound(&"heavy")
			if _caught:
				_prey.velocity = Vector2.ZERO
				_prey.global_position = Vector2(captain.global_position.x + way * 100.0, _prey.global_position.y)
	if _age >= _crash and not _done:
		_done = true
		var at := captain.global_position + Vector2(way * 116.0, -36)
		if is_instance_valid(_prey) and absf(_prey.global_position.x - captain.global_position.x) < 160.0:
			captain.rope_hit(_prey, data.damage, -way * data.push, data.up, true)
			Effects.number(_prey.global_position - Vector2(0, 110), data.cheer, shades[0])
		Effects.wall_crash(at, way)
		Effects.shake = maxf(Effects.shake, 22.0)
		Effects.sound(&"finisher")
	if _age >= END:
		queue_free()


func paint() -> void:
	var grow := clampf(_age / PAW, 0.0, 1.0)
	var fade := 1.0 - clampf((_age - _crash - 0.05) / 0.35, 0.0, 1.0)
	if fade <= 0.0:
		return
	var alpha := 0.92 * grow * fade
	var base := captain.global_position + Vector2(way * 8.0, 0)
	var gait := sin(_age * 34.0) if _age > PAW and not _done else 0.0
	var xf := get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(way, 1.0) * lerpf(0.6, 1.0, grow), 0.0, base)
	draw_set_transform_matrix(xf)
	var dark := Color(0.2, 0.17, 0.22, alpha)
	var hot := Color(shades[1], alpha)
	PowerUp.light(self, Vector2(20, -55), Vector2(150, 100), Color(shades[1], 0.55 * alpha))
	# Legs, hump, heavy shoulders and a head held low.
	for leg: Array in [[-70.0, 1.0], [-44.0, -1.0], [14.0, -1.0], [40.0, 1.0]]:
		var x: float = leg[0]
		var swing: float = float(leg[1]) * gait * 24.0
		draw_line(Vector2(x, -46), Vector2(x + swing, -2), dark, 17.0, true)
		draw_line(Vector2(x + swing - 7, -3), Vector2(x + swing + 10, -3), hot, 7.0, true)
	var body := PackedVector2Array([Vector2(-92, -48), Vector2(-86, -88), Vector2(-48, -96), Vector2(-6, -126), Vector2(40, -114), Vector2(62, -86), Vector2(52, -44), Vector2(0, -34), Vector2(-58, -38)])
	draw_colored_polygon(body, dark)
	body.append(body[0])
	draw_polyline(body, hot, 5.0, true)
	draw_polyline(PackedVector2Array([Vector2(-88, -84), Vector2(-112, -100), Vector2(-108, -70)]), hot, 6.0, true)
	var head := PackedVector2Array([Vector2(44, -94), Vector2(84, -90), Vector2(114, -54), Vector2(108, -30), Vector2(88, -28), Vector2(54, -50)])
	draw_colored_polygon(head, dark)
	head.append(head[0])
	draw_polyline(head, hot, 5.0, true)
	for horn: Array in [[Vector2(62, -90), Vector2(74, -126), Vector2(116, -122)], [Vector2(80, -84), Vector2(106, -100), Vector2(136, -82)]]:
		draw_polyline(PackedVector2Array(horn), Color(1.0, 0.95, 0.82, alpha), 9.0, true)
	draw_circle(Vector2(86, -68), 7.0, Color(1.0, 0.9, 0.5, alpha), true, -1.0, true)
	draw_circle(Vector2(87, -68), 3.0, Color(1, 1, 1, alpha), true, -1.0, true)
	# Glowing seams and steam from the nose.
	draw_polyline(PackedVector2Array([Vector2(-60, -82), Vector2(-40, -62), Vector2(-52, -46)]), Color(1.0, 0.75, 0.3, alpha), 4.0, true)
	draw_polyline(PackedVector2Array([Vector2(-8, -112), Vector2(8, -84), Vector2(-2, -58), Vector2(16, -42)]), Color(1.0, 0.75, 0.3, alpha), 4.0, true)
	for i in 3:
		var puff := fposmod(_age * 2.6 + i * 0.33, 1.0)
		draw_circle(Vector2(112 + puff * 30.0, -36 + puff * 16.0), 5.0 + puff * 9.0, Color(1, 1, 1, 0.45 * (1.0 - puff) * alpha), true, -1.0, true)
	draw_set_transform_matrix(get_global_transform().affine_inverse())
	if _age > PAW and not _done:
		for i in 4:
			var y := -26.0 - i * 24.0
			draw_line(base + Vector2(-way * 100.0, y), base + Vector2(-way * (170.0 + (i % 2) * 50.0), y), Color(shades[1], 0.7), 5.0, true)
