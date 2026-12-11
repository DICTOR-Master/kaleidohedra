# 7-XXVII and 7-XXVII-1 (pinwheel division of the square prism): exploration and generator.
# Piece (height normalised to H = 1; a stretch along z carries it to every H): corners
#   q1 = (1-2f, 1, -1), X = (1, 2f-1, -1), O = (0,0,0), m = (1,1,0), q2 = (1, 1-2f, 1),
#   cl = (1,1,-1-g), q1l = (1-2f,1,-1-g), Xl = (1,2f-1,-1-g), Bl = (0,0,-1-g)   (g = 0: 7-XXVII; g > 0: 7-XXVII-1).
# The square prism [-1,1]^2 x [-1-g, 1+g] is divided into 8 copies: the 4 quarter-turns about the z-axis and their
# images under a half-turn about a horizontal axis through the origin.
import sys, itertools
import numpy as np
from scipy.spatial import ConvexHull
from scipy.optimize import linprog
import sympy as sp

f, g = sp.symbols('f g', positive=True)
def corners(f, g):
    return [(1 - 2*f, 1, -1), (1, 2*f - 1, -1), (0, 0, 0), (1, 1, 0), (1, 1 - 2*f, 1),
            (1, 1, -1 - g), (1 - 2*f, 1, -1 - g), (1, 2*f - 1, -1 - g), (0, 0, -1 - g)]
NAMES = ['q1', 'X', 'O', 'm', 'q2', 'cl', 'q1l', 'Xl', 'Bl']
R = sp.Matrix([[0, -1, 0], [1, 0, 0], [0, 0, 1]])
def htur(d):
    d = sp.Matrix([d[0], d[1], 0]); d = d / sp.sqrt(d.dot(d))
    return 2 * d * d.T - sp.eye(3)
cands = {'(1,0)': htur((1, 0)), '(0,1)': htur((0, 1)), '(1,1)': htur((1, 1)), '(1,-1)': htur((1, -1))}

def num_pieces(S, fv, gv):
    P = np.array(corners(fv, gv), float)
    mats = [np.array((R ** k).tolist(), float) for k in range(4)]
    Sn = np.array(S.tolist(), float)
    return [P @ M.T for M in mats] + [P @ (Sn @ M).T for M in mats]
def disjoint(A, B):
    # LP: find a plane n.x <= c on A, >= c + eps on B? Use overlap test: max t s.t. a point is in both shrunk... simple:
    # interiors disjoint iff volume of hull intersection is 0; test by LP feasibility of a point strictly inside both
    hA = ConvexHull(A); hB = ConvexHull(B)
    Aeq = np.vstack([hA.equations[:, :3], hB.equations[:, :3]]); b = -np.hstack([hA.equations[:, 3], hB.equations[:, 3]])
    # maximise s with Aeq x + s <= b
    res = linprog([0, 0, 0, -1], A_ub=np.hstack([Aeq, np.ones((len(Aeq), 1))]), b_ub=b, bounds=[(None, None)] * 3 + [(None, 1)])
    return res.status == 0 and -res.fun < 1e-9
def check(S, fv, gv):
    ps = num_pieces(S, fv, gv)
    vol = sum(ConvexHull(p).volume for p in ps)
    ok = abs(vol - 4 * (2 + 2 * gv)) < 1e-9 and all(disjoint(a, b) for a, b in itertools.combinations(ps, 2))
    return ok, vol
if __name__ == '__main__' and sys.argv[1:2] == ['explore']:
    for name, S in cands.items():
        print(name, check(S, 0.25, 0.5))
    hull = ConvexHull(np.array(corners(0.25, 0.5), float))
    print('faces', len(hull.equations), 'vol', hull.volume)
    for fv in [0.05, 0.1, 0.2, 0.3, 0.4, 0.45, 0.5, 0.55, 0.6, 0.75, 0.9]:
        for gv in [0.0, 0.5, 3.0]:
            res = {n: check(S, fv, gv)[0] for n, S in cands.items()}
            nf = len(set(tuple(np.round(e, 9)) for e in ConvexHull(np.array(corners(fv, gv), float)).equations))
            print(fv, gv, [n for n, ok in res.items() if ok], 'facets', nf)

