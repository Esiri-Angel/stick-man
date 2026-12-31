class_name BoltFlash
extends BoltPower
## Toward and hold: he becomes the lightning. He is there, and there, and there,
## cutting through them from every side, and the last pass puts them in the wall.

const FIRST := 0.06
const EACH := 0.12
const AFTER := 0.3

var _prey: Node2D
var _spot := Vector2.ZERO
var _passes: Array[Dictionary] = []
var _done := 0
var _many := 5


func start() -> void:
	super()
	_many = 8 if gold else 5
	_prey = nearest(600.0)
	_spot = _prey.global_position - Vector2(0, 34) if _prey else captain.global_position + Vector2(way * 140.0, -34)
	captain.visible = false
	Effects.vanish(captain.global_position - Vector2(0, 34))
	Effects.sound(&"whoosh")


func run() -> void:
	if is_instance_valid(_prey) and _prey.is_in_group(&"foes") and _done < _many:
		_spot = _prey.global_position - Vector2(0, 34)
	while _done < _many and _age >= FIRST + _done * EACH:
		var last := _done == _many - 1
		var from := captain.global_position - Vector2(0, 34) if _done == 0 else _passes[-1].to as Vector2
		var side := way if _done % 2 == 0 else -way
		if last:
			side = way
		var to := _spot + Vector2(side * 95.0, [-4.0, -52.0, 16.0, -70.0][_done % 4])
		to.x = clampf(to.x, wall_x(-1.0, 700.0) + 16.0, wall_x(1.0, 700.0) - 16.0)
		to.y = minf(to.y, captain.global_position.y - 30.0)
		_passes.append({from = from, mid = _spot, to = to, born = _age, side = side})
		_done += 1
		Effects.sound(&"spark")
		Effects.shake = maxf(Effects.shake, 9.0)
		if is_instance_valid(_prey) and _prey.is_in_group(&"foes"):
			if last:
				shock(_prey, 85 if gold else 48, 0.0, 0.0, true)
				_prey.into_the_wall(way, false)
				Effects.number(_prey.global_position - Vector2(0, 100), "FLASH!", spark[1])
				Effects.ring(_spot, 150.0, 0.35, spark[1])
				Effects.shake = maxf(Effects.shake, 22.0)
				Effects.sound(&"crack")
			else:
				shock(_prey, 10 if gold else 6, 0.0, 190.0, false)
	if _age >= FIRST + _many * EACH + 0.02 and not captain.visible:
		captain.visible = true
		Effects.vanish(captain.global_position - Vector2(0, 34))
	if _age >= FIRST + _many * EACH + AFTER:
		queue_free()


func _exit_tree() -> void:
	if is_instance_valid(captain):
		captain.visible = true
	super()


## His shape made of light, standing where a pass ended.
func _shape(at: Vector2, side: float, alpha: float) -> void:
	var figure := captain.figure
	var pose := figure.pose_at(&"cross", figure.marker(&"cross", &"hit"))
	var xf := figure.figure_transform(pose[&"turn"])
	xf.x *= -side * figure.facing
	xf.origin = at + Vector2(0, 34)
	figure.paint(self, Stickman.solve(pose), xf, Color(spark[0], 0.9 * alpha), Color(spark[1], alpha))
	draw_set_transform_matrix(get_global_transform().affine_inverse())


func paint() -> void:
	for i in _passes.size():
		var pass_: Dictionary = _passes[i]
		var age: float = _age - float(pass_.born)
		var k := clampf(1.0 - age / 0.3, 0.0, 1.0)
		if k <= 0.0:
			continue
		jagged(pass_.from, pass_.mid, 5.0 * k + 1.0, k, 1)
		jagged(pass_.mid, pass_.to, 5.0 * k + 1.0, k, 1)
		# Only the newest two keep his shape: more would be too much to draw.
		if i >= _passes.size() - 2 and not captain.visible:
			PowerUp.light(self, pass_.to, Vector2(42, 54), Color(spark[1], 0.5 * k))
			_shape(pass_.to, pass_.side, k)
		if age < 0.08:
			Shine.sparkle(self, pass_.mid, 70.0 * (1.0 - age * 10.0), Color.WHITE, i * 1.3)
