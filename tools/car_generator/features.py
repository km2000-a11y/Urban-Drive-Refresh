"""Extra parts: interior (seats, driver), SUV hardware, and the body kits."""
import math, numpy as np
from geom import MB, lathe
from carbody import box

# ---------------------------------------------------------------- helpers
def beam(mb, p0, p1, w, h, tag, isl):
    """4-sided prism from p0 to p1 (w = side width, h = up height)."""
    p0, p1 = np.asarray(p0, float), np.asarray(p1, float)
    d = p1 - p0; L = np.linalg.norm(d)
    if L < 1e-9: return
    f = d / L
    up = np.array([0, 1.0, 0]) if abs(f[1]) < 0.95 else np.array([1.0, 0, 0])
    s = np.cross(f, up); s /= np.linalg.norm(s)
    u = np.cross(s, f)
    c = [s * w / 2 + u * h / 2, -s * w / 2 + u * h / 2, -s * w / 2 - u * h / 2, s * w / 2 - u * h / 2]
    a = [p0 + q for q in c]; b = [p1 + q for q in c]
    for i in range(4):
        j = (i + 1) % 4
        q = (a[i], b[i], b[j], a[j])
        n = np.cross(q[1] - q[0], q[2] - q[0]); mid = sum(q) / 4 - (p0 + p1) / 2
        if n @ mid < 0: q = q[::-1]
        mb.quad(*q, tag, island=isl + i)
    mb.quad(a[3], a[2], a[1], a[0], tag, island=isl + 4)
    mb.quad(b[0], b[1], b[2], b[3], tag, island=isl + 5)

def ellipsoid(mb, c, rx, ry, rz, tag, isl, nseg=8, nrow=6):
    rows = []
    for i in range(nrow + 1):
        th = math.pi * i / nrow
        rows.append([(c[0] + rx * math.sin(th) * math.cos(2 * math.pi * j / nseg),
                      c[1] + ry * math.cos(th),
                      c[2] + rz * math.sin(th) * math.sin(2 * math.pi * j / nseg)) for j in range(nseg + 1)])
    for i in range(nrow):
        for j in range(nseg):
            a, b, cc, d = rows[i][j], rows[i][j + 1], rows[i + 1][j + 1], rows[i + 1][j]
            q = (a, b, cc, d)
            n = np.cross(np.subtract(b, a), np.subtract(cc, a)) if i > 0 else np.cross(np.subtract(cc, a), np.subtract(d, a))
            mid = np.mean(np.array(q), axis=0) - np.array(c)
            if n @ mid < 0: q = q[::-1]
            mb.quad(*q, tag, island=isl)

def torus_ring(mb, c, axis, R, r, tag, isl, n=12, m=4):
    axis = np.asarray(axis, float); axis /= np.linalg.norm(axis)
    t1 = np.cross(axis, [0, 1, 0]) if abs(axis[1]) < 0.9 else np.cross(axis, [1, 0, 0])
    t1 /= np.linalg.norm(t1); t2 = np.cross(axis, t1)
    def P(i, j):
        a = 2 * math.pi * i / n; b = 2 * math.pi * j / m
        rad = t1 * math.cos(a) + t2 * math.sin(a)
        return np.asarray(c) + rad * (R + r * math.cos(b)) + axis * r * math.sin(b)
    for i in range(n):
        for j in range(m):
            q = (P(i, j), P(i + 1, j), P(i + 1, j + 1), P(i, j + 1))
            nn = np.cross(q[1] - q[0], q[2] - q[0])
            a = 2 * math.pi * (i + .5) / n; b = 2 * math.pi * (j + .5) / m
            out = (t1 * math.cos(a) + t2 * math.sin(a)) * math.cos(b) + axis * math.sin(b)
            if nn @ out < 0: q = q[::-1]
            mb.quad(*q, tag, island=isl)

def disc_wheel(mb, c, r, w, tag_tire, tag_rim, axis=(0, 0, 1), isl=900):
    """simple spare tyre on the tailgate (axis = outward)."""
    axis = np.asarray(axis, float)
    prof = [(0.62 * r, -w / 2), (0.95 * r, -w / 2), (r, -w * 0.3), (r, w * 0.3), (0.95 * r, w / 2), (0.62 * r, w / 2)]
    tmp = MB(); lathe(tmp, prof, 14, tag_tire, island=isl)
    hub = MB(); lathe(hub, [(0.0, w * 0.45), (0.62 * r, w * 0.38)][::-1], 14, tag_rim, island=isl + 1)
    tmp.extend(hub)
    # lathe axis is +Y; rotate +Y -> axis
    y = np.array([0, 1.0, 0]); v = np.cross(y, axis); s = np.linalg.norm(v); cth = y @ axis
    if s < 1e-9: R = np.eye(3) if cth > 0 else np.diag([1, -1, -1])
    else:
        vx = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]])
        R = np.eye(3) + vx + vx @ vx * ((1 - cth) / s ** 2)
    M = np.eye(4); M[:3, :3] = R; M[:3, 3] = c
    mb.extend(tmp.transformed(M))

