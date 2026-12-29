extends Camera2D
## Follows the Captain, shakes on hits and leans in on big ones.

@export var target: Node2D
## Bigger numbers bring the fight closer.
@export var closeness := 1.25

var _lean := 0.0
## An enemy flying across the room: the camera keeps both of them in view.
var _flyer: Node2D
var _flyer_time := 0.0
var _wide := 1.0
@onready var _height := position.y


func _ready() -> void:
	add_to_group(&"camera")


func watch(flyer: Node2D, seconds: float) -> void:
	_flyer = flyer
	_flyer_time = seconds


func _physics_process(delta: float) -> void:
	var middle := target.position.x
	var apart := 0.0
	_flyer_time -= delta
	if _flyer_time > 0.0 and is_instance_valid(_flyer):
		middle = (middle + _flyer.global_position.x) / 2.0
		apart = absf(target.position.x - _flyer.global_position.x)
	# Step back until both fit on the screen.
	_wide = lerpf(_wide, clampf(320.0 / (apart / 2.0 + 80.0) / closeness, 0.5, 1.0), 1.0 - exp(-26.0 * delta))
	position.x = lerpf(position.x, middle, 1.0 - exp(-(34.0 if _flyer_time > 0.0 else 6.0) * delta))
	# Look up a little when the Captain is high in the air.
	var rise := minf(0.0, target.position.y + 70.0) * 0.6
	position.y = lerpf(position.y, _height + rise, 1.0 - exp(-7.0 * delta))
	# Let go of the close-up once someone is flying away.
	var close := 0.0 if apart > 90.0 else Effects.zoom
	_lean = lerpf(_lean, close, 1.0 - exp(-22.0 * delta))
	offset = (Effects.focus - position) * minf(0.6, _lean * 1.6) + Vector2(randf_range(-1, 1), randf_range(-0.6, 0.6)) * Effects.shake
	zoom = Vector2.ONE * closeness * _wide * (1.0 + _lean)
