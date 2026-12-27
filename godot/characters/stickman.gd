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
@export var outline := Color("e6dcff8c")
@export var eye := Color("f8fafc")
@export_group("Clothes")
@export var has_scarf := true
@export var scarf := Color("34d399")
@export var scarf_dark := Color("0d9488")
@export var has_wraps := true
@export var wraps := Color("e4dccf")
@export_group("")

## Spinning on the spot: 1 faces forward, -1 shows the other side. Moves animate this.
@export_range(-1.0, 1.0) var turn := 1.0

## 1 looks right, -1 looks left.
var facing := 1.0
## How much the body is squashed after a landing (negative stretches it).
var squash := 0.0
## Sideways speed, so the scarf blows back.
var wind := 0.0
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
		queue_redraw()


func _find_bones() -> void:
	for key in BONES:
		_bones[key] = get_node(BONES[key]) as Node2D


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
	player.play(anim)


## Turn head over heels from one angle to another while an animation plays (used by falls).
func tumble(from: float, to: float) -> void:
	_tumble = Vector2(from, to)


## Move the animation on. `speed` stretches it.
func advance(delta: float, speed := 1.0) -> void:
	_clock += delta
	_blend_age += delta
	var anim := player.get_animation(current)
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
	queue_redraw()


func length_of(anim: StringName) -> float:
	return player.get_animation(anim).length


## Time of a named marker on a move, such as "hit" or "link". Markers can be dragged in the editor.
func marker(anim: StringName, marker_name: StringName) -> float:
	return player.get_animation(anim).get_marker_time(marker_name)


## The pose on screen, as plain numbers.
func read_pose() -> Dictionary[StringName, float]:
	var p: Dictionary[StringName, float] = {
		&"body_x": body.position.x, &"body_y": body.position.y, &"body": body.rotation,
		&"hip": hip.position.y, &"turn": turn,
	}
	for key in _bones:
		p[key] = _bones[key].rotation
	return p


## The pose an animation has at a given time, without showing it.
func pose_at(anim: StringName, at: float) -> Dictionary[StringName, float]:
	if not _tracks.has(anim):
		_tracks[anim] = _find_tracks(anim)
	var a := player.get_animation(anim)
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
	return p


## Where every joint is for a pose, measured from the ground under the figure and facing right.
static func solve(p: Dictionary[StringName, float]) -> Dictionary[StringName, Vector2]:
	var j: Dictionary[StringName, Vector2] = {}
	var r := p[&"body"]
	j.hip = Vector2(p[&"body_x"], p[&"body_y"]) + Vector2(0, p[&"hip"]).rotated(r)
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
	if rim.a > 0.0:
		canvas.draw_set_transform_matrix(Transform2D(0.0, Vector2(-1.15, -1.05)) * xf)
		_paint_body(canvas, j, rim, true)
	canvas.draw_set_transform_matrix(xf)
	_paint_body(canvas, j, one_colour, one_colour.a > 0.0)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


func _paint_body(c: CanvasItem, j: Dictionary[StringName, Vector2], only: Color, plain: bool) -> void:
	var pick := func(colour: Color) -> Color: return only if plain else colour
	var across := Vector2(-j.up.y, j.up.x)
	if has_scarf and not plain:
		_paint_scarf_tails(c, j, across)
	_paint_arm(c, j.shoulder, j.elbow_b, j.hand_b, pick.call(shirt_dark), pick.call(skin))
	_paint_leg(c, j.hip, j.knee_b, j.ankle_b, j.toe_b, pick.call(trousers_dark), pick.call(shoe_dark))
	var bend := j.mid * 2.0 - (j.hip + j.neck) * 0.5
	var last := j.hip
	for i in range(1, 9):
		var t := i / 8.0
		var next := j.hip.lerp(bend, t).lerp(bend.lerp(j.neck, t), t)
		_limb(c, last, next, 3.7, pick.call(shirt))
		last = next
	_paint_leg(c, j.hip, j.knee_f, j.ankle_f, j.toe_f, pick.call(trousers), pick.call(shoe))
	c.draw_circle(j.head, 6.6, pick.call(skin), true, -1.0, true)
	if not plain:
		var at := j.head + Vector2(3.1, -0.4)
		var tilt := j.look.angle() * 0.45
		var points := PackedVector2Array()
		for p: Vector2 in [Vector2(-2.6, -1.3), Vector2(2.7, -0.2), Vector2(1.8, 1.5), Vector2(-2.1, 1.0)]:
			points.append(at + p.rotated(tilt))
		c.draw_colored_polygon(points, eye)
		if has_scarf:
			_limb(c, j.neck - across * 4.5 + Vector2(0, 0.5), j.neck + across * 4.5 + Vector2(0, 1.5), 4.2, scarf)
			_limb(c, j.neck - across * 3.8 + Vector2(0, 2.2), j.neck + across * 3.6 + Vector2(0, 2.8), 2.3, scarf_dark)
	_paint_arm(c, j.shoulder, j.elbow_f, j.hand_f, pick.call(shirt), pick.call(skin))
	if has_wraps and not plain:
		for side: String in ["b", "f"]:
			var elbow := j[StringName("elbow_" + side)]
			var hand := j[StringName("hand_" + side)]
			_limb(c, elbow.lerp(hand, 0.55), elbow.lerp(hand, 0.88), 3.7, wraps)