# ---------------------------------------------------------------- interior
def seats(car, mb):
    """Seats for open cars (right half; mirrored later). Returns nothing."""
    p, L, H, W = car.p, car.L, car.H, car.W
    ck = p.get("cockpit")
    x0, x1 = 0.05 * W, 0.33 * W
    rows = [(ck[0] + (0.40 if p.get("rear_seats") else 0.55) * (ck[1] - ck[0]), 0.20)]
    if p.get("rear_seats"):
        rows.append((ck[0] + 0.84 * (ck[1] - ck[0]), 0.15))
    for i, (uf, hb) in enumerate(rows):
        us = uf * L
        yb = car.top_y_at(us, 0.2 * W) + p.get("seat_drop", -0.06) * H
        # cushion + backrest
        box(mb, (x0, yb - 0.04 * H, us - 0.06 * L), (x1, yb + 0.03 * H, us + 0.005 * L), p.get("seat_tag", "interior"), 360 + 10 * i)
        box(mb, (x0 + 0.01 * W, yb, us - 0.005 * L), (x1 - 0.01 * W, yb + hb * H, us + 0.02 * L), p.get("seat_tag", "interior"), 362 + 10 * i)
        if i == 0:
            # headrest
            box(mb, (x0 + 0.06 * W, yb + hb * H, us), (x1 - 0.06 * W, yb + (hb + 0.07) * H, us + 0.018 * L), p.get("seat_tag", "interior"), 364)
    car.seat_rows = [(r[0] * L) for r in rows]
    car.seat_x = 0.5 * (x0 + x1)

def driver(car, mb):
    """Asymmetric: driver + steering wheel. Call on the FULL (mirrored) mesh."""
    p, L, H, W = car.p, car.L, car.H, car.W
    side = -1 if p.get("drive", "L") == "L" else 1      # +x is the car's right
    xs = side * car.seat_x
    us = car.seat_rows[0]
    yb = car.top_y_at(us, 0.2 * W) + p.get("seat_drop", -0.06) * H          # seat cushion
    hip = np.array([xs, yb + 0.02 * H, us - 0.01 * L])
    sh_y = yb + 0.31 * H
    sh = np.array([xs, sh_y, us - 0.005 * L])
    tw = 0.20 * W
    # torso (slightly reclined)
    beam(mb, hip, sh, tw, 0.075 * L, "shirt", 500)
    # neck + head
    head_c = np.array([xs, sh_y + 0.10 * H, us - 0.012 * L])
    helmet = p.get("helmet", False)
    rh = 0.068 * H
    if helmet:
        ellipsoid(mb, head_c, rh * 1.12, rh * 1.15, rh * 1.15, "helmet", 510)
        # visor
        beam(mb, head_c + np.array([-0.055 * W, 0.0, -rh * 1.05]), head_c + np.array([0.055 * W, 0.0, -rh * 1.05]),
             0.035 * H, 0.012 * L, "glass", 515)
    else:
        ellipsoid(mb, head_c, rh, rh * 1.15, rh * 1.05, "skin", 510)
        ellipsoid(mb, head_c + np.array([0, rh * 0.35, rh * 0.12]), rh * 1.05, rh * 0.85, rh * 1.0, "hair", 512)
    beam(mb, sh + np.array([0, 0.02 * H, 0]), head_c - np.array([0, rh * 0.8, 0]), 0.045 * W, 0.035 * L, "skin", 520)
    # steering wheel
    wc = np.array([xs, yb + 0.26 * H, us - 0.12 * L])
    axis = np.array([0, 0.55, 1.0])               # tilted toward the driver
    torus_ring(mb, wc, axis, 0.085 * H, 0.012 * H, "trim", 530)
    beam(mb, wc, wc + np.array([0, -0.06 * H, -0.08 * L]), 0.02 * W, 0.02 * H, "trim", 535)
    # arms: shoulder -> hands on the wheel at 9 and 3
    for sgn in (-1, 1):
        s0 = sh + np.array([sgn * tw * 0.5, -0.02 * H, 0])
        hand = wc + np.array([sgn * 0.075 * H, 0.01 * H, 0.01 * L])
        elbow = 0.5 * (s0 + hand) + np.array([sgn * 0.02 * W, -0.06 * H, 0.01 * L])
        beam(mb, s0, elbow, 0.05 * W, 0.045 * H, "shirt", 540 + (sgn > 0) * 10)
        beam(mb, elbow, hand, 0.04 * W, 0.04 * H, "skin", 545 + (sgn > 0) * 10)

