class_name Moves
## Every punch and kick: how hard it hits and what follows it.
## The timing (when it hits, when the next move may start) is in the animation markers.

## Let go of a charged move, quickly press again, and he charges the second one instead.
const SECOND: Dictionary[StringName, StringName] = {&"cloudburst": &"giant_palm", &"skybreaker": &"ground_bomb", &"home_run": &"one_drop",
	&"dragon_kick": &"triple_crescent", &"golden_goal": &"boomerang_boot", &"rain_typhoon": &"puddle_samba", &"rain_typhoon_7": &"puddle_samba",
	&"hailstorm": &"thunder_stomp", &"hailstorm_7": &"thunder_stomp", &"hailstorm_10": &"thunder_stomp",
}
## A longer charge gives more kicks: from this much power on, use this version of the move.
const LONGER: Dictionary[StringName, Array] = {
	&"hailstorm": [[1.0, &"hailstorm_10"], [0.55, &"hailstorm_7"]],
	&"rain_typhoon": [[1.0, &"rain_typhoon_7"]],
}

## damage: health taken      push: how far back the enemy goes
## reach: how close the enemy must be      step: speed forward during the strike
## limb: the part that hits   up: throws the enemy into the air
## heavy: big hit with the impact picture   knock: always knocks down
## leap: the Captain leaves the ground too (the number is how fast)
## head: snaps the enemy's head back instead of folding them
## finisher: slow motion, zoom and the biggest effects
## limbs: which part hits first, second and so on, when a move hits more than once
## float: less than 1 falls more slowly during the move
## launch: when it lands, the next attack follows the enemy into the air
## air: used in air combos; the Captain flies to the enemy
## slam: drives the enemy down into the ground
## flies: keeps gliding forward until it reaches someone
## blast: a shockwave leaves the fist      moon: a glowing crescent follows the foot
## through: dashes this fast, straight past the enemy      clap: the last hit goes off on everyone the dash touched
## bounces: opens the follow-ups with away and punch or kick
## hurls: the enemy flies far and crashes if a wall is in the way
## palm: fires a giant hand that hits everyone in line      later: has to be learned first, see Captain.learn()
## blink: teleports next to the enemy first
## sky: knocks the enemy into the distance      single: only hits one enemy
## rush, seek: how fast and how far he steps to reach that enemy
## charge: the animation while the button is held (0.9 seconds of build-up, then a loop)
## fists: fists of light fly out with the punches      bomb: an explosion on the ground, on both sides
## eyes: he keeps facing the enemy even when the stick points away
## button: the button that charges it, punch if not given      glow: where the energy gathers (glow_charge: while charging)
## ups: how high each hit throws the enemy, one number per hit
## recoil: pushes him back off the enemy after the last hit      wind: a tornado, on both sides
## wait: seconds before he moves toward the enemy      room: bounces back this far from them while charging
## rebound: they fall back out of the sky      cheer: the words up there
## stomps, goal, boot: their own pictures and rules, see captain.gd
## small: what the earlier hits do; only the last one uses the full numbers
const LIST: Dictionary[StringName, Dictionary] = {
	&"jab": {name = "Jab", damage = 8, push = 90, reach = 38, step = 68, limb = &"hand_f", head = true},
	&"cross": {name = "Cross", damage = 11, push = 125, reach = 40, step = 88, limb = &"hand_b", head = true},
	&"hook": {name = "Hook", damage = 13, push = 155, reach = 37, step = 68, limb = &"hand_f", head = true},
	&"body_straight": {name = "Body straight", damage = 12, push = 95, reach = 44, step = 90, limb = &"hand_b"},
	&"backfist": {name = "Backfist", damage = 19, push = 130, reach = 48, step = 98, limb = &"hand_f", heavy = true, head = true},
	&"uppercut": {name = "Uppercut", damage = 16, push = 55, reach = 36, step = 46, limb = &"hand_b", up = 480, heavy = true, leap = 250, launch = true},
	&"overhand": {name = "Overhand", damage = 19, push = 265, reach = 45, step = 80, limb = &"hand_b", heavy = true, high = 106, head = true},
	&"front_kick": {name = "Front kick", damage = 10, push = 165, reach = 48, step = 36, limb = &"ankle_f"},
	&"heel_kick": {name = "Heel kick", damage = 13, push = 185, reach = 50, step = 46, limb = &"ankle_b", head = true},
	&"snap_kick": {name = "Snap kick", damage = 13, push = 100, reach = 45, step = 56, limb = &"ankle_f", head = true},
	&"side_kick": {name = "Side kick", damage = 17, push = 135, reach = 57, step = 76, limb = &"ankle_b"},
	&"roundhouse": {name = "Roundhouse", damage = 22, push = 150, reach = 56, step = 68, limb = &"ankle_f", heavy = true, head = true},
	&"sweep": {name = "Sweep", damage = 13, push = 75, reach = 54, step = 26, limb = &"ankle_f", heavy = true, knock = true},
	&"axe_kick": {name = "Axe kick", damage = 20, push = 175, reach = 45, step = 40, limb = &"ankle_f", heavy = true, knock = true, hits_down = true},
	&"flying_knee": {name = "Flying knee", damage = 17, push = 130, reach = 44, step = 115, limb = &"knee_b", up = 460, heavy = true, leap = 250},
	&"palm_strike": {name = "Palm strike", damage = 21, push = 380, reach = 50, step = 95, limb = &"hand_f", heavy = true},
	&"tornado_kick": {name = "Tornado kick", damage = 24, push = 360, reach = 58, step = 88, limb = &"ankle_f", up = 260, heavy = true, finisher = true},
	&"bicycle_kick": {
		name = "Backflip kick", damage = 30, push = 210, reach = 58, step = 60, limb = &"ankle_f", up = 600, high = 120,
		heavy = true, finisher = true, leap = 280, float = 0.72, limbs = [&"ankle_b", &"ankle_f"],
		small = {damage = 12, push = 20, up = 300, heavy = true, finisher = false},
	},
	&"rapid_fists": {
		name = "Hundred fists", damage = 28, push = 560, reach = 58, step = 40, limb = &"hand_f", up = 230, high = 80,
		heavy = true, finisher = true, head = true, limbs = [&"hand_f", &"hand_b", &"hand_f", &"hand_b", &"hand_f", &"hand_b", &"hand_f"],
		small = {damage = 4, push = 12, up = 0, heavy = false, finisher = false},
	},
	# Ninja moves on the ground.
	&"lunge_punch": {name = "Lunge punch", damage = 11, push = 120, reach = 52, step = 150, limb = &"hand_f"},
	&"elbow": {name = "Elbow strike", damage = 13, push = 95, reach = 36, step = 90, limb = &"elbow_f", head = true},
	&"double_palm": {name = "Twin palm", damage = 26, push = 480, reach = 50, step = 95, limb = &"hand_f", up = 240, heavy = true, finisher = true},
	&"back_elbow": {name = "Back elbow", damage = 10, push = 90, reach = 38, step = 60, limb = &"elbow_f"},
	&"spin_backfist": {name = "Spinning backfist", damage = 14, push = 120, reach = 46, step = 85, limb = &"hand_f", head = true},
	&"back_kick": {name = "Back kick", damage = 12, push = 130, reach = 54, step = 60, limb = &"ankle_b"},
	&"spin_heel": {name = "Spinning heel", damage = 15, push = 120, reach = 52, step = 70, limb = &"ankle_f", head = true},
	&"cartwheel_kick": {
		name = "Cartwheel kick", damage = 13, push = 120, reach = 52, step = 120, limb = &"ankle_f", head = true, limbs = [&"ankle_b", &"ankle_f"],
		small = {damage = 8, push = 40},
	},
	&"butterfly_kick": {
		name = "Butterfly kick", damage = 18, push = 140, reach = 56, step = 100, limb = &"ankle_f", heavy = true, head = true, leap = 210,
		limbs = [&"ankle_b", &"ankle_f"], small = {damage = 9, push = 40, heavy = false},
	},
	&"handspring_kick": {name = "Handspring kick", damage = 17, push = 50, reach = 50, step = 60, limb = &"ankle_f", up = 490, heavy = true, launch = true},
	&"wall_kick": {name = "Wall kick", damage = 22, push = 360, reach = 50, step = 470, limb = &"ankle_f", up = 240, high = 60, heavy = true, leap = 190, float = 0.45},
	&"flying_bicycle": {
		name = "Bicycle kick", damage = 14, push = 170, reach = 54, step = 300, limb = &"ankle_b", high = 75, heavy = true, head = true,
		leap = 175, float = 0.4, flies = true,
		limbs = [&"ankle_f", &"ankle_b", &"ankle_f", &"ankle_b", &"ankle_f", &"ankle_b"], small = {damage = 5, push = 250, heavy = false},
	},
	# Only when you hold the button.
	&"charged_punch": {name = "Charged punch", damage = 24, push = 400, reach = 62, step = 330, limb = &"hand_f", up = 200, high = 80, heavy = true, hits_down = true, blast = true},
	## A giant hand of light. Learned later in the game; until then this input is the charged punch.
	&"giant_palm": {name = "Rainbreaker palm", damage = 62, push = 900, reach = 40, step = -90, limb = &"hand_f", up = 110, high = 80, heavy = true, finisher = true, hits_down = true, palm = true, charge = &"palm_charge", later = true},
	## A storm of punches, and a last one that sends the enemy into the sky at full power.
	&"cloudburst": {
		name = "Cloudburst fists", damage = 24, push = 640, reach = 50, step = 16, rush = 900, seek = 190, limb = &"hand_f", up = 330, high = 80, heavy = true, finisher = true, head = true, hits_down = true,
		fists = true, sky = true, charge = &"fists_charge", small = {damage = 2, push = 26, up = 0, heavy = false, finisher = false, head = true, sky = false, hurls = false, hits_down = false},
		limbs = [&"hand_f", &"hand_f", &"hand_f", &"hand_f", &"hand_f", &"hand_f", &"hand_f", &"hand_f", &"hand_f", &"hand_f", &"hand_f", &"hand_f", &"hand_f", &"hand_f", &"hand_f"],
	},
	## He punches the ground, and everyone round him goes up.
	&"ground_bomb": {name = "Ground bomb", damage = 32, push = 50, reach = 70, rear = 70, step = 0, limb = &"hand_f", up = 540, high = 90, heavy = true, finisher = true, launch = true, hits_down = true, bomb = true, charge = &"bomb_charge"},
	## Palm on the belly, a quiet moment, and then a very short punch.
	&"one_drop": {
		name = "One drop punch", damage = 45, push = 980, reach = 46, step = 10, rush = 900, seek = 190, limb = &"hand_f", up = 120, high = 80, heavy = true, finisher = true, hits_down = true, single = true, hurls = true, blast = true, eyes = true, charge = &"drop_charge",
		small = {damage = 1, push = 0, up = 0, heavy = false, finisher = false, hurls = false, hits_down = false},
	},
	## A bat of light, and the enemy leaves for the sky.
	&"home_run": {name = "Skyline home run", damage = 56, push = 60, reach = 62, step = 60, rush = 900, seek = 190, limb = &"blade_f", up = 300, high = 80, heavy = true, finisher = true, hits_down = true, sky = true, single = true, eyes = true, charge = &"bat_charge"},
	## Dashes through everyone, then a clap sets off the fireworks.
	&"daisy_cutter": {
		name = "Daisy cutter", damage = 30, push = 40, reach = 44, step = 0, limb = &"hand_f", up = 430, high = 100, heavy = true, hits_down = true,
		through = 660, clap = true, limbs = [&"hand_f", &"hand_f"], small = {damage = 10, push = 0, up = 400},
	},
	&"skybreaker": {name = "Skybreaker uppercut", damage = 22, push = 20, reach = 54, step = 110, limb = &"hand_f", up = 520, high = 90, heavy = true, launch = true, head = true, leap = 430, float = 0.8, bounces = true},
	## Ends the bouncing: a jumping reverse roundhouse that sends the enemy across the room.
	&"send_off": {name = "Reverse roundhouse", damage = 34, push = 880, reach = 58, step = 40, limb = &"ankle_b", up = 90, high = 80, heavy = true, finisher = true, air = true, float = 0.25, hurls = true},
	&"crescent_moon": {name = "Crescent moon kick", damage = 26, push = 60, reach = 62, step = 90, limb = &"ankle_f", up = 540, high = 95, heavy = true, launch = true, head = true, leap = 330, float = 0.75, moon = true},
	# The big kicks. Hold kick, with or without a direction.
	## One long step and a kick up at the face. Then he watches them go and strikes a pose. The enemy flies into the sky, bounces off something up there and crashes back down.
	&"dragon_kick": {name = "Rain dragon kick", damage = 48, push = 620, reach = 62, step = 0, rush = 900, seek = 240, limb = &"ankle_f", up = 300, high = 80, heavy = true, finisher = true, single = true, hits_down = true, sky = true, rebound = true, wait = 0.04, room = 88.0, cheer = "OFF TO SPACE!", button = &"kick", glow = [&"hand_f", &"ankle_f"], glow_charge = [&"hand_f"], charge = &"dragon_charge"},
	&"triple_crescent": {
		name = "Triple crescent", damage = 32, push = 900, reach = 64, step = 40, rush = 900, seek = 190, limb = &"ankle_f", up = 130, high = 100, heavy = true, finisher = true, hits_down = true, hurls = true, button = &"kick", glow = [&"ankle_f"], charge = &"spin_charge",
		limbs = [&"ankle_f", &"ankle_f", &"ankle_f", &"ankle_f"], small = {damage = 5, push = 20, up = 0, heavy = false, finisher = false, hits_down = false, hurls = false},
	},
	&"hailstorm": {name = "Hailstorm kicks", damage = 24, push = 300, reach = 58, step = 0, rush = 900, seek = 190, limb = &"ankle_f", up = 330, high = 90, heavy = true, finisher = true, hits_down = true, button = &"kick", glow = [&"ankle_f", &"ankle_b"], recoil = 190, charge = &"hail_charge", limbs = [&"ankle_f", &"ankle_b", &"ankle_f", &"ankle_b", &"ankle_f"], small = {damage = 2, push = 12, up = 0, heavy = false, finisher = false, hits_down = false}},
	&"hailstorm_7": {name = "Hailstorm kicks", damage = 24, push = 300, reach = 58, step = 0, rush = 900, seek = 190, limb = &"ankle_f", up = 330, high = 90, heavy = true, finisher = true, hits_down = true, button = &"kick", glow = [&"ankle_f", &"ankle_b"], recoil = 190, charge = &"hail_charge", limbs = [&"ankle_f", &"ankle_b", &"ankle_f", &"ankle_b", &"ankle_f", &"ankle_b", &"ankle_f", &"ankle_f"], small = {damage = 2, push = 12, up = 0, heavy = false, finisher = false, hits_down = false}},
	&"hailstorm_10": {name = "Hailstorm kicks", damage = 24, push = 300, reach = 58, step = 0, rush = 900, seek = 190, limb = &"ankle_f", up = 330, high = 90, heavy = true, finisher = true, hits_down = true, button = &"kick", glow = [&"ankle_f", &"ankle_b"], recoil = 190, charge = &"hail_charge", limbs = [&"ankle_f", &"ankle_b", &"ankle_f", &"ankle_b", &"ankle_f", &"ankle_b", &"ankle_f", &"ankle_b", &"ankle_f", &"ankle_b", &"ankle_f"], small = {damage = 2, push = 12, up = 0, heavy = false, finisher = false, hits_down = false}},
	## Three stomps, and the ground goes off under every one.
	&"thunder_stomp": {
		name = "Thunder stomp", damage = 28, push = 20, reach = 58, step = 0, rush = 800, seek = 170, limb = &"ankle_f", high = 90, heavy = true, finisher = true, hits_down = true, slam = 900, stomps = true, button = &"kick", glow = [&"ankle_f", &"hand_f"], charge = &"stomp_charge",
		limbs = [&"ankle_f", &"ankle_f", &"ankle_f"], small = {damage = 8, push = 0, slam = 380, finisher = false},
	},
	## Pulls everyone in from both sides, then throws them out.
	&"rain_typhoon": {name = "Rooftop typhoon", damage = 22, push = 620, reach = 66, rear = 66, step = 0, limb = &"ankle_f", up = 330, high = 100, heavy = true, finisher = true, hits_down = true, hurls = true, wind = true, eyes = true, button = &"kick", glow = [&"ankle_f"], charge = &"typhoon_charge", limbs = [&"ankle_f", &"ankle_f", &"ankle_f", &"ankle_f", &"ankle_f"], small = {damage = 2, push = -80, up = 0, heavy = false, finisher = false, hurls = false, hits_down = false}},
	&"rain_typhoon_7": {name = "Rooftop typhoon", damage = 22, push = 620, reach = 66, rear = 66, step = 0, limb = &"ankle_f", up = 330, high = 100, heavy = true, finisher = true, hits_down = true, hurls = true, wind = true, eyes = true, button = &"kick", glow = [&"ankle_f"], charge = &"typhoon_charge", limbs = [&"ankle_f", &"ankle_f", &"ankle_f", &"ankle_f", &"ankle_f", &"ankle_f", &"ankle_f", &"ankle_f"], small = {damage = 2, push = -80, up = 0, heavy = false, finisher = false, hurls = false, hits_down = false}},
	&"puddle_samba": {
		name = "Puddle samba", damage = 26, push = 900, reach = 60, step = 0, rush = 900, seek = 190, limb = &"hand_f", up = 130, high = 90, heavy = true, finisher = true, hits_down = true, hurls = true, blast = true, eyes = true, button = &"kick", glow = [&"ankle_f", &"ankle_b"], charge = &"samba_charge",
		limbs = [&"ankle_f", &"ankle_f", &"ankle_b", &"ankle_f", &"ankle_b", &"hand_f"], small = {damage = 4, push = 14, up = 0, heavy = false, finisher = false, hits_down = false, hurls = false, blast = false},
	},
	## Foot, knee, head, and a volley into the net.
	&"golden_goal": {
		name = "Golden goal", damage = 34, push = 700, reach = 60, step = 0, rush = 900, seek = 190, limb = &"ankle_f", up = 110, high = 120, heavy = true, finisher = true, single = true, hits_down = true, hurls = true, goal = true, button = &"kick", glow = [], charge = &"goal_charge", ups = [330, 330, 360],
		limbs = [&"ankle_f", &"knee_f", &"head", &"ankle_f"], small = {damage = 4, push = 0, up = 270, heavy = false, finisher = false, hurls = false},
	},
	## His shoe flies off, hits everyone on the way out and back, and lands on his foot again.
	&"boomerang_boot": {name = "Boomerang boot", damage = 22, push = 130, reach = 40, step = 0, limb = &"ankle_f", up = 400, high = 80, heavy = true, finisher = true, boot = true, button = &"kick", glow = [&"ankle_f"], charge = &"boot_charge", small = {damage = 4}},
	# Air combo moves.
	## Teleport strikes, away and punch or kick in the air: see VANISH for where each one appears.
	&"vanish_fist": {name = "Vanish strike", damage = 11, push = 20, reach = 60, step = 0, limb = &"hand_f", up = 60, air = true, float = 0.12, high = 90, blink = true},
	&"vanish_spin": {name = "Vanish strike", damage = 11, push = 20, reach = 60, step = 0, limb = &"hand_f", up = 60, air = true, float = 0.12, high = 90, blink = true, head = true},
	&"vanish_upper": {name = "Vanish strike", damage = 12, push = 20, reach = 60, step = 0, limb = &"hand_f", up = 60, air = true, float = 0.12, high = 90, blink = true, head = true},
	&"vanish_hammer": {name = "Vanish strike", damage = 12, push = 20, reach = 60, step = 0, limb = &"hand_f", up = 60, air = true, float = 0.12, high = 90, blink = true, head = true},
	&"vanish_palm": {name = "Vanish strike", damage = 13, push = 20, reach = 60, step = 0, limb = &"hand_f", up = 60, air = true, float = 0.12, high = 90, blink = true},
	&"vanish_slam": {name = "Vanish slam", damage = 40, push = 60, reach = 60, step = 0, limb = &"hand_f", air = true, float = 0.12, high = 90, blink = true, heavy = true, finisher = true, slam = 900},
	&"vanish_side": {name = "Vanish kick", damage = 11, push = 20, reach = 60, step = 0, limb = &"ankle_f", up = 60, air = true, float = 0.12, high = 90, blink = true},
	&"vanish_heel": {name = "Vanish kick", damage = 11, push = 20, reach = 60, step = 0, limb = &"ankle_f", up = 60, air = true, float = 0.12, high = 90, blink = true, head = true},
	&"vanish_flip": {name = "Vanish kick", damage = 12, push = 20, reach = 60, step = 0, limb = &"ankle_f", up = 60, air = true, float = 0.12, high = 90, blink = true, head = true},
	&"vanish_axe": {name = "Vanish kick", damage = 12, push = 20, reach = 60, step = 0, limb = &"ankle_f", up = 60, air = true, float = 0.12, high = 90, blink = true, head = true},
	&"vanish_meteor": {name = "Vanish meteor", damage = 40, push = 60, reach = 60, step = 0, limb = &"ankle_f", air = true, float = 0.12, high = 90, blink = true, heavy = true, finisher = true, slam = 900},
	&"air_fist": {name = "Air fist", damage = 9, push = 45, reach = 46, step = 40, limb = &"hand_f", up = 190, high = 70, air = true, float = 0.3},
	&"air_palm": {name = "Air palm", damage = 10, push = 45, reach = 46, step = 40, limb = &"hand_b", up = 190, high = 70, air = true, float = 0.3},
	&"air_spin_kick": {name = "Air spin kick", damage = 11, push = 45, reach = 52, step = 40, limb = &"ankle_f", up = 200, high = 70, air = true, float = 0.3},
	&"air_split_kick": {name = "Split kick", damage = 11, push = 45, reach = 52, step = 40, limb = &"ankle_f", up = 200, high = 70, air = true, float = 0.3},
	&"air_whirl": {
		name = "Whirlwind", damage = 11, push = 35, reach = 54, step = 40, limb = &"ankle_f", up = 250, high = 75, heavy = true, air = true, float = 0.2,
		limbs = [&"ankle_f", &"ankle_b", &"ankle_f", &"ankle_b"], small = {damage = 5, up = 110, push = 20, heavy = false},
	},
	&"air_drop": {name = "Falling star", damage = 32, push = 120, reach = 52, step = 40, limb = &"ankle_f", high = 80, heavy = true, finisher = true, air = true, slam = 900, dive = 620},
}

