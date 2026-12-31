class_name PracticeDummy
extends CharacterBody2D
## Takes hits, falls, gets up and walks back to its spot. It never fights back.

enum State { IDLE, HURT, AIR, DOWN, GET_UP, FROZEN, SKY }

@export var gravity := 1500.0

## Small hits cannot lift anyone above this.
const JUGGLE_HEIGHT := 95.0
const FLING_DRAG := 3.0
const FLING_PULL := 0.32
## How long the ice holds, in seconds.
## Flying off into the sky takes this long, then the enemy is gone for a moment.
const SKY_TIME := 0.85
const SKY_GONE := 1.5
## With a rebound: when they hit something up there, and how long the fall back takes.
const SKY_CLANG := 0.45
const SKY_DROP := 0.4
const FREEZE_TIME := 2.6
const ICE := Color("9fe3ff")

var state := State.IDLE
var facing := -1.0

var _state_time := 0.0
var _flash := 0.0
var _bounced := false
var _burn := 0.0
var _ground := 0.0
## 0 is warm, 1 is frozen solid. In between, everything this enemy does is slower.
var _chill := 0.0
var _chill_hold := 0.0
var _cracks := 0
var _ice: Node2D
## Seconds left inside a tornado.
var _wind := 0.0
## Seconds of electricity left crawling over the body.
var _shock := 0.0
## Seconds left spinning helplessly in the air, waiting for the fireworks.
var _twirl := 0.0
var _stun := 0.0
## Flying across the room after a big kick.
var _hurled := false
## Trails fire instead of petals while flying at a wall.
var _ablaze := false
## Blasted at a wall, to bounce back high enough to be hit again.
var _blasted := false
## Sent flying by a teleport strike: fast at first, then hanging in the air.
var _flung := false
var _slammed := false
var _sky_from := Vector2.ZERO
var _sky_star_at := Vector2.ZERO
var _sky_way := 1.0
var _sky_star := false
var _sky_back := false
var _sky_clang := false
var _sky_cheer := ""
## Launched enemies hang in the air a little longer.
var _pull := 1.0
var _air_length := 1.0
var _fell_forward := false
@onready var _home := global_position.x
@onready var figure: Stickman = $Stickman


func _ready() -> void:
	add_to_group(&"foes")
	figure.play(&"foe_idle", 0.0)
	figure.advance(0.0)
	_ice = Node2D.new()
	_ice.draw.connect(_draw_ice)
	add_child(_ice)


func is_down() -> bool:
	return state == State.DOWN or state == State.GET_UP


## Burns for a few seconds, losing a little health each second.
func set_alight() -> void:
	_burn = 4.0
	_chill = 0.0


## Back to a calm stand, with no fire, ice or wind left.
func reset() -> void:
	if state == State.SKY:
		_leave_sky()
	velocity = Vector2.ZERO
	_burn = 0.0
	_chill = 0.0
	_wind = 0.0
	_shock = 0.0
	_twirl = 0.0
	_hurled = false
	_flung = false
	figure.position.x = 0.0
	_go(State.IDLE)
	_ice.queue_redraw()


func is_frozen() -> bool:
	return state == State.FROZEN


## Ice slows this enemy down a little more with every touch, then freezes them.
func chill(amount: float) -> void:
	if is_frozen():
		return
	_burn = 0.0
	_chill = minf(1.0, _chill + amount)
	_chill_hold = 1.8
	if _chill >= 1.0 and not is_down():
		_cracks = 0
		velocity = Vector2.ZERO
		_go(State.FROZEN)
		Effects.freeze(global_position - Vector2(0, 30))


## Breaks the ice.
func shatter() -> void:
	if not is_frozen():
		return
	Effects.shatter(global_position - Vector2(0, 30))
	_chill = 0.0
	velocity = Vector2.ZERO
	if global_position.y < _ground - 10.0:
		_start_fall(-facing)
	else:
		_go(State.HURT)


## Electricity crackles over the body for a moment.
func electrify(seconds: float) -> void:
	_shock = maxf(_shock, seconds)


## Fly far and flat. Hitting a wall on the way hurts.
func hurl() -> void:
	if not is_frozen():
		_hurled = true
		_ablaze = false
		_blasted = false
		_pull = 0.38


