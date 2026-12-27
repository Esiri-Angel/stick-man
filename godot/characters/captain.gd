class_name Captain
extends CharacterBody2D
## The Captain: running, jumping, dodging and combos.

## A move, dodge or air attack began. The room writes its name on screen.
signal move_started(title: String)
## A strike landed.
signal hit_landed

const TEAL := Color("46e6d1")
const PURPLE := Color("c084fc")
const JUMP_GHOST := Color("9d7bff")
## Point in the running cycle where the back foot pushes off.
const PUSH_OFF := 0.72
## From the middle of an enemy to the front of their body.
const BODY_FRONT := 6.0
## From the Captain's head to the middle of the enemy, so heads never overlap.
const HEAD_ROOM := 29.0

@export_group("Running")
@export var run_speed := 190.0
## How quickly the Captain reaches full speed.
@export var pickup := 2300.0
## How quickly the Captain stops.
@export var braking := 1350.0
## Ground covered by one full running cycle (two steps). Change it only if the feet slide.
@export var run_stride := 118.0
@export var walk_stride := 72.0
@export_group("Jumping")
@export var jump_speed := 560.0
@export var gravity := 1500.0
@export_group("Dodging")
@export var dash_speed := 440.0
@export var dash_time := 0.27
@export var slip_time := 0.34
@export_group("")

var facing := 1.0
var move: StringName = &""
var move_time := 0.0
var air_move: StringName = &""

var _wanted: Dictionary[StringName, bool] = {}
var _clock := 0.0
var _queued: StringName = &""
var _combo: StringName = &""
var _combo_route: StringName = &"quick"
var _combo_step := -1
var _last_end := -10.0
var _already_hit: Array[Node] = []
var _mark: Node2D
var _flow := 0.0
var _flow_time := 0.0
var _phase := 0.0
var _push := 0.0
var _pivot := false
var _brake_time := 0.0
var _dodge_time := 0.0
var _dodge_wait := 0.0
var _dodge_kind: StringName = &""
var _air_time := 0.0
var _air_used := false
var _flip_time := 0.0
var _land_time := 0.0
var _land_hard := false
var _jump_buffer := 0.0
var _coyote := 0.0
var _was_on_floor := true
var _spin_turn := 0.0
var _ghosts: Array[Dictionary] = []
var _ghost_wait := 0.0

@onready var figure: Stickman = $Stickman


func _ready() -> void:
	figure.play(&"idle", 0.0)
	figure.advance(0.0)


func _physics_process(delta: float) -> void:
	for action: StringName in [&"punch", &"kick", &"dodge", &"jump"]:
		if Input.is_action_just_pressed(action):
			_wanted[action] = true
	if Effects.hitstop > 0.0:
		return
	_clock += delta
	_tick_timers(delta)
	_read_buttons()
	if _dodge_time > 0.0:
		_tick_dodge(delta)
	elif move:
		_tick_move(delta)
	else:
		_run(delta)
	_jump(delta)
	if air_move:
		_tick_air_move(delta)
	velocity.y += gravity * delta
	move_and_slide()
	_check_landing()
	_animate(delta)
	_wanted.clear()
	queue_redraw()


# ---------- buttons ----------

func _direction() -> float:
	return clampf(Input.get_axis(&"left", &"right"), -1.0, 1.0)


func _read_buttons() -> void:
	if _wanted.has(&"dodge") and _dodge_wait <= 0.0 and _dodge_time <= 0.0 and not air_move \
			and (not move or move_time > figure.marker(move, &"hit") * 0.85):
		_start_dodge()
	if _wanted.has(&"punch"):
		_attack(&"punch")
	if _wanted.has(&"kick"):
		_attack(&"kick")
	if _wanted.has(&"jump"):
		_jump_buffer = 0.13


func _tick_timers(delta: float) -> void:
	_dodge_wait -= delta
	_land_time -= delta
	_flip_time -= delta
	_brake_time -= delta
	_jump_buffer -= delta
	_ghost_wait -= delta
	_push = maxf(0.0, _push - delta * 5.0)
	_spin_turn = maxf(0.0, _spin_turn - delta * 11.0)
	_flow_time -= delta
	if _flow_time <= 0.0:
		_flow = maxf(0.0, _flow - 14.0 * delta)
	for ghost in _ghosts:
		ghost.life -= delta
	_ghosts = _ghosts.filter(func(g: Dictionary) -> bool: return g.life > 0.0)


# ---------- running ----------