func _paint_arm(c: CanvasItem, from: Vector2, elbow: Vector2, hand: Vector2, sleeve: Color, bare: Color) -> void:
	var cuff := from.lerp(elbow, 0.6)
	_limb(c, cuff, elbow, 3.1, bare)
	_limb(c, elbow, hand, 3.1, bare)
	_limb(c, from, cuff, 3.4, sleeve)
	c.draw_circle(hand, 2.5, bare, true, -1.0, true)


func _paint_leg(c: CanvasItem, from: Vector2, knee: Vector2, ankle: Vector2, toe: Vector2, cloth: Color, boot: Color) -> void:
	_limb(c, from, knee, 3.3, cloth)
	_limb(c, knee, ankle, 3.3, cloth)
	_limb(c, ankle - toe, ankle + toe * 4.6, 3.4, boot)


func _paint_scarf_tails(c: CanvasItem, j: Dictionary[StringName, Vector2], across: Vector2) -> void:
	var blow := -minf(18.0, absf(wind) * 0.035) - 4.0
	var w1 := sin(_clock * 13.0 + position.x * 0.04) * 2.8
	var w2 := cos(_clock * 10.0 + position.x * 0.05) * 3.4
	var n := j.neck
	_curve(c, n + Vector2(-across.x * 2.0, 1), n + Vector2(blow * 0.6 - 4.0, 4.0 + w1), n + Vector2(blow * 1.3 - 11.0, 9.0 + w2), 3.6, scarf_dark)
	_curve(c, n + Vector2(-across.x * 1.5, 0.5), n + Vector2(blow * 0.5 - 3.0, 1.0 - w1 * 0.8), n + Vector2(blow * 1.15 - 9.0, 4.0 - w2 * 0.8), 3.1, scarf)


func _curve(c: CanvasItem, a: Vector2, b: Vector2, d: Vector2, width: float, colour: Color) -> void:
	var last := a
	for i in range(1, 9):
		var t := i / 8.0
		var next := a.lerp(b, t).lerp(b.lerp(d, t), t)
		_limb(c, last, next, width, colour)
		last = next


func _limb(c: CanvasItem, a: Vector2, b: Vector2, width: float, colour: Color) -> void:
	c.draw_line(a, b, colour, width, true)
	c.draw_circle(a, width * 0.5, colour, true, -1.0, true)
	c.draw_circle(b, width * 0.5, colour, true, -1.0, true)


func _write_blend(w: float) -> void:
	body.position = Vector2(_from[&"body_x"], _from[&"body_y"]).lerp(body.position, w)
	body.rotation = lerp_angle(_from[&"body"], body.rotation, w)
	hip.position.y = lerpf(_from[&"hip"], hip.position.y, w)
	turn = lerpf(_from[&"turn"], turn, w)
	for key in _bones:
		_bones[key].rotation = lerp_angle(_from[key], _bones[key].rotation, w)


func _find_tracks(anim: StringName) -> Dictionary:
	var a := player.get_animation(anim)
	var wanted := {^"Body:position": &"body_pos", ^"Body:rotation": &"body", ^"Body/Hip:position": &"hip", ^".:turn": &"turn"}
	for key in BONES:
		wanted[NodePath(str(BONES[key]) + ":rotation")] = key
	var found := {}
	for i in a.get_track_count():
		if a.track_get_type(i) == Animation.TYPE_VALUE and wanted.has(a.track_get_path(i)):
			found[wanted[a.track_get_path(i)]] = i
	return found
