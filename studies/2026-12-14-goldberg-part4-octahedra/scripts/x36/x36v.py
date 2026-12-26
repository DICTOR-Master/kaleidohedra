# DICTO 26 Dec: "is it something like a prism". 2024-28 has 10 corners and 2 hexagons, so the hexagons share an edge
# (6 + 6 - 2 = 10): a wedge like a cut-down triangular prism. Drawing: front hexagon = the 16-I face L T1 T2 R M2 M1
# (x - y - z = -3), bottom hexagon in the plane x = y hinged on M1 M2 = (1,1,3)(-1,-1,3). Free: the other four bottom corners,
# a mirror pair (s1,s1,z1),(-s1,-s1,z1) and (s2,s2,z2),(-s2,-s2,z2), inside 16-I. Report every hull with code 2024-28.
import numpy as np
exec(open('x36i.py').read().split("cands = {")[0])
F1 = np.array([[1,3,1],[-1,3,-1],[-3,1,-1],[-3,-1,1],[-1,-1,3],[1,1,3]], float)
inside = lambda p: np.all(H16[:, :3] @ p + H16[:, 3] <= 1e-9)
grid_s = np.round(np.arange(0.0, 3.01, 0.125), 4); grid_z = np.round(np.arange(-3, 3.01, 0.125), 4)
cand = [(s, z) for s in grid_s for z in grid_z if inside(np.array([s, s, z])) and inside(np.array([-s, -s, z]))]
print("admissible bottom points (pairs):", len(cand))
hits = {}
for i, (s1, z1) in enumerate(cand):
    for (s2, z2) in cand[i+1:]:
        P = np.vstack([F1, [[s1,s1,z1],[-s1,-s1,z1],[s2,s2,z2],[-s2,-s2,z2]]])
        try: h = ConvexHull(P)
        except Exception: continue
        if len(h.vertices) < 10: continue
        c = code(P)
        if c[3] == "2024-28":
            v = round(h.volume, 4); hits.setdefault(v, []).append((s1, z1, s2, z2))
print("2024-28 hulls by volume (16-I = 64, a quarter = 16):")
for v in sorted(hits): print("  vol", v, "count", len(hits[v]), "e.g.", hits[v][:3])
