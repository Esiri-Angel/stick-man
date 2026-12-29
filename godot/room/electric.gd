@tool
class_name Electric
## Draws electricity: thin white arcs with sharp corners and a blue glow, a new shape many times a second.

const BLUE := Color("4aa8ff")
const WHITE := Color("f2fbff")

static var _dice := RandomNumberGenerator.new()


## A jagged path. The same seed always gives the same path.
static func arc(from: Vector2, to: Vector2, jag: float, path_seed: int, splits := 4) -> PackedVector2Array:
	_dice.seed = hash(path_seed)
	var points := PackedVector2Array([from, to])
	var side := (to - from).normalized().orthogonal()
	for split in splits:
		var finer := PackedVector2Array()
		for i in points.size() - 1:
			finer.append(points[i])
			finer.append(points[i].lerp(points[i + 1], _dice.randf_range(0.35, 0.65)) + side * _dice.randf_range(-jag, jag))
		finer.append(points[-1])
		points = finer
		jag *= 0.52
	return points


static func draw(c: CanvasItem, points: PackedVector2Array, wide: float, alpha := 1.0, glow := BLUE) -> void:
	c.draw_polyline(points, Color(glow, 0.16 * alpha), wide * 6.0, true)
	c.draw_polyline(points, Color(glow, 0.55 * alpha), wide * 2.4, true)
	c.draw_polyline(points, Color(WHITE, alpha), wide, true)


## A big bolt with smaller forks splitting off it.
static func bolt(c: CanvasItem, from: Vector2, to: Vector2, wide: float, alpha: float, path_seed: int, forks: int, glow := BLUE) -> void:
	var length := from.distance_to(to)
	var points := arc(from, to, length * 0.11, path_seed, 5 if length > 90.0 else 4)
	draw(c, points, wide, alpha, glow)
	for i in forks:
		var at := points[int(points.size() * (0.2 + 0.6 * float(i) / forks))]
		var lean := (1.0 if (i + path_seed) % 2 else -1.0) * (0.45 + 0.12 * (i % 3))
		var end := at + (to - from).normalized().rotated(lean) * length * (0.18 + 0.05 * (i % 3))
		draw(c, arc(at, end, length * 0.035, path_seed + 31 * (i + 1), 3), wide * 0.5, alpha * 0.8, glow)


## Arcs that crawl up a blade and jump off its edge.
static func along_blade(c: CanvasItem, root: Vector2, tip: Vector2, clock: float, salt: int) -> void:
	var beat := int(clock * 22.0) * 7 + salt * 1009
	c.draw_line(root, tip, Color(BLUE, 0.13), 10.0, true)
	c.draw_line(root, tip, Color(BLUE, 0.2), 5.5, true)
	draw(c, arc(root, tip, 3.8, beat, 4), 0.55)
	_dice.seed = hash(beat + 3)
	# Now and then an arm of electricity leaps off into the air.
	for i in 3:
		if _dice.randf() < 0.55:
			continue
		var t := _dice.randf_range(0.2, 1.0)
		var from := root.lerp(tip, t)
		var end := from + Vector2.from_angle(_dice.randf() * TAU) * _dice.randf_range(7.0, 15.0)
		var keep := _dice.state
		draw(c, arc(from, end, 3.0, beat + 11 * i, 3), 0.65, 0.9)
		_dice.state = keep
	c.draw_circle(tip, 1.5 + fposmod(beat * 0.37, 1.0) * 1.3, Color(WHITE, 0.9), true, -1.0, true)
