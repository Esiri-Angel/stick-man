class_name WeaponPower
extends Node2D
## A weapon power that plays out on its own once it starts, such as the rope dart let loose
## or the temple bell. Each is one of these with its own script.

var captain: Captain
var data: Dictionary
var shades: Array[Color] = []
var way := 1.0
var _age := 0.0


static func begin(from: Captain, move_data: Dictionary) -> void:
	var power: WeaponPower
	match move_data.special:
		&"orbit": power = RopeOrbit.new()
		&"reel": power = RopeReel.new()
		&"serpents": power = RopeSerpents.new()
		&"wreck": power = RopeWreck.new()
		&"monks": power = StaffMonks.new()
		&"mountain": power = StaffMountain.new()
		&"bell": power = StaffBell.new()
		&"comet": power = StaffComet.new()
		&"volcano": power = MaulVolcano.new()
		&"fault": power = MaulFault.new()
		&"fist": power = MaulFist.new()
		&"pitch": power = MaulPitch.new()
		&"drum": power = ChuckDrum.new()
		&"pinball": power = ChuckPinball.new()
		&"chopper": power = ChuckChopper.new()
		&"delayed": power = ChuckDelayed.new()
		&"needles": power = SaiNeedles.new()
		&"wallpin": power = SaiWallPin.new()
		&"trident": power = SaiTrident.new()
		&"star": power = SaiStar.new()
		&"anvil": power = AxeAnvil.new()
		&"bull": power = AxeBull.new()
		&"catapult": power = AxeCatapult.new()
		&"swing": power = AxeSwing.new()
		&"ragdoll": power = SickleRagdoll.new()
		&"curling": power = SickleCurling.new()
		&"glacier": power = SickleGlacier.new()
		&"moonshot": power = SickleMoonshot.new()
		&"tiger": power = MacheteTiger.new()
		&"vine": power = MacheteVine.new()
		&"phoenix": power = MachetePhoenix.new()
		&"fireworks": power = MacheteFireworks.new()
		&"mfire": power = MagicFire.new()
		&"fgreat": power = FireGreat.new()
		&"feagle": power = FireEagle.new()
		&"ferupt": power = FireErupt.new()
		&"fsun": power = FireSun.new()
		&"mtime": power = MagicTime.new()
		&"mbless": power = MagicBless.new()
		&"mclone", &"mraise": power = MagicAllies.new()
		&"mvoid": power = MagicVoid.new()
		&"mwind": power = MagicWind.new()
		&"mbolt": power = MagicBolt.new()
		&"tstorm": power = BoltStorm.new()
		&"tflash": power = BoltFlash.new()
		&"tcage": power = BoltCage.new()
		&"tspear": power = BoltSpear.new()
		&"wrazor": power = WindRazor.new()
		&"wdrill": power = WindDrill.new()
		&"wgeyser": power = WindGeyser.new()
		&"wtwister": power = WindTwister.new()
	power.captain = from
	power.data = move_data
	power.way = from.facing
	power.shades = Shine.of(from.weapon)
	power.z_index = 40
	power.add_to_group(&"blasts")
	from.get_parent().add_child(power)
	from.figure.empty_hands = move_data.special in [&"orbit", &"reel", &"serpents", &"wreck"]
	power.start()


func _exit_tree() -> void:
	if is_instance_valid(captain):
		captain.figure.empty_hands = false


func _physics_process(delta: float) -> void:
	if not is_instance_valid(captain):
		queue_free()
		return
	queue_redraw()
	if Effects.hitstop > 0.0:
		return
	_age += delta
	run()


func start() -> void:
	pass


func run() -> void:
	pass


func paint() -> void:
	pass


func _draw() -> void:
	draw_set_transform_matrix(get_global_transform().affine_inverse())
	paint()
	draw_set_transform(Vector2.ZERO)


## Where his throwing hand is.
func hand() -> Vector2:
	var figure := captain.figure
	return captain.global_position + figure.figure_transform() * Stickman.solve(figure.read_pose()).hand_f


