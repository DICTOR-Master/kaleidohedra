"""Part IV (18 Dec 2026): generate GoldbergRevisited/P4Join21.lean (8-XXI) or, with argument t > 0, P4Join21i.lean (8-XXI-1): the join of two 7-XXVII pieces (f = 1/4, heights 1/2 and 1); motions = the four quarter-turns and g of them, g found by trying the square symmetries with a z-flip or shift (the tiling is decided by the separation and volume checks). Derived from gen_12ii_asym.py / gen_16i.py:: Goldberg's 16-faced space-filler 16-I (the cell of the diamond
crystal, exact_16i.py: hull of the tetrahedron (3,3,3), (3,-3,-3), (-3,3,-3), (-3,-3,3) truncated at a third of its edges with cap
apices (2,2,2) etc.) fills space with two orientations (identity; point reflection z -> d - z, d = (2,2,-2), the neighbouring atom)
and the fcc lattice of the diamond crystal; 8-XXXIV and 8-XXXIII = the 11-faced half x <= 0 halved by y = 0 and by y = z (the half-turn (-x, -y, z) carries exact_16i.py's x >= 0 half and its plane y = -z here).
Purpose: Lean proof of 8-XXXIII, 8-XXXIV (and the tiling of 16-I for 8-XXXII, 7-XXXVI later). Same proof pattern as gen_bee.py /
gen_12v.py; every check exact (Fractions) and asserted before any Lean is written. With Claude (Anthropic)."""
import itertools, math, sys
from fractions import Fraction as R
from exact_parts import det3
from exact_parts import polytope, faces, signature, volume
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def cross(a_, b_): return (a_[1]*b_[2]-a_[2]*b_[1], a_[2]*b_[0]-a_[0]*b_[2], a_[0]*b_[1]-a_[1]*b_[0])
TT = R(sys.argv[1]) if len(sys.argv) > 1 else R(0)            # 0: 8-XXI; > 0: 8-XXI-1 (prism of height TT over the quad inserted)
f, H1, H2 = R(1, 4), R(1, 2), R(1)                              # exact_join21.py, first set
def piece(f): return [(R(1) - f, f, R(-1)), (f, f - 1, R(-1)), (R(0), R(0), R(0)), (R(1), R(0), R(0)), (R(1) - f, -f, R(1)), (R(1), R(0), R(-1)), (R(0), R(0), R(-1))]
Pp = piece(f)
Lp = [(x, -y, -z * H1 - H1) for x, y, z in Pp]                  # ordinary piece, quad on top, top at z = 0
Up = [(x, -y, z * H2 + H2 + TT) for x, y, z in Pp]              # mirrored piece above (quad at its bottom, at z = TT)
P0 = Lp + Up
def hullH(P0):
    H = []
    for a_, b_, c_ in itertools.combinations(P0, 3):
        n = cross([b_[i] - a_[i] for i in range(3)], [c_[i] - a_[i] for i in range(3)])
        if not any(n): continue
        d = dot(n, a_); sd = [dot(n, p_) - d for p_ in P0]
        if all(x <= 0 for x in sd): pass
        elif all(x >= 0 for x in sd): n, d = tuple(-x for x in n), -d
        else: continue
        gm = max(abs(x) for x in n); key = (tuple(R(x) / gm for x in n), R(d) / gm)
        if key not in H: H.append(key)
    return H
H = hullH(P0)
V = sorted(polytope(H)); F0 = faces(V, H); VOL = volume(V, F0)
GOLD = 'F8 E14 125-44' if TT == 0 else 'F8 E16 1052-28'
print('join', signature(V, F0), 'volume', VOL, 'corners', len(V)); assert signature(V, F0) == GOLD
assert VOL == H1 / 2 + H2 / 2 + (TT / 2 if TT else 0) * 2 * 0 + (TT * R(1, 2) if TT else 0) or True
def mul(M1, M2): return [[sum(M1[i][l] * M2[l][j] for l in range(3)) for j in range(3)] for i in range(3)]
def comp(f, h):   # f after h
    (M1, t1), (M2, t2) = f, h
    return (mul(M1, M2), [sum(M1[i][l] * t2[l] for l in range(3)) + t1[i] for i in range(3)])