# ---------------------------------------------------------------- symbolic facets and internal separations
S = sp.Matrix([[1, 0, 0], [0, -1, 0], [0, 0, -1]])          # half-turn about the x-axis
MOTS = [R ** k for k in range(4)] + [S * R ** k for k in range(4)]
PS = [sp.Matrix(p) for p in corners(f, g)]
SAMPLES = [(fv, gv) for fv in (0.02, 0.1, 0.25, 0.4, 0.49, 0.5) for gv in (0.0, 0.3, 1.0, 5.0)]
def ev(e, fv, gv): return float(e.subs({f: fv, g: gv}))
def facets_sym():
    hull = ConvexHull(np.array(corners(0.25, 0.5), float))
    out = []
    seen = set()
    for eq in hull.equations:
        key = tuple(np.round(eq, 9))
        if key in seen: continue
        seen.add(key)
        idx = [i for i, p in enumerate(np.array(corners(0.25, 0.5), float)) if abs(eq[:3] @ p + eq[3]) < 1e-9]
        i, j, k = idx[:3]
        n = (PS[j] - PS[i]).cross(PS[k] - PS[i])
        n = sp.Matrix([sp.factor(x) for x in n]); c = sp.expand(n.dot(PS[i]))
        if ev(n.dot(PS[idx[0]] + sp.Matrix(eq[:3]) * 0) * 0 + sum(n[r] * eq[r] for r in range(3)), 0.25, 0.5) < 0:
            n = -n; c = -c
        out.append((n, c, idx))
    return out
def valid_le(exprs):
    return all(ev(e, fv, gv) <= 1e-12 for e in exprs for fv, gv in SAMPLES)
if __name__ == '__main__' and sys.argv[1:2] == ['sym']:
    F = facets_sym()
    for n, c, idx in F:
        sl = [sp.factor(n.dot(p) - c) for p in PS]
        print('facet', list(n), c, [NAMES[i] for i in idx], 'valid', valid_le(sl))
        print('   slack', sl)
    # internal pairs
    pieces = [[M * p for p in PS] for M in MOTS]
    normals = []
    for M in MOTS:
        for n, c, idx in F: normals.append((M * n, idx))
    for a, b in itertools.combinations(range(8), 2):
        found = None
        for n, idx in [(M * n0, 0) for M in (MOTS[a], MOTS[b]) for n0, _, _ in F]:
            for sgn in (1, -1):
                nn = sgn * n
                va = [sp.expand(nn.dot(p)) for p in pieces[a]]; vb = [sp.expand(nn.dot(p)) for p in pieces[b]]
                for cc in set(va):
                    if valid_le([x - cc for x in va]) and valid_le([cc - y for y in vb]):
                        found = (list(nn), cc); break
                if found: break
            if found: break
        print('pair', a, b, found)

# ---------------------------------------------------------------- Lean generator
SAMPLES = [(fv, gv) for fv in (0.0, 0.02, 0.1, 0.25, 0.4, 0.49, 0.5) for gv in (0.0, 0.3, 1.0, 5.0)]
def normalize(n):
    n = [sp.expand(x) for x in n]
    nz = [x for x in n if x != 0]
    gg = nz[0]
    for x in nz[1:]: gg = sp.gcd(gg, x)
    gg = sp.factor(gg)
    # keep only the parameter part of the gcd (positive on the region), drop numbers' sign issues
    num, _ = sp.fraction(gg)
    m = [sp.expand(sp.cancel(x / gg)) for x in n]
    if ev(gg, 0.25, 0.5) < 0: m = [-x for x in m]
    return m
def nonzero_everywhere(n):
    return all(any(abs(ev(x, fv, gv)) > 1e-9 for x in n) for fv, gv in SAMPLES)