func cord(from: Vector2, to: Vector2, sag: float, wave := 0.0) -> void:
	var side := (to - from).orthogonal().normalized()
	var points := PackedVector2Array()
	for i in 21:
		var s := i / 20.0
		points.append(from.lerp(to, s) + Vector2(0, sin(PI * s) * sag) + side * sin(s * 16.0 - _age * 30.0) * wave * sin(PI * s))
	draw_polyline(points, Color(shades[2], 0.4), 11.0, true)
	draw_polyline(points, shades[1], 5.0, true)
	draw_polyline(points, Color.WHITE, 1.8, true)


func dart(at: Vector2, dir: Vector2, size: float) -> void:
	PowerUp.light(self, at, Vector2.ONE * 34.0 * size, Color(shades[1], 0.6))
	var ahead := dir.normalized() * size
	var side := ahead.orthogonal()
	draw_colored_polygon(PackedVector2Array([at + ahead * 24.0, at + side * 9.0, at - ahead * 9.0, at - side * 9.0]), shades[1])
	draw_colored_polygon(PackedVector2Array([at + ahead * 19.0, at + side * 4.0, at - ahead * 4.0, at - side * 4.0]), Color.WHITE)
	Shine.sparkle(self, at + ahead * 22.0, 13.0 * size, Color.WHITE, _age * 16.0)


## One sai, pointing along dir: the long middle prong and the two curled ones.
func sai(at: Vector2, dir: Vector2, size: float, alpha := 1.0) -> void:
	var f := dir.normalized() * size
	var s := f.orthogonal()
	var steel := Color(shades[1], alpha)
	var white := Color(1, 1, 1, alpha)
	draw_line(at - f * 20.0, at - f * 8.0, Color(shades[2], alpha), 6.0 * size, true)
	for side: float in [-1.0, 1.0]:
		var prong := PackedVector2Array([at - f * 7.0, at - f * 5.0 + s * side * 9.0, at + f * 9.0 + s * side * 10.0])
		draw_polyline(prong, steel, 3.6 * size, true)
	draw_colored_polygon(PackedVector2Array([at - f * 8.0 + s * 3.4, at + f * 26.0, at - f * 8.0 - s * 3.4]), steel)
	draw_line(at - f * 6.0, at + f * 22.0, white, 1.8 * size, true)


## A tail of light along the places something has just been.
func tail(points: PackedVector2Array, wide: float) -> void:
	for i in points.size() - 1:
		var s := 1.0 - float(i) / points.size()
		draw_line(points[i], points[i + 1], Color(shades[2], 0.55 * s), wide * s, true)
		draw_line(points[i], points[i + 1], Color(shades[1], 0.85 * s), wide * 0.55 * s, true)
		draw_line(points[i], points[i + 1], Color(1, 1, 1, 0.8 * s), wide * 0.16 * s, true)


## The one a power takes hold of: the nearest in reach, broken out of any ice, and he turns to them.
func grab() -> Node2D:
	var foe := nearest(float(data.reach))
	if not foe:
		return null
	if foe.is_frozen():
		foe.shatter()
	var side := signf(foe.global_position.x - captain.global_position.x)
	if side:
		way = side
		captain.facing = side
	return foe


## The x of the wall on one side, no further off than far.
func wall_x(side: float, far := 270.0) -> float:
	var from := captain.global_position - Vector2(0, 40)
	var hit := captain.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from, from + Vector2(side * far, 0), 1))
	return hit.position.x if hit else from.x + side * far


## Whoever stands nearest within reach, in front only if asked.
func nearest(within: float, ahead_only := false) -> Node2D:
	var best: Node2D = null
	for foe: Node2D in captain.foes():
		var gap: float = foe.global_position.x - captain.global_position.x
		if ahead_only and gap * way < -20.0:
			continue
		if absf(gap) < within:
			within = absf(gap)
			best = foe
	return best
