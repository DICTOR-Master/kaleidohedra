"""Lean gaps Parts III-VI (29 Dec 2026): the five regions of the 13-I family for every (a, h), 0 < a <= 1/4.
For each region: exact corners as rational functions of a and D = h^2 (from three facets each, chosen at a sample member),
the slack of every corner against the 26 near planes as c * (product of factors) / q, and for every factor a certificate
of positivity on the region (linear in D: values at the two ends of the D interval, each a polynomial in a written with
non-negative Bernstein coefficients on [0, 1/4]). Writes Gaps36C13R<n>.lean. usage: gen_reg13.py [check|lean] [R1 ...]
With Claude (Anthropic)."""
import itertools, sys
from fractions import Fraction as Fr
import sympy as sp

A, Dm, B = sp.symbols('a D b')
CHUNK = 6
H = sp.Rational(1, 2)
NEAR = [(0, 1, 0, 0), (0, -1, 0, 0), (0, 0, 1, 0), (0, 0, -1, 0), (0, 0, 0, 1), (0, 0, 0, -1),
        (2, 0, 0, 0), (2, 0, 1, 0), (2, 1, 0, 0), (2, 1, 1, 0)] + \
       [(1, l, m, n) for l in (0, 1) for m in (0, 1) for n in (0, -1)] + \
       [(3, l, m, n) for l in (-1, 0) for m in (0, 1) for n in (0, -1)]
# the Lean strings of nnX, nnY, nnZ (Gaps36C13Near.lean), same order
XS = ['1 + a', 'a - 1', 'a', 'a', 'a', 'a', '-a', '-a', '1 - a', '1 - a'] + ['a - 1 / 2'] * 4 + ['a + 1 / 2'] * 4 + \
     ['-1 / 2 - a'] * 4 + ['1 / 2 - a'] * 4
YS = ['1 / 2 - a', '1 / 2 - a', '3 / 2 - a', '-1 / 2 - a', '1 / 2 - a', '1 / 2 - a', 'a - 1 / 2', 'a + 1 / 2',
      'a - 1 / 2', 'a + 1 / 2', 'a', 'a', '1 + a', '1 + a', 'a', 'a', '1 + a', '1 + a', '-a', '-a', '1 - a', '1 - a',
      '-a', '-a', '1 - a', '1 - a']
ZS = ['0', '0', '0', '0', '2', '-2', '0', '0', '0', '0'] + ['1', '-1'] * 8
PAR = [0, 1, 0, 1]


def xyz(j, a):
    k, l, m, n = NEAR[j]
    cx = [a, a - H, -a, H - a][k]; cy = [H - a, a, a - H, -a][k]
    return l + cx, m + cy, PAR[k] + 2 * n


def plane(j, a, D):
    X, Y, Z = xyz(j, a); b = H - a
    return (X - a, Y - b, D * Z), (X * X + Y * Y + D * Z * Z - a * a - b * b) / 2


T = H - 2 * A
U = sp.Rational(1, 4) + T ** 2
REG = {
    'R1': dict(sample=(sp.Rational(1, 6), sp.Rational(1, 20)), kind='box', L=sp.Integer(0), U=T, open=True,
               nv=21, nf=13, name='13-I'),
    'R2': dict(sample=(sp.Rational(1, 8), sp.Rational(1, 4)), kind='curve', curve=T, open=True, name='13-I-0'),
    'R3': dict(sample=(sp.Rational(5, 24), sp.Rational(1, 10)), kind='box', L=T, U=U, open=False,
               name='8060-(24), the row of 14-VIII'),
    'R4': dict(sample=(sp.Rational(1, 6), sp.Rational(5, 18)), kind='curve', curve=U, open=False, name='(12)0-68'),
    'R5': dict(sample=(sp.Rational(1, 6), sp.Rational(1, 2)), kind='tail', U=U, open=False, name='4080-2(16)'),
}


def det3(m):
    return (m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1]) - m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0]) +
            m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0]))


def cramer(rows, rhs):
    d = det3(rows); out = []
    for c in range(3):
        m = [list(r) for r in rows]
        for r in range(3): m[r][c] = rhs[r]
        out.append(det3(m))
    return d, out


def poly_at(a, D):
    P = [plane(j, a, D) for j in range(26)]; V = {}
    for t in itertools.combinations(range(26), 3):
        d, num = cramer([P[j][0] for j in t], [P[j][1] for j in t])
        if d == 0: continue
        v = tuple(x / d for x in num)
        if v in V: continue
        sl = [P[j][1] - sum(x * y for x, y in zip(P[j][0], v)) for j in range(26)]
        if all(s >= 0 for s in sl): V[v] = frozenset(j for j, s in enumerate(sl) if s == 0)
    vs = sorted(V); inc = [V[v] for v in vs]
    fac = []
    for j in range(26):
        on = [vs[i] for i in range(len(vs)) if j in inc[i]]
        ok = False
        if len(on) >= 3:
            a0 = on[0]
            for b0, c0 in itertools.combinations(on[1:], 2):
                u = [x - y for x, y in zip(b0, a0)]; w = [x - y for x, y in zip(c0, a0)]
                if any((u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0])): ok = True; break
        if ok: fac.append(j)
    return vs, inc, fac


