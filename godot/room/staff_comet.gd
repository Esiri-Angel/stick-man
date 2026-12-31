class_name StaffComet
extends WeaponPower
## Comet Vault: he vaults off the staff high over the room and comes down burning like a comet.

## How long he is in the air. The Captain's own movement uses it too.
const FLIGHT := 0.6
const AFTER := 0.45

var _tail := PackedVector2Array()
var _down := false
var _takeoff := Vector2.ZERO
var _crater := Vector2.ZERO


func start() -> void:
	_takeoff = captain.global_position
	Effects.kick_dust(_takeoff, -way, 12)
	Effects.sound(&"heavy")


func run() -> void:
	if not _down:
		_tail.insert(0, captain.global_position - Vector2(0, 34))
		_tail.resize(mini(_tail.size(), 16))
	if _age >= FLIGHT and not _down:
		_down = true
		_crater = Effects.ground_under(captain.global_position + Vector2(way * 22.0, -20))
		for foe: Node2D in captain.foes():
			var gap: Vector2 = foe.global_position - captain.global_position
			if absf(gap.x) > float(data.reach) or absf(gap.y) > float(data.high):
				continue
			var away := signf(gap.x) if absf(gap.x) > 8.0 else way
			captain.rope_hit(foe, data.damage, away * data.push, data.up, true)
			foe.to_the_sky(away, data.cheer)
		Effects.quake(_crater)
		Effects.slam(_crater)
		Effects.shake = maxf(Effects.shake, 20.0)
		Effects.sound(&"finisher")
		for side: float in [-1.0, 1.0]:
			Effects.spikes(_crater + Vector2(side * 36.0, 0), side, shades[1], false)
			Effects.kick_dust(_crater, side * 2.0, 16)
	if _age >= FLIGHT + AFTER:
		queue_free()


func paint() -> void:
	if not _down:
		# The pole he left the ground with, and the fire behind him.
		var pole := clampf(1.0 - _age / 0.25, 0.0, 1.0)
		draw_line(_takeoff + Vector2(way * 22.0, 0), _takeoff + Vector2(0, -90), Color(shades[1], pole), 9.0, true)
		draw_line(_takeoff + Vector2(way * 22.0, 0), _takeoff + Vector2(0, -90), Color(1, 1, 1, pole), 3.0, true)
		var hot := clampf((_age - 0.2) / 0.2, 0.0, 1.0)
		tail(_tail, 30.0 + 52.0 * hot)
		var head := captain.global_position - Vector2(0, 34)
		PowerUp.light(self, head, Vector2.ONE * (46.0 + 34.0 * hot), Color(shades[1], 0.3 + 0.4 * hot))
		draw_circle(head, 20.0 + 14.0 * hot, Color(shades[1], 0.3 * hot), true, -1.0, true)
		return
	var time := _age - FLIGHT
	var k := clampf(1.0 - time / AFTER, 0.0, 1.0)
	# A column of fire where he landed.
	var tall := 190.0 * minf(1.0, time / 0.07)
	for layer: Array in [[70.0, Color(shades[2], 0.4)], [44.0, Color(shades[1], 0.8)], [17.0, Color(1, 1, 1, 0.9)]]:
		var half: float = float(layer[0]) * k
		var shade: Color = layer[1]
		shade.a *= k
		if half < 0.5 or tall < 2.0:
			continue
		draw_colored_polygon(PackedVector2Array([_crater + Vector2(-half, 0), _crater + Vector2(-half * 0.2, -tall), _crater + Vector2(half * 0.2, -tall), _crater + Vector2(half, 0)]), shade)
	Shine.sparkle(self, _crater - Vector2(0, 30), 100.0 * k * k, Color(1, 1, 1, k), 0.3)