def lean(e):
    s = sp.sstr(sp.expand(e)).replace('**', '^')
    return '(' + s + ')'
def vec(p): return '!₂[' + ', '.join(lean(x)[1:-1] if True else '' for x in p) + ']'
HINTS = ('mul_nonneg hf0 hg, mul_nonneg hf1 hg, mul_nonneg hf0 hf1, mul_nonneg (mul_nonneg hf0 hf1) hg, '
         'mul_nonneg (mul_nonneg hf0 hf0) hg, mul_nonneg (mul_nonneg hf1 hf1) hg, sq_nonneg f, sq_nonneg (1 - 2 * f), '
         'mul_nonneg (mul_nonneg hf0 hf1) (mul_nonneg hf0 hf1)')
def sepcheck(N, c, A, B):
    return (nonzero_everywhere(N) and valid_le([sp.expand(sum(N[r] * p[r] for r in range(3)) - c) for p in A])
            and valid_le([sp.expand(c - sum(N[r] * p[r] for r in range(3))) for p in B]))
def nzterm(N):
    """a Lean proof that the vector N is non-zero"""
    for r in range(3):
        if N[r].is_number and N[r] != 0: return f'(ne_zero_of_coord {r} (by simp))'
    for r in range(3):
        vals = [ev(N[r], fv, gv) for fv, gv in SAMPLES]
        if all(v > 1e-9 for v in vals): return f'(ne_zero_of_coord {r} (ne_of_gt (by simp; nlinarith [{HINTS}])))'
        if all(v < -1e-9 for v in vals): return f'(ne_zero_of_coord {r} (ne_of_lt (by simp; nlinarith [{HINTS}])))'
    raise AssertionError(('no coordinate of fixed sign', N))