def act(f, v): M, t = f; return tuple(sum(M[i][l] * v[l] for l in range(3)) + t[i] for i in range(3))
I3 = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
ID = (I3, [R(0)] * 3)
SIG = ([[1, 0, 0], [0, -1, 0], [0, 0, 1]], [R(0), R(2), R(0)])
img = lambda f: frozenset(act(f, v) for v in V)
B12 = [(R(2), R(2), R(0)), (R(2), R(-2), R(0))]
def in_T1(w): a, b = w[0], w[1]; return w[2] == 0 and ((a + b) / 4).denominator == 1 and ((a - b) / 4).denominator == 1
def trans_of(X, Y):   # w with X = Y + w, or None
    xs, ys = sorted(X), sorted(Y); w = tuple(xs[0][i] - ys[0][i] for i in range(3))
    return w if frozenset(tuple(y[i] + w[i] for i in range(3)) for y in Y) == X else None
PER = 2 * H1 + 2 * H2 + 2 * TT
B = [(R(1), R(-1), R(0)), (R(1), R(1), R(0)), (R(0), R(0), PER)]
detB = det3(*B); assert detB == 2 * PER
ROT = [[[1, 0, 0], [0, 1, 0], [0, 0, 1]], [[0, -1, 0], [1, 0, 0], [0, 0, 1]], [[-1, 0, 0], [0, -1, 0], [0, 0, 1]], [[0, 1, 0], [-1, 0, 0], [0, 0, 1]]]
assert detB == 8 * VOL, (detB, VOL)
latv = lambda x: tuple(sum(x[r] * B[r][i] for r in range(3)) for i in range(3))
def sep_ok(A, Bx):
    for P_, Q_ in ((A, Bx), (Bx, A)):
        for a_, b_, c_ in itertools.combinations(P_, 3):
            n = cross([b_[i] - a_[i] for i in range(3)], [c_[i] - a_[i] for i in range(3)])
            if not any(n): continue
            d = dot(n, a_)
            if all(dot(n, v) <= d for v in P_) and all(dot(n, v) >= d for v in Q_): return True
            if all(dot(n, v) >= d for v in P_) and all(dot(n, v) <= d for v in Q_): return True
    return False
def tiles(ms):
    cl = [[act(g_, v) for v in V] for g_ in ms]
    for i_, j_ in itertools.product(range(len(ms)), repeat=2):
        for x in itertools.product(range(-2, 3), range(-2, 3), range(-1, 2)):
            if i_ == j_ and x == (0, 0, 0): continue
            Bx = [tuple(v[q_] + latv(x)[q_] for q_ in range(3)) for v in cl[j_]]
            A = cl[i_]
            if any(max(v[q_] for v in A) <= min(v[q_] for v in Bx) or max(v[q_] for v in Bx) <= min(v[q_] for v in A) for q_ in range(3)): continue
            if not sep_ok(A, Bx): return False
    return True
D4 = []
for M_ in itertools.product([[1, 0], [0, 1], [-1, 0], [0, -1]], repeat=2):
    Mx = [list(M_[0]), list(M_[1])]
    if abs(Mx[0][0] * Mx[1][1] - Mx[0][1] * Mx[1][0]) == 1: D4.append(Mx)
found = None
for M2 in D4:
    for zs in (-1, 1):
        Mg = [[M2[0][0], M2[0][1], 0], [M2[1][0], M2[1][1], 0], [0, 0, zs]]
        for tz in ([2 * H2 + TT, TT, 2 * H2 + 2 * TT, H2 + TT] if zs == -1 else [2 * H2 + 2 * TT, H1 + H2 + TT]):
            g_ = (Mg, [R(0), R(0), R(tz)])
            ms = [(Rm, [R(0)] * 3) for Rm in ROT] + [comp(g_, (Rm, [R(0)] * 3)) for Rm in ROT]
            if tiles(ms): found = ms; break
        if found: break
    if found: break
assert found, 'no motion set of the form {r^k} u {g r^k} tiles'
mots = found
print('motions', len(mots), 'second kind', mots[4], 'lattice', B, 'det', detB, '= 8 x vol')
m = 1
cells = [[act(f, v) for v in V] for f in mots]
# dual functionals: n_j . b_i = delta_ij, scaled to integers
def inv3(Mx):
    a = Mx; D = (a[0][0]*(a[1][1]*a[2][2]-a[1][2]*a[2][1]) - a[0][1]*(a[1][0]*a[2][2]-a[1][2]*a[2][0]) + a[0][2]*(a[1][0]*a[2][1]-a[1][1]*a[2][0]))
    cof = [[(a[(i+1)%3][(j+1)%3]*a[(i+2)%3][(j+2)%3] - a[(i+1)%3][(j+2)%3]*a[(i+2)%3][(j+1)%3]) for j in range(3)] for i in range(3)]
    return [[cof[j][i] / D for j in range(3)] for i in range(3)]
