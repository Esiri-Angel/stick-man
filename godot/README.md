# Rainlit Rooftops in Godot

Made with **Godot 4.8**. For now this is only the Captain, a plain room and a practice dummy.

## Open it
1. In Godot, choose **Import** and pick `project.godot` in this folder.
2. Press **F5** to play.

Keys: A/D run, W or Space jump, S down, J punch, K kick, L dodge, E next weapon. A game controller works too.

You can also jump by pushing up: the touch stick or the controller stick. Push up and sideways to jump that way, and push up again in the air for the double jump.

Punch and kick each have three sets of combos. The direction you hold picks the set:

- **Nothing held:** the basic combos.
- **Toward the enemy:** front combos (lunge punch, elbow, bicycle kick, cartwheel kick).
- **Away from the enemy:** back combos (back elbow, spinning backfist, back kick, spinning heel).

Pause briefly after the second hit to get a different ending. Press **Combos** in the game to see the full list.

Big moves:

- **Daisy cutter:** hold Punch, then let go. A dash straight through everyone that tosses them up spinning. Then the Captain drops to one knee with his hands together, and they go off like a firework.
- **Skyline home run:** hold away from the enemy and Punch, then let go. A bat of light, a big swing, and the enemy flies off until they are a twinkle in the sky. In the training room the dummy drops back down.
- **Skybreaker uppercut:** hold Down and Punch, then let go. A flying uppercut that throws the enemy up. Then tap Punch for the normal air combo. Hold toward the enemy and press Kick to end it with a **Reverse roundhouse**, a jumping, spinning kick that sends them flying across the room and into the wall.
- **Vanish strikes:** in the air next to a flying enemy, hold away and tap Punch or Kick. The Captain teleports ahead of them and hits them again, up to seven times. The eighth is a slam into the ground. Punches and kicks can be mixed. Keep the stick held to carry on, or let go and push toward the enemy with Kick to finish with the roundhouse. It works after the Skybreaker uppercut and in any bare-hand air fight.
- **Cloudburst fists:** hold toward the enemy and Punch, then let go. Fourteen fast punches with one glowing fist while the other guards his face, then he turns away and swings one last hit. At full power it sends the enemy out of sight.
- **Second powers:** let go of a hold and quickly press the same button again. The glow turns purple and he charges something else with the energy he already has:
  - after Cloudburst fists, the **Rainbreaker palm**. A giant hand of light flies across the room and hits everyone in its way. The Captain learns it later in the game: the story calls `captain.learn(&"giant_palm")`. Until then it is a charged punch. In the training room, the Palm button locks and unlocks it.
  - after the Skybreaker uppercut, the **Ground bomb**. He punches the ground and everyone round him goes up.
  - after the Skyline home run, the **One drop punch**. A palm on the belly, a quiet moment, and a very short punch.
  - after the kicks below, the move after "then".
  - The pairs are in `SECOND` in `characters/moves.gd`.
- **Rain dragon kick:** hold toward the enemy and Kick. He stands side-on with a glowing fist at his chin, takes one long step, leans back and kicks up at the face. Then he watches them go and strikes a pose. The enemy flies into the sky while the crowd cheers, bounces off something up there and crashes back down. Then **Triple crescent**: two spinning kicks, a leg straight up, and a push kick that sends the enemy across the room.
- **Hailstorm kicks:** hold Down and Kick. Flat in the air, 4, 7 or 10 fast kicks depending on the charge, then both feet. Then **Thunder stomp**: three stomps that blow up the ground.
- **Rooftop typhoon:** hold away from the enemy and Kick. He spins inside a tornado, pulls in everyone on both sides and throws them out. Then **Puddle samba**: a hop kick, legs over the top like a wheel, and one huge punch that sends the enemy across the room.
- **Golden goal:** hold Kick. He juggles the enemy like a football with foot, knee and head, and volleys them into a net. Then **Boomerang boot**: his shoe flies off, hits everyone on the way out and back, and lands on his foot again.
- While he charges, he powers up. The pictures for that are in `room/power_up.gd`.
- The longer you hold any of these, the harder it hits. Blue means full power, or purple for a second power. Jump, Dodge or the other attack button cancels it. Weapons have their own hold powers (see Weapons below). Holding Punch with the others charges that weapon's big ending and holding Kick does the Crescent moon kick.
- **Crescent moon kick:** hold Kick with a weapon in hand. A backflip that throws the enemy up for an air combo.
- **Air combo:** land an Uppercut or Handspring kick and keep attacking. After any big upward hit you can also press jump to follow the enemy.
- **Bicycle kick:** hold toward the enemy and kick. The Captain sits back in the air and flies forward with his feet going round at chest height.
- **Backflip kick:** kick while jumping up, or press kick 6 times in a row.
- **Hundred fists:** press punch 6 times in a row.
- **Meteor kick:** kick while falling. **Comet dive:** punch in the air.
- **Walls:** push into a wall in the air to slide. Jump to leap off, or kick for a flying wall kick.
- **Double jump:** press jump again in the air.