func _run(delta: float) -> void:
	var stick := _direction()
	var target := stick * run_speed
	var side := signf(stick)
	var go := absf(stick) > 0.2
	var speed := absf(velocity.x)
	if not is_on_floor():
		velocity.x = move_toward(velocity.x, target, 900.0 * delta)
		if go and not air_move and side != facing:
			facing = side
			_spin_turn = 1.0
		return
	if go and side != facing:
		if velocity.x * facing > 70.0:
			# Too fast to turn: plant the front foot first.
			if not _pivot:
				_pivot = true
				Effects.kick_dust(global_position + Vector2(facing * 16.0, 0), facing, 5)
			velocity.x = move_toward(velocity.x, 0.0, 2900.0 * delta)
			return
		facing = side
		if _pivot:
			figure.play(&"turn_push", 0.0, true)
			figure.advance(0.0)
			_push_off(5)
		else:
			_spin_turn = 1.0
	_pivot = false
	if go:
		if speed < 30.0 and _push <= 0.0:
			_push_off(3)
		_brake_time = 0.0
		velocity.x = move_toward(velocity.x, target, (pickup if speed < run_speed * 0.6 else pickup * 0.57) * delta)
	else:
		if speed > 120.0 and _brake_time <= 0.0:
			_brake_time = 0.2
			Effects.kick_dust(global_position + Vector2(facing * 14.0, 0), facing, 4)
		velocity.x = move_toward(velocity.x, 0.0, braking * delta)


func _push_off(dust: int) -> void:
	_phase = PUSH_OFF
	_push = 1.0
	Effects.kick_dust(global_position - Vector2(facing * 12.0, 0), -facing, dust)


# ---------- jumping ----------

func _jump(delta: float) -> void:
	_coyote = 0.1 if is_on_floor() else _coyote - delta
	var can_leave: bool = not move or Moves.LIST[move].get("leap", false)
	if _jump_buffer > 0.0 and _coyote > 0.0 and can_leave and _dodge_time <= 0.0:
		_end_move()
		velocity.y = -jump_speed
		_coyote = 0.0
		_jump_buffer = 0.0
		_air_used = false
		if absf(velocity.x) > 120.0:
			_flip_time = 0.46
		_ghost(JUMP_GHOST, 0.32, 0.15)
		Effects.sound(&"jump")
	if velocity.y < 0.0 and not is_on_floor() and not Input.is_action_pressed(&"jump") and not air_move:
		velocity.y += gravity * delta * 0.9
	if _flip_time > 0.0:
		_ghost_trail(JUMP_GHOST, 0.28, 0.14)


func _check_landing() -> void:
	var grounded := is_on_floor()
	if grounded and not _was_on_floor:
		_land_time = 0.22 if air_move else 0.12
		_land_hard = air_move != &""
		_flip_time = 0.0
		_air_used = false
		Effects.dust(global_position)
		Effects.sound(&"land")
		if air_move == &"meteor":
			Effects.shake = 9.0
			Effects.ring(global_position - Vector2(0, 4), 90.0, 0.38, TEAL, true)
			Effects.ring(global_position - Vector2(0, 4), 58.0, 0.28, PURPLE, true)
			Effects.sound(&"heavy")
			for foe: Node2D in _foes():
				var gap: Vector2 = foe.global_position - global_position
				if absf(gap.x) < 84.0 and gap.y > -40.0:
					_strike(foe, 24, (signf(gap.x) if gap.x else 1.0) * 175.0, 320.0, true, false)
		air_move = &""
	_was_on_floor = grounded


# ---------- dodging ----------

func _start_dodge() -> void:
	_end_move()
	var stick := _direction()
	if absf(stick) > 0.3:
		_dodge_kind = &"dash"
		_dodge_time = dash_time
		facing = signf(stick)
		_ghost(TEAL, 0.5, 0.22)
	else:
		_dodge_kind = &"slip"
		_dodge_time = slip_time
		velocity.x = -facing * 65.0
		_ghost(PURPLE, 0.45, 0.2)
	_flip_time = 0.0
	_dodge_wait = _dodge_time + 0.2
	figure.play(_dodge_kind, 0.06, true)
	Effects.sound(&"whoosh")
	move_started.emit("Dash" if _dodge_kind == &"dash" else "Slip")


func _tick_dodge(delta: float) -> void:
	_dodge_time -= delta
	_ghost_trail(TEAL, 0.34, 0.14)
	if _dodge_kind == &"dash":
		velocity.x = facing * dash_speed * (1.0 if _dodge_time > 0.08 else 0.5)
	else:
		velocity.x *= pow(0.9, delta * 60.0)


# ---------- combos ----------