## Blasted flat across the room until a wall stops them.
func into_the_wall(way: float, fire := true) -> void:
	if is_frozen() or state == State.SKY:
		return
	_hurled = true
	_ablaze = fire
	_blasted = true
	_flung = false
	_twirl = 0.0
	_pull = 0.1
	velocity = Vector2(way * 1700.0, -190.0)
	_start_fall(velocity.x)


## Knocked so far into the distance that only a twinkle is left.
## The practice dummy drops back down. In the real game this is where an enemy would be beaten.
## With rebound they hit something up there and crash back down right away.
func to_the_sky(way: float, cheer := "HOME RUN!", rebound := false) -> void:
	if is_frozen() or state == State.SKY:
		return
	_sky_from = global_position
	_sky_way = way
	_sky_cheer = cheer
	_sky_star = false
	_sky_back = rebound
	_sky_clang = false
	remove_from_group(&"foes")
	_go(State.SKY)
	figure.play(&"fly_back" if way != facing else &"fly_forward", 0.05, true)


func _fly_away(delta: float) -> void:
	_state_time += delta
	var t := minf(1.0, _state_time / SKY_TIME)
	if t < 1.0:
		var out := 1.0 - pow(1.0 - t, 2.2)
		global_position = _sky_from + Vector2(_sky_way * 185.0 * out, -(170.0 + _sky_from.y) * (1.0 - pow(1.0 - t, 3.0)))
		figure.scale = Vector2.ONE * lerpf(1.0, 0.04, out)
		figure.advance(delta)
		figure.body.rotation = _sky_way * t * 26.0
		figure.flash = Color.WHITE if _flash > 0.0 else Color(0, 0, 0, 0)
		_flash -= delta
		Effects.streak(global_position - Vector2(0, 24.0 * figure.scale.y), Vector2(_sky_way * 300.0, -260.0))
		get_tree().call_group(&"camera", &"watch", self, 0.5)
	elif not _sky_star:
		_sky_star = true
		figure.visible = false
		Effects.twinkle(global_position, _sky_way, _sky_cheer)
	elif _sky_back:
		_crash_back(_state_time - SKY_TIME - SKY_CLANG, delta)
	elif _state_time > SKY_TIME + SKY_GONE:
		_leave_sky()
		global_position = Vector2(_home, -330.0)
		velocity = Vector2.ZERO
		_pull = 1.0
		_start_fall(-facing)
	queue_redraw()


## Out of the sky again, growing as they get closer, and down hard next to where they stood.
func _crash_back(time: float, delta: float) -> void:
	if time < 0.0:
		return
	if not _sky_clang:
		_sky_clang = true
		_sky_star_at = global_position
		figure.visible = true
		Effects.clang(global_position)
	var t := minf(1.0, time / SKY_DROP)
	var spot := Vector2(_sky_from.x + _sky_way * 55.0, _ground)
	if test_move(Transform2D(0.0, Vector2(_sky_from.x, _ground - 2.0)), Vector2(_sky_way * 55.0, 0)):
		spot.x = _sky_from.x
	global_position = _sky_star_at.lerp(spot, t * t)
	figure.scale = Vector2.ONE * lerpf(0.04, 1.0, t * t)
	figure.advance(delta)
	figure.body.rotation = -_sky_way * (1.0 - t) * 22.0
	Effects.streak(global_position - Vector2(0, 24.0 * figure.scale.y), Vector2(-_sky_way * 200.0, 500.0))
	get_tree().call_group(&"camera", &"watch", self, 0.3)
	if t >= 1.0:
		_leave_sky()
		velocity = Vector2.ZERO
		_pull = 1.0
		_fell_forward = false
		_go(State.DOWN)
		figure.play(&"down_back", 0.0, true)
		Effects.slam(global_position)
		Effects.quake(global_position)
		Effects.shake = maxf(Effects.shake, 14.0)
		Effects.number(global_position - Vector2(0, 50), "CRASH 12", Color("ffd76a"))


func _leave_sky() -> void:
	figure.visible = true
	figure.scale = Vector2.ONE
	figure.body.rotation = 0.0
	add_to_group(&"foes")


func fling(speed: Vector2) -> void:
	if is_frozen():
		return
	velocity = speed
	_pull = FLING_PULL
	_flung = true
	_start_fall(speed.x)


