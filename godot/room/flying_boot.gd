class_name FlyingBoot
extends Node2D
## The Captain's own shoe during the Boomerang boot. It flies out, spins on the spot, comes back
## and lands on his foot again. Until then he hops about in his sock.

const SOCK := Color("5eead4")
const OUT := 0.34
const STAY := 0.3
const BACK := 0.36

var captain: Captain
var data: Dictionary
var way := 1.0
var far := 200.0
var colour := Color.WHITE

var _age := 0.0
var _from := Vector2.ZERO
var _shoe := Color.WHITE
var _hit_out: Array[Node] = []
var _hit_back: Array[Node] = []
var _next_spin := 0.0
var _trail: Array[Vector2] = []


static func kick_off(from: Captain, at: Vector2, distance: float, move_data: Dictionary, light_colour: Color) -> void:
	var boot := FlyingBoot.new()
	boot.captain = from
	boot.data = move_data
	boot.way = from.facing
	boot.far = distance
	boot.colour = light_colour
	boot.z_index = 26
	boot.add_to_group(&"blasts")
	boot._from = at
	from.get_parent().add_child(boot)
	boot.global_position = at


func _ready() -> void:
	_shoe = captain.figure.shoe
	captain.figure.shoe = SOCK


func _exit_tree() -> void:
	if is_instance_valid(captain):
		captain.figure.shoe = _shoe


func _physics_process(delta: float) -> void:
	if Effects.hitstop > 0.0:
		return
	_age += delta
	var tip := _from + Vector2(way * far, -4.0)
	if _age < OUT:
		global_position = _from.lerp(tip, 1.0 - pow(1.0 - _age / OUT, 2.0))
		_strike(_hit_out, way, false)
	elif _age < OUT + STAY:
		global_position = tip + Vector2(sin((_age - OUT) * 40.0) * 7.0, 0)
		if _age >= _next_spin:
			_next_spin = _age + 0.1
			_hit_out.clear()
			_strike(_hit_out, 0.0, false)
	else:
		var t := (_age - OUT - STAY) / BACK
		var foot := captain.foot()
		global_position = tip.lerp(foot, t * t) + Vector2(0, -26.0 * sin(PI * minf(1.0, t)))
		_strike(_hit_back, -way, true)
		if t >= 1.0:
			Effects.sound(&"spark")
			Effects.ring(foot, 30.0, 0.25, colour)
			queue_free()
	rotation += way * 34.0 * delta
	_trail.push_front(global_position)
	if _trail.size() > 9:
		_trail.pop_back()
	queue_redraw()


func _strike(done: Array[Node], push: float, last: bool) -> void:
	for foe: Node2D in captain.foes():
		var gap: Vector2 = foe.global_position - Vector2(0, 34) - global_position
		if foe in done or absf(gap.x) > 40.0 or absf(gap.y) > 60.0:
			continue
		done.append(foe)
		captain.boot_hit(foe, data, push, last)


func _draw() -> void:
	draw_set_transform_matrix(get_global_transform().affine_inverse())
	for i in _trail.size() - 1:
		var s := 1.0 - float(i) / _trail.size()
		draw_line(_trail[i], _trail[i + 1], Color(colour, 0.55 * s), 15.0 * s, true)
	draw_set_transform(Vector2.ZERO)
	PowerUp.light(self, Vector2.ZERO, Vector2.ONE * 32.0, Color(colour, 0.7))
	var boot := PackedVector2Array([Vector2(-6, -11), Vector2(2, -11), Vector2(3, -2), Vector2(11, 1), Vector2(12, 6), Vector2(-6, 6)])
	draw_colored_polygon(boot, _shoe)
	draw_line(Vector2(-7, 6.5), Vector2(13, 6.5), _shoe.darkened(0.5), 2.4, true)
	draw_line(Vector2(-6, -9), Vector2(2, -9), SOCK, 2.0, true)
	boot.append(boot[0])
	draw_polyline(boot, Color("39406b"), 1.4, true)
