class_name WindDrill
extends WindPower
## Toward and hold: a spinning drill of air that catches them on its point and bores
## them into the wall.

const HOLD := 0.34

var _at := Vector2.ZERO
var _size := 1.0
var _seized: Array[Node2D] = []
var _held := -1.0
var _bite := 0.0
var _thrown := false
var _end := -1.0


func start() -> void:
	super()
	_size = 1.45 if storm else 1.0
	_at = captain.global_position + Vector2(way * 40.0, -36)
	Effects.sound(&"whoosh")
	Effects.sound(&"heavy")
	Effects.shake = maxf(Effects.shake, 12.0)
	Effects.kick_dust(captain.global_position, way * 3.0, 16)


func run() -> void:
	if _end >= 0.0:
		if _age > _end + 0.35:
			queue_free()
		return
	_at.x += way * (80.0 if _held >= 0.0 and not _thrown else (700.0 if _thrown else 460.0)) / 60.0
	if not _thrown:
		for foe: Node2D in captain.foes():
			var ahead := (foe.global_position.x - _at.x) * way
			if not foe in _seized and ahead > -30.0 * _size and ahead < 30.0 and absf(foe.global_position.y - 34.0 - _at.y) < 70.0 * _size:
				_seized.append(foe)
				if _held < 0.0:
					_held = _age
	if _held >= 0.0 and not _thrown:
		if _age >= _bite:
			_bite = _age + 0.08
			Effects.shake = maxf(Effects.shake, 9.0)
			for foe in _seized:
				if is_instance_valid(foe):
					blow(foe, 9 if storm else 5, way * 90.0, 190.0, false)
		if _age >= _held + HOLD:
			_thrown = true
			for foe in _seized:
				if is_instance_valid(foe) and foe.is_in_group(&"foes"):
					blow(foe, 75 if storm else 42, 0.0, 0.0, true)
					foe.into_the_wall(way, false)
					Effects.number(foe.global_position - Vector2(0, 100), "BORE!", air[0])
			Effects.shake = maxf(Effects.shake, 22.0)
			Effects.sound(&"crack")
	if (_at.x - wall_x(way, 900.0)) * way > -20.0 or _age > 1.3:
		_end = _age
		Effects.ring(_at, 120.0 * _size, 0.4, air[1])
		Effects.shake = maxf(Effects.shake, 10.0)


func paint() -> void:
	var fade := 1.0 if _end < 0.0 else clampf(1.0 - (_age - _end) / 0.35, 0.0, 1.0)
	var grow := _size * (0.35 + 0.65 * minf(1.0, _age / 0.15))
	PowerUp.light(self, _at, Vector2(110, 70) * grow, Color(air[1], 0.5 * fade))
	draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(way * grow, grow), 0.0, _at))
	draw_colored_polygon(PackedVector2Array([Vector2(46, 0), Vector2(-90, -38), Vector2(-90, 38)]), Color(air[2], 0.55 * fade))
	draw_colored_polygon(PackedVector2Array([Vector2(46, 0), Vector2(-50, -15), Vector2(-50, 15)]), Color(air[1], 0.8 * fade))
	# Rings winding round it give it its spin.
	for i in 6:
		var s := fposmod(i / 6.0 + _age * 3.2, 1.0)
		var x := lerpf(-105.0, 40.0, s)
		var tall := lerpf(46.0, 4.0, s)
		var ring := PackedVector2Array()
		for n in 11:
			var a := lerpf(-PI / 2.0, PI / 2.0, n / 10.0)
			ring.append(Vector2(x + cos(a) * tall * 0.45, sin(a) * tall))
		draw_polyline(ring, Color(air[0], fade * (0.4 + 0.6 * s)), 4.0, true)
	for i in 5:
		var y := (i - 2) * 17.0
		var x := -100.0 - fposmod(i * 37.0 + _age * 700.0, 90.0)
		draw_line(Vector2(x, y), Vector2(x + 44.0, y * 0.7), Color(air[0], 0.7 * fade), 2.4, true)
	draw_circle(Vector2(44, 0), 7.0, Color(1, 1, 1, fade), true, -1.0, true)
	draw_set_transform_matrix(get_global_transform().affine_inverse())
	sparks(_at - Vector2(way * 40.0, 0), Vector2(50, 34), 3)
