"""Part VII (27 Dec 2026): 12-VIII, 'one-half of truncated octahedron' by 'a plane cut through an axis' (Goldberg 1981, p. 83,
Fig. 8). The axis is not named: every plane through the centre containing a 4-fold, 3-fold or 2-fold axis, swept over rational
directions about that axis, cut exactly (kept corners + edge crossings), counted exactly. Reports which axes and planes give his
row (one octagon, four hexagons, one pentagon, five quadrilaterals, one triangle; 30 edges; vertices 0, 20). Control: the plane
z = 0 through the 4-fold axes x, y gives a known half (counted by hand: square/hexagon faces). With Claude (Anthropic)."""
import itertools
from fractions import Fraction as F
src = open('p7_vii0.py').read(); g = {}; exec(src[:src.index('res = []')], g); counts = g['counts']
TO = sorted({p for q in itertools.permutations((0, 1, 2)) for s in itertools.product((1, -1), repeat=3)
             for p in [tuple(F(a * b) for a, b in zip(q, s))]})
D2 = lambda p, q: sum((a - b) ** 2 for a, b in zip(p, q))
EDGES = [(p, q) for p, q in itertools.combinations(TO, 2) if D2(p, q) == 2]
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
def half(n):
    P = [p for p in TO if dot(n, p) >= 0]
    for p, q in EDGES:
        a, b = dot(n, p), dot(n, q)
        if a * b < 0:
            t = a / (a - b); P.append(tuple(x + t * (y - x) for x, y in zip(p, q)))
    return list(dict.fromkeys(P))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
AXES = {'4-fold (0,0,1)': (0, 0, 1), '3-fold (1,1,1)': (1, 1, 1), '2-fold (1,1,0)': (1, 1, 0)}
TS = sorted({F(p, q) for q in range(1, 7) for p in range(-12, 13)} | {F(0)})
want = ([8, 6, 6, 6, 6, 5, 4, 4, 4, 4, 4, 3], 30, (0, 20))
hits = {}; seen = {}
for an, a in AXES.items():
    b1 = cross(a, (1, 0, 0)) if a != (1, 0, 0) and cross(a, (1, 0, 0)) != (0, 0, 0) else cross(a, (0, 1, 0))
    b2 = cross(a, b1)
    for t in TS + ['inf']:
        n = b2 if t == 'inf' else tuple(x + t * y for x, y in zip(b1, b2))
        fc, e, dv, nv, nf = counts(half(n)); key = (an, tuple(fc), e, dv)
        seen.setdefault(key, []).append(t)
        if (fc, e, dv) == want: hits.setdefault(an, []).append(t)
for (an, fc, e, dv), ts in sorted(seen.items(), key=lambda z: (z[0][0], -len(z[1]))):
    print(f'{an:15s} faces {len(fc)} {list(fc)} edges {e} vertices {dv}: {len(ts)} planes, e.g. t = {ts[0]}')
print('planes giving his row:', {k: (len(v), str(v[0])) for k, v in hits.items()} or 'none')
print('FINAL ok' if hits else 'FINAL FAIL (no plane gives the row)')
