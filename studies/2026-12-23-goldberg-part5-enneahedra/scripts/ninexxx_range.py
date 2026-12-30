"""Part V (31 Dec 2026): 9-XXX at every pinwheel fraction. EXACT (Fractions).
Purpose: Part V proves 9-XXX (Goldberg 1982: half of the twelve-faced union 66-92 of four 7-XXIX, two of each hand, by a plane
through its 2-fold axis) only at the pinwheel fraction f = 1/4 (P5Tri30.lean). Part VII (P7XMed*.lean) proves that the union of
four 7-XXIX tiles space for every 0 < f <= 1/2. This script decides for which f the half of that union by Part V's plane is
still Goldberg's 9-XXX: nine faces, 17 edges, formula 1044-46.
Frame: the triangular frame (u, v, z) of pinunions9.py (x = u + v/2, y = (sqrt3/2) v, the height-1 frame of P7XMedCut.lean);
faces, edges, formulas and volume ratios are affine invariants, so every number below is exact and rational.
In this frame Part VII's mirror in the side plane x - sqrt3 y = 1 is (u, v, z) -> (v + 1, u - 1, z), the mirror in the base plane
z = -1 (g = 0) is z -> -2 - z, and the 2-fold axis of the union is {u - v = 1, z = -1}. Part V's plane: the linear map
T(u, v, z) = u (1,-1,0) + v (1,0,-1) + z (1,1,1) carries this frame onto the frame of P5Tri30.lean, and there the plane is
(-1, -4, 2) . p = 6, that is u - v - z = 2 here ("frame normal (1, -1, -1)" of the paper).
Checks, for f = 1/100 ... 1/2: (1) the piece pin3 f 0 (Hepta7XXIX.lean pin3Pts) is seven-faced; (2) the union of the piece, its two
mirror images and the half-turn image is convex (volume 4 vol piece) with 66-92 and 21 edges; (3) the half u - v - z <= 2 and the
other half are exchanged by the half-turn (u, v, z) -> (v + 1, u - 1, -2 - z) and have equal volumes; (4) its faces, edges and
formula; (5) the critical planes through the axis (a corner of the union on the plane) and one plane in each open sector, with
their formulas; (6) at f = 1/4: T carries the union and the half onto Lean's union9XXX and goldberg9XXX corner for corner.
Controls: the sector planes give other formulas (not 1044-46); at f = 1/2 the piece is six-faced (the family ends) and the half is
not 1044-46; f = 3/5 (outside the family) is not seven-faced or not convex.
Machinery (hull, faces, volume, formula) from exact_cuts.py of the Part VI study. With Claude (Anthropic)."""
import sys, os, math
from fractions import Fraction as R
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "2026-12-23-goldberg-part6-decahedra", "scripts"))   # exact_cuts.py of the Part VI study
from exact_cuts import hullH, piece, signature, volume

def piece_pts(f):
    f = R(f)
    # pin3Pts f 0 of Hepta7XXIX.lean (= mxU f 0 of P7XMedCut.lean), in the frame (u, v, z)
    return sorted({(1 - 2 * f, f, R(-1)), (f, f - 1, R(-1)), (R(0), R(0), R(0)), (R(1), R(0), R(0)), (1 - f, -f, R(1)),
                   (R(1), R(0), R(-1)), (R(0), R(0), R(-1))})
s2 = lambda p: (p[1] + 1, p[0] - 1, p[2])          # mirror in the side plane
s1 = lambda p: (p[0], p[1], -2 - p[2])             # mirror in the base plane (g = 0)
ht = lambda p: s1(s2(p))                           # half-turn about the 2-fold axis
T = lambda p: (p[0] + p[1] + p[2], -p[0] + p[2], -p[1] + p[2])
P5_UNION = sorted(tuple(R(x) for x in p) for p in [(R(-5, 2), R(-15, 4), R(-11, 4)), (-2, -3, -1), (-2, -2, -2), (R(-3, 2), R(-5, 4), R(-1, 4)),
    (-1, -3, -2), (R(-1, 4), R(-9, 4), R(-1, 2)), (R(-1, 4), R(-3, 2), R(-5, 4)), (0, -1, 1), (0, 0, 0), (1, -1, 0), (R(3, 2), R(1, 4), R(5, 4))])

def half(V, n, d):
    return piece(hullH(V) + [(n, d)])