func _attack(button: StringName) -> void:
	if not is_on_floor():
		if not _air_used and not air_move:
			_start_air_move(button)
		return
	if _dodge_time > 0.0:
		if _dodge_time < 0.2:
			_dodge_time = 0.0
			velocity.x = facing * 140.0
			_next_move(button, 0.0, true)
		return
	if move:
		_queued = button
		return
	_next_move(button, _clock - _last_end)


func _next_move(button: StringName, pause: float, from_dodge := false) -> void:
	var combo := button
	var route: StringName = &"quick"
	var step := 0
	if from_dodge:
		combo = &"mix"
		step = 2
	elif _combo == &"mix" and _combo_step >= 0 and pause < 0.75:
		combo = &"mix"
		step = _combo_step + 1
		route = _combo_route
	elif _combo and _combo != button and _combo_step == 0 and pause < 0.65:
		combo = &"mix"
		step = 1
	elif _combo == button and _combo_step >= 0 and pause < 0.75:
		step = _combo_step + 1
		route = _combo_route
		if step == 2 and pause > 0.16:
			route = &"slow"
	var list: Array = Moves.COMBOS[combo][route]
	if step >= list.size():
		combo = button
		route = &"quick"
		step = 0
		list = Moves.COMBOS[combo][route]
	_combo = combo
	_combo_route = route
	_combo_step = step
	_start_move(list[step], from_dodge)


func _start_move(next: StringName, from_dodge: bool) -> void:
	move = next
	move_time = 0.0
	_queued = &""
	_flip_time = 0.0
	_already_hit.clear()
	var data := Moves.LIST[move]
	var stick := _direction()
	if absf(stick) > 0.3:
		facing = signf(stick)
	else:
		var near := _nearest_foe(global_position.x, 145.0)
		if near and near.global_position.x != global_position.x:
			facing = signf(near.global_position.x - global_position.x)
	_mark = _nearest_foe(global_position.x + facing * 50.0, 72.0)
	if _mark and (_mark.global_position.x - global_position.x) * facing < 4.0:
		_mark = null
	if data.get("heavy", false) or from_dodge:
		_ghost(TEAL, 0.42, 0.18)
	figure.play(move, figure.marker(move, &"windup"), true)
	Effects.sound(&"whoosh")
	move_started.emit(data.name)


func _tick_move(delta: float) -> void:
	var data := Moves.LIST[move]
	var hit := figure.marker(move, &"hit")
	var hit_end := figure.marker(move, &"hit_end")
	var link := figure.marker(move, &"link")
	var heavy: bool = data.get("heavy", false)
	move_time += delta
	var striking := move_time >= hit - 0.04 and move_time < hit_end
	velocity.x = facing * float(data.step) if striking else velocity.x * pow(0.8, delta * 60.0)
	if is_instance_valid(_mark) and move_time <= hit_end:
		# Step to exactly the right distance for this strike.
		var gap: float = (_mark.global_position.x - global_position.x) * facing - _strike_distance(move, hit)
		velocity.x = facing * clampf(gap / maxf(0.03, hit - move_time), -130.0, 460.0)
	if data.get("leap", false) and striking and is_on_floor():
		velocity.y = -340.0
	if heavy and striking:
		_ghost_trail(TEAL, 0.32, 0.13)
	if move_time >= hit and move_time <= hit_end:
		_strike_foes(data)
	var free := move_time >= link
	var run_out := not _queued and is_on_floor() and move_time >= link + 0.04 and absf(_direction()) > 0.3
	var length := figure.length_of(move)
	if move_time >= length or (free and _queued) or run_out:
		var button := _queued
		_last_end = _clock + (length - move_time if run_out else 0.0)
		_end_move()
		if button:
			_next_move(button, 0.0)


func _end_move() -> void:
	move = &""
	_queued = &""


## How far to stand from the enemy so the fist or foot touches the front of their body
## and the Captain's head stays clear of theirs.
func _strike_distance(key: StringName, hit: float) -> float:
	var data := Moves.LIST[key]
	var j := Stickman.solve(figure.pose_at(key, hit))
	var touch := j[data.limb].x + BODY_FRONT
	return clampf(maxf(touch, j.head.x + HEAD_ROOM), 31.0, float(data.reach) + 6.0)


## Where the fist or foot lands, kept on the front of the enemy it is hitting.
func _contact_point(foe: Node2D) -> Vector2:
	var limb: StringName = Moves.LIST[move].limb if move else (&"ankle_f" if air_move == &"meteor" else &"hand_f")
	var pose := figure.pose_at(move, figure.marker(move, &"hit")) if move else figure.read_pose()
	var at := global_position + figure.figure_transform(pose[&"turn"]) * Stickman.solve(pose)[limb]
	var away := signf(foe.global_position.x - global_position.x)
	var front := foe.global_position.x - away * BODY_FRONT
	return Vector2(clampf(at.x, front - 6.0, front + 6.0), clampf(at.y, foe.global_position.y - 64.0, foe.global_position.y - 4.0))


