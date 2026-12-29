class_name ThunderDragon
extends Node2D
## A dragon made of lightning. It bursts out of the ground, winds upwards and carries everyone it meets into the sky.

const SPEED := 540.0
const LENGTH := 300.0
const JOINTS := 46
const SKIN := Color("2f7fe0")
const PALE := Color("bfe6ff")

var way := 1.0
var captain: Captain
var data: Dictionary = {}
var _gone := -40.0
var _clock := 0.0
var _done: Array[Node2D] = []


static func call_up(from: Captain, at: Vector2, move: Dictionary) -> void:
	var dragon := ThunderDragon.new()
	dragon.captain = from
	dragon.data = move
	dragon.way = from.facing
	dragon.z_index = 50
	dragon.add_to_group(&"blasts")
	from.get_parent().add_child(dragon)
	dragon.global_position = at
	Effects.quake(at)
	Effects.kick_dust(at, -1.0, 12)
	Effects.kick_dust(at, 1.0, 12)
	Effects.shake = maxf(Effects.shake, 14.0)


## The way up: wide turns that lean to the side he faces.
func _path(up: float) -> Vector2:
	return Vector2(way * maxf(0.0, up - 120.0) * 0.42 + sin(up * 0.03) * 34.0 * clampf(up / 90.0, 0.0, 1.0), -up)


func _physics_process(delta: float) -> void:
	queue_redraw()
	if Effects.hitstop > 0.0:
		return
	_clock += delta
	_gone += SPEED * delta
	var head := global_position + _path(_gone)
	Effects.shake = maxf(Effects.shake, 5.0)
	for foe: Node2D in captain.foes():
		var chest: Vector2 = foe.global_position - Vector2(0, 30)
		if not foe in _done and absf(chest.x - head.x) < 75.0 and head.y < chest.y + 26.0 and _gone < 420.0:
			_done.append(foe)
			captain.dragon_hit(foe, data, way)
	if _gone > 620.0 + LENGTH:
		queue_free()


func _draw() -> void:
	var points := PackedVector2Array()
	for i in JOINTS:
		var up := _gone - LENGTH * i / (JOINTS - 1.0)
		if up < 0.0:
			break
		points.append(_path(up))
	if points.size() < 3:
		return
	var sides := PackedVector2Array()
	for i in points.size():
		sides.append((points[maxi(0, i - 1)] - points[mini(points.size() - 1, i + 1)]).normalized().orthogonal())
	# Body: soft glow, blue skin, pale belly.
	for layer: Array in [[2.1, Color(Electric.BLUE, 0.16)], [1.5, Color(Electric.BLUE, 0.3)], [1.0, SKIN], [0.62, Color("8fd0ff")], [0.26, Color.WHITE]]:
		var shade: Color = layer[1]
		for i in points.size() - 1:
			var a := _fat(i) * float(layer[0])
			var b := _fat(i + 1) * float(layer[0])
			draw_primitive([points[i] - sides[i] * a, points[i + 1] - sides[i + 1] * b, points[i + 1] + sides[i + 1] * b, points[i] + sides[i] * a], [shade, shade, shade, shade], PackedVector2Array())
	# Spikes down the back.
	for i in range(3, points.size() - 2, 2):
		var fat := _fat(i)
		var back := sides[i] * -way
		draw_primitive([points[i - 1] + back * fat * 0.9, points[i] + back * fat * 2.1 + (points[i + 1] - points[i]) * 0.9, points[i + 1] + back * fat * 0.9], [PALE, Color.WHITE, PALE], PackedVector2Array())
	# Short legs with claws.
	for i: int in [9, 10, 25, 26]:
		if i + 1 < points.size():
			var out := sides[i] * way * (1.0 if i % 2 else -1.0)
			var knee := points[i] + out * _fat(i) * 2.0
			var foot := knee + (points[i] - points[i + 1]).normalized() * 15.0 + out * 4.0
			draw_polyline(PackedVector2Array([points[i], knee, foot]), Color("8fd0ff"), 4.0, true)
			for k in 3:
				draw_line(foot, foot + (foot - knee).normalized().rotated((k - 1) * 0.6) * 8.0, Color.WHITE, 1.8, true)
	var beat := int(_clock * 24.0) * 11
	for i in range(0, points.size() - 8, 7):
		Electric.draw(self, Electric.arc(points[i], points[i + 7], 17.0, beat + i, 4), 1.1)
	_draw_head(points[0], (points[0] - points[2]).angle())


func _fat(i: int) -> float:
	var s := i / (JOINTS - 1.0)
	return 11.5 * minf(1.0, 0.72 + s * 3.0) * pow(1.0 - s, 0.6) + 0.6


## The head points to the right here. The mouth opens and shuts.
func _draw_head(at: Vector2, angle: float) -> void:
	draw_set_transform(at, angle, Vector2(1.9, 1.9 * way))
	var bite := 0.35 + 0.2 * sin(_clock * 22.0)
	draw_circle(Vector2(6, 0), 19.0, Color(Electric.BLUE, 0.18), true, -1.0, true)
	# Horns and mane.
	for k in 2:
		draw_polyline(PackedVector2Array([Vector2(0, -6), Vector2(-9, -13 - k * 3), Vector2(-21, -14 - k * 6)]), Color.WHITE, 2.4 - k * 0.7, true)
	for k in 6:
		var y := -7.0 + k * 3.0
		draw_colored_polygon(PackedVector2Array([Vector2(1, y - 2.4), Vector2(-15 - 4 * sin(_clock * 20.0 + k), y * 1.7), Vector2(1, y + 2.4)]), PALE)
	# Lower jaw, then the top of the head with a long nose.
	var hinge := Vector2(1, 3)
	var jaw := PackedVector2Array()
	for spot: Vector2 in [Vector2(1, 2), Vector2(13, 3), Vector2(22, 2), Vector2(20, 6), Vector2(8, 8), Vector2(0, 7)]:
		jaw.append(hinge + (spot - hinge).rotated(bite))
	draw_colored_polygon(jaw, SKIN)
	for k in 3:
		var root := hinge + Vector2(9.0 + k * 4.0, -0.4).rotated(bite)
		draw_colored_polygon(PackedVector2Array([root, root + Vector2(1.4, -4).rotated(bite), root + Vector2(2.8, 0).rotated(bite)]), Color.WHITE)
	draw_colored_polygon(PackedVector2Array([Vector2(-3, -8), Vector2(7, -10), Vector2(13, -6), Vector2(22, -6), Vector2(27, -3), Vector2(26, 1), Vector2(13, 2), Vector2(-3, 5)]), SKIN)
	draw_polyline(PackedVector2Array([Vector2(-3, -8), Vector2(7, -10), Vector2(13, -6), Vector2(22, -6), Vector2(27, -3), Vector2(26, 1)]), PALE, 1.4, true)
	for k in 4:
		var x := 13.0 + k * 3.4
		draw_colored_polygon(PackedVector2Array([Vector2(x, 1), Vector2(x + 1.2, 5.4), Vector2(x + 2.4, 1)]), Color.WHITE)
	draw_colored_polygon(PackedVector2Array([Vector2(4, -4), Vector2(11, -4.4), Vector2(6, -1)]), Color("fff27a"))
	# Long whiskers.
	for side: float in [-1.0, 1.0]:
		var hair := PackedVector2Array()
		for k in 9:
			hair.append(Vector2(24.0 - k * 5.5, -2.0 + side * (k * 1.7 + 2.4 * sin(_clock * 16.0 - k * 0.8))))
		draw_polyline(hair, Color.WHITE, 1.1, true)
	draw_set_transform(Vector2.ZERO)
