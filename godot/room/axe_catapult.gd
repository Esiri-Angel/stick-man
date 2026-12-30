class_name AxeCatapult
extends WeaponPower
## Catapult: both axes come down on one end of a slab of floor, and the other end,
## with the enemy on it, flips up.

const SLAM := 0.22
const FLIP := 0.34
const END := 1.1
const LONG := 110.0

var _prey: Node2D
var _pivot := Vector2.ZERO
var _slammed := false
var _flung := false


func start() -> void:
	_prey = grab()
	var x := _prey.global_position.x if _prey else captain.global_position.x + way * 130.0
	var floor_at := Effects.ground_under(Vector2(x, captain.global_position.y - 20.0))
	# The slab hinges on his side and throws from under them.
	_pivot = floor_at - Vector2(way * (LONG - 18.0), 0)
	Effects.sound(&"crack")
	Effects.shake = maxf(Effects.shake, 8.0)


func run() -> void:
	if is_instance_valid(_prey) and not _flung:
		_prey.velocity = Vector2.ZERO
		_prey.global_position = Vector2(_pivot.x + way * (LONG - 18.0), _pivot.y)
	if _age >= SLAM and not _slammed:
		_slammed = true
		Effects.slam(Effects.ground_under(captain.global_position + Vector2(way * 30.0, -10)))
		Effects.sound(&"heavy")
		Effects.shake = maxf(Effects.shake, 14.0)
	if _age >= FLIP and not _flung:
		_flung = true
		for foe: Node2D in captain.foes():
			if foe == _prey or absf(foe.global_position.x - (_pivot.x + way * LONG)) < 60.0:
				captain.rope_hit(foe, data.damage, way * data.push, data.up, true)
				Effects.number(foe.global_position - Vector2(0, 100), data.cheer, shades[0])
		Effects.quake(_pivot + Vector2(way * LONG, 0))
		Effects.shake = maxf(Effects.shake, 20.0)
		Effects.sound(&"finisher")
	if _age >= END:
		queue_free()


func paint() -> void:
	var up := 1.0 - pow(1.0 - clampf((_age - SLAM) / (FLIP - SLAM), 0.0, 1.0), 2.0)
	var back := clampf((_age - 0.7) / 0.3, 0.0, 1.0)
	var angle := -1.25 * up * (1.0 - back * back)
	var rise := clampf(_age / 0.12, 0.0, 1.0)
	draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(way, 1.0), 0.0, _pivot))
	# The dark hole it leaves behind.
	draw_colored_polygon(PackedVector2Array([Vector2(6, 0), Vector2(LONG, 0), Vector2(LONG - 16, 12), Vector2(20, 12)]), Color(0, 0, 0, 0.45 * up))
	var spun := Transform2D(angle, Vector2.ZERO)
	var slab := PackedVector2Array()
	for point: Vector2 in [Vector2(0, -12 * rise), Vector2(LONG, -12 * rise), Vector2(LONG + 8, 0), Vector2(LONG - 18, 14 * rise), Vector2(62, 8 * rise), Vector2(30, 16 * rise), Vector2(0, 10 * rise)]:
		slab.append(spun * point)
	draw_colored_polygon(slab, Color("5a5266"))
	var rim := slab.duplicate()
	rim.append(slab[0])
	draw_polyline(rim, Color("17121e"), 4.0, true)
	draw_line(spun * Vector2(2, -11), spun * Vector2(LONG - 2, -11), shades[1], 6.0, true)
	draw_line(spun * Vector2(4, -13), spun * Vector2(LONG - 6, -13), Color.WHITE, 2.0, true)
	draw_polyline(PackedVector2Array([spun * Vector2(34, -10), spun * Vector2(44, 0), spun * Vector2(38, 10)]), Color("17121e"), 2.6, true)
	draw_circle(Vector2.ZERO, 8.0, shades[0], true, -1.0, true)
	var k := clampf(1.0 - (_age - FLIP) / 0.3, 0.0, 1.0)
	if _age >= FLIP and k > 0.0:
		for i in 6:
			var x := LONG - 46.0 + i * 15.0
			draw_line(Vector2(x, -60.0 - (1.0 - k) * 90.0), Vector2(x, -130.0 - (1.0 - k) * 140.0), Color(1, 1, 1, 0.8 * k), 5.0 * k, true)
