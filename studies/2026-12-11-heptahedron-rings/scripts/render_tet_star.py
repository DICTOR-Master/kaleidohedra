"""DICTO 16 Dec 2026: "what would a tetrahedral star of 4 heptahedra and TO core look like". Core: truncated octahedron (TO), corners
all permutations of (0, +-1, +-2) (edge sqrt2). On four alternate hexagons (normals (1,1,1), (1,-1,-1), (-1,1,-1), (-1,-1,1)) sits a
heptahedron (truncated tetrahedron of the same edge with one corner restored), hexagon on hexagon, restored corner outward. Two ways to
set each heptahedron on its hexagon (turned 60 degrees apart):
  A: its tetrahedron's base corners at (3,0,0), (0,3,0), (0,0,3) [for normal (1,1,1)]: its pentagons lie flush with the TO's other four
     hexagons;
  B: base corners at (2,2,-1), (2,-1,2), (-1,2,2): turned 60 degrees.
Exact checks (Fractions): volumes, which faces are coplanar, whether the pieces overlap. Then renders. With Claude (Anthropic)."""
import itertools, math, os, sys
from fractions import Fraction as Fr
import numpy as np
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
OUT = sys.argv[1] if len(sys.argv) > 1 else '.'; LOGO = os.environ.get('LOGO')
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def facets(P):
    F = {}
    for a, b, c in itertools.combinations(P, 3):
        n = cross(sub(b, a), sub(c, a))
        if not any(n): continue
        L = math.lcm(*[Fr(x).denominator for x in n]); n = tuple(int(Fr(x) * L) for x in n); g = math.gcd(*n)
        n = tuple(Fr(x, g) for x in n); d = dot(n, a); s = {(dot(n, p) > d) - (dot(n, p) < d) for p in P} - {0}
        if s == {1}: n, d = tuple(-x for x in n), -d
        if len(s) <= 1: F[(n, d)] = hull2(n, [p for p in P if dot(n, p) == d])
    return F
def hull2(n, Q):   # corners of the face polygon only, in order (exact monotone chain in face coordinates)
    Q = sorted(set(Q)); u = sub(Q[-1], Q[0]); w = cross(n, u)
    pts = sorted(((dot(q, u), dot(q, w)), q) for q in Q)
    def cr(o, a, b): return (a[0][0] - o[0][0]) * (b[0][1] - o[0][1]) - (a[0][1] - o[0][1]) * (b[0][0] - o[0][0])
    lo, up = [], []
    for p in pts:
        while len(lo) >= 2 and cr(lo[-2], lo[-1], p) <= 0: lo.pop()
        lo.append(p)
    for p in reversed(pts):
        while len(up) >= 2 and cr(up[-2], up[-1], p) <= 0: up.pop()
        up.append(p)
    return [q for _, q in lo[:-1] + up[:-1]]
def vol(P):
    c = tuple(sum(p[k] for p in P) / len(P) for k in range(3)); v = Fr(0)
    for (n, d), Q in facets(P).items():
        fc = tuple(sum(q[k] for q in Q) / len(Q) for k in range(3)); u = sub(Q[0], fc); w = cross(n, u)
        Q = sorted(Q, key=lambda q: math.atan2(float(dot(sub(q, fc), w)), float(dot(sub(q, fc), u))))
        for i in range(len(Q)): v += abs(dot(sub(fc, c), cross(sub(Q[i], c), sub(Q[(i + 1) % len(Q)], c)))) / 6
    return v
TO = sorted({tuple(Fr(s * x) for s, x in zip(sg, p)) for p in itertools.permutations((0, 1, 2)) for sg in itertools.product((1, -1), repeat=3)})
NS = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
def arm(n, mode):
    # rotation taking (1,1,1) to n: sign flips
    base = [(3, 0, 0), (0, 3, 0), (0, 0, 3)] if mode == 'A' else [(2, 2, -1), (2, -1, 2), (-1, 2, 2)]
    B = [tuple(Fr(n[k] * b[k]) for k in range(3)) for b in base]; apex = tuple(Fr(3 * x) for x in n)
    pts = set()
    for a, b in itertools.combinations(B, 2):
        pts.add(tuple(a[k] + (b[k] - a[k]) / 3 for k in range(3))); pts.add(tuple(a[k] + 2 * (b[k] - a[k]) / 3 for k in range(3)))
    for a in B: pts.add(tuple(a[k] + (apex[k] - a[k]) / 3 for k in range(3)))
    pts.add(apex); return sorted(pts)
