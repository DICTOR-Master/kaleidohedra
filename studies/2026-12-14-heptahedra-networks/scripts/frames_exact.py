"""Exact checks of Proposition 1 (14 Dec 2026; with Claude (Anthropic)); replaces the floating-point frames.py. (1) In the frame
a_k = (2/3)(X_k - O) of any cone, the corners O and X_k are 0 and (3/2)e_k, so the #126 piece cut(T) = {T0} + {2/3 T_x + 1/3 T_y}
(layer2.py) has frame corners 0, e_x, e_x + e_y/2: checked equal, as a set, to the 10 corners of the half-cube {u+v+w <= 3/2} of
the unit cube, in rationals; the shell rule moves a piece by (2/3)(X_m - T0) = a_m, the unit vector e_m: so the pieces of depth s
are n + half-cube, n >= 0, n1+n2+n3 = s, for every parent (the frame is linear). (2) For every parent (exact corners) and every
half-cube up to depth D, its hexagon corners lie on the parent scaled by 1 + 2s/3 (exact gauge). (3) Across every wall (two cones
sharing two corners) the faces lying in the wall, heptahedra and windows (depth <= D-1 for windows), are the same polygons from
both sides (exact keys, exact_fans.py). FINAL ok iff all hold."""
import sys, itertools
from fractions import Fraction as Fr
from exact_fans import fan, key, point, gauge, Q5
D = int(sys.argv[1]); h = Fr(1, 2)
HC = {(0, 0, 0)} | set(itertools.permutations((1, 0, 0))) | set(itertools.permutations((1, h, 0)))
HC = {tuple(Fr(c) for c in p) for p in HC}; WC = {tuple(1 - c for c in p) for p in HC}
X = {k: tuple(Fr(3, 2) if i == k - 1 else Fr(0) for i in range(3)) for k in (1, 2, 3)}; T = {0: (Fr(0),) * 3, **X}
cutf = {T[0]} | {tuple(Fr(2, 3) * T[x][i] + Fr(1, 3) * T[y][i] for i in range(3)) for x in (1, 2, 3) for y in range(4) if y != x}
ok1 = len(HC) == 10 and cutf == HC; allok = ok1
print('cut piece in the frame = half-cube u+v+w <= 3/2 (10 corners, rational):', ok1)
FACES = [(i, c) for i in range(3) for c in (0, 1)]       # the six faces of the unit cube
def cell_faces(C, n):
    """faces of the piece n + C: its polygons on the cube faces and on the cut plane (corner sets)"""
    P = [tuple(n[i] + p[i] for i in range(3)) for p in C]; out = []
    for i, c in FACES:
        f = [p for p in P if p[i] == n[i] + c]
        if len(f) >= 3: out.append(f)
    f = [p for p in P if sum(p) == sum(n) + Fr(3, 2)]; out.append(f)
    return out
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']:
    G, cones, F, _ = fan(nm); ok2 = True; npieces = 0
    for cone in cones:
        for n in itertools.product(range(D + 1), repeat=3):
            if sum(n) > D: continue
            npieces += 1; s = sum(n)
            hexv = [tuple(n[i] + p[i] for i in range(3)) for p in HC if sum(p) == Fr(3, 2)]
            ok2 &= len(hexv) == 6 and all(gauge(F, point(G, cone, p)) == Q5(1) + Q5(Fr(2 * s, 3)) for p in hexv)
    def wall_faces(cone, g1, g2):
        k3 = [m for m in range(3) if cone[m] not in (g1, g2)][0]; out = set()
        for n in itertools.product(range(D + 1), repeat=3):
            for C, lim in ((HC, D), (WC, D - 1)):
                if sum(n) > lim: continue
                for f in cell_faces(C, n):
                    if all(p[k3] == 0 for p in f):
                        ks = frozenset(key(cone, p) for p in f)
                        if max(sum(c for _, c in kk) for kk in ks) <= D - 1: out.add(ks)
        return out
    nw = 0; ok3 = True
    for A, B in itertools.combinations(cones, 2):
        sh = set(A) & set(B)
        if len(sh) != 2: continue
        g1, g2 = sorted(sh); a, b = wall_faces(A, g1, g2), wall_faces(B, g1, g2); nw += 1
        ok3 &= a == b and len(a) > 0
    ok = ok2 and ok3; allok &= ok
    print(f"{nm}: {len(cones)} cones, {npieces} half-cubes; hexagons on scale 1+2s/3 {ok2}; walls {nw}, face to face {ok3}", flush=True)
print('FINAL ok' if allok else 'FINAL FAIL')
