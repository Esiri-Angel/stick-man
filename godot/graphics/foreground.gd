class_name Foreground
extends Node2D
## Dark leaves and pipes close to the camera, sliding past faster than the fight. They
## stay below the floor line, so they never cover anybody.

var camera: Camera2D
var _clock := 0.0


func _ready() -> void:
	z_index = 65


func _process(delta: float) -> void:
	_clock += delta
	if visible and camera:
		position.x = -(camera.get_screen_center_position().x - 800.0) * 0.4
		queue_redraw()


func _draw() -> void:
	var dark := Color(0.015, 0.02, 0.055, 0.94)
	for i in 7:
		var x := 180.0 + i * 235.0
		var foot := Vector2(x, 62)
		for leaf in 8:
			var lean := (leaf - 3.5) * 0.3 + sin(_clock * 1.1 + i + leaf * 0.6) * 0.05
			var tip := foot + Vector2(sin(lean) * 1.4, -cos(lean)) * (44.0 - absf(leaf - 3.5) * 4.0)
			var side := (tip - foot).orthogonal().normalized() * 5.0
			var half := foot.lerp(tip, 0.55)
			draw_colored_polygon(PackedVector2Array([foot, half + side, tip, half - side]), dark)
		draw_rect(Rect2(x + 96, 46, 74, 9), dark)
		draw_rect(Rect2(x + 92, 43, 9, 15), dark)
