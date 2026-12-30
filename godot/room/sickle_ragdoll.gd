class_name SickleRagdoll
extends WeaponPower
## Rag Doll: the chain has them by the middle, and he throws them over his head from
## one side of the floor to the other, and back, before letting go upwards.

const HOOK := 0.16
const SWING := 0.3
const SLAMS := 3
const TOSS := 1.14
const END := 1.45
const FAR := 96.0

var _prey: Node2D
var _from := Vector2.ZERO
var _base := Vector2.ZERO
var _hits := 0
var _tossed := false
var _marks: Array[Dictionary] = []
var _tail := PackedVector2Array()


func start() -> void:
	_prey = grab()
	_base = Effects.ground_under(captain.global_position - Vector2(0, 10))
	_from = _prey.global_position if _prey else _base + Vector2(way * FAR, 0)
	Effects.sound(&"whoosh")


## Where swing number n comes down: in front first, then behind, then in front.
func _landing(n: int) -> Vector2:
	var side := way if n % 2 == 0 else -way
	var from := _base - Vector2(0, 30)
	var hit := captain.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from, from + Vector2(side * (FAR + 16.0), 0), 1))
	var far := maxf(30.0, absf(hit.position.x - from.x) - 16.0) if hit else FAR
	return _base + Vector2(side * far, 0)


func run() -> void:
	captain.velocity = Vector2.ZERO
	if not is_instance_valid(_prey):
		if _age >= END:
			queue_free()
		return
	if _age >= HOOK and not _tossed:
		var at: Vector2
		var t := _age - HOOK
		var n := mini(int(t / SWING), SLAMS - 1)
		var s := clampf(t / SWING - n, 0.0, 1.0)
		var a := _from if n == 0 else _landing(n - 1)
		var b := _landing(n)
		if n == 0:
			# The first heave goes straight up and back down where they stood.
			b = _landing(0)
		# Slow over the top, fast into the floor.
		var fast := s * s
		at = a.lerp(b, fast) + Vector2(0, -sin(PI * fast) * (150.0 if n else 120.0))
		_prey.velocity = Vector2.ZERO
		_prey.global_position = at
		_tail.insert(0, at - Vector2(0, 36))
		_tail.resize(mini(_tail.size(), 9))
		if _hits < SLAMS and t >= SWING * (_hits + 1) - 0.01:
			var spot := _landing(_hits)
			_hits += 1
			_prey.global_position = spot
			captain.rope_hit(_prey, data.small.damage, 0.0, 0.0, false)
			_marks.append({at = spot, born = _age})
			Effects.slam(spot)
			Effects.ice_chips(spot - Vector2(0, 10), 1.0, 10)
			Effects.ice_chips(spot - Vector2(0, 10), -1.0, 10)
			Effects.number(spot - Vector2(0, 96), ["BAM!", "BOOM!", "CRUNCH!"][_hits - 1], shades[1])
			Effects.shake = maxf(Effects.shake, 9.0 + _hits * 3.0)
			Effects.sound(&"heavy")
	if _age >= TOSS and not _tossed:
		_tossed = true
		captain.rope_hit(_prey, data.damage, way * data.push, data.up, true)
		Effects.number(_prey.global_position - Vector2(0, 110), data.cheer, shades[1])
		Effects.sound(&"finisher")
	if _age >= END:
		queue_free()


func paint() -> void:
	for mark in _marks:
		var time: float = _age - float(mark.born)
		var k := clampf(1.0 - (time - 0.4) / 0.4, 0.0, 1.0)
		var at: Vector2 = mark.at
		var grow := clampf(time / 0.08, 0.0, 1.0)
		for i in 7:
			var x := (i - 3) * 15.0
			var tall := (40.0 - absf(i - 3) * 8.0) * grow * k
			if tall > 3.0:
				draw_colored_polygon(PackedVector2Array([at + Vector2(x - 9, 0), at + Vector2(x * 1.35, -tall), at + Vector2(x + 9, 0)]), Color(shades[1], 0.9 * k))
				draw_line(at + Vector2(x - 3, -2), at + Vector2(x * 1.3, -tall * 0.85), Color(1, 1, 1, k), 2.4, true)
	if not _tossed and is_instance_valid(_prey):
		if _age >= HOOK:
			tail(_tail, 34.0)
		var end := _prey.global_position - Vector2(0, 36)
		if _age < HOOK:
			end = hand().lerp(end, _age / HOOK)
		cord(hand(), end, 0.0, 2.0)
		draw_arc(end, 17.0, 0, TAU, 24, Color.WHITE, 4.0, true)
		draw_arc(end, 22.0, _age * 9.0, _age * 9.0 + 3.0, 18, shades[1], 5.0, true)
