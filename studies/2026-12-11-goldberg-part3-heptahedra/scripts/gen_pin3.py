# 7-XXIX and 7-XXIX-1 (pinwheel division of the equilateral triangular prism): generator of lean/Hepta7XXIX.lean.
# s = sqrt 3 exact (sympy sqrt(3); in Lean sq3 = Real.sqrt 3 from Hepta7XXVIII). Height normalised to 1 (the stretch
# along z commutes with the motions). Triangle of circumradius 1: c = (1, 0), c1 = (-1/2, s/2), cm = (-1/2, -s/2).
# Piece corners (the same recipe as the square and hexagonal pinwheels):
#   q1 = c + f (c1 - c), X = cm + f (c - cm) at z = -1, O, c at z = 0, q2 = c + f (cm - c) at z = 1,
#   c, q1, X, O at z = -1 - g (g = 0: 7-XXIX; g > 0: 7-XXIX-1).
# 6 pieces per prism: the 3 rotations by 120 degrees about the z-axis and their half-turns about the x-axis.
# The triangular prisms tile in two orientations: the second prism is the half-turn of the first about the vertical
# line through the midpoint (1/4, s/4) of the edge c c1. 12 motions; the two prisms make the rhombic prism over
# cm, c, (1, s), c1, a cell of the lattice (3/2, s/2, 0), (0, s, 0), (0, 0, 2 + 2g) (the lattice of 7-XXVIII).
import sys, itertools
import numpy as np
from scipy.spatial import ConvexHull
import sympy as sp

f, g = sp.symbols('f g', real=True)
S3 = sp.sqrt(3)
def corners(f, g, s=S3):
    c = (1, 0); c1 = (-sp.Rational(1, 2), s / 2); cm = (-sp.Rational(1, 2), -s / 2)
    q1 = (c[0] + f * (c1[0] - c[0]), c[1] + f * (c1[1] - c[1]))
    X = (cm[0] + f * (c[0] - cm[0]), cm[1] + f * (c[1] - cm[1]))
    q2 = (c[0] + f * (cm[0] - c[0]), c[1] + f * (cm[1] - c[1]))
    return [(q1[0], q1[1], -1), (X[0], X[1], -1), (0, 0, 0), (1, 0, 0), (q2[0], q2[1], 1),
            (1, 0, -1 - g), (q1[0], q1[1], -1 - g), (X[0], X[1], -1 - g), (0, 0, -1 - g)]
def ncorners(fv, gv):
    return np.array([[float(sp.sympify(x).subs({f: fv, g: gv})) for x in p] for p in corners(f, g)], float)
PS = [sp.Matrix(p) for p in corners(f, g)]
R = sp.Matrix([[-sp.Rational(1, 2), -S3 / 2, 0], [S3 / 2, -sp.Rational(1, 2), 0], [0, 0, 1]])
S = sp.Matrix([[1, 0, 0], [0, -1, 0], [0, 0, -1]])
D = sp.Matrix([[-1, 0, 0], [0, -1, 0], [0, 0, 1]])
TT = sp.Matrix([sp.Rational(1, 2), S3 / 2, 0])
Z = sp.Matrix([0, 0, 0])
LIN = [sp.simplify(R ** k) for k in range(3)] + [sp.simplify(S * R ** k) for k in range(3)]
MOTS = [(M, Z) for M in LIN] + [(sp.simplify(D * M), TT) for M in LIN]
NP = len(MOTS)
SAMPLES = [(fv, gv) for fv in (0.0, 0.02, 0.1, 0.25, 0.4, 0.49, 0.5) for gv in (0.0, 0.3, 1.0, 5.0)]
def ev(e, fv, gv): return float(sp.sympify(e).subs({f: fv, g: gv}))
def valid_le(exprs): return all(ev(e, fv, gv) <= 1e-12 for e in exprs for fv, gv in SAMPLES)
def nonzero_everywhere(n): return all(any(abs(ev(x, fv, gv)) > 1e-9 for x in n) for fv, gv in SAMPLES)
def dropg(n):
    """divide out common factors g and f (normals that vanish at g = 0 or f = 0 only through such a factor)"""
    n = [sp.expand(x) for x in n]
    for v in (g, f):
        while all(sp.expand(x.subs(v, 0)) == 0 for x in n) and any(x != 0 for x in n):
            n = [sp.expand(sp.cancel(x / v)) for x in n]
    return n
