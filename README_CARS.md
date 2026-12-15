# Urban Drive – new race-car models

Drop the contents of this zip into the project root (same folder as `project.godot`) and let it overwrite.
Then open the project in the Godot editor once.

## What's in here
- `Models/Cars/<car>/shell.res` – painted body (sits under `ModelRoot/Body`, so the colour picker still works)
- `Models/Cars/<car>/details.res` – glass, grille, trim, head/tail lights (under `ModelRoot/Details`)
- `Models/Cars/Wheels/wheel_*.res` – 9 shared wheel styles
- `Scenes/*.tscn` – the 40 race-car scenes, updated
- `tools/car_generator/` – the generator, if you want to tweak shapes
- `previews/` – renders of every car

## What changed in the scenes (and what didn't)
Changed: the old box meshes under `ModelRoot` were removed; `Body` now holds one `Shell` mesh;
a `Details` mesh was added; each wheel holder's mesh child got the new wheel mesh (re-positioned visually).
Headlight glow nodes were kept and moved onto the new headlights. BodyKit1/2 were re-fitted onto the new bodies.

Not changed: `ModelRoot`, `Body`, `WheelHolder`–`WheelHolder4` transforms (wheelbase / handling identical),
collision shapes, scripts, sounds, camera, exhaust, everything outside the 40 race cars.

## Tweaking a car
Edit its line in `tools/car_generator/specs.py` (dimensions, roofline `ws/rf/rr/bw`, `wheel=` style, `wing=`, lights in
`DECALS`), then run:

    python tools/car_generator/rebuild.py --godot "C:/path/to/Godot_v4.4-stable_win64.exe" "Berkshire V12-S"

Needs Python 3 with `numpy` and `scipy` (`pip install numpy scipy`). Leave out the car name to rebuild all.
`placement.json` stores where the original models sat, so this works on the already-converted scenes.
