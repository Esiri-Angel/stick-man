@tool
class_name Weapons
## Every weapon, how it fights and how hard each strike hits.
## The motion of each strike is an animation in weapon_moves.tres.

## damage: multiplies every strike      reach: extra length
## power: the special effect this weapon has when it lands
const LIST: Array[Dictionary] = [
	{name = "Unarmed", kind = &"none", grade = "Basic", damage = 1.0, reach = 0.0, colour = Color("#e6dcff"), power = &"", about = "Bare hands and feet."},
	{name = "Tinline Katana", kind = &"katana", grade = "Common", damage = 1.08, reach = 9.0, colour = Color("#c0d7df"), power = &"edge", element = "Lightning", about = "Electric blade. Passing Cut reaches farther."},
	{name = "Midnight Katana", kind = &"katana", grade = "Rare", damage = 1.19, reach = 12.0, colour = Color("#91b9ff"), power = &"storm", element = "Lightning", about = "Electric blade. Every two seconds a strike calls lightning from the sky."},
	{name = "Harbor Twins", kind = &"dual", grade = "Common", damage = 1.11, reach = 5.0, colour = Color("#e7d5ff"), power = &"cross", element = "Lightning", about = "Electric blades. Both landing in one move hit much harder."},
	{name = "Rope Dart", kind = &"rope", grade = "Rare", damage = 1.13, reach = 20.0, colour = Color("#ade6c2"), power = &"weight", about = "Hits with the tip are stronger."},
	{name = "Iron Staff", kind = &"staff", grade = "Common", damage = 1.13, reach = 13.0, colour = Color("#f4cb93"), power = &"breeze", element = "Air", about = "Hits blow a light gust. The last blow of a combo spins up a small whirlwind."},
	{name = "Rainglass Katana", kind = &"katana", grade = "Rare", damage = 1.25, reach = 10.0, colour = Color("#82e1f5"), power = &"glass", element = "Lightning", about = "Electric blade. Every cut also bursts into shards of light."},
	{name = "Copper Twins", kind = &"dual", grade = "Rare", damage = 1.21, reach = 8.0, colour = Color("#ffac69"), power = &"copper", element = "Lightning", about = "Electric blades. Every third hit sends out an extra shock."},
	{name = "Silkglass Dart", kind = &"rope", grade = "Epic", damage = 1.27, reach = 20.0, colour = Color("#e2caff"), power = &"silk", about = "Snares the enemies it reels in."},
	{name = "Cinder Maul", kind = &"maul", grade = "Epic", damage = 1.35, reach = 12.0, colour = Color("#fa816c"), power = &"ember", element = "Fire", about = "Earth and fire. Sets enemies on fire."},
	{name = "Quiet Chime Katana", kind = &"katana", grade = "Mythic", damage = 1.42, reach = 14.0, colour = Color("#ffe6a1"), power = &"chime", element = "Lightning", about = "Electric blade. Crescent Cut and Cleave send out a ringing wave."},
	{name = "Alley Nunchucks", kind = &"nunchaku", grade = "Common", damage = 1.1, reach = 9.0, colour = Color("#d99a5b"), power = &"rhythm", about = "Hits harder once your combo reaches 8."},
	{name = "Rookery Sai", kind = &"sai", grade = "Common", damage = 1.1, reach = 8.0, colour = Color("#d3dceb"), power = &"opening", about = "Punishes enemies who are about to attack. The dummy never does."},
	{name = "Storm Fans", kind = &"fans", grade = "Rare", damage = 1.14, reach = 9.0, colour = Color("#c3a6f2"), power = &"gale", element = "Air", about = "Big hits call a tornado that lifts enemies off their feet."},
	{name = "Foundry Axes", kind = &"axes", grade = "Rare", damage = 1.18, reach = 9.0, colour = Color("#c9d2e0"), power = &"quake", element = "Earth", about = "Big hits make stone spikes burst out of the ground."},
	{name = "Wildfire Machetes", kind = &"machete", grade = "Epic", damage = 1.24, reach = 9.0, colour = Color("#ff8a3c"), power = &"ember", element = "Fire", about = "Sets enemies on fire. Big hits send flames along the ground."},
	{name = "Moon Chain Sickle", kind = &"sickle", grade = "Rare", damage = 1.15, reach = 16.0, colour = Color("#9fe3ff"), power = &"frost", element = "Ice", about = "Every touch slows them down until they freeze solid. End the combo to shatter the ice."},
]

