@tool
class_name Weapons
## Every weapon, how it fights and how hard each strike hits.
## The motion of each strike is an animation in weapon_moves.tres.

## damage: multiplies every strike      reach: extra length
## power: the special effect this weapon has when it lands
const LIST: Array[Dictionary] = [
	{name = "Unarmed", kind = &"none", grade = "Basic", damage = 1.0, reach = 0.0, colour = Color("#e6dcff"), power = &"", about = "Bare hands and feet."},
	{name = "Tinline Katana", kind = &"katana", grade = "Common", damage = 1.08, reach = 9.0, colour = Color("#c0d7df"), power = &"edge", about = "Passing Cut reaches farther."},
	{name = "Midnight Katana", kind = &"katana", grade = "Rare", damage = 1.19, reach = 12.0, colour = Color("#91b9ff"), power = &"storm", about = "Every two seconds a strike calls lightning."},
	{name = "Harbor Twins", kind = &"dual", grade = "Common", damage = 1.11, reach = 5.0, colour = Color("#e7d5ff"), power = &"cross", about = "Both blades landing in one move hit much harder."},
	{name = "Rope Dart", kind = &"rope", grade = "Rare", damage = 1.13, reach = 20.0, colour = Color("#ade6c2"), power = &"weight", about = "Hits with the tip are stronger."},
	{name = "Iron Staff", kind = &"staff", grade = "Common", damage = 1.13, reach = 13.0, colour = Color("#f4cb93"), power = &"brace", about = "Made to break armour, which the dummy does not wear."},
	{name = "Rainglass Katana", kind = &"katana", grade = "Rare", damage = 1.25, reach = 10.0, colour = Color("#82e1f5"), power = &"glass", about = "Bursts into shards of light on every cut."},
	{name = "Copper Twins", kind = &"dual", grade = "Rare", damage = 1.21, reach = 8.0, colour = Color("#ffac69"), power = &"copper", about = "Every third hit sends out a shock."},
	{name = "Silkglass Dart", kind = &"rope", grade = "Epic", damage = 1.27, reach = 20.0, colour = Color("#e2caff"), power = &"silk", about = "Snares the enemies it reels in."},
	{name = "Cinder Maul", kind = &"staff", grade = "Epic", damage = 1.35, reach = 12.0, colour = Color("#fa816c"), power = &"ember", about = "Sets enemies on fire."},
	{name = "Quiet Chime Katana", kind = &"katana", grade = "Mythic", damage = 1.42, reach = 14.0, colour = Color("#ffe6a1"), power = &"chime", about = "Crescent Cut and Cleave send out a ringing wave."},
	{name = "Alley Nunchucks", kind = &"nunchaku", grade = "Common", damage = 1.1, reach = 9.0, colour = Color("#d99a5b"), power = &"rhythm", about = "Hits harder once your combo reaches 8."},
	{name = "Rookery Sai", kind = &"sai", grade = "Common", damage = 1.1, reach = 8.0, colour = Color("#d3dceb"), power = &"opening", about = "Punishes enemies who are about to attack. The dummy never does."},
	{name = "Storm Fans", kind = &"fans", grade = "Rare", damage = 1.14, reach = 9.0, colour = Color("#c3a6f2"), power = &"gale", about = "Heavy strikes blow a gust of wind."},
	{name = "Foundry Axes", kind = &"axes", grade = "Rare", damage = 1.18, reach = 9.0, colour = Color("#c9d2e0"), power = &"quake", about = "Heavy strikes shake the ground."},
	{name = "Moon Chain Sickle", kind = &"sickle", grade = "Rare", damage = 1.15, reach = 16.0, colour = Color("#a9b8d8"), power = &"crack", about = "Tip hits crack armour, which the dummy does not wear."},
]

