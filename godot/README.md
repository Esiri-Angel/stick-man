# Rainlit Rooftops in Godot

Made with **Godot 4.8**. For now this is only the Captain, a plain room and a practice dummy.

## Open it
1. In Godot, choose **Import** and pick `project.godot` in this folder.
2. Press **F5** to play.

Keys: A/D run, W or Space jump, J punch, K kick, L dodge. A game controller works too.

## Change things
| I want to change | Open |
|---|---|
| How a move looks | `characters/stickman.tscn`, click **AnimationPlayer**, choose the move, rotate a bone under **Body** and add a key |
| When a move hits, or when the next one can start | The markers on that animation: `hit`, `hit_end`, `link` |
| Damage, reach, push and combo order | `characters/moves.gd` |
| Run speed, jump height, dash | `characters/captain.tscn`, click **Captain**, look at the Inspector |
| Captain's colours | `characters/captain.tscn`, click **Stickman**, look at the Inspector |
| Sparks, shake, impact picture | `room/effects.gd` |