def lean_poly(e, vars_):
    """a polynomial with rational coefficients as a Lean term"""
    e = sp.expand(e)
    if e == 0: return '0'
    p = sp.Poly(e, *vars_)
    terms = []
    for mon, c in sorted(p.terms(), key=lambda t: (-sum(t[0]), t[0]), reverse=False):
        c = sp.Rational(c)
        fac = []
        for v, k in zip(vars_, mon):
            if k == 1: fac.append(str(v))
            elif k > 1: fac.append(f'{v} ^ {k}')
        ac = abs(c)
        cs = str(ac.p) if ac.q == 1 else f'({ac.p} / {ac.q})'
        body = ' * '.join(([cs] if (ac != 1 or not fac) else []) + fac)
        terms.append((c < 0, body))
    s = ('-' if terms[0][0] else '') + terms[0][1]
    for neg, body in terms[1:]: s += (' - ' if neg else ' + ') + body
    return '(' + s + ')'


def bern(P, strict_half, open_):
    """P(a) as sum c_k a^k b^(n-k), b = 1/4 - a, all c_k >= 0; None if not found by degree 40"""
    P = sp.expand(P)
    if P == 0: return (0, [sp.Integer(0)])
    n = sp.Poly(P, A).degree()
    Hm = sp.expand(sum(c * A ** i * (4 * (A + B)) ** (n - i) for (i,), c in sp.Poly(P, A).terms()))
    for it in range(40):
        p = sp.Poly(Hm, A, B)
        cs = [sp.Rational(p.coeff_monomial(A ** k * B ** (n - k))) for k in range(n + 1)]
        if all(c >= 0 for c in cs):
            if strict_half is None: return (n, cs)
            if strict_half and cs[n] > 0: return (n, cs)
            if not strict_half and any(c > 0 for c in cs): return (n, cs)
            if strict_half and cs[n] == 0: return None
        Hm = sp.expand(Hm * 4 * (A + B)); n += 1
    return None


def certline(lhs_expr, lhs_str, bern_str):
    if sp.sympify(lhs_expr).free_symbols == set():
        return '  · linarith'
    return f'  · rw [show ({lhs_str} : ℝ) = {bern_str} by subst hb; ring]; positivity'


def lean_bern(n, cs):
    ts = []
    for k, c in enumerate(cs):
        if c == 0: continue
        cstr = str(c.p) if c.q == 1 else f'({c.p} / {c.q})'
        f = [cstr]
        if k == 1: f.append('a')
        elif k > 1: f.append(f'a ^ {k}')
        if n - k == 1: f.append('b')
        elif n - k > 1: f.append(f'b ^ {n - k}')
        ts.append(' * '.join(f))
    return '(' + (' + '.join(ts) if ts else '0') + ')'


