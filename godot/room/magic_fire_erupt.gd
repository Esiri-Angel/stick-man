class_name FireErupt
extends FirePower
## Down and hold: he drives his fist into the floor and pillars of fire burst up, one
## after another down the room, throwing them into the air.

const GAP := 60.0
const EACH := 0.09
const STAND := 0.5

var _spots: Array[Vector2] = []
var _lit := 0
var _hit: Array[Node] = []


func start() -> void:
	super()
	var edge := wall_x(way, 700.0)
	for i in (7 if blue else 5):
		var x := captain.global_position.x + way * (44.0 + i * GAP)
		if (x - edge) * way > -18.0:
			break
		_spots.append(Effects.ground_under(Vector2(x, captain.global_position.y - 20.0)))
	Effects.quake(Effects.ground_under(captain.global_position + Vector2(way * 26.0, -10)))
	Effects.shake = maxf(Effects.shake, 14.0)
	Effects.sound(&"heavy")


func run() -> void:
	while _lit < _spots.size() and _age >= _lit * EACH:
		Effects.kick_dust(_spots[_lit], way * 2.0, 8)
		Effects.shake = maxf(Effects.shake, 12.0 if blue else 9.0)
		Effects.sound(&"crack" if _lit % 2 == 0 else &"heavy")
		_lit += 1
	for i in _lit:
		if _age - i * EACH > 0.2:
			continue
		for foe: Node2D in captain.foes():
			if not foe in _hit and absf(foe.global_position.x - _spots[i].x) < 38.0 and _spots[i].y - foe.global_position.y < 110.0:
				_hit.append(foe)
				burn(foe, 115 if blue else 64, way * 40.0, 780.0 if blue else 620.0, true)
	if _age > _spots.size() * EACH + STAND:
		queue_free()


func paint() -> void:
	var tall := 230.0 if blue else 160.0
	for i in _lit:
		var time := _age - i * EACH
		if time > STAND:
			continue
		var at := _spots[i]
		var up := tall * (0.75 + 0.25 * absf(sin(i * 2.6))) * minf(1.0, time / 0.09)
		var k := clampf(1.0 - (time - 0.18) / (STAND - 0.18), 0.0, 1.0)
		PowerUp.light(self, at - Vector2(0, up * 0.35), Vector2(55, up * 0.7), Color(flame[1], 0.6 * k))
		for layer: Array in [[30.0, flame[2]], [20.0, flame[1]], [9.0, flame[0]]]:
			var half: float = float(layer[0]) * k
			if half < 1.0:
				continue
			var left := PackedVector2Array([at + Vector2(-half * 1.3, 0)])
			var right := PackedVector2Array([at + Vector2(half * 1.3, 0)])
			for n in range(1, 8):
				var s := n / 8.0
				var wide := half * (1.0 - s * 0.7) * (1.0 + 0.35 * sin(_age * 33.0 - n * 2.0 + i))
				var sway := sin(_age * 19.0 + n + i) * 5.0 * s
				left.append(at + Vector2(sway - wide, -up * s))
				right.append(at + Vector2(sway + wide, -up * s))
			left.append(at + Vector2(sin(_age * 19.0 + 8 + i) * 7.0, -up * 1.1))
			right.reverse()
			draw_colored_polygon(left + right, layer[1])
		draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(1.0, 0.22), 0.0, at))
		draw_arc(Vector2.ZERO, 26.0 + 30.0 * time / STAND, 0, TAU, 36, Color(flame[0], k), 5.0, true)
		draw_set_transform_matrix(get_global_transform().affine_inverse())
