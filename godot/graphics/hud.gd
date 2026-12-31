class_name HUD
extends Control
## The fight display: health, energy, combo counter and the K.O. banner.

signal knocked_out

const TEAL := Color("46e6d1")
const GOLD := Color("ffd76a")

var room: Node2D
## Practice health. The dummy itself never falls: this is only what the bar shows.
var full := 600.0
var left := 600.0
## Seconds left in a trial, or below 0 when there is none.
var clock := -1.0
var damage := 0
var best := 0

var _ghost := 600.0
var _quiet := 10.0
var _ko := 0.0
var _shake := 0.0
var _energy := 0.0
var _pop := 0.0
var _rank_pop := 0.0
var _hits := 0
var _shown_hits := 0
var _fade := 0.0
var _word := ""
var _age := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Effects.impact.connect(_on_impact)


func refill(amount := 600.0) -> void:
	full = amount
	left = amount
	_ghost = amount
	_quiet = 10.0
	_ko = 0.0
	damage = 0
	best = 0


func _on_impact(_at: Vector2, power: int, _way: float, dealt: int, who: Node2D) -> void:
	if dealt <= 0 or (who and who != room.dummy):
		return
	_quiet = 0.0
	damage += dealt
	_shake = maxf(_shake, 1.0 + power * 2.0)
	if left <= 0.0:
		return
	left = maxf(0.0, left - dealt)
	if left <= 0.0:
		_ko = 1.5
		knocked_out.emit()


func _process(delta: float) -> void:
	_age += delta
	_quiet += delta
	_ko = maxf(0.0, _ko - delta)
	_shake = move_toward(_shake, 0.0, delta * 14.0)
	if clock < 0.0 and ((left <= 0.0 and _ko <= 0.0) or (left > 0.0 and _quiet > 2.5)):
		left = move_toward(left, full, delta * full * 1.6)
	if _quiet > 0.35:
		_ghost = move_toward(_ghost, left, delta * full * 0.6)
	_ghost = maxf(_ghost, left)
	var charge: float = clampf(room.captain._charge / Captain.FULL_CHARGE, 0.0, 1.0) if room.captain._charge_move else 0.0
	_energy = lerpf(_energy, charge, 1.0 - exp(-18.0 * delta))
	_hits = room._hits
	if _hits > _shown_hits:
		_pop = 1.0
	if _hits > 1:
		_shown_hits = _hits
		_fade = 1.0
	else:
		_fade = maxf(0.0, _fade - delta * 3.0)
		if _fade <= 0.0:
			_shown_hits = 0
	best = maxi(best, _hits)
	var word: String = room._rank()[1]
	if word and word != _word:
		_rank_pop = 1.0
	if word or _shown_hits == 0:
		_word = word
	_pop = maxf(0.0, _pop - delta * 6.0)
	_rank_pop = maxf(0.0, _rank_pop - delta * 3.5)
	queue_redraw()


## A slanted bar. way is 1 when it fills to the right, -1 to the left.
func _slab(at: Vector2, wide: float, tall: float, way: float) -> PackedVector2Array:
	var lean := tall * 0.45
	return PackedVector2Array([at + Vector2(lean * way, 0), at + Vector2((wide + lean) * way, 0), at + Vector2(wide * way, tall), at + Vector2(0, tall)])


func _bar(at: Vector2, wide: float, tall: float, way: float, part: float, ghost: float, low: Color, high: Color) -> void:
	draw_colored_polygon(_slab(at + Vector2(-3 * way, -2), wide + 6, tall + 4, way), Color(0.02, 0.03, 0.08, 0.82))
	draw_colored_polygon(_slab(at, wide, tall, way), Color(0.12, 0.14, 0.24, 0.9))
	if ghost > part + 0.002:
		draw_colored_polygon(_slab(at, wide * ghost, tall, way), Color(1, 1, 1, 0.9))
	if part > 0.004:
		var shape := _slab(at, wide * part, tall, way)
		draw_polygon(shape, PackedColorArray([low, high, high, low]))
		draw_colored_polygon(_slab(at + Vector2(tall * 0.27 * way, tall * 0.12), maxf(1.0, wide * part - 1.0), tall * 0.26, way), Color(1, 1, 1, 0.32))
		# A glint that runs along it now and then.
		var run := fposmod(_age * 0.45, 1.6)
		if run < part and part - run > 0.06:
			draw_colored_polygon(_slab(at + Vector2(wide * run * way, 0), wide * 0.05, tall, way), Color(1, 1, 1, 0.35))
	var rim := _slab(at, wide, tall, way)
	rim.append(rim[0])
	draw_polyline(rim, Color(0.85, 0.93, 1.0, 0.75), 1.0, true)


func _words(at: Vector2, text: String, size_px: int, colour: Color, align := HORIZONTAL_ALIGNMENT_LEFT, wide := 200.0) -> void:
	var font := UITheme.heading()
	draw_string_outline(font, at, text, align, wide, size_px, maxi(4, size_px / 5), Color(0.02, 0.03, 0.09, colour.a))
	draw_string(font, at, text, align, wide, size_px, colour)