## The combos of each kind. "dash" also opens the front combo and "counter" opens the back combo.
const STYLES: Dictionary[StringName, Dictionary] = {
	&"katana": {
		title = "Katana", tip = "Draw Cut → Return Cut → Rising Cut → Crescent Cut. Pause after two strikes for a heavy Cleave. Strike out of a dodge for Passing Cut, or out of a dodge on the spot for Flash Draw.",
		quick = [&"draw_cut", &"return_cut", &"rising_cut", &"crescent_cut"],
		slow = [&"draw_cut", &"return_cut", &"cleave", &"crescent_cut"],
		mixed = [&"draw_cut", &"front_kick", &"rising_cut", &"crescent_cut"],
		dash = &"pass_cut", counter = &"flash_draw", air = &"falling_edge",
	},
	&"dual": {
		title = "Twin blades", tip = "Close the gap. Flurry and Spiral hit twice. Pause after two strikes for a low Rake, or dash into Twin Rush to land both blades.",
		quick = [&"twin_jab", &"twin_flurry", &"twin_cross", &"twin_spiral"],
		slow = [&"twin_jab", &"twin_flurry", &"twin_rake", &"twin_spiral"],
		mixed = [&"twin_jab", &"front_kick", &"twin_cross", &"twin_spiral"],
		dash = &"twin_rush", counter = &"twin_reversal", air = &"twin_dive",
	},
	&"rope": {
		title = "Rope dart", tip = "Hit with the far end of the line for a tip bonus. The second strike reels ordinary enemies toward you. Pause after two strikes for a low Snare.",
		quick = [&"dart_cast", &"dart_reel", &"dart_hook", &"dart_whirl"],
		slow = [&"dart_cast", &"dart_reel", &"dart_snare", &"dart_whirl"],
		mixed = [&"dart_cast", &"front_kick", &"dart_hook", &"dart_whirl"],
		dash = &"dart_skip", counter = &"dart_snap", air = &"dart_dive",
	},
	&"staff": {
		title = "Staff and maul", tip = "Back Sweep and Wheel hit on both sides. Pause after two strikes for Skullbreaker, a heavy armor-breaking blow.",
		quick = [&"staff_thrust", &"staff_back", &"staff_lift", &"staff_wheel"],
		slow = [&"staff_thrust", &"staff_back", &"staff_crush", &"staff_wheel"],
		mixed = [&"staff_thrust", &"front_kick", &"staff_lift", &"staff_wheel"],
		dash = &"staff_vault", counter = &"staff_reversal", air = &"staff_fall",
	},
	&"nunchaku": {
		title = "Nunchucks", tip = "Never stop spinning. Figure Eight hits twice. Pause after two strikes for a rising launcher.",
		quick = [&"chain_whip", &"chain_return", &"chain_flurry", &"chain_breaker"],
		slow = [&"chain_whip", &"chain_return", &"chain_lift", &"chain_breaker"],
		mixed = [&"chain_whip", &"front_kick", &"chain_lift", &"chain_breaker"],
		dash = &"chain_rush", counter = &"chain_snap", air = &"chain_fall",
	},
	&"sai": {
		title = "Sai", tip = "Fast, exact thrusts. Pause after two strikes to hook a foe and throw it overhead.",
		quick = [&"sai_thrust", &"sai_cross", &"sai_rake", &"sai_lance"],
		slow = [&"sai_thrust", &"sai_cross", &"sai_toss", &"sai_lance"],
		mixed = [&"sai_thrust", &"front_kick", &"sai_toss", &"sai_lance"],
		dash = &"sai_slip", counter = &"sai_catch", air = &"sai_stoop",
	},
	&"fans": {
		title = "War fans", tip = "Fan Dance spins and hits both sides twice. Pause after two strikes for a wide gust.",
		quick = [&"fan_cut", &"fan_sweep", &"fan_dance", &"fan_bloom"],
		slow = [&"fan_cut", &"fan_sweep", &"fan_gust", &"fan_bloom"],
		mixed = [&"fan_cut", &"front_kick", &"fan_dance", &"fan_bloom"],
		dash = &"fan_glide", counter = &"fan_fold", air = &"fan_fall",
	},
	&"axes": {
		title = "Double axes", tip = "Slow and brutal. Axe Wheel hits both sides twice. Pause after two strikes to heave a foe into the air.",
		quick = [&"axe_chop", &"axe_cross", &"axe_wheel", &"axe_quake"],
		slow = [&"axe_chop", &"axe_cross", &"axe_heave", &"axe_quake"],
		mixed = [&"axe_chop", &"front_kick", &"axe_heave", &"axe_quake"],
		dash = &"axe_charge", counter = &"axe_hook", air = &"axe_drop",
	},
	&"sickle": {
		title = "Chain sickle", tip = "Strike from far out with the iron ball, then reel ordinary foes into the sickle. Pause after two strikes for a rising cut.",
		quick = [&"ball_cast", &"ball_arc", &"ball_reel", &"ball_orbit"],
		slow = [&"ball_cast", &"ball_arc", &"sickle_rise", &"ball_orbit"],
		mixed = [&"ball_cast", &"front_kick", &"ball_reel", &"ball_orbit"],
		dash = &"sickle_rush", counter = &"sickle_hook", air = &"ball_drop",
	},
}

