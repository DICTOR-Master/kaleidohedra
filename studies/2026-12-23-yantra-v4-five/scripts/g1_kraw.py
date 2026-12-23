"""Generate the 18-unknown Krawczyk certificates (Lean) for Kulaichev's yantra (case K) and the DICTO Yantra (case D).
Unknowns X = (b0..b8, w0..w8) (Lean indices: b i = X i, w i = X (9+i)); the apexes are fixed by Huet's seven apex-on-base
conditions and the two great apexes: a = (b5, b8, 1, b7, b6, b1, 0, b0, b2).  Equations (k): 0, 1 the great triangles
inscribed; 2..13 Huet's nine marmas and three corner touches (determinants as in Concurrent); 14 (b); 15 (c); 16 (d) squared;
17 K: equal heights 1 - b2 - b6 (Kulaichev's (a); w2 = w6 then follows); D: w6 w2 - (2 sqrt5 - 4) b6 (1 - b2)
(the Cleo-Antonius product).  Variable 99 is sqrt5.
Writes lean/Sys.lean (equations, slopes) and lean/Data{K,D}.lean (centre, radius, enclosures, Y, Z, M, Fb), after checking
every condition of KCheck with exact rational arithmetic identical to the Lean definitions."""
import sys, os, json
from fractions import Fraction as Fr
sys.path.insert(0, os.path.expanduser('~/k-research/studies/2026-11-20-yantra-traditional-interval/scripts'))
import mpmath as mp
import sympy as sp
mp.mp.dps = 120
import yfam
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'lean')
b = sp.symbols('b0:9'); w = sp.symbols('w0:9'); s5 = sp.Symbol('s5')
X = list(b) + list(w)
a = [b[5], b[8], sp.Integer(1), b[7], b[6], b[1], sp.Integer(0), b[0], b[2]]
leg = lambda i: (b[i] - a[i], -w[i], w[i] * a[i])
base = lambda i: (sp.Integer(0), 2 * w[i], -2 * w[i] * b[i])
def det(l1, l2, l3):
    return (l1[0] * (l2[1] * l3[2] - l2[2] * l3[1]) - l1[1] * (l2[0] * l3[2] - l2[2] * l3[0])
            + l1[2] * (l2[0] * l3[1] - l2[1] * l3[0]))
conc = [(0, 1, 6), (1, 2, 6), (0, 2, 7), (0, 3, 5), (0, 4, 8), (3, 5, 8), (1, 6, 8), (2, 6, 7), (2, 7, 8),
        (3, 3, 7), (4, 4, 5), (1, 5, 5)]
half = sp.Rational(1, 2)
common = [w[2]**2 + b[2]**2 - b[2], w[6]**2 + b[6]**2 - b[6]] + [det(leg(p), base(q), leg(r)) for p, q, r in conc] + \
    [w[0]**2 + b[0]**2 - b[0], w[8]**2 + b[8]**2 - b[8], (half - b[4])**2 * ((a[0] - b[0])**2 + w[0]**2) - w[0]**2 * (a[0] - half)**2]
SYS = {'K': common + [1 - b[2] - b[6]], 'D': common + [w[6] * w[2] - (2 * s5 - 4) * b[6] * (1 - b[2])]}
SYS = {k: [sp.expand(e) for e in v] for k, v in SYS.items()}

# ---------- IE emission (balanced sums and products) ----------
def ie_const(q):
    q = Fr(q); return f'(.c ({q.numerator}) {q.denominator})'
def balanced(items, op):
    if len(items) == 1: return items[0]
    m = len(items) // 2
    return f'(.{op} {balanced(items[:m], op)} {balanced(items[m:], op)})'
def ie_poly(p, varidx):
    """p: sympy polynomial expression; varidx: dict symbol -> Lean variable index"""
    P = sp.Poly(p, *varidx.keys()) if p != 0 else None
    if P is None or P.is_zero: return '(.c 0 1)'
    terms = []
    for mon, co in P.terms():
        fac = [f'(.v {varidx[s]})' for s, e in zip(varidx.keys(), mon) for _ in range(e)]
        co = Fr(int(sp.numer(co)), int(sp.denom(co)))
        if co == 1 and fac: terms.append(balanced(fac, 'mul'))
        elif co == -1 and fac: terms.append(f'(.sub (.c 0 1) {balanced(fac, "mul")})')
        else: terms.append(balanced([ie_const(co)] + fac, 'mul') if fac else ie_const(co))
    return balanced(terms, 'add')

# slopes by telescoping in the order X0..X17: S_j = sum coef * prod_{i<j} m_i^e_i * h_e_j(x_j, m_j) * prod_{i>j} x_i^e_i
xs = sp.symbols('x0:18'); ms = sp.symbols('m0:18')
def slopes(p):
    P = sp.Poly(p, *X, s5)
    out = [0] * 18
    for mon, co in P.terms():
        e = mon[:18]; es5 = mon[18]
        for j in range(18):
            if e[j] == 0: continue
            t = co * s5**es5
            for i in range(j): t *= ms[i]**e[i]
            t *= sum(xs[j]**k * ms[j]**(e[j] - 1 - k) for k in range(e[j]))
            for i in range(j + 1, 18): t *= xs[i]**e[i]
            out[j] += t
    return [sp.expand(o) for o in out]
