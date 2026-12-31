class_name RopeSerpents
extends WeaponPower
## Serpent Pit: he drives the dart into the floor, and great serpents of light burst up under the enemy.

## When each serpent strikes, how far to the side it comes from, and how big it is.
const BITES := [[0.16, -44.0, 1.0], [0.4, 44.0, 1.0], [0.74, 0.0, 1.7]]
const END := 1.35

var _pit := Vector2.ZERO
var _stab := Vector2.ZERO
var _done := 0


func start() -> void:
	_stab = Effects.ground_under(captain.global_position + Vector2(way * 34.0, -10))
	var prey := nearest(float(data.reach))
	_pit = Effects.ground_under(prey.global_position - Vector2(0, 10) if prey else captain.global_position + Vector2(way * 110.0, -10))
	Effects.quake(_stab)
	Effects.sound(&"heavy")


func run() -> void:
	if _done < BITES.size() and _age >= BITES[_done][0]:
		var big := _done == BITES.size() - 1
		Effects.kick_dust(_pit + Vector2(BITES[_done][1], 0), 1.0, 8)
		Effects.kick_dust(_pit + Vector2(BITES[_done][1], 0), -1.0, 8)
		Effects.sound(&"finisher" if big else &"whoosh")
		for foe: Node2D in captain.foes():
			var gap: Vector2 = foe.global_position - _pit
			if absf(gap.x) > 80.0 or gap.y < -float(data.high) - 60.0:
				continue
			if big:
				captain.rope_hit(foe, data.damage, way * 60.0, data.up, true)
				Effects.number(foe.global_position - Vector2(0, 100), data.cheer, shades[0])
			else:
				captain.rope_hit(foe, data.small.damage, 0.0, 330.0, false)
		if big:
			Effects.quake(_pit)
			Effects.shake = maxf(Effects.shake, 18.0)
		_done += 1
	if _age >= END:
		queue_free()


func paint() -> void:
	var fade := clampf((END - _age) / 0.3, 0.0, 1.0)
	cord(hand(), _stab, 10.0, 3.0 * fade)
	dart(_stab - Vector2(0, 8), Vector2(0, 1), 1.0)
	# The dark pool they rise from.
	draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(1.0, 0.2), 0.0, _pit))
	var open := minf(1.0, _age / 0.14) * fade
	draw_circle(Vector2.ZERO, 86.0 * open, Color(0.04, 0.03, 0.08, 0.75 * open), true, -1.0, true)
	draw_arc(Vector2.ZERO, 86.0 * open, 0, TAU, 56, Color(shades[1], open), 6.0, true)
	draw_arc(Vector2.ZERO, 58.0 * open, _age * 7.0, _age * 7.0 + 4.4, 40, Color(1, 1, 1, 0.7 * open), 3.0, true)
	draw_set_transform_matrix(get_global_transform().affine_inverse())
	for bite: Array in BITES:
		_serpent(bite[0], bite[1], bite[2])


func _serpent(strikes: float, side: float, size: float) -> void:
	var time := _age - strikes + 0.09
	var lasts := 0.34 * size + 0.1
	if time < 0.0 or time > lasts:
		return
	var rise := 1.0 - pow(1.0 - minf(1.0, time / 0.14), 3.0)
	var fade := clampf((lasts - time) / 0.16, 0.0, 1.0)
	var root := _pit + Vector2(side, 0)
	var tall := 74.0 * size * rise
	var spine := PackedVector2Array()
	for i in 17:
		var s := i / 16.0
		spine.append(root + Vector2(sin(s * 5.5 + _age * 9.0 + side) * 20.0 * size * (1.0 - s * 0.5) - side * s * 0.7, -tall * s))
	for layer: Array in [[1.5, Color(shades[2], 0.35)], [1.0, shades[2]], [0.55, shades[1]]]:
		for i in 16:
			var fat := lerpf(17.0, 8.0, i / 16.0) * size * float(layer[0])
			var shade: Color = layer[1]
			shade.a *= fade
			draw_line(spine[i], spine[i + 1], shade, fat, true)
			draw_circle(spine[i + 1], fat * 0.5, shade, true, -1.0, true)
	for i in range(1, 16, 2):
		draw_line(spine[i], spine[i + 1], Color(1, 1, 1, 0.55 * fade), 2.5 * size, true)
	# The head, jaws open upwards.
	var neck := spine[16]
	var look := (neck - spine[14]).normalized()
	var across := look.orthogonal()
	var gape := 0.6 * (1.0 - clampf((time - 0.09) / 0.08, 0.0, 1.0)) + 0.1
	for flip: float in [-1.0, 1.0]:
		var out := look.rotated(flip * gape)
		var jaw := PackedVector2Array([neck + across * flip * 12.0 * size - look * 6.0 * size, neck + out * 34.0 * size, neck + out * 8.0 * size - across * flip * 2.0 * size, neck - look * 4.0 * size])
		draw_colored_polygon(jaw, Color(shades[2], fade))
		draw_polyline(jaw, Color(shades[0], fade), 2.4, true)
		draw_colored_polygon(PackedVector2Array([neck + out * 27.0 * size, neck + out * 24.0 * size - across * flip * 11.0 * size, neck + out * 20.0 * size]), Color(1, 1, 1, fade))
		var eye := neck + across * flip * 7.0 * size + look * 2.0 * size
		draw_circle(eye, 3.4 * size, Color(1, 0.93, 0.5, fade), true, -1.0, true)
		draw_circle(eye, 1.4 * size, Color(0.1, 0.02, 0.1, fade), true, -1.0, true)
	PowerUp.light(self, neck, Vector2.ONE * 40.0 * size, Color(shades[1], 0.4 * fade))
