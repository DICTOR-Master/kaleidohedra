"""Part IV (17 Dec 2026): EXACT check of 8-V and 8-XXIX. Reading of Goldberg's Section (deformed equilateral octahedron, Fig. 2): the
unit cube is divided by its centre into six square pyramids; the two pyramids on either side of a face of the cubic tiling form a square
bipyramid B (apexes the two cube centres, base the shared face), and these bipyramids tile space, three per cube; an affine stretch
along x = y = z keeps the tiling. 8-XXIX = 1/2 of 8-V: B cut by a plane through its centre separating a face's three corners from the
opposite face's; the halves are carried onto each other by the point reflection in the centre (a symmetry of B), so they tile.
Exact here (Fractions): B's formula (Goldberg: F8 E12 8-60), its volume 1/3 (two of the six pyramids), the six pyramids of the cube
are B cut by the face planes (each pyramid = B with x >= 0 or x <= 0, the same for y, z rotations), the half's formula (Goldberg:
F8 E15 1034-36) and volume 1/6, and both again after the stretch S = I + k J (J the all-ones matrix, k = 1/2, 2), which maps the
tiling to a tiling. With Claude (Anthropic)."""
exec(open('exact_parts.py').read().split('h = Fr(1, 2)')[0])
from fractions import Fraction as Fr
import itertools
H = Fr(1, 2)
Bv = [(H, 0, 0), (-H, 0, 0), (0, H, H), (0, H, -H), (0, -H, H), (0, -H, -H)]
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def hull_H(P):
    out = set()
    for a, b, c in itertools.combinations(P, 3):
        n = cross(tuple(x - y for x, y in zip(b, a)), tuple(x - y for x, y in zip(c, a)))
        if not any(n): continue
        d = dot(n, a); s = {(dot(n, p) > d) - (dot(n, p) < d) for p in P} - {0}
        if s == {1}: n, d = tuple(-x for x in n), -d
        if len(s) <= 1: out.add((n, d))
    return list(out)
def stretch(p, k): s = k * sum(p); return tuple(x + s for x in p)
res = []
for k in (Fr(0), Fr(1, 2), Fr(2)):
    P = [tuple(Fr(x) for x in stretch(v, k)) for v in Bv]; HB = hull_H(P)
    V = polytope(HB); F = faces(V, HB); vol = volume(V, F); sB = signature(V, F)
    det = 1 + 3 * k                                    # det(I + kJ)
    n = stretch((Fr(1), Fr(2), Fr(0)), 0)              # plane normal before the stretch: x + 2y = 0 (face (H,0,0),(0,H,H),(0,H,-H) vs opposite)
    # the plane through the centre, carried by the stretch: points S p with n.p >= 0  <=>  (S^-T n).q >= 0; S^-1 = I - k/(1+3k) J
    nq = tuple(x - k / (1 + 3 * k) * sum(n) for x in n)
    Hh = HB + [(tuple(-x for x in nq), Fr(0))]
    Vh = polytope(Hh); Fh = faces(Vh, Hh); volh = volume(Vh, Fh); sh = signature(Vh, Fh)
    refl = sorted(tuple(-x for x in v) for v in Vh); other = polytope(HB + [(nq, Fr(0))])
    ok = (sB == 'F8 E12 8-60' and vol == det / 3 and sh == 'F8 E15 1034-36' and volh == det / 6 and sorted(other) == refl)
    if k == 0:   # the six pyramids of the cube = halves of the bipyramids by the face planes
        pyr = polytope(HB + [((Fr(-1), Fr(0), Fr(0)), Fr(0))])
        ok = ok and sorted(pyr) == sorted([(Fr(0), Fr(y), Fr(z)) for y in (-H, H) for z in (-H, H)] + [(H, Fr(0), Fr(0))])
    res.append(ok)
    print(f'stretch k = {k}: B {sB}, volume {vol} (= {det}/3); half {sh}, volume {volh}; other half = point reflection: {sorted(other) == refl}  {"ok" if ok else "FAIL"}')
# Goldberg calls the unstretched one "equilateral": its edges, squared, are 1 (square) and 3/4 (lateral). Under S = I + kJ an edge v has
# |Sv|^2 = |v|^2 + (2k + 3k^2) s^2, s = sum(v): square edges s = +-1, lateral edges s = +-1/2 or +-3/2, so lateral edges with s = 1/2 and
# 3/2 are equal only for 2k + 3k^2 = 0 (k = 0 or the degenerate k = -2/3), where lateral 3/4 != square 1: NO stretch is equilateral.
import sympy as sp
kk = sp.Symbol('k', real=True); q = 2*kk + 3*kk**2
L = {'square': 1 + q, 'lateral s=1/2': sp.Rational(3, 4) + q/4, 'lateral s=3/2': sp.Rational(3, 4) + sp.Rational(9, 4)*q}
sol = sp.solve([L['square'] - L['lateral s=1/2'], L['lateral s=1/2'] - L['lateral s=3/2']], kk)
print(f'edges squared under the stretch: {L}; all equal for k in {sol} (none: never equilateral; at k = 0 the eight faces are congruent isosceles triangles, sides 1, sqrt3/2, sqrt3/2)')
res.append(sol == [])
print('FINAL ok (8-V and 8-XXIX exact)' if all(res) else 'FINAL FAIL (see above)')