class Region:
    def __init__(self, r):
        self.r = r; self.spec = REG[r]; self.kind = self.spec['kind']
        a0, D0 = self.spec['sample']; self.a0, self.D0 = a0, D0
        self.vs, self.inc, self.fac = poly_at(a0, D0)
        self.curve = self.spec.get('curve')
        self.Dsym = self.curve if self.kind == 'curve' else Dm
        self.vars = (A,) if self.kind == 'curve' else (A, Dm)
        self.sub0 = {A: a0, Dm: D0}
        self.factors = []  # canonical expanded factors, positive at the sample
        self.build()

    def canon(self, f):
        f = sp.expand(f)
        c, (g,) = sp.factor_list(f)[0], [f]
        g = sp.Poly(f, *self.vars)
        cont = g.content() if hasattr(g, 'content') else 1
        g = sp.expand(f / cont); c = cont
        v = g.subs(self.sub0)
        if v == 0: raise Exception(f'{self.r}: factor {g} vanishes at the sample')
        if v < 0: g = sp.expand(-g); c = -c
        for i, h in enumerate(self.factors):
            if sp.expand(h - g) == 0: return c, i
        self.factors.append(g); return c, len(self.factors) - 1

    def factorize(self, e):
        """e = c * prod F_i^k; returns (c, [(i, k)])"""
        c0, fl = sp.factor_list(sp.expand(e), *self.vars)
        c = sp.Rational(c0); out = []
        for f, k in fl:
            if sp.Poly(f, *self.vars).total_degree() == 0: c *= sp.Rational(f) ** k; continue
            cc, i = self.canon(f); c *= sp.Rational(cc) ** k; out.append((i, k))
        return c, out

    def build(self):
        a0, D0 = self.a0, self.D0
        PS = [plane(j, A, self.Dsym) for j in range(26)]
        self.corners = []
        for i, v in enumerate(self.vs):
            fs = [j for j in self.fac if j in self.inc[i]]
            for t in itertools.combinations(fs, 3):
                if det3([plane(j, a0, D0)[0] for j in t]) != 0: break
            q, num = cramer([PS[j][0] for j in t], [PS[j][1] for j in t])
            q = sp.expand(q); num = [sp.expand(x) for x in num]
            # metric coordinates: x, y, zeta; the Lean corner is (px/q, py/q, h * (pz/q))
            g = sp.gcd_list([q] + [x for x in num if x != 0])
            q = sp.cancel(q / g); num = [sp.cancel(x / g) for x in num]
            if q.subs(self.sub0) < 0: q = -q; num = [-x for x in num]
            cq, fq = self.factorize(q)
            assert cq > 0
            # check against the exact sample corner
            val = tuple(sp.Rational(x.subs(self.sub0) / q.subs(self.sub0)) for x in num)
            assert val == tuple(sp.Rational(x) for x in v), (i, val, v)
            self.corners.append(dict(q=q, num=num, cq=cq, fq=fq))
        self.slack = []
        for i, cr in enumerate(self.corners):
            row = []
            for j in range(26):
                (nx, ny, nz), d = PS[j]
                N = sp.expand(d * cr['q'] - (nx * cr['num'][0] + ny * cr['num'][1] + nz * cr['num'][2]))
                inc = j in self.inc[i]
                if N == 0:
                    assert inc, (i, j); row.append(None)
                else:
                    assert not inc and N.subs(self.sub0) > 0, (i, j)
                    c, fl = self.factorize(N); assert c > 0, (i, j, c)
                    row.append((c, fl))
            self.slack.append(row)
        self.certs = [self.cert(f) for f in self.factors]

    def cert(self, f):
        sh = not self.spec['open']
        if self.kind == 'curve':
            return ('uni', bern(f, sh, None))
        p = sp.Poly(f, Dm)
        if p.degree() > 1: return ('fail-degD', None)
        f0 = p.coeff_monomial(1); f1 = p.coeff_monomial(Dm)
        if f1 == 0: return ('uni', bern(f0, sh, None))
        if self.kind == 'box':
            L, Uu = self.spec['L'], self.spec['U']
            Aend = sp.expand(f.subs(Dm, L)); Bend = sp.expand(f.subs(Dm, Uu))
            assert sp.expand((Uu - L) * f - (Aend * (Uu - Dm) + Bend * (Dm - L))) == 0
            ca = bern(Aend, None, None); cb = bern(Bend, None, None); cab = bern(Aend + Bend, sh, None)
            return ('ends', (Aend, Bend, ca, cb, cab))
        Uu = self.spec['U']
        Bend = sp.expand(f.subs(Dm, Uu))
        cb = bern(Bend, None, None); cf = bern(f1, None, None); cs = bern(Bend + f1, sh, None)
        return ('tail', (Bend, f1, cb, cf, cs))

    def report(self):
        degs = sorted(len([j for j in self.fac if j in s]) for s in self.inc)
        nsides = sorted((len([i for i in range(len(self.vs)) if j in self.inc[i]]) for j in self.fac), reverse=True)
        print(self.r, self.spec['name'], 'corners', len(self.vs), 'facets', len(self.fac), [NEAR[j] for j in self.fac])
        print('   corner degrees', degs, 'face sizes', nsides)
        print('   factors', len(self.factors))
        bad = 0
        for f, c in zip(self.factors, self.certs):
            ok = c[1] is not None and (c[0] == 'uni' or all(x is not None for x in c[1][2:]))
            if not ok: bad += 1; print('   NO CERTIFICATE', f, c[0])
        print('   certificates missing:', bad)


if __name__ == '__main__':
    mode = sys.argv[1]
    regs = sys.argv[2:] or list(REG)
    for r in regs:
        R = Region(r)
        R.report()


