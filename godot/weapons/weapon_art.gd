@tool
class_name WeaponArt
## Draws every weapon in the Captain's hands, and knows where its cutting end is.
## Shapes are made of points (across, along): "along" runs from the hand to the tip.

const DARK := Color("2c253c")
const WOOD := Color("6b4a33")
const LONG: Dictionary[StringName, float] = {
	&"katana": 37.0, &"dual": 21.0, &"staff": 34.0, &"sai": 19.0, &"fans": 19.0, &"axes": 24.0, &"sickle": 21.0, &"machete": 27.0, &"bat": 36.0,
}
const BREEZE := Color("d9f7e8")
const PAIRED: Array[StringName] = [&"dual", &"sai", &"fans", &"axes", &"sickle", &"machete"]


## The end that hits.
static func tip(j: Dictionary[StringName, Vector2], kind: StringName, back := false) -> Vector2:
	if back:
		return j.hand_b + j.grip_b * float(LONG.get(kind, 15.0))
	match kind:
		&"rope":
			return j.hand_f + j.grip_f * (j.line.x + 9.0)
		&"sickle":
			return j.hand_f + j.grip_f * (j.line.x + 4.0)
		&"nunchaku":
			return j.hand_f + j.grip_f * 10.0 + j.grip_b * 18.0
	return j.hand_f + j.grip_f * float(LONG.get(kind, 20.0))


## Where the cutting part begins.
static func base(j: Dictionary[StringName, Vector2], kind: StringName, back := false) -> Vector2:
	var hand := j.hand_b if back else j.hand_f
	return hand.lerp(tip(j, kind, back), 0.72 if kind in [&"rope", &"sickle"] and not back else 0.3)


## `only` paints a silhouette when `plain` is true; `grow` makes everything a little fatter for outlines.
static func paint(c: CanvasItem, j: Dictionary[StringName, Vector2], weapon: Dictionary, back: bool, only: Color, plain: bool, grow: float, clock: float) -> void:
	var kind: StringName = weapon.kind
	if back and not kind in PAIRED:
		return
	var hand := j.hand_b if back else j.hand_f
	var dir := j.grip_b if back else j.grip_f
	var brush := Brush.new()
	brush.c = c
	brush.hand = hand
	brush.along = dir
	brush.across = Vector2(dir.y, -dir.x)
	brush.only = only
	brush.plain = plain
	brush.grow = grow
	var metal: Color = weapon.colour
	match kind:
		&"katana":
			_blade(brush, metal, 36.0, 1.9)
		&"dual":
			_blade(brush, metal, 20.0, 1.8)
		&"staff":
			_staff(brush, metal, weapon.power == &"ember")
		&"sai":
			_sai(brush, metal)
		&"fans":
			_fan(brush, metal.darkened(0.25) if back else metal)
		&"axes":
			_axe(brush, metal)
		&"bat":
			_bat(brush, metal, clock)
		&"machete":
			_machete(brush, metal)
		&"nunchaku":
			_nunchucks(brush, j, metal)
		&"sickle":
			if back:
				_sickle(brush, metal)
			else:
				_line(brush, j, metal, 1.0)
				var ball := hand + dir * j.line.x
				brush.dot(ball, 4.6, Color("4b5263"))
				brush.dot(ball + Vector2(-1.3, -1.5), 1.5, metal)
				if not plain:
					# Ice spikes on the ball.
					for i in 6:
						var way := Vector2.from_angle(i * TAU / 6.0 + dir.angle())
						brush.bar_at(ball + way * 4.0, ball + way * 7.6, 1.4, 0.2, metal.lightened(0.35))
		&"rope":
			_line(brush, j, metal, 0.8)
			var from := hand + dir * j.line.x
			brush.bar_at(from - dir * 1.5, from + dir * 2.5, 2.4, 2.6, metal)
			brush.bar_at(from + dir * 2.5, from + dir * 10.0, 2.6, 0.3, metal.lightened(0.3))
	if not plain:
		_shine(brush, weapon.power, kind, clock)
		if weapon.get("element", "") == "Lightning":
			var length: float = LONG[kind] - 1.0
			Electric.along_blade(c, brush.at(Vector2(0, 6)), brush.at(Vector2(-2.4, length)), clock, 1 if back else 0)