func _strike_foes(data: Dictionary) -> void:
	for foe: Node2D in _foes():
		if foe in _already_hit or (foe.is_down() and not data.get("hits_down", false)):
			continue
		var gap: Vector2 = foe.global_position - global_position
		var forward: float = gap.x * facing
		var high: float = data.get("high", 70.0 if data.get("up", 0) else 46.0)
		if forward < -10.0 or forward > data.reach + 10.0 or absf(gap.y) > high:
			continue
		_already_hit.append(foe)
		var away := signf(gap.x) if absf(gap.x) > 8.0 else facing
		_strike(foe, data.damage, away * data.push, data.get("up", 0), data.get("heavy", false), data.get("knock", false))


func _strike(foe: Node2D, damage: int, push: float, up: float, heavy: bool, knock: bool) -> void:
	var total := roundi(damage * (1.0 + _flow * 0.0025))
	_flow = minf(100.0, _flow + (14.0 if heavy else 8.0))
	_flow_time = 4.2
	var point := _contact_point(foe)
	var on_head := point.y < foe.global_position.y - 34.0
	foe.take_hit(total, push, up, on_head, knock)
	Effects.hit(self, foe, total, signf(push), heavy, point, _strike_angle())
	hit_landed.emit()


## Direction the fist or foot is travelling, for the flash on the hit.
func _strike_angle() -> float:
	if not move:
		return 0.3
	var limb: StringName = Moves.LIST[move].limb
	var now := figure.pose_at(move, move_time)
	var before := figure.pose_at(move, move_time - 0.022)
	var travel := Stickman.solve(now)[limb] * Vector2(now[&"turn"], 1) - Stickman.solve(before)[limb] * Vector2(before[&"turn"], 1)
	return Vector2(travel.x * facing, travel.y).angle() if travel.length() > 0.5 else 0.2


func _start_air_move(button: StringName) -> void:
	_air_used = true
	_air_time = 0.0
	_flip_time = 0.0
	_already_hit.clear()
	air_move = &"meteor" if button == &"kick" else &"comet"
	if air_move == &"comet":
		velocity = Vector2(facing * 430.0, maxf(velocity.y, 390.0))
	else:
		velocity = Vector2(facing * 75.0, 800.0)
	_ghost(Color("5eead4"), 0.45, 0.2)
	Effects.sound(&"whoosh")
	move_started.emit("Comet dive" if air_move == &"comet" else "Meteor drop")


func _tick_air_move(delta: float) -> void:
	_air_time += delta
	_ghost_trail(Color("5eead4"), 0.35, 0.14)
	for foe: Node2D in _foes():
		if foe in _already_hit or foe.is_down():
			continue
		var gap: Vector2 = foe.global_position - global_position
		if absf(gap.x) < 32.0 and absf(gap.y - 10.0) < 46.0:
			_already_hit.append(foe)
			if air_move == &"comet":
				_strike(foe, 17, facing * 230.0, 130.0, true, false)
			else:
				_strike(foe, 15, facing * 85.0, 330.0, true, false)


func _foes() -> Array[Node]:
	return get_tree().get_nodes_in_group(&"foes")


func _nearest_foe(x: float, within: float) -> Node2D:
	var best: Node2D = null
	for foe: Node2D in _foes():
		var gap: float = absf(foe.global_position.x - x)
		if gap < within:
			within = gap
			best = foe
	return best


# ---------- which animation to show ----------

func _animate(delta: float) -> void:
	var speed := absf(velocity.x)
	var on_floor := is_on_floor()
	if _dodge_time > 0.0:
		figure.play(_dodge_kind, 0.06)
	elif air_move:
		figure.play(air_move, 0.09)
	elif move:
		pass
	elif not on_floor:
		if _flip_time > 0.0:
			figure.play(&"flip", 0.07)
		elif velocity.y < 0.0:
			figure.play(&"jump", 0.08)
		else:
			figure.play(&"fall", 0.16)
	elif _land_time > 0.0 and (_land_hard or speed < 90.0):
		figure.play(&"land_hard" if _land_hard else &"land", 0.05)
	elif _pivot:
		figure.play(&"turn_plant", 0.07)
	elif _brake_time > 0.0:
		figure.play(&"brake", 0.07)
	elif speed > 25.0:
		_animate_run(delta, speed)
	else:
		figure.play(&"idle", 0.17)
	figure.advance(delta)
	figure.facing = facing
	figure.wind = velocity.x
	if _spin_turn > 0.0 and not move:
		figure.turn = cos(PI * _spin_turn)
	figure.squash = 0.0
	if _land_time > 0.0:
		figure.squash = 0.13 * minf(1.0, _land_time / 0.12)
	elif not on_floor and velocity.y < -250.0:
		figure.squash = -0.07


