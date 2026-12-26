# Rainlit Rooftops

## Game direction

- An original offline, mobile-first browser action game. The player controls the Captain, a skilled spy and devout Christian. The opening field reads **Name your character**. The chosen name appears in dialogue where appropriate.
- The main campaign moves forward through side-view courses, facing opponents alone or in groups. Early enemies are mostly barehanded. Later enemies bring swords, knives, kunai, enhanced weapons, fire and frost magic, and arc-specific armor. The later arcs introduce different shapes of stick monsters. The five main bosses stay human-shaped stickmen with distinct silhouettes, weapons, abilities, and dialogue.
- Keep the old illustrated rainy-rooftop entry screen. Give each arc its own illustrated opening and distinct background. Use the uploaded fighting build’s gameplay aspect ratio, classic stickman character design, and impact frames. The Captain’s preferred design is barefoot, with light fitted clothing. Favor natural running strides, fluid legs, expressive poses, controlled flips, and strong air attacks.
- Separate Punch and Kick with different multi-hit combos. Mix the two routes, pause to change finishers, and use air attacks and weapon combos. Telegraph enemy windups, show clear contact, use brief impact frames, and make knockback readable. Dodge in place to time a Shadow Deflect and counter, or use movement with Dodge to dash through.
- On mobile, offer analog movement with up to jump, plus a directional-button option with its own Jump button. Keep the health and power displays uncluttered. Provide a Powers picker for multiple active abilities. Make parkour jumps, slides, vaults, swings, wall climbs, and fence climbs forgiving and readable.
- **100 campaign levels in five arcs of 20**, superseding the earlier 77-level idea. Exactly **seven parkour-only chases**, at levels **3, 15, 27, 45, 55, 74, 88**. Chase stages emphasize continuous running, evasion, and parkour.
- Four difficulties, **Easy, Normal, Hard, Mythic**. Hard should take effort even with maxed gear and powers. Mythic should challenge a maxed character. Hard and Mythic use the same boss-slow rate.
- Build with HTML, CSS, JavaScript, and Canvas. Keep the game self-contained and offline. Ask before introducing a new external service, API key, package, device permission, or system setting.

## Powers

| Power | Campaign unlock | Behavior |
| --- | --- | --- |
| Fire Blast | Clear level 1 | Piercing fireball. Burns for three seconds for 6–9 total extra damage depending on rank. Adds electric damage during Lightning Blast. |
| Time Stop | Clear level 2 | Five seconds at every star. One star slows regular enemies. Higher stars increase the slow, and five stars fully freeze regular enemies while the Captain can attack. Main bosses resist at stars 1–2 and are only slowed at higher stars. Hard and Mythic share a boss-slow rate weaker than on Normal. |
| Wind Gust | Clear level 3 | Pushes enemies back. Lightning charge adds electric damage and stronger knockback. |
| Bless | Clear level 4 | Formerly Repent Blast or Prayer. The Captain levitates, folds inward, then releases a golden circular wave. Eligible enemies kneel to pray and get back up at stars 1–4. At five stars they stay down. Higher stars affect some stronger regular foes. Main bosses resist it. |
| Lightning Blast | Clear level 4 | Charges the Captain for ten seconds. Nearby enemies take recurring shocks. Punches, kicks, and weapon strikes release electric waves, and Fire Blast and Wind Gust gain electric effects. |
| Shadow Clone | Clear level 5 | Summon 1, 2, 3, 5, or 7 clones across the five stars. Durability increases with each star, and five stars unlock seven tougher clones. The current lifetime is 12 seconds. |
| Black Hole | Clear level 20 | Pulls nearby regular enemies into the void. Higher stars increase the effective area and duration. Bosses take damage. |
| Raise the Fallen | Available for level 41 | Raises nearby defeated soldiers. One at stars 1–4, up to seven at five stars. Upgrades improve the allies. The current lifetime is 18 seconds. |

Powers recharge faster as they gain stars. Power Trial makes all eight available immediately. The in-fight **Powers** picker is available on touch and opens with **O** on keyboard.

## Boss roster and arc troops

### 1. Rainlit Rooftops / Lantern District

- **Level 12 · Puddle Runner.** Compact runner with a square cipher pack and short blade. Teleports between puddles before lunging. A ripple gives away the exit.
- **Level 20 · Glass Duelist.** Tall stickman in a split glass coat with a translucent sword. Enters puddles or standing mirrors and emerges from another reflection. His reflections can strike. Watch for the ripple from his real body as the cistern floods.
- **Lantern Guard.** Wide rain hat, overlapping shoulder guard, and a hip lantern that swings before a short-sword lunge.

### 2. Midnight Railway

- **Level 32 · Signal Keeper.** Broad apprentice with a square lantern and hooked baton. Electrifies a rail, with carriage windows lighting in sequence as the warning.
- **Level 40 · Night Conductor.** Lanky, peaked cap, long coat tails, and a forked staff. Pulls electricity from rails and sends it jumping across carriages. The cinematic design includes the train splitting across parallel tracks and a passenger carriage breaking loose. He longs to hear his daughter Lin again.
- **Rail Marshal.** Narrow visor and ribbed copper forearm armor that lights up before a lightning attack.

