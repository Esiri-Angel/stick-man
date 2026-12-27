extends Camera2D
## Follows the Captain, shakes on hits and leans in on big ones.

@export var target: Node2D


func _physics_process(delta: float) -> void:
	position.x = lerpf(position.x, target.position.x, 1.0 - exp(-6.0 * delta))
	offset = Vector2(randf_range(-1, 1), randf_range(-0.6, 0.6)) * Effects.shake
	zoom = Vector2.ONE * (1.0 + Effects.zoom)
