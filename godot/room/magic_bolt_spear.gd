class_name BoltSpear
extends BoltPower
## Away and hold: the sky hands him a spear of pure lightning. He hurls it, and it
## carries whoever it strikes across the room into the wall.

const FORM := 0.5
const SPEED := 900.0

var _at := Vector2.ZERO
var _dir := Vector2.RIGHT
var _long := 90.0
var _prey: Node2D
var _thrown := false
var _hit := -1.0


func start() -> void:
	super()
	_long = 150.0 if gold else 100.0
	_at = captain.global_position + Vector2(way * 4.0, -104)
	Effects.lightning(_at + Vector2(-30, -260), _at, spark[1])
	Effects.sound(&"crack")
	Effects.shake = maxf(Effects.shake, 9.0)


func run() -> void:
	if _age < FORM:
		_at = captain.global_position + Vector2(way * 4.0, -104)
		_dir = Vector2(way, 0)
		return
	if not _thrown:
		_thrown = true
		_prey = nearest(700.0)
		if _prey:
			way = signf(_prey.global_position.x - captain.global_position.x)
		_dir = Vector2(way, 0.22).normalized()
		Effects.sound(&"finisher")
		Effects.sound(&"whoosh")
	if _hit >= 0.0:
		if _age > _hit + 0.45:
			queue_free()
		return
	var goal := _prey.global_position - Vector2(0, 34) if is_instance_valid(_prey) else Vector2(wall_x(way, 700.0), captain.global_position.y - 36.0)
	_dir = (goal - _at).normalized()
	_at = _at.move_toward(goal, SPEED / 60.0)
	if _at.distance_to(goal) < 10.0:
		_hit = _age
		for foe: Node2D in captain.foes():
			if (foe.global_position - Vector2(0, 34)).distance_to(_at) < (90.0 if gold else 60.0):
				shock(foe, 140 if gold else 85, way * 200.0, 500.0, true)
				foe.into_the_wall(way, false)
				Effects.number(foe.global_position - Vector2(0, 100), "THUNDERSTRUCK!" if gold else "SKEWERED!", spark[1])
		Effects.ring(_at, 220.0 if gold else 150.0, 0.45, spark[1])
		Effects.shake = maxf(Effects.shake, 24.0 if gold else 17.0)
		Effects.sound(&"crack")


func paint() -> void:
	if _hit >= 0.0:
		var k := clampf(1.0 - (_age - _hit) / 0.45, 0.0, 1.0)
		PowerUp.light(self, _at, Vector2.ONE * 130.0 * k, Color(spark[1], k))
		for i in (10 if gold else 7):
			var out := Vector2.from_angle(i * TAU / (10.0 if gold else 7.0) + 0.3)
			jagged(_at, _at + out * (60.0 + 110.0 * (1.0 - k)), 4.0 * k + 0.5, k)
		Shine.sparkle(self, _at, 150.0 * k, Color(1, 1, 1, k), 0.4)
		return
	var grow := minf(1.0, _age / (FORM * 0.7))
	var half := _dir * _long * 0.5 * grow
	var side := _dir.orthogonal()
	PowerUp.light(self, _at, Vector2(_long * 0.8, 40) * grow, Color(spark[1], 0.75))
	if _thrown:
		jagged(_at - half - _dir * 120.0, _at - half, 4.0, 0.8, 2)
	var tip := _at + half + _dir * 26.0 * grow
	draw_colored_polygon(PackedVector2Array([_at - half, _at + side * 5.0 * grow, _at + half, _at - side * 5.0 * grow]), spark[1])
	draw_colored_polygon(PackedVector2Array([tip, _at + half + side * 13.0 * grow, _at + half * 0.7, _at + half - side * 13.0 * grow]), spark[1])
	draw_line(_at - half, tip, spark[0], 3.4, true)
	for i in 3:
		var a := _at - half + _dir * randf() * half.length() * 2.0
		jagged(a, a + side * randf_range(-24, 24), 1.4)
	Shine.sparkle(self, tip, 26.0 * grow, Color.WHITE, _age * 14.0)
