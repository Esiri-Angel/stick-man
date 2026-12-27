# Rainlit Rooftops in Godot

Made with **Godot 4.8**. For now this is only the Captain, a plain room and a practice dummy.

## Open it
1. In Godot, choose **Import** and pick `project.godot` in this folder.
2. Press **F5** to play.

Keys: A/D run, W or Space jump, J punch, K kick, L dodge. A game controller works too.

Punch and kick each have three sets of combos. The direction you hold picks the set:

- **Nothing held:** the basic combos.
- **Toward the enemy:** front combos (lunge punch, elbow, bicycle kick, cartwheel kick).
- **Away from the enemy:** back combos (back elbow, spinning backfist, back kick, spinning heel).

Pause briefly after the second hit to get a different ending. Press **Combos** in the game to see the full list.

Big moves:

- **Air combo:** land an Uppercut or Handspring kick and keep attacking. After any big upward hit you can also press jump to follow the enemy.
- **Bicycle kick:** hold toward the enemy and kick. The Captain flies forward, pedalling kicks.
- **Backflip kick:** kick while jumping up, or press kick 6 times in a row.
- **Hundred fists:** press punch 6 times in a row.
- **Meteor kick:** kick while falling. **Comet dive:** punch in the air.
- **Walls:** push into a wall in the air to slide. Jump to leap off, or kick for a flying wall kick.
- **Double jump:** press jump again in the air.

## Change things
| I want to change | Open |
|---|---|
| How a move looks | `characters/stickman.tscn`, click **AnimationPlayer**, choose the move, rotate a bone under **Body** and add a key |
| When a move hits, or when the next one can start | The markers on that animation: `hit`, `hit_end`, `link` |
| Damage, reach, push and combo order | `characters/moves.gd` |
| Run speed, jump height, dash | `characters/captain.tscn`, click **Captain**, look at the Inspector |
| Captain's colours | `characters/captain.tscn`, click **Stickman**, look at the Inspector |
| Sparks, shake, impact picture | `room/effects.gd` |
