"""Interiors for the cockpit camera, one per player car, built inside the car's own body (see carbody.py).

    python tools/car_generator/interiors.py --godot "C:/path/to/Godot_v4.4-stable_win64.exe"            # all
    python tools/car_generator/interiors.py --godot godot "Schroder Predator"                           # just some

Writes res://Models/Cars/<car>/interior.tscn with its meshes. Cars/interior.gd loads it when the player picks that camera.
What each cabin looks like is the STYLE table below. No maker's badges anywhere."""
import argparse, json, math, os, subprocess, tempfile
from concurrent.futures import ProcessPoolExecutor
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.environ.setdefault("URBAN_DRIVE_ROOT", os.path.abspath(os.path.join(HERE, "..", "..")))
import gen
from geom import MB, lathe
from carbody import Car, box
from features import beam, torus_ring, ellipsoid

BLACK, CHAR, GREY, LGREY, TAN, BEIGE, CREAM, BROWN, RED, WINE, NAVY, GREEN = (
    "202124", "303236", "4a4d51", "85888b", "a8845a", "b8a888", "d6cbb2", "4c3325", "8e1a1e", "541a22", "222d44", "26382e")
WALNUT, MAPLE, ALU, CARBON, PIANO, STEEL = "5a3218", "93622f", "a9adb1", "1e2023", "0c0d0e", "6c7176"

# car: dash shape, upper, lower, seats, trim, options
#   dash: modern, luxury, sport, classic, truck, race      wheel: spokes, rim colour       dials: twin, trio, wide, five, single, digital
#   vents: round, rect      shift: stick, auto, jgate, dial, gate, column, paddle       seat: comfort, bucket, race, bench      rear: back seats
STYLE = {
 # seats = how many the real car has: 2, 4 (two single rear seats), 5 (rear bench) or 7 (bench and a third row)
 "Colossus Titan Max":    ("truck", CHAR, GREY, TAN, STEEL, dict(seats=4, wheel=3, dials="five", tunnel=.62, shift="auto", low_range=True, screen=False, span="none", grab=True, rivets=True)),
 "Colossus Behemoth":     ("truck", BLACK, GREY, BEIGE, ALU, dict(seats=5, wheel=4, dials="twin", vents="round", shift="auto", grab=True, grabs=True, span="stack", screen=False)),
 "Strandberg Colosso":   ("modern", CHAR, BEIGE, BEIGE, WALNUT, dict(seats=7, wheel=4, dials="twin", shift="auto", span="stack", vvents=True)),
 "Mir Cars Nightwolf":    ("truck", GREY, GREY, LGREY, CHAR, dict(seats=7, wheel=4, dials="wide", shift="stick", grab=True, span="none", low_range=True, screen=False, lcd="4fd0b0")),
 "Brutus Viper":     ("classic", BLACK, BLACK, BLACK, ALU, dict(seats=4, wheel=3, rim=WALNUT, drilled=True, dials="five", console=True, console_row=2, hoop=True, screen=False)),
 "Mir Cars Hutch":        ("classic", BLACK, "1b1b1d", "1b1b1d", PIANO, dict(seats=5, wheel=3, drilled=True, dials="wide", row=2, shift="stick", tall=True, console=True, screen=False, insert="2b2b2e")),
 "Eisenach Margay":       ("sport", BLACK, CHAR, GREY, BLACK, dict(seats=4, wheel=3, dials="twin", red=True, screen=False, stitch="b5342a", cant=True, span="none", lit="d9742b", seat="bucket", insert="3a3d44")),
 "Schroder Compaque":     ("sport", BLACK, BLACK, "5b6068", ALU, dict(seats=5, wheel=3, dials="five", red=True, lit="d0402c", span="stack", seat="bucket", insert="2a2c30", screen=False)),
 "Schroder Atrix Q32":    ("sport", BLACK, "7a3f22", "7a3f22", ALU, dict(seats=2, wheel=3, dials="twin", vents="round", seat="bucket", lit="d0402c", grabs=True, screen=False, span="stack")),
 "Strandberg Fastback":   ("modern", BLACK, NAVY, NAVY, CARBON, dict(seats=5, wheel=3, dials="trio", upright=True, lit="3fae5a", screen=False, cant=True, key=True, span="full", lcd="3fae5a", insert="1c1d20")),
 "Kronstadt Kompressor":  ("luxury", CHAR, GREY, GREY, MAPLE, dict(seats=5, wheel=4, dials="trio", screen=False, shift="jgate", span="stack")),
 "Brutus Miami":          ("luxury", BROWN, CREAM, CREAM, WALNUT, dict(seats=5, wheel=4, dials="wide", shift="auto", screen=False, full_wood=True, lcd="4fd0b0")),
 "Strandberg Turbo":       ("modern", BLACK, CHAR, CHAR, CARBON, dict(seats=5, wheel=3, dials="trio", upright=True, lit="3fae5a", cant=True, key=True, span="full", seat="bucket", insert="1c1d20")),
 "Schroder 4Terrain":     ("modern", BLACK, GREY, GREY, WALNUT, dict(seats=5, wheel=4, dials="twin", lit="4f7fd6", screen=False, span="stack")),
 "Sochaux Mistral":       ("luxury", CHAR, BEIGE, BEIGE, WALNUT, dict(seats=5, wheel=4, dials="trio", shift="auto", clock=True, screen=True, span="stack")),
 "Brutus Haymaker":       ("modern", CHAR, GREY, CHAR, BLACK, dict(seats=5, wheel=4, dials="five", shift="column", screen=False, span="stack", seat="bucket")),
 "Zenith Centerback":     ("modern", CHAR, BEIGE, BEIGE, "8d8f86", dict(seats=5, wheel=3, dials="trio", face="d9dad6", screen=False, span="stack")),
 "Kuro Vault":            ("luxury", CHAR, BEIGE, BEIGE, WALNUT, dict(seats=5, wheel=4, dials="trio", shift="auto", screen=False, face="101418", full_wood=True)),
 "Zenith Diplomat":       ("luxury", BLACK, LGREY, LGREY, MAPLE, dict(seats=5, wheel=4, dials="trio", shift="auto", clock=True, screen=False)),
 "Brutus Hustler":        ("luxury", CHAR, TAN, TAN, WALNUT, dict(seats=5, wheel=4, dials="twin", shift="auto", screen=False)),
 "Hoshi Orion":           ("sport", BLACK, BLACK, CHAR, ALU, dict(seats=5, wheel=3, dials="trio", lit="c8372c", seat="bucket", span="stack", screen=False, insert="1b1c1f")),
 "Zenith Trumpet":        ("sport", BLACK, "a99a7e", "a99a7e", ALU, dict(seats=5, wheel=3, dials="twin", clock=True, lit="d9742b", span="full")),
 "Brutus Swinger":    ("modern", BLACK, RED, RED, ALU, dict(seats=4, wheel=3, dials="trio", face="8e1a1e", vents="round", seat="bucket", screen=False, span="stack")),
 "Zenith Horizon":        ("sport", BLACK, BLACK, "a2502a", ALU, dict(seats=2, wheel=3, dials="trio", row=3, seat="bucket", lit="d9742b", screen=False, span="stack", brace=True)),
 "Strandberg Brick":      ("modern", CHAR, CHAR, BLACK, WALNUT, dict(seats=5, wheel=4, dials="trio", upright=True, screen=False, seat="bucket", cant=True, span="stack", insert="55585c")),
 "Brutus Matador II":       ("modern", BLACK, BLACK, CHAR, PIANO, dict(seats=5, wheel=4, dials="single", screen=True, shift="auto", lit="59b4d6", span="stack")),
 "Kestrel Seabird":       ("race", BLACK, CHAR, RED, ALU, dict(seats=2, wheel=3, rim="2b2b2d", dials="twin", sill=True, shift="stick", seat="race")),
 "Kuro Serenity":         ("luxury", CHAR, CREAM, CREAM, MAPLE, dict(seats=4, wheel=4, dials="trio", shift="auto", screen=False, cant=True, span="stack")),
 "Kestrel Speedster":     ("classic", GREEN, TAN, TAN, WALNUT, dict(seats=2, wheel=3, rim=WALNUT, drilled=True, dials="twin", centre=True, row=3, console=True, screen=False)),
 "Berkshire Blunt":       ("luxury", CHAR, "d3c6a4", "d3c6a4", WALNUT, dict(seats=5, wheel=4, dials="trio", shift="jgate", seat="bucket", full_wood=True, arch=True, lit="8fd6bd", lcd="8fd6bd", stitch="3a3020", insert="c4b48d", door_wood=True)),
 "Schroder Comet":        ("sport", BLACK, CHAR, "8f6f4e", ALU, dict(seats=4, wheel=3, dials="trio", shift="stick", seat="bucket", insert="7a5d40", screen=False, span="stack")),
 "Berkshire Blunt II":     ("luxury", BLACK, CHAR, CHAR, "3a2a20", dict(seats=5, wheel=3, dials="twin", shift="dial", seat="bucket", lit="8fdcd8", stitch="8a8d90", insert="26282b", start=True)),
 "Bartoli Cruiser":       ("luxury", NAVY, "b9854f", "b9854f", WALNUT, dict(seats=4, wheel=3, dials="twin", clock=True, shift="paddle", vents="round", insert="a87443")),
 "Kestrel Battleaxe":     ("race", BLACK, "3a3140", "4b3b66", ALU, dict(seats=2, wheel=3, dials="single", pods=2, cage=True, seat="race", harness="b0262b")),
 "Schroder Smokescreen":  ("modern", BLACK, CHAR, CHAR, ALU, dict(seats=5, wheel=3, dials="twin", lit="4f7fd6", screen=False, span="stack", insert="4a4d55")),
 "Strandberg Artifact":   ("modern", "2a2622", "5b4a38", "6e5a43", BLACK, dict(seats=5, wheel=4, dials="trio", upright=True, screen=False, cant=True, span="stack", insert="5b4a38")),
 "Brutus Eurocar":        ("sport", CHAR, CHAR, "2c2e33", BLACK, dict(seats=5, wheel=4, dials="trio", face="d9dad6", vents="round", seat="bucket", screen=False, span="stack", insert="3a3d44")),
 "Berkshire Siamese":     ("luxury", CHAR, "d3c6a4", "d3c6a4", WALNUT, dict(seats=5, wheel=4, dials="twin", shift="stick", full_wood=True, arch=True, lit="8fd6bd", lcd="8fd6bd", screen=False)),
 "Brutus Matador":        ("modern", CHAR, GREY, GREY, BLACK, dict(seats=5, wheel=4, dials="trio", screen=False, seat="bucket", cant=True, span="stack", lcd="4fd0b0")),
 "Brutus Pillager":       ("sport", BLACK, "7a1f1c", "7a1f1c", ALU, dict(seats=4, wheel=3, dials="twin", vents="round", seat="bucket", screen=False, span="full", insert="5e1715")),
 "Brutus Haymaker Mini":  ("modern", BLACK, CHAR, BLACK, BLACK, dict(seats=5, wheel=4, dials="five", shift="auto", screen=False, seat="bucket", span="stack", insert="2b2b2e", lcd="d9742b")),
 "Brutus Monstertruck":   ("modern", BLACK, CHAR, CHAR, ALU, dict(seats=5, wheel=3, dials="five", face="d9dad6", shift="auto", start=True, screen=False, seat="bucket", span="stack", stitch="b0262b")),
 "Brutus BR9":            ("luxury", CHAR, BEIGE, BEIGE, WALNUT, dict(seats=5, wheel=4, dials="wide", shift="auto", screen=False, full_wood=True, lcd="4fd0b0")),
 "Bartoli Serpent":       ("sport", BLACK, BLACK, "8a5a32", ALU, dict(seats=4, wheel=3, dials="twin", pods=3, seat="bucket", lit="d0402c", screen=False, span="stack", insert="744a28")),
 "Kronstadt Atrocity":    ("luxury", BLACK, GREY, BLACK, MAPLE, dict(seats=5, wheel=4, dials="trio", shift="jgate", seat="bucket", screen=False, span="stack", insert="3a3c40")),
 "Berkshire L6-S":        ("luxury", GREEN, TAN, TAN, WALNUT, dict(seats=4, wheel=3, rim=WALNUT, dials="five", row=2, clock=True, shift="stick", screen=False, door_wood=True)),
 "Eisenach Batwing":      ("sport", BLACK, CHAR, LGREY, BLACK, dict(seats=4, wheel=3, dials="twin", red=True, screen=False, cant=True, span="stack", shift="stick", lit="d9742b", seat="bucket", switches=True)),
 "Kronstadt President":   ("luxury", BLACK, "b9a888", "b9a888", WALNUT, dict(seats=4, wheel=4, dials="trio", shift="jgate", clock=True, screen=True, full_wood=True, door_wood=True)),
 "Schroder Predator":     ("sport", BLACK, BLACK, CHAR, ALU, dict(seats=4, wheel=3, dials="five", shift="stick", seat="bucket", screen=False, span="stack", insert="26282b")),
 "Eisenach Formula":      ("sport", BLACK, CHAR, "3b2a24", CARBON, dict(seats=5, wheel=3, dials="twin", red=True, hood_screen=True, hud=True, shift="paddle", lit="d9742b", seat="bucket", stitch="1c4fa8")),
 "Kronstadt Trackster":   ("race", BLACK, CHAR, BLACK, CARBON, dict(seats=2, wheel=3, flat=True, dials="twin", clock=True, shift="paddle", seat="race", screen=True)),
}

