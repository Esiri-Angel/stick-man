class_name MagicAllies
extends WeaponPower
## Shadow Clone and Raise the Fallen: seven who fight beside him. The clones burst out
## of ink around him; the fallen climb up out of golden circles.

const COUNT := 7
const STRIKES: Array[StringName] = [&"jab", &"cross", &"hook", &"front_kick"]

var _allies: Array[Dictionary] = []
var _raised := false
var _life := 12.0
var _colour := Color("9d7bff")


func start() -> void:
	_raised = data.special == &"mraise"
	var group := &"magic_raise" if _raised else &"magic_clone"
	for other in get_tree().get_nodes_in_group(group):
		other.queue_free()
	add_to_group(group)
	z_index = 2
	if _raised:
		_life = 18.0
		_colour = Color("ffcf6b")
	for i in COUNT:
		var side := 1.0 if i % 2 == 0 else -1.0
		var x := captain.global_position.x + side * (28.0 + i * (22.0 if _raised else 13.0))
		x = clampf(x, wall_x(-1.0, 340.0) + 16.0, wall_x(1.0, 340.0) - 16.0)
		var at := Effects.ground_under(Vector2(x, captain.global_position.y - 20.0))
		_allies.append({at = at, side = side, anim = &"walk", time = 0.0, next = randf_range(0.0, 0.5), struck = false, born = i * (0.12 if _raised else 0.02), face = way})
		Effects.kick_dust(at, side, 5)
	Effects.shake = maxf(Effects.shake, 10.0)
	Effects.sound(&"heavy")
	Effects.number(captain.global_position - Vector2(0, 110), "RISE!" if _raised else "SHADOWS!", _colour.lightened(0.3))


func run() -> void:
	var prey := nearest(2000.0)
	var figure := captain.figure
	for i in _allies.size():
		var ally := _allies[i]
		var age: float = _age - float(ally.born)
		if age < 0.0:
			continue
		if _raised and age < 0.9:
			ally.anim = &"get_up"
			ally.time = figure.length_of(&"get_up") * age / 0.9
			continue
		ally.time += 1.0 / 60.0
		var at: Vector2 = ally.at
		# Each takes its own place around the enemy.
		var goal := at.x
		if prey:
			goal = prey.global_position.x + float(ally.side) * (30.0 + (i / 2) * 9.0)
		if ally.anim in STRIKES:
			if not ally.struck and float(ally.time) >= figure.marker(ally.anim, &"hit"):
				ally.struck = true
				if prey and absf(prey.global_position.x - at.x) < 90.0 and at.y - prey.global_position.y < 120.0:
					captain.ally_hit(prey, 10 if _raised else 9, _colour)
			if float(ally.time) >= figure.length_of(ally.anim):
				ally.anim = &"walk"
				ally.time = 0.0
				ally.next = randf_range(0.15, 0.7)
		elif absf(goal - at.x) > 4.0:
			ally.at.x = move_toward(at.x, goal, (110.0 if _raised else 190.0) / 60.0)
			ally.face = signf(goal - at.x)
			ally.anim = &"walk"
		elif prey:
			ally.anim = &"idle"
			ally.face = signf(prey.global_position.x - at.x)
			ally.next -= 1.0 / 60.0
			if float(ally.next) <= 0.0:
				ally.anim = STRIKES[randi() % STRIKES.size()]
				ally.time = 0.0
				ally.struck = false
	if _age >= _life:
		for ally in _allies:
			Effects.kick_dust(ally.at, 1.0, 6)
		queue_free()


func paint() -> void:
	var figure := captain.figure
	var fade := clampf((_life - _age) * 1.5, 0.0, 1.0)
	for ally in _allies:
		var age: float = _age - float(ally.born)
		if age < 0.0:
			continue
		var at: Vector2 = ally.at
		var anim: StringName = ally.anim
		var long := figure.length_of(anim)
		var when := fposmod(float(ally.time), long) if anim in [&"walk", &"idle"] else minf(float(ally.time), long)
		var pose := figure.pose_at(anim, when)
		var xf := figure.figure_transform(pose[&"turn"])
		xf.x *= float(ally.face) * figure.facing
		xf.origin = at
		# A circle or a splash of ink under their feet.
		draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(1.0, 0.22), 0.0, at))
		if _raised:
			var glow := clampf(1.0 - (age - 0.9), 0.25, 1.0) * fade
			draw_arc(Vector2.ZERO, 26.0, 0, TAU, 32, Color(_colour, glow), 4.0, true)
			draw_arc(Vector2.ZERO, 17.0, _age * 2.0, _age * 2.0 + 4.0, 20, Color(_colour, glow), 3.0, true)
		else:
			draw_circle(Vector2.ZERO, 17.0, Color(0.16, 0.08, 0.31, 0.6 * fade), true, -1.0, true)
		draw_set_transform_matrix(get_global_transform().affine_inverse())
		if age < 0.45:
			var k := 1.0 - age / 0.45
			if _raised:
				draw_colored_polygon(PackedVector2Array([at + Vector2(-10, -180), at + Vector2(10, -180), at + Vector2(22, 0), at + Vector2(-22, 0)]), Color(_colour, 0.45 * k))
			else:
				for j in 5:
					draw_circle(at + Vector2((j - 2) * 11.0, -18.0 - 40.0 * (1.0 - k) - (j % 2) * 16.0), 11.0 * k, Color(0.16, 0.08, 0.31, k), true, -1.0, true)
		var body := Color("3a2470") if not _raised else Color("8a6a2c")
		_shadow(Stickman.solve(pose), xf, Color(body, 0.95 * fade), Color(_colour, fade))
		# Burning eyes.
		var head := at + Vector2(float(ally.face) * 5.0, -55.0)
		if anim != &"get_up":
			draw_circle(head, 2.6, Color(_colour.lightened(0.5), fade), true, -1.0, true)


## A plain shadow of him: a few thick lines. Seven full figures were too much for a phone.
func _shadow(j: Dictionary[StringName, Vector2], xf: Transform2D, body: Color, rim: Color) -> void:
	var back := [xf * j.hip, xf * j.knee_b, xf * j.ankle_b]
	var front := [xf * j.hip, xf * j.knee_f, xf * j.ankle_f]
	var arm_b := [xf * j.shoulder, xf * j.elbow_b, xf * j.hand_b]
	var arm_f := [xf * j.shoulder, xf * j.elbow_f, xf * j.hand_f]
	var torso := [xf * j.hip, xf * j.mid, xf * j.neck]
	var head: Vector2 = xf * j.head
	for layer: Array in [[rim, 2.4], [body, 0.0]]:
		var colour: Color = layer[0]
		var more: float = layer[1]
		for part: Array in [[back, 5.5], [arm_b, 4.5], [torso, 10.0], [front, 5.5], [arm_f, 4.5]]:
			draw_polyline(PackedVector2Array(part[0]), colour, float(part[1]) + more)
		draw_circle(head, 7.0 + more / 2.0, colour)
