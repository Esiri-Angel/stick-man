class_name BoltStorm
extends BoltPower
## Hold: a black cloud boils up over them, stings them again and again, and then
## drops everything it has in one great bolt.

const FIRST := 0.3
const EACH := 0.11
const GREAT := 0.95
const LONG := 1.45

var _spot := Vector2.ZERO
var _next := FIRST
var _strikes := 0
var _dropped := false
var _last_x := 0.0
var _half := 70.0


func start() -> void:
	super()
	_half = 110.0 if gold else 70.0
	var prey := nearest(600.0)
	var x := prey.global_position.x if prey else captain.global_position.x + way * 130.0
	_spot = Effects.ground_under(Vector2(x, captain.global_position.y - 20.0))
	Effects.sound(&"heavy")


func run() -> void:
	if _age >= _next and _next < GREAT - 0.15 and _strikes < (6 if gold else 4):
		_next += EACH
		_strikes += 1
		_last_x = _spot.x + randf_range(-_half, _half) * 0.5
		Effects.sound(&"spark")
		Effects.shake = maxf(Effects.shake, 7.0)
		for foe: Node2D in captain.foes():
			if absf(foe.global_position.x - _spot.x) < _half:
				_last_x = foe.global_position.x
				shock(foe, 9 if gold else 6, 0.0, 190.0, false)
	if _age >= GREAT and not _dropped:
		_dropped = true
		for foe: Node2D in captain.foes():
			if absf(foe.global_position.x - _spot.x) < _half + 16.0:
				shock(foe, 120 if gold else 68, way * 180.0, 720.0 if gold else 540.0, true)
				Effects.number(foe.global_position - Vector2(0, 100), "KRAKOOM!", spark[1])
		Effects.quake(_spot)
		Effects.slam(_spot)
		Effects.ring(_spot - Vector2(0, 10), _half * 2.4, 0.45, spark[1])
		Effects.shake = maxf(Effects.shake, 26.0 if gold else 18.0)
		Effects.sound(&"crack")
		Effects.sound(&"finisher")
	if _age >= LONG:
		queue_free()


func paint() -> void:
	var grow := 1.0 - pow(1.0 - clampf(_age / 0.28, 0.0, 1.0), 3.0)
	var fade := clampf((LONG - _age) / 0.35, 0.0, 1.0)
	var sky := _spot.y - 152.0
	draw_rect(Rect2(_spot + Vector2(-800, -520), Vector2(1600, 800)), Color(0.02, 0.02, 0.09, 0.4 * grow * fade))
	PowerUp.light(self, Vector2(_spot.x, sky + 10.0), Vector2(_half * 1.9, 50) * grow, Color(spark[1], 0.4 * fade))
	for i in 9:
		var s := (i - 4) / 4.0
		var at := Vector2(_spot.x + s * _half * 1.2, sky + sin(i * 2.3 + _age * 5.0) * 5.0 - (1.0 - absf(s)) * 14.0)
		draw_circle(at, (34.0 - absf(s) * 14.0) * grow, Color(0.13, 0.13, 0.24, fade), true, -1.0, true)
	for i in 7:
		var s := (i - 3) / 3.0
		draw_circle(Vector2(_spot.x + s * _half, sky + 10.0), 20.0 * grow, Color(0.23, 0.23, 0.4, fade), true, -1.0, true)
	if randf() < 0.6:
		var a := Vector2(_spot.x + randf_range(-_half, _half), sky + randf_range(-10, 16))
		jagged(a, a + Vector2(randf_range(-40, 40), randf_range(-8, 12)), 2.0, fade)
	if _strikes > 0 and _age - (FIRST + (_strikes - 1) * EACH) < 0.08:
		jagged(Vector2(_last_x + randf_range(-20, 20), sky + 14.0), Vector2(_last_x, _spot.y - 24.0), 3.6, 1.0, 2)
	if _dropped:
		var k := clampf(1.0 - (_age - GREAT) / 0.4, 0.0, 1.0)
		var wide := (30.0 if gold else 20.0) * k
		draw_colored_polygon(PackedVector2Array([Vector2(_spot.x - wide * 1.6, sky), Vector2(_spot.x + wide * 1.6, sky), Vector2(_spot.x + wide, _spot.y), Vector2(_spot.x - wide, _spot.y)]), Color(spark[1], 0.55 * k))
		for i in (3 if gold else 2):
			jagged(Vector2(_spot.x + (i - 1) * 24.0, sky), _spot + Vector2((i - 1) * 6.0, 0), 7.0 * k + 1.0, k, 4)
