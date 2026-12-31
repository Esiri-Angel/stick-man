class_name BoltPower
extends WeaponPower
## What the held lightning magics share. Held long enough, the blue bolt turns to gold.

const SKY_BLUE: Array[Color] = [Color("f4fdff"), Color("91eaff"), Color("2f7bf0")]
const GOLD: Array[Color] = [Color("fffdf0"), Color("ffe25a"), Color("f08a12")]

var gold := false
var spark: Array[Color] = SKY_BLUE


func start() -> void:
	gold = data.get("strong", false)
	spark = GOLD if gold else SKY_BLUE
	if gold:
		Effects.number(captain.global_position - Vector2(0, 112), "GOLDEN THUNDER!", GOLD[1])
		Effects.ring(captain.global_position - Vector2(0, 30), 160.0, 0.4, GOLD[1])
		Effects.shake = maxf(Effects.shake, 12.0)


## A hit that leaves sparks crawling over them.
func shock(foe: Node2D, damage: int, push: float, up: float, big: bool) -> void:
	if foe.is_frozen():
		foe.shatter()
	captain.rope_hit(foe, damage, push, up, big)
	foe.electrify(1.2 if big else 0.4)


## A jagged bolt with a wide glow and a white heart. It crackles anew every frame.
func jagged(from: Vector2, to: Vector2, wide: float, alpha := 1.0, forks := 0) -> void:
	var across := (to - from).orthogonal().normalized()
	var steps := clampi(int(from.distance_to(to) / 22.0), 3, 12)
	var points := PackedVector2Array([from])
	for i in range(1, steps):
		points.append(from.lerp(to, float(i) / steps) + across * randf_range(-11.0, 11.0))
	points.append(to)
	draw_polyline(points, Color(spark[2], 0.45 * alpha), wide * 3.2, true)
	draw_polyline(points, Color(spark[1], alpha), wide * 1.5, true)
	draw_polyline(points, Color(spark[0], alpha), wide * 0.55, true)
	for i in forks:
		var root := points[randi_range(1, points.size() - 2)]
		var end := root + Vector2(randf_range(-46, 46), randf_range(-12, 46))
		draw_polyline(PackedVector2Array([root, root.lerp(end, 0.5) + Vector2(randf_range(-10, 10), 0), end]), Color(spark[1], alpha), wide * 0.6, true)