## The strikes of each kind. combos() below puts them in order.
## "dash" opens the front combo and "counter" opens the back combo. "flip" and "rise" are big endings.
const STYLES: Dictionary[StringName, Dictionary] = {
	&"katana": {
		title = "Katana", tip = "Long, clean cuts. The front combo rushes in, the back combo spins.",
		quick = [&"draw_cut", &"return_cut", &"rising_cut", &"crescent_cut"],
		slow = [&"draw_cut", &"return_cut", &"cleave", &"crescent_cut"],
		dash = &"pass_cut", counter = &"flash_draw", air = &"falling_edge",
		rush = &"rain_step", turning = &"turning_cut", cyclone = &"blade_cyclone",
		flurry = &"thousand_cuts", flip = &"moonlit_flip", rise = &"dragon_rise",
		powers = {hold = &"storm_eye", front = &"thunderclap", down = &"thunder_rise", back = &"moon_blade"},
	},
	&"dual": {
		title = "Twin blades", tip = "Stay close. Almost every move hits more than once.",
		quick = [&"twin_jab", &"twin_flurry", &"twin_cross", &"twin_spiral"],
		slow = [&"twin_jab", &"twin_flurry", &"twin_rake", &"twin_spiral"],
		dash = &"twin_rush", counter = &"twin_reversal", air = &"twin_dive",
		rush = &"needle_rush", turning = &"backhand_spin", cyclone = &"razor_cyclone",
		flurry = &"hundred_bites", flip = &"hawk_flip", rise = &"rising_fangs",
		powers = {hold = &"hundred_fangs", front = &"cross_fang", down = &"twin_cyclone", back = &"saw_moons"},
	},
	&"rope": {
		title = "Rope dart", tip = "Hit with the far end of the line for a tip bonus.",
		quick = [&"dart_cast", &"dart_reel", &"dart_hook", &"dart_whirl"],
		slow = [&"dart_cast", &"dart_reel", &"dart_snare", &"dart_whirl"],
		dash = &"dart_skip", counter = &"dart_snap", air = &"dart_dive",
		rush = &"viper_steps", turning = &"turning_dart", cyclone = &"comet_ring",
		flurry = &"raining_darts", flip = &"flipping_comet", rise = &"serpent_rise",
		powers = {hold = &"star_orbit", front = &"dragon_tongue", down = &"serpent_pit", back = &"wrecking_ball"},
	},
	&"staff": {
		title = "Wind staff", tip = "Light and flowing. Spins that carry you and push them away.",
		quick = [&"gust_sweep", &"leaf_spin", &"zephyr_lift", &"tempest_ring"],
		slow = [&"gust_sweep", &"leaf_spin", &"staff_crush", &"tempest_ring"],
		dash = &"wind_step", counter = &"staff_reversal", air = &"staff_fall",
		rush = &"driving_thrusts", turning = &"turning_pole", cyclone = &"windmill",
		flurry = &"monkey_storm", flip = &"pole_vault_slam", rise = &"pillar_of_heaven",
		powers = {hold = &"echo_monks", front = &"comet_vault", down = &"mountain_rising", back = &"temple_bell"},
	},
	&"maul": {
		title = "Magma maul", tip = "Stand your ground. Slow, heavy blows that break the floor open.",
		dash = &"boulder_charge", counter = &"backdraft", air = &"meteor_drop",
		chains = {
			&"punch": {
				quick = [&"ember_shove", &"lava_swing", &"uproot", &"crater_smash"],
				slow = [&"ember_shove", &"tremor", &"lava_swing", &"crater_smash"],
			},
			&"punch_front": {
				quick = [&"boulder_charge", &"ember_shove", &"uproot", &"crater_smash"],
				slow = [&"boulder_charge", &"tremor", &"magma_wheel", &"eruption"],
			},
			&"punch_back": {
				quick = [&"backdraft", &"lava_swing", &"magma_wheel", &"crater_smash"],
				slow = [&"backdraft", &"magma_wheel", &"tremor", &"eruption"],
			},
			&"mix": {
				quick = [&"ember_shove", &"front_kick", &"lava_swing", &"roundhouse", &"crater_smash"],
				slow = [&"ember_shove", &"front_kick", &"uproot", &"magma_wheel", &"eruption"],
			},
			&"mix_kick": {
				quick = [&"front_kick", &"lava_swing", &"heel_kick", &"tremor", &"crater_smash"],
				slow = [&"front_kick", &"lava_swing", &"uproot", &"magma_wheel", &"eruption"],
			},
		},
		air_chain = [&"ember_shove", &"lava_swing", &"magma_wheel", &"meteor_drop"],
		powers = {hold = &"volcano_heart", front = &"magma_fault", down = &"stone_colossus", back = &"meteor_pitch"},
	},
	&"nunchaku": {
		title = "Nunchucks", tip = "Never stop spinning. Quick hits, big endings.",
		quick = [&"chain_whip", &"chain_return", &"chain_flurry", &"chain_breaker"],
		slow = [&"chain_whip", &"chain_return", &"chain_lift", &"chain_breaker"],
		dash = &"chain_rush", counter = &"chain_snap", air = &"chain_fall",
		rush = &"rolling_thunder", turning = &"blind_whip", cyclone = &"chain_cyclone",
		flurry = &"hornet_swarm", flip = &"thunder_flip", rise = &"rising_dragon_chain",
		powers = {hold = &"drum_solo", front = &"pinball", down = &"sky_chopper", back = &"delayed_thunder"},
	},
	&"sai": {
		title = "Sai", tip = "Fast thrusts that slip in close.",
		quick = [&"sai_thrust", &"sai_cross", &"sai_rake", &"sai_lance"],
		slow = [&"sai_thrust", &"sai_cross", &"sai_toss", &"sai_lance"],
		dash = &"sai_slip", counter = &"sai_catch", air = &"sai_stoop",
		rush = &"raven_rush", turning = &"turning_prongs", cyclone = &"silver_pinwheel",
		flurry = &"raven_flock", flip = &"swooping_flip", rise = &"rising_talons",
		powers = {hold = &"needle_storm", front = &"wall_pin", down = &"trident_rise", back = &"shooting_star"},
	},
	&"fans": {
		title = "War fans", tip = "Sweeping cuts that turn into a storm.",
		quick = [&"fan_cut", &"fan_sweep", &"fan_dance", &"fan_bloom"],
		slow = [&"fan_cut", &"fan_sweep", &"fan_gust", &"fan_bloom"],
		dash = &"fan_glide", counter = &"fan_fold", air = &"fan_fall",
		rush = &"gale_step", turning = &"turning_leaf", cyclone = &"typhoon",
		flurry = &"petal_storm", flip = &"swallow_flip", rise = &"rising_typhoon",
		powers = {hold = &"titan_fan", front = &"send_tornado", down = &"tornado_dance", back = &"great_gale"},
	},
	&"axes": {
		title = "Double axes", tip = "Slow and heavy. Every blow shakes them.",
		quick = [&"axe_chop", &"axe_cross", &"axe_wheel", &"axe_quake"],
		slow = [&"axe_chop", &"axe_cross", &"axe_heave", &"axe_quake"],
		dash = &"axe_charge", counter = &"axe_hook", air = &"axe_drop",
		rush = &"rampage", turning = &"turning_chop", cyclone = &"iron_tornado",
		flurry = &"timber_storm", flip = &"meteor_flip", rise = &"forge_eruption",
		powers = {hold = &"anvil_drop", front = &"iron_bull", down = &"catapult", back = &"giant_swing"},
	},
	&"sickle": {
		title = "Chain sickle", tip = "Ball and blade never rest. Drag them in with the chain, then reap.",
		quick = [&"ball_cast", &"ball_arc", &"ball_reel", &"ball_orbit"],
		slow = [&"ball_cast", &"ball_arc", &"sickle_rise", &"ball_orbit"],
		dash = &"sickle_rush", counter = &"sickle_hook", air = &"ball_drop",
		rush = &"harvest_rush", turning = &"turning_reaper", cyclone = &"moon_ring",
		flurry = &"falling_stars", flip = &"eclipse_flip", rise = &"crescent_rise",
		## This kind has its own, longer combos.
		chains = {
			&"punch": {
				quick = [&"ball_cast", &"ball_arc", &"falling_stars", &"sickle_rise", &"ball_reel", &"moon_ring", &"ball_orbit"],
				slow = [&"ball_cast", &"ball_arc", &"sickle_hook", &"harvest_rush", &"moon_ring", &"eclipse_flip"],
			},
			&"punch_front": {
				quick = [&"sickle_rush", &"harvest_rush", &"ball_reel", &"moon_ring", &"falling_stars", &"eclipse_flip"],
				slow = [&"sickle_rush", &"harvest_rush", &"sickle_rise", &"turning_reaper", &"falling_stars", &"crescent_rise"],
			},
			&"punch_back": {
				quick = [&"sickle_hook", &"turning_reaper", &"ball_arc", &"moon_ring", &"sickle_rise", &"falling_stars", &"crescent_rise"],
				slow = [&"sickle_hook", &"turning_reaper", &"harvest_rush", &"ball_reel", &"moon_ring", &"ball_orbit"],
			},
			&"mix": {
				quick = [&"ball_cast", &"front_kick", &"falling_stars", &"roundhouse", &"moon_ring", &"ball_orbit"],
				slow = [&"ball_cast", &"front_kick", &"sickle_rise", &"moon_ring", &"harvest_rush", &"crescent_rise"],
			},
			&"mix_kick": {
				quick = [&"front_kick", &"ball_arc", &"heel_kick", &"harvest_rush", &"falling_stars", &"eclipse_flip"],
				slow = [&"front_kick", &"ball_arc", &"sickle_rise", &"ball_reel", &"moon_ring", &"crescent_rise"],
			},
		},
		air_chain = [&"ball_cast", &"ball_reel", &"harvest_rush", &"turning_reaper", &"moon_ring", &"ball_drop"],
		powers = {hold = &"rag_doll", front = &"ice_curling", down = &"glacier_lift", back = &"moonshot"},
	},
	&"machete": {
		title = "Twin machetes", tip = "Wild double chops that never let up. Everything you hit catches fire.",
		dash = &"ember_dash", counter = &"back_draft", air = &"falling_embers",
		## This kind has its own, longer combos.
		chains = {
			&"punch": {
				quick = [&"jungle_chop", &"brush_cutter", &"wild_dance", &"flint_strike", &"firewheel", &"sky_splitter"],
				slow = [&"jungle_chop", &"brush_cutter", &"double_down", &"wildfire_rush", &"firewheel", &"phoenix_flip"],
			},
			&"punch_front": {
				quick = [&"ember_dash", &"wildfire_rush", &"brush_cutter", &"firewheel", &"wild_dance", &"phoenix_flip"],
				slow = [&"ember_dash", &"wildfire_rush", &"flint_strike", &"smoke_turn", &"wild_dance", &"inferno_rise"],
			},
			&"punch_back": {
				quick = [&"back_draft", &"smoke_turn", &"double_down", &"wild_dance", &"flint_strike", &"inferno_rise"],
				slow = [&"back_draft", &"smoke_turn", &"jungle_chop", &"firewheel", &"wildfire_rush", &"sky_splitter"],
			},
			&"mix": {
				quick = [&"jungle_chop", &"front_kick", &"wild_dance", &"roundhouse", &"firewheel", &"sky_splitter"],
				slow = [&"jungle_chop", &"front_kick", &"flint_strike", &"firewheel", &"wildfire_rush", &"inferno_rise"],
			},
			&"mix_kick": {
				quick = [&"front_kick", &"brush_cutter", &"heel_kick", &"wildfire_rush", &"wild_dance", &"phoenix_flip"],
				slow = [&"front_kick", &"brush_cutter", &"flint_strike", &"smoke_turn", &"firewheel", &"inferno_rise"],
			},
		},
		air_chain = [&"jungle_chop", &"brush_cutter", &"smoke_turn", &"wildfire_rush", &"firewheel", &"falling_embers"],
		powers = {hold = &"tiger_pounce", front = &"vine_swing", down = &"phoenix_rise", back = &"fireworks"},
	},
}

