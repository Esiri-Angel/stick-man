class_name Shine
## The colours and small pictures that make weapons, swings and hits glow.
## Every palette is [hot middle, main colour, deep edge].

const FIRE: Array[Color] = [Color("fff6b8"), Color("ff9a1f"), Color("ff2d1a")]
const ICE: Array[Color] = [Color("ffffff"), Color("8fe6ff"), Color("2f7bff")]
const AIR: Array[Color] = [Color("f2fff9"), Color("6ff5c6"), Color("10a98c")]
const EARTH: Array[Color] = [Color("fff0c4"), Color("ffb23e"), Color("b4561c")]
const BLOSSOM: Array[Color] = [Color("fff2fd"), Color("e58bff"), Color("8a3dff")]
const FIST: Array[Color] = [Color("eafffb"), Color("3ff0d4"), Color("0a86b8")]
const FOOT: Array[Color] = [Color("fdf0ff"), Color("cf7dff"), Color("6a1fe0")]


static func of(weapon: Dictionary, limb: StringName = &"blade_f") -> Array[Color]:
	if weapon.kind == &"none" or not limb.begins_with("blade"):
		return FOOT if limb.begins_with("ankle") or limb.begins_with("knee") else FIST
	match weapon.get("element", ""):
		"Fire":
			return FIRE
		"Ice":
			return ICE
		"Earth":
			return EARTH
		"Air":
			return BLOSSOM if weapon.kind == &"fans" else AIR
	var base: Color = weapon.colour
	return [base.lerp(Color.WHITE, 0.8), Color.from_hsv(base.h, clampf(base.s * 1.5, 0.45, 0.85), 1.0), Color.from_hsv(fposmod(base.h + 0.03, 1.0), clampf(base.s * 2.0, 0.75, 0.95), 0.9)]


## A four-pointed glint.
static func sparkle(on: CanvasItem, at: Vector2, size: float, colour: Color, angle := 0.0) -> void:
	if size < 0.3:
		return
	for i in 2:
		var long := Vector2.from_angle(angle + i * PI / 2.0) * size
		var side := long.orthogonal() * 0.14
		on.draw_primitive([at - long, at - side, at + long, at + side], [colour, colour, colour, colour], PackedVector2Array())


## A spike of light that is thick at `from` and ends in a point at `to`.
static func streak(on: CanvasItem, from: Vector2, to: Vector2, wide: float, colour: Color) -> void:
	if from.distance_squared_to(to) < 4.0:
		return
	var side := (to - from).normalized().orthogonal() * wide
	on.draw_primitive([from + side, to, from - side], [colour, Color(colour, 0.0), colour], PackedVector2Array())


## A ring of light: a wide soft band with a bright thin line inside it.
static func ring(on: CanvasItem, at: Vector2, size: float, colour: Color, wide: float) -> void:
	if size < 1.0:
		return
	on.draw_arc(at, size, 0.0, TAU, 48, Color(colour, colour.a * 0.13), wide * 3.0, true)
	on.draw_arc(at, size, 0.0, TAU, 48, colour, wide, true)
	on.draw_arc(at, size - wide * 0.3, 0.0, TAU, 48, Color(1, 1, 1, colour.a * 0.45), wide * 0.3, true)