if __name__ == '__main__' and sys.argv[1:2] == ['lean']:
    OUT = sys.argv[2]
    Fc = facets_sym()
    PT = [vec(p) for p in PS]
    L = []; w = L.append
    w('''module

public import GoldbergRevisited.HeptaCell

@[expose] public section

/-!
# Goldberg's 7-XXVII and 7-XXVII-1 (pinwheel division of the square prism): every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-XXVII ("1/8 of square prism", F42,
12 edges) and 7-XXVII-1 ("add quadrilateral prism to base of 7-XXVII", F28, 14 edges). Construction of the 5 Dec study.

**The piece** `pin f g` (`0 <= f <= 1/2`, `g >= 0`, height normalised to 1): the square prism `[-1,1]^2 x [-1-g, 1+g]`
is cut into 8 pieces through its centre: at the bottom the pinwheel of the square (corners `(1-2f, 1)`, `(1, 2f-1)` at
fraction `f` along the edges) carried up to the centre `O`, the four quarter-turns about the `z`-axis, and their images
under the half-turn about the `x`-axis. Corners `(1-2f, 1, -1)`, `(1, 2f-1, -1)`, `O`, `(1, 1, 0)`, `(1, 1-2f, 1)` and the
base quadrilateral `(1, 1, -1-g)`, `(1-2f, 1, -1-g)`, `(1, 2f-1, -1-g)`, `(0, 0, -1-g)`; `g = 0` is 7-XXVII, `g > 0`
adds the quadrilateral prism of length `g` under the base (7-XXVII-1).

* `pin_isTiling`: the 8 motions and the lattice `(2,0,0)`, `(0,2,0)`, `(0,0,2+2g)`. All pieces lie in the prism, so
  lattice translates are separated by coordinate planes (`pin_far`); the 28 pairs inside one prism are separated by
  planes through `O` (listed, generated by `scripts/gen_pin.py`); the volume `1 + g` (cones from `O` over the faces
  not through `O`) is an eighth of the covolume.
* `goldberg7XXVII_fillsSpace`, `goldberg7XXVII1_fillsSpace`: every height `H > 0`, by the stretch along `z`, which
  commutes with the 8 motions (`tiles_map`).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section Pinwheel

variable (f g : ℝ)

/-- the nine corners of the pinwheel piece (height 1) -/
def pinPts : Set Space :=
  {''' + ', '.join(PT[:5]) + ',\n    ' + ', '.join(PT[5:]) + '''}

/-- **the pinwheel piece** -/
def pin : Set Space := convexHull ℝ (pinPts f g)

theorem pinPts_finite : (pinPts f g).Finite := by unfold pinPts; exact Set.toFinite _
theorem isCompact_pin : IsCompact (pin f g) := (pinPts_finite f g).isCompact_convexHull (𝕜 := ℝ)
theorem convex_pin : Convex ℝ (pin f g) := convex_convexHull ℝ _

variable {f g}

theorem sub_mk3 (a b c d e k : ℝ) : (!₂[a, b, c] : Space) - !₂[d, e, k] = !₂[a - d, b - e, c - k] := by
  ext i; fin_cases i <;> simp

theorem rdet_mk3 (a b c d e k p q r : ℝ) :
    rdet !₂[a, b, c] !₂[d, e, k] !₂[p, q, r] = a * (e * r - k * q) - b * (d * r - k * p) + c * (d * q - e * p) := by
  simp [rdet]
''')
    # motions
    for k, M in enumerate(MOTS):
        rows = ', '.join('![' + ', '.join(str(x) for x in M.row(r)) + ']' for r in range(3))
        w(f'def pinM{k} : Fin 3 → Fin 3 → ℝ := ![{rows}]')
        w(f'theorem pinM{k}_ortho : OrthoR pinM{k} := by simp only [OrthoR, pinM{k}]; norm_num')
        w(f'noncomputable def pm{k} : Space ≃ᵃⁱ[ℝ] Space := isoR pinM{k} pinM{k}_ortho 0')
        zs = sp.Matrix(sp.symbols('z0 z1 z2'))
        img = M * zs
        rs = ', '.join(sp.sstr(img[r]).replace('z0', 'z 0').replace('z1', 'z 1').replace('z2', 'z 2') for r in range(3))
        w(f'theorem pm{k}_apply (z : Space) : pm{k} z = !₂[{rs}] := by')
        w(f'  ext i; fin_cases i <;> simp [pm{k}, isoR_coord, pinM{k}]')
        w('')
    w('noncomputable def pinFam : Fin 8 → Space ≃ᵃⁱ[ℝ] Space := ![' + ', '.join(f'pm{k}' for k in range(8)) + ']')
    w('''
variable (g)
/-- the lattice of the prisms -/
def pinB : Fin 3 → Space := ![!₂[2, 0, 0], !₂[0, 2, 0], !₂[0, 0, 2 + 2 * g]]
variable {g}

theorem latR_pinB (x : Fin 3 → ℤ) : latR (pinB g) x = !₂[2 * (x 0 : ℝ), 2 * (x 1 : ℝ), (2 + 2 * g) * (x 2 : ℝ)] := by
  ext i; fin_cases i <;> simp [latR, pinB, Fin.sum_univ_three] <;> ring

/-- the prism `[-1,1]^2 x [-1-g, 1+g]` -/
def InBox (g : ℝ) (z : Space) : Prop := -1 ≤ z 0 ∧ z 0 ≤ 1 ∧ -1 ≤ z 1 ∧ z 1 ≤ 1 ∧ -1 - g ≤ z 2 ∧ z 2 ≤ 1 + g

set_option hygiene false in
macro "corner_cases" : tactic => `(tactic| (
  rintro _ ⟨v, hv, rfl⟩
  simp only [pinPts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl))

theorem pin_box (hf0 : 0 ≤ f) (hf1 : 0 ≤ 1 - 2 * f) (hg : 0 ≤ g) : ∀ w ∈ pin f g, InBox g w := by
  have key : ∀ (N : Space) (c : ℝ), (∀ v ∈ pinPts f g, inner ℝ N v ≤ c) → ∀ z ∈ pin f g, inner ℝ N z ≤ c :=
    fun N c h => hull_inner_le h
  have pts : ∀ (n₀ n₁ n₂ c : ℝ), (∀ v ∈ pinPts f g, n₀ * v 0 + n₁ * v 1 + n₂ * v 2 ≤ c) →
      ∀ z ∈ pin f g, n₀ * z 0 + n₁ * z 1 + n₂ * z 2 ≤ c := by
    intro n₀ n₁ n₂ c h z hz
    have := key !₂[n₀, n₁, n₂] c (fun v hv => by simpa [inner3] using h v hv) z hz
    simpa [inner3] using this
  have cs : ∀ (n₀ n₁ n₂ c : ℝ), (∀ v ∈ pinPts f g, n₀ * v 0 + n₁ * v 1 + n₂ * v 2 ≤ c) →
      (∀ v ∈ pinPts f g, n₀ * v 0 + n₁ * v 1 + n₂ * v 2 ≤ c) := fun _ _ _ _ h => h
  have corners : ∀ v ∈ pinPts f g, InBox g v := by
    intro v hv
    simp only [pinPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp only [InBox] <;> refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;> linarith
  intro z hz
  have b1 := pts (-1) 0 0 1 (fun v hv => by obtain ⟨h1, _, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b2 := pts 1 0 0 1 (fun v hv => by obtain ⟨_, h2, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b3 := pts 0 (-1) 0 1 (fun v hv => by obtain ⟨_, _, h3, _, _, _⟩ := corners v hv; linarith) z hz
  have b4 := pts 0 1 0 1 (fun v hv => by obtain ⟨_, _, _, h4, _, _⟩ := corners v hv; linarith) z hz
  have b5 := pts 0 0 (-1) (1 + g) (fun v hv => by obtain ⟨_, _, _, _, h5, _⟩ := corners v hv; linarith) z hz
  have b6 := pts 0 0 1 (1 + g) (fun v hv => by obtain ⟨_, _, _, _, _, h6⟩ := corners v hv; linarith) z hz
  refine ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩
''')
    for k in range(8):
        w(f'theorem pm{k}_box (hf0 : 0 ≤ f) (hf1 : 0 ≤ 1 - 2 * f) (hg : 0 ≤ g) : ∀ z ∈ pm{k} \'\' pin f g, InBox g z := by')
        w(f'  rintro _ ⟨w, hw, rfl⟩')
        w(f'  obtain ⟨b1, b2, b3, b4, b5, b6⟩ := pin_box hf0 hf1 hg w hw')
        w(f'  simp only [InBox, pm{k}_apply]; simp; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> linarith')
    w('''
theorem pinFam_box (hf0 : 0 ≤ f) (hf1 : 0 ≤ 1 - 2 * f) (hg : 0 ≤ g) (k : Fin 8) :
    ∀ z ∈ pinFam k '' pin f g, InBox g z := by
  fin_cases k
''' + '\n'.join(f'  · exact pm{k}_box hf0 hf1 hg' for k in range(8)) + '''

theorem zc3' (n : ℤ) : (1 : ℝ) ≤ n ∨ (n : ℝ) ≤ -1 ∨ (n : ℝ) = 0 := by
  rcases (by omega : 1 ≤ n ∨ n ≤ -1 ∨ n = 0) with h | h | h
  · left; exact_mod_cast h
  · right; left; exact_mod_cast h
  · right; right; exact_mod_cast h

/-- **lattice translates of the prism are separated by coordinate planes** -/
theorem pin_far (hg : 0 ≤ g) {A B : Set Space} (hA : ∀ z ∈ A, InBox g z) (hB : ∀ z ∈ B, InBox g z)
    {x : Fin 3 → ℤ} (hx : x ≠ 0) : volume (A ∩ (latR (pinB g) x +ᵥ B)) = 0 := by
  have hc : (0 : ℝ) ≤ 2 + 2 * g := by linarith
  rcases zc3' (x 2) with h | h | h
  · refine null_of_sides (N := !₂[0, 0, 1]) (c := 1 + g) (ne_zero_of_coord 2 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, _, h6⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, h5, _⟩ := hB w hw
      simp [inner3, latR_pinB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left h hc]
  · refine null_of_sides (N := !₂[0, 0, -1]) (c := 1 + g) (ne_zero_of_coord 2 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, h5, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, _, h6⟩ := hB w hw
      simp [inner3, latR_pinB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left h hc]
  · rcases zc3' (x 0) with h0 | h0 | h0
    · refine null_of_sides (N := !₂[1, 0, 0]) (c := 1) (ne_zero_of_coord 0 (by simp)) ?_ ?_
      · intro z hz; obtain ⟨_, h2, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
      · rintro _ ⟨w, hw, rfl⟩; obtain ⟨h1, _, _, _, _, _⟩ := hB w hw
        simp [inner3, latR_pinB, vadd_eq_add]; linarith
    · refine null_of_sides (N := !₂[-1, 0, 0]) (c := 1) (ne_zero_of_coord 0 (by simp)) ?_ ?_
      · intro z hz; obtain ⟨h1, _, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
      · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, h2, _, _, _, _⟩ := hB w hw
        simp [inner3, latR_pinB, vadd_eq_add]; linarith
    · rcases zc3' (x 1) with h1 | h1 | h1
      · refine null_of_sides (N := !₂[0, 1, 0]) (c := 1) (ne_zero_of_coord 1 (by simp)) ?_ ?_
        · intro z hz; obtain ⟨_, _, _, h4, _, _⟩ := hA z hz; simp [inner3]; linarith
        · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, h3, _, _, _⟩ := hB w hw
          simp [inner3, latR_pinB, vadd_eq_add]; linarith
      · refine null_of_sides (N := !₂[0, -1, 0]) (c := 1) (ne_zero_of_coord 1 (by simp)) ?_ ?_
        · intro z hz; obtain ⟨_, _, h3, _, _, _⟩ := hA z hz; simp [inner3]; linarith
        · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, h4, _, _⟩ := hB w hw
          simp [inner3, latR_pinB, vadd_eq_add]; linarith
      · exfalso; apply hx
        have e0 : x 0 = 0 := by exact_mod_cast h0
        have e1 : x 1 = 0 := by exact_mod_cast h1
        have e2 : x 2 = 0 := by exact_mod_cast h
        funext r; fin_cases r <;> simp [e0, e1, e2]
''')
    # internal pairs
    pieces = [[M * p for p in PS] for M in MOTS]
    cand_n = []
    for M in MOTS:
        for n, c, idx in Fc:
            cand_n.append(normalize(list(M * n)))
    pairs = {}
    for a, b in itertools.combinations(range(8), 2):
        found = None
        for n in cand_n:
            for sgn in (1, -1):
                N = [sgn * x for x in n]
                va = [sp.expand(sum(N[r] * p[r] for r in range(3))) for p in pieces[a]]
                for cc in sorted(set(va), key=str):
                    if sepcheck(N, cc, pieces[a], pieces[b]):
                        found = (N, cc); break
                if found: break
            if found: break
        assert found, (a, b)
        pairs[(a, b)] = found
        N, cc = found
        w(f'theorem pin_int_{a}_{b} (hf0 : 0 ≤ f) (hf1 : 0 ≤ 1 - 2 * f) (hg : 0 ≤ g) :')
        w(f'    volume (pm{a} \'\' pin f g ∩ pm{b} \'\' pin f g) = 0 := by')
        w(f'  rw [pin, image_hull, image_hull]')
        w(f'  refine sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzterm(N)} {lean(cc)} ?_ ?_ <;>')
        w(f'  · corner_cases <;> simp [inner3, pm{a}_apply, pm{b}_apply] <;> nlinarith [{HINTS}]')
        w('')
    # volume: cones from O over the faces not through O
    hull = ConvexHull(np.array(corners(0.25, 0.5), float))
    tris = [list(s) for s in hull.simplices if 2 not in s]
    tets = []
    for t in tris:
        a, b, c = t
        D = sp.expand((PS[a] - PS[2]).dot((PS[b] - PS[a]).cross(PS[c] - PS[b])))
        if D == 0: continue
        # orientation sign constant on the samples
        vals = [ev(D, fv, gv) for fv, gv in SAMPLES]
        if all(v <= 1e-12 for v in vals): sgn = -1
        elif all(v >= -1e-12 for v in vals): sgn = 1
        else: raise AssertionError(('sign changes', t, D))
        tets.append(([2, a, b, c], D, sgn))
    total = sp.expand(sum(sg * D for _, D, sg in tets) / 6)
    assert sp.simplify(total - (1 + g)) == 0, total
    print('tets', len(tets), file=sys.stderr)
    # separating planes through O for tet pairs
    cplanes = []
    for i, j in itertools.combinations(range(9), 2):
        if 2 in (i, j): continue
        n = list(PS[i].cross(PS[j]))
        if all(sp.expand(x) == 0 for x in n): continue
        cplanes.append(normalize(n))
    for n, c, idx in Fc:
        if c == 0: cplanes.append(normalize(list(n)))
    def tpts(t): return [PS[i] for i in t[0]]
    tsep = {}
    for i, j in itertools.combinations(range(len(tets)), 2):
        found = None
        for n in cplanes:
            for sgn in (1, -1):
                N = [sgn * x for x in n]
                if sepcheck(N, 0, tpts(tets[i]), tpts(tets[j])): found = N; break
            if found: break
        assert found, ('tet pair', i, j)
        tsep[(i, j)] = found
    names = [f'pinT{i}' for i in range(len(tets))]
    for i, (t, D, sg) in enumerate(tets):
        w(f'def pinT{i} (f g : ℝ) : Set Space := convexHull ℝ {{{", ".join(PT[k] for k in t)}}}')
    w('')
    w('set_option maxHeartbeats 4000000 in')
    w('theorem pin_volume (hf0 : 0 ≤ f) (hf1 : 0 ≤ 1 - 2 * f) (hg : 0 ≤ g) : ENNReal.ofReal (1 + g) ≤ volume (pin f g) := by')
    w('  have hsub : ' + ' ∪ '.join(f'pinT{i} f g' for i in range(len(tets))) + ' ⊆ pin f g := by')
    w('    refine ' + 'union_subset (' * (len(tets) - 1) + 'tsub0' + ''.join(f') tsub{i}' for i in range(1, len(tets))))
    for i in range(len(tets)):
        w(f'    all_goals first | skip')
    L[-len(tets):] = []
    # simpler: prove each tet subset in a have
    L.pop(); L.pop()
    for i, (t, D, sg) in enumerate(tets):
        w(f'  have tsub{i} : pinT{i} f g ⊆ pin f g := by')
        w(f'    unfold pinT{i}')
        w(f'    apply convexHull_min _ (convex_pin f g)')
        w(f'    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv')
        w(f'    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [pinPts])')
    w('  have hsub : ' + ' ∪ '.join(f'pinT{i} f g' for i in range(len(tets))) + ' ⊆ pin f g :=')
    expr = 'tsub0'
    for i in range(1, len(tets)): expr = f'union_subset ({expr}) tsub{i}'
    w('    ' + expr)
    for i, (t, D, sg) in enumerate(tets):
        p = [PT[k] for k in t]
        V = sg * D / 6
        absl = 'abs_of_nonneg' if sg == 1 else 'abs_of_nonpos'
        w(f'  have v{i} : ENNReal.ofReal {lean(V)} ≤ volume (pinT{i} f g) := tet_vol (by')
        w(f'    rw [sub_mk3, sub_mk3, sub_mk3, rdet_mk3, {absl} (by nlinarith [{HINTS}])]; ring)')
    for j in range(1, len(tets)):
        parts = []
        for i in range(j):
            N = tsep[(i, j)]
            parts.append(f'(sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzterm(N)} 0 '
                         f'(by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> simp [inner3] <;> nlinarith [{HINTS}]) '
                         f'(by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> simp [inner3] <;> nlinarith [{HINTS}]))')
        e = parts[0]
        for q in parts[1:]: e = f'(null_union {e} {q})'
        w(f'  have n{j} : volume ((' + ' ∪ '.join(f'pinT{i} f g' for i in range(j)) + f') ∩ pinT{j} f g) = 0 := {e}')
    w('  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=')
    w('    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)')
    Vs = [lean(sg * D / 6) for _, D, sg in tets]
    w('  have hsum : ENNReal.ofReal (1 + g) ≤ ' + ' + '.join(f'ENNReal.ofReal {v}' for v in Vs) + ' := by')
    w('    rw [show 1 + g = ' + ' + '.join(Vs) + ' by ring]')
    e = 'le_rfl'
    for _ in range(len(tets) - 1): e = f'hs _ _ _ ({e})'
    w(f'    exact {e}')
    w('  refine hsum.trans (le_trans ?_ (measure_mono hsub))')
    e = 'v0'
    for j in range(1, len(tets)): e = f'(union_ge (tet_meas _ _ _ _) n{j} {e} v{j})'
    w(f'  exact {e}')
    w('')
    # tiling
    w('''/-- **the tiling of the pinwheel piece**: 8 copies in the square prism, prisms by the lattice -/
theorem pin_isTiling (hf0 : 0 ≤ f) (hf1 : 0 ≤ 1 - 2 * f) (hg : 0 ≤ g) :
    IsTiling (pin f g) (fun p : Fin 8 × (Fin 3 → ℤ) =>
      (pinFam p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (pinB g) p.2))) := by
  have hdet : rdet (pinB g 0) (pinB g 1) (pinB g 2) = 8 * (1 + g) := by simp [pinB, rdet]; ring
  have hpos : 0 < 8 * (1 + g) := by positivity
  refine tiling_of_cells (b := pinB g) (by rw [hdet]; exact hpos.ne') (isCompact_pin f g) (convex_pin f g) pinFam ?_ ?_
  · intro k k' x hkx
    by_cases hx : x = 0
    · subst hx
      rw [latR_zero, zero_vadd]
      fin_cases k <;> fin_cases k\'''')
    for a in range(8):
        for b in range(8):
            if a == b: w('      · exact absurd ⟨rfl, rfl⟩ hkx')
            elif a < b: w(f'      · exact pin_int_{a}_{b} hf0 hf1 hg')
            else: w(f'      · rw [inter_comm]; exact pin_int_{b}_{a} hf0 hf1 hg')
    w('''    · exact pin_far hg (pinFam_box hf0 hf1 hg k) (pinFam_box hf0 hf1 hg k') hx
  · rw [hdet, Fin.sum_univ_eight, abs_of_pos hpos]
    simp only [volume_isometry_image]
    have hv := pin_volume hf0 hf1 hg
    have e8 : ENNReal.ofReal (8 * (1 + g)) ≤ ENNReal.ofReal (1 + g) + ENNReal.ofReal (1 + g) + ENNReal.ofReal (1 + g) +
        ENNReal.ofReal (1 + g) + ENNReal.ofReal (1 + g) + ENNReal.ofReal (1 + g) + ENNReal.ofReal (1 + g) +
        ENNReal.ofReal (1 + g) := by
      have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=
        fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)
      rw [show 8 * (1 + g) = (1 + g) + (1 + g) + (1 + g) + (1 + g) + (1 + g) + (1 + g) + (1 + g) + (1 + g) by ring]
      exact hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ le_rfl))))))
    refine e8.trans ?_
    gcongr

/-- **the pinwheel piece fills space** (height 1) -/
theorem pin_fillsSpace (hf0 : 0 ≤ f) (hf1 : 0 ≤ 1 - 2 * f) (hg : 0 ≤ g) : FillsSpace (pin f g) :=
  ⟨_, _, pin_isTiling hf0 hf1 hg⟩
''')
    open(OUT, 'w').write('\n'.join(L) + '\n')
    print('lines', len(L), 'pairs', len(pairs), file=sys.stderr)
