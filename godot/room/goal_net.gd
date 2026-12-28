class_name GoalNet
extends Node2D
## The goal that appears for the Golden goal. It catches the enemy and tells everyone about it.

const LIFE := 1.5
const TALL := 92.0
const DEEP := 40.0

var ball: Node2D
var way := 1.0
var colour := Color.WHITE

var _age := 0.0
var _caught := -1.0


static func put(from: Node2D, at: Vector2, side: float, target: Node2D, light_colour: Color) -> void:
	var net := GoalNet.new()
	net.ball = target
	net.way = side
	net.colour = light_colour
	net.add_to_group(&"blasts")
	from.get_parent().add_child(net)
	from.get_parent().move_child(net, from.get_index())
	net.global_position = at


func _physics_process(delta: float) -> void:
	if Effects.hitstop > 0.0:
		return
	_age += delta
	if _age > LIFE:
		queue_free()
		return
	if _caught < 0.0 and is_instance_valid(ball) and ball.is_inside_tree() and (ball.global_position.x - global_position.x) * way > 12.0:
		_caught = _age
		ball.caught()
		Effects.shake = maxf(Effects.shake, 9.0)
		Effects.goal(global_position + Vector2(way * 10.0, -TALL), way)
	queue_redraw()


func _draw() -> void:
	var here := minf(1.0, _age * 9.0) * (1.0 - smoothstep(LIFE - 0.3, LIFE, _age))
	var pulled := 0.0
	if _caught >= 0.0:
		var t := _age - _caught
		pulled = 26.0 * exp(-5.0 * t) * cos(t * 17.0)
	var tall := TALL * here
	var line := Color(0.92, 0.95, 1.0, 0.55 * here)
	PowerUp.light(self, Vector2(way * DEEP * 0.5, -tall * 0.5), Vector2(80, 90), Color(colour, 0.35 * here))
	var place := func(u: float, v: float) -> Vector2:
		# u runs from the front post to the back, v from the ground to the bar.
		var deep := DEEP * (1.0 - 0.45 * v) + pulled * sin(PI * v)
		return Vector2(way * deep * u, -tall * v + 5.0 * sin(PI * u) * v)
	for i in 6:
		var up := PackedVector2Array()
		for k in 11:
			up.append(place.call(i / 5.0, k / 10.0))
		draw_polyline(up, line, 0.9, true)
	for i in 10:
		var across := PackedVector2Array()
		for k in 7:
			across.append(place.call(k / 6.0, i / 9.0))
		draw_polyline(across, line, 0.9, true)
	for pole: Array in [[Color("39406b"), 6.5], [Color.WHITE, 4.2]]:
		draw_polyline([Vector2(way * 4.0, 0), Vector2(0, 0), Vector2(0, -tall), Vector2(way * DEEP * 0.55, -tall)], Color(pole[0], here), pole[1], true)
