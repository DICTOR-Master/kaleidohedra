# Gaps of the 80-piece cluster (30 Nov 2026, DICTO "when all 12 pits are filled is there empty space between the layers"; with
# Claude (Anthropic)). Rays from the body's surface outward and a grid over one icosahedron face: is a point inside a piece, and is
# any empty region closed off (empty below, filled above along a ray)?
import itertools, numpy as np
from scipy.spatial import ConvexHull
exec(open('sink5.py').read().split('# pit = pyramid')[0].replace('assert len(group) == 5', ''))
pieces = body + [hep(t) + 2 / 3 * I[v] for v in range(12) for t in tri if v in t]
EQ = [ConvexHull(p).equations for p in pieces]
inside = lambda x: any((e[:, :3] @ x + e[:, 3] <= 1e-9).all() for e in EQ)
a, b, c = tri[0]; A, B, C = I[a], I[b], I[c]
n = (A + B + C); n /= np.linalg.norm(n)
closed = 0; pocket_top = 0; samples = 0
for u in np.linspace(0, 1, 25):
    for w in np.linspace(0, 1 - u, max(2, int(25 * (1 - u)))):
        p0 = A + u * (B - A) + w * (C - A)
        if not (np.dot(p0, n) > 0): continue
        prof = [inside(p0 + t * n) for t in np.linspace(0.01, 4.0, 160)]
        samples += 1
        # empty then filled along the outward ray = a closed-off (or overhung) region
        if any((not prof[i]) and any(prof[i + 1:]) for i in range(len(prof))): closed += 1
c0 = (A + B + C) / 3
prof = [(round(t, 3), inside(c0 + t * n)) for t in np.linspace(0.0, 4.0, 41)]
print("above the hexagon centre (distance: filled?):", [(t, int(f)) for t, f in prof[:14]])
print(f"rays over one face: {samples}; rays that meet empty space with material further out: {closed}")
vol = sum(ConvexHull(p).volume for p in pieces); hull = ConvexHull(np.vstack(pieces)).volume
print(f"80 pieces volume {vol:.6f}; convex hull of the cluster {hull:.6f}; hull minus pieces {hull - vol:.6f}")
print("FINAL ok" if samples > 100 and abs(vol - 80 * ConvexHull(pieces[0]).volume) < 1e-6 else "FINAL FAIL (sampling or piece volumes)")
