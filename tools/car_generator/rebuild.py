"""Rebuild the race-car models.

Usage (from anywhere):
    python tools/car_generator/rebuild.py --godot "C:/path/to/Godot_v4.4-stable_win64.exe"            # all cars
    python tools/car_generator/rebuild.py --godot godot "Berkshire V12-S" "Linetti Shepherd"           # just some

Steps: 1) generate mesh data from specs.py, 2) Godot (headless) turns it into res://Models/Cars/*.res,
3) the car scenes are updated in place (only ModelRoot visuals; WheelHolders, Body, BodyKits, scripts untouched).
Needs: Python 3 with numpy + scipy, and the Godot 4.4 editor executable.
"""
import argparse, json, os, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
os.environ.setdefault("URBAN_DRIVE_ROOT", ROOT)
sys.path.insert(0, HERE)
from gen import build_car, build_wheels, CARS
from rewrite import rewrite

ap = argparse.ArgumentParser()
ap.add_argument("--godot", default=os.environ.get("GODOT", "godot"), help="path to the Godot 4.4 executable")
ap.add_argument("cars", nargs="*", help="car names as in specs.py (default: all)")
a = ap.parse_args()
names = a.cars or list(CARS)
for n in names:
    if n not in CARS: sys.exit(f"Unknown car: {n}")

tmp = tempfile.mkdtemp(prefix="cars_json_")
build_wheels(tmp)
infos = {}
for n in names:
    infos[n] = build_car(n, tmp)
    print(f"generated {n:24s} {infos[n]['ntri']} tris")
print("building .res files with Godot ...")
subprocess.run([a.godot, "--headless", "--path", ROOT, "-s", "res://tools/car_generator/build_meshes.gd", "--", tmp, "res://Models/Cars"], check=True)
uids = json.load(open(os.path.join(tmp, "uids.json")))
for n in names:
    scene = os.path.join(ROOT, "Scenes", infos[n]["scene"] + ".tscn")
    rewrite(scene, infos[n], uids)
    print("updated", scene)
print("done - reopen the project in the Godot editor.")