## Stopped by the net of a goal.
func caught() -> void:
	_hurled = false
	_flung = false
	_pull = 1.0
	velocity = Vector2(-signf(velocity.x) * 35.0, -90.0)


## Where the enemy will be this many seconds from now.
func path_ahead(seconds: float) -> Vector2:
	if is_frozen() or state != State.AIR:
		return global_position
	var x := velocity.x * ((1.0 - exp(-FLING_DRAG * seconds)) / FLING_DRAG if _flung else seconds)
	return global_position + Vector2(x, minf(-30.0 - global_position.y, velocity.y * seconds + 0.5 * gravity * _pull * seconds * seconds))


## Too shocked to move for a while.
func stun(seconds: float) -> void:
	if state == State.HURT:
		_stun = seconds


## Hang in the air and spin on the spot.
func twirl(seconds: float) -> void:
	if not is_frozen():
		_twirl = seconds


## A tornado lifts this enemy up and spins them round.
func ride_wind(seconds: float, size := 1.0, quiet := false) -> void:
	if is_frozen():
		return
	if _wind <= 0.0 and not quiet:
		Effects.tornado(self, seconds, size)
	_wind = seconds
	if state != State.AIR:
		velocity = Vector2(0, -330)
		_start_fall(-facing)


func is_airborne() -> bool:
	return state in [State.AIR, State.FROZEN] and global_position.y < -10.0


## A negative "up" drives the dummy down into the ground.
func take_hit(_damage: int, push: float, up: float, on_head: bool, knock: bool) -> void:
	_flash = 0.12
	if is_frozen():
		# Solid ice does not move. It only cracks.
		_cracks += 1
		Effects.ice_chips(global_position - Vector2(0, 34), signf(push), 5)
		return
	_twirl = 0.0
	_hurled = false
	_flung = false
	velocity.x = push
	_slammed = up < 0.0
	if is_on_floor():
		_ground = global_position.y
	_pull = 0.75 if up >= 450.0 or (state == State.AIR and up > 0.0 and _pull < 1.0) else 1.0
	if up != 0.0 or knock or state == State.AIR or absf(push) >= 300.0:
		velocity.y = -up if up != 0.0 else (-145.0 if knock else (-235.0 if state == State.AIR else -210.0))
		if state == State.AIR and up >= 0.0 and up < 250.0 and global_position.y < _ground - JUGGLE_HEIGHT:
			# High enough: small hits only hold them there.
			velocity.y = maxf(velocity.y, -70.0)
		_start_fall(push)
	else:
		_go(State.HURT)
		figure.play(&"hurt_high" if on_head else &"hurt_low", 0.05, true)
	figure.flash = Color.WHITE
	figure.queue_redraw()
	_bounced = false


## For a storm of small hits, so the enemy is not white all the time.
func flash_briefly() -> void:
	_flash = 0.02


func _start_fall(push: float) -> void:
	var rise := -velocity.y
	var fall := gravity * _pull
	var drop := maxf(0.0, -global_position.y)
	_air_length = maxf(0.16, (rise + sqrt(rise * rise + 2.0 * fall * drop)) / fall)
	_fell_forward = signf(push) == facing
	var way := 1.0 if _fell_forward else -1.0
	var from := wrapf(figure.body.rotation, -PI, PI) if state == State.AIR else 0.0
	var to := way * PI / 2.0
	while (to - from) * way < 0.25:
		to += way * TAU
	if rise > 400.0:
		to += way * TAU
	_go(State.AIR)
	figure.play(&"fly_forward" if _fell_forward else &"fly_back", 0.05, true)
	figure.tumble(from, to)


