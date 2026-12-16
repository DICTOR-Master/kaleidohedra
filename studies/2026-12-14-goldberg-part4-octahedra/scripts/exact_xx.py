"""Part IV, 8-XX (17 Dec 2026): Goldberg 1981 (octahedra), "8-XX - one-half of the 12-faced space-filler 12-V" (table: F54, 18 edges,
2060-(12)). The trapezoidal honeycomb cell 12-V rebuilt from the dodecahedral paper (1981, Fig. 4 and text, read from the page image):
plan an isosceles trapezoid C B G H (C = (-c, 1), B = (c, 1), H = (-g, -1), G = (g, -1), c > g); A its circumcentre (0, (c^2 - g^2)/4),
equidistant from B, C, H, G; the top divided into four quadrilaterals C E A D, E B F A, D A J H, A F G J (E, F, J, D the midpoints of
the sides; AF and AD perpendicular bisectors of BG and CH) of the SAME slope, the corners B, C, H, G at the same height: the face at the
corner K is the plane z = T + k (X - K).(A - K) (slope k|A - K|, the same for all four). Bottom cap the same, turned over (slope k').
EXACT (Fractions) at rational parameter sets: (1) the cell z <= min of the four top planes, z >= max of the four bottom planes, over the
trapezoid, has Goldberg's formula for 12-V, 4080-2(16) (4 hexagons, 8 quadrilaterals), and each top plane meets the cell in its
quadrilateral (the equal-slope partition, not some other); (2) the plane of symmetry x = 0, through four edges (AE, AJ and the two
bottom ones), cuts it into two halves F8 E18 2060-(12) = Goldberg's 8-XX, carried onto each other by the mirror (and, for k' = k with
equal heights, by the half-turn about the y-axis). The tiling by 12-V itself (layers at right angles) is Goldberg's claim, not checked
here. With Claude (Anthropic)."""
from fractions import Fraction as Fr
from exact_parts import polytope, faces, volume, signature, dot
R = Fr
def cell(c, g, T, B, k, kk):
    A = (0, (c * c - g * g) / 4)
    K = [(-c, R(1)), (c, R(1)), (g, R(-1)), (-g, R(-1))]
    H = [((0, 1, 0), R(1)), ((0, -1, 0), R(1))]
    for P, Q in [(K[0], K[3]), (K[1], K[2])]:                     # the legs: n.x <= d with the trapezoid inside
        n = (Q[1] - P[1], -(Q[0] - P[0]), 0); d = n[0] * P[0] + n[1] * P[1]
        if n[0] * 0 + n[1] * 0 > d: n, d = tuple(-x for x in n), -d
        H.append((n, d))
    for Kp in K:                                                   # top: z - k (X - K).(A - K) <= T ; bottom: -z - k' (...) <= B
        w = (A[0] - Kp[0], A[1] - Kp[1]); kd = w[0] * Kp[0] + w[1] * Kp[1]
        H.append(((-k * w[0], -k * w[1], 1), T - k * kd))
        H.append(((-kk * w[0], -kk * w[1], -1), B - kk * kd))
    return [(tuple(R(x) for x in n), R(d)) for n, d in H], A, K
SETS = [('equal caps', (R(3, 2), R(1, 2), 2, 2, R(1, 3), R(1, 3))), ('equal caps, other', (R(5, 4), R(3, 4), 3, 3, R(1, 4), R(1, 4))),
        ('unequal caps', (R(3, 2), R(1, 2), 2, R(5, 2), R(1, 3), R(1, 5))), ('unequal caps, other', (R(7, 5), R(3, 5), R(5, 2), 2, R(2, 7), R(1, 2)))]
allok = True
for name, prm in (SETS if __name__ == '__main__' else []):   # c + g = 2: the cells that tile (exact_12v_tiling.py)
    H, A, K = cell(*prm); V0 = polytope(H); F0 = faces(V0, H); vol0 = volume(V0, F0); s0 = signature(V0, F0)
    tops = [f for f, (n, d) in zip([frozenset(v for v in V0 if dot(n, v) == d) for n, d in H], H) if n[2] == 1]
    part_ok = all(len(f) == 4 for f in tops) and len(tops) == 4
    P1 = H + [((R(1), R(0), R(0)), R(0))]; P2 = H + [((R(-1), R(0), R(0)), R(0))]
    V1, V2 = polytope(P1), polytope(P2); F1, F2 = faces(V1, P1), faces(V2, P2)
    s1, s2 = signature(V1, F1), signature(V2, F2)
    mir = {(-v[0], v[1], v[2]) for v in V2} == set(V1)
    zc = R(prm[2] - prm[3]) / 2
    turn = {(-v[0], v[1], 2 * zc - v[2]) for v in V2} == set(V1)
    on = sum(1 for f in F0 for _ in [0]) and len({frozenset(e) for f in F0 for e in __import__('itertools').combinations(f, 2) if sum(1 for gg in F0 if set(e) <= gg) == 2 and all(v[0] == 0 for v in e)})
    ok = s0 == 'F12 E28 4080-2(16)' and part_ok and s1 == s2 == 'F8 E18 2060-(12)' and mir and volume(V1, F1) + volume(V2, F2) == vol0 and on == 4
    print(f'{name}: cell {s0} (12-V: 4080-2(16)); each top plane meets the cell in a quadrilateral: {part_ok}; edges in x = 0: {on}; halves {s1} | {s2}; mirror: {mir}; half-turn about the y-axis: {turn}; volumes sum: {volume(V1, F1) + volume(V2, F2) == vol0} -> {"ok" if ok else "FAIL"}')
    allok = allok and ok
if allok and __name__ == '__main__': print('FINAL ok (8-XX = 1/2 trapezoidal honeycomb cell 12-V, Goldberg 2060-(12), exact)')
