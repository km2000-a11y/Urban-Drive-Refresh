"""Tiny triangle-soup mesh builder with crease-angle normals.
Convention while building: triangles are CCW when seen from outside (normal = (b-a)x(c-a)).
Godot wants clockwise front faces, so export() flips the order."""
import numpy as np, math

class MB:
    def __init__(self):
        self.P = []      # list of 3x3 arrays
        self.T = []      # tags
        self.S = []      # smoothing island id (faces only smooth with same island)
    def tri(self, a, b, c, tag, island=0):
        a, b, c = (np.asarray(v, float) for v in (a, b, c))
        n = np.cross(b - a, c - a)
        if np.linalg.norm(n) < 1e-12:
            return
        self.P.append(np.array([a, b, c])); self.T.append(tag); self.S.append(island)
    def quad(self, a, b, c, d, tag, island=0):
        # a-b-c-d CCW from outside
        self.tri(a, b, c, tag, island); self.tri(a, c, d, tag, island)
    def extend(self, other):
        self.P += other.P; self.T += other.T; self.S += other.S
    def mirrored_x(self):
        m = MB()
        for p, t, s in zip(self.P, self.T, self.S):
            q = p.copy(); q[:, 0] *= -1
            m.P.append(q[[0, 2, 1]]); m.T.append(t); m.S.append(s)
        return m
    def transformed(self, M):
        m = MB()
        for p, t, s in zip(self.P, self.T, self.S):
            q = (M[:3, :3] @ p.T).T + M[:3, 3]
            if np.linalg.det(M[:3, :3]) < 0:
                q = q[[0, 2, 1]]
            m.P.append(q); m.T.append(t); m.S.append(s)
        return m

    def build(self, crease_deg=42.0, weld=1e-5):
        """Returns {tag: (V(n,3), N(n,3), I(m,))} with Godot (clockwise) winding."""
        if not self.P:
            return {}
        P = np.array(self.P)                     # F,3,3
        F = len(P)
        key = np.round(P.reshape(-1, 3) / weld).astype(np.int64)
        _, vid = np.unique(key, axis=0, return_inverse=True)
        vid = vid.reshape(F, 3)
        fn = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0])
        area = np.linalg.norm(fn, axis=1)
        fnu = fn / area[:, None]
        cosc = math.cos(math.radians(crease_deg))
        isl = np.array(self.S)
        # vertex -> faces
        from collections import defaultdict
        vf = defaultdict(list)
        for f in range(F):
            for c in range(3):
                vf[vid[f, c]].append(f)
        out = {}
        tags = self.T
        for f in range(F):
            pass
        corner_n = np.zeros((F, 3, 3))
        for f in range(F):
            for c in range(3):
                acc = np.zeros(3)
                for g in vf[vid[f, c]]:
                    if isl[g] != isl[f]:
                        continue
                    if fnu[g] @ fnu[f] >= cosc:
                        # angle weight at that corner
                        acc += fn[g]
                n = np.linalg.norm(acc)
                corner_n[f, c] = acc / n if n > 0 else fnu[f]
        for tag in sorted(set(tags)):
            idx = [f for f in range(F) if tags[f] == tag]
            V, N, I = [], [], []
            lut = {}
            for f in idx:
                for c in (0, 2, 1):          # flip to clockwise
                    p = P[f, c]; n = corner_n[f, c]
                    k = (vid[f, c], tuple(np.round(n, 3)))
                    if k not in lut:
                        lut[k] = len(V); V.append(p); N.append(n)
                    I.append(lut[k])
            out[tag] = (np.array(V), np.array(N), np.array(I, dtype=np.int64))
        return out

def lathe(mb, profile, nseg, tag, phase=0.0, island=0, axis_y=True):
    """profile: list of (r, y) points; revolved around Y. Order so that walking the profile
    with the outside on the left... we just compute and let the caller pick order."""
    rings = []
    for i in range(nseg + 1):
        a = phase + 2 * math.pi * i / nseg
        rings.append([(r * math.cos(a), y, r * math.sin(a)) for r, y in profile])
    for i in range(nseg):
        for k in range(len(profile) - 1):
            a, b = rings[i][k], rings[i][k + 1]
            c, d = rings[i + 1][k + 1], rings[i + 1][k]
            mb.quad(a, b, c, d, tag, island)
