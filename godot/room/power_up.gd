class_name PowerUp
## The pictures round the Captain while he charges a big move: a flame aura, light on the
## ground, floating stones, the ball of light and the energy in his fist or weapon.
## Everything is worked out from the clock, so there is nothing to clean up afterwards.

## The glow starts yellow and ends blue. White in between keeps the change from looking grey.
const START := Color("ffb31f")
const BETWEEN := Color("ffe9b0")
const FULL := Color("3f9bff")
## Second powers are pink first and end purple.
const SECOND_START := Color("ff5fae")
const SECOND_BETWEEN := Color("ffd3f3")
const SECOND_FULL := Color("9a4dff")

static var _soft: GradientTexture2D


static func colour_at(power: float, second := false) -> Color:
	var t := clampf(power, 0.0, 1.0)
	var between := SECOND_BETWEEN if second else BETWEEN
	if t < 0.7:
		return (SECOND_START if second else START).lerp(between, smoothstep(0.5, 0.7, t))
	return between.lerp(SECOND_FULL if second else FULL, smoothstep(0.7, 0.9, t))


## The round fade every light is made of.
static func soft() -> Texture2D:
	if not _soft:
		var fade := Gradient.new()
		fade.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
		fade.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.5), Color(1, 1, 1, 0.12), Color(1, 1, 1, 0)])
		_soft = GradientTexture2D.new()
		_soft.gradient = fade
		_soft.fill = GradientTexture2D.FILL_RADIAL
		_soft.fill_from = Vector2(0.5, 0.5)
		_soft.fill_to = Vector2(1.0, 0.5)
		_soft.width = 64
		_soft.height = 64
	return _soft


## A soft round light.
static func light(on: CanvasItem, at: Vector2, size: Vector2, colour: Color) -> void:
	on.draw_texture_rect(soft(), Rect2(at - size, size * 2.0), false, colour)


static func draw_back(on: CanvasItem, j: Dictionary[StringName, Vector2], power: float, colour: Color, clock: float, strength := 1.0) -> void:
	var full := power >= 1.0
	# Less light while the colour is nearly white. The small first flames are a bit stronger.
	var dim := lerpf(1.0, 0.5, smoothstep(0.6, 0.85, colour.get_luminance())) * lerpf(1.7, 1.0, minf(1.0, power * 1.5)) * strength
	var middle := (j.hip + j.shoulder) / 2.0
	_ribbons(on, middle, power, colour, clock, strength)
	# Light on the ground, with rings running outwards.
	light(on, Vector2(middle.x, 1), Vector2(70 + 60 * power, 11 + 7 * power), Color(colour, (0.35 + 0.4 * power) * dim))
	on.draw_set_transform(Vector2(middle.x, 1), 0.0, Vector2(1.0, 0.2))
	for i in 3:
		var t := fposmod(clock * 1.5 + i / 3.0, 1.0)
		on.draw_arc(Vector2.ZERO, 14.0 + t * (50.0 + 55.0 * power), 0, TAU, 48, Color(colour, (1.0 - t) * 0.55 * (0.4 + power)), 3.0, true)
	on.draw_set_transform(Vector2.ZERO)
	light(on, middle, Vector2(52, 66) * (0.7 + 0.5 * power), Color(colour, (0.09 + 0.07 * power) * dim))
	# The aura: tongues of flame that lick upwards from the edge of his body.
	for layer: Array in [[1.0, 0.1, 0.0], [0.82, 0.12, 1.7], [0.64, 0.12, 3.1]]:
		_flames(on, middle, layer[0] * (0.62 + 0.5 * power), Color(colour, layer[1] * 0.68 * (0.5 + power) * dim), clock + layer[2], power)
	# Small flames leaving his arms, legs and head.
	var from: Array[Vector2] = [j.hand_f, j.elbow_f, j.shoulder, j.head, j.hand_b, j.elbow_b, j.hip, j.knee_f, j.knee_b, j.ankle_f, j.ankle_b, j.mid]
	for i in 30:
		var t := fposmod(clock * (1.7 + 0.13 * (i % 5)) + i * 0.618, 1.0)
		var at: Vector2 = from[i % 12].lerp(from[(i * 5 + 1) % 12], 0.25 * (i % 3))
		at += Vector2(sin(clock * 7.0 + i * 2.1) * 5.0 * t, -t * (20.0 + 34.0 * power))
		var size := (8.0 + 5.0 * power) * (1.0 - t * 0.7)
		light(on, at, Vector2(size * 0.62, size * 1.7), Color(colour.lightened(0.25), sin(PI * t) * (0.3 + 0.3 * power) * dim))
	# Streaks of rising air.
	for i in 12:
		var t := fposmod(clock * (1.3 + 0.21 * (i % 4)) + i * 0.377, 1.0)
		var x := middle.x + sin(i * 2.4) * (26.0 + 34.0 * power)
		var y := -t * (70.0 + 60.0 * power)
		on.draw_line(Vector2(x, y), Vector2(x, y - 8.0 - 20.0 * power * (1.0 - t)), Color(colour.lightened(0.4), (1.0 - t) * 0.6 * (0.3 + power) * dim), 1.4, true)
	if full:
		# Sparks jump over him, in a new shape about 20 times a second.
		var beat := int(clock * 20.0)
		for i in 3:
			if (beat + i) % 3 == 0:
				continue
			var a: Vector2 = from[(beat * 5 + i * 4) % 12]
			var b := a + Vector2.from_angle(beat * 1.9 + i * 2.2) * 34.0
			Electric.draw(on, Electric.arc(a, b, 9.0, beat * 7 + i, 4), 1.0, 0.9, colour)


