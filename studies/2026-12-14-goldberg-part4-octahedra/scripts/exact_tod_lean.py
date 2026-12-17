"""Part IV (18 Dec 2026). Purpose: check exactly that the Lean entry's ten-of-diamonds pieces (P4Tod.lean) are Goldberg's: tod =
hull of todPts must be exact_tod.py's D (same corners, F10 E16 28-404); goldberg8X = tod ∩ {z <= 1/2} ∩ {x + y/2 <= 0} must be
F8 E16 1052-109 and goldberg8XI = tod ∩ {z <= 1/2} ∩ {x - y <= 0} F8 E15 143-117, each a quarter of the volume. Control: the
plane x = 0 through the rhomb's diagonal gives a heptahedron (Goldberg's 1976 text). EXACT (Fractions). With Claude (Anthropic)."""
import io, contextlib, itertools
from fractions import Fraction as R
with contextlib.redirect_stdout(io.StringIO()):
    import exact_parts as XP
h = R(1, 2)
lean = [(1, 0, 0), (-1, 0, 0), (0, h, 0), (0, -h, 0), (0, 1, 1), (0, -1, 1), (h, 0, 1), (-h, 0, 1)]
lean = [tuple(R(x) for x in v) for v in lean]
def hullH(pts):
    H = []
    for a, b, c in itertools.combinations(pts, 3):
        u = [b[i] - a[i] for i in range(3)]; v = [c[i] - a[i] for i in range(3)]
        n = (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
        if not any(n): continue
        d = XP.dot(n, a); s = [XP.dot(n, p) - d for p in pts]
        if all(x <= 0 for x in s): H.append((n, d))
        elif all(x >= 0 for x in s): H.append((tuple(-x for x in n), -d))
    return H
HD = hullH(lean); VD = XP.polytope(HD); FD = XP.faces(VD, HD); vD = XP.volume(VD, FD)
ok0 = set(VD) == set(lean) and XP.signature(VD, FD) == 'F10 E16 28-404'
def q(n):
    H = HD + [((R(0), R(0), R(1)), h), (tuple(R(x) for x in n), R(0))]; V = XP.polytope(H); F = XP.faces(V, H)
    return XP.signature(V, F), XP.volume(V, F) * 4 == vD
s10, v10 = q((1, h, 0)); s11, v11 = q((1, -1, 0)); sc, _ = q((1, 0, 0))
print(f'Lean tod = ten-of-diamonds (corners, F10 E16 28-404): {ok0}')
print(f'goldberg8X: {s10} (Goldberg 1052-109), quarter volume {v10}; goldberg8XI: {s11} (Goldberg 143-117), quarter volume {v11}')
print(f'control x = 0: {sc} (seven faces: {sc.startswith("F7")})')
ok = ok0 and s10.endswith('1052-109') and s11.endswith('143-117') and v10 and v11 and sc.startswith('F7')
print('FINAL ok' if ok else 'FINAL FAIL')
