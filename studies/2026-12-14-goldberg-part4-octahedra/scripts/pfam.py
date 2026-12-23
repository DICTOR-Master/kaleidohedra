"""Part IV (23 Dec 2026): the symbolic route for parameter families (item 5 of round 2). A generic generator of Lean tiling proofs
whose data are POLYNOMIALS in the parameters: the corners of the piece (in a frame E), the frame motions (rational matrices,
translations polynomial in the parameters) and the lattice. The parameters range over a box (each p with lo < p, and p < hi when
hi is given). Every inequality of the certificate (corner on the right side of a separating plane, far translates beyond a dual
plane, signs of fan tetrahedra, the covolume) is a polynomial in the parameters, and is certified on the box by a Bernstein /
Handelman representation: after p = lo + (hi - lo) s (bounded) or p = lo + s (unbounded), every coefficient in the Bernstein basis
(bounded) or the monomial basis (unbounded) is >= 0; the Lean proof is `nlinarith` given exactly those basis products as hints, so
the inequality is a nonnegative combination of the hints. A certificate that fails stops the generator with the failing
inequality (the obstacle is then named, never skipped). Same Lean pattern as gen_colfam_lean.py (8-I-1, 8-I-2).
With Claude (Anthropic)."""
import sympy as sp, itertools, math, functools
from fractions import Fraction as R

def Q(x): return sp.Rational(R(x).numerator, R(x).denominator) if not isinstance(x, sp.Basic) else x
def X(e): return sp.expand(sp.sympify(e))

