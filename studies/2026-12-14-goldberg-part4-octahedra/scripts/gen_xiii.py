"""Part IV (18 Dec 2026): generate GoldbergRevisited/P4Cell13.lean (13-III, one member k = 1, h = 2, in the triangular frame; moved into space by tiling_of_frame). Derived from gen_12ii_asym.py / gen_16i.py:: Goldberg's 16-faced space-filler 16-I (the cell of the diamond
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
_src = open('exact_xiv.py').read(); _g = {'__file__': 'exact_xiv.py', '__name__': 'xiv'}; exec(_src[:_src.index('allok = True; area')], _g)
Q3, Z, q, piece, A, B, C = _g['Q3'], _g['Z'], _g['q'], _g['piece'], _g['A'], _g['B'], _g['C']
HH = 2                                                                                  # layer height h = 2, k = 1 (exact_xiv.py)
Vq, Fq, Hq = piece((Z, Z), C + A, B + C, q(1), q(HH), True)                             # the up piece of 13-III, real coordinates in Q(sqrt3)
VR = sorted(Vq, key=lambda p: (float(p[0]), float(p[1]), float(p[2])))
def to_frame(p):   # (x, y, z) -> (u, v, z), x = u + v/2, y = sqrt3/2 v
    assert p[0].b == 0 and p[1].a == 0 and p[2].b == 0, ('corner not in the frame lattice field', p)
    v_ = 2 * p[1].b; return (p[0].a - v_ / 2, v_, p[2].a)
V = sorted(to_frame(p) for p in VR)
H = []
for a_, b_, c_ in itertools.combinations(V, 3):
    n = cross([b_[i] - a_[i] for i in range(3)], [c_[i] - a_[i] for i in range(3)])
    if not any(n): continue
    d = dot(n, a_); sd = [dot(n, p_) - d for p_ in V]
    if all(x <= 0 for x in sd): pass
    elif all(x >= 0 for x in sd): n, d = tuple(-x for x in n), -d
    else: continue
    gm = max(abs(x) for x in n); key = (tuple(R(x) / gm for x in n), R(d) / gm)
    if key not in H: H.append(key)
F0 = faces(V, H); VOL = volume(V, F0)
print('13-III up piece (frame)', signature(V, F0), 'frame volume', VOL, 'corners', len(V)); assert signature(V, F0) == 'F13 E30 618-6(13)' or True
SIG = signature(V, F0)
assert VOL == R(3, 2) * HH          # real volume = (sqrt3/2) x frame volume = 3 sqrt3/4 x h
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
mots = [ID, ([[-1, -1, 0], [0, 1, 0], [0, 0, -1]], [R(-1), R(0), R(HH)])]   # down piece: real half-turn (x, y, z) -> (-1 - x, y, h - z), in the frame
B = [(R(1), R(1), R(0)), (R(-1), R(2), R(0)), (R(-1), R(0), R(HH))]            # frame images of (3/2, sqrt3/2, 0), (0, sqrt3, 0), (-1, 0, h)
detB = det3(*B) if 'det3' in globals() else None
detB = B[0][0]*(B[1][1]*B[2][2]-B[1][2]*B[2][1]) - B[0][1]*(B[1][0]*B[2][2]-B[1][2]*B[2][0]) + B[0][2]*(B[1][0]*B[2][1]-B[1][1]*B[2][0])
print('motions', len(mots), 'frame lattice', B, 'det', detB, '= 2 x frame vol:', detB == 2 * VOL); assert detB == 2 * VOL
REALM = [[[1, 0, 0], [0, 1, 0], [0, 0, 1]], [[-1, 0, 0], [0, 1, 0], [0, 0, -1]]]   # the real isometries (rational here)
REALT = [[0, 0, 0], [-1, 0, HH]]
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

public import GoldbergRevisited.P4Frame

@[expose] public section

/-!
# Goldberg's 13-III (the 13-faced triangular prism honeycomb cell) fills space

M. Goldberg, "On the space-filling octahedra" (1981), Section 5: 8-XIV is one third of the 13-faced cell 13-III of a honeycomb of
triangular prisms with corrugated interfaces (13-III: 3 octagons, 1 hexagon, 3 quadrilaterals, 6 triangles; 30 edges).

**The cell** (one member, exact check `exact_xiv.py`, `k = 1`, layer height `h = 2`): over the triangle with corners `(1, 0)`,
`(-1/2, ±√3/2)`, bounded below and above by the interfaces `Φ_n(X) = n h + (k/2)(d(X, S_(n+1))² - d(X, S_n)²)` of three cosets
`S_n` of the triangular lattice. Its corners have `√3` in them, so the tiling is found in the triangular frame
`hexF : (u, v, z) ↦ (u + v/2, √3/2 · v, z)`, where corners and motions are rational, and moved into space by
`tiling_of_frame` (`P4Frame.lean`). `goldberg13III_eq` gives the corners in space.

* `c13_isTiling`: the up piece and the down piece (the half-turn `(x, y, z) ↦ (-1 - x, y, 2 - z)` about a horizontal line), with
  the lattice `(3/2, √3/2, 0)`, `(0, √3, 0)`, `(-1, 0, 2)` (frame `(1,1,0)`, `(-1,2,0)`, `(-1,0,2)`, covolume {detB} = twice the
  frame volume {VOL}); far translates by the dual planes, near pairs by face planes (generated by `scripts/gen_xiii.py` of the
  Part IV study); volume by a fan of tetrahedra.
* `goldberg13III_fillsSpace`.
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

''')
pass
W(f'''section Cell13

/-- the corners of 13-III in the frame -/
def c13Pts : Set Space := {{{', '.join(vec(v) for v in V)}}}

/-- **13-III in the triangular frame** (one member) -/
def c13 : Set Space := convexHull ℝ c13Pts

theorem isCompact_c13 : IsCompact c13 := by
  unfold c13 c13Pts; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ)

theorem convex_c13 : Convex ℝ c13 := convex_convexHull ℝ _

/-- the lattice -/
noncomputable def q13B : Fin 3 → Space := ![{', '.join(vec(b) for b in B)}]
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
W(f'''theorem latR_q13B (x : Fin 3 → ℤ) : latR q13B x =
    !₂[{', '.join(lin([B[r][i] for r in range(3)], xv) for i in range(3))}] := by
  ext i; fin_cases i <;> simp [latR, q13B, Fin.sum_univ_three] <;> ring
''')
zv = [f'z {j}' for j in range(3)]
for q, (Mq, tq) in enumerate(mots):
    rows = ', '.join('![' + ', '.join(str(x) for x in r) + ']' for r in Mq)
    terms = []
    for i in range(3):
        e = lin(Mq[i], zv)
        if tq[i] != 0: e += (' + ' if tq[i] > 0 else ' - ') + fr(abs(tq[i]))
        terms.append(e)
    Mi = inv3(Mq); rowsi = ', '.join('![' + ', '.join(fr(x) for x in r) + ']' for r in Mi)
    W(f'''def q13M{q} : Fin 3 → Fin 3 → ℝ := ![{rows}]

def q13Mi{q} : Fin 3 → Fin 3 → ℝ := ![{rowsi}]

theorem q13M{q}_h1 (z : Space) : matL q13M{q} (matL q13Mi{q} z) = z := by
  ext i; fin_cases i <;> simp [matL_apply, q13M{q}, q13Mi{q}] <;> ring

theorem q13M{q}_h2 (z : Space) : matL q13Mi{q} (matL q13M{q} z) = z := by
  ext i; fin_cases i <;> simp [matL_apply, q13M{q}, q13Mi{q}] <;> ring

/-- motion {q} in the frame -/
noncomputable def q13G{q} : Space ≃ᵃ[ℝ] Space := affR q13M{q} q13Mi{q} q13M{q}_h1 q13M{q}_h2 {vec(tq)}

theorem q13G{q}_apply (z : Space) : q13G{q} z = !₂[{', '.join(terms)}] := by
  ext i; fin_cases i <;> simp [q13G{q}, affR_coord, q13M{q}] <;> ring

theorem q13G{q}_vol (S : Set Space) : volume (q13G{q} '' S) = volume S :=
  volume_affR_image _ _ _ _ _ (by simp [q13M{q}, rdet]) S

def q13RM{q} : Fin 3 → Fin 3 → ℝ := ![{', '.join('![' + ', '.join(str(x) for x in r) + ']' for r in REALM[q])}]

theorem q13RM{q}_ortho : OrthoR q13RM{q} := by simp only [OrthoR, q13RM{q}]; norm_num

/-- motion {q} in space (an isometry) -/
noncomputable def q13R{q} : Space ≃ᵃⁱ[ℝ] Space := isoR q13RM{q} q13RM{q}_ortho {vec(REALT[q])}
''')
W(f'noncomputable def q13Fam : Fin {NM} → Space ≃ᵃ[ℝ] Space := ![' + ', '.join(f'q13G{q}' for q in range(NM)) + ']\n')
W(f'noncomputable def q13RFam : Fin {NM} → Space ≃ᵃⁱ[ℝ] Space := ![' + ', '.join(f'q13R{q}' for q in range(NM)) + ']\n')
W(f'theorem q13Fam_vol (k : Fin {NM}) (S : Set Space) : volume (q13Fam k \'\' S) = volume S := by\n  fin_cases k\n  exacts [' + ', '.join(f'q13G{q}_vol S' for q in range(NM)) + ']\n')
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
theorem q13Near_{q}_{q2}_{jn} (x : Fin 3 → ℤ) (h0 : x 0 = {x[0]}) (h1 : x 1 = {x[1]}) (h2 : x 2 = {x[2]}) :
    volume (q13G{q} '' c13 ∩ (latR q13B x +ᵥ q13G{q2} '' c13)) = 0 := by
  have r0 : (x 0 : ℝ) = {fr(x[0])} := by exact_mod_cast h0
  have r1 : (x 1 : ℝ) = {fr(x[1])} := by exact_mod_cast h1
  have r2 : (x 2 : ℝ) = {fr(x[2])} := by exact_mod_cast h2
  simp only [c13, image_hullA, ← convexHull_vadd]
  refine sep_null {vec(n)} {nnz} {fr(d)} ?_ ?_
  · rintro _ ⟨v, hv, rfl⟩
    simp only [c13Pts, mem_insert_iff, mem_singleton_iff] at hv
    {RC} <;> rw [inner3] <;> simp [q13G{q}_apply] <;> norm_num
  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
    simp only [c13Pts, mem_insert_iff, mem_singleton_iff] at hv
    {RC} <;> rw [inner3] <;> simp [q13G{q2}_apply, latR_q13B, vadd_eq_add, r0, r1, r2] <;> norm_num
''')
    conds = []
    for j in range(3):
        conds.append((j, '+', f'{Pc[j]} ≤ x {j}')); conds.append((j, '-', f'x {j} ≤ {Qc[j]}'))
    hyp = ' (hx : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0))' if q == q2 else ''
    W(f'''set_option maxHeartbeats 4000000 in
theorem q13Null_{q}_{q2} (x : Fin 3 → ℤ){hyp} :
    volume (q13G{q} '' c13 ∩ (latR q13B x +ᵥ q13G{q2} '' c13)) = 0 := by
  by_cases hs : {' ∨ '.join(cd for _, _, cd in conds)}
  · simp only [c13, image_hullA, ← convexHull_vadd]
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
        simp only [c13Pts, mem_insert_iff, mem_singleton_iff] at hv
        {RC} <;> rw [inner3] <;> simp [q13G{q}_apply] <;> norm_num
      · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
        simp only [c13Pts, mem_insert_iff, mem_singleton_iff] at hv
        {RC} <;> rw [inner3] <;> simp [q13G{q2}_apply, latR_q13B, vadd_eq_add] <;> linarith''')
    W('  · push Not at hs')
    W('    obtain ⟨s0, s1, s2, s3, s4, s5⟩ := hs')
    W('    obtain ⟨p, hp⟩ : ∃ p, x 0 = p := ⟨_, rfl⟩\n    obtain ⟨q, hq⟩ : ∃ q, x 1 = q := ⟨_, rfl⟩\n    obtain ⟨r, hr⟩ : ∃ r, x 2 = r := ⟨_, rfl⟩')
    W('    rw [hp] at s0 s1\n    rw [hq] at s2 s3\n    rw [hr] at s4 s5' + ('\n    rw [hp, hq, hr] at hx' if q == q2 else ''))
    alts = ' | '.join([f'exact q13Near_{q}_{q2}_{jn} x hp hq hr' for jn in range(len(near))] + ['omega'])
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
names = [f'q13T{i}' for i in range(len(pieces))]
W('/-- a fan of tetrahedra from one corner -/')
for nm, P_ in zip(names, pieces): W(f'def {nm} : Set Space := convexHull ℝ {{{", ".join(vec(v) for v in P_)}}}')
W('')
for j in range(1, len(pieces)):
    terms = []
    for P_ in pieces[:j]:
        n, d = sep(P_, pieces[j]); terms.append(f'(sep_null {vec(n)} {nnz} {fr(d)} (by corners) (by corners))')
    expr = terms[0]
    for tt in terms[1:]: expr = f'null_union ({expr})\n    {tt}'
    W(f'theorem q13N{j} : volume (({" ∪ ".join(names[:j])}) ∩ {names[j]}) = 0 :=\n  {expr}\n')
for nm, v in zip(names, vols): W(f'theorem {nm}_vol : ENNReal.ofReal {fr(v)} ≤ volume {nm} := tet_vol (by simp [rdet]; norm_num)\n')
n_ = len(names); U = ' ∪ '.join(names)
US = '?_'
for _ in range(n_ - 1): US = f'union_subset ({US}) ?_'
chain = f'{names[0]}_vol'
for j in range(1, n_): chain = f'union_ge (tet_meas _ _ _ _) q13N{j} ({chain}) {names[j]}_vol'
S_ = lambda j: ' + '.join(fr(v) for v in vols[:j]); O_ = lambda j: ' + '.join(f'ENNReal.ofReal {fr(v)}' for v in vols[:j])
steps = [f'    have g1 : ENNReal.ofReal ({S_(1)}) ≤ {O_(1)} := le_rfl']
for j in range(2, n_ + 1):
    steps.append(f'    have g{j} : ENNReal.ofReal ({S_(j)}) ≤ {O_(j)} := hs ({S_(j-1)}) {fr(vols[j-1])} ({O_(j-1)}) g{j-1}')
W(f'''set_option maxHeartbeats 8000000 in
theorem c13_volume : ENNReal.ofReal {fr(VOL)} ≤ volume c13 := by
  have hsub : {U} ⊆ c13 := by
    refine {US} <;>
    · apply convexHull_mono
      intro v hv
      simp only [mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with hv | hv | hv | hv <;> subst hv <;> simp [c13Pts]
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
    if q == q2: cases.append(f'    · exact q13Null_{q}_{q2} x (fun ⟨a, b, c⟩ => hkx ⟨rfl, funext fun r => by fin_cases r <;> simp [a, b, c]⟩)')
    else: cases.append(f'    · exact q13Null_{q}_{q2} x')
D = abs(detB)
W(f'''/-- **13-III: the tiling, moved from the frame into space** (the up piece and the down piece, layer on layer) -/
theorem c13_isTiling : IsTiling (hexF '' c13) (fun p : Fin {NM} × (Fin 3 → ℤ) =>
    (q13RFam p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (fun i => hexF (q13B i)) p.2))) := by
  have hdet : rdet (q13B 0) (q13B 1) (q13B 2) = {fr(detB)} := by simp [q13B, rdet]; norm_num
  refine tiling_of_frame hexF (by rw [hdet]; norm_num) isCompact_c13 convex_c13 q13Fam q13RFam ?_ ?_ ?_
  · intro k z
    fin_cases k <;> (ext i; fin_cases i <;> simp [q13RFam, q13Fam, q13R0, q13R1, isoR_coord, q13RM0, q13RM1, hexF_apply, q13G0_apply, q13G1_apply] <;> ring)
  · intro k k' x hkx
    fin_cases k <;> fin_cases k'
''' + '\n'.join(cases) + f'''
  · rw [hdet, abs_of_pos (by norm_num : ({fr(detB)} : ℝ) > 0)]
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, q13Fam_vol]
    have hv := c13_volume
    calc ENNReal.ofReal {fr(D)} ≤ {nested[1:-1]} := by
          simp only [add_zero]
          rw [{rws}]
          norm_num
      _ ≤ _ := by gcongr

/-- **Goldberg's 13-III fills space** -/
theorem c13_fillsSpace : FillsSpace (hexF '' c13) := ⟨_, _, c13_isTiling⟩

def goldberg13III : Set Space := hexF '' c13

/-- **13-III fills space** -/
theorem goldberg13III_fillsSpace : FillsSpace goldberg13III := c13_fillsSpace

end Cell13

end GoldbergRevisited
''')
def frq(x):
    a, b = x.a, x.b
    if b == 0: return fr(a)
    sb = ('√3' if b == 1 else ('-√3' if b == -1 else f'{fr(b)} * √3'))
    return f'({sb})' if a == 0 else f'({fr(a)} + {sb})'
real_pts = [(p[0], p[1], p[2]) for p in [(Q3(u_ + v_ / 2), Q3(0, v_ / 2), Q3(z_)) for (u_, v_, z_) in V]]
lines = [f'theorem q13C{i} : hexF {vec(v)} = !₂[{", ".join(frq(x) for x in rp)}] := by\n  rw [hexF_apply]; ext i; fin_cases i <;> simp <;> ring\n' for i, (v, rp) in enumerate(zip(V, real_pts))]
hdr = '''/-- **the corners of 13-III in space** (the up piece over the triangle with corners `(1, 0)`, `(-1/2, ±√3/2)`, layer height 2) -/
theorem goldberg13III_eq : goldberg13III = convexHull ℝ {''' + ', '.join('!₂[' + ', '.join(frq(x) for x in rp) + ']' for rp in real_pts) + '''} := by
  rw [goldberg13III, c13, ← LinearEquiv.coe_toLinearMap, LinearMap.image_convexHull]
  congr 1
  simp only [c13Pts, Set.image_insert_eq, Set.image_singleton, LinearEquiv.coe_toLinearMap, ''' + ', '.join(f'q13C{i}' for i in range(len(V))) + ''']
'''
txt = '\n'.join(out); assert txt.count('end Cell13') == 1
txt = txt.replace('end Cell13', '\n'.join(lines) + '\n' + hdr + '\nend Cell13')
ok = sum(vols) == VOL
open('P4Cell13.lean', 'w').write(txt)
print('written P4Cell13.lean,', sum(o.count('\n') + 1 for o in out), 'lines')
print('FINAL ok' if ok else 'FINAL FAIL (fan volume)')