# ---------------------------------------------------------------- SUV hardware (right half)
def roof_rails(car, mb, crossbars=False, tag="chrome"):
    p, L, H, W = car.p, car.L, car.H, car.W
    u0, u1 = (p["rf"] + 0.04) * L, (p["rr"] - 0.01) * L
    def roof_y(u):
        return car._gh_roof(u) + p.get("roof_crown", 0.025) * H * 0.7
    x = 0.36 * W
    h, th = p.get("rail_h", 0.035) * H, p.get("rail_t", 0.03)          # height above the roof, thickness
    pts = [(u0 + (u1 - u0) * t) for t in np.linspace(0, 1, 6)]
    for a, b in zip(pts, pts[1:]):
        beam(mb, (x, roof_y(a) + h, a), (x, roof_y(b) + h, b), th * W, th * H, tag, 600)
    for u in (u0 + 0.02 * L, u1 - 0.02 * L):
        beam(mb, (x, roof_y(u), u), (x, roof_y(u) + h, u), th * W, 0.02 * L, tag, 610)
    if crossbars:
        for t in (0.25, 0.6, 0.9):
            u = u0 + (u1 - u0) * t
            beam(mb, (0.0, roof_y(u) + 0.05 * H, u), (x, roof_y(u) + 0.05 * H, u), 0.025 * L, 0.025 * H, tag, 620)

def bullbar(car, mb, tag="trim", tall=0.32, uprights=False):
    p, L, H, W = car.p, car.L, car.H, car.W
    u = -0.03 * L
    yb, yt = car.bottoms(0)[1] + 0.02 * H, car.top(0) + 0.02 * H
    x = 0.34 * W
    beam(mb, (x, yb, u), (x, yt, u), 0.03 * W, 0.03 * L, tag, 650)
    beam(mb, (0.0, yt, u), (x, yt, u), 0.03 * L, 0.03 * H, tag, 652)
    beam(mb, (0.0, yb + 0.45 * (yt - yb), u - 0.005 * L), (x, yb + 0.45 * (yt - yb), u - 0.005 * L), 0.025 * L, 0.025 * H, tag, 654)
    if uprights:
        for xx in (0.10 * W, 0.20 * W):
            beam(mb, (xx, yb + 0.45 * (yt - yb), u), (xx, yt, u), 0.02 * W, 0.02 * L, tag, 656)
    # mounting arms back to the bumper
    beam(mb, (x, yb + 0.2 * H * 0.3, u), (x, yb + 0.2 * H * 0.3, 0.02 * L), 0.025 * W, 0.025 * H, tag, 658)

def running_boards(car, mb, tag="trim"):
    p, L, H, W = car.p, car.L, car.H, car.W
    u0, u1 = car.uf + car.Ra * 1.15, car.ur - car.Ra * 1.15
    y = car.bottoms((u0 + u1) / 2)[1] - 0.01 * H
    hw = car.half_w((u0 + u1) / 2)
    box(mb, (hw - 0.03 * W, y - 0.035 * H, u0), (hw + 0.05 * W, y, u1), tag, 670)

def fender_flares(car, mb, tag="trim"):
    """chunky dark arch extensions (Hummer style)."""
    p, L, H, W = car.p, car.L, car.H, car.W
    for uw in (car.uf, car.ur):
        n = 9
        pts = []
        for i in range(n + 1):
            th = math.pi * i / n
            u = uw - car.Ra * 1.08 * math.cos(th)
            y = car.r + car.Ra * 1.08 * math.sin(th)
            pts.append((u, y))
        for (ua, ya), (ub, yb) in zip(pts, pts[1:]):
            xa = car.half_w(ua) + 0.005 * W; xb = car.half_w(ub) + 0.005 * W
            beam(mb, (xa, ya, ua), (xb, yb, ub), 0.06 * W, 0.06 * H, tag, 700)

def spare_on_tailgate(car, mb, tag_tire="tyre", tag_rim="chrome"):
    """full mesh (centered)."""
    p, L, H = car.p, car.L, car.H
    y = car.r * 0.9 + car.bottoms(L)[1] + 0.25 * H * 0.5
    c = np.array([0.0, max(y, 0.42 * H), L + car.r * 0.32])
    disc_wheel(mb, c, car.r * 0.95, car.r * 0.62, tag_tire, tag_rim, axis=(0, 0, 1))

