"""Part IV (17 Dec 2026): EXACT check of 8-VI-0 by Goldberg's Section 6 (fusion): slab 1 = triangular prisms with axis x (length a),
cross-section a triangle with base b on a slab plane, alternately apex up and apex down, so each slab plane is divided into a x b
rectangles, all of them bases; slab 2 = prisms with axis y (length b), base a, the same rectangles. Slabs alternate 1, 2, 1, 2; at
every interface rectangle one prism of each slab meet, and they are fused. Piece A = slab-1 prism apex down + slab-2 prism apex up
above it; piece B = slab-2 prism apex down + slab-1 prism apex up above. Exact (Fractions): A is convex (volume of its hull = the
sum of the two prisms) with formula F8 E14 44-44 = Goldberg's; B is the point reflection of A (any triangles: congruent copies and
mirror images); when the slab-1 triangle is isosceles, B is also a rotation of A (half-turn about an axis along y; likewise
about an axis along x when the slab-2 triangle is isosceles): proper congruence. Apexes strictly inside the base (0 < p < 1), else a
face pair is coplanar and the piece has seven faces.
Every prism belongs to exactly one piece (each has one base, on exactly one interface), so A and B tile. With Claude (Anthropic)."""
exec(open('exact_parts.py').read().split('h = Fr(1, 2)')[0])
from fractions import Fraction as Fr
import itertools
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
def vol_of(P): H = hull_H(P); V = polytope(H); F = faces(V, H); return V, F, volume(V, F)
res = []
for (a, b, p1, h1, p2, h2) in [(Fr(2), Fr(1), Fr(1, 3), Fr(1, 2), Fr(1, 2), Fr(3, 4)), (Fr(3), Fr(2), Fr(1, 2), Fr(1), Fr(1, 3), Fr(1, 2)), (Fr(2), Fr(1), Fr(1, 4), Fr(2, 3), Fr(1, 5), Fr(1))]:
    # slab-1 prism apex down below the rectangle [0,a] x [0,b] at z = 0: base (y = 0..b at z = 0), apex at y = p1*b, z = -h1, along x
    T1 = [(x, y, Fr(0)) for x in (Fr(0), a) for y in (Fr(0), b)] + [(x, p1 * b, -h1) for x in (Fr(0), a)]
    # slab-2 prism apex up above it: base the same rectangle, apex at x = p2*a, z = +h2, along y
    T2 = [(x, y, Fr(0)) for x in (Fr(0), a) for y in (Fr(0), b)] + [(p2 * a, y, h2) for y in (Fr(0), b)]
    v1 = vol_of(T1)[2]; v2 = vol_of(T2)[2]
    VA, FA, vA = vol_of(T1 + T2); sA = signature(VA, FA)
    convex = vA == v1 + v2
    # piece B: slab-2 prism apex down + slab-1 prism apex up above (each 180-degree turned in its own cross-section, as in the slabs)
    T2d = [(x, y, Fr(0)) for x in (Fr(0), a) for y in (Fr(0), b)] + [((1 - p2) * a, y, -h2) for y in (Fr(0), b)]
    T1u = [(x, y, Fr(0)) for x in (Fr(0), a) for y in (Fr(0), b)] + [(x, (1 - p1) * b, h1) for x in (Fr(0), a)]
    VB = vol_of(T2d + T1u)[0]
    cen = (a, b, Fr(0))                                    # point reflection about (a/2, b/2, 0): p -> cen - p
    pr = sorted(VB) == sorted(tuple(c - x for c, x in zip(cen, v)) for v in VA)
    rot = sorted(VB) == sorted((a - x, y, -z) for x, y, z in VA)   # half-turn about the line x = a/2, z = 0 (axis along y)
    ok = convex and sA == 'F8 E14 44-44' and pr and (rot == (p1 == Fr(1, 2)))
    res.append(ok)
    print(f'a {a}, b {b}, apexes {p1}/{h1}, {p2}/{h2}: A convex {convex}, {sA}; B = point reflection of A {pr}; B = half-turn of A {rot} (slab-1 triangle isosceles: {p1 == Fr(1, 2)})  {"ok" if ok else "FAIL"}')
print('FINAL ok (8-VI-0 by fusion, exact)' if all(res) else 'FINAL FAIL (see above)')
