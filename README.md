# Gerson Bloom Fight Simulator

**English** · [Русский](README.ru.md)

**[Play Gerson Bloom Fight Simulator](https://gersonbloomfightsimulator.github.io/)**

Susie vs. Gerson, recreating the secret boss fight from DELTARUNE Chapter 4.
A mod for the [Kristal](https://github.com/KristalTeam/Kristal) engine.

> **Unofficial fan game.** Not affiliated with or endorsed by Toby Fox or DELTARUNE.
> DELTARUNE, its characters and sprites belong to Toby Fox. This project is free and non-commercial.

## Browser version

Choose **Jevil**, **Spamton NEO** or **Gerson** with a click or arrows and **Z**. A keyboard is required. **F** toggles fullscreen.

- **Jevil** follows the 21-wave pacifist recording. Press Z to advance the opening or X to skip. Choose ACT → Jevil → Hypnosis (all three allies, 50 TP) or Pirouette (20 TP). Defend gives 16 TP per ally. Once Jevil is exhausted, select Ralsei → Magic → Pacify (16 TP). The number of turns depends on your actions. For a fighting win, press Z as each white bar reaches the yellow line.
- **Spamton NEO** has 10 attack patterns on the solo Snowgrave route. Tap Z to shoot or hold it to charge. Use Call for help when his defense goes up.
- In both new fights use arrows or WASD to dodge, X or Shift for precision, X to undo a command, M for sound and Esc or P for pause, retry and boss selection. Jevil uses a music loop and voice samples from the gameplay recording.
- **Gerson** opens the existing WebGL game. Press **Start fight**. The downloadable Kristal mod and the instructions below apply to Gerson only.

For a local session, serve the `docs` folder with `python3 -m http.server 8000 --directory docs`. Edit the selector and new battles in `web` and copy them to `docs` or use the web build below.

## How to run

1. Download [Kristal Nightly](https://kristal.cc/wiki/downloading#nightly-releases). The build was tested on Kristal v0.11.0-dev (`6a976a96060e`). To run the `.love` version you need [LÖVE](https://love2d.org/).
2. Start Kristal and open the projects folder from the main menu.
3. Download [Gerson-Fight-v1.15.20.zip](docs/Gerson-Fight-v1.15.20.zip) and put the archive into the projects folder. When installing from source, put the folder with `mod.json` there instead.
4. Refresh the project list or restart Kristal, then choose **Gerson Fight**.

**Controls.** WASD or the arrow keys move the soul and turn the axe shield. **Z** confirms, **X** cancels. To reflect a returning Rude Buster, press **Z** or **Enter (Return)** when the prompt appears next to Susie.

## How to play

Pick a mode on the title screen:

| Mode | What it is |
|---|---|
| **NORMAL** | Tutorial, story and up to 19 attacks. At 84 stars the next attack is the finale. |
| **HITLESS** | Fixed 14-attack route without the tutorial. One hit ends the run. |
| **ENDLESS** | Attacks keep coming in random order and slowly speed up; counts how long you last |
| **SINGLE ATTACK** | Replay one attack until defeat. Each clear restores full HP. |
| **PRACTICE** | One chosen attack on loop, you can't die, with a hit counter |

In every mode except NORMAL, **C** returns to the menu.

As in the original, Gerson dodges every attack (MISS), and he bats **Rude Buster** back with
his hammer. He catches the beam on the hammer head and spins it back at Susie.
Each cast adds one more exchange, up to three. After the last successful reflect
Gerson lets the beam pass through his spin and twirls the hammer in his hand. The library
background changes color from turn to turn, as in the original.
As in the original, Susie has no ACT: only FIGHT, MAGIC (Rude Buster, OKHeal), ITEM, SPARE and
DEFEND. After the final attack Susie fires, Gerson dodges, and she strikes with her axe. The screen goes white
and the fight is won. Hold **Shift** or **X** to move the soul slowly.

**Green soul.** The soul stays in place inside the box. Turn Susie's axe toward the side
the projectile comes from. The next arrow to reach the shield turns red. Other arrows
stay yellow until their turn. Shell colors show how many hits are left. Block each hit
from the side they arrive at. When the box becomes an **octagon**, projectiles also come
diagonally: hold two neighboring keys (for example ↑ and →). When a flashing **hammer timer**
comes down from above, its strike turns the soul red and the attack continues.

## Attacks

The numbers match Practice and Single Attack. Normal starts with a separate lesson and repeats it once if you take damage. The last four optional waves award 30, 24, 24 and 20 stars.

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
| 9 | `shells_2` | green | Shells and arrows in an octagon |
| 10 | `shells_timer` | green → red | Bell from the right, seven overhead strikes, double feint and a side sweep |
| 11 | `clone_rows` | red | A long flat arena; rows of clones fall where the floor lights up, each row has a gap |
| 12 | `hammer_fountain` | red | The same density of hammers in two sizes and one giant hammer over the center of the arena |
| 13 | `shells_storm` | green | Three-hit shells and interleaved arrows |
| 14 | `shells_cross` | green → red | Green and cyan shells, four rapid arrows and a hammer from above |
| 15 | `arrow_rings` | green | Four runs around the shield, switching direction |
| 16 | `arrow_rush` | green | 32 accelerating arrows |
| 17 | `arrow_cloud` | green | 48 slow arrows arriving close together |
| 18 | `cyan_relay` | green | Overlapping shell returns with arrows between blocks |
| 19 | `finale` | green → red | Five ricocheting shells, a hammer strike from the left, 18 speeding counterclockwise lunges and a ring of eight doubles |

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

Register the wave in `Mod.ATTACKS` in `mod.lua` before the finale.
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
    │   ├── enemies/gerson.lua     name, dodge, lines, attack selection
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