def lean_region(R):
    r = R.r; n = r[1]; p = 'r' + n; curve = R.kind == 'curve'
    nv, nf = len(R.vs), len(R.fac)
    va = '(a : ℝ)' if curve else '(a D : ℝ)'
    fa = 'a' if curve else 'a D'
    V = f'{p}V a h' if curve else f'{p}V a D h'
    out = []
    w = out.append
    sizes = [len([i for i in range(nv) if j in R.inc[i]]) for j in R.fac]
    degs = [len([j for j in R.fac if j in s]) for s in R.inc]
    fs = [(k, sizes.count(k)) for k in range(max(sizes), 2, -1)]
    vsl = [(k, degs.count(k)) for k in range(max(degs), 2, -1)]
    ne = nv + nf - 2
    fsS = '[' + ', '.join(f'({k}, {c})' for k, c in fs) + ']'
    vsS = '[' + ', '.join(f'({k}, {c})' for k, c in vsl) + ']'
    hyp = {'R1': '(ha0 : 0 < a) (ha4 : a < 1 / 4) (hL : 0 < D) (hU : D < 1 / 2 - 2 * a)',
           'R2': '(ha0 : 0 < a) (ha4 : a < 1 / 4)',
           'R3': '(ha0 : 0 < a) (ha4 : a ≤ 1 / 4) (hL : 1 / 2 - 2 * a < D) (hU : D < 1 / 4 + (1 / 2 - 2 * a) ^ 2)',
           'R4': '(ha0 : 0 < a) (ha4 : a ≤ 1 / 4)',
           'R5': '(ha0 : 0 < a) (ha4 : a ≤ 1 / 4) (hU : 1 / 4 + (1 / 2 - 2 * a) ^ 2 < D)'}[r]
    LU = {'R1': ('0', '(1 / 2 - 2 * a)'), 'R3': ('(1 / 2 - 2 * a)', '(1 / 4 + (1 / 2 - 2 * a) ^ 2)'),
          'R5': (None, '(1 / 4 + (1 / 2 - 2 * a) ^ 2)')}.get(r)
    cstr = {'R2': '1 / 2 - 2 * a', 'R4': '1 / 4 + (1 / 2 - 2 * a) ^ 2'}.get(r)
    w(f'''import Gaps36C13Near
/-!
# Lean gaps Parts III-VI (29 Dec 2026): the 13-I family, region {r} ({R.spec['name']}), every member with `0 < a ≤ 1/4`

Generated by `gen_reg13.py lean {r}`. Corners `{p}V`: rational functions of `a` and `D = h²` (z-coordinates `h ·`), from three
facets each. `{p}pos`: each of the {len(R.factors)} factors of the slacks and denominators is positive on the region (linear in `D`;
ends of the `D` interval written with non-negative Bernstein coefficients on `[0, 1/4]`, `b = 1/4 - a`). `{p}s_i_j`: the slack
of corner `i` against near plane `j` is zero exactly on the incidences of the sample member {R.a0}, {R.D0}, positive otherwise.
`{p}_main`: the region is the hull of the corners, with {nv} corners, {nf} faces, {ne} edges. With Claude (Anthropic).
-/
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unnecessarySeqFocus false
set_option linter.unusedVariables false
set_option maxHeartbeats 1000000

namespace GoldbergRevisited
namespace C13{r}
open Set
''')
    for k, f in enumerate(R.factors):
        w(f'noncomputable def {p}F{k} {va} : ℝ := {lean_poly(f, R.vars)}')
    w('')
    w(f'abbrev {p}Pos {va} : Prop := ' + ' ∧ '.join(f'0 < {p}F{k} {fa}' for k in range(len(R.factors))))
    w('')
    # positivity of the factors
    bh = '0 < b' if R.spec['open'] else '0 ≤ b'
    for k, (f, c) in enumerate(zip(R.factors, R.certs)):
        kind, data = c
        if kind == 'uni':
            nn, cs = data
            w(f'theorem {p}p{k} {{a{"" if curve else " D"} : ℝ}} {hyp} : 0 < {p}F{k} {fa} := by'); w(f'  obtain ⟨b, hb⟩ : ∃ b : ℝ, b = 1 / 4 - a := ⟨_, rfl⟩'); w(f'  have hb0 : {bh} := by rw [hb]; linarith')
            w(f'  rw [show {p}F{k} {fa} = {lean_bern(nn, cs)} by simp only [{p}F{k}]; subst hb; ring]; positivity')
        elif kind == 'ends':
            Ae, Be, ca, cb, cab = data
            As, Bs = lean_poly(Ae, (A,)), lean_poly(Be, (A,))
            w(f'theorem {p}p{k} {{a{"" if curve else " D"} : ℝ}} {hyp} : 0 < {p}F{k} {fa} := by'); w(f'  obtain ⟨b, hb⟩ : ∃ b : ℝ, b = 1 / 4 - a := ⟨_, rfl⟩'); w(f'  have hb0 : {bh} := by rw [hb]; linarith')
            w(f'  refine pos_of_ends (A := {As}) (B := {Bs}) (L := {LU[0]}) (U := {LU[1]}) ?_ ?_ ?_ hL hU (by simp only [{p}F{k}]; ring)')
            w(certline(Ae, As, lean_bern(*ca)))
            w(certline(Be, Bs, lean_bern(*cb)))
            w(certline(Ae + Be, f'{As} + {Bs}', lean_bern(*cab)))
        else:
            Be, f1, cb, cf, cs = data
            Bs, Fs = lean_poly(Be, (A,)), lean_poly(f1, (A,))
            w(f'theorem {p}p{k} {{a{"" if curve else " D"} : ℝ}} {hyp} : 0 < {p}F{k} {fa} := by'); w(f'  obtain ⟨b, hb⟩ : ∃ b : ℝ, b = 1 / 4 - a := ⟨_, rfl⟩'); w(f'  have hb0 : {bh} := by rw [hb]; linarith')
            w(f'  refine pos_of_tail (B := {Bs}) (f1 := {Fs}) (U := {LU[1]}) ?_ ?_ ?_ hU (by simp only [{p}F{k}]; ring)')
            w(certline(Be, Bs, lean_bern(*cb)))
            w(certline(f1, Fs, lean_bern(*cf)))
            w(certline(Be + f1, f'{Bs} + {Fs}', lean_bern(*cs)))
    hn = {'R1': 'ha0 ha4 hL hU', 'R2': 'ha0 ha4', 'R3': 'ha0 ha4 hL hU', 'R4': 'ha0 ha4', 'R5': 'ha0 ha4 hU'}[r]
    w(f'theorem {p}pos {{a{"" if curve else " D"} : ℝ}} {hyp} : {p}Pos {fa} :=')
    w('  ⟨' + ', '.join(f'{p}p{k} {hn}' for k in range(len(R.factors))) + '⟩')
    w('')
    # corners

    def qstr(cr):
        parts = [str(cr['cq']) if cr['cq'].q == 1 else f"({cr['cq'].p} / {cr['cq'].q})"]
        for i, kk in cr['fq']:
            parts.append(f'{p}F{i} {fa}' + (f' ^ {kk}' if kk > 1 else ''))
        return '(' + ' * '.join(parts) + ')'

    def vstr(cr):
        Q = qstr(cr); px, py, pz = [lean_poly(x, R.vars) for x in cr['num']]
        return f'!₂[{px} / {Q}, {py} / {Q}, h * ({pz} / {Q})]'
    w(f'/-- the {nv} corners of the region -/')
    w(f'noncomputable def {p}V {'(a h : ℝ)' if curve else '(a D h : ℝ)'} : Fin {nv} → Space := ![' + ', '.join(vstr(cr) for cr in R.corners) + ']')
    w('')
    w(f'/-- which corner lies on which near plane -/')
    w(f'def {p}I : Fin {nv} → Fin 26 → Bool := ![' + ', '.join('![' + ', '.join('true' if j in R.inc[i] else 'false' for j in range(26)) + ']' for i in range(nv)) + ']')
    w(f'/-- the facets among the near planes -/')
    w(f'def {p}f : Fin {nf} → Fin 26 := ![' + ', '.join(str(j) for j in R.fac) + ']')
    w('')
    w('@@SPLIT@@')
    # per pair lemmas
    obt = '  obtain ⟨' + ', '.join(f'p{k}' for k in range(len(R.factors))) + '⟩ := hP'
    hx = f'(hD : h ^ 2 = D) (hc : D = {cstr})' if curve else '(hD : h ^ 2 = D)'
    for i, cr in enumerate(R.corners):
        Q = qstr(cr); VV = vstr(cr)
        for j in range(26):
            S = f'sl13 a D h ({V} {i}) {j}'
            w(f'theorem {p}s_{i}_{j} {{a D h : ℝ}} {hx} (hP : {p}Pos {fa}) :')
            w(f'    if {p}I {i} {j} = true then {S} = 0 else 0 < {S} := by')
            w(obt)
            pl = f'pl13 a D h ({XS[j]}) ({YS[j]}) ({ZS[j]})'
            body = f'({pl}).2 - inner ℝ ({pl}).1 ({VV})'
            sl = R.slack[i][j]
            if sl is None:
                w(f'  rw [if_pos (by decide)]')
                w(f'  show {body} = 0')
                w(f'  rw [slack_eval a D h _ _ _ _ _ _ _ hD (by positivity : (0 : ℝ) < {Q}).ne\', div_eq_zero_iff]')
                if curve: w('  subst hc')
                usedq = sorted(set(a_ for a_, _ in cr['fq']))
                if usedq: w(f'  simp only [{", ".join(f"{p}F{a_}" for a_ in usedq)}]')
                w('  left; ring')
            else:
                c, fl = sl
                cs = str(c) if c.q == 1 else f'({c.p} / {c.q})'
                prod = ' * '.join([cs] + [f'{p}F{a_} {fa}' + (f' ^ {kk}' if kk > 1 else '') for a_, kk in fl])
                w(f'  rw [if_neg (by decide)]')
                w(f'  show 0 < {body}')
                w(f'  rw [slack_eval a D h _ _ _ _ _ _ _ hD (by positivity : (0 : ℝ) < {Q}).ne\']')
                if curve: w('  subst hc')
                w(f'  refine div_pos ?_ (by positivity)')
                w(f'  convert (show (0 : ℝ) < {prod} by positivity) using 1')
                used = sorted(set([a_ for a_, _ in fl] + [a_ for a_, _ in cr['fq']]))
                w(f'  simp only [{", ".join(f"{p}F{a_}" for a_ in used)}]' if used else '  skip')
                w('  ring')
            w('')
        w(f'theorem {p}c_{i} {{a D h : ℝ}} {hx} (hP : {p}Pos {fa}) (j : Fin 26) :')
        w(f'    if {p}I {i} j = true then sl13 a D h ({V} {i}) j = 0 else 0 < sl13 a D h ({V} {i}) j := by')
        w('  fin_cases j')
        args = 'hD hc hP' if curve else 'hD hP'
        w('  exacts [' + ', '.join(f'{p}s_{i}_{j} {args}' for j in range(26)) + ']')
        w('')
        if i % CHUNK == CHUNK - 1 and i != nv - 1: w('@@SPLIT@@')
    w('@@SPLIT@@')
    args = 'hD hc hP' if curve else 'hD hP'
    w(f'theorem {p}all {{a D h : ℝ}} {hx} (hP : {p}Pos {fa}) (i : Fin {nv}) (j : Fin 26) :')
    w(f'    if {p}I i j = true then sl13 a D h ({V} i) j = 0 else 0 < sl13 a D h ({V} i) j := by')
    w('  fin_cases i')
    w('  exacts [' + ', '.join(f'{p}c_{i} {args} j' for i in range(nv)) + ']')
    w('')
    # local tables for hull_of_slack
    Q_, J_, W_ = [], [], []
    for i in range(nv):
        F = [k for k, j in enumerate(R.fac) if j in R.inc[i]]
        on = lambda c, k: R.fac[k] in R.inc[c]
        if len(F) == 3:
            Js = F + [F[0]]; Ws = []
            for t in range(3):
                others = [Js[u] for u in range(3) if u != t]
                cand = [c for c in range(nv) if c != i and all(on(c, k) for k in others) and not on(c, Js[t])]
                assert cand, (r, i, t); Ws.append(cand[0])
            Ws.append(Ws[0]); Q_.append('false')
        else:
            assert len(F) == 4
            adj = lambda f, g: any(c != i and on(c, f) and on(c, g) for c in range(nv))
            cyc = [F[0]]
            while len(cyc) < 4:
                nxt = [g for g in F if g not in cyc and adj(cyc[-1], g)]
                cyc.append(nxt[0])
            assert adj(cyc[3], cyc[0])
            Js = cyc; Ws = []
            for t in range(4):
                pr = (Js[(t - 1) % 4], Js[t]); notp = [Js[(t + 1) % 4], Js[(t + 2) % 4]]
                cand = [c for c in range(nv) if all(on(c, k) for k in pr) and not any(on(c, k) for k in notp)]
                assert cand, (r, i, t); Ws.append(cand[0])
            Q_.append('true')
        J_.append(Js); W_.append(Ws)
    w(f'def {p}Q : Fin {nv} → Bool := ![' + ', '.join(Q_) + ']')
    w(f'def {p}J : Fin {nv} → Fin 4 → Fin {nf} := ![' + ', '.join('![' + ', '.join(map(str, x)) + ']' for x in J_) + ']')
    w(f'def {p}W : Fin {nv} → Fin 4 → Fin {nv} := ![' + ', '.join('![' + ', '.join(map(str, x)) + ']' for x in W_) + ']')
    WF = []
    for k in range(nf):
        jj = R.fac[k]; found = None
        onl = [c for c in range(nv) if jj in R.inc[c]]
        for c1, c2, c3 in itertools.permutations(onl, 3):
            k1s = [kk for kk in range(nf) if kk != k and R.fac[kk] in R.inc[c1] and R.fac[kk] in R.inc[c2] and R.fac[kk] not in R.inc[c3]]
            k2s = [kk for kk in range(nf) if R.fac[kk] in R.inc[c1] and R.fac[kk] not in R.inc[c2]]
            if k1s and k2s: found = (c1, c2, c3, k1s[0], k2s[0]); break
        assert found, (r, k); WF.append(found)
    w(f'def {p}Wf : Fin {nf} → Fin {nv} × Fin {nv} × Fin {nv} × Fin {nf} × Fin {nf} := ![' + ', '.join('(' + ', '.join(map(str, x)) + ')' for x in WF) + ']')
    w('')
    w(f'/-- **region {r}, every member with `0 < a ≤ 1/4`**: the region is the hull of the {nv} corners `{p}V`; face data -/')
    w(f'theorem {p}_main {{a D h : ℝ}} (ha0 : 0 < a) (ha1 : a ≤ 1 / 4) (hh : 0 < h) {hx} (hP : {p}Pos {fa}) :')
    w(f'    cell13 a h = convexHull ℝ (Set.range ({V})) ∧ Octahedra.FaceData (cell13 a h) {nv} {nf} {ne} {fsS} {vsS} :=')
    w(f'  region_main ha0 ha1 hh hD ({V}) {p}I {p}f (by norm_num) ({p}all {args}) (fun i j => {p}I i ({p}f j)) (fun _ _ => rfl)')
    w(f'    {p}Q {p}J {p}W (by decide +kernel) {p}Wf (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)')
    w('')
    w(f'end C13{r}')
    w('end GoldbergRevisited')
    return '\n'.join(out) + '\n', dict(nv=nv, nf=nf, ne=ne, fs=fsS, vs=vsS)


