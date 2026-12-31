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
## How far the shoulders and hips sit from the middle of the body. Seen when he turns.
const SHOULDER_OUT := 5.8
const HIP_OUT := 2.7
## He is drawn turned a little towards the player, so both shoulders show.
const CHEST_OPEN := 0.38
const HEAD_OPEN := 0.3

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
## The Captain's gear: shoulder guards, gold trim, a gem that glows.
@export var has_armour := false
@export var trim := Color("f2c65a")
@export var gem := Color("7ef9e5")
@export_group("")

## Spinning on the spot: 1 faces forward, -1 shows the other side. Moves animate this.
@export_range(-1.0, 1.0) var turn := 1.0
## Side-on: 1 turns the chest to the player while the legs stay where they are. Moves animate this.
@export_range(-1.0, 1.0) var open := 0.0
## While he spins: 1 when his front comes past the player, -1 when his back does.
var towards := 1.0

@export_group("Weapon")
## Which way the weapons point, before the body tips over: 0 is down, positive is forward.
@export var grip_front := 2.2
@export var grip_back := 2.2
## How far a rope or chain is let out.
@export var line := 14.0
@export_group("")

## The weapon being held, from Weapons.LIST.
var weapon: Dictionary = Weapons.LIST[0]
## True while the weapons are flying about on their own.
var empty_hands := false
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
## Light falling on the figure's edge. Its alpha is how strongly it takes over the rim.
var lit := Color(0, 0, 0, 0)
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
	if not _tracks.has(current):
		_tracks[current] = _find_tracks(current)
	if not _tracks[current].has(&"open"):
		open = 0.0
	towards = _towards_at(current, time)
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


## In every spin his front passes the player first, then his back.
func _towards_at(anim: StringName, at: float) -> float:
	var a := _anim(anim)
	var track: int = _tracks[anim].get(&"turn", -1)
	if track < 0:
		return 1.0
	var before: float = a.value_track_interpolate(track, maxf(at - 0.017, 0.0))
	var after: float = a.value_track_interpolate(track, minf(at + 0.017, a.length))
	return -1.0 if after > before + 0.001 else 1.0


