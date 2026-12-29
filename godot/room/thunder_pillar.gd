class_name ThunderPillar
extends Node2D
## A column of lightning as wide as a man is tall. It crashes down from the sky and stands there, roaring.

const TALL := 640.0
const LIFE := 0.7
const FALL := 0.07

var _age := 0.0


static func strike(from: Captain, at: Vector2) -> void:
	var pillar := ThunderPillar.new()
	pillar.z_index = 40
	pillar.add_to_group(&"blasts")
	from.get_parent().add_child(pillar)
	pillar.global_position = Effects.ground_under(at)
	Effects.quake(pillar.global_position)
	Effects.sound(&"crack")
	Effects.sound(&"finisher")
	Effects.shake = maxf(Effects.shake, 18.0)


func _process(delta: float) -> void:
	# It crashes down even while everyone else is frozen by the hit.
	_age += delta
	if _age > LIFE:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var down := minf(1.0, _age / FALL)
	var fade := clampf((LIFE - _age) / 0.3, 0.0, 1.0)
	var foot := Vector2(0, -TALL * (1.0 - down))
	var top := Vector2(0, -TALL)
	var beat := int(_age * 30.0)
	# The body of the column, with edges that shiver.
	var wide := (30.0 + 3.0 * sin(_age * 60.0)) * lerpf(0.25, 1.0, fade)
	for layer: Array in [[1.55, Color(Electric.BLUE, 0.22)], [1.0, Color(Electric.BLUE, 0.6)], [0.64, Color(0.6, 0.86, 1.0, 0.9)], [0.3, Color.WHITE]]:
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		for i in 17:
			var at := top.lerp(foot, i / 16.0)
			var shake := sin(i * 12.9 + beat * 4.7) * 6.0
			var half: float = wide * float(layer[0]) * (1.0 + 0.16 * sin(i * 7.7 + beat * 2.3))
			left.append(at + Vector2(shake - half, 0))
			right.append(at + Vector2(shake + half, 0))
		var shade: Color = layer[1]
		shade.a *= fade
		for i in 16:
			draw_primitive([left[i], right[i], right[i + 1], left[i + 1]], [shade, shade, shade, shade], PackedVector2Array())
	# Bolts winding round it.
	for k in 3:
		var side := Vector2((k - 1) * wide * 1.2, 0)
		Electric.draw(self, Electric.arc(top + side, foot - side * 0.6, 26.0, beat * 7 + k * 31, 6), 2.0 - 0.3 * k, fade)
	if down < 1.0:
		return
	# Where it strikes the ground.
	var grown := 1.0 - pow(1.0 - clampf((_age - FALL) / 0.3, 0.0, 1.0), 3.0)
	PowerUp.light(self, Vector2(0, -6), Vector2(150.0, 42.0), Color(Electric.BLUE, 0.6 * fade))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.22))
	for i in 2:
		Shine.ring(self, Vector2.ZERO, 30.0 + (110.0 + 60.0 * i) * grown, Color(0.55, 0.82, 1.0, fade * (1.0 - 0.35 * i)), 7.0)
	draw_set_transform(Vector2.ZERO)
	for i in 8:
		var way := Vector2(-1.0 if i < 4 else 1.0, -0.12 * (i % 4))
		Electric.draw(self, Electric.arc(Vector2(0, -4), way * (40.0 + 26.0 * (i % 4)) * (0.4 + 0.6 * grown), 11.0, beat * 5 + i, 4), 1.4, fade)
