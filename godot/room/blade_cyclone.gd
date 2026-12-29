class_name BladeCyclone
extends Node2D
## A spinning tower of blades round the Captain. It rises with him.

var captain: Captain
var shades: Array[Color] = []
var life := 1.0
var tall := 190.0
var _age := 0.0
var _floor := 0.0
var _front: Node2D


static func spin(from: Captain, seconds: float) -> void:
	var cyclone := BladeCyclone.new()
	cyclone.captain = from
	cyclone.shades = Shine.of(from.weapon)
	cyclone.life = seconds
	cyclone.add_to_group(&"blasts")
	# Half of each ring goes behind him and half in front.
	from.get_parent().add_child(cyclone)
	from.get_parent().move_child(cyclone, from.get_index())
	cyclone._floor = Effects.ground_under(from.global_position).y
	cyclone.global_position = Vector2(from.global_position.x, cyclone._floor)


func _ready() -> void:
	_front = Node2D.new()
	_front.z_index = 30
	_front.draw.connect(_rings.bind(_front, true))
	add_child(_front)


func _process(delta: float) -> void:
	if Effects.hitstop <= 0.0:
		_age += delta
	if _age > life or not is_instance_valid(captain):
		queue_free()
		return
	global_position.x = captain.global_position.x
	queue_redraw()
	_front.queue_redraw()


func _draw() -> void:
	var fade := _fade()
	for side: float in [-1.0, 1.0]:
		var edge := Color(shades[2], 0.34 * fade)
		var none := Color(shades[2], 0.0)
		draw_primitive([Vector2.ZERO, Vector2(side * 24.0, 0), Vector2(side * 66.0, -tall), Vector2(0, -tall)], [edge, edge, none, none], PackedVector2Array())
	_rings(self, false)


func _fade() -> float:
	return clampf(minf(_age * 8.0, (life - _age) * 5.0), 0.0, 1.0)


func _rings(on: CanvasItem, front: bool) -> void:
	var fade := _fade()
	for i in 9:
		var s := fposmod(i / 9.0 + _age * 0.9, 1.0)
		var row := Vector2(sin(_age * 9.0 + i) * 6.0 * s, -s * tall)
		var wide := 22.0 + 50.0 * s
		var turn := _age * (17.0 - 6.0 * s) + i * 2.3
		var strong := fade * minf(1.0, minf(s * 6.0, (1.0 - s) * 4.0))
		# A crescent blade sweeping round: thick in the middle, sharp at both ends.
		var outer := PackedVector2Array()
		var inner := PackedVector2Array()
		for k in 11:
			var a := turn + k * 0.24
			if (sin(a) > 0.0) != front:
				continue
			var thick := sin(PI * k / 10.0) * (4.0 + 7.0 * s)
			var spot := row + Vector2(cos(a) * wide, sin(a) * wide * 0.26)
			outer.append(spot - Vector2(0, thick * 0.5))
			inner.append(spot + Vector2(0, thick * 0.5))
		for k in outer.size() - 1:
			var shade := Color(shades[1], strong * 0.9)
			on.draw_primitive([outer[k], outer[k + 1], inner[k + 1], inner[k]], [shade, shade, shade, shade], PackedVector2Array())
		if outer.size() > 1:
			on.draw_polyline(outer, Color(1, 1, 1, strong), 1.6, true)
			Shine.sparkle(on, outer[-1], 7.0 * strong, Color(1, 1, 1, strong))
