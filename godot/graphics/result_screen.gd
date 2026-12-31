class_name ResultScreen
extends CanvasLayer
## Victory or defeat at the end of a trial.

signal again
signal leave

var _art := Control.new()
var _row := HBoxContainer.new()
var _won := true
var _lines: Array = []
var _age := 0.0


func _ready() -> void:
	layer = 4
	visible = false
	_art.set_anchors_preset(Control.PRESET_FULL_RECT)
	_art.draw.connect(_paint)
	add_child(_art)
	_row.theme = UITheme.make()
	_row.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_row.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_row.offset_top = -72
	_row.offset_bottom = -32
	_row.add_theme_constant_override(&"separation", 14)
	add_child(_row)
	for choice: Array in [["TRY AGAIN", again], ["PRACTICE", leave]]:
		var button := Button.new()
		button.text = choice[0]
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(140, 38)
		button.add_theme_font_override(&"font", UITheme.heading())
		button.add_theme_font_size_override(&"font_size", 16)
		if choice[0] == "TRY AGAIN":
			UITheme.strong(button)
		button.pressed.connect(func() -> void:
			visible = false
			(choice[1] as Signal).emit())
		_row.add_child(button)


## lines: pairs of a name and what it was, such as ["Best combo", "24"].
func open(won: bool, lines: Array) -> void:
	_won = won
	_lines = lines
	_age = 0.0
	visible = true
	Effects.sound(&"cheer" if won else &"heavy")


func _process(delta: float) -> void:
	if visible:
		_age += delta
		_row.modulate.a = clampf((_age - 0.9) / 0.3, 0.0, 1.0)
		_art.queue_redraw()


func _paint() -> void:
	var view := _art.size
	var main := Color("ffd76a") if _won else Color("ff5470")
	var enter := 1.0 - pow(1.0 - clampf(_age / 0.35, 0.0, 1.0), 3.0)
	_art.draw_rect(Rect2(Vector2.ZERO, view), Color(0.02, 0.03, 0.09, 0.72 * enter) if _won else Color(0.1, 0.01, 0.05, 0.78 * enter))
	var middle := Vector2(view.x / 2.0, view.y * 0.33)
	if _won:
		for i in 18:
			# Rays that turn slowly behind the word.
			var a := i * TAU / 18.0 + _age * 0.12
			var b := a + TAU / 36.0
			_art.draw_polygon(PackedVector2Array([middle, middle + Vector2.from_angle(a) * 620.0, middle + Vector2.from_angle(b) * 620.0]), PackedColorArray([Color(main, 0.34 * enter), Color(main, 0.0), Color(main, 0.0)]))
	else:
		for i in 34:
			var x := fposmod(i * 97.0, view.x)
			var y := fposmod(i * 61.0 + _age * 520.0, view.y + 40.0) - 20.0
			_art.draw_line(Vector2(x, y), Vector2(x - 5, y + 26), Color(1.0, 0.5, 0.6, 0.3 * enter), 1.6, true)
	var half := 50.0 * enter
	_art.draw_colored_polygon(PackedVector2Array([middle + Vector2(-view.x, -half + 26), middle + Vector2(view.x, -half - 26), middle + Vector2(view.x, half - 26), middle + Vector2(-view.x, half + 26)]), Color(0.02, 0.03, 0.09, 0.85))
	for side: float in [-1.0, 1.0]:
		_art.draw_line(middle + Vector2(-view.x, half * side + 26), middle + Vector2(view.x, half * side - 26), main, 3.0, true)
	PowerUp.light(_art, middle, Vector2(280, 90), Color(main, 0.35 * enter))
	var font := UITheme.heading()
	_art.draw_set_transform(middle + Vector2(0, 24), -0.04, Vector2.ONE * (lerpf(2.6, 1.0, enter) + minf(_age, 4.0) * 0.012))
	var word := "VICTORY" if _won else "DEFEAT"
	_art.draw_string_outline(font, Vector2(-300, 0), word, HORIZONTAL_ALIGNMENT_CENTER, 600, 66, 14, Color(0.02, 0.03, 0.09))
	_art.draw_string(font, Vector2(-300, 0), word, HORIZONTAL_ALIGNMENT_CENTER, 600, 66, Color.WHITE if _won else Color("ffb3c0"))
	_art.draw_set_transform(Vector2.ZERO)
	for i in _lines.size():
		var show := clampf((_age - 0.45 - i * 0.14) / 0.2, 0.0, 1.0)
		var y := view.y * 0.33 + 86.0 + i * 25.0
		var x := view.x / 2.0 - 130.0 + (1.0 - show) * 60.0
		_art.draw_colored_polygon(PackedVector2Array([Vector2(x + 6, y - 15), Vector2(x + 266, y - 15), Vector2(x + 260, y + 6), Vector2(x, y + 6)]), Color(0.05, 0.08, 0.18, 0.85 * show))
		_art.draw_string(font, Vector2(x + 14, y), _lines[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.75, 0.83, 1.0, show))
		_art.draw_string(font, Vector2(x + 100, y), _lines[i][1], HORIZONTAL_ALIGNMENT_RIGHT, 150, 15, Color(main, show))