## Weapons
Press **Weapon** in the training room and tap any weapon to hold it. **Unarmed** puts it away.

Each kind of weapon has its own way of standing, running and fighting. Punch uses the weapon, and Kick still kicks:

- **Normal, front and back combos** each have five different strikes and their own big ending. Pause after the second strike for a different path. Mixing Punch and Kick gives four more combos.
- **Dodge, then Punch:** a dash opens the front combo, a dodge on the spot opens the back combo.
- **Punch in the air:** the weapon's diving attack.
- **Air combo:** after a strike that throws the enemy up, press Jump and keep attacking.

Katana powers. Hold the direction and Punch, then let go:

- **Eye of the Storm:** just hold Punch. He spins, and cuts of light fly out all round him.
- **Thunderclap:** toward the enemy. He flashes past them and slowly puts the sword away. When it clicks shut, every cut lands at once.
- **Thunder Rise:** Down. A rising cut, then lightning drives the enemy back into the ground.
- **Moonlit Crescent:** away from the enemy. A huge blade of light flies across the room.

Tap Punch again while a katana power is still going, and it gets a second layer:

- Eye of the Storm turns into **Heaven's Thunder:** he raises the sword, and a pillar of lightning crashes down and launches the enemy into the sky.
- Thunderclap turns into **Double Thunderclap:** he flashes back through them before the sword clicks shut.
- Thunder Rise turns into **Thunder Dragon:** a dragon of lightning bursts out of the ground and carries them into the sky.
- Moonlit Crescent turns into **Twin Crescents:** a second blade of light follows the first and sends them into the sky.

Twin blade powers, the same way:

- **Wolf's Bite:** just hold Punch. A storm of cuts, then a spirit wolf made of light snaps its jaws on the enemy and they fly into the sky.
- **Cross Fang:** toward + hold. He dashes through, and a giant cross explodes on everyone he passed.
- **Twin Cyclone:** down + hold. He spins up inside a tower of blades with the enemy and sends them into the sky.
- **Saw Moons:** away + hold. He throws both blades, which spin out as two moons of steel and fly back to his hands.

The staff and the maul are two different weapons, each with its own way of fighting.

The **wind staff** (Iron Staff) is light and flowing: floating spins that trail curls of wind.

The **magma maul** (Cinder Maul) stands its ground: slow, heavy blows that burst rock and fire out of the floor. Its powers:

- **Volcano Heart:** just hold Punch. A volcano heaves up under the enemy and blasts them high into the air.
- **Magma Fault:** toward + hold. A crack races along the floor, fire stands up out of it and blasts the enemy into the wall.
- **Stone Colossus:** down + hold. A giant arm of molten rock climbs out of the floor and uppercuts them high into the air.
- **Meteor Pitch:** away + hold. He rips up a boulder and bats it across the room.

Wind staff powers:

- **Echo Monks:** just hold Punch. Copies of him made of light leap in from every side, then three strike at once and knock them up.
- **Comet Vault:** toward + hold. He vaults high over the room and crashes down on the enemy like a burning comet. The only staff power that sends them to space.
- **Mountain Rising:** down + hold. His slam sends stone pillars bursting out of the floor in both directions, throwing them high.
- **Temple Bell:** away + hold. A great bell drops over the enemy, he rings it three times, and it bursts, blasting them into the wall.

Each weapon moves its own way when you tap Punch: the katana stands tall like a samurai, the twin blades stay low like a wolf, the rope dart fights from one leg, the nunchucks are side-on and snappy, the sai box, and the axes swing from a wide berserker stance.

