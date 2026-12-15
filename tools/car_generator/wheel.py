"""Unit wheel: radius 1, width 1 along +Y (outer face is +Y). Two materials: rim, tire."""
import math, numpy as np
from geom import MB, lathe

STYLES = {
    # name: (spokes, fill, dish, rim_grey, lip_ratio)
    "spoke5":  (5, 0.44, 0.10, 0.78, 0.64),
    "spoke10": (10, 0.30, 0.12, 0.80, 0.66),
    "spoke7":  (7, 0.38, 0.10, 0.78, 0.66),
    "multi":   (15, 0.36, 0.14, 0.74, 0.66),
    "twin":    (12, 0.28, 0.10, 0.76, 0.66),
    "y5":      (5, 0.55, 0.06, 0.72, 0.66),
    "classic": (5, 0.28, 0.16, 0.86, 0.60),
    "dish":    (8, 0.72, 0.04, 0.55, 0.58),
    "race":    (6, 0.42, 0.18, 0.40, 0.68),
}

def build_wheel(style):
    N, fill, dish, grey, R = STYLES[style]
    mb = MB()
    nseg = 20
    # ---- tire (matte) ----
    tire = [(R + 0.01, -0.40), (0.86, -0.49), (0.985, -0.42), (1.0, -0.30),
            (1.0, 0.30), (0.985, 0.42), (0.86, 0.49), (R + 0.01, 0.42)]
    lathe(mb, tire, nseg, "tire", island=1)
    # inner back disc (brake / dark hub area), faces -Y
    c = (0, -0.40, 0)
    for i in range(nseg):
        a0 = 2 * math.pi * i / nseg; a1 = 2 * math.pi * (i + 1) / nseg
        p0 = (R * math.cos(a0), -0.40, R * math.sin(a0)); p1 = (R * math.cos(a1), -0.40, R * math.sin(a1))
        mb.tri(c, p0, p1, "tire", island=2)
    # brake disc seen through spokes (faces +Y), slightly inside
    yb = 0.05
    c = (0, yb, 0)
    for i in range(nseg):
        a0 = 2 * math.pi * i / nseg; a1 = 2 * math.pi * (i + 1) / nseg
        p0 = (R * 0.98 * math.cos(a0), yb, R * 0.98 * math.sin(a0)); p1 = (R * 0.98 * math.cos(a1), yb, R * 0.98 * math.sin(a1))
        mb.tri(c, p1, p0, "tire", island=3)
    # ---- rim (shiny) ----
    # lip + barrel: outer lip at y=0.43, barrel going in
    yl = 0.43
    rim = [(R - 0.10, yb + 0.02), (R - 0.01, yl - 0.10), (R - 0.03, yl), (R + 0.012, yl + 0.01), (R + 0.02, 0.40)]
    lathe(mb, rim[::-1], nseg, "rim", island=4)
    # spokes: from hub (r=0.17) to barrel (r=R-0.06), ridge raised
    yh = yl - 0.02 + dish * 0.25          # hub face height
    ys = yl - 0.05 - dish * 0.3           # where spoke meets barrel
    hub_r = 0.17
    for s in range(N):
        a = 2 * math.pi * s / N
        half = math.pi / N * fill
        def P(r, ang, y):
            return (r * math.cos(ang), y, r * math.sin(ang))
        r0, r1 = hub_r, R - 0.06
        # outer end slightly wider in angle than hub end (looks better)
        h0, h1 = half * 1.5, half
        L0, M0, R0 = P(r0, a - h0, yh - 0.02), P(r0, a, yh + 0.025), P(r0, a + h0, yh - 0.02)
        L1, M1, R1 = P(r1, a - h1, ys - 0.02), P(r1, a, ys + 0.02), P(r1, a + h1, ys - 0.02)
        # faces must point +Y (outward). Order verified by normal check below.
        for q in ((L0, L1, M1, M0), (M0, M1, R1, R0)):
            n = np.cross(np.subtract(q[1], q[0]), np.subtract(q[2], q[0]))
            if n[1] < 0: q = q[::-1]
            mb.quad(*q, "rim", island=5 + s)
    # hub cap: small cone
    cc = (0, yh + 0.05, 0)
    for i in range(10):
        a0 = 2 * math.pi * i / 10; a1 = 2 * math.pi * (i + 1) / 10
        p0 = (hub_r * 1.05 * math.cos(a0), yh, hub_r * 1.05 * math.sin(a0)); p1 = (hub_r * 1.05 * math.cos(a1), yh, hub_r * 1.05 * math.sin(a1))
        mb.tri(cc, p1, p0, "rim", island=99)
    return mb, grey