if __name__ == '__main__' and sys.argv[1] == 'lean':
    for r in (sys.argv[2:] or list(REG)):
        R = Region(r)
        txt, info = lean_region(R)
        parts = txt.split('@@SPLIT@@\n')
        head = parts[0]
        hdr = head[:head.index('namespace GoldbergRevisited')]
        hdr_body = hdr[hdr.index('set_option'):]
        tail = 'end C13' + r + '\nend GoldbergRevisited\n'
        opens = 'namespace GoldbergRevisited\nnamespace C13' + r + '\nopen Set\n\n'
        names = [f'Gaps36C13{r}A'] + [f'Gaps36C13{r}B{k}' for k in range(1, len(parts) - 1)] + [f'Gaps36C13{r}']
        open(names[0] + '.lean', 'w').write(head + tail)
        for k in range(1, len(parts)):
            imp = 'import ' + names[0] if k < len(parts) - 1 else '\n'.join('import ' + x for x in names[1:-1])
            doc = f'/-! Lean gaps Parts III-VI (29 Dec 2026): the 13-I family, region {r}, part {k + 1} of {len(parts)} (generated by `gen_reg13.py`). With Claude (Anthropic). -/\n'
            open(names[k] + '.lean', 'w').write(imp + '\n' + doc + hdr_body + opens + parts[k] + ('' if k == len(parts) - 1 else tail))
        print(r, info, len(txt.splitlines()), 'lines', names)