## Ribbons of energy that wind up round him.
static func _ribbons(on: CanvasItem, middle: Vector2, power: float, colour: Color, clock: float, strength: float) -> void:
	for i in 3:
		var rise := fposmod(clock * 0.75 + i / 3.0, 1.0)
		var wide := (30.0 + 16.0 * power) * (1.0 - 0.45 * rise)
		var height := 4.0 - rise * (68.0 + 30.0 * power)
		var last := Vector2.ZERO
		for k in 16:
			var a := clock * 9.0 + i * 2.1 + k * 0.27
			var at := Vector2(middle.x + cos(a) * wide, height + sin(a) * wide * 0.27 + k * 0.9)
			if k > 0:
				var lit := k / 15.0 * sin(PI * rise) * strength
				on.draw_line(last, at, Color(colour, lit * 0.55), 1.0 + 4.0 * lit, true)
				on.draw_line(last, at, Color(1, 1, 1, lit * 0.9), 0.4 + 1.2 * lit, true)
			last = at
		Shine.sparkle(on, last, 7.0 * sin(PI * rise) * strength, Color(1, 1, 1, 0.9 * strength))


## One layer of the aura: soft tongues of flame that climb his outline and meet above his head.
static func _flames(on: CanvasItem, middle: Vector2, size: float, colour: Color, clock: float, power: float) -> void:
	const TONGUES := 34
	for i in TONGUES:
		var side := -1.0 if i % 2 else 1.0
		var t := fposmod(clock * (0.95 + 0.11 * (i % 4)) + i * 0.618, 1.0)
		# Wide at his hips, narrow over his head.
		var wide := (29.0 * sqrt(maxf(0.0, 1.0 - t * t)) * (1.0 - 0.28 * (i % 3)) + 3.0) * size
		var at := Vector2(middle.x + side * wide + sin(clock * 6.0 + i * 1.7) * 3.0, lerpf(-6.0, middle.y - 66.0 * size, t))
		var tall := (17.0 + 17.0 * sin(PI * minf(1.0, t * 1.15))) * size * (0.8 + 0.35 * power)
		on.draw_set_transform(at, -side * 0.5 * t * (1.0 - t * 0.5), Vector2.ONE)
		var strong := minf(1.0, t * 5.0) * minf(1.0, (1.0 - t) * 3.0)
		light(on, Vector2.ZERO, Vector2(tall * 0.42, tall), Color(colour, strong * colour.a * 2.0))
		light(on, Vector2(0, tall * 0.2), Vector2(tall * 0.16, tall * 0.6), Color(colour.lightened(0.6), strong * colour.a * 1.1))
	on.draw_set_transform(Vector2.ZERO)


