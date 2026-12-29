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
	for i in 34:
		_lines.append({y = randf_range(-128.0, -4.0), back = randf_range(0.0, 170.0), long = randf_range(60.0, 190.0), wave = randf() * TAU, wide = randf_range(1.2, 3.4), petal = i % 2 == 0, colour = BlossomStorm.PINKS[i % 4]})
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
	# The front edge bends like a sail.
	for k in 3:
		var edge := PackedVector2Array()
		for i in 17:
			var s := -1.0 + i / 8.0
			edge.append(Vector2(way * (_front - k * 16.0 - s * s * 46.0), -66.0 + s * 70.0))
		draw_polyline(edge, Color(WeaponArt.BREEZE, fade * (0.75 - k * 0.22)), 5.0 - k * 1.3, true)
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
			BlossomStorm.petal(self, path[-1], _age * 9.0 + line.wave, 4.6, sin(_age * 12.0 + line.wave), Color(line.colour, fade))
