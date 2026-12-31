class_name BoltCage
extends BoltPower
## Down and hold: the lightning runs along the floor, rises round them as a cage that
## bites from every side, and then snaps shut and fires them into the air.

const REACH := 0.18
const SNAP := 0.82
const LONG := 1.15

var _spot := Vector2.ZERO
var _from := Vector2.ZERO
var _caught: Array[Node2D] = []
var _bite := 0.3
var _bites := 0
var _shut := false
var _half := 46.0


func start() -> void:
	super()
	_half = 66.0 if gold else 46.0
	var prey := nearest(600.0)
	var x := prey.global_position.x if prey else captain.global_position.x + way * 130.0
	_spot = Effects.ground_under(Vector2(x, captain.global_position.y - 20.0))
	_from = Effects.ground_under(captain.global_position + Vector2(way * 24.0, -10))
	Effects.quake(_from)
	Effects.sound(&"spark")


func run() -> void:
	if _age >= REACH and _age < SNAP:
		for foe: Node2D in captain.foes():
			if not foe in _caught and absf(foe.global_position.x - _spot.x) < _half + 14.0 and _spot.y - foe.global_position.y < 150.0:
				_caught.append(foe)
		if _age >= _bite and _bites < (6 if gold else 4):
			_bite += 0.11
			_bites += 1
			Effects.sound(&"spark")
			Effects.shake = maxf(Effects.shake, 7.0)
			for foe in _caught:
				if is_instance_valid(foe) and foe.is_in_group(&"foes"):
					shock(foe, 9 if gold else 6, clampf((_spot.x - foe.global_position.x) * 6.0, -90.0, 90.0), 200.0, false)
	if _age >= SNAP and not _shut:
		_shut = true
		for foe in _caught:
			if is_instance_valid(foe) and foe.is_in_group(&"foes"):
				shock(foe, 100 if gold else 56, way * 50.0, 800.0 if gold else 640.0, true)
				Effects.number(foe.global_position - Vector2(0, 100), "SNAP!", spark[1])
		Effects.quake(_spot)
		Effects.ring(_spot - Vector2(0, 40), _half * 3.0, 0.4, spark[1])
		Effects.shake = maxf(Effects.shake, 20.0)
		Effects.sound(&"crack")
	if _age >= LONG:
		queue_free()


func paint() -> void:
	var run_out := clampf(_age / REACH, 0.0, 1.0)
	var fade := clampf((LONG - _age) / 0.3, 0.0, 1.0)
	if _age < SNAP:
		jagged(_from, _from.lerp(_spot, run_out), 3.0, 1.0, 1)
	if _age < REACH:
		return
	var rise := clampf((_age - REACH) / 0.12, 0.0, 1.0)
	var shut := clampf((_age - SNAP) / 0.1, 0.0, 1.0)
	var tall := (170.0 if gold else 130.0) * rise
	var half := _half * (1.0 - 0.85 * shut)
	PowerUp.light(self, _spot - Vector2(0, tall * 0.5), Vector2(half + 40.0, tall * 0.7), Color(spark[2], 0.45 * fade))
	draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(1.0, 0.24), 0.0, _spot))
	draw_arc(Vector2.ZERO, half + 12.0, 0, TAU, 36, Color(spark[1], fade), 7.0, true)
	draw_set_transform_matrix(get_global_transform().affine_inverse())
	var bars := 7 if gold else 5
	for i in bars:
		var x := lerpf(-half, half, i / float(bars - 1))
		var top := _spot + Vector2(x * 0.65, -tall)
		jagged(_spot + Vector2(x, 0), top, 2.6, fade)
		draw_circle(top, 4.0, Color(spark[0], fade), true, -1.0, true)
	if _shut:
		var k := clampf(1.0 - (_age - SNAP) / 0.33, 0.0, 1.0)
		jagged(_spot, _spot - Vector2(0, 330), 11.0 * k + 1.0, k, 4)
