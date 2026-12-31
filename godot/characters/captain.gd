class_name Captain
extends CharacterBody2D
## The Captain: running, jumping, dodging and combos.

## A move, dodge or air attack began. The room writes its name on screen.
signal move_started(title: String)
## A strike landed.
signal hit_landed
## The last blow of a combo landed.
signal finisher_landed
## A different weapon is in the Captain's hands.
signal weapon_changed(weapon: Dictionary)

const TEAL := Color("46e6d1")
const PURPLE := Color("c084fc")
const JUMP_GHOST := Color("9d7bff")
## Point in the running cycle where the back foot pushes off.
const PUSH_OFF := 0.72
## From the middle of an enemy to the front of their body.
const BODY_FRONT := 6.0
## From the Captain's head to the middle of the enemy, so heads never overlap.
const HEAD_ROOM := 29.0
## Hold punch or kick this long for the charged punch or the crescent moon kick.
const HOLD_TIME := 0.27
## The flying bicycle kick needs a longer press before it stops for a charge.
const DASH_TIME := 0.11
## How high the fans' tornado carries him.
const RIDE_HEIGHT := 125.0
const LONG_HOLD := 0.36
## Holding the charge this long gives full power.
const FULL_CHARGE := 0.9
## Far enough to find an enemy anywhere in the room.
const ANYWHERE := 900.0
## How long a direction is remembered after the stick is let go while holding Magic.
const WAY_MEMORY := 0.22
## The magics that can be held: what each way of the stick gives, and its two colours.
var HELD_MAGIC := {
	&"magic_fire": {&"hold": &"magic_fire_great", &"front": &"magic_fire_eagle", &"down": &"magic_fire_erupt", &"back": &"magic_fire_sun", &"plain": FirePower.ORANGE, &"strong": FirePower.BLUE},
	&"magic_wind": {&"hold": &"magic_wind_razor", &"front": &"magic_wind_drill", &"down": &"magic_wind_geyser", &"back": &"magic_wind_twister", &"plain": WindPower.BREEZE, &"strong": WindPower.TEMPEST},
	&"magic_lightning": {&"hold": &"magic_lightning_storm", &"front": &"magic_lightning_flash", &"down": &"magic_lightning_cage", &"back": &"magic_lightning_spear", &"plain": BoltPower.SKY_BLUE, &"strong": BoltPower.GOLD},
}
const GOLD := Color("ffd76a")
## A teleport strike hides the Captain for this long.
const GONE := 0.045

@export_group("Running")
@export var run_speed := 190.0
## How quickly the Captain reaches full speed.
@export var pickup := 2300.0
## How quickly the Captain stops.
@export var braking := 2800.0
## Ground covered by one full running cycle (two steps). Change it only if the feet slide.
@export var run_stride := 118.0
@export var walk_stride := 72.0
@export_group("Jumping")
@export var jump_speed := 560.0
@export var gravity := 1500.0
@export var double_jump_speed := 480.0
## Fastest slide down a wall.
@export var wall_slide_speed := 85.0
@export var wall_jump := Vector2(330, 540)
@export_group("Dodging")
@export var dash_speed := 440.0
@export var dash_time := 0.27
@export var slip_time := 0.34
@export_group("")

var facing := 1.0
var move: StringName = &""
var move_time := 0.0
var air_move: StringName = &""
## What the Captain is holding, from Weapons.LIST.
var weapon: Dictionary = Weapons.LIST[0]

## Everything about the current move: its entry in Moves or Weapons, with this weapon's strength added.
var _data: Dictionary = {}
var _combos: Dictionary = Moves.COMBOS
var _air_combos: Dictionary = Moves.AIR
var _landed := 0
var _landed_time := -10.0
var _next_storm := 0.0
var _power_used := false
var _first_hits: Array[Node] = []

## How long punch and kick have been held. Below zero means this press is used up.
var _held_for: Dictionary[StringName, float] = {&"punch": -1.0, &"kick": -1.0}
## Building up a charged punch: the strike it will become, and how long so far.
var _charge_move: StringName = &""
var _charge := 0.0
var _hold_facing := 1.0
var _way_kept: StringName = &"hold"
var _way_left := 0.0
## Time in the powering-up animation, and how strongly the scene reacts to it.
var _charge_pose := 0.0
## Size of the ball of light in his palm, 0 to 1.
var _grow := 0.0
## True while he charges or does the second power of a hold.
var _second := false
## Pressing punch again before this moment of the current move switches to its second power.
var _retap_until := 0.0
var _might := 0.0
## True after Skybreaker until the enemy lands.
var _bouncing := false
## How many teleport strikes have been done in a row.
var _vanish_step := 0
var _blink: Dictionary = {}
## The bat of light for the home run. It goes from yellow to blue as he charges.
var _bat := {name = "Bat", kind = &"bat", colour = TEAL, power = &""}
## No room behind the enemy: this hit throws them back over his head, away from the wall.
var _cornered := false
## Moves marked "later" in moves.gd that the Captain has learned so far.
var _learned: Dictionary[StringName, bool] = {}
## Where the stick pointed when the queued button was pressed.
var _queued_stick := 0.0
## Which way the stick has been held, without letting go, since the last teleport. 0 once it moves.
var _kept := 0.0
var _queued_kept := 0.0
## Everyone the Daisy cutter dashed through, waiting for the clap.
var _cut: Array[Node2D] = []
var _wanted: Dictionary[StringName, bool] = {}
var _clock := 0.0
var _queued: StringName = &""
var _combo: StringName = &""
var _combo_route: StringName = &"quick"
var _combo_step := -1
var _last_end := -10.0
var _already_hit: Array[Node] = []
var _hit_times: PackedFloat32Array = []
var _hit_number := -1
var _leapt := false
var _glow: Node2D
## The swings showing this frame, worked out once and drawn in two layers.
var _arcs: Array[Dictionary] = []
## Where his eyes have just been. They leave light behind when he moves fast.
var _eye_trail := PackedVector2Array()
## Drawn over everyone: the storm of light fists and the ball of light.
var _front: Node2D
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
var _air_step := -1
var _can_double := false
var _chase_time := 0.0
## Which side the wall is on while sliding: -1, 0 or 1.
var _wall := 0.0
var _wall_lock := 0.0
var _land_time := 0.0
var _land_hard := false
var _jump_buffer := 0.0
var _coyote := 0.0
var _was_on_floor := true
var _spin_turn := 0.0
var _ghosts: Array[Dictionary] = []
var _ghost_wait := 0.0

@onready var _outline: Color = $Stickman.outline
@onready var figure: Stickman = $Stickman


func _ready() -> void:
	# Bright arcs are added on top of the background light, behind the body.
	_glow = Node2D.new()
	var shine := CanvasItemMaterial.new()
	shine.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = shine
	_glow.draw.connect(_draw_swoosh)
	add_child(_glow)
	move_child(_glow, 0)
	_front = Node2D.new()
	_front.z_index = 30
	_front.draw.connect(_draw_front)
	add_child(_front)
	figure.play(&"idle_calm", 0.0)
	figure.advance(0.0)


## Put a weapon in the Captain's hands. Use an entry from Weapons.LIST.
func equip(next: Dictionary) -> void:
	_stop_charge()
	_end_move()
	_combo = &""
	weapon = next
	figure.weapon = next
	_combos = Weapons.combos(next.kind)
	_air_combos = Weapons.air_combos(next.kind)
	Effects.accent = next.colour if armed() else TEAL
	if armed():
		Effects.ring(global_position - Vector2(0, 32), 34.0, 0.3, next.colour)
		Effects.sound(&"slash")
	weapon_changed.emit(next)


## Call this when the story teaches the Captain a new move. False takes it away again.
func learn(key: StringName, known := true) -> void:
	_learned[key] = known


func knows(key: StringName) -> bool:
	return _learned.get(key, false) or not Moves.LIST[key].get("later", false)


## What he is swinging right now: his weapon, or the bat during a home run.
func _in_hand() -> Dictionary:
	return _bat if move == &"home_run" or _charge_move == &"home_run" else weapon


func armed() -> bool:
	return weapon.kind != &"none"


func _physics_process(delta: float) -> void:
	for action: StringName in [&"punch", &"kick", &"dodge", &"jump"]:
		if Input.is_action_just_pressed(action):
			_wanted[action] = true
			if _held_for.has(action):
				_held_for[action] = 0.0
	if Effects.hitstop > 0.0:
		return
	_clock += delta
	_tick_timers(delta)
	_read_buttons()
	_tick_holds(delta)
	if _dodge_time > 0.0:
		_tick_dodge(delta)
	elif move:
		_tick_move(delta)
	elif _charge_move:
		_tick_charge(delta)
	else:
		_run(delta)
	_jump(delta)
	if air_move:
		_tick_air_move(delta)
	# A little hang time at the top of a jump, and a quicker drop after it.
	var pull := 1.0
	if not is_on_floor() and not air_move and not move:
		pull = 0.72 if absf(velocity.y) < 90.0 else (1.18 if velocity.y > 0.0 else 1.0)
	if move:
		pull = _data.get("float", 1.0)
		if _data.has("bolts") and move_time > _hit_times[-1] + 0.06:
			# He comes down fast after the lightning.
			pull = 2.4
		if _data.has("ride") and move_time > _hit_times[-1] + 0.06:
			# And after he slams them down from the top of the tornado.
			pull = 2.4
	velocity.y += gravity * pull * delta
	move_and_slide()
	_check_wall()
	_check_landing()
	_animate(delta)
	_wanted.clear()
	queue_redraw()
	_gather_arcs()
	_follow_eyes()
	_glow.queue_redraw()
	_front.queue_redraw()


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
	if absf(_direction()) <= 0.3 or signf(_direction()) != _kept:
		_kept = 0.0
	_dodge_wait -= delta
	_land_time -= delta
	_flip_time -= delta
	_chase_time -= delta
	_wall_lock -= delta
	if (_bouncing or _vanish_step > 0) and not move and not _airborne_foe(400.0):
		_bouncing = false
		_vanish_step = 0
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
		if _wall_lock > 0.0 or _chase_time > 0.0:
			return
		# Letting go of the stick stops him in the air too, unless a move is carrying him.
		velocity.x = move_toward(velocity.x, target, (900.0 if go or move or air_move else 2200.0) * delta)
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
			_brake_time = 0.12
			Effects.kick_dust(global_position + Vector2(facing * 14.0, 0), facing, 4)
		velocity.x = move_toward(velocity.x, 0.0, braking * delta)


func _push_off(dust: int) -> void:
	_phase = PUSH_OFF
	_push = 1.0
	Effects.kick_dust(global_position - Vector2(facing * 12.0, 0), -facing, dust)


# ---------- jumping ----------

func _jump(delta: float) -> void:
	_coyote = 0.1 if is_on_floor() else _coyote - delta
	var can_leave: bool = not move or _data.get("leap", 0) > 0
	if _jump_buffer > 0.0 and _dodge_time <= 0.0 and _special_jump():
		_jump_buffer = 0.0
	elif _jump_buffer > 0.0 and _coyote > 0.0 and can_leave and _dodge_time <= 0.0:
		_end_move()
		velocity.y = -jump_speed
		_coyote = 0.0
		_jump_buffer = 0.0
		_air_used = false
		_can_double = true
		if absf(velocity.x) > 120.0:
			_flip_time = 0.46
		_ghost(JUMP_GHOST, 0.32, 0.15)
		Effects.sound(&"jump")
	if velocity.y < 0.0 and not is_on_floor() and not Input.is_action_pressed(&"jump") and not air_move and not move and _chase_time <= 0.0:
		velocity.y += gravity * delta * 0.9
	if _flip_time > 0.0:
		_ghost_trail(JUMP_GHOST, 0.28, 0.14)