def grille_bars(car, mb, n, y0, y1, xw, tag="chrome"):
    """horizontal (n>0) slats across the nose face, normalized cap coords."""
    u, hw, yb, yt = car.cap_frame(True)
    for i in range(abs(n)):
        t = (i + 0.5) / abs(n)
        if n > 0:
            y = yb + (y0 + (y1 - y0) * t) * (yt - yb)
            beam(mb, (0.0, y, u - 0.006 * car.H), (xw * hw, y, u - 0.006 * car.H), 0.012 * car.H, 0.01 * car.H, tag, 720)
        else:
            x = (t * xw) * hw
            beam(mb, (x, yb + y0 * (yt - yb), u - 0.006 * car.H), (x, yb + y1 * (yt - yb), u - 0.006 * car.H), 0.02 * car.W, 0.01 * car.H, tag, 722)

# ---------------------------------------------------------------- body kits
def splitter(car, mb, tag="trim", depth=0.05):
    L, H, W = car.L, car.H, car.W
    yb = car.bottoms(0.01 * L)[1]
    hw = car.half_w(0.03 * L)
    box(mb, (0.0, yb - 0.02 * H, -depth * L * 0.6), (hw * 1.02, yb + 0.01 * H, 0.07 * L), tag, 800, open_x0=True)
    # canards
    box(mb, (hw * 0.95, yb + 0.12 * H, 0.0), (hw * 1.06, yb + 0.14 * H, 0.04 * L), tag, 801)

def skirts(car, mb, tag="trim"):
    L, H, W = car.L, car.H, car.W
    u0, u1 = car.uf + car.Ra * 1.05, car.ur - car.Ra * 1.05
    for i, u in enumerate(np.linspace(u0, u1, 5)[:-1]):
        ub = u + (u1 - u0) / 4
        y = car.bottoms(u)[1]
        box(mb, (car.half_w(u) - 0.01 * W, y - 0.02 * H, u), (car.half_w(u) + 0.025 * W, y + 0.05 * H, ub), tag, 810 + i)

def diffuser(car, mb, tag="trim"):
    L, H, W = car.L, car.H, car.W
    yb = car.bottoms(L)[1]
    for x in (0.08, 0.18, 0.28):
        box(mb, (x * W, yb - 0.02 * H, L - 0.06 * L), (x * W + 0.012 * W, yb + 0.07 * H, L + 0.02 * L), tag, 820)
    box(mb, (0.0, yb - 0.025 * H, L - 0.07 * L), (0.34 * W, yb - 0.005 * H, L + 0.02 * L), tag, 825, open_x0=True)

def ducktail(car, mb, tag="trim"):
    L, H, W = car.L, car.H, car.W
    u0 = 0.955 * L
    y = car.top(u0)
    box(mb, (0.0, y - 0.005 * H, u0), (car.half_w(u0) * 0.92, y + 0.035 * H, L + 0.01 * L), tag, 830, open_x0=True)

def wing(car, mb, u, h, chord, span, tag="trim", plate_tag=None):
    L, H, W = car.L, car.H, car.W
    u0 = u * L; y0 = car.top(u0) + h * H
    x1 = span * W / 2
    box(mb, (0.0, y0, u0), (x1, y0 + 0.022 * H, u0 + chord * L), plate_tag or tag, 840, open_x0=True)
    box(mb, (x1, y0 - 0.07 * H, u0 - 0.01 * L), (x1 + 0.012 * W, y0 + 0.06 * H, u0 + chord * L + 0.01 * L), tag, 841)
    xs = x1 * 0.62
    ys = car.top_y_at(u0 + chord * 0.4 * L, xs)
    box(mb, (xs - 0.01 * W, ys - 0.01 * H, u0 + chord * 0.25 * L), (xs + 0.01 * W, y0, u0 + chord * 0.65 * L), tag, 842)

def roof_wing(car, mb, tag="trim", at="bw", span=0.8):
    """roof-edge spoiler for estates/hatches (at="rr" when one raked window fills the tailgate)."""
    p, L, H, W = car.p, car.L, car.H, car.W
    u = p[at] * L
    y = car._gh_roof(u - 0.01 * L) + p.get("roof_crown", .025) * H * 0.5
    box(mb, (0.0, y - 0.01 * H, u - 0.045 * L), (car.half_w(u) * span, y + 0.02 * H, u + 0.02 * L), tag, 850, open_x0=True)

