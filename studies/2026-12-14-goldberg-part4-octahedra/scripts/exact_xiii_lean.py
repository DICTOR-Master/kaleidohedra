"""Part IV (18 Dec 2026). Purpose: check exactly that goldberg8XIII as the Lean entry defines it (P4RD.lean) is Goldberg's 8-XIII:
cell12 sqrt2 sqrt2 1 1 0, cut by z >= 0 and 2x - y <= 0. Scaling x and y by 1/sqrt2 (X = x/sqrt2, Y = y/sqrt2) makes every corner
rational: cell12(1, 1, 1, 1, 0) in (X, Y, z), the plane still 2X - Y = 0. The 45-degree turn of the docstring is then the rational
map (X, Y, z) -> (X - Y, X + Y, z). Checks: (1) the turned corners of the cell are the fourteen corners of the rhombic dodecahedron
|x|+|y|, |y|+|z|, |z|+|x| <= 2; (2) the turned quarter has exactly the corners of exact_parts.py's part RD ∩ {z >= 0} ∩
{3x + y <= 0}; (3) it is F8 E15 143-36 (Goldberg) with a quarter of the volume. Control: the plane X = 0 (through two corners
of the equator) gives a different solid. EXACT (Fractions). With Claude (Anthropic)."""
from fractions import Fraction as R
from exact_parts import polytope, faces, volume, signature, RD
from exact_ix_lean import H12, pts
turn = lambda v: (v[0] - v[1], v[0] + v[1], v[2])
H = H12(R(1), R(1), R(1), R(1), R(0)); V = polytope(H); F = faces(V, H); vol = volume(V, F)
rd = {turn(v) for v in V}
rdV = set(polytope([(tuple(R(x) for x in n), R(d)) for n, d in RD]))
ok1 = rd == rdV and {turn(v) for v in pts(R(1), R(1), R(1), R(1), R(0))} == rdV and len(rdV) == 14
def quarter(n):
    Hq = H + [((R(0), R(0), R(-1)), R(0)), (tuple(R(x) for x in n), R(0))]; Vq = polytope(Hq); Fq = faces(Vq, Hq)
    return Vq, signature(Vq, Fq), volume(Vq, Fq)
Vq, s, vq = quarter((2, -1, 0))
HR = [(tuple(R(x) for x in n), R(d)) for n, d in RD] + [((R(0), R(0), R(-1)), R(0)), ((R(3), R(1), R(0)), R(0))]
ok2 = {turn(v) for v in Vq} == set(polytope(HR))
ok3 = s == 'F8 E15 143-36' and vq == vol / 4
_, sc, _ = quarter((1, 0, 0)); okc = sc != s
print(f'(1) turned cell = rhombic dodecahedron (14 corners): {ok1}')
print(f'(2) turned Lean quarter = RD ∩ {{z >= 0}} ∩ {{3x + y <= 0}} (exact_parts 8-XIII part): {ok2}')
print(f'(3) Lean quarter {s} (Goldberg 143-36), volume a quarter: {ok3}')
print(f'control plane X = 0: {sc} (different: {okc})')
print('FINAL ok' if ok1 and ok2 and ok3 and okc else 'FINAL FAIL')
