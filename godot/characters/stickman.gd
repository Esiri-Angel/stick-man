@tool
class_name Stickman
extends Node2D
## The stick figure: bones you can pose, and the drawing on top of them.
##
## To change a move, open stickman.tscn, click AnimationPlayer, choose a move,
## pick a bone under Body, rotate it and add a key. The figure redraws live.

## Lengths of the body parts.
const SPINE := 11.0
const SHOULDER := 8.0
const NECK := 11.0
const HEAD := 8.4
const ARM := 12.0
const LEG := 15.0

const BONES: Dictionary[StringName, NodePath] = {
	&"spine": ^"Body/Hip/Spine",
	&"chest": ^"Body/Hip/Spine/Chest",
	&"head": ^"Body/Hip/Spine/Chest/Head",
	&"arm_f": ^"Body/Hip/Spine/Chest/ArmFront",
	&"fore_f": ^"Body/Hip/Spine/Chest/ArmFront/ForearmFront",
	&"arm_b": ^"Body/Hip/Spine/Chest/ArmBack",
	&"fore_b": ^"Body/Hip/Spine/Chest/ArmBack/ForearmBack",
	&"thigh_f": ^"Body/Hip/ThighFront",
	&"shin_f": ^"Body/Hip/ThighFront/ShinFront",
	&"foot_f": ^"Body/Hip/ThighFront/ShinFront/FootFront",
	&"thigh_b": ^"Body/Hip/ThighBack",
	&"shin_b": ^"Body/Hip/ThighBack/ShinBack",
	&"foot_b": ^"Body/Hip/ThighBack/ShinBack/FootBack",
}

@export_group("Colours")
@export var skin := Color("0b0b12")
@export var shirt := Color("b9a3e3")
@export var shirt_dark := Color("8a74b8")
@export var trousers := Color("34343e")
@export var trousers_dark := Color("24242b")
@export var shoe := Color("ecebf3")
@export var shoe_dark := Color("c4c3cf")
@export var belt := Color("0f8f86")
## Light along the upper edge.
@export var outline := Color("d9cff5")
## Dark line around the whole figure.
@export var ink := Color("15131f")
@export var eye := Color("f8fafc")
@export var eye_glow := Color("7ef9e5")
@export_group("Clothes")
@export var has_scarf := true
@export var scarf := Color("34d399")
@export var scarf_dark := Color("0d9488")
@export var has_wraps := true
@export var wraps := Color("e4dccf")
@export_group("")

## Spinning on the spot: 1 faces forward, -1 shows the other side. Moves animate this.
@export_range(-1.0, 1.0) var turn := 1.0

@export_group("Weapon")
## Which way the weapons point, before the body tips over: 0 is down, positive is forward.
@export var grip_front := 2.2
@export var grip_back := 2.2
## How far a rope or chain is let out.
@export var line := 14.0
@export_group("")

## The weapon being held, from Weapons.LIST.
var weapon: Dictionary = Weapons.LIST[0]
## 1 looks right, -1 looks left.
var facing := 1.0
## How much the body is squashed after a landing (negative stretches it).
var squash := 0.0
## Sideways speed, so the scarf blows back.
var wind := 0.0
## Air rushing up from the ground while powering up. It lifts the scarf.
var updraft := 0.0
## Paint the whole figure in one colour (alpha 0 means normal colours).
var flash := Color(0, 0, 0, 0)
## Name and time of the animation that is showing.
var current: StringName = &""
var time := 0.0

var _bones: Dictionary[StringName, Node2D] = {}
var _tracks: Dictionary[StringName, Dictionary] = {}
var _from: Dictionary[StringName, float] = {}
var _blend_time := 0.0
var _blend_age := 0.0
var _tumble := Vector2.ZERO
var _clock := 0.0
var _cloth: Array[PackedVector2Array] = []
var _cloth_before: Array[PackedVector2Array] = []

@onready var body: Node2D = $Body
@onready var hip: Node2D = $Body/Hip
@onready var player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	_find_bones()
	if not Engine.is_editor_hint():
		# In the game, advance() moves the animations. In the editor they play by themselves.
		player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		if _bones.is_empty():
			_find_bones()
		_hang_cloth()
		queue_redraw()


