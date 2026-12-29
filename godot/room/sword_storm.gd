class_name SwordStorm
extends Node2D
## Thin cuts of light that flash across a spot, one after another. Only pictures: the hits are in captain.gd.

const ONE := 0.2

var colour := Electric.BLUE
var cuts := 9
## How long until the last cut appears.
var spread := 0.2
var size := 60.0

var _age := 0.0
var _lines: Array[Dictionary] = []


static func flash(from: Node2D, at: Vector2, amount: int, big: float, seconds: float, light: Color, behind := false) -> void:
	var storm := SwordStorm.new()
	storm.cuts = amount
	storm.size = big
	storm.spread = seconds
	storm.colour = light
	storm.z_index = 0 if behind else 70
	storm.add_to_group(&"blasts")
	var shine := CanvasItemMaterial.new()
	shine.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	storm.material = shine
	from.get_parent().add_child(storm)
	if behind:
		# He stays clear in the middle of it.
		from.get_parent().move_child(storm, from.get_index())
	storm.global_position = at


func _ready() -> void:
	for i in cuts:
		var angle := i * 2.4 + randf_range(-0.3, 0.3)
		_lines.append({at = Vector2.from_angle(randf() * TAU) * size * randf_range(0.0, 0.35), angle = angle, bend = randf_range(-0.22, 0.22), long = size * randf_range(0.85, 1.25), start = spread * i / maxf(1.0, cuts - 1.0)})


func _process(delta: float) -> void:
	if Effects.hitstop <= 0.0:
		_age += delta
	if _age > spread + ONE:
		queue_free()
	queue_redraw()


func _draw() -> void:
	for line in _lines:
		var t: float = (_age - line.start) / ONE
		if t < 0.0 or t > 1.0:
			continue
		# It races across, then thins out.
		var front := minf(1.0, t * 5.0)
		var wide := 2.6 * (1.0 - t)
		var side := Vector2.from_angle(line.angle)
		# A soft blue edge first, then the white heart. Both run out to a point.
		for layer: Array in [[3.2, Color(colour, 0.4 * (1.0 - t))], [1.0, Color(1, 1, 1, 0.95)]]:
			var shade: Color = layer[1]
			var upper := Vector2.ZERO
			var lower := Vector2.ZERO
			for k in 13:
				var s := -1.0 + 2.0 * front * k / 12.0
				var bow: float = (1.0 - s * s) * line.bend * line.long
				var spot: Vector2 = line.at + side * s * line.long + side.orthogonal() * bow
				var fat: float = (1.0 - s * s) * wide * layer[0]
				var above := spot + side.orthogonal() * fat
				var below := spot - side.orthogonal() * fat
				if k > 0:
					draw_primitive([upper, above, below, lower], [shade, shade, shade, shade], PackedVector2Array())
				upper = above
				lower = below