## Jumps that start in the air, from a wall, or after launching an enemy.
func _special_jump() -> bool:
	if _landed_launch():
		# Follow the enemy up.
		var foe := _airborne_foe(200.0)
		if not foe:
			return false
		_end_move()
		facing = signf(foe.global_position.x - global_position.x) if foe.global_position.x != global_position.x else facing
		velocity = Vector2(clampf((foe.global_position.x - global_position.x - facing * 34.0) / 0.3, -400.0, 400.0), -jump_speed)
		_chase_time = 0.3
		_air_step = -1
		_can_double = true
	elif is_on_floor() or _coyote > 0.0 or move or air_move:
		return false
	elif _wall != 0.0:
		facing = -_wall
		velocity = Vector2(facing * wall_jump.x, -wall_jump.y)
		_wall_lock = 0.16
		_can_double = true
		Effects.kick_dust(global_position + Vector2(_wall * 9.0, -20), facing, 7)
		_wall = 0.0
	elif _can_double:
		_can_double = false
		velocity.y = -double_jump_speed
		Effects.ring(global_position, 30.0, 0.22, JUMP_GHOST, true)
	else:
		return false
	_air_used = false
	_flip_time = 0.4
	_ghost(JUMP_GHOST, 0.32, 0.15)
	Effects.sound(&"jump")
	return true


## True once a big upward hit has landed.
func _landed_launch() -> bool:
	return move != &"" and _data.get("up", 0) >= 450 and not _data.get("finisher", false) and _hit_number >= 0 and not _already_hit.is_empty()


func _check_wall() -> void:
	_wall = 0.0
	if is_on_floor() or move or air_move or _dodge_time > 0.0 or not is_on_wall() or _wall_lock > 0.0:
		return
	var side := -signf(get_wall_normal().x)
	if _direction() * side > 0.3 and velocity.y > -60.0:
		_wall = side
		facing = side
		_flip_time = 0.0
		_spin_turn = 0.0
		_air_used = false
		velocity.y = minf(velocity.y, wall_slide_speed)
		if randf() < 0.2:
			Effects.kick_dust(global_position + Vector2(side * 9.0, -8), -side, 1)


func _check_landing() -> void:
	var grounded := is_on_floor()
	if grounded and not _was_on_floor:
		_land_time = 0.22 if air_move else 0.12
		_land_hard = air_move != &""
		_flip_time = 0.0
		_air_used = false
		_air_step = -1
		_can_double = false
		Effects.dust(global_position)
		Effects.sound(&"land")
		if air_move == &"meteor":
			Effects.shake = 9.0
			Effects.ring(global_position - Vector2(0, 4), 90.0, 0.38, TEAL, true)
			Effects.ring(global_position - Vector2(0, 4), 58.0, 0.28, PURPLE, true)
			Effects.sound(&"heavy")
			for foe: Node2D in foes():
				var gap: Vector2 = foe.global_position - global_position
				if absf(gap.x) < 84.0 and gap.y > -40.0:
					_strike(foe, 24, (signf(gap.x) if gap.x else 1.0) * 175.0, 320.0, true, false)
		air_move = &""
	_was_on_floor = grounded


# ---------- dodging ----------

func _start_dodge() -> void:
	_stop_charge()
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


# ---------- holding a button ----------

func _tick_holds(delta: float) -> void:
	for button: StringName in _held_for:
		if _held_for[button] < 0.0:
			continue
		if not Input.is_action_pressed(button):
			_held_for[button] = -1.0
			continue
		_held_for[button] += delta
		if move == &"flying_bicycle" and button == &"kick" and _held_for[button] > LONG_HOLD:
			# Still holding: he drops out of the bicycle kick to charge.
			_end_move()
			velocity = Vector2(0, 520)
		if _held_for[button] < HOLD_TIME or _charge_move or _dodge_time > 0.0 or air_move or not is_on_floor():
			continue
		# The first quick strike of this press finishes before the big one starts.
		if move and (_queued or move_time < figure.marker(move, &"hit_end")):
			continue
		_held_for[button] = -1.0
		_end_move()
		_combo = &""
		if armed() and button == &"kick" and _held_way() == &"hold":
			_start_move(&"crescent_moon", false)
		else:
			_start_charge(_held_special(button))


## Which special the stick asks for while punch or kick is held.
func _held_special(button: StringName) -> StringName:
	var way := _held_way()
	if button == &"kick":
		return {&"back": &"rain_typhoon", &"front": &"dragon_kick", &"down": &"hailstorm", &"hold": &"golden_goal"}[way]
	if armed():
		var power := Weapons.power_of(weapon.kind, way)
		if not power:
			power = &"skybreaker" if way == &"down" else _combos[&"punch"].quick[-1]
		return power
	return {&"back": &"home_run", &"front": &"cloudburst", &"down": &"skybreaker", &"hold": &"daisy_cutter"}[way]


func _held_way() -> StringName:
	if _away_foe():
		return &"back"
	# With no enemy standing, away means behind him as he was when the charge began.
	var stick := _direction()
	if _charge_move and absf(stick) > 0.3 and stick * _hold_facing < 0.0 and not _nearest_foe(global_position.x, ANYWHERE):
		return &"back"
	if _aim() == "_front":
		return &"front"
	return &"down" if Input.is_action_pressed(&"down") else &"hold"


## The button that charges a move.
func _button_of(key: StringName) -> StringName:
	return Weapons.find(key).get("button", &"punch")


func _start_charge(key: StringName) -> void:
	_held_for[_button_of(key)] = -1.0
	_dodge_time = 0.0
	_combo = &""
	_charge = 0.0
	_charge_move = key
	_hold_facing = facing
	_way_left = 0.0
	_charge_pose = 0.0
	_second = false
	figure.play(Weapons.find(key).get("charge", key), 0.12, true)


## The second power of a hold. The palm has to be learned first.
static func second_of(key: StringName, palm: bool) -> StringName:
	var next: StringName = Moves.SECOND.get(key, &"")
	return &"charged_punch" if next == &"giant_palm" and not palm else next


## A quick press right after letting go: keep the energy, change the power.
func _retap() -> void:
	var kept := _charge
	var next := second_of(move, knows(&"giant_palm"))
	_end_move()
	_start_charge(next)
	_second = true
	_charge = kept
	# Join the new pose halfway, so it is there at once.
	_charge_pose = 0.5
	velocity.x = 0.0
	Effects.sound(&"spark")
	Effects.power_burst(global_position, PowerUp.colour_at(0.0, true))
	_ghost(PowerUp.colour_at(0.0, true), 0.8, 0.3)
	_might = 1.4


## Another tap while a weapon power is still going makes it bigger. True if it did.
func _again() -> bool:
	if not Weapons.AGAIN.has(move) or _data.has("again") or not _data.has("power"):
		return false
	var more := Weapons.AGAIN[move]
	if move_time < more.from or move_time > more.until:
		return false
	Effects.sound(&"spark")
	Effects.power_burst(global_position, PowerUp.colour_at(0.0, true))
	var extra: Dictionary = {again = true, name = more.name}.merged(more.get("extra", {}))
	if not more.has("move"):
		_data.merge(extra, true)
		move_started.emit(more.name)
		return true
	var power: float = _data.power
	extra.power = power
	if more.move == move:
		extra.merge({damage = _data.damage * 1.25, push = _data.push})
		if _data.has("small"):
			extra.small = _data.small
	else:
		extra.damage = Weapons.MOVES[more.move].damage * weapon.damage * (1.0 + 1.2 * power)
	_end_move()
	_start_move(more.move, false, move != &"thunderclap" and more.move != &"thunderclap", extra)
	return true


## Punch while holding down, and what can follow a launch. "launched" means the last move just threw them up.
## Away and punch or kick teleports to them, toward and kick sends them flying with the roundhouse.
## Plain punch and kick carry on with the normal air combo.
func _special_attack(button: StringName, stick := _direction(), launched := false, kept := _kept) -> bool:
	var chain := _vanish_step > 0
	var foe := _airborne_foe(420.0 if _bouncing or chain else 150.0)
	if foe:
		var gap := foe.global_position.x - global_position.x
		var side := signf(gap) if absf(gap) > 4.0 else facing
		# He changes sides with every teleport, so once it has started any direction carries on.
		var away := absf(stick) > 0.3 if chain else stick * side < -0.3
		var follows: bool = _bouncing or chain or (not armed() and (launched or not is_on_floor()))
		# Every weapon can teleport. The roundhouse that ends it is bare hands, or a chain already going.
		var can_blink: bool = follows or launched or not is_on_floor()
		var toward := stick * side > 0.3
		if button == &"kick" and chain:
			# Letting go of the stick and pushing toward them ends the teleports with the roundhouse.
			away = away and (kept != 0.0 or not toward)
		if button == &"kick" and toward and not away and follows:
			facing = side
			_bouncing = false
			_air_used = true
			_combo = &""
			_start_move(&"send_off", false)
			return true
		if away and can_blink:
			_combo = &""
			_vanish(foe, button)
			_kept = signf(stick)
			return true
	if button == &"punch" and Input.is_action_pressed(&"down") and is_on_floor():
		var rise := Weapons.power_of(weapon.kind, &"down")
		_start_charge(rise if rise else &"skybreaker")
		return true
	return false


## Vanish here and appear ahead of the enemy, wherever the last hit sent them.
func _vanish(foe: Node2D, button := &"punch") -> void:
	_blink = Moves.VANISH[_vanish_step]
	var strike: StringName = _blink.kick if button == &"kick" else _blink.move
	_vanish_step += 1
	Effects.vanish(global_position - Vector2(0, 34))
	_ghost(TEAL, 0.75, 0.3)
	var side := signf(foe.velocity.x) if absf(foe.velocity.x) > 5.0 else facing
	_start_move(strike, false)
	_mark = foe
	facing = -side
	# No room between the enemy and a wall: come from the other side.
	var spot := _blink_spot()
	_cornered = _wall_between(foe.global_position, spot - Vector2(facing * 12.0, 0))
	if _cornered:
		facing = side
		spot = _blink_spot()
	global_position = spot
	velocity = Vector2.ZERO
	Effects.vanish(spot - Vector2(0, 34))


## Where to stand so the fist lands exactly when the enemy arrives.
func _blink_spot() -> Vector2:
	var hit := _hit_times[0]
	var meet: Vector2 = _mark.path_ahead(maxf(0.0, hit - move_time))
	if _wall_between(_mark.global_position, meet):
		meet.x = _mark.global_position.x
	return Vector2(meet.x - facing * _strike_distance(move, hit), minf(meet.y + float(_blink.level), -2.0))


func _wall_between(from: Vector2, to: Vector2) -> bool:
	var ray := PhysicsRayQueryParameters2D.create(Vector2(from.x, minf(from.y, -4.0)), Vector2(to.x, minf(from.y, -4.0)), 1)
	return not get_world_2d().direct_space_state.intersect_ray(ray).is_empty()


## What holding Punch does without a direction.
func _plain_hold() -> StringName:
	if not armed():
		return &"daisy_cutter"
	var power := Weapons.power_of(weapon.kind, &"hold")
	return power if power else _combos[&"punch"].quick[-1]


## These magics build while Magic is held. A tap is the plain one; a hold is picked by
## the stick, and held past the flash it is stronger still.
func _tick_held_magic(delta: float) -> void:
	var before := _charge
	_charge += delta
	velocity.x *= pow(0.75, delta * 60.0)
	var way := _held_way()
	if way == &"back":
		if _nearest_foe(global_position.x, ANYWHERE):
			_face_foe()
		else:
			facing = _hold_facing
	elif absf(_direction()) > 0.3:
		facing = signf(_direction())
	# Thumbs often leave the stick a moment before the button: the last way still counts.
	_way_left -= delta
	if way != &"hold":
		_way_kept = way
		_way_left = WAY_MEMORY
	elif _way_left > 0.0:
		way = _way_kept
	if before < FULL_CHARGE and _charge >= FULL_CHARGE:
		Effects.sound(&"spark")
		Effects.power_burst(global_position, HELD_MAGIC[_charge_move].strong[1])
		_might = 1.6
	if not is_on_floor() or _jump_buffer > 0.0 or _wanted.has(&"punch") or _wanted.has(&"kick"):
		_stop_charge()
	elif _charge > 0.1 and not Input.is_action_pressed(&"magic"):
		var key := _charge_move
		if _charge >= HOLD_TIME:
			key = HELD_MAGIC[key][way]
		var full := _charge >= FULL_CHARGE
		_stop_charge()
		_start_move(key, false, true, {strong = full})


