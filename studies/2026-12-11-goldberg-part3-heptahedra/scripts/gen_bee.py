# 7-XIII and 7-XIII-0 (a third of the skewed double bee-cell): generator of lean/Hepta7XIII.lean.
# Construction of the 5 Dec study (heptahedra.py, bee_cell, c_7XIII, cert_bee), here in Euclidean coordinates
# (s = sqrt 3 exact; in Lean sq3 from Hepta7XXVIII). The regular hexagonal prism of circumradius 1 (vertices v_j at
# angles 60 j degrees) with a bee cap of slope u on top (apex (0,0,H+u); odd vertices at H, even at H-u) and one of
# slope t below, turned by 60 degrees (apex (0,0,-t); odd vertices at t, even at 0). Parameters: 0 < u <= H,
# 0 < t <= H (t = H: 7-XIII-0, the lateral edges at the odd vertices shrink to points).
# The piece: the third of the cell between the half-planes through the axis and v1, v3 (corners P, Q, v1t, v1b, v2t,
# v2b, v3t, v3b). Six pieces per lattice cell: the rotations by 120 degrees about the axis and their images under the
# half-turn about the line x = 1/2, z = H (direction y), which turns the cell over into the next layer.
# Lattice (3/2, s/2, 0), (0, s, 0) and a third vector of height 2H found below (the 5 Dec choices).
import sys, itertools
import numpy as np
from scipy.spatial import ConvexHull
import sympy as sp

H, u, t = sp.symbols('H u t', positive=True)
S3 = sp.sqrt(3); R3 = sp.Rational
def hv(j): return [(1, 0), (R3(1, 2), S3 / 2), (-R3(1, 2), S3 / 2), (-1, 0), (-R3(1, 2), -S3 / 2), (R3(1, 2), -S3 / 2)][j]
def top(j): return H if j % 2 else H - u
def bot(j): return t if j % 2 else 0
PS = [sp.Matrix([0, 0, H + u]), sp.Matrix([0, 0, -t])]
for j in (1, 2, 3):
    x, y = hv(j); PS += [sp.Matrix([x, y, top(j)]), sp.Matrix([x, y, bot(j)])]
CELL = [sp.Matrix([0, 0, H + u]), sp.Matrix([0, 0, -t])] + [sp.Matrix([*hv(j), z]) for j in range(6) for z in (top(j), bot(j))]
Rz = sp.Matrix([[-R3(1, 2), -S3 / 2, 0], [S3 / 2, -R3(1, 2), 0], [0, 0, 1]])
LIN = [sp.eye(3), Rz, sp.simplify(Rz * Rz)]
D1 = sp.Matrix([[-1, 0, 0], [0, 1, 0], [0, 0, -1]]); T1 = sp.Matrix([1, 0, 2 * H])
MOTS = [(M, sp.zeros(3, 1)) for M in LIN] + [(sp.simplify(D1 * M), T1) for M in LIN]
NP = len(MOTS)
SAMPLES = [(Hv, Hv * fu, Hv * ft) for Hv in (0.5, 1.0, 4.0) for fu in (0.05, 0.4, 1.0) for ft in (0.05, 0.5, 1.0)]
def ev(e, p): return float(sp.sympify(e).subs({H: p[0], u: p[1], t: p[2]}))
def valid_le(exprs): return all(ev(e, p) <= 1e-12 for e in exprs for p in SAMPLES)
def nonzero_everywhere(n): return all(any(abs(ev(x, p)) > 1e-9 for x in n) for p in SAMPLES)
def lean(e):
    e = sp.expand(sp.sympify(e))
    return '(' + sp.sstr(e).replace('**', '^').replace('sqrt(3)', 'sq3') + ')'
def vec(p): return '!₂[' + ', '.join(lean(x)[1:-1] for x in p) + ']'
HINTS = ('hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), '
         'mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), '
         'mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, '
         'congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul')
def sepcheck(N, c, A, B):
    return (nonzero_everywhere(N) and valid_le([sp.expand(sum(N[r] * p[r] for r in range(3)) - c) for p in A])
            and valid_le([sp.expand(c - sum(N[r] * p[r] for r in range(3))) for p in B]))