## The words are explained in moves.gd. Extra ones for weapons:
## limb: "blade_f" is the weapon in the front hand, "blade_b" the one in the back hand
## both: both weapons cut at once      rear: how far behind the Captain it also hits
## pull: drags the enemy closer        tip: hits harder at the far end
const MOVES: Dictionary[StringName, Dictionary] = {
	&"draw_cut": {name = "Draw Cut", damage = 10, push = 105, reach = 53, step = 85, limb = &"blade_f", head = true, high = 75},
	&"return_cut": {name = "Return Cut", damage = 13, push = 130, reach = 55, step = 78, limb = &"blade_f", head = true, high = 75},
	&"rising_cut": {name = "Rising Cut", damage = 16, push = 85, reach = 52, step = 65, limb = &"blade_f", launch = true, up = 470, head = true, high = 75},
	&"crescent_cut": {name = "Crescent Cut", damage = 23, push = 320, reach = 67, step = 99, limb = &"blade_f", heavy = true, head = true, high = 130, finisher = true, hits_down = true},
	&"cleave": {name = "Cleave", damage = 26, push = 190, reach = 60, step = 61, limb = &"blade_f", heavy = true, hits_down = true, head = true, high = 75},
	&"pass_cut": {name = "Passing Cut", damage = 16, push = 230, reach = 68, step = 215, limb = &"blade_f", head = true, high = 75},
	&"flash_draw": {name = "Flash Draw", damage = 19, push = 300, reach = 74, step = 163, limb = &"blade_f", heavy = true, head = true, high = 75},
	&"falling_edge": {name = "Falling Edge", damage = 20, push = 245, reach = 59, step = 260, limb = &"blade_f", heavy = true, head = true, high = 75},
	&"twin_jab": {name = "Split Jab", damage = 8, push = 80, reach = 41, step = 120, limb = &"blade_f", head = true, high = 75},
	&"twin_flurry": {name = "Twin Flurry", damage = 8, push = 62, reach = 47, step = 118, limb = &"blade_f", limbs = [&"blade_f", &"blade_b"], small = {heavy = false, up = 0}, head = true, high = 75},
	&"twin_cross": {name = "Cross Cut", damage = 15, push = 145, reach = 50, step = 118, limb = &"blade_f", both = true, head = true, high = 75},
	&"twin_spiral": {name = "Blade Spiral", damage = 12, push = 125, reach = 51, step = 122, limb = &"blade_f", heavy = true, limbs = [&"blade_f", &"blade_b"], small = {heavy = false, up = 0, finisher = false}, head = true, high = 130, finisher = true, hits_down = true},
	&"twin_rake": {name = "Low Rake", damage = 19, push = 140, reach = 58, step = 105, limb = &"blade_f", knock = true, hits_down = true, both = true, high = 75},
	&"twin_rush": {name = "Twin Rush", damage = 9, push = 85, reach = 49, step = 205, limb = &"blade_f", limbs = [&"blade_f", &"blade_b"], small = {heavy = false, up = 0}, head = true, high = 75},
	&"twin_reversal": {name = "Twin Reversal", damage = 10, push = 110, reach = 55, step = 169, limb = &"blade_f", heavy = true, limbs = [&"blade_f", &"blade_b"], small = {heavy = false, up = 0}, head = true, high = 75},
	&"twin_dive": {name = "Twin Dive", damage = 11, push = 115, reach = 44, step = 340, limb = &"blade_f", heavy = true, limbs = [&"blade_f", &"blade_b"], small = {heavy = false, up = 0}, head = true, high = 75},
	&"dart_cast": {name = "Dart Cast", damage = 11, push = 83, reach = 93, step = 25, limb = &"blade_f", tip = true, high = 75},
	&"dart_reel": {name = "Reel In", damage = 12, push = 220, reach = 97, step = 22, limb = &"blade_f", pull = true, high = 75},
	&"dart_hook": {name = "Hook Lift", damage = 14, push = 79, reach = 82, step = 30, limb = &"blade_f", up = 360, tip = true, high = 75},
	&"dart_whirl": {name = "Orbit Lash", damage = 20, push = 270, reach = 98, step = 20, limb = &"blade_f", heavy = true, rear = 45, tip = true, high = 130, finisher = true, hits_down = true},
	&"dart_snare": {name = "Low Snare", damage = 18, push = 195, reach = 104, step = 20, limb = &"blade_f", knock = true, hits_down = true, pull = true, high = 75},
	&"dart_skip": {name = "Skipping Lash", damage = 14, push = 100, reach = 94, step = 132, limb = &"blade_f", tip = true, high = 75},
	&"dart_snap": {name = "Snapback", damage = 17, push = 250, reach = 104, step = 62, limb = &"blade_f", heavy = true, pull = true, high = 75},
	&"dart_dive": {name = "Diving Lash", damage = 17, push = 230, reach = 89, step = 140, limb = &"blade_f", heavy = true, tip = true, high = 75},
	&"staff_thrust": {name = "Staff Thrust", damage = 12, push = 115, reach = 68, step = 66, limb = &"blade_f", high = 75},
	&"staff_back": {name = "Back Sweep", damage = 13, push = 180, reach = 61, step = 50, limb = &"blade_f", rear = 55, high = 75},
	&"staff_lift": {name = "Vaulting Lift", damage = 16, push = 95, reach = 61, step = 88, limb = &"blade_f", launch = true, up = 470, high = 75},
	&"staff_wheel": {name = "Staff Wheel", damage = 22, push = 275, reach = 80, step = 52, limb = &"blade_f", heavy = true, rear = 76, high = 130, finisher = true, hits_down = true},
	&"staff_crush": {name = "Skullbreaker", damage = 26, push = 240, reach = 69, step = 38, limb = &"blade_f", heavy = true, hits_down = true, high = 75},
	&"staff_vault": {name = "Vault Strike", damage = 18, push = 120, reach = 64, step = 165, limb = &"blade_f", high = 75},
	&"staff_reversal": {name = "Staff Reversal", damage = 21, push = 275, reach = 69, step = 79, limb = &"blade_f", heavy = true, rear = 56, high = 75},
	&"staff_fall": {name = "Falling Staff", damage = 20, push = 220, reach = 58, step = 145, limb = &"blade_f", heavy = true, rear = 42, high = 75},
	&"chain_whip": {name = "Chain Whip", damage = 9, push = 90, reach = 49, step = 85, limb = &"blade_f", high = 75},
	&"chain_return": {name = "Return Whip", damage = 10, push = 100, reach = 50, step = 75, limb = &"blade_f", high = 75},
	&"chain_flurry": {name = "Figure Eight", damage = 9, push = 70, reach = 50, step = 95, limb = &"blade_f", limbs = [&"blade_f", &"blade_f"], small = {heavy = false, up = 0}, high = 75},
	&"chain_lift": {name = "Rising Chain", damage = 16, push = 80, reach = 49, step = 60, limb = &"blade_f", launch = true, up = 470, high = 75},
	&"chain_breaker": {name = "Chain Breaker", damage = 22, push = 300, reach = 56, step = 105, limb = &"blade_f", heavy = true, high = 130, finisher = true, hits_down = true},
	&"chain_rush": {name = "Rolling Rush", damage = 9, push = 95, reach = 52, step = 195, limb = &"blade_f", limbs = [&"blade_f", &"blade_f"], small = {heavy = false, up = 0}, high = 75},
	&"chain_snap": {name = "Snap Counter", damage = 19, push = 280, reach = 60, step = 150, limb = &"blade_f", heavy = true, high = 75},
	&"chain_fall": {name = "Falling Chain", damage = 18, push = 230, reach = 50, step = 240, limb = &"blade_f", heavy = true, high = 75},
	&"sai_thrust": {name = "Prong Thrust", damage = 9, push = 80, reach = 45, step = 110, limb = &"blade_f", head = true, high = 75},
	&"sai_cross": {name = "Reverse Thrust", damage = 10, push = 105, reach = 49, step = 125, limb = &"blade_b", head = true, high = 75},
	&"sai_rake": {name = "Double Rake", damage = 9, push = 80, reach = 47, step = 110, limb = &"blade_f", limbs = [&"blade_f", &"blade_b"], small = {heavy = false, up = 0}, head = true, high = 75},
	&"sai_toss": {name = "Hook and Throw", damage = 17, push = -40, reach = 45, step = 60, limb = &"blade_f", launch = true, up = 470, both = true, high = 75},
	&"sai_lance": {name = "Twin Lance", damage = 22, push = 320, reach = 58, step = 190, limb = &"blade_f", heavy = true, both = true, head = true, high = 130, finisher = true, hits_down = true},
	&"sai_slip": {name = "Slipping Thrust", damage = 16, push = 190, reach = 56, step = 220, limb = &"blade_f", head = true, high = 75},
	&"sai_catch": {name = "Catch and Drive", damage = 11, push = 140, reach = 52, step = 150, limb = &"blade_f", heavy = true, limbs = [&"blade_f", &"blade_b"], small = {heavy = false, up = 0}, head = true, high = 75},
	&"sai_stoop": {name = "Stooping Prongs", damage = 19, push = 200, reach = 47, step = 300, limb = &"blade_f", heavy = true, both = true, head = true, high = 75},
	&"fan_cut": {name = "Open Fan", damage = 9, push = 80, reach = 45, step = 100, limb = &"blade_f", high = 75},
	&"fan_sweep": {name = "Fan Sweep", damage = 10, push = 95, reach = 46, step = 95, limb = &"blade_b", high = 75},
	&"fan_dance": {name = "Fan Dance", damage = 10, push = 110, reach = 51, step = 105, limb = &"blade_f", rear = 42, limbs = [&"blade_f", &"blade_b"], small = {heavy = false, up = 0}, high = 75},
	&"fan_gust": {name = "Folding Gust", damage = 15, push = 330, reach = 88, step = 20, limb = &"blade_f", heavy = true, both = true, high = 75},
	&"fan_bloom": {name = "Night Bloom", damage = 21, push = 240, reach = 52, step = 115, limb = &"blade_f", up = 240, heavy = true, both = true, high = 130, finisher = true, hits_down = true},
	&"fan_glide": {name = "Gliding Cut", damage = 9, push = 85, reach = 50, step = 200, limb = &"blade_f", limbs = [&"blade_f", &"blade_b"], small = {heavy = false, up = 0}, high = 75},
	&"fan_fold": {name = "Folding Counter", damage = 18, push = 290, reach = 57, step = 120, limb = &"blade_f", heavy = true, rear = 40, both = true, high = 75},
	&"fan_fall": {name = "Falling Petal", damage = 11, push = 115, reach = 47, step = 250, limb = &"blade_f", heavy = true, limbs = [&"blade_f", &"blade_b"], small = {heavy = false, up = 0}, high = 75},
	&"axe_chop": {name = "Chop", damage = 15, push = 150, reach = 48, step = 95, limb = &"blade_f", head = true, high = 75},
	&"axe_cross": {name = "Cross Chop", damage = 16, push = 165, reach = 49, step = 100, limb = &"blade_b", head = true, high = 75},
	&"axe_wheel": {name = "Axe Wheel", damage = 14, push = 170, reach = 55, step = 75, limb = &"blade_f", heavy = true, rear = 46, limbs = [&"blade_f", &"blade_b"], small = {heavy = false, up = 0}, head = true, high = 75},
	&"axe_heave": {name = "Heave", damage = 22, push = 85, reach = 48, step = 55, limb = &"blade_f", launch = true, up = 470, heavy = true, both = true, head = true, high = 75},
	&"axe_quake": {name = "Roofbreaker", damage = 31, push = 260, reach = 58, step = 120, limb = &"blade_f", heavy = true, both = true, head = true, high = 130, finisher = true, hits_down = true},
	&"axe_charge": {name = "Bull Rush", damage = 20, push = 300, reach = 52, step = 230, limb = &"blade_f", heavy = true, both = true, head = true, high = 75},
	&"axe_hook": {name = "Hooking Counter", damage = 23, push = 290, reach = 58, step = 120, limb = &"blade_f", heavy = true, head = true, high = 75},
	&"axe_drop": {name = "Double Drop", damage = 23, push = 230, reach = 50, step = 150, limb = &"blade_f", heavy = true, both = true, head = true, high = 75},
	&"ball_cast": {name = "Ball Cast", damage = 11, push = 85, reach = 88, step = 28, limb = &"blade_f", tip = true, high = 75},
	&"ball_arc": {name = "Falling Moon", damage = 13, push = 110, reach = 84, step = 30, limb = &"blade_f", hits_down = true, tip = true, high = 75},
	&"ball_reel": {name = "Reel and Reap", damage = 9, push = 200, reach = 90, step = 26, limb = &"blade_f", pull = true, limbs = [&"blade_f", &"blade_b"], small = {heavy = false, up = 0}, high = 75},
	&"sickle_rise": {name = "Rising Sickle", damage = 17, push = 75, reach = 50, step = 90, limb = &"blade_b", launch = true, up = 470, high = 75},
	&"ball_orbit": {name = "Iron Orbit", damage = 21, push = 270, reach = 92, step = 20, limb = &"blade_f", heavy = true, rear = 60, tip = true, high = 130, finisher = true, hits_down = true},
	&"sickle_rush": {name = "Reaping Rush", damage = 16, push = 190, reach = 55, step = 225, limb = &"blade_b", high = 75},
	&"sickle_hook": {name = "Hook Counter", damage = 18, push = 250, reach = 96, step = 50, limb = &"blade_f", heavy = true, pull = true, high = 75},
	&"ball_drop": {name = "Meteor Chain", damage = 18, push = 220, reach = 80, step = 140, limb = &"blade_f", heavy = true, tip = true, high = 75},
}