def facets_sym():
    P = ncorners(0.25, 0.5); hull = ConvexHull(P); out = []; seen = set()
    for eq in hull.equations:
        key = tuple(np.round(eq, 9))
        if key in seen: continue
        seen.add(key)
        idx = [i for i, p in enumerate(P) if abs(eq[:3] @ p + eq[3]) < 1e-9]
        i, j, k = idx[:3]
        n = list((PS[j] - PS[i]).cross(PS[k] - PS[i]))
        if sum(ev(n[r], 0.25, 0.5) * eq[r] for r in range(3)) < 0: n = [-x for x in n]
        out.append((dropg(n), idx))
    return out
def lean(e):
    e = sp.expand(sp.sympify(e))
    t = sp.sstr(e).replace('**', '^').replace('sqrt(3)', 'sq3')
    return '(' + t + ')'
def vec(p): return '!₂[' + ', '.join(lean(x)[1:-1] for x in p) + ']'
HINTS = ('mul_nonneg hf0 hg, mul_nonneg hf1 hg, mul_nonneg hf0 hf1, mul_nonneg (mul_nonneg hf0 hf1) hg, '
         'mul_nonneg (mul_nonneg hf0 hf0) hg, sq_nonneg f, sq_nonneg (1 - 2 * f), '
         'sq3_mul, sq3_pos, sq3_lo, sq3_hi, '
         'mul_nonneg hf0 sq3_pos.le, mul_nonneg hf1 sq3_pos.le, mul_nonneg hg sq3_pos.le, '
         'mul_nonneg (mul_nonneg hf0 hg) sq3_pos.le, mul_nonneg (mul_nonneg hf1 hg) sq3_pos.le, '
         'mul_nonneg (mul_nonneg hf0 hf1) sq3_pos.le, '
         'congrArg (· * f) sq3_mul, congrArg (· * g) sq3_mul, congrArg (· * (f * g)) sq3_mul, congrArg (· * (f * f)) sq3_mul')
def sepcheck(N, c, A, B):
    return (nonzero_everywhere(N) and valid_le([sp.expand(sum(N[r] * p[r] for r in range(3)) - c) for p in A])
            and valid_le([sp.expand(c - sum(N[r] * p[r] for r in range(3))) for p in B]))
def nzterm(N):
    for r in range(3):
        if N[r].is_number and N[r] != 0 and N[r].is_rational: return f'(ne_zero_of_coord {r} (by simp))'
    for r in range(3):
        vals = [ev(N[r], fv, gv) for fv, gv in SAMPLES]
        if all(v > 1e-9 for v in vals): return f'(ne_zero_of_coord {r} (ne_of_gt (by simp; nlinarith [{HINTS}])))'
        if all(v < -1e-9 for v in vals): return f'(ne_zero_of_coord {r} (ne_of_lt (by simp; nlinarith [{HINTS}])))'
    raise AssertionError(('no coordinate of fixed sign', N))

