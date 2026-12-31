class_name GroundFX
extends Node2D
## What the wet rooftop shows: reflections, shadows, light thrown by attacks and cracks
## where something hit hard. Also the light that falls on the fighters themselves.

var room: Node2D
var _cracks: Array[Dictionary] = []
var _flashes: Array[Dictionary] = []
var _clock := 0.0
var _speed := 0.0


func _ready() -> void:
	Effects.impact.connect(_on_impact)


func clear() -> void:
	_cracks.clear()
	_flashes.clear()


func _on_impact(at: Vector2, power: int, way: float, _damage: int, who: Node2D) -> void:
	var colour := Color("ffd76a") if power > 1 else (Effects.accent if power == 1 else Color("bcd0ff"))
	_flashes.append({at = at, colour = colour, age = 0.0, life = 0.18 + 0.14 * power, size = 70.0 + 55.0 * power})
	# Only blows that land near the floor break it.
	if power > 1 and GFX.level >= GFX.MEDIUM and at.y > -60.0:
		var arms: Array[PackedVector2Array] = []
		for i in 10:
			# Seen almost from the side, so they run wide and hardly down.
			var lean := i * TAU / 10.0 + way * 0.1 + randf_range(-0.2, 0.2)
			var point := Vector2(at.x, 11.0)
			var arm := PackedVector2Array([point])
			for step in 4:
				point += Vector2(cos(lean) * randf_range(10, 22), sin(lean) * randf_range(1.0, 3.2))
				point.y = maxf(point.y, 2.0)
				lean += randf_range(-0.5, 0.5)
				arm.append(point)
			arms.append(arm)
		_cracks.append({arms = arms, age = 0.0})
		if _cracks.size() > 4:
			_cracks.pop_front()


func _fighters() -> Array[Stickman]:
	var found: Array[Stickman] = [room.captain.figure]
	if room.dummy.is_inside_tree():
		found.append(room.dummy.get_node(^"Stickman") as Stickman)
	return found


## Turns the shading of the fighters on or off.
func apply() -> void:
	for figure in _fighters():
		if GFX.level < GFX.MEDIUM:
			figure.material = null
		elif not figure.material:
			var shade := ShaderMaterial.new()
			shade.shader = preload("res://characters/figure_light.gdshader")
			figure.material = shade


func _process(delta: float) -> void:
	_clock += delta
	_speed = lerpf(_speed, clampf((room.captain.velocity.length() - 330.0) / 300.0, 0.0, 1.0), 1.0 - exp(-14.0 * delta))
	for figure in _fighters():
		if figure.material is ShaderMaterial:
			figure.material.set_shader_parameter(&"foot", figure.global_position.y)
			figure.material.set_shader_parameter(&"amount", 1.0 if GFX.rooftops else 0.6)
	for flash in _flashes:
		flash.age += delta
	for crack in _cracks:
		crack.age += delta
	_flashes = _flashes.filter(func(f: Dictionary) -> bool: return f.age < f.life)
	_cracks = _cracks.filter(func(c: Dictionary) -> bool: return c.age < 4.0)
	# Moonlight along the fighters' edges, turning the colour of any blow near them.
	for figure in _fighters():
		var light := Color(0.62, 0.76, 1.0, 0.55) if GFX.rooftops and GFX.level >= GFX.MEDIUM else Color(0, 0, 0, 0)
		for flash: Dictionary in _flashes:
			var near := 1.0 - clampf(figure.global_position.distance_to(flash.at) / 190.0, 0.0, 1.0)
			var strong: float = near * (1.0 - flash.age / flash.life)
			if strong * 1.4 > 0.3:
				light = Color(flash.colour, clampf(strong * 1.6, 0.0, 1.0))
		if figure.lit != light:
			figure.lit = light
			figure.queue_redraw()
	queue_redraw()


