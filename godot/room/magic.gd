class_name Magic
## The Captain's eight powers from the story, as the training room offers them.
## Each is cast with its own pose, and plays out as a WeaponPower of its own.

const LIST: Array[Dictionary] = [
	{key = &"magic_fire", name = "Fire Blast", colour = Color("ff8a3c"), about = "Tap for a fireball. Hold for a great one; with toward, down or away for three more. Hold past the flash and it burns blue."},
	{key = &"magic_time", name = "Time Stop", colour = Color("cfe0ff"), about = "The enemy stops for five seconds. Hit them while they cannot move."},
	{key = &"magic_bless", name = "Bless", colour = Color("ffe7a3"), about = "A wave of light. Those it reaches kneel and pray."},
	{key = &"magic_clone", name = "Shadow Clone", colour = Color("9d7bff"), about = "Seven shadows of himself fight beside him."},
	{key = &"magic_raise", name = "Raise the Fallen", colour = Color("ffcf6b"), about = "Fallen soldiers stand up again and fight for him."},
	{key = &"magic_void", name = "Black Hole", colour = Color("b072ff"), about = "A hole in the air that drags them in and swallows them."},
	{key = &"magic_wind", name = "Wind Gust", colour = Color("b9ffe6"), about = "Tap for a gust. Hold for razor wind; with toward, down or away for three more. Hold past the flash for a tempest."},
	{key = &"magic_lightning", name = "Lightning Blast", colour = Color("91eaff"), about = "Tap to be charged: every punch and kick shocks. Hold for a storm; with toward, down or away for three more. Hold past the flash for golden thunder."},
]


static func find(key: StringName) -> Dictionary:
	for magic in LIST:
		if magic.key == key:
			return magic
	return LIST[0]
