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
    text = open(scene_path, encoding="utf-8").read()
    secs = tscn.parse(text)
    N = nodes(secs)
    byp = {n["path"]: n for n in N}
    scene = info["scene"]
    glow_paths = [n["path"] for n in N if n["path"].startswith("ModelRoot/") and "script" in n["props"]]
    keep = {"ModelRoot", "ModelRoot/Body"}
    for n in N:
        pth = n["path"]
        if re.match(r"ModelRoot/Livery(/|$)", pth): keep.add(pth)      # police lettering
        if re.fullmatch(r"ModelRoot/WheelHolder\d*", pth) or pth in info["wheels"]:
            keep.add(pth)
        if re.match(r"ModelRoot/BodyKit\d*(/|$)", pth):
            m = re.match(r"ModelRoot/BodyKit(\d*)", pth)
            kn = int(m.group(1) or 0)
            if pth == m.group(0) or kn not in info.get("kits", {}):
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
    kit_texts = collect_kit_texts(N, subres(secs))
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
    for kn, stem in sorted(info.get("kits", {}).items()):
        new_ext.append(add_ext("ArrayMesh", f"{repo_res}/{scene}/{stem}.res", f"ud_kit{kn}"))
    deco_secs = [{"kind": "sub_resource", "hdr": '[sub_resource type="StandardMaterial3D" id="StandardMaterial3D_uddecal"]',
                  "props": [("albedo_color", "Color(0.04, 0.05, 0.12, 1)"), ("roughness", "0.4")]}]
    paint_sec = {"kind": "sub_resource", "hdr": '[sub_resource type="StandardMaterial3D" id="StandardMaterial3D_udpaint"]',
                 "props": [("albedo_color", paint_col), ("metallic", "0.12"), ("metallic_specular", "0.6"), ("roughness", "0.32")]}
    out = []
    ext_done = False
    glow_i = 0
    def _ours(s):
        i = tscn.hattr(s["hdr"], "id") or ""
        return s["kind"] in ("ext_resource", "sub_resource") and (i.startswith("ud_") or i in ("StandardMaterial3D_udpaint", "StandardMaterial3D_uddecal"))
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
            elif re.fullmatch(r"ModelRoot/BodyKit\d*", path) and int(path[len("ModelRoot/BodyKit"):] or 0) in info.get("kits", {}):
                kn = int(path[len("ModelRoot/BodyKit"):] or 0)
                props = [(k, v) for k, v in s["props"] if k != "transform"]
                if not any(k == "visible" for k, v in props):
                    props.append(("visible", "false"))
                out.append(dict(s, props=props))
                out.append({"kind": "node", "hdr": f'[node name="Kit" type="MeshInstance3D" parent="{path}"]',
                            "props": [("mesh", f'ExtResource("ud_kit{kn}")')]})
                for i, (slot, mesh_id, mat, T) in enumerate(place_texts(kit_texts.get(path, []), info["slots"])):
                    out.append({"kind": "node", "hdr": f'[node name="Decal{i + 1}" type="MeshInstance3D" parent="{path}"]',
                                "props": [("transform", fmt_xf(T)), ("material_override", f'SubResource("{mat}")'),
                                          ("mesh", f'SubResource("{mesh_id}")')]})
                continue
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
        if s["kind"] == "sub_resource" and tscn.hattr(s["hdr"], "type") == "TextMesh" and info.get("kits"):
            props = [(k, v) for k, v in s["props"] if k != "depth"] + [("depth", "0.004")]
            s = dict(s, props=props)
        if s["kind"] == "sub_resource" and not ext_done:
            out += new_ext; out.append(paint_sec); out += deco_secs; ext_done = True
        out.append(s)
    if not ext_done:
        # no sub_resources at all: insert after last ext_resource
        i = max(i for i, s in enumerate(out) if s["kind"] == "ext_resource")
        out[i + 1:i + 1] = new_ext + [paint_sec] + deco_secs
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
    open(scene_path, "w", encoding="utf-8").write(tscn.serialize(out))


def collect_kit_texts(N, SR):
    """{kit path: [(text, mesh_id, material_id or None, font_px)]} deduplicated by text, in scene order."""
    out = {}
    for n in N:
        m = re.match(r"(ModelRoot/BodyKit\d*)/", n["path"])
        if not m or "mesh" not in n["props"]: continue
        mm = re.search(r'SubResource\("([^"]+)"\)', n["props"]["mesh"])
        if not mm or mm.group(1) not in SR or SR[mm.group(1)]["type"] != "TextMesh": continue
        pr = SR[mm.group(1)]["props"]
        text = pr.get("text", '""').strip('"')
        fpx = float(pr.get("font_size", 16)) * float(pr.get("pixel_size", 0.01))
        mat = None
        mo = re.search(r'SubResource\("([^"]+)"\)', n["props"].get("material_override", ""))
        if mo and mo.group(1) in SR:
            col = SR[mo.group(1)]["props"].get("albedo_color", "")
            vals = [float(v) for v in re.findall(r"[\d.]+", col)[:3]] if col else [1, 1, 1]
            if min(vals) < 0.9: mat = mo.group(1)            # keep real colours, drop white-on-white
        lst = out.setdefault(m.group(1), [])
        if text and all(t[0] != text for t in lst):
            lst.append((text, mm.group(1), mat, fpx))
    return out

def place_texts(texts, slots):
    nums = [t for t in texts if t[0].strip().isdigit()]
    spons = [t for t in texts if not t[0].strip().isdigit()]
    plan = []
    for t in nums[:1]:
        plan += [(t, "num_L"), (t, "num_R"), (t, "top")]
    for t, where in zip(spons, (("spon1_L", "spon1_R"), ("spon2_L", "spon2_R"), ("rear",))):
        plan += [(t, w) for w in where]
    res = []
    for (text, mesh_id, mat, fpx), slot in plan:
        if slot not in slots: continue
        T, mw, mh = slots[slot]
        T = np.array(T)
        width = 0.62 * len(text) * fpx
        sc = min(mh / fpx, mw / max(width, 1e-6))
        S = np.eye(4); S[:3, :3] *= sc
        res.append((slot, mesh_id, mat or "StandardMaterial3D_uddecal", T @ S))
    return res