def hood_scoop(car, mb, tag="trim", big=False):
    p, L, H, W = car.p, car.L, car.H, car.W
    u0, u1 = (p["hood_u"] + 0.05) * L, (p["ws"] - 0.06) * L
    y0, y1 = car.top(u0), car.top(u1)
    w = (0.15 if big else 0.11) * W
    hgt = (0.13 if big else 0.06) * H
    # wedge: low at front, tall at back
    pts_lo = [(0, y0 - 0.01 * H, u0), (w, y0 - 0.01 * H, u0), (w, y1 - 0.01 * H, u1), (0, y1 - 0.01 * H, u1)]
    top = [(0, y0 + hgt * 0.3, u0), (w * 0.9, y0 + hgt * 0.3, u0), (w * 0.9, y1 + hgt, u1), (0, y1 + hgt, u1)]
    mb.quad(top[0], top[1], top[2], top[3], tag, 860) if False else mb.quad(top[3], top[2], top[1], top[0], tag, 860)
    mb.quad(pts_lo[1], pts_lo[2], top[2], top[1], tag, 861)
    mb.quad(pts_lo[0], pts_lo[1], top[1], top[0], "under", 862)     # intake mouth
    mb.quad(pts_lo[2], pts_lo[3], top[3], top[2], tag, 863)

def stripes(car, mb, tag, width=0.05, gap=0.025, u0=0.0, u1=1.0, roof=True):
    """twin racing stripes over the hood / roof / deck (right half; mirrored)."""
    p, L, H, W = car.p, car.L, car.H, car.W
    ws, bw = p["ws"], p["bw"]
    # convert lateral widths to arc-length s near the top centre by sampling
    def sfun_for(xa, xb):
        def f(t):
            u = (u0 + (min(u1, ws) - u0) * t) * L
            return (_s_at_x(car, u, xb), _s_at_x(car, u, xa))
        return f
    xa, xb = gap / 2 * W, (gap / 2 + width) * W
    if u0 < ws:
        car.patch(mb, max(u0, 0.004), min(u1, ws - 0.01), lambda t: (_s_at_x(car, (max(u0, .004) + (min(u1, ws - .01) - max(u0, .004)) * t) * L, xb),
                                                                 _s_at_x(car, (max(u0, .004) + (min(u1, ws - .01) - max(u0, .004)) * t) * L, xa)), tag, eps=0.006, nu=10)
    if bw < 0.985 and u1 > bw:
        a, b = bw + 0.005, min(u1, 0.995)
        car.patch(mb, a, b, lambda t: (_s_at_x(car, (a + (b - a) * t) * L, xb), _s_at_x(car, (a + (b - a) * t) * L, xa)), tag, eps=0.006, nu=6)
    if roof and p["kind"] in ("closed", "wagon"):
        # over the glasshouse: follow the roof centreline height
        us = np.linspace(ws * L + 0.01 * L, bw * L - 0.005 * L, 18)
        rc = p.get("roof_crown", 0.025) * H
        def top_at(u, x):
            gh = car._gh_roof(u)
            yb = car.top_y_at(u, car.half_w(u) * p.get("gh_inset", .9))
            k = min(1.0, (gh - yb) / (0.25 * H))
            return gh + rc * k * (1 - 0.6 * (x / (0.3 * W)) ** 2) + 0.007 * H
        for a, b in zip(us, us[1:]):
            mb.quad((xa, top_at(a, xa), a), (xb, top_at(a, xb), a), (xb, top_at(b, xb), b), (xa, top_at(b, xa), b), tag, island=880)
            mb.quad((xa, top_at(a, xa), a), (xa, top_at(b, xa), b), (xb, top_at(b, xb), b), (xb, top_at(a, xb), a), tag, island=881)

def _s_at_x(car, u, x):
    """arc-length parameter (rocker->top centre) of the surface point with lateral position x on the top."""
    pts, cum = car._row(u)
    best = None
    for j in range(len(pts) - 1):
        x0, x1 = pts[j][0], pts[j + 1][0]
        if (x0 - x) * (x1 - x) <= 0 and abs(x0 - x1) > 1e-9 and pts[j][1] > pts[0][1]:
            t = (x - x0) / (x1 - x0)
            best = (cum[j] + t * (cum[j + 1] - cum[j])) / cum[-1]
    return 1.0 if best is None else best

def side_band(car, mb, tag, s0=0.12, s1=0.40, u0=None, u1=None):
    L = car.L
    a = (u0 if u0 is not None else (car.uf + car.Ra * 1.2) / L)
    b = (u1 if u1 is not None else (car.ur - car.Ra * 1.2) / L)
    car.patch(mb, a, b, lambda t: (s0, s1), tag, eps=0.006, nu=8)

