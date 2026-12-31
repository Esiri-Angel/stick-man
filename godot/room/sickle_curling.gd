class_name SickleCurling
extends SickleFrost
## Ice Curling: the chain freezes them into a block, he steps up and boots it, and it
## slides across the floor, throwing up a glacier behind it, until the wall breaks it
## into a star of ice.

const FREEZE := 0.2
const KICK := 0.56
const SPEED := 900.0
const END := 1.5
const LINGER := 2.1

var _prey: Node2D
var _from := Vector2.ZERO
var _home := 0.0
var _stop := 0.0
var _crash := 0.8
var _iced := false
var _kicked := false
var _broken := false
var _next := 0.0
var _trail := 0.0


func start() -> void:
	_prey = grab()
	_from = _prey.global_position if _prey else captain.global_position + Vector2(way * 80.0, 0)
	_from = Effects.ground_under(_from - Vector2(0, 10))
	_home = captain.global_position.x
	_stop = wall_x(way, 300.0) - way * 30.0
	if (_stop - _from.x) * way < 0.0:
		_stop = _from.x
	_crash = KICK + maxf(0.08, absf(_stop - _from.x) / SPEED)
	_trail = _from.x
	Effects.sound(&"whoosh")


func _block() -> Vector2:
	var s := clampf((_age - KICK) / (_crash - KICK), 0.0, 1.0)
	return Vector2(lerpf(_from.x, _stop, s), _from.y)


func run() -> void:
	if _age < END:
		captain.velocity = Vector2.ZERO
	if is_instance_valid(_prey) and not _broken:
		_prey.velocity = Vector2.ZERO
		_prey.global_position = _block()
	if _age >= FREEZE and not _iced:
		_iced = true
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.small.damage, 0.0, 0.0, false)
		Effects.ice_chips(_from - Vector2(0, 36), way, 16)
		Effects.sound(&"crack")
	# A step up to the block.
	if _age > 0.3 and _age < KICK:
		var to := _from.x - way * 48.0
		if (to - _home) * way > 0.0:
			captain.global_position.x = lerpf(_home, to, clampf((_age - 0.3) / 0.16, 0.0, 1.0))
			captain._ghost(shades[1], 0.3, 0.16)
	if _age >= KICK and not _kicked:
		_kicked = true
		Effects.sound(&"heavy")
		Effects.shake = maxf(Effects.shake, 13.0)
		Effects.ring(_from - Vector2(way * 26.0, 34), 60.0, 0.25, Color.WHITE)
	if _kicked and not _broken and _age >= _next:
		_next = _age + 0.04
		Effects.ice_chips(_block() - Vector2(way * 30.0, 6), -way, 4)
		Effects.number(_block() - Vector2(0, 92), data.cheer, shades[1]) if _next < KICK + 0.06 else null
	if _age >= _crash and not _broken:
		_broken = true
		var at := _block() - Vector2(0, 36)
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.damage, -way * data.push, data.up, true)
		Effects.shatter(at)
		Effects.wall_crash(at + Vector2(way * 26.0, 0), way)
		Effects.shake = maxf(Effects.shake, 20.0)
		Effects.sound(&"finisher")
		Effects.sound(&"crack")
		Effects.ring(at, 170.0, 0.45, shades[1])
		Effects.ice_chips(at, -way, 30)
	if _age >= LINGER:
		queue_free()


func paint() -> void:
	var floor_y := _from.y
	var gone := 1.0 - clampf((_age - LINGER + 0.35) / 0.35, 0.0, 1.0)
	var dark := 0.4 * clampf(_age / 0.25, 0.0, 1.0) * gone
	night(dark)
	aurora(floor_y - 190.0, dark * 1.6)
	flurry(dark * 2.0, 44)
	if _kicked:
		# The glacier it drags up behind it.
		var to := _block().x
		var run_far := absf(to - _trail)
		draw_line(Vector2(_trail, floor_y - 3), Vector2(to, floor_y - 3), Color(shades[1], 0.9 * gone), 11.0, true)
		draw_line(Vector2(_trail, floor_y - 5), Vector2(to, floor_y - 5), Color(1, 1, 1, gone), 3.4, true)
		for i in int(run_far / 30.0):
			var x := _trail + way * (i * 30.0 + 14.0)
			var grow := clampf((absf(to - x) - 30.0) / 50.0, 0.0, 1.0)
			var tall := (38.0 + minf(i, 8) * 8.0) * (1.0 if i % 2 == 0 else 0.68)
			crystal(Vector2(x, floor_y + 2), -PI / 2.0 - way * 0.42, tall * grow, 11.0 * grow, gone)
	if _age < FREEZE:
		cord(hand(), hand().lerp(_from - Vector2(0, 36), _age / FREEZE), 0.0, 3.0)
		return
	if _broken:
		# Where it hit: a star of ice, and the wall grown over with it.
		var time := _age - _crash
		var grow := 1.0 - pow(1.0 - clampf(time / 0.14, 0.0, 1.0), 3.0)
		var wall := Vector2(_stop + way * 30.0, floor_y)
		for i in 6:
			var high := 14.0 + i * 30.0
			crystal(wall - Vector2(0, high), PI if way > 0.0 else 0.0, (88.0 - absf(i - 2) * 14.0) * grow, 14.0 * grow, gone)
		burst(wall - Vector2(way * 36.0, 46), 135.0, grow, gone * (1.0 - clampf((time - 0.3) / 0.3, 0.0, 1.0)))
		shards(wall - Vector2(way * 30.0, 46), time, 16, 400.0, gone)
		return
	var at := _block()
	var grow := minf(1.0, (_age - FREEZE) / 0.1)
	if _kicked:
		for i in 3:
			var y := 22.0 + i * 30.0
			Shine.streak(self, at - Vector2(way * 30.0, y), at - Vector2(way * (150.0 + i % 2 * 60.0), y), 13.0, Color(1, 1, 1, 0.85))
	PowerUp.light(self, at - Vector2(0, 48), Vector2(96, 96), Color(shades[1], 0.6))
	# The block: a great cut gem of ice with them inside.
	for i: int in [0, 1, 2, 3, 4]:
		var off := i - 2
		crystal(at + Vector2(off * 12.0, -54), -PI / 2.0 + off * 0.45, (62.0 - absf(off) * 10.0) * grow, 13.0 * grow)
	var shape := PackedVector2Array([at + Vector2(-38, 0), at + Vector2(-50, -42 * grow), at + Vector2(-30, -82 * grow), at + Vector2(2, -96 * grow), at + Vector2(34, -78 * grow), at + Vector2(50, -36 * grow), at + Vector2(38, 0)])
	draw_colored_polygon(shape, Color(shades[1], 0.48))
	draw_colored_polygon(PackedVector2Array([shape[0], shape[1], shape[2], at + Vector2(-8, -44 * grow)]), Color(1, 1, 1, 0.3))
	draw_colored_polygon(PackedVector2Array([shape[4], shape[5], shape[6], at + Vector2(12, -40 * grow)]), Color(shades[2], 0.45))
	var rim := shape.duplicate()
	rim.append(shape[0])
	draw_polyline(rim, Color.WHITE, 4.2, true)
	Shine.sparkle(self, at + Vector2(-22, -74 * grow), 17.0, Color.WHITE, _age * 6.0)