func _tick_charge(delta: float) -> void:
	if HELD_MAGIC.has(_charge_move):
		_tick_held_magic(delta)
		return
	var before := _charge
	_charge += delta
	velocity.x *= pow(0.75, delta * 60.0)
	# The direction can come a little late: it still picks the move until the button is let go.
	var button := _button_of(_charge_move)
	var plain: StringName = &"golden_goal" if button == &"kick" else _plain_hold()
	var wanted := _held_special(button)
	if not _second and wanted != plain and wanted != _charge_move and not (armed() and button == &"kick"):
		_charge_move = wanted
		_charge_pose = 0.0
		figure.play(Weapons.find(_charge_move).get("charge", _charge_move), 0.12, true)
	if Weapons.find(_charge_move).has("eyes"):
		# The stick points away, but his eyes stay on the enemy.
		_bat.colour = PowerUp.colour_at(_charge / FULL_CHARGE, _second)
		var foe := _nearest_foe(global_position.x, 420.0)
		if foe and absf(foe.global_position.x - global_position.x) > 3.0:
			facing = signf(foe.global_position.x - global_position.x)
	elif _away_foe():
		_face_foe()
	elif _held_way() == &"back":
		facing = _hold_facing
	elif absf(_direction()) > 0.3:
		facing = signf(_direction())
	var room: float = Weapons.find(_charge_move).get("room", 0.0)
	var close := _nearest_foe(global_position.x + facing * room / 2.0, room / 2.0) if room > 0.0 else null
	if close:
		velocity.x = -facing * 130.0
	if before < FULL_CHARGE and _charge >= FULL_CHARGE:
		Effects.sound(&"spark")
		Effects.power_burst(global_position, PowerUp.colour_at(1.0, _second))
		_might = 1.6
	if not is_on_floor() or _jump_buffer > 0.0 or _wanted.has(&"punch" if button == &"kick" else &"kick"):
		_stop_charge()
	elif _charge > 0.1 and (not _second or _charge_pose > 0.6) and not Input.is_action_pressed(button):
		_release_charge()


## The longer it was held, the harder it hits.
func _release_charge() -> void:
	var key := _charge_move
	var power := minf(1.0, _charge / FULL_CHARGE)
	_stop_charge()
	for longer: Array in Moves.LONGER.get(key, []):
		if power >= longer[0]:
			key = longer[1]
			break
	var data := Weapons.find(key)
	var damage: float = data.damage * (weapon.damage if Weapons.MOVES.has(key) else 1.0) * (1.0 + 1.2 * power)
	var extra := {damage = damage, push = data.push * (1.0 + 0.6 * power), power = power, second = _second}
	if data.has("charge") and Weapons.MOVES.has(key):
		if data.has("small"):
			extra.small = {damage = data.small.damage * (1.0 + 1.2 * power) * weapon.damage}
		if data.has("giant"):
			extra.merge({giant = data.giant * (0.75 + 0.35 * power), reach = data.reach * (0.8 + 0.25 * power)})
		if data.has("storm"):
			extra.merge({reach = data.reach + 40.0 * power, rear = data.rear + 40.0 * power})
	elif Weapons.MOVES.has(key):
		extra.name = "Charged " + data.name
		extra.blast = true
	elif key == &"skybreaker":
		extra.merge({up = data.up + 70.0 * power, leap = data.leap + 50.0 * power})
	elif key == &"charged_punch" and power >= 1.0:
		extra.merge({finisher = true, name = "Full charged punch"})
	elif key == &"cloudburst":
		extra.small = {damage = data.small.damage * (1.0 + 1.2 * power)}
		if power < 1.0:
			# Not enough power for the sky: across the room it is.
			extra.merge({sky = false, hurls = true, up = 160.0})
	elif key == &"ground_bomb":
		extra.merge({reach = data.reach + 80.0 * power, rear = data.rear + 80.0 * power})
	if data.has("glow") and data.has("small"):
		extra.small = {damage = data.small.damage * (1.0 + 1.2 * power)}
	if data.has("wind"):
		extra.merge({reach = data.reach + 40.0 * power, rear = data.rear + 40.0 * power})
	# Pushing away: he keeps facing them instead of turning round with the stick.
	var away := _held_way() == &"back" or _away_foe() != null
	if away:
		_face_foe()
	_start_move(key, false, away or data.has("eyes"), extra)
	if not _second and Moves.SECOND.has(key):
		_retap_until = _hit_times[0] - 0.035


func _stop_charge() -> void:
	_charge_move = &""


# ---------- combos ----------

func _attack(button: StringName) -> void:
	if move and move_time < _retap_until and button == _button_of(move):
		_retap()
	elif button == &"punch" and _again():
		return
	elif move:
		_queued = button
		_queued_stick = _direction()
		_queued_kept = _kept
	elif air_move:
		return
	elif _special_attack(button):
		return
	elif not is_on_floor():
		_attack_in_air(button)
	elif _dodge_time > 0.0:
		if _dodge_time < 0.2:
			_dodge_time = 0.0
			velocity.x = facing * 140.0
			_next_move(button, 0.0, true)
	else:
		_next_move(button, _clock - _last_end)


## The button that was pressed during a move plays now.
func _follow_up(button: StringName, after: StringName, launched: bool) -> void:
	if _special_attack(button, _queued_stick, launched, _queued_kept):
		return
	var was_air: bool = _data.get("air", false) or after == &"wall_kick"
	# Weapon combos stay on the ground until their big ending. Jump still follows the enemy up.
	var stays: bool = armed() and (button == &"punch" or _combo in [&"mix", &"mix_kick"]) and _combo != &"" and _combo_step + 1 < _combos[_combo][_combo_route].size()
	if launched and _airborne_foe() and not stays:
		_air_step = -1
		_attack_in_air(button)
	elif is_on_floor() or not was_air:
		_next_move(button, 0.0)
	else:
		_attack_in_air(button)


func _attack_in_air(button: StringName) -> void:
	if _wall != 0.0 and button == &"kick":
		facing = -_wall
		_wall = 0.0
		_air_used = true
		_combo = &""
		Effects.kick_dust(global_position + Vector2(-facing * 9.0, -20), facing, 8)
		_start_move(&"wall_kick", false)
		return
	if _airborne_foe() and _air_step < _air_combos[button].size() - 1:
		_air_step += 1
		_combo = &""
		var key: StringName = _air_combos[button][_air_step]
		var extra := {}
		if Weapons.MOVES.has(key):
			extra = Weapons.AIR_END if _air_step == _air_combos[button].size() - 1 else Weapons.IN_AIR
		_start_move(key, false, false, extra)
		return
	if _air_used:
		return
	if armed() and button == &"punch":
		_air_used = true
		_combo = &""
		velocity.y = maxf(velocity.y, 60.0)
		_start_move(Weapons.STYLES[weapon.kind].air, false)
	elif button == &"kick" and velocity.y < 60.0:
		_air_used = true
		_combo = &""
		_start_move(&"bicycle_kick", false)
	else:
		_start_air_move(button)


## An enemy in the air, close enough to follow.
func _airborne_foe(within := 150.0) -> Node2D:
	var best: Node2D = null
	for foe: Node2D in foes():
		var gap := foe.global_position.distance_to(global_position)
		if foe.is_airborne() and gap < within:
			within = gap
			best = foe
	return best


## "_front" when the stick points at an enemy, "_back" when it points away from one.
func _aim() -> String:
	if absf(_direction()) <= 0.3:
		return ""
	return "_back" if _away_foe() else "_front"


## The enemy the stick is pushing away from, at any distance, or null. Away from them is
## always the back move: he used to turn round and attack the empty side instead.
func _away_foe() -> Node2D:
	var stick := _direction()
	if absf(stick) <= 0.3:
		return null
	var foe := _nearest_foe(global_position.x, ANYWHERE)
	if not foe:
		return null
	var gap := foe.global_position.x - global_position.x
	# Right on top of each other, the way he faces decides.
	var side := signf(gap) if absf(gap) > 24.0 else facing
	return foe if stick * side < 0.0 else null


## Turns him to the enemy, if there is one.
func _face_foe() -> void:
	var foe := _nearest_foe(global_position.x, ANYWHERE)
	if foe and absf(foe.global_position.x - global_position.x) > 24.0:
		facing = signf(foe.global_position.x - global_position.x)


func _next_move(button: StringName, pause: float, from_dodge := false) -> void:
	var aim := _aim()
	var going := _combo != &"" and _combo_step >= 0
	if aim == "_front" and going and pause < 0.75 and _combo.ends_with("_back") and _direction() * facing < 0.0:
		# A long weapon can push the enemy far off. Holding away still means the back combo.
		aim = "_back"
	var combo := StringName(button + aim)
	var route: StringName = &"quick"
	var step := 0
	if from_dodge and armed():
		# A dash opens the front combo, a dodge on the spot opens the back combo.
		combo = StringName(button + ("_front" if _dodge_kind == &"dash" else "_back"))
	elif from_dodge:
		combo = &"mix"
		step = 2
	elif going and _combo in [&"mix", &"mix_kick"] and pause < 0.75:
		combo = _combo
		step = _combo_step + 1
		route = _combo_route
		if step == 2 and armed():
			route = &"slow" if pause > 0.16 else &"quick"
	elif going and pause < 0.75:
		step = _combo_step + 1
		route = _combo_route
		var same := _combo.begins_with(button)
		if same and not aim:
			# Let go of the stick and the combo you started carries on.
			combo = _combo
		elif not same and not aim and _combo_step == 0 and _combo == &"punch":
			combo = &"mix"
		elif not same and not aim and _combo_step == 0 and _combo == &"kick":
			combo = &"mix_kick"
		if step == 2:
			route = &"slow" if pause > 0.16 else &"quick"
	if step >= _combos[combo][route].size():
		combo = StringName(button + aim)
		route = &"quick"
		step = 0
	_combo = combo
	_combo_route = route
	_combo_step = step
	var key: StringName = _combos[combo][route][step]
	var extra := {}
	if Weapons.MOVES.has(key) and step + 1 < _combos[combo][route].size():
		# Keep the enemy close enough for the next strike.
		extra = {push = clampf(Weapons.MOVES[key].push, -120.0, 150.0)}
	_start_move(key, from_dodge, aim == "_back", extra)


