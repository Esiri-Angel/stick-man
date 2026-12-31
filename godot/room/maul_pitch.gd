class_name MaulPitch
extends WeaponPower
## Meteor Pitch: he rips a boulder out of the floor, lets it hang, and bats it across the room.

const SWING := 0.5
const SPEED := 1150.0

var _at := Vector2.ZERO
var _from := Vector2.ZERO
var _flying := false
var _aim := Vector2.ZERO
var _hit: Array[Node2D] = []
var _tail := PackedVector2Array()
var _turn := 0.0


func start() -> void:
	# Whichever way the stick was held, he bats it at the enemy.
	var prey := nearest(float(data.reach))
	if prey and prey.global_position.x != captain.global_position.x:
		way = signf(prey.global_position.x - captain.global_position.x)
		captain.facing = way
	_from = Effects.ground_under(captain.global_position + Vector2(way * 46.0, -20))
	_at = _from
	Effects.quake(_from)
	Effects.sound(&"heavy")
	Effects.shake = maxf(Effects.shake, 12.0)
	Effects.kick_dust(_from, 1.0, 10)
	Effects.kick_dust(_from, -1.0, 10)


func run() -> void:
	if not _flying:
		_turn += 0.05
		var s := minf(1.0, _age / 0.3)
		_at = _from - Vector2(0, 56.0 * (1.0 - pow(1.0 - s, 2.0)))
		if _age >= SWING:
			_flying = true
			var prey := nearest(float(data.reach))
			var to := prey.global_position - Vector2(0, 34) if prey else _at + Vector2(way * 500.0, 0)
			_aim = (to - _at).normalized()
			Effects.sound(&"finisher")
			Effects.shake = maxf(Effects.shake, 16.0)
			Effects.ring(_at, 56.0, 0.28, shades[0])
		return
	_turn += 0.4 * way
	var step := _aim * SPEED / 60.0
	var wall := captain.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(_at, _at + step, 1))
	_at += step
	_tail.insert(0, _at)
	_tail.resize(mini(_tail.size(), 9))
	for foe: Node2D in captain.foes():
		if foe in _hit:
			continue
		var gap: Vector2 = foe.global_position - Vector2(0, 34) - _at
		if absf(gap.x) > 50.0 or absf(gap.y) > 60.0:
			continue
		_hit.append(foe)
		captain.rope_hit(foe, data.damage, way * data.push, data.up, true)
		foe.to_the_sky(way, data.cheer)
		Effects.quake(Effects.ground_under(foe.global_position - Vector2(0, 10)))
	if wall or _age > SWING + 0.7:
		StyleBurst.magma(captain, _at, 1.6)
		Effects.shake = maxf(Effects.shake, 14.0)
		Effects.sound(&"crack")
		queue_free()


func paint() -> void:
	if _flying:
		tail(_tail, 66.0)
	var hot := 1.0 if _flying else minf(1.0, _age / SWING)
	PowerUp.light(self, _at, Vector2.ONE * 56.0, Color(shades[1], 0.3 + 0.5 * hot))
	var rock := PackedVector2Array()
	for i in 9:
		rock.append(_at + Vector2.from_angle(_turn + i * TAU / 9.0) * (28.0 if i % 2 == 0 else 22.0))
	draw_colored_polygon(rock, Color("3a2730"))
	var rim := rock.duplicate()
	rim.append(rock[0])
	draw_polyline(rim, shades[2], 7.0, true)
	draw_polyline(rim, shades[0], 2.0, true)
	for i in 3:
		var a := _turn + i * 2.1
		draw_polyline(PackedVector2Array([_at, _at + Vector2.from_angle(a) * 12.0, _at + Vector2.from_angle(a + 0.4) * 23.0]), Color(shades[1], 0.4 + 0.6 * hot), 2.6, true)