## Changes that turn a ground strike into part of an air combo.
const IN_AIR := {
	air = true, up = 190, push = 45, high = 85, float = 0.3, heavy = false, launch = false, pull = false, knock = false,
	small = {up = 120, push = 20, heavy = false},
}
## The strike that ends an air combo and drives the enemy into the ground.
const AIR_END := {
	air = true, up = 0, push = 120, high = 85, heavy = true, finisher = true, slam = 900, dive = 620, pull = false,
	small = {up = 150, push = 20, heavy = false, finisher = false, slam = 0},
}


## Looks up a strike, with or without a weapon.
static func find(key: StringName) -> Dictionary:
	return MOVES[key] if MOVES.has(key) else Moves.LIST[key]


## All ground combos for a kind of weapon, in the same shape as Moves.COMBOS. Kicks stay the same.
static func combos(kind: StringName) -> Dictionary:
	if not STYLES.has(kind):
		return Moves.COMBOS
	var s := STYLES[kind]
	var all := Moves.COMBOS.duplicate()
	all[&"punch"] = {quick = s.quick, slow = s.slow}
	all[&"punch_front"] = {quick = [s.dash, s.quick[1], s.quick[2], s.quick[3]], slow = [s.dash, s.quick[1], s.slow[2], s.quick[3]]}
	all[&"punch_back"] = {quick = [s.counter, s.quick[0], s.slow[2], s.quick[3]], slow = [s.counter, s.quick[0], s.quick[2], s.quick[3]]}
	all[&"mix"] = {quick = s.mixed, slow = s.mixed}
	all[&"mix_kick"] = {quick = [&"front_kick", s.quick[1], &"heel_kick", s.quick[2], s.quick[3]], slow = [&"front_kick", s.quick[1], s.slow[2], s.quick[3]]}
	return all


static func air_combos(kind: StringName) -> Dictionary:
	if not STYLES.has(kind):
		return Moves.AIR
	var s := STYLES[kind]
	var all := Moves.AIR.duplicate()
	all[&"punch"] = [s.quick[0], s.quick[1], s.quick[2], s.air]
	return all
