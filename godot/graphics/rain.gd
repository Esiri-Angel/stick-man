class_name Rain
extends Node2D
## Rain falling in front of and behind the fight, with little splashes on the floor.

var camera: Camera2D
var _clock := 0.0


func _ready() -> void:
	z_index = 60


func _process(delta: float) -> void:
	_clock += delta
	if visible:
		queue_redraw()


func _draw() -> void:
	if not camera:
		return
	var middle := camera.get_screen_center_position()
	var drops := PackedVector2Array()
	for i in GFX.pick(0, 40, 85, 140):
		var x := middle.x - 420.0 + fposmod(i * 97.13 - _clock * 90.0, 840.0)
		var y := middle.y - 240.0 + fposmod(i * 53.71 + _clock * (520.0 + i % 7 * 40.0), 340.0)
		if y > 0.0:
			continue
		drops.append(Vector2(x, y))
		drops.append(Vector2(x - 3.0, minf(0.0, y + 15.0)))
	if drops.size() > 1:
		draw_multiline(drops, Color(0.7, 0.82, 1.0, 0.26), 0.8)
	for i in GFX.pick(0, 8, 16, 26):
		var t := fposmod(_clock * 2.4 + i * 0.373, 1.0)
		var round_number := floorf(_clock * 2.4 + i * 0.373)
		var x := middle.x - 320.0 + fposmod(i * 211.7 + round_number * 137.3, 640.0)
		if x < 350.0 or x > 1250.0:
			continue
		draw_set_transform(Vector2(x, 1.0 + fposmod(i * 3.1, 9.0)), 0.0, Vector2(1.0, 0.3))
		draw_arc(Vector2.ZERO, 1.0 + t * 6.0, PI, TAU, 8, Color(0.75, 0.86, 1.0, 0.5 * (1.0 - t)), 1.0)
		draw_set_transform(Vector2.ZERO)
