class_name Scenery
extends Node2D
## Things standing on the rooftop: crates and potted plants that break when a fight comes
## through them, vents that steam. They never block anybody, and grow back after a while.

const BACK_AFTER := 7.0

var room: Node2D
var _things: Array[Dictionary] = []
var _steam: Array[GPUParticles2D] = []
var _clock := 0.0
var _gust := 0.0


func _ready() -> void:
	for spot: Array in [[&"crate", 432.0], [&"plant", 474.0], [&"plant", 940.0], [&"crate", 1068.0], [&"crate", 1096.0], [&"plant", 1176.0]]:
		_things.append({kind = spot[0], x = spot[1], gone = 0.0, seed = spot[1]})
	Effects.impact.connect(_on_impact)
	for x: float in [566.0, 1012.0]:
		_steam.append(_vent(x))


func _vent(x: float) -> GPUParticles2D:
	var steam := GPUParticles2D.new()
	var stuff := ParticleProcessMaterial.new()
	stuff.direction = Vector3(0.25, -1, 0)
	stuff.spread = 14.0
	stuff.initial_velocity_min = 16.0
	stuff.initial_velocity_max = 34.0
	stuff.gravity = Vector3(7, -9, 0)
	stuff.scale_min = 0.25
	stuff.scale_max = 0.5
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.25))
	grow.add_point(Vector2(1, 1))
	var size := CurveTexture.new()
	size.curve = grow
	stuff.scale_curve = size
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
	fade.colors = PackedColorArray([Color(0.7, 0.78, 1.0, 0.0), Color(0.7, 0.78, 1.0, 0.22), Color(0.7, 0.78, 1.0, 0.0)])
	var tint := GradientTexture1D.new()
	tint.gradient = fade
	stuff.color_ramp = tint
	steam.process_material = stuff
	steam.texture = PowerUp.soft()
	steam.amount = 14
	steam.lifetime = 3.2
	steam.preprocess = 3.0
	steam.position = Vector2(x, -12)
	add_child(steam)
	return steam


func apply() -> void:
	for steam in _steam:
		steam.emitting = visible and GFX.level >= GFX.MEDIUM
		steam.visible = steam.emitting


func reset() -> void:
	for thing in _things:
		thing.gone = 0.0


func _on_impact(at: Vector2, power: int, _way: float, _damage: int, _who: Node2D) -> void:
	_gust = maxf(_gust, 0.4 + power * 0.5)
	if not visible or power <= 0 or at.y < -90.0:
		return
	for thing in _things:
		if absf(thing.x - at.x) < 30.0 + power * 16.0:
			_break(thing)


func _break(thing: Dictionary) -> void:
	if thing.gone > 0.0:
		return
	thing.gone = BACK_AFTER
	var at := Vector2(thing.x, -12)
	if thing.kind == &"crate":
		Effects.debris(at, [Color("8a5a36"), Color("5d3a22"), Color("b47a4a")], 14)
	else:
		Effects.debris(at, [Color("b5563a"), Color("7d3525"), Color("3f9d63"), Color("2a2230")], 14)
	Effects.sound(&"crack")


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	_gust = move_toward(_gust, 0.0, delta * 1.4)
	for thing in _things:
		thing.gone = maxf(0.0, thing.gone - delta)
	# Someone thrown across the roof goes straight through them.
	if room.dummy.is_inside_tree() and room.dummy.velocity.length() > 330.0 and room.dummy.global_position.y > -50.0:
		for thing in _things:
			if absf(thing.x - room.dummy.global_position.x) < 20.0:
				_break(thing)
	queue_redraw()


func _draw() -> void:
	for x: float in [566.0, 1012.0]:
		draw_rect(Rect2(x - 9, -12, 18, 12), Color("20263f"))
		draw_rect(Rect2(x - 12, -15, 24, 4), Color("343d63"))
		draw_rect(Rect2(x - 12, -15, 24, 1), Color("8fa8e8"))
	for thing in _things:
		if thing.gone > 0.5:
			continue
		var grow: float = 1.0 - clampf(thing.gone / 0.5, 0.0, 1.0)
		draw_set_transform(Vector2(thing.x, 0), 0.0, Vector2.ONE * maxf(0.01, grow))
		if thing.kind == &"crate":
			_crate()
		else:
			_plant(thing.seed)
	draw_set_transform(Vector2.ZERO)


func _crate() -> void:
	var wood := Color("6b452b")
	draw_rect(Rect2(-13, -25, 26, 25), Color("20130c"))
	draw_polygon(PackedVector2Array([Vector2(-12, -24), Vector2(12, -24), Vector2(12, -1), Vector2(-12, -1)]), PackedColorArray([wood.lightened(0.18), wood, wood.darkened(0.45), wood.darkened(0.25)]))
	for y: float in [-17.0, -9.0]:
		draw_line(Vector2(-12, y), Vector2(12, y), Color("20130c"), 1.0)
	draw_line(Vector2(-11, -2), Vector2(11, -23), Color("8a5d3b"), 3.0, true)
	draw_rect(Rect2(-12, -24, 24, 22), Color("8a5d3b"), false, 2.4)
	draw_line(Vector2(-13, -25), Vector2(13, -25), Color(0.62, 0.76, 1.0, 0.8), 1.2)


func _plant(seed_value: float) -> void:
	for i in 9:
		var lean := (i - 4) * 0.24 + sin(_clock * 1.7 + seed_value + i * 0.8) * (0.07 + 0.22 * _gust)
		var tip := Vector2(sin(lean), -cos(lean)) * (27.0 - absf(i - 4) * 2.2) + Vector2(0, -12)
		var side := (tip - Vector2(0, -12)).orthogonal().normalized() * 2.7
		var half := Vector2(0, -12).lerp(tip, 0.5)
		var green := Color("2c8a5a").lerp(Color("65d79a"), i / 9.0)
		draw_colored_polygon(PackedVector2Array([Vector2(0, -11), half + side, tip, half - side]), green)
	draw_colored_polygon(PackedVector2Array([Vector2(-9, -13), Vector2(9, -13), Vector2(6, 0), Vector2(-6, 0)]), Color("a34d34"))
	draw_colored_polygon(PackedVector2Array([Vector2(2, -13), Vector2(9, -13), Vector2(6, 0), Vector2(2, 0)]), Color("6e2f20"))
	draw_rect(Rect2(-10, -15, 20, 3.4), Color("c5674a"))
	draw_line(Vector2(-10, -15), Vector2(10, -15), Color(0.7, 0.82, 1.0, 0.7), 1.0)
