class_name MagicBless
extends WeaponPower
## Bless: he rises in a pillar of light, wings open, and whoever the wave reaches
## goes down on their knees to pray.

const WAVE := 0.36
const SPREAD := 0.3
const RANGE := 280.0
const PRAY := 5.0

var _kneeling: Array[Node2D] = []
var _from := Vector2.ZERO
var _spoken := false


func start() -> void:
	for other in get_tree().get_nodes_in_group(&"magic_bless"):
		(other as MagicBless).let_go()
		other.queue_free()
	add_to_group(&"magic_bless")
	_from = captain.global_position
	Effects.sound(&"spark")


func let_go() -> void:
	for foe in _kneeling:
		if is_instance_valid(foe):
			foe.process_mode = Node.PROCESS_MODE_INHERIT
			foe.reset()
	_kneeling.clear()


func run() -> void:
	if _age >= WAVE and not _spoken:
		_spoken = true
		Effects.sound(&"twinkle")
		Effects.shake = maxf(Effects.shake, 8.0)
		Effects.number(_from - Vector2(0, 120), "BLESS", Color("ffe7a3"))
	if _spoken and _age < WAVE + SPREAD:
		var reach := RANGE * (_age - WAVE) / SPREAD
		for foe: Node2D in captain.foes():
			if not foe in _kneeling and not foe.is_frozen() and foe.global_position.distance_to(_from) <= reach + 20.0:
				_kneeling.append(foe)
				foe.velocity = Vector2.ZERO
				foe.global_position = Effects.ground_under(foe.global_position - Vector2(0, 10))
				foe.figure.play(&"pray", 0.2, true)
				foe.process_mode = Node.PROCESS_MODE_DISABLED
				Effects.number(foe.global_position - Vector2(0, 80), "PRAYING", Color("ffe7a3"))
	for foe in _kneeling:
		if is_instance_valid(foe):
			foe.figure.advance(1.0 / 60.0)
	if _age >= WAVE + PRAY:
		let_go()
		queue_free()


func _exit_tree() -> void:
	let_go()
	super()


func paint() -> void:
	var up := clampf(_age / WAVE, 0.0, 1.0)
	var u := up if _age < 0.75 else clampf(1.0 - (_age - 0.75) / 0.3, 0.0, 1.0)
	var chest := captain.global_position - Vector2(0, 56.0 if _age < 0.75 else 32.0)
	if u > 0.0:
		var floor_y := Effects.ground_under(_from - Vector2(0, 10)).y
		for width: float in [34.0, 24.0, 12.0]:
			draw_colored_polygon(PackedVector2Array([Vector2(chest.x - width * 1.4, floor_y - 340.0), Vector2(chest.x + width * 1.4, floor_y - 340.0), Vector2(chest.x + width, floor_y), Vector2(chest.x - width, floor_y)]), Color(1.0, 0.92, 0.66, 0.2 * u))
		for i in 12:
			var dir := Vector2.from_angle(i * TAU / 12.0 + _age * 0.8)
			var long := (70.0 if i % 2 else 100.0) * u
			draw_colored_polygon(PackedVector2Array([chest + dir.rotated(-0.3) * 14.0, chest + dir * long, chest + dir.rotated(0.3) * 14.0]), Color(1.0, 0.94, 0.68, 0.45 * u))
		var open := 0.35 + 0.65 * clampf((_age - WAVE) / 0.12, 0.0, 1.0)
		for side: float in [-1.0, 1.0]:
			for i in 6:
				var tilt := lerpf(2.2, 0.7 + i * 0.26, open) * side
				var root := chest + Vector2(side * 5.0, -6)
				var long := (84.0 - i * 9.0) * u
				var out := Vector2.UP.rotated(tilt)
				var across := out.orthogonal() * 8.0
				draw_colored_polygon(PackedVector2Array([root, root + out * long * 0.55 + across, root + out * long, root + out * long * 0.55 - across]), Color(1.0, 0.98, 0.9, 0.85 - i * 0.07) if i % 2 == 0 else Color(1.0, 0.9, 0.62, 0.8 - i * 0.07))
	if _spoken and _age < WAVE + SPREAD + 0.25:
		var s := clampf((_age - WAVE) / SPREAD, 0.0, 1.0)
		var k := clampf(1.0 - (_age - WAVE - SPREAD) / 0.25, 0.0, 1.0)
		draw_arc(_from - Vector2(0, 40), RANGE * s, 0, TAU, 72, Color(1.0, 0.91, 0.62, 0.55 * k), 16.0, true)
		draw_arc(_from - Vector2(0, 40), RANGE * s, 0, TAU, 72, Color(1, 1, 1, k), 4.0, true)
	# Rings of light under everyone praying.
	for foe in _kneeling:
		if is_instance_valid(foe):
			draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(1.0, 0.22), 0.0, foe.global_position))
			draw_arc(Vector2.ZERO, 36.0, 0, TAU, 40, Color(1.0, 0.9, 0.6, 0.9), 4.0, true)
			draw_arc(Vector2.ZERO, 26.0, 0, TAU, 32, Color(1.0, 0.9, 0.6, 0.6), 2.6, true)
			draw_set_transform_matrix(get_global_transform().affine_inverse())
			PowerUp.light(self, foe.global_position - Vector2(0, 30), Vector2(30, 46), Color(1.0, 0.9, 0.6, 0.35))