ok = True
results = []
FS = [R(1, 100), R(1, 20), R(1, 10), R(1, 8), R(1, 6), R(1, 5), R(1, 4), R(3, 10), R(1, 3), R(2, 5), R(9, 20), R(49, 100), R(1, 2), R(3, 5)]
for f in FS:
    P = piece_pts(f); Vp, Fp = piece(hullH(P)); vp = volume(Vp, Fp); sp = signature(Vp, Fp)
    U = sorted(set(P) | {s1(p) for p in P} | {s2(p) for p in P} | {ht(p) for p in P})
    V, F = piece(hullH(U)); vU = volume(V, F); su = signature(V, F); conv = vU == 4 * vp
    line = f'f = {f}: piece {sp[0]} faces {sp[2]}; union of four: convex {conv}, {su[0]} faces, {su[1]} edges, {su[2]}, {len(V)} corners'
    if f > R(1, 2):
        ctl = sp[0] != 7 or not conv or su[2] != '66-92'
        print(line + f'; CONTROL outside 0 < f <= 1/2: not the 66-92 union of four 7-XXIX: {ctl}'); ok &= ctl; continue
    good_union = sp[0] == 7 and conv and su[2] == '66-92' and su[1] == 21
    n, d = (R(1), R(-1), R(-1)), R(2)
    Vh, Fh = half(V, n, d); sh = signature(Vh, Fh); vh = volume(Vh, Fh)
    Vo, Fo = half(V, tuple(-x for x in n), -d)
    swap = sorted(ht(p) for p in Vh) == sorted(Vo) and 2 * vh == vU
    is9 = sh[0] == 9 and sh[1] == 17 and sh[2] == '1044-46'
    on = [tuple(map(str, p)) for p in V if p[0] - p[1] - p[2] == 2]
    line += f'\n   half u - v - z <= 2: {sh[0]} faces, {sh[1]} edges, {sh[2]}, {len(Vh)} corners; half-turn exchanges the halves: {swap}; Goldberg 9-XXX: {is9}; corners of the union on the plane: {on}'
    # (5) every plane through the axis: a (u - v - 1) + b (z + 1) = 0, normal (a, -a, b), offset a - b
    dirs = set()
    for p in V:
        w1, w2 = p[0] - p[1] - 1, p[2] + 1
        if (w1, w2) == (0, 0): continue
        a, b = w2, -w1; m = max(abs(a), abs(b)); a, b = a / m, b / m
        if a < 0 or (a == 0 and b < 0): a, b = -a, -b
        dirs.add((a, b))
    dirs = sorted(dirs, key=lambda t: math.atan2(float(t[1]), float(t[0])))
    scan = []
    for i, c in enumerate(dirs):
        m = dirs[i + 1] if i + 1 < len(dirs) else (-dirs[0][0], -dirs[0][1])
        for kind, (a, b) in (('critical', c), ('sector', (c[0] + m[0], c[1] + m[1]))):
            Va, Fa = half(V, (a, -a, b), a - b); sa = signature(Va, Fa)
            scan.append((kind, (str(a), str(b)), sa[2], sa[1]))
    hits = [s for s in scan if s[2] == '1044-46']
    line += f'\n   planes through the axis a (u - v - 1) + b (z + 1) = 0: ' + '; '.join(f'{k} ({a}, {b}): {s} E{e}' for k, (a, b), s, e in scan)
    line += f'\n   1044-46 only at: {[(k, ab) for k, ab, _, _ in hits]}'
    if f == R(1, 4):
        same_u = sorted(T(p) for p in V) == P5_UNION
        nn = (R(-1), R(-4), R(2)); p5half = piece(hullH(P5_UNION) + [(nn, R(6))])[0]
        same_h = sorted(T(p) for p in Vh) == sorted(p5half)
        line += f'\n   T carries the union onto Lean union9XXX: {same_u}; the half onto Lean goldberg9XXX: {same_h}'
        ok &= same_u and same_h
    results.append((f, good_union, is9, swap))
    if f < R(1, 2): ok &= good_union and swap
    else:
        ctl = sp[0] != 7 and not is9; ok &= ctl and swap
        line += f"\n   CONTROL f = 1/2 (end of the family): the piece is not seven-faced and the half is not 1044-46: {ctl}"
    print(line, flush=True)
rng = [str(f) for f, g, n9, s in results if g and n9]
print('9-XXX (1044-46, 17 edges) at f =', rng)
print('not 9-XXX at f =', [str(f) for f, g, n9, s in results if not (g and n9)])
ok &= all(n9 for f, g, n9, s in results if f < R(1, 2))
print('FINAL ok' if ok else 'FINAL FAIL')
