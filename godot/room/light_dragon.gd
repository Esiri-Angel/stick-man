class_name LightDragon
extends Node2D
## The dragon of light from the Rain dragon kick. It coils round the Captain while he charges,
## then flies out of his foot and carries the enemy away. Only pictures: the hit is in captain.gd.

const LIFE := 1.0
const SPEED := 560.0

var prey: Node2D
var way := 1.0
var size := 1.0
var colour := Color.WHITE

var _age := 0.0
var _head := Vector2.ZERO
var _trail: Array[Vector2] = []


static func release(from: Captain, at: Vector2, target: Node2D, power: float, light_colour: Color) -> void:
	var dragon := LightDragon.new()
	dragon.prey = target
	dragon.way = from.facing
	dragon.size = 0.8 + 0.5 * power
	dragon.colour = light_colour
	dragon.z_index = 25
	dragon.add_to_group(&"blasts")
	from.get_parent().add_child(dragon)
	dragon._head = at


func _physics_process(delta: float) -> void:
	if Effects.hitstop > 0.0:
		return
	_age += delta
	if _age >= LIFE:
		queue_free()
		return
	var goal := _head + Vector2(way * SPEED * delta, 0)
	if is_instance_valid(prey) and prey.is_inside_tree():
		# Its jaws stay just behind the enemy it is pushing.
		var bite: Vector2 = prey.global_position + Vector2(-way * 16.0, -34)
		goal = _head.lerp(bite, 1.0 - exp(-22.0 * delta))
	_head = goal
	_trail.push_front(_head + Vector2(0, sin(_age * 26.0) * 13.0 * minf(1.0, _age * 6.0)))
	if _trail.size() > 26:
		_trail.pop_back()
	queue_redraw()


func _draw() -> void:
	if _trail.size() > 3:
		draw_body(self, PackedVector2Array(_trail), size, colour, 1.0 - smoothstep(0.6, 1.0, _age / LIFE), _age)


## Coiled round him while he charges. The half behind his back is drawn separately.
static func draw_coil(on: CanvasItem, front: bool, grow: float, power: float, light_colour: Color, clock: float) -> void:
	const STEPS := 44
	var run := PackedVector2Array()
	for i in STEPS:
		var s := float(i) / (STEPS - 1)
		if s > grow:
			break
		var a := clock * 3.4 - s * TAU * 1.7
		var wide := (25.0 + 9.0 * power) * (1.0 - 0.25 * s)
		var at := Vector2(cos(a) * wide, lerpf(-78.0, -6.0, s) + sin(a) * 6.0)
		if (sin(a) > 0.0) == front:
			run.append(at)
			if i == 0:
				_draw_head(on, at, Vector2(-sin(a), 0.15).normalized(), 0.75 + 0.3 * power, light_colour, 1.0, clock)
			continue
		_draw_tube(on, run, 0.7 + 0.3 * power, light_colour, 0.9, s)
		run.clear()
	_draw_tube(on, run, 0.7 + 0.3 * power, light_colour, 0.9, 0.9)


static func draw_body(on: CanvasItem, points: PackedVector2Array, big: float, light_colour: Color, alpha: float, clock: float) -> void:
	_draw_tube(on, points, big, light_colour, alpha, 0.0)
	# The points sit close together at the start, so look a little further back for the direction.
	_draw_head(on, points[0], (points[0] - points[3]).normalized(), big, light_colour, alpha, clock)


## A body with a dark edge, a bright belly and fins. It gets thinner towards the tail.
static func _draw_tube(on: CanvasItem, points: PackedVector2Array, big: float, light_colour: Color, alpha: float, thin: float) -> void:
	var count := points.size()
	if count < 2:
		return
	for layer: Array in [[8.4, light_colour.darkened(0.6)], [6.6, light_colour], [3.0, light_colour.lightened(0.7)]]:
		for i in count - 1:
			var s := float(i) / count
			var wide: float = layer[0] * big * (1.0 - 0.75 * s if thin == 0.0 else 1.0 - 0.55 * thin)
			on.draw_line(points[i], points[i + 1], Color(layer[1], alpha), wide * 2.0 * 0.62, true)
			on.draw_circle(points[i + 1], wide * 0.62, Color(layer[1], alpha))
	for i in range(1, count - 1, 3):
		var along := (points[i - 1] - points[i + 1]).normalized()
		var up := along.orthogonal()
		if up.y > 0.0:
			up = -up
		var s := 1.0 - 0.7 * float(i) / count
		var root := points[i] + up * 4.0 * big * s
		on.draw_colored_polygon([root + along * 3.0 * big, root - along * 8.0 * big * s + up * 8.0 * big * s, root - along * 3.0 * big], Color(light_colour.lightened(0.35), alpha * 0.9))


static func _draw_head(on: CanvasItem, at: Vector2, to: Vector2, big: float, light_colour: Color, alpha: float, clock: float) -> void:
	PowerUp.light(on, at, Vector2.ONE * 34.0 * big, Color(light_colour, 0.5 * alpha))
	# Drawn looking right, then mirrored so its horns always point up.
	if to.x >= 0.0:
		on.draw_set_transform(at, to.angle(), Vector2.ONE * big)
	else:
		on.draw_set_transform_matrix(Transform2D(Vector2(-big, 0), Vector2(0, big), at).rotated_local(PI - to.angle()))
	var ink := Color(light_colour.darkened(0.65), alpha)
	var skin := Color(light_colour.lightened(0.25), alpha)
	var pale := Color(light_colour.lightened(0.75), alpha)
	var jaw := 3.0 + 2.0 * sin(clock * 18.0)
	for horn: PackedVector2Array in [PackedVector2Array([Vector2(-3, -5), Vector2(-13, -17), Vector2(-7, -5)]), PackedVector2Array([Vector2(2, -6), Vector2(-5, -20), Vector2(-2, -6)])]:
		on.draw_colored_polygon(horn, pale)
	var mane := PackedVector2Array([Vector2(-4, -7), Vector2(-20, -9), Vector2(-11, -2), Vector2(-22, 2), Vector2(-10, 4), Vector2(-15, 11), Vector2(-3, 7)])
	on.draw_colored_polygon(mane, Color(light_colour, alpha))
	var top := PackedVector2Array([Vector2(-8, -7), Vector2(3, -8), Vector2(9, -5), Vector2(20, -5), Vector2(23, -1), Vector2(20, 1), Vector2(4, 2), Vector2(-8, 4)])
	var low := PackedVector2Array([Vector2(-6, 3), Vector2(5, 3), Vector2(17, 3 + jaw), Vector2(14, 6 + jaw), Vector2(2, 8), Vector2(-6, 7)])
	for part: PackedVector2Array in [low, top]:
		on.draw_colored_polygon(part, skin)
		part.append(part[0])
		on.draw_polyline(part, ink, 1.6, true)
	for i in 3:
		on.draw_colored_polygon([Vector2(9 + i * 4, 1), Vector2(12 + i * 4, 1), Vector2(10.5 + i * 4, 5)], pale)
	on.draw_circle(Vector2(5, -3.5), 2.4, ink)
	on.draw_circle(Vector2(5.6, -3.7), 1.4, Color(1, 1, 0.8, alpha))
	for side: float in [-1.0, 1.0]:
		var hair := PackedVector2Array()
		for k in 7:
			hair.append(Vector2(20 - k * 4.5, side * k * 1.6 + sin(clock * 14.0 + k * 0.9) * k * 0.6))
		on.draw_polyline(hair, pale, 1.2, true)
	on.draw_set_transform(Vector2.ZERO)
