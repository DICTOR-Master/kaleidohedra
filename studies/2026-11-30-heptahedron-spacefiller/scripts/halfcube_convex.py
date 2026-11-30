# Convex solids made of whole cubes and half cubes (1 Dec 2026, DICTO "i wonder if the heptahedra combinations could generate new
# classes of solids ... proceed with half cube combinations"; with Claude (Anthropic)). Every DICTO heptahedron is an affine image
# of the half cube (Proposition 3), so these shapes, stretched, give a family for each piece. In the unit-cube grid a cube may be
# whole or halved by one of its 4 hexagonal centre planes n . x = n . (c + 1/2), n = (+-1, +-1, +-1). A convex union of such
# pieces has faces only on grid planes and on such centre planes, so it is P = box (integer) cut by halfspaces n . x <= h for the
# 8 diagonal directions n, with h a centre-plane value. Exactness test per cube on 216 jittered sample points: empty, whole, or
# exactly one of the 8 half cubes. Kept solids are classified up to the 48 symmetries of the cube and translation (exact vertex
# sets from the halfspaces). Usage: halfcube_convex.py LMAX
import sys, itertools, numpy as np
from scipy.spatial import HalfspaceIntersection, ConvexHull
LMAX = int(sys.argv[1]) if len(sys.argv) > 1 else 2
DIRS = [np.array(s) for s in itertools.product((1, -1), repeat=3)]
g = (np.arange(6) + 0.5) / 6 + 0.0137
U = np.stack(np.meshgrid(g, g, g, indexing='ij'), -1).reshape(-1, 3)          # 216 points in the unit cube, off every plane
HALF = []                                                                        # the 8 half cubes of the unit cube as masks
for n in DIRS[:4]:
    c = n @ np.full(3, 0.5); HALF.append(U @ n < c); HALF.append(U @ n > c)
HALF = np.array(HALF)
OPS = [np.array(P) * np.array(s) for P in itertools.permutations(np.eye(3, dtype=int)) for s in itertools.product((1, -1), repeat=3)]
OPS = [np.array([[s[i] * P[i][j] for j in range(3)] for i in range(3)]) for P in itertools.permutations([[1, 0, 0], [0, 1, 0], [0, 0, 1]]) for s in itertools.product((1, -1), repeat=3)]
def canon(V):
    best = None
    for M in OPS:
        W = np.round(2 * (V @ M.T)).astype(int); W = W - W.min(0); k = tuple(sorted(map(tuple, W)))
        best = k if best is None or k < best else best
    return best
found = {}
for L in itertools.product(range(1, LMAX + 1), repeat=3):
    if list(L) != sorted(L): continue                                            # boxes up to symmetry
    cubes = [np.array(c) for c in itertools.product(*[range(l) for l in L])]
    P = np.vstack([c + U for c in cubes]); ncube = len(cubes)
    opts = []
    for n in DIRS:
        hs = sorted({float(n @ (c + 0.5)) for c in cubes})
        lo, hi = min(n @ np.array(v) for v in itertools.product(*[(0, l) for l in L])), max(n @ np.array(v) for v in itertools.product(*[(0, l) for l in L]))
        hs = [h for h in hs if lo < h < hi]
        opts.append([None] + hs)
    for choice in itertools.product(*opts):
        inside = np.ones(len(P), bool)
        for n, h in zip(DIRS, choice):
            if h is not None: inside &= (P @ n < h)
        good = True; npieces = 0
        for i in range(ncube):
            m = inside[i * 216:(i + 1) * 216]; s = m.sum()
            if s == 0: continue
            if s == 216: npieces += 2; continue
            if any((m == hm).all() for hm in HALF): npieces += 1; continue
            good = False; break
        if not good or npieces == 0: continue
        H = [np.r_[-np.eye(3)[a], 0.0] for a in range(3)] + [np.r_[np.eye(3)[a], -L[a]] for a in range(3)]
        H += [np.r_[n, -h] for n, h in zip(DIRS, choice) if h is not None]
        ip = P[inside].mean(0)
        try: V = HalfspaceIntersection(np.array(H, float), ip).intersections
        except Exception: continue
        V = np.unique(np.round(V, 9), axis=0); hull = ConvexHull(V)
        if abs(hull.volume - npieces / 2) > 1e-6: continue                       # must be exactly the union
        key = canon(V)
        if key not in found:
            fac = {}
            for s_, e in zip(hull.simplices, hull.equations): fac.setdefault(tuple(np.round(e, 7)), set()).update(s_)
            kinds = sorted(len(v) for v in fac.values())
            found[key] = (npieces, len(V), {k: kinds.count(k) for k in sorted(set(kinds))}, V)
print(f"convex unions of whole and half cubes within boxes up to {LMAX}: {len(found)} shapes up to symmetry")
for key, (n, nv, kinds, V) in sorted(found.items(), key=lambda x: (x[1][0], x[1][1])):
    E = sorted({round(float(np.linalg.norm(V[a] - V[b])), 6) for a, b in itertools.combinations(range(len(V)), 2)})[:3]
    print(f"  {n:3d} half cubes, {nv:3d} vertices, faces by sides {kinds}, shortest distances {E}")
    if nv in (12, 16): print("     vertices (x2):", sorted(map(tuple, np.round(2 * V).astype(int).tolist())))
print("FINAL ok" if found else "FINAL FAIL")
