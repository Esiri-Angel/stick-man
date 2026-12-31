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
## The shove of a blow, which springs back.
var _shove := Vector2.ZERO
var _push := Vector2.ZERO
var _near := 0.0
@onready var _height := position.y


func _ready() -> void:
	add_to_group(&"camera")
	Effects.impact.connect(_on_impact)


func _on_impact(_at: Vector2, power: int, way: float, _damage: int, _who: Node2D) -> void:
	if power > 0:
		_push += Vector2(way * 130.0, 150.0 if way == 0.0 else -40.0) * (1.0 if power > 1 else 0.55)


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
	_push += (-_shove * 420.0 - _push * 24.0) * delta
	_shove += _push * delta
	offset += _shove
	# A touch closer while somebody is within arm's reach.
	var gap := 1000.0
	for foe: Node in get_tree().get_nodes_in_group(&"foes"):
		gap = minf(gap, (foe as Node2D).global_position.distance_to(target.global_position))
	_near = lerpf(_near, 0.07 if gap < 110.0 else 0.0, 1.0 - exp(-3.0 * delta))
	zoom = Vector2.ONE * closeness * _wide * (1.0 + _lean + _near)
