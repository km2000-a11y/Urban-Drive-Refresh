import json, os, math, sys, numpy as np, re
sys.path.insert(0, os.path.dirname(__file__))
from scan import load, nodes, subres, world, xform, mesh_aabb, CARS as SCAN_CARS
from specs import BASE, ARCH, CARS, spec_decals
from carbody import Car
from wheel import build_wheel, STYLES

SUV_SCENES = {"hummer_h1", "hummer_h2", "audi_q7", "lexus_lx470"}
K_CAR, K_SUV, WIDTH_F = 0.36, 0.60, 1.08

COL = {"glass": (0.09, 0.11, 0.14), "trim": (0.045, 0.045, 0.05), "under": (0.025, 0.025, 0.028),
       "grille": (0.02, 0.02, 0.022), "interior": (0.08, 0.07, 0.065), "plate": (0.85, 0.85, 0.80),
       "headlight": (0.93, 0.94, 0.96), "taillight": (0.78, 0.03, 0.03)}
GROUP = {"glass": "glossy", "headlight": "lights", "taillight": "lights",
         "trim": "matte", "under": "matte", "grille": "matte", "interior": "matte", "plate": "matte"}

def collision_box(N, SR):
    for n in N:
        if n["parent"] == "." and n["type"] == "CollisionShape3D":
            sid = re.search(r'"(.+)"', n["props"]["shape"]).group(1)
            size = np.array([float(v) for v in re.findall(r'-?[\d.]+', SR[sid]["props"]["size"].split("(")[1])])
            T = xform(n["props"].get("transform"))
            return T[:3, 3], size
    raise RuntimeError("no collision")

def car_params(name):
    scene, arch, L, W, H, WB, FO, D, ov = CARS[name]
    p = dict(BASE); p.update(ARCH[arch]); p.update(ov)
    p["decals"] = spec_decals(arch, ov)
    k = K_SUV if scene in SUV_SCENES else K_CAR
    p.update(L=L * k, W=W * k * WIDTH_F, H=H * k, r=D * k / 2, uf=FO * k, ur=(FO + WB) * k, k=k)
    p["tire_w_game"] = p["tire_w"] * k * (1.15 if k == K_CAR else 1.0)
    return scene, p

def surf_json(name, V, N, I, C):
    return {"name": name, "v": np.round(V, 5).ravel().tolist(), "n": np.round(N, 4).ravel().tolist(),
            "c": np.round(C, 4).ravel().tolist(), "i": I.tolist()}

def export_mesh(built, groups, M):
    """built: {tag:(V,N,I)} in design space. groups: list of (surface_name, [tags]). M: 4x4 design->target."""
    out = []
    R = M[:3, :3]
    for sname, tags in groups:
        Vs, Ns, Is, Cs = [], [], [], []
        off = 0
        for t in tags:
            if t not in built: continue
            V, N, I = built[t]
            V2 = (R @ V.T).T + M[:3, 3]
            N2 = (R @ N.T).T; N2 /= np.linalg.norm(N2, axis=1, keepdims=True)
            Vs.append(V2); Ns.append(N2); Is.append(I + off); off += len(V)
            Cs.append(np.tile(COL.get(t, (1, 1, 1)), (len(V), 1)))
        if Vs:
            out.append(surf_json(sname, np.vstack(Vs), np.vstack(Ns), np.concatenate(Is), np.vstack(Cs)))
    return out

PLACEMENT_FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "placement.json")

def _mat(a): return np.array(a, float)

def extract_placement(scene):
    """Read the ORIGINAL (blocky) scene once and record everything needed to place the new parts.
    Stored in placement.json so the generator can be re-run after the scenes were converted."""
    import itertools
    t, secs = load(scene); N = nodes(secs); SR = subres(secs)
    cc, cs = collision_box(N, SR)
    Wm = world(N, "ModelRoot"); Wb = world(N, "ModelRoot/Body")
    xs, oc = [], []
    for n in N:
        pth = n["path"]
        if not pth.startswith("ModelRoot/") or "WheelHolder" in pth or "BodyKit" in pth: continue
        if n["type"] != "MeshInstance3D" or "mesh" not in n["props"]: continue
        m = re.search(r'SubResource\("(.+)"\)', n["props"]["mesh"])
        if not m or m.group(1) not in SR or SR[m.group(1)]["type"] == "TextMesh": continue
        sz = mesh_aabb(SR[m.group(1)])
        if sz is None: continue
        Wn = world(N, pth)
        c = np.array(list(itertools.product(*[(-s / 2, s / 2) for s in sz])))
        pts = (Wn[:3, :3] @ c.T).T + Wn[:3, 3]
        if pth.startswith("ModelRoot/Body/"): xs.append(pts[:, 0])
        loc = np.linalg.inv(Wm) @ np.c_[pts, np.ones(len(pts))].T
        oc.append(loc[:3].T)
    xs = np.concatenate(xs); oc = np.vstack(oc)
    wheels = []
    for n in N:
        if re.fullmatch(r"ModelRoot/WheelHolder\d*", n["path"]):
            for c in N:
                if c["parent"] == n["path"] and c["type"] == "MeshInstance3D":
                    wheels.append(dict(child=c["path"], Wh=world(N, n["path"]).tolist(), Wc=world(N, c["path"]).tolist()))
    kits = {n["path"]: xform(n["props"].get("transform")).tolist() for n in N if re.fullmatch(r"ModelRoot/BodyKit\d*", n["path"])}
    return dict(scene=scene, xc=round(0.5 * (xs.min() + xs.max()), 3), coll_c=cc.tolist(), coll_s=cs.tolist(),
                Wm=Wm.tolist(), Wb=Wb.tolist(), wheels=wheels, old_min=oc.min(0).tolist(), old_max=oc.max(0).tolist(), kits=kits)

