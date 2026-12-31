class_name GFX
## The graphics settings: how much to draw, and which room to fight in. Saved on the device.

enum {LOW, MEDIUM, HIGH, ULTRA}
const NAMES := ["Low", "Medium", "High", "Ultra"]
const FILE := "user://graphics.cfg"

static var level := HIGH
static var rooftops := true
## A breath of slow motion on finishers. Off unless the player wants it.
static var slow_finish := false
## True once the player has chosen a level, so it is never changed for them.
static var chosen := false


static func load_settings() -> void:
	var file := ConfigFile.new()
	if file.load(FILE) != OK:
		return
	level = clampi(file.get_value("graphics", "level", HIGH), LOW, ULTRA)
	rooftops = file.get_value("graphics", "rooftops", true)
	slow_finish = file.get_value("graphics", "slow_finish", false)
	chosen = file.get_value("graphics", "chosen", false)


static func save_settings() -> void:
	var file := ConfigFile.new()
	file.set_value("graphics", "level", level)
	file.set_value("graphics", "rooftops", rooftops)
	file.set_value("graphics", "chosen", chosen)
	file.set_value("graphics", "slow_finish", slow_finish)
	file.save(FILE)


## One of four numbers, for Low to Ultra.
static func pick(low: int, medium: int, high: int, ultra: int) -> int:
	return [low, medium, high, ultra][level]