func _start_move(next: StringName, from_dodge: bool, behind := false, extra := {}) -> void:
	_stop_charge()
	_retap_until = 0.0
	move = next
	move_time = 0.0
	_queued = &""
	_flip_time = 0.0
	_already_hit.clear()
	_hit_number = -1
	_leapt = false
	_hit_times = _find_hits(move)
	_data = Weapons.find(move).duplicate()
	if not _data.has("blink"):
		_vanish_step = 0
	if Weapons.MOVES.has(move):
		_data.damage *= weapon.damage
		_data.reach += maxf(0.0, weapon.reach - 7.0) + (13.0 if weapon.power == &"edge" and move == &"pass_cut" else 0.0)
	if extra.has("small") and _data.has("small"):
		extra = extra.merged({small = _data.small.merged(extra.small, true)}, true)
	_data.merge(extra, true)
	_power_used = false
	_first_hits.clear()
	_cut.clear()
	var data := _data
	var stick := _direction()
	var chased: Node2D = _airborne_foe() if data.get("air", false) else null
	if chased:
		facing = signf(chased.global_position.x - global_position.x) if absf(chased.global_position.x - global_position.x) > 3.0 else facing
	elif move == &"wall_kick":
		pass
	elif absf(stick) > 0.3 and not behind:
		facing = signf(stick)
	else:
		var near := _nearest_foe(global_position.x, ANYWHERE if behind else 145.0)
		if near and near.global_position.x != global_position.x:
			facing = signf(near.global_position.x - global_position.x)
	_mark = _nearest_foe(global_position.x + facing * 50.0, maxf(72.0, _data.reach - 20.0))
	if _mark and (_mark.global_position.x - global_position.x) * facing < 4.0:
		_mark = null
	if chased:
		_mark = chased
	if data.has("seek"):
		var ahead := _nearest_foe(global_position.x + facing * float(data.seek) / 2.0, float(data.seek) / 2.0)
		_mark = ahead if ahead else _mark
	if data.has("past"):
		# Just far enough to end up behind the nearest enemy.
		var target := _nearest_foe(global_position.x + facing * float(data.past) / 2.0, float(data.past) / 2.0)
		var far := absf(target.global_position.x - global_position.x) + 85.0 if target else 210.0
		_data.through = minf(far, float(data.past)) / DASH_TIME
	if data.has("through") or data.has("storm") or data.has("gale") or data.has("twister") or data.has("palm") or data.has("bomb") or data.has("boot") or data.has("wind") or data.has("saws") or data.has("special"):
		_mark = null
	if data.get("heavy", false) or from_dodge:
		_ghost(TEAL, 0.42, 0.18)
	if data.has("giant"):
		GiantFan.grow(self, data.giant)
	if data.has("wind"):
		Effects.tornado(self, _hit_times[-1] + 0.1, 1.0 + 0.35 * float(data.get("power", 0.0)), false)
	figure.play(move, figure.marker(move, &"windup"), true)
	Effects.sound(&"whoosh")
	move_started.emit(data.name)


func _tick_move(delta: float) -> void:
	var data := _data
	var hit := _hit_times[0]
	var last_hit := _hit_times[-1]
	var hit_end := figure.marker(move, &"hit_end")
	var link := figure.marker(move, &"link")
	move_time += delta
	var striking := move_time >= hit - 0.04 and move_time < hit_end
	velocity.x = facing * float(data.step) if striking else velocity.x * pow(0.8, delta * 60.0)
	if data.has("through"):
		var dashing := move_time > hit - 0.03 and move_time < hit + (DASH_TIME - 0.03 if data.has("past") else 0.24)
		velocity.x = facing * float(data.through) if dashing else velocity.x * pow(0.7, delta * 60.0)
		if dashing:
			_ghost_trail(Electric.BLUE if data.has("past") else GOLD, 0.5, 0.22)
			if data.has("past"):
				Effects.zap(global_position - Vector2(facing * 20.0, randf_range(20, 50)), -facing)
			Effects.petals(global_position - Vector2(facing * 8.0, randf_range(8, 52)), -facing)
	if data.get("flies", false) and not _mark and striking:
		_mark = _nearest_foe(global_position.x + facing * 45.0, 45.0)
	if is_instance_valid(_mark) and move_time <= hit_end:
		# Step to exactly the right distance for this strike.
		var next := _next_hit()
		var gap: float = (_mark.global_position.x - global_position.x) * facing - _strike_distance(move, next)
		velocity.x = 0.0 if move_time < float(data.get("wait", 0.0)) else facing * clampf(gap / maxf(0.03, next - move_time), -130.0, float(data.get("rush", 460.0)))
	if data.has("blink"):
		velocity = Vector2(0, minf(velocity.y, 40.0))
		if is_instance_valid(_mark) and _hit_number < 0:
			global_position = _blink_spot()
			velocity = Vector2.ZERO
	elif data.get("air", false):
		if is_instance_valid(_mark) and move_time <= last_hit:
			# Fly level with the enemy.
			velocity.y = clampf((_mark.global_position.y + 6.0 - global_position.y) / maxf(0.03, _next_hit() - move_time), -900.0, 900.0)
			velocity.x = clampf(velocity.x * 1.6, -760.0, 760.0)
		elif data.has("dive"):
			velocity.y = maxf(velocity.y, float(data.dive))
		elif velocity.y < -60.0 or velocity.y > 200.0:
			velocity.y = -40.0
	elif Weapons.MOVES.has(move) and is_instance_valid(_mark) and _mark.is_airborne() and move_time <= last_hit:
		# Leap after an enemy who was thrown up, so the combo carries on in the air.
		var above := global_position.y - _mark.global_position.y
		if above > 40.0 or not is_on_floor():
			velocity.y = clampf((14.0 - above) / maxf(0.05, _next_hit() - move_time), -620.0, 500.0)
	if data.has("recoil") and move_time > last_hit + 0.1 and move_time < last_hit + 0.46:
		# Both feet push him off the enemy.
		velocity.x = -facing * float(data.recoil)
	var leap: float = data.get("leap", 0)
	var leap_at := figure.marker(move, &"leap") if figure.has_marker(move, &"leap") else hit - 0.04
	if leap > 0.0 and not _leapt and move_time >= leap_at:
		_leapt = true
		if is_on_floor():
			Effects.dust(global_position)
		velocity.y = -leap
	if data.has("ride") and move_time >= hit and move_time < last_hit + 0.05:
		_ride_up(last_hit)
	if data.has("vault"):
		_vault(hit, delta)
	if data.get("heavy", false) and striking:
		_ghost_trail(_colour_of(data.limb), 0.32, 0.13)
	_tick_hits(data, hit_end)
	var free := move_time >= link
	var run_out: bool = not _queued and is_on_floor() and move_time >= link + 0.04 and absf(_direction()) > 0.3
	var length := figure.length_of(move)
	if move_time >= length or (free and _queued) or run_out:
		var button := _queued
		var ended := move
		var launched: bool = data.get("launch", false) and not _already_hit.is_empty()
		_last_end = _clock + (length - move_time if run_out else 0.0)
		_end_move()
		if button:
			_follow_up(button, ended, launched)


func _next_hit() -> float:
	for t in _hit_times:
		if t >= move_time:
			return t
	return _hit_times[-1]


func _end_move() -> void:
	move = &""
	_queued = &""


## Moves can hit several times: markers "hit", "hit_2", "hit_3" and so on.
func _find_hits(key: StringName) -> PackedFloat32Array:
	var times := PackedFloat32Array([figure.marker(key, &"hit")])
	while figure.has_marker(key, StringName("hit_%d" % (times.size() + 1))):
		times.append(figure.marker(key, StringName("hit_%d" % (times.size() + 1))))
	return times


func _limb_of(key: StringName, number: int) -> StringName:
	var data := _data if key == move else Weapons.find(key)
	return data.limbs[clampi(number, 0, data.limbs.size() - 1)] if data.has("limbs") else data.limb


func _tick_hits(data: Dictionary, hit_end: float) -> void:
	var number := -1
	for i in _hit_times.size():
		if move_time >= _hit_times[i]:
			number = i
	if number < 0 or move_time > hit_end:
		return
	if number != _hit_number:
		_hit_number = number
		_already_hit.clear()
		if number > 0:
			Effects.sound(&"whoosh")
		if data.get("blast", false) and number == _hit_times.size() - 1:
			var power: float = data.get("power", 0.0)
			Effects.wave(global_position + Vector2(facing * 26.0, -38), facing, PowerUp.colour_at(power, _second), 18.0 + 28.0 * power)
			Effects.kick_dust(global_position, -facing, 4 + int(8.0 * power))
		if data.get("clap", false) and number == _hit_times.size() - 1:
			_clap(data)
		if data.has("sheathe") and number == 1:
			_sheathe(data)
		if data.has("fangs"):
			_fang_pictures(data, number)
		if data.has("cyclone") and number == 0:
			BladeCyclone.spin(self, _hit_times[-1] - _hit_times[0] + 0.3)
			Effects.sound(&"heavy")
		if data.has("special"):
			WeaponPower.begin(self, data)
		if data.has("gust") or data.has("magma"):
			_style_pictures(data, number)
		if data.has("saws"):
			SawMoons.throw(self, global_position + Vector2(facing * 26.0, -38), data)
			Effects.sound(&"heavy")
			Effects.shake = maxf(Effects.shake, 8.0)
			Effects.kick_dust(global_position, -facing, 10)
		if data.has("bolts") and number == 1:
			_call_bolts(data)
		if data.has("storm"):
			_storm_pictures(data, number)
		if data.has("giant"):
			Effects.sound(&"heavy")
			Effects.shake = maxf(Effects.shake, 10.0)
			for i in 3:
				Effects.kick_dust(global_position + Vector2(facing * 30.0 * i, 0), facing, 8)
			for i in (30 if weapon.kind == &"fans" else 0):
				Effects.blossom(global_position + Vector2(facing * randf_range(10, 130), randf_range(-110, -5)), facing)
		if data.has("ride") and number == _hit_times.size() - 1:
			for side: float in [-1.0, 1.0]:
				Effects.kick_dust(Effects.ground_under(global_position), side * 2.0, 14)
			for i in 24:
				Effects.blossom(global_position + Vector2(randf_range(-40, 60), randf_range(-60, 20)), randf_range(-1, 1))
		if data.has("ride") and not data.has("cyclone") and number == 0:
			Effects.tornado(self, _hit_times[-1] - _hit_times[0] + 0.15, 1.35 + 0.35 * float(data.power))
			Effects.sound(&"heavy")
		if data.has("gale"):
			GreatGale.blow(self, data)
			Effects.sound(&"heavy")
			Effects.shake = maxf(Effects.shake, 12.0)
		if data.has("twister"):
			Twister.send(self, global_position + Vector2(facing * 34.0, 0), data)
			Effects.sound(&"heavy")
			Effects.kick_dust(global_position, -facing, 12)
		if data.has("palm"):
			PalmBlast.fire(self, global_position + Vector2(facing * 34.0, -42), data)
			Effects.shake = maxf(Effects.shake, 10.0)
			Effects.sound(&"heavy")
			Effects.ring(global_position + Vector2(facing * 26.0, -42), 60.0, 0.3, PowerUp.colour_at(data.power, _second))
			Effects.kick_dust(global_position, -facing, 12)
		if data.has("bomb"):
			BombBlast.burst(self, global_position + Vector2(facing * 12.0, 0), float(data.reach), PowerUp.colour_at(data.power, _second))
			Effects.quake(global_position + Vector2(facing * 12.0, 0))
			Effects.slam(global_position + Vector2(facing * 12.0, 0))
			Effects.shake = maxf(Effects.shake, 12.0 + 8.0 * float(data.power))
			for side: float in [-1.0, 1.0]:
				Effects.kick_dust(global_position, side * 2.0, 12)
		if data.has("glow"):
			_kick_pictures(data, number)
		if data.get("moon", false) and number == _hit_times.size() - 1:
			Effects.moon(global_position + Vector2(facing * 14.0, -44), facing)
	if data.has("special") or data.has("saws") or data.has("palm") or data.has("boot") or data.has("gale") or data.has("twister") or ((data.has("sheathe") or data.has("bolts")) and number == 1) or (data.get("clap", false) and number == _hit_times.size() - 1):
		return
	if number < _hit_times.size() - 1:
		data = data.merged(data.small, true)
		if data.has("ups"):
			data.up = data.ups[number]
	_strike_foes(data)
	if data.has("pillar"):
		_call_pillar()


