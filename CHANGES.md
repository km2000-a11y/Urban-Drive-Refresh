# Urban Drive — audit fixes

Changes on top of the original commit (`3rtr`).

**Tested in Godot 4.4.1:** fresh import (no `.godot` folder), every menu screen, and races in all modes (Normal, Duel, Elimination, Cop Chase, Radar) across the six tracks, with no script errors. Driving feel still needs a human playtest.

## Opening the project crashed (fixed)
- `project.godot` pointed at the start scene and icon by internal ID (`uid://…`). A copy without the `.godot` cache folder (a fresh download or zip) crashed Godot on open. They're now normal file paths. This affected the original repo too.

## Critical bugs
- Debug shortcuts (G anywhere; G/M/N on Championships; 2 on car select) only work in debug builds.
- A lap only counts after driving 60% of the waypoint loop (no more reversing over the line).
- Fixed: missing traffic car path (Bogotá, Split), null position label on the player car, double countdowns, double career save, race clock running ~2% slow, shared lap cooldown in Duel.

- Race cars were never added to the `cars` group (only police were), so the AI's car-ahead check, the finish freeze and the mini-map couldn't see them.
- AI driver name assignment had a type error (fixed).

## Race positions
- All modes rank cars by continuous progress along the waypoints instead of "nearest waypoint".

## Driving
- Head-on wall hits keep 55% of speed; scraping slows you (walls used to speed you up).
- Nitro adds 35% acceleration (it used to only raise the speed cap).
- Throttle is analog (triggers work); brakes no longer get stronger with weight.
- Steering upgrade's grip bonus no longer erased each frame.
- Steering responds ~3x faster; drifting needs 35 km/h and some steering.
- Skid sound fixed; RPM/gears calculated once per frame; rear-ending keeps 85% speed.
- Hold brake at a stop to reverse (R still toggles reverse).
- Tuning constants at the top of `Scripts/base_car.gd`: `WALL_HIT_SPEED_KEPT`, `NITRO_ACCEL_BOOST`, `REAR_END_SPEED_KEPT`, `DRIFT_MIN_SPEED_KMH`.

## AI
- Brakes for corners two waypoints ahead; sees civilian traffic; uses nitro on straights when behind; backs out when stuck.
- Easy / Normal / Hard setting (main menu). No duplicate driver names in a race.

## Camera
- FOV widens with speed and nitro; shake on wall hits and above 200 km/h; Z (change camera) now works.

## HUD
- Position large top-left, lap and time below; speed large bottom-right with gear, RPM bar and 5 nitro bottles.
- Everything pinned to screen corners inside a 24 px margin (works on any aspect ratio).
- New: mini-map, WRONG WAY warning, last-place warning in Elimination, controls card for the first 3 races.

## Menus
- One theme built in code (`ui_theme.gd`): Noto Sans, accent orange, visible keyboard/gamepad focus.
- Main menu: title, left column, master/music/engine volume sliders, AI difficulty.
- Car select: Speed/Acceleration/Handling/Braking bars; full specs behind a "Specs" toggle.
- Results: time and gap to the winner per car; 1.2 s finish moment before the results card.
- Pause menu shows the controls.

## Text, audio and controls
- Noto Sans actually loads now (`noto_sans.tres` had no font data); Noto Sans Arabic added as fallback.
- Leaving Arabic restores each screen's original text alignment.
- All new text translated into the 9 languages.
- Gamepad bindings (Xbox layout) for driving and menus.
- Music and engine on their own audio buses; volume and language no longer overwrite each other's saved settings.