class Fam:
    def __init__(s, pre, params, corners, motions, lattice, frame='id', real_mats=None, title='', tag=''):
        """params: list of (name, lo, hi or None); corners: list of 3-tuples of sympy expressions in the parameter symbols;
        motions: list of (M 3x3 rational, t 3 expressions); lattice: 3 vectors (expressions); frame: 'id' or 'hex'"""
        s.pre, s.title, s.tag = pre, title, tag
        s.syms = [sp.Symbol(n) for n, _, _ in params]
        s.box = [(sp.Symbol(n), Q(lo), None if hi is None else Q(hi)) for n, lo, hi in params]
        s.P = [tuple(X(c) for c in v) for v in corners]
        s.mots = [([[Q(x) for x in r] for r in M], [X(x) for x in t]) for M, t in motions]
        s.B = [tuple(X(c) for c in b) for b in lattice]
        s.frame = frame
        # an interior sample point and a second one (numeric filtering only; every claim is certified symbolically)
        def smp(k):
            out = {}
            for (y, lo, hi) in s.box:
                out[y] = (lo + (hi - lo) * sp.Rational(k, 7)) if hi is not None else lo + sp.Rational(k, 3)
            return out
        s.S = [smp(3), smp(2), smp(5)]

    # ---------- certificates ----------
    def envelope(s, vals, sg):
        """a polynomial c with sg*(c - a) >= 0 certified on the box for every a in vals: coefficientwise max (sg = 1) or min
        (sg = -1) in the monomials of the box coordinates s_i (p = lo + s_i, or lo + (hi - lo) s_i with 0 <= s_i <= 1)"""
        sub = {}; back = {}; ss = []
        for i, (y, lo, hi) in enumerate(s.box):
            si = sp.Symbol(f'_s{i}'); ss.append(si)
            sub[y] = lo + (hi - lo) * si if hi is not None else lo + si
            back[si] = (y - lo) / (hi - lo) if hi is not None else y - lo
        polys = [sp.Poly(X(sp.sympify(a).subs(sub)), *ss) for a in vals]
        mons = set(m for g in polys for m, _ in g.terms())
        c = 0
        for m in mons:
            cs = [dict(g.terms()).get(m, 0) for g in polys]
            k = max(cs) if sg == 1 else min(cs)
            t = k
            for si, e in zip(ss, m): t *= si ** e
            c += t
        c = X(sp.sympify(c).subs(back))
        assert all(s.cert(sg * (c - a)) is not None for a in vals), ('envelope not certified', c)
        return c

    def cert(s, f, strict=False):
        """f >= 0 (or > 0) on the box: returns the list of hint monomials [(exps_lo, exps_hi)] with nonzero coefficient, or None"""
        f = X(f)
        if f == 0: return None if strict else []
        sub = {}; ss = []
        for i, (y, lo, hi) in enumerate(s.box):
            si = sp.Symbol(f'_s{i}'); ss.append(si)
            sub[y] = lo + (hi - lo) * si if hi is not None else lo + si
        g = sp.Poly(X(f.subs(sub)), *ss) if ss else None
        if g is None:
            v = sp.Rational(f); return ([] if v > 0 else None) if strict else ([] if v >= 0 else None)
        degs = [g.degree(si) for si in ss]
        coeffs = {}
        for mon, c in g.terms(): coeffs[mon] = c
        # Bernstein for bounded variables: s^j = sum_{k >= j} C(k, j)/C(n, j) B_{n,k}(s)
        items = {tuple([0] * len(ss)): sp.Integer(0)}
        res = {}
        for mon, c in coeffs.items():
            # expand each bounded coordinate into the Bernstein basis of degree degs[i]
            parts = [[]]
            for i, (y, lo, hi) in enumerate(s.box):
                j = mon[i]
                if hi is None:
                    parts = [p + [(j, sp.Integer(1))] for p in parts]
                else:
                    n = degs[i]; new = []
                    for p in parts:
                        for k in range(j, n + 1):
                            new.append(p + [(k, sp.binomial(k, j) / sp.binomial(n, j))])
                    parts = new
            for p in parts:
                key = tuple(k for k, _ in p); w = c
                for _, ww in p: w *= ww
                res[key] = res.get(key, 0) + w
        if any(v < 0 for v in res.values()): return None
        nz = [k for k, v in res.items() if v != 0]
        if strict and not nz: return None
        hints = []
        for key in nz:
            lo_e, hi_e = [], []
            for i, (y, lo, hi) in enumerate(s.box):
                if hi is None: lo_e.append(key[i]); hi_e.append(0)
                else: lo_e.append(key[i]); hi_e.append(degs[i] - key[i])
            hints.append((tuple(lo_e), tuple(hi_e)))
        return hints

    # ---------- printing ----------
    def fr(s, q):
        q = sp.Rational(q)
        if q.q == 1: return f'{q.p}' if q >= 0 else f'({q.p})'
        return f'({q.p}/{q.q})' if q >= 0 else f'(-{-q.p}/{q.q})'
    def lp(s, e):
        e = X(e)
        if not s.syms: return s.fr(e)
        if e.free_symbols - set(s.syms): raise ValueError(e)
        p = sp.Poly(e, *s.syms)
        if p.is_zero: return '0'
        terms = []
        for mon, c in sorted(p.terms(), key=lambda t: (sum(t[0]), t[0])):
            fac = [str(y) for y, k in zip(s.syms, mon) for _ in range(k)]
            if not fac: terms.append(s.fr(c))
            elif c == 1: terms.append(' * '.join(fac))
            else: terms.append(s.fr(c) + ' * ' + ' * '.join(fac))
        if len(terms) == 1: return f'({terms[0]})' if ' * ' in terms[0] else terms[0]
        return '(' + ' + '.join(terms) + ')'
    def vec(s, v): return '!₂[' + ', '.join(s.lp(c) for c in v) + ']'
    def pargs(s): return ' '.join(str(y) for y in s.syms)
    def pbind(s): return ' '.join(f'({y} : ℝ)' for y in s.syms)
    def hyps(s):
        h = []
        for i, (y, lo, hi) in enumerate(s.box):
            h.append(f'(hl{i} : {s.fr(lo)} < {y})')
            if hi is not None: h.append(f'(hu{i} : {y} < {s.fr(hi)})')
        return ' '.join(h)
    def hypn(s):
        h = []
        for i, (y, lo, hi) in enumerate(s.box):
            h.append(f'hl{i}')
            if hi is not None: h.append(f'hu{i}')
        return ' '.join(h)
    def basefacts(s):
        out = []
        for i, (y, lo, hi) in enumerate(s.box):
            out.append(f'  have qa{i} : (0 : ℝ) ≤ {y} - {s.fr(lo)} := by linarith')
            if hi is not None: out.append(f'  have qb{i} : (0 : ℝ) ≤ {s.fr(hi)} - {y} := by linarith')
        return '\n'.join(out)
    def hint_terms(s, hints, extra=None):
        out = set()
        for lo_e, hi_e in hints:
            facs = []
            for i in range(len(s.box)):
                facs += [f'qa{i}'] * lo_e[i] + [f'qb{i}'] * hi_e[i]
            if extra: facs = facs + [extra]
            if len(facs) <= 1: continue
            t = facs[0]
            for f in facs[1:]: t = f'(mul_nonneg {t} {f})'
            out.add(t)
        return sorted(out)
    def nl(s, hints, extra=None):
        hs = s.hint_terms(hints, extra)
        base = [f'qa{i}' for i in range(len(s.box))] + [f'qb{i}' for i, (_, _, hi) in enumerate(s.box) if hi is not None]
        if extra: base.append(extra)
        return 'nlinarith [' + ', '.join(base + hs) + ']'

    def nls(s, hints):
        """nlinarith for a strictly positive polynomial: the nonnegative hints and their strict analogues from the hypotheses"""
        base = s.nl(hints)[:-1]
        sq = lambda i: f'(sub_pos.mpr hl{i})'; st = lambda i: f'(sub_pos.mpr hu{i})'
        strict = set(sq(i) for i in range(len(s.box))) | set(st(i) for i, (_, _, hi) in enumerate(s.box) if hi is not None)
        for lo_e, hi_e in hints:
            facs = []
            for i in range(len(s.box)):
                facs += [sq(i)] * lo_e[i] + [st(i)] * hi_e[i]
            if len(facs) <= 1: continue
            t = facs[0]
            for f in facs[1:]: t = f'(mul_pos {t} {f})'
            strict.add(t)
        return base + ', ' + ', '.join(sorted(strict)) + ']'

    # ---------- geometry ----------
    def act(s, f, v):
        M, t = f; return tuple(X(sum(M[i][l] * v[l] for l in range(3)) + t[i]) for i in range(3))
    @staticmethod
    def cr(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
    @staticmethod
    def dot(a, b): return X(sum(x * y for x, y in zip(a, b)))
    def ev(s, e, k=0): return sp.Rational(X(e).subs(s.S[k]))
    def plane(s, a, b, c):
        """plane through three corners: (N, d) with N polynomial, some coordinate of N a nonzero rational; None if degenerate"""
        u = tuple(X(b[i] - a[i]) for i in range(3)); w = tuple(X(c[i] - a[i]) for i in range(3))
        N = tuple(X(x) for x in s.cr(u, w))
        if all(s.ev(x, 0) == 0 for x in N): return None
        # make one coordinate a constant: divide by a polynomial factor common to all coordinates if it keeps a constant coordinate
        g = sp.gcd_list([x for x in N if x != 0])
        if g != 0 and not g.is_number:
            N2 = tuple(X(sp.cancel(x / g)) for x in N)
            if s.cert(g, strict=True) is not None: N = N2
            elif s.cert(-g, strict=True) is not None: N = tuple(-x for x in N2)
        k = next((i for i in range(3) if N[i].is_number and N[i] != 0), None)
        if k is None:
            # no constant coordinate: a coordinate of constant sign on the box will do (divide by the rational content)
            k = next((i for i in range(3) if s.cert(N[i], strict=True) is not None or s.cert(-N[i], strict=True) is not None), None)
            if k is None: return None
            ct = sp.Poly(sum(N), *s.syms).content() if s.syms else 1
            cs = [sp.Poly(x, *s.syms) for x in N if x != 0]
            g = sp.gcd_list([c.content() for c in cs]) if cs else 1
            N = tuple(X(x / g) for x in N)
            return N, s.dot(N, a)
        cst = [abs(sp.Rational(N[i])) for i in range(3) if N[i].is_number and N[i] != 0]
        sc = min(cst); N = tuple(X(x / sc) for x in N)
        return N, s.dot(N, a)
    def side(s, N, d, pts, sign):
        """certificate that sign * (N . v - d) <= 0 for all pts; returns union of hints or None"""
        hs = []
        for v in pts:
            h = s.cert(-sign * (s.dot(N, v) - d))
            if h is None: return None
            hs += h
        return hs
    def nnz(s, N):
        k = next((i for i in range(3) if N[i].is_number and N[i] != 0), None)
        if k is not None: return f'(ne_zero_of_coord {k} (by simp))'
        for i in range(3):
            h = s.cert(N[i], strict=True)
            if h is not None: return f'(ne_zero_of_coord {i} (by intro hz; simp at hz <;> {s.nls(h)}))'
            h = s.cert(-N[i], strict=True)
            if h is not None: return f'(ne_zero_of_coord {i} (by intro hz; simp at hz <;> {s.nls(h)}))'
        raise AssertionError(('normal with no coordinate of constant sign', N))

    def emit(s):
        pre, NM, NV = s.pre, len(s.mots), len(s.P)
        PA, HY, HN, BF = s.pargs(), s.hyps(), s.hypn(), s.basefacts()
        cells = [[s.act(f, v) for v in s.P] for f in s.mots]
        # volume bookkeeping
        dets = []
        for M, t in s.mots:
            dm = sp.Matrix(M).det(); assert abs(dm) == 1, ('motion not volume preserving', dm)
        Bm = sp.Matrix([list(b) for b in s.B]).T
        detB = X(Bm.det())
        sgnB = 1 if s.cert(detB, strict=True) is not None else (-1 if s.cert(-detB, strict=True) is not None else 0)
        assert sgnB != 0, ('covolume changes sign or vanishes', detB)
        absB = X(sgnB * detB)
        # facets of each cell (planes through three corners with every corner on one side, certified)
        def facets(C):
            out = []
            for a, b, c in itertools.combinations(range(len(C)), 3):
                pl = s.plane(C[a], C[b], C[c])
                if pl is None: continue
                N, d = pl
                for sg in (1, -1):
                    Ns = tuple(X(sg * x) for x in N); ds = X(sg * d)
                    vals = [s.ev(s.dot(Ns, v) - ds, k) for v in C for k in range(3)]
                    if all(x <= 0 for x in vals) and not any((Ns, ds) == o[:2] for o in out):
                        h = s.side(Ns, ds, C, 1)
                        if h is not None: out.append((Ns, ds, h))
            return out
        FAC = [facets(C) for C in cells]
        # dual functionals of the lattice (polynomial vectors: cofactors), with N_j . b_i = 0 for i != j
        cof = []
        for j in range(3):
            o = [s.B[(j + 1) % 3], s.B[(j + 2) % 3]]
            n = tuple(X(x) for x in s.cr(o[0], o[1]))
            if s.ev(s.dot(n, s.B[j])) < 0: n = tuple(-x for x in n)
            g = sp.gcd_list([x for x in n if x != 0])
            if not g.is_number and s.cert(g, strict=True) is not None: n = tuple(X(sp.cancel(x / g)) for x in n)
            k = next((i for i in range(3) if n[i].is_number and n[i] != 0), None)
            assert k is not None, ('dual functional with no constant coordinate', j, n)
            sc = min(abs(sp.Rational(n[i])) for i in range(3) if n[i].is_number and n[i] != 0); n = tuple(X(x / sc) for x in n)
            CF = s.dot(n, s.B[j]); assert s.cert(CF, strict=True) is not None, ('dual value not positive', j, CF)
            for i in range(3):
                if i != j: assert s.dot(n, s.B[i]) == 0
            cof.append((n, CF))
        lat = lambda x: tuple(X(sum(x[r] * s.B[r][i] for r in range(3))) for i in range(3))
        out = []; W = out.append
        Pts, Pc = f'{pre}Pts', f'{pre}Prism'
        RC = 'rcases hv with ' + ' | '.join(['rfl'] * NV)
        W(f'''section {pre}

/-! ## {s.title} -/

/-- the corners (in the frame) -/
def {Pts} {s.pbind()} : Set Space := {{{', '.join(s.vec(v) for v in s.P)}}}

def {Pc} {s.pbind()} : Set Space := convexHull ℝ ({Pts} {PA})

theorem isCompact_{Pc} {s.pbind()} : IsCompact ({Pc} {PA}) := by
  unfold {Pc} {Pts}; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ)

theorem convex_{Pc} {s.pbind()} : Convex ℝ ({Pc} {PA}) := convex_convexHull ℝ _

noncomputable def {pre}B {s.pbind()} : Fin 3 → Space := ![{', '.join(s.vec(b) for b in s.B)}]

theorem latR_{pre}B {s.pbind()} (x : Fin 3 → ℤ) : latR ({pre}B {PA}) x =
    !₂[{', '.join(' + '.join(f'{s.lp(s.B[r][i])} * (x {r} : ℝ)' for r in range(3)) for i in range(3))}] := by
  ext i; fin_cases i <;> simp [latR, {pre}B, Fin.sum_univ_three] <;> ring
''')
        zv = ['z 0', 'z 1', 'z 2']
        def lin(cs, t):
            terms = []
            for c, v in zip(cs, zv):
                if c == 0: continue
                terms.append(v if c == 1 else (f'-{v}' if c == -1 else f'{s.fr(c)} * {v}'))
            if X(t) != 0: terms.append(s.lp(t))
            return ' + '.join(terms) if terms else '0'
        # frame and real isometries
        if s.frame == 'hex':
            E = sp.Matrix([[1, sp.Rational(1, 2), 0], [0, sp.sqrt(3) / 2, 0], [0, 0, 1]]); Ename, Eap = 'hexF', 'hexF_apply'
        else:
            E = sp.eye(3); Ename, Eap = '(LinearEquiv.refl ℝ Space)', 'LinearEquiv.refl_apply'
        Ei = E.inv()
        def lr(e):
            e = sp.nsimplify(sp.simplify(e))
            a = sp.Rational(sp.expand(e).coeff(sp.sqrt(3), 0)); b = sp.Rational(sp.expand(e).coeff(sp.sqrt(3), 1))
            assert sp.simplify(a + b * sp.sqrt(3) - e) == 0
            if b == 0: return s.fr(a)
            bs = '√3' if b == 1 else (f'(-√3)' if b == -1 else f'{s.fr(b)} * √3')
            return f'({bs})' if a == 0 else f'({s.fr(a)} + {bs})'
        def lrp(e):   # polynomial in params with sqrt3 coefficients
            e = sp.expand(e); a = sp.expand(e).coeff(sp.sqrt(3), 0); b = sp.expand(e).coeff(sp.sqrt(3), 1)
            if X(b) == 0: return s.lp(a)
            return f'({s.lp(a)} + √3 * {s.lp(b)})'
        for q, (Mq, tq) in enumerate(s.mots):
            Mi = sp.Matrix(Mq).inv()
            rows = ', '.join('![' + ', '.join(s.fr(x) for x in r) + ']' for r in Mq)
            rowsi = ', '.join('![' + ', '.join(s.fr(Mi[i, j]) for j in range(3)) + ']' for i in range(3))
            terms = [lin(Mq[i], tq[i]) for i in range(3)]
            RMq = sp.simplify(E * sp.Matrix(Mq) * Ei)
            assert sp.simplify(RMq.T * RMq - sp.eye(3)) == sp.zeros(3), ('frame motion is not an isometry in space', q)
            rt = [sp.expand(sum(E[i, l] * tq[l] for l in range(3))) for i in range(3)]
            W(f'''noncomputable def {pre}M{q} : Fin 3 → Fin 3 → ℝ := ![{rows}]

noncomputable def {pre}Mi{q} : Fin 3 → Fin 3 → ℝ := ![{rowsi}]

theorem {pre}M{q}_h1 (z : Space) : matL {pre}M{q} (matL {pre}Mi{q} z) = z := by
  ext i; fin_cases i <;> simp [matL_apply, {pre}M{q}, {pre}Mi{q}] <;> ring

theorem {pre}M{q}_h2 (z : Space) : matL {pre}Mi{q} (matL {pre}M{q} z) = z := by
  ext i; fin_cases i <;> simp [matL_apply, {pre}M{q}, {pre}Mi{q}] <;> ring

noncomputable def {pre}G{q} {s.pbind()} : Space ≃ᵃ[ℝ] Space := affR {pre}M{q} {pre}Mi{q} {pre}M{q}_h1 {pre}M{q}_h2 {s.vec(tq)}

theorem {pre}G{q}_apply {s.pbind()} (z : Space) : {pre}G{q} {PA} z = !₂[{', '.join(terms)}] := by
  ext i; fin_cases i <;> simp [{pre}G{q}, affR_coord, {pre}M{q}] <;> ring

theorem {pre}G{q}_vol {s.pbind()} (S : Set Space) : volume ({pre}G{q} {PA} '' S) = volume S :=
  volume_affR_image _ _ _ _ _ (by simp [{pre}M{q}, rdet] <;> norm_num) S

noncomputable def {pre}RM{q} : Fin 3 → Fin 3 → ℝ := ![{', '.join('![' + ', '.join(lr(RMq[i, j]) for j in range(3)) + ']' for i in range(3))}]

theorem {pre}RM{q}_ortho : OrthoR {pre}RM{q} := by
  have h3 : √3 * √3 = 3 := Real.mul_self_sqrt (by norm_num)
  simp only [OrthoR, {pre}RM{q}, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> first | norm_num | ring1 | linear_combination (1/4 : ℝ) * h3 | linear_combination (-1/4 : ℝ) * h3 | linear_combination (3/4 : ℝ) * h3 | nlinarith [h3]

noncomputable def {pre}R{q} {s.pbind()} : Space ≃ᵃⁱ[ℝ] Space := isoR {pre}RM{q} {pre}RM{q}_ortho !₂[{', '.join(lrp(x) for x in rt)}]
''')
        W(f'noncomputable def {pre}Fam {s.pbind()} : Fin {NM} → Space ≃ᵃ[ℝ] Space := ![' + ', '.join(f'{pre}G{q} {PA}' for q in range(NM)) + ']\n')
        W(f'noncomputable def {pre}RFam {s.pbind()} : Fin {NM} → Space ≃ᵃⁱ[ℝ] Space := ![' + ', '.join(f'{pre}R{q} {PA}' for q in range(NM)) + ']\n')
        W(f"theorem {pre}Fam_vol {s.pbind()} (k : Fin {NM}) (S : Set Space) : volume ({pre}Fam {PA} k '' S) = volume S := by\n  fin_cases k\n  exacts [" + ', '.join(f'{pre}G{q}_vol {PA} S' for q in range(NM)) + ']\n')
        nnear = 0
        for q, q2 in itertools.product(range(NM), repeat=2):
            Ac, Bx0 = cells[q], cells[q2]
            # far bounds: for each dual functional find c (a polynomial) and integers P, Q
            conds = []
            for jj in range(3):
                n, CF = cof[jj]
                aval = [s.dot(n, v) for v in Ac]; bval = [s.dot(n, v) for v in Bx0]
                # upper side: c = n . v* for a corner of A dominating all of A; then the least P with n.w + P CF >= c for all w of B
                best = None
                for vs in aval:
                    if all(s.cert(vs - a) is not None for a in aval):
                        best = vs; break
                if best is None: best = s.envelope(aval, 1)
                Pn = max(math.ceil((s.ev(best, k) - min(s.ev(b, k) for b in bval)) / s.ev(CF, k)) for k in range(3))
                for Pt in range(Pn, Pn + 8):
                    hs = [s.cert(b + Pt * CF - best) for b in bval]
                    if all(h is not None for h in hs): break
                else: raise AssertionError(('far bound (+) not certified', pre, q, q2, jj))
                conds.append((jj, '+', Pt, n, best))
                low = None
                for vs in aval:
                    if all(s.cert(a - vs) is not None for a in aval):
                        low = vs; break
                if low is None: low = s.envelope(aval, -1)
                Qn = min(math.floor((s.ev(low, k) - max(s.ev(b, k) for b in bval)) / s.ev(CF, k)) for k in range(3))
                for Qt in range(Qn, Qn - 8, -1):
                    hs = [s.cert(low - (b + Qt * CF)) for b in bval]
                    if all(h is not None for h in hs): break
                else: raise AssertionError(('far bound (-) not certified', pre, q, q2, jj))
                conds.append((jj, '-', Qt, n, low))
            Pcc = [c[2] for c in conds if c[1] == '+']; Qc = [c[2] for c in conds if c[1] == '-']
            near = []
            for x in itertools.product(*[range(Qc[jj] + 1, Pcc[jj]) for jj in range(3)]):
                if q == q2 and x == (0, 0, 0): continue
                sh = lat(x); Bx = [tuple(X(v[i] + sh[i]) for i in range(3)) for v in Bx0]
                pl = None
                for N, d, hA in FAC[q]:
                    if all(s.ev(s.dot(N, v) - d, k) >= 0 for v in Bx for k in range(3)):
                        hB = s.side(N, d, Bx, -1)
                        if hB is not None: pl = (N, d, hA, hB); break
                if pl is None:
                    for N, d, hB0 in FAC[q2]:
                        d2 = X(d + s.dot(N, sh)); Nn = tuple(-y for y in N)
                        if all(s.ev(s.dot(Nn, v) + d2, k) <= 0 for v in Ac for k in range(3)):
                            hA = s.side(Nn, X(-d2), Ac, 1); hB = s.side(Nn, X(-d2), Bx, -1)
                            if hA is not None and hB is not None: pl = (Nn, X(-d2), hA, hB); break
                assert pl is not None, ('no certified separating face plane', pre, q, q2, x)
                near.append((x, pl))
            nnear += len(near)
            for jn, (x, (N, d, hA, hB)) in enumerate(near):
                W(f'''set_option maxHeartbeats 4000000 in
theorem {pre}Near_{q}_{q2}_{jn} {s.pbind()} {HY} (x : Fin 3 → ℤ) (h0 : x 0 = {x[0]}) (h1 : x 1 = {x[1]}) (h2 : x 2 = {x[2]}) :
    volume ({pre}G{q} {PA} '' {Pc} {PA} ∩ (latR ({pre}B {PA}) x +ᵥ {pre}G{q2} {PA} '' {Pc} {PA})) = 0 := by
{BF}
  have r0 : (x 0 : ℝ) = {s.fr(x[0])} := by exact_mod_cast h0
  have r1 : (x 1 : ℝ) = {s.fr(x[1])} := by exact_mod_cast h1
  have r2 : (x 2 : ℝ) = {s.fr(x[2])} := by exact_mod_cast h2
  simp only [{Pc}, image_hullA, ← convexHull_vadd]
  refine sep_null {s.vec(N)} {s.nnz(N)} {s.lp(d)} ?_ ?_
  · rintro _ ⟨v, hv, rfl⟩
    simp only [{Pts}, mem_insert_iff, mem_singleton_iff] at hv
    {RC} <;> rw [inner3] <;> simp [{pre}G{q}_apply] <;> {s.nl(hA)}
  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
    simp only [{Pts}, mem_insert_iff, mem_singleton_iff] at hv
    {RC} <;> rw [inner3] <;> simp [{pre}G{q2}_apply, latR_{pre}B, vadd_eq_add, r0, r1, r2] <;> {s.nl(hB)}
''')
            hx = ' (hx : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0))' if q == q2 else ''
            cl = []
            for jj, sg, Pt, n, cv in conds: cl.append(f'{Pt} ≤ x {jj}' if sg == '+' else f'x {jj} ≤ {Pt}')
            W(f'''set_option maxHeartbeats 8000000 in
theorem {pre}Null_{q}_{q2} {s.pbind()} {HY} (x : Fin 3 → ℤ){hx} :
    volume ({pre}G{q} {PA} '' {Pc} {PA} ∩ (latR ({pre}B {PA}) x +ᵥ {pre}G{q2} {PA} '' {Pc} {PA})) = 0 := by
{BF}
  by_cases hs : {' ∨ '.join(cl)}
  · simp only [{Pc}, image_hullA, ← convexHull_vadd]
    rcases hs with {' | '.join(['hc'] * 6)}''')
            for jj, sg, Pt, n, cv in conds:
                CF = cof[jj][1]
                if sg == '+':
                    hr = f'have hr : (0 : ℝ) ≤ (x {jj} : ℝ) - {Pt} := by linarith [show ({Pt} : ℝ) ≤ (x {jj} : ℝ) by exact_mod_cast hc]'
                    nv, c0 = n, cv
                    hAs = s.side(nv, c0, Ac, 1)
                    hBs = []
                    for w in Bx0: hBs += s.cert(s.dot(nv, w) + Pt * CF - c0)
                    # the x-part: (x_j - P) * CF >= 0 needs the products of hr with the hints of CF > 0
                    hcf = s.cert(CF)
                else:
                    hr = f'have hr : (0 : ℝ) ≤ {Pt} - (x {jj} : ℝ) := by linarith [show (x {jj} : ℝ) ≤ ({Pt} : ℝ) by exact_mod_cast hc]'
                    nv, c0 = tuple(X(-y) for y in n), X(-cv)
                    hAs = s.side(nv, c0, Ac, 1)
                    hBs = []
                    for w in Bx0: hBs += s.cert(s.dot(n, w) * -1 + (-Pt) * CF - c0)
                    hcf = s.cert(CF)
                assert hAs is not None
                tactB = s.nl(hBs + [tuple([tuple(a), tuple(b)]) for a, b in []])
                extra = s.hint_terms(hcf, 'hr') + ['hr']
                tb = 'nlinarith [' + ', '.join([f'qa{i}' for i in range(len(s.box))] + [f'qb{i}' for i, (_, _, hi) in enumerate(s.box) if hi is not None] + s.hint_terms(hBs) + extra) + ']'
                W(f'''    · {hr}
      refine sep_null {s.vec(nv)} {s.nnz(nv)} {s.lp(c0)} ?_ ?_
      · rintro _ ⟨v, hv, rfl⟩
        simp only [{Pts}, mem_insert_iff, mem_singleton_iff] at hv
        {RC} <;> rw [inner3] <;> simp [{pre}G{q}_apply] <;> {s.nl(hAs)}
      · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
        simp only [{Pts}, mem_insert_iff, mem_singleton_iff] at hv
        {RC} <;> rw [inner3] <;> simp [{pre}G{q2}_apply, latR_{pre}B, vadd_eq_add] <;> {tb}''')
            W('  · push Not at hs')
            W('    obtain ⟨s0, s1, s2, s3, s4, s5⟩ := hs')
            W('    obtain ⟨i0, hi0⟩ : ∃ i0, x 0 = i0 := ⟨_, rfl⟩\n    obtain ⟨i1, hi1⟩ : ∃ i1, x 1 = i1 := ⟨_, rfl⟩\n    obtain ⟨i2, hi2⟩ : ∃ i2, x 2 = i2 := ⟨_, rfl⟩')
            W('    rw [hi0] at s0 s1\n    rw [hi1] at s2 s3\n    rw [hi2] at s4 s5' + ('\n    rw [hi0, hi1, hi2] at hx' if q == q2 else ''))
            alts = ' | '.join([f'exact {pre}Near_{q}_{q2}_{jn} {PA} {HN} x hi0 hi1 hi2' for jn in range(len(near))] + ['omega'])
            W(f'    interval_cases i0 <;> interval_cases i1 <;> interval_cases i2 <;> first | {alts}\n')
        # ---------- volume: fan from corner 0 ----------
        P = s.P
        F0 = []
        for N, d, h in FAC[0]:
            on = [i for i, v in enumerate(P) if X(s.dot(N, v) - d) == 0]
            if len(on) >= 3: F0.append((N, d, on))
        def order(on):
            pts = [tuple(s.ev(c) for c in P[i]) for i in on]
            ce = tuple(sum(p[k] for p in pts) / len(pts) for k in range(3))
            sub = lambda a, b: tuple(x - y for x, y in zip(a, b))
            dt = lambda a, b: sum(x * y for x, y in zip(a, b))
            n = next(self_cr for a, b, c in itertools.combinations(pts, 3) for self_cr in [s.cr(sub(b, a), sub(c, a))] if any(self_cr))
            a0 = sub(pts[0], ce)
            def cmp(i, k):
                a = sub(tuple(s.ev(c) for c in P[i]), ce); b = sub(tuple(s.ev(c) for c in P[k]), ce)
                hh = lambda w: 0 if (dt(s.cr(a0, w), n) > 0 or (dt(s.cr(a0, w), n) == 0 and dt(a0, w) > 0)) else 1
                if hh(a) != hh(b): return hh(a) - hh(b)
                sgn = dt(s.cr(a, b), n); return -1 if sgn > 0 else (1 if sgn < 0 else 0)
            return sorted(on, key=functools.cmp_to_key(cmp))
        def det4(idx):
            p, q_, r, s_ = [P[i] for i in idx]
            sub = lambda a, b: tuple(X(x - y) for x, y in zip(a, b))
            a_, b_, c_ = sub(q_, p), sub(r, q_), sub(s_, r)
            return X(a_[0]*(b_[1]*c_[2]-b_[2]*c_[1]) - a_[1]*(b_[0]*c_[2]-b_[2]*c_[0]) + a_[2]*(b_[0]*c_[1]-b_[1]*c_[0]))
        cand = []
        for a, b, c in itertools.combinations(range(NV), 3):
            pl = s.plane(P[a], P[b], P[c])
            if pl: cand.append(pl)
        def sep(T1, T2):
            for N, d in cand:
                for sg in (1, -1):
                    Ns = tuple(X(sg * x) for x in N); ds = X(sg * d)
                    if all(s.ev(s.dot(Ns, P[i]) - ds, k) <= 0 for i in T1 for k in range(3)) and all(s.ev(s.dot(Ns, P[i]) - ds, k) >= 0 for i in T2 for k in range(3)):
                        h1 = s.side(Ns, ds, [P[i] for i in T1], 1); h2 = s.side(Ns, ds, [P[i] for i in T2], -1)
                        if h1 is not None and h2 is not None: return Ns, ds, h1 + h2
            return None
        fan = None
        for ap in range(NV):
            tets = []
            for N, d, on in F0:
                if ap in on: continue
                poly = order(on)
                for i in range(1, len(poly) - 1): tets.append([ap, poly[0], poly[i], poly[i + 1]])
            dts = [det4(t) for t in tets]; sgn = []; dh = []; ok = True
            for dd in dts:
                hp = s.cert(dd, strict=True); hn = s.cert(-dd, strict=True)
                if hp is None and hn is None: ok = False; break
                sgn.append(1 if hp is not None else -1); dh.append(hp if hp is not None else hn)
            if not ok: continue
            seps = {}
            for jj in range(1, len(tets)):
                for ii in range(jj):
                    r_ = sep(tets[ii], tets[jj])
                    if r_ is None: ok = False; break
                    seps[(ii, jj)] = r_
                if not ok: break
            if ok: fan = (tets, sgn, dh, seps); break
        assert fan is not None, ('no apex gives a certified fan of tetrahedra', pre)
        tets, sgn, dh, seps = fan
        vols = [X(sg * dd / 6) for sg, dd in zip(sgn, [det4(t) for t in tets])]
        VOL = X(sum(vols))
        assert X(NM * VOL - absB) == 0, ('fan volume times motions is not the covolume', pre, VOL, absB)
        names = [f'{pre}T{i}' for i in range(len(tets))]
        W('/-- a fan of tetrahedra from one corner -/')
        for nm, tt in zip(names, tets): W(f'def {nm} {s.pbind()} : Set Space := convexHull ℝ {{{", ".join(s.vec(P[i]) for i in tt)}}}')
        W('')
        cornt = lambda hh: f'''(by
      intro v hv
      simp only [mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with hv | hv | hv | hv <;> subst hv <;> (try simp [inner3]) <;> {s.nl(hh)})'''
        for jj in range(1, len(tets)):
            terms = []
            for ii, tt in enumerate(tets[:jj]):
                N, d, hh = seps[(ii, jj)]; terms.append(f'(sep_null {s.vec(N)} {s.nnz(N)} {s.lp(d)} {cornt(hh)} {cornt(hh)})')
            expr = terms[0]
            for x_ in terms[1:]: expr = f'null_union ({expr})\n    {x_}'
            W(f'set_option maxHeartbeats 4000000 in\ntheorem {pre}N{jj} {s.pbind()} {HY} : volume (({" ∪ ".join(f"{n_} {PA}" for n_ in names[:jj])}) ∩ {names[jj]} {PA}) = 0 := by\n{BF}\n  exact {expr}\n')
        for nm, tt, sg, v, hh in zip(names, tets, sgn, vols, dh):
            p, q_, r, s_ = [s.vec(P[i]) for i in tt]
            W(f'''set_option maxHeartbeats 4000000 in
theorem {nm}_vol {s.pbind()} {HY} : ENNReal.ofReal {s.lp(v)} ≤ volume ({nm} {PA}) := by
{BF}
  apply tet_vol
  rw [{'abs_of_pos' if sg > 0 else 'abs_of_neg'} (show {'(0 : ℝ) < ' if sg > 0 else ''}rdet ({q_} - {p}) ({r} - {q_}) ({s_} - {r}){'' if sg > 0 else ' < 0'} by simp [rdet] <;> {s.nls(hh)})]
  simp [rdet] <;> ring
''')
        n_ = len(names); U = ' ∪ '.join(f'{n_x} {PA}' for n_x in names)
        US = '?_'
        for _ in range(n_ - 1): US = f'union_subset ({US}) ?_'
        chain = f'{names[0]}_vol {PA} {HN}'
        for jj in range(1, n_): chain = f'union_ge (tet_meas _ _ _ _) ({pre}N{jj} {PA} {HN}) ({chain}) ({names[jj]}_vol {PA} {HN})'
        S_ = lambda k: ' + '.join(s.lp(v) for v in vols[:k]); O_ = lambda k: ' + '.join(f'ENNReal.ofReal {s.lp(v)}' for v in vols[:k])
        steps = [f'    have g1 : ENNReal.ofReal ({S_(1)}) ≤ {O_(1)} := le_rfl']
        for k in range(2, n_ + 1):
            steps.append(f'    have g{k} : ENNReal.ofReal ({S_(k)}) ≤ {O_(k)} := hs ({S_(k-1)}) {s.lp(vols[k-1])} ({O_(k-1)}) g{k-1}')
        W(f'''set_option maxHeartbeats 8000000 in
theorem {pre}_volume {s.pbind()} {HY} : ENNReal.ofReal {s.lp(VOL)} ≤ volume ({Pc} {PA}) := by
  have hsub : {U} ⊆ {Pc} {PA} := by
    refine {US} <;>
    · apply convexHull_mono
      intro v hv
      simp only [mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with hv | hv | hv | hv <;> subst hv <;> simp [{Pts}]
  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=
    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)
  have hsum : ENNReal.ofReal {s.lp(VOL)} ≤ {O_(n_)} := by
    have e : ({s.lp(VOL)} : ℝ) = {S_(n_)} := by ring
''' + '\n'.join(steps) + f'''
    exact (congrArg ENNReal.ofReal e).trans_le g{n_}
  refine hsum.trans (le_trans ?_ (measure_mono hsub))
  exact {chain}
''')
        cases = []
        for q, q2 in itertools.product(range(NM), repeat=2):
            if q == q2: cases.append(f'    · exact {pre}Null_{q}_{q2} {PA} {HN} x (fun ⟨a, b, c⟩ => hkx ⟨rfl, funext fun r => by fin_cases r <;> simp [a, b, c]⟩)')
            else: cases.append(f'    · exact {pre}Null_{q}_{q2} {PA} {HN} x')
        conj_simp = ', '.join([f'{pre}RFam', f'{pre}Fam'] + [f'{pre}R{q}' for q in range(NM)] + [f'{pre}RM{q}' for q in range(NM)] + [f'{pre}G{q}_apply' for q in range(NM)])
        hdet = s.cert(absB, strict=True); hvol = s.cert(VOL)
        nestV = s.lp(VOL)
        for _ in range(NM - 1): nestV = f'{s.lp(VOL)} + ({nestV})'
        chainV = '\n'.join(['    refine ENNReal.ofReal_add_le.trans (add_le_add hv ?_)'] * (NM - 1) + ['    exact hv'])
        W(f'''/-- **the tiling for every parameter of the box** -/
theorem {pre}_isTiling {s.pbind()} {HY} : IsTiling ({Ename} '' {Pc} {PA}) (fun ix : Fin {NM} × (Fin 3 → ℤ) =>
    ({pre}RFam {PA} ix.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (fun i => {Ename} ({pre}B {PA} i)) ix.2))) := by
{BF}
  have hdet : rdet ({pre}B {PA} 0) ({pre}B {PA} 1) ({pre}B {PA} 2) = {s.lp(detB)} := by simp [{pre}B, rdet] <;> ring
  have hpos : (0 : ℝ) < {s.lp(absB)} := by {s.nls(hdet)}
  have hV : (0 : ℝ) ≤ {s.lp(VOL)} := by {s.nl(hvol)}
  refine tiling_of_frame {Ename} (by rw [hdet]; intro h0; nlinarith) (isCompact_{Pc} {PA}) (convex_{Pc} {PA}) ({pre}Fam {PA}) ({pre}RFam {PA}) ?_ ?_ ?_
  · have h3' : √3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
    intro k z
    fin_cases k <;> (ext i; fin_cases i <;> simp [isoR_coord, {Eap}, {conj_simp}] <;> ring_nf <;> (try simp only [h3']) <;> (try ring))
  · intro k k' x hkx
    fin_cases k <;> fin_cases k'
''' + '\n'.join(cases) + f'''
  · rw [hdet, {'abs_of_pos' if sgnB > 0 else 'abs_of_neg'} (by nlinarith)]
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, {pre}Fam_vol, add_zero]
    have hv := {pre}_volume {PA} {HN}
    have e : {'' if sgnB > 0 else '-'}({s.lp(detB)}) = {nestV} := by ring
    rw [e]
{chainV}

theorem {pre}_fillsSpace' {s.pbind()} {HY} : FillsSpace ({Ename} '' {Pc} {PA}) := ⟨_, _, {pre}_isTiling {PA} {HN}⟩

end {pre}
''')
        print(s.title, 'motions', NM, 'near pairs', nnear, 'fan tetrahedra', len(tets), 'volume', VOL, 'covolume', absB, flush=True)
        return '\n'.join(out)
