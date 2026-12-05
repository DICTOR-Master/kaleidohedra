#!/usr/bin/env python3
"""The solids allowed by the classification, built and checked (6 Dec 2026). With Claude (Anthropic).

Every convex solid with rotational icosahedral symmetry whose faces are 12 regular pentagons and parallelograms (plus,
in the second family, faces centred on the 3-fold axes) is a Minkowski sum T0 + Z (README, Steps 2-4): T0 the
dodecahedron D (pentagons turned 36 deg from the Penta-die's) or the icosidodecahedron ID (Penta-die orientation), Z the
zonotope of the belts. Here, with all edges 1 (the rhombus condition):
  ID + RT : RT the rhombic triacontahedron (6 unit 5-fold segments)   -> the nearest to the Penta-die's size
  ID + Z10: 10 unit 3-fold segments (the rhombic enneacontahedron)
  D + RT, D + Z10: controls (the theory says the 2-fold faces of Z land on edges of D and become hexagons)
  D + Z60: one generic 60-vector orbit (chiral): control for Step 5 of the README (pairs v, R_A v of belt vectors give
           faces of Z on the edges of D, so hexagons appear for every belt set)
Faces are read off the convex hull (coplanar triangles merged, collinear points dropped) and classified: regular pentagon
(edge 1), triangle, square, golden rhombus (diagonals in ratio phi), other rhombus, other.
Double precision; the face counts and shapes are checked against the predictions. -> data/minkowski.json
"""
import json, itertools, numpy as np
from scipy.spatial import ConvexHull
phi = (1 + 5 ** .5) / 2
un = lambda v: np.asarray(v, float) / np.linalg.norm(v)
def rotm(axis, ang):
    a = un(axis); K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    return np.eye(3) + np.sin(ang) * K + (1 - np.cos(ang)) * K @ K
def closure(gens):
    G = [np.eye(3)]; k = 0
    while k < len(G):
        for g in gens:
            h = g @ G[k]
            if not any(np.abs(h - x).max() < 1e-9 for x in G): G.append(h)
        k += 1
    return G
P3 = np.array([[0, 0, 1], [1, 0, 0], [0, 1, 0.]])
ROT = closure([P3, rotm((0, 0, 1), np.pi), rotm((0, phi, 1), 2 * np.pi / 5)]); assert len(ROT) == 60
def axes(v):
    out = []
    for g in ROT:
        w = g @ un(v)
        if not any(min(np.abs(w - x).max(), np.abs(w + x).max()) < 1e-9 for x in out): out.append(w)
    return np.array(out)
FIVE, THREE, TWO = axes((0, phi, 1)), axes((1, 1, 1)), axes((1, 0, 0))
assert (len(FIVE), len(THREE), len(TWO)) == (6, 10, 15)
n5 = FIVE[0]
# T0 solids with edge 1, vertices from the axes: ID vertices = phi * (30 2-fold directions); D vertices = circumradius * 3-folds
IDv = phi * np.vstack([TWO, -TWO]); Dv = (3 ** .5 * phi / 2) * np.vstack([THREE, -THREE])
def edges_of(V):
    d = np.linalg.norm(V[:, None] - V[None], axis=2); m = d[d > 1e-9].min(); return m
assert abs(edges_of(IDv) - 1) < 1e-12 and abs(edges_of(Dv) - 1) < 1e-12
def msum(V, gens):
    """V + sum of centred segments [-g/2, g/2], hull vertices after each step"""
    P = V.copy()
    for g in gens:
        P = np.vstack([P + g / 2, P - g / 2]); P = P[ConvexHull(P).vertices]
    return P
def faces(V, tol=1e-7):
    hull = ConvexHull(V); groups = {}
    for eq, simp in zip(hull.equations, hull.simplices):
        key = None
        for k in groups:
            if np.abs(np.array(k) - eq).max() < tol: key = k; break
        groups.setdefault(key if key else tuple(eq), set()).update(simp)
    out = []
    for key, idx in groups.items():
        n = np.array(key[:3]); idx = list(idx); c = V[idx].mean(0); u = un(V[idx[0]] - c); w = np.cross(n, u)
        idx.sort(key=lambda j: np.arctan2((V[j] - c) @ w, (V[j] - c) @ u))
        # drop collinear points
        keep = []
        for k, j in enumerate(idx):
            a, b = V[idx[k - 1]], V[idx[(k + 1) % len(idx)]]
            if np.linalg.norm(np.cross(V[j] - a, b - V[j])) > 1e-9: keep.append(j)
        out.append((n, key[3], keep))
    return out