func _draw() -> void:
	var wide := minf(196.0, size.x * 0.3)
	# The Captain.
	var at := Vector2(18, 63)
	_words(at + Vector2(2, -5), "THE CAPTAIN", 12, Color.WHITE)
	_bar(at, wide, 11, 1.0, 1.0, 1.0, Color("12b8a6"), Color("7dfbe6"))
	var glow := PowerUp.colour_at(_energy, false) if _energy > 0.02 else Color("ffb31f")
	_bar(at + Vector2(0, 16), wide * 0.68, 5, 1.0, _energy, _energy, glow.darkened(0.25), glow)
	if _energy > 0.97:
		PowerUp.light(self, at + Vector2(wide * 0.68, 18), Vector2(34, 16), Color(glow, 0.7))
		_words(at + Vector2(wide * 0.68 + 8, 23), "FULL", 9, glow.lightened(0.4))
	# Whoever he is fighting.
	if room.dummy.is_inside_tree():
		var spot := Vector2(size.x - 18, 63) + Vector2(sin(_age * 90.0), cos(_age * 71.0)) * _shake
		_words(spot + Vector2(-202, -5), "PRACTICE DUMMY", 12, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
		var part := left / full
		var high := Color("ff5470").lerp(Color("ffd76a"), clampf(part * 1.5 - 0.3, 0.0, 1.0))
		_bar(spot, wide, 11, -1.0, part, _ghost / full, Color("ff3d63"), high)
	if clock >= 0.0:
		var hurry := clock < 10.0
		var beat := 1.0 + (0.18 * maxf(0.0, 1.0 - fposmod(clock, 1.0) * -1.0 - 0.6) if hurry else 0.0)
		_words(Vector2(size.x / 2.0 - 60, 68), "%d" % ceili(clock), int(30 * beat), Color("ff6b7a") if hurry else Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 120)
	_draw_combo()
	if _ko > 0.0:
		_draw_ko()


func _draw_combo() -> void:
	if _shown_hits < 2:
		return
	var rank: Array = room.RANKS[0]
	var colour := Color.WHITE
	for r: Array in room.RANKS:
		if _shown_hits >= r[0]:
			colour = Color(r[2] as String)
	var big := 34 + mini(_shown_hits, 25) / 2
	var grow := 1.0 + 0.55 * _pop * _pop
	var right := size.x - 22.0
	var y := 122.0
	draw_colored_polygon(PackedVector2Array([Vector2(right - 118, y - 32), Vector2(size.x, y - 32), Vector2(size.x, y + 8), Vector2(right - 134, y + 8)]), Color(0.02, 0.03, 0.09, 0.42 * _fade))
	PowerUp.light(self, Vector2(right - 82, y - 12), Vector2(60, 34) * grow, Color(colour, 0.28 * _fade))
	draw_set_transform(Vector2(right - 52, y), -0.05, Vector2.ONE * grow)
	_words(Vector2(-100, 0), str(_shown_hits), big, Color(colour, _fade), HORIZONTAL_ALIGNMENT_RIGHT, 100)
	draw_set_transform(Vector2.ZERO)
	_words(Vector2(right - 46, y - 1), "HITS", 15, Color(1, 1, 1, _fade))
	# How long is left to keep it going.
	var time := clampf(room._hit_time / 1.6, 0.0, 1.0)
	draw_colored_polygon(_slab(Vector2(right, y + 11), 118, 3, -1.0), Color(0.02, 0.03, 0.09, 0.7 * _fade))
	if time > 0.01:
		draw_colored_polygon(_slab(Vector2(right, y + 11), 118 * time, 3, -1.0), Color(colour, _fade))
	if _word:
		var jump := 1.0 + 1.3 * _rank_pop * _rank_pop
		draw_set_transform(Vector2(right - 60, y + 34), -0.05, Vector2.ONE * jump)
		_words(Vector2(-100, 0), _word + "!", 18, Color(colour, _fade), HORIZONTAL_ALIGNMENT_CENTER, 200)
		draw_set_transform(Vector2.ZERO)


func _draw_ko() -> void:
	var t := 1.5 - _ko
	var enter := 1.0 - pow(1.0 - clampf(t / 0.16, 0.0, 1.0), 3.0)
	var leave := clampf(_ko / 0.3, 0.0, 1.0)
	var y := size.y * 0.42
	var half := 42.0 * enter * leave
	draw_colored_polygon(PackedVector2Array([Vector2(0, y - half + 14), Vector2(size.x, y - half - 14), Vector2(size.x, y + half - 14), Vector2(0, y + half + 14)]), Color(0.02, 0.03, 0.09, 0.78 * leave))
	for side: float in [-1.0, 1.0]:
		draw_line(Vector2(0, y + half * side + 14), Vector2(size.x, y + half * side - 14), Color(GOLD, leave), 3.0, true)
	var grow := lerpf(3.0, 1.0, enter) + t * 0.05
	PowerUp.light(self, Vector2(size.x / 2.0, y), Vector2(210, 90), Color(1.0, 0.6, 0.2, 0.45 * leave))
	draw_set_transform(Vector2(size.x / 2.0, y + 24), -0.045, Vector2.ONE * grow)
	_words(Vector2(-200, 0), "K.O.", 72, Color(1, 1, 1, leave), HORIZONTAL_ALIGNMENT_CENTER, 400)
	draw_set_transform(Vector2.ZERO)
