class_name SickleMoonshot
extends WeaponPower
## Moonshot: a huge moon comes up behind them. He hooks them, swings them round once
## and flings them straight into it.

const HOOK := 0.34
const SWUNG := 0.86
const HIT := 1.24
const END := 1.75

var _prey: Node2D
var _from := Vector2.ZERO
var _moon := Vector2.ZERO
var _hooked := false
var _gone := false
var _tail := PackedVector2Array()


func start() -> void:
	_prey = grab()
	_from = _prey.global_position if _prey else captain.global_position + Vector2(way * 120.0, 0)
	_moon = Vector2(clampf(_from.x + way * 40.0, captain.global_position.x - 180.0, captain.global_position.x + 180.0), Effects.ground_under(_from - Vector2(0, 10)).y - 165.0)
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
	if _age >= END:
		queue_free()


func paint() -> void:
	var rise := 1.0 - pow(1.0 - clampf(_age / HOOK, 0.0, 1.0), 3.0)
	var fade := 1.0 - clampf((_age - HIT - 0.2) / 0.3, 0.0, 1.0)
	var alpha := rise * fade
	var at := _moon + Vector2(0, 80.0 * (1.0 - rise))
	var jolt := clampf(1.0 - (_age - HIT) / 0.25, 0.0, 1.0) if _gone else 0.0
	PowerUp.light(self, at, Vector2.ONE * (130.0 + 60.0 * jolt), Color(shades[1], 0.55 * alpha))
	draw_circle(at, 68.0 * (1.0 + 0.18 * jolt), Color(0.9, 0.97, 1.0, 0.92 * alpha), true, -1.0, true)
	for crater: Array in [[Vector2(-24, -18), 14.0], [Vector2(20, 8), 19.0], [Vector2(-12, 30), 9.0], [Vector2(26, -32), 7.0]]:
		draw_circle(at + (crater[0] as Vector2), float(crater[1]), Color(shades[1], 0.5 * alpha), true, -1.0, true)
	draw_arc(at, 68.0, -0.6, 2.2, 36, Color(shades[2], 0.8 * alpha), 8.0, true)
	if not _gone:
		if _age >= HOOK:
			tail(_tail, 40.0)
		var end := _spot() if _age >= HOOK else hand().lerp(_from - Vector2(0, 36), _age / HOOK)
		if _age < SWUNG:
			cord(hand(), end, 0.0, 2.0)
		draw_arc(end, 19.0, 0, TAU, 24, Color.WHITE, 4.0, true)
		return
	if jolt > 0.0:
		for i in 10:
			var out := Vector2.from_angle(i * TAU / 10.0)
			draw_line(_moon + out * (80.0 + 50.0 * (1.0 - jolt)), _moon + out * (100.0 + 120.0 * (1.0 - jolt)), Color(1, 1, 1, jolt), 7.0 * jolt, true)
		Shine.sparkle(self, _moon, 110.0 * jolt, Color(1, 1, 1, jolt), 0.2)
