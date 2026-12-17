"""Part IV (17 Dec 2026). Purpose: check exactly that the pieces as the Lean entry defines them (P4Pencil.lean) are Goldberg's:
goldberg8XXXV = pencil cube ∩ {y - z <= 0} must be F8, 13 edges, 26-52; goldberg8XII = pencil cube ∩ {x <= 0} ∩ {y <= 0} must be
F8, 14 edges, 44-44; each with the right fraction of the volume (32/3). Control: the half x <= 0 (not an octahedron in the table)
must not be F8 E13. With Claude (Anthropic)."""
from fractions import Fraction as R
from exact_parts import polytope, faces, volume, signature
O, Z = R(1), R(0)
PC = [((1, 0, 0), O), ((-1, 0, 0), O), ((0, 1, 0), O), ((0, -1, 0), O)]
PC += [((sx, 0, 1), R(2)) for sx in (1, -1)] + [((0, sy, 1), R(2)) for sy in (1, -1)]
PC += [((sx, 0, -1), R(2)) for sx in (1, -1)] + [((0, sy, -1), R(2)) for sy in (1, -1)]
def info(H):
    V = polytope(H); F = faces(V, H); return signature(V, F), volume(V, F)
s0, v0 = info(PC); print('pencil cube', s0, v0)
s35, v35 = info(PC + [((0, 1, -1), Z)]); print('goldberg8XXXV', s35, v35)
s12, v12 = info(PC + [((1, 0, 0), Z), ((0, 1, 0), Z)]); print('goldberg8XII', s12, v12)
sc, vc = info(PC + [((1, 0, 0), Z)]); print('control half x <= 0', sc, vc)
ok = (s0.startswith('F12 E20') and v0 == R(32, 3) and s35 == 'F8 E13 26-52' and v35 == v0 / 2
      and s12 == 'F8 E14 44-44' and v12 == v0 / 4 and not sc.startswith('F8 E13'))
print('FINAL ok' if ok else 'FINAL FAIL')
