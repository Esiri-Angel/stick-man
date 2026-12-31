class_name Backdrop
extends Node2D
## Rainlit Rooftops: the night city behind the fight, in layers that slide past at
## different speeds. Each layer is drawn once and then only moved, so it costs little.

const WIDE := Vector2(-900, 2500)
const SIGNS := [[Vector2(610, -62), Vector2(12, 40), Color("ff4f9a")], [Vector2(900, -40), Vector2(38, 11), Color("46e6d1")], [Vector2(1130, -74), Vector2(10, 34), Color("ffb23e")], [Vector2(420, -48), Vector2(30, 10), Color("8f7bff")]]
const MOON := Color("aec4e6")

var camera: Camera2D
var _layers: Array[Node2D] = []
var _depth: Array[float] = []
var _live: Node2D
var _clock := 0.0


func _ready() -> void:
	z_index = -20
	_layer(1.0, _sky)
	_layer(0.92, _moon)
	_layer(0.82, _city.bind(11, Color("1a2142"), -34.0, 105.0, 0.10))
	_layer(0.66, _city.bind(29, Color("141a35"), -6.0, 85.0, 0.16))
	_layer(0.42, _city.bind(53, Color("0f1429"), 6.0, 62.0, 0.2))
	_layer(0.2, _roof_things)
	_live = Node2D.new()
	_live.draw.connect(_draw_live)
	add_child(_live)


func _layer(depth: float, paint: Callable) -> void:
	var layer := Node2D.new()
	layer.draw.connect(paint.bind(layer))
	add_child(layer)
	_layers.append(layer)
	_depth.append(depth)


func _process(delta: float) -> void:
	if not visible or not camera:
		return
	_clock += delta
	# The further away a layer is, the more it keeps up with the camera.
	var middle := camera.get_screen_center_position()
	for i in _layers.size():
		_layers[i].position = Vector2((middle.x - 800.0) * _depth[i], (middle.y + 96.0) * _depth[i] * 0.6)
	_live.queue_redraw()


func _sky(on: Node2D) -> void:
	var bands := [[-900.0, Color("05071a")], [-320.0, Color("0b1030")], [-170.0, Color("1b2352")], [-70.0, Color("3a3566")], [10.0, Color("5a3f68")], [700.0, Color("1a1430")]]
	for i in bands.size() - 1:
		var top: float = bands[i][0]
		var low: float = bands[i + 1][0]
		on.draw_polygon(PackedVector2Array([Vector2(WIDE.x, top), Vector2(WIDE.y, top), Vector2(WIDE.y, low), Vector2(WIDE.x, low)]), PackedColorArray([bands[i][1], bands[i][1], bands[i + 1][1], bands[i + 1][1]]))
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	for i in 150:
		var at := Vector2(dice.randf_range(100, 1500), dice.randf_range(-420, -120))
		on.draw_circle(at, dice.randf_range(0.4, 1.1), Color(1, 1, 1, dice.randf_range(0.2, 0.75)))


func _moon(on: Node2D) -> void:
	var at := Vector2(905, -178)
	PowerUp.light(on, at, Vector2.ONE * 190.0, Color(0.45, 0.62, 1.0, 0.28))
	PowerUp.light(on, at, Vector2.ONE * 70.0, Color(0.75, 0.86, 1.0, 0.3))
	on.draw_circle(at, 31.0, MOON, true, -1.0, true)
	for crater: Array in [[Vector2(-10, -7), 6.0], [Vector2(9, 4), 9.0], [Vector2(-6, 14), 4.0], [Vector2(13, -13), 3.0]]:
		on.draw_circle(at + (crater[0] as Vector2), float(crater[1]), Color(0.5, 0.61, 0.82, 0.8), true, -1.0, true)
	# Shafts of moonlight.
	for i in 4:
		var x := 700.0 + i * 120.0
		var clear := Color(0.6, 0.75, 1.0, 0.0)
		on.draw_polygon(PackedVector2Array([at + Vector2(i * 14.0 - 20.0, 10), at + Vector2(i * 14.0 - 6.0, 10), Vector2(x - 40.0 + i * 18.0, 20), Vector2(x - 110.0 + i * 18.0, 20)]), PackedColorArray([Color(0.6, 0.75, 1.0, 0.09), Color(0.6, 0.75, 1.0, 0.09), clear, clear]))


func _city(on: Node2D, seed_value: int, colour: Color, ground: float, tall: float, lit: float) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = seed_value
	var x := WIDE.x
	while x < WIDE.y:
		var wide := dice.randf_range(34, 86)
		var high := dice.randf_range(tall * 0.35, tall * 1.35)
		var top := ground - high
		on.draw_rect(Rect2(x, top, wide, 700.0), colour)
		# Moonlight on the edges.
		on.draw_rect(Rect2(x, top, wide, 1.5), Color(0.5, 0.62, 0.95, 0.3))
		on.draw_rect(Rect2(x, top, 1.5, high), Color(0.5, 0.62, 0.95, 0.14))
		match dice.randi() % 5:
			0:
				on.draw_rect(Rect2(x + wide * 0.3, top - 9, wide * 0.4, 9), colour)
			1:
				on.draw_line(Vector2(x + wide * 0.5, top), Vector2(x + wide * 0.5, top - 26), colour, 2.0)
				on.draw_circle(Vector2(x + wide * 0.5, top - 27), 1.6, Color("ff5a6e"))
			2:
				on.draw_colored_polygon(PackedVector2Array([Vector2(x, top), Vector2(x + wide * 0.5, top - 16), Vector2(x + wide, top)]), colour)
		var warm := Color("ffcf87") if dice.randf() < 0.6 else Color("8fd8ff")
		for wx in range(6, int(wide) - 6, 9):
			for wy in range(8, int(minf(high, 150.0)), 12):
				if dice.randf() < lit:
					on.draw_rect(Rect2(x + wx, top + wy, 3.5, 5), Color(warm, dice.randf_range(0.35, 0.85)))
		x += wide + dice.randf_range(2, 16)
	# Mist lying between this row and the next.
	on.draw_polygon(PackedVector2Array([Vector2(WIDE.x, ground - 46), Vector2(WIDE.y, ground - 46), Vector2(WIDE.y, ground + 26), Vector2(WIDE.x, ground + 26)]), PackedColorArray([Color(0.38, 0.45, 0.75, 0.0), Color(0.38, 0.45, 0.75, 0.0), Color(0.38, 0.45, 0.75, 0.2), Color(0.38, 0.45, 0.75, 0.2)]))


