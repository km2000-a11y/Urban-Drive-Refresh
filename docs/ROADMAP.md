# Urban Drive — cleanup roadmap

Audit of 2026-12-16. Work top to bottom: each item is one branch, one merge, one push
(see "Workflow" in `CLAUDE.md`). Tick the box and add a line to `CHANGES.md` when an item lands.

Size: **S** = an hour or two, **M** = a session, **L** = several sessions.

## P0 — Clean build and repo (do first, everything else gets easier)

- [x] **1. Clean the project folder** (S)
  - ~1.1 GB of exported builds sit inside the project (`Urban Drive v0.1.exe`, `.x86_64`, five `.zip`s).
    Git ignores them, but they slow the editor's file scan and backups. Move them to a `builds/` folder
    *outside* the project and publish them as GitHub Releases.
  - Three copies of an unrelated starter project (`godot_3d_racing-master/` at the root, in `Scenes/` and
    in `Scripts/`): 66 tracked files, nothing references them. Delete.
  - `Noto_Sans/` holds ~74 font files (48 MB) but the game loads 3 of them (`ui_theme.gd`, `hud_style.gd`).
    With the `all_resources` export filter all of them ship in every build, and the import crashes
    Godot's headless mode. Keep the 3 + the OFL licence.
  - `Urban Drive v0.1.sh` is tracked; it's a build artefact.

- [x] **2. One-command project health check** (S)
  - `powershell -ExecutionPolicy Bypass -File tools\check_project.ps1` (runs `tools/check_project.tscn`
    headless): compiles every script, loads every scene/resource, checks every ext_resource (path or
    uid) and every `res://` path typed in code, plus the main scene and autoloads. ~3 s; exit code 1
    on any problem. Run it before every commit.
  - Passes since item 3.
  - Follow-up: `tools/` ships in every build (all_resources); add `tools/*` to the export filters.

- [x] **3. Fix broken and dead content** (S)
  - 10 car scenes point at an engine sound that doesn't exist
    (`SFX/freesound_community-audi-v8-acceleration-sound-6067.wav`): `audi_a3`, `audi_a5_tdi`, `bmw_1m`,
    `bmw_330d`, `bmw_x5`, `gs300`, `lexus_is350`, `peugeot_406`, `volvo_xc90`, `vw_touareg_v10`.
    They're cut cars (in `car_scene_paths`, in no class list), so either repoint the sound or remove
    them and their entries.
  - Found by the health check: 3 cut cars point at scenes that don't exist — "Straeda G25"
    (`golf_v_gti.tscn`), "Mir Cars Transporter" (`audi_a8.tscn`), "Kuro Persian" (`lexus_gs430.tscn`),
    in `car_scene_paths` of both `cars.gd` and `car_select.gd`. Remove those entries.
  - Nothing references: `Scenes/bmw_m5_e39.tscn`, `police_s_type.tscn`, `taurus_police.tscn`,
    `win_screen_duel.tscn`, `bus.tscn`, `Scenes/e_430.gd`, `Scripts/lexus_gs430.gd`, `Scripts/barrier_1.gd`,
    `Tracks/barrier_2.gd`, `Tracks/barrier_3.gd`, `Tracks/crates.gd`, `lap_line.gd`. Confirm in the
    editor, then delete.
  - Done: the 13 cut cars removed (scenes, their own scripts, table entries); the unused files above
    removed, plus the two scripts only they used (`granturismo_s_2009_police.gd`, `bmw_m_5_e_39.gd`).
    Root `lap_line.gd` was a stray copy; `Tracks/lap_line.gd` is the one the tracks use.

- [x] **4. Folder structure** (M)
  - ~40 scripts and 15 car scenes are loose in the project root, and some scripts live in `Scenes/`.
    Target: `autoload/`, `modes/` (race managers), `cars/` (scenes + per-car scripts), `ui/`,
    `tracks/`, `audio/`, `fonts/`.
  - Done (moved by script, every `res://` path, autoload and export filter rewritten): `Autoload/`,
    `Modes/`, `Race/` (race scene, traffic, walls), `Cars/` (+ `Cars/Traffic/`), `UI/`,
    `Audio/{SFX,Music,MusicWeb}`, `Fonts/`. Kept the capitalised style; `Tracks/`, `Models/` unchanged;
    `default_bus_layout.tres` stays at the root (Godot looks for it there).

## P1 — Code structure (biggest win for adding features later)

- [ ] **5. One source of truth for car data** (L)
  - Car names, prices, colours, class lists, spec text and scene paths are copied across `cars.gd`,
    `UI/car_select.gd`, `Cars/base_car.gd`, `club_cups.gd` and 59 per-car scripts, and the
    copies have already drifted: Zenith Stingray is "sedans" in `cars.gd` but "urban" in car select;
    Brutus Dragster is "sport" vs "urban"; sell prices are mostly 75% of price but not always
    (Schroder Comet, Brutus Dragster); car select's spec sheet is hand-typed separately from the
    physics values.
  - Move to one `CarDefinition` resource per car (or one data file) that everything reads.
    `car_select.gd` should drop from ~2,600 lines to a few hundred. Adding a car becomes one file.

- [ ] **6. Fewer autoloads** (M)
  - 23 autoloads. Several are a one-variable holder (`game_mode.gd`, `modes.gd`, `track_name.gd`,
    `championship_state.gd`, `road_challenge_state.gd`, `road_challenge_manager.gd`) → one `GameState`.
    The per-mode race managers don't need to live forever; they can be nodes in the race scene.

- [ ] **7. One save system** (M)
  - Progress is split over 6+ files written from `cars.gd`, `club_cups.gd` and
    `road_challenge_save.gd`, with no version number and no safe write (a crash mid-save can corrupt
    progress). One `SaveManager`, versioned JSON, write to a temp file then rename.

- [ ] **8. Split the giant scripts** (L)
  - `Cars/base_car.gd` (2,635 lines: physics, AI hooks, race progress, laps), `main.gd` (1,024),
    `cars.gd` (1,434). Split by responsibility so each change touches one small file.

## P2 — Robustness and polish

- [ ] **9. Harden LAN** (S/M)
  - `spawn_remote_player` (`main.gd`) accepts calls from any peer, trusts the `id` it's given and
    `load()`s whatever path the peer sends. The server should use the real sender id and only accept
    known car scenes. `sync_my_color` is unvalidated too.
  - LAN win/lose text is hardcoded English; route it through `Localization`.

- [ ] **10. Logging and leftovers** (S)
  - 144 `print()` calls (silenced in release, but noisy in the editor). Keep the useful ones behind a
    debug flag, delete the rest. Translate the Russian comments in `main.gd` to English so the
    codebase reads in one language.

## Later (after the cleanup)

- Music is 82 MB of MP3; OGG would be smaller and loop cleanly.
- Install the GitHub CLI (`gh`) to switch to pull requests instead of local merges.
