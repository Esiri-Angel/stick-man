extends Node2D
## The practice room: plain floor, a dummy, slow motion and the names of your moves.

const SPEEDS := {"normal": 1.0, "half": 0.5, "slow": 0.2}
const ROOM := 1600
## Words for long combos: hits needed, word, colour.
const RANKS := [[5, "NICE", "7ef9e5"], [10, "GREAT", "c084fc"], [15, "EPIC", "ffd76a"], [25, "LEGENDARY", "ff7a86"]]

var _speed := 0
var _hits := 0
var _hit_time := 0.0
var _trail: PackedStringArray = []
var _trail_time := 0.0

@onready var captain: Captain = $Captain
@onready var dummy: PracticeDummy = $Dummy
@onready var _captain_start := captain.position
@onready var _dummy_start := dummy.position


func _ready() -> void:
	%Speed.pressed.connect(_change_speed)
	%DummyButton.pressed.connect(_toggle_dummy)
	%Reset.pressed.connect(_reset)
	%Keys.visible = not DisplayServer.is_touchscreen_available()
	captain.move_started.connect(_on_move_started)
	captain.hit_landed.connect(_on_hit_landed)
	_set_speed(0)


func _physics_process(delta: float) -> void:
	_hit_time -= delta
	if _hit_time <= 0.0:
		_hits = 0
	if not captain.move and not captain.air_move:
		_trail_time -= delta
	%Moves.text = "  ›  ".join(_trail) if _trail_time > 0.0 else ""
	%Hits.text = "%d hits" % _hits if _hits > 1 else ""
	%Rank.text = _rank()[1]
	%Rank.modulate = Color(_rank()[2])
	for label: Label in [%Hits, %Rank]:
		label.pivot_offset = label.size / 2.0
		label.scale = label.scale.lerp(Vector2.ONE, 1.0 - exp(-12.0 * delta / Engine.time_scale))


func _on_move_started(title: String) -> void:
	if _trail_time <= 0.0:
		_trail.clear()
	_trail.append(title)
	if _trail.size() > 6:
		_trail.remove_at(0)
	_trail_time = 1.6


func _on_hit_landed() -> void:
	_hits += 1
	_hit_time = 1.6
	%Hits.scale = Vector2.ONE * 1.35
	for rank: Array in RANKS:
		if rank[0] == _hits:
			%Rank.scale = Vector2.ONE * 2.2


func _rank() -> Array:
	var best := [0, "", "ffffff"]
	for rank: Array in RANKS:
		if _hits >= rank[0]:
			best = rank
	return best


func _change_speed() -> void:
	_set_speed((_speed + 1) % SPEEDS.size())


func _set_speed(index: int) -> void:
	_speed = index
	var title: String = SPEEDS.keys()[index]
	Effects.base_speed = SPEEDS[title]
	%Speed.text = "Speed: " + title


func _toggle_dummy() -> void:
	if dummy.is_inside_tree():
		remove_child(dummy)
		%DummyButton.text = "Dummy: off"
	else:
		add_child(dummy)
		dummy.position = _dummy_start
		%DummyButton.text = "Dummy: on"


func _reset() -> void:
	Effects.clear()
	captain.position = _captain_start
	captain.velocity = Vector2.ZERO
	dummy.position = _dummy_start
	dummy.velocity = Vector2.ZERO


func _exit_tree() -> void:
	Effects.base_speed = 1.0
	if not dummy.is_inside_tree():
		dummy.queue_free()


func _draw() -> void:
	draw_rect(Rect2(-2000, 0, ROOM + 4000, 2000), Color("3a3e4a"))
	draw_rect(Rect2(-2000, 0, ROOM + 4000, 1.5), Color("5b6070"))
	for x in range(0, ROOM + 1, 100):
		draw_rect(Rect2(x - 0.5, 0, 1, 12 if x % 500 == 0 else 6), Color("5b6070"))
