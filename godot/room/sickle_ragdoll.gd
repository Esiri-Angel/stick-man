class_name SickleRagdoll
extends SickleFrost
## Rag Doll: the chain has them by the middle, and he throws them over his head from
## one side of the floor to the other, and back, before letting go upwards. They are
## sealed in ice as they go, every slam leaves a bigger crown of it, and a great
## flower of crystals bursts up to throw them.

const HOOK := 0.16
const SWING := 0.3
const SLAMS := 3
const TOSS := 1.14
const END := 1.45
const LINGER := 2.15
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
	if _age < END:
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
			Effects.ring(spot - Vector2(0, 30), 60.0 + _hits * 30.0, 0.3, Color.WHITE)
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
		Effects.sound(&"crack")
		Effects.ice_chips(_base - Vector2(0, 30), 1.0, 24)
		Effects.ice_chips(_base - Vector2(0, 30), -1.0, 24)
		Effects.shake = maxf(Effects.shake, 22.0)
		Effects.quake(_base)
	if _age >= LINGER:
		queue_free()


func paint() -> void:
	var gone := 1.0 - clampf((_age - LINGER + 0.35) / 0.35, 0.0, 1.0)
	var dark := 0.42 * clampf(_age / 0.25, 0.0, 1.0) * gone
	night(dark)
	aurora(_base.y - 190.0, dark * 1.6)
	flurry(dark * 2.0)
	for i in _marks.size():
		var mark := _marks[i]
		var grow := clampf((_age - float(mark.born)) / 0.09, 0.0, 1.0)
		crown(mark.at, 0.85 + i * 0.3, grow, gone)
	if _tossed:
		# The flower that throws them.
		var time := _age - TOSS
		var foot := _landing(SLAMS - 1)
		var grow := 1.0 - pow(1.0 - clampf(time / 0.16, 0.0, 1.0), 3.0)
		for i: int in [0, 8, 1, 7, 2, 6, 3, 5, 4]:
			var off := i - 4
			crystal(foot + Vector2(off * 9.0, 4), -PI / 2.0 + off * 0.25, (200.0 - absf(off) * 30.0) * grow, 20.0 * grow, gone)
		shards(foot - Vector2(0, 60), time, 14, 430.0, gone)
		Shine.sparkle(self, foot - Vector2(0, 140), 90.0 * clampf(1.0 - time / 0.3, 0.0, 1.0), Color.WHITE, 0.3)
		return
	if is_instance_valid(_prey):
		if _age >= HOOK:
			tail(_tail, 58.0)
		var end := _prey.global_position - Vector2(0, 36)
		if _age < HOOK:
			end = hand().lerp(end, _age / HOOK)
		cord(hand(), end, 0.0, 2.0)
		if _age >= HOOK:
			shell(end, 34.0 + _hits * 5.0, _age * 9.0)
