class_name MaulVolcano
extends WeaponPower
## Volcano Heart: a mountain of black rock heaves up under the enemy and blows its top.

const RISE := 0.28
const ERUPT := 0.55
const END := 1.5

var _floor := Vector2.ZERO
var _erupted := false
var _next := 0.3
var _bombs: Array[Dictionary] = []


func start() -> void:
	var prey := nearest(float(data.reach))
	var x := prey.global_position.x if prey else captain.global_position.x + way * 120.0
	_floor = Effects.ground_under(Vector2(x, captain.global_position.y - 20.0))
	Effects.quake(Effects.ground_under(captain.global_position + Vector2(way * 30.0, -10)))
	Effects.sound(&"heavy")
	Effects.shake = maxf(Effects.shake, 12.0)


func run() -> void:
	if _age >= _next and _age < ERUPT:
		_next += 0.09
		Effects.shake = maxf(Effects.shake, 7.0)
		Effects.kick_dust(_floor, 2.0 if int(_next * 100) % 2 == 0 else -2.0, 6)
		for foe: Node2D in captain.foes():
			if _over(foe):
				captain.rope_hit(foe, data.small.damage, 0.0, 170.0, false)
	if _age >= ERUPT and not _erupted:
		_erupted = true
		for foe: Node2D in captain.foes():
			if _over(foe):
				captain.rope_hit(foe, data.damage, way * data.push, data.up, true)
				Effects.number(foe.global_position - Vector2(0, 100), data.cheer, shades[0])
		Effects.quake(_floor)
		Effects.shake = maxf(Effects.shake, 20.0)
		Effects.sound(&"finisher")
		Effects.sound(&"crack")
		for i in 16:
			_bombs.append({at = _floor - Vector2(0, 62), speed = Vector2(randf_range(-260, 260), -randf_range(280, 640)), size = randf_range(4, 9)})
	for bomb in _bombs:
		bomb.speed += Vector2(0, 17.0)
		bomb.at += bomb.speed / 60.0
	if _age >= END:
		queue_free()


func _over(foe: Node2D) -> bool:
	return absf(foe.global_position.x - _floor.x) < 76.0 and _floor.y - foe.global_position.y < float(data.high)


func paint() -> void:
	var rise := 1.0 - pow(1.0 - clampf(_age / RISE, 0.0, 1.0), 3.0)
	var sink := clampf((_age - (END - 0.35)) / 0.35, 0.0, 1.0)
	var tall := 66.0 * rise * (1.0 - sink)
	if _erupted:
		var time := _age - ERUPT
		var k := clampf(1.0 - time / 0.75, 0.0, 1.0)
		var up := 300.0 * minf(1.0, time / 0.09)
		var top := _floor - Vector2(0, tall)
		for layer: Array in [[46.0, shades[2], 1.6], [31.0, shades[1], 1.3], [14.0, shades[0], 1.0]]:
			var half: float = float(layer[0]) * k
			var spread: float = float(layer[2])
			if half < 1.0 or up < 4.0:
				continue
			var left := PackedVector2Array([top + Vector2(-half * 0.6, 0)])
			var right := PackedVector2Array([top + Vector2(half * 0.6, 0)])
			for i in range(1, 9):
				var f := i / 8.0
				var wide := half * lerpf(0.7, spread, f) * (1.0 + 0.16 * sin(_age * 30.0 - i * 1.7))
				left.append(top + Vector2(-wide, -up * f))
				right.append(top + Vector2(wide, -up * f))
			right.reverse()
			var shade: Color = layer[1]
			shade.a = minf(1.0, k * 2.0)
			draw_colored_polygon(left + right, shade)
		PowerUp.light(self, top, Vector2(120, 90), Color(shades[1], 0.7 * k))
	if tall > 3.0:
		var hill := PackedVector2Array([_floor + Vector2(-92, 0), _floor + Vector2(-58, -tall * 0.45), _floor + Vector2(-40, -tall * 0.55), _floor + Vector2(-24, -tall), _floor + Vector2(-8, -tall * 0.88), _floor + Vector2(8, -tall * 0.9), _floor + Vector2(24, -tall), _floor + Vector2(42, -tall * 0.5), _floor + Vector2(60, -tall * 0.42), _floor + Vector2(92, 0)])
		draw_colored_polygon(hill, Color("2b1b26"))
		draw_polyline(hill, Color("0f0810"), 3.0, true)
		draw_polyline(PackedVector2Array([hill[3], hill[4], hill[5], hill[6]]), shades[0], 5.0, true)
		# Lava running down its sides.
		for side: float in [-1.0, 1.0]:
			var river := PackedVector2Array([_floor + Vector2(side * 14, -tall * 0.9), _floor + Vector2(side * 28, -tall * 0.55), _floor + Vector2(side * 24, -tall * 0.35), _floor + Vector2(side * 48, -2)])
			draw_polyline(river, shades[2], 7.0, true)
			draw_polyline(river, shades[0], 2.6, true)
	for bomb in _bombs:
		var at: Vector2 = bomb.at
		if at.y > _floor.y:
			continue
		var size: float = bomb.size
		var back: Vector2 = (bomb.speed as Vector2).normalized() * -size * 4.0
		draw_line(at, at + back, Color(shades[1], 0.7), size * 1.2, true)
		draw_circle(at, size, shades[2], true, -1.0, true)
		draw_circle(at, size * 0.55, shades[0], true, -1.0, true)
