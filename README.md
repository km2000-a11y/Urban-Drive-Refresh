# Urban Drive

An arcade street racer made in Godot 4.4: city tracks from Bogotá to Chernobyl, 49 fictional-brand cars across 10 classes, and six ways to race — Normal Race, Duel, Elimination, Radar Race, Cop Chase and LAN.

![Urban Drive](cover_2560x1920.png)

## Play

Download the latest build from the [Releases](../../releases) page (Windows and Linux).

## Controls

| Action | Keyboard | Gamepad (Xbox layout) |
| --- | --- | --- |
| Accelerate | W | Right trigger |
| Brake (hold at a stop to reverse) | S | Left trigger |
| Steer | A / D | Left stick |
| Nitro | Shift | A |
| Drift | Space | B |
| Horn | H | X |
| Change camera | Z | Y |
| Interior view | I | R3 |
| Gear up / down (cars with a manual gearbox) | K / N | D-pad up / down |
| Rear view | X | LB |
| Reverse toggle | R | View |
| Pause | Esc | Start |

## Open the project

1. Install [Godot 4.4](https://godotengine.org/download) (standard build, not .NET).
2. Clone this repo and open `project.godot` in Godot. The first import takes a minute.
3. Press F5 to run.

## Project layout

| Folder / file | What's in it |
| --- | --- |
| `Cars/base_car.gd` | Car physics, AI driving, race progress and lap validation |
| `Cars/*.gd` (car names) | Per-car stats |
| `*_manager.gd` (root) | One manager per race mode |
| `main.gd` | Race scene: spawns the track, cars and HUD |
| `UI/hud_style.gd`, `ui_theme.gd` | Shared fonts, colours and HUD placement |
| `UI/race_overlay.gd`, `UI/minimap.gd` | Mini-map, wrong-way warning, controls card |
| `localization.gd` | All UI text in 9 languages |
| `Tracks/` | Track scenes |

## Debug shortcuts

These only work in debug builds (running from the editor), never in exported games:

- **G** (anywhere): reset all progress
- **G / M / N** (Championships screen): reset career, complete current cup, unlock all cups
- **2** (car select): unlock all Road Challenge classes

## Fonts

Noto Sans and Noto Sans Arabic, both under the SIL Open Font License (see `Fonts/Noto_Sans/OFL.txt` and `Fonts/Noto_Sans_Arabic/OFL.txt`).
