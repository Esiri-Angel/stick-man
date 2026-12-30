class_name MacheteVine
extends WeaponPower
## Vine Swing: a vine drops out of nowhere, he grabs it, swings through and plants both
## boots in them, and they go into the wall.

const GRAB := 0.18
const HIT := 0.56
const DOWN := 0.9
const END := 1.35
const LONG := 250.0

var _prey: Node2D
var _anchor := Vector2.ZERO
var _from := Vector2.ZERO
var _floor_y := 0.0
var _kicked := false


func start() -> void:
	_prey = grab()
	_from = captain.global_position
	_floor_y = Effects.ground_under(_from - Vector2(0, 10)).y
	var x := _prey.global_position.x - way * 34.0 if _prey else _from.x + way * 130.0
	_anchor = Vector2(x, _floor_y - LONG - 40.0)
	Effects.sound(&"whoosh")


## Where he is on the swing: back and up, through the bottom to them.
func _spot() -> Vector2:
	var s := clampf((_age - GRAB) / (HIT - GRAB), 0.0, 1.0)
	var angle := lerpf(-0.95, 0.0, s * s)
	var on := _anchor + Vector2(sin(angle) * way, cos(angle)) * LONG
	return _from.lerp(on, clampf((_age - GRAB) / 0.1, 0.0, 1.0))


func run() -> void:
	captain.velocity = Vector2.ZERO
	if is_instance_valid(_prey) and not _kicked:
		_prey.velocity = Vector2.ZERO
	if _age >= GRAB and _age < HIT:
		captain.global_position = _spot()
		captain._ghost(shades[1], 0.28, 0.18)
	if _age >= HIT and not _kicked:
		_kicked = true
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.damage, way * data.push, data.up, true)
			_prey.into_the_wall(way)
			Effects.number(_prey.global_position - Vector2(0, 100), data.cheer, shades[0])
		Effects.shake = maxf(Effects.shake, 20.0)
		Effects.sound(&"finisher")
		Effects.sound(&"crack")
	if _age >= HIT:
		# A little flip back to the floor.
		var s := clampf((_age - HIT) / (DOWN - HIT), 0.0, 1.0)
		var at := _anchor + Vector2(0, LONG)
		captain.global_position = Vector2(at.x - way * 50.0 * s, lerpf(at.y, _floor_y, s * s) - sin(PI * s) * 46.0)
	if _age >= END:
		queue_free()


func paint() -> void:
	var drop := clampf(_age / GRAB, 0.0, 1.0)
	var fade := 1.0 - clampf((_age - HIT - 0.15) / 0.35, 0.0, 1.0)
	if fade <= 0.0:
		return
	var end := hand().lerp(_anchor, 1.0 - drop)
	if _age >= GRAB:
		end = hand() if _age < HIT + 0.05 else _anchor + Vector2(sin((_age - HIT) * 7.0) * way * 90.0 * fade, LONG - 60.0)
	var side := (end - _anchor).orthogonal().normalized()
	var points := PackedVector2Array()
	for i in 17:
		var s := i / 16.0
		points.append(_anchor.lerp(end, s) + side * sin(s * 9.0) * 4.0)
	draw_polyline(points, Color(0.09, 0.2, 0.1, fade), 11.0, true)
	draw_polyline(points, Color(0.32, 0.66, 0.28, fade), 6.0, true)
	for i in range(2, 16, 2):
		var out := side * (1.0 if i % 4 == 0 else -1.0)
		var at := points[i]
		var tip := at + out * 24.0 + Vector2(0, 8)
		var across := (tip - at).orthogonal() * 0.34
		draw_colored_polygon(PackedVector2Array([at, at.lerp(tip, 0.5) + across, tip, at.lerp(tip, 0.5) - across]), Color(0.45, 0.82, 0.32, fade))
		draw_line(at, tip, Color(0.16, 0.38, 0.14, fade), 1.6, true)
	var k := clampf(1.0 - (_age - HIT) / 0.3, 0.0, 1.0)
	if _age >= HIT and k > 0.0:
		var at := _anchor + Vector2(way * 36.0, LONG - 34.0)
		Shine.sparkle(self, at, 80.0 * k, Color(1.0, 0.95, 0.7, k), 0.5)
		for i in 8:
			var out := Vector2.from_angle(i * TAU / 8.0 + 0.3)
			draw_line(at + out * (30.0 + 40.0 * (1.0 - k)), at + out * (50.0 + 80.0 * (1.0 - k)), Color(shades[1], k), 8.0 * k, true)
