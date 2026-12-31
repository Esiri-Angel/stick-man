class_name StaffMonks
extends WeaponPower
## Echo Monks: copies of him made of light leap in from every side, one after another,
## and then three of them strike at once.

## When each one strikes, where it comes from, which way it faces and its strike.
const ECHOES := [
	[0.16, Vector2(-62, 0), 1.0, &"staff_thrust"],
	[0.30, Vector2(62, 0), -1.0, &"staff_lift"],
	[0.44, Vector2(-40, -70), 1.0, &"staff_crush"],
	[0.56, Vector2(58, -40), -1.0, &"staff_thrust"],
	[0.68, Vector2(-70, -26), 1.0, &"staff_wheel"],
	[1.0, Vector2(-60, 0), 1.0, &"staff_crush"],
	[1.0, Vector2(60, 0), -1.0, &"staff_crush"],
	[1.0, Vector2(0, -92), 1.0, &"staff_fall"],
]
const COME := 0.16
const STAY := 0.22

var _spot := Vector2.ZERO
var _prey: Node2D
var _done := 0


func start() -> void:
	_prey = nearest(float(data.reach))
	_spot = _prey.global_position if _prey else captain.global_position + Vector2(way * 120.0, 0)


func run() -> void:
	if is_instance_valid(_prey) and _done < ECHOES.size() - 1 and _prey.is_in_group(&"foes"):
		_spot = _prey.global_position
	while _done < ECHOES.size() and _age >= ECHOES[_done][0]:
		var last := _done >= ECHOES.size() - 3
		var final := _done == ECHOES.size() - 1
		if not last or final:
			for foe: Node2D in captain.foes():
				var gap: Vector2 = foe.global_position - _spot
				if absf(gap.x) > 60.0 or absf(gap.y) > float(data.high):
					continue
				if final:
					captain.rope_hit(foe, data.damage, way * data.push, data.up, true)
					Effects.number(foe.global_position - Vector2(0, 100), data.cheer, shades[0])
				else:
					# Each blow keeps them up for the next one.
					captain.rope_hit(foe, data.small.damage, 0.0, 190.0, false)
		if final:
			Effects.quake(Effects.ground_under(_spot - Vector2(0, 10)))
			Effects.shake = maxf(Effects.shake, 18.0)
			Effects.sound(&"crack")
			for i in 3:
				Effects.ring(_spot - Vector2(0, 30), 60.0 + i * 34.0, 0.3 + i * 0.06, shades[1])
		else:
			Effects.sound(&"whoosh")
		_done += 1
	if _age > ECHOES[-1][0] + STAY + 0.1:
		queue_free()


func paint() -> void:
	var figure := captain.figure
	for i in ECHOES.size():
		var echo: Array = ECHOES[i]
		var time: float = _age - float(echo[0])
		if time < -COME or time > STAY:
			continue
		var s := clampf(1.0 + time / COME, 0.0, 1.0)
		var from: Vector2 = echo[1]
		var side: float = echo[2]
		# They fly in from further out and arrive as the blow lands.
		var at := _spot + from + (from.normalized() * 70.0 + Vector2(0, -40)) * (1.0 - s) * (1.0 - s)
		var anim: StringName = echo[3]
		var pose := figure.pose_at(anim, figure.marker(anim, &"hit_end") * s)
		var xf := figure.figure_transform(pose[&"turn"])
		xf.x *= side * figure.facing
		xf.origin = at
		var fade := minf(1.0, s * 2.0) * clampf((STAY - time) / 0.14, 0.0, 1.0)
		PowerUp.light(self, at - Vector2(0, 34), Vector2(44, 56), Color(shades[1], 0.5 * fade))
		figure.paint(self, Stickman.solve(pose), xf, Color(shades[1].lightened(0.35), 0.85 * fade), Color(shades[2], 0.9 * fade))
		draw_set_transform_matrix(get_global_transform().affine_inverse())
		if time >= 0.0 and time < 0.1:
			Shine.sparkle(self, _spot - Vector2(0, 34) + from * 0.2, 42.0 * (1.0 - time * 10.0), Color.WHITE, i * 0.7)
