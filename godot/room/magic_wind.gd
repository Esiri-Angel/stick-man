class_name MagicWind
extends WeaponPower
## Wind Gust: a wall of wind rolls out in front of him and throws them back.

const REACH := 260.0
const LONG := 0.6

var _from := Vector2.ZERO
var _charged := false
var _hit: Array[Node] = []


func start() -> void:
	_from = captain.global_position + Vector2(way * 10.0, -35)
	_charged = get_tree().has_group(&"lightning_charge")
	Effects.sound(&"whoosh")
	Effects.sound(&"heavy")
	Effects.shake = maxf(Effects.shake, 12.0)
	Effects.number(_from - Vector2(0, 70), "ELECTRIC GUST!" if _charged else "WHOOSH!", Color("b9ffe6"))
	Effects.kick_dust(captain.global_position, way * 3.0, 16)


func run() -> void:
	var front := REACH * minf(1.0, _age / 0.22)
	for foe: Node2D in captain.foes():
		var ahead := (foe.global_position.x - _from.x) * way
		if not foe in _hit and ahead > -18.0 and ahead < front and absf(foe.global_position.y - 35.0 - _from.y) < 80.0:
			_hit.append(foe)
			captain.rope_hit(foe, 52 if _charged else 31, way * (390.0 if _charged else 345.0), 300.0, true)
			if _charged:
				foe.electrify(1.2)
			else:
				foe.ride_wind(0.6, 0.6)
	if _age >= LONG:
		queue_free()


func paint() -> void:
	var k := clampf(1.0 - (_age - 0.22) / (LONG - 0.22), 0.0, 1.0)
	var front := REACH * (1.0 - pow(1.0 - clampf(_age / 0.3, 0.0, 1.0), 2.0))
	var mint := Color(0.73, 1.0, 0.9)
	# Walls of wind, one inside the next.
	for i in 4:
		var x := maxf(0.0, front - i * 46.0)
		var tall := 26.0 + x * 0.24
		var centre := _from + Vector2(way * (x - tall), 0)
		var angle := 0.0 if way > 0.0 else PI
		draw_arc(centre, tall, angle - 1.25, angle + 1.25, 30, Color(mint, k * (1.0 - i * 0.18)), 12.0 - i * 2.0, true)
		draw_arc(centre, tall, angle - 0.9, angle + 0.9, 24, Color(1, 1, 1, k), 3.0, true)
	for i in 12:
		var y := (i - 5.5) * 8.5
		var start_x := fposmod(i * 53.0 + _age * 900.0, REACH)
		var from := _from + Vector2(way * start_x, y * (0.4 + start_x / REACH))
		draw_line(from, from + Vector2(way * 46.0, sin(i + _age * 20.0) * 4.0), Color(0.85, 1.0, 0.94, 0.85 * k), 2.6, true)
	for i in 8:
		var s := fposmod(i * 0.21 + _age * 2.6, 1.0)
		var at := _from + Vector2(way * s * REACH, sin(s * 9.0 + i) * 34.0)
		var turn := _age * 16.0 + i
		draw_colored_polygon(PackedVector2Array([at + Vector2.from_angle(turn) * 7.0, at + Vector2.from_angle(turn + 2.2) * 3.0, at + Vector2.from_angle(turn + 4.0) * 5.0]), Color(0.45, 0.85, 0.5, k))
	if _charged:
		for i in 5:
			var at := _from + Vector2(way * randf() * front, randf_range(-34, 34))
			draw_polyline(PackedVector2Array([at, at + Vector2(way * 16, -12), at + Vector2(way * 24, 6), at + Vector2(way * 44, -4)]), Color("bff2ff", k), 2.4, true)
