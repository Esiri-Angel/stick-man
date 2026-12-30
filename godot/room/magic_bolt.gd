class_name MagicBolt
extends WeaponPower
## Lightning Blast: a bolt from the sky charges him for ten seconds. Sparks crawl over
## him, shock whoever stands close, and every punch and kick sends out a wave.

const LONG := 10.0

var _next := 0.62
var _arcs: Array[Dictionary] = []
var _waves: Array[Dictionary] = []


func start() -> void:
	for other in get_tree().get_nodes_in_group(&"lightning_charge"):
		other.remove_from_group(&"lightning_charge")
		other.queue_free()
	add_to_group(&"lightning_charge")
	captain.move_started.connect(_on_move)
	Effects.lightning(captain.global_position - Vector2(24, 320), captain.global_position - Vector2(0, 40), Color("91eaff"))
	Effects.lightning(captain.global_position + Vector2(40, -320), captain.global_position - Vector2(0, 20), Color("5ec8ff"))
	Effects.ring(captain.global_position - Vector2(0, 4), 130.0, 0.45, Color("91eaff"))
	Effects.shake = maxf(Effects.shake, 16.0)
	Effects.sound(&"crack")
	Effects.number(captain.global_position - Vector2(0, 112), "CHARGED!", Color("bff2ff"))


func _on_move(_title: String) -> void:
	if String(captain.move).begins_with("magic_") or _age < 0.2:
		return
	var at := captain.global_position + Vector2(captain.facing * 11.0, -31)
	_waves.append({at = at, born = _age})
	Effects.sound(&"spark")
	_shock(115.0, 15, 165.0)


func _shock(radius: float, damage: int, push: float) -> void:
	var from := captain.global_position - Vector2(0, 35)
	for foe: Node2D in captain.foes():
		var chest := foe.global_position - Vector2(0, 35)
		if chest.distance_to(from) < radius:
			_arcs.append({to = foe, born = _age})
			var side := signf(foe.global_position.x - captain.global_position.x)
			captain.rope_hit(foe, damage, side * push, 0.0, false)
			foe.electrify(0.5)


func run() -> void:
	if _age >= _next:
		_next += 0.62
		_shock(80.0, 8, 0.0)
	if _age >= LONG:
		queue_free()


func _jagged(from: Vector2, to: Vector2, wide: float, alpha: float) -> void:
	var across := (to - from).orthogonal().normalized()
	var points := PackedVector2Array([from])
	for i in range(1, 6):
		points.append(from.lerp(to, i / 6.0) + across * randf_range(-9.0, 9.0))
	points.append(to)
	draw_polyline(points, Color(0.37, 0.78, 1.0, 0.45 * alpha), wide * 3.0, true)
	draw_polyline(points, Color(1, 1, 1, alpha), wide, true)


func paint() -> void:
	var chest := captain.global_position - Vector2(0, 34)
	var fade := clampf((LONG - _age) * 1.2, 0.0, 1.0)
	PowerUp.light(self, chest, Vector2(40, 54), Color(0.45, 0.8, 1.0, (0.35 + 0.1 * sin(_age * 25.0)) * fade))
	for i in 4:
		var a := chest + Vector2(randf_range(-18, 18), randf_range(-30, 30))
		_jagged(a, a + Vector2(randf_range(-22, 22), randf_range(-26, 10)), 1.6, fade)
	# How much charge is left, under his feet.
	draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(1.0, 0.24), 0.0, captain.global_position))
	draw_arc(Vector2.ZERO, 34.0, -PI / 2.0, -PI / 2.0 + TAU * (1.0 - _age / LONG), 48, Color(0.57, 0.92, 1.0, 0.9), 5.0, true)
	draw_set_transform_matrix(get_global_transform().affine_inverse())
	for arc in _arcs:
		var age: float = _age - float(arc.born)
		if age < 0.17 and is_instance_valid(arc.to):
			_jagged(chest, (arc.to as Node2D).global_position - Vector2(0, 35), 3.0, 1.0 - age / 0.17)
	for wave in _waves:
		var age: float = _age - float(wave.born)
		if age < 0.34:
			var s := age / 0.34
			var r := lerpf(8.0, 115.0, 1.0 - pow(1.0 - s, 2.0))
			draw_arc(wave.at, r, 0, TAU, 48, Color(0.57, 0.92, 1.0, 1.0 - s), 7.0 * (1.0 - s) + 1.0, true)
			for i in 8:
				var out := Vector2.from_angle(i * TAU / 8.0 + float(wave.born))
				_jagged((wave.at as Vector2) + out * r * 0.6, (wave.at as Vector2) + out * r, 1.4, 1.0 - s)
