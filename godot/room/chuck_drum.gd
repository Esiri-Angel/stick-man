class_name ChuckDrum
extends WeaponPower
## Drum Solo: he steps in and plays them like a drum kit, faster and faster,
## with notes flying off every beat, and ends on the biggest cymbal crash, blasting them into the wall.

const BEATS := [0.16, 0.3, 0.44, 0.52, 0.66, 0.74, 0.82, 0.9]
const WORDS := ["BOOM", "TAK", "BOOM", "TAK", "BA", "DA", "BA", "DA"]
const CRASH := 1.2
const END := 1.6

var _prey: Node2D
var _spot := Vector2.ZERO
var _from := 0.0
var _to := 0.0
var _beat := 0
var _crashed := false
var _marks: Array[Dictionary] = []


func start() -> void:
	_prey = nearest(float(data.reach))
	_from = captain.global_position.x
	_to = _from
	if _prey:
		var side := signf(_prey.global_position.x - _from)
		if side:
			way = side
			captain.facing = side
		_to = _prey.global_position.x - way * 46.0
		if captain._wall_between(captain.global_position, Vector2(_to, captain.global_position.y)):
			_to = _from
	_spot = _prey.global_position if _prey else captain.global_position + Vector2(way * 56.0, 0)


func run() -> void:
	if _age < 0.14:
		captain.global_position.x = lerpf(_from, _to, _age / 0.12)
		captain._ghost(shades[1], 0.3, 0.16)
	if _beat < BEATS.size() and _age >= BEATS[_beat]:
		var at := _spot + Vector2(randf_range(-10, 10), -34.0 - randf_range(-22, 26))
		for foe: Node2D in captain.foes():
			if _near(foe):
				captain.rope_hit(foe, data.small.damage, 0.0, 120.0, false)
		_marks.append({at = at, born = _age, side = 1.0 if _beat % 2 else -1.0})
		Effects.number(at - Vector2(way * 26.0 * (1 if _beat % 2 else -1), 34), WORDS[_beat], shades[1])
		Effects.sound(&"heavy" if _beat % 2 == 0 else &"hit")
		Effects.shake = maxf(Effects.shake, 4.0 + _beat)
		_beat += 1
	if _age >= CRASH and not _crashed:
		_crashed = true
		for foe: Node2D in captain.foes():
			if _near(foe):
				captain.rope_hit(foe, data.damage, way * data.push, data.up, true)
				foe.into_the_wall(way, false)
				Effects.number(foe.global_position - Vector2(0, 100), data.cheer, shades[1])
		Effects.number(_spot - Vector2(0, 120), "CRASH!", Color("ffd76a"))
		Effects.quake(Effects.ground_under(_spot - Vector2(0, 10)))
		Effects.shake = maxf(Effects.shake, 20.0)
		Effects.sound(&"finisher")
		Effects.sound(&"crack")
	if _age >= END:
		queue_free()


func _near(foe: Node2D) -> bool:
	var gap: Vector2 = foe.global_position - _spot
	return absf(gap.x) < 56.0 and absf(gap.y) < float(data.high)


func paint() -> void:
	for mark in _marks:
		var time: float = _age - float(mark.born)
		if time > 0.5:
			continue
		var at: Vector2 = mark.at
		# A drum skin ringing where he struck.
		var ring := clampf(time / 0.2, 0.0, 1.0)
		var fade := 1.0 - ring
		if fade > 0.0:
			draw_circle(at, 10.0 + 30.0 * ring, Color(shades[1], 0.45 * fade), true, -1.0, true)
			draw_arc(at, 12.0 + 34.0 * ring, 0, TAU, 32, Color(1, 1, 1, fade), 5.0 * fade + 1.0, true)
		# And a note floating away.
		var note := at + Vector2(float(mark.side) * (20.0 + time * 90.0), -16.0 - time * 110.0 + sin(time * 16.0) * 5.0)
		var shade := Color(1, 1, 1, 1.0 - time * 2.0)
		draw_circle(note, 6.0, shade, true, -1.0, true)
		draw_line(note + Vector2(5, 0), note + Vector2(5, -20), shade, 2.6, true)
		draw_polyline(PackedVector2Array([note + Vector2(5, -20), note + Vector2(13, -14), note + Vector2(12, -7)]), shade, 2.6, true)
	if not _crashed:
		return
	var time := _age - CRASH
	var k := clampf(1.0 - time / (END - CRASH), 0.0, 1.0)
	var middle := _spot - Vector2(0, 40)
	var grow := 1.0 - pow(1.0 - clampf(time / 0.18, 0.0, 1.0), 3.0)
	# The cymbal: a great golden disc, shivering.
	draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(sin(time * 60.0) * 0.14 * k, Vector2(1.0, 0.34), 0.0, middle))
	draw_circle(Vector2.ZERO, 120.0 * grow, Color(1.0, 0.8, 0.28, 0.8 * k), true, -1.0, true)
	for i in 4:
		draw_arc(Vector2.ZERO, (30.0 + i * 28.0) * grow, 0, TAU, 56, Color(1.0, 0.95, 0.7, k), 4.0, true)
	draw_circle(Vector2.ZERO, 16.0 * grow, Color(1, 1, 1, k), true, -1.0, true)
	draw_set_transform_matrix(get_global_transform().affine_inverse())
	for i in 12:
		var out := Vector2.from_angle(i * TAU / 12.0 + 0.2)
		draw_line(middle + out * (50.0 + 90.0 * grow), middle + out * (80.0 + 130.0 * grow), Color(1.0, 0.9, 0.55, k), 8.0 * k, true)
	Shine.sparkle(self, middle, 90.0 * k * k, Color(1, 1, 1, k), 0.2)
