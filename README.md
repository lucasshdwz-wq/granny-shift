# Granny Shift

A cosy prop-hunt sneaking game made for **GitHub Game Off 2026** (theme: **SHIFT**).

You're a tiny thief breaking into Granny's toy-like house at night. Every floor is a whole house plan with 4 to 5 rooms. Find the hidden **key** on each of the 10 floors, grab the coins, steal her ruby and escape.

Shift into lamps, gnomes, chairs, boxes, yarn balls, TVs, washing machines, speakers, shoes and even a cat to hide in plain sight. Granny patrols with her torch: move while she's looking, or look out of place, and she'll come over and poke you. If she grabs you the first time, you wriggle free and get a head start. Upstairs, Mittens the cat sniffs out disguises and meows for Granny.

- **Keys**: every floor has a key and a clue. High keys need a TALL shape (a lamp), keys under furniture need a SMALL one (a yarn ball).
- **Shift energy**: staying disguised drains the SHIFT bar. Big shapes drain it faster, small ones slower, coins refill it. When it runs out: POOF, you're the thief again.
- **Locked doors**: one shortcut per floor is locked. Only something small fits through the gap underneath.
- **Pebbles**: throw one (T or right-click) and Granny goes to check the noise. 3 per floor.
- **Mud**: walk as shoes to leave a short muddy trail. Granny follows a new trail once, then it dries up.
- **Powers**: clocks, TVs and washing machines make noisy decoys; lamps cause lights-out; a speaker plays a lullaby that sends Granny to sleep.
- **Difficulty**: pick Easy, Normal or Hard at the start.
- **Mini-map** in the corner shows the rooms, Granny and the key room.
- **Stars**: 3 per floor (finish, never caught, find the golden dentures).

## Controls
- **WASD**: sneak
- **Mouse + click**: turn into the object you point at
- **Space**: turn back into the thief
- **Q / F**: turn the object you've become
- **E**: use the object's power, or ride the elevator
- **T / right-click**: throw a pebble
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
Music: "Sneaky Snitch" by Kevin MacLeod (incompetech.com), licensed under Creative Commons: By Attribution 4.0 (https://creativecommons.org/licenses/by/4.0/).