func _find_bones() -> void:
	for key in BONES:
		_bones[key] = get_node(BONES[key]) as Node2D


## Weapon moves live in their own file, weapon_moves.tres.
func _anim(key: StringName) -> Animation:
	return player.get_animation(key if player.has_animation(key) else StringName("armed/" + key))


## Show an animation. The body glides from its current pose into it over `blend` seconds.
func play(anim: StringName, blend := 0.1, restart := false) -> void:
	if anim == current and not restart:
		return
	_from.clear()
	if current != &"":
		_from = read_pose()
	_blend_time = blend
	_blend_age = 0.0
	_tumble = Vector2.ZERO
	current = anim
	time = 0.0
	player.play(anim if player.has_animation(anim) else StringName("armed/" + anim))


## Turn head over heels from one angle to another while an animation plays (used by falls).
func tumble(from: float, to: float) -> void:
	_tumble = Vector2(from, to)


## Move the animation on. `speed` stretches it.
func advance(delta: float, speed := 1.0) -> void:
	_clock += delta
	_blend_age += delta
	var anim := _anim(current)
	time += delta * speed
	time = fposmod(time, anim.length) if anim.loop_mode != Animation.LOOP_NONE else minf(time, anim.length)
	player.seek(time, true)
	if _tumble != Vector2.ZERO:
		var u := time / anim.length
		var middle := Vector2(0, hip.position.y - 8.0)
		var angle := lerpf(_tumble.x, _tumble.y, u)
		body.rotation = angle
		body.position = middle - middle.rotated(angle) + Vector2(0, 33.0 * smoothstep(0.55, 1.0, u))
	if _blend_age < _blend_time and not _from.is_empty():
		_write_blend(1.0 - pow(1.0 - _blend_age / _blend_time, 3.0))
	_move_cloth(delta)
	queue_redraw()


func length_of(anim: StringName) -> float:
	return _anim(anim).length


## Time of a named marker on a move, such as "hit" or "link". Markers can be dragged in the editor.
func marker(anim: StringName, marker_name: StringName) -> float:
	return _anim(anim).get_marker_time(marker_name)


func has_marker(anim: StringName, marker_name: StringName) -> bool:
	return _anim(anim).has_marker(marker_name)


## The pose on screen, as plain numbers.
func read_pose() -> Dictionary[StringName, float]:
	var p: Dictionary[StringName, float] = {
		&"body_x": body.position.x, &"body_y": body.position.y, &"body": body.rotation,
		&"hip": hip.position.y, &"turn": turn,
	}
	for key in _bones:
		p[key] = _bones[key].rotation
	if _has_grip(current):
		p[&"grip_front"] = grip_front
		p[&"grip_back"] = grip_back
		p[&"line"] = line
	else:
		_loose_grip(p)
	if _blend_age < _blend_time and _from.has(&"grip_front"):
		var w := 1.0 - pow(1.0 - _blend_age / _blend_time, 3.0)
		p[&"grip_front"] = lerp_angle(_from[&"grip_front"], p[&"grip_front"], w)
		p[&"grip_back"] = lerp_angle(_from[&"grip_back"], p[&"grip_back"], w)
		p[&"line"] = lerpf(_from[&"line"], p[&"line"], w)
	return p


func _has_grip(anim: StringName) -> bool:
	if not anim:
		return false
	if not _tracks.has(anim):
		_tracks[anim] = _find_tracks(anim)
	return _tracks[anim].has(&"grip_front")


## In moves without a weapon of their own, the weapon simply follows the forearm.
static func _loose_grip(p: Dictionary[StringName, float]) -> void:
	var chest := p[&"spine"] + p[&"chest"]
	p[&"grip_front"] = -(chest + p[&"arm_f"] + p[&"fore_f"]) + 0.75
	p[&"grip_back"] = -(chest + p[&"arm_b"] + p[&"fore_b"]) + 0.75
	p[&"line"] = 12.0