def lightbar(car, mb, left="ff1a1a", right="1a4dff"):
    """police light bar on the roof (full mesh: one colour each side)."""
    p, L, H, W = car.p, car.L, car.H, car.W
    u = (p["rf"] + 0.30 * (p["rr"] - p["rf"])) * L
    y = car._gh_roof(u) + p.get("roof_crown", .025) * H + 0.01 * H
    box(mb, (-0.30 * W, y, u - 0.02 * L), (0.30 * W, y + 0.015 * H, u + 0.02 * L), "trim", 890)
    box(mb, (-0.28 * W, y + 0.015 * H, u - 0.015 * L), (-0.02 * W, y + 0.06 * H, u + 0.015 * L), "lit:" + left, 891)
    box(mb, (0.02 * W, y + 0.015 * H, u - 0.015 * L), (0.28 * W, y + 0.06 * H, u + 0.015 * L), "lit:" + right, 892)

def pushbar(car, mb):
    bullbar(car, mb, tag="trim", uprights=True)

def front_bumper(car, mb, tag="trim", slats=0, slat_tag="col:8d9196", slat_w=0.40):
    """plain full-width bumper across the lower half of the nose, with optional grille slats between the lamps."""
    L, H, W = car.L, car.H, car.W
    _, _, lo, hi = car.cap_frame(True)
    hw = car.half_w(0.004 * L)
    y0, y1 = lo + 0.10 * (hi - lo), lo + 0.36 * (hi - lo)
    box(mb, (0.0, y0, -0.022 * L), (hw * 0.97, y1, 0.02 * L), tag, 670, open_x0=True)
    beam(mb, (hw * 0.96, 0.5 * (y0 + y1), -0.012 * L), (car.half_w(0.05 * L) + 0.004 * W, 0.5 * (y0 + y1), 0.05 * L), 0.022 * W, y1 - y0, tag, 672)
    for i in range(slats):
        y = lo + (0.46 + 0.36 * (i + 0.5) / slats) * (hi - lo)
        box(mb, (0.0, y - 0.008 * H, -0.006 * L), (slat_w * hw, y + 0.008 * H, 0.004 * L), slat_tag, 674 + i, open_x0=True)

def push_bumper(car, mb, tag="trim"):
    """slim police push bumper between the headlamps (right half; mirrored)."""
    L, H, W = car.L, car.H, car.W
    u, x = -0.018 * L, 0.15 * W
    yb, yt = car.bottoms(0)[1] + 0.05 * H, car.top(0) - 0.02 * H
    beam(mb, (x, yb, u), (x, yt, u), 0.028 * W, 0.016 * L, tag, 660)
    for y in (yb + 0.25 * (yt - yb), yt - 0.012 * H):
        beam(mb, (0.0, y, u), (x, y, u), 0.012 * L, 0.024 * H, tag, 662)
    beam(mb, (x, yb + 0.03 * H, u), (x, yb + 0.03 * H, 0.02 * L), 0.02 * W, 0.024 * H, tag, 664)

def roll_hoops(car, mb, tag="trim"):
    p, L, H, W = car.p, car.L, car.H, car.W
    us = car.seat_rows[0] + 0.035 * L
    yb = car.top_y_at(us, 0.2 * W)
    for xc in (car.seat_x,):
        a = (xc - 0.10 * W, yb - 0.01 * H, us); b = (xc - 0.10 * W, yb + 0.30 * H, us)
        c = (xc + 0.10 * W, yb + 0.30 * H, us); d = (xc + 0.10 * W, yb - 0.01 * H, us)
        for p0, p1 in ((a, b), (b, c), (c, d)):
            beam(mb, p0, p1, 0.025 * W, 0.025 * H, tag, 895)
        beam(mb, b, (xc - 0.10 * W, yb, us + 0.12 * L), 0.02 * W, 0.02 * H, tag, 897)
        beam(mb, c, (xc + 0.10 * W, yb, us + 0.12 * L), 0.02 * W, 0.02 * H, tag, 898)

def build_kit(car, items):
    """items: list of tuples. Returns full MB (mirrored where symmetric)."""
    right, full_extra = MB(), MB()
    for it in items:
        k = it[0]; a = it[1:]
        if k == "splitter": splitter(car, right, *a)
        elif k == "skirts": skirts(car, right, *a)
        elif k == "diffuser": diffuser(car, right, *a)
        elif k == "ducktail": ducktail(car, right, *a)
        elif k == "wing": wing(car, right, *a)
        elif k == "roof_wing": roof_wing(car, right, *a)
        elif k == "scoop": hood_scoop(car, right, *a)
        elif k == "stripes": stripes(car, right, *a)
        elif k == "side_band": side_band(car, right, *a)
        elif k == "roll_hoop": roll_hoops(car, right, *a)
        elif k == "lightbar": lightbar(car, full_extra)
        elif k == "pushbar": pushbar(car, right)
        elif k == "front_bumper": front_bumper(car, right, *a)
        else: raise ValueError(k)
    full = MB(); full.extend(right); full.extend(right.mirrored_x()); full.extend(full_extra)
    return full