## How far to stand from the enemy so the fist or foot touches the front of their body
## and the Captain's head stays clear of theirs.
func _strike_distance(key: StringName, hit: float) -> float:
	var pose := figure.pose_at(key, hit)
	var j := Stickman.solve(pose)
	var way := -1.0 if pose[&"turn"] < 0.0 else 1.0
	var number := maxi(0, _hit_times.find(hit))
	var touch := _touch(j, _limb_of(key, number)).x * way + BODY_FRONT
	return clampf(maxf(touch, j.head.x * way + HEAD_ROOM), 31.0, float(_data.reach) + 6.0)


## The spot on a fist, foot or weapon that should meet the enemy.
func _touch(j: Dictionary[StringName, Vector2], limb: StringName) -> Vector2:
	if not limb.begins_with("blade"):
		return j[limb]
	var back := limb == &"blade_b"
	var far := 0.95 if _in_hand().kind in [&"rope", &"sickle"] and not back else 0.68
	return WeaponArt.base(j, _in_hand().kind, back).lerp(WeaponArt.tip(j, _in_hand().kind, back), far)


func _colour_of(limb: StringName) -> Color:
	if limb.begins_with("blade"):
		return _in_hand().colour
	return TEAL if limb.begins_with("hand") else PURPLE


## Where the fist or foot lands, kept on the front of the enemy it is hitting.
func _contact_point(foe: Node2D) -> Vector2:
	var limb: StringName = _limb_of(move, _hit_number) if move else (&"ankle_f" if air_move == &"meteor" else &"hand_f")
	var pose := figure.pose_at(move, _hit_times[maxi(0, _hit_number)]) if move else figure.read_pose()
	var at := global_position + figure.figure_transform(pose[&"turn"]) * _touch(Stickman.solve(pose), limb)
	var away := signf(foe.global_position.x - global_position.x)
	var front := foe.global_position.x - away * BODY_FRONT
	return Vector2(clampf(at.x, front - 6.0, front + 6.0), clampf(at.y, foe.global_position.y - 64.0, foe.global_position.y - 4.0))


func _strike_foes(data: Dictionary) -> void:
	for foe: Node2D in foes():
		if foe in _already_hit or (foe.is_down() and not data.get("hits_down", false)):
			continue
		var gap: Vector2 = foe.global_position - global_position
		var forward: float = gap.x * facing
		var high: float = data.get("high", 70.0 if data.get("up", 0) else 46.0)
		if forward < -float(data.get("rear", 10.0)) or forward > data.reach + 10.0 or absf(gap.y) > high:
			continue
		if data.get("single", false) and is_instance_valid(_mark) and foe != _mark:
			continue
		_already_hit.append(foe)
		var away := signf(gap.x) if absf(gap.x) > 8.0 else facing
		var damage: float = data.damage
		var push: float = data.push
		var tip: bool = data.get("tip", false) and forward >= data.reach * 0.67
		if tip:
			damage *= 1.3
			push *= 1.3
		if weapon.power == &"rhythm" and data.limb.begins_with("blade") and _landed >= 8:
			damage *= 1.2
		if weapon.power == &"cross" and data.limb.begins_with("blade") and foe in _first_hits:
			damage *= 1.36
			# Once per move is enough to read it.
			if not _data.has("bitten"):
				_data.bitten = true
				Effects.number(foe.global_position - Vector2(0, 90), "TWIN BITE", weapon.colour)
		if data.has("wind") and push < 0.0 and absf(gap.x) < 46.0:
			# Close enough: the wind only holds them there.
			push = 0.0
		if data.get("pull", false) and forward > 47.0:
			push = -push
		var slam: float = data.get("slam", 0.0)
		var up: float = data.get("up", 0)
		_strike(foe, roundi(damage), away * push, -slam if slam > 0.0 else up, data.get("heavy", false), data.get("knock", false), data.get("finisher", false), data.get("head", false), away)
		if (data.has("fists") or data.has("glow")) and not data.get("heavy", false):
			foe.flash_briefly()
		if data.get("bounces", false):
			_bouncing = true
			_air_step = -1
			_air_used = false
		if data.has("blink"):
			_air_used = false
			_air_step = -1
			if _vanish_step >= Moves.VANISH.size():
				_bouncing = false
				_vanish_step = 0
			else:
				var send: Vector2 = _blink.send
				if send.y == 0.0:
					send.y = clampf((-100.0 - foe.global_position.y) * 2.2, -260.0, 120.0)
				foe.fling(Vector2(send.x * facing * (-1.0 if _cornered else 1.0), send.y))
				Effects.ring(_contact_point(foe), 46.0, 0.22, TEAL)
		if data.get("sky", false):
			Effects.sound(&"crack")
			foe.to_the_sky(away, "HOME RUN!" if move == &"home_run" else data.get("cheer", "OUT OF SIGHT!"), data.has("rebound"))
		if data.get("hurls", false):
			foe.hurl()
		if data.has("through"):
			_cut.append(foe)
			if data.has("sheathe"):
				foe.stun(1.4)
				foe.electrify(1.4)
			else:
				foe.twirl(1.4)
		if data.has("bolts") or (data.has("ride") and not foe in _cut):
			_cut.append(foe)
		if data.limb.begins_with("blade"):
			if tip:
				Effects.number(foe.global_position - Vector2(0, 90), "TIP HIT", weapon.colour)
			_weapon_power(foe, away, data.get("heavy", false))
			_first_hits.append(foe)


## Hands together: everyone the dash went through goes off like a firework.
func _clap(data: Dictionary) -> void:
	var power: float = data.get("power", 0.0)
	Effects.ring(global_position + Vector2(facing * 14.0, -42), 34.0, 0.25, GOLD)
	Effects.sound(&"slash")
	for foe in _cut:
		if is_instance_valid(foe) and foe.is_inside_tree():
			var away := signf(foe.global_position.x - global_position.x)
			Effects.firework(foe.global_position - Vector2(0, 34), power)
			_strike(foe, roundi(data.damage), away * float(data.push), data.up, true, true, true, false, away)


## The sword clicks shut, and every cut lands at once.
func _sheathe(data: Dictionary) -> void:
	Effects.ring(global_position + Vector2(facing * 4.0, -30), 26.0, 0.2, Color.WHITE)
	Effects.sound(&"spark")
	for foe in _cut:
		if is_instance_valid(foe) and foe.is_inside_tree():
			var away := signf(foe.global_position.x - global_position.x)
			var chest := foe.global_position - Vector2(0, 34)
			if data.has("crossed"):
				var big := 85.0 + 40.0 * float(data.power)
				for angle: float in [PI / 4.0, -PI / 4.0]:
					BladeCut.slash(self, chest, angle, big, 11.0, 0.55)
				Effects.ring(chest, 90.0, 0.35, Shine.of(weapon)[1])
				Effects.shake = maxf(Effects.shake, 16.0)
			else:
				SwordStorm.flash(self, chest, 8 + int(6.0 * float(data.power)), 74.0, 0.22, Electric.BLUE)
				Effects.discharge(chest)
				Effects.lightning(chest - Vector2(0, 260), chest + Vector2(0, 30), Electric.BLUE)
			foe.electrify(1.0)
			_strike(foe, roundi(data.damage), away * float(data.push), data.up, true, true, true, false, away)


## Lightning drives everyone he threw up back into the ground.
func _call_bolts(data: Dictionary) -> void:
	if data.has("dragon"):
		_call_dragon(data)
		return
	var hit_any := false
	for foe in _cut:
		if is_instance_valid(foe) and foe.is_inside_tree():
			hit_any = true
			_bolts_on(foe.global_position - Vector2(0, 34), data.power)
			foe.electrify(1.1)
			_strike(foe, roundi(data.damage), facing * float(data.push), -float(data.slam), true, false, true, false, facing)
	if not hit_any:
		_bolts_on(Effects.ground_under(global_position + Vector2(facing * 60.0, 0)), data.power)


## The sword is up, and the sky answers on top of whoever he cut.
func _call_pillar() -> void:
	var struck := false
	for foe in _cut:
		if is_instance_valid(foe) and foe.is_inside_tree():
			struck = true
			foe.electrify(1.4)
			ThunderPillar.strike(self, foe.global_position)
	if not struck:
		ThunderPillar.strike(self, global_position + Vector2(facing * 70.0, 0))


## Or a dragon comes up under the first one he threw into the air.
func _call_dragon(data: Dictionary) -> void:
	var at := global_position + Vector2(facing * 60.0, 0)
	for foe in _cut:
		if is_instance_valid(foe) and foe.is_inside_tree():
			at = foe.global_position
			break
	at = Effects.ground_under(at)
	Effects.lightning(at - Vector2(0, 300), at, Electric.BLUE)
	ThunderDragon.call_up(self, at, data)


func dragon_hit(foe: Node2D, data: Dictionary, way: float) -> void:
	foe.electrify(1.4)
	Effects.discharge(foe.global_position - Vector2(0, 34))
	_strike(foe, roundi(data.damage * 1.25), way * 200.0, 300.0, true, true, true, false, way)
	foe.to_the_sky(way, data.cheer)


func _bolts_on(at: Vector2, power: float) -> void:
	for i in 2 + int(2.0 * power):
		Effects.lightning(at + Vector2((i - 1.5) * 38.0, -270.0), at, Electric.BLUE)
	Effects.discharge(at)
	Effects.shake = maxf(Effects.shake, 12.0)


## Cuts of light fly round him while he spins, and the last one bursts out.
func _storm_pictures(data: Dictionary, number: int) -> void:
	var middle := global_position - Vector2(0, 36)
	if number < _hit_times.size() - 1:
		SwordStorm.flash(self, middle, 5, float(data.reach) * 0.95, 0.09, Electric.BLUE, true)
		return
	SwordStorm.flash(self, middle, 12, float(data.reach) * 1.25, 0.12, Electric.BLUE, true)
	Effects.discharge(middle)
	for side: float in [-1.0, 1.0]:
		var spot := Effects.ground_under(global_position + Vector2(side * float(data.reach) * 0.8, -10))
		Effects.lightning(spot - Vector2(0, 260), spot, Electric.BLUE)
		Effects.wave(global_position + Vector2(side * 30.0, -38), side, Electric.BLUE.lightened(0.3), 46.0)
	Effects.slam(global_position)


## Huge cuts appear round him, faster and faster, and a wolf of light bites down.
func _fang_pictures(data: Dictionary, number: int) -> void:
	var middle := global_position - Vector2(0, 36)
	var reach := float(data.reach)
	if number == _hit_times.size() - 4:
		_call_wolf(data)
	if number < _hit_times.size() - 1:
		for i in 2:
			var at := middle + Vector2(randf_range(-reach, reach) * 0.7, randf_range(-24, 20))
			BladeCut.slash(self, at, randf_range(-1.2, 1.2), reach * randf_range(0.6, 0.95), 5.5, 0.26)
		return
	Effects.slam(global_position)


## A spirit wolf opens its jaws round whoever he is cutting, and snaps them shut on the last hit.
func _call_wolf(data: Dictionary) -> void:
	var prey := global_position + Vector2(facing * 56.0, -36)
	for foe: Node2D in foes():
		var gap: Vector2 = foe.global_position - global_position
		if absf(gap.x) <= float(data.reach) + 10.0 and absf(gap.y) <= float(data.high):
			prey = foe.global_position - Vector2(0, 34)
			break
	WolfJaws.bite(self, prey)


## Wind curls off the staff; rock and fire burst where the maul lands.
func _style_pictures(data: Dictionary, number: int) -> void:
	var last := number == _hit_times.size() - 1
	if data.has("gust"):
		var size: float = float(data.gust) * (1.0 if last else 0.75)
		StyleBurst.gust(self, global_position + Vector2(facing * 40.0, -38), size)
		if last and size > 1.0:
			StyleBurst.gust(self, global_position + Vector2(-facing * 40.0, -30), size)
		return
	var size: float = float(data.magma) * (1.0 if last else 0.7)
	var ahead := 30.0 + number * 22.0
	StyleBurst.magma(self, global_position + Vector2(facing * ahead, 0), size)
	if data.has("rear") and float(data.rear) > 40.0:
		StyleBurst.magma(self, global_position - Vector2(facing * ahead, 0), size * 0.8)
	if size >= 1.2:
		Effects.quake(global_position + Vector2(facing * ahead, 0))
		Effects.shake = maxf(Effects.shake, 11.0)