if __name__ == '__main__' and sys.argv[1:2] == ['lean']:
    OUT = sys.argv[2]
    Fc = facets_sym()
    print('facets', len(Fc), file=sys.stderr)
    PT = [vec(p) for p in PS]
    pieces = [[M * p + t for p in PS] for M, t in MOTS]
    L = []; w = L.append
    w('''module

public import GoldbergRevisited.Hepta7XXVIII

@[expose] public section

/-!
# Goldberg's 7-XXIX and 7-XXIX-1 (pinwheel division of the equilateral triangular prism): every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-XXIX ("1/6 of equilateral triangular
prism", F42, 12 edges) and 7-XXIX-1 ("add quadrilateral prism to base of 7-XXIX", F28, 14 edges). The same pinwheel
recipe as 7-XXVII (square) and 7-XXVIII (hexagon), in Euclidean coordinates with `sq3 = Real.sqrt 3`, no rounding.

**The piece** `pin3 f g` (`0 <= f <= 1/2`, `g >= 0`, height normalised to 1): the equilateral triangular prism of
circumradius 1 over `[-1-g, 1+g]` is cut into 6 pieces through its centre `O`: the pinwheel of the triangle at fraction
`f` along the edges carried to `O`, its rotations by 120 degrees about the `z`-axis, and their images under the
half-turn about the `x`-axis; `g > 0` adds the quadrilateral prism of length `g` under the base.

* `pin3_isTiling`: 12 motions (the 6 above, and the same 6 followed by the half-turn about the vertical line through the
  midpoint `(1/4, sq3/4)` of an edge, which carries the triangular prism to its neighbour); the two prisms make a
  rhombic prism, a cell of the lattice `(3/2, sq3/2, 0)`, `(0, sq3, 0)`, `(0, 0, 2+2g)`. Lattice translates of the
  rhombic prism are separated by its slabs (`pin3_far`); the 66 pairs inside it by planes (generated by
  `scripts/gen_pin3.py`); the volume (cones from `O`) is a twelfth of the covolume.
* `goldberg7XXIX_fillsSpace`, `goldberg7XXIX1_fillsSpace`: every height `H > 0` by the stretch along `z`.
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section Pinwheel3

variable (f g : ℝ)

/-- the nine corners of the triangular pinwheel piece (height 1) -/
def pin3Pts : Set Space :=
  {''' + ', '.join(PT[:5]) + ',\n    ' + ', '.join(PT[5:]) + '''}

/-- **the triangular pinwheel piece** -/
def pin3 : Set Space := convexHull ℝ (pin3Pts f g)

theorem pin3Pts_finite : (pin3Pts f g).Finite := by unfold pin3Pts; exact Set.toFinite _
theorem isCompact_pin3 : IsCompact (pin3 f g) := (pin3Pts_finite f g).isCompact_convexHull (𝕜 := ℝ)
theorem convex_pin3 : Convex ℝ (pin3 f g) := convex_convexHull ℝ _

variable {f g}
''')
    for k, (M, t) in enumerate(MOTS):
        rows = ', '.join('![' + ', '.join(lean(x)[1:-1] for x in M.row(r)) + ']' for r in range(3))
        w(f'noncomputable def p3M{k} : Fin 3 → Fin 3 → ℝ := ![{rows}]')
        w(f'theorem p3M{k}_ortho : OrthoR p3M{k} := by')
        w(f'  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [p3M{k}] <;> ring_nf <;> nlinarith [sq3_mul]')
        w(f'noncomputable def tr{k} : Space ≃ᵃⁱ[ℝ] Space := isoR p3M{k} p3M{k}_ortho {vec(t)}')
        zs = sp.Matrix(sp.symbols('z0 z1 z2')); img = M * zs + t
        rs = ', '.join(lean(img[r])[1:-1].replace('z0', 'z 0').replace('z1', 'z 1').replace('z2', 'z 2') for r in range(3))
        w(f'theorem tr{k}_apply (z : Space) : tr{k} z = !₂[{rs}] := by')
        w(f'  ext i; fin_cases i <;> simp [tr{k}, isoR_coord, p3M{k}] <;> ring')
        w('')
    w('noncomputable def pin3Fam : Fin 12 → Space ≃ᵃⁱ[ℝ] Space := ![' + ', '.join(f'tr{k}' for k in range(NP)) + ']')
    w('''
/-- the triangular prism -/
def InTri (g : ℝ) (z : Space) : Prop :=
  -(1 / 2) ≤ z 0 ∧ z 0 + sq3 * z 1 ≤ 1 ∧ z 0 - sq3 * z 1 ≤ 1 ∧ -1 - g ≤ z 2 ∧ z 2 ≤ 1 + g

/-- the rhombic prism (two triangular prisms): a cell of the lattice `pin6B` -/
def InRhomb (g : ℝ) (z : Space) : Prop :=
  -(1 / 2) ≤ z 0 ∧ z 0 ≤ 1 ∧ -sq3 ≤ 3 * z 1 - sq3 * z 0 ∧ 3 * z 1 - sq3 * z 0 ≤ 2 * sq3 ∧ -1 - g ≤ z 2 ∧ z 2 ≤ 1 + g

set_option maxHeartbeats 4000000 in
theorem pin3_box (hf0 : 0 ≤ f) (hf1 : 0 ≤ 1 - 2 * f) (hg : 0 ≤ g) : ∀ w ∈ pin3 f g, InTri g w := by
  have key : ∀ (N : Space) (c : ℝ), (∀ v ∈ pin3Pts f g, inner ℝ N v ≤ c) → ∀ z ∈ pin3 f g, inner ℝ N z ≤ c :=
    fun N c h => hull_inner_le h
  have pts : ∀ (n₀ n₁ n₂ c : ℝ), (∀ v ∈ pin3Pts f g, n₀ * v 0 + n₁ * v 1 + n₂ * v 2 ≤ c) →
      ∀ z ∈ pin3 f g, n₀ * z 0 + n₁ * z 1 + n₂ * z 2 ≤ c := by
    intro n₀ n₁ n₂ c h z hz
    have := key !₂[n₀, n₁, n₂] c (fun v hv => by simpa [inner3] using h v hv) z hz
    simpa [inner3] using this
  have corners : ∀ v ∈ pin3Pts f g, InTri g v := by
    intro v hv
    simp only [pin3Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp only [InTri] <;> refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;> nlinarith [''' + HINTS + ''']
  intro z hz
  have b1 := pts (-1) 0 0 (1 / 2) (fun v hv => by obtain ⟨h1, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b2 := pts 1 sq3 0 1 (fun v hv => by obtain ⟨_, h2, _, _, _⟩ := corners v hv; linarith) z hz
  have b3 := pts 1 (-sq3) 0 1 (fun v hv => by obtain ⟨_, _, h3, _, _⟩ := corners v hv; linarith) z hz
  have b4 := pts 0 0 (-1) (1 + g) (fun v hv => by obtain ⟨_, _, _, h4, _⟩ := corners v hv; linarith) z hz
  have b5 := pts 0 0 1 (1 + g) (fun v hv => by obtain ⟨_, _, _, _, h5⟩ := corners v hv; linarith) z hz
  refine ⟨by linarith, by linarith, by linarith, by linarith, by linarith⟩
''')
    for k in range(NP):
        w('set_option maxHeartbeats 2000000 in')
        w(f'theorem tr{k}_box (hf0 : 0 ≤ f) (hf1 : 0 ≤ 1 - 2 * f) (hg : 0 ≤ g) : ∀ z ∈ tr{k} \'\' pin3 f g, InRhomb g z := by')
        w(f'  rintro _ ⟨w, hw, rfl⟩')
        w(f'  obtain ⟨b1, b2, b3, b4, b5⟩ := pin3_box hf0 hf1 hg w hw')
        w(f'  simp only [InRhomb, tr{k}_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>')
        w(f'    nlinarith [sq3_mul, sq3_pos, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,')
        w(f'      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le,')
        w(f'      mul_le_mul_of_nonneg_left b3 sq3_pos.le]')
    w('''
theorem pin3Fam_box (hf0 : 0 ≤ f) (hf1 : 0 ≤ 1 - 2 * f) (hg : 0 ≤ g) (k : Fin 12) :
    ∀ z ∈ pin3Fam k '' pin3 f g, InRhomb g z := by
  fin_cases k
''' + '\n'.join(f'  · exact tr{k}_box hf0 hf1 hg' for k in range(NP)) + '''

set_option maxHeartbeats 2000000 in
/-- **lattice translates of the rhombic prism are separated by its slabs** -/
theorem pin3_far (hg : 0 ≤ g) {A B : Set Space} (hA : ∀ z ∈ A, InRhomb g z) (hB : ∀ z ∈ B, InRhomb g z)
    {x : Fin 3 → ℤ} (hx : x ≠ 0) : volume (A ∩ (latR (pin6B g) x +ᵥ B)) = 0 := by
  have hc : (0 : ℝ) ≤ 2 + 2 * g := by linarith
  have hs := sq3_pos
  have hx' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨a, b, c⟩ => hx (funext fun r => by fin_cases r <;> simp [a, b, c])
  rcases (by omega : 1 ≤ x 2 ∨ x 2 ≤ -1 ∨ 1 ≤ x 0 ∨ x 0 ≤ -1 ∨ 1 ≤ x 1 ∨ x 1 ≤ -1) with h | h | h | h | h | h
  · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := 1 + g) (ne_zero_of_coord 2 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, _, h6⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, h5, _⟩ := hB w hw
      simp [inner3, latR_pin6B, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hc]
  · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := 1 + g) (ne_zero_of_coord 2 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, h5, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, _, h6⟩ := hB w hw
      simp [inner3, latR_pin6B, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hc]
  · have hr : (1 : ℝ) ≤ (x 0 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 0, 0]) (c := 1) (ne_zero_of_coord 0 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, h2, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨h1, _, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_pin6B, vadd_eq_add]; linarith
  · have hr : (x 0 : ℝ) ≤ -1 := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 0, 0]) (c := 1 / 2) (ne_zero_of_coord 0 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨h1, _, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, h2, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_pin6B, vadd_eq_add]; linarith
  · have hr : (1 : ℝ) ≤ (x 1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-sq3, 3, 0]) (c := 2 * sq3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, h4, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, h3, _, _, _⟩ := hB w hw
      simp [inner3, latR_pin6B, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
  · have hr : (x 1 : ℝ) ≤ -1 := by exact_mod_cast h
    refine null_of_sides (N := !₂[sq3, -3, 0]) (c := sq3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, h3, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, h4, _, _⟩ := hB w hw
      simp [inner3, latR_pin6B, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]

set_option hygiene false in
macro "corner3_cases" : tactic => `(tactic| (
  rintro _ ⟨v, hv, rfl⟩
  simp only [pin3Pts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl))
''')
    cand_n = []
    for M, _ in MOTS:
        for n, idx in Fc:
            cand_n.append(dropg([sp.expand(x) for x in (M * sp.Matrix(n))]))
    npairs = 0
    for a, b in itertools.combinations(range(NP), 2):
        found = None
        for n in cand_n:
            for sgn in (1, -1):
                N = [sp.expand(sgn * x) for x in n]
                va = [sp.expand(sum(N[r] * p[r] for r in range(3))) for p in pieces[a]]
                vb = [sp.expand(sum(N[r] * p[r] for r in range(3))) for p in pieces[b]]
                for cc in sorted(set(va) | set(vb), key=str):
                    if sepcheck(N, cc, pieces[a], pieces[b]): found = (N, cc); break
                if found: break
            if found: break
        assert found, (a, b)
        npairs += 1
        N, cc = found
        w('set_option maxHeartbeats 4000000 in')
        w(f'theorem pin3_int_{a}_{b} (hf0 : 0 ≤ f) (hf1 : 0 ≤ 1 - 2 * f) (hg : 0 ≤ g) :')
        w(f'    volume (tr{a} \'\' pin3 f g ∩ tr{b} \'\' pin3 f g) = 0 := by')
        w(f'  simp only [pin3, image_hull]')
        w(f'  refine sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzterm(N)} {lean(cc)} ?_ ?_ <;>')
        w(f'  · corner3_cases <;> rw [inner3] <;> simp [tr{a}_apply, tr{b}_apply] <;> nlinarith [{HINTS}]')
        w('')
    P = ncorners(0.25, 0.5)
    hull = ConvexHull(P)
    tets = []
    for t in hull.simplices:
        if 2 in t: continue
        a, b, c = [int(x) for x in t]
        Dt = sp.expand((PS[a] - PS[2]).dot((PS[b] - PS[a]).cross(PS[c] - PS[b])))
        if Dt == 0: continue
        vals = [ev(Dt, fv, gv) for fv, gv in SAMPLES]
        if all(v <= 1e-12 for v in vals): sgn = -1
        elif all(v >= -1e-12 for v in vals): sgn = 1
        else: raise AssertionError(('sign changes', t, Dt))
        tets.append(([2, a, b, c], Dt, sgn))
    total = sp.expand(sum(sg * Dt for _, Dt, sg in tets) / 6)
    target = sp.expand(3 * S3 / 4 * (2 + 2 * g) / 6)
    assert sp.simplify(total - target) == 0, (total, target)
    cplanes = []
    for i, j in itertools.combinations(range(9), 2):
        if 2 in (i, j): continue
        n = list(PS[i].cross(PS[j]))
        if all(sp.expand(x) == 0 for x in n): continue
        cplanes.append(dropg(n))
    def tpts(t): return [PS[i] for i in t[0]]
    tsep = {}
    for i, j in itertools.combinations(range(len(tets)), 2):
        found = None
        for n in cplanes:
            for sgn in (1, -1):
                N = [sp.expand(sgn * x) for x in n]
                if sepcheck(N, 0, tpts(tets[i]), tpts(tets[j])): found = N; break
            if found: break
        assert found, ('tet pair', i, j)
        tsep[(i, j)] = found
    for i, (t, Dt, sg) in enumerate(tets):
        w(f'def pin3T{i} (f g : ℝ) : Set Space := convexHull ℝ {{{", ".join(PT[k] for k in t)}}}')
    w('')
    VOL = lean(target)
    w('set_option maxHeartbeats 8000000 in')
    w(f'theorem pin3_volume (hf0 : 0 ≤ f) (hf1 : 0 ≤ 1 - 2 * f) (hg : 0 ≤ g) : ENNReal.ofReal {VOL} ≤ volume (pin3 f g) := by')
    for i, (t, Dt, sg) in enumerate(tets):
        w(f'  have tsub{i} : pin3T{i} f g ⊆ pin3 f g := by')
        w(f'    unfold pin3T{i}')
        w(f'    apply convexHull_min _ (convex_pin3 f g)')
        w(f'    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv')
        w(f'    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [pin3Pts])')
    expr = 'tsub0'
    for i in range(1, len(tets)): expr = f'union_subset ({expr}) tsub{i}'
    w('  have hsub : ' + ' ∪ '.join(f'pin3T{i} f g' for i in range(len(tets))) + ' ⊆ pin3 f g :=')
    w('    ' + expr)
    for i, (t, Dt, sg) in enumerate(tets):
        V = sg * Dt / 6
        absl = 'abs_of_nonneg' if sg == 1 else 'abs_of_nonpos'
        w(f'  have v{i} : ENNReal.ofReal {lean(V)} ≤ volume (pin3T{i} f g) := tet_vol (by')
        w(f'    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, {absl} (by nlinarith [{HINTS}])]; nlinarith [{HINTS}])')
    for j in range(1, len(tets)):
        parts = []
        for i in range(j):
            N = tsep[(i, j)]
            parts.append(f'(sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzterm(N)} 0 '
                         f'(by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [{HINTS}]) '
                         f'(by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [{HINTS}]))')
        e = parts[0]
        for q in parts[1:]: e = f'(null_union {e} {q})'
        w(f'  have n{j} : volume ((' + ' ∪ '.join(f'pin3T{i} f g' for i in range(j)) + f') ∩ pin3T{j} f g) = 0 := {e}')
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
    w(f'''/-- **the tiling of the triangular pinwheel piece**: 12 copies in the rhombic prism, rhombic prisms by the
lattice -/
theorem pin3_isTiling (hf0 : 0 ≤ f) (hf1 : 0 ≤ 1 - 2 * f) (hg : 0 ≤ g) :
    IsTiling (pin3 f g) (fun p : Fin 12 × (Fin 3 → ℤ) =>
      (pin3Fam p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (pin6B g) p.2))) := by
  have hdet : rdet (pin6B g 0) (pin6B g 1) (pin6B g 2) = 12 * {VOL} := by
    simp [pin6B, rdet]; ring
  have hpos : 0 < 12 * {VOL} := by nlinarith [sq3_pos]
  refine tiling_of_cells (b := pin6B g) (by rw [hdet]; exact hpos.ne') (isCompact_pin3 f g) (convex_pin3 f g) pin3Fam ?_ ?_
  · intro k k' x hkx
    by_cases hx : x = 0
    · subst hx
      rw [latR_zero, zero_vadd]
      fin_cases k <;> fin_cases k\'''')
    for a in range(NP):
        for b in range(NP):
            if a == b: w('      · exact absurd ⟨rfl, rfl⟩ hkx')
            elif a < b: w(f'      · exact pin3_int_{a}_{b} hf0 hf1 hg')
            else: w(f'      · rw [inter_comm]; exact pin3_int_{b}_{a} hf0 hf1 hg')
    w(f'''    · exact pin3_far hg (pin3Fam_box hf0 hf1 hg k) (pin3Fam_box hf0 hf1 hg k') hx
  · rw [hdet, abs_of_pos hpos]
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, volume_isometry_image]
    have hv := pin3_volume hf0 hf1 hg
    have hs : ∀ (x y : ℝ) (z w : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal y ≤ w →
        ENNReal.ofReal (x + y) ≤ z + w := fun x y z w h1 h2 => ENNReal.ofReal_add_le.trans (add_le_add h1 h2)
    have hv0 : ENNReal.ofReal 0 ≤ (0 : ENNReal) := by simp
    rw [show 12 * {VOL} = {VOL} + ({VOL} + ({VOL} + ({VOL} + ({VOL} + ({VOL} + ({VOL} + ({VOL} + ({VOL} + ({VOL} +
      ({VOL} + ({VOL} + 0))))))))))) by ring]
    exact hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv
      (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv hv0)))))))))))

/-- **the triangular pinwheel piece fills space** (height 1) -/
theorem pin3_fillsSpace (hf0 : 0 ≤ f) (hf1 : 0 ≤ 1 - 2 * f) (hg : 0 ≤ g) : FillsSpace (pin3 f g) :=
  ⟨_, _, pin3_isTiling hf0 hf1 hg⟩
''')
    open(OUT, 'w').write('\n'.join(L) + '\n')
    print('lines', len(L), 'pairs', npairs, 'tets', len(tets), file=sys.stderr)