static func _blade(b: Brush, metal: Color, length: float, wide: float) -> void:
	b.bar(Vector2(0, -7), Vector2(0, 3), 1.5, 1.5, DARK)
	if not b.plain:
		for i in 3:
			b.bar(Vector2(-1.2, -5.0 + i * 2.6), Vector2(1.2, -4.2 + i * 2.6), 0.4, 0.4, metal.darkened(0.2))
	b.bar(Vector2(-3.4, 4), Vector2(3.4, 4), 1.1, 1.1, Color("d8b45a"))
	# The blade bends a little, like a real one.
	var before := Vector2(0, 5)
	for i in range(1, 7):
		var t := i / 6.0
		var next := Vector2(-2.6 * t * t, lerpf(5.0, length, t))
		b.bar(before, next, wide * (1.0 if i < 6 else 0.9), wide if i < 6 else 0.25, metal)
		before = next
	if not b.plain:
		b.bar(Vector2(0.9, 6), Vector2(-1.2, length * 0.82), 0.45, 0.35, Color.WHITE)


static func _staff(b: Brush, metal: Color, maul: bool) -> void:
	b.bar(Vector2(0, -24), Vector2(0, 33), 1.8, 1.8, WOOD if maul else metal.darkened(0.35))
	if maul:
		b.bar(Vector2(-7, 32), Vector2(7, 32), 4.6, 4.6, Color("4a3a40"))
		if not b.plain:
			b.bar(Vector2(-7, 32), Vector2(7, 32), 2.2, 2.2, metal)
			b.bar(Vector2(-10, 30), Vector2(-10, 34), 1.0, 1.0, metal.lightened(0.4))
			b.bar(Vector2(10, 30), Vector2(10, 34), 1.0, 1.0, metal.lightened(0.4))
		return
	for ends: Array in [[-24.0, -16.0], [25.0, 33.0]]:
		b.bar(Vector2(0, ends[0]), Vector2(0, ends[1]), 2.3, 2.3, metal)
	if not b.plain:
		b.bar(Vector2(0.7, -14), Vector2(0.7, 23), 0.4, 0.4, metal.lightened(0.2))


## Made of light, for the home run swing.
static func _bat(b: Brush, light: Color, clock: float) -> void:
	b.bar(Vector2(0, -7), Vector2(0, -6), 2.6, 2.6, light)
	b.bar(Vector2(0, -6), Vector2(0, 10), 1.5, 1.7, light)
	b.bar(Vector2(0, 10), Vector2(0, 24), 1.7, 3.7, light)
	b.bar(Vector2(0, 24), Vector2(0, 34), 3.7, 3.9, light)
	if not b.plain:
		b.bar(Vector2(0.4, 8), Vector2(0.6, 33), 0.6, 1.9 + 0.4 * sin(clock * 30.0), Color.WHITE)


static func _machete(b: Brush, metal: Color) -> void:
	b.bar(Vector2(0, -7), Vector2(0, 3), 1.7, 1.6, DARK)
	b.bar(Vector2(-2.6, 3.6), Vector2(2.6, 3.6), 1.0, 1.0, Color("d8b45a"))
	# Straight back, a belly that swells toward the tip, and a clipped point.
	b.shape(PackedVector2Array([Vector2(1.8, 4), Vector2(2.2, 20), Vector2(0.6, 27.5), Vector2(-3.8, 24.5), Vector2(-5.4, 19), Vector2(-4.0, 12), Vector2(-2.0, 4)]), Color("4d4a5c"))
	if not b.plain:
		b.shape(PackedVector2Array([Vector2(0.6, 27.5), Vector2(-3.8, 24.5), Vector2(-5.4, 19), Vector2(-4.0, 12), Vector2(-2.0, 4), Vector2(-0.6, 4), Vector2(-2.0, 12), Vector2(-3.0, 19), Vector2(-1.6, 23.4)]), metal)
		b.path(PackedVector2Array([Vector2(0.6, 27.5), Vector2(-3.8, 24.5), Vector2(-5.4, 19), Vector2(-4.0, 12), Vector2(-2.0, 4)]), 1.0, Color("ffe9a8"))
		for y: float in [8.0, 11.0]:
			b.dot(b.at(Vector2(0.7, y)), 0.7, Color("2c253c"))


static func _sai(b: Brush, metal: Color) -> void:
	b.bar(Vector2(0, -6), Vector2(0, 2), 1.5, 1.4, Color("7a3342"))
	b.bar(Vector2(0, 2), Vector2(0, 19), 1.5, 0.35, metal)
	for side: float in [-1.0, 1.0]:
		b.bar(Vector2(0, 2.5), Vector2(4.2 * side, 3.6), 0.9, 0.9, metal)
		b.bar(Vector2(4.2 * side, 3.6), Vector2(5.0 * side, 9.5), 0.9, 0.35, metal)