def pipe(mb, c, r, u0, u1, isl, n=14):
    """a round pipe along the car, hollow at the back end"""
    ring = lambda r, u: [(c[0] + r * math.cos(2 * math.pi * k / n), c[1] + r * math.sin(2 * math.pi * k / n), u) for k in range(n)]
    out0, out1, in1, in0 = ring(r, u0), ring(r, u1), ring(.80 * r, u1), ring(.80 * r, u1 - 1.6 * r)
    for k in range(n):
        j = (k + 1) % n
        mb.quad(out0[k], out0[j], out1[j], out1[k], "chrome", isl)
        mb.quad(out1[k], out1[j], in1[j], in1[k], "chrome", isl + 1)
        mb.quad(in1[k], in1[j], in0[j], in0[k], "under", isl + 2)
        mb.tri(in0[k], in0[j], (c[0], c[1], u1 - 1.6 * r), "under", isl + 3)

def exhausts(car, mb, n=1, x0=0.30, gap=0.07, r=0.028):
    """round tail pipes poking out under the rear bumper (right half; mirrored)."""
    L, H, W = car.L, car.H, car.W
    yb = car.bottoms(L)[1] + 0.05 * H
    car.pipe_r = 1.15 * r * H
    for i in range(n):
        x = (x0 - i * gap) * W
        pipe(mb, (x, yb), car.pipe_r, L - 0.03 * L, L + 0.025 * L, 960 + i * 4)
        car.pipes += [(x, yb, L + 0.025 * L), (-x, yb, L + 0.025 * L)]

def side_exhaust(car, mb):
    """pipes exiting the sill just ahead of the rear wheel (Sagaris style)."""
    L, H, W = car.L, car.H, car.W
    u = car.ur - car.Ra * 1.25
    y = car.bottoms(u)[1] + 0.05 * H
    x = car.half_w(u)
    for i, dy in enumerate((0.0, 0.07 * H)):
        beam(mb, (x - 0.06 * W, y + dy, u - 0.02 * L), (x + 0.015 * W, y + dy, u - 0.02 * L), 0.035 * H, 0.035 * H, "chrome", 980 + i)