def nzterm(N):
    for r in range(3):
        if N[r].is_number and N[r] != 0 and N[r].is_rational: return f'(ne_zero_of_coord {r} (by simp))'
    for r in range(3):
        vals = [ev(N[r], p) for p in SAMPLES]
        if all(v > 1e-9 for v in vals): return f'(ne_zero_of_coord {r} (ne_of_gt (by simp; nlinarith [{HINTS}])))'
        if all(v < -1e-9 for v in vals): return f'(ne_zero_of_coord {r} (ne_of_lt (by simp; nlinarith [{HINTS}])))'
    raise AssertionError(('no coordinate of fixed sign', N))
def facets(PL):
    P = np.array([[ev(x, (1.0, 0.4, 0.5)) for x in p] for p in PL]); hull = ConvexHull(P); out = []; seen = set()
    for eq in hull.equations:
        key = tuple(np.round(eq, 9))
        if key in seen: continue
        seen.add(key)
        idx = [i for i, p in enumerate(P) if abs(eq[:3] @ p + eq[3]) < 1e-9]
        i, j, k = idx[:3]
        n = list((PL[j] - PL[i]).cross(PL[k] - PL[i]))
        if sum(ev(n[r], (1.0, 0.4, 0.5)) * eq[r] for r in range(3)) < 0: n = [-x for x in n]
        out.append([sp.expand(x) for x in n])
    return out
SARR = np.array(SAMPLES)
def num(e):
    f = sp.lambdify((H, u, t), sp.sympify(e), 'numpy')
    v = f(SARR[:, 0], SARR[:, 1], SARR[:, 2])
    return np.broadcast_to(np.asarray(v, float), (len(SAMPLES),))
def numpts(A): return np.stack([np.stack([num(x) for x in p], 1) for p in A], 1)   # samples x points x 3
def find_sep(cands, A, B, An=None, Bn=None):
    """numeric search over the samples; the offset is the value at a corner of A (or B) that is extreme at every sample"""
    An = numpts(A) if An is None else An; Bn = numpts(B) if Bn is None else Bn
    for n in cands:
        Nn0 = np.stack([num(x) for x in n], 1)
        if np.any(np.max(np.abs(Nn0), 1) < 1e-9): continue
        for sgn in (1, -1):
            Nn = sgn * Nn0
            va = np.einsum('sk,spk->sp', Nn, An); vb = np.einsum('sk,spk->sp', Nn, Bn)
            ma = va.max(1); mb = vb.min(1)
            if np.any(ma > mb + 1e-9): continue
            N = [sp.expand(sgn * x) for x in n]
            for i in range(va.shape[1]):
                if np.all(np.abs(va[:, i] - ma) < 1e-9):
                    return N, sp.expand(sum(N[r] * A[i][r] for r in range(3)))
            for j in range(vb.shape[1]):
                if np.all(np.abs(vb[:, j] - mb) < 1e-9):
                    return N, sp.expand(sum(N[r] * B[j][r] for r in range(3)))
    return None
pieces = [[sp.expand(M * p + tt) for p in PS] for M, tt in MOTS]
FPIECE = facets(PS); FCELL = facets(CELL)
PN = [numpts(P) for P in pieces]
CANDS = []
for M, _ in MOTS:
    for n in FPIECE + FCELL: CANDS.append([sp.expand(x) for x in M * sp.Matrix(n)])
CANDS += [[0, 0, 1]]
# slab functionals of the box of both cells: y in [-s/2, s/2], s x + y and s x - y in [-s, 2s], z in [-t, 2H + t]
TH = {'a': (2, 0), 'b': (R3(1, 2), S3 / 2), 'c': (R3(1, 2), -S3 / 2)}
def lat(th, x): return sp.Matrix([R3(3, 2) * x[0] + th[0] * x[2], S3 / 2 * x[0] + S3 * x[1] + th[1] * x[2], 2 * H * x[2]])
def farconds(th):
    # integer forms of the shift of each functional (in units of s/2 for y, of s for the others) and the widths
    cy = (1, 2, sp.nsimplify(2 * th[1] / S3)); cp = (2, 1, sp.nsimplify(S3 * th[0] + th[1]) / S3); cm = (1, -1, sp.nsimplify((S3 * th[0] - th[1]) / S3))
    return [(cy, 2), (cp, 3), (cm, 3)]
def is_far(th, x):
    if abs(x[2]) >= 2: return True
    return any(abs(c[0] * x[0] + c[1] * x[1] + c[2] * x[2]) >= wd for c, wd in farconds(th))