## Repo
- Project folder cleaned (roadmap item 1): builds and web exports moved to `../builds/` and untracked, export paths point there, the three unused `godot_3d_racing-master` copies and 71 unused Noto Sans fonts removed, stray web exports ignored by git.
- Project health check (roadmap item 2): `tools\check_project.ps1` compiles every script, loads every scene and checks every file reference in about 3 seconds; exit code 1 when something is broken.
- Dead content removed (roadmap item 3): 13 cut cars that pointed at a missing engine sound or a missing scene, and 14 unused scenes/scripts (34 files in all). The health check now passes.
- AI starting grid spread out: rows 16 m apart and staggered, so the pack no longer starts nose to tail. Kestrel Speedster moved from Sport Coupe to Sport Racing. Removed an empty font resource, an unused wheel mesh and a stray WhatsApp audio clip.
- New car: Brutus Stormbird (2003 Ford Thunderbird, 3.9 L V8, 280 hp, 0-60 mph 6.6 s, 230 km/h) in Sport Coupe and the American Thunder, V8 Fury, Drop Top Challenge, Under 400 HP and Grand Touring cups.
- New car: Brutus Matador II (2011 Ford Taurus SHO, 3.5 L twin-turbo V6, 365 hp, 4WD, 0-100 5.6 s, 250 km/h) in Sport Coupe, plus the American Thunder, V6 Engines, Four-Wheel Grip, Boost Club, Sleeper Showdown, Businessman Racers and Under 400 HP cups.
- Berkshire Blunt reworked from an XKR coupe into a 2003 S-Type R sedan, and Berkshire Mocha from an S-Type into a 2006 XJ8 (same specs and colours). Files are now `jaguar_s_type_r` and `jaguar_xj8_2006`. The Blunt left Drop Top Challenge and Coupe Clash for Sleeper Showdown; the Stingray Competition prize is now the Brutus Stormbird.
- New cover (`cover_2560x1920.png`, also the game icon): the S-Type R, Taurus SHO and Q45 racing through Abu Dhabi, rendered in-engine. The README now shows it (it pointed at a missing `cover.jpeg`).
- New compact car: the Kaze Typhoon, a 2006 Mazdaspeed 6 (274 hp turbo 4WD, 6-speed manual, 0-100 5.8 s, 240 km/h) with two body kits. Races in Street Tuners, Japanese Cup, Four-Wheel Grip, Boost Club, Sleeper Showdown and Under 400 HP.
- Brutus Dragster reworked from a 2004 Pontiac GTO coupe into a 2007 Buick LaCrosse Super (5.3 L V8, 300 hp, front-wheel drive, 4-speed auto). It is now an urban sedan everywhere (`cars.gd` had it in sport), leaves Coupe Clash and Grand Touring, and joins Businessman Racers, V8 Fury and Sleeper Showdown. Files renamed to `lacrosse_super`.
- Brutus Dragster's body redone as a 2008 Pontiac Grand Prix GXP (twin-port grille, hood vents, pedestal spoiler); it keeps the LaCrosse Super's specs, colours and file names.
- New car: Hoshi Orion, a 2004 Subaru Legacy GT (2.0 L turbo flat-four, 276 hp, 4WD, 5-speed manual, 0-100 5.9 s, 240 km/h) with two body kits.
- New car select class, Everyman Performance Cars: Hoshi Orion, Kaze Typhoon, Zenith Stingray and Brutus Matador. A car picked from this tab races the other Everyman cars; the class is locked in Road Challenge.
- Strandberg Regent (2006 Volvo S80 D5) removed from Executive Cars and the game. New car: Strandberg Courier, a 2007 Volvo S40 D5 manual (2.4 L five-cylinder diesel, 177 hp, 400 Nm, FWD, 6-speed manual, 0-100 8.3 s, 225 km/h) in Everyman Performance Cars, with two body kits; it takes the Regent's place in Diesel Masters, Swedish Cup, Under 400 HP and Boost Club.
- New cars: Brutus Sunstrike, a 2007 Pontiac Solstice GXP (2.0 L turbo, 260 hp, RWD, 5-speed manual, 0-100 5.6 s), and Eisenach Lynx, a 2007 BMW 650i Convertible (E64; 4.8 L V8, 360 hp, RWD, 6-speed manual, 0-100 5.6 s) styled without the kidney grille or roundel, each with two body kits.
- Sports Roadsters class turned on in car select: Brutus Sunstrike, Kestrel Speedster, Brutus Stormbird and Eisenach Lynx. Like Everyman, a car picked from this tab races the other roadsters; it is locked in Road Challenge.
- New cars: Kaze Sprite, a 2004 Mazda MX-5 (1.8 L, 142 hp, RWD, 6-speed manual, 0-100 8.5 s), and Tsubasa Raiden, a 2001 Honda Civic Type R EP3 (2.0 L i-VTEC, 197 hp, FWD, 6-speed manual, 0-100 6.8 s), each with two body kits.
- New car select class, Lightweight Scouts: Kaze Sprite, Tsubasa Raiden and Kestrel Seabird. Class buttons shrunk from 30 to 25 pt so all 12 fit above Back.
- New Sport Coupe car: Kronstadt Vesper, a 2002 Mercedes-Benz CLK500 coupe (C209; 5.0 L V8, 306 hp, RWD, 5-speed automatic, 0-100 5.7 s), with two body kits.
- New cars: Brutus Ambassador, a 1999 Lincoln Continental (4.6 L V8, 275 hp, FWD, 4-speed auto, 0-100 6.6 s, 240 km/h), and Kronstadt Baron, a 2002 Mercedes-Benz S500 W220 (5.0 L V8, 306 hp, RWD, 5-speed auto, 0-100 6.5 s), each with two body kits.
- New car select class, Luxury Boats: Brutus Ambassador, Brutus Miami, Zenith Diplomat and Kronstadt Baron. Class buttons shrunk to 23 pt so all 13 fit above Back.
- Schroder Prince (Passat W8) moved from Urban Performance to Executive Cars; its cups are unchanged.
- New Executive car: Strandberg Jetstream, a 2000 Saab 9-3 Viggen (2.3 L turbo four, 230 hp, FWD, 5-speed manual, 0-100 6.8 s), with two body kits.
- New Urban Performance car: Zenith Panther, a 2006 Infiniti FX45 (4.5 L V8, 315 hp, 4WD, 5-speed auto, 0-100 6.4 s), with two body kits.
- Zenith Panther restyled as a 2010 Infiniti FX37 (S51 body); its stats are unchanged.
- Zenith Panther now has real FX37 specs: 3.7 L V6, 325 hp, 362 Nm, 7-speed auto, 4WD, 1950 kg, 0-100 6.4 s, 233 km/h.
- New Urban Performance car: Berkshire Greyhound, a 2003 MG ZT 260 (4.6 L V8, 256 hp, RWD, 5-speed manual, 0-100 6.2 s), plain-looking saloon with two body kits.
- Club Cup car lists rebuilt from each car's real facts (maker country, year, body, engine, induction, drive, size) and in-game hp and weight, in both cars.gd and club_cups.gd. Kaze Typhoon (a sedan) moved from Compact to Executive Cars in car select, cars.gd and club_cups.gd. Berkshire Sheriff (no scene) removed from three cups so it can't crash a race as an AI pick.
- Strandberg Colosso (2008 Volvo XC90 V8) replaced by Schroder Nomad, a 2005 VW Touareg V10 TDI (5.0 L twin-turbo V10 diesel, 313 hp, 750 Nm, 4WD, 6-speed auto, 0-100 7.8 s), in 4x4 SUVs. Files renamed to vw_touareg. It joins Diesel Masters, Boost Club, German Cup and Japan vs Germany, and leaves V8 Fury and the Swedish Cup.
- Club Cups: the cup info panel sits higher and its eligible car list scrolls, so long lists no longer run off the bottom of the screen.
- Car scenes and model folders renamed after the real cars they represent (e.g. s60r -> volvo_850r, ford_mondeo -> lincoln_ls, mg_zt_260 -> cadillac_seville_sts, gallardo -> lamborghini_gallardo); all paths and the car generator tables updated.
- Brutus Viper renamed Brutus Widowmaker. Existing saves keep the car and its upgrades (the old name is migrated on load).
- Brutus Matador is now a 1993 Ford Taurus SHO instead of a 1997: 3.0 L Yamaha V6, 220 hp, 5-speed manual, 1520 kg, 0-100 6.8 s, 230 km/h. New body (flush wraparound headlamps, no grille, fog-lamp intake), period colours, scene renamed `ford_taurus_sho_1993`. Moved from V8 Fury to V6 Engines.
- Saves that owned or upgraded the Strandberg Colosso now carry it over to the Schroder Nomad that replaced it.
- AI cars start much farther apart: 18 m between cars along the road, alternating lanes, with the player 18 m behind the last one (Normal Race, Elimination, Cop Chase). The grid follows the waypoint path, so it stays on the road on every track.
- Car Select roster redone: every car is in exactly one class. Kaze Typhoon and Zenith Stingray moved to Everyman, Zenith Diplomat and Brutus Miami to Luxury Boats, Brutus Matador to Everyman, Kestrel Seabird to Lightweight Goblins (renamed from Lightweight Scouts), Brutus Stormbird and Kestrel Speedster to Sports Roadsters. Zenith Touring is no longer shown. Class buttons follow the roster order and stat blocks sit with their class.
- New car: Berkshire Falcon (2003 Jaguar XK8 Convertible, 4.2 L V8, 294 hp, 6-speed auto, 1760 kg, 0-100 6.6 s, 250 km/h) in Sports Roadsters, with a new generated body (no oval chrome grille), seven period colours and two body kits. It joins V8 Fury, Berkshire Cup, Drop Top Challenge, Under 400 HP, Gentleman Racers, British Invasion, Grand Touring and England vs Italy. The old block model is gone.
- New car and first French brand: Sochaux Mistral (2006 Peugeot 607 2.7 HDi, twin-turbo V6 diesel, 204 hp, 440 Nm, 6-speed auto, front-wheel drive, 1795 kg) in Executive Cars, with a new generated body (no lion badge or brand grille), seven period colours and two body kits. It joins V6 Engines, Diesel Masters, Boost Club, Under 400 HP and Businessman Racers.
- France is translated in all nine languages (it showed as "france" on the Sochaux Mistral's Country line).
- Races start on lap 1: you start just past the lap line and every opponent starts further ahead (Normal Race, Elimination, Cop Chase, Duel and LAN), so no car crosses the line at the start and the first crossing finishes lap 1. Duel cars also face along their spawn points.
- Traffic no longer spawns among the start grid (it only kept clear of the player's slot, so cars further up could start stuck behind a civilian car).
- Opponents are harder: an AI that leads you now eases off by at most 4% on Normal (was up to 25%) and not at all on Hard; Hard's cornering and nitro settings now actually apply (they were never read); Normal corners 5% faster; and the AI passes traffic more readily (any bend used to count as too close to a corner to overtake, and the lane check counted the car being passed).
- Police drive the road like the racing AI (braking for corners, steering round walls and traffic, recovering when stuck) and only go straight for you when within 45 m with a clear line; before, they aimed through walls whenever they were close.
- Cop Chase is harder: police hits really turn the car, cops attack about twice as often, cars in front stay there and brake in your path (they used to turn round), and they box you in when you slow down. Three cops at the start, heat rises every 25 s, roadblocks from heat 2, and BUSTED takes 6 s pinned under 15 km/h instead of about 14 s under 10.
- New car: Mir Cars Meridian (2008 Lincoln MKZ 3.5 V6, 263 hp, 6-speed auto, front-wheel drive, 1610 kg) in Everyman Performance, with a new generated body (no brand grille), seven period colours and two body kits. It joins V6 Engines, Under 400 HP, American Thunder and Businessman Racers.
- Brutus Mammoth reworked from an F-150-style pickup into a 2006 Trailblazer SS-style sport SUV (6.0 L V8, 395 hp, 0-60 mph 5.7 s, 245 km/h); its files are now `Cars/trailblazer_ss.tscn`/`.gd` and `Models/Cars/trailblazer_ss/`.
- Kronstadt Atrocity reworked from an E55-style sedan into a boxy 2001 ML55 AMG-style SUV (5.4 L V8, 347 hp, 4WD, 0-100 6.3 s, 254 km/h); its files are now `Cars/ml_55.tscn`/`.gd` and `Models/Cars/ml_55/`.
- Club Cups race wins pay $7,000 instead of $4,000, set once in `ClubCups.RACE_WIN_REWARD` for the race, elimination and radar win screens.
- Lighter traffic: up to 40 cars (was 80), one shared car list per tick instead of every car searching the scene, and cars over 160 m from the camera only think every 3rd tick. New York went from 29 to 60 fps on Intel Iris Xe.
- Low-spec defaults on desktop too (from the web build): 20 traffic cars, sun shadows to 90 m, at most 4 physics steps a frame, 2x anisotropic filtering. Glow, soft shadows and 320 kbps music are kept on desktop: they cost under 0.5 ms.
- Folder structure (roadmap item 4): scripts and scenes moved out of the root, `Scenes/` and `Scripts/` into `Autoload/`, `Modes/`, `Race/`, `Cars/`, `UI/`, `Audio/` and `Fonts/`; every path updated.
- UTF-8 `.gitignore` (the old one was UTF-16 and ignored nothing), README with controls, `print()` silenced in release exports.
- Builds and the `.godot/` cache are untracked (publish builds as GitHub Releases).
- Mir Cars Nightwolf is now a 1997 Toyota Land Cruiser 80 4.2 TD (168 hp, 380 Nm, 5-speed manual, 0-100 11.4 s, 190 km/h) with a new body and period colours, replacing the LX470.
- Eisenach Lynx is now a BMW 635d Convertible (3.0 twin-turbo diesel, 286 hp, 580 Nm, 0-100 6.6 s) and Kronstadt Baron a Mercedes S320 CDI W220 (204 hp, 500 Nm, 0-100 7.9 s). Names and bodies are unchanged. All three leave V8 Fury for Diesel Masters and Boost Club, and have the diesel engine sound.
- New car: Kuro Kitsune (1994 Toyota MR2 Turbo SW20, 245 hp, mid-engined, 1270 kg, 0-100 6.0 s) in Lightweight Goblins, with seven colours and two body kits.
- The body kits of the Berkshire Falcon, Sochaux Mistral and Mir Cars Meridian can now be fitted in the garage; the buttons were hidden.
- New joke car: Schroder Smokescreen (1999 Audi A3 1.9 TDI tuned to 250 hp, front-wheel drive, 1210 kg, 0-100 6.6 s) in Everyman Performance, with wild torque steer, front wheelspin and tyre smoke, six colours and two body kits.
- New car: Berkshire Ocelot (2009 Jaguar XF 3.0 V6 Diesel S, 275 hp, 600 Nm, rear-wheel drive, 1820 kg, 0-100 6.4 s) in Sport Coupe, with a new body, seven colours and two body kits.
- Zenith Panther is now a 2012 Infiniti QX56 instead of an FX37: new full-size SUV body and kits, 5.6 L V8, 400 hp, 560 Nm, 4WD, 2650 kg, 0-100 6.2 s, 243 km/h. It moves from the V6 cup to V8 Fury and leaves Under 400 HP.
- Car select shows the real figures for the Zenith Panther (0-100 6.2 s, 243 km/h) and Eisenach Lynx (0-100 6.7 s).
- Schroder Smokescreen is now a 2004 VW Golf Mk5 1.9 TDI (first an Audi A3, then an A4): new hatchback body and kits, 1240 kg; everything else about it is the same.
- Kronstadt Vesper (Mercedes CLK500) is gone. New in Sports Roadsters: Kronstadt Regent (1996 Mercedes-Benz SL 500 R129, 320 hp, 470 Nm, 1835 kg, 0-100 6.5 s). Anyone who owned the Vesper gets the Regent instead.
- 31 saloons, coupes, GTs and the Strandberg Predator are easier to tell apart: each has its own roofline, window shape, trim (chrome or black window frames, side strips, two-tone sills) and, for most GTs, new headlights. Tail lamps no longer spill red onto the shoulders.
- Two new Luxury Boats, each with its own body, six colours and two body kits: Schroder Chancellor (1997 Audi A8 4.2 quattro, 300 hp, 400 Nm, 1750 kg, 0-100 7.3 s) and Strandberg Admiral (2010 Volvo S80 T6 Executive, 304 hp, 440 Nm, 1817 kg, 0-100 6.7 s).
- New in Lightweight Goblins: Eisenach Margay (1988 BMW M3 E30, 200 hp, 240 Nm, rear-wheel drive, 1165 kg, 0-100 6.7 s), with its own boxy body, six colours and two body kits.
- New car class: Sports Wagons, with its own button on car select. Strandberg Predator (Volvo 850R) moves there from Urban Performance. In Road Challenge it unlocks together with Urban Performance.
- Five new Sports Wagons, each with its own body, six colours and two body kits: Strandberg Slipstream (2006 Saab 9-5 Aero SportCombi, 260 hp, 350 Nm, 1655 kg, 0-100 7.2 s); Brutus Picador (2004 Ford Mondeo ST220 Estate, 226 hp, 280 Nm, 1540 kg, 0-100 7.7 s); Schroder Blitz (1999 Audi S4 Avant (B5), 265 hp, 400 Nm, 1540 kg, 0-100 5.7 s); Eisenach Caracal (2004 BMW 530d Touring (E61), 218 hp, 500 Nm, 1760 kg, 0-100 7.4 s); Kronstadt Viscount (2004 Mercedes-Benz E 500 Estate (S211), 306 hp, 460 Nm, 1790 kg, 0-100 6.5 s).
- Diesel cars belch black soot when floored, pulling away and after gear changes.
- Strandberg Courier (Volvo S40 D5) moved from Everyman Performance to Compact, and into Street Tuners.

## Known, from the original
- AI cars spend a lot of time stuck against walls on some tracks (the original AI does too; the new version is somewhat better). Worth a dedicated pass.

## Needs a decision
- All 67 car scripts override `_ready()` without `super._ready()`, so the stability/oversteer/layout/engine tables in `base_car.gd` never apply. Left as is: turning them on changes how every car drives.
- SUVs brake later now that braking doesn't scale with mass; tune `brake_strength` per car if needed.

## Not done (needs art or scene work)
New in-engine cover, per-city colour grade and landmarks, sponsor branding on barriers, 3D car behind the main menu, moving scripts into folders.

## Career: 56 championships with fixed races, and new menus
- 18 new championships (56 in all, 223 races). Every race has a fixed mode and track; they are listed in `EVENTS` in `Autoload/club_cups.gd`.
- Four classes: Beginner, Amateur, Professional, World. Any championship in an open class can be entered; winning 8 opens the next class. Existing progress carries over.
- Fixed: the career stopped after Grand Touring (Transatlantic had no button); winning a championship with its Radar Race paid nothing; a finished championship paid its prize again on every win; prize cars couldn't be upgraded; resetting progress left championships marked as won.
- Radar Race target for Track Cars is 280 km/h (300 was out of reach for four of them).
- Every screen shares one look (`UI/menu_kit.gd`): career, championships, mode, track (with maps), car select, garage, upgrades, language, LAN, results, pause and race HUD. Cars fill the preview in car select. Radar Race uses the normal results card.

## New class: Body-on-Frame Brutes
- Three new cars, each with its own body, six colours and two body kits: Brutus Kudu (1995 Chevrolet Impala SS, 5.7 L V8, 260 hp, 0-100 7.3 s), Mir Cars Pillager (2003 Mercury Marauder, 4.6 L V8, 302 hp, 0-100 7.8 s, limited to 188 km/h) and Brutus Haymaker (2004 Ford F-150 5.4 SuperCrew, 300 hp, four-wheel drive, 0-100 9.4 s, limited to 177 km/h).
- Brutus Mammoth, Kronstadt Atrocity and Zenith Panther moved there from Urban Performance Cars, and no longer enter that championship.
- New Amateur championship for the class, Brute Force; its prize car is the Brutus Kudu. The new cars also race in the other championships they fit.
- The car generator can build an open pickup bed (`bed_depth`).

## Urban Performance, Sport Coupe and Sports Roadsters redone
- Six cars in each class. Urban Performance: Berkshire Greyhound, Berkshire Ocelot, Zenith Centerback, Berkshire Blunt, Brutus Matador II, Brutus Dragster. Sport Coupe: Zenith Horizon, Kuro Serenity, Schroder Touring, Schroder Comet, Kronstadt Bogeyman, Eisenach Lynx. Sports Roadsters: Brutus Sunstrike, Kestrel Speedster, Brutus Roadstar, Kronstadt Regent, Brutus Fighter, Berkshire Falcon.
- Three new cars, each with its own body, six colours and two body kits: Schroder Touring (1993 Porsche 928 GTS, 5.4 L V8, 345 hp, 0-100 5.7 s), Kronstadt Bogeyman (2001 Mercedes CLK55 AMG, 5.4 L V8, 342 hp, 0-100 5.4 s) and Brutus Fighter (2004 Cadillac XLR, 4.6 L V8, 320 hp, 0-100 6.1 s).
- Eisenach Lynx has a new body: a 2007 BMW 635d Coupe (was the convertible, so it leaves the Drop Top Challenge). Zenith Centerback takes 2003 Infiniti M45 figures and keeps its Q45 body; its scene is now `infiniti_m45_2003.tscn`. Brutus Dragster uses 2005 Pontiac Grand Prix GXP figures.
- Brutus Stormbird is now Brutus Roadstar; owned cars and upgrades carry over.
- Championship car lists follow the new classes, and the Sport Coupe Masters prize is the Kronstadt Bogeyman.
- Kuro Serenity's figures in the car select table were a copy of the Kestrel Speedster's; they now match the car.

## AI and traffic
- AI racers see slower traffic about 3.5 seconds ahead along the road (it was 45 m in front of the nose), pick the part of the road with a clear gap early, and brake only when there is none. In test races they hit traffic about half as often per km, and about 70% less often at speed.
- Opponents start much farther apart in Normal Race and Elimination: 75 m between them and 130 m from you to the nearest (both were 18 m), so the leader starts 580 m ahead. Duel opponents start 130 m ahead. The first Elimination knockout comes after 60 s and the rest every 25 s (all were 20 s), so you have time to catch someone.
- Catching up takes a while, in Normal Race and Duel: each opponent gives up its starting lead slowly, the nearest about half a lap in and the leader only near the end, and speeds up if you close in faster (sooner on Easy). A Duel opponent also pushes twice as hard and fights to get back past you.
- Opponents fight back. One you are about to pass speeds up (up to 35% more acceleration, 10% more top speed, faster cornering); each gives way at its own point in the race, the leader only near the end. Ones you have passed chase you down. Easy softens both, Hard sharpens them.
- The field stays strung out around you: the nearest opponent ahead eases off beyond 160 m, each one further up 75 m later (up to 50% on Easy, 42% on Normal, 28% on Hard), so there is always someone to catch and the leaders don't vanish.
- An AI racer that hits a civilian car knocks it aside and drives on with 70% (Easy), 80% (Normal) or 88% (Hard) of its speed, less lost in a glancing hit. It used to stop dead behind the car and hand the player the place.
- AI racers drive round a racer that has stopped in front of them instead of queueing behind it.

## Heavy cars bully light ones
- Car-to-car hits are split by weight, tilted toward the heavier car: a car twice as heavy gives the other about 80% of the hit. Light cars get shoved aside and turned; heavy cars barely notice and keep their speed. Cars of similar weight trade evenly.
- The shove now lasts (it was wiped out within a few frames), and hitting another car no longer throws a light car backwards or stops the hitter dead.
- The Weight Reduction upgrade makes a car easier to push around.
- Cars from about 1,550 kg shove civilian traffic aside instead of stopping dead, for you and the police too; at 2,400 kg and up a square hit costs only about 10% of your speed. Lighter cars are still stopped by it.

## Two new cars, and a new Haymaker
- Haechi Exodus (2010 Hyundai Genesis Coupe 3.8, V6, 306 hp, 0-100 5.9 s, 240 km/h) in Sport Coupe, and Kuro Zephyr (2007 Lexus IS350, V6, 306 hp, 0-100 5.6 s, 250 km/h) in Urban Performance, replacing the unused IS250 of that name. Each has its own body, six colours and two body kits.
- Zenith Panther (the QX56) is gone; owners get the Brutus Haymaker, with their upgrades. The Haymaker is the new 500 Club prize.
- "South Korea", the Haechi's country in car select, is translated in every language.
- The new cars have their own grilles and lamps instead of the makers' (no slotted, spindle or trapezoid grille, no badges).
- Brutus Haymaker is now a 2003 Dodge Ram SRT-10 Quad Cab instead of a Ford F-150: new body, 8.3 L V10, 500 hp, 712 Nm, rear-wheel drive, 2548 kg, 0-100 5.6 s, 237 km/h, six new colours, $95,000. It leaves the Four-Wheel Grip, V8 Fury and Under 400 HP championships.

## New track: London
- London, 3.7 km: along the river embankment, through the city, over a bridge with two towers the road drives through, back past the big wheel and over a second bridge by the clock tower. It has its own domed cathedral, column square, lit screens, brick terraces, parked red buses, taxis and phone boxes, under a grey evening sky.
- It is in Select Track with its own map outline and traffic, and hosts the Normal Race of British Invasion, Berkshire Cup and England vs Italy.
- The river is a real cut in the ground with stone banks. The track generator can now build rivers and bridges, and connects the lap line itself (it used to need doing by hand in the editor).

## Local police cars
- Cop Chase now sends the local police car after you: Lada 2107 in Chernobyl, Mitsubishi Lancer in Bogota, Crown Victoria in Abu Dhabi, Caprice 9C1 in Miami and Las Vegas, Impala SS 3.8 in New York, Peugeot 406 in Paris, Skoda Octavia in Split, Volvo S60 T5 in London. USA Speedway keeps the Caprice.
- All eight are new models with their own weight and speed. The badges, faces and liveries are our own, not any maker's or police force's. The old block-built Caprice is gone.
- One script (`Cars/police_car.gd`) runs them all, each car scene holds its numbers, and `TRACK_COPS` in `Modes/cop_chase_manager.gd` picks the car for each track.

## New SUV in Urban, and the XF moves to Executive
- New car: Strandberg Persian (2007 Volvo XC90 V8, 4.4 L, 315 hp, 440 Nm, four-wheel drive, 2180 kg, 0-100 6.5 s, 250 km/h) in Urban Performance, with its own body, seven colours and two body kits. It can enter the Swedish, V8, four-wheel drive, under 400 hp, Millennium and Urban Performance cups.
- Berkshire Ocelot is now the normal Jaguar XF 3.0d (240 hp, 500 Nm, 0-100 7.1 s, 240 km/h; 76,000 to buy) and moved from Urban Performance to Executive Cars. It no longer enters the Urban Performance cup.

## Grand Prix GXP out, Cayenne S in
- Brutus Dragster (Pontiac Grand Prix GXP) removed. Schroder Habanero (2006 Porsche Cayenne S, 4.5 L V8, 340 hp, 420 Nm, four-wheel drive, 2245 kg, 0-100 6.9 s, 253 km/h) takes its place in Urban Performance, with its own body, eight colours and two body kits.
- Anyone who owned the Dragster now owns the Habanero, with the same upgrades. It is also the new Drop Top Challenge prize.
- Cups: it joins the four-wheel drive, German, Japan vs Germany and Millennium cups, and leaves American Thunder, FWD Frenzy and the Brutus cup.

## Roster redo
- New car: Berkshire Mark E (2008 Jaguar XKR, 4.2 L supercharged V8, 420 hp, 560 Nm, 0-100 5.0 s, 280 km/h) in Sport Racing, with its own body, eight colours and two body kits.
- Berkshire Blunt is now a 2005 S-Type 2.7d Executive (207 hp, 435 Nm, 0-100 8.0 s, 235 km/h; 60,000 to buy) in Executive Cars. Berkshire Siamese is now an X-Type 3.0 (231 hp, 0-100 6.9 s, 240 km/h, four-wheel drive; 52,000 to buy) in Everyman Performance.
- Moved: Schroder Rally to Everyman Performance, Strandberg Jetstream to Compact, Berkshire Mocha to Luxury Boats, Schroder Chancellor to Executive, Mir Cars Goblin to Urban Performance.
- Mir Cars Meridian (Lincoln MKZ) no longer appears in Car Select, races or cups. Its files are still in the project.
- Zenith Centerback takes 2006 M45 figures (335 hp, 1790 kg, same body), Eisenach Caracal the 2006 530d's 231 hp, and Kronstadt Baron the 2001 S320 CDI's 197 hp and 470 Nm.
- Cups follow the new classes and engines. New prizes: Berkshire Blunt for the Japanese Cup and Mir Cars Goblin for the Mir Cars Cup.
- Zenith Stingray and Hoshi Orion moved from Everyman Performance to Executive Cars. Berkshire Ocelot (Jaguar XF 3.0d) no longer appears in Car Select, races or cups, like the Lincoln MKZ; its files are still in the project. The Millennium Cup prize is now the Kuro Zephyr.

## Bartoli Serpent and the final roster
- New car: Bartoli Serpent (2006 Alfa Romeo GT 3.2, 3.2 L V6, 240 hp, 300 Nm, front-wheel drive, 0-100 6.7 s, 243 km/h; 64,000 to buy) in Urban Performance, with its own body, eight colours and two body kits.
- Zenith Centerback is now a 2006 M35 (3.5 L V6, 280 hp, 0-100 6.4 s, 246 km/h; 72,000 to buy, was 104,000) in Executive Cars, with the same body. It leaves the V8 and Urban Performance cups and joins the V6 cup.
- Schroder Chancellor moved back to Luxury Boats.

## New cover
- New cover image (`cover_2560x1920.png`, also the game icon and the README picture): a cream yellow Volvo 850R, a red Ram SRT-10 and a silver Lincoln LS racing through New York at dusk, rendered in-engine.

## The S-Type R is back
- Berkshire Blunt is the S-Type R again (4.2 L supercharged V8, 406 hp, 0-100 5.3 s, 250 km/h; 155,000 to buy), with its original body, sound and handling, and it is back in Urban Performance. It rejoins the V8 and Transatlantic cups and leaves the diesel, V6 and under 400 hp cups.
- The Japanese Cup prize is now the Sochaux Mistral, a diesel that can enter the Diesel Masters cup it leads to.
- The S-Type R joins the 850R, Ram SRT-10 and Lincoln LS on the cover.
- Mir Cars Goblin (Lincoln LS) moved from Urban Performance to Executive Cars.

## Berkshire Mocha becomes a diesel
- Berkshire Mocha is now an XJ6 2.7 diesel (2.7 L twin-turbo V6, 207 hp, 435 Nm, 0-100 8.2 s, 225 km/h; 62,000 to buy, was 80,000) with diesel sound and soot. Same body, still in Luxury Boats. It joins the Diesel Masters, V6 and Boost cups and leaves the V8 and Sleeper Showdown cups.

## Racing speeds
- Top speed is now something you earn. Power fades as a car nears its top speed, so most of a lap is spent at about 120-145 mph in a 155 mph car, and the last few mph need a very long clear straight.
- Corners cost speed. Tyres only hold so much: ask for more and the car runs wide and slows down, drifting included. Heavy, slow-steering cars hold less. The same rules apply to rivals and police, and rivals now brake later for corners.
- Police lose most of their built-in top speed bonus (now 0-12%, was 8-24%), because the power fade already favours faster cars.
- Lower top speeds: Zenith Diplomat 240 km/h, Brutus Ambassador 225, Berkshire Siamese 235, Berkshire Mocha 225, Kronstadt Baron 230, Strandberg Courier 218, Schroder Smokescreen 230, Sochaux Mistral 230, Eisenach Caracal 240, Schroder Chancellor 250, Strandberg Admiral 250 (and 288 hp).
- Sporty SUVs rebalanced: Schroder Habanero 6.8 s and 242 km/h, Strandberg Persian 6.9 s and 235, Kronstadt Atrocity 6.6 s and 238 (now 92,000, was 145,000), Brutus Mammoth 6.3 s and 230, Schroder Nomad 8.0 s and 216.

## Mid-range punch
- Three new torque characters: big turbo (lag, then a huge surge in every gear: Strandberg Predator, Schroder Rally, Kuro Kitsune, Kaze Typhoon), big block (Brutus Widowmaker, Mir Cars Hutch, Brutus Haymaker, Brutus Thunderbolt) and diesel punch (one wave of torque from about 60 to 150 km/h: Schroder Habanero, Schroder Nomad, Schroder Smokescreen, Eisenach Caracal, Eisenach Lynx).
- Schroder Habanero is now a 2009 Cayenne 3.0 diesel (V6, 240 hp, 550 Nm, 0-100 8.3 s, 220 km/h; 78,000 to buy, was 95,000) with diesel sound and soot. Same body, still in Urban Performance. It joins the Diesel Masters, V6 and Boost cups and leaves the V8 cup.

## Berkshire Burmese, and the Jetstream moves up
- New car: Berkshire Burmese (2010 Jaguar XJ 5.0, 5.0 L V8, 385 hp, 515 Nm, rear-wheel drive, 0-100 5.7 s, 250 km/h; 110,000 to buy) in Executive Cars, with its own body, eight colours and two body kits.
- Strandberg Jetstream (9-3 Viggen) moved from Compact Cars to Urban Performance, and from the Street Tuners cup to the Urban Performance cup.
- AI cars no longer jam the tight bend early in Split: they used to aim at the next waypoint through the inside wall and wedge on its corner; now they go round first. Racers also nudge past a stopped commuter, commuters in different lanes no longer stop for each other in bends, and every car goes straight into first gear after a hard stop.
- Removed the opponent difficulty setting from the main menu. Opponents always race at the old Normal level.

## Four-Door Sports Cars and the final roster
- New Car Select class, Four-Door Sports Cars: Berkshire Greyhound, Brutus Matador II, Mir Cars Goblin, Berkshire Blunt, Zenith Centerback and Berkshire Carbonblower. It has its own Amateur championship, the Four-Door Derby, and opens together with Urban in Road Challenge.
- New cars, each with its own body, seven colours and two body kits: Kronstadt Kompressor (1997 Mercedes C230 Kompressor, 193 hp, rear-wheel drive, 0-100 7.3 s, 239 km/h; 34,000) in Everyman Performance, Brutus Captain (2004 Lincoln Aviator, 4.6 V8, 302 hp, four-wheel drive, 6.8 s, 225 km/h; 58,000) in Urban Performance, and Eisenach Formula (2006 BMW M5, 5.0 V10, 507 hp, rear-wheel drive, 4.7 s, 305 km/h; 186,000) in Sport Racing.
- Berkshire Carbonblower (2008 Jaguar XF 2.7 diesel, 205 hp, 7.9 s, 238 km/h; 58,000) replaces the hidden Berkshire Ocelot, with the same body. Its scene and model folder are now named `jaguar_xf_27d`.
- Berkshire Siamese is now an X-Type Estate 3.0 with a new body and two body kits (7.1 s, 231 km/h), in Sports Wagons. Strandberg Admiral is now a 2004 S80 2.5T with a new body (210 hp, front-wheel drive, 7.6 s, 235 km/h; 46,000, was 82,000), in Executive Cars.
- Kuro Vault moved to Luxury Boats.
- Berkshire Mocha, Schroder Chancellor, Brutus Picador, Eisenach Caracal and Berkshire Mark E no longer appear in Car Select, races or cups; their files are still in the project. The Executive Express prize is now the Berkshire Siamese.

## Car details and proportions
- Every car now has door handles, door, bonnet and boot shut lines, a fuel flap, mirror glass and (closed cars) wipers.
- Four-door cars: the cabin sits further forward and the middle pillar is half way along the doors, so the rear doors are full size.
- Angular headlights now carry on round the corner onto the wings; round lamps stay on the nose.
- Berkshire Carbon has a new, modern body: slim swept lamps, low wide intake, vents behind the front wheels, slim tail lamps and a roof aerial.
- All seven wagons are lower and sleeker: the roof is about 8% down and falls towards the back, the windscreen and tailgate lean more, and the roof rails are slim.
- Brutus Widowmaker: both body kits are now plain club-racer parts (front bumper, side skirts, diffuser and rear wing; kit 2 adds grille slats, a front splitter and a light side panel) instead of the bonnet scoop, twin stripes and ducktail.
- The generator does all of this for new cars too (`features.details`, `_wrap_lamps` and `_four_door_stance` in `tools/car_generator`).

## Roster update: Workhorse, Bodybuilder and a G35
- New cars, each with its own body, seven colours and two body kits: Kuro Workhorse (2006 Toyota Tacoma Double Cab, supercharged 4.0 V6, 304 hp, four-wheel drive, 0-100 6.9 s, 200 km/h; 52,000) in Body-on-Frame Brutes, and Brutus Bodybuilder (2003 Buick Regal GS, supercharged 3.8 V6, 240 hp, front-wheel drive, 6.9 s, 215 km/h; 40,000) in Executive Cars.
- Zenith Centerback is now a 2006 G35 with a new body (298 hp, 1585 kg, 6-speed, 6.0 s, 250 km/h; was the M35).
- Zenith Stingray is now a 2002 Maxima SE with a new body, and moves from Executive to Everyman Performance. It drives the same, costs 58,000 (was 150,000), and Car Select shows the figures it really has (265 hp, 5.9 s, 253 km/h).
- Berkshire Carbonblower is now called Berkshire Carbon; saves are carried over.
- Schroder Smokescreen no longer appears in Car Select, races or cups; its files are still in the project. The FWD Frenzy prize is now the Brutus Bodybuilder.

## Car Select: compare cars
- New Compare Cars button (Car Select, Garage and Dealership): a table with speed, acceleration, handling, braking and an overall score for every car in the class, or for all cars on offer. The best value in each column is gold; pick a column to sort by it, or a car to show it. Upgrades count in the Garage. Files: `UI/car_compare.gd`, and the COMPARE part of `UI/car_select.gd`.
- Cars now turn on their own middle. They used to swing to one side and slide under the arrows. The preview is bigger, the bottom buttons line up, and the empty part of each stat bar is visible.

## New soundtrack
- Eight new original songs made in code: "Four on the Grid" in the menus, and "Hot Tarmac", "Mango Boulevard", "Kick the Kerb", "Rattle the Block", "Steel Overpass", "Scrapyard Carnival" and "Neon Claws" in races. They are after the mood and sound of a 2004 handheld racer (dark, bassy, nearly mono); no melodies, riffs or samples are taken from other games.
- Each song is built on its own two-bar hook: a rhythm the whole band plays together, with a gap that something answers.
- The pause menu lists all seven race songs; picking one plays it at once and is remembered. New Shuffle button (in all nine languages) goes back to a random song each race. A saved song that no longer exists falls back to shuffle.
- Every song loops without a gap, has the same loudness (-14 LUFS) and doesn't clip. The files are OGG, used by desktop and web builds alike.
- The 13 old MP3s and their web copies (`Audio/MusicWeb`) are gone, 123 MB in all, along with their export filters.
- "Neon Claws" is rewritten: the melody, bass and stabs were in clashing keys. It keeps its tempo and prowling rhythm, now in F# minor with real chord changes, a cleaner bass and fewer parts at once.
- To change or re-render them: `tools/music_generator` (`songs.py` has the notes, `synth.py` the instruments).

## Realistic drifting, and a horn
- The drift button now really slides the car. Before, no car reached more than 3 degrees and it mostly added speed. Rear-wheel drive slides 22-28 degrees and needs the throttle to hold it, four-wheel drive about 15, front-wheel drive about 9 (more if you lift off or brake). Steering sets the angle, opposite lock catches it or swings it the other way, and letting go straightens the car in about 0.4 s.
- Sliding costs speed, so a drift is no longer a free boost. Top speed, 0-100 and the AI's driving code are unchanged.
- Drifts score points with a multiplier up to x5 (touching a wall loses them), and only a real slide charges nitro. The chase camera shows the slide and the rear tyres smoke.
- One number, `DRIFT_AMOUNT` in `Cars/base_car.gd`, makes every car slide more or less.
- Horn: H, X on a gamepad, or the touch button; heavier cars sound deeper. It follows the engine volume. Files: `Cars/horn.gd`, `project.godot` (input action), and the controls card in all nine languages.

## New car roster: 45 cars in 9 classes
- Classes, in order: 4x4 SUV, Classic, Compact, Executive, Urban Performance, Sport Coupe, Sport Racing, Supercars, Track Cars. Car Select, Garage, Dealership and Compare all follow it.
- Seven new bodies, with six colours each: Berkshire Classico (1973 E-Type V12), Schroder Compaque (1999 Audi S3), Mir Cars Sunstrike (2006 Pontiac GTO), Kronstadt Pillager (2004 CLS55 AMG), Brutus Swinger (2001 Camaro Z28), Brutus Supreme (2004 SVT Cobra), Kronstadt LeMans (1997 CLK GTR). All but the LeMans have two body kits.
- Renamed, same body: Schroder Nomad is Schroder Adventurer, Strandberg Persian is Strandberg Haymaker, Strandberg Jetstream is Strandberg Fastback, Strandberg Predator is Strandberg Brick, Schroder Smokescreen is Schroder Compaque Turbodiesel, Mir Cars Goblin is Brutus Hustler, Zenith Stingray is Zenith Centerback, the old Zenith Centerback is Zenith Trumpet, Brutus Matador II is Brutus Pillager, Berkshire Falcon is Berkshire Panther, Brutus Venom is Brutus R-1Z, Berkshire V12-S is Berkshire L6-S.
- New figures for the real-life variant, same body: R-1Z (2009 Corvette ZR1, 638 hp), L6-S (1998 DB7, supercharged six), Brick (250 hp), Compaque Turbodiesel (150 hp), Trumpet, Hustler, Panther. Stats cards corrected for the Hutch, Speedster, Cruiser and Battleaxe.
- Every championship was refilled from the new roster and every car except the starter is a prize once; the other championships pay cash only. The Stingray Competition is now the Centerback Competition. The Sport Racing radar target is 230 km/h (was 250).
- Old saves are converted once: renamed cars keep their upgrades and body kit, a Brutus Sunstrike becomes the Mir Cars Sunstrike, and cars that left the roster are paid out at their sale price. The old files are kept next to the save as `*.old_roster`.
- The scenes, scripts and models of the cars that left are deleted, with their rows in every table, the generator's entries and the unused class names. Only the save conversion still lists their names. That also clears the project check's 8 old failures (`audi_a4_tdi`, `bmw_635d_cab`).

## Steering like a car, drifting like an arcade racer
- The player's steering is new. The car follows its front wheels instead of turning on the spot: it needs to roll to turn, backs up the right way round, and the tail tracks behind the nose. The tyres slip a few degrees in a corner, more on the brakes or under power with rear-wheel drive.
- The front wheels visibly turn. The body leans with cornering force (5 degrees at most) instead of 12 degrees whenever the wheel was turned. Full lock at speed no longer throws away as much speed, and nitro no longer halves the steering.
- Drifting is part of the same model, so there is no jerk going in or out. Steer and tap the button, then hold the slide with steering and throttle; straighten up or lift off to end it. Bigger angles than before (about 30 degrees rear-wheel drive, 22 four-wheel drive, 14 front-wheel drive), it keeps its speed much better, and it still can't spin.
- Tuning: the `STEER_`, `TYRE_` and `DRIFT_` numbers in `Cars/base_car.gd`. The AI cars drive exactly as before.

## Hands on the wheel, a mechanical gearbox, visible damage
- I sits you inside and back out again (right stick click on a gamepad, IN on touch). Z only switches chase and windshield now.
- Two hands hold the steering wheel and turn with it. Every dial moves: speed, revs, fuel, temperature, oil and volts; the LeMans has a live screen with shift lights.
- The cabin view has its own calm head movement: nitro presses you back into the seat instead of shaking the view, and hits give a short jolt. Tuning: the `HEAD_` numbers in `Cars/camera.gd`.
- Cars with a manual have a real gear lever: with the mechanical gearbox the hand reaches over and moves it through the gate at every change. In automatic both hands stay on the wheel. Automatics and paddle-shift cars have none to move.
- Mechanical gearbox: K changes up, N down (D-pad up and down). The first press takes over for that race; the pause menu makes it the standard, and the gear reads M1, M2 and so on. Hold a gear too long and the engine hits the limiter; too high a gear pulls badly; a change down that would over-rev is refused. Changed well it is about as quick as the automatic, with the same top speed. AI cars are unchanged.
- Every cabin has as many seats as the real car, two to seven, and is closer to it in colours, trim and layout. The Berkshire Blunt has walnut across the dash and doors, cream leather, a wood and leather wheel, an arched centre stack and a stepped selector. Still no badges.
- Hits leave marks: scratches and bare patches where the car was struck, bigger for harder hits, and up to three cracks in the windshield. Rubbing along a wall only wears the paint. It changes nothing about how the car drives, and a new race starts clean. Files: `Cars/damage.gd`, `Cars/scuffs.gdshader`, `Cars/cracks.gdshader`.

## Interior view, a cabin for all 45 cars, firmer drifting
- The camera button (Z) now goes chase, windshield, interior. The interior view shows the whole dash from door to door; the steering wheel turns and the rev counter and speedometer move. The rear-view button looks out of the back.
- Every car has its own cabin, built inside its own body: dash shape, dials, vents, materials, gear lever, seats and driving side follow the kind of car it is. No badges, and no maker's signature dash shapes. They come from the table in `tools/car_generator/interiors.py`; only the car you drive loads one.
- Drifting is less floaty: the tail steps out and comes back about twice as fast, the car holds a tighter line, and it grips sooner when you let go. The slide angles are the same. Tuning: the `DRIFT_` numbers in `Cars/base_car.gd`.
- Brutus Supreme: one tail lamp a side instead of three bars.

## New traffic: 49 models, five or six per track
- Every track has its own traffic: airport vans and big saloons in Bogota, a Volga and a 2107 in Chernobyl, yellow Crown Victorias in New York, small hatchbacks in Paris, stock cars on the USA Speedway, and so on. Miami, Paris and the Speedway had no list before and only got grey Camrys. The lists are `track_traffic` in `Race/main.gd`.
- The bodies are made by the same generator as the player cars and replace the 13 cars built from boxes. Each model comes in several colours, picked at random, and the wheels turn. The Cadillac DeVille (Las Vegas and Miami) and the Jaguar X-Type (Las Vegas and London) are shared.
- How traffic drives is unchanged. Its collision box is now centred on the car and as long as the car (it was the same short box for all, sitting too far back).
- To change or add one: `tools/car_generator/traffic_specs.py`, then run `traffic.py`. Scenes are in `Cars/Traffic`, meshes in `Models/Traffic`.

## Ramp trucks and things to smash
- Car transporters with their ramp down drive round every track with the race (two to five each), at about 36 km/h and slower in bends. Catch one up, drive up it and you jump, further the faster you go: about 35 m at 180 km/h. In the air there is no throttle or brake and only a little steering, and invisible walls keep you over the road. There are none in Radar Race.
- The trucks brake for cars in front of them, traffic leaves them their lane and AI racers go round them. In LAN the host says where they are. The lap line counts cars that fly over it.
- Breakable obstacles along the edges of the road: barriers, turn signs and car park barriers (red and white arms that snap off) in Bogota, road blocks, crates and Russian "Entry is forbidden" signs in Chernobyl, stop signs and crates in Abu Dhabi, cafe tables, chairs and stalls in Split, crates and stalls in New York and London, beach chairs, parasols and turn signs in Miami, tyre stacks and pit stands at the speedway. Las Vegas and Paris have only the trucks.
- Hitting one costs a little speed (less in a heavy car), scuffs the paint and never breaks the windshield. You can jump over them. AI cars, police and traffic smash them too.
- The layout is the same every race, so LAN players see the same one (`Race/obstacles.gd`, models in `Race/prop_models.gd`).

## Engine sounds that match the real cars
- Each car has its own engine sound. Before, every petrol car played one recording and every diesel another, only faster or slower, and the game treated every engine as the same V8.
- Each engine fires the way the real one does: its own firing order, the crank angle between firings, and which cylinders share a bank and exhaust. Cross-plane V8s gallop, the boxer thuds in pairs, the five-cylinder warbles, the big V10 is uneven and the V12s sing. Cars with the same layout differ in firing order, size, exhaust and tone.
- The tone comes from the game's original recordings. Played as they were they sounded like a hair dryer (nearly all rushing air, hardly any beat), so each firing is now a separate hit and the air only comes with it. Diesels also knock, turbos have a faint whistle and superchargers whine.
- The sound follows the real revs, is muffled with your foot off, and eases off for a moment in a gear change. The eight police cars have their own engines too.
- In a browser the loops are played by the browser itself (`Cars/engine_web.gd`); Godot left a gap each time a sound repeated there. Other LAN players' cars now rev with their speed.
- To change one: edit `tools/engine_sounds/engines.py`, run `py refine.py <work folder> <project folder>` (needs numpy, scipy and soundfile), then `build.gd` in Godot (the command is at the top of the file). The original recordings are in `tools/engine_sounds/recordings`. Code: `Cars/engine_audio.gd`.

## Two new saloons
- Berkshire Blunt II (2010 Jaguar XFR: 5.0 L supercharged V8, 503 hp, six-speed automatic, 0-100 4.9 s) replaces the Kronstadt Pillager (CLS55), and Kronstadt Suits (2004 Mercedes E55 AMG: 5.4 L supercharged V8, 469 hp, five-speed automatic, 0-100 4.7 s) replaces the Brutus Supreme (SVT Cobra). Both are in Sport Racing, each with its own body, cabin, engine sound, six colours and two body kits.
- The Blunt II races in the British cups, and the Suits takes over the Pillager's German ones. American Thunder and Under 400 HP have one car fewer. The cups that gave the old cars as a prize now give the new ones.
- Anyone who owned a Pillager or a Supreme gets the car that replaced it, upgrades included.

## An open targa
- Schroder Skylight (1997 Porsche 911 Carrera Targa: 3.6 L flat-six behind the rear wheels, 285 hp, six-speed manual, 0-100 5.5 s, 267 km/h) replaces the Berkshire Panther (XK8). Only the figures and the sound are the real car's: the body is a generic targa sports coupe of our own.
- The roof panel is off and the side windows are down, so you see the driver and the front seats. Behind the roll hoop two rear seats sit under a fixed roof. The cabin view is open above too.
- It races in the German cups, Nineties Heroes and Drop Top Challenge instead of the British cups. Anyone who owned a Panther gets it, upgrades included.
- To give another car an open targa top, set `targa`, `cockpit`, `bed` and `seat_drop` in `tools/car_generator/specs.py`.

## The game has its own web page
- https://km2000-a11y.github.io/Urban-Drive-Refresh/ plays the latest version in the browser. GitHub builds and publishes it a few minutes after every push to `master` (`.github/workflows/website.yml`), so no build goes in the repo.

## Everyman Performance Cars, and five new cars
- New class between Executive Cars and Urban Performance: Schroder 4Terrain, Zenith Centerback (moved from Executive Cars), Brutus Haymaker and Sochaux Mistral. In Road Challenge, three wins there open Urban Performance; saves that already had Urban Performance open get the new class too. That makes 49 cars in 10 classes.
- Strandberg Aero (2003 Saab 9-5 Aero: 2.3 L turbo four, 250 hp, front-wheel drive, 0-100 6.9 s, 250 km/h) joins Executive Cars.
- Schroder 4Terrain (2003 VW Passat 2.5 TDI V6: 180 hp, four-wheel drive, 0-100 8.5 s, 227 km/h) and Sochaux Mistral (2005 Peugeot 607 2.7 HDi: twin-turbo V6 diesel, 204 hp, 0-100 8.1 s, 234 km/h) are the diesels of the new class.
- Brutus Haymaker is now a 2003 Chevrolet Silverado SS (6.0 L V8, 345 hp, four-wheel drive, 0-100 6.2 s, 233 km/h) instead of the Dodge Ram, which is gone. Anyone who owned the Haymaker keeps it, upgrades included. It no longer enters Urban Performance or the 500 Club.
- Brutus Coupe (2003 Ford Mustang GT: 4.6 L V8, 260 hp, rear-wheel drive, 0-100 5.9 s, 232 km/h) takes the Ram's place in Urban Performance.
- Each new car has its own body, cabin, engine sound, paints and two body kits, races in the cups it fits and is a prize once. The faces are our own: no badges or makers' grilles.
- Schroder Skylight is renamed Schroder Comet; owners keep it.

## The car decides the gearbox
- No more automatic or mechanical choice in the pause menu. Every car has its own gearbox: 18 are automatic and shift by themselves, 31 are manual and only change gear with K and N (D-pad up and down, + and - on touch). K and N do nothing in an automatic. The old saved choice is ignored.
- Car select, garage and dealership show it under Transmission with the number of gears, such as "Gearbox: 4-speed auto" or "Gearbox: 6-speed manual".
- In a manual, "Gear up K" appears when you sit on the limiter, and the controls list shows the gear keys. AI cars still shift by themselves.
- Zenith Trumpet and Strandberg Brick were already set up as manuals, so their cabins now have a gear lever. Bartoli Track Cruiser and Kronstadt LeMans are paddle-shift: manual, hands on the wheel.
- To change a car, set `gearbox = "Automatic"` or `"Manual"` in its script in `Cars/`; for the lever, set `shift` in `tools/car_generator/interiors.py`.

## New upgrades: gears, gearbox and suspension
- Three more upgrades in the career garage, three stages each. Gear Ratio Tune pulls harder towards top speed, Racing Gearbox shortens every gear change, and Sport Suspension adds grip and takes lean out of the body. An automatic stays automatic and a manual stays manual.
- Sport Suspension unlocks a free stiffness setting in five steps. Soft grips better but answers slower; hard turns in quicker and leans less.
- Every upgrade now has a line saying what it does. Like the old upgrades, they count in the career only. Old saves keep what they have.
- Tuning: the `GEARS_`, `GEARBOX_`, `SUSPENSION_` and `STIFFNESS_` numbers in `Cars/base_car.gd`, prices in `UPGRADES` in `UI/car_select.gd`.

## Suspension types that drive differently
- Every car has the suspension type of its real counterpart, shown in car select: 17 MacPherson, 5 multi-link, 17 double wishbone, 3 air and 7 solid axle. Front struts count as MacPherson whatever is at the back; a solid rear axle counts as solid axle.
- MacPherson is quick to answer but leans and grips a little less. Multi-link is planted, with the calmest tail. Double wishbone is the sharpest and flattest. Air is soft and slow to answer, then grips best at speed. Solid axle leans, grips least and has the loosest tail and the widest drifts.
- It counts in every mode, and AI cars have the grip of their own type. Sport Suspension and its stiffness setting work on top of it.
- Tuning: the `SUSPENSIONS` table in `Cars/base_car.gd`. To change a car, set `suspension` in its script in `Cars/`.

## NOS from the real exhaust
- Flames come out of every exhaust pipe the car has, instead of one blue puff at the same spot on every car. They are blue at the pipe and orange at the tip, flicker, lean with the body and light up the road. Orange bursts come when the NOS opens, at each gear change and when it shuts.
- All 49 cars have round, hollow pipes. 28 had square frames there; 21 had no exhaust at all. Diesel soot comes out of the same pipes.
- The NOS only flows with your foot down and closes during a gear change, so lifting off saves the bottle. The push builds up over a moment, is strongest with a full bottle and fades as it empties; on average it is as strong as before.
- After the NOS you lose the extra top speed gradually instead of at once.
- The outside cameras get one short kick when it hits instead of shaking all the time.
- On LAN, other players see your flames. Both need this version.
- Tuning: the `NITRO_` numbers in `Cars/base_car.gd`, the flames in `Cars/exhaust_flames.gd`. Pipe positions are metadata (`exhaust_tips`, `exhaust_radius`) on each car's `details.res`.

## Seven tiers and 51 cars
- The ten classes are replaced by Tier 1 to Tier 7, each with its own colour in car select.
- 17 new cars, each with its own body, cabin, engine sound, paints and two body kits: Schroder Smokescreen (2002 VW Golf GT TDI), Strandberg Artifact (1986 Volvo 740 Turbo), Brutus Eurocar (1995 Ford Contour SVT), Berkshire Siamese (2002 Jaguar X-Type 3.0), Brutus Matador (1993 Ford Taurus SHO), Brutus Pillager (2005 Ford Mustang GT Convertible), Brutus Haymaker Mini (1992 GMC Typhoon), Brutus Monstertruck (2005 Dodge Ram SRT-10 Quad Cab), Brutus BR9 (1999 Lincoln Continental), Bartoli Serpent (2006 Alfa Romeo GT 3.2), Kronstadt Atrocity (2000 Mercedes E55 AMG), Berkshire L6-S (1996 Aston Martin DB7, new body), Eisenach Batwing (1994 BMW 850Ci), Kronstadt President (2004 Mercedes CL600), Schroder Predator (2002 Porsche 911 Turbo), Eisenach Formula (2007 BMW M5) and Kronstadt Trackster (2009 Mercedes SL65 AMG Black Series). The faces are our own: no badges or makers' grilles.
- New names: Brutus Widowmaker is Brutus Viper, Strandberg Haymaker is Strandberg Colosso, the old Brutus Pillager (Taurus SHO) is Brutus Matador II, Strandberg Aero is Strandberg Turbo and Mir Cars Sunstrike is Brutus Swinger.
- Gone, files included: Schroder Adventurer, Berkshire Classico, Schroder Compaque Turbodiesel, Brutus Coupe, Eisenach Lynx, the old Brutus Swinger (Camaro), Kronstadt Suits, Brutus R-1Z, Linetti Shepherd, Linetti Firestorm, Mir Cars Raptor, Bartoli Track Cruiser, Mir Cars Athletic C70 and Kronstadt LeMans.
- Old saves are carried over once: renamed cars keep their upgrades, a Compaque Turbodiesel becomes the Smokescreen, and the other cars that left pay out their sale price. A copy of the old save is kept next to it (`.old_roster2`).
- Prices rise from tier to tier. All championships have new entry lists, and every car but the starter is a prize once. The Track Cars championship is gone with its cars.
- Road Challenge starts with Tiers 1 to 3 open. Old saves keep the matching tiers open.
- Car select reads its lists, scenes and paints from `Autoload/cars.gd` instead of keeping its own copies. `class_lists` in `Autoload/club_cups.gd` must match the one in `Autoload/cars.gd`.

## Brighter NOS
- The flames are longer, wider and brighter, glow in the air around the pipes and light up more road, so you see them from the chase camera too.
- Tuning: `LENGTH`, `WIDTH` and `GLOW_SIZE` in `Cars/exhaust_flames.gd`.
