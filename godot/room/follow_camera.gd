extends Camera2D
## Follows the Captain, shakes on hits and leans in on big ones.

@export var target: Node2D
## Bigger numbers bring the fight closer.
@export var closeness := 1.25

var _lean := 0.0
@onready var _height := position.y


func _physics_process(delta: float) -> void:
	position.x = lerpf(position.x, target.position.x, 1.0 - exp(-6.0 * delta))
	# Look up a little when the Captain is high in the air.
	var rise := minf(0.0, target.position.y + 70.0) * 0.6
	position.y = lerpf(position.y, _height + rise, 1.0 - exp(-7.0 * delta))
	_lean = lerpf(_lean, Effects.zoom, 1.0 - exp(-22.0 * delta))
	offset = (Effects.focus - position) * minf(0.6, _lean * 1.6) + Vector2(randf_range(-1, 1), randf_range(-0.6, 0.6)) * Effects.shake
	zoom = Vector2.ONE * closeness * (1.0 + _lean)