## What comes next. The direction you hold when you attack picks the set:
## nothing held, "_front" toward the enemy, "_back" away from the enemy.
## "slow" is used when you pause briefly after the second hit.
const COMBOS: Dictionary[StringName, Dictionary] = {
	&"punch": {
		quick = [&"jab", &"cross", &"hook", &"body_straight", &"backfist", &"rapid_fists"],
		slow = [&"jab", &"cross", &"uppercut", &"overhand"],
	},
	&"punch_front": {
		quick = [&"lunge_punch", &"elbow", &"spin_backfist", &"body_straight", &"uppercut"],
		slow = [&"lunge_punch", &"elbow", &"double_palm"],
	},
	&"punch_back": {
		quick = [&"back_elbow", &"spin_backfist", &"body_straight", &"hook", &"double_palm"],
		slow = [&"back_elbow", &"spin_backfist", &"uppercut", &"overhand"],
	},
	&"kick": {
		quick = [&"front_kick", &"heel_kick", &"snap_kick", &"side_kick", &"roundhouse", &"bicycle_kick"],
		slow = [&"front_kick", &"heel_kick", &"sweep", &"axe_kick"],
	},
	&"kick_front": {
		quick = [&"flying_bicycle", &"cartwheel_kick", &"butterfly_kick", &"tornado_kick"],
		slow = [&"flying_bicycle", &"cartwheel_kick", &"handspring_kick"],
	},
	&"kick_back": {
		quick = [&"back_kick", &"spin_heel", &"cartwheel_kick", &"handspring_kick"],
		slow = [&"back_kick", &"spin_heel", &"sweep", &"axe_kick"],
	},
	&"mix": {
		quick = [&"jab", &"front_kick", &"flying_knee", &"palm_strike", &"tornado_kick"],
		slow = [&"jab", &"front_kick", &"flying_knee", &"palm_strike"],
	},
	## Kick first, then punch.
	&"mix_kick": {
		quick = [&"front_kick", &"hook", &"heel_kick", &"uppercut", &"bicycle_kick"],
		slow = [&"front_kick", &"hook", &"sweep", &"axe_kick"],
	},
}