## Tap Punch again while a power is still going, and it turns into something bigger.
## from and until: when the tap counts, in seconds      move: what he does now      extra: what changes about it
const AGAIN: Dictionary[StringName, Dictionary] = {
	&"storm_eye": {name = "Heaven's Thunder", from = 0.0, until = 0.62, move = &"heavens_thunder"},
	&"thunderclap": {name = "Double Thunderclap", from = 0.24, until = 0.88, move = &"thunderclap"},
	&"thunder_rise": {name = "Thunder Dragon", from = 0.0, until = 0.53, extra = {dragon = true, cheer = "DRAGON FOOD!"}},
	&"moon_blade": {name = "Twin Crescents", from = 0.24, until = 0.72, move = &"moon_blade", extra = {sky = true, cheer = "OVER THE MOON!"}},
}

## The words are explained in moves.gd. Extra ones for weapons:
## limb: "blade_f" is the weapon in the front hand, "blade_b" the one in the back hand
## both: both weapons cut at once      rear: how far behind the Captain it also hits
## blaze: sends flames along the ground
## quake: ice spikes burst out of the ground      wave: sends out a crescent of wind
## gust: how big the curl of wind is      magma: how big the burst of rock and fire is
## powers: what holding Punch does, alone and with each direction. Weapons without one charge their big ending.
## past: dashes right through the nearest enemy      sheathe: the last hit lands on everyone the dash cut
## bolts: the last hit calls lightning down on everyone the first one threw up
## storm: cuts of light all round him      crescent: the flying blade      twister: sends a tornado forward
## giant: the fan grows this big for one swing      ride: he goes up inside a tornado with whoever he hit
## gale: wind blows across the whole room
## fangs: huge cuts, then a spirit wolf bites      crossed: a giant cross lands on everyone the dash cut
## cyclone: he rises inside a tower of blades      saws: throws both blades, which fly back
## special: a power with its own script, see room/weapon_power.gd      vault: leaps across and crashes down
## pull: drags the enemy closer        tip: hits harder at the far end
const MOVES: Dictionary[StringName, Dictionary] = {
	# Only after a second tap, see AGAIN.
	&"heavens_thunder": {name = "Heaven's Thunder", damage = 46, push = 500, reach = 150, step = 60, rush = 900, seek = 250, limb = &"blade_f", up = 300, high = 150, heavy = true, finisher = true, hits_down = true, sky = true, rebound = true, pillar = true, cheer = "HEAVEN SENT!"},
	&"draw_cut": {name = "Draw Cut", damage = 10, push = 105, reach = 53, step = 85, limb = &"blade_f", head = true, high = 75},
	&"return_cut": {name = "Return Cut", damage = 13, push = 130, reach = 55, step = 78, limb = &"blade_f", head = true, high = 75},
	&"rising_cut": {name = "Rising Cut", damage = 16, push = 85, reach = 52, step = 65, limb = &"blade_f", launch = true, up = 470, head = true, high = 75},
	&"crescent_cut": {name = "Crescent Cut", damage = 23, push = 320, reach = 67, step = 99, limb = &"blade_f", heavy = true, head = true, high = 130, finisher = true, hits_down = true},
	&"cleave": {name = "Cleave", damage = 26, push = 190, reach = 60, step = 61, limb = &"blade_f", heavy = true, hits_down = true, head = true, high = 75},
	&"pass_cut": {name = "Passing Cut", damage = 16, push = 230, reach = 68, step = 215, limb = &"blade_f", head = true, high = 75},
	&"flash_draw": {name = "Flash Draw", damage = 19, push = 300, reach = 74, step = 163, limb = &"blade_f", heavy = true, head = true, high = 75},
	&"falling_edge": {name = "Falling Edge", damage = 20, push = 245, reach = 59, step = 260, limb = &"blade_f", heavy = true, head = true, high = 75},
	# What holding Punch does with a katana.
	&"thunderclap": {
		name = "Thunderclap", damage = 42, push = 420, reach = 46, step = 0, limb = &"blade_f", up = 300, high = 100, heavy = true, finisher = true, hits_down = true, through = 1800, past = 460.0, sheathe = true, charge = &"thunder_charge",
		limbs = [&"blade_f", &"blade_f"], small = {damage = 6, push = 0, up = 0, heavy = false, finisher = false, hits_down = false},
	},
	&"thunder_rise": {
		name = "Thunder Rise", damage = 30, push = 30, reach = 62, step = 90, rush = 1500, seek = 270, limb = &"blade_f", up = 0, high = 140, heavy = true, finisher = true, hits_down = true, leap = 400, float = 0.62, bolts = true, slam = 900, charge = &"rise_charge",
		limbs = [&"blade_f", &"blade_f"], small = {damage = 14, up = 540, slam = 0, finisher = false, hits_down = false},
	},
	&"moon_blade": {name = "Moonlit Crescent", damage = 46, push = 820, reach = 40, step = -60, limb = &"blade_f", up = 170, high = 90, heavy = true, finisher = true, hits_down = true, palm = true, crescent = true, eyes = true, charge = &"moon_charge"},
	&"storm_eye": {
		name = "Eye of the Storm", damage = 26, push = 560, reach = 84, rear = 84, step = 0, limb = &"blade_f", up = 260, high = 110, heavy = true, finisher = true, hits_down = true, hurls = true, storm = true, charge = &"eye_charge",
		limbs = [&"blade_f", &"blade_f", &"blade_f", &"blade_f", &"blade_f", &"blade_f", &"blade_f", &"blade_f"], small = {damage = 3, push = 8, up = 0, heavy = false, finisher = false, hits_down = false, hurls = false},
	},
	# What holding Punch does with the nunchucks.
	&"drum_solo": {name = "Drum Solo", damage = 36, push = 0, reach = 460, step = 0, limb = &"blade_f", up = 200, high = 110, heavy = true, finisher = true, hits_down = true, special = &"drum", cheer = "ENCORE!", charge = &"drum_charge", small = {damage = 4}},
	&"pinball": {name = "Pinball", damage = 40, push = 30, reach = 460, step = 0, limb = &"blade_f", up = 760, high = 110, heavy = true, finisher = true, hits_down = true, special = &"pinball", cheer = "JACKPOT!", charge = &"pinball_charge", small = {damage = 5}},
	&"sky_chopper": {name = "Sky Chopper", damage = 44, push = 30, reach = 460, blast = 80, step = 0, limb = &"blade_f", up = 760, high = 120, heavy = true, finisher = true, hits_down = true, special = &"chopper", cheer = "BOING!", charge = &"chopper_charge", small = {damage = 4}},
	&"delayed_thunder": {name = "Delayed Thunder", damage = 34, push = 220, reach = 460, step = 0, limb = &"blade_f", up = 450, high = 110, heavy = true, finisher = true, hits_down = true, special = &"delayed", cheer = "TOO SLOW!", charge = &"delayed_charge", small = {damage = 4}},
	# What holding Punch does with the sai. Only the last one sends them to the stars.
	&"needle_storm": {name = "Needle Storm", damage = 36, push = 30, reach = 460, step = 0, limb = &"blade_f", up = 860, high = 140, heavy = true, finisher = true, hits_down = true, special = &"needles", cheer = "PINNED IT!", charge = &"needle_charge", small = {damage = 3}},
	&"wall_pin": {name = "Wall Pin", damage = 34, push = 230, reach = 460, step = 0, limb = &"blade_f", up = 520, high = 110, heavy = true, finisher = true, hits_down = true, special = &"wallpin", cheer = "STUCK!", charge = &"wallpin_charge", small = {damage = 6}},
	&"trident_rise": {name = "Trident Rise", damage = 40, push = 40, reach = 460, step = 0, limb = &"blade_f", up = 880, high = 120, heavy = true, finisher = true, hits_down = true, special = &"trident", cheer = "SKEWERED!", charge = &"trident_charge", small = {damage = 5}},
	&"shooting_star": {name = "Shooting Star", damage = 44, push = 200, reach = 460, step = 0, limb = &"blade_f", up = 500, high = 110, heavy = true, finisher = true, hits_down = true, special = &"star", cheer = "MAKE A WISH!", charge = &"star_charge", small = {damage = 6}},
	# What holding Punch does with the double axes.
	&"anvil_drop": {name = "Anvil Drop", damage = 48, push = 30, reach = 460, step = 0, limb = &"blade_f", up = 800, high = 120, heavy = true, finisher = true, hits_down = true, special = &"anvil", cheer = "CLANG!", charge = &"anvil_charge", small = {damage = 6}},
	&"iron_bull": {name = "Iron Bull", damage = 44, push = 230, reach = 460, step = 0, limb = &"blade_f", up = 520, high = 120, heavy = true, finisher = true, hits_down = true, special = &"bull", cheer = "OLE!", charge = &"bull_charge", small = {damage = 8}},
	&"catapult": {name = "Catapult", damage = 40, push = 40, reach = 460, step = 0, limb = &"blade_f", up = 900, high = 110, heavy = true, finisher = true, hits_down = true, special = &"catapult", cheer = "AIRBORNE!", charge = &"catapult_charge", small = {damage = 5}},
	&"giant_swing": {name = "Giant Swing", damage = 46, push = 220, reach = 460, step = 0, limb = &"blade_f", up = 500, high = 110, heavy = true, finisher = true, hits_down = true, special = &"swing", cheer = "GOODBYE!", charge = &"swing_charge", small = {damage = 5}},
	# What holding Punch does with the chain sickle.
	&"rag_doll": {name = "Rag Doll", damage = 36, push = 30, reach = 460, step = 0, limb = &"blade_f", up = 800, high = 120, heavy = true, finisher = true, hits_down = true, special = &"ragdoll", cheer = "WHEEE!", charge = &"ragdoll_charge", small = {damage = 9}},
	&"ice_curling": {name = "Ice Curling", damage = 42, push = 230, reach = 460, step = 0, limb = &"blade_f", up = 520, high = 110, heavy = true, finisher = true, hits_down = true, special = &"curling", cheer = "SWEEP!", charge = &"curling_charge", small = {damage = 7}},
	&"glacier_lift": {name = "Glacier Lift", damage = 40, push = 30, reach = 460, step = 0, limb = &"blade_f", up = 420, high = 120, heavy = true, finisher = true, hits_down = true, special = &"glacier", cheer = "BRAIN FREEZE!", charge = &"glacier_charge", small = {damage = 7}},
	&"moonshot": {name = "Moonshot", damage = 46, push = 200, reach = 460, step = 0, limb = &"blade_f", up = 500, high = 110, heavy = true, finisher = true, hits_down = true, special = &"moonshot", cheer = "MOONWALK!", charge = &"moonshot_charge", small = {damage = 6}},
	# What holding Punch does with the twin machetes.
	&"tiger_pounce": {name = "Tiger Pounce", damage = 42, push = 40, reach = 460, step = 0, limb = &"blade_f", up = 820, high = 120, heavy = true, finisher = true, hits_down = true, special = &"tiger", cheer = "ROAR!", charge = &"tiger_charge", small = {damage = 8}},
	&"vine_swing": {name = "Vine Swing", damage = 44, push = 230, reach = 460, step = 0, limb = &"blade_f", up = 520, high = 120, heavy = true, finisher = true, hits_down = true, special = &"vine", cheer = "TIMBER!", charge = &"vine_charge", small = {damage = 8}},
	&"phoenix_rise": {name = "Phoenix Rise", damage = 42, push = 30, reach = 460, step = 0, limb = &"blade_f", up = 560, high = 120, heavy = true, finisher = true, hits_down = true, special = &"phoenix", cheer = "REBORN!", charge = &"phoenix_charge", small = {damage = 6}},
	&"fireworks": {name = "Fireworks", damage = 46, push = 160, reach = 460, step = 0, limb = &"blade_f", up = 500, high = 110, heavy = true, finisher = true, hits_down = true, special = &"fireworks", cheer = "OOH! AAH!", charge = &"fireworks_charge", small = {damage = 6}},
	# Magic, cast with its own button whatever he holds.
	&"magic_fire": {name = "Fire Blast", button = &"magic", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"mfire"},
	&"magic_fire_great": {name = "Great Fireball", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"fgreat"},
	&"magic_fire_eagle": {name = "Fire Eagle", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"feagle"},
	&"magic_fire_erupt": {name = "Eruption", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"ferupt"},
	&"magic_fire_sun": {name = "Falling Sun", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"fsun"},
	&"magic_time": {name = "Time Stop", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"mtime"},
	&"magic_bless": {name = "Bless", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"mbless"},
	&"magic_clone": {name = "Shadow Clone", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"mclone"},
	&"magic_raise": {name = "Raise the Fallen", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"mraise"},
	&"magic_void": {name = "Black Hole", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"mvoid"},
	&"magic_wind": {name = "Wind Gust", button = &"magic", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"mwind"},
	&"magic_wind_razor": {name = "Razor Wind", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"wrazor"},
	&"magic_wind_drill": {name = "Air Drill", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"wdrill"},
	&"magic_wind_geyser": {name = "Sky Geyser", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"wgeyser"},
	&"magic_wind_twister": {name = "Heaven's Twister", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"wtwister"},
	&"magic_lightning": {name = "Lightning Blast", button = &"magic", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"mbolt"},
	&"magic_lightning_storm": {name = "Storm Cloud", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"tstorm"},
	&"magic_lightning_flash": {name = "Flash Step", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"tflash"},
	&"magic_lightning_cage": {name = "Thunder Cage", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"tcage"},
	&"magic_lightning_spear": {name = "Sky Spear", damage = 1, push = 0, reach = 60, step = 0, limb = &"hand_f", high = 120, special = &"tspear"},
	# The wind staff's own strikes.
	&"gust_sweep": {name = "Gust Sweep", damage = 11, push = 190, reach = 72, step = 90, limb = &"blade_f", rear = 55, high = 80, gust = 0.8},
	&"leaf_spin": {name = "Falling Leaf", damage = 8, push = 70, reach = 70, step = 70, limb = &"blade_f", limbs = [&"blade_f", &"blade_f"], small = {push = 30}, high = 130, hits_down = true, gust = 0.9},
	&"zephyr_lift": {name = "Zephyr Lift", damage = 15, push = 70, reach = 66, step = 70, limb = &"blade_f", launch = true, up = 500, high = 80, gust = 1.0},
	&"tempest_ring": {name = "Tempest Ring", damage = 22, push = 380, reach = 86, step = 40, limb = &"blade_f", heavy = true, rear = 86, high = 130, finisher = true, hits_down = true, gust = 1.6},
	&"wind_step": {name = "Wind Step", damage = 16, push = 150, reach = 70, step = 200, limb = &"blade_f", high = 80, gust = 0.9},
	# The magma maul's own strikes.
	&"ember_shove": {name = "Ember Shove", damage = 15, push = 180, reach = 66, step = 55, limb = &"blade_f", high = 75, magma = 0.7},
	&"lava_swing": {name = "Lava Swing", damage = 18, push = 240, reach = 74, step = 40, limb = &"blade_f", rear = 50, high = 80, magma = 0.9},
	&"uproot": {name = "Uproot", damage = 20, push = 70, reach = 66, step = 45, limb = &"blade_f", launch = true, up = 480, high = 80, magma = 1.1},
	&"crater_smash": {name = "Crater Smash", damage = 30, push = 300, reach = 80, step = 40, limb = &"blade_f", heavy = true, rear = 60, high = 130, finisher = true, hits_down = true, magma = 1.6},
	&"boulder_charge": {name = "Boulder Charge", damage = 19, push = 260, reach = 64, step = 170, limb = &"blade_f", heavy = true, high = 80, magma = 0.8},
	&"backdraft": {name = "Backdraft", damage = 22, push = 280, reach = 70, step = 40, limb = &"blade_f", heavy = true, rear = 70, high = 80, magma = 1.0},
	&"meteor_drop": {name = "Meteor Drop", damage = 24, push = 230, reach = 62, step = 120, limb = &"blade_f", heavy = true, rear = 45, high = 90, hits_down = true, magma = 1.3},
	&"tremor": {name = "Tremor", damage = 10, push = 90, reach = 80, step = 50, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f"], small = {push = 20}, high = 130, hits_down = true, magma = 0.8},
	&"magma_wheel": {name = "Magma Wheel", damage = 11, push = 140, reach = 74, step = 60, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f"], rear = 60, small = {push = 30}, high = 130, hits_down = true, magma = 0.9},
	&"eruption": {name = "Eruption", damage = 18, push = 190, reach = 80, step = 40, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f"], up = 470, rear = 55, finisher = true, heavy = true, hits_down = true, small = {push = 10, up = 210, heavy = false, finisher = false}, high = 130, magma = 1.5},
	# What holding Punch does with the maul.
	&"volcano_heart": {name = "Volcano Heart", damage = 46, push = 40, reach = 380, step = 0, limb = &"blade_f", up = 860, high = 120, heavy = true, finisher = true, hits_down = true, special = &"volcano", cheer = "BLOWN AWAY!", charge = &"volcano_charge", small = {damage = 6}},
	&"magma_fault": {name = "Magma Fault", damage = 46, push = 160, reach = 470, step = 0, limb = &"blade_f", up = 260, high = 110, heavy = true, finisher = true, hits_down = true, special = &"fault", cheer = "CRISPY!", charge = &"fault_charge"},
	&"stone_colossus": {name = "Stone Colossus", damage = 48, push = 40, reach = 380, step = 0, limb = &"blade_f", up = 880, high = 120, heavy = true, finisher = true, hits_down = true, special = &"fist", cheer = "ROCKED!", charge = &"colossus_charge", small = {damage = 10}},
	&"meteor_pitch": {name = "Meteor Pitch", damage = 50, push = 240, reach = 520, step = 0, limb = &"blade_f", up = 420, high = 100, heavy = true, finisher = true, hits_down = true, special = &"pitch", cheer = "OUT OF THE PARK!", charge = &"pitch_charge"},
	# What holding Punch does with the wind staff.
	&"echo_monks": {name = "Echo Monks", damage = 40, push = 200, reach = 420, step = 0, limb = &"blade_f", up = 430, high = 130, heavy = true, finisher = true, hits_down = true, special = &"monks", cheer = "OUTNUMBERED!", charge = &"monks_charge", small = {damage = 6}},
	&"comet_vault": {name = "Comet Vault", damage = 52, push = 220, reach = 95, step = 0, limb = &"blade_f", up = 430, high = 110, heavy = true, finisher = true, hits_down = true, special = &"comet", vault = true, cheer = "METEOR MAN!", charge = &"vault_charge", small = {damage = 8}},
	&"mountain_rising": {name = "Mountain Rising", damage = 44, push = 90, reach = 330, step = 0, limb = &"blade_f", up = 450, high = 120, heavy = true, finisher = true, hits_down = true, special = &"mountain", leap = 330, cheer = "KING OF THE HILL!", charge = &"mountain_charge", small = {damage = 10}},
	&"temple_bell": {name = "Temple Bell", damage = 36, push = 160, reach = 420, step = 0, limb = &"blade_f", up = 470, high = 130, heavy = true, finisher = true, hits_down = true, special = &"bell", cheer = "DING DONG!", charge = &"bell_charge", small = {damage = 9}},
	# What holding Punch does with the rope dart.
	&"star_orbit": {name = "Star Orbit", damage = 36, push = 260, reach = 175, step = 0, limb = &"blade_f", up = 380, high = 100, heavy = true, finisher = true, hits_down = true, special = &"orbit", cheer = "STARSTRUCK!", charge = &"orbit_charge", small = {damage = 4}},
	&"dragon_tongue": {name = "Dragon's Tongue", damage = 40, push = 120, reach = 520, step = 0, limb = &"blade_f", up = 440, high = 100, heavy = true, finisher = true, hits_down = true, special = &"reel", cheer = "SPAT OUT!", charge = &"tongue_charge", small = {damage = 12}},
	&"serpent_pit": {name = "Serpent Pit", damage = 34, push = 60, reach = 420, step = 0, limb = &"blade_f", up = 420, high = 130, heavy = true, finisher = true, hits_down = true, special = &"serpents", cheer = "SNAKE SNACK!", charge = &"pit_charge", small = {damage = 9}},
	&"wrecking_ball": {name = "Wrecking Ball", damage = 30, push = 200, reach = 330, step = 0, limb = &"blade_f", up = 420, high = 100, heavy = true, finisher = true, hits_down = true, special = &"wreck", cheer = "BYE BYE!", charge = &"wreck_charge", small = {damage = 8}},
	# What holding Punch does with the twin blades.
	&"hundred_fangs": {
		name = "Wolf's Bite", damage = 30, push = 300, reach = 90, rear = 90, step = 0, seek = 250, rush = 900, limb = &"blade_f", up = 300, high = 120, heavy = true, finisher = true, hits_down = true, hurls = true, sky = true, fangs = true, cheer = "WOLF FOOD!", charge = &"fang_charge",
		limbs = [&"blade_f", &"blade_b", &"blade_f", &"blade_b", &"blade_f", &"blade_b", &"blade_f", &"blade_b"], small = {damage = 3, push = 8, up = 0, heavy = false, finisher = false, hits_down = false, hurls = false, sky = false},
	},
	&"cross_fang": {
		name = "Cross Fang", damage = 46, push = 260, reach = 46, step = 0, limb = &"blade_f", up = 420, high = 100, heavy = true, finisher = true, hits_down = true, through = 1800, past = 460.0, sheathe = true, crossed = true, charge = &"cross_charge",
		limbs = [&"blade_f", &"blade_b"], small = {damage = 7, push = 0, up = 0, heavy = false, finisher = false, hits_down = false},
	},
	&"twin_cyclone": {
		name = "Twin Cyclone", damage = 34, push = 120, reach = 68, rear = 68, step = 60, rush = 1500, seek = 270, limb = &"blade_f", up = 380, high = 130, heavy = true, finisher = true, hits_down = true, sky = true, ride = true, cyclone = true, cheer = "INTO THE EYE!", charge = &"cyclone_charge",
		limbs = [&"blade_f", &"blade_b", &"blade_f", &"blade_b", &"blade_f", &"blade_b", &"blade_f"], small = {damage = 4, push = 0, up = 420, sky = false, heavy = false, finisher = false, hits_down = false},
	},
	&"saw_moons": {name = "Saw Moons", damage = 40, push = 140, reach = 40, step = 0, limb = &"blade_f", up = 420, high = 90, heavy = true, finisher = true, hits_down = true, saws = true, eyes = true, charge = &"saw_charge", small = {damage = 5}},
	# What holding Punch does with the fans.
	&"send_tornado": {
		name = "Runaway Tornado", damage = 26, push = 620, reach = 40, step = -50, limb = &"blade_f", up = 330, high = 120, heavy = true, finisher = true, hits_down = true, twister = true, cheer = "GONE WITH THE WIND!", charge = &"tornado_charge", small = {damage = 10, push = 0, up = 380},
	},
	&"titan_fan": {name = "Titan Fan", damage = 50, push = 500, reach = 120, step = 60, rush = 900, seek = 250, limb = &"blade_f", up = 300, high = 150, heavy = true, finisher = true, hits_down = true, sky = true, giant = 128.0, cheer = "SWATTED!", charge = &"titan_charge"},
	&"tornado_dance": {
		name = "Tornado Dance", damage = 32, push = 60, reach = 66, rear = 66, step = 90, rush = 1500, seek = 270, limb = &"blade_f", up = 0, slam = 1000, high = 130, heavy = true, finisher = true, hits_down = true, ride = true, charge = &"dance_charge",
		limbs = [&"blade_f", &"blade_b", &"blade_f", &"blade_b", &"blade_f", &"blade_b", &"blade_f"], small = {damage = 5, push = 0, up = 420, slam = 0, heavy = false, finisher = false, hits_down = false},
	},
	&"great_gale": {name = "Great Gale", damage = 40, push = 900, reach = 40, step = -40, limb = &"blade_f", up = 190, high = 170, heavy = true, finisher = true, hits_down = true, gale = true, eyes = true, charge = &"gale_charge"},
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
	&"ball_cast": {name = "Ball Cast", limb = &"blade_f", limbs = [&"blade_f", &"blade_b"], reach = 78, damage = 14, push = 90, step = 120, pull = true, head = true, small = {push = 35, heavy = false, up = 0, damage = 11}, high = 130, hits_down = true},
	&"ball_arc": {name = "Falling Moon", limb = &"blade_b", limbs = [&"blade_b", &"blade_f"], reach = 78, damage = 17, push = 80, step = 130, heavy = true, pull = true, head = true, small = {push = 35, heavy = false, up = 0, damage = 11}, high = 130, hits_down = true},
	&"ball_reel": {name = "Reel and Reap", limb = &"blade_f", limbs = [&"blade_f", &"blade_b", &"blade_b"], reach = 78, damage = 18, push = 80, step = 120, heavy = true, pull = true, head = true, small = {push = 60, heavy = false, up = 0, damage = 10}, high = 130, hits_down = true},
	&"sickle_rise": {name = "Rising Sickle", limb = &"blade_f", limbs = [&"blade_f", &"blade_b"], reach = 78, damage = 19, push = 60, step = 130, heavy = true, launch = true, up = 470, head = true, small = {push = 35, heavy = false, up = 0, damage = 11}, high = 130, hits_down = true},
	&"ball_orbit": {name = "Iron Orbit", limb = &"blade_b", limbs = [&"blade_b", &"blade_f", &"blade_b", &"blade_f", &"blade_f"], reach = 78, damage = 36, push = 320, step = 140, rear = 60, heavy = true, finisher = true, both = true, quake = true, small = {push = 12, heavy = false, up = 0, damage = 9, finisher = false}, high = 130, hits_down = true},
	&"sickle_rush": {name = "Reaping Rush", limb = &"blade_b", limbs = [&"blade_b", &"blade_b", &"blade_f"], reach = 78, damage = 15, push = 120, step = 260, pull = true, head = true, small = {push = 90, heavy = false, up = 0, damage = 10}, high = 130, hits_down = true},
	&"sickle_hook": {name = "Hook Counter", limb = &"blade_b", limbs = [&"blade_b", &"blade_f"], reach = 78, damage = 22, push = 110, step = 150, rear = 50, heavy = true, pull = true, head = true, small = {push = 35, heavy = false, up = 0, damage = 13}, high = 130, hits_down = true},
	&"ball_drop": {name = "Meteor Chain", limb = &"blade_b", limbs = [&"blade_b", &"blade_f"], reach = 78, damage = 22, push = 220, step = 150, heavy = true, both = true, small = {push = 35, heavy = false, up = 0, damage = 12}, high = 75, hits_down = true},
	&"rain_step": {name = "Rain Step", damage = 8, push = 110, reach = 68, step = 260, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f"], small = {push = 70}, high = 130, hits_down = true},
	&"turning_cut": {name = "Turning Cut", damage = 17, push = 120, reach = 68, step = 130, limb = &"blade_f", rear = 45, head = true, high = 130, hits_down = true},
	&"blade_cyclone": {name = "Blade Cyclone", damage = 9, push = 130, reach = 68, step = 110, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f"], rear = 50, small = {push = 30}, high = 130, hits_down = true},
	&"thousand_cuts": {name = "Thousand Cuts", damage = 7, push = 120, reach = 68, step = 120, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f", &"blade_f", &"blade_f"], small = {push = 25}, high = 130, hits_down = true},
	&"moonlit_flip": {name = "Moonlit Flip", damage = 19, push = 300, reach = 68, step = 120, limb = &"blade_f", limbs = [&"blade_f", &"blade_f"], finisher = true, heavy = true, hits_down = true, small = {push = 10, up = 300, heavy = false, finisher = false}, high = 130},
	&"dragon_rise": {name = "Dragon Rise", damage = 14, push = 190, reach = 68, step = 110, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f"], up = 430, rear = 50, finisher = true, heavy = true, hits_down = true, small = {push = 10, up = 200, heavy = false, finisher = false}, high = 130},
	&"needle_rush": {name = "Needle Rush", damage = 8, push = 110, reach = 55, step = 260, limb = &"blade_f", limbs = [&"blade_f", &"blade_b", &"blade_f"], small = {push = 70}, high = 130, hits_down = true},
	&"backhand_spin": {name = "Backhand Spin", damage = 17, push = 120, reach = 55, step = 130, limb = &"blade_f", rear = 45, head = true, high = 130, hits_down = true},
	&"razor_cyclone": {name = "Razor Cyclone", damage = 9, push = 130, reach = 55, step = 110, limb = &"blade_b", limbs = [&"blade_b", &"blade_b", &"blade_b"], rear = 50, small = {push = 30}, high = 130, hits_down = true},
	&"hundred_bites": {name = "Hundred Bites", damage = 7, push = 120, reach = 55, step = 120, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_b", &"blade_f", &"blade_f"], small = {push = 25}, high = 130, hits_down = true},
	&"hawk_flip": {name = "Hawk Flip", damage = 19, push = 300, reach = 55, step = 120, limb = &"blade_b", limbs = [&"blade_b", &"blade_f"], finisher = true, heavy = true, hits_down = true, small = {push = 10, up = 300, heavy = false, finisher = false}, high = 130},
	&"rising_fangs": {name = "Rising Fangs", damage = 14, push = 190, reach = 55, step = 110, limb = &"blade_b", limbs = [&"blade_b", &"blade_b", &"blade_b"], up = 430, rear = 50, finisher = true, heavy = true, hits_down = true, small = {push = 10, up = 200, heavy = false, finisher = false}, high = 130},
	&"viper_steps": {name = "Viper Steps", damage = 8, push = 110, reach = 104, step = 260, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f"], small = {push = 70}, high = 130, hits_down = true},
	&"turning_dart": {name = "Turning Dart", damage = 17, push = 120, reach = 104, step = 130, limb = &"blade_f", rear = 45, head = true, high = 130, hits_down = true},
	&"comet_ring": {name = "Comet Ring", damage = 9, push = 130, reach = 104, step = 110, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f"], rear = 50, small = {push = 30}, high = 130, hits_down = true},
	&"raining_darts": {name = "Raining Darts", damage = 7, push = 120, reach = 104, step = 120, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f", &"blade_f", &"blade_f"], small = {push = 25}, high = 130, hits_down = true},
	&"flipping_comet": {name = "Flipping Comet", damage = 19, push = 300, reach = 104, step = 120, limb = &"blade_f", limbs = [&"blade_f", &"blade_f"], finisher = true, heavy = true, hits_down = true, small = {push = 10, up = 300, heavy = false, finisher = false}, high = 130},
	&"serpent_rise": {name = "Serpent Rise", damage = 14, push = 190, reach = 104, step = 110, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f"], up = 430, rear = 50, finisher = true, heavy = true, hits_down = true, small = {push = 10, up = 200, heavy = false, finisher = false}, high = 130},
	&"driving_thrusts": {name = "Driving Thrusts", damage = 9, push = 110, reach = 69, step = 260, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f"], small = {push = 70}, high = 130, hits_down = true},
	&"turning_pole": {name = "Turning Pole", damage = 19, push = 120, reach = 69, step = 130, limb = &"blade_f", rear = 45, head = true, high = 130, hits_down = true},
	&"windmill": {name = "Windmill", damage = 10, push = 130, reach = 69, step = 110, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f"], rear = 50, small = {push = 30}, high = 130, hits_down = true},
	&"monkey_storm": {name = "Monkey Storm", damage = 8, push = 120, reach = 69, step = 120, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f", &"blade_f", &"blade_f"], small = {push = 25}, high = 130, hits_down = true},
	&"pole_vault_slam": {name = "Pole Vault Slam", damage = 21, push = 300, reach = 69, step = 120, limb = &"blade_f", limbs = [&"blade_f", &"blade_f"], finisher = true, heavy = true, hits_down = true, small = {push = 10, up = 300, heavy = false, finisher = false}, high = 130},
	&"pillar_of_heaven": {name = "Pillar of Heaven", damage = 16, push = 190, reach = 69, step = 110, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f"], up = 430, rear = 50, finisher = true, heavy = true, hits_down = true, small = {push = 10, up = 200, heavy = false, finisher = false}, high = 130},
	&"rolling_thunder": {name = "Rolling Thunder", damage = 8, push = 110, reach = 56, step = 260, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f"], small = {push = 70}, high = 130, hits_down = true},
	&"blind_whip": {name = "Blind Whip", damage = 17, push = 120, reach = 56, step = 130, limb = &"blade_f", rear = 45, head = true, high = 130, hits_down = true},
	&"chain_cyclone": {name = "Chain Cyclone", damage = 9, push = 130, reach = 56, step = 110, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f"], rear = 50, small = {push = 30}, high = 130, hits_down = true},
	&"hornet_swarm": {name = "Hornet Swarm", damage = 7, push = 120, reach = 56, step = 120, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f", &"blade_f", &"blade_f"], small = {push = 25}, high = 130, hits_down = true},
	&"thunder_flip": {name = "Thunder Flip", damage = 19, push = 300, reach = 56, step = 120, limb = &"blade_f", limbs = [&"blade_f", &"blade_f"], finisher = true, heavy = true, hits_down = true, small = {push = 10, up = 300, heavy = false, finisher = false}, high = 130},
	&"rising_dragon_chain": {name = "Rising Dragon Chain", damage = 14, push = 190, reach = 56, step = 110, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f"], up = 430, rear = 50, finisher = true, heavy = true, hits_down = true, small = {push = 10, up = 200, heavy = false, finisher = false}, high = 130},
	&"raven_rush": {name = "Raven Rush", damage = 8, push = 110, reach = 58, step = 260, limb = &"blade_f", limbs = [&"blade_f", &"blade_b", &"blade_f"], small = {push = 70}, high = 130, hits_down = true},
	&"turning_prongs": {name = "Turning Prongs", damage = 17, push = 120, reach = 58, step = 130, limb = &"blade_f", rear = 45, head = true, high = 130, hits_down = true},
	&"silver_pinwheel": {name = "Silver Pinwheel", damage = 9, push = 130, reach = 58, step = 110, limb = &"blade_b", limbs = [&"blade_b", &"blade_b", &"blade_b"], rear = 50, small = {push = 30}, high = 130, hits_down = true},
	&"raven_flock": {name = "Raven Flock", damage = 7, push = 120, reach = 58, step = 120, limb = &"blade_f", limbs = [&"blade_f", &"blade_b", &"blade_f", &"blade_f", &"blade_f"], small = {push = 25}, high = 130, hits_down = true},
	&"swooping_flip": {name = "Swooping Flip", damage = 19, push = 300, reach = 58, step = 120, limb = &"blade_f", limbs = [&"blade_f", &"blade_b"], finisher = true, heavy = true, hits_down = true, small = {push = 10, up = 300, heavy = false, finisher = false}, high = 130},
	&"rising_talons": {name = "Rising Talons", damage = 14, push = 190, reach = 58, step = 110, limb = &"blade_b", limbs = [&"blade_b", &"blade_b", &"blade_f"], up = 430, rear = 50, finisher = true, heavy = true, hits_down = true, small = {push = 10, up = 200, heavy = false, finisher = false}, high = 130},
	&"gale_step": {name = "Gale Step", damage = 8, push = 110, reach = 88, step = 260, limb = &"blade_f", limbs = [&"blade_f", &"blade_b", &"blade_f"], small = {push = 70}, high = 130, hits_down = true},
	&"turning_leaf": {name = "Turning Leaf", damage = 17, push = 120, reach = 88, step = 130, limb = &"blade_b", rear = 45, head = true, high = 130, hits_down = true},
	&"typhoon": {name = "Typhoon", damage = 9, push = 130, reach = 88, step = 110, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f"], rear = 50, small = {push = 30}, high = 130, hits_down = true},
	&"petal_storm": {name = "Petal Storm", damage = 7, push = 120, reach = 88, step = 120, limb = &"blade_f", limbs = [&"blade_f", &"blade_b", &"blade_f", &"blade_b", &"blade_f"], small = {push = 25}, high = 130, hits_down = true},
	&"swallow_flip": {name = "Swallow Flip", damage = 19, push = 300, reach = 88, step = 120, limb = &"blade_f", limbs = [&"blade_f", &"blade_f"], finisher = true, heavy = true, hits_down = true, small = {push = 10, up = 300, heavy = false, finisher = false}, high = 130},
	&"rising_typhoon": {name = "Rising Typhoon", damage = 14, push = 190, reach = 88, step = 110, limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_f"], up = 430, rear = 50, finisher = true, heavy = true, hits_down = true, small = {push = 10, up = 200, heavy = false, finisher = false}, high = 130},
	&"rampage": {name = "Rampage", damage = 9, push = 110, reach = 58, step = 260, limb = &"blade_f", limbs = [&"blade_f", &"blade_b", &"blade_f"], small = {push = 70}, high = 130, hits_down = true},
	&"turning_chop": {name = "Turning Chop", damage = 19, push = 120, reach = 58, step = 130, limb = &"blade_b", rear = 45, head = true, high = 130, hits_down = true},
	&"iron_tornado": {name = "Iron Tornado", damage = 10, push = 130, reach = 58, step = 110, limb = &"blade_b", limbs = [&"blade_b", &"blade_b", &"blade_b"], rear = 50, small = {push = 30}, high = 130, hits_down = true},
	&"timber_storm": {name = "Timber Storm", damage = 8, push = 120, reach = 58, step = 120, limb = &"blade_f", limbs = [&"blade_f", &"blade_b", &"blade_f", &"blade_f", &"blade_f"], small = {push = 25}, high = 130, hits_down = true},
	&"meteor_flip": {name = "Meteor Flip", damage = 21, push = 300, reach = 58, step = 120, limb = &"blade_f", limbs = [&"blade_f", &"blade_f"], finisher = true, heavy = true, hits_down = true, small = {push = 10, up = 300, heavy = false, finisher = false}, high = 130},
	&"forge_eruption": {name = "Forge Eruption", damage = 16, push = 190, reach = 58, step = 110, limb = &"blade_b", limbs = [&"blade_b", &"blade_b", &"blade_f"], up = 430, rear = 50, finisher = true, heavy = true, hits_down = true, small = {push = 10, up = 200, heavy = false, finisher = false}, high = 130},
	&"harvest_rush": {name = "Harvest Rush", limb = &"blade_b", limbs = [&"blade_b", &"blade_b", &"blade_f", &"blade_b"], reach = 78, damage = 16, push = 110, step = 300, heavy = true, head = true, small = {push = 80, heavy = false, up = 0, damage = 9}, high = 130, hits_down = true},
	&"turning_reaper": {name = "Turning Reaper", limb = &"blade_b", limbs = [&"blade_b", &"blade_f", &"blade_b"], reach = 78, damage = 18, push = 100, step = 160, rear = 55, heavy = true, head = true, small = {push = 35, heavy = false, up = 0, damage = 11}, high = 130, hits_down = true},
	&"moon_ring": {name = "Moon Ring", limb = &"blade_b", limbs = [&"blade_b", &"blade_f", &"blade_b", &"blade_f", &"blade_b", &"blade_f"], reach = 78, damage = 18, push = 110, step = 130, rear = 60, heavy = true, small = {push = 15, heavy = false, up = 0, damage = 7}, high = 130, hits_down = true},
	&"falling_stars": {name = "Falling Stars", limb = &"blade_b", limbs = [&"blade_b", &"blade_f", &"blade_b", &"blade_f", &"blade_b", &"blade_f", &"blade_b", &"blade_f"], reach = 78, damage = 24, push = 110, step = 150, heavy = true, head = true, quake = true, small = {push = 15, heavy = false, up = 0, damage = 6}, high = 130, hits_down = true},
	&"eclipse_flip": {name = "Eclipse Flip", limb = &"blade_b", limbs = [&"blade_b", &"blade_f", &"blade_f"], reach = 78, damage = 38, push = 300, step = 130, heavy = true, finisher = true, both = true, quake = true, small = {push = 10, heavy = false, up = 300, damage = 13, finisher = false}, high = 130, hits_down = true},
	&"crescent_rise": {name = "Crescent Rise", limb = &"blade_b", limbs = [&"blade_b", &"blade_f", &"blade_b", &"blade_f", &"blade_f"], reach = 78, damage = 34, push = 190, up = 440, step = 120, rear = 60, heavy = true, finisher = true, both = true, wave = true, small = {push = 10, heavy = false, up = 170, damage = 9, finisher = false}, high = 130, hits_down = true},
	&"jungle_chop": {name = "Jungle Chop", limb = &"blade_f", limbs = [&"blade_f", &"blade_b"], reach = 58, damage = 13, push = 70, step = 130, head = true, small = {push = 35, heavy = false, up = 0, damage = 11}, high = 130, hits_down = true},
	&"brush_cutter": {name = "Brush Cutter", limb = &"blade_f", limbs = [&"blade_f", &"blade_b", &"blade_f"], reach = 58, damage = 16, push = 80, step = 120, heavy = true, both = true, head = true, small = {push = 40, heavy = false, up = 0, damage = 9}, high = 130, hits_down = true},
	&"wild_dance": {name = "Wild Dance", limb = &"blade_f", limbs = [&"blade_f", &"blade_b", &"blade_f", &"blade_b", &"blade_f", &"blade_b", &"blade_f", &"blade_b", &"blade_f"], reach = 58, damage = 24, push = 110, step = 150, heavy = true, both = true, blaze = true, head = true, small = {push = 12, heavy = false, up = 0, damage = 6}, high = 130, hits_down = true},
	&"flint_strike": {name = "Flint Strike", limb = &"blade_f", limbs = [&"blade_f", &"blade_f"], reach = 58, damage = 20, push = 60, step = 130, heavy = true, launch = true, up = 470, both = true, head = true, small = {push = 35, heavy = false, up = 0, damage = 10}, high = 130, hits_down = true},
	&"ember_dash": {name = "Ember Dash", limb = &"blade_f", limbs = [&"blade_f", &"blade_f", &"blade_b"], reach = 58, damage = 15, push = 110, step = 290, head = true, small = {push = 90, heavy = false, up = 0, damage = 10}, high = 130, hits_down = true},
	&"wildfire_rush": {name = "Wildfire Rush", limb = &"blade_b", limbs = [&"blade_b", &"blade_f", &"blade_b", &"blade_f", &"blade_f"], reach = 58, damage = 17, push = 120, step = 320, heavy = true, both = true, head = true, small = {push = 75, heavy = false, up = 0, damage = 8}, high = 130, hits_down = true},
	&"back_draft": {name = "Back Draft", limb = &"blade_f", limbs = [&"blade_f", &"blade_b"], reach = 58, damage = 20, push = 100, step = 150, rear = 55, heavy = true, head = true, small = {push = 35, heavy = false, up = 0, damage = 13}, high = 130, hits_down = true},
	&"smoke_turn": {name = "Smoke Turn", limb = &"blade_f", limbs = [&"blade_f", &"blade_b", &"blade_f"], reach = 58, damage = 18, push = 90, step = 160, rear = 55, both = true, heavy = true, small = {push = 35, heavy = false, up = 0, damage = 10}, high = 130, hits_down = true},
	&"firewheel": {name = "Firewheel", limb = &"blade_f", limbs = [&"blade_f", &"blade_b", &"blade_f", &"blade_b", &"blade_f", &"blade_b", &"blade_f"], reach = 58, damage = 18, push = 100, step = 140, rear = 58, heavy = true, both = true, blaze = true, small = {push = 12, heavy = false, up = 0, damage = 7}, high = 130, hits_down = true},
	&"double_down": {name = "Double Down", limb = &"blade_f", limbs = [&"blade_f", &"blade_f"], reach = 58, damage = 22, push = 70, step = 120, heavy = true, both = true, head = true, small = {push = 10, heavy = false, up = 0, damage = 16}, high = 130, hits_down = true},
	&"sky_splitter": {name = "Sky Splitter", limb = &"blade_f", limbs = [&"blade_f", &"blade_b", &"blade_f", &"blade_f"], reach = 58, damage = 40, push = 310, step = 130, heavy = true, finisher = true, both = true, blaze = true, small = {push = 10, heavy = false, up = 0, damage = 11, finisher = false}, high = 130, hits_down = true},
	&"phoenix_flip": {name = "Phoenix Flip", limb = &"blade_f", limbs = [&"blade_f", &"blade_b", &"blade_f", &"blade_f"], reach = 58, damage = 42, push = 300, step = 140, heavy = true, finisher = true, both = true, blaze = true, small = {push = 10, heavy = false, up = 300, damage = 12, finisher = false}, high = 130, hits_down = true},
	&"inferno_rise": {name = "Inferno Rise", limb = &"blade_f", limbs = [&"blade_f", &"blade_b", &"blade_f", &"blade_b", &"blade_f", &"blade_f"], reach = 58, damage = 36, push = 190, up = 440, step = 120, rear = 58, heavy = true, finisher = true, both = true, blaze = true, small = {push = 10, heavy = false, up = 170, damage = 9, finisher = false}, high = 130, hits_down = true},
	&"falling_embers": {name = "Falling Embers", limb = &"blade_f", limbs = [&"blade_f", &"blade_f"], reach = 58, damage = 23, push = 220, step = 170, heavy = true, both = true, small = {push = 35, heavy = false, up = 0, damage = 12}, high = 75, hits_down = true},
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
## The power a kind of weapon has for a direction: hold, front, down or back. Empty if it has none.
static func power_of(kind: StringName, way: StringName) -> StringName:
	return STYLES[kind].get("powers", {}).get(way, &"") if STYLES.has(kind) else &""


static func find(key: StringName) -> Dictionary:
	return MOVES[key] if MOVES.has(key) else Moves.LIST[key]


## All ground combos for a kind of weapon, in the same shape as Moves.COMBOS. Kicks stay the same.
static func combos(kind: StringName) -> Dictionary:
	if not STYLES.has(kind):
		return Moves.COMBOS
	var s := STYLES[kind]
	var all := Moves.COMBOS.duplicate()
	if s.has("chains"):
		all.merge(s.chains, true)
		return all
	var late: StringName = s.slow[2]
	all[&"punch"] = {
		quick = [s.quick[0], s.quick[1], s.flurry, s.quick[2], s.quick[3]],
		slow = [s.quick[0], s.quick[1], late, s.cyclone, s.flip],
	}
	all[&"punch_front"] = {
		quick = [s.dash, s.rush, s.quick[1], s.cyclone, s.flip],
		slow = [s.dash, s.rush, late, s.flurry, s.rise],
	}
	all[&"punch_back"] = {
		quick = [s.counter, s.turning, s.cyclone, late, s.rise],
		slow = [s.counter, s.turning, s.quick[2], s.flurry, s.flip],
	}
	all[&"mix"] = {
		quick = [s.quick[0], &"front_kick", s.flurry, &"roundhouse", s.quick[3]],
		slow = [s.quick[0], &"front_kick", late, s.cyclone, s.rise],
	}
	all[&"mix_kick"] = {
		quick = [&"front_kick", s.quick[1], &"heel_kick", s.rush, s.flip],
		slow = [&"front_kick", s.quick[1], late, s.cyclone, s.rise],
	}
	return all


static func air_combos(kind: StringName) -> Dictionary:
	if not STYLES.has(kind):
		return Moves.AIR
	var s := STYLES[kind]
	var all := Moves.AIR.duplicate()
	all[&"punch"] = s.air_chain if s.has("air_chain") else [s.quick[0], s.quick[1], s.rush, s.turning, s.cyclone, s.air]
	return all