## Pole vaults in a high arc and comes down on the nearest enemy ahead.
func _vault(start: float, delta: float) -> void:
	var s := (move_time - start) / StaffComet.FLIGHT
	if s < 0.0 or s >= 1.0:
		if s >= 1.0 and s < 1.6:
			velocity.x = 0.0
		return
	if not _data.has("from"):
		var prey := _nearest_foe(global_position.x + facing * 240.0, 250.0)
		var far := clampf((prey.global_position.x - global_position.x) * facing - 14.0, 20.0, 470.0) if prey else 220.0
		while far > 30.0 and _wall_between(global_position, global_position + Vector2(facing * (far + 24.0), 0)):
			far -= 12.0
		_data.from = global_position
		_data.to = Effects.ground_under(global_position + Vector2(facing * far, -20))
	var spot: Vector2 = (_data.from as Vector2).lerp(_data.to, s) - Vector2(0, sin(PI * s) * 165.0)
	velocity = (spot - global_position) / delta


## Up inside the tornado, with everyone he caught flying round him.
func _ride_up(last_hit: float) -> void:
	velocity.x = 0.0
	velocity.y = clampf((-RIDE_HEIGHT - global_position.y) * 7.0, -420.0, 420.0)
	if move_time >= last_hit:
		return
	for foe in _cut:
		if is_instance_valid(foe) and foe.is_inside_tree() and foe.is_airborne():
			# They end up in front of him for the last hit.
			var turn := (move_time - last_hit) * 15.0
			var spot := global_position + Vector2(facing * cos(turn) * 46.0, -4.0 + sin(turn) * 9.0)
			foe.velocity = ((spot - foe.global_position) * 16.0).limit_length(700.0)


## The tornado picked someone up, or lets them go.
func twister_hit(foe: Node2D, data: Dictionary, way: float, last: bool) -> void:
	var part: Dictionary = data if last else data.merged(data.small, true)
	_strike(foe, roundi(part.damage), way * float(part.push), part.up, last, true, last, false, way)
	if last:
		foe.into_the_wall(way, false)
		Effects.number(foe.global_position - Vector2(0, 100), data.cheer, Color("b9ffe6"))


## The giant hand reached someone.
func blast_hit(foe: Node2D, data: Dictionary, away: float) -> void:
	_strike(foe, roundi(data.damage), away * float(data.push), data.up, true, true, true, false, away)
	if data.get("sky", false):
		foe.to_the_sky(away, data.cheer)
	else:
		foe.hurl()


## The cord or the dart reached someone.
func rope_hit(foe: Node2D, damage: float, push: float, up: float, big: bool) -> void:
	_strike(foe, roundi(damage), push, up, big, false, big, false, signf(push) if push else facing)


## The shoe hits everyone on the way out and back. The way back throws them up.
func boot_hit(foe: Node2D, data: Dictionary, way: float, last: bool) -> void:
	var strong: bool = last and not foe.is_down()
	if foe.is_down() and not last:
		return
	_strike(foe, roundi(data.damage if last else data.small.damage), way * float(data.push), data.up if last else 0.0, strong, false, false, false, way if way else facing)


func foot() -> Vector2:
	return global_position + figure.figure_transform() * Stickman.solve(figure.read_pose()).ankle_f


## What a big kick sets off around it, at the moment of each hit.
func _kick_pictures(data: Dictionary, number: int) -> void:
	var last := number == _hit_times.size() - 1
	var power: float = data.get("power", 0.0)
	var colour := PowerUp.colour_at(power, _second)
	var prey: Node2D = _mark if is_instance_valid(_mark) else null
	if data.has("rebound"):
		Effects.ring(foot(), 60.0, 0.3, colour)
		Effects.kick_dust(global_position, -facing, 12)
	if data.has("stomps"):
		var at := global_position + Vector2(facing * 14.0, 0)
		BombBlast.burst(self, at, 60.0 + (40.0 + 30.0 * power if last else 8.0 * number), colour)
		Effects.slam(at)
		Effects.shake = maxf(Effects.shake, 14.0 if last else 7.0)
		if last:
			Effects.quake(at)
	if data.has("wind") and last:
		Effects.shake = maxf(Effects.shake, 10.0)
		for i in 3:
			Effects.ring(global_position - Vector2(0, 8 + 26 * i), float(data.reach) * 1.2, 0.35, colour, true)
		for side: float in [-1.0, 1.0]:
			Effects.gust(global_position + Vector2(side * 20.0, -36), side, colour)
			Effects.kick_dust(global_position, side * 2.0, 10)
	if data.has("goal") and last and prey:
		var far := 210.0
		while far > 70.0 and _wall_between(prey.global_position, prey.global_position + Vector2(facing * (far + 50.0), 0)):
			far -= 10.0
		var spot := prey.global_position + Vector2(facing * far, 0)
		GoalNet.put(self, Vector2(spot.x, Effects.ground_under(spot).y), facing, prey, colour)
	if data.has("boot"):
		var near := _nearest_foe(global_position.x + facing * 130.0, 130.0)
		# It spins right where the first touch pushes the nearest enemy.
		var far := clampf((near.global_position.x - foot().x) * facing + 26.0, 45.0, 250.0) if near else 180.0
		while far > 40.0 and _wall_between(global_position, global_position + Vector2(facing * (far + 30.0), 0)):
			far -= 10.0
		FlyingBoot.kick_off(self, foot(), far, data, colour)


## What the special weapons do when they land.
func _weapon_power(foe: Node2D, away: float, heavy: bool) -> void:
	var chest: Vector2 = foe.global_position - Vector2(0, 36)
	Effects.sound(&"slash")
	if heavy and not _power_used:
		if _data.get("blaze", false):
			_power_used = true
			Effects.blaze(global_position + Vector2(facing * 22.0, 0), facing)
		elif _data.get("quake", false) and weapon.power == &"frost":
			_power_used = true
			Effects.spikes(foe.global_position - Vector2(facing * 30.0, 0), facing, weapon.colour, true)
		elif _data.get("wave", false):
			_power_used = true
			Effects.wave(global_position + Vector2(facing * 20.0, -50), facing, weapon.colour, 40.0)
	if weapon.get("element", "") == "Lightning":
		foe.electrify(0.7)
		Effects.zap(chest, away)
		if heavy and not _power_used:
			Effects.discharge(chest)
			Effects.number(chest - Vector2(randf_range(-18, 18), 52), "6", Electric.BLUE.lightened(0.45))
	match weapon.power:
		&"storm":
			if _clock >= _next_storm:
				_next_storm = _clock + 2.0
				Effects.lightning(chest - Vector2(away * 30.0, 230), chest, Electric.BLUE)
				Effects.number(chest - Vector2(0, 40), "9", Electric.BLUE.lightened(0.45))
		&"copper":
			if _landed % 3 == 0:
				Effects.lightning(global_position - Vector2(0, 40), chest, Electric.BLUE)
				Effects.ring(chest, 60.0, 0.3, Electric.BLUE)
				Effects.number(chest - Vector2(0, 40), "6", weapon.colour)
		&"ember":
			foe.set_alight()
			if weapon.kind == &"machete":
				Effects.flames(chest)
		&"frost":
			foe.chill(0.085)
			Effects.ice_chips(chest, away, 3)
		&"glass":
			Effects.shards(chest, away, weapon.colour)
		&"chime":
			if move in [&"crescent_cut", &"cleave"] and not _power_used:
				_power_used = true
				Effects.wave(global_position + Vector2(facing * 26.0, -36), facing, weapon.colour, 30.0)
		&"breeze":
			Effects.gust(chest, away, WeaponArt.BREEZE)
			if heavy and not _power_used:
				_power_used = true
				Effects.wave(global_position + Vector2(facing * 20.0, -36), facing, WeaponArt.BREEZE, 22.0)
				if _data.get("finisher", false) and _hit_number >= _hit_times.size() - 1:
					foe.ride_wind(0.6, 0.6)
		&"gale":
			var storm: bool = move == &"typhoon" and _hit_number == _hit_times.size() - 1
			# His big fan powers bring their own wind.
			if (heavy or storm) and not _power_used and not (_data.has("giant") or _data.has("ride") or _data.has("pillar") or _data.has("fangs") or _data.has("crossed")):
				_power_used = true
				Effects.wave(global_position + Vector2(facing * 20.0, -36), facing, weapon.colour, 38.0)
				if not _data.has("slam"):
					foe.ride_wind(1.1)
		&"quake":
			Effects.pebbles(foe.global_position, 2)
			if heavy and not _power_used:
				_power_used = true
				Effects.spikes(foe.global_position - Vector2(facing * 34.0, 0), facing, Color("a07c55"), false)
				Effects.number(chest - Vector2(0, 40), "8", Color("e0b880"))


func _strike(foe: Node2D, damage: int, push: float, up: float, heavy: bool, knock: bool, finisher := false, head := false, away := 0.0) -> void:
	var total := roundi(damage * (1.0 + _flow * 0.0025))
	_flow = minf(100.0, _flow + (14.0 if heavy else 8.0))
	_flow_time = 4.2
	var point := _contact_point(foe)
	if finisher and foe.is_frozen():
		foe.shatter()
		total = roundi(total * 1.6)
	foe.take_hit(total, push, up, head, knock)
	var flurry: bool = move != &"" and _hit_times.size() > 3 and not finisher and not (_data.has("glow") and _hit_number == _hit_times.size() - 1)
	Effects.hit(self, foe, total, away if away else signf(push), heavy, point, _strike_angle(), finisher, flurry)
	_landed = _landed + 1 if _clock - _landed_time < 1.6 else 1
	_landed_time = _clock
	hit_landed.emit()
	if finisher:
		finisher_landed.emit()


## Direction the fist or foot is travelling, for the flash on the hit.
func _strike_angle() -> float:
	if not move:
		return 0.3
	var limb := _limb_of(move, _hit_number)
	var now := figure.pose_at(move, move_time)
	var before := figure.pose_at(move, move_time - 0.022)
	var travel := _touch(Stickman.solve(now), limb) * Vector2(now[&"turn"], 1) - _touch(Stickman.solve(before), limb) * Vector2(before[&"turn"], 1)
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
	for foe: Node2D in foes():
		if foe in _already_hit or foe.is_down():
			continue
		var gap: Vector2 = foe.global_position - global_position
		if absf(gap.x) < 32.0 and absf(gap.y - 10.0) < 46.0:
			_already_hit.append(foe)
			if air_move == &"comet":
				_strike(foe, 17, facing * 230.0, 130.0, true, false)
			else:
				_strike(foe, 15, facing * 85.0, 330.0, true, false)


## A blow from one of his helpers. It lands without stopping the game: with seven of
## them, a freeze on every punch made the whole room stutter.
func ally_hit(foe: Node2D, damage: int, colour: Color) -> void:
	foe.take_hit(damage, 0.0, 0.0, randf() < 0.5, false)
	Effects.tap(foe.global_position - Vector2(randf_range(-14, 14), randf_range(30, 56)), damage, colour)
	_landed = _landed + 1 if _clock - _landed_time < 1.6 else 1
	_landed_time = _clock
	hit_landed.emit()


## Casts a magic, if his feet are down and he is free to. Says whether he did.
func cast(key: StringName) -> bool:
	if not is_on_floor() or _dodge_time > 0.0 or _charge_move or (move and move_time < figure.marker(move, &"link")):
		return false
	if move:
		_end_move()
	_combo = &""
	if HELD_MAGIC.has(key):
		# This one can be held: see _tick_held_magic.
		_start_charge(key)
	else:
		_start_move(key, false)
	return true