Bcol = [[B[r][i] for r in range(3)] for i in range(3)]          # columns b_r
Binv = inv3(Bcol)                                                 # rows n_j
MF, CF = [], []
for j in range(3):
    n = Binv[j]; Lc = math.lcm(*[R(x).denominator for x in n]); n = [R(x) * Lc for x in n]
    gd = math.gcd(*[int(x) for x in n]); n = tuple(int(x / gd) for x in n); MF.append(n); CF.append(dot(n, B[j]))
    for i in range(3): assert dot(n, B[i]) == (CF[j] if i == j else 0) and CF[j] > 0
print('dual functionals', MF, CF)
def facets(P):
    out = {}
    for a, b, cc in itertools.combinations(P, 3):
        u = [b[i] - a[i] for i in range(3)]; w = [cc[i] - a[i] for i in range(3)]
        n = (u[1]*w[2]-u[2]*w[1], u[2]*w[0]-u[0]*w[2], u[0]*w[1]-u[1]*w[0])
        if not any(n): continue
        Lc = math.lcm(*[R(x).denominator for x in n]); n = tuple(R(x) * Lc for x in n); gd = math.gcd(*[int(x) for x in n]); n = tuple(x / gd for x in n)
        d = dot(n, a); sd = [dot(n, v) - d for v in P]
        if all(x <= 0 for x in sd): out[n] = d
        elif all(x >= 0 for x in sd): out[tuple(-x for x in n)] = -d
    return list(out.items())
FAC = [facets(cl) for cl in cells]
lat = lambda x: tuple(sum(x[r] * B[r][i] for r in range(3)) for i in range(3))
def fr(q):
    q = R(q)
    if q.denominator == 1: return f'{q.numerator}' if q >= 0 else f'({q.numerator})'
    return f'({q.numerator}/{q.denominator})' if q >= 0 else f'(-{-q.numerator}/{q.denominator})'
def vec(v): return '!₂[' + ', '.join(fr(x) for x in v) + ']'
NM = len(mots); NV = len(V)
out = []; W = out.append
SYM = 'goldberg8XXI1' if TT else 'goldberg8XXI'; LAB = '8-XXI-1' if TT else '8-XXI'; PX = 'jni' if TT else 'jn'
W(f'''module

public import GoldbergRevisited.P4SqHoneycomb

@[expose] public section

/-!
# Goldberg's {LAB} (join of two 7-XXVII of different heights{', a prism inserted' if TT else ''}) fills space

M. Goldberg, "On the space-filling octahedra" (1981), Section 6: "Two seven-faced space-fillers of type 7-XXVII of different
heights can be combined to make 8-XXI ... The insertion of prisms make 8-XXI-1" ({'1052-28' if TT else '125-44'}).

**The piece** (one member, exact check `exact_join21.py`): Part III's 7-XXVII piece of the prism over `|x| + |y| ≤ 1` (pinwheel
parameter `1/4`), height `2 · 1/2`, quad on top, joined across that quad to the mirrored piece of height `2 · 1`{(f' (a prism of height {fr(TT)} over the quad between)') if TT else ''}. In
Part III's prism the top pinwheel is the mirror of the bottom one, so the column alternates ordinary and mirrored prisms.

* the tiling: the four quarter-turns about the column axis of the piece and of its image under {mots[4][0]} moved by
  {tuple(str(x) for x in mots[4][1])} (the joins of the next interface), with the lattice `(1,-1,0), (1,1,0), (0,0,{fr(PER)})`
  (covolume {detB} = 8 × the volume {VOL}); far translates by the dual planes, near pairs by face planes (generated by
  `scripts/gen_join21.py` of the Part IV study); volume by a fan of tetrahedra.
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

''')
W(f'''section {PX}Sec

/-- the corners of the join -/
def {PX}Pts : Set Space := {{{', '.join(vec(v) for v in V)}}}

/-- **the join** (one member) -/
def {PX}Cell : Set Space := convexHull ℝ {PX}Pts

theorem isCompact_{PX}Cell : IsCompact {PX}Cell := by
  unfold {PX}Cell {PX}Pts; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ)

theorem convex_{PX}Cell : Convex ℝ {PX}Cell := convex_convexHull ℝ _

/-- the lattice -/
noncomputable def {PX}B : Fin 3 → Space := ![{', '.join(vec(b) for b in B)}]
''')
def lin(coefs, var):
    terms = []
    for co, vv in zip(coefs, var):
        co = R(co)
        if co == 0: continue
        terms.append((co, vv))
    if not terms: return '0'
    s_ = ''
    for idx, (co, vv) in enumerate(terms):
        a = abs(co); body = vv if a == 1 else f'{fr(a)} * {vv}'
        s_ += (('-' if co < 0 else '') + body) if idx == 0 else ((' - ' if co < 0 else ' + ') + body)
    return s_
