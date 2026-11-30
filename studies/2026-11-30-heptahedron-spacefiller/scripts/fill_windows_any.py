# Window filling for any solid, including the non-crystallographic ones (1 Dec 2026, DICTO "try the dodecahedron and icosahedron
# windows too"; with Claude (Anthropic)). The growth steps 2/3 (X - O) of the dodecahedron and icosahedron span a rank-6 module, dense
# in space, so the candidates are found by a bounded search: from every placed piece, every body orientation moved by one step +-g of
# the growth (all steps of all pieces). A candidate is kept only if its centroid lies inside the hull of the d-shell build in an empty
# voxel, and none of its voxels is taken; each placed piece is then checked exactly-in-floats against its neighbours (LP depth of
# overlap < 1e-7). Repeated until nothing more fits. Outcome: hull share left empty, bodies added. Usage: fill_windows_any.py SOLID D
import sys, numpy as np
from scipy.spatial import ConvexHull
NM, D = sys.argv[1], int(sys.argv[2]); RES = int(sys.argv[3]) if len(sys.argv) > 3 else 40
exec(open('layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
PLAT = solids()
if NM in PLAT: tets = PLAT[NM]
else:                                                   # Catalan (7) and Archimedean (11): pieces as in shells_any.py
    _a = sys.argv; sys.argv = ['x', '0']; _s = open('shells_any.py').read(); exec(_s[:_s.index('D = int(sys.argv[1])')]); sys.argv = _a
    tets = cat_tets(NM) if NM in [k.split(' (')[0] for k in ARCH] else arch_tets(NM)
tets = [np.array(T, float) for T in tets]; NB = len(tets)
import os
if os.environ.get('INV'):                               # also the pieces turned through the centre (-T: a rotated copy of the same piece)
    have_k = {tuple(np.round(np.sort(cut(list(T)), 0).ravel(), 6)) for T in tets}
    tets = tets + [-T for T in tets if tuple(np.round(np.sort(cut(list(-T)), 0).ravel(), 6)) not in have_k]
gens = np.unique(np.round([2 / 3 * (T[m] - T[0]) for T in tets for m in (1, 2, 3)], 9), axis=0); gens = np.r_[gens, -gens]
import itertools
COMBO = len(sys.argv) > 4 and sys.argv[4] == 'combo'   # also sums c1 g1 + c2 g2 + c3 g3 (c in -1, 0, 1) of a placed piece's own steps,
own = [np.array([c @ np.array([2 / 3 * (T[m] - T[0]) for m in (1, 2, 3)]) for c in itertools.product((-1, 0, 1), repeat=3)]) for T in tets]
c0 = np.array([cut(list(T)).mean(0) for T in tets])     # which reach the partner that makes the rhombohedron (Prop 3)
rk = lambda t: tuple(np.round(t, 7))
lay = [{(i, rk(np.zeros(3))) for i in range(NB)}]; have = set(lay[0])
for d in range(1, D + 1):
    nx = {(i, rk(np.array(t) + 2 / 3 * (tets[i][m] - tets[i][0]))) for i, t in lay[-1] for m in (1, 2, 3)} - have
    have |= nx; lay.append(nx)
geo = lambda i, t: cut(list(tets[i])) + np.array(t)
hullD = ConvexHull(np.vstack([geo(i, t) for i, t in have])); R = np.abs(hullD.points).max() * 1.05 + 3 * np.linalg.norm(gens, axis=1).max()   # wide box: see fill_windows.py fix
h = R / RES; N = RES; jit = np.array([0.0123, 0.0371, 0.0219]) * h
eqD = hullD.equations
def vox(i, t):
    c = geo(i, t); H = ConvexHull(c); lo = np.floor(c.min(0) / h).astype(int); hi = np.ceil(c.max(0) / h).astype(int) + 1
    g = np.stack(np.meshgrid(*[np.arange(a, b) for a, b in zip(lo, hi)], indexing='ij'), -1).reshape(-1, 3)
    P = (g + 0.5) * h + jit; g = g[(P @ H.equations[:, :3].T + H.equations[:, 3] < 0).all(1)] + N
    return g if ((g >= 0) & (g < 2 * N)).all() else None
occ = np.zeros((2 * N,) * 3, np.int16)
for p in have:
    v = vox(*p); occ[v[:, 0], v[:, 1], v[:, 2]] += 1
ax_ = (np.arange(-N, N) + 0.5) * h; X, Y, Z = np.meshgrid(ax_, ax_, ax_, indexing='ij')
inD = ((np.stack([X, Y, Z], -1).reshape(-1, 3) + jit) @ eqD[:, :3].T + eqD[:, 3] < 0).all(1).reshape(X.shape)
cov0 = (occ[inD] > 0).mean(); ov0 = int((occ > 1).sum())
placed = list(have); front = list(have); added = []; seen = set(have); rounds = 0; lpfail = 0
cents = {p: geo(*p).mean(0) for p in placed}
while front and rounds < 12:
    rounds += 1; cand = {}
    for j, t in front:
        steps = np.r_[gens, own[j]] if COMBO else gens
        for g in steps:
            tt = np.array(t) + g; C = c0 + tt
            okc = (C @ eqD[:, :3].T + eqD[:, 3] < 0).all(1)
            for i in np.nonzero(okc)[0]:
                q = (int(i), rk(tt))
                if q in seen: continue
                seen.add(q); c = C[i]
                k = np.floor((c - jit) / h).astype(int) + N
                if occ[tuple(np.clip(k, 0, 2 * N - 1))]: continue
                cand[q] = np.linalg.norm(c)
    nf = []
    for q in sorted(cand, key=cand.get):
        v = vox(*q)
        if v is None or occ[v[:, 0], v[:, 1], v[:, 2]].any(): continue
        A = geo(*q); c = A.mean(0)
        if any(ov(A, geo(*p)) > 1e-7 for p in placed if np.linalg.norm(cents[p] - c) < 3 * h * RES / 10 + 4): lpfail += 1; continue
        occ[v[:, 0], v[:, 1], v[:, 2]] += 1; placed.append(q); cents[q] = c; added.append(q); nf.append(q)
    front = nf
    print(f"  round {rounds}: {len(cand)} candidates, {len(nf)} placed", flush=True)
cov1 = (occ[inD] > 0).mean(); ov1 = int((occ > 1).sum())
cen = np.zeros(3)
print(f"{NM} d={D}: build {len(have)} pieces ({len(have) / NB:.0f} bodies); grid {2 * N}^3; {len(gens)} step vectors")
print(f"  hull covered: build {100 * cov0:.3f}% -> after filling {100 * cov1:.3f}% (+{len(added)} pieces = {len(added) / NB:.3f} bodies); "
      f"overlapping voxels {ov0} / {ov1}; LP rejections {lpfail}")
for f in (0.6, 0.8, 0.9):
    Hs = ConvexHull(f * hullD.points[hullD.vertices]); inS = ((np.stack([X, Y, Z], -1).reshape(-1, 3) + jit) @ Hs.equations[:, :3].T + Hs.equations[:, 3] < 0).all(1).reshape(X.shape)
    print(f"  uncovered inside the hull scaled by {f}: {100 * (occ[inS] == 0).mean():.3f}%")
import os, pickle
if os.environ.get('DUMP'):
    pickle.dump({'build': [geo(i, t) for i, t in have], 'fill': [geo(i, t) for i, t in added]}, open(os.environ['DUMP'], 'wb'))
print("FINAL ok" if ov0 == 0 and ov1 == 0 else "FINAL FAIL (overlap)")
