"""Part IV, 8-XXVIII (17 Dec 2026): Goldberg 1981 (octahedra), "8-XXVIII - one-half of the symmetric pentagonal prism" (table:
ungulated pentagonal prism, F46, 18 edges, 11213-(12)). Part III, Section 4.7: a prism on a symmetric pentagon is carried onto itself
by the half-turn about the line through its centre along the mirror, which exchanges the two sides of every plane through that line,
so every such half fills space; between the slopes through corners there is a regime of halves with 8 faces (Part III Figure 11,
grey). EXACT (Fractions) for the symmetric prisms of Part III, type 2 (pentagon (1,-7), (-1,-7), (-4,-3), (0,0), (4,-3), height 8) and
type 9 (the square with one corner cut off, doubled: (-1,0), (1,0), (2,1), (0,3), (-2,1), height 2): plane z - zc = k x through the
2-fold axis; every breakpoint (plane through a corner) found exactly, one rational slope in each interval and at each breakpoint;
the half's formula, volume = half the prism's, the half-turn carrying one half onto the other. FINAL ok only if the 8-faced regime is
Goldberg's 11213-(12) for both prisms. With Claude (Anthropic)."""
from fractions import Fraction as R
from exact_parts import polytope, faces, volume, signature
def prismH(P, h):
    H = [((0, 0, 1), R(h)), ((0, 0, -1), R(0))]
    n = len(P); cx = sum(p[0] for p in P) / R(n); cy = sum(p[1] for p in P) / R(n)
    for i in range(n):
        (x1, y1), (x2, y2) = P[i], P[(i + 1) % n]
        nn = (R(y2 - y1), R(x1 - x2), R(0)); d = nn[0] * x1 + nn[1] * y1
        if nn[0] * cx + nn[1] * cy > d: nn, d = tuple(-x for x in nn), -d
        H.append((nn, d))
    return H
ROWS = [('type 2', [(1, -7), (-1, -7), (-4, -3), (0, 0), (4, -3)], 8), ('type 9', [(-1, 0), (1, 0), (2, 1), (0, 3), (-2, 1)], 2)]
allok = True
for name, P, h in ROWS:
    H0 = prismH(P, h); V0 = polytope(H0); vol0 = volume(V0, faces(V0, H0)); zc = R(h, 2)
    bks = sorted({(v[2] - zc) / v[0] for v in V0 if v[0] != 0 and (v[2] - zc) / v[0] > 0})
    ks = []
    for i, b in enumerate(bks): ks += [((bks[i - 1] + b) / 2 if i else b / 2, 'between'), (b, 'corner')]
    ks.append((bks[-1] * 2, 'beyond'))
    seq = []
    for k, kind in ks:
        P1 = H0 + [((-k, R(0), R(1)), zc)]; P2 = H0 + [((k, R(0), R(-1)), -zc)]     # z - zc <= k x  and  >=
        V1, V2 = polytope(P1), polytope(P2); F1, F2 = faces(V1, P1), faces(V2, P2)
        turn = {(-v[0], v[1], 2 * zc - v[2]) for v in V2} == set(V1)                  # half-turn about the axis (x = 0, z = zc)
        half = volume(V1, F1) == vol0 / 2
        s = signature(V1, F1); seq.append(s)
        print(f'{name}: k = {k} ({kind}): half {s}; volume half the prism: {half}; half-turn onto the other half: {turn}')
        allok = allok and half and turn
    eight = [s for s in seq if s.startswith('F8')]
    good = len(eight) > 0 and all(s == 'F8 E18 11213-(12)' for s in eight)
    print(f'{name}: 8-faced halves {sorted(set(eight))} (Goldberg 8-XXVIII: 11213-(12)): {"ok" if good else "FAIL"}')
    allok = allok and good
if allok: print('FINAL ok (8-XXVIII = 1/2 symmetric pentagonal prism, Goldberg 11213-(12), exact)')