# ---------------------------------------------------------------- everyday details every car gets
def details(car, mb):
    """Door shut lines and handles, bonnet and boot lines, mirror glass, wipers (right half; mirrored).
    Set details=False in a spec to leave them off, doors=2 for a two-door car that has a B-pillar."""
    p, L, H, W = car.p, car.L, car.H, car.W
    def s_at(u, q):
        """body-side polyline position (0 = rocker, 3 = shoulder, 6 = top centre) -> arc-length fraction"""
        pts, cum = car._row(u)
        j = min(len(cum) - 2, int(q))
        return (cum[j] + (q - j) * (cum[j + 1] - cum[j])) / cum[-1]
    def strip(u0, u1, qa, qb, tag="trim", nu=1, eps=0.005):
        car.patch(mb, u0 / L, u1 / L, lambda t: (s_at(u0 + (u1 - u0) * t, qa), s_at(u0 + (u1 - u0) * t, qb)), tag, eps=eps, nu=nu)
    wl = 0.0040 * L                                         # width of a shut line
    # ---- doors
    ua = max(car.uf + car.Ra * 1.10, (p["ws"] + 0.035) * L)
    if p.get("bpillar") and p.get("doors", 4) == 4:
        ub = p["bpillar"] * L
        uc = min(car.ur - car.Ra * 0.45, (p["bw"] - 0.012) * L)
        ends = [ub, uc]
    else:
        back = p["cockpit"][1] if p["kind"] == "roadster" and p.get("cockpit") else (p.get("bpillar") or p["rr"] + 0.01)
        ends = [min(car.ur - car.Ra * 0.95, back * L)]
    for u in [ua] + ends:
        strip(u - wl / 2, u + wl / 2, 0.05, 3.7)
    sill_end = min(ends[-1], car.ur - car.Ra * 1.05)
    if sill_end > ua: strip(ua, sill_end, 0.10, 0.17, nu=6)
    bright = p.get("frame_tag") == "chrome" or p.get("belt_strip") == "chrome"
    tag = p.get("handle_tag", "chrome" if bright else "col:85888d")
    uh = ends[0] - 0.03 * L
    yh = car.surf_q(uh, 2.45)[1]                            # every handle sits at the height of the front one
    for i, u in enumerate(ends):
        u1, u0 = u - 0.013 * L, u - 0.047 * L
        flat_plate(car, mb, u0 - 0.003 * L, u1 + 0.003 * L, yh - 0.017 * H, yh + 0.015 * H, 0.004 * W, "trim", 990 + i)
        x0, x1 = plate_x(car, u0, u1, yh, yh)
        beam(mb, (x0 + 0.008 * W, yh, u0), (x1 + 0.008 * W, yh, u1), 0.012 * W, 0.015 * H, tag, 1000 + 10 * i)
    # ---- bonnet and boot lid
    h0, h1 = (p["hood_u"] + 0.012) * L, (p["ws"] - 0.012) * L
    strip(h0, h1, 4.10, 4.20, nu=10)
    strip(h0 - wl / 2, h0 + wl / 2, 4.10, 6.0)
    if p["kind"] != "wagon" and p["bw"] < 0.93:
        strip((p["bw"] + 0.012) * L, 0.985 * L, 4.20, 4.30, nu=6)
    # ---- mirror glass
    um = (p["ws"] + p.get("mirror_u", 0.035)) * L
    hw = car.half_w(um) * p.get("gh_inset", 0.90)
    y = car.top_y_at(um, hw) + 0.06 * H
    z = um + 0.0305 * L
    mb.quad((hw + 0.018 * W, y + 0.008 * H, z), (hw + 0.066 * W, y + 0.012 * H, z), (hw + 0.066 * W, y + 0.043 * H, z), (hw + 0.018 * W, y + 0.047 * H, z), "col:a9bac6", island=1040)
    # ---- wipers, parked along the bottom of the windscreen
    if p["kind"] != "roadster":
        va, vb = (p["ws"] + 0.012) * L, (p["ws"] + 0.030) * L
        beam(mb, (0.05 * W, car._gh_roof(va) + 0.016 * H, va), (0.29 * W, car._gh_roof(vb) + 0.004 * H, vb), 0.008 * L, 0.008 * H, "trim", 1050)

def plate_x(car, u0, u1, y0, y1):
    """x at both ends of a flat plate that touches the body side without sinking into it"""
    ys = (y0, 0.5 * (y0 + y1), y1)
    a, b, m = (max(car.x_at_y(u, y) for y in ys) for u in (u0, u1, 0.5 * (u0 + u1)))
    bulge = max(0.0, m - 0.5 * (a + b))
    return a + bulge, b + bulge

def flat_plate(car, mb, u0, u1, y0, y1, out, tag, isl):
    """one flat rectangle standing just off the body side: stays straight where the body curves over an arch"""
    x0, x1 = plate_x(car, u0, u1, y0, y1)
    mb.quad((x0 + out, y0, u0), (x0 + out, y1, u0), (x1 + out, y1, u1), (x1 + out, y0, u1), tag, island=isl)

def fuel_flap(car, mb):
    """outline of the filler flap on the right rear wing only (full mesh)."""
    L, H = car.L, car.H
    u0, u1, w = car.ur + 0.30 * car.Ra, car.ur + 0.30 * car.Ra + 0.034 * L, 0.0030 * L
    if u1 > 0.955 * L: return
    yt = car.surf_q(u0, 2.8)[1]; yl = yt - 0.085 * H
    if car.surf_q(u0, 0.6)[1] > yl or car.surf_q(u1, 2.8)[1] < yt - 0.02 * H: return          # no room above the arch
    x0, x1 = plate_x(car, u0, u1, yl, yt)
    def at(u, y): return (x0 + (x1 - x0) * (u - u0) / (u1 - u0) + 0.004 * car.W, y, u)
    for a, b, ya, yb in ((u0, u0 + w, yl, yt), (u1 - w, u1, yl, yt), (u0, u1, yl, yl + 0.010 * H), (u0, u1, yt - 0.010 * H, yt)):
        mb.quad(at(a, ya), at(a, yb), at(b, yb), at(b, ya), "trim", island=1045)

def shark_fin(car, mb, tag="paint"):
    """little aerial fin at the back of the roof (full mesh)."""
    p, L, H, W = car.p, car.L, car.H, car.W
    u = (p["rr"] - 0.035) * L
    y = car._gh_roof(u) + p.get("roof_crown", 0.025) * H
    beam(mb, (0, y + 0.004 * H, u - 0.012 * L), (0, y + 0.018 * H, u + 0.014 * L), 0.016 * W, 0.030 * H, tag, 1060)
