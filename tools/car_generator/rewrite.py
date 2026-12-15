import re, json, numpy as np, sys, os
sys.path.insert(0, os.path.dirname(__file__))
import tscn
from scan import REPO, nodes, subres, ext

def fmt_xf(M):
    R = M[:3, :3]; t = M[:3, 3]
    vals = list(R.reshape(-1)) + list(t)
    def f(v):
        v = float(v)
        if abs(v) < 1e-7: v = 0.0
        s = f"{v:.6g}"
        return s
    return "Transform3D(" + ", ".join(f(v) for v in vals) + ")"

def rewrite(scene_path, info, uids, repo_res="res://Models/Cars"):
    text = open(scene_path).read()
    secs = tscn.parse(text)
    N = nodes(secs)
    byp = {n["path"]: n for n in N}
    scene = info["scene"]
    glow_paths = [n["path"] for n in N if n["path"].startswith("ModelRoot/") and "script" in n["props"]]
    keep = {"ModelRoot", "ModelRoot/Body"}
    for n in N:
        pth = n["path"]
        if re.fullmatch(r"ModelRoot/WheelHolder\d*", pth) or pth in info["wheels"]:
            keep.add(pth)
        if re.match(r"ModelRoot/BodyKit\d*(/|$)", pth):
            keep.add(pth)
    glow_anc = set()
    for g in glow_paths:
        keep.add(g)
        parts = g.split("/")
        for i in range(2, len(parts)):
            a = "/".join(parts[:i])
            if a not in keep: glow_anc.add(a)
            keep.add(a)
    from scan import world
    # old paint colour
    SR = subres(secs)
    paint_col = "Color(0.5, 0.5, 0.52, 1)"
    for n in N:
        if n["path"].startswith("ModelRoot/Body/") and "material_override" in n["props"]:
            sid = re.search(r'"(.+)"', n["props"]["material_override"]).group(1)
            if sid in SR and "albedo_color" in SR[sid]["props"]:
                paint_col = SR[sid]["props"]["albedo_color"]; break
    # ---- ext resources ----
    def add_ext(typ, path, eid):
        uid = uids.get(path)
        u = f' uid="{uid}"' if uid and "invalid" not in uid else ""
        return {"kind": "ext_resource", "hdr": f'[ext_resource type="{typ}"{u} path="{path}" id="{eid}"]', "props": []}
    new_ext = [add_ext("ArrayMesh", f"{repo_res}/{scene}/shell.res", "ud_shell"),
               add_ext("ArrayMesh", f"{repo_res}/{scene}/details.res", "ud_details"),
               add_ext("ArrayMesh", f"{repo_res}/Wheels/wheel_{info['wheel_style']}.res", "ud_wheel")]
    paint_sec = {"kind": "sub_resource", "hdr": '[sub_resource type="StandardMaterial3D" id="StandardMaterial3D_udpaint"]',
                 "props": [("albedo_color", paint_col), ("metallic", "0.12"), ("metallic_specular", "0.6"), ("roughness", "0.32")]}
    out = []
    ext_done = False
    glow_i = 0
    def _ours(s):
        i = tscn.hattr(s["hdr"], "id") or ""
        return s["kind"] in ("ext_resource", "sub_resource") and (i.startswith("ud_") or i == "StandardMaterial3D_udpaint")
    secs = [s for s in secs if not _ours(s)]
    for s in secs:
        if s["kind"] == "node":
            nm = tscn.hattr(s["hdr"], "name"); par = tscn.hattr(s["hdr"], "parent")
            path = nm if par is None else (nm if par == "." else par + "/" + nm)
            if path.startswith("ModelRoot/") and path not in keep:
                continue
            if path in info["wheels"]:
                props = [(k, v) for k, v in s["props"] if k not in ("material_override", "mesh", "transform", "skeleton")]
                props = [("transform", fmt_xf(info["wheels"][path]))] + props + [("mesh", 'ExtResource("ud_wheel")')]
                s = dict(s, props=props)
            elif re.fullmatch(r"ModelRoot/BodyKit\d*", path) and info.get("kit_fit"):
                omin, omax, nmin, nmax = info["kit_fit"]
                sc = (nmax - nmin) / np.maximum(omax - omin, 1e-6)
                sc[0] = 1.0                      # keep kit width (mirrored parts stay symmetric)
                A = np.eye(4); A[:3, :3] = np.diag(sc)
                A[:3, 3] = nmin - sc * omin
                A[0, 3] = 0.5 * (nmin[0] + nmax[0]) - 0.5 * (omin[0] + omax[0])
                T = info["kit_orig"].get(path, np.eye(4))
                props = [(k, v) for k, v in s["props"] if k != "transform"]
                s = dict(s, props=[("transform", fmt_xf(A @ T))] + props)
            elif path in glow_anc:
                props = [(k, v) for k, v in s["props"] if k not in ("material_override", "mesh", "skeleton")]
                s = dict(s, props=props)
            elif path in glow_paths:
                gp = info["glow"][-1 if glow_i % 2 == 0 else 1]
                # choose side by original x sign when possible
                props = dict(s["props"])
                T = np.eye(4); T[:3, 3] = gp[:3]
                # keep original side
                ox = None
                m = re.findall(r'-?[\d.]+(?:e[-+]?\d+)?', props.get("transform", "")[12:])
                if len(m) >= 12:
                    ox = float(m[9])
                sgn = 1 if (ox is None or ox >= 0) else -1
                # pick the headlight on the same side (both measured in ModelRoot space)
                cand = [info["glow"][-1], info["glow"][1]]
                gpos = [g for g in cand if (g[0] >= 0) == (sgn > 0)] or cand
                T[:3, 3] = gpos[0][:3]
                if par != "ModelRoot":
                    # glow positions are in ModelRoot space; express relative to the parent
                    Wmr = world(N, "ModelRoot"); Wp = world(N, par)
                    T = np.linalg.inv(np.linalg.inv(Wmr) @ Wp) @ T
                props = [(k, v) for k, v in s["props"] if k not in ("material_override", "mesh", "transform", "skeleton")]
                s = dict(s, props=[("transform", fmt_xf(T))] + props)
                glow_i += 1
            if path.startswith("ModelRoot/") and any(k == "skeleton" for k, v in s["props"]):
                s = dict(s, props=[(k, v) for k, v in s["props"] if k != "skeleton"])
            out.append(s)
            if path == "ModelRoot/Body":
                out.append({"kind": "node", "hdr": '[node name="Shell" type="MeshInstance3D" parent="ModelRoot/Body"]',
                            "props": [("material_override", 'SubResource("StandardMaterial3D_udpaint")'), ("mesh", 'ExtResource("ud_shell")')]})
                out.append({"kind": "node", "hdr": '[node name="Details" type="MeshInstance3D" parent="ModelRoot"]',
                            "props": [("mesh", 'ExtResource("ud_details")')]})
            continue
        if s["kind"] == "sub_resource" and not ext_done:
            out += new_ext; out.append(paint_sec); ext_done = True
        out.append(s)
    if not ext_done:
        # no sub_resources at all: insert after last ext_resource
        i = max(i for i, s in enumerate(out) if s["kind"] == "ext_resource")
        out[i + 1:i + 1] = new_ext + [paint_sec]
    # ---- drop unreferenced sub_resources (iterate) ----
    while True:
        refs = set()
        for s in out:
            for k, v in s["props"]:
                refs.update(re.findall(r'SubResource\("([^"]+)"\)', v))
        drop = [s for s in out if s["kind"] == "sub_resource" and tscn.hattr(s["hdr"], "id") not in refs]
        if not drop: break
        out = [s for s in out if s not in drop]
    # drop unreferenced ext_resources that were only used by removed nodes? keep (scripts etc.)  -- only glow etc remain referenced
    refs = set()
    for s in out:
        for k, v in s["props"]:
            refs.update(re.findall(r'ExtResource\("([^"]+)"\)', v))
        refs.update(re.findall(r'ExtResource\("([^"]+)"\)', s["hdr"]))
    out = [s for s in out if not (s["kind"] == "ext_resource" and tscn.hattr(s["hdr"], "id") not in refs)]
    nres = sum(1 for s in out if s["kind"] in ("ext_resource", "sub_resource"))
    out[0] = dict(out[0], hdr=re.sub(r"load_steps=\d+", f"load_steps={nres + 1}", out[0]["hdr"]))
    open(scene_path, "w").write(tscn.serialize(out))