## The pose an animation has at a given time, without showing it.
func pose_at(anim: StringName, at: float) -> Dictionary[StringName, float]:
	if not _tracks.has(anim):
		_tracks[anim] = _find_tracks(anim)
	var a := _anim(anim)
	var found := _tracks[anim]
	var p: Dictionary[StringName, float] = {
		&"body_x": 0.0, &"body_y": 0.0, &"body": 0.0, &"hip": -26.0, &"turn": 1.0,
	}
	for key in BONES:
		p[key] = 0.0
	for key: StringName in found:
		var value: Variant = a.value_track_interpolate(found[key], at)
		if key == &"body_pos":
			p[&"body_x"] = value.x
			p[&"body_y"] = value.y
		elif key == &"hip":
			p[&"hip"] = value.y
		else:
			p[key] = value
	if not found.has(&"grip_front"):
		_loose_grip(p)
	return p


## Where every joint is for a pose, measured from the ground under the figure and facing right.
static func solve(p: Dictionary[StringName, float]) -> Dictionary[StringName, Vector2]:
	var j: Dictionary[StringName, Vector2] = {}
	var r := p[&"body"]
	j.hip = Vector2(p[&"body_x"], p[&"body_y"]) + Vector2(0, p[&"hip"]).rotated(r)
	j.grip_f = Vector2(sin(p[&"grip_front"]), cos(p[&"grip_front"])).rotated(r)
	j.grip_b = Vector2(sin(p[&"grip_back"]), cos(p[&"grip_back"])).rotated(r)
	j.line = Vector2(p[&"line"], 0)
	var spine := r + p[&"spine"]
	j.mid = j.hip + Vector2(0, -SPINE).rotated(spine)
	var chest := spine + p[&"chest"]
	j.up = Vector2(0, -1).rotated(chest)
	j.shoulder = j.mid + j.up * SHOULDER
	j.neck = j.mid + j.up * NECK
	j.look = Vector2(1, 0).rotated(chest + p[&"head"])
	j.head = j.neck + Vector2(0, -HEAD).rotated(chest + p[&"head"])
	for side: String in ["f", "b"]:
		var arm := chest + p[StringName("arm_" + side)]
		var fore := arm + p[StringName("fore_" + side)]
		var elbow := j.shoulder + Vector2(0, ARM).rotated(arm)
		j[StringName("elbow_" + side)] = elbow
		j[StringName("hand_" + side)] = elbow + Vector2(0, ARM).rotated(fore)
		var thigh := r + p[StringName("thigh_" + side)]
		var shin := thigh + p[StringName("shin_" + side)]
		var knee := j.hip + Vector2(0, LEG).rotated(thigh)
		j[StringName("knee_" + side)] = knee
		j[StringName("ankle_" + side)] = knee + Vector2(0, LEG).rotated(shin)
		j[StringName("toe_" + side)] = Vector2(1, 0).rotated(shin + p[StringName("foot_" + side)])
	return j


## Turns joint positions into screen positions: facing, spinning and squashing.
func figure_transform(turned := turn) -> Transform2D:
	var side := turned if absf(turned) >= 0.28 else (0.28 if turned >= 0.0 else -0.28)
	return Transform2D(Vector2(facing * side * (1.0 + squash * 0.55), 0), Vector2(0, 1.0 - squash), Vector2.ZERO)


func _draw() -> void:
	if _bones.is_empty():
		return
	paint(self, solve(read_pose()), figure_transform(), flash)


## Draw the figure on any canvas. `one_colour` paints a silhouette when it is not see-through.
func paint(canvas: CanvasItem, j: Dictionary[StringName, Vector2], xf: Transform2D, one_colour := Color(0, 0, 0, 0), rim := outline) -> void:
	var plain := one_colour.a > 0.0
	if ink.a > 0.0 and not plain:
		_paint_cloth(canvas, xf.origin, ink, true, 0.9)
		canvas.draw_set_transform_matrix(xf)
		_paint_body(canvas, j, ink, true, 0.9)
	if rim.a > 0.0:
		canvas.draw_set_transform_matrix(Transform2D(0.0, Vector2(-0.9, -0.9)) * xf)
		_paint_body(canvas, j, rim, true, 0.2)
	_paint_cloth(canvas, xf.origin, one_colour, plain, 0.0)
	canvas.draw_set_transform_matrix(xf)
	_paint_body(canvas, j, one_colour, plain, 0.0)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


