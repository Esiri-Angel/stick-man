class_name GiantFan
extends Node2D
## The fan in his front hand grows gigantic for one swing. Only pictures: the hit is in captain.gd.

const PINKS: Array[Color] = [Color("ffd3e6"), Color("ff9fc8"), Color("fff4fa"), Color("d9b8ff")]

var captain: Captain
var key: StringName
var long := 150.0
var _age := 0.0
var _gone := 0.0


static func grow(from: Captain, size: float) -> void:
	var giant: GiantFan = GiantFan.new() if from.weapon.kind == &"fans" else GiantBlade.new()
	giant.captain = from
	giant.key = from.move
	giant.long = size
	giant.add_to_group(&"blasts")
	# Behind him, so he stays clear.
	from.get_parent().add_child(giant)
	from.get_parent().move_child(giant, from.get_index())


func _process(delta: float) -> void:
	if not is_instance_valid(captain):
		queue_free()
		return
	if Effects.hitstop <= 0.0:
		_age += delta
	if captain.move != key or captain.move_time > captain.figure.marker(key, &"hit_end") + 0.38:
		_gone += delta * 5.0
	if _gone >= 1.0:
		queue_free()
	queue_redraw()


## Where his hand is and which way the weapon points at a moment of the swing.
func _hold_at(time: float) -> Array[Vector2]:
	var pose := captain.figure.pose_at(key, maxf(0.0, time))
	var j := Stickman.solve(pose)
	var xf := Transform2D(0, captain.global_position) * captain.figure.figure_transform(pose[&"turn"])
	var hand := xf * j.hand_f
	return [hand, (xf * (j.hand_f + j.grip_f * 10.0) - hand).normalized()]


## The point drags along the floor instead of going through it.
func _reach(hand: Vector2, way: Vector2, size: float) -> float:
	var room := captain.global_position.y - 2.0 - hand.y
	return minf(size, room / way.y) if way.y > 0.05 else size


func _draw() -> void:
	var now := captain.move_time if captain.move == key else captain.figure.length_of(key)
	var size := long * (1.0 - pow(1.0 - minf(1.0, _age / 0.2), 3.0)) * (1.0 - _gone)
	var fade := 1.0 - _gone
	var light := _light()
	# The path of the swing, brightest at the weapon.
	var last: Array[Vector2] = []
	for i in 23:
		var hold := _hold_at(now - 0.13 * (1.0 - i / 22.0))
		var tall := _reach(hold[0], hold[1], size)
		var edge: Array[Vector2] = [hold[0] + hold[1] * tall * 0.3, hold[0] + hold[1] * tall]
		if last and last[1].distance_to(edge[1]) > 0.6:
			var k := i / 22.0
			var inner := Color(light, 0.0)
			var outer := Color(light.lightened(0.45), 0.7 * k * k * fade)
			draw_primitive([last[0], last[1], edge[1], edge[0]], [inner, outer, outer, inner], PackedVector2Array())
		last = edge
	var held := _hold_at(now)
	var tall := _reach(held[0], held[1], size)
	_paint(held[0], held[1], tall, size, fade)


func _light() -> Color:
	return PINKS[1]


func _paint(hand: Vector2, way: Vector2, _tall: float, size: float, fade: float) -> void:
	var angle := way.angle()
	const RIBS := 11
	# It stays nearly shut behind him and snaps open in the swing.
	var hit := captain.figure.marker(key, &"hit")
	var time := captain.move_time if captain.move == key else hit
	var snap := clampf((time - hit + 0.11) / 0.1, 0.0, 1.0)
	var open := lerpf(0.13, 0.92, snap)
	var rim := PackedVector2Array()
	for i in RIBS:
		var a := angle - open + 2.0 * open * i / RIBS
		var b := angle - open + 2.0 * open * (i + 1) / RIBS
		var middle := (a + b) / 2.0
		var main: Color = [Color("8a63d8"), Color("c79bff")][i % 2]
		var p1 := hand + Vector2.from_angle(a) * size
		var p2 := hand + Vector2.from_angle(b) * size
		var bump := hand + Vector2.from_angle(middle) * size * 1.06
		draw_colored_polygon(PackedVector2Array([hand + Vector2.from_angle(a) * size * 0.2, p1, bump, p2, hand + Vector2.from_angle(b) * size * 0.2]), Color(main, 0.92 * fade))
		# A pale band near the edge, and a flower on every other fold.
		draw_primitive([hand + Vector2.from_angle(a) * size * 0.84, p1, p2, hand + Vector2.from_angle(b) * size * 0.84], [Color(PINKS[0], fade), Color(1, 1, 1, fade), Color(1, 1, 1, fade), Color(PINKS[0], fade)], PackedVector2Array())
		if i % 2:
			for k in 5:
				petal(self, hand + Vector2.from_angle(middle) * size * 0.62 + Vector2.from_angle(k * TAU / 5.0 + middle) * size * 0.05, k * TAU / 5.0 + middle, size * 0.05, 1.0, Color(PINKS[2], fade))
		draw_line(hand, p1, Color("3b2a66", fade), 1.8, true)
		rim.append(p1)
		rim.append(bump)
	draw_line(hand, hand + Vector2.from_angle(angle + open) * size, Color("3b2a66", fade), 1.8, true)
	rim.append(hand + Vector2.from_angle(angle + open) * size)
	draw_polyline(rim, Color(1, 1, 1, fade), 2.4, true)


## One petal: round at the front, pointed at the back.
static func petal(on: CanvasItem, at: Vector2, angle: float, size: float, flat: float, colour: Color) -> void:
	on.draw_set_transform(at, angle, Vector2(size, size * maxf(0.2, absf(flat))))
	on.draw_colored_polygon(PackedVector2Array([Vector2(-1.2, 0), Vector2(-0.3, -0.55), Vector2(0.6, -0.5), Vector2(1.0, 0), Vector2(0.6, 0.5), Vector2(-0.3, 0.55)]), colour)
	on.draw_set_transform(Vector2.ZERO)