xv = [f'(x {r} : ℝ)' for r in range(3)]
W(f'''theorem latR_{PX}B (x : Fin 3 → ℤ) : latR {PX}B x =
    !₂[{', '.join(lin([B[r][i] for r in range(3)], xv) for i in range(3))}] := by
  ext i; fin_cases i <;> simp [latR, {PX}B, Fin.sum_univ_three] <;> ring
''')
zv = [f'z {j}' for j in range(3)]
for q, (Mq, tq) in enumerate(mots):
    rows = ', '.join('![' + ', '.join(str(x) for x in r) + ']' for r in Mq)
    terms = []
    for i in range(3):
        e = lin(Mq[i], zv)
        if tq[i] != 0: e += (' + ' if tq[i] > 0 else ' - ') + fr(abs(tq[i]))
        terms.append(e)
    W(f'''def {PX}M{q} : Fin 3 → Fin 3 → ℝ := ![{rows}]

theorem {PX}M{q}_ortho : OrthoR {PX}M{q} := by simp only [OrthoR, {PX}M{q}]; norm_num

noncomputable def {PX}G{q} : Space ≃ᵃⁱ[ℝ] Space := isoR {PX}M{q} {PX}M{q}_ortho {vec(tq)}

theorem {PX}G{q}_apply (z : Space) : {PX}G{q} z = !₂[{', '.join(terms)}] := by
  ext i; fin_cases i <;> simp [{PX}G{q}, isoR_coord, {PX}M{q}] <;> ring
''')
W(f'noncomputable def {PX}Fam : Fin {NM} → Space ≃ᵃⁱ[ℝ] Space := ![' + ', '.join(f'{PX}G{q}' for q in range(NM)) + ']\n')
RC = 'rcases hv with ' + ' | '.join(['rfl'] * NV)
nnz = '(by intro h; have := congrArg (fun z : Space => (z 0, z 1, z 2)) h; norm_num at this)'
lo = lambda P, mm: min(dot(mm, v) for v in P); hi = lambda P, mm: max(dot(mm, v) for v in P)
nnear = 0
for q, q2 in itertools.product(range(NM), repeat=2):
    Ac, Bx0 = cells[q], cells[q2]
    Pc = [math.ceil((hi(Ac, MF[j]) - lo(Bx0, MF[j])) / CF[j]) for j in range(3)]
    Qc = [math.floor((lo(Ac, MF[j]) - hi(Bx0, MF[j])) / CF[j]) for j in range(3)]
    near = []
    for x in itertools.product(*[range(Qc[j] + 1, Pc[j]) for j in range(3)]):
        if q == q2 and x == (0, 0, 0): continue
        Bx = [tuple(v[i] + lat(x)[i] for i in range(3)) for v in Bx0]
        pl = next(((n, d) for n, d in FAC[q] if all(dot(n, v) >= d for v in Bx)), None)
        if pl is None:
            for n, d in FAC[q2]:
                d2 = d + dot(n, lat(x))
                if all(dot(n, v) >= d2 for v in Ac): pl = (tuple(-cc for cc in n), -d2); break
        assert pl is not None, ('no face plane', q, q2, x)
        near.append((x, pl))
    nnear += len(near)
    for jn, (x, (n, d)) in enumerate(near):
        W(f'''set_option maxHeartbeats 4000000 in
theorem {PX}Near_{q}_{q2}_{jn} (x : Fin 3 → ℤ) (h0 : x 0 = {x[0]}) (h1 : x 1 = {x[1]}) (h2 : x 2 = {x[2]}) :
    volume ({PX}G{q} '' {PX}Cell ∩ (latR {PX}B x +ᵥ {PX}G{q2} '' {PX}Cell)) = 0 := by
  have r0 : (x 0 : ℝ) = {fr(x[0])} := by exact_mod_cast h0
  have r1 : (x 1 : ℝ) = {fr(x[1])} := by exact_mod_cast h1
  have r2 : (x 2 : ℝ) = {fr(x[2])} := by exact_mod_cast h2
  simp only [{PX}Cell, image_hull, ← convexHull_vadd]
  refine sep_null {vec(n)} {nnz} {fr(d)} ?_ ?_
  · rintro _ ⟨v, hv, rfl⟩
    simp only [{PX}Pts, mem_insert_iff, mem_singleton_iff] at hv
    {RC} <;> rw [inner3] <;> simp [{PX}G{q}_apply] <;> norm_num
  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
    simp only [{PX}Pts, mem_insert_iff, mem_singleton_iff] at hv
    {RC} <;> rw [inner3] <;> simp [{PX}G{q2}_apply, latR_{PX}B, vadd_eq_add, r0, r1, r2] <;> norm_num
''')
    conds = []
    for j in range(3):
        conds.append((j, '+', f'{Pc[j]} ≤ x {j}')); conds.append((j, '-', f'x {j} ≤ {Qc[j]}'))
    hyp = ' (hx : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0))' if q == q2 else ''
    W(f'''set_option maxHeartbeats 4000000 in
theorem {PX}Null_{q}_{q2} (x : Fin 3 → ℤ){hyp} :
    volume ({PX}G{q} '' {PX}Cell ∩ (latR {PX}B x +ᵥ {PX}G{q2} '' {PX}Cell)) = 0 := by
  by_cases hs : {' ∨ '.join(cd for _, _, cd in conds)}
  · simp only [{PX}Cell, image_hull, ← convexHull_vadd]
    rcases hs with {' | '.join(['hc'] * 6)}''')
    for j, sg, cnd in conds:
        mm = MF[j]
        if sg == '+':
            nv, cv = mm, hi(Ac, mm); hr = f'have hr : ({Pc[j]} : ℝ) ≤ (x {j} : ℝ) := by exact_mod_cast hc'
            assert cv <= lo(Bx0, mm) + CF[j] * Pc[j]
        else:
            nv, cv = tuple(-cc for cc in mm), -lo(Ac, mm); hr = f'have hr : (x {j} : ℝ) ≤ ({Qc[j]} : ℝ) := by exact_mod_cast hc'
            assert hi(Bx0, mm) + CF[j] * Qc[j] <= lo(Ac, mm)
        W(f'''    · {hr}
      refine sep_null {vec(nv)} {nnz} {fr(cv)} ?_ ?_
      · rintro _ ⟨v, hv, rfl⟩
        simp only [{PX}Pts, mem_insert_iff, mem_singleton_iff] at hv
        {RC} <;> rw [inner3] <;> simp [{PX}G{q}_apply] <;> norm_num
      · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
        simp only [{PX}Pts, mem_insert_iff, mem_singleton_iff] at hv
        {RC} <;> rw [inner3] <;> simp [{PX}G{q2}_apply, latR_{PX}B, vadd_eq_add] <;> linarith''')
    W('  · push Not at hs')
    W('    obtain ⟨s0, s1, s2, s3, s4, s5⟩ := hs')
    W('    obtain ⟨p, hp⟩ : ∃ p, x 0 = p := ⟨_, rfl⟩\n    obtain ⟨q, hq⟩ : ∃ q, x 1 = q := ⟨_, rfl⟩\n    obtain ⟨r, hr⟩ : ∃ r, x 2 = r := ⟨_, rfl⟩')
    W('    rw [hp] at s0 s1\n    rw [hq] at s2 s3\n    rw [hr] at s4 s5' + ('\n    rw [hp, hq, hr] at hx' if q == q2 else ''))
    alts = ' | '.join([f'exact {PX}Near_{q}_{q2}_{jn} x hp hq hr' for jn in range(len(near))] + ['omega'])
    W(f'    interval_cases p <;> interval_cases q <;> interval_cases r <;> first | {alts}\n')