func foes() -> Array[Node]:
	return get_tree().get_nodes_in_group(&"foes")


func _nearest_foe(x: float, within: float) -> Node2D:
	var best: Node2D = null
	for foe: Node2D in foes():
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
	elif _charge_move:
		_charge_pose += delta
		if Weapons.find(_charge_move).has("charge"):
			# Build up for 0.9 seconds, then keep looping the last part.
			figure.time = (_charge_pose if _charge_pose < 0.9 else 0.9 + fmod(_charge_pose - 0.9, 0.6)) - delta
		else:
			figure.time = minf(figure.time, figure.marker(_charge_move, &"windup") - delta)
	elif not on_floor:
		if _wall != 0.0:
			figure.play(&"wall_slide", 0.08)
		elif _flip_time > 0.0:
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
		var calm := _is_calm()
		figure.play(&"idle_calm" if calm else _held(&"idle"), 0.35 if calm else 0.17)
	_feel_power(delta)
	figure.weapon = _in_hand()
	figure.advance(delta)
	figure.visible = not (move and _data.has("blink") and move_time < GONE)
	figure.facing = facing
	figure.wind = velocity.x
	if _spin_turn > 0.0 and not move:
		figure.turn = cos(PI * _spin_turn)
		figure.towards = signf(sin(PI * _spin_turn))
	figure.squash = 0.0
	if _land_time > 0.0:
		figure.squash = 0.13 * minf(1.0, _land_time / 0.12)
	elif not on_floor and velocity.y < -250.0:
		figure.squash = -0.07


## While powering up the light dims, the scarf blows upwards, the camera leans in and his edges glow.
func _feel_power(delta: float) -> void:
	var power := minf(1.0, _charge / FULL_CHARGE) if _charge_move else 0.0
	_might = lerpf(_might, power, 1.0 - exp(-(10.0 if _charge_move else 14.0) * delta))
	figure.updraft = (430.0 + 190.0 * sin(_clock * 5.0)) * _might
	figure.modulate = Color.WHITE.lerp(Color(1.22, 1.18, 1.08), minf(1.0, _might) * 0.8)
	var rim := _outline if _in_hand().kind == &"none" else Shine.of(_in_hand())[1].lerp(Color.WHITE, 0.35)
	figure.outline = rim.lerp(PowerUp.colour_at(power, _second), minf(1.0, _might))
	if _charge_move:
		Effects.focus = global_position + Vector2(facing * 14.0, -44)
		Effects.zoom = maxf(Effects.zoom, 0.2 * power)
		Effects.shake = maxf(Effects.shake, 0.5 + 1.1 * power)


## With empty hands and no enemy close by, the Captain relaxes. Fists come up when a fight is near.
func _is_calm() -> bool:
	if armed() or _clock - _last_end < 2.5:
		return false
	return _nearest_foe(global_position.x, 125.0 if figure.current == &"idle_calm" else 160.0) == null


## Each kind of weapon has its own way of standing, walking and running.
func _held(anim: StringName) -> StringName:
	if not armed():
		return anim
	return StringName(("guard" if anim == &"idle" else String(anim)) + "_" + weapon.kind)


## The animation follows the distance covered, so planted feet do not slide.
func _animate_run(delta: float, speed: float) -> void:
	var running := speed > run_speed * 0.72
	var before := floorf(_phase * 2.0)
	_phase += delta * speed / (run_stride if running else walk_stride)
	if running and floorf(_phase * 2.0) != before:
		Effects.kick_dust(global_position + Vector2(facing * 10.0, 0), -facing, 2)
	var gait := _held(&"run" if running else &"walk")
	figure.play(gait, 0.09)
	figure.time = fposmod(_phase, 1.0) * figure.length_of(gait) - delta


# ---------- drawing behind the Captain ----------

func _draw() -> void:
	if _might > 0.02:
		draw_rect(Rect2(-1500, -1200, 3000, 2400), Color(0.05, 0.05, 0.1, 0.46 * minf(1.0, _might)))
		if _charge_move:
			PowerUp.draw_stones(self, minf(1.0, _might), _clock)
	var drop := maxf(0.0, -global_position.y)
	var size := maxf(0.25, 1.0 - drop / 140.0)
	draw_set_transform(Vector2(0, drop + 1.5), 0.0, Vector2(1.0, 0.21))
	draw_circle(Vector2.ZERO, 15.0 * size, Color(0, 0, 0, 0.38 * size), true, -1.0, true)
	for ghost in _ghosts:
		var colour: Color = ghost.colour
		colour.a *= ghost.life / ghost.full
		draw_set_transform_matrix(Transform2D(0.0, ghost.at - global_position) * (ghost.xf as Transform2D))
		var j: Dictionary[StringName, Vector2] = ghost.joints
		# A solid shape of him, so fast moves leave whole figures behind.
		for line: Array in [[j.hand_b, j.elbow_b, j.shoulder], [j.ankle_b, j.knee_b, j.hip], [j.ankle_f, j.knee_f, j.hip], [j.hand_f, j.elbow_f, j.shoulder]]:
			Stickman.part(self, line[0], line[1], 2.4, 2.8, colour)
			Stickman.part(self, line[1], line[2], 2.8, 3.6, colour)
		Stickman.part(self, j.hip, j.shoulder, 4.0, 5.6, colour)
		draw_circle(j.head, 6.8, colour, true, -1.0, true)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	for arc in _arcs:
		_paint_arc(arc)


## The bright arcs that fists and feet leave behind.
func _draw_swoosh() -> void:
	_draw_weapon_glow()
	_draw_eye_trail()
	if _charge_move:
		_draw_charge()
	if not move:
		return
	if _data.has("power"):
		for limb: StringName in _data.get("glow", []):
			if move_time < _hit_times[-1] + 0.05 and not (_data.has("boot") and move_time > _hit_times[0]):
				PowerUp.draw_core(_glow, figure.figure_transform() * Stickman.solve(figure.read_pose())[limb], _data.power, PowerUp.colour_at(_data.power, _second), _clock)
		var flash := 1.0 - (move_time - _hit_times[0]) / 0.4
		if _data.has("rebound") and flash > 0.0 and flash <= 1.0:
			# A burst of light behind the kicking leg.
			var spot := foot() - global_position - Vector2(facing * 8.0, -8)
			var light := PowerUp.colour_at(_data.power, _second)
			PowerUp.light(_glow, spot, Vector2.ONE * (30.0 + 34.0 * (1.0 - flash)), Color(light, flash))
			PowerUp.light(_glow, spot, Vector2.ONE * 24.0 * flash, Color(1, 1, 1, flash))
	for arc in _arcs:
		_glow_arc(arc)
	if _hit_times.size() > 1 and _data.has("power") and (_data.has("fists") or _data.has("eyes")) and not _data.has("glow") and move_time < _hit_times[-1]:
		# The energy waits in his hand for the last hit.
		var from := _hit_times[-2] if _data.has("fists") else 0.0
		if move_time > from:
			var hand := figure.figure_transform() * Stickman.solve(figure.read_pose()).hand_f
			var glow := PowerUp.colour_at(_data.power, _second)
			PowerUp.light(_glow, hand, Vector2.ONE * 46.0, Color(glow, 0.5))
			PowerUp.draw_core(_glow, hand, _data.power, glow, _clock)
	if move == &"rapid_fists" and move_time > _hit_times[0] - 0.03 and move_time < _hit_times[-2] + 0.04:
		_draw_many_fists()


func _draw_front() -> void:
	if _charge_move == &"giant_palm" or (move == &"giant_palm" and move_time < _hit_times[0]):
		# He brings the ball of light forward, and it becomes the giant hand.
		var power: float = _data.get("power", 0.0) if move else minf(1.0, _charge / FULL_CHARGE)
		var palm := figure.figure_transform() * Stickman.solve(figure.read_pose()).hand_f
		PowerUp.draw_orb(_front, palm, _grow, PowerUp.colour_at(power, _second), _clock)
	if _charge_move == &"golden_goal" or (move == &"golden_goal" and move_time < _hit_times[0]):
		_draw_ball()
	if move and _data.has("fists") and move_time > _hit_times[0] - 0.05 and move_time < _hit_times[-2] + 0.05:
		PowerUp.draw_fists(_front, Vector2(facing * 8.0, -42), facing, _data.get("power", 0.0), PowerUp.colour_at(_data.get("power", 0.0)), _clock)


## He keeps a football of light in the air while he waits. It grows with the power.
func _draw_ball() -> void:
	var power: float = _data.get("power", 0.0) if move else minf(1.0, _charge / FULL_CHARGE)
	var toe := figure.figure_transform() * Stickman.solve(figure.read_pose()).ankle_f
	var t := fposmod((_charge_pose if _charge_move else 0.0) / 0.3 + 0.5, 1.0)
	var size := 5.0 + 4.0 * power
	var at := toe + Vector2(facing * 5.0, -size - 2.0 - 90.0 * t * (1.0 - t))
	var colour := PowerUp.colour_at(power)
	PowerUp.light(_front, at, Vector2.ONE * size * 3.2, Color(colour, 0.7))
	_front.draw_circle(at, size + 1.2, colour.darkened(0.5), true, -1.0, true)
	_front.draw_circle(at, size, colour.lightened(0.75), true, -1.0, true)
	for i in 5:
		var way := Vector2.from_angle(_clock * 7.0 * facing + i * TAU / 5.0)
		_front.draw_circle(at + way * size * 0.72, size * 0.24, colour.darkened(0.45), true, -1.0, true)
	_front.draw_circle(at, size * 0.3, colour.darkened(0.45), true, -1.0, true)


## Powering up: see power_up.gd for the pictures.
func _draw_charge() -> void:
	var j := Stickman.solve(figure.read_pose())
	var xf := figure.figure_transform()
	for key in j:
		if key != &"line" and key != &"up" and key != &"look" and key != &"yaw" and key != &"open" and not key.begins_with("grip") and not key.begins_with("toe"):
			j[key] = xf * j[key]
	var power := minf(1.0, _charge / FULL_CHARGE)
	var colour := PowerUp.colour_at(power, _second)
	if HELD_MAGIC.has(_charge_move):
		# It grows in his hand, and changes colour when it is full.
		var held: Dictionary = HELD_MAGIC[_charge_move]
		var flame: Array[Color] = held.strong if power >= 1.0 else held.plain
		PowerUp.draw_back(_glow, j, power, flame[1], _clock, 0.6)
		var size := 6.0 + 12.0 * power
		for i in 3:
			PowerUp.light(_glow, j.hand_f + Vector2(sin(_clock * 23.0 + i * 2.0) * 3.0, -i * size * 0.6), Vector2.ONE * size * (1.6 - i * 0.35), Color(flame[2 - i], 0.9))
		PowerUp.draw_core(_glow, j.hand_f, power, flame[1], _clock)
		return
	# For the palm the ball of light is the star, so the flames stay low.
	PowerUp.draw_back(_glow, j, power, colour, _clock, 0.22 if _charge_move == &"giant_palm" else 1.0)
	if _charge_move == &"giant_palm":
		_grow = clampf((_charge_pose - (0.5 if _second else 0.0)) / 1.8, 0.05, 1.0)
	elif Weapons.find(_charge_move).has("glow"):
		var charging := Weapons.find(_charge_move)
		for limb: StringName in charging.get("glow_charge", charging.glow):
			PowerUp.draw_core(_glow, j[limb], power, colour, _clock)
	elif _in_hand().kind == &"none":
		PowerUp.draw_core(_glow, j.hand_f, power, colour, _clock)
	else:
		var pose := Stickman.solve(figure.read_pose())
		PowerUp.draw_blade(_glow, j.hand_f, xf * WeaponArt.tip(pose, _in_hand().kind), power, colour, _clock)