## The pose on screen, as plain numbers.
func read_pose() -> Dictionary[StringName, float]:
	var p: Dictionary[StringName, float] = {
		&"body_x": body.position.x, &"body_y": body.position.y, &"body": body.rotation,
		&"hip": hip.position.y, &"turn": turn, &"towards": towards, &"open": open,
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
		&"body_x": 0.0, &"body_y": 0.0, &"body": 0.0, &"hip": -26.0, &"turn": 1.0, &"open": 0.0, &"towards": _towards_at(anim, at),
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
	# Which way he faces, seen from above: x is forward, y is towards the player.
	j.yaw = Vector2(p[&"turn"], p[&"towards"] * sqrt(maxf(0.0, 1.0 - p[&"turn"] * p[&"turn"])))
	j.open = Vector2(p[&"open"], 0)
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
	return Transform2D(Vector2(facing * _side(turned) * (1.0 + squash * 0.55), 0), Vector2(0, 1.0 - squash), Vector2.ZERO)


func _draw() -> void:
	if _bones.is_empty():
		return
	var edge := outline if lit.a <= 0.0 else Color(lit, maxf(outline.a, lit.a)) if outline.a <= 0.0 else outline.lerp(Color(lit, 1.0), lit.a)
	paint(self, solve(read_pose()), figure_transform(), flash, edge)


## Draw the figure on any canvas. `one_colour` paints a silhouette when it is not see-through.
func paint(canvas: CanvasItem, j: Dictionary[StringName, Vector2], xf: Transform2D, one_colour := Color(0, 0, 0, 0), rim := outline) -> void:
	var plain := one_colour.a > 0.0
	# The body is turned in depth below, so take the plain sideways squash out again.
	var side := _side(j.yaw.x)
	var flat := Transform2D(xf.x / side, xf.y, xf.origin)
	var seen := Seen.new(j)
	var cloth_over := seen.turned.y < -0.35
	if ink.a > 0.0 and not plain:
		_paint_cloth(canvas, xf.origin, ink, true, 0.9)
		_paint_body(canvas, flat, j, seen, ink, true, 1.0)
	if rim.a > 0.0:
		_paint_body(canvas, Transform2D(0.0, Vector2(-0.9, -0.9)) * flat, j, seen, rim, true, 0.2)
	if not cloth_over:
		_paint_cloth(canvas, xf.origin, one_colour, plain, 0.0)
	_paint_body(canvas, flat, j, seen, one_colour, plain, 0.0)
	if cloth_over:
		_paint_cloth(canvas, xf.origin, one_colour, plain, 0.0)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


static func _side(turned: float) -> float:
	return turned if absf(turned) >= 0.28 else (0.28 if turned >= 0.0 else -0.28)


## The joints as the player sees them: turned in depth, with the limbs on the two sides of the body.
class Seen:
	## Where each joint is on screen, and how far it comes towards the player.
	var at: Dictionary[StringName, Vector2] = {}
	var near: Dictionary[StringName, float] = {}
	## x: how much we see him from the side. y: from the front (below 0: from behind).
	var turned: Vector2
	var chest: Vector2
	var face: Vector2
	var up: Vector2
	var front: Vector2
	var down: Vector2
	var right: Vector2

	func _init(j: Dictionary[StringName, Vector2]) -> void:
		turned = j.yaw
		chest = turned.rotated(CHEST_OPEN + j.open.x * 0.95)
		face = turned.rotated(HEAD_OPEN + j.open.x * 0.25)
		for key: StringName in [&"hip", &"mid", &"shoulder", &"neck", &"head"]:
			_put(key, j[key], j, 0.0, 0.0)
		for side: String in ["f", "b"]:
			var out := 1.0 if side == "f" else -1.0
			# The chest may be turned further than the legs. The hands stay where the move wants them.
			var extra := -out * SHOULDER_OUT * (chest.y - turned.y)
			_put(StringName("shoulder_" + side), j.shoulder - j.up * 0.2, j, out * SHOULDER_OUT, extra)
			_put(StringName("elbow_" + side), j[StringName("elbow_" + side)], j, out * SHOULDER_OUT, extra * 0.6)
			_put(StringName("hand_" + side), j[StringName("hand_" + side)], j, out * SHOULDER_OUT * 0.8, extra * 0.25)
			_put(StringName("hip_" + side), j.hip, j, out * HIP_OUT, 0.0)
			_put(StringName("knee_" + side), j[StringName("knee_" + side)], j, out * (HIP_OUT + 0.6), 0.0)
			_put(StringName("ankle_" + side), j[StringName("ankle_" + side)], j, out * (HIP_OUT + 1.0), 0.0)
			var toe := j[StringName("toe_" + side)]
			at[StringName("toe_" + side)] = Vector2(toe.x * turned.x - out * 0.25 * turned.y, toe.y + 0.45 * toe.x * maxf(turned.y, 0.0))
		up = _lean(j.up)
		front = Vector2(-up.y, up.x)
		down = _lean(Vector2(-j.look.y, j.look.x))
		right = Vector2(down.y, -down.x)

	func _put(key: StringName, spot: Vector2, j: Dictionary[StringName, Vector2], out: float, extra: float) -> void:
		var depth := (spot.x - j.hip.x) * turned.y + out * turned.x
		at[key] = Vector2(spot.x * turned.x - out * turned.y + extra, spot.y + depth * 0.1 * absf(turned.y))
		near[key] = depth

	func _lean(way: Vector2) -> Vector2:
		var seen := Vector2(way.x * turned.x, way.y)
		return seen.normalized() if seen.length() > 0.05 else way

	## Things that come closer look bigger.
	func big(key: StringName) -> float:
		return clampf(1.0 + near[key] * 0.012 * absf(turned.y), 0.75, 1.4)

	func arm_near(side: String) -> float:
		return near[StringName("elbow_" + side)] + near[StringName("hand_" + side)]

	func leg_near(side: String) -> float:
		return near[StringName("knee_" + side)] + near[StringName("ankle_" + side)]

	## 1 for the side in the light, 0 for the side turned away.
	func light(side: String) -> float:
		return clampf(0.5 + (0.5 if side == "f" else -0.5) * turned.x + 0.6 * absf(turned.y), 0.0, 1.0)


func _paint_body(c: CanvasItem, xf: Transform2D, j: Dictionary[StringName, Vector2], s: Seen, only: Color, plain: bool, grow: float) -> void:
	_paint_weapon(c, xf, j, s, true, only, plain, grow)
	var arms: Array[String] = ["b", "f"]
	var legs: Array[String] = ["b", "f"]
	if s.arm_near("b") > s.arm_near("f"):
		arms.reverse()
	if s.leg_near("b") > s.leg_near("f"):
		legs.reverse()
	for side in arms:
		if s.arm_near(side) <= 0.0:
			_paint_arm(c, s, side, only, plain, grow)
	for side in legs:
		if s.leg_near(side) <= 0.0:
			_paint_leg(c, s, side, only, plain, grow)
	_paint_chest(c, s, only, plain, grow)
	for side in legs:
		if s.leg_near(side) > 0.0:
			_paint_leg(c, s, side, only, plain, grow)
	_paint_belt(c, s, only, plain, grow)
	part(c, s.at.shoulder, s.at.head, 2.3 + grow, 2.1 + grow, only if plain else skin)
	_paint_head(c, s, only, plain, grow)
	_paint_weapon(c, xf, j, s, false, only, plain, grow)
	for side in arms:
		if s.arm_near(side) > 0.0:
			_paint_arm(c, s, side, only, plain, grow)


## Weapons are flat drawings, so they are only squashed, and moved to where the hand is.
func _paint_weapon(c: CanvasItem, xf: Transform2D, j: Dictionary[StringName, Vector2], s: Seen, behind: bool, only: Color, plain: bool, grow: float) -> void:
	if weapon.kind != &"none" and not empty_hands:
		var hand: StringName = &"hand_b" if behind else &"hand_f"
		var side := s.turned.x if absf(s.turned.x) >= 0.5 else (0.5 if s.turned.x >= 0.0 else -0.5)
		c.draw_set_transform_matrix(xf * Transform2D(Vector2(side, 0), Vector2(0, 1), s.at[hand] - Vector2(j[hand].x * side, j[hand].y)))
		WeaponArt.paint(c, j, weapon, behind, only, plain, grow, _clock)
	c.draw_set_transform_matrix(xf)


## Jacket: narrow waist, broad chest. Wider from the front than from the side.
func _paint_chest(c: CanvasItem, s: Seen, only: Color, plain: bool, grow: float) -> void:
	var wide := absf(s.chest.y)
	var low := s.at.hip
	var mid := s.at.mid
	var top := s.at.shoulder - s.up * 0.8
	var a := lerpf(3.6, 4.4, wide)
	var b := lerpf(4.0, 4.9, wide)
	var d := lerpf(5.0, 6.3, wide)
	part(c, low, mid, a + grow, b + grow, only if plain else shirt_dark)
	part(c, mid, top, b + grow, d + grow, only if plain else shirt_dark)
	# The hem flares out over the belt.
	part(c, low - s.front * a * 0.75 - s.up * 1.6, low + s.front * a * 0.75 - s.up * 1.6, 1.7 + grow, 1.7 + grow, only if plain else shirt_dark)
	if plain:
		return
	var lit := s.front * 0.9 * s.chest.x - s.front * 0.5 * wide
	part(c, low + lit, mid + lit, a - 0.9, b - 0.9, shirt)
	part(c, mid + lit, top + lit, b - 0.9, d - 0.9, shirt)
	part(c, mid + lit * 1.4 + s.up * 2.0 - s.front * d * 0.32, top + lit * 1.2 - s.front * d * 0.32, 1.2, 1.7, shirt.lightened(0.16))
	if s.chest.y > -0.2:
		# The open front of the jacket, with teal edges.
		var middle := s.front * 3.1 * s.chest.x
		var gap := 0.5 + 1.0 * maxf(s.chest.y, 0.0)
		var neck := s.at.neck + middle * 0.6
		var foot := low + middle - s.up * 1.4
		part(c, foot, neck, gap * 0.8 + 0.7, gap * 1.7 + 0.8, belt.darkened(0.15))
		part(c, foot, neck, gap * 0.8, gap * 1.7, skin)
	else:
		# From behind: a seam down the back.
		part(c, low, s.at.neck - s.up * 3.0, 0.5, 0.7, shirt_dark)
	if has_armour:
		# A high collar with a gold edge.
		for side: float in [-1.0, 1.0]:
			var root := s.at.neck - s.up * 2.0 + s.front * side * d * 0.55
			var tip := s.at.neck + s.up * 1.6 + s.front * side * d * 0.72
			part(c, root, tip, 1.5, 0.5, shirt_dark)
			c.draw_line(root + s.up * 0.9, tip + s.up * 0.5, trim, 0.7, true)
		# A strap across the chest, and the gem that holds it.
		if s.chest.y > -0.2:
			var from := s.at.shoulder - s.up * 1.6 - s.front * d * 0.6
			var to := low + s.up * 2.4 + s.front * a * 0.8
			c.draw_line(from, to, belt.darkened(0.2), 1.9, true)
			c.draw_line(from, to, trim, 0.5, true)
			var stone := from.lerp(to, 0.42)
			var pulse := 0.75 + 0.25 * sin(_clock * 4.0)
			c.draw_circle(stone, 3.4, Color(gem, 0.28 * pulse), true, -1.0, true)
			c.draw_circle(stone, 1.9, trim, true, -1.0, true)
			c.draw_circle(stone, 1.25, gem, true, -1.0, true)
			c.draw_circle(stone + Vector2(-0.4, -0.5), 0.5, Color.WHITE, true, -1.0, true)


func _paint_belt(c: CanvasItem, s: Seen, only: Color, plain: bool, _grow: float) -> void:
	if plain:
		return
	var along := (s.at.mid - s.at.hip).normalized()
	var across := Vector2(-along.y, along.x)
	var half := lerpf(3.1, 3.9, absf(s.chest.y))
	var at := s.at.hip + along
	part(c, at - across * half, at + across * half, 1.6, 1.6, belt)
	c.draw_line(at - across * half - along * 1.2, at + across * half - along * 1.2, belt.darkened(0.3), 0.6, true)
	if s.chest.y > -0.2:
		var buckle := at + across * half * s.chest.x * 0.85
		part(c, buckle - along * 0.5, buckle + along * 0.5, 1.5, 1.5, wraps)
		c.draw_circle(buckle, 0.7, belt.darkened(0.4), true, -1.0, true)


func _paint_head(c: CanvasItem, s: Seen, only: Color, plain: bool, grow: float) -> void:
	var head := s.at.head
	var away := s.face.x
	part(c, head - s.down * 0.7, head + s.down * 1.1 + s.right * 0.5 * away, 6.7 + grow, 5.9 + grow, only if plain else skin)
	if plain:
		return
	c.draw_arc(head - s.down * 0.4, 5.0, s.right.angle() - 2.5, s.right.angle() - 1.2, 10, skin.lightened(0.3), 1.4, true)
	if eye.a > 0.0:
		var narrow := lerpf(1.0, 0.66, clampf(s.face.y, 0.0, 1.0))
		# The eye on the player's side, then the one that comes round the nose.
		_paint_eye(c, s, head + s.right * (3.4 * away - 2.75 * s.face.y), narrow * clampf((away + s.face.y * 1.6 + 0.1) / 0.6, 0.0, 1.0), 1.0)
		_paint_eye(c, s, head + s.right * (3.4 * away + 2.75 * s.face.y), narrow * clampf((s.face.y - 0.12 - away * 0.12) / 0.55, 0.0, 1.0), -1.0)
	if has_scarf:
		part(c, s.at.neck - s.front * 3.8 + s.up * 0.4 * away, s.at.neck + s.front * 3.9 - s.up * 0.6 * away, 2.6, 2.4, scarf)
		part(c, s.at.neck - s.front * 3.0 - s.up * 1.6, s.at.neck + s.front * 3.0 - s.up * 2.2, 1.0, 1.0, scarf_dark)
		c.draw_line(s.at.neck - s.front * 3.4 + s.up * 1.5, s.at.neck + s.front * 2.4 + s.up * 1.2, scarf.lightened(0.35), 0.8, true)


## One slanted eye. `wide` closes it as it goes round the side of the head.
func _paint_eye(c: CanvasItem, s: Seen, at: Vector2, wide: float, way: float) -> void:
	if wide < 0.12:
		return
	var out := s.right * wide * way * (1.0 if s.face.x >= -0.001 or s.face.y > 0.3 else -1.0)
	c.draw_circle(at, 3.7 * lerpf(0.6, 1.0, wide), Color(eye_glow, 0.3), true, -1.0, true)
	if has_armour:
		c.draw_circle(at, 5.6 * lerpf(0.6, 1.0, wide), Color(eye_glow, 0.13), true, -1.0, true)
	var points := PackedVector2Array()
	for p: Vector2 in [Vector2(-3.4, -2.3), Vector2(3.4, -0.5), Vector2(2.3, 1.9), Vector2(-1.7, 1.5)]:
		points.append(at + out * p.x + s.down * p.y)
	c.draw_colored_polygon(points, eye)
	points.append(points[0])
	c.draw_polyline(points, eye, 0.5, true)


func _paint_arm(c: CanvasItem, s: Seen, side: String, only: Color, plain: bool, grow: float) -> void:
	var from := s.at[StringName("shoulder_" + side)]
	var elbow := s.at[StringName("elbow_" + side)]
	var hand := s.at[StringName("hand_" + side)]
	var e := s.big(StringName("elbow_" + side))
	var h := s.big(StringName("hand_" + side))
	if plain:
		part(c, from, elbow, 3.4 + grow, 2.5 * e + grow, only)
		part(c, elbow, hand, 2.3 * e + grow, 2.4 * h + grow, only)
		c.draw_circle(hand, 3.2 * h + grow, only, true, -1.0, true)
		return
	var light := s.light(side)
	var sleeve := shirt_dark.lerp(shirt, light)
	var tape := wraps.darkened(0.28 * (1.0 - light))
	part(c, elbow, hand, 2.2 * e, 1.9 * h, skin)
	part(c, from, elbow, 3.4, 2.5 * e, sleeve)
	if light > 0.5:
		part(c, from + Vector2(-0.7, -0.9), from.lerp(elbow, 0.7) + Vector2(-0.5, -0.5), 1.6, 1.0, sleeve.lightened(0.2))
	var limb := (hand - elbow).normalized().orthogonal()
	if has_armour:
		var guard := belt.darkened(0.3 * (1.0 - light))
		var along := (elbow - from).normalized()
		part(c, from - along * 0.5, from + along * 3.0 * e, 3.9, 2.5 * e, guard.darkened(0.35))
		part(c, from - along * 0.7, from + along * 1.9 * e, 3.2, 2.1 * e, guard.lightened(0.12))
		var rim_across := along.orthogonal() * 2.8 * e
		c.draw_line(from + along * 3.2 * e - rim_across, from + along * 3.2 * e + rim_across, trim.darkened(0.3 * (1.0 - light)), 1.1, true)
		c.draw_circle(from + along * 0.6, 1.0, trim, true, -1.0, true)
	var sleeve_across := (elbow - from).normalized().orthogonal() * 2.5 * e
	var cuff := from.lerp(elbow, 0.86)
	c.draw_line(cuff - sleeve_across, cuff + sleeve_across, belt.darkened(0.25 * (1.0 - light)), 1.2, true)
	if has_wraps:
		part(c, elbow.lerp(hand, 0.38), hand, 2.4 * e, 2.4 * h, tape)
		c.draw_circle(hand, 3.2 * h, tape, true, -1.0, true)
		c.draw_circle(hand + Vector2(-0.7, -0.9) * h, 1.7 * h, tape.lightened(0.35), true, -1.0, true)
		for t: float in [0.5, 0.68, 0.86]:
			var at := elbow.lerp(hand, t)
			c.draw_line(at - limb * 2.2 * e, at + limb * 2.2 * e, tape.darkened(0.35), 0.6, true)
		if has_armour:
			var cuff_at := elbow.lerp(hand, 0.4)
			c.draw_line(cuff_at - limb * 2.7 * e, cuff_at + limb * 2.7 * e, trim.darkened(0.3 * (1.0 - light)), 1.3, true)
	else:
		c.draw_circle(hand, 3.0 * h, skin, true, -1.0, true)


func _paint_leg(c: CanvasItem, s: Seen, side: String, only: Color, plain: bool, grow: float) -> void:
	var from := s.at[StringName("hip_" + side)]
	var knee := s.at[StringName("knee_" + side)]
	var ankle := s.at[StringName("ankle_" + side)]
	var toe := s.at[StringName("toe_" + side)]
	var k := s.big(StringName("knee_" + side))
	var a := s.big(StringName("ankle_" + side))
	var top := knee.lerp(ankle, 0.46)
	var light := s.light(side)
	var cloth := trousers_dark.lerp(trousers, light)
	var boot := shoe_dark.lerp(shoe, light)
	part(c, from, knee, 4.0 + grow, 3.0 * k + grow, only if plain else cloth)
	part(c, knee, top, 3.0 * k + grow, 2.6 * a + grow, only if plain else cloth)
	part(c, top, ankle, 2.9 * a + grow, 2.5 * a + grow, only if plain else boot)
	part(c, ankle - toe * 1.0, ankle + toe * 4.9 * a, 2.4 * a + grow, 1.8 * a + grow, only if plain else boot)
	if plain:
		return
	part(c, from + Vector2(-0.6, -0.5), from.lerp(knee, 0.8) + Vector2(-0.7, -0.5), 1.8, 1.2, cloth.lightened(0.14))
	# Knee pad, boot cuff, laces and sole.
	c.draw_circle(knee + (s.front * s.turned.x * 0.9), 1.9 * k, cloth.lightened(0.22), true, -1.0, true)
	var across := (ankle - knee).normalized().orthogonal() * 2.8 * a
	c.draw_line(top - across, top + across, belt.darkened(0.25 * (1.0 - light)), 1.6, true)
	if has_armour:
		var gold := trim.darkened(0.3 * (1.0 - light))
		c.draw_line(top - across * 1.1 - (ankle - knee).normalized() * 1.4, top + across * 1.1 - (ankle - knee).normalized() * 1.4, gold, 0.9, true)
		c.draw_circle(knee + (s.front * s.turned.x * 0.9), 1.0 * k, gold, true, -1.0, true)
		c.draw_circle(ankle + toe * 5.2 * a, 0.9 * a, gold, true, -1.0, true)
	for t: float in [0.45, 0.75]:
		var lace := top.lerp(ankle, t)
		c.draw_line(lace - across * 0.5, lace + across * 0.5, boot.darkened(0.3), 0.6, true)
	var under := Vector2(-toe.y, toe.x) * 1.9 * a
	if toe.length() > 0.5:
		c.draw_line(ankle - toe * 2.6 + under, ankle + toe * 5.6 * a + under, boot.darkened(0.5), 1.1, true)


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
		var amount := (13 if has_armour else 11) if r < 2 else 5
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
			var fat := lerpf(2.4, 0.5 if has_armour else 0.9, t * t) if r < 2 else lerpf(1.3, 0.7, t)
			# Folds catch the light as the cloth turns.
			var fold := 0.10 * sin((line[i] - line[i - 1]).angle() * 2.0 + i)
			var shade := colour.lightened(fold) if fold > 0.0 else colour.darkened(-fold)
			if has_armour and r < 2:
				shade = shade.lerp(gem, t * t * 0.8)
			part(c, line[i - 1], line[i], fat + grow, fat + grow, only if plain else shade)
		if has_armour and r == 0 and not plain:
			c.draw_polyline(line, Color(1, 1, 1, 0.35), 0.5, true)


func _write_blend(w: float) -> void:
	body.position = Vector2(_from[&"body_x"], _from[&"body_y"]).lerp(body.position, w)
	body.rotation = lerp_angle(_from[&"body"], body.rotation, w)
	hip.position.y = lerpf(_from[&"hip"], hip.position.y, w)
	turn = lerpf(_from[&"turn"], turn, w)
	open = lerpf(_from[&"open"], open, w)
	for key in _bones:
		_bones[key].rotation = lerp_angle(_from[key], _bones[key].rotation, w)


func _find_tracks(anim: StringName) -> Dictionary:
	var a := _anim(anim)
	var wanted := {^"Body:position": &"body_pos", ^"Body:rotation": &"body", ^"Body/Hip:position": &"hip", ^".:turn": &"turn", ^".:open": &"open",
		^".:grip_front": &"grip_front", ^".:grip_back": &"grip_back", ^".:line": &"line"}
	for key in BONES:
		wanted[NodePath(str(BONES[key]) + ":rotation")] = key
	var found := {}
	for i in a.get_track_count():
		if a.track_get_type(i) == Animation.TYPE_VALUE and wanted.has(a.track_get_path(i)):
			found[wanted[a.track_get_path(i)]] = i
	return found