vTO = vol(TO); hexTO = {k for k, Q in facets(TO).items() if len(Q) == 6}
report = []; checks = []
for mode in 'AB':
    arms = [arm(n, mode) for n in NS]
    va = [vol(a) for a in arms]
    glued = all(any(set(Q) <= set(TO) and len(Q) == 6 for Q in facets(a).values()) for a in arms)
    flush = sum(1 for a in arms for k, Q in facets(a).items() if len(Q) == 5 and k in hexTO)
    allP = TO + [p for a in arms for p in a]; hullv = vol(sorted(set(allP)))
    tot = vTO + sum(va)
    checks.append(glued and len(set(va)) == 1 and va[0] == 8 and tot == 64 and (flush == 12 and hullv == 72 if mode == 'A' else flush == 0))
    report.append(f'{mode}: TO volume {vTO}, each heptahedron {va[0]} (all equal {len(set(va)) == 1}), each glued hexagon on a TO hexagon {glued}; '
                  f'heptahedron pentagons in the plane of a TO hexagon: {flush} of 12; star volume {tot}; convex hull {hullv}'
                  + (f'; hull = regular tetrahedron with corners {[a[-1] for a in arms][:1]}...' if mode == 'A' else ''))
print('\n'.join(report))
# ---- render (z-buffer as render_sf_rings.py) ----
exec(open('render_sf_rings.py').read().split("# ---- render (z-buffer of hexoct-ring-build/build.py) ----")[1].split('GOLD, SIDE, YC')[0])
CORE, ARM = hex2rgb('#7fa6cf'), hex2rgb('#d9a521')
def tris_of(P, col, fi0):
    out = []; c = np.mean(np.array(P, float), 0)
    for j, ((n, d), Q) in enumerate(facets(P).items()):
        Q = np.array(Q, float); fc = Q.mean(0); nn = np.array(n, float); nn /= np.linalg.norm(nn)
        u = Q[0] - fc; w = np.cross(nn, u); Q = Q[np.argsort([math.atan2((q - fc) @ w, (q - fc) @ u) for q in Q])]
        for i in range(len(Q)): out.append(([fc, Q[i], Q[(i + 1) % len(Q)]], fi0 + j, fi0 + j, col, nn))
    return out
fig, axs = plt.subplots(2, 2, figsize=(11, 11), dpi=150)
for row, mode in enumerate('AB'):
    arms = [arm(n, mode) for n in NS]
    T = tris_of(TO, CORE, 0)
    for i, a in enumerate(arms): T += tris_of(a, ARM, 100 * (i + 1))
    for col, (az, el) in enumerate(((35, 28), (215, -20))):
        ax = axs[row, col]; ax.imshow(np.clip(render3d(T, View(az, el), 900, 900, ring_px=0.01), 0, 1), interpolation='lanczos'); ax.axis('off')
    axs[row, 0].set_title(['A: heptahedra set flush - the star closes into a large tetrahedron\nwith a groove along each of its six edges',
                           'B: each heptahedron turned 60 degrees - an open four-armed star'][row], fontsize=9.5, loc='left')
fig.suptitle('Tetrahedral star: truncated octahedron core (blue) + four heptahedra (gold) on alternate hexagons', fontsize=11)
if LOGO:
    lg = plt.imread(LOGO); ax2 = fig.add_axes([0.9, 0.02, 0.07, 0.07]); ax2.imshow(lg); ax2.axis('off')
fig.savefig(os.path.join(OUT, 'tetrahedral-star-TO-heptahedra.png'), dpi=150, bbox_inches='tight')
print('FINAL ok' if all(checks) and os.path.exists(os.path.join(OUT, 'tetrahedral-star-TO-heptahedra.png')) else 'FINAL FAIL: checks ' + str(checks))
