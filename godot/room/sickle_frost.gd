class_name SickleFrost
extends WeaponPower
## The ice the sickle's powers are made of: thick crystals, frozen shells, a night
## sky with its lights, and falling snow.


## A thick faceted crystal from base, pointing along angle.
func crystal(base: Vector2, angle: float, length: float, wide: float, alpha := 1.0) -> void:
	if length < 4.0 or alpha <= 0.01:
		return
	var ahead := Vector2.from_angle(angle)
	var side := ahead.orthogonal() * wide
	var tip := base + ahead * length
	var left := base + ahead * length * 0.68 + side
	var right := base + ahead * length * 0.68 - side
	var core := base + ahead * length * 0.62
	draw_colored_polygon(PackedVector2Array([base + side * 0.6, left, tip, core]), Color(shades[1], 0.95 * alpha))
	draw_colored_polygon(PackedVector2Array([base - side * 0.6, core, tip, right]), Color(shades[2], 0.92 * alpha))
	draw_colored_polygon(PackedVector2Array([base + side * 0.6, core, base - side * 0.6]), Color(shades[1].lerp(shades[2], 0.5), 0.9 * alpha))
	draw_polyline(PackedVector2Array([base + side * 0.6, left, tip, right, base - side * 0.6]), Color(1, 1, 1, alpha), 2.6, true)
	draw_line(core, tip, Color(1, 1, 1, 0.9 * alpha), 2.0, true)


## A fan of crystals bursting out of the floor.
func crown(at: Vector2, size: float, grow: float, alpha := 1.0) -> void:
	for i: int in [0, 6, 1, 5, 2, 4, 3]:
		var off := i - 3
		var length := (66.0 - absf(off) * 11.0) * size * grow
		crystal(at + Vector2(off * 11.0 * size, 2), -PI / 2.0 + off * 0.27, length, 10.0 * size * grow, alpha)


## A huge star of ice going every way at once.
func burst(at: Vector2, radius: float, grow: float, alpha := 1.0) -> void:
	if alpha <= 0.01:
		return
	PowerUp.light(self, at, Vector2.ONE * radius * 1.2 * grow, Color(shades[1], 0.55 * alpha))
	for i in 16:
		var long := 1.0 if i % 2 == 0 else 0.6
		crystal(at, i * TAU / 16.0 - PI / 2.0, radius * long * grow, radius * 0.085 * long, alpha)
	Shine.sparkle(self, at, radius * 0.7 * grow, Color(1, 1, 1, alpha), 0.4)


## A lump of clear ice round somebody.
func shell(at: Vector2, size: float, turn: float, alpha := 1.0) -> void:
	var points := PackedVector2Array()
	for i in 9:
		points.append(at + Vector2.from_angle(turn + i * TAU / 9.0) * size * (1.0 if i % 2 == 0 else 0.82))
	PowerUp.light(self, at, Vector2.ONE * size * 1.9, Color(shades[1], 0.45 * alpha))
	draw_colored_polygon(points, Color(shades[1], 0.38 * alpha))
	for i in 9:
		if i % 2 == 0:
			draw_colored_polygon(PackedVector2Array([at, points[i], points[(i + 1) % 9]]), Color(1, 1, 1, 0.16 * alpha))
	points.append(points[0])
	draw_polyline(points, Color(1, 1, 1, alpha), 3.4, true)


## The room goes dark and cold.
func night(alpha: float) -> void:
	if alpha > 0.01:
		var at := captain.global_position
		draw_rect(Rect2(at.x - 1400.0, at.y - 900.0, 2800.0, 1400.0), Color(0.02, 0.05, 0.16, alpha))


## Ribbons of northern light across the sky.
func aurora(y: float, alpha: float) -> void:
	if alpha <= 0.01:
		return
	var x := captain.global_position.x
	for band in 3:
		var colour := Color("5dffc8") if band == 0 else (shades[1] if band == 1 else Color("9b7bff"))
		var last := Vector2.ZERO
		var low := 0.0
		for i in 25:
			var at := Vector2(x - 480.0 + i * 40.0, y + band * 17.0 + sin(i * 0.55 + _age * 2.6 + band * 2.0) * 15.0)
			var tall := 34.0 + sin(i * 1.3 - _age * 4.0 + band) * 16.0
			if i > 0:
				draw_polygon(PackedVector2Array([last, at, at - Vector2(0, tall), last - Vector2(0, low)]), PackedColorArray([Color(colour, 0.5 * alpha), Color(colour, 0.5 * alpha), Color(colour, 0.0), Color(colour, 0.0)]))
			last = at
			low = tall


## Snow drifting down over the whole floor.
func flurry(alpha: float, amount := 60) -> void:
	if alpha <= 0.01:
		return
	var at := captain.global_position
	for i in amount:
		var x := at.x - 420.0 + fposmod(i * 137.0 + sin(_age * 2.0 + i) * 22.0, 840.0)
		var y := at.y - 290.0 + fposmod(i * 71.0 + _age * (60.0 + i % 5 * 24.0), 300.0)
		var size := 1.4 + i % 3
		draw_circle(Vector2(x, y), size, Color(1, 1, 1, 0.85 * alpha))


## Chunks of ice thrown out from a point, falling as they go.
func shards(at: Vector2, time: float, amount: int, speed: float, alpha: float) -> void:
	if time < 0.0 or alpha <= 0.01:
		return
	for i in amount:
		var angle := -PI + (i + 0.5) * PI / amount + sin(i * 7.3) * 0.2
		var fast := speed * (0.55 + 0.45 * fposmod(i * 0.618, 1.0))
		var spot := at + Vector2.from_angle(angle) * fast * time + Vector2(0, 420.0 * time * time)
		var turn := i + time * (7.0 if i % 2 else -7.0)
		crystal(spot - Vector2.from_angle(turn) * 13.0, turn, 26.0 + i % 3 * 8.0, 6.0 + i % 3 * 2.0, alpha)
