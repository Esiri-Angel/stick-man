class_name WindTwister
extends WindPower
## Away and hold: a twister as tall as the sky. It drags them in, spins them round and
## carries them up and away to the stars.

const GROW := 0.25
const LAUNCH := 1.05
const LONG := 1.5

var _spot := Vector2.ZERO
var _caught: Array[Node2D] = []
var _bite := 0.3
var _launched := false
var _wide := 1.0


func start() -> void:
	super()
	_wide = 1.4 if storm else 1.0
	var prey := nearest(420.0)
	if prey:
		way = signf(prey.global_position.x - captain.global_position.x)
	var x := prey.global_position.x if prey else captain.global_position.x + way * 130.0
	_spot = Effects.ground_under(Vector2(x, captain.global_position.y - 20.0))
	Effects.sound(&"whoosh")
	Effects.sound(&"heavy")


func run() -> void:
	if not _launched:
		Effects.shake = maxf(Effects.shake, 5.0 * _wide)
		for foe: Node2D in captain.foes():
			if not foe in _caught and absf(foe.global_position.x - _spot.x) < 110.0 * _wide and _spot.y - foe.global_position.y < 220.0:
				_caught.append(foe)
		if _age >= _bite:
			_bite += 0.11
			Effects.sound(&"whoosh")
			Effects.kick_dust(_spot, 3.0 if int(_bite * 100) % 2 else -3.0, 5)
			for foe in _caught:
				if is_instance_valid(foe) and foe.is_in_group(&"foes"):
					# Round and round, pulled back to the middle each time.
					var pull := clampf((_spot.x - foe.global_position.x) * 7.0 + sin(_age * 19.0) * 150.0, -260.0, 260.0)
					blow(foe, 8 if storm else 5, pull, 250.0, false)
	if _age >= LAUNCH and not _launched:
		_launched = true
		for foe in _caught:
			if is_instance_valid(foe) and foe.is_in_group(&"foes"):
				blow(foe, 95 if storm else 55, way * 100.0, 500.0, true)
				foe.to_the_sky(way, "GONE WITH THE WIND!" if storm else "UP AND AWAY!")
		Effects.ring(_spot - Vector2(0, 120), 220.0 * _wide, 0.5, air[1])
		Effects.quake(_spot)
		Effects.shake = maxf(Effects.shake, 20.0)
		Effects.sound(&"finisher")
	if _age >= LONG:
		queue_free()


func paint() -> void:
	var grow := 1.0 - pow(1.0 - clampf(_age / GROW, 0.0, 1.0), 3.0)
	var fade := clampf((LONG - _age) / 0.35, 0.0, 1.0)
	var tall := 340.0 * grow
	PowerUp.light(self, _spot - Vector2(0, tall * 0.45), Vector2(100 * _wide, tall * 0.65), Color(air[2], 0.35 * fade))
	var bands := 13
	for i in bands:
		var s := i / float(bands - 1)
		var half := lerpf(16.0, 96.0, s * s * 0.5 + s * 0.5) * _wide * grow
		var centre := _spot + Vector2(sin(_age * 9.0 - s * 5.0) * 18.0 * s, -tall * s - 6.0)
		draw_set_transform_matrix(get_global_transform().affine_inverse() * Transform2D(0.0, Vector2(1.0, 0.26), 0.0, centre))
		var turn := _age * 17.0 + i * 1.3
		draw_circle(Vector2.ZERO, half * 0.85, Color(air[2], 0.2 * fade), true, -1.0, true)
		draw_arc(Vector2.ZERO, half, turn, turn + 4.3, 24, Color(air[1], 0.85 * fade), 9.0, true)
		draw_arc(Vector2.ZERO, half * 0.72, turn + 2.6, turn + 5.6, 18, Color(air[0], fade), 6.0, true)
	draw_set_transform_matrix(get_global_transform().affine_inverse())
	for i in 10:
		var s := fposmod(i * 0.21 + _age * 0.9, 1.0)
		var angle := _age * 11.0 + i * 2.1
		var at := _spot + Vector2(cos(angle) * lerpf(24.0, 104.0, s) * _wide, -tall * s - 6.0 + sin(angle) * 12.0)
		draw_colored_polygon(PackedVector2Array([at + Vector2.from_angle(angle) * 8.0, at + Vector2.from_angle(angle + 2.2) * 4.0, at + Vector2.from_angle(angle + 4.0) * 6.0]), Color(0.45, 0.85, 0.5, fade))
	sparks(_spot - Vector2(0, tall * 0.5), Vector2(60 * _wide, tall * 0.4), 5)
