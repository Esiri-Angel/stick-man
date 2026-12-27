class_name Moves
## Every punch and kick: how hard it hits and what follows it.
## The timing (when it hits, when the next move may start) is in the animation markers.

## damage: health taken      push: how far back the enemy goes
## reach: how close the enemy must be      step: speed forward during the strike
## limb: the part that hits   up: throws the enemy into the air
## heavy: big hit with the impact picture   knock: always knocks down
## leap: the Captain leaves the ground too (the number is how fast)
## head: snaps the enemy's head back instead of folding them
## finisher: slow motion, zoom and the biggest effects
## limbs: which part hits first, second and so on, when a move hits more than once
## float: less than 1 falls more slowly during the move
## small: what the earlier hits do; only the last one uses the full numbers
const LIST: Dictionary[StringName, Dictionary] = {
	&"jab": {name = "Jab", damage = 8, push = 90, reach = 38, step = 68, limb = &"hand_f", head = true},
	&"cross": {name = "Cross", damage = 11, push = 125, reach = 40, step = 88, limb = &"hand_b", head = true},
	&"hook": {name = "Hook", damage = 13, push = 155, reach = 37, step = 68, limb = &"hand_f", head = true},
	&"body_straight": {name = "Body straight", damage = 12, push = 95, reach = 44, step = 90, limb = &"hand_b"},
	&"backfist": {name = "Backfist", damage = 19, push = 130, reach = 48, step = 98, limb = &"hand_f", heavy = true, head = true},
	&"uppercut": {name = "Uppercut", damage = 16, push = 55, reach = 36, step = 46, limb = &"hand_b", up = 550, heavy = true, leap = 250},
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
		name = "Bicycle kick", damage = 30, push = 210, reach = 58, step = 60, limb = &"ankle_f", up = 600, high = 120,
		heavy = true, finisher = true, leap = 280, float = 0.72, limbs = [&"ankle_b", &"ankle_f"],
		small = {damage = 12, push = 20, up = 300, heavy = true, finisher = false},
	},
	&"rapid_fists": {
		name = "Hundred fists", damage = 28, push = 560, reach = 58, step = 40, limb = &"hand_f", up = 230, high = 80,
		heavy = true, finisher = true, head = true, limbs = [&"hand_f", &"hand_b", &"hand_f", &"hand_b", &"hand_f", &"hand_b", &"hand_f"],
		small = {damage = 4, push = 12, up = 0, heavy = false, finisher = false},
	},
}

## What comes next. "slow" is used when you pause briefly after the second hit.
const COMBOS: Dictionary[StringName, Dictionary] = {
	&"punch": {
		quick = [&"jab", &"cross", &"hook", &"body_straight", &"backfist", &"rapid_fists"],
		slow = [&"jab", &"cross", &"uppercut", &"overhand"],
	},
	&"kick": {
		quick = [&"front_kick", &"heel_kick", &"snap_kick", &"side_kick", &"roundhouse", &"bicycle_kick"],
		slow = [&"front_kick", &"heel_kick", &"sweep", &"axe_kick"],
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