## Hits in the air, one after another. You can swap between punch and kick.
## Away and punch or kick in the air: he vanishes, appears ahead of the flying enemy and hits them again.
## level: how far below (+) or above (-) the enemy he appears      send: how fast the enemy flies off
## (x is away from him; a y of 0 keeps them at a good height)      kick: the move when kick was pressed
const VANISH: Array[Dictionary] = [
	{move = &"vanish_fist", kick = &"vanish_side", level = 4.0, send = Vector2(560, 0)},
	{move = &"vanish_spin", kick = &"vanish_heel", level = 4.0, send = Vector2(600, 0)},
	{move = &"vanish_upper", kick = &"vanish_flip", level = 34.0, send = Vector2(200, -330)},
	{move = &"vanish_hammer", kick = &"vanish_axe", level = -40.0, send = Vector2(330, 260)},
	{move = &"vanish_palm", kick = &"vanish_side", level = 4.0, send = Vector2(640, 0)},
	{move = &"vanish_fist", kick = &"vanish_side", level = 4.0, send = Vector2(640, 0)},
	{move = &"vanish_upper", kick = &"vanish_flip", level = 34.0, send = Vector2(120, -350)},
	{move = &"vanish_slam", kick = &"vanish_meteor", level = -40.0, send = Vector2.ZERO},
]

const AIR: Dictionary[StringName, Array] = {
	&"punch": [&"air_fist", &"air_palm", &"air_whirl", &"air_drop"],
	&"kick": [&"air_spin_kick", &"air_split_kick", &"air_whirl", &"air_drop"],
}