mat = lambda h: "mat:" + h
col = lambda h: "col:" + h
def shade(h, f): return "".join(f"{max(0, min(255, int(int(h[i:i + 2], 16) * f))):02x}" for i in (0, 2, 4))


class Cabin:
    def __init__(self, name, p):
        self.name, self.p, self.car = name, p, Car(p)
        self.dash, up, low, seat, trim, self.o = STYLE[name]
        self.up, self.low, self.seat_col, self.low_dark = mat(up), mat(low), mat(seat), mat(shade(low, .62))
        self.trim = col(trim); self.trim_hex = trim; self.upper_hex = up; self.seat_hex = seat
        self.carpet = mat(shade(low, .38)); self.lining = mat(shade(low if self.dash == "luxury" else GREY, 1.1) if self.dash != "race" else CHAR)
        m = self.m = p["k"]; car, L, H, W = self.car, p["L"], p["H"], p["W"]
        car.stations(); self.L, self.H, self.W = L, H, W
        self.open = p["kind"] == "roadster"
        self.side = -1 if p.get("drive", "L") == "L" else 1
        self.ws = p["ws"] * L; self.bw = (p["cockpit"][1] if self.open else p["bw"]) * L
        if self.open:
            self.eye_u = p["ws"] * L + (p.get("screen_len", .07) * L) + .42 * m
            ceil = car.top(self.ws) + p.get("screen_h", .25) * H + .06 * m
        else:
            self.eye_u = p["rf"] * L + (.16 if p["ws"] < .30 else .30) * m
            ceil = car._gh_roof(self.eye_u)
        self.eye_u = max(self.eye_u, self.ws + .82 * m); self.belt = car.top(self.eye_u)
        self.eye_y = min(self.belt + .55 * (ceil - self.belt), ceil - .13 * m)
        if self.open: self.eye_y = max(self.eye_y, car.bottoms(.5 * (self.ws + self.bw))[0] + .68 * m)
        self.eye_x = self.side * .205 * W / 1.08
        self.eye = np.array([self.eye_x, self.eye_y, self.eye_u])
        cu = self.eye_u + .22 * m                                                # the camera sits a little behind the driver's eyes
        roof = 1e9 if self.open else car._gh_roof(min(cu, .97 * self.bw)) - .075 * m
        self.cam = np.array([self.eye_x * .80, min(self.eye_y + .035 * m, roof), cu]); yaw, pitch = -self.side * math.radians(-8), math.radians(-13)
        cy, sy, cp, sp = math.cos(yaw), math.sin(yaw), math.cos(pitch), math.sin(pitch)
        self.view = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]) @ np.array([[1, 0, 0], [0, cp, -sp], [0, sp, cp]])
        self.floor = max(car.bottoms(.5 * (self.ws + self.bw))[0] + .02 * m, self.eye_y - .98 * m)
        self.face_u = max(self.ws + .16 * m, self.eye_u - .68 * m)                    # dashboard face
        self.dash_y = min(max(car.top(self.ws) + .015 * m, self.eye_y - .27 * m), self.eye_y - .19 * m)
        self.mb = MB(); self.mid = np.array([0, .5 * (self.floor + self.eye_y), .5 * (self.face_u + self.bw)])
        self.needles = []

    # ---- helpers
    def q(self, a, b, c, d, tag, isl=1, to=None):
        """four-cornered face that looks towards the driver (or the given point)"""
        a, b, c, d = (np.asarray(v, float) for v in (a, b, c, d)); to = self.eye if to is None else np.asarray(to)
        n = np.cross(b - a, c - a) + np.cross(c - a, d - a)
        if n @ (to - .25 * (a + b + c + d)) < 0: b, d = d, b
        self.mb.quad(a, b, c, d, tag, isl)
    def bx(self, x, y, u, w, h, d, tag, isl=2, taper=1.0):
        box(self.mb, (x - w / 2, y - h / 2, u - d / 2), (x + w / 2, y + h / 2, u + d / 2), tag, isl)
    def inner(self, u):
        """(x, y) of the door top's inner edge, and of the window sill"""
        r = self.car.section(u); g = self.car.half_w(u) * self.p.get("gh_inset", .90)
        return r[8], (g, self.car.top_y_at(u, g))
    def disc(self, c, r, tag, ax, ay, isl=3, n=18, lift=0.0, r0=0.0):
        """flat round face; ax, ay span its plane"""
        c = np.asarray(c, float) + np.cross(ax, ay) * lift
        for i in range(n):
            a, b = 2 * math.pi * i / n, 2 * math.pi * (i + 1) / n
            da, db = (ax * math.cos(t) + ay * math.sin(t) for t in (a, b))
            if r0: self.mb.quad(c + da * r0, c + da * r, c + db * r, c + db * r0, tag, isl)
            else: self.mb.tri(c, c + da * r, c + db * r, tag, isl)

    # ---- shell: roof lining and pillars straight from the body, then doors, floor, back
    def shell(self):
        car, m = self.car, self.m
        us = np.linspace(self.ws + .01 * m, self.bw - .005 * m, 22)
        if not self.open:
            g = MB(); car._greenhouse(g); g.extend(g.mirrored_x())
            for P, t, s in zip(g.P, g.T, g.S):
                if t == "glass" or 230 > s >= 23: continue
                self.mb.P.append(P[[0, 2, 1]]); self.mb.T.append(self.lining if t != "trim" else mat(BLACK)); self.mb.S.append(s + 100)
        body = self.o.get("bare", False)
        for sd in (-1, 1):
            prev = None
            for u in us:
                (xi, yi), (xo, yo) = self.inner(u); xi = min(xi, xo - .02 * m)
                h = yi - self.floor
                pts = [(xo, yo + .004 * m), (xi, yi + .012 * m), (xi - .012 * m, yi - .03 * m), (xi - .015 * m, yi - .24 * h), (xi - .02 * m, yi - .34 * h), (xi - .035 * m, yi - .62 * h), (xi - .02 * m, self.floor)]
                ring = [np.array([sd * x, y, u]) for x, y in pts]
                if prev is not None:
                    tags = [self.up, self.up, self.low, self.trim if (self.dash != "race" and self.o.get('door_wood', self.dash != 'sport' or self.trim_hex == ALU)) else self.low, self.low, self.low_dark]
                    for i, t in enumerate(tags): self.q(prev[i], prev[i + 1], ring[i + 1], ring[i], t, 110 + i, to=(0, yi - .1 * m, u))
                prev = ring
            # armrest, pull, release handle, window crank or switches, speaker
            u0, u1 = self.face_u + .10 * m, min(self.eye_u + .22 * m, self.bw - .1 * m)
            (xi, yi), _ = self.inner(.5 * (u0 + u1)); x = sd * (xi - .05 * m); y = yi - .27 * m
            self.bx(x, y, .5 * (u0 + u1), .07 * m, .05 * m, u1 - u0, self.low if self.dash != "race" else self.up, 130)
            self.bx(x - sd * .01 * m, y + .03 * m, u0 + .12 * m, .035 * m, .012 * m, .14 * m, col(PIANO), 138)
            self.bx(sd * (xi - .03 * m), yi - .10 * m, u0 + .07 * m, .03 * m, .022 * m, .10 * m, col(ALU), 144)
            if self.dash in ("classic", "truck"): beam(self.mb, (x, y - .05 * m, u0 + .05 * m), (x, y - .12 * m, u0 + .12 * m), .014 * m, .014 * m, col(ALU), 150)
        # floor, firewall
        w = self.inner(self.eye_u)[0][0]
        self.q((-w, self.floor, self.ws), (w, self.floor, self.ws), (w, self.floor, self.bw), (-w, self.floor, self.bw), self.carpet, 160)
        self.q((-w, self.floor, self.ws + .02 * m), (w, self.floor, self.ws + .02 * m), (w, self.dash_y, self.ws + .02 * m), (-w, self.dash_y, self.ws + .02 * m), self.carpet, 161)
        # pedals
        for i, x in enumerate((-.10, 0.0, .11) if self.o.get("shift", "stick") in ("stick", "gate") else (-.02, .11)):
            self.bx(self.eye_x + x * m, self.floor + .16 * m, self.ws + .22 * m, .055 * m, .08 * m, .012 * m, col(ALU if self.dash in ("race", "sport") else BLACK), 162 + i)

    # ---- dashboard
    def dashboard(self):
        m, o = self.m, self.o; fu, y1 = self.face_u, self.dash_y; y0 = min(self.car.top(self.ws) + .004 * m, y1 + .05 * m)
        thin = self.dash in ("classic", "race"); trim = self.trim
        lip = .035 if thin else .055; band = {"classic": .17, "race": .05, "truck": .10, "sport": .055, "modern": .06, "luxury": .09}[self.dash] + (.06 if o.get("full_wood") else 0)
        prof = [(self.ws - .01 * m, y0, self.up), (fu - .11 * m, y1, self.up), (fu - .02 * m, y1 - .006 * m, self.up), (fu, y1 - lip * m, self.up),
                (fu - (.02 if thin else .012) * m, y1 - (lip + .02) * m, trim), (fu - .012 * m, y1 - (lip + .02 + band) * m, self.low if not thin else self.up),
                (fu + (.01 if thin else .05) * m, y1 - (lip + band + .06) * m, self.low if not thin else self.up), (fu - .10 * m, y1 - .42 * m, self.low_dark), (self.ws + .05 * m, y1 - .46 * m, None)]
        bend = {"race": 0, "classic": 0, "truck": .02, "sport": .09, "modern": .06, "luxury": .05}[self.dash] * m
        xs = [-1, -.85, -.6, -.35, -.12, .12, .35, .6, .85, 1]
        for i in range(len(prof) - 1):
            (ua, ya, tag), (ub, yb, _) = prof[i], prof[i + 1]
            for a, b in zip(xs, xs[1:]):
                span = o.get("span", "full"); base = tag
                if tag == trim and (span == "none" or (span == "stack" and abs(a + b) > .5)): tag = self.up
                def pt(t, u, y):
                    w = self.inner(max(u, self.ws + .01 * m))[0][0] if i else self.inner(self.ws + .01 * m)[1][0]
                    if u < self.ws: y = self.car.top_y_at(self.ws, abs(t) * w) + .003 * m
                    return (t * w, y, u + (bend * abs(t) ** 3 if u > self.ws + .03 * m else 0))
                self.q(pt(a, ua, ya), pt(b, ua, ya), pt(b, ub, yb), pt(a, ub, yb), tag, 200 + i); tag = base
        self.trim_y = y1 - (lip + .02 + band / 2) * m; self.trim_h = band * m
        # vents at both ends and in the middle
        w = self.inner(fu)[0][0]; rnd = o.get("vents", "rect") == "round"; yv = self.trim_y if self.dash != "race" else y1 - .05 * m
        spots = [(-.86 * w, .9), (.86 * w, .9)] + ([] if thin else [(-.075 * m, 1), (.075 * m, 1)])
        for x, k in spots:
            u = fu + (bend * abs(x / w) ** 3) + .004 * m
            X, Y = np.array([1., 0, 0]), np.array([0, 1., 0])
            if rnd:
                torus_ring(self.mb, (x, yv, u), (0, 0, 1), .036 * m, .005 * m, mat(CHAR), 220, 14, 5); self.disc((x, yv, u), .034 * m, mat("0b0b0c"), X, Y, 221)
                for r in (-.4, 0, .4): self.bx(x, yv + r * .034 * m, u + .002 * m, .056 * m, .004 * m, .006 * m, mat(GREY), 222)
            else:
                self.bx(x, yv, u, .125 * m, .062 * m, .012 * m, mat("0b0b0c"), 224)
                for r in (-.6, -.2, .2, .6): self.bx(x, yv + r * .031 * m, u + .008 * m, .115 * m, .005 * m, .006 * m, mat(GREY), 226)
        # glovebox line and a bright strip on the passenger's side
        px = -self.side * .5 * w
        if self.dash != "race": self.bx(px, y1 - (lip + band + .075) * m, fu + (.045 if not thin else .012) * m, .34 * m, .006 * m, .012 * m, mat("0b0b0c"), 232); self.bx(px, y1 - (lip + band + .10) * m, fu + (.044 if not thin else .012) * m, .05 * m, .014 * m, .014 * m, col(ALU), 234)
        if self.dash != "race":
            gy, gu, gw, gh = y1 - (lip + band + .135) * m, fu + (.03 if not thin else .0) * m, .40 * m, .15 * m                # glovebox lid: a raised panel with a dark gap
            f = lambda sx, sy, k, lift: (px + sx * gw / 2 * k, gy + sy * gh / 2 * k, gu + (-.045 * sy - .02) * m * (0 if thin else 1) + lift * m)
            self.q(f(-1, -1, 1, .022), f(1, -1, 1, .022), f(1, 1, 1, .022), f(-1, 1, 1, .022), mat("0b0b0c"), 233); self.q(f(-1, -1, .965, .026), f(1, -1, .965, .026), f(1, 1, .965, .026), f(-1, 1, .965, .026), self.low, 233)
            if not thin:                                       # airbag seam above the trim
                for dy in (-.008, -.012 - .5 * lip): self.bx(px, y1 + dy * m, fu + (.001 if dy > -.01 else .0025) * m, .34 * m, .0025 * m, .003 * m, mat("0b0b0c"), 235)
        for s in (-1, 1):                                      # demister slots and a speaker at each end of the dash top
            self.bx(s * .45 * w, y1 + .002 * m, fu - .13 * m, .42 * w, .004 * m, .018 * m, mat("0b0b0c"), 237)
            for k in range(5): self.bx(s * .86 * w, y1 + .002 * m, fu - .07 * m - k * .012 * m, .07 * m, .003 * m, .004 * m, mat("0b0b0c"), 238)
        if o.get("rivets"):
            for i in range(15): self.bx((i / 7 - 1) * .92 * w, y1 - (lip + .012) * m, fu + .003 * m, .009 * m, .009 * m, .005 * m, col(LGREY), 239)
        if o.get("grab"):
            beam(self.mb, (px - .15 * m, self.trim_y, fu + .055 * m), (px + .15 * m, self.trim_y, fu + .055 * m), .026 * m, .026 * m, mat(BLACK), 239)
            for s in (-1, 1): beam(self.mb, (px + s * .15 * m, self.trim_y, fu + .06 * m), (px + s * .15 * m, self.trim_y, fu - .01 * m), .026 * m, .026 * m, mat(BLACK), 239)
        if o.get("stitch"): self.bx(px, y1 - .022 * m, fu + .002 * m, .62 * w, .003 * m, .004 * m, mat(o["stitch"]), 236)

    def gauge(self, c, r, kind, Y, Z, size=1.0):
        """one dial: rim, face, marks; kind speed / tach gets a live needle"""
        X = np.array([1., 0, 0]); face = self.o.get("face", "0a0b0d"); dark = int(face[:2], 16) < 150
        ink = "lit:" + (self.o.get("lit", "e9ecef") if dark else "202225"); m = self.m
        torus_ring(self.mb, c + Z * .003 * m, Z, r * 1.04, r * .06, col(ALU if self.dash != "race" else STEEL), 240, 20, 4)
        self.disc(c, r, "lit:" + (shade(face, .78) if not dark else shade(face, .9)), X, Y, 241, 20, .001 * m)
        n = 12 if r > .04 * m else 6
        for i in range(n + 1):
            a = math.radians(225 - 270 * i / n); d = X * math.cos(a) + Y * math.sin(a); s = np.cross(Z, d); big = i % 2 == 0
            t = "lit:c62a22" if (kind == "tach" and i > n - 3) else ink; w, r0 = r * (.035 if big else .022), r * (.74 if big else .82)
            p = c + Z * .002 * m
            self.mb.quad(p + d * r0 - s * w, p + d * r * .93 - s * w, p + d * r * .93 + s * w, p + d * r0 + s * w, t, 242)
        self.needles.append((kind, c + Z * .004 * m, X, Y, Z, r))
        self.disc(c, r * .11, mat("0b0b0c"), X, Y, 244, 8, .005 * m)

    def cluster(self):
        """instruments in front of the driver, under a brow"""
        m, o = self.m, self.o; tilt = math.radians(14); Z = np.array([0, math.sin(tilt), math.cos(tilt)]); Y = np.array([0, math.cos(tilt), -math.sin(tilt)]); X = np.array([1., 0, 0])
        dials = o.get("dials", "twin"); flat = self.dash == "classic"
        cx = 0.0 if o.get("centre") else self.eye_x; R = .052 * m
        y = self.dash_y - (.055 if not flat else .115) * m + (.018 * m if self.dash in ("sport", "truck") else 0)
        c = np.array([cx, y, self.face_u + (.012 if not flat else -.002) * m])
        half = {"twin": .125, "trio": .165, "wide": .17, "five": .175, "single": .13, "digital": .12}[dials] * m
        box_h = .066 * m
        if not flat:
            # panel and brow
            pan = [c + X * sx * half + Y * sy * box_h for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
            self.q(*pan, mat("0b0b0c"), 250)
            arcs = [(cx, half + .012 * m)]
            power = 5.0 if o.get("big_box") or self.dash == "truck" else 2.6 if self.dash in ("modern", "luxury") else 2.0
            for ax, aw in arcs:
                n = 14; prev = None
                for i in range(n + 1):
                    t = math.pi * i / n; ct, st = math.cos(t), math.sin(t)
                    x = ax + aw * math.copysign(abs(ct) ** (2 / power), ct); h = (box_h * 1.25) * st ** (2 / power)
                    a = np.array([x, c[1] - .02 * m + h, c[2] - .10 * m]); b = np.array([x, c[1] - .02 * m + h, c[2] + .052 * m]); b2 = b + np.array([(ax - x) * .06, -.010 * m, .002 * m]); d2 = np.array([ax + (x - ax) * .94, a[1] - .012 * m, c[2]])
                    if prev:
                        ctr = np.array([ax, c[1] - .02 * m, c[2]])
                        self.q(prev[0], prev[1], b, a, self.up, 251, to=ctr + 50 * (0.5 * (a + b) - ctr)); self.q(prev[1], prev[2], b2, b, self.up, 252); self.q(prev[2], prev[3], d2, b2, mat("0b0b0c"), 253, to=ctr)
                    prev = (a, b, b2, d2)
            for sx in (-1, 1): self.bx(cx + sx * half * .98, c[1] - .035 * m, c[2] - .03 * m, .02 * m, .07 * m, .10 * m, self.up, 255)
        G = lambda dx, dy, r, k: self.gauge(c + X * dx * m + Y * dy * m + Z * .003 * m, r * m, k, Y, Z)
        k = 1.18 if flat else 1.0
        if dials == "twin": G(-.066 * k, 0, .054 * k, "tach"); G(.066 * k, 0, .054 * k, "speed"); G(0, -.030, .017, "fuel")
        elif dials == "trio": G(-.112, -.004, .040, "tach"); G(0, .002, .055, "speed"); G(.112, -.004, .040, "fuel")
        elif dials == "wide": G(-.075, 0, .058, "speed"); G(.045, 0, .046, "tach"); G(.128, .018, .024, "fuel"); G(.128, -.034, .024, "temp")
        elif dials == "five": G(-.058, .004, .050, "tach"); G(.058, .004, .050, "speed"); G(-.140, .016, .025, "fuel"); G(.140, .016, .025, "temp"); G(0, -.036, .016, "oil")
        elif dials == "single": G(-.02, 0, .058, "tach"); G(.082, .004, .036, "speed")
        else:                                                      # digital: a lit screen, shift lights above it
            self.bx(cx, c[1], c[2] + .006 * m, .21 * m, .085 * m, .010 * m, col(PIANO), 256)
            f = c[2] + .0125 * m
            self.display = frame(X, Y, Z, np.array([cx, c[1], f + .002 * m]))
            G(0, -.075, .022, "tach")
        # extra dials along the dash, in pods on top, a clock
        for i in range(o.get("row", 0)):
            x = -self.side * (.03 + .068 * i) * m
            self.gauge(np.array([x, self.trim_y + .008 * m, self.face_u + .004 * m]), .026 * m, ("fuel", "temp", "oil", "volt")[i % 4], np.array([0, 1., 0]), np.array([0, 0, 1.]))
        n = o.get("pods", 0)
        for i in range(n):
            x = (i - (n - 1) / 2) * .095 * m; p = np.array([x, self.dash_y + .028 * m, self.face_u - .06 * m])
            ellipsoid(self.mb, p - Z * .028 * m, .042 * m, .040 * m, .045 * m, self.up, 262, 12, 8); self.gauge(p + Z * .018 * m, .030 * m, ("temp", "oil", "fuel")[i % 3], Y, Z)
        if o.get("clock"):
            p = np.array([0, self.trim_y + .002 * m, self.face_u + .012 * m]); ellipsoid(self.mb, p, .024 * m, .024 * m, .007 * m, mat(CHAR), 264, 14, 6); ellipsoid(self.mb, p + np.array([0, 0, .003 * m]), .020 * m, .020 * m, .007 * m, "lit:cfd3d6", 265, 14, 6)
            self.bx(0, p[1] + .005 * m, p[2] + .012 * m, .002 * m, .012 * m, .001 * m, mat(BLACK), 266); self.bx(.005 * m, p[1], p[2] + .012 * m, .010 * m, .002 * m, .001 * m, mat(BLACK), 267)
        if o.get("hud"):                                         # faint green figures reflected in the screen
            for i in range(3): self.bx(self.eye_x + (i - 1) * .022 * m, self.dash_y + .06 * m, self.face_u - .12 * m, .014 * m, .003 * m, .001 * m, "lit:46c46a", 268)

    # ---- the middle: stack, tunnel, gear lever
    def console(self):
        m, o = self.m, self.o; fu = self.face_u; tw = o.get("tunnel", .22) * m; top = max(self.floor + .27 * m, self.dash_y - .50 * m); back = self.eye_u + .30 * m
        if self.p["k"] > .5 and self.dash == "truck": top += .05 * m
        race = self.dash == "race"
        if race: tw *= .75
        self.bx(0, .5 * (self.floor + top), .5 * (fu + back), tw, top - self.floor, back - fu, self.low if not race else self.up, 300)
        self.bx(0, top + .003 * m, .5 * (fu + back) - .04 * m, tw * .82, .006 * m, (back - fu) * .62, self.trim, 306)
        if not (self.dash == "classic" and not o.get("console")) and not race:
            w = .125 * m; y_t = self.trim_y - self.trim_h * .5 - .012 * m; y_b = top; u_t, u_b = fu + (.055 if self.dash != "classic" else .015) * m, fu + (.055 if o.get("upright") else .17) * m
            f = lambda x, t, lift=0.0: np.array([x * m, y_t + (y_b - y_t) * t, u_t + (u_b - u_t) * t + lift * m - (self.side * x * .30 * m if o.get("cant") else 0)])
            self.q(f(-.125, 0), f(.125, 0), f(.115, 1), f(-.115, 1), self.up if self.dash != "luxury" else self.trim, 310)
            for sx in (-1, 1): self.q(f(sx * .125, 0), f(sx * .115, 1), (sx * .115 * m, y_b, fu - .05 * m), (sx * .125 * m, y_t, fu - .05 * m), self.up, 311, to=(sx * m, y_b, u_b))
            def plate(x0, x1, t0, t1, tag, lift=.004): self.q(f(x0, t0, lift), f(x1, t0, lift), f(x1, t1, lift), f(x0, t1, lift), tag, 312)
            if o.get("screen", True):
                plate(-.098, .098, .03, .48, col(PIANO)); plate(-.086, .086, .06, .42, "lit:1c3550", .006); plate(-.08, .02, .10, .24, "lit:2f6a4e", .007); plate(-.02, .01, .10, .38, "lit:c9b45a", .008); plate(.035, .08, .12, .20, "lit:cfd8df", .008)
            else:
                plate(-.09, .09, .06, .28, col(PIANO)); plate(-.06, .06, .10, .18, "lit:" + shade(o.get("lit", "d98a3a"), .8), .006)
                for i in range(6): plate(-.078 + i * .027, -.057 + i * .027, .21, .26, mat(GREY), .007)
            X = np.array([1., 0, 0]); ax = f(0, 0) - f(0, 1); ax /= np.linalg.norm(ax); Zf = np.cross(X, ax)
            for x in (-.07, 0, .07):                             # heater controls
                p = f(x, .66, .006); self.disc(p, .024 * m, col(shade(self.trim_hex, .8) if self.dash != "luxury" else BLACK), X, ax, 314, 14, .010 * m); self.disc(p, .026 * m, mat("0b0b0c"), X, ax, 315, 14, .004 * m); self.bx(*(p + Zf * .013 * m + ax * .012 * m), .003 * m, .014 * m, .002 * m, "lit:e9ecef", 316)
            for i in range(5): plate(-.09 + i * .038, -.062 + i * .038, .84, .92, mat(BLACK if self.dash == "luxury" else GREY), .006)
        if o.get("switches"):
            for i in range(6): p = (-.055 + i * .022) * m; self.bx(p, self.trim_y - .035 * m - (.02 * m if race else 0), fu + .010 * m, .006 * m, .022 * m, .020 * m, col(ALU), 320 + i % 3)
        if o.get("start"): p = np.array([-self.side * .09 * m, self.trim_y - .03 * m, fu + .012 * m]); self.disc(p, .018 * m, "lit:b3221d", np.array([1., 0, 0]), np.array([0, 1., 0]), 324, 14, .004 * m); torus_ring(self.mb, p, (0, 0, 1), .020 * m, .004 * m, col(ALU), 325, 14, 4)
        if o.get("arch"):                                       # stack rises into the dash in a soft curve, veneered like the rest
            n = 12; y0a = self.trim_y - self.trim_h * .5 - .014 * m; ua = fu + .058 * m; c0 = np.array([0, y0a, ua]); P = lambda a, k=1.0: c0 + np.array([math.cos(a) * .125 * m * k, math.sin(a) * .060 * m * k, -.012 * m * math.sin(a)])
            for i in range(n):
                a, b = math.pi * i / n, math.pi * (i + 1) / n
                self.q(c0, P(a), P(b), c0, self.trim, 317); self.q(P(a), P(b), P(b) - (0, 0, .05 * m), P(a) - (0, 0, .05 * m), self.trim, 318, to=np.array([0, 99, ua])); beam(self.mb, P(a, 1.02) + (0, 0, .002 * m), P(b, 1.02) + (0, 0, .002 * m), .005 * m, .005 * m, col(ALU), 319)
            self.bx(0, y0a + .020 * m, ua + .002 * m, .11 * m, .032 * m, .010 * m, mat("0b0b0c"), 319)
            for q in (-.6, 0, .6): self.bx(0, y0a + (.020 + q * .014) * m, ua + .008 * m, .10 * m, .003 * m, .004 * m, mat(GREY), 319)
        if o.get("lcd"): self.bx(0, self.dash_y - .018 * m, fu + .004 * m, .085 * m, .024 * m, .006 * m, col(PIANO), 326); self.bx(0, self.dash_y - .018 * m, fu + .0075 * m, .055 * m, .010 * m, .002 * m, "lit:" + o["lcd"], 327)
        if o.get("vvents"):
            for s in (-1, 1):
                self.bx(s * .155 * m, self.trim_y - .085 * m, fu + .045 * m, .045 * m, .13 * m, .035 * m, mat("0b0b0c"), 328)
                for k in range(4): self.bx(s * (.155 + (k - 1.5) * .010) * m, self.trim_y - .085 * m, fu + .064 * m, .003 * m, .12 * m, .004 * m, mat(GREY), 329)
        if o.get("grabs"):
            for s in (-1, 1): beam(self.mb, (s * tw * .56, top + .02 * m, fu + .30 * m), (s * tw * .56, self.trim_y - self.trim_h * .5 - .05 * m, fu + .09 * m), .022 * m, .028 * m, self.trim if self.dash == "sport" else mat(BLACK), 321)
        for i in range(o.get("console_row", 0)): self.gauge(np.array([(i - .5) * .085 * m, top + .085 * m, fu + .135 * m]), .034 * m, ("oil", "volt")[i % 2], np.array([0, .94, -.34]), np.array([0, .34, .94]))
        # gear lever: a manual's is its own mesh, so it can move through the gate
        su = fu + .30 * m; kind = o.get("shift", "stick"); self.manual = kind in ("stick", "gate"); self.lever = MB(); self.lever_c = np.array([0, top + .004 * m, su]); self.knob = 0.0
        if self.manual:
            if kind == "gate":
                self.bx(0, top + .008 * m, su, .085 * m, .006 * m, .095 * m, col(ALU), 330)
                for x in (-.022, 0, .022): self.bx(x * m, top + .012 * m, su, .007 * m, .002 * m, .075 * m, mat("050506"), 331)
                self.bx(0, top + .012 * m, su, .050 * m, .002 * m, .007 * m, mat("050506"), 332)
            else: ellipsoid(self.lever, (0, .004 * m, 0), .045 * m, .040 * m, .055 * m, mat(BLACK), 333, 10, 6)
            tall = (.21 if o.get("tall") else .17 if self.dash in ("truck", "classic") else .135) * m; self.knob = tall + .012 * m
            beam(self.lever, (0, 0, 0), (0, tall, 0), .011 * m, .011 * m, col(ALU), 334); ellipsoid(self.lever, (0, self.knob, 0), .023 * m, .025 * m, .023 * m, col(WALNUT if o.get("rim") == WALNUT else ALU if self.dash in ("sport", "race") else BLACK), 335, 10, 8)
        elif kind == "jgate":                                   # automatic with a stepped, open selector slot
            self.bx(0, top + .006 * m, su, .105 * m, .010 * m, .17 * m, self.trim, 336); self.bx(.016 * m, top + .012 * m, su, .010 * m, .002 * m, .13 * m, mat("050506"), 337); self.bx(-.018 * m, top + .012 * m, su + .02 * m, .010 * m, .002 * m, .075 * m, mat("050506"), 337); self.bx(0, top + .012 * m, su + .060 * m, .040 * m, .002 * m, .010 * m, mat("050506"), 337)
            beam(self.mb, (.016 * m, top, su + .02 * m), (.016 * m, top + .085 * m, su + .02 * m), .010 * m, .010 * m, col(ALU), 338); ellipsoid(self.mb, (.016 * m, top + .095 * m, su + .02 * m), .022 * m, .024 * m, .028 * m, col(BLACK if self.trim_hex != WALNUT else WALNUT), 338, 10, 8)
        elif kind == "dial":                                    # automatic picked with a round knob
            self.bx(0, top + .006 * m, su, .105 * m, .010 * m, .17 * m, self.trim, 336); ellipsoid(self.mb, (0, top + .012 * m, su), .036 * m, .026 * m, .036 * m, col(ALU), 337, 14, 8); self.bx(0, top + .039 * m, su - .012 * m, .004 * m, .002 * m, .018 * m, col(BLACK), 338)
        elif kind == "auto":
            self.bx(0, top + .006 * m, su, .085 * m, .010 * m, .16 * m, col(PIANO), 336); beam(self.mb, (0, top, su), (0, top + .085 * m, su - .012 * m), .014 * m, .018 * m, col(ALU), 337); self.bx(0, top + .10 * m, su - .014 * m, .045 * m, .040 * m, .055 * m, self.up, 338)
        else:
            for i in range(3): self.bx(0, top + .012 * m, su - .05 * m + i * .05 * m, .045 * m, .014 * m, .030 * m, col(ALU if i else "a3181d"), 339)
        if o.get("low_range"): beam(self.mb, (.05 * m, top, su + .13 * m), (.05 * m, top + .07 * m, su + .14 * m), .012 * m, .012 * m, col(ALU), 340); ellipsoid(self.mb, (.05 * m, top + .08 * m, su + .14 * m), .016 * m, .018 * m, .016 * m, col(BLACK), 341)
        if o.get("key"): self.bx(0, top + .008 * m, su + .12 * m, .04 * m, .010 * m, .05 * m, mat(CHAR), 342); self.bx(0, top + .025 * m, su + .12 * m, .008 * m, .035 * m, .024 * m, col(BLACK), 343)
        # handbrake, cup holders, centre armrest
        if self.p["k"] < .5 and kind != "column": beam(self.mb, (-self.side * .055 * m, top + .01 * m, su + .24 * m), (-self.side * .055 * m, top + .05 * m, su + .08 * m), .020 * m, .022 * m, self.up, 344)
        if not race and self.dash != "classic": self.bx(0, top + .06 * m, back - .10 * m, tw * .72, .10 * m, .26 * m, self.low, 350)

    # ---- seats
    def seat(self, x, u, kind, w=.50, depth=.48):
        """u = where the back meets the cushion"""
        m, t = self.m, self.seat_col; sew = mat(shade(self.seat_hex, .72)); yc = self.floor + (.30 if self.p["k"] < .5 else .36) * m
        yc = min(yc, self.eye_y - .72 * m) if self.eye_y - .72 * m > self.floor + .08 * m else self.floor + .03 * m
        top = min(self.eye_y - .12 * m, yc + .62 * m); W = w * m
        def slab(p0, p1, wa, wb, th, tag, isl):
            p0, p1 = np.array([x, *p0]), np.array([x, *p1]); d = p1 - p0; d /= np.linalg.norm(d); n = np.array([0, d[2], -d[1]]) if d[1] < .5 else np.array([0, -d[2], d[1]]); n = -n if d[1] >= .5 else n
            X = np.array([1., 0, 0]); A = [p0 - X * wa / 2, p0 + X * wa / 2, p1 + X * wb / 2, p1 - X * wb / 2]; B = [a - n * th for a in A]; mid = sum(A + B) / 8
            for f in ((A[0], A[1], A[2], A[3]), (B[0], B[1], B[2], B[3]), (A[0], A[1], B[1], B[0]), (A[1], A[2], B[2], B[1]), (A[2], A[3], B[3], B[2]), (A[3], A[0], B[0], B[3])): self.q(*f, tag, isl, to=mid + 40 * (sum(f) / 4 - mid))
        slab((yc, u), (yc + .05 * m, u - depth * m), W, W * .92, (.13 if yc - self.floor > .1 * m else .07) * m, t, 360)
        slab((yc - .02 * m, u - .02 * m), (top, u + .13 * m), W, W * (.80 if kind != "race" else .62), .11 * m if kind != "race" else .06 * m, t, 366)
        if self.o.get("insert"):                                # contrasting middle panel
            ins = mat(self.o["insert"]); slab((yc + .012 * m, u - .02 * m), (yc + .058 * m, u - (depth - .05) * m), W * .56, W * .54, .02 * m, ins, 392); slab((yc + .02 * m, u - .032 * m), (top - .03 * m, u + .112 * m), W * .54, W * .44, .02 * m, ins, 398)
        for i in (-1, 0, 1): self.bx(x + i * W * .17, .5 * (yc + top), u + .040 * m, .006 * m, (top - yc) * .55, .006 * m, sew, 372)
        if kind in ("bucket", "race"):
            for sx in (-1, 1): beam(self.mb, (x + sx * W * .46, yc + .04 * m, u - .03 * m), (x + sx * W * .40, yc + .42 * m, u + .05 * m), .07 * m, .09 * m, t if kind == "bucket" else col(CARBON), 374); beam(self.mb, (x + sx * W * .46, yc + .03 * m, u - .04 * m), (x + sx * W * .44, yc + .07 * m, u - .42 * m), .07 * m, .07 * m, t if kind == "bucket" else col(CARBON), 380)
        if kind != "low" and self.side * x > 0: return              # the driver's own headrest would sit in front of the camera
        if kind == "race":
            for sx in (-1, 1): self.bx(x + sx * W * .22, top + .02 * m, u + .06 * m, .06 * m, .012 * m, .09 * m, mat("050506"), 386)
            if self.o.get("harness"):
                for sx in (-1, 1): beam(self.mb, (x + sx * .075 * m, top, u + .108 * m), (x + sx * .06 * m, yc + .14 * m, u - .005 * m), .05 * m, .006 * m, mat(self.o["harness"]), 388)
        elif kind != "low": self.bx(x, top + .075 * m, u + .155 * m, .26 * m, .15 * m, .07 * m, t, 390)

    def seats(self):
        m, o = self.m, self.o; kind = o.get("seat", "comfort"); u = self.eye_u + .13 * m
        for s in (-1, 1): self.seat(s * abs(self.eye_x), u, kind)
        n = o["seats"]; w = self.inner(min(self.eye_u + .5 * m, self.bw - .02 * m))[0][0]; shelf_y = lambda uu: self.car.top(uu) + .006 * m
        ru = min(self.car.ur + .10 * m, self.bw - .26 * m); rear = n > 2; self.count = 2; rests = self.dash != "classic"
        if rear and ru - u < .36 * m: ru = min(u + .36 * m, self.bw - .16 * m)
        if n == 7: ru = min(ru, u + .95 * m)
        def row(ru, n, front):
            keep, self.eye_y = self.eye_y, self.eye_y - .06 * m; depth = min(.48, max((ru - front) / m - .13, .20)); wr = self.inner(min(ru, self.bw - .02 * m))[0][0]; hy = max(min(self.eye_y - .03 * m, self.belt + .12 * m), self.eye_y - .07 * m)
            if n == 3:
                self.seat(0, ru, "low", 2 * wr / m * .90, depth); xs = (-.58, 0, .58)
                for s in (-1, 1): self.bx(s * wr * .30, hy - .22 * m, ru + .03 * m, .010 * m, .30 * m, .010 * m, mat(shade(self.seat_hex, .6)), 401)         # three places
            else:
                sw = min(.50, wr / m * .86)
                for s in (-1, 1): self.seat(s * wr * .49, ru, "low", sw, depth)
                xs = (-.49, .49)
                if o.get("rear_console"): self.bx(0, self.floor + .22 * m, ru - .16 * m, .12 * m, .44 * m, .60 * m, self.trim, 402)
            if rests:
                for x in xs: self.bx(x * wr, hy, ru + .16 * m, .21 * m, .11 * m, .06 * m, self.seat_col, 400)
            self.count += n; self.eye_y = keep
        if rear: row(ru, 2 if n == 4 else 3, u)
        if n == 7: r3 = min(ru + .80 * m, self.bw - .20 * m); row(r3, 2, ru); ru = r3
        assert self.count == n, (self.name, self.count, n)
        if o.get("hoop") or o.get("brace"):
            hu = (u + .30 * m) if o.get("hoop") else min(u + .55 * m, self.bw - .1 * m); hw = self.inner(hu)[0][0] - .05 * m; hy = self.car._gh_roof(hu) - .07 * m if o.get("hoop") else self.belt + .02 * m; wt = hw * (.74 if o.get("hoop") else 1); tag = mat(BLACK) if o.get("hoop") else col(ALU)
            for s in (-1, 1): beam(self.mb, (s * hw, self.floor, hu), (s * wt, hy, hu), .04 * m, .04 * m, tag, 403)
            beam(self.mb, (-wt, hy, hu), (wt, hy, hu), .04 * m, .04 * m, tag, 404)
        if o.get("sill"):                                       # bare alloy tub: wide sills beside the seats
            for s in (-1, 1): self.bx(s * (w - .06 * m), self.floor + .15 * m, .5 * (self.face_u + u), .13 * m, .30 * m, u - self.face_u + .2 * m, col(ALU), 405)
        u0 = ru + .10 * m if rear else u + .24 * m; u0 = min(u0, self.bw - .04 * m); us = np.linspace(u0, self.bw, 5)
        for a, b in zip(us, us[1:]):
            wa, wb = self.inner(a)[0][0], self.inner(b)[0][0]
            self.q((-wa, shelf_y(a), a), (wa, shelf_y(a), a), (wb, shelf_y(b), b), (-wb, shelf_y(b), b), self.up if self.dash != "race" else self.carpet, 406, to=(0, 99, a))
        wa = self.inner(u0)[0][0]; self.q((-wa, self.floor, u0), (wa, self.floor, u0), (wa, shelf_y(u0), u0), (-wa, shelf_y(u0), u0), self.carpet, 407)

    # ---- steering wheel: its own mesh so it can turn. Built facing +z, radius in metres
    def steering(self):
        m, o = self.m, self.o; mb = MB(); R = {"truck": .200, "classic": .195, "race": .165, "sport": .180}.get(self.dash, .188) * m; rim = o.get("rim", self.upper_hex if self.dash != "race" else "1b1b1d")
        wood = rim == WALNUT; flat = o.get("flat"); n = 32; r = .0125 * m if wood or self.dash == "classic" else .016 * m; prev = None; spoke = col(ALU) if wood or self.dash in ("sport", "race") else mat(shade(self.upper_hex, 1.25))
        for i in range(n + 1):                                    # rim, with a flat bottom if asked for
            a = 2 * math.pi * i / n; x, y = R * math.cos(a), R * math.sin(a)
            if flat: y = max(y, -.80 * R)
            d = np.array([math.cos(a), math.sin(a), 0]); ring = [np.array([x, y, 0]) + (d * math.cos(b) + np.array([0, 0, 1.]) * math.sin(b)) * r for b in np.linspace(0, 2 * math.pi, 7)]
            if prev:
                tag = col(rim) if wood else mat(rim)
                if o.get("full_wood"): tag = col(WALNUT) if (i % 16) in (5, 6, 7, 8, 9, 10, 11, 12) else mat(BLACK)      # wood above and below, leather where the hands go
                if o.get("stitch") and i in (8, 9): tag = mat(o["stitch"])
                for j in range(6): mb.quad(prev[j], ring[j], ring[j + 1], prev[j + 1], tag, 500)
            prev = ring
        angles = {2: (0, 180), 3: (0, 180, 270), 4: (12, 168, 235, 305)}[o.get("wheel", 3)]
        if self.dash == "classic" and o.get("wheel") == 3: angles = (30, 150, 270)
        for a in angles:
            d = np.array([math.cos(math.radians(a)), math.sin(math.radians(a)), 0]); beam(mb, d * .04 * m - np.array([0, 0, .012 * m]), d * (R * (.80 if flat and a == 270 else .985)) - np.array([0, 0, .002 * m]), (.034 if not wood else .022) * m, .008 * m, spoke, 510)
            if wood or o.get('drilled'):
                for k in (.45, .62, .78): c = d * R * k + np.array([0, 0, -.0 * m]); ellipsoid(mb, c, .006 * m, .006 * m, .006 * m, mat("0b0b0c"), 516, 6, 4)
        hub = {"classic": .034, "race": .034, "sport": .056, "modern": .064, "luxury": .066, "truck": .066}[self.dash] * m
        ellipsoid(mb, (0, 0, -.004 * m), hub, hub * (.92 if self.dash != "truck" else .75), .022 * m, mat(self.upper_hex), 520, 16, 8)
        torus_ring(mb, (0, 0, .015 * m), (0, 0, 1), hub * .30, hub * .035, col(ALU), 521, 14, 4)
        if self.dash in ("modern", "luxury"):
            for s in (-1, 1):
                for k in (0, 1): box(mb, (s * .092 * m - .012 * m, (.006 - .022 * k) * m, .002 * m), (s * .092 * m + .012 * m, (.020 - .022 * k) * m, .010 * m), mat(GREY), 524 + k)
        if o.get("shift") == "paddle":
            for s in (-1, 1): box(mb, (s * .105 * m - .022 * m, -.02 * m, -.034 * m), (s * .105 * m + .022 * m, .075 * m, -.028 * m), col(CARBON if self.dash == "race" else ALU), 528)
        self.wheel_c = np.array([self.eye_x, self.eye_y - (.335 if self.dash != "race" else .30) * m, self.eye_u - .47 * m]); self.wheel_R = R
        # column and stalks stay put
        t = math.radians(24 if self.dash != "truck" else 34); self.wheel_t = t; Z = np.array([0, math.sin(t), math.cos(t)]); beam(self.mb, self.wheel_c - Z * .02 * m, self.wheel_c - Z * .30 * m, .075 * m, .065 * m, self.up, 530)
        for s in (-1, 1): beam(self.mb, self.wheel_c - Z * .055 * m, self.wheel_c - Z * .055 * m + np.array([s * .15 * m, .02 * m, 0]), .013 * m, .013 * m, mat(BLACK), 536)
        return mb

    # ---- overhead: mirror, visors, lamp; roll cage
    def overhead(self):
        m, car = self.m, self.car
        if self.open:
            u = self.ws + self.p.get("screen_len", .07) * self.L * .93; y = car.top(self.ws) + self.p.get("screen_h", .25) * self.H * .93
        else:
            u = max(self.p["rf"] * self.L - .02 * m, self.ws + .2 * m); y = car._gh_roof(u) - .035 * m
        y -= .045 * m; u += .05 * m
        self.bx(0, y, u, .235 * m, .064 * m, .022 * m, mat(BLACK), 600); self.bx(0, y, u + .0125 * m, .215 * m, .048 * m, .002 * m, col("93a6b4"), 606); beam(self.mb, (0, y + .02 * m, u), (0, y + .075 * m, u - .05 * m), .014 * m, .014 * m, mat(BLACK), 612)
        if not self.open and self.dash != "race" and not self.p.get("targa"):
            for s in (-1, 1): self.bx(s * abs(self.eye_x), car._gh_roof(u + .02 * m) - .012 * m, u + .03 * m, .36 * m, .014 * m, .13 * m, self.lining, 618)
            self.bx(0, car._gh_roof(self.eye_u) + .006 * m, self.eye_u - .02 * m, .16 * m, .016 * m, .09 * m, "lit:cfcabb", 624)
        if self.o.get("cage"):
            tag = col("c9ccd0"); r = .034 * m; uf, ur = self.ws + .10 * m, min(self.eye_u + .42 * m, self.bw - .05 * m); W = lambda u: self.inner(u)[0][0] - .02 * m; hi = lambda u: car._gh_roof(u) - .05 * m; ub = self.p["rf"] * self.L
            wt = abs(self.car.half_w(ub)) * .90 - self.p.get("tumble", .33) * (hi(ub) - car.top(ub)) - .05 * m; pts = []
            for s in (-1, 1):
                A, B, C, D = (s * W(uf), self.floor, uf), (s * wt, hi(ub), ub + .02 * m), (s * wt, hi(ur), ur), (s * W(ur), self.floor, ur)
                beam(self.mb, (s * W(uf), self.dash_y - .1 * m, uf), B, r, r, tag, 640); beam(self.mb, B, C, r, r, tag, 646); beam(self.mb, C, D, r, r, tag, 652)
                self_y = self.floor + .30 * m; beam(self.mb, (s * W(self.face_u), self_y, self.face_u + .05 * m), (s * W(ur), self_y + .12 * m, ur), r, r, tag, 658)
            beam(self.mb, (-wt, hi(ub), ub + .02 * m), (wt, hi(ub), ub + .02 * m), r, r, tag, 664); beam(self.mb, (-wt, hi(ur), ur), (wt, hi(ur), ur), r, r, tag, 670); beam(self.mb, (-wt, hi(ur), ur), (W(ur), self.floor + .2 * m, ur), r, r, tag, 676)

    def build(self):
        self.shell(); self.dashboard(); self.cluster(); self.console(); self.seats(); wheel = self.steering(); self.overhead()
        return self.mb, wheel, self.lever


def hand(glove):
    """a right hand closed round a rim that runs along y through the origin; the wrist leaves outwards (+x), down and back (+z). Metres"""
    mb = MB(); skin = mat("9c6a4c") if not glove else mat("26272a"); back = skin if not glove else mat("b3261f"); R = .0265
    for i, y in enumerate((-.034, -.0115, .011, .0325)):         # fingers go round the far side and come back on the inside
        k = (.92, 1.0, 1.0, .94)[i]; pts = [np.array([math.cos(a) * R * k, y, math.sin(a) * R * k]) for a in np.radians([25, -30, -85, -140, -195, -235])]
        for j, (a, b) in enumerate(zip(pts, pts[1:])): beam(mb, a, b + (b - a) * .12, .0205, .018 - .001 * j, skin, 700 + i * 10)
        ellipsoid(mb, pts[0], .012, .0115, .012, back, 740 + i, 8, 6)
    ellipsoid(mb, (.034, -.004, .020), .017, .043, .030, back, 750, 12, 8)
    beam(mb, (.030, -.020, .034), (.012, .006, .034), .022, .020, skin, 760); beam(mb, (.013, .004, .034), (-.006, .036, .029), .019, .017, skin, 766); ellipsoid(mb, (-.007, .038, .029), .0095, .012, .0085, skin, 772, 8, 6)
    beam(mb, (.036, -.022, .028), WRIST, .046, .034, skin, 780)
    return mb

WRIST = np.array([.058, -.050, .066])

def forearm(glove):
    """from the wrist (z = 0) to the elbow (z = 1); radius in metres"""
    mb = MB(); lathe(mb, [(.026, -.10), (.029, .0), (.034, .12), (.036, .16)], 12, mat("9c6a4c") if not glove else mat("26272a"), island=790)
    lathe(mb, [(.041, .14), (.043, .2), (.052, .8), (.054, 1.0)], 12, mat("20242c") if not glove else mat("8f1f1c"), island=791)
    out = MB()
    for P, t, s in zip(mb.P, mb.T, mb.S):
        Q = np.stack([P[:, 0], -P[:, 2], P[:, 1]], 1); n = np.cross(Q[1] - Q[0], Q[2] - Q[0]); c = Q.mean(0) * (1, 1, 0)
        out.P.append(Q if n @ c >= 0 else Q[[0, 2, 1]]); out.T.append(t); out.S.append(s)
    return out

def needle(m):
    """points along +x, unit = dial radius"""
    mb = MB(); mb.quad((-.20, -.07, 0), (.88, -.030, 0), (.88, .030, 0), (-.20, .07, 0), "lit:ff5a2a", 1); return mb

def xf(M): return "Transform3D(" + ", ".join(f"{v + 0.0:.6g}" for v in [*np.asarray(M)[:3, :3].ravel(), *np.asarray(M)[:3, 3]]) + ")"

def frame(X, Y, Z, c, s=1.0):
    T = np.eye(4); T[:3, 0], T[:3, 1], T[:3, 2], T[:3, 3] = np.asarray(X) * s, np.asarray(Y) * s, np.asarray(Z) * s, c; return T

def make(name, tmp):
    scene, p = gen.car_params(name); pl = gen.get_placement(name, scene)
    cab = Cabin(name, p); body, wheel, lever = cab.build(); I = np.eye(4); out = f"{tmp}/{scene}"; os.makedirs(out, exist_ok=True)
    def save(mb, fn, crease=38):
        b = mb.build(crease_deg=crease); json.dump({"surfaces": gen.export_mesh(b, gen.detail_groups(list(b)), I)}, open(f"{out}/{fn}.json", "w")); return sum(len(v[2]) // 3 for v in b.values())
    n = save(body, "interior") + save(wheel, "interior_wheel")
    if cab.manual: save(lever, "interior_lever")
    cc, cs = np.array(pl["coll_c"]), np.array(pl["coll_s"]); D = np.eye(4); D[:3, 3] = (pl["xc"], cc[1] - cs[1] / 2 - .004, cc[2] - p["L"] / 2)
    root = np.linalg.inv(np.array(pl["Wm"])) @ D
    # the outside without its window glass, simple seats and driver
    q = dict(p); q["cabin"] = True; q["hoops"] = False; outside = Car(q); full = outside.build().build(crease_deg=p.get("crease", 38))
    json.dump({"surfaces": gen.export_mesh(full, gen.detail_groups([t for t in full if t != "paint"]), np.linalg.inv(np.array(pl["Wm"])) @ D), **gen.pipes_json(outside, np.linalg.inv(np.array(pl["Wm"])) @ D)}, open(f"{out}/details_open.json", "w"))
    # the windscreen glass alone, a hair outside the real one: cracks are drawn on it (Cars/damage.gd)
    glass = MB(); src = Car(dict(p)); src = src.build()
    for P, tg, isl in zip(src.P, src.T, src.S):
        if tg != "glass": continue
        nn = np.cross(P[1] - P[0], P[2] - P[0]); nn = nn / np.linalg.norm(nn)
        if (isl == 30 and cab.open) or (isl == 20 and P[:, 2].mean() < p["rf"] * p["L"] and abs(nn[0]) < .62 and nn[1] > .2): glass.P.append(P + nn * .004 * p["k"]); glass.T.append("glass"); glass.S.append(1)
    gb = glass.build(crease_deg=60); assert gb, name
    json.dump({"surfaces": gen.export_mesh(gb, gen.detail_groups(list(gb)), np.linalg.inv(np.array(pl["Wm"])) @ D)}, open(f"{out}/windscreen.json", "w"))
    if cab.open: json.dump({"surfaces": gen.export_mesh(full, [("paint", ["paint"])], np.linalg.inv(np.array(pl["Wb"])) @ D)}, open(f"{out}/shell_open.json", "w"))
    t = cab.wheel_t; res = f"res://Models/Cars/{scene}"; m = cab.m; glove = "_glove" if cab.dash == "race" or cab.o.get("seat") == "race" else ""
    ext = [f"{res}/interior.res", f"{res}/interior_wheel.res", "res://Models/Cars/needle.res", f"{res}/details_open.res"] + [f"res://Models/Cars/{x}{glove}.res" for x in ("hand_r", "hand_l", "forearm")]
    if cab.open: ext.append(f"{res}/shell_open.res"); so = len(ext) + 1
    if cab.manual: ext.append(f"{res}/interior_lever.res"); sl = len(ext) + 1
    mesh = lambda name, T, k: [f'[node name="{name}" type="MeshInstance3D" parent="."]'] + ([f"transform = {xf(T)}"] if T is not None else []) + ["cast_shadow = 0", f'mesh = ExtResource("{k}")', ""]
    L = [f"[gd_scene load_steps={len(ext) + 2} format=3]", "", '[ext_resource type="Script" path="res://Cars/interior.gd" id="1"]'] + [f'[ext_resource type="ArrayMesh" path="{x}" id="{k + 2}"]' for k, x in enumerate(ext)] + ["",
         '[node name="Interior" type="Node3D"]', f"transform = {xf(root)}", 'script = ExtResource("1")', 'open_details = ExtResource("5")'] + ([f'open_shell = ExtResource("{so}")'] if cab.open else []) + [
         f"unit = {m}", f"wheel_radius = {cab.wheel_R:.5f}", f"driver = Vector3({cab.eye[0]:.5f}, {cab.eye[1]:.5f}, {cab.eye[2]:.5f})", f"seats = {cab.count}"] + ([f"knob_height = {cab.knob:.5f}"] if cab.manual else []) + [""]
    L += mesh("Cabin", None, 2) + mesh("Wheel", frame((1, 0, 0), (0, math.cos(t), -math.sin(t)), (0, math.sin(t), math.cos(t)), cab.wheel_c), 3)
    if cab.manual: L += mesh("Lever", frame((1, 0, 0), (0, 1, 0), (0, 0, 1), cab.lever_c), sl)
    for x, k in (("HandR", 6), ("HandL", 7), ("ArmR", 8), ("ArmL", 8)): L += mesh(x, None, k)
    seen = {}
    for kind, c, X, Y, Z, r in cab.needles:
        seen[kind] = seen.get(kind, 0) + 1; L += mesh(f"Needle_{kind}_{seen[kind]}", frame(X, Y, Z, c, r), 4)
    if hasattr(cab, "display"): L += ['[node name="Display" type="Marker3D" parent="."]', f"transform = {xf(cab.display)}", ""]
    a = math.radians(9); L += ['[node name="Eye" type="Marker3D" parent="."]', f"transform = {xf(frame(*cab.view.T, cab.cam))}", "", '[node name="EyeBack" type="Marker3D" parent="."]', f"transform = {xf(frame((-1, 0, 0), (0, math.cos(a), math.sin(a)), (0, math.sin(a), -math.cos(a)), (0, cab.eye_y + .03 * m, cab.eye_u - .04 * m)))}", ""]
    os.makedirs(f"{ROOT}/Models/Cars/{scene}", exist_ok=True)
    open(f"{ROOT}/Models/Cars/{scene}/interior.tscn", "w", encoding="utf-8", newline="\n").write("\n".join(L))
    return n

def shared(tmp):
    """meshes every cabin uses"""
    for g in (False, True):
        h = hand(g)
        for fn, mb in (("hand_r", h), ("hand_l", h.mirrored_x()), ("forearm", forearm(g))):
            b = mb.build(crease_deg=50); json.dump({"surfaces": gen.export_mesh(b, gen.detail_groups(list(b)), np.eye(4))}, open(f"{tmp}/{fn}{'_glove' if g else ''}.json", "w"))

if __name__ == "__main__":
    ap = argparse.ArgumentParser(); ap.add_argument("--godot", default=os.environ.get("GODOT", "godot")); ap.add_argument("cars", nargs="*"); a = ap.parse_args(); names = a.cars or list(STYLE)
    tmp = tempfile.mkdtemp(prefix="interior_json_"); b = needle(1).build()
    json.dump({"surfaces": gen.export_mesh(b, gen.detail_groups(list(b)), np.eye(4))}, open(f"{tmp}/needle.json", "w"))
    shared(tmp)
    with ProcessPoolExecutor(4) as pool: tris = list(pool.map(make, names, [tmp] * len(names)))
    print(f"{len(names)} interiors, {min(tris)}-{max(tris)} triangles each")
    subprocess.run([a.godot, "--headless", "--path", ROOT, "-s", "res://tools/car_generator/build_meshes.gd", "--", tmp, "res://Models/Cars"], check=True, timeout=100)
