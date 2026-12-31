"""Build the traffic cars: meshes in res://Models/Traffic, scenes in res://Cars/Traffic.

    python tools/car_generator/traffic.py --godot "C:/path/to/Godot_v4.4-stable_win64.exe"            # all
    python tools/car_generator/traffic.py --godot godot lada_2107_1989 vw_golf_1997                   # just some

The designs are in traffic_specs.py. Needs what rebuild.py needs; wheels are shared with the player cars."""
import argparse, json, os, subprocess, tempfile
from concurrent.futures import ProcessPoolExecutor
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.environ.setdefault("URBAN_DRIVE_ROOT", os.path.abspath(os.path.join(HERE, "..", "..")))
import gen, specs
from traffic_specs import TRAFFIC

CARS = {s: (s,) + c for s, (c, _) in TRAFFIC.items()}
for fit in (specs._wrap_lamps, specs._four_door_stance, specs._sleek_wagons): fit(CARS)
gen.CARS.update(CARS)

BOX = (1.0, 1.0)                     # width and height of the collision box, the same for every commuter
CENTRE_Y = 0.141254


def placement(name):
    """The scenes are made from scratch, so every part sits straight on the root, centred on the origin."""
    L = CARS[name][2] * gen.K_CAR; I = np.eye(4).tolist()
    wheels = [dict(child=f"Wheels/{n}", Wh=I, Wc=[[1, 0, 0, x], [0, 1, 0, 0], [0, 0, 1, z], [0, 0, 0, 1]])
              for n, x, z in (("FL", -1, -1), ("FR", 1, -1), ("RL", -1, 1), ("RR", 1, 1))]
    return dict(scene=name, xc=0.0, coll_c=[0, CENTRE_Y, 0], coll_s=[*BOX, L], Wm=I, Wb=I, wheels=wheels, old_min=[0] * 3, old_max=[0] * 3, kits={})

def xf(M):
    return "Transform3D(" + ", ".join(f"{v + 0.0:.5g}" for v in [*np.asarray(M)[:3, :3].ravel(), *np.asarray(M)[:3, 3]]) + ")"

def scene(name, info):
    p = info["p"]; num = p.get("number"); col = lambda h: ", ".join(f"{int(h[i:i + 2], 16) / 255:.3f}" for i in (0, 2, 4)) + ", 1"
    out = [f"[gd_scene load_steps={8 if num else 6} format=3]", "",
           '[ext_resource type="Script" uid="uid://mfm3rvrotm1d" path="res://Cars/Traffic/traffic.gd" id="1"]',
           f'[ext_resource type="ArrayMesh" path="res://Models/Traffic/{name}/shell.res" id="2"]',
           f'[ext_resource type="ArrayMesh" path="res://Models/Traffic/{name}/details.res" id="3"]',
           f'[ext_resource type="ArrayMesh" path="res://Models/Cars/Wheels/wheel_{info["wheel_style"]}.res" id="4"]', "",
           '[sub_resource type="BoxShape3D" id="Box"]', f"size = Vector3({BOX[0]:g}, {BOX[1]:g}, {p['L']:.3f})", ""]
    if num:
        out += ['[sub_resource type="StandardMaterial3D" id="NumberMaterial"]', f"albedo_color = Color({col(p['lower_tag'][4:])})", "",
                '[sub_resource type="TextMesh" id="Number"]', 'material = SubResource("NumberMaterial")', f'text = "{num}"', "font_size = 32", "depth = 0.004", ""]
    out += [f'[node name="{"".join(w.capitalize() for w in name.split("_"))}" type="CharacterBody3D" groups=["traffic"]]', 'script = ExtResource("1")',
            "paint_colors = PackedColorArray(" + ", ".join(col(c) for c in TRAFFIC[name][1]) + ")", "",
            '[node name="CollisionShape3D" type="CollisionShape3D" parent="."]', f"transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, {CENTRE_Y}, 0)", 'shape = SubResource("Box")', "",
            '[node name="Shell" type="MeshInstance3D" parent="."]', 'mesh = ExtResource("2")', "",
            '[node name="Details" type="MeshInstance3D" parent="."]', 'mesh = ExtResource("3")', "", '[node name="Wheels" type="Node3D" parent="."]', ""]
    for path, M in info["wheels"].items():
        out += [f'[node name="{path.split("/")[1]}" type="MeshInstance3D" parent="Wheels"]', f"transform = {xf(M)}", 'mesh = ExtResource("4")', ""]
    if num:
        for slot, k in (("num_L", 1.7), ("num_R", 1.7), ("top", 1.0)):
            M, w, h = info["slots"][slot]; M = np.array(M); s = k * min(h / .24, w / .36)       # a two-figure number is about 0.36 x 0.24 at size 32
            M[:3, :3] = M[:3, :3] @ np.diag([s, s, 1])
            out += [f'[node name="{slot.title().replace("_", "")}" type="MeshInstance3D" parent="."]', f"transform = {xf(M)}", 'mesh = SubResource("Number")', ""]
    return "\n".join(out)

def build(name, tmp):
    gen.get_placement = lambda n, _scene: placement(n)
    info = gen.build_car(name, tmp)
    with open(f"{ROOT}/Cars/Traffic/{name}.tscn", "w", encoding="utf-8", newline="\n") as f: f.write(scene(name, info))
    return info["ntri"]


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--godot", default=os.environ.get("GODOT", "godot"))
    ap.add_argument("cars", nargs="*")
    a = ap.parse_args(); names = a.cars or list(CARS)
    tmp = tempfile.mkdtemp(prefix="traffic_json_"); os.makedirs(f"{ROOT}/Cars/Traffic", exist_ok=True)
    with ProcessPoolExecutor(4) as pool:
        tris = list(pool.map(build, names, [tmp] * len(names)))
    print(f"{len(names)} cars, {min(tris)}-{max(tris)} triangles each")
    subprocess.run([a.godot, "--headless", "--path", ROOT, "-s", "res://tools/car_generator/build_meshes.gd", "--", tmp, "res://Models/Traffic"], check=True, timeout=100)