Twin machete powers, the same way:

- **Tiger Pounce:** just hold Punch. A tiger made of fire leaps out, claws the enemy and tosses them high.
- **Vine Swing:** toward + hold. He swings in on a jungle vine and boots them into the wall.
- **Phoenix Rise:** down + hold. A firebird bursts out of the floor and carries them up on its back.
- **Fireworks:** away + hold. He lights their fuse; they shoot into the sky and go off in every colour.

Chain sickle powers, the same way:

- **Rag Doll:** just hold Punch. He seals them in ice and slams them down on one side, then the other, leaving bigger ice crowns, until a flower of crystals throws them up.
- **Ice Curling:** toward + hold. He freezes them in a block, boots it across the floor, a glacier rising behind it, and it bursts into a star of ice on the wall.
- **Glacier Lift:** down + hold. A whole mountain of ice grows under the enemy, carries them high and bursts.
- **Moonshot:** away + hold. Night falls, he flings them into a great moon, it breaks, and spears of ice rain down.

Double axe powers, the same way:

- **Anvil Drop:** just hold Punch. A giant anvil falls out of the sky, flattens the enemy and bounces them high.
- **Iron Bull:** toward + hold. He charges inside a bull of glowing iron and slams the enemy into the wall.
- **Catapult:** down + hold. A slab of floor flips up under the enemy and flings them high.
- **Giant Swing:** away + hold. He hooks them, whirls them round and round, and lets go into the stars.

## Magic

The **Magic** button picks one of eight; the **MAGIC** button (I on a keyboard, Q for the next one) casts it.

- **Fire Blast:** tap for a piercing fireball that leaves them burning. Hold for more, and keep holding past the flash for the blue flame, bigger and stronger:
  - hold: **Great Fireball**, taller than he is, that goes off where it lands;
  - toward + hold: **Fire Eagle**, an eagle of flame that seizes them and hurls them into the wall;
  - down + hold: **Eruption**, pillars of fire down the room that throw them up;
  - away + hold: **Falling Sun**, a little sun that carries them to the stars.
- **Time Stop:** they stop for five seconds while he carries on; every blow you land hits them at once when time starts.
- **Bless:** a wave of light; they kneel and pray.
- **Shadow Clone:** seven shadows fight beside him.
- **Raise the Fallen:** soldiers climb out of golden circles and fight for him. The training room has no beaten enemies, so seven are called up as stand-ins.
- **Black Hole:** drags them in, swallows them, then drops them out again.
- **Wind Gust:** tap for a wall of wind that throws them back. Hold for more, and keep holding past the flash for a tempest, bigger and stronger:
  - hold: **Razor Wind**, blades of air and then a great one that lifts them;
  - toward + hold: **Air Drill**, which bores them into the wall;
  - down + hold: **Sky Geyser**, two blasts straight up;
  - away + hold: **Heaven's Twister**, which spins them off to the stars.
- **Lightning Blast:** tap to be charged for ten seconds; every punch and kick sends out a shock, and fire and wind carry it too. Hold for more, and keep holding past the flash for golden thunder, bigger and stronger:
  - hold: **Storm Cloud**, stinging bolts and then one great one;
  - toward + hold: **Flash Step**, he cuts through them as lightning and puts them in the wall;
  - down + hold: **Thunder Cage**, which snaps shut and fires them up;
  - away + hold: **Sky Spear**, a spear of lightning that drives them into the wall.

Sai powers, the same way:

- **Needle Storm:** just hold Punch. A ring of glowing sai closes round the enemy, then they all dart in and toss them high.
- **Wall Pin:** toward + hold. A thrown sai carries the enemy to the wall and pins them there; he dashes over and kicks them loose, back toward him.
- **Trident Rise:** down + hold. He stabs the floor and a giant three-pronged blade bursts up under the enemy.
- **Shooting Star:** away + hold. One blazing sai hooks the enemy and carries them off to the stars.

Nunchuck powers, the same way:

- **Drum Solo:** just hold Punch. He plays the enemy like a drum kit, notes flying, and ends on a giant cymbal crash that blasts them into the wall.
- **Pinball:** toward + hold. One whack and the enemy ricochets round the room off bumpers, scoring points, then pops up in front of him for more.
- **Sky Chopper:** down + hold. He whirls the nunchucks like rotor blades, takes off with the enemy dangling below, and slams them down so they bounce back up.
- **Delayed Thunder:** away + hold. One lazy tap, he turns his back, a countdown, and every hit lands at once.