## The animation follows the distance covered, so planted feet do not slide.
func _animate_run(delta: float, speed: float) -> void:
	var running := speed > run_speed * 0.72
	var before := floorf(_phase * 2.0)
	_phase += delta * speed / (run_stride if running else walk_stride)
	if running and floorf(_phase * 2.0) != before:
		Effects.kick_dust(global_position + Vector2(facing * 10.0, 0), -facing, 2)
	var gait: StringName = &"run" if running else &"walk"
	figure.play(gait, 0.09)
	figure.time = fposmod(_phase, 1.0) * figure.length_of(gait) - delta


# ---------- drawing behind the Captain ----------

func _draw() -> void:
	var drop := maxf(0.0, -global_position.y)
	var size := maxf(0.25, 1.0 - drop / 140.0)
	draw_set_transform(Vector2(0, drop + 1.5), 0.0, Vector2(1.0, 0.21))
	draw_circle(Vector2.ZERO, 15.0 * size, Color(0, 0, 0, 0.38 * size), true, -1.0, true)
	for ghost in _ghosts:
		var colour: Color = ghost.colour
		colour.a *= ghost.life / ghost.full
		draw_set_transform_matrix(Transform2D(0.0, ghost.at - global_position) * (ghost.xf as Transform2D))
		var j: Dictionary[StringName, Vector2] = ghost.joints
		draw_polyline([j.hand_f, j.elbow_f, j.shoulder, j.elbow_b, j.hand_b], colour, 4.0)
		draw_polyline([j.neck, j.mid, j.hip], colour, 4.0)
		draw_polyline([j.ankle_f, j.knee_f, j.hip, j.knee_b, j.ankle_b], colour, 4.0)
		draw_circle(j.head, 6.6, colour)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if move:
		_draw_swoosh()


## The bright arc a fist or foot leaves behind.
func _draw_swoosh() -> void:
	const PIECES := 18
	const FADE := 0.15
	var limb: StringName = Moves.LIST[move].limb
	var start := figure.marker(move, &"windup")
	var hit := figure.marker(move, &"hit")
	if move_time < start or move_time > hit + FADE:
		return
	var strength := 1.0 if move_time <= hit else 1.0 - (move_time - hit) / FADE
	var end := minf(move_time, hit)
	var colour := TEAL if limb.begins_with("hand") else PURPLE
	var root: StringName = &"hip" if limb.begins_with("knee") else (&"elbow" if limb.begins_with("hand") else &"knee")
	if root != &"hip":
		root = StringName(root + limb.right(2))
	var inner := PackedVector2Array()
	var outer := PackedVector2Array()
	for i in PIECES + 1:
		var pose := figure.pose_at(move, lerpf(start, end, float(i) / PIECES))
		var j := Stickman.solve(pose)
		var xf := figure.figure_transform(pose[&"turn"])
		var tip := j[limb] + (j[limb] - j[root]).normalized() * 4.0
		var width := lerpf(0.05, 0.95 * strength, float(i) / PIECES)
		inner.append(xf * tip.lerp(j[root], width * 0.8))
		outer.append(xf * tip)
	for i in range(1, PIECES + 1):
		var a := colour
		var b := colour
		a.a = (0.12 + 0.5 * (i - 1) / PIECES) * strength
		b.a = (0.12 + 0.5 * i / PIECES) * strength
		draw_primitive([inner[i - 1], outer[i - 1], outer[i], inner[i]], [a, a, b, b], PackedVector2Array())
	draw_polyline(outer.slice(PIECES / 2), Color(1, 1, 1, 0.85 * strength), 1.3, true)


func _ghost(colour: Color, alpha: float, life: float) -> void:
	colour.a = alpha
	_ghosts.append({
		at = global_position, xf = figure.figure_transform(), joints = Stickman.solve(figure.read_pose()),
		colour = colour, life = life, full = life,
	})
	if _ghosts.size() > 14:
		_ghosts.pop_front()


func _ghost_trail(colour: Color, alpha: float, life: float) -> void:
	if _ghost_wait <= 0.0:
		_ghost_wait = 0.033
		_ghost(colour, alpha, life)