def run(th):
    cases = {}; fail = []
    rng = range(-4, 5)
    near = [x for x in itertools.product(rng, rng, (-1, 0, 1)) if not is_far(th, x)]
    for k in range(NP):
        for kk in range(NP):
            out = []
            for x in near:
                if k == kk and x == (0, 0, 0): continue
                B = [sp.expand(p + lat(th, x)) for p in pieces[kk]]
                f = find_sep(CANDS, pieces[k], B, PN[k])
                if f is None: fail.append((k, kk, x)); continue
                out.append((x, f))
            cases[(k, kk)] = out
    return near, cases, fail

if __name__ == '__main__':
    import pickle
    if sys.argv[1] == 'pilot':
        P1 = np.array([[ev(x, (1.0, 0.4, 0.5)) for x in p] for p in CELL])
        print('cell volume', ConvexHull(P1).volume, 'expected 3 s H / 2 =', 3 * 3 ** 0.5 / 2)
        for key, th in TH.items():
            near, cases, fail = run(th)
            print(key, 'near', len(near), 'cases', sum(len(v) for v in cases.values()), 'fail', len(fail), fail[:4])

def lean_file(OUT):
    th = TH['a']
    near, cases, fail = run(th)
    assert not fail, fail
    NC = len(PS); PT = [vec(p) for p in PS]; rc = ' | '.join(['rfl'] * NC)
    HY = '(hu : 0 < u) (ht : 0 < t) (huH : u ≤ H) (htH : t ≤ H)'
    HA = 'hu ht huH htH'
    NLH = f'first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [{HINTS}]'
    L = []; w = L.append
    w('''module

public import GoldbergRevisited.Hepta7XXVIII

@[expose] public section

/-!
# Goldberg's 7-XIII and 7-XIII-0 (a third of the skewed double bee-cell): every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-XIII ("1/3 of skewed double
bee-cell", F36, 13 edges) and 7-XIII-0 ("1/3 of skewed double bee-cell, 1/2 of space-filling octahedron", F44,
11 edges). Construction of the 5 Dec study, in Euclidean coordinates with `sq3 = Real.sqrt 3` exact.

**The cell**: the regular hexagonal prism of circumradius 1 with a bee cap of slope `u` on top (apex `(0, 0, H + u)`,
odd vertices at height `H`, even vertices at `H - u`) and one of slope `t` below, turned by 60 degrees (apex
`(0, 0, -t)`, odd vertices at `t`, even at `0`); `0 < u <= H`, `0 < t <= H`. **The piece** `bee H u t`: the third of
the cell between the half-planes through the axis and the vertices `v1`, `v3`. `t = H` is 7-XIII-0 (the lateral edges
at `v1` and `v3` shrink to points).

* `bee_isTiling`: six pieces per lattice cell (the rotations by 120 degrees about the axis, and their images under the
  half-turn about the line `x = 1/2`, `z = H`, which turns the cell over into the next layer, where the caps of equal
  slope interlock); lattice `(3/2, sq3/2, 0)`, `(0, sq3, 0)`, `(2, 0, 2H)`. Far translates by the slabs of the box of the
  two cells (`bee_far`); the near ones by generated planes (`scripts/gen_bee.py`); the volume by cones from the apex.
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section BeeCell

variable (H u t : ℝ)
''')
    w('/-- the corners of the third of the skewed double bee-cell -/')
    w('def beePts : Set Space :=')
    w('  {' + ', '.join(PT[:4]) + ',\n    ' + ', '.join(PT[4:]) + '}')
    w('/-- **the third of the skewed double bee-cell** -/')
    w('def bee : Set Space := convexHull ℝ (beePts H u t)')
    w('theorem isCompact_bee : IsCompact (bee H u t) := by')
    w('  have h : (beePts H u t).Finite := by unfold beePts; exact Set.toFinite _')
    w('  exact h.isCompact_convexHull (𝕜 := ℝ)')
    w('theorem convex_bee : Convex ℝ (bee H u t) := convex_convexHull ℝ _')
    w('')
    for k, (M, tt) in enumerate(MOTS):
        rows = ', '.join('![' + ', '.join(lean(x)[1:-1] for x in M.row(r)) + ']' for r in range(3))
        tv = vec(tt)
        if 'H' not in tv: tv = tv[:-1] + ' + 0 * H]'
        w(f'noncomputable def beeM{k} : Fin 3 → Fin 3 → ℝ := ![{rows}]')
        w(f'theorem beeM{k}_ortho : OrthoR beeM{k} := by')
        w(f'  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [beeM{k}] <;> ring_nf <;> nlinarith [sq3_mul]')
        w(f'noncomputable def bm{k} : Space ≃ᵃⁱ[ℝ] Space := isoR beeM{k} beeM{k}_ortho {tv}')
    w('noncomputable def beeFam : Fin 6 → Space ≃ᵃⁱ[ℝ] Space := ![' + ', '.join(f'bm{k} H' for k in range(NP)) + ']')
    w('''
/-- the lattice of the two-layer bee comb -/
noncomputable def beeB : Fin 3 → Space := ![!₂[3 / 2, sq3 / 2, 0], !₂[0, sq3, 0], !₂[2, 0, 2 * H]]

/-- the cell's hexagonal prism -/
def InBee0 (z : Space) : Prop :=
  -(sq3 / 2) ≤ z 1 ∧ z 1 ≤ sq3 / 2 ∧ -sq3 ≤ sq3 * z 0 + z 1 ∧ sq3 * z 0 + z 1 ≤ sq3 ∧ -sq3 ≤ sq3 * z 0 - z 1 ∧
    sq3 * z 0 - z 1 ≤ sq3 ∧ -t ≤ z 2 ∧ z 2 ≤ H + u

/-- the box of the two cells of one lattice cell -/
def InBee (z : Space) : Prop :=
  -(sq3 / 2) ≤ z 1 ∧ z 1 ≤ sq3 / 2 ∧ -sq3 ≤ sq3 * z 0 + z 1 ∧ sq3 * z 0 + z 1 ≤ 2 * sq3 ∧ -sq3 ≤ sq3 * z 0 - z 1 ∧
    sq3 * z 0 - z 1 ≤ 2 * sq3 ∧ -t ≤ z 2 ∧ z 2 ≤ 2 * H + t

variable {H u t}
''')
    for k, (M, tt) in enumerate(MOTS):
        zs = sp.Matrix(sp.symbols('z0 z1 z2')); img = M * zs + tt
        rs = ', '.join(lean(img[r])[1:-1].replace('z0', 'z 0').replace('z1', 'z 1').replace('z2', 'z 2') for r in range(3))
        w(f'theorem bm{k}_apply (z : Space) : bm{k} H z = !₂[{rs}] := by')
        w(f'  ext i; fin_cases i <;> simp [bm{k}, isoR_coord, beeM{k}] <;> ring')
    w(f'''
theorem latR_beeB (x : Fin 3 → ℤ) :
    latR (beeB H) x = !₂[3 / 2 * (x 0 : ℝ) + 2 * (x 2 : ℝ), sq3 / 2 * (x 0 : ℝ) + sq3 * (x 1 : ℝ), 2 * H * (x 2 : ℝ)] := by
  ext i; fin_cases i <;> simp [latR, beeB, Fin.sum_univ_three] <;> ring

set_option maxHeartbeats 4000000 in
theorem bee_box {HY} : ∀ w ∈ bee H u t, InBee0 H u t w := by
  have key : ∀ (N : Space) (c : ℝ), (∀ v ∈ beePts H u t, inner ℝ N v ≤ c) → ∀ z ∈ bee H u t, inner ℝ N z ≤ c :=
    fun N c h => hull_inner_le h
  have pts : ∀ (n₀ n₁ n₂ c : ℝ), (∀ v ∈ beePts H u t, n₀ * v 0 + n₁ * v 1 + n₂ * v 2 ≤ c) →
      ∀ z ∈ bee H u t, n₀ * z 0 + n₁ * z 1 + n₂ * z 2 ≤ c := by
    intro n₀ n₁ n₂ c h z hz
    have := key !₂[n₀, n₁, n₂] c (fun v hv => by simpa [inner3] using h v hv) z hz
    simpa [inner3] using this
  have corners : ∀ v ∈ beePts H u t, InBee0 H u t v := by
    intro v hv
    simp only [beePts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with {rc} <;>
      simp only [InBee0] <;> refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;> nlinarith [{HINTS}]
  intro z hz
  have b1 := pts 0 (-1) 0 (sq3 / 2) (fun v hv => by obtain ⟨h, _, _, _, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b2 := pts 0 1 0 (sq3 / 2) (fun v hv => by obtain ⟨_, h, _, _, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b3 := pts (-sq3) (-1) 0 sq3 (fun v hv => by obtain ⟨_, _, h, _, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b4 := pts sq3 1 0 sq3 (fun v hv => by obtain ⟨_, _, _, h, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b5 := pts (-sq3) 1 0 sq3 (fun v hv => by obtain ⟨_, _, _, _, h, _, _, _⟩ := corners v hv; linarith) z hz
  have b6 := pts sq3 (-1) 0 sq3 (fun v hv => by obtain ⟨_, _, _, _, _, h, _, _⟩ := corners v hv; linarith) z hz
  have b7 := pts 0 0 (-1) t (fun v hv => by obtain ⟨_, _, _, _, _, _, h, _⟩ := corners v hv; linarith) z hz
  have b8 := pts 0 0 1 (H + u) (fun v hv => by obtain ⟨_, _, _, _, _, _, _, h⟩ := corners v hv; linarith) z hz
  refine ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩
''')
    for k in range(NP):
        w('set_option maxHeartbeats 2000000 in')
        w(f'theorem bm{k}_box {HY} : ∀ z ∈ bm{k} H \'\' bee H u t, InBee H t z := by')
        w(f'  rintro _ ⟨w, hw, rfl⟩')
        w(f'  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := bee_box {HA} w hw')
        w(f'  simp only [InBee, bm{k}_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>')
        w(f'    nlinarith [sq3_mul, sq3_pos, hu, ht, huH, htH, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,')
        w(f'      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le,')
        w(f'      mul_le_mul_of_nonneg_left b3 sq3_pos.le, mul_le_mul_of_nonneg_left b4 sq3_pos.le,')
        w(f'      mul_le_mul_of_nonneg_left b5 sq3_pos.le, mul_le_mul_of_nonneg_left b6 sq3_pos.le]')
    w(f'''
theorem beeFam_box {HY} (k : Fin 6) : ∀ z ∈ beeFam H k '' bee H u t, InBee H t z := by
  fin_cases k
''' + '\n'.join(f'  · exact bm{k}_box {HA}' for k in range(NP)) + '\n')
    # far conditions for th = (2, 0): y: |x0 + 2 x1| >= 2; s x + y: |2 x0 + x1 + 2 x2| >= 3; s x - y: |x0 - x1 + 2 x2| >= 3
    FARD = '2 ≤ x 2 ∨ x 2 ≤ -2 ∨ 2 ≤ x 0 + 2 * x 1 ∨ x 0 + 2 * x 1 ≤ -2 ∨ 3 ≤ 2 * x 0 + x 1 + 2 * x 2 ∨ 2 * x 0 + x 1 + 2 * x 2 ≤ -3 ∨ 3 ≤ x 0 - x 1 + 2 * x 2 ∨ x 0 - x 1 + 2 * x 2 ≤ -3'
    assert farconds(th) == [((1, 2, 0), 2), ((2, 1, 2), 3), ((1, -1, 2), 3)], farconds(th)
    w(f'''set_option maxHeartbeats 2000000 in
/-- **far translates of the box of the two cells are separated** -/
theorem bee_far {HY} {{A B : Set Space}} (hA : ∀ z ∈ A, InBee H t z) (hB : ∀ z ∈ B, InBee H t z)
    {{x : Fin 3 → ℤ}} (hfar : {FARD}) : volume (A ∩ (latR (beeB H) x +ᵥ B)) = 0 := by
  have hc : (0 : ℝ) ≤ 2 * H := by linarith
  have hs := sq3_pos
  rcases hfar with h | h | h | h | h | h | h | h
  · have hr : (2 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := 2 * H + t) (ne_zero_of_coord 2 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, _, _, _, h8⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, _, _, h7, _⟩ := hB w hw
      simp [inner3, latR_beeB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hc]
  · have hr : (x 2 : ℝ) ≤ -2 := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := t) (ne_zero_of_coord 2 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, _, _, h7, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, _, _, _, h8⟩ := hB w hw
      simp [inner3, latR_beeB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hc]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + 2 * (x 1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := sq3 / 2) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, h2, _, _, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨h1, _, _, _, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_beeB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le]
  · have hr : (x 0 : ℝ) + 2 * (x 1 : ℝ) ≤ -2 := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := sq3 / 2) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨h1, _, _, _, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, h2, _, _, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_beeB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le]
  · have hr : (3 : ℝ) ≤ 2 * (x 0 : ℝ) + (x 1 : ℝ) + 2 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[sq3, 1, 0]) (c := 2 * sq3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, h4, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, h3, _, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_beeB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
  · have hr : 2 * (x 0 : ℝ) + (x 1 : ℝ) + 2 * (x 2 : ℝ) ≤ -3 := by exact_mod_cast h
    refine null_of_sides (N := !₂[-sq3, -1, 0]) (c := sq3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, h3, _, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, h4, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_beeB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
  · have hr : (3 : ℝ) ≤ (x 0 : ℝ) - (x 1 : ℝ) + 2 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[sq3, -1, 0]) (c := 2 * sq3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, _, h6, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, h5, _, _, _⟩ := hB w hw
      simp [inner3, latR_beeB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
  · have hr : (x 0 : ℝ) - (x 1 : ℝ) + 2 * (x 2 : ℝ) ≤ -3 := by exact_mod_cast h
    refine null_of_sides (N := !₂[-sq3, 1, 0]) (c := sq3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, h5, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, _, h6, _, _⟩ := hB w hw
      simp [inner3, latR_beeB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
''')
    BASE = L; PAIRS = {(k, kk): [] for k in range(NP) for kk in range(NP)}
    for (k, kk), nr in cases.items():
        w = PAIRS[(k, kk)].append
        same = k == kk
        # one lemma per near translate: each has its own heartbeat budget and they elaborate in parallel
        for q, ((X, Y, Z), (N, c)) in enumerate(nr):
            w('set_option maxHeartbeats 8000000 in')
            w(f'theorem bee_near_{k}_{kk}_{q} {HY} :')
            w(f'    volume (bm{k} H \'\' bee H u t ∩ (({vec(lat(th, (X, Y, Z)))} : Space) +ᵥ bm{kk} H \'\' bee H u t)) = 0 := by')
            w('  simp only [bee, image_hull, ← convexHull_vadd]')
            w(f'  refine sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzterm(N)} {lean(c)} ?_ ?_')
            w('  · rintro _ ⟨v, hv, rfl⟩')
            w('    simp only [beePts, mem_insert_iff, mem_singleton_iff] at hv')
            w(f'    rcases hv with {rc} <;> rw [inner3] <;> simp [bm{k}_apply] <;> {NLH}')
            w('  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩')
            w('    simp only [beePts, mem_insert_iff, mem_singleton_iff] at hv')
            w(f'    rcases hv with {rc} <;> rw [inner3] <;> simp [bm{kk}_apply, vadd_eq_add] <;> {NLH}')
            w('')
        for q, ((X, Y, Z), _) in enumerate(nr):
            w(f'theorem bee_nearx_{k}_{kk}_{q} {HY} (x : Fin 3 → ℤ) (h0 : x 0 = {X}) (h1 : x 1 = {Y}) (h2 : x 2 = {Z}) :')
            w(f'    volume (bm{k} H \'\' bee H u t ∩ (latR (beeB H) x +ᵥ bm{kk} H \'\' bee H u t)) = 0 := by')
            w('  rw [show latR (beeB H) x = (' + vec(lat(th, (X, Y, Z))) + ' : Space) by rw [latR_beeB, h0, h1, h2]; ext i; fin_cases i <;> simp <;> ring]')
            w(f'  exact bee_near_{k}_{kk}_{q} {HA}')
            w('')
        w('set_option maxHeartbeats 8000000 in')
        w(f'theorem bee_null_{k}_{kk} {HY} (x : Fin 3 → ℤ)' + (' (hx : x ≠ 0)' if same else '') + ' :')
        w(f'    volume (bm{k} H \'\' bee H u t ∩ (latR (beeB H) x +ᵥ bm{kk} H \'\' bee H u t)) = 0 := by')
        if same:
            w('  have hx\' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨a, b, c⟩ => hx (funext fun r => by fin_cases r <;> simp [a, b, c])')
        w(f'  by_cases hfar : {FARD}')
        w(f'  · exact bee_far {HA} (bm{k}_box {HA}) (bm{kk}_box {HA}) hfar')
        w('  obtain ⟨a, ha⟩ : ∃ a, x 0 = a := ⟨_, rfl⟩')
        w('  obtain ⟨b, hb⟩ : ∃ b, x 1 = b := ⟨_, rfl⟩')
        w('  obtain ⟨c, hc⟩ : ∃ c, x 2 = c := ⟨_, rfl⟩')
        w('  rw [ha, hb, hc] at hfar' + (' hx\'' if same else ''))
        w('  have ba0 : -3 ≤ a := by omega')
        w('  have ba1 : a ≤ 3 := by omega')
        w('  have bb0 : -1 ≤ b := by omega')
        w('  have bb1 : b ≤ 1 := by omega')
        w('  have bc0 : -1 ≤ c := by omega')
        w('  have bc1 : c ≤ 1 := by omega')
        tries = ' | '.join(f'exact bee_nearx_{k}_{kk}_{q} {HA} x ha hb hc' for q in range(len(nr)))
        w(f'  interval_cases c <;> interval_cases a <;> interval_cases b <;> first | omega | {tries}')
        w('')
    w = BASE.append
    # volume: cones from the apex (corner 0)
    P1 = np.array([[ev(x, (1.0, 0.4, 0.5)) for x in p] for p in PS]); hull = ConvexHull(P1)
    tets = []
    for tri in hull.simplices:
        if 0 in tri: continue
        i, j, k = [int(x) for x in tri]
        Dt = sp.expand((PS[i] - PS[0]).dot((PS[j] - PS[i]).cross(PS[k] - PS[j])))
        if Dt == 0: continue
        vals = num(Dt)
        if np.all(vals <= 1e-12): sg = -1
        elif np.all(vals >= -1e-12): sg = 1
        else: raise AssertionError(('sign', tri, Dt))
        tets.append(([0, i, j, k], Dt, sg))
    total = sp.expand(sum(sg * Dt for _, Dt, sg in tets) / 6)
    target = sp.expand(3 * S3 * H / 2 / 3)
    assert sp.simplify(total - target) == 0, (total, target)
    cpl = []
    for i, j in itertools.combinations(range(1, NC), 2):
        n = [sp.expand(x) for x in (PS[i] - PS[0]).cross(PS[j] - PS[0])]
        if all(x == 0 for x in n): continue
        cpl.append(n)
    tsep = {}
    for i, j in itertools.combinations(range(len(tets)), 2):
        A = [PS[q] for q in tets[i][0]]; B = [PS[q] for q in tets[j][0]]
        f = find_sep(cpl, A, B); assert f, ('tet', i, j)
        tsep[(i, j)] = f
    for i, (tq, Dt, sg) in enumerate(tets):
        w(f'def beeT{i} (H u t : ℝ) : Set Space := convexHull ℝ {{{", ".join(PT[q] for q in tq)}}}')
    w('')
    VOL = lean(target)
    TV = f'(by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> {NLH})'
    w('set_option maxHeartbeats 8000000 in')
    w(f'theorem bee_volume {HY} : ENNReal.ofReal {VOL} ≤ volume (bee H u t) := by')
    for i in range(len(tets)):
        w(f'  have tsub{i} : beeT{i} H u t ⊆ bee H u t := by')
        w(f'    unfold beeT{i}; apply convexHull_min _ (convex_bee H u t)')
        w(f'    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv')
        w(f'    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [beePts])')
    expr = 'tsub0'
    for i in range(1, len(tets)): expr = f'union_subset ({expr}) tsub{i}'
    w('  have hsub : ' + ' ∪ '.join(f'beeT{i} H u t' for i in range(len(tets))) + ' ⊆ bee H u t :=')
    w('    ' + expr)
    for i, (tq, Dt, sg) in enumerate(tets):
        absl = 'abs_of_nonneg' if sg == 1 else 'abs_of_nonpos'
        w(f'  have v{i} : ENNReal.ofReal {lean(sg * Dt / 6)} ≤ volume (beeT{i} H u t) := tet_vol (by')
        w(f'    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, {absl} (by nlinarith [{HINTS}])]; nlinarith [{HINTS}])')
    for j in range(1, len(tets)):
        parts = []
        for i in range(j):
            N, c0 = tsep[(i, j)]
            parts.append(f'(sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzterm(N)} {lean(c0)} {TV} {TV})')
        e = parts[0]
        for q in parts[1:]: e = f'(null_union {e} {q})'
        w(f'  have n{j} : volume ((' + ' ∪ '.join(f'beeT{i} H u t' for i in range(j)) + f') ∩ beeT{j} H u t) = 0 := {e}')
    w('  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=')
    w('    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)')
    Vs = [lean(sg * Dt / 6) for _, Dt, sg in tets]
    w(f'  have hsum : ENNReal.ofReal {VOL} ≤ ' + ' + '.join(f'ENNReal.ofReal {v}' for v in Vs) + ' := by')
    w(f'    rw [show {VOL} = ' + ' + '.join(Vs) + ' by ring]')
    e = 'le_rfl'
    for _ in range(len(tets) - 1): e = f'hs _ _ _ ({e})'
    w(f'    exact {e}')
    w('  refine hsum.trans (le_trans ?_ (measure_mono hsub))')
    e = 'v0'
    for j in range(1, len(tets)): e = f'(union_ge (tet_meas _ _ _ _) n{j} {e} v{j})'
    w(f'  exact {e}')
    w('')
    sumexpr = ''.join(f'{VOL} + (' for _ in range(NP)) + '0' + ')' * NP
    chain = 'hv0'
    for _ in range(NP): chain = f'(hs _ _ _ _ hv {chain})'
    FIN = []; w = FIN.append
    w(f'''/-- **the tiling of the third of the skewed double bee-cell** -/
theorem bee_isTiling {HY} :
    IsTiling (bee H u t) (fun p : Fin 6 × (Fin 3 → ℤ) =>
      (beeFam H p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (beeB H) p.2))) := by
  have hdet : rdet (beeB H 0) (beeB H 1) (beeB H 2) = 6 * {VOL} := by
    simp [beeB, rdet]; ring
  have hpos : 0 < 6 * {VOL} := by nlinarith [sq3_pos, mul_pos hu sq3_pos]
  refine tiling_of_cells (b := beeB H) (by rw [hdet]; exact hpos.ne') (isCompact_bee H u t) (convex_bee H u t) (beeFam H) ?_ ?_
  · intro k k' x hkx
    fin_cases k <;> fin_cases k\'''')
    for k in range(NP):
        for kk in range(NP):
            if k == kk: w(f'    · exact bee_null_{k}_{kk} {HA} x (fun h => hkx ⟨rfl, h⟩)')
            else: w(f'    · exact bee_null_{k}_{kk} {HA} x')
    w(f'''  · rw [hdet, abs_of_pos hpos]
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, volume_isometry_image]
    have hv := bee_volume {HA}
    have hs : ∀ (x y : ℝ) (z w : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal y ≤ w →
        ENNReal.ofReal (x + y) ≤ z + w := fun x y z w h1 h2 => ENNReal.ofReal_add_le.trans (add_le_add h1 h2)
    have hv0 : ENNReal.ofReal 0 ≤ (0 : ENNReal) := by simp
    rw [show 6 * {VOL} = {sumexpr} by ring]
    exact {chain[1:-1]}

variable (H u t) in
/-- **Goldberg's 7-XIII**: a third of the skewed double bee-cell (prism height `H`, cap slopes `u` above, `t` below) -/
def goldberg7XIII : Set Space := bee H u t

variable (H u) in
/-- **Goldberg's 7-XIII-0**: 7-XIII with the lower cap slope equal to the height (`t = H`) -/
def goldberg7XIII0 : Set Space := bee H u H

theorem goldberg7XIII_fillsSpace {HY} : FillsSpace (goldberg7XIII H u t) :=
  ⟨_, _, bee_isTiling {HA}⟩

theorem goldberg7XIII0_fillsSpace (hu : 0 < u) (huH : u ≤ H) : FillsSpace (goldberg7XIII0 H u) :=
  ⟨_, _, bee_isTiling hu (by linarith) huH le_rfl⟩

end BeeCell

end GoldbergRevisited''')
    import os
    D = os.path.dirname(OUT) or '.'
    HDR = lambda imps, doc: ('module\n\n' + ''.join(f'public import GoldbergRevisited.{m}\n' for m in imps) +
        '\n@[expose] public section\n\n/-! ' + doc + ' -/\n\nnamespace GoldbergRevisited\n\nopen Set MeasureTheory\nopen scoped Pointwise\n\n'
        'section BeeCell\n\nvariable {H u t : ℝ}\n\n')
    END = '\nend BeeCell\n\nend GoldbergRevisited\n'
    open(f'{D}/Hepta7XIII.lean', 'w').write('\n'.join(BASE) + '\n' + END)
    for (k, kk) in PAIRS:
        open(f'{D}/Hepta7XIIIp{k}{kk}.lean', 'w').write(HDR(['Hepta7XIII'], f'7-XIII: piece {k} against the near translates of piece {kk} (generated by `scripts/gen_bee.py`)') + '\n'.join(PAIRS[(k, kk)]) + '\n' + END)
    open(f'{D}/Hepta7XIIIT.lean', 'w').write(HDR([f'Hepta7XIIIp{k}{kk}' for (k, kk) in PAIRS], '7-XIII and 7-XIII-0: the tiling (generated by `scripts/gen_bee.py`)') + '\n'.join(FIN).replace('\nend BeeCell\n\nend GoldbergRevisited', '') + '\n' + END)
    print('lines', len(L), 'near cases', sum(len(v) for v in cases.values()), 'tets', len(tets), file=sys.stderr)

if __name__ == '__main__' and sys.argv[1] == 'lean':
    lean_file(sys.argv[2])