def lean_ctrl(R, a1, D1, tag):
    """a corner of region R that leaves the region at (a1, D1): one slack negative there"""
    p = 'r' + R.r[1]; fa = 'a D'
    PS = [plane(j, a1, D1) for j in range(26)]
    sub = {A: a1, Dm: D1}
    best = None
    for i, cr in enumerate(R.corners):
        q = cr['q'].subs(sub)
        if q <= 0: continue
        for j in range(26):
            (nx, ny, nz), d = PS[j]
            num = [x.subs(sub) for x in cr['num']]
            N = d * q - (nx * num[0] + ny * num[1] + nz * num[2])
            if N < 0 and best is None: best = (i, j, N / q)
    assert best, tag
    i, j, val = best
    cr = R.corners[i]
    parts = [str(cr['cq']) if cr['cq'].q == 1 else f"({cr['cq'].p} / {cr['cq'].q})"]
    for k, kk in cr['fq']: parts.append(f'{p}F{k} {fa}' + (f' ^ {kk}' if kk > 1 else ''))
    Q = '(' + ' * '.join(parts) + ')'
    px, py, pz = [lean_poly(x, R.vars) for x in cr['num']]
    VV = f'!₂[{px} / {Q}, {py} / {Q}, h * ({pz} / {Q})]'
    pl = f'pl13 a D h ({XS[j]}) ({YS[j]}) ({ZS[j]})'
    used = sorted(set(k for k, _ in cr['fq']))
    unf = ', '.join(f'C13{R.r}.{p}F{k}' for k in used)
    fr = lambda x: f'({sp.Rational(x).p} / {sp.Rational(x).q})'
    return f'''/-- control: at `a = {a1}`, `D = {D1}` corner {i} of region {R.r} is NOT in the region (slack against near plane {j} is {val}) -/
theorem ctrl_{tag} {{a D h : ℝ}} (ha : a = {fr(a1)}) (hDv : D = {fr(D1)}) (hh : 0 < h) (hD : h ^ 2 = D) :
    C13{R.r}.{p}V a D h {i} ∉ cell13 a h := by
  intro hm
  have h1 := (near13 (by rw [ha]; norm_num) (by rw [ha]; norm_num) hh hD _).1 hm {j}
  change inner ℝ ({pl}).1 ({VV}) ≤ ({pl}).2 at h1
  have h2 : 0 ≤ ({pl}).2 - inner ℝ ({pl}).1 ({VV}) := by linarith
  rw [slack_eval a D h _ _ _ _ _ _ _ hD (by subst ha hDv; norm_num [{unf}])] at h2
  subst ha hDv
  norm_num [{unf}] at h2
'''