static func _axe(b: Brush, metal: Color) -> void:
	b.bar(Vector2(0, -7), Vector2(0, 23), 1.5, 1.5, WOOD)
	# The edge faces the enemy and leads every downward chop.
	var head := PackedVector2Array([Vector2(0, 13), Vector2(-5, 12), Vector2(-10.5, 8.5), Vector2(-12.2, 12.5), Vector2(-12.6, 16.5), Vector2(-12.2, 20.5), Vector2(-10.5, 24.5), Vector2(-5, 21.5), Vector2(0, 20.5)])
	b.shape(head, metal)
	b.shape(PackedVector2Array([Vector2(0, 14), Vector2(4.5, 17), Vector2(0, 20)]), metal.darkened(0.35))
	if not b.plain:
		b.shape(PackedVector2Array([Vector2(0, 14), Vector2(-5, 13.4), Vector2(-5, 20), Vector2(0, 19.6)]), metal.darkened(0.3))
		b.path(PackedVector2Array([Vector2(-10.5, 8.5), Vector2(-12.2, 12.5), Vector2(-12.6, 16.5), Vector2(-12.2, 20.5), Vector2(-10.5, 24.5)]), 1.1, Color.WHITE)


static func _fan(b: Brush, cloth: Color) -> void:
	const RIBS := 7
	const OPEN := 0.86
	var edge := PackedVector2Array([Vector2.ZERO])
	for i in RIBS:
		var a := lerpf(-OPEN, OPEN, i / (RIBS - 1.0))
		edge.append(Vector2(sin(a), cos(a)) * 19.0)
		if i < RIBS - 1:
			a += OPEN / (RIBS - 1.0)
			edge.append(Vector2(sin(a), cos(a)) * 17.2)
	b.shape(edge, cloth)
	if b.plain:
		return
	var band := PackedVector2Array()
	for i in RIBS:
		var a := lerpf(-OPEN, OPEN, i / (RIBS - 1.0))
		var way := Vector2(sin(a), cos(a))
		b.path(PackedVector2Array([Vector2.ZERO, way * 19.0]), 0.8, Color("f3eeff"))
		band.append(way * 12.0)
	b.path(band, 1.5, Color("d8b45a"))
	b.dot(b.hand, 1.4, Color("d8b45a"))


static func _sickle(b: Brush, metal: Color) -> void:
	b.bar(Vector2(0, -9), Vector2(0, 17), 1.7, 1.6, Color("6a4a63"))
	b.bar(Vector2(0, 13), Vector2(0, 17), 2.3, 2.3, Color("d8b45a"))
	# The blade curves forward and down, ready to reap.
	b.shape(PackedVector2Array([Vector2(2, 15), Vector2(-7, 15.4), Vector2(-14.5, 11.5), Vector2(-21, 2.5), Vector2(-19.8, 12), Vector2(-14.5, 19), Vector2(-6, 22.6), Vector2(2, 21.5)]), metal)
	if not b.plain:
		b.shape(PackedVector2Array([Vector2(2, 18.5), Vector2(-6.5, 19), Vector2(-13.5, 16), Vector2(-14.5, 19), Vector2(-6, 22.6), Vector2(2, 21.5)]), metal.darkened(0.35))
		b.path(PackedVector2Array([Vector2(-7, 15.4), Vector2(-14.5, 11.5), Vector2(-21, 2.5)]), 1.2, Color.WHITE)


static func _nunchucks(b: Brush, j: Dictionary[StringName, Vector2], metal: Color) -> void:
	var one := b.hand - b.along * 4.0
	var two := b.hand + b.along * 9.0
	var three := two + j.grip_b * 5.0
	var four := three + j.grip_b * 14.0
	b.bar_at(two, three, 0.7, 0.7, Color("cfd6e2"))
	b.bar_at(one, two, 1.9, 1.7, metal.darkened(0.45))
	b.bar_at(three, four, 1.7, 2.0, metal.darkened(0.45))
	for at: Vector2 in [two, three, four]:
		b.dot(at, 2.0, metal)


## A rope or chain from the back hand, through the front hand, to the end that flies.
static func _line(b: Brush, j: Dictionary[StringName, Vector2], colour: Color, wide: float) -> void:
	var end := j.hand_f + j.grip_f * j.line.x
	var sag := maxf(0.0, 20.0 - j.line.x * 0.35)
	var points := PackedVector2Array()
	for part: Array in [[j.hand_b, j.hand_f, 9.0], [j.hand_f, end, sag]]:
		var middle: Vector2 = (part[0] + part[1]) / 2.0 + Vector2(0, part[2])
		for i in 11:
			var t := i / 10.0
			points.append((part[0] as Vector2).lerp(middle, t).lerp(middle.lerp(part[1], t), t))
	b.c.draw_polyline(points, b.only if b.plain else colour, (wide + b.grow) * 2.0, true)


