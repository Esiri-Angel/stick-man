class_name MagicFire
extends WeaponPower
## Fire Blast: a white-hot fireball that goes straight through and leaves them burning.
## While the lightning charge is on, it carries that too.

const SPEED := 540.0
const R := 17.0

var _at := Vector2.ZERO
var _hit: Array[Node] = []
var _charged := false
var _trail := PackedVector2Array()


func start() -> void:
	_at = captain.global_position + Vector2(way * 24.0, -42)
	_charged = get_tree().has_group(&"lightning_charge")
	Effects.sound(&"finisher")
	Effects.shake = maxf(Effects.shake, 8.0)
	Effects.blaze(captain.global_position + Vector2(way * 20.0, 0), way)
	if _charged:
		Effects.number(captain.global_position - Vector2(0, 96), "ELECTRIC FIRE!", Color("91eaff"))


func run() -> void:
	_at.x += way * SPEED / 60.0
	_trail.insert(0, _at)
	_trail.resize(mini(_trail.size(), 6))
	for foe: Node2D in captain.foes():
		if not foe in _hit and absf(foe.global_position.x - _at.x) < R + 14.0 and absf(foe.global_position.y - 36.0 - _at.y) < 52.0:
			_hit.append(foe)
			captain.rope_hit(foe, 62 if _charged else 42, way * 240.0, 260.0, true)
			foe.set_alight()
			if _charged:
				foe.electrify(1.2)
			Effects.flames(foe.global_position - Vector2(0, 30))
			Effects.ring(_at, 90.0, 0.3, Color("ffb347"))
	if _age > 1.0:
		queue_free()


func paint() -> void:
	var t := _age * 30.0
	var tail_long := R * (4.6 + 0.5 * sin(t * 0.7))
	PowerUp.light(self, _at, Vector2.ONE * R * 3.6, Color(1.0, 0.55, 0.2, 0.7))
	draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(way, 1.0), 0.0, _at))
	for layer: Array in [[Color("ff4a1e"), 1.0, 1.25], [Color("ff9a3c"), 0.74, 0.95], [Color("ffe08a"), 0.46, 0.62]]:
		var k: float = layer[1]
		var w: float = R * float(layer[2])
		var top := PackedVector2Array([Vector2(w * 0.9, 0), Vector2(w * 0.5, -w * 0.82), Vector2(-w * 0.25, -w)])
		var low := PackedVector2Array([Vector2(w * 0.5, w * 0.82), Vector2(-w * 0.25, w)])
		for i in 4:
			var h := w * (1.0 - (i + 1) / 4.8)
			var near := -R * 0.3 - (i + 0.5) * tail_long * k / 4.0
			var far := -R * 0.3 - (i + 1.0) * tail_long * k / 4.0
			top.append(Vector2(near, -h * (1.35 + 0.3 * sin(t + i * 2.0))))
			top.append(Vector2(far, -h * 0.4))
			low.append(Vector2(near, h * (1.25 + 0.3 * cos(t + i * 2.0))))
			low.append(Vector2(far, h * 0.4))
		low.reverse()
		draw_colored_polygon(top + low, Color(layer[0], 0.92))
	draw_circle(Vector2(R * 0.14, 0), R * 0.46, Color("fffdf0"), true, -1.0, true)
	draw_set_transform_matrix(get_global_transform().affine_inverse())
	if _charged:
		for i in 3:
			var out := Vector2.from_angle(randf() * TAU)
			draw_polyline(PackedVector2Array([_at + out * 14.0, _at + out.rotated(0.4) * 30.0, _at + out.rotated(-0.2) * 44.0]), Color("bff2ff"), 2.4, true)
