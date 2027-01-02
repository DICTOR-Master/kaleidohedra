# gen_pc: per-position certificates for the wall/axis counts (G3c, G3d) from the Lean export s_dump.txt.
# Each (wall gi, cone ti): R = u x v = h * R' (h linear with R' linear: dg 1; h constant with R' quadratic: dg 2);
# type 0 = empty by signs (pair i,j), 1 = count (Bezout pair i,j, multipliers, Delta), 2 = axis plane (goodPl), 3 = axis conic.
# usage: gen_pc.py s_dump.txt out.lean-fragment
import sys, ast
from fractions import Fraction
from math import gcd
import sympy as sp
p, q = sp.symbols('p q')
def cross(a, b): return [a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0]]
def coefs(e, d):
    P = sp.Poly(e, p, q) if e != 0 else None
    return [int(P.coeff_monomial(p**(d-k) * q**k)) if P is not None else 0 for k in range(d+1)]
def cls(c):
    if all(x == 0 for x in c): return '0'
    if all(x >= 0 for x in c): return '+'
    if all(x <= 0 for x in c): return '-'
    return '?'
out = []; stats = {}
for line in open(sys.argv[1]).read().split('\n')[1:]:
    if not line.strip(): continue
    a, b, s, r = line.split(' ', 3); gi, ti, S = int(a), int(b), ast.literal_eval(r)
    kind = 'axis' if gi < 12 else ('reg' if gi < 66 else 'mid')
    u = [S[4*i]*p + S[4*i+2]*q for i in range(3)]
    v = [S[4*i+1]*p + S[4*i+3]*q for i in range(3)]
    R = [sp.expand(e) for e in cross(u, v)]
    if all(e == 0 for e in R): print('R0', gi, ti); sys.exit(1)
    nz = [sp.Poly(e, p, q) for e in R if e != 0]
    h = nz[0]
    for x in nz[1:]: h = h.gcd(x)
    hd = h.total_degree()
    if hd == 0:
        c = int(h.as_expr()); c0 = abs(c)
        dg = 2; hh = (c0, 0); Rp = [coefs(sp.expand(e / c0), 2) for e in R]
    elif hd == 1:
        dg = 1; hc = coefs(h.as_expr(), 1); hh = (hc[0], hc[1])
        Rp = [coefs(sp.expand(sp.cancel(e / h.as_expr())), 1) for e in R]
    else: print('hdeg', hd, gi, ti); sys.exit(1)
    # h nonzero on the sector
    al, be = hh
    C = [cls(c) for c in Rp]
    ty = None; i0 = j0 = 0; bz = [0]*12; De = 0
    if dg == 1 and not ((al >= 0 and be >= 0 and al + be > 0) or (al <= 0 and be <= 0 and al + be < 0)):
        if not (al == -be and al != 0 and kind == 'mid'):
            assert s == 'true', (gi, ti, hh)
            ty = 4
    for i in range(3):
        for j in range(3):
            if ty is None and ((C[i] == '+' and C[j] == '-') or (C[i] == '0' and C[j] in '+-')):
                ty, i0, j0 = 0, i, j
    if ty is None and s == 'true':
        ty = 4
    if ty is None:
        if kind == 'axis' and dg == 1: ty = 2
        else:
            ty = 3 if kind == 'axis' else 1
            # Bezout with all three entries: sum_i x_i R'_i = D p^k and sum_i y_i R'_i = D q^k
            if dg == 1:
                M = sp.Matrix([[Rp[0][0], Rp[1][0], Rp[2][0]], [Rp[0][1], Rp[1][1], Rp[2][1]]])
                rhs1, rhs2 = sp.Matrix([1, 0]), sp.Matrix([0, 1])
            else:
                cols = []
                for i in range(3):
                    A = Rp[i]
                    cols.append([A[0], A[1], A[2], 0]); cols.append([0, A[0], A[1], A[2]])
                M = sp.Matrix(cols).T
                rhs1, rhs2 = sp.Matrix([1, 0, 0, 0]), sp.Matrix([0, 0, 0, 1])
            sols = []
            for rhs in (rhs1, rhs2):
                try:
                    sol, params = M.gauss_jordan_solve(rhs)
                except ValueError:
                    sol = None
                if sol is None: break
                sol = sol.subs({t: 0 for t in params})
                sols.append([sp.Rational(x) for x in sol])
            if len(sols) < 2: print('NOBZ', gi, ti, kind, s, Rp, hh); continue
            den = 1
            for x in sols[0] + sols[1]: den = sp.ilcm(den, sp.Rational(x).q)
            v1 = [int(x * den) for x in sols[0]]; v2 = [int(x * den) for x in sols[1]]
            g = 0
            for x in v1 + v2 + [den]: g = gcd(g, x)
            v1 = [x // g for x in v1]; v2 = [x // g for x in v2]; De = int(den) // g
            bz = v1 + v2
            bz = bz + [0] * (12 - len(bz))
            i0 = j0 = 0
            L = [sum(c[k] for c in Rp) for k in range(dg+1)]
            if ty == 1:
                if dg == 1: assert L[0] != L[1], (gi, ti)
                else: assert (L[0] - L[1] + L[2]) != 0 or L[1] != 2*L[2], (gi, ti)
            else:
                sg = 1 if L[0] > 0 else -1
                assert sg*L[0] >= 1 and sg*L[2] >= 1 and sg*L[1] >= 0, (gi, ti, L)
    stats[(kind, ty, dg)] = stats.get((kind, ty, dg), 0) + 1
    if ty in (2, 4):
        ent = '⟨%d, %d, (0, 0), [], [], 0⟩' % (ty, dg)
    else:
        Rl = ', '.join('(%d, %d, %d)' % tuple(c + [0]*(3-len(c))) for c in Rp)
        bl = ', '.join(str(x) for x in bz) if ty != 0 else ''
        ent = '⟨%d, %d, (%d, %d), [%s], [%s], %d⟩' % (ty, dg, hh[0], hh[1], Rl, bl, De if ty != 0 else 0)
    out.append((gi, ent))
print(sorted(stats.items()))
rows = {}
for gi, ent in out: rows.setdefault(gi, []).append(ent)
assert sorted(rows) == list(range(72)) and all(len(rows[g]) == 48 for g in rows)
txt = ''.join('def pcRow%d : List PC := [\n  %s]\n\n' % (g, ',\n  '.join(rows[g])) for g in range(72))
txt += 'def pcL : List (List PC) := [%s]\n' % ', '.join('pcRow%d' % g for g in range(72))
open(sys.argv[2], 'w').write(txt)
