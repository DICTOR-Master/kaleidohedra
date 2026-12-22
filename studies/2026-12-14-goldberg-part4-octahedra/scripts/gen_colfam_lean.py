"""Part IV (23 Dec 2026): generate GoldbergRevisited/P4ColFamily.lean: 8-I-1 and 8-I-2 fill space for EVERY tilt t of Goldberg's Fig. 1
below the critical one (rise d = 2; other rises are images under (x, y, z) -> (x, y, c z), which commutes with the screw up to
conjugation). The symbolic route: in the triangular frame the corners have fixed horizontal positions and heights linear in t, so
every quantity of the tiling certificate is linear in t: face normals through three corners (horizontal parts linear, vertical part
fixed), the values n . v - c, the dual-plane bounds of far translates, and the volumes of the fan tetrahedra (a determinant with one
column of heights). A linear inequality that holds at both ends of the interval holds on it, so the certificate (the same near pairs,
the same separating planes, the same fan) is chosen and checked exactly at the two ends, and the Lean proofs close every inequality
by linarith from 0 <= t and t < t*. With Claude (Anthropic)."""
import itertools, math, sys, functools
from fractions import Fraction as R
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
def cr(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
# a linear form a + b t is a pair (a, b); a point is a triple of pairs
def L(a, b=0): return (R(a), R(b))
def ev(p, t): return tuple(x[0] + x[1] * t for x in p)
def fr(q):
    q = R(q)
    if q.denominator == 1: return f'{q.numerator}' if q >= 0 else f'({q.numerator})'
    return f'({q.numerator}/{q.denominator})' if q >= 0 else f'(-{-q.numerator}/{q.denominator})'
def fl(x):   # a + b t
    a, b = x
    if b == 0: return fr(a)
    bt = 't' if b == 1 else f'{fr(b)} * t'
    return (bt if b == 1 else f'({bt})') if a == 0 else f'({fr(a)} + {bt})'
vecL = lambda p: '!₂[' + ', '.join(fl(x) for x in p) + ']'
vec = lambda v: '!₂[' + ', '.join(fr(x) for x in v) + ']'
ENDS = None
R60 = [[0, -1], [1, 1]]; R60i = [[1, 1], [-1, 0]]
m2 = lambda A, B: [[sum(A[i][l] * B[l][j] for l in range(2)) for j in range(2)] for i in range(2)]
ap2 = lambda A, p: (A[0][0] * p[0] + A[0][1] * p[1], A[1][0] * p[0] + A[1][1] * p[1])
def pw(A, n):
    M = [[1, 0], [0, 1]]
    for _ in range(n): M = m2(M, A)
    return M
HEX = [(1, 0), (0, 1), (-1, 1), (-1, 0), (0, -1), (1, -1)]
phi0 = lambda p: R(p[0]) + R(p[1]) / 2
def phik(p, k): return phi0(ap2(pw(R60i, k), p))
DD = R(2)
def actL(f, p):   # motion with matrix M (rational) and translation tr on a linear point
    M, tr = f
    return tuple((sum(M[i][l] * p[l][0] for l in range(3)) + tr[i], sum(M[i][l] * p[l][1] for l in range(3))) for i in range(3))
def plane3(a, b, c):
    """plane through three linear points: normal and offset as linear forms (normal z part constant), or None if degenerate"""
    n0 = cr(sub(ev(b, 0), ev(a, 0)), sub(ev(c, 0), ev(a, 0))); n1 = cr(sub(ev(b, 1), ev(a, 1)), sub(ev(c, 1), ev(a, 1)))
    nh = cr(sub(ev(b, R(1, 2)), ev(a, R(1, 2))), sub(ev(c, R(1, 2)), ev(a, R(1, 2))))
    if n0[2] != 0:
        assert n0[2] == n1[2]
        # normal (a0 + a1 t, b0 + b1 t, 1) after scaling: horizontal parts linear (checked at t = 1/2)
        s = n0[2]; N = tuple((n0[i] / s, (n1[i] - n0[i]) / s) for i in range(2)) + ((R(1), R(0)),)
        assert all(nh[i] / s == N[i][0] + N[i][1] / 2 for i in range(3))
    else:
        if not any(n0) and not any(n1): return None
        u = n0 if any(n0) else n1
        assert cr(u, n1) == (0, 0, 0) and cr(u, n0) == (0, 0, 0) and u[2] == 0
        g = max(abs(x) for x in u); N = tuple((R(x) / g, R(0)) for x in u)
    # offset: N . a, linear? N(t) . a(t) has a t^2 term only through the horizontal part of N times the horizontal part of a,
    # which is fixed, so it is linear
    off = lambda t: dot(ev(N, t), ev(a, t))
    o0, o1, oh = off(0), off(1), off(R(1, 2))
    assert oh == (o0 + o1) / 2
    return N, (o0, o1 - o0)
def val(N, d, p, t): return dot(ev(N, t), ev(p, t)) - (d[0] + d[1] * t)
def emitfam(pre, j, gold):
    P = [(L(c[0]), L(c[1]), L(0, phik(c, 0))) for c in HEX] + [(L(c[0]), L(c[1]), L(j * DD, phik(c, j))) for c in HEX]
    tstar = min(j * DD / (phik(c, 0) - phik(c, j)) for c in HEX if phik(c, 0) - phik(c, j) > 0)
    T0, T1 = R(0), tstar
    ENDS = (T0, T1)
    for t in ENDS[:1]: assert all(ev(P[i + 6], t)[2] > ev(P[i], t)[2] for i in range(6))
    mots = [([[R(x) for x in r] + [R(0)] for r in pw(R60, j * m)] + [[R(0), R(0), R(1)]], [R(0), R(0), j * m * DD]) for m in range(6 // j)]
    B = [(R(2), R(-1), R(0)), (R(1), R(1), R(0)), (R(0), R(0), 6 * DD)]
    NM = len(mots); VOL = 3 * j * DD; detB = 18 * DD; assert detB == NM * VOL
    cells = [[actL(f, v) for v in P] for f in mots]
    # face planes of each cell: planes through three corners with all corners on one side at both ends (closed interval)
    def facets(C):
        out = []
        for a, b, c in itertools.combinations(C, 3):
            pl = plane3(a, b, c)
            if pl is None: continue
            N, d = pl
            for sg in (1, -1):
                Ns = tuple((sg * x[0], sg * x[1]) for x in N); ds = (sg * d[0], sg * d[1])
                if all(val(Ns, ds, v, t) <= 0 for v in C for t in ENDS) and (Ns, ds) not in out: out.append((Ns, ds))
        return out
    FAC = [facets(C) for C in cells]
    # dual functionals of the lattice
    Bc = [[B[r][i] for r in range(3)] for i in range(3)]
    Dt = (Bc[0][0]*(Bc[1][1]*Bc[2][2]-Bc[1][2]*Bc[2][1]) - Bc[0][1]*(Bc[1][0]*Bc[2][2]-Bc[1][2]*Bc[2][0]) + Bc[0][2]*(Bc[1][0]*Bc[2][1]-Bc[1][1]*Bc[2][0]))
    cof = [[(Bc[(i+1)%3][(k+1)%3]*Bc[(i+2)%3][(k+2)%3] - Bc[(i+1)%3][(k+2)%3]*Bc[(i+2)%3][(k+1)%3]) for k in range(3)] for i in range(3)]
    Binv = [[cof[k][i] / Dt for k in range(3)] for i in range(3)]
    MF, CF = [], []
    for jj in range(3):
        n = Binv[jj]; Lc = math.lcm(*[R(x).denominator for x in n]); n = [R(x) * Lc for x in n]
        gd = math.gcd(*[int(x) for x in n]); MF.append(tuple(int(x / gd) for x in n))
        CF.append(dot(MF[jj], B[jj]))
        for i in range(3): assert dot(MF[jj], B[i]) == (CF[jj] if i == jj else 0) and CF[jj] > 0
    lat = lambda x: tuple(sum(x[r] * B[r][i] for r in range(3)) for i in range(3))
    hi = lambda C, mm: max(dot(mm, ev(v, t)) for v in C for t in ENDS); lo = lambda C, mm: min(dot(mm, ev(v, t)) for v in C for t in ENDS)
    out = []; W = out.append
    Pts, Pc = f'{pre}Pts', f'{pre}Prism'
    NV = len(P); RC = 'rcases hv with ' + ' | '.join(['rfl'] * NV)
    W(f'''section {pre}

/-! ## {gold} for every tilt `0 ≤ t < {fr(tstar)}` (rise 2), in the triangular frame -/

/-- the corners (in the triangular frame) -/
def {Pts} (t : ℝ) : Set Space := {{{', '.join(vecL(v) for v in P)}}}

def {Pc} (t : ℝ) : Set Space := convexHull ℝ ({Pts} t)

theorem isCompact_{Pc} (t : ℝ) : IsCompact ({Pc} t) := by
  unfold {Pc} {Pts}; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ)

theorem convex_{Pc} (t : ℝ) : Convex ℝ ({Pc} t) := convex_convexHull ℝ _

noncomputable def {pre}B : Fin 3 → Space := ![{', '.join(vec(b) for b in B)}]

theorem latR_{pre}B (x : Fin 3 → ℤ) : latR {pre}B x =
    !₂[2 * (x 0 : ℝ) + (x 1 : ℝ), -(x 0 : ℝ) + (x 1 : ℝ), {fr(6 * DD)} * (x 2 : ℝ)] := by
  ext i; fin_cases i <;> simp [latR, {pre}B, Fin.sum_univ_three] <;> ring
''')
    zv = ['z 0', 'z 1', 'z 2']
    def lin(cs):
        terms = []
        for c, v in zip(cs, zv):
            if c == 0: continue
            terms.append((('' if c == 1 else ('-' if c == -1 else fr(c) + ' * ')) + v) if c > 0 or c == -1 else f'{fr(c)} * {v}')
        return ' + '.join(terms) if terms else '0'
    for q, (Mq, tq) in enumerate(mots):
        rows = ', '.join('![' + ', '.join(fr(x) for x in r) + ']' for r in Mq)
        Mi = [[R(x) for x in r] + [R(0)] for r in pw(R60i, j * q)] + [[R(0), R(0), R(1)]]
        rowsi = ', '.join('![' + ', '.join(fr(x) for x in r) + ']' for r in Mi)
        terms = [lin(Mq[i]) + ((' + ' + fr(tq[i])) if tq[i] != 0 else '') for i in range(3)]
        # the real isometry: the frame turn by 60 j q degrees is the turn by that angle in space
        ang = (60 * j * q) % 360
        c_, s_, ms_ = {0: ('1', '0', '0'), 60: ('(1/2)', '(√3/2)', '(-√3/2)'), 120: ('(-1/2)', '(√3/2)', '(-√3/2)'), 180: ('(-1)', '0', '0'),
                       240: ('(-1/2)', '(-√3/2)', '(√3/2)'), 300: ('(1/2)', '(-√3/2)', '(√3/2)')}[ang]
        W(f'''noncomputable def {pre}M{q} : Fin 3 → Fin 3 → ℝ := ![{rows}]

noncomputable def {pre}Mi{q} : Fin 3 → Fin 3 → ℝ := ![{rowsi}]

theorem {pre}M{q}_h1 (z : Space) : matL {pre}M{q} (matL {pre}Mi{q} z) = z := by
  ext i; fin_cases i <;> simp [matL_apply, {pre}M{q}, {pre}Mi{q}] <;> ring

theorem {pre}M{q}_h2 (z : Space) : matL {pre}Mi{q} (matL {pre}M{q} z) = z := by
  ext i; fin_cases i <;> simp [matL_apply, {pre}M{q}, {pre}Mi{q}] <;> ring

noncomputable def {pre}G{q} : Space ≃ᵃ[ℝ] Space := affR {pre}M{q} {pre}Mi{q} {pre}M{q}_h1 {pre}M{q}_h2 {vec(tq)}

theorem {pre}G{q}_apply (z : Space) : {pre}G{q} z = !₂[{', '.join(terms)}] := by
  ext i; fin_cases i <;> simp [{pre}G{q}, affR_coord, {pre}M{q}] <;> ring

theorem {pre}G{q}_vol (S : Set Space) : volume ({pre}G{q} '' S) = volume S :=
  volume_affR_image _ _ _ _ _ (by simp [{pre}M{q}, rdet] <;> norm_num) S

noncomputable def {pre}RM{q} : Fin 3 → Fin 3 → ℝ := ![![{c_}, {ms_}, 0], ![{s_}, {c_}, 0], ![0, 0, 1]]

theorem {pre}RM{q}_ortho : OrthoR {pre}RM{q} := by
  have h3 : √3 * √3 = 3 := Real.mul_self_sqrt (by norm_num)
  simp only [OrthoR, {pre}RM{q}, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> first | ring1 | linear_combination (1/4 : ℝ) * h3 | linear_combination (-1/4 : ℝ) * h3 | linear_combination (3/4 : ℝ) * h3 | nlinarith [h3]

noncomputable def {pre}R{q} : Space ≃ᵃⁱ[ℝ] Space := isoR {pre}RM{q} {pre}RM{q}_ortho {vec(tq)}
''')
    W(f'noncomputable def {pre}Fam : Fin {NM} → Space ≃ᵃ[ℝ] Space := ![' + ', '.join(f'{pre}G{q}' for q in range(NM)) + ']\n')
    W(f'noncomputable def {pre}RFam : Fin {NM} → Space ≃ᵃⁱ[ℝ] Space := ![' + ', '.join(f'{pre}R{q}' for q in range(NM)) + ']\n')
    for q, (Mq, tq) in enumerate(mots):
        W(f'noncomputable def {pre}Rc{q} (c : ℝ) : Space ≃ᵃⁱ[ℝ] Space := isoR {pre}RM{q} {pre}RM{q}_ortho !₂[0, 0, c * {fr(tq[2])}]\n')
    W(f'noncomputable def {pre}RcFam (c : ℝ) : Fin {NM} → Space ≃ᵃⁱ[ℝ] Space := ![' + ', '.join(f'{pre}Rc{q} c' for q in range(NM)) + ']\n')
    W(f'''/-- the frame map followed by the vertical stretch by `c`: rise `2 c`, tilt `c t` -/
noncomputable def {pre}E (c : ℝ) (hc : c ≠ 0) : Space ≃ₗ[ℝ] Space :=
  (diagE ![1, 1, c] (by intro i; fin_cases i <;> simp [hc])).toLinearEquiv.trans hexF

theorem {pre}E_apply (c : ℝ) (hc : c ≠ 0) (z : Space) : {pre}E c hc z = !₂[z 0 + z 1 / 2, √3 / 2 * z 1, c * z 2] := by
  ext i; fin_cases i <;> simp [{pre}E, diagE_apply, hexF_apply, diagL_apply]
''')
    W(f"theorem {pre}Fam_vol (k : Fin {NM}) (S : Set Space) : volume ({pre}Fam k '' S) = volume S := by\n  fin_cases k\n  exacts [" + ', '.join(f'{pre}G{q}_vol S' for q in range(NM)) + ']\n')
    nnz = lambda N: f'(ne_zero_of_coord {next(k for k in range(3) if N[k] != (0, 0) and N[k][1] == 0)} (by simp))'
    hyp = f'(t : ℝ) (ht0 : 0 ≤ t) (ht1 : t < {fr(tstar)})'
    nnear = 0
    for q, q2 in itertools.product(range(NM), repeat=2):
        Ac, Bx0 = cells[q], cells[q2]
        Pcc = [math.ceil((hi(Ac, MF[jj]) - lo(Bx0, MF[jj])) / CF[jj]) for jj in range(3)]
        Qc = [math.floor((lo(Ac, MF[jj]) - hi(Bx0, MF[jj])) / CF[jj]) for jj in range(3)]
        near = []
        for x in itertools.product(*[range(Qc[jj] + 1, Pcc[jj]) for jj in range(3)]):
            if q == q2 and x == (0, 0, 0): continue
            sh = lat(x); Bx = [tuple((v[i][0] + sh[i], v[i][1]) for i in range(3)) for v in Bx0]
            pl = next(((N, d) for N, d in FAC[q] if all(val(N, d, v, t) >= 0 for v in Bx for t in ENDS)), None)
            if pl is None:
                for N, d in FAC[q2]:
                    d2 = (d[0] + dot(ev(N, 0), sh), d[1] + dot(ev(N, 1), sh) - dot(ev(N, 0), sh))
                    # N(t) . sh is linear (sh fixed)
                    if all(val(N, d2, v, t) <= 0 for v in Ac for t in ENDS):
                        pl = (tuple((-a, -b) for a, b in N), (-d2[0], -d2[1])); break
            assert pl is not None, ('no face plane uniform in t', pre, q, q2, x)
            near.append((x, pl))
        nnear += len(near)
        for jn, (x, (N, d)) in enumerate(near):
            W(f'''set_option maxHeartbeats 4000000 in
theorem {pre}Near_{q}_{q2}_{jn} {hyp} (x : Fin 3 → ℤ) (h0 : x 0 = {x[0]}) (h1 : x 1 = {x[1]}) (h2 : x 2 = {x[2]}) :
    volume ({pre}G{q} '' {Pc} t ∩ (latR {pre}B x +ᵥ {pre}G{q2} '' {Pc} t)) = 0 := by
  have r0 : (x 0 : ℝ) = {fr(x[0])} := by exact_mod_cast h0
  have r1 : (x 1 : ℝ) = {fr(x[1])} := by exact_mod_cast h1
  have r2 : (x 2 : ℝ) = {fr(x[2])} := by exact_mod_cast h2
  simp only [{Pc}, image_hullA, ← convexHull_vadd]
  refine sep_null {vecL(N)} {nnz(N)} {fl(d)} ?_ ?_
  · rintro _ ⟨v, hv, rfl⟩
    simp only [{Pts}, mem_insert_iff, mem_singleton_iff] at hv
    {RC} <;> rw [inner3] <;> simp [{pre}G{q}_apply] <;> nlinarith
  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
    simp only [{Pts}, mem_insert_iff, mem_singleton_iff] at hv
    {RC} <;> rw [inner3] <;> simp [{pre}G{q2}_apply, latR_{pre}B, vadd_eq_add, r0, r1, r2] <;> nlinarith
''')
        conds = []
        for jj in range(3):
            conds.append((jj, '+', f'{Pcc[jj]} ≤ x {jj}')); conds.append((jj, '-', f'x {jj} ≤ {Qc[jj]}'))
        hx = ' (hx : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0))' if q == q2 else ''
        W(f'''set_option maxHeartbeats 4000000 in
theorem {pre}Null_{q}_{q2} {hyp} (x : Fin 3 → ℤ){hx} :
    volume ({pre}G{q} '' {Pc} t ∩ (latR {pre}B x +ᵥ {pre}G{q2} '' {Pc} t)) = 0 := by
  by_cases hs : {' ∨ '.join(cd for _, _, cd in conds)}
  · simp only [{Pc}, image_hullA, ← convexHull_vadd]
    rcases hs with {' | '.join(['hc'] * 6)}''')
        for jj, sg, cnd in conds:
            mm = MF[jj]
            if sg == '+':
                nv, cv = mm, hi(Ac, mm); hr = f'have hr : ({Pcc[jj]} : ℝ) ≤ (x {jj} : ℝ) := by exact_mod_cast hc'
            else:
                nv, cv = tuple(-c for c in mm), -lo(Ac, mm); hr = f'have hr : (x {jj} : ℝ) ≤ ({Qc[jj]} : ℝ) := by exact_mod_cast hc'
            W(f'''    · {hr}
      refine sep_null {vec(nv)} {'(ne_zero_of_coord ' + str(next(k for k in range(3) if nv[k] != 0)) + ' (by simp))'} {fr(cv)} ?_ ?_
      · rintro _ ⟨v, hv, rfl⟩
        simp only [{Pts}, mem_insert_iff, mem_singleton_iff] at hv
        {RC} <;> rw [inner3] <;> simp [{pre}G{q}_apply] <;> nlinarith
      · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
        simp only [{Pts}, mem_insert_iff, mem_singleton_iff] at hv
        {RC} <;> rw [inner3] <;> simp [{pre}G{q2}_apply, latR_{pre}B, vadd_eq_add] <;> nlinarith''')
        W('  · push Not at hs')
        W('    obtain ⟨s0, s1, s2, s3, s4, s5⟩ := hs')
        W('    obtain ⟨p, hp⟩ : ∃ p, x 0 = p := ⟨_, rfl⟩\n    obtain ⟨q, hq⟩ : ∃ q, x 1 = q := ⟨_, rfl⟩\n    obtain ⟨r, hr⟩ : ∃ r, x 2 = r := ⟨_, rfl⟩')
        W('    rw [hp] at s0 s1\n    rw [hq] at s2 s3\n    rw [hr] at s4 s5' + ('\n    rw [hp, hq, hr] at hx' if q == q2 else ''))
        alts = ' | '.join([f'exact {pre}Near_{q}_{q2}_{jn} t ht0 ht1 x hp hq hr' for jn in range(len(near))] + ['omega'])
        W(f'    interval_cases p <;> interval_cases q <;> interval_cases r <;> first | {alts}\n')
    # the volume: a fan from corner 0 over the faces not containing it, each face triangulated from its first corner
    F0 = []
    for N, d in FAC[0]:
        on = [i for i, v in enumerate(P) if all(val(N, d, v, t) == 0 for t in ENDS)]
        if len(on) >= 3: F0.append((N, d, on))
    v0 = 0
    def order(on):
        # order the corners of a face cyclically (at t = 0; the order of a convex face does not change on the interval)
        pts = [ev(P[i], R(0)) for i in on]; ce = tuple(sum(p[k] for p in pts) / len(pts) for k in range(3))
        n = next(cr(sub(b, a), sub(c, a)) for a, b, c in itertools.combinations(pts, 3) if any(cr(sub(b, a), sub(c, a))))
        a0 = sub(pts[0], ce)
        def key(i):
            a = sub(ev(P[i], R(0)), ce); s = dot(cr(a0, a), n); cth = dot(a0, a)
            return (0 if (s > 0 or (s == 0 and cth > 0)) else 1, -cth / (dot(a, a) ** 0.5 if False else 1) if False else 0)
        def cmp(i, k):
            a = sub(ev(P[i], R(0)), ce); b = sub(ev(P[k], R(0)), ce)
            h = lambda w: 0 if (dot(cr(a0, w), n) > 0 or (dot(cr(a0, w), n) == 0 and dot(a0, w) > 0)) else 1
            if h(a) != h(b): return h(a) - h(b)
            s = dot(cr(a, b), n); return -1 if s > 0 else (1 if s < 0 else 0)
        return sorted(on, key=functools.cmp_to_key(cmp))
    tets = []
    for N, d, on in F0:
        if v0 in on: continue
        poly = order(on)
        for i in range(1, len(poly) - 1): tets.append([v0, poly[0], poly[i], poly[i + 1]])
    def det4L(idx):
        p, q_, r, s_ = [P[i] for i in idx]
        f = lambda t: (lambda a_, b_, c_: a_[0]*(b_[1]*c_[2]-b_[2]*c_[1]) - a_[1]*(b_[0]*c_[2]-b_[2]*c_[0]) + a_[2]*(b_[0]*c_[1]-b_[1]*c_[0]))(
            sub(ev(q_, t), ev(p, t)), sub(ev(r, t), ev(q_, t)), sub(ev(s_, t), ev(r, t)))
        a0, a1, ah = f(R(0)), f(R(1)), f(R(1, 2)); assert ah == (a0 + a1) / 2
        return (a0, a1 - a0)
    dets = [det4L(tt) for tt in tets]
    sgn = []
    for dd in dets:
        e0, e1 = dd[0], dd[0] + dd[1] * tstar
        assert (e0 > 0 and e1 >= 0) or (e0 < 0 and e1 <= 0), ('fan tetrahedron changes sign or vanishes at t = 0', pre, dd)
        sgn.append(1 if e0 > 0 else -1)
    vols = [(sg * dd[0] / 6, sg * dd[1] / 6) for sg, dd in zip(sgn, dets)]
    assert sum(v[0] for v in vols) == VOL and sum(v[1] for v in vols) == 0, (pre, 'fan volume')
    cand = []
    for a, b, c in itertools.combinations(range(NV), 3):
        pl = plane3(P[a], P[b], P[c])
        if pl: cand.append(pl)
    def sep(T1, T2):
        for N, d in cand:
            for sg in (1, -1):
                Ns = tuple((sg * x[0], sg * x[1]) for x in N); ds = (sg * d[0], sg * d[1])
                if all(val(Ns, ds, P[i], t) <= 0 for i in T1 for t in ENDS) and all(val(Ns, ds, P[i], t) >= 0 for i in T2 for t in ENDS):
                    return Ns, ds
        raise Exception(('no plane uniform in t between fan tetrahedra', pre))
    names = [f'{pre}T{i}' for i in range(len(tets))]
    W('/-- a fan of tetrahedra from corner 0 -/')
    for nm, tt in zip(names, tets): W(f'def {nm} (t : ℝ) : Set Space := convexHull ℝ {{{", ".join(vecL(P[i]) for i in tt)}}}')
    W('')
    for jj in range(1, len(tets)):
        terms = []
        for tt in tets[:jj]:
            N, d = sep(tt, tets[jj]); terms.append(f'(sep_null {vecL(N)} {nnz(N)} {fl(d)} (by corners) (by corners))')
        expr = terms[0]
        for x_ in terms[1:]: expr = f'null_union ({expr})\n    {x_}'
        W(f'theorem {pre}N{jj} {hyp} : volume (({" ∪ ".join(n_ + " t" for n_ in names[:jj])}) ∩ {names[jj]} t) = 0 :=\n  {expr}\n')
    for nm, tt, sg, v in zip(names, tets, sgn, vols):
        p, q_, r, s_ = [vecL(P[i]) for i in tt]
        W(f'''theorem {nm}_vol {hyp} : ENNReal.ofReal {fl(v)} ≤ volume ({nm} t) := by
  apply tet_vol
  rw [{'abs_of_pos' if sg > 0 else 'abs_of_neg'} (show {'(0 : ℝ) < ' if sg > 0 else ''}rdet ({q_} - {p}) ({r} - {q_}) ({s_} - {r}){'' if sg > 0 else ' < 0'} by simp [rdet] <;> nlinarith)]
  simp [rdet] <;> ring
''')
    n_ = len(names); U = ' ∪ '.join(n_x + ' t' for n_x in names)
    US = '?_'
    for _ in range(n_ - 1): US = f'union_subset ({US}) ?_'
    chain = f'{names[0]}_vol t ht0 ht1'
    for jj in range(1, n_): chain = f'union_ge (tet_meas _ _ _ _) ({pre}N{jj} t ht0 ht1) ({chain}) ({names[jj]}_vol t ht0 ht1)'
    S_ = lambda k: ' + '.join(fl(v) for v in vols[:k]); O_ = lambda k: ' + '.join(f'ENNReal.ofReal {fl(v)}' for v in vols[:k])
    steps = [f'    have g1 : ENNReal.ofReal ({S_(1)}) ≤ {O_(1)} := le_rfl']
    for k in range(2, n_ + 1):
        steps.append(f'    have g{k} : ENNReal.ofReal ({S_(k)}) ≤ {O_(k)} := hs ({S_(k-1)}) {fl(vols[k-1])} ({O_(k-1)}) g{k-1}')
    W(f'''set_option maxHeartbeats 8000000 in
theorem {pre}_volume {hyp} : ENNReal.ofReal {fr(VOL)} ≤ volume ({Pc} t) := by
  have hsub : {U} ⊆ {Pc} t := by
    refine {US} <;>
    · apply convexHull_mono
      intro v hv
      simp only [mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with hv | hv | hv | hv <;> subst hv <;> simp [{Pts}]
  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=
    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)
  have hsum : ENNReal.ofReal {fr(VOL)} ≤ {O_(n_)} := by
    have e : ({fr(VOL)} : ℝ) = {S_(n_)} := by ring
''' + '\n'.join(steps) + f'''
    exact (congrArg ENNReal.ofReal e).trans_le g{n_}
  refine hsum.trans (le_trans ?_ (measure_mono hsub))
  exact {chain}
''')
    nested = '0'
    for _ in range(NM): nested = f'(ENNReal.ofReal {fr(VOL)} + {nested})'
    rws = ', '.join(['← ENNReal.ofReal_add (by norm_num) (by norm_num)'] * (NM - 1))
    cases = []
    for q, q2 in itertools.product(range(NM), repeat=2):
        if q == q2: cases.append(f'    · exact {pre}Null_{q}_{q2} t ht0 ht1 x (fun ⟨a, b, c⟩ => hkx ⟨rfl, funext fun r => by fin_cases r <;> simp [a, b, c]⟩)')
        else: cases.append(f'    · exact {pre}Null_{q}_{q2} t ht0 ht1 x')
    conj_simp = ', '.join([f'{pre}RcFam', f'{pre}Fam'] + [f'{pre}Rc{q}' for q in range(NM)] + [f'{pre}RM{q}' for q in range(NM)] + [f'{pre}G{q}_apply' for q in range(NM)])
    rwline = f'          rw [{rws}]\n' if rws else ''
    W(f'''/-- **the tiling for every tilt**: the copies S^({j}m) of the segment in each column, the columns of the hexagon tiling -/
theorem {pre}_isTiling (c : ℝ) (hc : 0 < c) {hyp} : IsTiling ({pre}E c hc.ne' '' {Pc} t) (fun p : Fin {NM} × (Fin 3 → ℤ) =>
    ({pre}RcFam c p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (fun i => {pre}E c hc.ne' ({pre}B i)) p.2))) := by
  have hdet : rdet ({pre}B 0) ({pre}B 1) ({pre}B 2) = {fr(detB)} := by simp [{pre}B, rdet]; norm_num
  refine tiling_of_frame ({pre}E c hc.ne') (by rw [hdet]; norm_num) (isCompact_{Pc} t) (convex_{Pc} t) {pre}Fam ({pre}RcFam c) ?_ ?_ ?_
  · have h3' : √3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
    intro k z
    fin_cases k <;> (ext i; fin_cases i <;> simp [isoR_coord, {pre}E_apply, {conj_simp}] <;> ring_nf <;> (try simp only [h3']) <;> (try ring))
  · intro k k' x hkx
    fin_cases k <;> fin_cases k'
''' + '\n'.join(cases) + f'''
  · rw [hdet, abs_of_pos (by norm_num : ({fr(detB)} : ℝ) > 0)]
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, {pre}Fam_vol]
    have hv := {pre}_volume t ht0 ht1
    calc ENNReal.ofReal {fr(detB)} ≤ {nested[1:-1]} := by
          simp only [add_zero]
{rwline}          norm_num
      _ ≤ _ := by gcongr

theorem {pre}_fillsSpace' (c : ℝ) (hc : 0 < c) {hyp} : FillsSpace ({pre}E c hc.ne' '' {Pc} t) := ⟨_, _, {pre}_isTiling c hc t ht0 ht1⟩

end {pre}
''')
    REAL[pre] = P
    print(gold, 'family 0 <= t <', tstar, 'motions', NM, 'near pairs', nnear, 'fan tetrahedra', len(tets), flush=True)
    return out, tstar
hdr = '''module

public import GoldbergRevisited.P4HexPrisms
public import GoldbergRevisited.Transfer

@[expose] public section

/-!
# Goldberg's 8-I-1 and 8-I-2 fill space for every tilt below the critical one

The column over the regular hexagon (corners at distance 1 from the axis), cut by the planes `P_k : z = 2k + t u_k . (x, y)`, `u_k`
turning by 60 degrees (Goldberg's Fig. 1): the segment between `P_0` and `P_1` (8-I-1) and between `P_0` and `P_2` (8-I-2) fills
space for every `t` with `0 ≤ t < t*` (at `t*` a lateral edge vanishes), and so does its vertical stretch by any `c > 0` (rise `2 c`,
tilt `c t`): the stretch commutes with the frame motions, so the same frame certificate serves. Every quantity of the certificate is linear in `t`, checked at
both ends; generated by `scripts/gen_colfam_lean.py` of the Part IV study.
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

'''
REAL = {}
def realpt(p):
    u, v = p[0][0], p[1][0]
    ys = {0: '0', 1: '√3 / 2', -1: '-(√3 / 2)'}[int(v)]
    return f'!₂[{fr(u + v / 2)}, {ys}, c * {fl(p[2])}]'
allout = []; tst = {}
for j, pre, gold, nm in ((1, 'f8I1', '8-I-1', 'goldberg8I1fam'), (2, 'f8I2', '8-I-2', 'goldberg8I2fam')):
    o, ts = emitfam(pre, j, gold); allout += o; tst[nm] = (pre, ts, gold)
tail = ''
for nm, (pre, ts, gold) in tst.items():
    P = REAL[pre]; NV = len(P)
    pts = ', '.join(realpt(v) for v in P)
    chain = '(by ext i; fin_cases i <;> simp [' + pre + 'E_apply] <;> ring)'
    term = f'congrArg singleton {chain}'
    for _ in range(NV - 1): term = f'congrArg₂ (fun a s => insert a s) {chain} ({term})'
    tail += f'''/-- **Goldberg's {gold}** with rise `2 c` and tilt `c t`: the column over the regular hexagon with unit circumradius, between the
cutting planes `z = c t u_0 . (x, y)` and `z = {2 * pre.count('2') + 2 if False else 2 * (1 if pre == 'f8I1' else 2)} c + c t u_{1 if pre == 'f8I1' else 2} . (x, y)` (`u_k` turning by 60 degrees) -/
def {nm} (c t : ℝ) : Set Space := convexHull ℝ {{{pts}}}

theorem {nm}_eq (c t : ℝ) (hc : c ≠ 0) : {nm} c t = {pre}E c hc '' {pre}Prism t := by
  have h := LinearMap.image_convexHull ({pre}E c hc).toLinearMap ({pre}Pts t)
  simp only [LinearEquiv.coe_coe] at h
  rw [{pre}Prism, h, {nm}, {pre}Pts]
  simp only [Set.image_insert_eq, Set.image_singleton]
  exact congrArg (convexHull ℝ) ({term})

/-- **Goldberg's {gold} fills space for every rise `2 c > 0` and every tilt `c t` with `0 ≤ t < {fr(ts)}`** -/
theorem {nm}_fillsSpace (c t : ℝ) (hc : 0 < c) (ht0 : 0 ≤ t) (ht1 : t < {fr(ts)}) : FillsSpace ({nm} c t) := by
  rw [{nm}_eq c t hc.ne']; exact {pre}_fillsSpace' c hc t ht0 ht1

'''
txt = hdr + '\n'.join(allout) + '\n' + tail + 'end GoldbergRevisited\n'
open('P4ColFamily.lean', 'w').write(txt)
print('written P4ColFamily.lean', txt.count('\n'), 'lines', {k: str(v[1]) for k, v in tst.items()})
print('FINAL ok (module written; every certificate inequality checked at both ends of the interval)' if 'sorry' not in txt and len(tst) == 2 else 'FINAL FAIL')