## Small moving lights for the special weapons.
static func _shine(b: Brush, power: StringName, kind: StringName, clock: float) -> void:
	match power:
		&"ember":
			if kind == &"machete":
				for i in 6:
					var up := fposmod(clock * 2.4 + i * 0.17, 1.0)
					var from := b.at(Vector2(-2.5, 8.0 + i * 3.4)) + Vector2(sin(clock * 8.0 + i * 2.0) * 1.6, -up * 10.0)
					b.dot(from, 1.6 * (1.0 - up) + 0.2, Color("fff0a3") if i % 2 else Color("ff7a3a"))
				return
			for i in 5:
				var t := fposmod(clock * 2.2 + i * 0.21, 1.0)
				var at := b.at(Vector2(sin(i * 2.4) * 8.0, 32)) + Vector2(sin(clock * 9.0 + i) * 1.5, -3.0 - t * 13.0)
				b.dot(at, 2.7 * (1.0 - t) + 0.5, Color("fff0a3") if i % 2 else Color("ff874a"))
		&"frost":
			# Cold mist sinks from the blade.
			for i in 5:
				var t := fposmod(clock * 0.9 + i * 0.2, 1.0)
				var at := b.at(Vector2(-8.0 + i * 1.5, 18)) + Vector2(sin(clock * 3.0 + i * 1.9) * 5.0, t * 14.0)
				b.dot(at, 1.3 * (1.0 - t) + 0.2, Color(0.88, 0.98, 1.0, 1.0 - t))
		&"breeze":
			# A light wind curls round both ends of the staff.
			for end: float in [-20.0, 29.0]:
				var turn := clock * 6.0 + end
				b.c.draw_arc(b.at(Vector2(0, end)), 6.5, turn, turn + 1.6, 9, Color(BREEZE, 0.6), 1.1, true)
				b.c.draw_arc(b.at(Vector2(0, end)), 9.0, turn + PI, turn + PI + 1.1, 9, Color(BREEZE, 0.35), 0.9, true)
		&"gale":
			for i in 2:
				var turn := clock * 7.0 + i * PI
				b.c.draw_arc(b.at(Vector2(0, 12)), 13.0 + i * 3.0, turn, turn + 1.3, 10, Color(1, 1, 1, 0.45), 1.1, true)
		&"quake":
			for i in 3:
				var turn := clock * 2.6 + i * TAU / 3.0
				b.dot(b.at(Vector2(-6, 17)) + Vector2(cos(turn) * 12.0, sin(turn) * 5.0), 1.5 - i * 0.25, Color("b08a5e"))
		&"glass", &"chime":
			var t := fposmod(clock * 0.9, 1.6)
			if t < 1.0:
				b.dot(b.at(Vector2(-2.4 * t * t, lerpf(7.0, 34.0, t))), 1.9, Color.WHITE)


class Brush:
	var c: CanvasItem
	var hand: Vector2
	var along: Vector2
	var across: Vector2
	var only: Color
	var plain: bool
	var grow: float

	func at(p: Vector2) -> Vector2:
		return hand + across * p.x + along * p.y

	func bar(a: Vector2, z: Vector2, wide_a: float, wide_z: float, colour: Color) -> void:
		bar_at(at(a), at(z), wide_a, wide_z, colour)

	func bar_at(a: Vector2, z: Vector2, wide_a: float, wide_z: float, colour: Color) -> void:
		Stickman.part(c, a, z, wide_a + grow, wide_z + grow, only if plain else colour)

	func dot(p: Vector2, size: float, colour: Color) -> void:
		c.draw_circle(p, size + grow, only if plain else colour, true, -1.0, true)

	func path(points: PackedVector2Array, wide: float, colour: Color) -> void:
		var moved := PackedVector2Array()
		for p in points:
			moved.append(at(p))
		c.draw_polyline(moved, only if plain else colour, wide + grow * 2.0, true)

	func shape(points: PackedVector2Array, colour: Color) -> void:
		var moved := PackedVector2Array()
		for p in points:
			moved.append(at(p))
		c.draw_colored_polygon(moved, only if plain else colour)
		moved.append(moved[0])
		c.draw_polyline(moved, only if plain else colour, 0.6 + grow * 2.0, true)
