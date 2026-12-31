class_name FireEagle
extends FirePower
## Toward and hold: an eagle of flame bursts from his hands, seizes them in its talons
## and hurls them into the wall, then flies on after them.

const SPEED := 430.0
const HOLD := 0.3
const BURST := 0.45

var _at := Vector2.ZERO
var _size := 1.0
var _seized: Array[Node2D] = []
var _held := -1.0
var _bite := 0.0
var _thrown := false
var _boom := -1.0


func start() -> void:
	super()
	_size = 1.4 if blue else 1.0
	_at = captain.global_position + Vector2(way * 58.0, -44)
	Effects.sound(&"finisher")
	Effects.sound(&"whoosh")
	Effects.shake = maxf(Effects.shake, 11.0)
	Effects.blaze(captain.global_position + Vector2(way * 30.0, 0), way)


func run() -> void:
	if _boom >= 0.0:
		if _age > _boom + BURST:
			queue_free()
		return
	var speed := SPEED
	if _held >= 0.0 and not _thrown:
		speed = 90.0
	elif _thrown:
		speed = 760.0
	_at.x += way * speed / 60.0
	_at.y = captain.global_position.y - 46.0 - sin(minf(1.0, _age / 0.5) * PI) * 12.0
	if not _thrown:
		for foe: Node2D in captain.foes():
			var gap: Vector2 = foe.global_position - Vector2(0, 34) - _at
			if not foe in _seized and absf(gap.x) < 40.0 * _size and absf(gap.y) < 90.0:
				_seized.append(foe)
				if _held < 0.0:
					_held = _age
	if _held >= 0.0 and not _thrown:
		if _age >= _bite:
			_bite = _age + 0.09
			Effects.shake = maxf(Effects.shake, 8.0)
			for foe in _seized:
				if is_instance_valid(foe):
					burn(foe, 9 if blue else 5, way * 100.0, 200.0, false)
		if _age >= _held + HOLD:
			_thrown = true
			for foe in _seized:
				if is_instance_valid(foe) and foe.is_in_group(&"foes"):
					burn(foe, 80 if blue else 45, 0.0, 0.0, true)
					foe.into_the_wall(way, true)
					Effects.number(foe.global_position - Vector2(0, 100), "SKREE!", flame[0])
			Effects.shake = maxf(Effects.shake, 22.0)
			Effects.sound(&"crack")
	if (_at.x - wall_x(way, 900.0)) * way > -34.0 or _age > 1.4:
		_boom = _age
		Effects.ring(_at, 130.0 * _size, 0.4, flame[1])
		Effects.flames(_at)
		Effects.shake = maxf(Effects.shake, 12.0)
		Effects.sound(&"heavy")


## One wing, from the shoulder out to the tip, with a ragged edge of long feathers.
func _wing(root: Vector2, lift: float, long: float, colour: Color) -> PackedVector2Array:
	var tip := root + Vector2(-26.0, -long).rotated(lift)
	var elbow := root + Vector2(8.0, -long * 0.6).rotated(lift)
	var shape := PackedVector2Array([root + Vector2(10, 0), elbow, tip])
	for i in range(1, 6):
		var s := i / 6.0
		var along := tip.lerp(root + Vector2(-20, 4), s)
		shape.append(along + Vector2(-17.0 * (1.0 - s * 0.5) - 3.0 * sin(_age * 28.0 + i), 1.0).rotated(lift * 0.6))
		shape.append(along + Vector2(2.0, 3.0))
	shape.append(root + Vector2(-20, 4))
	draw_colored_polygon(shape, colour)
	return PackedVector2Array([root + Vector2(10, 0), elbow, tip])


func paint() -> void:
	if _boom >= 0.0:
		burst(_at, 130.0 * _size, (_age - _boom) / BURST)
		return
	var grow := _size * (0.4 + 0.6 * minf(1.0, _age / 0.14))
	PowerUp.light(self, _at, Vector2(120, 80) * grow, Color(flame[1], 0.6))
	# Fire streaming out behind it.
	for i in 9:
		var s := (i + 1) / 9.0
		var spot := _at + Vector2(-way * (20.0 + 100.0 * s) * grow, sin(i * 1.9 + _age * 26.0) * 9.0 * s)
		draw_circle(spot, 9.0 * (1.0 - s * 0.8) * grow, Color(flame[1] if i % 2 else flame[2], 0.9 - s * 0.7), true, -1.0, true)
	draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(way * grow, grow), 0.0, _at))
	var flap := sin(_age * 17.0)
	# The far wing.
	_wing(Vector2(2, -4), 0.35 + flap * 0.75, 58.0, flame[2])
	# Tail feathers.
	for i in 5:
		var spread := (i - 2) * 0.22 + sin(_age * 22.0 + i) * 0.05
		var end := Vector2(-18, 2) + Vector2(-38.0 + absf(i - 2) * 5.0, 0).rotated(spread)
		draw_colored_polygon(PackedVector2Array([Vector2(-14, -4), end, Vector2(-14, 8)]), flame[2] if i % 2 == 0 else flame[1])
	# Body, neck and head.
	draw_colored_polygon(PackedVector2Array([Vector2(-22, 0), Vector2(-6, -10), Vector2(16, -10), Vector2(30, -17), Vector2(38, -13), Vector2(30, -3), Vector2(16, 9), Vector2(-4, 11)]), flame[1])
	draw_colored_polygon(PackedVector2Array([Vector2(-10, 3), Vector2(14, -3), Vector2(28, -8), Vector2(14, 7), Vector2(-2, 9)]), flame[0])
	draw_circle(Vector2(32, -14), 7.5, flame[0], true, -1.0, true)
	# The hooked beak.
	draw_colored_polygon(PackedVector2Array([Vector2(36, -19), Vector2(48, -15), Vector2(52, -7), Vector2(47, -9), Vector2(43, -12), Vector2(36, -10)]), Color("fff3b0"))
	draw_circle(Vector2(34, -15.5), 2.6, flame[2].darkened(0.7), true, -1.0, true)
	draw_polyline(PackedVector2Array([Vector2(28, -20), Vector2(39, -18)]), flame[2], 2.6, true)
	# Talons reaching forward.
	for x: float in [4.0, 16.0]:
		var foot := Vector2(x + 7.0, 22.0 + flap * 2.0)
		draw_polyline(PackedVector2Array([Vector2(x, 8), foot]), flame[2], 5.0, true)
		for toe: Vector2 in [Vector2(8, 1), Vector2(6, 7), Vector2(-3, 7)]:
			draw_polyline(PackedVector2Array([foot, foot + toe * 0.7, foot + toe + Vector2(-1, 3)]), Color("fff3b0"), 2.4, true)
	# The near wing, bright along its leading edge.
	var edge := _wing(Vector2(-2, -2), 0.1 + flap * 0.95, 66.0, flame[1])
	draw_polyline(edge, flame[0], 5.0, true)
	draw_set_transform_matrix(get_global_transform().affine_inverse())
