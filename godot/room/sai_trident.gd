class_name SaiTrident
extends WeaponPower
## Trident Rise: he drives the sai into the floor, a crack of light runs to the enemy,
## and a giant three-pronged blade bursts up under them.

const RUN := 0.3
const BURST := 0.42
const END := 1.15

var _floor := Vector2.ZERO
var _start := Vector2.ZERO
var _burst := false
var _next := 0.0


func start() -> void:
	var prey := nearest(float(data.reach))
	if prey:
		var side := signf(prey.global_position.x - captain.global_position.x)
		if side:
			way = side
			captain.facing = side
	_start = Effects.ground_under(captain.global_position + Vector2(way * 26.0, -10))
	var x := prey.global_position.x if prey else captain.global_position.x + way * 130.0
	_floor = Effects.ground_under(Vector2(x, captain.global_position.y - 20.0))
	Effects.sound(&"heavy")
	Effects.shake = maxf(Effects.shake, 9.0)


func run() -> void:
	if _age >= _next and _age < RUN:
		_next += 0.05
		Effects.kick_dust(_start.lerp(_floor, _age / RUN), way * 1.5, 5)
	if _age >= BURST and not _burst:
		_burst = true
		for foe: Node2D in captain.foes():
			if absf(foe.global_position.x - _floor.x) < 70.0 and _floor.y - foe.global_position.y < float(data.high):
				captain.rope_hit(foe, data.damage, way * data.push, data.up, true)
				Effects.number(foe.global_position - Vector2(0, 110), data.cheer, shades[1])
		Effects.quake(_floor)
		Effects.shake = maxf(Effects.shake, 20.0)
		Effects.sound(&"finisher")
		Effects.sound(&"crack")
	if _age >= END:
		queue_free()


func paint() -> void:
	var sink := clampf((_age - (END - 0.3)) / 0.3, 0.0, 1.0)
	var reach := clampf(_age / RUN, 0.0, 1.0)
	var crack := PackedVector2Array([_start])
	for i in range(1, 13):
		var f := minf(i / 12.0, reach)
		crack.append(_start.lerp(_floor, f) + Vector2(0, -2.0 - (5.0 if i % 2 else 0.0)))
	draw_polyline(crack, Color(shades[1], 0.8 * (1.0 - sink)), 8.0, true)
	draw_polyline(crack, Color(1, 1, 1, 1.0 - sink), 2.6, true)
	if _age < BURST:
		var warn := clampf((_age - RUN) / (BURST - RUN), 0.0, 1.0)
		if warn > 0.0:
			draw_arc(_floor, 60.0 * warn, PI, TAU, 24, Color(1, 1, 1, 0.8), 3.0, true)
		return
	var rise := 1.0 - pow(1.0 - clampf((_age - BURST) / 0.09, 0.0, 1.0), 3.0)
	var tall := rise * (1.0 - sink)
	if tall <= 0.02:
		return
	PowerUp.light(self, _floor - Vector2(0, 70), Vector2(110, 130), Color(shades[1], 0.55 * tall))
	# Middle prong, the two curled ones, and the bar that joins them.
	var blades := [[0.0, 210.0, 17.0, 0.0], [-52.0, 132.0, 11.0, -16.0], [52.0, 132.0, 11.0, 16.0]]
	for blade: Array in blades:
		var x: float = blade[0]
		var top: float = float(blade[1]) * tall
		var half: float = blade[2]
		var lean: float = blade[3]
		var base := _floor + Vector2(x, 0)
		var shape := PackedVector2Array([base + Vector2(-half, 0), base + Vector2(-half * 0.8, -top * 0.72), base + Vector2(lean, -top), base + Vector2(half * 0.8, -top * 0.72), base + Vector2(half, 0)])
		draw_colored_polygon(shape, shades[1])
		draw_polyline(shape, shades[2], 3.6, true)
		draw_line(base + Vector2(0, -4), base + Vector2(lean * 0.8, -top * 0.9), Color.WHITE, half * 0.55, true)
	var bar := PackedVector2Array([_floor + Vector2(-52, -6), _floor + Vector2(-30, -26 * tall), _floor + Vector2(30, -26 * tall), _floor + Vector2(52, -6)])
	draw_polyline(bar, shades[2], 16.0, true)
	draw_polyline(bar, shades[1], 9.0, true)
	var k := clampf(1.0 - (_age - BURST) / 0.3, 0.0, 1.0)
	if k > 0.0:
		Shine.sparkle(self, _floor - Vector2(0, 205), 60.0 * k, Color(1, 1, 1, k), 0.2)
