class_name SawMoons
extends Node2D
## Both blades, thrown. Each spins into a full moon of steel, one high and one low.
## They fly out, grind on the spot and come back to his hands.

const OUT := 0.3
const STAY := 0.34
const BACK := 0.3

var captain: Captain
var data: Dictionary
var shades: Array[Color] = []
var way := 1.0
var far := 190.0
var _age := 0.0
var _from := Vector2.ZERO
var _done: Array[Array] = [[], []]
var _next_grind := 0.0
var _spots: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var _trails: Array[PackedVector2Array] = [PackedVector2Array(), PackedVector2Array()]


static func throw(from: Captain, at: Vector2, move_data: Dictionary) -> void:
	var moons := SawMoons.new()
	moons.captain = from
	moons.data = move_data
	moons.way = from.facing
	moons.shades = Shine.of(from.weapon)
	moons.z_index = 40
	moons.add_to_group(&"blasts")
	moons._from = at
	moons._spots = [at, at]
	# As far as the enemy is, so they always get there.
	for foe: Node2D in from.foes():
		var ahead: float = (foe.global_position.x - at.x) * from.facing
		if ahead > 0.0:
			moons.far = clampf(ahead + 10.0, 150.0, 360.0)
			break
	from.get_parent().add_child(moons)
	from.figure.empty_hands = true


func _exit_tree() -> void:
	if is_instance_valid(captain):
		captain.figure.empty_hands = false


func _physics_process(delta: float) -> void:
	if not is_instance_valid(captain):
		queue_free()
		return
	if Effects.hitstop > 0.0:
		return
	_age += delta
	var back := clampf((_age - OUT - STAY) / BACK, 0.0, 1.0)
	for i in 2:
		var tip := _from + Vector2(way * far, -20.0 if i == 0 else 16.0)
		var spot: Vector2
		if _age < OUT + STAY:
			var out := 1.0 - pow(1.0 - minf(1.0, _age / OUT), 2.0)
			spot = _from.lerp(tip, out) + Vector2(0, (-34.0 if i == 0 else 14.0) * sin(PI * out))
		else:
			spot = tip.lerp(captain.global_position + Vector2(captain.facing * 14.0, -40), back * back)
			spot.y += (-40.0 if i == 0 else 20.0) * sin(PI * back)
		_spots[i] = spot
		_trails[i].insert(0, spot)
		if _trails[i].size() > 10:
			_trails[i].resize(10)
	var grinding := _age >= OUT and _age < OUT + STAY
	if grinding and _age >= _next_grind:
		_next_grind = _age + 0.09
		_done[0].clear()
		Effects.shake = maxf(Effects.shake, 4.0)
	_strike(0, way if _age < OUT else (-way if back > 0.0 else 0.0), back > 0.0)
	if back >= 1.0:
		Effects.sound(&"spark")
		Effects.ring(_spots[0], 34.0, 0.25, shades[1])
		queue_free()
	queue_redraw()


func _strike(list: int, push: float, last: bool) -> void:
	for foe: Node2D in captain.foes():
		for spot in _spots:
			var gap: Vector2 = foe.global_position - Vector2(0, 34) - spot
			if foe in _done[1 if last else list] or absf(gap.x) > 44.0 or absf(gap.y) > 62.0:
				continue
			_done[1 if last else list].append(foe)
			captain.boot_hit(foe, data, push, last)


func _draw() -> void:
	draw_set_transform_matrix(get_global_transform().affine_inverse())
	for i in 2:
		var trail := _trails[i]
		for k in trail.size() - 1:
			var s := 1.0 - float(k) / trail.size()
			draw_line(trail[k], trail[k + 1], Color(shades[2], 0.6 * s), 30.0 * s, true)
			draw_line(trail[k], trail[k + 1], Color(shades[1], 0.8 * s), 14.0 * s, true)
		var at := _spots[i]
		var turn := way * _age * 34.0 + i * PI / 3.0
		PowerUp.light(self, at, Vector2.ONE * 56.0, Color(shades[1], 0.55))
		draw_circle(at, 27.0, Color(shades[2], 0.45), true, -1.0, true)
		# Three curved blades chasing each other round.
		for b in 3:
			var a := turn + b * TAU / 3.0
			var blade := PackedVector2Array()
			for k in 8:
				blade.append(at + Vector2.from_angle(a + k * 0.24) * lerpf(9.0, 32.0, k / 7.0))
			for k in 8:
				blade.append(at + Vector2.from_angle(a + (7 - k) * 0.2 - 0.34) * lerpf(9.0, 30.0, (7 - k) / 7.0))
			draw_colored_polygon(blade, shades[1])
			draw_polyline(blade.slice(0, 8), Color.WHITE, 2.0, true)
		draw_circle(at, 9.0, shades[0], true, -1.0, true)
		draw_circle(at, 4.0, Color.WHITE, true, -1.0, true)
		draw_arc(at, 33.0, turn * 1.3, turn * 1.3 + 4.0, 24, Color(1, 1, 1, 0.8), 1.4, true)
	draw_set_transform(Vector2.ZERO)