if __name__ == '__main__' and sys.argv[1] == 'ctrl':
    out = ['import Gaps36C13Regions', '/-!', '# Lean gaps Parts III-VI (29 Dec 2026): the 13-I family, controls',
           '', 'Each region boundary is sharp at `a = 1/6` (`t = 1/6`, `1/4 + t^2 = 5/18`): one step of `1/100` across it puts a',
           'corner of the region outside the Dirichlet region (proved theorems). A wrong edge count or a wrong face row is',
           'rejected by the kernel check of `region_main` (`fail_if_success`). Generated by `gen_reg13.py ctrl`. With Claude (Anthropic).',
           '-/', 'set_option linter.unusedVariables false', 'set_option maxHeartbeats 1000000', '', 'namespace GoldbergRevisited', 'open Set', '']
    s6 = sp.Rational(1, 6); U6 = sp.Rational(5, 18); e = sp.Rational(1, 100)
    out.append(lean_ctrl(Region('R1'), s6, s6 + e, 'R1_above_t'))
    R3 = Region('R3')
    out.append(lean_ctrl(R3, s6, s6 - e, 'R3_below_t'))
    out.append(lean_ctrl(R3, s6, U6 + e, 'R3_above_U'))
    out.append(lean_ctrl(Region('R5'), s6, U6 - e, 'R5_below_U'))
    open('Gaps36C13Ctrl.lean', 'w').write('\n'.join(out) + '\nend GoldbergRevisited\n')
    print('written')


