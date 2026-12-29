class_name WolfJaws
extends Node2D
## The head of a spirit wolf, made of the light of the blades. It opens wide round the enemy and snaps shut.

const OPEN := 0.17
const SNAP := 0.07
const LIFE := 1.35

var shades: Array[Color] = []
var _age := 0.0
var _bitten := false


static func bite(from: Captain, at: Vector2) -> void:
	var jaws := WolfJaws.new()
	jaws.shades = Shine.of(from.weapon)
	jaws.z_index = 45
	jaws.add_to_group(&"blasts")
	from.get_parent().add_child(jaws)
	jaws.global_position = at
	jaws.scale.x = from.facing
	Effects.sound(&"whoosh")


func _process(delta: float) -> void:
	# It bites even while everyone else is frozen by the hit.
	_age += delta
	if not _bitten and _age >= OPEN + SNAP:
		_bitten = true
		Effects.sound(&"finisher")
		Effects.sound(&"crack")
		Effects.shake = maxf(Effects.shake, 18.0)
		Effects.ring(global_position, 90.0, 0.35, shades[1])
	if _age > LIFE:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var fade := clampf(minf(_age / 0.08, (LIFE - _age) / 0.3), 0.0, 1.0)
	var wide := 0.75 * (1.0 - clampf((_age - OPEN) / SNAP, 0.0, 1.0))
	var size := 0.95 + 0.4 * minf(1.0, _age / OPEN)
	var hinge := Vector2(-46, 0) * size
	PowerUp.light(self, Vector2.ZERO, Vector2(120, 100) * size, Color(shades[2], 0.45 * fade))
	# The head on top and the lower jaw both turn round the hinge.
	_half(hinge, -wide, size, fade, true)
	_half(hinge, wide * 0.8, size, fade, false)
	if _bitten:
		var k := clampf(1.0 - (_age - OPEN - SNAP) / 0.22, 0.0, 1.0)
		Shine.sparkle(self, Vector2(20, 0), 90.0 * k, Color(1, 1, 1, k), 0.4)


func _half(hinge: Vector2, turn: float, size: float, fade: float, upper: bool) -> void:
	draw_set_transform(hinge, turn, Vector2(size, size))
	var shape := PackedVector2Array([Vector2(0, -3), Vector2(94, -6), Vector2(100, -18), Vector2(90, -28), Vector2(62, -32), Vector2(44, -48), Vector2(30, -52),
		Vector2(10, -82), Vector2(2, -52), Vector2(-12, -62), Vector2(-16, -40), Vector2(-36, -40), Vector2(-24, -24), Vector2(-46, -14), Vector2(-22, -6)])
	if not upper:
		shape = PackedVector2Array([Vector2(0, 3), Vector2(86, 6), Vector2(88, 16), Vector2(66, 26), Vector2(34, 30), Vector2(12, 42), Vector2(8, 28), Vector2(-14, 36), Vector2(-14, 18), Vector2(-34, 16), Vector2(-20, 6)])
	draw_colored_polygon(shape, Color(shades[2], 0.82 * fade))
	var rim := shape.duplicate()
	rim.append(shape[0])
	draw_polyline(rim, Color(shades[1], 0.5 * fade), 9.0, true)
	draw_polyline(rim, Color(shades[0], fade), 2.6, true)
	# Teeth, with a long fang near the front.
	var down := 1.0 if upper else -1.0
	for i in 8:
		var x := 14.0 + i * 10.0
		var long := 22.0 if i == 6 else (15.0 if i == 0 else 9.0 + 2.0 * (i % 2))
		var root := -4.0 if upper else 4.0
		draw_colored_polygon(PackedVector2Array([Vector2(x - 4.5, root), Vector2(x + 1.0, root + down * long), Vector2(x + 4.5, root)]), Color(1, 1, 1, fade))
	if upper:
		draw_colored_polygon(PackedVector2Array([Vector2(28, -34), Vector2(52, -36), Vector2(42, -27)]), Color(1, 1, 1, fade))
		PowerUp.light(self, Vector2(41, -33), Vector2.ONE * 20.0, Color(1, 0.9, 0.5, fade))
		draw_circle(Vector2(93, -20), 4.0, Color(shades[0], fade), true, -1.0, true)
		for k in 3:
			draw_line(Vector2(56 + k * 9, -24), Vector2(66 + k * 9, -14), Color(shades[0], 0.6 * fade), 1.6, true)
	draw_set_transform(Vector2.ZERO)
