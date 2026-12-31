class_name FireSun
extends FirePower
## Away and hold: he gathers a little sun above his head and throws it. Whoever it
## lands on goes to the stars with it.

const GROW := 0.6
const SPEED := 620.0

var _at := Vector2.ZERO
var _r := 40.0
var _to := Vector2.ZERO
var _prey: Node2D
var _boom := -1.0
var _thrown := false


func start() -> void:
	super()
	_r = 56.0 if blue else 38.0
	_at = _overhead()
	Effects.sound(&"spark")


func _overhead() -> Vector2:
	return captain.global_position + Vector2(way * 4.0, -86.0 - _r)


func run() -> void:
	if _age < GROW:
		_at = _overhead()
		Effects.shake = maxf(Effects.shake, 2.0 + 6.0 * _age / GROW)
		return
	if not _thrown:
		_thrown = true
		_prey = nearest(600.0)
		if _prey:
			way = signf(_prey.global_position.x - captain.global_position.x)
		_to = Vector2(captain.global_position.x + way * 300.0, captain.global_position.y - 36.0)
		Effects.sound(&"finisher")
		Effects.sound(&"whoosh")
	if _boom < 0.0:
		if is_instance_valid(_prey):
			_to = _prey.global_position - Vector2(0, 34)
		_at = _at.move_toward(_to, SPEED / 60.0)
		if _at.distance_to(_to) < 8.0:
			_go_off()
	elif _age > _boom + 0.65:
		queue_free()


func _go_off() -> void:
	_boom = _age
	for foe: Node2D in captain.foes():
		if (foe.global_position - Vector2(0, 34)).distance_to(_at) < (130.0 if blue else 90.0):
			burn(foe, 150 if blue else 90, way * 200.0, 500.0, true)
			foe.to_the_sky(way, "SUPERNOVA!" if blue else "SUNSTRIKE!")
	Effects.quake(Effects.ground_under(_at))
	Effects.ring(_at, 260.0 if blue else 180.0, 0.5, flame[1])
	Effects.ring(_at, 170.0, 0.35, Color.WHITE)
	Effects.shake = maxf(Effects.shake, 26.0 if blue else 18.0)
	Effects.sound(&"crack")


func paint() -> void:
	if _boom >= 0.0:
		burst(_at, 240.0 if blue else 165.0, (_age - _boom) / 0.65)
		return
	var u := 1.0 - pow(1.0 - minf(1.0, _age / GROW), 2.0)
	var r := _r * u
	draw_rect(Rect2(_at + Vector2(-900, -500), Vector2(1800, 900)), Color(0.02, 0.01, 0.06, 0.35 * u))
	# Rays turning behind it, and specks of fire drawn in.
	for i in 12:
		var dir := Vector2.from_angle(i * TAU / 12.0 + _age * 2.0)
		draw_colored_polygon(PackedVector2Array([_at + dir.rotated(-0.14) * r, _at + dir * r * (2.0 + 0.3 * sin(i + _age * 14.0)), _at + dir.rotated(0.14) * r]), Color(flame[1], 0.45))
	if _age < GROW:
		for i in 14:
			var s := fposmod(i * 0.137 + _age * 1.7, 1.0)
			var from := Vector2.from_angle(i * 2.39) * (150.0 * (1.0 - s) + r)
			draw_line(_at + from, _at + from * 0.82, Color(flame[0], s), 3.0, true)
	ball(_at, maxf(3.0, r), Vector2.ZERO if _age < GROW else _to - _at)