Rope dart powers, the same way:

- **Star Orbit:** just hold Punch. The dart circles him faster and wider in a ring of comet light, then launches everyone inside high into the air.
- **Dragon's Tongue:** toward + hold. The dart shoots across the room, ties the enemy and drags them back and blasts them into the wall.
- **Serpent Pit:** down + hold. He stabs the dart into the floor and three great serpents burst up under the enemy and throw them high.
- **Wrecking Ball:** away + hold. He ties the enemy, swings them over his head, smashes them down on both sides and lets go, into the wall.

Fan powers, the same way:

- **Titan Fan:** just hold Punch. The fan grows gigantic and swats the enemy into the sky.
- **Runaway Tornado:** toward the enemy. A tornado runs forward, carries them along and blasts them into the wall.
- **Tornado Dance:** Down. He rides a tornado up with the enemy inside, hitting them all the way, and slams them back down into the ground.
- **Great Gale:** away from the enemy. One sweep of wind blows everyone across the room.

The other weapons get their own powers later. The big hold kicks work with every weapon.

Some weapons have an element. The weapon list shows which:

- **Fire (Cinder Maul, Wildfire Machetes):** sets enemies alight. The machetes' big hits send flames along the ground.
- **Ice (Moon Chain Sickle):** every touch slows the enemy until they freeze solid. The combo's ending shatters the ice for extra damage.
- **Air (Storm Fans, Iron Staff):** the fans' big hits call a tornado that lifts the enemy. The staff is lighter: small gusts, and a little whirlwind on the last blow.
- **Earth (Foundry Axes):** big hits make stone spikes burst out of the ground.
- **Lightning (every katana, Harbor Twins, Copper Twins):** electricity crackles along the blades and over anyone they hit. Big hits burst out in every direction, and the Midnight Katana still calls bolts from the sky.

The chain sickle and the machetes have their own longer combos, with six or seven strikes each.

## The look
Everything about the look lives in `graphics/`. None of it decides how anybody fights.

| I want to change | Open |
|---|---|
| Glow, colour grade, shock waves, heat shimmer | `graphics/screen.gdshader`, driven by `graphics/post_fx.gd` |
| The city, moon and neon signs | `graphics/backdrop.gd` |
| Reflections, puddles, floor light, cracks | `graphics/ground_fx.gd` |
| Crates, plants and steam vents | `graphics/scenery.gd` |
| Health, energy, combo counter, K.O. | `graphics/hud.gd` |
| Title, victory and defeat | `graphics/title_screen.gd`, `graphics/result_screen.gd` |
| Buttons and letters | `graphics/ui_theme.gd` |
| Shading on the fighters | `characters/figure_light.gdshader` |

**Menu** has the stage (Rooftops or the grey room), graphics from Low to Ultra, a slow finish (off to begin with) and the **K.O. trial**: knock the dummy out in 45 seconds. A device that cannot keep up is moved to a lower level by itself, unless you chose one.

## Change things
| I want to change | Open |
|---|---|
| How a move looks | `characters/stickman.tscn`, click **AnimationPlayer**, choose the move, rotate a bone under **Body** and add a key |
| When a move hits, or when the next one can start | The markers on that animation: `hit`, `hit_end`, `link` |
| Damage, reach, push and combo order | `characters/moves.gd` |
| How long to hold for a charge | `HOLD_TIME` and `FULL_CHARGE` in `characters/captain.gd` |
| Run speed, jump height, dash | `characters/captain.tscn`, click **Captain**, look at the Inspector |
| A weapon's damage, reach, colour or combos | `weapons/weapons.gd` |
| How a weapon move looks | The same AnimationPlayer: the weapon moves are in the **armed** list |
| How a weapon is drawn | `weapons/weapon_art.gd` |
| Captain's colours | `characters/captain.tscn`, click **Stickman**, look at the Inspector |
| Sparks, shake, impact picture, flames, spikes, tornado | `room/effects.gd` |
| How electricity looks | `room/electric.gd` |
| How long the ice lasts | `FREEZE_TIME` in `characters/dummy.gd` |
