class_name FireGreat
extends FirePower
## Hold: a fireball taller than he is, rolled down the room until it hits something
## and goes off. Blue, it is half as big again.

var _at := Vector2.ZERO
var _r := 34.0
var _boom := -1.0


func start() -> void:
	super()
	_r = 50.0 if blue else 34.0
	_at = captain.global_position + Vector2(way * 34.0, -22.0 - _r)
	Effects.sound(&"finisher")
	Effects.shake = maxf(Effects.shake, 10.0)
	Effects.blaze(captain.global_position + Vector2(way * 30.0, 0), way)


func run() -> void:
	if _boom < 0.0:
		_at.x += way * (430.0 if blue else 480.0) / 60.0
		var floor_y := Effects.ground_under(Vector2(_at.x, captain.global_position.y - 10.0)).y
		_at.y = move_toward(_at.y, floor_y - _r * 0.85, 3.0)
		var struck := absf(_at.x - wall_x(way, 700.0)) < _r
		for foe: Node2D in captain.foes():
			if foe.global_position.distance_to(_at + Vector2(0, 32)) < _r + 16.0:
				struck = true
		if struck or _age > 1.1:
			_go_off()
	elif _age > _boom + 0.55:
		queue_free()


func _go_off() -> void:
	_boom = _age
	var wide := 150.0 if blue else 100.0
	for foe: Node2D in captain.foes():
		if (foe.global_position - Vector2(0, 32)).distance_to(_at) < wide:
			burn(foe, 130 if blue else 72, way * (330.0 if blue else 250.0), 640.0 if blue else 440.0, true)
	var floor_at := Effects.ground_under(_at)
	Effects.quake(floor_at)
	Effects.ring(_at, wide * 1.5, 0.45, flame[1])
	if blue:
		Effects.ring(_at, wide * 2.2, 0.6, flame[0])
		Effects.slam(floor_at)
	Effects.shake = maxf(Effects.shake, 24.0 if blue else 15.0)
	Effects.sound(&"crack")
	Effects.sound(&"heavy")


func paint() -> void:
	if _boom < 0.0:
		ball(_at, _r, Vector2(way, 0))
	else:
		burst(_at, 210.0 if blue else 140.0, (_age - _boom) / 0.55)
