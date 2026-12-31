class_name SickleGlacier
extends SickleFrost
## Glacier Lift: he stabs the floor, a pillar of ice shoulders up under them and keeps
## going into a whole mountain of it, then he yanks the chain and it all bursts.

const RISE := 0.2
const TOP := 0.68
const BREAK := 0.92
const END := 1.35
const LINGER := 2.0
const HEIGHT := 138.0
## The peaks round the pillar: how far out, how tall, and when each comes up.
const PEAKS := [[-116, 66, 0.3], [112, 74, 0.34], [-82, 112, 0.22], [86, 104, 0.26], [-48, 146, 0.1], [50, 138, 0.14]]

var _prey: Node2D
var _floor := Vector2.ZERO
var _broken := false
var _next := 0.0


func start() -> void:
	_prey = grab()
	var x := _prey.global_position.x if _prey else captain.global_position.x + way * 130.0
	_floor = Effects.ground_under(Vector2(x, captain.global_position.y - 20.0))
	Effects.sound(&"crack")
	Effects.shake = maxf(Effects.shake, 8.0)


func _tall() -> float:
	var s := clampf((_age - RISE) / (TOP - RISE), 0.0, 1.0)
	return HEIGHT * (1.0 - pow(1.0 - s, 2.0))


func run() -> void:
	if is_instance_valid(_prey) and not _broken:
		_prey.velocity = Vector2.ZERO
		_prey.global_position = _floor - Vector2(0, _tall())
	if _age >= _next and _age > RISE and _age < TOP:
		_next = _age + 0.08
		Effects.ice_chips(_floor - Vector2(30, 6), -1.0, 5)
		Effects.ice_chips(_floor + Vector2(30, -6), 1.0, 5)
		Effects.shake = maxf(Effects.shake, 7.0)
		Effects.sound(&"crack")
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.small.damage / 2, 0.0, 0.0, false)
	if _age >= BREAK and not _broken:
		_broken = true
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.damage, way * data.push, data.up, true)
			Effects.number(_prey.global_position - Vector2(0, 90), data.cheer, shades[1])
		for i in 4:
			Effects.shatter(_floor - Vector2(0, 24 + i * 48.0))
		Effects.quake(_floor)
		Effects.shake = maxf(Effects.shake, 20.0)
		Effects.sound(&"finisher")
		Effects.sound(&"crack")
		Effects.ring(_floor - Vector2(0, HEIGHT), 180.0, 0.45, shades[1])
		Effects.ice_chips(_floor - Vector2(0, HEIGHT), 1.0, 24)
		Effects.ice_chips(_floor - Vector2(0, HEIGHT), -1.0, 24)
	if _age >= LINGER:
		queue_free()


func paint() -> void:
	var gone := 1.0 - clampf((_age - LINGER + 0.35) / 0.35, 0.0, 1.0)
	var dark := 0.45 * clampf(_age / 0.25, 0.0, 1.0) * gone
	night(dark)
	aurora(_floor.y - 200.0, dark * 1.8)
	flurry(dark * 2.0)
	var tall := _tall()
	var time := _age - BREAK
	if not _broken:
		cord(hand(), _floor - Vector2(way * 30.0, 6), 8.0)
	# The mountain.
	var sink := 1.0 - clampf((time - 0.45) / 0.45, 0.0, 1.0)
	for peak: Array in PEAKS:
		var up := 1.0 - pow(1.0 - clampf((_age - float(peak[2])) / 0.2, 0.0, 1.0), 3.0)
		var x := float(peak[0])
		# Leave him room to be seen.
		if absf(_floor.x + x - captain.global_position.x) < 46.0:
			continue
		crystal(_floor + Vector2(x, 6), -PI / 2.0 + x * 0.0042, float(peak[1]) * up * sink, 24.0 * up, gone)
	if _broken:
		var grow := 1.0 - pow(1.0 - clampf(time / 0.14, 0.0, 1.0), 3.0)
		burst(_floor - Vector2(0, HEIGHT), 150.0, grow, gone * (1.0 - clampf((time - 0.25) / 0.3, 0.0, 1.0)))
		shards(_floor - Vector2(0, HEIGHT * 0.7), time, 22, 470.0, gone)
		return
	if tall < 4.0:
		return
	PowerUp.light(self, _floor - Vector2(0, tall / 2.0), Vector2(130, tall * 0.8 + 40.0), Color(shades[1], 0.5))
	var shape := PackedVector2Array([_floor + Vector2(-52, 0), _floor + Vector2(-34, -tall * 0.5), _floor + Vector2(-42, -tall), _floor + Vector2(42, -tall), _floor + Vector2(32, -tall * 0.55), _floor + Vector2(52, 0)])
	draw_colored_polygon(shape, Color(shades[1], 0.9))
	draw_colored_polygon(PackedVector2Array([shape[3], shape[4], shape[5], _floor + Vector2(8, 0), _floor + Vector2(4, -tall * 0.6)]), Color(shades[2], 0.85))
	var rim := shape.duplicate()
	rim.append(shape[0])
	draw_polyline(rim, Color.WHITE, 4.0, true)
	draw_line(_floor + Vector2(-26, -10), _floor + Vector2(-20, -tall * 0.5), Color(1, 1, 1, 0.9), 9.0, true)
	draw_line(_floor + Vector2(-20, -tall * 0.5), _floor + Vector2(-28, -tall + 8.0), Color(1, 1, 1, 0.9), 9.0, true)
	# Them, sealed on top.
	if _age > RISE:
		shell(_floor - Vector2(0, tall + 36.0), 46.0, 0.35)
