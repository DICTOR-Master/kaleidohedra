"""Lean gaps Parts III-VI (29 Dec 2026): the five regions of the 13-I family with a and D = h^2 as symbols.
Library: near list (34 orbit points), exact polytope at a sample member, symbolic corners and slacks.
Coordinates (x, y, zeta = z/h). With Claude (Anthropic)."""
import itertools, sys
from fractions import Fraction as R
import sympy as sp
A, Dm = sp.symbols('a D', positive=True)
def off(k, a):
    h = R(1, 2) if not isinstance(a, sp.Basic) else sp.Rational(1, 2)
    return [(a, h - a), (a - h, a), (-a, a - h), (h - a, -a)][k]
PAR = [0, 1, 0, 1]
NEAR = [(0, 1, 0, 0), (0, -1, 0, 0), (0, 0, 1, 0), (0, 0, -1, 0), (0, 0, 0, 1), (0, 0, 0, -1)] + \
       [(2, l, m, 0) for l in (0, 1) for m in (0, 1)] + \
       [(1, l, m, n) for l in (0, 1) for m in (-1, 0, 1) for n in (0, -1)] + \
       [(3, l, m, n) for l in (-1, 0, 1) for m in (0, 1) for n in (0, -1)]
def plane(i, a, D):
    """normal and offset of the bisector of p and the orbit point i: n . v <= d, metric x^2 + y^2 + D zeta^2"""
    k, l, m, n = i; half = sp.Rational(1, 2) if isinstance(a, sp.Basic) else R(1, 2)
    cx, cy = off(k, a); X = l + cx; Y = m + cy; Z = PAR[k] + 2 * n; b = half - a
    return (X - a, Y - b, D * Z), (X * X + Y * Y + D * Z * Z - a * a - b * b) * half
def det3(m): return (m[0][0]*(m[1][1]*m[2][2]-m[1][2]*m[2][1]) - m[0][1]*(m[1][0]*m[2][2]-m[1][2]*m[2][0]) + m[0][2]*(m[1][0]*m[2][1]-m[1][1]*m[2][0]))
def solve3(rows, rhs):
    d = det3(rows)
    if d == 0: return None
    out = []
    for c in range(3):
        m = [list(r) for r in rows]
        for r in range(3): m[r][c] = rhs[r]
        out.append(det3(m) / d)
    return tuple(out)
def poly(a, D):
    """corners (exact), incidence with the 34 planes"""
    P = [plane(i, a, D) for i in NEAR]; V = {}
    for t in itertools.combinations(range(len(P)), 3):
        v = solve3([P[j][0] for j in t], [P[j][1] for j in t])
        if v is None or v in V: continue
        sl = [P[j][1] - sum(x * y for x, y in zip(P[j][0], v)) for j in range(len(P))]
        if all(s >= 0 for s in sl): V[v] = frozenset(j for j, s in enumerate(sl) if s == 0)
    vs = sorted(V); inc = [V[v] for v in vs]
    # facets: planes whose corners are not on one line
    fac = []
    for j in range(len(P)):
        on = [vs[i] for i in range(len(vs)) if j in inc[i]]
        if len(on) >= 3:
            a0 = on[0]; ok = False
            for b0, c0 in itertools.combinations(on[1:], 2):
                u = [x - y for x, y in zip(b0, a0)]; w = [x - y for x, y in zip(c0, a0)]
                if any((u[1]*w[2]-u[2]*w[1], u[2]*w[0]-u[0]*w[2], u[0]*w[1]-u[1]*w[0])): ok = True; break
            if ok: fac.append(j)
    return vs, inc, fac
def symbolic(a0, D0, curve=None):
    """symbolic corners from three facets each; curve: a sympy expression substituted for D"""
    vs, inc, fac = poly(a0, D0)
    Ds = Dm if curve is None else curve
    PS = [plane(i, A, Ds) for i in NEAR]; SV = []
    for i, v in enumerate(vs):
        fs = [j for j in fac if j in inc[i]]
        for t in itertools.combinations(fs, 3):
            P0 = [plane(NEAR[j], a0, D0) for j in t]
            if det3([p[0] for p in P0]) != 0: break
        sv = solve3([PS[j][0] for j in t], [PS[j][1] for j in t]); SV.append(tuple(sp.factor(sp.together(x)) for x in sv))
    SL = [[sp.factor(sp.together(PS[j][1] - sum(x * y for x, y in zip(PS[j][0], v)))) for j in range(len(PS))] for v in SV]
    return vs, inc, fac, SV, SL
REG = {'R1': [(R(1, 6), R(1, 20)), (R(1, 8), R(1, 10)), (R(1, 20), R(1, 3))],
       'R2': [(R(1, 8), R(1, 4)), (R(1, 6), R(1, 6)), (R(1, 5), R(1, 10))],
       'R3': [(R(5, 24), R(1, 10)), (R(1, 4), R(1, 20)), (R(1, 8), R(3, 10)), (R(1, 4), R(1, 5)), (R(1, 100), R(12, 25))],
       'R4': [(R(1, 6), R(1, 4) + R(1, 36)), (R(1, 4), R(1, 4)), (R(1, 8), R(1, 4) + R(1, 16))],
       'R5': [(R(1, 6), R(1, 2)), (R(1, 4), R(1)), (R(1, 4), R(3, 10)), (R(1, 20), R(5))]}
CURVE = {'R2': sp.Rational(1, 2) - 2 * A, 'R4': sp.Rational(1, 4) + (sp.Rational(1, 2) - 2 * A) ** 2}
if __name__ == '__main__':
    for r, pts in REG.items():
        a0, D0 = pts[0]
        vs, inc, fac, SV, SL = symbolic(a0, D0, CURVE.get(r))
        deg = sorted(len([j for j in fac if j in s]) for s in inc)
        print(r, 'corners', len(vs), 'facets', len(fac), [NEAR[j] for j in fac], 'degrees', deg)
        # agreement of the incidence at the other sample members
        for a1, D1 in pts:
            sub = {A: sp.Rational(a1.numerator, a1.denominator), Dm: sp.Rational(D1.numerator, D1.denominator)}
            ok = True
            for i in range(len(vs)):
                for j in range(len(NEAR)):
                    val = SL[i][j].subs(sub)
                    if (val == 0) != (j in inc[i]) or val < 0: ok = False
            vs1, inc1, fac1 = poly(a1, D1)
            print('   member', a1, D1, 'same signs' if ok else 'DIFFERENT', len(vs1), len(fac1))
        fs = set()
        for row in SL:
            for e in row:
                n, d = sp.fraction(e)
                for part in (n, d):
                    for f, _ in sp.factor_list(part)[1]: fs.add(f)
        print('   factors:', sorted(map(str, fs)))
        print('   corners:', SV[:3])