V1 = {**{X[i]: i for i in range(18)}, s5: 99}
V2 = {**{xs[i]: i for i in range(18)}, **{ms[i]: 18 + i for i in range(18)}, s5: 99}

# ---------- exact interval arithmetic, identical to IE.iv ----------
def iv_poly(p, varmap, lo, hi):
    """interval of the IE tree emitted for p (same tree shape as ie_poly)"""
    P = sp.Poly(p, *varmap.keys()) if p != 0 else None
    if P is None or P.is_zero: return (Fr(0), Fr(0))
    def imul(x, y):
        c = [x[0] * y[0], x[0] * y[1], x[1] * y[0], x[1] * y[1]]
        return (min(min(c[0], c[1]), min(c[2], c[3])), max(max(c[0], c[1]), max(c[2], c[3])))
    def bal(items, op):
        if len(items) == 1: return items[0]
        m = len(items) // 2
        A, B = bal(items[:m], op), bal(items[m:], op)
        return imul(A, B) if op == 'mul' else (A[0] + B[0], A[1] + B[1])
    terms = []
    for mon, co in P.terms():
        fac = [(lo[varmap[s]], hi[varmap[s]]) for s, e in zip(varmap.keys(), mon) for _ in range(e)]
        co = Fr(int(sp.numer(co)), int(sp.denom(co)))
        if co == 1 and fac: terms.append(bal(fac, 'mul'))
        elif co == -1 and fac:
            t = bal(fac, 'mul'); terms.append((Fr(0) - t[1], Fr(0) - t[0]))
        else: terms.append(bal([(co, co)] + fac, 'mul') if fac else (co, co))
    return bal(terms, 'add')

S5LO = Fr(int(mp.floor(mp.sqrt(5) * 10**60)), 10**60); S5HI = S5LO + Fr(1, 10**60)
def rnd_down(q, d=40):
    q = Fr(q); s = 10**d; import math
    return Fr(math.floor(q * s), s)
def rnd_up(q, d=40):
    q = Fr(q); s = 10**d; import math
    return Fr(math.ceil(q * s), s)

def solve_case(case):
    if case == 'K':
        u = mp.mpf('0.75043851602221402440'); v = u
    else:
        u = mp.mpf('0.67931858870677'); c = 2 * mp.sqrt(5) - 4; v = c / u
    ms_ = yfam.members(u, v)
    y = min(ms_, key=lambda y: abs(yfam.bindu(y)[0]))
    x0 = [y['b'][i + 1] for i in range(9)] + [y['w'][i + 1] for i in range(9)]
    F = sp.lambdify([X, s5], SYS[case], 'mpmath')
    Jf = sp.lambdify([X, s5], sp.Matrix(SYS[case]).jacobian(X), 'mpmath')
    S5 = mp.sqrt(5)
    x = mp.matrix(x0)
    for it in range(30):
        Fx = mp.matrix(F(list(x), S5)); J = mp.matrix(Jf(list(x), S5))
        dx = mp.lu_solve(J, Fx); x = x - dx
        if mp.norm(dx) < mp.mpf(10)**-110: break
    res = mp.norm(mp.matrix(F(list(x), S5)))
    print(f'case {case}: Newton residual {mp.nstr(res, 3)}, u = {mp.nstr(x[15] / x[6], 25)}', flush=True)
    return x, mp.matrix(Jf(list(x), S5))

def lean_q(q):
    q = Fr(q); return f'({q.numerator} / {q.denominator} : ℚ)' if q.denominator != 1 else f'({q.numerator} : ℚ)'
def lean_vec(v): return '![' + ', '.join(lean_q(q) for q in v) + ']'
def lean_mat(M): return '![' + ',\n    '.join(lean_vec(r) for r in M) + ']'

