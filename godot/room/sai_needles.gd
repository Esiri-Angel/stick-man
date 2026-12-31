class_name SaiNeedles
extends WeaponPower
## Needle Storm: sai after sai appears in a ring round the enemy, the ring turns,
## tightens, and every one of them darts in.

const COUNT := 14
const APPEAR := 0.045
const STRIKE := 0.78
const STEP := 0.022
const BURST := 1.14
const END := 1.5

var _prey: Node2D
var _spot := Vector2.ZERO
var _in := 0
var _done := false


func start() -> void:
	_prey = nearest(float(data.reach))
	if _prey and _prey.is_frozen():
		_prey = null
	if _prey:
		var side := signf(_prey.global_position.x - captain.global_position.x)
		if side:
			way = side
			captain.facing = side
	_spot = _prey.global_position if _prey else captain.global_position + Vector2(way * 120.0, 0)
	Effects.sound(&"spark")


func run() -> void:
	if is_instance_valid(_prey) and not _done:
		_prey.velocity = Vector2.ZERO
		_prey.global_position = _spot + Vector2(sin(_age * 70.0) * 2.0 * float(_in > 0), 0)
	if _in < COUNT and _age >= STRIKE + _in * STEP:
		_in += 1
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.small.damage, 0.0, 0.0, false)
		Effects.sound(&"hit")
		Effects.shake = maxf(Effects.shake, 5.0 + _in * 0.5)
	if _age >= BURST and not _done:
		_done = true
		if is_instance_valid(_prey):
			captain.rope_hit(_prey, data.damage, way * data.push, data.up, true)
			Effects.number(_spot - Vector2(0, 110), data.cheer, shades[1])
		Effects.ring(_spot - Vector2(0, 36), 110.0, 0.35, shades[1])
		Effects.shake = maxf(Effects.shake, 18.0)
		Effects.sound(&"finisher")
		Effects.sound(&"crack")
	if _age >= END:
		queue_free()


func paint() -> void:
	var middle := _spot - Vector2(0, 36)
	var turn := pow(minf(_age, STRIKE), 2.0) * 4.0
	var wide := lerpf(96.0, 72.0, clampf((_age - 0.5) / 0.28, 0.0, 1.0))
	if not _done:
		PowerUp.light(self, middle, Vector2.ONE * 110.0, Color(shades[2], 0.35))
	for i in COUNT:
		var born := i * APPEAR
		if _age < born:
			continue
		var out := Vector2.from_angle(i * TAU / COUNT * 3.0 + turn)
		var dive := clampf((_age - (STRIKE + i * STEP)) / 0.07, 0.0, 1.0)
		var at := middle + out * lerpf(wide, 16.0, dive)
		if _done:
			var time := _age - BURST
			at = middle + out * (16.0 + time * 700.0)
			sai(at, out, 1.0, clampf(1.0 - time / 0.3, 0.0, 1.0))
			continue
		var pop := clampf((_age - born) / 0.1, 0.0, 1.0)
		PowerUp.light(self, at, Vector2.ONE * 22.0, Color(shades[1], 0.5))
		if dive > 0.0 and dive < 1.0:
			draw_line(at, at + out * 46.0, Color(1, 1, 1, 0.8), 5.0, true)
		sai(at, -out, 1.0 + (1.0 - pop) * 0.8, pop)
	if _done:
		var k := clampf(1.0 - (_age - BURST) / 0.3, 0.0, 1.0)
		Shine.sparkle(self, middle, 90.0 * k, Color(1, 1, 1, k), 0.4)