func _paint_body(c: CanvasItem, j: Dictionary[StringName, Vector2], only: Color, plain: bool, grow: float) -> void:
	var pick := func(colour: Color) -> Color: return only if plain else colour
	var front := Vector2(-j.up.y, j.up.x)
	if weapon.kind != &"none":
		WeaponArt.paint(c, j, weapon, true, only, plain, grow, _clock)
	_paint_arm(c, j.shoulder, j.elbow_b, j.hand_b, shirt_dark, true, only, plain, grow)
	_paint_leg(c, j.hip, j.knee_b, j.ankle_b, j.toe_b, trousers_dark, shoe_dark, only, plain, grow)
	# Jacket: narrow waist, broad chest.
	var chest := j.shoulder - j.up * 0.6
	part(c, j.hip, j.mid, 3.7 + grow, 4.1 + grow, pick.call(shirt_dark))
	part(c, j.mid, chest, 4.1 + grow, 5.2 + grow, pick.call(shirt_dark))
	if not plain:
		part(c, j.hip + front * 0.9, j.mid + front * 0.9, 2.8, 3.2, shirt)
		part(c, j.mid + front * 0.9, chest + front * 0.8, 3.2, 4.3, shirt)
		part(c, j.hip + front * 3.0, j.neck + front * 2.2, 0.8, 1.1, skin)
	_paint_leg(c, j.hip, j.knee_f, j.ankle_f, j.toe_f, trousers, shoe, only, plain, grow)
	if not plain:
		var across := Vector2(1, 0).rotated((j.mid - j.hip).angle() + PI / 2.0)
		part(c, j.hip - across * 3.0 + j.up, j.hip + across * 3.0 + j.up, 1.5, 1.5, belt)
		part(c, j.hip + across * 2.4 + j.up * 1.2, j.hip + across * 3.2 + j.up * 0.4, 1.0, 1.0, belt.lightened(0.35))
	part(c, j.shoulder, j.head, 2.3 + grow, 2.1 + grow, pick.call(skin))
	_paint_head(c, j, only, plain, grow)
	if weapon.kind != &"none":
		WeaponArt.paint(c, j, weapon, false, only, plain, grow, _clock)
	_paint_arm(c, j.shoulder, j.elbow_f, j.hand_f, shirt, false, only, plain, grow)


func _paint_head(c: CanvasItem, j: Dictionary[StringName, Vector2], only: Color, plain: bool, grow: float) -> void:
	var down := Vector2(-j.look.y, j.look.x)
	part(c, j.head - down * 0.7, j.head + down * 1.1 + j.look * 0.5, 6.7 + grow, 5.9 + grow, only if plain else skin)
	if plain:
		return
	c.draw_arc(j.head - down * 0.4, 5.0, j.look.angle() - 2.5, j.look.angle() - 1.2, 10, skin.lightened(0.24), 1.3, true)
	if eye.a > 0.0:
		var at := j.head + j.look * 2.2
		c.draw_circle(at + j.look * 1.6, 3.6, Color(eye_glow, 0.28), true, -1.0, true)
		var points := PackedVector2Array()
		for p: Vector2 in [Vector2(-2.4, -2.1), Vector2(4.4, -0.5), Vector2(3.3, 1.9), Vector2(-0.7, 1.4)]:
			points.append(at + j.look * p.x + down * p.y)
		c.draw_colored_polygon(points, eye)
		points.append(points[0])
		c.draw_polyline(points, eye, 0.5, true)
	if has_scarf:
		var front := Vector2(-j.up.y, j.up.x)
		part(c, j.neck - front * 3.6 + j.up * 0.4, j.neck + front * 3.9 - j.up * 0.6, 2.5, 2.3, scarf)
		part(c, j.neck - front * 3.0 - j.up * 1.6, j.neck + front * 3.0 - j.up * 2.2, 1.0, 1.0, scarf_dark)