func _physics_process(delta: float) -> void:
	if Effects.hitstop > 0.0:
		return
	if state == State.SKY:
		_fly_away(delta)
		return
	_flash -= delta
	if _shock > 0.0:
		_shock -= delta
		# The body twitches while the current runs through it.
		figure.position.x = randf_range(-1.3, 1.3) if _shock > 0.0 else 0.0
	_ice.queue_redraw()
	if is_frozen():
		_state_time += delta
		velocity = Vector2(0, 34)
		move_and_slide()
		figure.flash = Color.WHITE if _flash > 0.06 else Color(0, 0, 0, 0)
		figure.modulate = Color(0.62, 1.0, 1.35)
		queue_redraw()
		if _state_time > FREEZE_TIME:
			shatter()
		return
	_chill_hold -= delta
	if _chill_hold <= 0.0:
		_chill = maxf(0.0, _chill - delta * 0.35)
	figure.modulate = Color.WHITE.lerp(Color(0.62, 1.0, 1.35), _chill)
	if randf() < _chill * 0.25:
		Effects.snow(global_position - Vector2(randf_range(-12, 12), randf_range(8, 60)))
	if _burn > 0.0:
		if floorf(_burn) != floorf(_burn - delta) and _burn < 3.99:
			Effects.number(global_position - Vector2(0, 66), "2", Color("ffad70"))
		_burn -= delta
		if randf() < 0.5:
			Effects.flames(global_position - Vector2(0, 14 if is_down() else 34))
	# The cold slows everything down: falling, getting up and walking.
	var pace := 1.0 - 0.72 * _chill
	delta *= pace
	_state_time += delta
	velocity.y += gravity * _pull * delta
	if _wind > 0.0:
		if floorf(_wind * 4.0) != floorf((_wind - delta) * 4.0):
			Effects.number(global_position - Vector2(randf_range(-16, 16), 70), "4", Color("e6d9ff"))
		_wind -= delta
		velocity.y = minf(velocity.y, 45.0)
		velocity.x *= exp(-5.0 * delta)
	if _twirl > 0.0:
		_twirl -= delta
		velocity.y = minf(velocity.y, 14.0)
		Effects.petals(global_position - Vector2(0, randf_range(0, 60)), signf(sin(_twirl * 22.0)))
	if _flung:
		if absf(velocity.x) > 150.0:
			Effects.streak(global_position - Vector2(0, randf_range(8, 58)), velocity)
		velocity.x *= exp(-FLING_DRAG * delta)
	var falling_speed := velocity.y
	velocity *= pace
	move_and_slide()
	velocity /= pace
	if _hurled:
		get_tree().call_group(&"camera", &"watch", self, 0.7)
		if _ablaze:
			Effects.flames(global_position - Vector2(0, randf_range(4, 40)))
		else:
			Effects.petals(global_position - Vector2(0, randf_range(4, 40)), -signf(velocity.x))
		if is_on_wall():
			var side := -signf(get_wall_normal().x)
			_hurled = false
			_pull = 1.0
			_flash = 0.12
			Effects.wall_crash(global_position + Vector2(side * 10.0, -26), side)
			# A blast bounces them back towards him, high enough to catch.
			velocity = Vector2(-side * (420.0 if _blasted else 130.0), -520.0 if _blasted else -230.0)
			_start_fall(-side)
		elif state != State.AIR:
			_hurled = false
	match state:
		State.HURT:
			velocity.x *= exp(-7.0 * delta)
			_stun -= delta
			if _state_time > 0.34 and _stun <= 0.0:
				_go(State.IDLE)
		State.AIR:
			if is_on_floor() and falling_speed > 0.0 and _state_time > 0.03:
				_flung = false
				Effects.dust(global_position)
				if _slammed:
					_slammed = false
					Effects.slam(global_position)
				if falling_speed > 420.0 and not _bounced:
					_bounced = true
					velocity.y = -falling_speed * 0.28
				else:
					_bounced = false
					_go(State.DOWN)
					figure.play(&"down_forward" if _fell_forward else &"down_back", 0.09)
		State.DOWN:
			velocity.x *= exp(-6.0 * delta)
			if _state_time > 0.7:
				_go(State.GET_UP)
				figure.play(&"get_up", 0.17)
		State.GET_UP:
			velocity.x = 0.0
			if _state_time > 0.35:
				_go(State.IDLE)
		State.IDLE:
			_walk_home()
	var speed := 1.0 / _air_length if state == State.AIR else 1.0
	figure.advance(delta, speed)
	if _wind > 0.0 and state == State.AIR:
		figure.turn = cos(_wind * 16.0)
		figure.towards = signf(sin(_wind * 16.0))
	if _twirl > 0.0 and state == State.AIR:
		figure.turn = cos(_twirl * 24.0)
		figure.towards = signf(sin(_twirl * 24.0))
	figure.facing = facing
	figure.flash = Color.WHITE if _flash > 0.0 else Color(0, 0, 0, 0)
	queue_redraw()


