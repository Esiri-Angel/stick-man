class_name WindRazor
extends WindPower
## Hold: crescents of wind, sharp as blades, flung one after another, and then a
## great one that lifts them off the floor.

const EACH := 0.09
const SPEED := 640.0

var _blades: Array[Dictionary] = []
var _thrown := 0
var _many := 5


func start() -> void:
	super()
	_many = 8 if storm else 5


func run() -> void:
	while _thrown <= _many and _age >= _thrown * EACH + (0.08 if _thrown == _many else 0.0):
		var last := _thrown == _many
		var y: float = -38.0 if last else [-52.0, -22.0, -38.0][_thrown % 3]
		var tilt: float = 0.0 if last else [0.5, -0.5, 0.15][_thrown % 3]
		var size := (78.0 if storm else 58.0) if last else (30.0 if storm else 24.0)
		_blades.append({at = captain.global_position + Vector2(way * 26.0, y), size = size, tilt = tilt, last = last, hit = [], born = _age})
		_thrown += 1
		Effects.sound(&"whoosh")
		if last:
			Effects.shake = maxf(Effects.shake, 12.0)
	for blade in _blades:
		blade.at.x += way * SPEED / 60.0
		for foe: Node2D in captain.foes():
			var gap: Vector2 = foe.global_position - Vector2(0, 34) - (blade.at as Vector2)
			if foe in blade.hit or absf(gap.x) > 22.0 or absf(gap.y) > float(blade.size) + 34.0:
				continue
			blade.hit.append(foe)
			if blade.last:
				blow(foe, 70 if storm else 40, way * 300.0, 560.0 if storm else 420.0, true)
				Effects.ring(blade.at, 110.0, 0.3, air[1])
			else:
				blow(foe, 9 if storm else 6, way * 40.0, 190.0, false)
	_blades.assign(_blades.filter(func(b: Dictionary) -> bool: return _age - float(b.born) < 0.6))
	if _thrown > _many and _blades.is_empty():
		queue_free()


func paint() -> void:
	for blade in _blades:
		var at: Vector2 = blade.at
		var size: float = blade.size
		var fade := clampf((0.6 - (_age - float(blade.born))) / 0.2, 0.0, 1.0)
		draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(float(blade.tilt), Vector2(way, 1.0), 0.0, at))
		var shape := PackedVector2Array()
		for i in 15:
			var a := lerpf(-1.4, 1.4, i / 14.0)
			shape.append(Vector2(cos(a) * size * 0.75 - size * 0.3, sin(a) * size))
		for i in range(13, 0, -1):
			var a := lerpf(-1.4, 1.4, i / 14.0)
			shape.append(Vector2(cos(a) * size * 0.28 - size * 0.22, sin(a) * size * 0.93))
		draw_colored_polygon(shape, Color(air[1], 0.85 * fade))
		draw_polyline(shape.slice(0, 15), Color(air[0], fade), 4.0, true)
		for i in 3:
			var y := (i - 1) * size * 0.45
			draw_line(Vector2(-size * 0.5, y), Vector2(-size * 1.7, y), Color(air[2], 0.6 * fade), 3.0, true)
	draw_set_transform_matrix(get_global_transform().affine_inverse())
	if not _blades.is_empty():
		sparks(_blades[-1].at, Vector2(20, 40), 2)
