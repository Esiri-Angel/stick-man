class_name ChuckPinball
extends WeaponPower
## Pinball: one whack and the enemy ricochets round the room off glowing bumpers,
## scoring as they go, and comes back to him for the jackpot, popped up ready to be hit again.

const LEG := 0.19
const SMASH := 1.25
const END := 1.6

var _prey: Node2D
var _stops: Array[Vector2] = []
var _bumps: Array[Dictionary] = []
var _tail := PackedVector2Array()
var _leg := 0
var _score := 0
var _done := false


func start() -> void:
	_prey = nearest(float(data.reach))
	if _prey and _prey.is_frozen():
		_prey = null
	if not _prey:
		return
	var side := signf(_prey.global_position.x - captain.global_position.x)
	if side:
		way = side
		captain.facing = side
	captain.rope_hit(_prey, data.small.damage, 0.0, 200.0, false)
	Effects.sound(&"heavy")
	Effects.shake = maxf(Effects.shake, 10.0)
	var floor_at := Effects.ground_under(captain.global_position - Vector2(0, 10))
	var left := _wall(-1.0)
	var right := _wall(1.0)
	var span := right - left
	_stops = [_prey.global_position]
	# Far wall, ceiling, near wall, floor, ceiling, and home.
	for spot: Vector2 in [Vector2(1.0, 60), Vector2(0.55, 160), Vector2(0.0, 90), Vector2(0.4, 0), Vector2(0.78, 140)]:
		var along: float = spot.x if way > 0.0 else 1.0 - spot.x
		_stops.append(Vector2(left + span * along, floor_at.y - spot.y))
	_stops.append(Vector2(captain.global_position.x + way * 46.0, floor_at.y - 10.0))


## The x of the nearest wall on one side, no further than the screen reaches.
func _wall(side: float) -> float:
	var from := captain.global_position - Vector2(0, 40)
	var hit := captain.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from, from + Vector2(side * 270.0, 0), 1))
	return (hit.position.x - side * 24.0) if hit else from.x + side * 270.0


func run() -> void:
	var caught := is_instance_valid(_prey) and not _stops.is_empty()
	if caught and not _done:
		var legs := _stops.size() - 1
		var gone := _age / LEG
		var leg := mini(int(gone), legs - 1)
		var at := _stops[leg].lerp(_stops[leg + 1], clampf(gone - leg, 0.0, 1.0))
		_prey.velocity = Vector2.ZERO
		_prey.global_position = at
		_tail.insert(0, at - Vector2(0, 34))
		_tail.resize(mini(_tail.size(), 10))
		while _leg < mini(int(gone), legs - 1):
			_leg += 1
			_bounce(_stops[_leg] - Vector2(0, 34))
	if _age >= SMASH and not _done:
		_done = true
		if caught:
			captain.rope_hit(_prey, data.damage, way * data.push, data.up, true)
			Effects.number(_prey.global_position - Vector2(0, 130), data.cheer, Color("ffd76a"))
		Effects.quake(Effects.ground_under(captain.global_position + Vector2(way * 46.0, -10)))
		Effects.shake = maxf(Effects.shake, 18.0)
		Effects.sound(&"finisher")
	if _age >= END:
		queue_free()


func _bounce(at: Vector2) -> void:
	_score += 100
	captain.rope_hit(_prey, data.small.damage, 0.0, 120.0, false)
	_bumps.append({at = at, born = _age})
	Effects.number(at - Vector2(0, 40), "+%d" % (_score * _leg), Color("ffd76a"))
	Effects.sound(&"spark")
	Effects.sound(&"hit")
	Effects.shake = maxf(Effects.shake, 9.0)


func paint() -> void:
	if not _done:
		tail(_tail, 40.0)
	for bump in _bumps:
		var time: float = _age - float(bump.born)
		var k := clampf(1.0 - time / 0.55, 0.0, 1.0)
		if k <= 0.0:
			continue
		var at: Vector2 = bump.at
		var size := 30.0 * (1.0 + 0.5 * maxf(0.0, 1.0 - time / 0.12))
		PowerUp.light(self, at, Vector2.ONE * 56.0, Color(shades[1], 0.6 * k))
		draw_circle(at, size, Color(0.89, 0.26, 0.45, k), true, -1.0, true)
		draw_circle(at, size * 0.72, Color(1.0, 0.96, 0.85, k), true, -1.0, true)
		var star := PackedVector2Array()
		for i in 10:
			star.append(at + Vector2.from_angle(i * TAU / 10.0 - PI / 2.0) * size * (0.62 if i % 2 == 0 else 0.27))
		draw_colored_polygon(star, Color(1.0, 0.75, 0.2, k))
		for i in 8:
			var out := Vector2.from_angle(i * TAU / 8.0 + time * 4.0)
			draw_circle(at + out * (size + 9.0 + time * 40.0), 3.5, Color(1, 1, 1, k), true, -1.0, true)