func _paint_arm(c: CanvasItem, from: Vector2, elbow: Vector2, hand: Vector2, sleeve: Color, far: bool, only: Color, plain: bool, grow: float) -> void:
	if plain:
		part(c, from, elbow, 3.2 + grow, 2.4 + grow, only)
		part(c, elbow, hand, 2.3 + grow, 2.4 + grow, only)
		c.draw_circle(hand, 3.0 + grow, only, true, -1.0, true)
		return
	var tape := wraps.darkened(0.28) if far else wraps
	part(c, elbow, hand, 2.2, 1.9, skin)
	part(c, from, elbow, 3.2, 2.5, sleeve)
	if not far:
		part(c, from + Vector2(-0.6, -0.8), from.lerp(elbow, 0.7) + Vector2(-0.5, -0.5), 1.5, 1.0, sleeve.lightened(0.18))
	if has_wraps:
		part(c, elbow.lerp(hand, 0.42), hand, 2.3, 2.3, tape)
		c.draw_circle(hand, 3.0, tape, true, -1.0, true)
		var side := (hand - elbow).normalized().orthogonal() * 2.1
		for t: float in [0.52, 0.7, 0.88]:
			var at := elbow.lerp(hand, t)
			c.draw_line(at - side, at + side, tape.darkened(0.35), 0.6, true)
	else:
		c.draw_circle(hand, 3.0, skin, true, -1.0, true)


func _paint_leg(c: CanvasItem, from: Vector2, knee: Vector2, ankle: Vector2, toe: Vector2, cloth: Color, boot: Color, only: Color, plain: bool, grow: float) -> void:
	var top := knee.lerp(ankle, 0.46)
	part(c, from, knee, 3.9 + grow, 2.9 + grow, only if plain else cloth)
	part(c, knee, top, 2.9 + grow, 2.6 + grow, only if plain else cloth)
	part(c, top, ankle, 2.8 + grow, 2.4 + grow, only if plain else boot)
	part(c, ankle - toe * 1.0, ankle + toe * 4.9, 2.3 + grow, 1.7 + grow, only if plain else boot)
	if plain:
		return
	part(c, from + Vector2(-0.5, -0.4), from.lerp(knee, 0.8) + Vector2(-0.6, -0.4), 1.7, 1.1, cloth.lightened(0.12))
	var side := (ankle - knee).normalized().orthogonal() * 2.7
	c.draw_line(top - side, top + side, belt, 1.3, true)
	var under := Vector2(-toe.y, toe.x) * 1.9
	c.draw_line(ankle - toe * 2.6 + under, ankle + toe * 5.6 + under, boot.darkened(0.5), 1.1, true)


## A rounded limb that can be thicker at one end.
static func part(c: CanvasItem, a: Vector2, b: Vector2, wide_a: float, wide_b: float, colour: Color) -> void:
	var side := (b - a).normalized().orthogonal()
	var one := colour
	c.draw_primitive([a + side * wide_a, b + side * wide_b, b - side * wide_b, a - side * wide_a], [one, one, one, one], PackedVector2Array())
	if colour.a > 0.99:
		c.draw_line(a + side * wide_a, b + side * wide_b, colour, 0.7, true)
		c.draw_line(a - side * wide_a, b - side * wide_b, colour, 0.7, true)
	c.draw_circle(a, wide_a, colour, true, -1.0, true)
	c.draw_circle(b, wide_b, colour, true, -1.0, true)


# ---------- cloth: the scarf and the belt ends hang, swing and trail behind ----------

func _cloth_roots() -> Array[Vector2]:
	var j := solve(read_pose())
	var xf := figure_transform()
	var front := Vector2(-j.up.y, j.up.x)
	return [xf * (j.neck - front * 3.4), xf * (j.neck - front * 2.4 - j.up * 1.4), xf * (j.hip - front * 3.2), xf * (j.hip - front * 2.4)]


