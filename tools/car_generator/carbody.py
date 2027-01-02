"""Parametric low-poly car body. Design space: X right (+), Y up from ground, U from front bumper (0) to rear (L)."""
import math, numpy as np
from scipy.interpolate import PchipInterpolator
from geom import MB

def merge_stations(cands, L, mind):
    cands = sorted(set(round(c, 6) for c in cands if -1e-9 <= c <= L + 1e-9))
    out = []
    for c in cands:
        if out and c - out[-1] < mind:
            continue
        out.append(c)
    if out[-1] < L - 1e-6:
        if L - out[-1] < mind: out[-1] = L
        else: out.append(L)
    out[0] = 0.0
    return out

def rrect(cx, cy, w, h, r=0.3, n=3):
    """rounded rectangle (normalized coords), CCW, r = corner radius as fraction of min(w,h)/2"""
    rr = r * min(w, h) / 2
    pts = []
    for (qx, qy, a0) in ((cx + w / 2 - rr, cy - h / 2 + rr, -90), (cx + w / 2 - rr, cy + h / 2 - rr, 0),
                         (cx - w / 2 + rr, cy + h / 2 - rr, 90), (cx - w / 2 + rr, cy - h / 2 + rr, 180)):
        for i in range(n + 1):
            a = math.radians(a0 + 90 * i / n)
            pts.append((qx + rr * math.cos(a), qy + rr * math.sin(a)))
    return pts

def ellipse(cx, cy, w, h, n=10, rot=0.0):
    r = math.radians(rot); cr, sr = math.cos(r), math.sin(r)
    out = []
    for i in range(n):
        a = 2 * math.pi * i / n
        x, y = w / 2 * math.cos(a), h / 2 * math.sin(a)
        out.append((cx + x * cr - y * sr, cy + x * sr + y * cr))
    return out

