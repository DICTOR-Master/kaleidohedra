"""Part VI (29 Dec 2026): 10-XXIII, the halves of 74-74 through its 2-fold axis, and the members of the pinwheel family.
Purpose: (1) at Part III's pinwheel eighth pin f of the cube [-1,1]^3 (f = 1/4 = Part V's P5Join member, and other f), build the
union of the eighth P with its mirror images in the cube faces x = 1 and z = -1 and in both (Goldberg's cluster of four 7-XXVII,
two of each hand); test that it is convex (volume 4 vol P) with the row 74-74, and at f = 1/4 that its corners are Lean's
p5u0Corners (P5Join.lean, p5union0_fillsSpace); (2) check that the eight motions of Part III's tiling T1 (quarter turns about z,
half-turns about x) carry P to eight pieces that tile the cube exactly (in the cube, volumes add to 8, every pair meets in
volume zero), so that, reflected in the cube faces, they tile space and the tiles group into clusters (the reflection argument
of the README); (3) cut the cluster by planes through its 2-fold axis {x = 1, z = -1}: every corner direction seen from the
axis is listed, so the critical planes (a corner on the plane) are known; one plane at each critical direction and one inside
each open sector; check the half-turn (2 - x, y, -2 - z) exchanges the two halves; (4) controls: Part V's 9-XXII plane
(2, 0, -1) gives 153-46, not 10144-48; the eighth at f = 1/2 is not seven-faced (the family ends there).
Exact (Fractions). With Claude (Anthropic)."""
import sys, os, itertools, math
from fractions import Fraction as R
from math import gcd
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from exact_cuts import hullH, piece, signature, volume, polytope, det3, sub
def P0(f):
    return sorted({tuple(R(x) for x in p) for p in [(1-2*f, 1, -1), (1, 2*f-1, -1), (0, 0, 0), (1, 1, 0), (1, 1-2*f, 1), (1, 1, -1), (0, 0, -1)]})
sx = lambda p: (2 - p[0], p[1], p[2]); sz = lambda p: (p[0], p[1], -2 - p[2]); ht = lambda p: sx(sz(p))
rot = lambda p: (-p[1], p[0], p[2]); hx = lambda p: (p[0], -p[1], -p[2])
def mots():
    out = []
    for k in range(4):
        for h in (0, 1):
            def m(p, k=k, h=h):
                for _ in range(k): p = rot(p)
                return hx(p) if h else p
            out.append(m)
    return out
def fulldim(V):
    V = list(V)
    for q in itertools.combinations(V, 4):
        if det3(sub(q[1], q[0]), sub(q[2], q[0]), sub(q[3], q[0])) != 0: return True
    return False
def prim(a, b):
    g = gcd(abs(a.numerator * b.denominator), abs(b.numerator * a.denominator)) or 1
    a2, b2 = a / g * a.denominator * b.denominator, b / g * a.denominator * b.denominator
    a2, b2 = R(a2), R(b2); m = max(abs(a2), abs(b2)); a2, b2 = a2 / m, b2 / m
    if a2 < 0 or (a2 == 0 and b2 < 0): a2, b2 = -a2, -b2
    return (a2, b2)
P5U0 = sorted(tuple(R(x) for x in p) for p in [(0, 0, -2), (0, 0, 0), (R(1, 2), 1, -1), (1, R(-1, 2), -1), (1, R(1, 2), -3), (1, R(1, 2), 1),
       (1, 1, -2), (1, 1, 0), (R(3, 2), 1, -1), (2, 0, -2), (2, 0, 0)])   # Lean P5Join p5u0Corners
ok = True
for f in (R(1, 4), R(1, 8), R(1, 6), R(1, 3), R(3, 8), R(1, 2)):
    P = P0(f); V7, F7 = piece(hullH(P)); vP = volume(V7, F7)
    if len(F7) != 7:
        print(f'f = {f}: the eighth has {len(F7)} faces {signature(V7, F7)} (not 7-XXVII: the family ends here; control)'); continue
    # (2) T1 tiles the cube
    T = [sorted(m(p) for p in P) for m in mots()]
    Hs = [hullH(t) for t in T]
    inside = all(all(abs(c) <= 1 for c in p) for t in T for p in t)
    pair0 = all(not fulldim(polytope(Hs[i] + Hs[j])) for i in range(8) for j in range(i))
    tiles = inside and pair0 and 8 * vP == 8 and len({tuple(t) for t in T}) == 8
    U = sorted(set(P) | {sx(p) for p in P} | {sz(p) for p in P} | {ht(p) for p in P})
    V, F = piece(hullH(U)); vU = volume(V, F); sg = signature(V, F); conv = vU == 4 * vP
    line = f'f = {f}: eighth {signature(V7, F7)} vol {vP}; T1 tiles the cube exactly: {tiles}; union of four: vol {vU} (convex: {conv}) {sg}'
    ok &= tiles and conv and sg[2] == '74-74'
    if f == R(1, 4):
        same = sorted(V) == P5U0; line += f'; corners = Lean p5u0Corners: {same}'; ok &= same
    print(line)
    # (3) corner directions seen from the axis, in (u, w) = (x - 1, z + 1); plane a u + b w = 0 has normal (a, 0, b)
    dirs = sorted({prim(p[2] + 1, -(p[0] - 1)) for p in V if (p[0] - 1, p[2] + 1) != (0, 0)}, key=lambda n: math.atan2(float(n[1]), float(n[0])))
    print(f'   critical normals (a corner on the plane): {[tuple(map(str, n)) for n in dirs]}')
    tests = []
    for i, n in enumerate(dirs):
        m = dirs[i + 1] if i + 1 < len(dirs) else (-dirs[0][0], -dirs[0][1])
        tests += [('critical', n), ('sector', (n[0] + m[0], n[1] + m[1]))]
    for kind, (a, b) in tests:
        n = (a, 0, b); d = a - b
        Vh, Fh = piece(hullH(V) + [(n, d)]); s = signature(Vh, Fh)
        Vh2, Fh2 = piece(hullH(V) + [((-a, 0, -b), -d)])
        swap = sorted(ht(p) for p in Vh) == sorted(Vh2); vh = volume(Vh, Fh); ok &= swap and vh * 2 == vU
        print(f'   {kind:8s} normal ({a}, 0, {b}): {s[0]} faces, {s[1]} edges, {s[2]}; vol {vh}; the half-turn exchanges the halves: {swap}')
    if f == R(1, 4):
        for n, want in (((1, -2), '10144-48'), ((2, -1), '153-46'), ((51, 52), '10144-48')):
            Vh, Fh = piece(hullH(V) + [((n[0], 0, n[1]), n[0] - n[1])]); s = signature(Vh, Fh)
            print(f'   check normal ({n[0]}, 0, {n[1]}): {s[2]}, {s[1]} edges; expected {want}: {s[2] == want}'); ok &= s[2] == want
        Vh, Fh = piece(hullH(V) + [((1, 0, -2), 3)])
        print('   10-XXIII = cluster with x - 2z <= 3, corners:', [tuple(map(str, p)) for p in Vh])
        for fc in Fh: print('      face', len(fc), sorted(tuple(map(str, p)) for p in fc))
print('FINAL ok' if ok else 'FINAL FAIL')
