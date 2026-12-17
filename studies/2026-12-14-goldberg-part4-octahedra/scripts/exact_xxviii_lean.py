"""Part IV, 8-XXVIII on the Lean member (17 Dec 2026). Purpose: the Lean entry states 8-XXVIII as Part III's goldberg7IIs H k (the
right prism of height H on the symmetric type-2 pentagon A (0, 3/8), B (-1/4, 5/8), C (-9/8, 1/2), D (-1, -3/8), E (-1/8, -1/2),
halved below z - H/2 = k (y - x - 5/8)); this checks exactly (Fractions) that between corner slopes the half is Goldberg's F8, 18
edges, 11213-(12), and lists the regimes over all slopes (H = 1 and H = 3). Control: the house prism (two corners on one line
parallel to the axis' normal plane) has no 8-faced half (run in exact_xxviii.py's session, 17 Dec). FINAL ok only if an 8-faced
regime exists for both heights and every 8-faced half is 11213-(12). With Claude (Anthropic)."""
from fractions import Fraction as R
from exact_parts import polytope, faces, volume, signature
P = [(R(0), R(3, 8)), (R(-1, 4), R(5, 8)), (R(-9, 8), R(1, 2)), (R(-1), R(-3, 8)), (R(-1, 8), R(-1, 2))]
def prismH(P, h):
    H = [((0, 0, 1), R(h)), ((0, 0, -1), R(0))]
    n = len(P); cx = sum(p[0] for p in P) / n; cy = sum(p[1] for p in P) / n
    for i in range(n):
        (x1, y1), (x2, y2) = P[i], P[(i + 1) % n]
        nn = (y2 - y1, x1 - x2, R(0)); d = nn[0] * x1 + nn[1] * y1
        if nn[0] * cx + nn[1] * cy > d: nn, d = tuple(-x for x in nn), -d
        H.append((nn, d))
    return H
allok = True
for h in (R(1), R(3)):
    H0 = prismH(P, h); V0 = polytope(H0); vol0 = volume(V0, faces(V0, H0))
    bks = sorted({(v[2] - h / 2) / (v[1] - v[0] - R(5, 8)) for v in V0 if v[1] - v[0] - R(5, 8) != 0})
    ks = [(bks[0] - 1, 'beyond')]
    for i, b in enumerate(bks):
        ks.append((b, 'corner'))
        ks.append(((b + bks[i + 1]) / 2 if i + 1 < len(bks) else b + 1, 'between'))
    eight = []
    for k, kind in ks:
        Hs = H0 + [((k, -k, R(1)), h / 2 - R(5, 8) * k)]
        V = polytope(Hs); F = faces(V, Hs); s = signature(V, F)
        half = volume(V, F) == vol0 / 2
        print(f'H = {h}: k = {k} ({kind}): {s}; half the volume: {half}')
        allok = allok and half
        if s.startswith('F8'): eight.append(s)
    good = bool(eight) and all(s == 'F8 E18 11213-(12)' for s in eight)
    print(f'H = {h}: 8-faced halves {sorted(set(eight))}: {"ok" if good else "FAIL"}')
    allok = allok and good
print('FINAL ok (Lean member goldberg7IIs: 8-XXVIII = 11213-(12) between corner slopes)' if allok else 'FINAL FAIL')