## Points are kept in world positions so the cloth is left behind when the body moves.
func _hang_cloth() -> void:
	_cloth.clear()
	_cloth_before.clear()
	var roots := _cloth_roots()
	for r in roots.size():
		var line := PackedVector2Array()
		var amount := 11 if r < 2 else 5
		for i in amount:
			line.append(global_position + roots[r] + Vector2(-facing * (2.6 if r < 2 else 0.8), 2.2 + r * 0.3) * i)
		_cloth.append(line)
		_cloth_before.append(line.duplicate())


func _move_cloth(delta: float) -> void:
	if not has_scarf or delta <= 0.0:
		return
	var roots := _cloth_roots()
	if _cloth.is_empty() or _cloth[0][0].distance_to(global_position + roots[0]) > 90.0:
		_hang_cloth()
	for r in _cloth.size():
		var line := _cloth[r]
		var before := _cloth_before[r]
		var gap := 3.9 if r < 2 else 3.0
		var drag := pow(0.05, delta)
		for i in range(1, line.size()):
			var here := line[i]
			var flutter := sin(_clock * 9.0 - i * 0.8 + r * 1.7) * (60.0 + absf(wind) * 1.6) * i / line.size()
			var push := Vector2(-facing * (170.0 if r < 2 else 40.0), 330.0 + flutter - updraft)
			line[i] = here + (here - before[i]) * drag + push * delta * delta
			before[i] = here
		line[0] = global_position + roots[r]
		for pass_number in 8:
			for i in range(1, line.size()):
				var link := line[i] - line[i - 1]
				var off := link * (1.0 - gap / maxf(link.length(), 0.01))
				if i == 1:
					line[i] -= off
				else:
					line[i] -= off * 0.5
					line[i - 1] += off * 0.5
		_cloth[r] = line
		_cloth_before[r] = before


func _paint_cloth(c: CanvasItem, at: Vector2, only: Color, plain: bool, grow: float) -> void:
	if not has_scarf:
		return
	if _cloth.is_empty():
		_hang_cloth()
	c.draw_set_transform_matrix(Transform2D(0.0, at - global_position))
	for r: int in [3, 2, 1, 0]:
		var line := _cloth[r]
		var colour: Color = [scarf, scarf_dark, belt, belt.darkened(0.25)][r]
		for i in range(1, line.size()):
			var t := float(i) / (line.size() - 1)
			var fat := lerpf(2.5, 0.9, t * t) if r < 2 else lerpf(1.3, 0.7, t)
			# Folds catch the light as the cloth turns.
			var fold := 0.10 * sin((line[i] - line[i - 1]).angle() * 2.0 + i)
			part(c, line[i - 1], line[i], fat + grow, fat + grow, only if plain else (colour.lightened(fold) if fold > 0.0 else colour.darkened(-fold)))


func _write_blend(w: float) -> void:
	body.position = Vector2(_from[&"body_x"], _from[&"body_y"]).lerp(body.position, w)
	body.rotation = lerp_angle(_from[&"body"], body.rotation, w)
	hip.position.y = lerpf(_from[&"hip"], hip.position.y, w)
	turn = lerpf(_from[&"turn"], turn, w)
	for key in _bones:
		_bones[key].rotation = lerp_angle(_from[key], _bones[key].rotation, w)


func _find_tracks(anim: StringName) -> Dictionary:
	var a := _anim(anim)
	var wanted := {^"Body:position": &"body_pos", ^"Body:rotation": &"body", ^"Body/Hip:position": &"hip", ^".:turn": &"turn",
		^".:grip_front": &"grip_front", ^".:grip_back": &"grip_back", ^".:line": &"line"}
	for key in BONES:
		wanted[NodePath(str(BONES[key]) + ":rotation")] = key
	var found := {}
	for i in a.get_track_count():
		if a.track_get_type(i) == Animation.TYPE_VALUE and wanted.has(a.track_get_path(i)):
			found[wanted[a.track_get_path(i)]] = i
	return found