def get_placement(name, scene):
    db = json.load(open(PLACEMENT_FILE)) if os.path.exists(PLACEMENT_FILE) else {}
    if name not in db:
        db[name] = extract_placement(scene)
        json.dump(db, open(PLACEMENT_FILE, "w"), indent=1)
    return db[name]

def build_car(name, outdir):
    scene, p = car_params(name)
    pl = get_placement(name, scene)
    cc, cs = _mat(pl["coll_c"]), _mat(pl["coll_s"])
    ground = cc[1] - cs[1] / 2 - 0.004
    D2R = np.eye(4); D2R[:3, 3] = (pl["xc"], ground, cc[2] - p["L"] / 2)
    car = Car(p)
    full = car.build()
    built = full.build(crease_deg=p.get("crease", 38))
    Wb, Wm = _mat(pl["Wb"]), _mat(pl["Wm"])
    M_body = np.linalg.inv(Wb) @ D2R
    M_mr = np.linalg.inv(Wm) @ D2R
    shell = export_mesh(built, [("paint", ["paint"])], M_body)
    det = export_mesh(built, [("glossy", ["glass"]), ("matte", ["trim", "under", "grille", "interior", "plate"]),
                              ("lights", ["headlight", "taillight"])], M_mr)
    os.makedirs(f"{outdir}/{scene}", exist_ok=True)
    json.dump({"surfaces": shell}, open(f"{outdir}/{scene}/shell.json", "w"))
    json.dump({"surfaces": det}, open(f"{outdir}/{scene}/details.json", "w"))
    ntri = sum(len(s["i"]) // 3 for s in shell + det)
    # ---- wheels: keep the WheelHolder nodes, re-place only the visual child ----
    r = p["r"]; tw = p["tire_w_game"]
    track = p["W"] / 2 - tw / 2 - 0.006 * p["W"] - p.get("track_in", 0.02) * p["W"]
    wl = sorted(pl["wheels"], key=lambda w: _mat(w["Wc"])[2, 3])
    wheels = {}
    for idx, w in enumerate(wl):
        Wh, Wc = _mat(w["Wh"]), _mat(w["Wc"])
        front = idx < len(wl) / 2
        pair = wl[0:2] if front else wl[2:4]
        other = [o for o in pair if o is not w][0]
        left = Wc[0, 3] < _mat(other["Wc"])[0, 3]
        u = p["uf"] if front else p["ur"]
        pos = D2R[:3, :3] @ np.array([(-track if left else track), r, u]) + D2R[:3, 3]
        B = np.array([[0, -1, 0], [1, 0, 0], [0, 0, 1]], float) if left else np.array([[0, 1, 0], [1, 0, 0], [0, 0, -1]], float)
        T = np.eye(4); T[:3, :3] = B @ np.diag([r, tw, r]); T[:3, 3] = pos
        wheels[w["child"]] = np.linalg.inv(Wh) @ T
    hl_u = 0.02 * p["L"]
    glow_pos = {s: np.linalg.inv(Wm) @ (D2R @ np.array([s * 0.36 * p["W"], car.top(hl_u) * 0.92, hl_u - 0.03, 1.0])) for s in (-1, 1)}
    allv = np.vstack([v for v, n_, i_ in built.values()])
    allv = (M_mr[:3, :3] @ allv.T).T + M_mr[:3, 3]
    kit_fit = (_mat(pl["old_min"]), _mat(pl["old_max"]), allv.min(0), allv.max(0))
    return dict(scene=scene, p=p, wheels=wheels, kit_fit=kit_fit, kit_orig={k: _mat(v) for k, v in pl["kits"].items()},
                ntri=ntri, glow=glow_pos, wheel_style=p["wheel"])

def build_wheels(outdir):
    os.makedirs(f"{outdir}/Wheels", exist_ok=True)
    for st in STYLES:
        mb, grey = build_wheel(st)
        b = mb.build(crease_deg=50)
        V, Nn, I = b["rim"]; Vt, Nt, It = b["tire"]
        surf = [surf_json("rim", V, Nn, I, np.tile((grey, grey, grey * 1.02), (len(V), 1))),
                surf_json("tire", Vt, Nt, It, np.tile((0.05, 0.05, 0.05), (len(Vt), 1)))]
        json.dump({"surfaces": surf}, open(f"{outdir}/Wheels/wheel_{st}.json", "w"))

if __name__ == "__main__":
    out = sys.argv[1]
    names = sys.argv[2:] or list(CARS)
    build_wheels(out)
    res = {}
    for nm in names:
        r = build_car(nm, out)
        print(f"{nm:24s} {r['scene']:14s} tris={r['ntri']}")
