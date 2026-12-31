class_name MachetePhoenix
extends WeaponPower
## Phoenix Rise: a firebird comes up through the floor under them, carries them on its
## back and throws them off at the top.

const BURST := 0.3
const DROP := 0.92
const END := 1.5
const HEIGHT := 150.0

var _prey: Node2D
var _floor := Vector2.ZERO
var _out := false
var _thrown := false
var _next := 0.4
var _embers: Array[Dictionary] = []


func start() -> void:
	_prey = grab()
	var x := _prey.global_position.x if _prey else captain.global_position.x + way * 130.0
	_floor = Effects.ground_under(Vector2(x, captain.global_position.y - 20.0))
	Effects.sound(&"heavy")
	Effects.shake = maxf(Effects.shake, 9.0)


func _height() -> float:
	var s := clampf((_age - BURST) / (DROP - BURST), 0.0, 1.0)
	return HEIGHT * (1.0 - pow(1.0 - s, 2.0))


func run() -> void:
	if is_instance_valid(_prey) and not _thrown:
		_prey.velocity = Vector2.ZERO
		_prey.global_position = _floor - Vector2(0, _height())
	if _age >= BURST and not _out:
		_out = true
		Effects.quake(_floor)
		Effects.flames(_floor - Vector2(0, 10))
		Effects.shake = maxf(Effects.shake, 14.0)
		Effects.sound(&"crack")
	if _out and not _thrown:
		_embers.append({at = _floor - Vector2(randf_range(-30, 30), _height() * randf_range(0.0, 0.8)), born = _age, size = randf_range(3.0, 7.0)})
		if _age >= _next:
			_next += 0.13
			Effects.sound(&"whoosh")
			if is_instance_valid(_prey):
				captain.rope_hit(_prey, data.small.damage, 0.0, 0.0, false)
				_prey.set_alight()
	if _age >= DROP and not _thrown:
		_thrown = true
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.damage, way * data.push, data.up, true)
			Effects.number(_prey.global_position - Vector2(0, 80), data.cheer, shades[0])
		Effects.ring(_floor - Vector2(0, HEIGHT + 40.0), 130.0, 0.4, shades[1])
		Effects.shake = maxf(Effects.shake, 18.0)
		Effects.sound(&"finisher")
	if _age >= END:
		queue_free()


func paint() -> void:
	for ember in _embers:
		var time: float = _age - float(ember.born)
		var k := clampf(1.0 - time / 0.5, 0.0, 1.0)
		if k > 0.0:
			draw_circle((ember.at as Vector2) + Vector2(sin(time * 14.0) * 6.0, time * 60.0), float(ember.size) * k, Color(1.0, 0.45 + 0.4 * k, 0.1, k), true, -1.0, true)
	if not _out:
		var s := _age / BURST
		draw_arc(_floor, 70.0 * s, PI, TAU, 26, Color(shades[1], 0.9), 6.0, true)
		PowerUp.light(self, _floor, Vector2(100, 24) * s, Color(1.0, 0.5, 0.1, 0.8))
		return
	var after := clampf((_age - DROP) / 0.45, 0.0, 1.0)
	var alpha := 1.0 - after
	if alpha <= 0.0:
		return
	# Its back is just under the enemy's feet; after the throw it keeps climbing.
	var at := _floor - Vector2(0, _height() - 34.0 + 130.0 * after)
	var grow := minf(1.0, (_age - BURST) / 0.14)
	var flap := sin(_age * 15.0)
	var red := Color(0.95, 0.2, 0.08, alpha)
	var orange := Color(1.0, 0.55, 0.1, alpha)
	var yellow := Color(1.0, 0.88, 0.3, alpha)
	PowerUp.light(self, at, Vector2(170, 110), Color(1.0, 0.4, 0.05, 0.55 * alpha))
	for side: float in [-1.0, 1.0]:
		for layer: Array in [[1.0, red], [0.74, orange], [0.46, yellow]]:
			var reach: float = 140.0 * float(layer[0]) * grow
			var lift := -flap * 46.0 * float(layer[0])
			var wing := PackedVector2Array([at + Vector2(side * 10, -6), at + Vector2(side * reach * 0.55, -36 + lift * 0.6), at + Vector2(side * reach, -44 + lift), at + Vector2(side * reach * 0.82, -14 + lift * 0.8), at + Vector2(side * reach * 0.86, 4 + lift * 0.7), at + Vector2(side * reach * 0.58, 0 + lift * 0.4), at + Vector2(side * reach * 0.56, 22 + lift * 0.3), at + Vector2(side * reach * 0.3, 10), at + Vector2(side * 8, 24)])
			draw_colored_polygon(wing, layer[1])
	for i in 3:
		var sway := sin(_age * 9.0 + i * 2.0) * 16.0
		var x := (i - 1) * 24.0
		draw_polyline(PackedVector2Array([at + Vector2(x * 0.3, 18), at + Vector2(x + sway * 0.4, 62), at + Vector2(x * 1.6 + sway, 104)]), [orange, yellow, red][i], 11.0, true)
	draw_colored_polygon(PackedVector2Array([at + Vector2(-20, 0), at + Vector2(0, -26), at + Vector2(20, 0), at + Vector2(0, 40)]), orange)
	var head := at + Vector2(way * 26.0, -26)
	draw_line(at + Vector2(way * 6.0, -6), head, orange, 14.0, true)
	draw_circle(head, 14.0, yellow, true, -1.0, true)
	draw_colored_polygon(PackedVector2Array([head + Vector2(way * 10.0, -6), head + Vector2(way * 32.0, 2), head + Vector2(way * 10.0, 7)]), Color(1.0, 0.7, 0.1, alpha))
	draw_circle(head + Vector2(way * 4.0, -3), 3.2, Color(0.2, 0.05, 0.02, alpha), true, -1.0, true)
	for i in 3:
		draw_line(head + Vector2(-way * 4.0, -10), head + Vector2(-way * (20.0 + i * 8.0), -28.0 + i * 9.0), red, 5.0, true)
