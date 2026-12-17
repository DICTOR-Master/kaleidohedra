"""Part IV (18 Dec 2026). Purpose: check exactly that the pieces as the Lean entry defines them (P4Cell12.lean) are Goldberg's:
cell12 a b u w L = hull of the eighteen corners c12Pts must be the cell of exact_ix.py (|x| <= a, |y| <= b,
±z + (u/a)|x| + (w/b)|y| <= L + u + w; same vertex set), F12 E28 4080-2(16) (12-II); goldberg8IX = cell12 ∩ {x <= 0} must be
F8 E18 2060-(12) with half the volume; also the half y <= 0. Parameters: exact_ix.py's two symmetric sets (u = pa, w = qb,
L = T - u - w) and u = w. Control: the half by the plane x = y (through the axis, not through four edges) must not be 2060-(12).
EXACT (Fractions). With Claude (Anthropic)."""
from fractions import Fraction as R
from exact_parts import polytope, faces, volume, signature
def H12(a, b, u, w, L):
    p, q, t = u / a, w / b, L + u + w
    H = [((1, 0, 0), a), ((-1, 0, 0), a), ((0, 1, 0), b), ((0, -1, 0), b)]
    H += [((sx * p, sy * q, sz), t) for sx in (1, -1) for sy in (1, -1) for sz in (1, -1)]
    return [(tuple(R(x) for x in n), R(d)) for n, d in H]
def pts(a, b, u, w, L):
    P = [(sa * a, sb * b, sz * L) for sa in (1, -1) for sb in (1, -1) for sz in (1, -1)]
    P += [(sa * a, 0, sz * (L + w)) for sa in (1, -1) for sz in (1, -1)] + [(0, sb * b, sz * (L + u)) for sb in (1, -1) for sz in (1, -1)]
    P += [(0, 0, sz * (L + u + w)) for sz in (1, -1)]
    return {tuple(R(x) for x in v) for v in P}
SETS = [(R(1), R(3, 2), R(1, 3), R(3, 10), 2 - R(1, 3) - R(3, 10)), (R(5, 4), R(2, 3), R(5, 14), R(1, 3), 3 - R(5, 14) - R(1, 3)),
        (R(1), R(2), R(1, 2), R(1, 2), R(1))]
allok = True
for prm in SETS:
    H = H12(*prm); V = polytope(H); F = faces(V, H); s = signature(V, F); vol = volume(V, F)
    same = {tuple(v) for v in V} == pts(*prm)
    def half(n):
        Hh = H + [(tuple(R(x) for x in n), R(0))]; Vh = polytope(Hh); Fh = faces(Vh, Hh); return signature(Vh, Fh), volume(Vh, Fh)
    sx, vx = half((1, 0, 0)); sy, vy = half((0, 1, 0)); sc, _ = half((1, -1, 0))
    ok = same and s == 'F12 E28 4080-2(16)' and sx == sy == 'F8 E18 2060-(12)' and vx == vy == vol / 2 and sc != 'F8 E18 2060-(12)'
    print(f'(a, b, u, w, L) = {tuple(str(x) for x in prm)}: corners = Lean c12Pts {same}; cell {s}; half x <= 0 {sx}, '
          f'half y <= 0 {sy}, half volumes {vx == vy == vol / 2}; control plane x = y {sc}{"  ok" if ok else "  FAIL"}')
    allok = allok and ok
print('FINAL ok' if allok else 'FINAL FAIL')