### 3. Hall of Mirrors

- **Level 52 · The ninja trio.** All three juniors fight at once. **Echo Scribe** is hunched with a round mirror and forked staff. His echo repeats his strike a beat later. **Glass Moth** is tall with triangular mirror fans and throws glass kunai from above. **Threadstep** crouches low with an oversized gauntlet and slides along a glowing thread for a low sweep. **Crossed Reflections** combines all three attacks. They can be defeated in any order.
- **Level 60 · Mirror Weaver.** Crescent-shaped mirror frame and twin mirror blades. Reflections copy the Captain’s moves. The design calls for copies of the last completed combo and breakable exposed mirrors. The current fight uses the last completed move to cue its mimic attack.
- **Shard Ninja.** Half-mask and a fan of broken mirror plates. A reflection throws a delayed second volley of kunai.

### 4. Crimson Citadel

- **Level 72 · Chainkeeper.** The Warden’s solo apprentice has a large chain coil, a low hook, and one breakable suit of armor. The chain sweeps out and back. Broken armor stays off, and the apprentice moves faster and feints after losing it.
- **Level 80 · Iron Warden.** Broad stickman with a hammer and fortress chains. Can pull iron plates from the environment and summon a full suit again and again. Armor absorbs hits before health takes damage. Dash through the overhead slam to reach the glowing back seam. Breaking the suit opens a damage window. Later he pulls metal out of the floor and shifts the arena. Hard and Mythic shorten the rebuild window.
- **Rivet Guard and Hook Scout.** The Rivet Guard’s square breakable chest plate braces against frontal attacks. The Hook Scout has an oversized gauntlet, breakable armor, and a chain that sweeps low on its return.

### 5. Temple Above the Clouds

- **Level 92 · The temple trio.** **Bell Attendant** wears a shoulder yoke with two bells and sends waves along the floor. **High Ringer** has a tall silhouette and drops strikes from above. **Mute Keeper** catches waves in a broad shield and releases them on the next chime. Their team attack is **The Threefold Chime**.
- **Level 100 · Bellwright.** Dark robe, tuning-fork spear, and a great bell that calls back the earlier bosses’ signature powers. The player reads familiar attack cues as powers combine. The Bellwright is grieving his family, whom he lost in a flood.
- **Bell Husk.** Long-limbed stick monster with a cracked bell as its breastplate. Its bell tilts before ringing and sending a ground shockwave.

## Story and manga

1. **Rainlit Rooftops.** After nine days of rain, the Bellwright promises to reopen the river crossings. A river-gate cipher is stolen. The Captain intercepts “It answered again,” pursues the courier, recovers the cipher, and saves the defeated Glass Duelist from the flooded cistern. A bell rings under the river when the crossings reopen.
2. **Midnight Railway.** Stolen bells are moving on the night train. The Night Conductor believes the bells will let him hear Lin. The Captain gives up an opening to save a broken-away passenger carriage. The Conductor gives him the route to the Hall of Mirrors.
3. **Hall of Mirrors.** The bells carry memories in familiar voices. The cipher extends their reach and people follow the voices into dangerous water. The Captain raises fallen soldiers to hold an escape route, then lets Corporal Vale and the others rest. The Weaver identifies the Bellwright as the one who ordered the bells gathered.
4. **Crimson Citadel.** The Bellwright seeks to hear his family. The Warden holds back the river to power the great bell, risking another flood. The Captain prays for courage and patience, frees prisoners including former enemies, and opens relief channels to buy the city time.
5. **Temple Above the Clouds.** The Captain uses Black Hole to tear away the bell’s chains. When the tower gives way, he saves the Bellwright. The Bellwright asks, “I heard her. Wouldn’t you have wanted to believe it?” The Captain answers, “I would. Give me your other hand.”
6. **Epilogue.** The city gathers by the river to pray for the lost. Years later, the Captain teaches his son to fight while his wife, Maren, watches from the porch. “Chin down. Hands up. Now breathe, and step in.”

Use original manga panels and page turns, short mobile-readable dialogue, distinct cover art for each arc, and editable text for the player's name. Show the Captain’s Christianity through prayer, courage, service, and mercy. The build connects **23 cutscenes and 28 script pages**. Scenes without dedicated finished art use existing illustrations or arc backdrops.

## Gear, upgrades, and modes

