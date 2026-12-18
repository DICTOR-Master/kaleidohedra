"""Part IV (18 Dec 2026): generate GoldbergRevisited/P4Fused.lean (8-VI-0 by fusion, Section 6, one member: a = 2, b = 1, apexes 1/3, 1/2 and 1/2, 3/4; piece B = point reflection of A at the next interface; the separation and volume checks below decide the tiling). Derived from gen_12ii_asym.py / gen_16i.py:: Goldberg's 16-faced space-filler 16-I (the cell of the diamond
crystal, exact_16i.py: hull of the tetrahedron (3,3,3), (3,-3,-3), (-3,3,-3), (-3,-3,3) truncated at a third of its edges with cap
apices (2,2,2) etc.) fills space with two orientations (identity; point reflection z -> d - z, d = (2,2,-2), the neighbouring atom)
and the fcc lattice of the diamond crystal; 8-XXXIV and 8-XXXIII = the 11-faced half x <= 0 halved by y = 0 and by y = z (the half-turn (-x, -y, z) carries exact_16i.py's x >= 0 half and its plane y = -z here).
Purpose: Lean proof of 8-XXXIII, 8-XXXIV (and the tiling of 16-I for 8-XXXII, 7-XXXVI later). Same proof pattern as gen_bee.py /
gen_12v.py; every check exact (Fractions) and asserted before any Lean is written. With Claude (Anthropic)."""
import itertools, math, sys
from fractions import Fraction as R
from exact_parts import polytope, faces, signature, volume
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def cross(a_, b_): return (a_[1]*b_[2]-a_[2]*b_[1], a_[2]*b_[0]-a_[0]*b_[2], a_[0]*b_[1]-a_[1]*b_[0])
a, b, p1, h1, p2, h2 = R(2), R(1), R(1, 3), R(1, 2), R(1, 2), R(3, 4)      # exact_vi0_fusion.py, first set
T1 = [(x, y, R(0)) for x in (R(0), a) for y in (R(0), b)] + [(x, p1 * b, -h1) for x in (R(0), a)]
T2 = [(x, y, R(0)) for x in (R(0), a) for y in (R(0), b)] + [(p2 * a, y, h2) for y in (R(0), b)]
P0 = T1 + T2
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
V = sorted(polytope(H)); F0 = faces(V, H); VOL = volume(V, F0)
print('piece', signature(V, F0), 'volume', VOL, 'corners', len(V)); assert signature(V, F0) == 'F8 E14 44-44'
assert VOL == a * b * h1 / 2 + a * b * h2 / 2, 'not convex (hull larger than the two prisms)'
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
mots = [ID, ([[-1, 0, 0], [0, -1, 0], [0, 0, -1]], [a + p2 * a, b + p1 * b, h2])]   # piece B: point reflection, at the interface z = h2
B = [(a, R(0), R(0)), (R(0), b, R(0)), (R(0), R(0), h1 + h2)]
detB = a * b * (h1 + h2)
print('motions', len(mots), 'lattice', B, 'det', detB, '= 2 x vol:', detB == 2 * VOL); assert detB == 2 * VOL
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
W(f'''module

public import GoldbergRevisited.P4SqHoneycomb

@[expose] public section

/-!
# Goldberg's 8-VI-0 (fused triangular prisms) fills space

M. Goldberg, "On the space-filling octahedra" (1981), Section 6: slabs of triangular prisms with axes alternately along x and y,
every slab plane divided into the same rectangles, each prism fused with the prism of the next slab across its base rectangle; the
fused pieces "are shown as 8-VI-0" (F287, 14 edges, 44-44).

**The piece** `fused` (one member, exact check `exact_vi0_fusion.py`): the prism over the rectangle `[0,2] × [0,1]` with apex line
`y = 1/3, z = -1/2` (axis along x) fused with the prism with apex line `x = 1, z = 3/4` (axis along y): convex, 44-44.

* `fused_isTiling`: the piece and its point reflection placed at the next interface (`z ↦ (3, 4/3, 3/4) - z`), with the lattice
  `(2,0,0), (0,1,0), (0,0,5/4)` (covolume {detB} = twice the volume {VOL}); far translates by the dual planes, near pairs by face
  planes (generated by `scripts/gen_vi0.py` of the Part IV study); volume by a fan of tetrahedra.
* `goldberg8VI0_fillsSpace`.
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

''')
W(f'''section Fused

/-- the corners of the fused prisms -/
def fusedPts : Set Space := {{{', '.join(vec(v) for v in V)}}}

/-- **Goldberg's 8-VI-0 by fusion** (one member) -/
def fused : Set Space := convexHull ℝ fusedPts

theorem isCompact_fused : IsCompact fused := by
  unfold fused fusedPts; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ)

theorem convex_fused : Convex ℝ fused := convex_convexHull ℝ _

/-- the lattice -/
noncomputable def fuB : Fin 3 → Space := ![{', '.join(vec(b) for b in B)}]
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
W(f'''theorem latR_fuB (x : Fin 3 → ℤ) : latR fuB x =
    !₂[{', '.join(lin([B[r][i] for r in range(3)], xv) for i in range(3))}] := by
  ext i; fin_cases i <;> simp [latR, fuB, Fin.sum_univ_three] <;> ring
''')
zv = [f'z {j}' for j in range(3)]
for q, (Mq, tq) in enumerate(mots):
    rows = ', '.join('![' + ', '.join(str(x) for x in r) + ']' for r in Mq)
    terms = []
    for i in range(3):
        e = lin(Mq[i], zv)
        if tq[i] != 0: e += (' + ' if tq[i] > 0 else ' - ') + fr(abs(tq[i]))
        terms.append(e)
    W(f'''def fuM{q} : Fin 3 → Fin 3 → ℝ := ![{rows}]

theorem fuM{q}_ortho : OrthoR fuM{q} := by simp only [OrthoR, fuM{q}]; norm_num

noncomputable def fuG{q} : Space ≃ᵃⁱ[ℝ] Space := isoR fuM{q} fuM{q}_ortho {vec(tq)}

theorem fuG{q}_apply (z : Space) : fuG{q} z = !₂[{', '.join(terms)}] := by
  ext i; fin_cases i <;> simp [fuG{q}, isoR_coord, fuM{q}] <;> ring
''')
W(f'noncomputable def fuFam : Fin {NM} → Space ≃ᵃⁱ[ℝ] Space := ![' + ', '.join(f'fuG{q}' for q in range(NM)) + ']\n')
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
theorem fuNear_{q}_{q2}_{jn} (x : Fin 3 → ℤ) (h0 : x 0 = {x[0]}) (h1 : x 1 = {x[1]}) (h2 : x 2 = {x[2]}) :
    volume (fuG{q} '' fused ∩ (latR fuB x +ᵥ fuG{q2} '' fused)) = 0 := by
  have r0 : (x 0 : ℝ) = {fr(x[0])} := by exact_mod_cast h0
  have r1 : (x 1 : ℝ) = {fr(x[1])} := by exact_mod_cast h1
  have r2 : (x 2 : ℝ) = {fr(x[2])} := by exact_mod_cast h2
  simp only [fused, image_hull, ← convexHull_vadd]
  refine sep_null {vec(n)} {nnz} {fr(d)} ?_ ?_
  · rintro _ ⟨v, hv, rfl⟩
    simp only [fusedPts, mem_insert_iff, mem_singleton_iff] at hv
    {RC} <;> rw [inner3] <;> simp [fuG{q}_apply] <;> norm_num
  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
    simp only [fusedPts, mem_insert_iff, mem_singleton_iff] at hv
    {RC} <;> rw [inner3] <;> simp [fuG{q2}_apply, latR_fuB, vadd_eq_add, r0, r1, r2] <;> norm_num
''')
    conds = []
    for j in range(3):
        conds.append((j, '+', f'{Pc[j]} ≤ x {j}')); conds.append((j, '-', f'x {j} ≤ {Qc[j]}'))
    hyp = ' (hx : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0))' if q == q2 else ''
    W(f'''set_option maxHeartbeats 4000000 in
theorem fuNull_{q}_{q2} (x : Fin 3 → ℤ){hyp} :
    volume (fuG{q} '' fused ∩ (latR fuB x +ᵥ fuG{q2} '' fused)) = 0 := by
  by_cases hs : {' ∨ '.join(cd for _, _, cd in conds)}
  · simp only [fused, image_hull, ← convexHull_vadd]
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
        simp only [fusedPts, mem_insert_iff, mem_singleton_iff] at hv
        {RC} <;> rw [inner3] <;> simp [fuG{q}_apply] <;> norm_num
      · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
        simp only [fusedPts, mem_insert_iff, mem_singleton_iff] at hv
        {RC} <;> rw [inner3] <;> simp [fuG{q2}_apply, latR_fuB, vadd_eq_add] <;> linarith''')
    W('  · push Not at hs')
    W('    obtain ⟨s0, s1, s2, s3, s4, s5⟩ := hs')
    W('    obtain ⟨p, hp⟩ : ∃ p, x 0 = p := ⟨_, rfl⟩\n    obtain ⟨q, hq⟩ : ∃ q, x 1 = q := ⟨_, rfl⟩\n    obtain ⟨r, hr⟩ : ∃ r, x 2 = r := ⟨_, rfl⟩')
    W('    rw [hp] at s0 s1\n    rw [hq] at s2 s3\n    rw [hr] at s4 s5' + ('\n    rw [hp, hq, hr] at hx' if q == q2 else ''))
    alts = ' | '.join([f'exact fuNear_{q}_{q2}_{jn} x hp hq hr' for jn in range(len(near))] + ['omega'])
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
names = [f'fuT{i}' for i in range(len(pieces))]
W('/-- a fan of tetrahedra from one corner -/')
for nm, P_ in zip(names, pieces): W(f'def {nm} : Set Space := convexHull ℝ {{{", ".join(vec(v) for v in P_)}}}')
W('')
for j in range(1, len(pieces)):
    terms = []
    for P_ in pieces[:j]:
        n, d = sep(P_, pieces[j]); terms.append(f'(sep_null {vec(n)} {nnz} {fr(d)} (by corners) (by corners))')
    expr = terms[0]
    for tt in terms[1:]: expr = f'null_union ({expr})\n    {tt}'
    W(f'theorem fuN{j} : volume (({" ∪ ".join(names[:j])}) ∩ {names[j]}) = 0 :=\n  {expr}\n')
