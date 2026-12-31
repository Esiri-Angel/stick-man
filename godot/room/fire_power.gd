class_name FirePower
extends WeaponPower
## What the fire magics share. Held long enough, every one of them burns blue.

const ORANGE: Array[Color] = [Color("ffe08a"), Color("ff9a3c"), Color("ff4a1e")]
const BLUE: Array[Color] = [Color("d8f6ff"), Color("45b6ff"), Color("2748f0")]

var blue := false
var flame: Array[Color] = ORANGE


func start() -> void:
	blue = data.get("strong", false)
	flame = BLUE if blue else ORANGE
	if blue:
		Effects.number(captain.global_position - Vector2(0, 112), "BLUE FLAME!", BLUE[1].lightened(0.3))
		Effects.ring(captain.global_position - Vector2(0, 30), 150.0, 0.4, BLUE[1])
		Effects.shake = maxf(Effects.shake, 12.0)


## A hit that leaves them alight, and carries the lightning if he is charged.
func burn(foe: Node2D, damage: int, push: float, up: float, big: bool) -> void:
	if foe.is_frozen():
		foe.shatter()
	captain.rope_hit(foe, damage, push, up, big)
	if big:
		foe.set_alight()
		Effects.flames(foe.global_position - Vector2(0, 30))
	if get_tree().has_group(&"lightning_charge"):
		foe.electrify(1.0)


## A ball of fire with tongues licking off it, away from where it is heading.
func ball(at: Vector2, r: float, heading: Vector2, alpha := 1.0) -> void:
	PowerUp.light(self, at, Vector2.ONE * r * 3.0, Color(flame[1], 0.7 * alpha))
	var back := -heading.normalized() if heading != Vector2.ZERO else Vector2.UP
	for layer: Array in [[flame[2], 1.2], [flame[1], 0.92], [flame[0], 0.62]]:
		var size: float = r * float(layer[1])
		var edge := PackedVector2Array()
		for i in 28:
			var angle := i * TAU / 28.0
			var out := Vector2.from_angle(angle)
			var behind := maxf(0.0, out.dot(back))
			var lick := 0.12 * sin(angle * 7.0 + _age * 31.0) + behind * behind * (1.1 + 0.5 * sin(i * 2.3 + _age * 23.0)) * (1.0 if i % 2 == 0 else 0.35)
			edge.append(at + out * size * (1.0 + lick))
		draw_colored_polygon(edge, Color(layer[0], 0.92 * alpha))
	draw_circle(at, r * 0.4, Color(1, 1, 1, alpha), true, -1.0, true)


## A burst: a flash, tongues of flame flung out and a ring. u goes from 0 to 1.
func burst(at: Vector2, r: float, u: float) -> void:
	if u >= 1.0:
		return
	var out := r * (1.0 - pow(1.0 - u, 3.0))
	var k := 1.0 - u
	PowerUp.light(self, at, Vector2.ONE * maxf(4.0, out * 1.4), Color(flame[1], k))
	for i in 13:
		var angle := i * TAU / 13.0 + sin(i * 5.1) * 0.25
		var long := out * (0.85 + 0.5 * absf(sin(i * 3.7)))
		var wide := 0.2 * k
		draw_colored_polygon(PackedVector2Array([at + Vector2.from_angle(angle - wide) * out * 0.3, at + Vector2.from_angle(angle + 0.1) * long, at + Vector2.from_angle(angle + wide) * out * 0.3]), Color(flame[2] if i % 2 else flame[1], k))
	draw_circle(at, out * 0.42 * k, Color(flame[0], k), true, -1.0, true)
	draw_arc(at, out * 1.1, 0, TAU, 56, Color(flame[0], k), 7.0 * k + 1.0, true)
