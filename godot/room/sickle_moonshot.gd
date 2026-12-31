class_name SickleMoonshot
extends SickleFrost
## Moonshot: a huge moon comes up behind them. He hooks them, swings them round once
## and flings them straight into it, frozen like a comet. The moon breaks apart and
## comes down in spears of ice.

const HOOK := 0.34
const SWUNG := 0.86
const HIT := 1.24
const END := 1.75
const LINGER := 2.5

var _prey: Node2D
var _from := Vector2.ZERO
var _moon := Vector2.ZERO
var _hooked := false
var _gone := false
var _tail := PackedVector2Array()


func start() -> void:
	_prey = grab()
	_from = _prey.global_position if _prey else captain.global_position + Vector2(way * 120.0, 0)
	_moon = Vector2(clampf(_from.x + way * 40.0, captain.global_position.x - 180.0, captain.global_position.x + 180.0), Effects.ground_under(_from - Vector2(0, 10)).y - 138.0)
	Effects.sound(&"spark")


## Once round his head, then up the long way to the moon.
func _spot() -> Vector2:
	var centre := captain.global_position - Vector2(0, 90)
	if _age < SWUNG:
		var s := clampf((_age - HOOK) / (SWUNG - HOOK), 0.0, 1.0)
		var angle := s * s * TAU
		var round_it := centre + Vector2(cos(angle) * way * 100.0, -sin(angle) * 46.0)
		return (_from - Vector2(0, 36)).lerp(round_it, clampf(s * 3.0, 0.0, 1.0))
	var s := clampf((_age - SWUNG) / (HIT - SWUNG), 0.0, 1.0)
	var start_at := centre + Vector2(way * 100.0, 0)
	var bend := Vector2(start_at.x + way * 120.0, _moon.y + 60.0)
	return start_at.lerp(bend, s).lerp(bend.lerp(_moon, s), s)


func run() -> void:
	if _age < END:
		captain.velocity = Vector2.ZERO
	if _age >= HOOK and not _gone:
		var at := _spot()
		if is_instance_valid(_prey):
			if not _hooked:
				_hooked = true
				captain.rope_hit(_prey, data.small.damage, 0.0, 0.0, false)
				Effects.sound(&"whoosh")
			_prey.velocity = Vector2.ZERO
			_prey.global_position = at + Vector2(0, 36)
		_tail.insert(0, at)
		_tail.resize(mini(_tail.size(), 14))
	if _age >= HIT and not _gone:
		_gone = true
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.damage, way * data.push, data.up, true)
			_prey.to_the_sky(way, data.cheer)
		Effects.ring(_moon, 150.0, 0.45, shades[1])
		Effects.ice_chips(_moon, 1.0, 22)
		Effects.ice_chips(_moon, -1.0, 22)
		Effects.shake = maxf(Effects.shake, 22.0)
		Effects.sound(&"finisher")
		Effects.sound(&"crack")
		Effects.quake(Effects.ground_under(Vector2(_moon.x, captain.global_position.y - 20.0)))
	if _age >= LINGER:
		queue_free()


func paint() -> void:
	var rise := 1.0 - pow(1.0 - clampf(_age / HOOK, 0.0, 1.0), 3.0)
	var gone := 1.0 - clampf((_age - LINGER + 0.4) / 0.4, 0.0, 1.0)
	var dark := 0.62 * rise * gone
	night(dark)
	aurora(_moon.y + 6.0, dark * 1.2)
	for i in 46:
		var star := _moon + Vector2(fposmod(i * 193.0, 720.0) - 360.0, fposmod(i * 89.0, 170.0) - 90.0)
		Shine.sparkle(self, star, 2.5 + 3.5 * absf(sin(_age * 3.0 + i)), Color(1, 1, 1, dark * 1.4), 0.0)
	flurry(dark * 1.3, 36)
	var time := _age - HIT
	var floor_y := Effects.ground_under(Vector2(_moon.x, captain.global_position.y - 20.0)).y
	if not _gone:
		var at := _moon + Vector2(0, 80.0 * (1.0 - rise))
		PowerUp.light(self, at, Vector2.ONE * 170.0, Color(shades[1], 0.6 * rise))
		draw_circle(at, 70.0, Color(0.9, 0.97, 1.0, 0.95 * rise), true, -1.0, true)
		for crater: Array in [[Vector2(-24, -18), 15.0], [Vector2(20, 8), 20.0], [Vector2(-12, 30), 9.0], [Vector2(27, -32), 7.0]]:
			draw_circle(at + (crater[0] as Vector2), float(crater[1]), Color(shades[1], 0.5 * rise), true, -1.0, true)
		draw_arc(at, 64.0, -0.6, 2.2, 40, Color(shades[2], 0.8 * rise), 11.0, true)
		if _age >= HOOK:
			tail(_tail, 66.0)
		var end := _spot() if _age >= HOOK else hand().lerp(_from - Vector2(0, 36), _age / HOOK)
		if _age < SWUNG:
			cord(hand(), end, 0.0, 2.0)
		if _age >= HOOK:
			shell(end, 38.0, _age * 11.0)
		return
	# The moon splits and its pieces fly apart.
	var part := clampf(time / 0.55, 0.0, 1.0)
	for i in 7:
		var from := i * TAU / 7.0
		var out := Vector2.from_angle(from + PI / 7.0)
		var spot := _moon + out * 190.0 * time + Vector2(0, 340.0 * time * time)
		var piece := PackedVector2Array([spot])
		for k in 4:
			piece.append(spot + Vector2.from_angle(from + k * TAU / 21.0 + time * 2.0) * 70.0 * (1.0 - part * 0.4))
		draw_colored_polygon(piece, Color(0.9, 0.97, 1.0, (1.0 - part) * 0.95))
		piece.append(spot)
		draw_polyline(piece, Color(shades[1], 1.0 - part), 3.4, true)
	burst(_moon, 150.0, 1.0 - pow(1.0 - clampf(time / 0.16, 0.0, 1.0), 3.0), gone * (1.0 - clampf((time - 0.3) / 0.35, 0.0, 1.0)))
	# Spears of ice come down and stand in the floor.
	for i in 9:
		var wait := 0.14 + fposmod(i * 0.381, 1.0) * 0.35
		var fall := clampf((time - wait) / 0.2, 0.0, 1.0)
		if time < wait:
			continue
		var x := _moon.x + (i - 4) * 58.0
		var tip := Vector2(x, lerpf(_moon.y - 40.0, floor_y + 6.0, fall * fall))
		crystal(tip - Vector2(0, 84), PI / 2.0, 84.0, 13.0, gone)
		if fall >= 1.0:
			crown(Vector2(x, floor_y), 0.55, clampf((time - wait - 0.2) / 0.08, 0.0, 1.0), gone)
