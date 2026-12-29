class_name BombBlast
extends Node2D
## The explosion of light when the Captain punches the ground. Only pictures: the hits are in captain.gd.

const LIFE := 0.75

var radius := 100.0
var colour := Color.WHITE

var _age := 0.0
var _cracks: Array[PackedVector2Array] = []


static func burst(from: Node2D, at: Vector2, size: float, light_colour: Color) -> void:
	var blast := BombBlast.new()
	blast.radius = size
	blast.colour = light_colour
	blast.add_to_group(&"blasts")
	var shine := CanvasItemMaterial.new()
	shine.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	blast.material = shine
	# Behind the Captain, so he stays clear in the middle of it.
	from.get_parent().add_child(blast)
	from.get_parent().move_child(blast, from.get_index())
	blast.global_position = at


func _ready() -> void:
	for i in 9:
		var line := PackedVector2Array([Vector2.ZERO])
		var way := (i / 8.0 * 2.0 - 1.0)
		for k in range(1, 6):
			line.append(Vector2(way * radius * k / 5.0, 1.0 + (i % 3) * 5.0 * k / 5.0) + Vector2(randf_range(-7, 7), randf_range(-2.5, 2.5)))
		_cracks.append(line)


func _process(delta: float) -> void:
	if Effects.hitstop <= 0.0:
		_age += delta
	if _age >= LIFE:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var t := minf(0.999, _age / LIFE)
	var fade := 1.0 - t
	var out := 1.0 - pow(1.0 - minf(1.0, t * 1.7), 3.0)
	# Glowing cracks in the ground.
	for line in _cracks:
		draw_polyline(line, Color(colour, fade * 0.9), 3.0 * fade + 0.5, true)
		draw_polyline(line, Color(1, 1, 1, fade * 0.8), 1.2 * fade, true)
	# A dome of light that swells and thins out.
	PowerUp.light(self, Vector2.ZERO, Vector2(radius * 1.35, 16.0), Color(colour, fade))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.82))
	for layer: Array in [[1.0, 5.0, 0.7], [0.93, 9.0, 0.3], [0.8, 14.0, 0.14]]:
		draw_arc(Vector2.ZERO, radius * out * layer[0], PI, TAU, 40, Color(colour.lightened(0.35), pow(fade, 1.5) * layer[2]), layer[1] * fade + 0.5, true)
	draw_set_transform(Vector2.ZERO)
	# Walls of flame running outwards on both sides.
	for i in 22:
		var side := -1.0 if i % 2 else 1.0
		var place := (i / 2 + 0.5) / 11.0
		var here := clampf((out - place * 0.8) * 4.0, 0.0, 1.0) * clampf((1.0 - t) * 1.6 - place * 0.35, 0.0, 1.0)
		if here <= 0.0:
			continue
		var tall := (34.0 + 26.0 * sin(i * 2.3 + _age * 22.0)) * here * (1.25 - place * 0.6) * radius / 100.0
		var at := Vector2(side * radius * place, -tall * 0.7)
		PowerUp.light(self, at, Vector2(9.0 + tall * 0.22, tall), Color(colour, here * 0.75))
		PowerUp.light(self, at + Vector2(0, tall * 0.3), Vector2(4.0 + tall * 0.08, tall * 0.55), Color(colour.lightened(0.6), here * 0.35))
	# The first flash.
	var flash := maxf(0.0, 1.0 - t * 5.0)
	PowerUp.light(self, Vector2(0, -20), Vector2.ONE * radius * (0.5 + 0.4 * flash), Color(colour.lightened(0.3), flash * 0.6))