func _draw() -> void:
	for figure in _fighters():
		var feet := Vector2(figure.global_position.x, 0.0)
		var high := clampf(-figure.global_position.y / 190.0, 0.0, 1.0)
		PowerUp.light(self, feet + Vector2(0, 2), Vector2(30.0 - 14.0 * high, 6.0 - 3.0 * high), Color(0, 0, 0.04, 0.8 - 0.55 * high))
	if GFX.rooftops and GFX.level >= GFX.HIGH:
		for figure in _fighters():
			var pose := Stickman.solve(figure.read_pose())
			var flat := figure.figure_transform()
			var xf := Transform2D(Vector2(flat.x.x, 0), Vector2(0, -flat.y.y * 0.72), Vector2(figure.global_position.x, -figure.global_position.y * 0.72 + 3.0))
			figure.paint(self, pose, xf, Color(0.45, 0.62, 1.0, 1.0), Color(0, 0, 0, 0))
		# The water over the reflections.
		draw_polygon(PackedVector2Array([Vector2(350, 2), Vector2(1250, 2), Vector2(1250, 82), Vector2(350, 82)]), PackedColorArray([Color(0.075, 0.09, 0.17, 0.4), Color(0.075, 0.09, 0.17, 0.4), Color(0.075, 0.09, 0.17, 1.0), Color(0.075, 0.09, 0.17, 1.0)]))
	if GFX.rooftops and GFX.level >= GFX.MEDIUM:
		_draw_wet()
	_draw_speed()
	for flash in _flashes:
		var k: float = 1.0 - flash.age / flash.life
		PowerUp.light(self, Vector2(flash.at.x, 4), Vector2(flash.size * 1.7, 16.0), Color(flash.colour, 0.75 * k))
		PowerUp.light(self, Vector2(flash.at.x, 3), Vector2(flash.size * 0.6, 7.0), Color(1, 1, 1, 0.5 * k))
	for crack in _cracks:
		var fade := 1.0 - clampf((crack.age - 2.6) / 1.4, 0.0, 1.0)
		var hot := clampf(1.0 - crack.age / 0.5, 0.0, 1.0)
		for arm: PackedVector2Array in crack.arms:
			for i in arm.size() - 1:
				draw_line(arm[i], arm[i + 1], Color(0.01, 0.01, 0.03, 0.9 * fade), 3.0 - i * 0.7, true)
			if hot > 0.0:
				draw_polyline(arm, Color(1.0, 0.75, 0.35, hot), 1.2, true)


## Puddles with rings on them, and the neon signs lying in the water.
func _draw_wet() -> void:
	var middle: float = room.get_node(^"Camera").get_screen_center_position().x
	for sign_light: Array in Backdrop.SIGNS:
		var at: float = sign_light[0].x + sign_light[1].x / 2.0 + (middle - 800.0) * 0.3
		if at > 360.0 and at < 1240.0:
			PowerUp.light(self, Vector2(at + sin(_clock * 3.0) * 1.5, 22), Vector2(15, 34), Color(sign_light[2], 0.34))
	for puddle: Vector3 in [Vector3(505, 19, 34), Vector3(690, 30, 46), Vector3(872, 17, 30), Vector3(1040, 28, 44), Vector3(1190, 19, 28)]:
		draw_set_transform(Vector2(puddle.x, puddle.y), 0.0, Vector2(1.0, 0.17))
		draw_circle(Vector2.ZERO, puddle.z, Color(0.42, 0.56, 0.95, 0.2), true, -1.0, true)
		draw_arc(Vector2.ZERO, puddle.z, PI * 1.05, PI * 1.95, 24, Color(0.8, 0.9, 1.0, 0.55), 2.2, true)
		var t := fposmod(_clock * 0.9 + puddle.x * 0.01, 1.0)
		draw_arc(Vector2(puddle.z * 0.2, 0), puddle.z * 0.7 * t, 0, TAU, 24, Color(0.85, 0.93, 1.0, 0.5 * (1.0 - t)), 2.0, true)
	draw_set_transform(Vector2.ZERO)


## Wedges of air behind him when he really moves.
func _draw_speed() -> void:
	if _speed < 0.05 or GFX.level < GFX.MEDIUM:
		return
	var back: Vector2 = -room.captain.velocity.normalized()
	var side := back.orthogonal()
	for i in 5:
		var at: Vector2 = room.captain.global_position + Vector2(0, -32) + side * (i - 2) * 11.0 + back * (10.0 + (i * 7) % 11)
		Shine.streak(self, at, at + back * (50.0 + (i * 37) % 50) * _speed, 3.4, Color(0.75, 0.9, 1.0, 0.42 * _speed))
