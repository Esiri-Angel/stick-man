class_name BlossomStorm
extends Node2D
## Flower petals that fly round the Captain faster and faster, then burst out in every direction.
## Only pictures: the hits are in captain.gd.

const BURST := 0.6
const PINKS: Array[Color] = [Color("ffd3e6"), Color("ff9fc8"), Color("fff4fa"), Color("d9b8ff")]

var captain: Captain
var wide := 100.0
## Seconds of flying round before the burst.
var spin := 0.7
## The half that is behind the Captain, so the petals really go round him.
var behind := false

var _age := 0.0
var _petals: Array[Dictionary] = []


static func swirl(round: Captain, size: float, seconds: float) -> void:
	for back: bool in [true, false]:
		var storm := BlossomStorm.new()
		storm.captain = round
		storm.wide = size
		storm.spin = seconds
		storm.behind = back
		storm.add_to_group(&"blasts")
		round.get_parent().add_child(storm)
		if back:
			round.get_parent().move_child(storm, round.get_index())
		else:
			storm.z_index = 60
		storm.global_position = round.global_position


## One petal: round at the front, pointed at the back.
static func petal(on: CanvasItem, at: Vector2, angle: float, size: float, flat: float, colour: Color) -> void:
	on.draw_set_transform(at, angle, Vector2(size, size * maxf(0.2, absf(flat))))
	on.draw_colored_polygon(PackedVector2Array([Vector2(-1.2, 0), Vector2(-0.3, -0.55), Vector2(0.6, -0.5), Vector2(1.0, 0), Vector2(0.6, 0.5), Vector2(-0.3, 0.55)]), colour)
	on.draw_set_transform(Vector2.ZERO)


func _ready() -> void:
	# The same petals in both halves.
	seed(int(global_position.x) + 7)
	for i in 130:
		_petals.append({turn = randf() * TAU, out = randf_range(0.3, 1.0), high = randf_range(-92.0, 4.0), speed = randf_range(8.0, 13.0), size = randf_range(4.0, 8.0), tilt = randf() * TAU, colour = PINKS[i % PINKS.size()]})
	randomize()


func _process(delta: float) -> void:
	if Effects.hitstop <= 0.0:
		_age += delta
	if _age > spin + BURST or not is_instance_valid(captain):
		queue_free()
		return
	if captain.move != &"blossom_storm" and _age < spin:
		# He was stopped: the petals just fall away.
		_age = spin
	if _age < spin:
		global_position = captain.global_position
	queue_redraw()


func _draw() -> void:
	var out := clampf(_age / 0.25, 0.0, 1.0)
	var burst := clampf((_age - spin) / BURST, 0.0, 1.0)
	var fade := out * (1.0 - burst * burst)
	var fling := 1.0 - pow(1.0 - burst, 3.0)
	for p in _petals:
		var turn: float = p.turn + p.speed * minf(_age, spin) + fling * 0.8
		if (sin(turn) < 0.0) != behind:
			continue
		var far: float = wide * p.out * lerpf(1.35, 0.8, minf(1.0, _age / spin)) * (1.0 + fling * 2.4)
		var at := Vector2(cos(turn) * far, p.high + sin(turn) * far * 0.2 - fling * 30.0 * p.out)
		var way := Vector2(-sin(turn), cos(turn) * 0.2).angle() if burst <= 0.0 else at.angle()
		petal(self, at, way + sin(_age * 9.0 + p.tilt) * 0.5, p.size * (0.8 if behind else 1.1), sin(_age * 11.0 + p.tilt), Color(p.colour, fade * (0.55 if behind else 1.0)))
	# Lines of wind carry them.
	for i in 5:
		var start := _age * 11.0 + i * 1.7
		draw_set_transform(Vector2(0, -8.0 - i * 16.0), 0.0, Vector2(1.0, 0.2))
		var half := 0.0 if not behind else PI
		draw_arc(Vector2.ZERO, wide * (0.75 + 0.06 * i) * (1.0 + fling * 1.8), half + fposmod(start, PI) * 0.4, half + fposmod(start, PI) * 0.4 + 1.8, 20, Color(1, 0.9, 0.97, fade * 0.45), 2.4, true)
	draw_set_transform(Vector2.ZERO)