class Car:
    def __init__(self, p):
        self.p = p
        self.pipes, self.pipe_r = [], 0.0      # ends of the exhaust pipes (features.exhausts)
        L, H, W = p["L"], p["H"], p["W"]
        self.L, self.H, self.W = L, H, W
        self.r = p["r"]; self.uf = p["uf"]; self.ur = p["ur"]
        f = lambda v: v * L
        h = lambda v: v * H
        ws, bw = f(p["ws"]), f(p["bw"])
        top = [(0.0, h(p["nose_top"])), (f(0.018), h(0.5 * (p["nose_top"] + p["hood_f"]) + p.get("nose_bulge", 0.02))),
               (f(p["hood_u"]), h(p["hood_f"])), (ws, h(p["cowl"]))]
        belt_r = p.get("belt_r", p["cowl"] + 0.03)
        top.append((0.5 * (ws + bw), h(0.5 * (p["cowl"] + belt_r))))
        top.append((bw, h(belt_r)))
        if p["bw"] < 0.955:
            top.append((f(0.5 * (p["bw"] + 0.965)), h(0.5 * (belt_r + p["deck"]) + p.get("deck_bulge", 0.0))))
            top.append((f(0.965), h(p["deck"])))
        top.append((f(0.988), h(0.5 * (p["deck"] + p["tail_top"]))))
        top.append((L, h(p["tail_top"])))
        top = sorted(dict(top).items())
        self.top_f = PchipInterpolator([t[0] for t in top], [t[1] for t in top])
        bot = [(0.0, h(p["nose_bot"])), (f(0.07), h(p["sill"])), (f(0.93), h(p["sill"])), (L, h(p["tail_bot"]))]
        self.bot_f = PchipInterpolator([b[0] for b in bot], [b[1] for b in bot])
        self.Ra = self.r * p.get("arch_gap", 1.12)
        self.st = None

    # ---------------- profile helpers ----------------
    def top(self, u):
        y = float(self.top_f(u))
        return y + self.lift(u)
    def lift(self, u):
        """smoothly raise the hood / deck line where it would sit below the tyre"""
        if not hasattr(self, "_lift"):
            self._lift = []
            mt = self.p.get("lift_margin", 0.10) * self.H
            for uw in (self.uf, self.ur):
                need = (self.r + self.Ra + mt) - float(self.top_f(uw)) - self.p.get("fender", 0.0) * self.H * 0.7
                self._lift.append((uw, max(0.0, need) if self.p.get("lift", True) else 0.0))
        out = 0.0
        for uw, amt in self._lift:
            d = (u - uw) / (self.Ra * 3.2)
            if abs(d) < 1: out = max(out, amt * (1 - d * d) ** 2)
        return out
    def fender(self, u):
        p = self.p
        fen = p.get("fender", 0.0) * self.H
        if p.get("fender_local", True):
            k = 0
            for uw in (self.uf, self.ur):
                d = abs(u - uw) / (self.Ra * p.get("fender_len", 2.2))
                k = max(k, max(0, 1 - d * d))
            fen = p.get("fender_base", 0.0) * self.H + fen * k
        # automatic clearance: the fender must always cover the tyre
        need = 0.0
        mt = p.get("min_thick", 0.14) * self.H * 0.6
        for uw in (self.uf, self.ur):
            d = abs(u - uw)
            span = self.Ra * 1.6
            if d < span:
                arch_top = self.r + self.Ra * math.sqrt(max(0.0, 1 - (d / span) ** 2))
                need = max(need, arch_top + mt - self.top(u))
        return max(fen, need)
    def bottoms(self, u):
        p = self.p
        base = float(self.bot_f(u))
        yo = base
        for uw in (self.uf, self.ur):
            d = abs(u - uw)
            if d < self.Ra:
                yo = max(yo, self.r + math.sqrt(self.Ra ** 2 - d ** 2))
        mt = p.get("min_thick", 0.14) * self.H
        yt = self.top(u)
        yo = min(yo, yt + self.fender(u) - mt)
        yc = min(base, yt + p.get("crown", 0.01) * self.H - mt)
        return yc, max(yo, yc)
    def half_w(self, u):
        p, L, W = self.p, self.L, self.W
        hw = W / 2
        rn, rt = p.get("nose_round", 0.11) * L, p.get("tail_round", 0.07) * L
        if u < rn: hw *= 1 - p.get("nose_pinch", 0.12) * (1 - u / rn) ** 2.2
        if u > L - rt: hw *= 1 - p.get("tail_pinch", 0.07) * ((u - (L - rt)) / rt) ** 2.2
        fl = p.get("flare", 0.0)
        if fl:
            for uw, fk in ((self.uf, p.get("flare_f", 0.8)), (self.ur, p.get("flare_r", 1.2))):
                d = (u - uw) / (self.Ra * 1.6)
                if abs(d) < 1: hw += W * fl * fk * (1 - d * d) ** 2
        wa = p.get("waist", 0.0)
        if wa:
            um = 0.5 * (self.uf + self.ur); d = (u - um) / (0.5 * (self.ur - self.uf))
            if abs(d) < 1: hw -= W * wa * (1 - d * d)
        return hw

    def section(self, u):
        """Half section points from bottom centre (0) to top centre (10)."""
        p = self.p
        ybc, ybo = self.bottoms(u)
        yt, hw = self.top(u), self.half_w(u)
        fen = self.fender(u)
        hh = (yt + fen) - ybo
        rho = p.get("rho", 0.8)
        cr = p.get("crown", 0.01) * self.H
        sh = p.get("shoulder", 0.70)
        wi = p.get("well_in", 0.50)
        ring = [(0.0, ybc), (wi * hw, ybc), ((wi + 0.05) * hw, ybo), (0.80 * hw, ybo),
                (0.955 * hw, ybo + 0.09 * hh), (1.0 * hw, ybo + 0.42 * hh), (0.985 * hw, ybo + sh * hh),
                ((0.965 - 0.07 * rho) * hw, yt + fen - (0.03 + 0.07 * rho) * hh),
                ((0.84 - 0.10 * rho) * hw, yt + fen),
                (0.42 * hw, yt + 0.5 * (fen + cr) + self._ridge(u) * 0.5),
                (0.0, yt + cr + self._ridge(u))]
        bed, depth = p.get("bed"), p.get("bed_depth", 0.0) * self.H
        if bed and depth and bed[0] * self.L + 1e-6 < u < bed[1] * self.L - 1e-6:   # open load bed: rails, then straight down
            xr, yr = ring[8]
            ring[9], ring[10] = (xr - 0.02 * hw, yr - depth), (0.0, yr - depth)
        return ring

    def _ridge(self, u):
        """power bulge along the middle of the bonnet only"""
        r = self.p.get("hood_ridge", 0.0)
        if not r: return 0.0
        a, b = self.p["hood_u"] * self.L, (self.p["ws"] - 0.02) * self.L
        if u <= a or u >= b: return 0.0
        t = (u - a) / (b - a)
        return r * self.H * math.sin(math.pi * t) ** 0.6

    def top_y_at(self, u, x):
        pts = self.section(u)[7:]
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            if x1 <= x <= x0:
                t = (x - x1) / (x0 - x1 + 1e-12)
                return y1 + t * (y0 - y1)
        return pts[0][1]

    # ---------------- stations ----------------
    def stations(self):
        if self.st: return self.st
        p, L = self.p, self.L
        c = [0, .006, .016, .03, .05, .075, .105, .14]
        c += list(np.arange(0.18, 0.86, 0.045))
        c += [.87, .9, .925, .948, .966, .98, .991, 1.0]
        c = [x * L for x in c]
        for uw in (self.uf, self.ur):
            for th in np.linspace(0, math.pi, 9):
                c.append(uw + self.Ra * math.cos(th))
            c += [uw - self.Ra * 1.25, uw + self.Ra * 1.25]
        for k in ("ws", "bw", "hood_u"):
            c.append(p[k] * L)
        if p.get("cockpit"):
            c += [p["cockpit"][0] * L, p["cockpit"][1] * L]
        if p.get("bed") and p.get("bed_depth"):      # near-upright front and tail walls
            b0, b1 = p["bed"][0] * L, p["bed"][1] * L
            c = [x for x in c if min(abs(x - b0), abs(x - b1)) > 0.017 * L]
            c += [b0, b0 + 0.0081 * L, b1 - 0.0081 * L, b1]
        self.st = merge_stations(c, L, 0.008 * L)
        self.rings = [self.section(u) for u in self.st]
        return self.st

    def body_tag(self, um, k):
        p, L = self.p, self.L
        u = um / L
        if k <= 2: return "under"
        if k == 3: return "under" if (p.get("dark_rocker") or any(abs(um - uw) < self.Ra * 1.3 for uw in (self.uf, self.ur))) else "paint"
        ck = p.get("cockpit")
        if ck and min(ck[0], p["ws"] + .035) <= u <= (p["bw"] if p.get("targa") else ck[1]) and k >= 8: return "interior"      # from the dash top back
        if k == 4 and p.get("lower_tag"): return p["lower_tag"]      # two-tone lower doors / cladding
        bed = p.get("bed")
        if bed and bed[0] <= u <= bed[1] and k >= 8: return "bedliner"
        return "paint"

    # ---------------- surface sampling for decals ----------------
    def faceted_section(self, u):
        st = self.stations()
        i = max(0, min(len(st) - 2, int(np.searchsorted(st, u) - 1)))
        t = (u - st[i]) / (st[i + 1] - st[i])
        a, b = np.array(self.rings[i]), np.array(self.rings[i + 1])
        return a * (1 - t) + b * t
    def _row(self, u):
        pts = self.faceted_section(u)[4:]
        seg = np.linalg.norm(np.diff(pts, axis=0), axis=1)
        cum = np.concatenate([[0], np.cumsum(seg)])
        return pts, cum
    def s_to_q(self, u, s):
        """arc-length fraction -> polyline index (knots at integers)"""
        pts, cum = self._row(u)
        d = s * cum[-1]
        j = max(0, min(len(cum) - 2, int(np.searchsorted(cum, d) - 1)))
        return j + (d - cum[j]) / max(cum[j + 1] - cum[j], 1e-9)
    def surf_q(self, u, q):
        pts, _ = self._row(u)
        j = max(0, min(len(pts) - 2, int(math.floor(q))))
        t = q - j
        p = pts[j] * (1 - t) + pts[j + 1] * t
        return np.array([p[0], p[1], u])
    def _side_at_y(self, u, y):
        """(arc-length fraction, x) of the point at height y on the body side"""
        pts, cum = self._row(u)
        if y <= pts[0][1]: return 0.0, pts[0][0]
        for j in range(4):
            y0, y1 = pts[j][1], pts[j + 1][1]
            if y0 <= y <= y1:
                t = (y - y0) / max(y1 - y0, 1e-9)
                return (cum[j] + t * (cum[j + 1] - cum[j])) / cum[-1], pts[j][0] + t * (pts[j + 1][0] - pts[j][0])
        return cum[4] / cum[-1], pts[4][0]
    def s_at_y(self, u, y): return self._side_at_y(u, y)[0]
    def x_at_y(self, u, y): return self._side_at_y(u, y)[1]
    def patch(self, mb, u0, u1, sfun, tag, eps=0.006, nu=6, isl=80):
        L = self.L
        st = self.stations()
        us = sorted(set([u0 * L + (u1 - u0) * L * i / nu for i in range(nu + 1)] + [x for x in st if u0 * L < x < u1 * L]))
        um = us[len(us) // 2]
        sa, sb = sfun(0.5)
        qa, qb = self.s_to_q(um, sa), self.s_to_q(um, sb)
        knots = [k for k in range(7) if qa + 0.05 < k < qb - 0.05]
        grid = []
        for u in us:
            t = min(1.0, max(0.0, (u / L - u0) / max(u1 - u0, 1e-9)))
            sa, sb = sfun(t)
            qa, qb = self.s_to_q(u, sa), self.s_to_q(u, sb)
            qs = [qa] + [min(max(k, qa), qb) for k in knots] + [qb]
            grid.append([self.surf_q(u, q) for q in qs])
        G = np.array(grid)
        ns = G.shape[1] - 1
        e = eps * self.H
        Gs = np.zeros_like(G)
        for i in range(len(us)):
            for j in range(ns + 1):
                di = G[min(i + 1, len(us) - 1), j] - G[max(i - 1, 0), j]
                dj = G[i, min(j + 1, ns)] - G[i, max(j - 1, 0)]
                n = np.cross(dj, di)
                n /= (np.linalg.norm(n) + 1e-12)
                Gs[i, j] = G[i, j] + n * e
        for i in range(len(us) - 1):
            for j in range(ns):
                mb.quad(Gs[i, j], Gs[i, j + 1], Gs[i + 1, j + 1], Gs[i + 1, j], tag, island=isl)

    def cap_frame(self, front):
        u = 0.0 if front else self.L
        pts = self.section(u)
        hw = max(x for x, y in pts); yb = min(y for x, y in pts); yt = max(y for x, y in pts)
        return u, hw, yb, yt
    def cap_poly(self, mb, poly, tag, front, layer=1, isl=90):
        u, hw, yb, yt = self.cap_frame(front)
        e = 0.004 * self.H * layer
        z = u - e if front else u + e
        P = [(x * hw, yb + y * (yt - yb), z) for x, y in poly]
        c = np.mean(np.array(P), axis=0)
        for a, b in zip(P, P[1:] + P[:1]):
            if front: mb.tri(c, b, a, tag, island=isl)
            else: mb.tri(c, a, b, tag, island=isl)

    # ---------------- build ----------------
    def build(self):
        mb = MB()
        p, L, H = self.p, self.L, self.H
        st = self.stations()
        rings = [[(x, y, u) for (x, y) in r] for u, r in zip(st, self.rings)]
        n = len(rings[0])
        for i in range(len(st) - 1):
            um = 0.5 * (st[i] + st[i + 1])
            for k in range(n - 1):
                a, b = rings[i][k], rings[i][k + 1]
                c, d = rings[i + 1][k + 1], rings[i + 1][k]
                if k >= 8 and p["kind"] != "roadster" and (not p.get("targa") or p.get("cabin")) and p["ws"] * L < um < p["bw"] * L: continue      # under the cabin: only the interior view could see it
                tag = self.body_tag(um, k)
                if tag == "interior" and p.get("cabin"): continue
                mb.quad(a, b, c, d, tag, island=0)
        self._cap(mb, rings[0], front=True)
        self._cap(mb, rings[-1], front=False)
        if p["kind"] in ("closed", "wagon"):
            self._greenhouse(mb)
            if p.get("targa"):
                import features
                features.seats(self, MB() if p.get("cabin") else mb)
        else:
            self._roadster(mb)
        self._mirrors(mb)
        if p.get("wing"): self._wing(mb)
        self._decals(mb)
        import features
        if p.get("details", True): features.details(self, mb)
        for ex in p.get("extras", []):
            name, args = (ex, ()) if isinstance(ex, str) else (ex[0], ex[1:])
            if name == "roof_rails": features.roof_rails(self, mb, *args)
            elif name == "roof_rack": features.roof_rails(self, mb, True, *args)
            elif name == "bullbar": features.bullbar(self, mb, *args)
            elif name == "running_boards": features.running_boards(self, mb, *args)
            elif name == "flares": features.fender_flares(self, mb, *args)
            elif name == "grille_bars": features.grille_bars(self, mb, *args)
            elif name == "ducktail": features.ducktail(self, mb, "paint")
            elif name == "roof_wing": features.roof_wing(self, mb, *args)
            elif name == "exhaust": features.exhausts(self, mb, *args)
            elif name == "side_exhaust": features.side_exhaust(self, mb)
            elif name == "scoop": features.hood_scoop(self, mb, "paint", *args)
            elif name == "push_bumper": features.push_bumper(self, mb)
        if not self.pipes and not p.get("no_exhaust"): features.exhausts(self, mb, 1, .28)
        full = MB(); full.extend(mb); full.extend(mb.mirrored_x())
        self._plate(full)
        if p.get("details", True): features.fuel_flap(self, full)
        for ex in p.get("extras", []):
            if ex == "spare": features.spare_on_tailgate(self, full)
            if ex == "fin": features.shark_fin(self, full)
            if ex[0] == "lightbar": features.lightbar(self, full, *ex[1:])
        if (p["kind"] == "roadster" or p.get("targa")) and p.get("driver", True) and not p.get("cabin"):
            features.driver(self, full)
        return full

    def _cap(self, mb, ring, front):
        ys = [q[1] for q in ring]; yb, yt = min(ys), max(ys)
        u = ring[0][2]
        cy = yb + (yt - yb) * 0.45
        ctr = (0.0, cy, u)
        for k in range(len(ring) - 1):
            a, b = ring[k], ring[k + 1]
            tag = (self.p.get("chin", "trim") if front else self.p.get("rear_chin", "under")) if k <= 3 else "paint"
            if front: mb.tri(ctr, b, a, tag, island=12)
            else: mb.tri(ctr, a, b, tag, island=13)

    # ---------------- lights, grilles, intakes ----------------
    def _decals(self, mb):
        p, L = self.p, self.L
        for d in p.get("decals", []):
            kind = d[0]
            if kind == "patch":          # ("patch", tag, u0, u1, (sa0, sb0), (sa1, sb1))
                _, tag, u0, u1, s0, s1 = d[:6]
                ease = d[6] if len(d) > 6 else 1.0
                def sf(t, s0=s0, s1=s1, ease=ease):
                    tt = t ** ease
                    return (s0[0] + (s1[0] - s0[0]) * tt, s0[1] + (s1[1] - s0[1]) * tt)
                self.patch(mb, u0, u1, sf, tag, eps=0.011 if tag.startswith("lit:") else 0.006)   # bulbs sit on their housing
            elif kind == "corner":       # ("corner", tag, front, length, (ya, yb) at the end face, (ya, yb) at the far end)
                _, tag, front, ln, y0, y1 = d[:6]
                _, _, lo, hi = self.cap_frame(front)
                def cf(t, front=front, y0=y0, y1=y1, ln=ln, lo=lo, hi=hi):
                    k = t if front else 1 - t
                    u = (ln * t if front else 1 - ln * (1 - t)) * L
                    return tuple(self.s_at_y(u, lo + (a + (b - a) * k) * (hi - lo)) for a, b in zip(y0, y1))
                self.patch(mb, 0.0 if front else 1 - ln, ln if front else 1.0, cf, tag, eps=0.011 if tag.startswith("lit:") else (0.006 if tag in ("trim", "chrome") else 0.0085))
            elif kind in ("fvent", "rvent"):   # ("fvent", tag, du, length, s0, s1)
                _, tag, du, ln, s0, s1 = d[:6]
                if kind == "fvent":
                    u0 = (self.uf + self.Ra * 1.08) / self.L + du
                else:
                    u0 = (self.ur - self.Ra * 1.08) / self.L - du - ln
                self.patch(mb, u0, u0 + ln, lambda t, s0=s0, s1=s1: (s0, s1), tag, nu=3)
            elif kind == "cap":          # ("cap", tag, front, poly, layer)
                _, tag, front, poly = d[:4]
                layer = d[4] if len(d) > 4 else 1
                self.cap_poly(mb, poly, tag, front, layer)

    def _gh_roof(self, u):
        p, L, H = self.p, self.L, self.H
        ws, rf, rr, bw = (p[k] * L for k in ("ws", "rf", "rr", "bw"))
        roof = p.get("roof", 1.0) * H
        if u <= rf:
            t = (u - ws) / (rf - ws)
            e = p.get("ws_curve", 0.35)
            base = self.top(ws)
            return base + (roof - base) * (t * (1 + e) - e * t * t)
        if u <= rr:
            t = (u - rf) / (rr - rf)
            return roof - p.get("roof_drop", 0.02) * H * t * t
        t = (u - rr) / max(bw - rr, 1e-6)
        r2 = roof - p.get("roof_drop", 0.02) * H
        end = p.get("rear_end", None)
        tgt = self.top(bw) if end is None else end * H
        e = p.get("rear_curve", 0.2)
        return r2 - (r2 - tgt) * (t * (1 - e) + e * t * t)

    def _greenhouse(self, mb):
        p, L, H = self.p, self.L, self.H
        ws, rf, rr, bw = (p[k] * L for k in ("ws", "rf", "rr", "bw"))
        c = [ws + 0.004 * L]
        c += [ws + t * (rf - ws) for t in (.15, .35, .55, .78, 1.0)]
        c += [rf + t * (rr - rf) for t in (.33, .66, 1.0)]
        c += [rr + t * (bw - rr) for t in (.2, .42, .64, .84, 1.0)]
        sge = p.get("side_glass_end", 0.5)
        sge_u = rr + sge * (bw - rr)
        c += [sge_u]
        bp = p.get("bpillar")
        if bp: c += [bp * L - 0.012 * L, bp * L + 0.012 * L]
        targa = [x * L for x in p.get("targa", ())]   # roof off: open from, open to, back edge of the roll hoop
        c += targa
        sgs = p.get("side_glass_start")
        if sgs: c += [sgs * L]
        pillars = p.get("pillars", [])          # extra side pillars: (u, half width, tag)
        for pu, pw, _ in pillars: c += [(pu - pw) * L, (pu + pw) * L]
        st = merge_stations(c, L, 0.004 * L)
        st = [u for u in st if ws < u <= bw + 1e-9]
        if st[0] > ws + 0.01 * L: st.insert(0, ws + 0.004 * L)   # merge_stations drops it: closes the gap under the screen
        tumble = p.get("tumble", 0.33)
        inset = p.get("gh_inset", 0.90)
        rings = []
        for u in st:
            hw = self.half_w(u)
            gw0 = hw * inset
            yb = self.top_y_at(u, gw0) - 0.006 * H
            yr = max(self._gh_roof(u), yb + 0.004 * H)
            gh = yr - yb
            gwr = gw0 - tumble * gh
            tp = p.get("roof_taper", 0.0)
            if u > rr: gwr *= 1 - tp * (u - rr) / max(bw - rr, 1e-6)
            rc = p.get("roof_crown", 0.025) * H * min(1.0, gh / (0.25 * H))
            gt = p.get("glass_top", 0.84)
            pts = [(gw0, yb),
                   (gw0 + (gwr - gw0) * 0.45, yb + 0.45 * gh * gt / 0.84),
                   (gw0 + (gwr - gw0) * gt, yb + gt * gh),
                   (gwr * 0.97 - 0.012 * self.W, yb + 0.975 * gh),
                   (gwr * 0.55, yr + rc * 0.75),
                   (0.0, yr + rc)]
            rings.append([(x, y, u) for x, y in pts])
        roofs, roofe = rf - 0.002 * L, rr + 0.002 * L
        for i in range(len(st) - 1):
            um = 0.5 * (st[i] + st[i + 1])
            for k in range(5):
                if k <= 1:
                    tag = "glass"
                    if um > sge_u: tag = "paint"
                    if sgs and um < sgs * L: tag = "paint"
                    if bp and abs(um - bp * L) < 0.012 * L: tag = "paint" if p.get("bpillar_paint", False) else "trim"
                    for pu, pw, pt in pillars:
                        if abs(um - pu * L) < pw * L: tag = pt
                elif k == 2:
                    tag = p.get("frame_tag", "paint") if rf * 0.9 <= um <= max(sge_u, rr) else "paint"
                else:
                    tag = p.get("roof_tag", "paint") if roofs <= um <= roofe else "glass"
                if targa:
                    if targa[0] < um < targa[1] or (k <= 1 and um < targa[1]): continue     # no roof panel, side windows down
                    if targa[1] < um < targa[2]: tag = "paint"
                if tag == "glass" and p.get("cabin"): continue
                a, b = rings[i][k], rings[i][k + 1]
                c2, d = rings[i + 1][k + 1], rings[i + 1][k]
                mb.quad(a, b, c2, d, tag, island=20)
                if targa: mb.quad(*((q[0] * .985, q[1] - .008 * H, q[2]) for q in (a, d, c2, b)), tag if tag == "glass" else "trim", island=25)          # seen from inside through the open top
        for e, ks, flip in ((0, (2, 3, 4), False), (1, range(5), True)) if targa else ():           # finished edges of the screen frame and the hoop
            r = rings[min(range(len(st)), key=lambda i: abs(st[i] - targa[e]))]
            for k in ks:
                a, b = r[k], r[k + 1]
                d, c2 = ((q[0] * .95, q[1] - (.030 * H if k2 > 1 else 0), q[2]) for q, k2 in ((a, k), (b, k + 1)))
                mb.quad(*((a, b, c2, d) if flip else (a, d, c2, b)), "trim", island=26)
                mb.quad(*((a, d, c2, b) if flip else (a, b, c2, d)), "trim", island=27)
        if p.get("belt_strip"):                  # bright or black moulding along the window sill
            import features
            for i in range(len(st) - 1):
                if st[i] < ws + 0.03 * L or st[i + 1] > sge_u + 1e-6: continue
                a, b = rings[i][0], rings[i + 1][0]
                features.beam(mb, (a[0], a[1] + 0.012 * H, a[2]), (b[0], b[1] + 0.012 * H, b[2]), 0.014 * self.W, 0.024 * H, p["belt_strip"], 23)
        last = rings[-1]
        if last[-1][1] - last[0][1] > 0.03 * H and not p.get("cabin"):
            u = last[0][2]
            yb = last[0][1]
            cy = 0.5 * (yb + last[-1][1])
            ctr = (0.0, cy, u)
            s = 0.82
            inner = [(q[0] * s, cy + (q[1] - cy) * s, u) for q in last]
            mb.tri(ctr, (0.0, cy + (yb - cy) * s, u), inner[0], "glass", island=22)
            for k in range(len(last) - 1):
                a, b, c2, d = last[k], last[k + 1], inner[k + 1], inner[k]
                mb.quad(a, b, c2, d, "paint", island=21)
                mb.tri(ctr, inner[k], inner[k + 1], "glass", island=22)
            mb.quad((0.0, yb, u), last[0], inner[0], (0.0, cy + (yb - cy) * s, u), "paint", island=21)

    def _roadster(self, mb):
        p, L, H, W = self.p, self.L, self.H, self.W
        u0 = p["ws"] * L
        u1 = u0 + p.get("screen_len", 0.07) * L
        hscr = p.get("screen_h", 0.25) * H
        hw = self.half_w(u0) * 0.86
        yb = self.top_y_at(u0, hw * 0.5) - 0.004 * H
        cols = [0.0, 0.5, 0.85, 1.0]
        def pt(t, c):
            x = hw * c * (1 - 0.12 * t)
            bend = 0.04 * L * c * c
            return (x, yb + hscr * t, u0 + (u1 - u0) * t + bend)
        for j in range(len(cols) - 1):
            a, b = pt(0, cols[j]), pt(0, cols[j + 1])
            c, d = pt(0.9, cols[j + 1]), pt(0.9, cols[j])
            if not p.get("cabin"):
                mb.quad(a, b, c, d, "glass", island=30)
                mb.quad(a, d, c, b, "glass", island=31)
            e, f = pt(1.0, cols[j + 1]), pt(1.0, cols[j])
            mb.quad(d, c, e, f, "paint", island=32)
            mb.quad(d, f, e, c, "paint", island=33)
        a, b = pt(0, 1.0), pt(1.0, 1.0)
        t = 0.012 * W
        mb.quad(a, b, (b[0] + t, b[1], b[2]), (a[0] + t, a[1], a[2]), "paint", island=34)
        mb.quad(a, (a[0] + t, a[1], a[2]), (b[0] + t, b[1], b[2]), b, "paint", island=35)
        import features
        if not p.get("cockpit"):
            p["cockpit"] = (p["ws"] + 0.06, p["ws"] + 0.25)
        features.seats(self, MB() if p.get("cabin") else mb)
        if p.get("hoops", True):
            uh = self.seat_rows[-1] + 0.02 * L
            yh = self.top_y_at(uh, 0.2 * W)
            box(mb, (0.05 * W + 0.04 * W, yh - 0.02 * H, uh), (0.33 * W - 0.03 * W, yh + 0.09 * H, uh + 0.05 * L), p.get("hoops_tag", "paint"), 37)

    def _mirrors(self, mb):
        p, L, H, W = self.p, self.L, self.H, self.W
        u = (p["ws"] + p.get("mirror_u", 0.035)) * L
        hw = self.half_w(u) * p.get("gh_inset", 0.90)
        y = self.top_y_at(u, hw) + 0.06 * H
        box(mb, (hw + 0.01 * W, y, u), (hw + 0.075 * W, y + 0.055 * H, u + 0.03 * L), "paint", 40, taper=0.7)
        box(mb, (hw - 0.01 * W, y - 0.05 * H, u + 0.012 * L), (hw + 0.025 * W, y + 0.01 * H, u + 0.022 * L), "trim", 41)

    def _wing(self, mb):
        p, L, H, W = self.p, self.L, self.H, self.W
        uw, hgt, chord, span = p["wing"]
        u0 = uw * L
        y0 = self.top(u0) + hgt * H
        x1 = span * W / 2
        th = 0.025 * H
        box(mb, (0.0, y0, u0), (x1, y0 + th, u0 + chord * L), "paint", 50, open_x0=True)
        box(mb, (x1, y0 - 0.06 * H, u0 - 0.005 * L), (x1 + 0.012 * W, y0 + 0.07 * H, u0 + chord * L + 0.005 * L), "paint", 51)
        xs = x1 * 0.6
        box(mb, (xs - 0.01 * W, self.top_y_at(u0, xs) - 0.01 * H, u0 + chord * 0.3 * L), (xs + 0.01 * W, y0, u0 + chord * 0.6 * L), "trim", 52)

    def _plate(self, mb):
        p, L, H, W = self.p, self.L, self.H, self.W
        u = L + 0.006 * H
        yc_, yo = self.bottoms(L)
        yt = self.top(L)
        yc = yc_ + (yt - yc_) * p.get("plate_y", 0.45)
        w, h = 0.11 * W, 0.045 * H
        mb.quad((-w, yc - h, u), (w, yc - h, u), (w, yc + h, u), (-w, yc + h, u), "plate", island=70)

def box(mb, lo, hi, tag, island, taper=1.0, open_x0=False):
    x0, y0, z0 = lo; x1, y1, z1 = hi
    zc = 0.5 * (z0 + z1)
    def P(x, y, z):
        if x == x1 and taper != 1.0:
            yc = 0.5 * (y0 + y1)
            return (x, yc + (y - yc) * taper, zc + (z - zc) * taper)
        return (x, y, z)
    v = {}
    for xi, x in enumerate((x0, x1)):
        for yi, y in enumerate((y0, y1)):
            for zi, z in enumerate((z0, z1)):
                v[(xi, yi, zi)] = P(x, y, z)
    faces = [((1,0,0),(1,1,0),(1,1,1),(1,0,1)), ((0,0,0),(0,0,1),(0,1,1),(0,1,0)),
             ((0,1,0),(0,1,1),(1,1,1),(1,1,0)), ((0,0,0),(1,0,0),(1,0,1),(0,0,1)),
             ((0,0,1),(1,0,1),(1,1,1),(0,1,1)), ((0,0,0),(0,1,0),(1,1,0),(1,0,0))]
    for fi, f in enumerate(faces):
        if open_x0 and fi == 1: continue
        mb.quad(*[v[i] for i in f], tag, island=island * 10 + fi)
