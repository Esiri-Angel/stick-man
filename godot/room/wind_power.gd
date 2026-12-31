class_name WindPower
extends WeaponPower
## What the wind magics share. Held long enough, the breeze turns into a tempest:
## bigger, stronger and a deeper green, with sparks in it.

const BREEZE: Array[Color] = [Color("f2fffa"), Color("b9ffe6"), Color("5fd8b4")]
const TEMPEST: Array[Color] = [Color("e4fff4"), Color("3ef0b0"), Color("0e9c86")]

var storm := false
var air: Array[Color] = BREEZE


func start() -> void:
	storm = data.get("strong", false)
	air = TEMPEST if storm else BREEZE
	if storm:
		Effects.number(captain.global_position - Vector2(0, 112), "TEMPEST!", TEMPEST[1])
		Effects.ring(captain.global_position - Vector2(0, 30), 160.0, 0.4, TEMPEST[1])
		Effects.shake = maxf(Effects.shake, 12.0)


## A hit that carries the lightning if he is charged.
func blow(foe: Node2D, damage: int, push: float, up: float, big: bool) -> void:
	if foe.is_frozen():
		foe.shatter()
	captain.rope_hit(foe, damage, push, up, big)
	if get_tree().has_group(&"lightning_charge"):
		foe.electrify(1.0)


## Sparks running through a tempest.
func sparks(around: Vector2, reach: Vector2, amount: int) -> void:
	if not storm:
		return
	for i in amount:
		var at := around + Vector2(randf_range(-reach.x, reach.x), randf_range(-reach.y, reach.y))
		draw_polyline(PackedVector2Array([at, at + Vector2(9, -11), at + Vector2(12, 3), at + Vector2(24, -6)]), Color("e8fbff"), 2.2, true)