- Start with basic equipment. Shops sell graded weapons, normal armor, upgrades, and unlockable character looks. Keep medieval-style weapons and magic as the combat focus. Include several katanas with different appearances, paired blades, rope darts, and staff or maul weapons. The armor visibility setting is cosmetic. Player XP improves character level, strength, and health.
- With a weapon equipped, Punch becomes **Strike**. Each family gets special combo chains, delayed finishers, dash follow-ups, counters, and jumping attacks. Twin blades reward landing both hits, rope darts reward spacing and reeling foes in, and staff or maul attacks can sweep behind the player and break armor.
- Each weapon has an individual trait. **Tinline Katana** extends Passing Cut. **Midnight Katana** chains lightning. **Harbor Twins** reward landing both hits. **Rope Dart** slows on a tip hit. **Iron Staff** chips armor. **Rainglass Katana** breaks more armor on counters. **Copper Twins** pulse every third weapon hit. **Silkglass Dart** slows after a reel. **Cinder Maul** sets foes on fire for four seconds and refreshes the burn on another hit. **Quiet Chime Katana** sends a piercing echo on a landed finisher.
- **Secret Routes** are optional boss duels outside the campaign. Each of five routes offers an armor mantle, a matching weapon, and a crest across three duels. The complete sets have special enhancements. These are **Rainglass** with Rainglass Katana, **Copper Signal** with Copper Twins, **Silver Thread** with Silkglass Dart, **Furnace Iron** with Cinder Maul, and **Quiet Chime** with Quiet Chime Katana.
- **Ogre’s Exchange** simulates buying and selling fictional goods as prices fluctuate using in-game coins. **Ogre’s Cheat Codes** is the redemption screen. `JESUSISLORD` opens stages, routes, equipment, characters, and powers and maxes upgradeable gear and powers. `STORMPURSE` gives 10,000 coins. Per-power codes are `MAXFIRE`, `MAXTIME`, `MAXBLESS` (also `MAXREPENT`), `MAXCLONE`, `MAXRAISE`, `MAXVOID`, `MAXWIND`, and `MAXLIGHTNING`.
- Beat the campaign to unlock **New Game+**, restarting with powers, gear, and unlockables retained. Keep level gates reliable. Enemies enter the arena before attacking, and Time Stop knockouts count toward clearing a wave.

## Complete campaign stage list

These names are taken from the editable build.

### Arc 1 · Rainlit Rooftops · 1–20

1. Wet Tiles
2. Signal Alley
3. Courier Run · **Parkour**
4. Antenna Field
5. Water Tower Crowd
6. Ferry Steps
7. Slick Market
8. Rooftop Watch
9. Lantern Row
10. Under the Viaduct
11. Rain Cistern
12. Ripples in the Alley · **Junior boss**
13. East Bank
14. Sluice Teeth
15. The Spillway Run · **Parkour**
16. Lower Locks
17. Floodgate Bridge
18. The Listening Posts
19. The Mirror Cistern
20. Glass Duelist · **Main boss**

### Arc 2 · Midnight Railway · 21–40

21. Iron Cargo
22. Last Platform
23. Coal Yard
24. Switch Corridor
25. Breaker Station
26. Copper Walk
27. The Rail Sprint · **Parkour**
28. Ticket Hall
29. Brake House
30. Freight Split
31. Red Signal
32. The Lit Carriages · **Junior boss**
33. Travelling Foundry
34. Track Twelve
35. Passenger Deck
36. Sparking Ties
37. Tender Cars
38. The Rear Car
39. Night Express
40. Night Conductor · **Main boss**

### Arc 3 · Hall of Mirrors · 41–60

41. Voices in the Shallows
42. Hollow Gallery
43. Glass Orchard
44. The Salt Steps
45. Mirror Run · **Parkour**
46. Borrowed Faces
47. Silver Stair
48. The Still Canal
49. Lightwell
50. Shard Walk
51. The Broken Studio
52. Three Reflections · **Junior boss trio**
53. The Varnished Maze
54. Folded Bridge
55. Echo Pursuit · **Parkour**
56. The Drowned Passage
57. West Gallery
58. The Silent Door
59. Hall of Stances
60. Mirror Weaver · **Main boss**

### Arc 4 · Crimson Citadel · 61–80

61. The Dammed River
62. Cinder Gate
63. Furnace Road
64. Iron Ladder
65. Foundry Yard
66. Mercy in the Cells
67. Rivet Walk
68. The Spill Gates
69. Crimson Crossing
70. Winch Deck
71. The Armory
72. Weight of the Plate · **Junior boss**
73. Chain Gallery
74. Blast Run · **Parkour**
75. Vaulted Bastion
76. Dammed Approach
77. Red Parapet
78. Iron Causeway
79. The Moving Court
80. Iron Warden · **Main boss**

### Arc 5 · Temple Above the Clouds · 81–100

81. Above the Storm
82. Cloud Stair
83. Belfry Path
84. Pale Causeway
85. Windswept Cloister
86. The Prayer Gate
87. Temple Eaves
88. High Causeway Chase · **Parkour**
89. Empty Cloisters
90. The Cracked Nave
91. Temple Bridge
92. The Beat of Silence · **Junior boss trio**
93. The Weathered Gate
94. Thunder Court
95. Broken Chimes
96. The Hanging Road
97. Upper Choir
98. The Last Ascent
99. The Bell Chamber
100. Bellwright · **Main boss**
