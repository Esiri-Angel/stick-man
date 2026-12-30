class_name SickleCurling
extends WeaponPower
## Ice Curling: the chain freezes them into a block, he steps up and boots it, and it
## slides across the floor until the wall breaks it.

const FREEZE := 0.2
const KICK := 0.56
const SPEED := 900.0
const END := 1.5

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
	if _age >= END:
		queue_free()


func paint() -> void:
	var floor_y := _from.y
	if _kicked:
		# The frozen track it leaves.
		var fade := 1.0 - clampf((_age - _crash - 0.3) / 0.4, 0.0, 1.0)
		var to := _block().x
		draw_line(Vector2(_trail, floor_y - 3), Vector2(to, floor_y - 3), Color(shades[1], 0.8 * fade), 7.0, true)
		draw_line(Vector2(_trail, floor_y - 4), Vector2(to, floor_y - 4), Color(1, 1, 1, fade), 2.4, true)
		for i in int(absf(to - _trail) / 24.0):
			var x := _trail + way * (i * 24.0 + 12.0)
			draw_colored_polygon(PackedVector2Array([Vector2(x - 5, floor_y), Vector2(x - way * 8.0, floor_y - 18.0 * fade), Vector2(x + 5, floor_y)]), Color(shades[1], 0.8 * fade))
	if _age < FREEZE:
		cord(hand(), hand().lerp(_from - Vector2(0, 36), _age / FREEZE), 0.0, 3.0)
		return
	if _broken:
		return
	var at := _block()
	var grow := minf(1.0, (_age - FREEZE) / 0.1)
	var shape := PackedVector2Array([at + Vector2(-34, 0), at + Vector2(-38, -50 * grow), at + Vector2(-24, -80 * grow), at + Vector2(6, -90 * grow), at + Vector2(34, -74 * grow), at + Vector2(38, -30 * grow), at + Vector2(32, 0)])
	PowerUp.light(self, at - Vector2(0, 40), Vector2(70, 70), Color(shades[1], 0.5))
	draw_colored_polygon(shape, Color(shades[1], 0.5))
	var rim := shape.duplicate()
	rim.append(shape[0])
	draw_polyline(rim, Color.WHITE, 3.6, true)
	draw_polyline(PackedVector2Array([at + Vector2(-26, -14), at + Vector2(-28, -52 * grow), at + Vector2(-16, -70 * grow)]), Color(1, 1, 1, 0.9), 5.0, true)
	draw_line(at + Vector2(14, -20), at + Vector2(24, -46 * grow), Color(1, 1, 1, 0.8), 3.0, true)