## A ball of light in his palm. It keeps growing for as long as he holds it.
static func draw_orb(on: CanvasItem, at: Vector2, grow: float, colour: Color, clock: float) -> void:
	var size := (4.0 + 17.0 * grow) * (1.0 + 0.05 * sin(clock * 26.0))
	light(on, at, Vector2.ONE * size * 3.4, Color(colour, 0.55))
	# Rays that turn slowly and flicker.
	for i in 12:
		var a := i * TAU / 12.0 + clock * (1.3 if i % 2 else -0.9)
		var far := size * (1.7 + 0.8 * sin(clock * 13.0 + i * 2.7))
		var side := Vector2.from_angle(a + PI / 2.0) * size * 0.16
		var clear := Color(colour, 0.0)
		var lit := Color(colour.lightened(0.3), 0.6)
		on.draw_primitive([at - side, at + Vector2.from_angle(a) * far, at + side], [lit, clear, lit], PackedVector2Array())
	on.draw_circle(at, size, Color(colour, 0.75), true, -1.0, true)
	on.draw_circle(at, size * 0.82, Color(colour.lightened(0.45), 0.85), true, -1.0, true)
	light(on, at, Vector2.ONE * size * 1.3, Color.WHITE)
	on.draw_circle(at, size * 0.55, Color(1, 1, 1, 0.95), true, -1.0, true)
	# Rings that spin round it like a small planet.
	for i in 2:
		on.draw_set_transform(at, clock * (2.2 if i else -1.7) + i, Vector2(1.0, 0.32))
		on.draw_arc(Vector2.ZERO, size * (1.45 + 0.2 * i), 0.0, TAU * 0.8, 32, Color(colour.lightened(0.6), 0.8), 1.6, true)
	on.draw_set_transform(Vector2.ZERO)
	# Drops of light falling into it.
	for i in 10:
		var t := fposmod(clock * 1.6 + i * 0.618, 1.0)
		var from := at + Vector2.from_angle(i * 2.4 + clock * 0.6) * (size + (1.0 - t) * 46.0)
		on.draw_line(from, from + (from - at).normalized() * 9.0 * (1.0 - t), Color(colour.lightened(0.5), t), 1.5, true)


## A storm of fists of light, in new places about 30 times a second.
static func draw_fists(on: CanvasItem, from: Vector2, facing: float, power: float, colour: Color, clock: float) -> void:
	for i in 8:
		var beat := floorf(clock * 8.0 + i / 8.0)
		var t := fposmod(clock * 8.0 + i / 8.0, 1.0)
		var place := Vector2(fposmod(sin(beat * 12.9 + i * 78.2) * 437.5, 1.0), fposmod(sin(beat * 39.3 + i * 11.1) * 911.7, 1.0))
		var way := Vector2(facing, 0).rotated((float((i * 3) % 8) / 7.0 - 0.5) * 1.3 + (place.y - 0.5) * 0.25)
		var start := from + Vector2(0, (float((i * 3) % 8) / 7.0 - 0.5) * 34.0)
		var at := start + way * (8.0 + (26.0 + 12.0 * place.x) * sqrt(t))
		var size := (4.2 + 1.8 * place.x) * (0.85 + 0.45 * power)
		var alpha := sin(PI * minf(1.0, t * 1.2)) * 0.8 if t < 0.83 else 0.0
		var side := way.orthogonal() * size
		var clear := Color(colour, 0.0)
		var lit := Color(colour, alpha * 0.4)
		on.draw_primitive([start - side * 0.3, at - side, at + side, start + side * 0.3], [clear, lit, lit, clear], PackedVector2Array())
		light(on, at, Vector2.ONE * size * 2.2, Color(colour, alpha * 0.4))
		# A fist seen from the side: dark edge, bright hand, lines between the fingers and a thumb.
		var ink := Color(colour.darkened(0.55), alpha)
		var skin := Color(colour.lightened(0.62), alpha)
		var tall := way * size * 0.42
		for part: Array in [[size * 1.24, ink], [size, skin]]:
			on.draw_line(at - tall, at + tall, part[1], part[0] * 2.0, true)
			on.draw_circle(at - tall, part[0], part[1], true, -1.0, true)
			on.draw_circle(at + tall + side * 0.32, part[0] * 0.8, part[1], true, -1.0, true)
			on.draw_circle(at + tall - side * 0.32, part[0] * 0.8, part[1], true, -1.0, true)
		for k: float in [-0.45, 0.0, 0.45]:
			on.draw_line(at + tall * 1.2 + side * k, at + tall + way * size * 0.72 + side * k, ink, 0.9, true)
		on.draw_line(at - tall * 0.4 + side * 0.45 * facing, at + tall * 1.3 + side * 0.5 * facing, ink, 1.1, true)