func _follow_eyes() -> void:
	var head: Vector2 = Stickman.solve(figure.read_pose()).head
	var at := global_position + figure.figure_transform() * (head + Vector2(3.4, -0.5))
	if not _eye_trail.is_empty() and _eye_trail[-1].distance_to(at) > 90.0:
		# A teleport, not a run.
		_eye_trail.clear()
	_eye_trail.append(at)
	if _eye_trail.size() > 9:
		_eye_trail.remove_at(0)


func _draw_eye_trail() -> void:
	for i in range(1, _eye_trail.size()):
		var gone := _eye_trail[i].distance_to(_eye_trail[i - 1])
		var lit := clampf((gone - 1.2) / 3.0, 0.0, 1.0) * i / (_eye_trail.size() - 1.0)
		if lit > 0.02:
			var from := _eye_trail[i - 1] - global_position
			var to := _eye_trail[i] - global_position
			_glow.draw_line(from, to, Color(figure.eye_glow, lit * 0.55), 1.0 + 3.0 * lit, true)
			_glow.draw_line(from, to, Color(1, 1, 1, lit * 0.8), 0.4 + 1.0 * lit, true)


## Works out the shape of every swing that shows right now.
func _gather_arcs() -> void:
	_arcs.clear()
	if not move:
		return
	for i in _hit_times.size():
		if _limb_of(move, i) == &"head":
			continue
		var hit := _hit_times[i]
		var start := maxf(figure.marker(move, &"windup"), _hit_times[i - 1] if i > 0 else 0.0)
		_gather_arc(_limb_of(move, i), start, hit, _hit_times.size() < 4)
		if _data.get("both", false):
			_gather_arc(&"blade_b", start, hit, true)

## The ribbon of light a fist, foot or blade leaves behind: a deep glow, a bright body, a white edge,
## and bits of its element that fly off.
func _gather_arc(limb: StringName, start: float, hit: float, wide: bool) -> void:
	const PIECES := 18
	const FADE := 0.26
	if move_time < start or move_time > hit + FADE:
		return
	var heavy: bool = _data.get("heavy", false)
	var blade := limb.begins_with("blade")
	var strength := 1.0 if move_time <= hit else 1.0 - (move_time - hit) / FADE
	var end := minf(move_time, hit)
	var root: StringName = &"shoulder" if limb.begins_with("elbow") else &"hip" if limb.begins_with("knee") else StringName(("elbow" if limb.begins_with("hand") else "knee") + limb.right(2))
	var inner := PackedVector2Array()
	var outer := PackedVector2Array()
	var away := PackedVector2Array()
	for i in PIECES + 1:
		var pose := figure.pose_at(move, lerpf(start, end, float(i) / PIECES))
		var j := Stickman.solve(pose)
		var xf := figure.figure_transform(pose[&"turn"])
		var from := WeaponArt.base(j, _in_hand().kind, limb == &"blade_b") if blade else j[root]
		var tip := WeaponArt.tip(j, _in_hand().kind, limb == &"blade_b") if blade else j[limb] + (j[limb] - from).normalized() * (9.0 if heavy else 6.0)
		var width := lerpf(0.12, 1.6 if heavy and wide else 1.3, float(i) / PIECES) * lerpf(0.4, 1.0, strength)
		inner.append(xf * tip.lerp(from, width))
		outer.append(xf * tip)
		away.append(xf.basis_xform(tip - from).normalized())
	_arcs.append({inner = inner, outer = outer, away = away, strength = strength, heavy = heavy,
		shades = Shine.of(_in_hand(), limb), element = _in_hand().get("element", "") if blade else ""})


## The colour of a swing. It covers what is behind it, so the colours stay rich.
func _paint_arc(arc: Dictionary) -> void:
	var inner: PackedVector2Array = arc.inner
	var outer: PackedVector2Array = arc.outer
	var away: PackedVector2Array = arc.away
	var shades: Array[Color] = arc.shades
	var strength: float = arc.strength
	var big := 1.5 if arc.heavy else 1.0
	var pieces := outer.size() - 1
	for i in range(1, pieces + 1):
		var t0 := float(i - 1) / pieces
		var t1 := float(i) / pieces
		# The deep colour spills past the edge.
		_trail_quad(self, inner[i - 1], outer[i - 1] + away[i - 1] * 5.0 * big * t0, outer[i] + away[i] * 5.0 * big * t1, inner[i], shades[2], 0.8 * t0 * strength, 0.8 * t1 * strength, 0.15)
		# The bright body of the swing.
		_trail_quad(self, inner[i - 1].lerp(outer[i - 1], 0.45), outer[i - 1], outer[i], inner[i].lerp(outer[i], 0.45), shades[1], 0.95 * t0 * strength, 0.95 * t1 * strength, 0.35)
	if arc.element == "Air" and _in_hand().kind == &"fans":
		for n in 9:
			var i := 4 + (n * 5) % 15
			var luck := fposmod(n * 0.618 + _clock * 0.7, 1.0)
			var at := outer[i] + away[i] * (3.0 + 17.0 * luck + 22.0 * (1.0 - strength)) * big
			GiantFan.petal(self, at, n + _clock * 8.0, 3.8, sin(_clock * 6.0 + n), Color(GiantFan.PINKS[n % 4], strength * (i / 18.0)))


## The light of a swing: its white edge, speed lines, the glint on the tip and what flies off.
func _glow_arc(arc: Dictionary) -> void:
	var inner: PackedVector2Array = arc.inner
	var outer: PackedVector2Array = arc.outer
	var away: PackedVector2Array = arc.away
	var shades: Array[Color] = arc.shades
	var strength: float = arc.strength
	var big := 1.5 if arc.heavy else 1.0
	var pieces := outer.size() - 1
	for i in range(1, pieces + 1):
		var t0 := float(i - 1) / pieces
		var t1 := float(i) / pieces
		_trail_quad(_glow, inner[i - 1].lerp(outer[i - 1], 0.78), outer[i - 1], outer[i], inner[i].lerp(outer[i], 0.78), shades[0], 0.9 * t0 * strength, 0.9 * t1 * strength, 0.1)
		_glow.draw_line(outer[i - 1], outer[i], Color(1, 1, 1, strength * t1), (3.6 if arc.heavy else 2.2) * strength * t1, true)
		if i % 4 == 0:
			PowerUp.light(_glow, outer[i], Vector2.ONE * 15.0 * big * t1, Color(shades[1], 0.4 * strength * t1))
	# Loose lines of speed just inside the edge.
	for k in 2:
		var line := PackedVector2Array()
		for i in range(5 + k * 4, pieces + 1):
			line.append(inner[i].lerp(outer[i], 0.3 + 0.28 * k))
		_glow.draw_polyline(line, Color(shades[0], 0.55 * strength), 0.8, true)
	_throw_off(arc, big)
	var tip := outer[pieces]
	PowerUp.light(_glow, tip, Vector2.ONE * 22.0 * big * strength, Color(shades[1], 0.75 * strength))
	Shine.sparkle(_glow, tip, (13.0 if arc.heavy else 8.0) * strength, Color(1, 1, 1, strength), _clock * 5.0)


static func _trail_quad(on: CanvasItem, a: Vector2, b: Vector2, c: Vector2, d: Vector2, colour: Color, early: float, late: float, soft: float) -> void:
	on.draw_primitive([a, b, c, d], [Color(colour, early * soft), Color(colour, early), Color(colour, late), Color(colour, late * soft)], PackedVector2Array())


## Sparks, embers or ice that leave the edge of a swing.
func _throw_off(arc: Dictionary, big: float) -> void:
	var outer: PackedVector2Array = arc.outer
	var away: PackedVector2Array = arc.away
	var shades: Array[Color] = arc.shades
	var strength: float = arc.strength
	var element: String = arc.element
	for n in 9:
		var i := 4 + (n * 5) % 15
		var luck := fposmod(n * 0.618 + _clock * 0.7, 1.0)
		var at := outer[i] + away[i] * (3.0 + 17.0 * luck + 22.0 * (1.0 - strength)) * big
		var shade := Color(shades[n % 2], strength * (i / 18.0))
		match element:
			"Fire":
				at.y -= 10.0 * luck + 14.0 * (1.0 - strength)
				PowerUp.light(_glow, at, Vector2(3.2, 6.0) * (1.1 - luck * 0.5), shade)
				_glow.draw_circle(at, 0.9, Color(shades[0], shade.a), true, -1.0, true)
			"Ice", "Earth":
				var half := Vector2.from_angle(n * 1.7 + _clock * 3.0) * (3.6 - 2.0 * luck)
				_glow.draw_primitive([at - half, at + half.orthogonal() * 0.5, at + half, at - half.orthogonal() * 0.5], [shade, shade, shade, shade], PackedVector2Array())
			"Air":
				_glow.draw_arc(at, 4.0 + 3.0 * luck, n + _clock * 9.0, n + _clock * 9.0 + 2.4, 8, shade, 1.0, true)
			_:
				Shine.streak(_glow, at, at - away[i] * 9.0 * strength, 1.1, shade)
				if n % 3 == 0:
					Shine.sparkle(_glow, at, 4.0 * strength, shade)
	if element == "Lightning":
		var beat := int(_clock * 30.0)
		for i: int in [6, 11]:
			Electric.draw(_glow, Electric.arc(outer[i], outer[i + 6] + away[i + 6] * 6.0, 8.0, beat * 5 + i, 4), 0.9, strength, shades[1])


## A weapon in his hand glows in its own colour, and a glint runs up it now and then.
func _draw_weapon_glow() -> void:
	var held := _in_hand()
	if held.kind == &"none":
		return
	var j := Stickman.solve(figure.read_pose())
	var xf := figure.figure_transform()
	var shades := Shine.of(held)
	var beat := 0.85 + 0.15 * sin(_clock * 5.0)
	for back: bool in ([false, true] if held.kind in WeaponArt.PAIRED or held.kind == &"dual" else [false]):
		var from := xf * WeaponArt.base(j, held.kind, back)
		var to := xf * WeaponArt.tip(j, held.kind, back)
		var long := to - from
		_glow.draw_set_transform(from.lerp(to, 0.5), long.angle(), Vector2.ONE)
		PowerUp.light(_glow, Vector2.ZERO, Vector2(long.length() * 0.85 + 9.0, 12.0), Color(shades[2], 0.55 * beat))
		PowerUp.light(_glow, Vector2.ZERO, Vector2(long.length() * 0.65 + 4.0, 6.0), Color(shades[1], 0.4 * beat))
		_glow.draw_set_transform_matrix(Transform2D.IDENTITY)
		var run := fposmod(_clock * 0.55 + (0.5 if back else 0.0), 1.0) * 2.6
		if run < 1.0:
			Shine.sparkle(_glow, from.lerp(to, run), 7.0 * sin(PI * run), Color(1, 1, 1, 0.95))


## Hundred fists: punches too fast to see.
func _draw_many_fists() -> void:
	var from := figure.figure_transform() * Stickman.solve(figure.read_pose()).shoulder
	for i in 7:
		var way := Vector2(facing, 0).rotated(randf_range(-0.42, 0.42))
		var far := randf_range(20, 34)
		var tip := from + way * far
		var side := way.orthogonal() * randf_range(1.6, 3.2)
		var clear := Color(TEAL, 0.0)
		var lit := Color(TEAL, randf_range(0.25, 0.6))
		_glow.draw_primitive([from + side * 0.3, tip + side, tip - side, from - side * 0.3], [clear, lit, lit, clear], PackedVector2Array())
		_glow.draw_circle(tip, side.length() * 1.15, Color(0.9, 1.0, 0.97, lit.a + 0.15), true, -1.0, true)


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
