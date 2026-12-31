class_name MagicVoid
extends WeaponPower
## Black Hole: a hole opens in the air ahead of him, drags them round and in, and
## swallows them. When it closes, out they drop again.

const LONG := 3.9
const RADIUS := 187.0

var _at := Vector2.ZERO
var _floor_y := 0.0
var _caught: Array[Node2D] = []
var _inside: Array[Node2D] = []
var _closed := false


func start() -> void:
	for other in get_tree().get_nodes_in_group(&"magic_void"):
		(other as MagicVoid).let_go()
		other.queue_free()
	add_to_group(&"magic_void")
	_floor_y = Effects.ground_under(captain.global_position - Vector2(0, 10)).y
	var x := clampf(captain.global_position.x + way * 130.0, wall_x(-1.0, 300.0) + 40.0, wall_x(1.0, 300.0) - 40.0)
	_at = Vector2(x, _floor_y - 80.0)
	Effects.shake = maxf(Effects.shake, 9.0)
	Effects.sound(&"heavy")
	Effects.number(_at - Vector2(0, 90), "BLACK HOLE", Color("d9c2ff"))


func _restore(foe: Node2D) -> void:
	foe.process_mode = Node.PROCESS_MODE_INHERIT
	foe.figure.scale = Vector2.ONE
	foe.figure.rotation = 0.0
	foe.figure.position = Vector2.ZERO
	foe.visible = true


func let_go() -> void:
	for foe in _caught + _inside:
		if is_instance_valid(foe):
			_restore(foe)
	_caught.clear()
	_inside.clear()


func run() -> void:
	if not _closed:
		for foe: Node2D in captain.foes():
			if not foe in _caught and not foe in _inside and not foe.is_frozen() and (foe.global_position - Vector2(0, 32)).distance_to(_at) < RADIUS:
				_caught.append(foe)
				foe.process_mode = Node.PROCESS_MODE_DISABLED
		for foe: Node2D in _caught.duplicate():
			var middle: Vector2 = foe.global_position - Vector2(0, 32) * foe.figure.scale.y
			var gap: Vector2 = _at - middle
			var far: float = gap.length()
			var pull := 110.0 + 260.0 * (1.0 - clampf(far / RADIUS, 0.0, 1.0))
			# In, with a twist.
			middle += (gap.normalized() * pull + gap.orthogonal().normalized() * 120.0 * clampf(far / 60.0, 0.0, 1.0)) / 60.0
			var size := clampf(far / 90.0, 0.2, 1.0)
			foe.figure.scale = Vector2.ONE * size
			foe.figure.rotation += 9.0 / 60.0
			foe.figure.position = Vector2(0, -32.0 * size) - Vector2(0, -32.0 * size).rotated(foe.figure.rotation)
			foe.global_position = middle + Vector2(0, 32.0 * size)
			if far < 16.0:
				_caught.erase(foe)
				_inside.append(foe)
				foe.visible = false
				Effects.number(_at - Vector2(0, 50), "ABSORBED", Color("d9c2ff"))
				Effects.ring(_at, 70.0, 0.3, Color("d2abff"))
				Effects.shake = maxf(Effects.shake, 12.0)
				Effects.sound(&"crack")
	if _age >= LONG and not _closed:
		_closed = true
		var out := _inside + _caught
		let_go()
		for foe in out:
			foe.global_position = Vector2(_at.x, _floor_y - 40.0)
			captain.rope_hit(foe, 60, 0.0, 620.0, true)
		Effects.ring(_at, 200.0, 0.45, Color("e9ccff"))
		Effects.shake = maxf(Effects.shake, 18.0)
		Effects.sound(&"finisher")
	if _age >= LONG + 0.35:
		queue_free()


func _exit_tree() -> void:
	let_go()
	super()


func paint() -> void:
	var open := 1.0 - pow(1.0 - clampf(_age / 0.3, 0.0, 1.0), 3.0)
	var close := clampf((_age - LONG) / 0.35, 0.0, 1.0)
	var k := open * (1.0 - close)
	draw_rect(Rect2(_at + Vector2(-800, -450), Vector2(1600, 800)), Color(0.03, 0.01, 0.08, 0.4 * k))
	if close > 0.0:
		draw_arc(_at, 30.0 + 160.0 * close, 0, TAU, 48, Color(0.91, 0.8, 1.0, 1.0 - close), 6.0, true)
		Shine.sparkle(self, _at, 130.0 * (1.0 - close), Color(1, 1, 1, 1.0 - close), 0.3)
	if k <= 0.0:
		return
	PowerUp.light(self, _at, Vector2.ONE * 110.0 * k, Color(0.55, 0.25, 0.9, 0.7))
	# Arms of light winding in.
	for arm in 5:
		var line := PackedVector2Array()
		for i in 22:
			var s := i / 21.0
			var angle := arm * TAU / 5.0 - _age * 5.0 + s * 3.6
			line.append(_at + Vector2.from_angle(angle) * lerpf(28.0, 110.0, s) * k * Vector2(1.0, 0.72))
		draw_polyline(line, Color(0.62, 0.36, 1.0, 0.75), 6.0, true)
		draw_polyline(line.slice(0, 13), Color(0.93, 0.84, 1.0, 0.9), 2.4, true)
	for i in 26:
		var s := fposmod(i * 0.137 - _age * 0.9, 1.0)
		var angle := i * 2.39 - _age * 4.0 - (1.0 - s) * 3.0
		draw_circle(_at + Vector2.from_angle(angle) * s * RADIUS * k, 1.4 + 2.2 * s, Color(0.85, 0.72, 1.0, 1.0 - s * 0.6), true, -1.0, true)
	var pulse := 1.0 + 0.07 * sin(_age * 17.0)
	draw_circle(_at, 36.0 * k * pulse, Color(0.02, 0.0, 0.05), true, -1.0, true)
	draw_arc(_at, 37.0 * k * pulse, 0, TAU, 48, Color(0.9, 0.78, 1.0), 4.0, true)
	draw_arc(_at, 44.0 * k, _age * 7.0, _age * 7.0 + 3.6, 30, Color(0.72, 0.5, 1.0, 0.9), 3.0, true)