func _walk_home() -> void:
	var gap := _home - global_position.x
	if _state_time > 1.4 and absf(gap) > 6.0:
		facing = signf(gap)
		velocity.x = facing * 90.0
		figure.play(&"foe_walk", 0.12)
		return
	velocity.x = 0.0
	figure.play(&"foe_idle", 0.14)
	var captain := get_tree().get_first_node_in_group(&"captain") as Node2D
	if captain and captain.global_position.x != global_position.x:
		facing = signf(captain.global_position.x - global_position.x)


func _go(next: State) -> void:
	_stun = 0.0
	state = next
	_state_time = 0.0


func _draw() -> void:
	if state == State.SKY:
		return
	var drop := maxf(0.0, -global_position.y)
	var size := maxf(0.25, 1.0 - drop / 140.0)
	draw_set_transform(Vector2(0, drop + 1.5), 0.0, Vector2(1.0, 0.21))
	draw_circle(Vector2.ZERO, 15.0 * size, Color(0, 0, 0, 0.38 * size), true, -1.0, true)


func _draw_shock() -> void:
	var j := Stickman.solve(figure.read_pose())
	var xf := figure.figure_transform()
	var beat := int(_shock * 26.0)
	var fade := minf(1.0, _shock * 3.0)
	var links: Array[Array] = [[&"head", &"hip"], [&"hand_f", &"shoulder"], [&"hand_b", &"mid"], [&"hip", &"ankle_f"], [&"mid", &"ankle_b"], [&"head", &"hand_f"], [&"knee_b", &"hand_b"]]
	for i in links.size():
		# Only some arcs show at a time, so it flickers.
		if (beat + i * 3) % 5 < 3:
			Electric.draw(_ice, Electric.arc(xf * j[links[i][0]], xf * j[links[i][1]], 7.0, beat * 13 + i, 4), 0.9, fade)


## Frost creeping up, then a block of ice around the whole body.
func _draw_ice() -> void:
	if _shock > 0.0:
		_draw_shock()
	if not is_frozen():
		return
	var j := Stickman.solve(figure.read_pose())
	var box := Rect2(figure.figure_transform() * j.hip, Vector2.ZERO)
	for key: StringName in [&"head", &"hand_f", &"hand_b", &"knee_f", &"knee_b", &"ankle_f", &"ankle_b", &"shoulder"]:
		box = box.expand(figure.figure_transform() * j[key])
	box = box.grow_individual(9, 13, 9, 5)
	var a := box.position
	var s := box.size
	var grown := minf(1.0, _state_time / 0.09)
	var shape := PackedVector2Array()
	for p: Vector2 in [Vector2(0.06, 1), Vector2(-0.05, 0.62), Vector2(0.08, 0.24), Vector2(0.2, 0.3), Vector2(0.36, -0.06), Vector2(0.55, 0.1), Vector2(0.74, -0.02), Vector2(0.9, 0.3), Vector2(1.05, 0.5), Vector2(0.95, 1)]:
		shape.append(a + s * Vector2(p.x, lerpf(1.0, p.y, grown)))
	_ice.draw_colored_polygon(shape, Color(ICE, 0.42))
	shape.append(shape[0])
	_ice.draw_polyline(shape, Color(0.93, 0.99, 1.0, 0.9), 1.4, true)
	# Flat faces catch the light.
	_ice.draw_colored_polygon([a + s * Vector2(0.14, 0.92), a + s * Vector2(0.1, 0.6), a + s * Vector2(0.36, 0.1), a + s * Vector2(0.34, 0.5)], Color(1, 1, 1, 0.22 * grown))
	_ice.draw_line(a + s * Vector2(0.74, 0.12), a + s * Vector2(0.68, 0.6), Color(1, 1, 1, 0.5 * grown), 1.2, true)
	for i in mini(_cracks, 9):
		var from := a + s * Vector2(fposmod(0.31 + i * 0.37, 0.8) + 0.1, fposmod(0.2 + i * 0.29, 0.7) + 0.15)
		var way := Vector2.from_angle(i * 2.3) * 9.0
		_ice.draw_polyline([from - way, from + way.orthogonal() * 0.35, from + way], Color(1, 1, 1, 0.95), 1.1, true)
	# Shakes just before it breaks by itself.
	_ice.position.x = sin(_state_time * 70.0) * 1.2 if _state_time > FREEZE_TIME - 0.45 else 0.0
