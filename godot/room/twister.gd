class_name Twister
extends Node2D
## A tornado that runs along the ground, picks up everyone it meets and throws them out at the end.

const SPEED := 250.0

var way := 1.0
var captain: Captain
var data: Dictionary = {}
var life := 1.25

var _age := 0.0
var _caught: Array[Node2D] = []


static func send(from: Captain, at: Vector2, move: Dictionary) -> void:
	var twister := Twister.new()
	twister.captain = from
	twister.data = move
	twister.way = from.facing
	twister.life = 1.0 + 0.5 * float(move.get("power", 0.0))
	twister.add_to_group(&"blasts")
	from.get_parent().add_child(twister)
	twister.global_position = at
	Effects.tornado(twister, twister.life, 1.0 + 0.5 * float(move.get("power", 0.0)))


func _physics_process(delta: float) -> void:
	if Effects.hitstop > 0.0:
		return
	_age += delta
	var ray := PhysicsRayQueryParameters2D.create(global_position - Vector2(0, 20), global_position + Vector2(way * 26.0, -20), 1)
	if not get_world_2d().direct_space_state.intersect_ray(ray):
		global_position.x += way * SPEED * delta
	if int(_age * 30.0) % 3 == 0:
		Effects.kick_dust(global_position, -way, 1)
	get_tree().call_group(&"camera", &"watch", self, 0.3)
	for foe: Node2D in captain.foes():
		if not foe in _caught and absf(foe.global_position.x - global_position.x) < 34.0 and absf(foe.global_position.y - global_position.y) < 110.0:
			_caught.append(foe)
			captain.twister_hit(foe, data, way, false)
			foe.ride_wind(life - _age + 0.05, 1.0, true)
	for foe in _caught:
		# They go round inside it while it carries them along.
		if is_instance_valid(foe) and foe.is_inside_tree() and foe.is_airborne():
			foe.velocity.x = (global_position.x + sin(_age * 13.0) * 14.0 - foe.global_position.x) * 14.0
			foe.velocity.y = (global_position.y - 62.0 + sin(_age * 7.0) * 16.0 - foe.global_position.y) * 7.0
	if _age >= life:
		for foe in _caught:
			if is_instance_valid(foe) and foe.is_inside_tree():
				captain.twister_hit(foe, data, way, true)
		Effects.ring(global_position - Vector2(0, 40), 90.0, 0.3, WeaponArt.BREEZE)
		queue_free()
