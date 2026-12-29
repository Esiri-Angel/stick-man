class_name GreatGale
extends Node2D
## A wall of wind that sweeps across the whole room and blows everyone away.

const SPEED := 820.0
const LIFE := 1.0

var way := 1.0
var captain: Captain
var data: Dictionary = {}

var _age := 0.0
var _front := 0.0
var _limit := INF
var _done: Array[Node2D] = []
var _lines: Array[Dictionary] = []


static func blow(from: Captain, move: Dictionary) -> void:
	var gale := GreatGale.new()
	gale.captain = from
	gale.data = move
	gale.way = from.facing
	gale.z_index = 60
	gale.add_to_group(&"blasts")
	from.get_parent().add_child(gale)
	gale.global_position = from.global_position


func _ready() -> void:
	for i in 46:
		_lines.append({y = randf_range(-128.0, -4.0), back = randf_range(0.0, 170.0), long = randf_range(60.0, 190.0), wave = randf() * TAU, wide = randf_range(1.2, 3.4), petal = i % 2 == 0, colour = GiantFan.PINKS[i % 4]})
	var ray := PhysicsRayQueryParameters2D.create(global_position - Vector2(0, 40), global_position + Vector2(way * 1600.0, -40), 1)
	var wall := get_world_2d().direct_space_state.intersect_ray(ray)
	if wall:
		_limit = absf(wall.position.x - global_position.x)


func _physics_process(delta: float) -> void:
	queue_redraw()
	if Effects.hitstop > 0.0:
		return
	_age += delta
	_front = minf(_front + SPEED * delta, _limit)
	Effects.kick_dust(global_position + Vector2(way * _front, 0), way, 1)
	for foe: Node2D in captain.foes():
		var gap := (foe.global_position.x - global_position.x) * way
		if not foe in _done and gap > -14.0 and gap < _front + 40.0 and absf(foe.global_position.y - global_position.y) < 170.0:
			_done.append(foe)
			captain.blast_hit(foe, data, way)
	if _age > LIFE:
		queue_free()


func _draw() -> void:
	var fade := clampf((LIFE - _age) / 0.35, 0.0, 1.0)
	# The body of the wind: three big waves, one behind the other, with curling tops.
	for k in 3:
		var nose := _front - k * 62.0
		if nose < 20.0:
			continue
		var tall := 150.0 - k * 22.0
		var before: Array[Vector2] = []
		for i in 19:
			var s := i / 18.0
			var x := nose + 34.0 * pow(s, 3.0) - 26.0 * sin(PI * s)
			var edge: Array[Vector2] = [Vector2(way * x, -s * tall), Vector2(way * maxf(0.0, x - 120.0 * (1.0 - s * 0.75)), -s * tall * 0.94)]
			if before:
				var bright := Color(WeaponArt.BREEZE, fade * (0.62 - k * 0.14))
				var gone := Color(WeaponArt.BREEZE, 0.0)
				draw_primitive([before[0], edge[0], edge[1], before[1]], [bright, bright, gone, gone], PackedVector2Array())
				draw_line(before[0], edge[0], Color(1, 1, 1, fade * (0.95 - k * 0.25)), 3.4 - k * 0.8, true)
			before = edge
	for line in _lines:
		var head: float = _front - line.back
		var tail: float = maxf(0.0, head - line.long)
		if head <= 4.0:
			continue
		var path := PackedVector2Array()
		var shades := PackedColorArray()
		for i in 9:
			var x := lerpf(tail, head, i / 8.0)
			path.append(Vector2(way * x, line.y + sin(x * 0.035 + line.wave) * 7.0))
			shades.append(Color(1, 1, 1, fade * 0.65 * i / 8.0))
		draw_polyline_colors(path, shades, line.wide, true)
		if line.petal:
			GiantFan.petal(self, path[-1], _age * 9.0 + line.wave, 4.6, sin(_age * 12.0 + line.wave), Color(line.colour, fade))
