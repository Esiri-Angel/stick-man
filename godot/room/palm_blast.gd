class_name PalmBlast
extends Node2D
## A giant glowing hand that flies ahead and hits everyone in its way.

const SPEED := 640.0
const FULL := Color("ffd76a")
const WEAK := Color("46e6d1")

## One outline made from a palm, four fingers and a thumb, about 2 units tall.
static var _outline := PackedVector2Array()

var way := 1.0
var power := 0.0
var size := 40.0
var captain: Captain
var data: Dictionary = {}

var _age := 0.0
var _life := 0.85
var _done: Array[Node2D] = []


static func fire(from: Captain, at: Vector2, move: Dictionary) -> void:
	var blast := PalmBlast.new()
	blast.captain = from
	blast.data = move
	blast.way = from.facing
	blast.power = move.get("power", 0.0)
	blast.size = 34.0 + 20.0 * blast.power
	blast.z_index = 60
	blast.add_to_group(&"blasts")
	from.get_parent().add_child(blast)
	blast.global_position = at


func _physics_process(delta: float) -> void:
	queue_redraw()
	if Effects.hitstop > 0.0:
		return
	_age += delta
	var before := global_position.x
	global_position.x += way * SPEED * delta
	for i in 2:
		Effects.petals(global_position + Vector2(-way * size * 0.6, randf_range(-size, size) * 0.8), -way)
	if _done.is_empty():
		get_tree().call_group(&"camera", &"watch", self, 0.25)
	for foe: Node2D in captain.foes():
		if foe in _done:
			continue
		var low: float = minf(before, global_position.x) - size * 0.55
		var high: float = maxf(before, global_position.x) + size * 0.55
		var chest: float = foe.global_position.y - 32.0
		if foe.global_position.x > low and foe.global_position.x < high and absf(chest - global_position.y) < size + 22.0:
			_done.append(foe)
			captain.blast_hit(foe, data, way)
	var ray := PhysicsRayQueryParameters2D.create(Vector2(before, global_position.y), global_position + Vector2(way * size * 0.5, 0), 1)
	if get_world_2d().direct_space_state.intersect_ray(ray):
		_burst()
	elif _age >= _life:
		queue_free()


## The hand slams into a wall.
func _burst() -> void:
	var colour := FULL if power >= 1.0 else WEAK
	Effects.shake = maxf(Effects.shake, 14.0)
	Effects.sound(&"heavy")
	Effects.ring(global_position, size * 2.2, 0.35, colour)
	Effects.ring(global_position, size * 1.4, 0.28, Color.WHITE)
	Effects.wall_dust(global_position + Vector2(way * size * 0.5, 0), way)
	queue_free()


func _draw() -> void:
	var fade := clampf((_life - _age) / 0.2, 0.0, 1.0)
	var grow := lerpf(0.45, 1.0, 1.0 - exp(-14.0 * _age))
	var colour := FULL if power >= 1.0 else WEAK
	# Streaks of light behind the hand.
	for i in 9:
		var y := (i - 4) / 4.0 * size * 0.85 * grow
		var long := size * (1.5 + 0.9 * sin(_age * 31.0 + i * 1.9)) * minf(1.0, _age / 0.12)
		draw_line(Vector2(-way * size * 0.2, y), Vector2(-way * (size * 0.4 + long), y * 0.8), Color(colour, 0.35 * fade), 2.0 + size * 0.05 * (i % 3), true)
	draw_hand(self, Vector2.ZERO, size * grow * (1.0 + 0.03 * sin(_age * 50.0)), way, colour, fade)


## Also used for the hand that grows round the Captain's fist while charging.
static func draw_hand(on: CanvasItem, at: Vector2, tall: float, side: float, colour: Color, alpha: float) -> void:
	if _outline.is_empty():
		_build()
	for layer: Array in [[1.16, 0.18], [1.07, 0.3], [1.0, 0.88]]:
		on.draw_set_transform(at, 0.0, Vector2(side, 1.0) * tall * layer[0])
		on.draw_colored_polygon(_outline, Color(colour.lightened(0.12), alpha * layer[1]))
	var edge := _outline.duplicate()
	edge.append(edge[0])
	on.draw_polyline(edge, Color(1, 1, 1, alpha * 0.95), 1.0 / maxf(8.0, tall) * 2.4, true)
	# Lines of the palm and a bright heart in the middle.
	var line := Color(1, 1, 1, alpha * 0.6)
	var thin := 1.0 / maxf(8.0, tall) * 1.6
	on.draw_arc(Vector2(0.42, 0.62), 0.5, PI * 0.95, PI * 1.5, 12, line, thin, true)
	on.draw_arc(Vector2(-0.05, -0.32), 0.42, PI * 0.12, PI * 0.8, 12, line, thin, true)
	for ring: Array in [[0.36, 0.22], [0.22, 0.4], [0.1, 0.9]]:
		on.draw_circle(Vector2(0.0, 0.3), ring[0], Color(1, 1, 1, alpha * ring[1]), true, -1.0, true)
	on.draw_set_transform(Vector2.ZERO)


static func _build() -> void:
	# From, to, thickness at each end. The hand faces us, thumb forward.
	var parts := [
		[Vector2(-0.12, 0.28), Vector2(0.12, 0.28), 0.44, 0.44], [Vector2(-0.06, 0.6), Vector2(0.04, 0.6), 0.34, 0.34],
		[Vector2(-0.4, 0.05), Vector2(-0.56, -0.5), 0.15, 0.12], [Vector2(-0.15, 0.0), Vector2(-0.2, -0.78), 0.16, 0.135],
		[Vector2(0.13, 0.0), Vector2(0.15, -0.84), 0.16, 0.135], [Vector2(0.39, 0.05), Vector2(0.48, -0.66), 0.155, 0.13],
		[Vector2(0.3, 0.45), Vector2(0.86, 0.02), 0.2, 0.135],
	]
	for part: Array in parts:
		var angle: float = (part[1] - part[0]).angle()
		var shape := PackedVector2Array()
		for i in 13:
			shape.append(part[1] + Vector2.from_angle(angle - PI / 2.0 + PI * i / 12.0) * part[3])
		for i in 13:
			shape.append(part[0] + Vector2.from_angle(angle + PI / 2.0 + PI * i / 12.0) * part[2])
		if _outline.is_empty():
			_outline = shape
		else:
			_outline = Geometry2D.merge_polygons(_outline, shape)[0]
