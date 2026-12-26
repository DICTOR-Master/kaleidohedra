# 8-XXXVI: every set of 10 corners of 16-I (C(16,10) = 8008): hulls with code 2024-28; volume (16-I = 64; a quarter = 16).
import numpy as np, itertools
exec(open('x36i.py').read().split("cands = {")[0])
V16 = dedup(verts(H16)); print("16-I corners", len(V16), code(V16)[3])
hits = []
for S in itertools.combinations(range(len(V16)), 10):
    P = V16[list(S)]
    try: h = ConvexHull(P)
    except Exception: continue
    if len(h.vertices) < 10: continue
    c = code(P)
    if c[3] == "2024-28": hits.append((round(h.volume, 6), [tuple(int(round(t)) if abs(t-round(t))<1e-9 else round(t,3) for t in V16[i]) for i in S]))
vols = sorted(set(h[0] for h in hits)); print("2024-28 hulls:", len(hits), " volumes:", vols)
for v, s in hits:
    if abs(v - 16) < 1e-6: print("QUARTER:", s)
