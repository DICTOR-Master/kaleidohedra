"""Part VII (27 Dec 2026): 12-VII-0, reduced symmetrical parallelogram honeycomb, built exactly as Goldberg's Fig. 7 draws it: a
parallelogram (sides u, v) whose lateral edges are reduced to zero, so its four corners lie in one plane z = 0; each cap has four
faces meeting at a centre point over the middle, the top view divided by the lines joining the midpoints of opposite sides (as
drawn). Cap points: side midpoints at height +-h, centres at +-k; the cap faces (centre, midpoint, corner, midpoint) are planar
exactly when k = 2h (then they are parallelograms). Counts read off the exact convex hull for several u, v, h. With Claude."""
import itertools
from fractions import Fraction as F
def sub(a, b): return tuple(p - q for p, q in zip(a, b))
def cr(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def dot(a, b): return sum(p * q for p, q in zip(a, b))
def counts(P):
    fs = {}
    for a, b, c in itertools.combinations(P, 3):
        n = cr(sub(b, a), sub(c, a))
        if n == (0, 0, 0): continue
        d = dot(n, a); s = [dot(n, p) - d for p in P]
        if all(x <= 0 for x in s) or all(x >= 0 for x in s): fs[frozenset(p for p, x in zip(P, s) if x == 0)] = 1
    fs = [f for f in fs if not any(f < g for g in fs)]
    E = {frozenset((p, q)) for f in fs for p in f for q in f if p < q and sum(1 for g in fs if p in g and q in g) == 2}
    deg = sorted((sum(p in e for e in E) for p in P if any(p in e for e in E)), reverse=True)
    return sorted((len(f) for f in fs), reverse=True), len(E), (deg.count(4), deg.count(3)), len(deg), len(fs)
res = []
for (u, v, h) in [((2, 0), (1, 2), F(1)), ((2, 0), (0, 2), F(1, 2)), ((3, 0), (1, 1), F(2)), ((2, 1), (-1, 3), F(3, 4))]:
    cor = [(F(s*u[0]+t*v[0], 2), F(s*u[1]+t*v[1], 2), F(0)) for s in (-1, 1) for t in (-1, 1)]
    mids = [(F(s*w[0], 2), F(s*w[1], 2), z) for w in (u, v) for s in (-1, 1) for z in (h, -h)]
    P = cor + mids + [(F(0), F(0), 2*h), (F(0), F(0), -2*h)]
    fc, e, dv, nv, nf = counts(P); res.append((nf, e, dv))
    print('u', u, 'v', v, 'h', h, ': faces', nf, fc, 'edges', e, 'corners', nv, 'degree 4, 3:', dv)
ok = all(r == (12, 24, (6, 8)) for r in res)
print('12-VII-0: twelve quadrilaterals, 24 edges, vertices 6, 8 (printed 2, 12)' if ok else 'unexpected counts')
print('FINAL ok' if ok else 'FINAL FAIL')
