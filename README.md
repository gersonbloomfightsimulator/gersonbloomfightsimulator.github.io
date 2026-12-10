# Gerson Bloom Fight Simulator

**English** · [Русский](README.ru.md)

**[Play Gerson Bloom Fight Simulator](https://gersonbloomfightsimulator.github.io/)**

Susie vs. Gerson, recreating the secret boss fight from DELTARUNE Chapter 4.
A mod for the [Kristal](https://github.com/KristalTeam/Kristal) engine.

> **Unofficial fan game.** Not affiliated with or endorsed by Toby Fox or DELTARUNE.
> DELTARUNE, its characters and sprites belong to Toby Fox. This project is free and non-commercial.

## Browser version

Press **Start fight**. **F** toggles fullscreen. You need a keyboard and a browser with WebGL. If the graphics don't start in your browser, download the Kristal version.

## How to run

1. Download [Kristal Nightly](https://kristal.cc/wiki/downloading#nightly-releases). The build was tested on Kristal v0.11.0-dev (`6a976a96060e`). To run the `.love` version you need [LÖVE](https://love2d.org/).
2. Start Kristal and open the projects folder from the main menu.
3. Download [Gerson-Fight-v1.15.18.zip](docs/Gerson-Fight-v1.15.18.zip) and put the archive into the projects folder. When installing from source, put the folder with `mod.json` there instead.
4. Refresh the project list or restart Kristal, then choose **Gerson Fight**.

**Controls.** WASD or the arrow keys move the soul and turn the axe shield. **Z** confirms, **X** cancels. To reflect a returning Rude Buster, press **Z** or **Enter (Return)** when the prompt appears next to Susie.

## How to play

Pick a mode on the title screen:

| Mode | What it is |
|---|---|
| **NORMAL** | The whole fight as scripted in the original: 14 attacks, then the final scene |
| **HITLESS** | The same fight, but the first hit ends the run |
| **ENDLESS** | Attacks keep coming in random order and slowly speed up; counts how long you last |
| **SINGLE ATTACK** | One chosen attack, once; shows the number of hits at the end |
| **PRACTICE** | One chosen attack on loop, you can't die, with a hit counter |

In every mode except NORMAL, **C** returns to the menu.

As in the original, Gerson dodges every attack (MISS), and he bats **Rude Buster** back with
his hammer. He catches the beam on the hammer head and spins it back at Susie.
Each cast adds one more exchange, up to three. After the last successful reflect
Gerson lets the beam pass through his spin and twirls the hammer in his hand. The library
background changes color from turn to turn, as in the original.
As in the original, Susie has no ACT: only FIGHT, MAGIC (Rude Buster, OKHeal), ITEM, SPARE and
DEFEND. Survive all 14 attacks and Susie fires, Gerson dodges, and she strikes with her scythe: the screen goes white
and the fight is won. Hold **Shift** or **X** to move the soul slowly.

**Green soul.** The soul stays in place inside the box. Turn Susie's axe toward the side
the projectile comes from. Red arrows hit from the side they fly in from. Yellow arrows
circle around the box and hit from the opposite side. Spinning shells curve in and hit
from the side they arrive at. When the box becomes an **octagon**, projectiles also come
diagonally: hold two neighboring keys (for example ↑ and →). When a flashing **hammer timer**
comes down from above, its strike turns the soul red and the attack continues.

## Attacks

The order follows the secret fight from the video (`wave_order` in `scripts/battle/enemies/gerson.lua`).

| # | File | Soul | What happens |
|---|------|------|--------------|
| 1 | `arrows_1` | green | Single arrows and short bursts with pauses. Directions change every run |
| 2 | `arrows_2` | green | Faster bursts, more yellow arrows and side switches |
| 3 | `arrows_3` | green | Mid-turn the box becomes an octagon and diagonals appear |
| 4 | `arrows_timer` | green → red | 8 directions and the hammer timer; its strike changes the soul |
| 5 | `shell_pingpong` | red | Gerson pops out of a spin next to the arena and bats a shell back and forth like ping-pong; star fountain at the end |
| 6 | `hammer_fountain` | red | Gerson throws fans of hammers in two sizes. At the end one giant hammer flies up and falls through the center of the diamond |
| 7 | `arrows_8dir` | green | A dense stream of arrows from 8 sides |
| 8 | `shells_1` | green | Arrow "trains" and the first spinning shells |
| 9 | `shells_2` | green | Shells and arrows mixed, octagon from the middle |
| 10 | `shells_timer` | green → red | Timer, then columns over the halves of the arena, sickles and horizontal dashes |
| 11 | `clone_rows` | red | A long flat arena; rows of clones fall where the floor lights up, each row has a gap |
| 12 | `hammer_fountain` | red | The same density of hammers in two sizes and one giant hammer over the center of the arena |
| 13 | `shells_storm` | green | Shells from all 8 sides, arrows at the end |
| 14 | `finale` | green → red | Five ricocheting shells, a hammer strike from the left, 18 speeding counterclockwise lunges and a ring of eight doubles |

## Music

The fight plays **Hammer of Justice** by Toby Fox. The track is stored in `assets/music/gerson.ogg`.

## Making your own attack

- **Green soul:** copy `scripts/battle/waves/arrows_1.lua`. The pattern is set in `init()`:
  `self:stream(from, to, {gap, yellow, shells, trains, dirs, speed})`, `self:arrow(t, dir)`,
  `self:shell(t, dir, sweep)`, `self:octagonAt(t)`, `self.timer_time`. Times there mean
  the moment the projectile reaches the soul, so the pattern stays beatable. See `scripts/objects/ShieldWave.lua`.
- **Red soul:** copy any red attack and change the logic in `onStart()`.
  Effects (Gerson double, warning bars, ring, arena rotation) live in
  `scripts/objects/GersonFX.lua`.

Then add the file name to `self.wave_order` in `scripts/battle/enemies/gerson.lua`.
API docs: [Kristal Wiki](https://github.com/KristalTeam/Kristal/wiki).

## Structure

```
gerson_fight/
├── mod.json                       settings (party: Susie only, straight into battle)
├── mod.lua
├── assets/
│   ├── music/gerson.ogg
│   └── sprites/
│       ├── enemies/gerson/        idle, hurt, spin, hammer_up, bat, jump, throw, dash, land, swing
│       ├── bullets/gerson/        arrows, shell, stars, hammers, timer, clones, dash, sickle
│       └── effects/gerson/        impact sparks
└── scripts/
    ├── objects/
    │   ├── GreenSoul.lua          green soul: square/octagon, axe shield
    │   ├── ShieldWave.lua         base of green attacks: patterns, timer, strike
    │   └── GersonFX.lua           effects: double, ring, bars, arena rotation
    ├── battle/
    │   ├── encounters/gerson.lua  soul choice, music, final scene
    │   ├── enemies/gerson.lua     name, dodge, lines, order of the 14 attacks
    │   ├── waves/                 attacks
    │   └── bullets/gerson/        projectiles
    └── data/actors/gerson.lua     Gerson's animations
```

## Web build

GitHub Pages publishes the `docs/` folder from the `main` branch. To test it locally, run `python3 -m http.server 8000` from the repository root and open `http://localhost:8000/docs/`. To rebuild after changing the mod, run `python3 tools/build-web.py docs`. Requires Python, Git and Node.js.

## Credits and license

- Code: MIT (see `LICENSE`). The license covers only the code in this repository.
- Gerson's sprites come from the DELTARUNE Chapter 4 rip on The Spriters Resource
  ("Old Man Gerson"). The battle background was rebuilt from frames of the original fight video.
  All of this belongs to Toby Fox and is not covered by the MIT license.