## Water tanks, chimneys and wires on the rooftops just behind the fight.
func _roof_things(on: Node2D) -> void:
	var dark := Color("0b0f20")
	var rim := Color(0.55, 0.68, 1.0, 0.35)
	for x: float in [330.0, 985.0, 1530.0]:
		for leg in 3:
			on.draw_line(Vector2(x + leg * 20.0, 4), Vector2(x + 6.0 + leg * 14.0, -46), dark, 3.0)
		on.draw_rect(Rect2(x - 2, -90, 46, 46), dark)
		on.draw_colored_polygon(PackedVector2Array([Vector2(x - 6, -90), Vector2(x + 21, -108), Vector2(x + 48, -90)]), dark)
		on.draw_line(Vector2(x - 6, -90), Vector2(x + 21, -108), rim, 1.5, true)
		on.draw_line(Vector2(x - 2, -90), Vector2(x - 2, -44), rim, 1.5)
	for x: float in [520.0, 700.0, 1190.0]:
		on.draw_rect(Rect2(x, -26, 22, 30), dark)
		on.draw_rect(Rect2(x - 3, -30, 28, 5), dark)
		on.draw_rect(Rect2(x - 3, -30, 28, 1.2), rim)
	for wire: Array in [[Vector2(100, -150), Vector2(560, -122)], [Vector2(560, -122), Vector2(1010, -150)], [Vector2(1010, -150), Vector2(1600, -110)]]:
		var points := PackedVector2Array()
		for i in 17:
			var s := i / 16.0
			points.append((wire[0] as Vector2).lerp(wire[1], s) + Vector2(0, sin(PI * s) * 26.0))
		on.draw_polyline(points, Color(0.03, 0.04, 0.09, 0.85), 1.2, true)
	on.draw_rect(Rect2(WIDE.x, 2, WIDE.y - WIDE.x, 700), dark)


## The things that move: neon signs, clouds, paper lanterns.
func _draw_live() -> void:
	var middle := camera.get_screen_center_position()
	var slide := Vector2((middle.x - 800.0) * 0.55, (middle.y + 96.0) * 0.3)
	for i in GFX.pick(0, 3, 5, 7):
		var x := fposmod(i * 317.0 + _clock * (5.0 + i), 1500.0) + 100.0
		PowerUp.light(_live, Vector2(x, -190.0 + (i % 3) * 34.0) + slide, Vector2(150, 20 + (i % 2) * 8), Color(0.42, 0.5, 0.85, 0.13))
	# A storm a long way off lights the clouds now and then.
	var far := fposmod(_clock, 13.0)
	if far < 0.5:
		PowerUp.light(_live, Vector2(560, -170) + slide, Vector2(330, 90), Color(0.7, 0.8, 1.0, 0.32 * (1.0 - far * 2.0) * (0.6 + 0.4 * sin(far * 60.0))))
	var signs := SIGNS
	for i in signs.size():
		var at: Vector2 = signs[i][0] + Vector2((middle.x - 800.0) * 0.3, (middle.y + 96.0) * 0.18)
		var size: Vector2 = signs[i][1]
		var colour: Color = signs[i][2]
		# Each one stutters now and then.
		var on := 0.25 if fposmod(_clock * 0.7 + i * 1.7, 5.0) < 0.12 else 1.0
		PowerUp.light(_live, at + size / 2.0, size * 1.9, Color(colour, 0.3 * on))
		_live.draw_rect(Rect2(at, size), Color(colour, 0.2 * on))
		_live.draw_rect(Rect2(at, size), Color(colour, 0.95 * on), false, 1.6)
		for bar in 3:
			var inner := Rect2(at + Vector2(3, 5 + bar * size.y / 3.4), Vector2(size.x - 6, 2.5)) if size.y > size.x else Rect2(at + Vector2(5 + bar * size.x / 3.3, 3), Vector2(5, size.y - 6))
			_live.draw_rect(inner, Color(colour.lightened(0.6), 0.85 * on))
	if GFX.level >= GFX.MEDIUM:
		for i in 3:
			var hang := Vector2(470.0 + i * 370.0, -112.0) + Vector2((middle.x - 800.0) * 0.2, (middle.y + 96.0) * 0.12)
			var at := hang + Vector2(sin(_clock * 1.6 + i * 2.0) * 4.0, 18)
			_live.draw_line(hang, at, Color("05060f"), 1.0, true)
			PowerUp.light(_live, at + Vector2(0, 6), Vector2.ONE * 24.0, Color(1.0, 0.45, 0.25, 0.3))
			_live.draw_circle(at + Vector2(0, 6), 6.0, Color("ff6b3d"), true, -1.0, true)
			_live.draw_circle(at + Vector2(0, 6), 3.0, Color("ffd9a0"), true, -1.0, true)
