"""Part VII (27 Dec 2026): 12-IX, 'one-third of 16-faced space-filler': 16-I divided 'into three congruent parts by three
half-planes through an axis making angles of 120 deg with each other' (Goldberg 1981, p. 83, Fig. 9). 16-I exactly as in Part IV
(exact_16i.py: tetrahedron (+-3, ...) truncated at a third of the edges, cap apices (2,2,2) etc.; 4 hexagons, 12 triangles). Axis:
a 3-fold axis c = (1,1,1) (through a cap apex and the opposite hexagon). Wedges between half-planes through d(t) = (1,-1,0) +
t (1,1,-2) and its turn (y,z,x), t at every breakpoint and between; each part checked to be a third by volume. Row 12-IX: three
hexagons, a pentagon, three quadrilaterals, five triangles; 25 edges; vertices 5, 10. FINAL ok when some wedge gives the row.
With Claude (Anthropic)."""
import sys, itertools
sys.path.insert(0, '../../2026-12-14-goldberg-part4-octahedra/scripts')
from fractions import Fraction as R
src = open('../../2026-12-14-goldberg-part4-octahedra/scripts/exact_16i.py').read()
g = {'__name__': 'p7'}; exec(src[:src.index("# (b) eleven-faced")].replace("H = H9 + wedge(t)", "H = None and H9 + wedge(t)").split("bk = sorted")[0], g)
polytope, faces, volume, H16, V16, F16, vol16, wedge, c = g['polytope'], g['faces'], g['volume'], g['H16'], g['V16'], g['F16'], g['vol16'], g['wedge'], g['c']
u, w, dot = g['u'], g['w'], g['dot']
def tval(p):
    q = tuple(p[k] - dot(p, c) / 3 for k in range(3)); a, b = dot(q, u) / dot(u, u), dot(q, w) / dot(w, w)
    return None if a == 0 else b / a
def row(V, F):
    E = {frozenset((p, q)) for f in F for p, q in itertools.combinations(f, 2) if sum(1 for h in F if p in h and q in h) == 2}
    deg = [sum(v in e for e in E) for v in V]
    return sorted((len(f) for f in F), reverse=True), len(E), (deg.count(4), deg.count(3))
want = ([6, 6, 6, 5, 4, 4, 4, 3, 3, 3, 3, 3], 25, (5, 10))
bk = sorted({t for t in (tval(p) for p in V16) if t is not None})
ts = []
for i, b in enumerate(bk): ts += [(bk[i - 1] + b) / 2 if i else b - 1, b]
ts.append(bk[-1] + 1)
hits = []
for t in ts:
    H = H16 + wedge(t); V = polytope(H); F = faces(V, H)
    if volume(V, F) * 3 != vol16: print(f't = {t}: not a third'); continue
    fc, e, dv = row(V, F); hit = (fc, e, dv) == want
    if hit: hits.append(t)
    print(f't = {str(t):7s} faces {len(fc)} {fc} edges {e} vertices {dv} {"ROW 12-IX" if hit else ""}')
print('wedges giving the row:', [str(t) for t in hits] or 'none')
print('FINAL ok' if hits else 'FINAL FAIL')
