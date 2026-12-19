# Urban Drive – race-car models (update 5)

## Install
1. Close Godot and back up your project folder.
2. Extract this zip anywhere, open the extracted folder, select everything inside it (Ctrl+A), copy it.
3. Paste into the folder that contains `project.godot` and choose "Replace the files in the destination".
4. Delete the extracted folder if it ended up inside your project, then open the project in Godot.

## What's new in update 5
- Brutus Mammoth is now a 2001-style sport pickup (F-150 SVT Lightning look): regular cab, short styleside bed
  with a dark bed liner, lowered stance, flared fenders, 18-inch wheels, wraparound headlights, tailgate lamps.
  Body Kit 1 = splitter + side skirts, Body Kit 2 = police truck (light bar, push bar, blue doors).

## Update 4
Every sedan, grand tourer and coupe now has its own silhouette and details instead of a shared template:
roofline and tail shape, lamp and grille style, vents, spoilers, exhausts. See previews/sedans_*.png,
previews/grand_tourers.png and previews/coupes.png.

## Update 3
- Colossus Titan Max: body-coloured nose with five grille slots and round lamps (bull bar removed).
- Colossus Behemoth: chrome grille panel with five slots.
- Eisenach Bengal: single wide grille with a chrome surround instead of twin kidneys.
- Kronstadt Atrocity: boxy 2001 ML55 AMG SUV with square headlights and roof rails.

## Earlier changes (update 2)
- Open-top cars (Straeda Volant, Schroder Atrix Q32, Kestrel Speedster, Brutus Thunderbolt, Linetti Firestorm)
  now have seats and a driver with steering wheel. UK cars are right-hand drive; the Thunderbolt driver wears a helmet.
- Straeda Volant has rear seats and a folded black soft top.
- Kestrel Speedster has its cross-eyed headlights and oval grille.
- The four SUVs are distinct:
  Titan Max = slab-sided with a slatted grille and bull bar;
  Behemoth = roof rack, tailgate spare wheel, black fender flares, chrome bar grille, side steps;
  Colosso = rounded with a raked tailgate, tall pillar tail lights, roof rails, grey cladding;
  Nightwolf = upright with a big chrome grille, chrome trim, roof rails and running boards.
- Body kits rebuilt for the 12 cars that have them, sized to the new bodies.
  Still hidden by default (BodyKit1 / BodyKit2 have visible = false) and switched on by the
  Body Kit 1 / Body Kit 2 buttons in the garage, exactly as before.
  Kit 1 = sport kit (splitter, skirts, ducktail or wing, hood scoop on the muscle cars).
  Kit 2 = race livery (stripes, wing, splitter, your sponsor texts and race numbers on doors and roof/bonnet);
  Brutus Mammoth's Kit 2 is the police version (light bar, push bar, blue door panels).

## Files
- `Models/Cars/<car>/` – shell.res (paint), details.res (glass, lights, trim, driver), kit1.res / kit2.res
- `Models/Cars/Wheels/` – shared wheels
- `Cars/` – the race-car scenes and their scripts
- `tools/car_generator/` – the generator (edit `specs.py`, then run `rebuild.py`)
- `previews/` – renders

## Tweaking
    python tools/car_generator/rebuild.py --godot "C:/path/to/Godot.exe" "Straeda Volant"
Needs Python 3 with numpy and scipy. Body kits are defined at the bottom of `specs.py` (KITS).