## Energy pulled into his fist in bright curls.
static func draw_core(on: CanvasItem, at: Vector2, power: float, colour: Color, clock: float) -> void:
	var beat := 1.0 + 0.12 * sin(clock * 30.0)
	light(on, at, Vector2.ONE * (11.0 + 11.0 * power) * beat, Color(colour, 0.6))
	light(on, at, Vector2.ONE * (4.0 + 3.0 * power) * beat, Color(1, 1, 1, 0.8))
	Shine.sparkle(on, at, (10.0 + 12.0 * power) * beat, Color(1, 1, 1, 0.85), clock * 3.0)
	for i in 6:
		var t := fposmod(clock * 1.4 + i / 6.0, 1.0)
		var last := at
		# Each curl is thin at the back and thick at the front.
		for k in 10:
			var s := clampf(t + k * 0.022, 0.0, 1.0)
			var next := at + Vector2.from_angle(i * TAU / 6.0 + s * 3.0) * pow(1.0 - s, 1.3) * (30.0 + 20.0 * power)
			if k > 0:
				on.draw_line(last, next, Color(colour.lightened(0.4), sin(PI * t) * 0.09 * k), 0.3 + 0.2 * k, true)
			last = next


## The same energy running along a weapon.
static func draw_blade(on: CanvasItem, hand: Vector2, tip: Vector2, power: float, colour: Color, clock: float) -> void:
	for i in 6:
		var s := (i + 1) / 6.0
		light(on, hand.lerp(tip, s), Vector2.ONE * (7.0 + 9.0 * power) * (0.6 + 0.5 * s), Color(colour, 0.16 + 0.12 * power))
	for i in 14:
		var t := fposmod(clock * 2.1 + i * 0.618, 1.0)
		var at := hand.lerp(tip, 0.25 + 0.75 * fposmod(i * 0.37, 1.0)) + Vector2(sin(clock * 9.0 + i) * 3.0, -t * (14.0 + 20.0 * power))
		var size := (6.0 + 3.0 * power) * (1.0 - 0.7 * t)
		light(on, at, Vector2(size * 0.6, size * 1.6), Color(colour.lightened(0.3), sin(PI * t) * 0.8))
	if power >= 1.0:
		var glint := 0.6 + 0.4 * sin(clock * 16.0)
		for way: Vector2 in [Vector2.RIGHT, Vector2.DOWN]:
			on.draw_line(tip - way * 15.0 * glint, tip + way * 15.0 * glint, Color(1, 1, 1, 0.9), 1.6, true)
		light(on, tip, Vector2.ONE * 14.0, Color.WHITE)


## Pebbles that come loose and float up.
static func draw_stones(on: CanvasItem, power: float, clock: float) -> void:
	for i in 9:
		var t := fposmod(clock * (0.45 + 0.07 * (i % 4)) + i * 0.31, 1.0)
		var at := Vector2(sin(i * 2.7) * (30.0 + 32.0 * power), -t * (16.0 + 52.0 * power))
		var s := (1.4 + 0.6 * (i % 3)) * minf(1.0, (1.0 - t) * 4.0) * minf(1.0, t * 8.0)
		on.draw_set_transform(at, clock * (1.5 + i * 0.3) + i)
		on.draw_rect(Rect2(-s, -s * 0.8, s * 2.0, s * 1.6), Color("8a90a6").lerp(Color("5b6070"), (i % 3) / 2.0))
	on.draw_set_transform(Vector2.ZERO)
