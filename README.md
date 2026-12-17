# Sidescroller Test — Godot 4.8

A small 2D sidescroller test level built with **Godot 4.8**.

## Play in the browser

**https://tomtom-cmd-alt.github.io/godot-sidescroller-test/**

The playable HTML5 build lives in [`docs/`](docs/) and is served with GitHub Pages.

## Controls

| Action | Keys |
| --- | --- |
| Move | `A` / `D` or `Left` / `Right` |
| Jump (hold for a full jump, tap for a short hop) | `W` / `Up` / `Space` |
| Restart from the beginning | `R` |

- Falling into a pit puts you back on the last platform you stood on.
- Jumping a few frames after running off a ledge still works (coyote time), and pressing jump just before landing still jumps (jump buffering).

## What's in the test level

One long level (`test_level.tscn`) with a step block and floating ledge, a two-step staircase, two pits (one with a stepping stone), an overhang you can run under, and a four-platform climb to a high platform. The camera follows the player and is clamped to the level bounds.

## Project layout

| File | Purpose |
| --- | --- |
| `project.godot` | Project settings and the `move_left`, `move_right`, `move_up`, `move_down`, `jump` input actions |
| `test_level.tscn` | Main scene: background, platforms, player, camera, on-screen hint |
| `player.gd` | Platformer controller (`CharacterBody2D`). Speed, gravity, jump height, coyote time, jump buffer and checkpoint delay are exported variables |
| `player.svg` | Player character sprite (flipped in code to face the movement direction) |
| `docs/` | Web export (single-threaded, no GDExtension support, so it runs on GitHub Pages without special headers) |
| `node_2d.tscn`, `char_mvmt.gd`, `m-001.jpg` | Earlier prototype scene kept for reference (not used by the main scene) |

> The Orca editor plugin from the local project is not included in this repository; `project.godot` here has it disabled.

## Running / exporting

Open the project in Godot 4.8 and press **F5**, or from a terminal:

```sh
# run the game
godot --path .

# rebuild the web export into docs/
godot --headless --path . --export-release "Web" docs/index.html
```

To export for the web you need the Godot 4.8 export templates installed (Editor → Manage Export Templates).