def certify(case, x, J):
    RAD = Fr(1, 10**30)
    cen = [Fr(mp.nstr(x[i], 50, min_fixed=-mp.inf, max_fixed=mp.inf)) for i in range(18)]
    cen = [Fr(round(q * 10**40), 10**40) for q in cen]
    r = [RAD] * 18
    lo2 = {i: cen[i] - RAD for i in range(18)}; hi2 = {i: cen[i] + RAD for i in range(18)}
    lo2.update({18 + i: cen[i] - RAD for i in range(18)}); hi2.update({18 + i: cen[i] + RAD for i in range(18)})
    lo2[99] = S5LO; hi2[99] = S5HI
    lo1 = {i: cen[i] for i in range(18)}; hi1 = dict(lo1); lo1[99] = S5LO; hi1[99] = S5HI
    SL = [slopes(p) for p in SYS[case]]
    l = [[None] * 18 for _ in range(18)]; h = [[None] * 18 for _ in range(18)]
    for k in range(18):
        for j in range(18):
            I = iv_poly(SL[k][j], V2, lo2, hi2)
            l[k][j] = rnd_down(I[0], 45); h[k][j] = rnd_up(I[1], 45)
    Jm = sp.Matrix(18, 18, lambda i, j: (l[i][j] + h[i][j]) / 2)
    Jinv = mp.inverse(J)
    Y = [[Fr(mp.nstr(Jinv[i, k], 12, min_fixed=-mp.inf, max_fixed=mp.inf)) if abs(Jinv[i, k]) > mp.mpf(10)**-30 else Fr(0) for k in range(18)] for i in range(18)]
    Ym = sp.Matrix(18, 18, lambda i, j: sp.Rational(Y[i][j].numerator, Y[i][j].denominator))
    Zm = Ym.inv()
    Z = [[Fr(int(sp.numer(Zm[i, j])), int(sp.denom(Zm[i, j]))) for j in range(18)] for i in range(18)]
    M = [[None] * 18 for _ in range(18)]
    for i in range(18):
        for j in range(18):
            v = abs((1 if i == j else 0) - sum(Y[i][k] * ((l[k][j] + h[k][j]) / 2) for k in range(18))) + \
                sum(abs(Y[i][k]) * ((h[k][j] - l[k][j]) / 2) for k in range(18))
            M[i][j] = rnd_up(v, 60) if v > 0 else Fr(0)
    Fb = []
    for k in range(18):
        I = iv_poly(SYS[case][k], V1, lo1, hi1)
        Fb.append(rnd_up(max(abs(I[0]), abs(I[1])), 70))
    ok = all(sum(M[i][j] * r[j] for j in range(18)) <= Fr(1, 2) * r[i] for i in range(18))
    ok2 = all(sum(abs(Y[i][k]) * Fb[k] for k in range(18)) + sum(M[i][j] * r[j] for j in range(18)) <= r[i] for i in range(18))
    ok3 = all(sum(Z[i][k] * Y[k][l2] for k in range(18)) == (1 if i == l2 else 0) for i in range(18) for l2 in range(18))
    mx = max(max(M[i]) for i in range(18))
    print(f'case {case}: contraction {ok} (max M {float(mx):.3g}), inclusion {ok2}, ZY = I {ok3}, max Fb {float(max(Fb)):.3g}', flush=True)
    assert ok and ok2 and ok3
    with open(os.path.join(OUT, f'Data{case}.lean'), 'w') as f:
        f.write(f'''module

public import YantraCert.V4.Kraw

@[expose] public section

/-! Krawczyk certificate for case {case} (generated by scripts/g1_kraw.py of study 2026-12-23-yantra-v4-five). -/

namespace YantraCert.V4

def data{case} : KData where
  c := {lean_vec(cen)}
  r := fun _ => (1 / 10 ^ 30 : ℚ)
  l := {lean_mat(l)}
  h := {lean_mat(h)}
  Y := {lean_mat(Y)}
  Z := {lean_mat(Z)}
  M := {lean_mat(M)}
  Fb := {lean_vec(Fb)}

end YantraCert.V4
''')
    json.dump({'c': [str(q) for q in cen], 'dec': [mp.nstr(mp.mpf(q.numerator) / q.denominator, 42, min_fixed=-mp.inf, max_fixed=mp.inf) for q in cen]}, open(os.path.join(OUT, f'centre{case}.json'), 'w'))
    return SL

def lean_ie_list(name, exprs, V):
    return f'def {name} : List IE := [\n  ' + ',\n  '.join(ie_poly(e, V) for e in exprs) + ']\n'

if __name__ == '__main__':
    out = ['module\n\npublic import YantraCert.V4.Kraw\n\n@[expose] public section\n\n/-! The two systems of 18 equations and their slopes (generated by scripts/g1_kraw.py). -/\n\nnamespace YantraCert.V4\n']
    for case in ('K', 'D'):
        x, J = solve_case(case)
        SL = certify(case, x, J)
        out.append(lean_ie_list(f'FeL{case}', SYS[case], V1))
        out.append(f'def Fe{case} (k : Fin 18) : IE := FeL{case}.getD k.val (.c 0 1)\n')
        out.append(f'def SeL{case} : List (List IE) := [\n  ' + ',\n  '.join('[' + ', '.join(ie_poly(e, V2) for e in row) + ']' for row in SL) + ']\n')
        out.append(f'def Se{case} (k j : Fin 18) : IE := (SeL{case}.getD k.val []).getD j.val (.c 0 1)\n')
    out.append('end YantraCert.V4\n')
    open(os.path.join(OUT, 'Sys.lean'), 'w').write('\n'.join(out))
    print('s5lo', S5LO.numerator, S5LO.denominator)
    print('FINAL ok' if S5LO**2 < 5 < S5HI**2 and os.path.getsize(os.path.join(OUT, 'Sys.lean')) > 0 else 'FINAL FAIL sqrt5 bounds or Sys.lean')
