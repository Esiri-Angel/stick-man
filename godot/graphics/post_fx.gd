class_name PostFX
extends CanvasLayer
## Glow, grade, shock waves and hit jolts over the game, under the buttons.

var _rect := ColorRect.new()
var _full := ShaderMaterial.new()
var _light := ShaderMaterial.new()
var _waves: Array[Dictionary] = []
var _jolt := 0.0
var _rush := 0.0
var _at := Vector2.ZERO
var _wash := Color(0, 0, 0, 0)
var _heat := 0.0
var _heat_at := Vector2.ZERO


func _ready() -> void:
	layer = 1
	_full.shader = preload("res://graphics/screen.gdshader")
	_light.shader = preload("res://graphics/vignette.gdshader")
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rect)
	Effects.impact.connect(_on_impact)
	apply()


func apply() -> void:
	_rect.visible = GFX.level > GFX.LOW
	_rect.material = _full if GFX.level >= GFX.HIGH else _light


## power: 0 a light hit, 1 heavy, 2 a finisher or a slam.
func _on_impact(at: Vector2, power: int, _way: float, _damage: int, _who: Node2D) -> void:
	if power <= 0:
		return
	_at = at
	_wash = Color(Effects.accent if power == 1 else Color("ffb347"), 0.5 if power == 1 else 0.85)
	_jolt = maxf(_jolt, 0.012 if power > 1 else 0.006)
	_rush = maxf(_rush, 0.02 if power > 1 else 0.0)
	_waves.append({at = at, age = 0.0, life = 0.45 if power > 1 else 0.3, strength = 0.028 if power > 1 else 0.012})
	while _waves.size() > 2:
		_waves.pop_front()


func _process(delta: float) -> void:
	if _rect.material != _full or not _rect.visible:
		_waves.clear()
		return
	var view := get_viewport()
	var size := view.get_visible_rect().size
	var to_uv := func(world: Vector2) -> Vector2: return (view.canvas_transform * world) / size
	_jolt = maxf(0.0, _jolt - delta * 0.07)
	_rush = maxf(0.0, _rush - delta * 0.16)
	_wash.a = maxf(0.0, _wash.a - delta * 3.2)
	_full.set_shader_parameter(&"wash", _wash)
	var hot := _fire_at()
	if hot != Vector2.INF:
		_heat_at = hot
	_heat = move_toward(_heat, 0.0 if hot == Vector2.INF else 1.0, delta * 3.0)
	var middle_of_heat: Vector2 = to_uv.call(_heat_at)
	_full.set_shader_parameter(&"heat", Vector4(middle_of_heat.x, middle_of_heat.y, 0.42, 0.0026 * _heat))
	var ultra := GFX.level == GFX.ULTRA
	_full.set_shader_parameter(&"glow", 0.65 if ultra else 0.5)
	_full.set_shader_parameter(&"aspect", size.x / size.y)
	_full.set_shader_parameter(&"aberration", _jolt)
	_full.set_shader_parameter(&"blur", _rush if ultra else 0.0)
	_full.set_shader_parameter(&"hit_at", to_uv.call(_at))
	for i in 2:
		var wave := Vector4.ZERO
		if i < _waves.size():
			var w := _waves[i]
			w.age += delta
			var k: float = clampf(w.age / w.life, 0.0, 1.0)
			var middle: Vector2 = to_uv.call(w.at)
			wave = Vector4(middle.x, middle.y, 0.02 + 0.42 * (1.0 - (1.0 - k) * (1.0 - k)), w.strength * (1.0 - k))
		_full.set_shader_parameter(&"wave_a" if i == 0 else &"wave_b", wave)
	_waves = _waves.filter(func(w: Dictionary) -> bool: return w.age < w.life)


## The middle of whatever is burning, or INF when nothing is.
func _fire_at() -> Vector2:
	for power in get_tree().get_nodes_in_group(&"blasts"):
		if power is WeaponPower and is_instance_valid(power.captain) and (power is FirePower or power.shades[2] == Shine.FIRE[2]):
			return power.captain.global_position + Vector2(power.way * 80.0, -50)
	for foe: Node2D in get_tree().get_nodes_in_group(&"foes"):
		if foe is PracticeDummy and foe._burn > 0.0:
			return foe.global_position - Vector2(0, 45)
	return Vector2.INF
