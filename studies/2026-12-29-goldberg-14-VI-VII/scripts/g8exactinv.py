"""Exact invariants of the region-3 plan (rational functions of a, D), from the fixed three planes of every corner. With Claude (Anthropic)."""
import sys
sys.path.insert(0, '.')
import sympy as sp
from g8inv import *
from gen_reg13 import plane
a, D = sp.symbols('a D', positive=True)
inv = Inv()
fa = inv.fa
pts = pts13(Fr(5, 24)); s0 = site13(0, Fr(5, 24))
# rebuild the 26-near plane list symbolically: planes of the own model with a, D symbols, same order as Fast (pts13 order minus site)
H = sp.Rational(1, 2)
def sym_pts():
    out = []
    for k in range(4):
        sx, sy = [(a, H - a), (a - H, a), (-a, a - H), (H - a, -a)][k]
        for l in range(-2, 3):
            for m in range(-2, 3):
                for n in (-1, 0, 1):
                    out.append((sx + l, sy + m, PAR[k] + 2 * n))
    return out
SP = sym_pts(); site = (a, H - a, 0)
SP = [SP[i] for i in fa.idx]
def V(i):
    tr = fa.tri[i]; rows = []; rhs = []
    for j in tr:
        X, Y, Z = SP[j]
        rows.append([X - site[0], Y - site[1], D * (Z - site[2])]); rhs.append(sp.expand((X ** 2 + Y ** 2 + D * Z ** 2 - site[0] ** 2 - site[1] ** 2) / 2))
    sol = sp.Matrix(rows).LUsolve(sp.Matrix(rhs))
    return [sp.factor(sp.simplify(x)) for x in sol]
r2 = sp.sqrt(2)
ex = sp.Matrix([1, 1]) / r2 * int(round(inv.ex[0] * np.sqrt(2))) if abs(inv.ex[0] - inv.ex[1]) < 1e-9 else None
ey = sp.Matrix([int(round(inv.ey[0] * np.sqrt(2))), int(round(inv.ey[1] * np.sqrt(2)))]) / r2
ex = sp.Matrix([ey[1], -ey[0]])
def XY(i):
    v = V(i); p = sp.Matrix(v[:2]); return sp.simplify((p.T * ex)[0]), sp.simplify((p.T * ey)[0])
need = set([inv.tip, inv.short] + inv.sides + inv.line + [o for _, o in inv.spokes])
C = {i: XY(i) for i in need}
sy = sum(C[i][1] for i in inv.sides) / 2
out = {
    'kite width': sp.Abs(C[inv.sides[0]][0] - C[inv.sides[1]][0]),
    'kite short part': sy - C[inv.short][1],
    'kite tail': C[inv.tip][1] - sy,
    'tip to shared face': C[inv.line[0]][1] - C[inv.tip][1],
}
sv, o = inv.spokes[0]
out['tan spoke angle'] = (C[sv][1] - C[o][1]) / sp.Abs(C[o][0] - C[sv][0])
for k, e in out.items():
    e2 = sp.factor(sp.simplify(e)); print(f'{k}: {e2}')
    print('    at a = 0.1545, D = 0.2185:', float(e2.subs({a: 0.1545, D: 0.2185})))
print('kite corners (x, y, zeta):')
for i in inv.kite: print('   ', V(i))
