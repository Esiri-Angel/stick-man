class_name WindGeyser
extends WindPower
## Down and hold: the air under them bursts straight up and throws them high, then a
## second blast catches them and throws them higher still.

const FIRST := 0.18
const SECOND := 0.52
const LONG := 1.0

var _spot := Vector2.ZERO
var _caught: Array[Node2D] = []
var _step := 0
var _half := 46.0


func start() -> void:
	super()
	_half = 68.0 if storm else 46.0
	var prey := nearest(420.0)
	var x := prey.global_position.x if prey else captain.global_position.x + way * 110.0
	_spot = Effects.ground_under(Vector2(x, captain.global_position.y - 20.0))
	Effects.sound(&"whoosh")


func run() -> void:
	if _step == 0 and _age >= FIRST:
		_step = 1
		for foe: Node2D in captain.foes():
			if absf(foe.global_position.x - _spot.x) < _half + 14.0 and _spot.y - foe.global_position.y < 120.0:
				_caught.append(foe)
				blow(foe, 45 if storm else 26, 0.0, 640.0 if storm else 540.0, true)
		Effects.quake(_spot)
		Effects.kick_dust(_spot, 3.0, 10)
		Effects.kick_dust(_spot, -3.0, 10)
		Effects.shake = maxf(Effects.shake, 15.0)
		Effects.sound(&"heavy")
	if _step == 1 and _age >= SECOND:
		_step = 2
		for foe in _caught:
			if is_instance_valid(foe) and foe.is_in_group(&"foes"):
				blow(foe, 55 if storm else 30, way * 60.0, 620.0 if storm else 500.0, true)
				Effects.ring(foe.global_position - Vector2(0, 30), 120.0, 0.35, air[1], true)
				Effects.number(foe.global_position - Vector2(0, 100), "UP!", air[0])
		Effects.shake = maxf(Effects.shake, 15.0)
		Effects.sound(&"whoosh")
		Effects.sound(&"crack")
	if _age >= LONG:
		queue_free()


func paint() -> void:
	var rise := clampf((_age - FIRST) / 0.12, 0.0, 1.0)
	var fade := clampf((LONG - _age) / 0.3, 0.0, 1.0)
	# Winding up on the floor before it blows.
	draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(1.0, 0.24), 0.0, _spot))
	for i in 3:
		var r := _half * (1.4 - i * 0.3)
		draw_arc(Vector2.ZERO, r, _age * (14.0 + i * 4.0), _age * (14.0 + i * 4.0) + 4.4, 30, Color(air[i], fade), 6.0, true)
	draw_set_transform_matrix(get_global_transform().affine_inverse())
	if rise <= 0.0:
		return
	var tall := (300.0 if storm else 230.0) * rise
	PowerUp.light(self, _spot - Vector2(0, tall * 0.4), Vector2(_half * 1.6, tall * 0.7), Color(air[1], 0.4 * fade))
	for layer: Array in [[1.0, air[2], 0.45], [0.62, air[1], 0.5], [0.26, air[0], 0.7]]:
		var half: float = _half * float(layer[0])
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		for n in 9:
			var s := n / 8.0
			var wide := half * (1.0 + 0.55 * s * s) * (1.0 + 0.12 * sin(_age * 34.0 - n * 1.8))
			left.append(_spot + Vector2(-wide, -tall * s))
			right.append(_spot + Vector2(wide, -tall * s))
		right.reverse()
		draw_colored_polygon(left + right, Color(layer[1], float(layer[2]) * fade))
	for i in 12:
		var s := fposmod(i * 0.173 + _age * 2.8, 1.0)
		var x := sin(i * 2.4) * _half * (1.0 + 0.4 * s)
		var at := _spot + Vector2(x, -tall * s)
		draw_line(at, at + Vector2(0, -34), Color(air[0], (1.0 - s) * fade), 3.0, true)
	sparks(_spot - Vector2(0, tall * 0.5), Vector2(_half, tall * 0.4), 4)
