class_name BladeCut
extends Node2D
## One huge solid cut of light: it snaps across, hangs for a moment and thins away.
## Two of them crossed make the twin blades' mark.

const SNAP := 0.06

var shades: Array[Color] = []
var long := 80.0
var wide := 9.0
var life := 0.3
var _age := 0.0


static func slash(from: Captain, at: Vector2, angle: float, length: float, thick: float, stays: float) -> void:
	var cut := BladeCut.new()
	cut.shades = Shine.of(from.weapon)
	cut.long = length
	cut.wide = thick
	cut.life = stays
	cut.z_index = 40
	cut.add_to_group(&"blasts")
	from.get_parent().add_child(cut)
	cut.global_position = at
	cut.rotation = angle


func _process(delta: float) -> void:
	# The cuts keep coming while everyone else is frozen by a hit.
	_age += delta
	if _age > life:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var out := minf(1.0, _age / SNAP)
	var k := clampf((life - _age) / (life * 0.6), 0.0, 1.0)
	var from := Vector2(-long, 0)
	var to := Vector2(lerpf(-long, long, out), 0)
	var middle := from.lerp(to, 0.5)
	for layer: Array in [[2.3, Color(shades[2], 0.3)], [1.35, Color(shades[2], 0.85)], [0.85, shades[1]], [0.34, Color.WHITE]]:
		var half: float = wide * float(layer[0]) * k
		if half < 0.2 or to.x - from.x < 3.0:
			continue
		var shade: Color = layer[1]
		draw_colored_polygon(PackedVector2Array([from, middle + Vector2(0, -half), to, middle + Vector2(0, half)]), shade)
	Shine.sparkle(self, to, 16.0 * k, Color(1, 1, 1, k), _age * 14.0)