def classify(V, f, n, edge=1.0, tol=1e-8):
    P = V[f]; k = len(f); L = np.linalg.norm(np.roll(P, -1, 0) - P, axis=1)
    if k == 5:
        diag = np.linalg.norm(P[2] - P[0]) if True else 0
        return 'regular pentagon' if np.ptp(L) < tol and abs(L[0] - edge) < tol and abs(diag / L[0] - phi) < tol else 'other pentagon'
    if k == 3: return 'triangle' if np.ptp(L) < tol else 'other triangle'
    if k == 4:
        par = np.linalg.norm(P[0] + P[2] - P[1] - P[3]) < tol
        if not (par and np.ptp(L) < tol): return 'other quadrilateral'
        d1, d2 = sorted([np.linalg.norm(P[2] - P[0]), np.linalg.norm(P[3] - P[1])])
        if abs(d1 - d2) < tol: return 'square'
        if abs(d2 / d1 - phi) < tol: return 'golden rhombus'
        return f'rhombus {d2 / d1:.4f}'
    return f'{k}-gon'
rng = np.random.default_rng(7)
w60 = un(rng.normal(size=3)); G60 = np.array([g @ w60 for g in ROT])
cases = [('ID + RT', IDv, FIVE), ('ID + Z10', IDv, THREE), ('D + RT', Dv, FIVE), ('D + Z10', Dv, THREE), ('D + Z60', Dv, G60)]
res, ok = {}, True
for name, V0, gens in cases:
    V = msum(V0, gens); Fs = faces(V)
    kinds = {}
    for n, off, f in Fs: kinds.setdefault(classify(V, f, n), []).append(f)
    E = sum(len(f) for _, _, f in Fs) // 2
    h5 = max(V @ n5)
    print(f"{name}: F {len(Fs)}, E {E}, V {len(V)} (Euler {len(V) - E + len(Fs)}); pentagon distance/edge {h5:.6f};",
          {k: len(v) for k, v in sorted(kinds.items())})
    res[name] = dict(V=V, Fs=Fs, kinds=kinds, h5=h5, E=E)
    ok &= len(V) - E + len(Fs) == 2
# predictions
k = res['ID + RT']['kinds']
ok &= {a: len(b) for a, b in k.items()} == {'regular pentagon': 12, 'triangle': 20, 'square': 60, 'golden rhombus': 30}
ok &= abs(res['ID + RT']['h5'] - ((1 + 2 / 5 ** .5) ** .5 + phi)) < 1e-9
ok &= any('-gon' in a for a in res['D + RT']['kinds']) and any('-gon' in a for a in res['D + Z10']['kinds'])
ok &= any('-gon' in a for a in res['D + Z60']['kinds']) and any('-gon' in a for a in res['ID + Z10']['kinds'])
# the near miss at the Penta-die's scale: pentagons at distance 1
sc = 1 / res['ID + RT']['h5']; V = res['ID + RT']['V'] * sc
out = dict(note="Minkowski sum icosidodecahedron + rhombic triacontahedron, all edges equal, scaled so the 12 pentagons lie at "
                "distance 1 (the Penta-die's). Double precision; exact description in the README.",
           scale_edge=sc, vertices=V.tolist(),
           faces={a: [[int(j) for j in f] for f in b] for a, b in res['ID + RT']['kinds'].items()},
           summary={nm: dict(F=len(r['Fs']), E=r['E'], V=len(r['V']), distance_over_edge=r['h5'],
                             kinds={a: len(b) for a, b in r['kinds'].items()}) for nm, r in res.items()})
json.dump(out, open('minkowski.json', 'w'), indent=1)
print(f"ID + RT at pentagon distance 1: edge {sc:.10f} (Penta-die 0.3254836599)")
print("FINAL ok" if ok else "FINAL FAILED")
