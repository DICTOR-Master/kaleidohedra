# Do the Penta-die's heptahedra fill space with no gaps as the shells grow? (DICTO 6 Dec 2026: "shells filling fully on heptahedron
# Penta-die?"). With Claude (Anthropic). Double precision, random points.
# Pieces: body (360), their flips, shell-1 copies (1080) and the copies' flips. Points: uniform in balls of radius r (fractions of the
# die's inradius 1); each point is tested against every nearby piece (inside a convex piece: all face planes). Reported per r: points in
# no piece (gaps) and in two or more (overlaps). Control: the same for the regular dodecahedron's 60 (expected: no gaps inside).
import json, sys, os, itertools, numpy as np
from scipy.spatial import ConvexHull, cKDTree
_src = open('scripts/penta_shells.py').read(); exec(_src.split('\ngrow(tets(DV, DF)')[0].replace('NS = int(sys.argv[1]) if len(sys.argv) > 1 else 1', 'NS = 1'))
def flipT(T):
    a = [(2 / 3) * (T[i] - T[0]) for i in (1, 2, 3)]; c = T[0] + sum(a) / 2; return 2 * c - cut(T)
def pieces(core):
    P = [cut(T) for T in core] + [flipT(T) for T in core]; seen = {tuple(np.round(T.ravel(), 7)) for T in core}
    layer = list(core)
    for _ in range(int(os.environ.get('NSH', '1'))):
        new = []
        for T in layer:
            for x in (1, 2, 3):
                U = T + (2 / 3) * (T[x] - T[0]); k = tuple(np.round(U.ravel(), 7))
                if k not in seen: seen.add(k); new.append(U); P += [cut(U), flipT(U)]
        layer = new
    return P
def test(core, label, radii, n=6000, seed=1):
    P = pieces(core); H = [ConvexHull(p).equations for p in P]; cen = np.array([p.mean(0) for p in P]); rad = max(np.ptp(p, 0).max() for p in P)
    tree = cKDTree(cen); rng = np.random.default_rng(seed); res = []
    for r in radii:
        x = rng.normal(size=(n, 3)); x /= np.linalg.norm(x, axis=1)[:, None]; x *= r * rng.random(n)[:, None] ** (1 / 3)
        cnt = np.zeros(n, int)
        for i, p in enumerate(x):
            for j in tree.query_ball_point(p, rad):
                if np.all(H[j][:, :3] @ p + H[j][:, 3] <= 1e-9): cnt[i] += 1
        res.append((r, int((cnt == 0).sum()), int((cnt >= 2).sum())))
        print(f'{label} r = {r:.2f}: {len(P)} pieces; of {n} points {res[-1][1]} in no piece, {res[-1][2]} in two or more', flush=True)
    return res
radii = [float(r) for r in os.environ.get('RADII', '0.9,1.0,1.1').split(',')]
c = test(tets(DV, DF), 'CONTROL dodecahedron', radii)
p = test(tets(V, F), 'Penta-die', radii)
ok = c[0][1] == 0
print('FINAL ok' if ok else 'FINAL FAIL (control has gaps inside: method or rule wrong)')
