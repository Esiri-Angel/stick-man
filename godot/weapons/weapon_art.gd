@tool
class_name WeaponArt
## Draws every weapon in the Captain's hands, and knows where its cutting end is.
## Shapes are made of points (across, along): "along" runs from the hand to the tip.

const DARK := Color("2c253c")
const WOOD := Color("6b4a33")
const GOLD := Color("f2c65a")
const TASSEL := Color("e8455e")
const LONG: Dictionary[StringName, float] = {
	&"katana": 37.0, &"dual": 21.0, &"staff": 34.0, &"maul": 34.0, &"sai": 19.0, &"fans": 19.0, &"axes": 24.0, &"sickle": 21.0, &"machete": 27.0, &"bat": 36.0,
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
			_blade(brush, metal, 37.0, 1.9, clock)
		&"dual":
			_blade(brush, metal, 21.0, 1.8, clock)
		&"staff", &"maul":
			_staff(brush, metal, kind == &"maul", clock)
		&"sai":
			_sai(brush, metal, clock)
		&"fans":
			_fan(brush, metal.darkened(0.25) if back else metal, clock + (1.7 if back else 0.0))
		&"axes":
			_axe(brush, metal, clock)
		&"bat":
			_bat(brush, metal, clock)
		&"machete":
			_machete(brush, metal, clock)
		&"nunchaku":
			_nunchucks(brush, j, metal)
		&"sickle":
			if back:
				_sickle(brush, metal, clock)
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
			brush.bar_at(from + dir * 2.5, from + dir * 11.0, 3.3, 0.2, metal.lightened(0.45))
			brush.bar_at(from + dir * 2.5, from + dir * 8.0, 1.0, 0.2, Color.WHITE)
			brush.dot(from, 2.6, GOLD)
			if not plain:
				# A red ribbon behind the dart.
				var side := dir.orthogonal()
				var ribbon := PackedVector2Array()
				for i in 7:
					ribbon.append(from - dir * i * 2.6 + side * sin(clock * 14.0 - i * 0.9) * i * 0.7 + Vector2(0, i * i * 0.18))
				c.draw_polyline(ribbon, TASSEL, 2.0, true)
	if not plain:
		_shine(brush, weapon.power, kind, clock)
		if weapon.get("element", "") == "Lightning":
			var length: float = LONG[kind] - 1.0
			Electric.along_blade(c, brush.at(Vector2(0, 6)), brush.at(Vector2(-2.4, length)), clock, 1 if back else 0)


## A silk tassel that swings from the end of a grip.
static func _tassel(b: Brush, from: Vector2, colour: Color, clock: float, long := 11.0) -> void:
	if b.plain:
		return
	for i in 3:
		var sway := sin(clock * 5.0 + i * 1.3) * 2.2
		var mid := b.at(from) + Vector2(-2.0 + i * 1.6 + sway * 0.5, long * 0.55)
		b.c.draw_polyline(PackedVector2Array([b.at(from), mid, mid + Vector2(sway, long * 0.45)]), colour.lightened(i * 0.14), 1.3, true)
	b.dot(b.at(from), 1.5, GOLD)


static func _blade(b: Brush, metal: Color, length: float, wide: float, clock := 0.0) -> void:
	# The handle, wrapped in diamonds, with a gold cap.
	_tassel(b, Vector2(0, -8), TASSEL, clock, 9.0)
	b.bar(Vector2(0, -7.5), Vector2(0, 3), 1.9, 1.8, DARK)
	b.bar(Vector2(0, -8.4), Vector2(0, -6.6), 2.1, 2.1, GOLD)
	if not b.plain:
		for i in 3:
			var y := -4.6 + i * 2.6
			b.shape(PackedVector2Array([Vector2(0, y - 1.2), Vector2(1.1, y), Vector2(0, y + 1.2), Vector2(-1.1, y)]), metal.lightened(0.2))
	# A blade that bends a little: dark steel along the back, a bright edge in front.
	var back := PackedVector2Array()
	var middle := PackedVector2Array()
	var edge := PackedVector2Array()
	for i in 9:
		var t := i / 8.0
		var at := Vector2(-3.4 * t * t, lerpf(5.0, length, t))
		var half := wide * 1.45 * (1.0 - pow(t, 5.0) * 0.92)
		back.append(at + Vector2(half * 0.85, 0))
		middle.append(at + Vector2(half * 0.05, 0))
		edge.append(at - Vector2(half, 0))
	var whole := back.duplicate()
	var front := edge.duplicate()
	front.reverse()
	whole.append_array(front)
	b.path(whole, 1.5, DARK)
	b.shape(whole, metal.darkened(0.22))
	if not b.plain:
		var bright := middle.duplicate()
		bright.append_array(front)
		b.shape(bright, metal.lightened(0.38))
		# The wavy temper line, and a light along the very edge.
		var wave := PackedVector2Array()
		for i in 15:
			var t := i / 14.0
			wave.append(Vector2(-3.4 * t * t - wide * 0.55 + (0.45 if i % 2 else -0.25), lerpf(7.0, length - 4.0, t)))
		b.path(wave, 0.7, Color.WHITE)
		b.path(edge, 0.8, Color.WHITE)
	# A gold guard with a gem in it.
	b.bar(Vector2(-3.0, 4.2), Vector2(3.0, 4.2), 1.5, 1.5, GOLD.darkened(0.25))
	b.bar(Vector2(-4.6, 4.2), Vector2(4.6, 4.2), 0.8, 0.8, GOLD)
	if not b.plain:
		b.dot(b.at(Vector2(0, 4.2)), 1.2, metal.lightened(0.5))
		b.bar(Vector2(0, 5.4), Vector2(0, 7.2), 1.3, 1.1, GOLD)


static func _staff(b: Brush, metal: Color, maul: bool, clock := 0.0) -> void:
	b.bar(Vector2(0, -25), Vector2(0, 34), 2.8, 2.8, DARK)
	b.bar(Vector2(0, -24), Vector2(0, 33), 2.0, 2.0, WOOD if maul else metal.darkened(0.35))
	if not b.plain:
		b.bar(Vector2(0.9, -22), Vector2(0.9, 30), 0.45, 0.45, (WOOD if maul else metal).lightened(0.3))
	for y: float in [-9.0, -5.0, 9.0, 13.0]:
		b.bar(Vector2(-2.0, y), Vector2(2.0, y + 0.6), 0.9, 0.9, GOLD)
	if maul:
		_tassel(b, Vector2(0, 24), Color("ff6a3c"), clock)
		b.shape(PackedVector2Array([Vector2(-11, 27), Vector2(-7, 25.5), Vector2(7, 25.5), Vector2(11, 27), Vector2(11, 37), Vector2(7, 38.5), Vector2(-7, 38.5), Vector2(-11, 37)]), Color("4a3a40"))
		if not b.plain:
			b.shape(PackedVector2Array([Vector2(-7, 36), Vector2(7, 36), Vector2(7, 38), Vector2(-7, 38)]), Color("7a6470"))
			# Cracks that burn from inside.
			var glow := metal.lightened(0.2 + 0.2 * sin(clock * 9.0))
			b.path(PackedVector2Array([Vector2(-7, 28), Vector2(-3, 32), Vector2(-5, 36)]), 1.2, glow)
			b.path(PackedVector2Array([Vector2(-3, 32), Vector2(3, 31), Vector2(6, 35)]), 1.2, glow)
			b.path(PackedVector2Array([Vector2(3, 31), Vector2(7, 28)]), 1.0, glow)
		for x: float in [-9.5, 9.5]:
			b.bar(Vector2(x, 26.5), Vector2(x, 37.5), 1.2, 1.2, GOLD)
		b.shape(PackedVector2Array([Vector2(-2.5, 38), Vector2(0, 43), Vector2(2.5, 38)]), metal)
		return
	_tassel(b, Vector2(0, 23), Color("ff5d73"), clock)
	for ends: Array in [[-24.0, -16.0], [25.0, 33.0]]:
		b.bar(Vector2(0, ends[0]), Vector2(0, ends[1]), 2.6, 2.6, metal)
		b.bar(Vector2(-2.9, ends[0]), Vector2(2.9, ends[0]), 0.9, 0.9, GOLD)
		b.bar(Vector2(-2.9, ends[1]), Vector2(2.9, ends[1]), 0.9, 0.9, GOLD)
		if not b.plain:
			var y: float = (float(ends[0]) + float(ends[1])) / 2.0
			b.shape(PackedVector2Array([Vector2(0, y - 2.6), Vector2(1.6, y), Vector2(0, y + 2.6), Vector2(-1.6, y)]), Color.WHITE.lerp(metal, 0.3))
	b.shape(PackedVector2Array([Vector2(-2.0, 34), Vector2(0, 38.5), Vector2(2.0, 34)]), GOLD)


## Made of light, for the home run swing.
static func _bat(b: Brush, light: Color, clock: float) -> void:
	b.bar(Vector2(0, -7), Vector2(0, -6), 2.6, 2.6, light)
	b.bar(Vector2(0, -6), Vector2(0, 10), 1.5, 1.7, light)
	b.bar(Vector2(0, 10), Vector2(0, 24), 1.7, 3.7, light)
	b.bar(Vector2(0, 24), Vector2(0, 34), 3.7, 3.9, light)
	if not b.plain:
		b.bar(Vector2(0.4, 8), Vector2(0.6, 33), 0.6, 1.9 + 0.4 * sin(clock * 30.0), Color.WHITE)


static func _machete(b: Brush, metal: Color, clock := 0.0) -> void:
	_tassel(b, Vector2(0, -8), Color("ff5a2e"), clock, 9.0)
	b.bar(Vector2(0, -7), Vector2(0, 3), 2.0, 1.9, DARK)
	b.bar(Vector2(0, -8), Vector2(0, -6.4), 2.3, 2.3, GOLD)
	b.bar(Vector2(-3.6, 3.6), Vector2(3.6, 3.6), 1.2, 1.2, GOLD)
	# Straight back, a belly that swells toward the tip, and a clipped point.
	var blade := PackedVector2Array([Vector2(2.2, 4), Vector2(2.6, 20), Vector2(1.0, 30), Vector2(-4.4, 26), Vector2(-6.6, 19.5), Vector2(-4.8, 12), Vector2(-2.6, 4)])
	b.path(blade + PackedVector2Array([blade[0]]), 1.8, DARK)
	b.shape(blade, Color("4d4a5c"))
	if not b.plain:
		b.shape(PackedVector2Array([Vector2(1.0, 30), Vector2(-4.4, 26), Vector2(-6.6, 19.5), Vector2(-4.8, 12), Vector2(-2.6, 4), Vector2(-0.6, 4), Vector2(-2.2, 12), Vector2(-3.4, 19.5), Vector2(-1.6, 24.6)]), metal)
		b.path(PackedVector2Array([Vector2(1.0, 30), Vector2(-4.4, 26), Vector2(-6.6, 19.5), Vector2(-4.8, 12), Vector2(-2.6, 4)]), 1.3, Color("fff3b0"))
		# A vein of fire down the middle.
		var vein := PackedVector2Array()
		for i in 7:
			vein.append(Vector2(0.3 + (0.8 if i % 2 else -0.6), 7.0 + i * 3.0))
		b.path(vein, 1.6, Color("ff6a2a"))
		b.path(vein, 0.6, Color("ffe27a").lerp(Color.WHITE, 0.5 + 0.5 * sin(clock * 11.0)))


static func _sai(b: Brush, metal: Color, clock := 0.0) -> void:
	_tassel(b, Vector2(0, -6.5), Color("ff4d7a"), clock, 10.0)
	b.bar(Vector2(0, -6), Vector2(0, 2), 2.0, 1.8, Color("7a3342"))
	if not b.plain:
		for i in 3:
			b.bar(Vector2(-1.7, -4.6 + i * 2.4), Vector2(1.7, -3.6 + i * 2.4), 0.4, 0.4, Color("e8b7c0"))
	b.dot(b.at(Vector2(0, -6.8)), 2.0, GOLD)
	b.shape(PackedVector2Array([Vector2(-1.9, 2), Vector2(-1.2, 15), Vector2(0, 21), Vector2(1.2, 15), Vector2(1.9, 2)]), metal)
	for side: float in [-1.0, 1.0]:
		b.bar(Vector2(0, 2.5), Vector2(4.6 * side, 3.8), 1.2, 1.1, metal)
		b.bar(Vector2(4.6 * side, 3.8), Vector2(5.8 * side, 11.0), 1.1, 0.3, metal)
	b.bar(Vector2(-2.0, 2.4), Vector2(2.0, 2.4), 1.2, 1.2, GOLD)
	if not b.plain:
		b.bar(Vector2(0, 4), Vector2(0, 17), 0.5, 0.2, Color.WHITE)


static func _axe(b: Brush, metal: Color, clock := 0.0) -> void:
	_tassel(b, Vector2(0, -7.5), Color("e0653a"), clock, 9.0)
	b.bar(Vector2(0, -8), Vector2(0, 25), 2.4, 2.4, DARK)
	b.bar(Vector2(0, -7), Vector2(0, 24), 1.6, 1.6, WOOD)
	for y: float in [-6.0, -2.0, 2.0]:
		b.bar(Vector2(-1.8, y), Vector2(1.8, y + 1.4), 0.6, 0.6, Color("c9a06a"))
	# The edge faces the enemy and leads every downward chop.
	var head := PackedVector2Array([Vector2(0, 11.5), Vector2(-5.5, 10.5), Vector2(-12, 5), Vector2(-14.5, 11), Vector2(-15, 17), Vector2(-14, 23), Vector2(-11, 28), Vector2(-5.5, 23), Vector2(0, 22)])
	b.path(head + PackedVector2Array([head[0]]), 1.8, DARK)
	b.shape(head, metal)
	b.shape(PackedVector2Array([Vector2(0, 13), Vector2(6, 14.5), Vector2(8.5, 17), Vector2(6, 19.5), Vector2(0, 21)]), metal.darkened(0.35))
	if not b.plain:
		b.shape(PackedVector2Array([Vector2(0, 13), Vector2(-6, 12.5), Vector2(-9.5, 10), Vector2(-9, 17), Vector2(-9, 23), Vector2(-6, 21.5), Vector2(0, 20.5)]), metal.darkened(0.42))
		# A gold mark cut into the head, and a bright edge.
		b.path(PackedVector2Array([Vector2(-2, 17), Vector2(-5, 14), Vector2(-7.5, 17), Vector2(-5, 20), Vector2(-2, 17)]), 0.9, GOLD)
		b.path(PackedVector2Array([Vector2(-12, 5), Vector2(-14.5, 11), Vector2(-15, 17), Vector2(-14, 23), Vector2(-11, 28)]), 1.5, Color.WHITE)
	b.bar(Vector2(0, 23), Vector2(0, 29), 1.4, 0.2, GOLD)
	b.bar(Vector2(-1.9, 11.5), Vector2(1.9, 11.5), 1.0, 1.0, GOLD)


static func _fan(b: Brush, cloth: Color, clock := 0.0) -> void:
	const RIBS := 9
	const OPEN := 1.0
	const LONG_RIB := 21.0
	_tassel(b, Vector2(0, -1), Color("ff6ec7"), clock, 10.0)
	var edge := PackedVector2Array([Vector2.ZERO])
	for i in RIBS:
		var a := lerpf(-OPEN, OPEN, i / (RIBS - 1.0))
		edge.append(Vector2(sin(a), cos(a)) * LONG_RIB)
		if i < RIBS - 1:
			a += OPEN / (RIBS - 1.0)
			edge.append(Vector2(sin(a), cos(a)) * (LONG_RIB - 1.8))
	b.path(edge + PackedVector2Array([Vector2.ZERO]), 1.6, DARK)
	b.shape(edge, cloth)
	if b.plain:
		return
	# Silk that turns from deep violet at the pivot to rose at the rim.
	for i in RIBS - 1:
		var a := lerpf(-OPEN, OPEN, i / (RIBS - 1.0))
		var z := lerpf(-OPEN, OPEN, (i + 1) / (RIBS - 1.0))
		var one := Vector2(sin(a), cos(a))
		var two := Vector2(sin(z), cos(z))
		var deep := cloth.darkened(0.35 if i % 2 else 0.22)
		var rose := cloth.lerp(Color("ffb3e2"), 0.75 if i % 2 else 0.6)
		b.c.draw_primitive([b.at(one * 4.0), b.at(one * LONG_RIB), b.at(two * LONG_RIB), b.at(two * 4.0)], [deep, rose, rose, deep], PackedVector2Array())
	var band := PackedVector2Array()
	var rim := PackedVector2Array()
	for i in RIBS:
		var a := lerpf(-OPEN, OPEN, i / (RIBS - 1.0))
		var way := Vector2(sin(a), cos(a))
		b.path(PackedVector2Array([Vector2.ZERO, way * LONG_RIB]), 0.7, Color("f3eeff"))
		band.append(way * 11.0)
		rim.append(way * (LONG_RIB - 0.4))
		b.dot(b.at(way * (LONG_RIB + 0.4)), 0.9, GOLD)
	b.path(band, 1.2, GOLD)
	b.path(rim, 1.1, Color.WHITE)
	# A blossom painted on the silk.
	for i in 5:
		b.dot(b.at(Vector2(-3.0, 15.5) + Vector2.from_angle(i * TAU / 5.0) * 1.9), 1.3, Color("fff0f8"))
	b.dot(b.at(Vector2(-3.0, 15.5)), 0.9, GOLD)
	b.dot(b.hand, 1.8, GOLD)


static func _sickle(b: Brush, metal: Color, clock := 0.0) -> void:
	_tassel(b, Vector2(0, -10), Color("7fdcff"), clock, 9.0)
	b.bar(Vector2(0, -10), Vector2(0, 18), 2.5, 2.4, DARK)
	b.bar(Vector2(0, -9), Vector2(0, 17), 1.7, 1.6, Color("6a4a63"))
	for y: float in [-8.0, -3.0, 2.0]:
		b.bar(Vector2(-1.8, y), Vector2(1.8, y + 1.2), 0.6, 0.6, Color("cfd6e2"))
	b.bar(Vector2(0, 13), Vector2(0, 17), 2.5, 2.5, GOLD)
	# The blade curves forward and down, ready to reap, with teeth of ice along its back.
	for at: Array in [[Vector2(-1, 22), Vector2(-3, 27)], [Vector2(-6, 22.6), Vector2(-10, 26)], [Vector2(-11, 20.5), Vector2(-16.5, 22.5)]]:
		b.bar(at[0], at[1], 1.6, 0.15, metal.lightened(0.55))
	var blade := PackedVector2Array([Vector2(2, 15), Vector2(-7, 15.4), Vector2(-14.5, 11.5), Vector2(-22.5, 1), Vector2(-21, 12), Vector2(-15.5, 19.5), Vector2(-6, 23.4), Vector2(2, 22)])
	b.path(blade + PackedVector2Array([blade[0]]), 1.8, DARK)
	b.shape(blade, metal)
	if not b.plain:
		b.shape(PackedVector2Array([Vector2(2, 18.5), Vector2(-6.5, 19), Vector2(-13.5, 16), Vector2(-15.5, 19.5), Vector2(-6, 23.4), Vector2(2, 22)]), metal.darkened(0.35))
		b.path(PackedVector2Array([Vector2(-7, 15.4), Vector2(-14.5, 11.5), Vector2(-22.5, 1)]), 1.4, Color.WHITE)
		b.dot(b.at(Vector2(-3, 18.5)), 1.4, Color.WHITE)


static func _nunchucks(b: Brush, j: Dictionary[StringName, Vector2], metal: Color) -> void:
	var one := b.hand - b.along * 4.0
	var two := b.hand + b.along * 9.0
	var three := two + j.grip_b * 5.0
	var four := three + j.grip_b * 14.0
	b.bar_at(two, three, 0.7, 0.7, Color("cfd6e2"))
	for stick: Array in [[one, two], [three, four]]:
		var from: Vector2 = stick[0]
		var to: Vector2 = stick[1]
		b.bar_at(from, to, 2.8, 2.8, DARK)
		b.bar_at(from, to, 2.1, 2.1, metal.darkened(0.3))
		if not b.plain:
			b.bar_at(from.lerp(to, 0.1), from.lerp(to, 0.9), 0.5, 0.5, metal.lightened(0.45))
		for t: float in [0.0, 0.22, 0.78, 1.0]:
			b.dot(from.lerp(to, t), 2.3, GOLD)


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
