class_name StyleBurst
extends Node2D
## What a fighting style leaves behind on a swing: curls of wind for the staff,
## bursting rock and fire for the maul.

var wind := false
var shades: Array[Color] = []
var big := 1.0
var life := 0.34
var _age := 0.0
var _rocks: Array[Dictionary] = []


static func gust(from: Captain, at: Vector2, size: float) -> void:
	_make(from, at, size, true)


static func magma(from: Captain, at: Vector2, size: float) -> void:
	var burst := _make(from, Effects.ground_under(at - Vector2(0, 10)), size, false)
	burst.life = 0.5
	for i in int(5 + 4 * size):
		burst._rocks.append({at = Vector2(randf_range(-20, 20) * size, -4), speed = Vector2(randf_range(-150, 150), -randf_range(160, 420) * sqrt(size)), size = randf_range(3.0, 7.0) * sqrt(size), turn = randf() * TAU})
	Effects.kick_dust(burst.global_position, 1.0, 6)
	Effects.kick_dust(burst.global_position, -1.0, 6)


static func _make(from: Captain, at: Vector2, size: float, is_wind: bool) -> StyleBurst:
	var burst := StyleBurst.new()
	burst.wind = is_wind
	burst.big = size
	burst.shades = Shine.of(from.weapon)
	burst.z_index = 35
	burst.add_to_group(&"blasts")
	from.get_parent().add_child(burst)
	burst.global_position = at
	burst.scale.x = from.facing
	return burst


func _process(delta: float) -> void:
	_age += delta
	if _age > life:
		queue_free()
	for rock in _rocks:
		rock.speed += Vector2(0, 1100.0 * delta)
		rock.at += rock.speed * delta
		rock.turn += delta * 9.0
	queue_redraw()


func _draw() -> void:
	var s := clampf(_age / life, 0.0, 1.0)
	var k := 1.0 - s
	if wind:
		var grow := 1.0 - pow(k, 2.5)
		PowerUp.light(self, Vector2.ZERO, Vector2(46, 40) * big, Color(shades[1], 0.35 * k))
		for i in 4:
			var radius := (16.0 + i * 9.0) * big * (0.5 + grow)
			var turn := i * 1.9 + _age * (13.0 - i)
			draw_set_transform(Vector2(i * 5.0 * grow, (i - 1.5) * 8.0 * big), 0.0, Vector2(1.0, 0.55))
			draw_arc(Vector2.ZERO, radius, turn, turn + 2.9, 20, Color(shades[1], 0.8 * k), 7.0 * k * big, true)
			draw_arc(Vector2.ZERO, radius, turn + 0.3, turn + 2.6, 20, Color(1, 1, 1, k), 2.4 * k, true)
		draw_set_transform(Vector2.ZERO)
		return
	# A split in the floor with fire standing out of it.
	var tall := 62.0 * big * sin(PI * minf(1.0, s * 1.6))
	for i in range(-2, 3):
		var x := i * 13.0 * big
		var high := tall * (1.0 - absf(i) * 0.26) * (0.85 + 0.15 * sin(_age * 40.0 + i * 2.0))
		if high > 3.0:
			draw_colored_polygon(PackedVector2Array([Vector2(x - 9.0 * big, 0), Vector2(x + 2.0 * i, -high), Vector2(x + 9.0 * big, 0)]), Color(shades[2], 0.9 * k))
			draw_colored_polygon(PackedVector2Array([Vector2(x - 4.0 * big, 0), Vector2(x + 1.0 * i, -high * 0.6), Vector2(x + 4.0 * big, 0)]), Color(shades[0], k))
	PowerUp.light(self, Vector2.ZERO, Vector2(62, 26) * big, Color(shades[1], 0.7 * k))
	for rock in _rocks:
		var at: Vector2 = rock.at
		if at.y > 2.0:
			continue
		var size: float = rock.size
		var turn: float = rock.turn
		var shape := PackedVector2Array()
		for i in 5:
			shape.append(at + Vector2.from_angle(turn + i * TAU / 5.0) * size * (1.0 if i % 2 == 0 else 0.7))
		draw_colored_polygon(shape, Color(0.24, 0.17, 0.2, minf(1.0, k * 2.0)))
		draw_polyline(shape, Color(shades[1], k), 1.4, true)
