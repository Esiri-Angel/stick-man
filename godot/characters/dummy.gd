class_name PracticeDummy
extends CharacterBody2D
## Takes hits, falls, gets up and walks back to its spot. It never fights back.

enum State { IDLE, HURT, AIR, DOWN, GET_UP }

@export var gravity := 1500.0

## Small hits cannot lift anyone above this.
const JUGGLE_HEIGHT := 95.0

var state := State.IDLE
var facing := -1.0

var _state_time := 0.0
var _flash := 0.0
var _bounced := false
var _burn := 0.0
var _ground := 0.0
var _slammed := false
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


func is_down() -> bool:
	return state == State.DOWN or state == State.GET_UP


## Burns for a few seconds, losing a little health each second.
func set_alight() -> void:
	_burn = 4.0


func is_airborne() -> bool:
	return state == State.AIR and global_position.y < -10.0


## A negative "up" drives the dummy down into the ground.
func take_hit(_damage: int, push: float, up: float, on_head: bool, knock: bool) -> void:
	_flash = 0.12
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
	_state_time += delta
	_flash -= delta
	if _burn > 0.0:
		if floorf(_burn) != floorf(_burn - delta) and _burn < 3.99:
			Effects.number(global_position - Vector2(0, 66), "2", Color("ffad70"))
		_burn -= delta
		if randf() < 0.5:
			Effects.flames(global_position - Vector2(0, 14 if is_down() else 34))
	velocity.y += gravity * _pull * delta
	var falling_speed := velocity.y
	move_and_slide()
	match state:
		State.HURT:
			velocity.x *= exp(-7.0 * delta)
			if _state_time > 0.34:
				_go(State.IDLE)
		State.AIR:
			if is_on_floor() and falling_speed > 0.0 and _state_time > 0.03:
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
	state = next
	_state_time = 0.0


func _draw() -> void:
	var drop := maxf(0.0, -global_position.y)
	var size := maxf(0.25, 1.0 - drop / 140.0)
	draw_set_transform(Vector2(0, drop + 1.5), 0.0, Vector2(1.0, 0.21))
	draw_circle(Vector2.ZERO, 15.0 * size, Color(0, 0, 0, 0.38 * size), true, -1.0, true)