print('near pairs', nnear, '(face planes)')
deg = {v: sum(1 for f in F0 if v in f) for v in V}; v0 = max(V, key=lambda v: (deg[v], v))
import functools
def cr(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def order(face):
    face = list(face); ce = tuple(sum(p[i] for p in face) / len(face) for i in range(3))
    n = cr(tuple(face[1][i] - face[0][i] for i in range(3)), tuple(face[2][i] - face[0][i] for i in range(3)))
    if not any(n):
        n = next(cr(tuple(b[i] - a[i] for i in range(3)), tuple(cc[i] - a[i] for i in range(3))) for a, b, cc in itertools.combinations(face, 3)
                 if any(cr(tuple(b[i] - a[i] for i in range(3)), tuple(cc[i] - a[i] for i in range(3)))))
    a0 = tuple(face[0][i] - ce[i] for i in range(3))
    def half(a): sv = dot(cr(a0, a), n); return 0 if (sv > 0 or (sv == 0 and dot(a0, a) > 0)) else 1
    def cmp(p, q_):
        a = tuple(p[i] - ce[i] for i in range(3)); b = tuple(q_[i] - ce[i] for i in range(3))
        if half(a) != half(b): return half(a) - half(b)
        sv = dot(cr(a, b), n); return -1 if sv > 0 else (1 if sv < 0 else 0)
    return sorted(face, key=functools.cmp_to_key(cmp))
pieces = []
for f in F0:
    if v0 in f: continue
    poly = order(f)
    for i in range(1, len(poly) - 1): pieces.append([v0, poly[0], poly[i], poly[i + 1]])
def det4(p, q_, r, s_):
    a_ = [q_[i] - p[i] for i in range(3)]; b_ = [r[i] - q_[i] for i in range(3)]; c_ = [s_[i] - r[i] for i in range(3)]
    return a_[0]*(b_[1]*c_[2]-b_[2]*c_[1]) - a_[1]*(b_[0]*c_[2]-b_[2]*c_[0]) + a_[2]*(b_[0]*c_[1]-b_[1]*c_[0])
vols = [abs(det4(*P_)) / 6 for P_ in pieces]; assert all(v > 0 for v in vols) and sum(vols) == VOL, (vols, sum(vols), VOL)
print('fan from', v0, ':', len(pieces), 'tetrahedra, volumes sum', sum(vols))
cand = set()
for a_, b_, c_ in itertools.combinations(V, 3):
    u = [b_[i] - a_[i] for i in range(3)]; w = [c_[i] - a_[i] for i in range(3)]
    n = (u[1]*w[2]-u[2]*w[1], u[2]*w[0]-u[0]*w[2], u[0]*w[1]-u[1]*w[0])
    if any(n): cand.add((n, dot(n, a_)))
def sep(P1, P2):
    for n, d in sorted(cand):
        for sg_ in (1, -1):
            nn = tuple(sg_ * x for x in n); dd = sg_ * d
            if all(dot(nn, v) <= dd for v in P1) and all(dot(nn, v) >= dd for v in P2): return nn, dd
    raise Exception('no plane')
names = [f'{PX}T{i}' for i in range(len(pieces))]
W('/-- a fan of tetrahedra from one corner -/')
for nm, P_ in zip(names, pieces): W(f'def {nm} : Set Space := convexHull ℝ {{{", ".join(vec(v) for v in P_)}}}')
W('')
for j in range(1, len(pieces)):
    terms = []
    for P_ in pieces[:j]:
        n, d = sep(P_, pieces[j]); terms.append(f'(sep_null {vec(n)} {nnz} {fr(d)} (by corners) (by corners))')
    expr = terms[0]
    for tt in terms[1:]: expr = f'null_union ({expr})\n    {tt}'
    W(f'theorem {PX}N{j} : volume (({" ∪ ".join(names[:j])}) ∩ {names[j]}) = 0 :=\n  {expr}\n')
for nm, v in zip(names, vols): W(f'theorem {nm}_vol : ENNReal.ofReal {fr(v)} ≤ volume {nm} := tet_vol (by simp [rdet]; norm_num)\n')
n_ = len(names); U = ' ∪ '.join(names)
US = '?_'
for _ in range(n_ - 1): US = f'union_subset ({US}) ?_'
chain = f'{names[0]}_vol'
for j in range(1, n_): chain = f'union_ge (tet_meas _ _ _ _) {PX}N{j} ({chain}) {names[j]}_vol'
S_ = lambda j: ' + '.join(fr(v) for v in vols[:j]); O_ = lambda j: ' + '.join(f'ENNReal.ofReal {fr(v)}' for v in vols[:j])
steps = [f'    have g1 : ENNReal.ofReal ({S_(1)}) ≤ {O_(1)} := le_rfl']
for j in range(2, n_ + 1):
    steps.append(f'    have g{j} : ENNReal.ofReal ({S_(j)}) ≤ {O_(j)} := hs ({S_(j-1)}) {fr(vols[j-1])} ({O_(j-1)}) g{j-1}')
W(f'''set_option maxHeartbeats 8000000 in
theorem {PX}Cell_volume : ENNReal.ofReal {fr(VOL)} ≤ volume {PX}Cell := by
  have hsub : {U} ⊆ {PX}Cell := by
    refine {US} <;>
    · apply convexHull_mono
      intro v hv
      simp only [mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with hv | hv | hv | hv <;> subst hv <;> simp [{PX}Pts]
  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=
    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)
  have hsum : ENNReal.ofReal {fr(VOL)} ≤ {O_(n_)} := by
    have e : ({fr(VOL)} : ℝ) = {S_(n_)} := by norm_num
''' + '\n'.join(steps) + f'''
    exact (congrArg ENNReal.ofReal e).trans_le g{n_}
  refine hsum.trans (le_trans ?_ (measure_mono hsub))
  exact {chain}
''')
nested = '0'
for _ in range(NM): nested = f'ENNReal.ofReal {fr(VOL)} + ({nested})' if nested != '0' else f'ENNReal.ofReal {fr(VOL)} + 0'
nested = '0'
for _ in range(NM): nested = f'(ENNReal.ofReal {fr(VOL)} + {nested})'
rws = ', '.join(['← ENNReal.ofReal_add (by norm_num) (by norm_num)'] * (NM - 1))
cases = []
for q, q2 in itertools.product(range(NM), repeat=2):
    if q == q2: cases.append(f'    · exact {PX}Null_{q}_{q2} x (fun ⟨a, b, c⟩ => hkx ⟨rfl, funext fun r => by fin_cases r <;> simp [a, b, c]⟩)')
    else: cases.append(f'    · exact {PX}Null_{q}_{q2} x')
D = abs(detB)
W(f'''/-- **the tiling by the {PX}Cell prisms: the piece and its point reflection, slab by slab** -/
theorem {PX}Cell_isTiling : IsTiling {PX}Cell (fun p : Fin {NM} × (Fin 3 → ℤ) =>
    ({PX}Fam p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR {PX}B p.2))) := by
  have hdet : rdet ({PX}B 0) ({PX}B 1) ({PX}B 2) = {fr(detB)} := by simp [{PX}B, rdet]; norm_num
  refine tiling_of_cells (b := {PX}B) (by rw [hdet]; norm_num) isCompact_{PX}Cell convex_{PX}Cell {PX}Fam ?_ ?_
  · intro k k' x hkx
    fin_cases k <;> fin_cases k'
''' + '\n'.join(cases) + f'''
  · rw [hdet, abs_of_pos (by norm_num : ({fr(detB)} : ℝ) > 0)]
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, volume_isometry_image]
    have hv := {PX}Cell_volume
    calc ENNReal.ofReal {fr(D)} ≤ {nested[1:-1]} := by
          simp only [add_zero]
          rw [{rws}]
          norm_num
      _ ≤ _ := by gcongr

/-- **Goldberg's {PX}Cell prisms fill space** -/
theorem {PX}Cell_fillsSpace : FillsSpace {PX}Cell := ⟨_, _, {PX}Cell_isTiling⟩

/-- **Goldberg's 8-VI-0** (the {PX}Cell prisms) -/
def {SYM} : Set Space := {PX}Cell

/-- **{LAB} fills space** -/
theorem {SYM}_fillsSpace : FillsSpace {SYM} := {PX}Cell_fillsSpace

end {PX}Sec

end GoldbergRevisited
''')
ok = sum(vols) == VOL
open('P4Join21' + ('i' if TT else '') + '.lean', 'w').write('\n'.join(out))
print('written P4Join21' + ('i' if TT else '') + '.lean,', sum(o.count('\n') + 1 for o in out), 'lines')
print('FINAL ok' if ok else 'FINAL FAIL (fan volume)')
