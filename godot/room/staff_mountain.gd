class_name StaffMountain
extends WeaponPower
## Mountain Rising: the slam sends stone pillars bursting out of the floor, running both ways.
## Whoever a pillar catches goes into the sky.

const STEP := 46.0
const EACH := 0.055
const UP := 0.09
const HOLD := 0.5

var _floor := Vector2.ZERO
var _pillars: Array[Dictionary] = []
var _hit: Array[Node2D] = []


func start() -> void:
	_floor = Effects.ground_under(captain.global_position + Vector2(way * 20.0, -20))
	for i in range(1, int(float(data.reach) / STEP) + 1):
		for side: float in [-1.0, 1.0]:
			var at := _floor + Vector2(side * i * STEP, 0)
			if captain._wall_between(_floor, at):
				continue
			_pillars.append({at = at, when = i * EACH, high = 34.0 + i * 11.0, side = side, seed = randf() * TAU, up = false})
	Effects.quake(_floor)
	Effects.slam(_floor)
	Effects.shake = maxf(Effects.shake, 14.0)
	Effects.sound(&"finisher")


func run() -> void:
	var latest := 0.0
	for pillar in _pillars:
		latest = maxf(latest, pillar.when)
		if pillar.up or _age < pillar.when:
			continue
		pillar.up = true
		var at: Vector2 = pillar.at
		Effects.kick_dust(at, pillar.side, 7)
		Effects.shake = maxf(Effects.shake, 7.0)
		for foe: Node2D in captain.foes():
			if foe in _hit or absf(foe.global_position.x - at.x) > STEP * 0.62 or at.y - foe.global_position.y > float(data.high):
				continue
			_hit.append(foe)
			captain.rope_hit(foe, data.damage, pillar.side * data.push, data.up, true)
			Effects.number(foe.global_position - Vector2(0, 100), data.cheer, shades[0])
	# Anyone right beside him is caught by the slam itself.
	if _age < EACH:
		for foe: Node2D in captain.foes():
			if foe in _hit or absf(foe.global_position.x - _floor.x) > STEP * 0.7 or absf(foe.global_position.y - _floor.y) > float(data.high):
				continue
			_hit.append(foe)
			var away := signf(foe.global_position.x - captain.global_position.x)
			captain.rope_hit(foe, data.damage, away * data.push, data.up, true)
			Effects.number(foe.global_position - Vector2(0, 100), data.cheer, shades[0])
	if _age > latest + HOLD + 0.2:
		queue_free()


func paint() -> void:
	for pillar in _pillars:
		var time: float = _age - float(pillar.when)
		if time < 0.0 or time > HOLD + 0.18:
			continue
		var rise := 1.0 - pow(1.0 - minf(1.0, time / UP), 3.0)
		var sink := clampf((time - HOLD) / 0.18, 0.0, 1.0)
		var tall: float = float(pillar.high) * rise * (1.0 - sink)
		var at: Vector2 = pillar.at
		var lean: float = float(pillar.side) * tall * 0.16
		var wide := 19.0
		var top := at + Vector2(lean, -tall)
		var left := PackedVector2Array([at + Vector2(-wide, 0), top + Vector2(-wide * 0.62, tall * 0.12), top + Vector2(-2, -tall * 0.14), at + Vector2(3, 0)])
		var right := PackedVector2Array([at + Vector2(3, 0), top + Vector2(-2, -tall * 0.14), top + Vector2(wide * 0.66, tall * 0.08), at + Vector2(wide, 0)])
		if tall < 4.0:
			continue
		PowerUp.light(self, at, Vector2(40, 22), Color(shades[1], 0.8 * (1.0 - sink)))
		draw_colored_polygon(left, Color("8d86a8"))
		draw_colored_polygon(right, Color("4e4869"))
		for half: PackedVector2Array in [left, right]:
			draw_polyline(half, Color("1a1730"), 2.6, true)
		draw_polyline(PackedVector2Array([left[1], left[2], right[2]]), Color.WHITE, 2.0, true)
		# The power still glowing in its cracks.
		var crack := PackedVector2Array()
		for i in 6:
			var s := i / 5.0
			crack.append(at.lerp(top, s) + Vector2(sin(float(pillar.seed) + i * 2.3) * 6.0, 0))
		draw_polyline(crack, Color(shades[1], 1.0 - sink), 4.0, true)
		draw_polyline(crack, Color(1, 1, 1, 1.0 - sink), 1.4, true)
