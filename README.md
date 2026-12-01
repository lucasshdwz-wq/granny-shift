# Granny Shift

A cosy prop-hunt sneaking game made for **GitHub Game Off 2026** (theme: **SHIFT**).

You're a tiny thief breaking into Granny's toy-like house at night. Sneak in through the garden, work your way through 10 rooms over two floors, steal her ruby from her bedroom and escape through the garden gate.

Shift into bushes, gnomes, chairs, boxes, lamps, yarn balls, TVs, washing machines, speakers, shoes and even a cat to hide in plain sight. Granny patrols with her torch: move while she's looking, or look out of place, and she'll come over and poke you. If she spots you, she chases you (and throws her slipper). Upstairs, Mittens the cat sniffs out disguises and meows for Granny.

- **Elevators**: each room ends in an elevator. Step inside and press E. Granny can't follow you in.
- **Powers**: alarm clock, TV and washing machine leave noisy decoys; lamps cause lights-out; a speaker plays a lullaby that sends Granny to sleep (once per room); shoes leave muddy footprints Granny must follow to the end; the cat costume fools Granny but not the real cat.
- **Glasses on tables**: bump a table or wobble under it and the glasses smash.
- **Stars**: 3 per room (finish, never caught, find the golden dentures). 30 in total, with a final rank.

## Controls
- **WASD**: sneak
- **Mouse + click**: turn into the object you point at
- **Space**: turn back into the thief
- **Q / F**: turn the object you've become
- **E**: use the object's power, hold in a sneeze under a table, or ride the elevator
- **R** restart room, **M** mute, **Esc** pause

## How it was made
- Engine: Godot 4.7 (GL Compatibility, exported to Web).
- 3D furniture: [Kenney Furniture Kit](https://kenney.nl/assets/furniture-kit) (CC0).
- The thief, Granny, the cat, bushes, gnomes, shoes, yarn balls, clock, coins, dentures and ruby are built from simple shapes in code.
- Music and sound effects are generated in code (tools/make_sounds.py).

## AI disclosure
This game was made by Lucas Gonzalez together with an AI coding assistant (Claude by Anthropic).
The game design came from Lucas's ideas, choices and playtesting; the code, sounds and music were written with the AI's help.
No AI-generated images, 3D models or voices are used.

## License
Code: MIT (see LICENSE). Kenney models: CC0.