def lean_shape():
    """Goldberg's text for 14-VIII on region R3: four rhombs (vertical), two kites (horizontal), eight hexagons equally inclined"""
    R = Region('R3'); nv = len(R.corners); fa = 'a D'
    def qs(cr):
        parts = [str(cr['cq']) if cr['cq'].q == 1 else f"({cr['cq'].p} / {cr['cq'].q})"]
        for k, kk in cr['fq']: parts.append(f'r3F{k} {fa}' + (f' ^ {kk}' if kk > 1 else ''))
        return '(' + ' * '.join(parts) + ')'
    out = ['import Gaps36C13Ctrl', '/-!', "# Lean gaps Parts III-VI (29 Dec 2026): region R3 of the 13-I family against Goldberg's text for 14-VIII", '',
           "Goldberg 1979, p. 495: 14-VIII 'is developed around a prism of a symmetric plane-filling pentagon of Type 4. Equally",
           "inclined planes are passed through four of the five edges of each of the pentagonal faces of the prism. The produced",
           "pyramids are truncated. Rhombic parts of four of the lateral faces of the prism are retained. The remaining faces consist",
           "of two quadrilateral kites and eight hexagons.' For every member of region R3 with `0 < a ≤ 1/4`: the four vertical",
           "faces are rhombs (`r3_rhombs`), the two horizontal faces are kites (`r3_kites`), the eight hexagons have equally",
           "inclined planes (`r3_equal_incline`). Generated by `gen_reg13.py shape`. With Claude (Anthropic).", '-/',
           'set_option linter.unusedVariables false', 'set_option maxHeartbeats 4000000', '',
           'namespace GoldbergRevisited', 'namespace C13R3', 'open Set', '',
           '/-- squared length of the segment `v w` -/', 'noncomputable def e2 (v w : Space) : ℝ := (v 0 - w 0) ^ 2 + (v 1 - w 1) ^ 2 + (v 2 - w 2) ^ 2', '']
    rh, ki = [], []
    for j in R.fac:
        on = [i for i in range(nv) if j in R.inc[i]]
        if len(on) != 4: continue
        adj = {i: [k for k in on if k != i and len([f for f in R.fac if f in R.inc[i] and f in R.inc[k]]) >= 2] for i in on}
        cyc = [on[0]]
        while len(cyc) < 4: cyc.append([k for k in adj[cyc[-1]] if k not in cyc][0])
        X, Y, Z = xyz(j, A)
        (rh if Z == 0 else ki).append((j, cyc))
    def side(i, k): return f'e2 (r3V a D h {i}) (r3V a D h {k})'
    def proof(cyc_pairs):
        used = sorted(set(k for i in set(x for p in cyc_pairs for x in p) for k, _ in R.corners[i]['fq']))
        unf = ', '.join(f'r3F{k}' for k in used)
        qpos = '; '.join(f"have q{i} : (0 : ℝ) < {qs(R.corners[i])} := by positivity" for i in sorted(set(x for p in cyc_pairs for x in p)))
        return qpos, unf
    def lit(i):
        cr = R.corners[i]; Q = qs(cr); px, py, pz = [lean_poly(x, R.vars) for x in cr['num']]
        return f'(!₂[{px} / {Q}, {py} / {Q}, h * ({pz} / {Q})] : Space)'
    out.append('theorem lit0 (p q r : ℝ) : (!₂[p, q, r] : Space) 0 = p := rfl')
    out.append('theorem lit1 (p q r : ℝ) : (!₂[p, q, r] : Space) 1 = q := rfl')
    out.append('theorem lit2 (p q r : ℝ) : (!₂[p, q, r] : Space) 2 = r := rfl')
    out.append('')
    nm = [0]
    def eqlemma(s1, s2):
        nm[0] += 1; n = f'r3side{nm[0]}'
        idx = sorted(set(s1 + s2))
        used = sorted(set(k for i in idx for k, _ in R.corners[i]['fq']))
        unf = ', '.join(f'r3F{k}' for k in used)
        out.append(f'theorem {n} {{a D h : ℝ}} (hD : h ^ 2 = D) (hP : r3Pos a D) : {side(*s1)} = {side(*s2)} := by')
        out.append('  obtain ⟨' + ', '.join(f'p{k}' for k in range(len(R.factors))) + '⟩ := hP')
        out.append('  ' + '; '.join(f'have n{k} := p{k}.ne\'' for k in used))
        out.append(f'  show e2 {lit(s1[0])} {lit(s1[1])} = e2 {lit(s2[0])} {lit(s2[1])}')
        out.append('  simp only [e2, lit0, lit1, lit2, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons, WithLp.ofLp_toLp, PiLp.toLp_apply]')
        out.append('  subst hD')
        out.append('  field_simp')
        if unf: out.append(f'  simp only [{unf}]')
        out.append('  ring')
        out.append('')
        return n
    for name, lst, kind in (('r3_rhombs', rh, 'rhomb'), ('r3_kites', ki, 'kite')):
        conj = []; names = []
        for j, c in lst:
            sd = [(c[k], c[(k + 1) % 4]) for k in range(4)]
            if kind == 'rhomb': prs = [(sd[0], sd[1]), (sd[1], sd[2]), (sd[2], sd[3])]
            else:
                C = [tuple(x / R.corners[i]['q'] for x in R.corners[i]['num']) for i in c]
                d = lambda u, v: sp.cancel(sum((C[u][t] - C[v][t]) ** 2 * (Dm if t == 2 else 1) for t in range(3)))
                prs = [(sd[0], sd[1]), (sd[2], sd[3])] if (sp.simplify(d(0, 1) - d(1, 2)) == 0 and sp.simplify(d(2, 3) - d(3, 0)) == 0) else [(sd[1], sd[2]), (sd[3], sd[0])]
            for s1, s2 in prs:
                names.append(eqlemma(s1, s2)); conj.append(f'{side(*s1)} = {side(*s2)}')
        out.append(f'/-- the {"four vertical" if kind == "rhomb" else "two horizontal"} faces are {kind}s, every member of region R3 with `a ≤ 1/4` -/')
        out.append(f'theorem {name} {{a D h : ℝ}} (hD : h ^ 2 = D) (hP : r3Pos a D) :')
        out.append('    ' + ' ∧\n    '.join(conj) + ' :=')
        out.append('  ⟨' + ', '.join(f'{n} hD hP' for n in names) + '⟩')
        out.append('')
    incl = [j for j in R.fac if xyz(j, A)[2] != 0 and NEAR[j][0] != 0]
    out.append('/-- the eight inclined faces: the horizontal part of every normal has the same length, the vertical part is `h · 1` -/')
    out.append('theorem r3_equal_incline (a : ℝ) : ' + ' ∧ '.join(f'(nnX a {j} - a) ^ 2 + (nnY a {j} - (1 / 2 - a)) ^ 2 = (8 * a ^ 2 - 4 * a + 1) / 2 ∧ nnZ {j} ^ 2 = 1' for j in incl) + ' := by')
    out.append('  refine ⟨' + ', '.join('?_' for _ in range(2 * len(incl))) + '⟩ <;> simp [nnX, nnY, nnZ] <;> ring')
    out.append('')
    out.append('end C13R3'); out.append('end GoldbergRevisited')
    open('Gaps36C13Shape14.lean', 'w').write('\n'.join(out) + '\n'); print('shape written', len(rh), len(ki), incl)


if __name__ == '__main__' and sys.argv[1] == 'shape':
    lean_shape()
