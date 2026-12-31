extends Control
## On-screen stick and buttons for phones. They press the same actions as the keyboard.

const STICK_REACH := 40.0
## Push the stick up past the first number to jump. It has to drop below the second to jump again.
const JUMP_AT := 0.6
const JUMP_AGAIN_AT := 0.4
## Pull the stick down past this for "down" moves.
const DOWN_AT := 0.55

## Each button: how far from the bottom right corner, its size and its action.
const BUTTONS: Array[Dictionary] = [
	{action = &"punch", text = "PUNCH", from_corner = Vector2(118, 46), size = 32.0},
	{action = &"kick", text = "KICK", from_corner = Vector2(48, 92), size = 32.0},
	{action = &"dodge", text = "DODGE", from_corner = Vector2(186, 40), size = 26.0},
	{action = &"jump", text = "JUMP", from_corner = Vector2(122, 118), size = 27.0},
	{action = &"magic", text = "MAGIC", from_corner = Vector2(52, 172), size = 27.0},
]

## Finger numbers can be anything, even below 0, so this says whether the stick is held.
var _stick_held := false
var _stick_finger := 0
var _stick_from := Vector2.ZERO
var _stick := Vector2.ZERO
var _stick_jump := false
var _fingers: Dictionary[int, StringName] = {}
var _web_touch: JavaScriptObject
var _web_pointer: JavaScriptObject
var _pointers: Dictionary[int, bool] = {}


func _ready() -> void:
	visible = DisplayServer.is_touchscreen_available()
	set_process_input(visible)
	if OS.has_feature("web"):
		# The engine can miss a finger being lifted, so ask the page which fingers are really there.
		_web_touch = JavaScriptBridge.create_callback(_on_web_touch)
		_web_pointer = JavaScriptBridge.create_callback(_on_web_pointer)
		var page := JavaScriptBridge.get_interface("window")
		for what: String in ["touchstart", "touchmove", "touchend", "touchcancel"]:
			page.addEventListener(what, _web_touch, true)
		for what: String in ["pointerdown", "pointerup", "pointercancel"]:
			page.addEventListener(what, _web_pointer, true)


## Lets go of every finger that the page no longer has.
func _on_web_touch(args: Array) -> void:
	var touches: JavaScriptObject = args[0].touches
	var there: Array[int] = []
	for i: int in touches.length:
		# The engine keeps finger numbers in 32 bits, so big ones turn negative.
		var id := int(touches.item(i).identifier) & 0xffffffff
		there.append(id - 4294967296 if id > 0x7fffffff else id)
	for finger: int in _fingers.keys():
		if not finger in there:
			_finger_up(finger)
	if _stick_held and not _stick_finger in there:
		_finger_up(_stick_finger)


## The browser tells it a second way. When the last finger is gone, everything is let go.
func _on_web_pointer(args: Array) -> void:
	var id := int(args[0].pointerId)
	if args[0].type == "pointerdown":
		_pointers[id] = true
		return
	_pointers.erase(id)
	if _pointers.is_empty():
		_let_go()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_let_go()


func _let_go() -> void:
	for finger: int in _fingers.keys():
		_finger_up(finger)
	if _stick_held:
		_finger_up(_stick_finger)


## Hides the buttons while a menu is open, and lets go of everything.
func set_active(on: bool) -> void:
	on = on and DisplayServer.is_touchscreen_available()
	_let_go()
	visible = on
	set_process_input(on)


func _stick_home() -> Vector2:
	return Vector2(100, size.y - 76)


func _place(button: Dictionary) -> Vector2:
	return size - (button.from_corner as Vector2)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_finger_down(event.index, event.position)
		else:
			_finger_up(event.index)
	elif event is InputEventScreenDrag and _stick_held and event.index == _stick_finger:
		_stick = (event.position - _stick_from).limit_length(STICK_REACH) / STICK_REACH
		_send_stick()


func _finger_down(finger: int, at: Vector2) -> void:
	for button in BUTTONS:
		if at.distance_to(_place(button)) < button.size + 7.0:
			_fingers[finger] = button.action
			Input.action_press(button.action)
			queue_redraw()
			return
	# A new finger always takes over the stick, in case the last one was never let go.
	if at.x < size.x * 0.5 and at.y > size.y * 0.3:
		_stick_held = true
		_stick_finger = finger
		_stick_from = at
		_stick = Vector2.ZERO
		_send_stick()
		queue_redraw()


func _finger_up(finger: int) -> void:
	if _stick_held and finger == _stick_finger:
		_stick_held = false
		_stick = Vector2.ZERO
		_send_stick()
	elif _fingers.has(finger):
		var action := _fingers[finger]
		_fingers.erase(finger)
		if action != &"jump" or not _stick_jump:
			Input.action_release(action)
	queue_redraw()


func _send_stick() -> void:
	for side: Array in [[&"left", -_stick.x], [&"right", _stick.x]]:
		if side[1] > 0.18:
			Input.action_press(side[0], side[1])
		else:
			Input.action_release(side[0])
	if _stick.y > DOWN_AT:
		Input.action_press(&"down")
	else:
		Input.action_release(&"down")
	if not _stick_jump and _stick.y < -JUMP_AT:
		_stick_jump = true
		Input.action_press(&"jump")
	elif _stick_jump and _stick.y > -JUMP_AGAIN_AT:
		_stick_jump = false
		if not &"jump" in _fingers.values():
			Input.action_release(&"jump")
	queue_redraw()


func _draw() -> void:
	var held := _stick_held
	var middle := _stick_from if held else _stick_home()
	_circle(middle, 50.0, false)
	draw_circle(middle + _stick * STICK_REACH, 21.0, Color(1, 1, 1, 0.5), true, -1.0, true)
	# The arrow shows that up is jump.
	var arrow := middle - Vector2(0, 42)
	var bright := Color(1, 1, 1, 0.9 if _stick_jump else 0.4)
	draw_polyline([arrow + Vector2(-7, 5), arrow, arrow + Vector2(7, 5)], bright, 2.0, true)
	arrow = middle + Vector2(0, 42)
	bright.a = 0.9 if _stick.y > DOWN_AT else 0.25
	draw_polyline([arrow + Vector2(-7, -5), arrow, arrow + Vector2(7, -5)], bright, 2.0, true)
	var font := UITheme.heading()
	for button in BUTTONS:
		var at := _place(button)
		_circle(at, button.size, button.action in _fingers.values())
		draw_string(font, at + Vector2(-40, 4), button.text, HORIZONTAL_ALIGNMENT_CENTER, 80, 11, Color("ecebf3"))


func _circle(at: Vector2, radius: float, on: bool) -> void:
	var edge := Color("46e6d1")
	if on:
		PowerUp.light(self, at, Vector2.ONE * radius * 1.7, Color(edge, 0.55))
	draw_circle(at, radius, Color(0.1, 0.45, 0.45, 0.82) if on else Color(0.04, 0.06, 0.14, 0.55), true, -1.0, true)
	draw_arc(at, radius, 0.0, TAU, 48, Color(edge, 1.0 if on else 0.55), 2.0, true)
	draw_arc(at, radius - 4.0, -2.6, -0.9, 16, Color(1, 1, 1, 0.28), 1.6, true)