for nm, v in zip(names, vols): W(f'theorem {nm}_vol : ENNReal.ofReal {fr(v)} ≤ volume {nm} := tet_vol (by simp [rdet]; norm_num)\n')
n_ = len(names); U = ' ∪ '.join(names)
US = '?_'
for _ in range(n_ - 1): US = f'union_subset ({US}) ?_'
chain = f'{names[0]}_vol'
for j in range(1, n_): chain = f'union_ge (tet_meas _ _ _ _) fuN{j} ({chain}) {names[j]}_vol'
S_ = lambda j: ' + '.join(fr(v) for v in vols[:j]); O_ = lambda j: ' + '.join(f'ENNReal.ofReal {fr(v)}' for v in vols[:j])
steps = [f'    have g1 : ENNReal.ofReal ({S_(1)}) ≤ {O_(1)} := le_rfl']
for j in range(2, n_ + 1):
    steps.append(f'    have g{j} : ENNReal.ofReal ({S_(j)}) ≤ {O_(j)} := hs ({S_(j-1)}) {fr(vols[j-1])} ({O_(j-1)}) g{j-1}')
W(f'''set_option maxHeartbeats 8000000 in
theorem fused_volume : ENNReal.ofReal {fr(VOL)} ≤ volume fused := by
  have hsub : {U} ⊆ fused := by
    refine {US} <;>
    · apply convexHull_mono
      intro v hv
      simp only [mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with hv | hv | hv | hv <;> subst hv <;> simp [fusedPts]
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
    if q == q2: cases.append(f'    · exact fuNull_{q}_{q2} x (fun ⟨a, b, c⟩ => hkx ⟨rfl, funext fun r => by fin_cases r <;> simp [a, b, c]⟩)')
    else: cases.append(f'    · exact fuNull_{q}_{q2} x')
D = abs(detB)
W(f'''/-- **the tiling by the fused prisms: the piece and its point reflection, slab by slab** -/
theorem fused_isTiling : IsTiling fused (fun p : Fin {NM} × (Fin 3 → ℤ) =>
    (fuFam p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR fuB p.2))) := by
  have hdet : rdet (fuB 0) (fuB 1) (fuB 2) = {fr(detB)} := by simp [fuB, rdet]; norm_num
  refine tiling_of_cells (b := fuB) (by rw [hdet]; norm_num) isCompact_fused convex_fused fuFam ?_ ?_
  · intro k k' x hkx
    fin_cases k <;> fin_cases k'
''' + '\n'.join(cases) + f'''
  · rw [hdet, abs_of_pos (by norm_num : ({fr(detB)} : ℝ) > 0)]
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, volume_isometry_image]
    have hv := fused_volume
    calc ENNReal.ofReal {fr(D)} ≤ {nested[1:-1]} := by
          simp only [add_zero]
          rw [{rws}]
          norm_num
      _ ≤ _ := by gcongr

/-- **Goldberg's fused prisms fill space** -/
theorem fused_fillsSpace : FillsSpace fused := ⟨_, _, fused_isTiling⟩

/-- **Goldberg's 8-VI-0** (the fused prisms) -/
def goldberg8VI0 : Set Space := fused

/-- **8-VI-0 fills space** -/
theorem goldberg8VI0_fillsSpace : FillsSpace goldberg8VI0 := fused_fillsSpace

end Fused

end GoldbergRevisited
''')
ok = sum(vols) == VOL
open('P4Fused.lean', 'w').write('\n'.join(out))
print('written P4Fused.lean,', sum(o.count('\n') + 1 for o in out), 'lines')
print('FINAL ok' if ok else 'FINAL FAIL (fan volume)')
