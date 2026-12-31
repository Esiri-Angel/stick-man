class_name MagicTime
extends WeaponPower
## Time Stop: the enemy hangs exactly where they are while a great clock runs down.
## He carries on. Everything they were hit with happens when time starts again.

const LONG := 5.0

var _held: Array[Node2D] = []
var _tick := 0
## How many times each was struck while they could not move.
var _struck: Dictionary[Node2D, int] = {}


func start() -> void:
	for other in get_tree().get_nodes_in_group(&"magic_time"):
		(other as MagicTime).let_go()
		other.queue_free()
	add_to_group(&"magic_time")
	for foe: Node2D in captain.foes():
		_held.append(foe)
		foe.process_mode = Node.PROCESS_MODE_DISABLED
		foe.modulate = Color(0.6, 0.72, 1.0)
	captain.hit_landed.connect(_on_hit)
	Effects.ring(captain.global_position - Vector2(0, 30), 420.0, 0.7, Color("cfe0ff"))
	Effects.number(captain.global_position - Vector2(0, 110), "TIME STOP", Color("cfe0ff"))
	Effects.shake = maxf(Effects.shake, 10.0)
	Effects.sound(&"spark")


func _on_hit() -> void:
	for foe in _held:
		if is_instance_valid(foe) and foe.global_position.distance_to(captain.global_position) < 130.0:
			_struck[foe] = _struck.get(foe, 0) + 1


## All the blows land together when time starts again.
func _pay_out() -> void:
	for foe: Node2D in _struck:
		if is_instance_valid(foe) and foe.is_in_group(&"foes"):
			var times: int = _struck[foe]
			var side := signf(foe.global_position.x - captain.global_position.x)
			captain.rope_hit(foe, times * 6, side * minf(560.0, 110.0 + times * 55.0), minf(640.0, 170.0 + times * 60.0), true)
			Effects.number(foe.global_position - Vector2(0, 100), "%d AT ONCE!" % times, Color("cfe0ff"))
			Effects.shake = maxf(Effects.shake, 16.0)
			Effects.sound(&"crack")
	_struck.clear()


func let_go() -> void:
	for foe in _held:
		if is_instance_valid(foe):
			foe.process_mode = Node.PROCESS_MODE_INHERIT
			foe.modulate = Color.WHITE
	_held.clear()


func run() -> void:
	if int(_age) > _tick:
		_tick = int(_age)
		Effects.sound(&"hit")
	if _age >= LONG:
		let_go()
		_pay_out()
		Effects.ring(captain.global_position - Vector2(0, 30), 200.0, 0.4, Color("cfe0ff"))
		queue_free()


func _exit_tree() -> void:
	let_go()
	super()


func paint() -> void:
	var fade := minf(1.0, _age * 3.0) * clampf((LONG - _age) * 2.0, 0.0, 1.0)
	var floor_y := Effects.ground_under(captain.global_position - Vector2(0, 10)).y
	var at := Vector2(captain.global_position.x, floor_y - 118.0)
	draw_rect(Rect2(at + Vector2(-700, -400), Vector2(1400, 700)), Color(0.35, 0.45, 0.85, 0.13 * fade))
	var r := lerpf(20.0, 112.0, 1.0 - pow(1.0 - clampf(_age / 0.45, 0.0, 1.0), 3.0))
	var white := Color(0.9, 0.94, 1.0, 0.4 * fade)
	draw_arc(at, r, 0, TAU, 64, white, 4.0, true)
	draw_arc(at, r * 0.86, 0, TAU, 56, white, 1.6, true)
	for i in 60:
		var dir := Vector2.from_angle(i * TAU / 60.0)
		draw_line(at + dir * r * (0.86 if i % 5 == 0 else 0.93), at + dir * r * 0.98, white, 3.0 if i % 5 == 0 else 1.0, true)
	var left := clampf(_age / LONG, 0.0, 1.0)
	draw_line(at, at + Vector2.from_angle(-PI / 2.0 + left * TAU) * r * 0.78, Color(1, 1, 1, 0.75 * fade), 3.0, true)
	draw_line(at, at + Vector2.from_angle(-PI / 2.0 + left * TAU / 12.0) * r * 0.5, Color(1, 1, 1, 0.75 * fade), 6.0, true)
	draw_circle(at, 5.0, Color(1, 1, 1, fade), true, -1.0, true)
