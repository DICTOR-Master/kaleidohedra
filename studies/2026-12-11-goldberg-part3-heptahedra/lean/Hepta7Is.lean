module

public import GoldbergRevisited.Hepta7I
public import GoldbergRevisited.HeptaHex

@[expose] public section

/-!
# Goldberg's 7-I-s on the splayed symmetric type-1 pentagon: every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-I-s: half of the pentagonal prism
on a symmetric pentagon of type 1. A pentagon with a mirror line has its mirror through one corner `A` and the
midpoint of the opposite side `B₁B₂`; two of its sides are parallel (type 1) in one of two ways:

* the walls `B₁C₁ ∥ B₂C₂` (a house): its prism and the halves through its axis are `houseQ` and `goldberg7X`
  (`HeptaHex.lean`; shallow planes give 7-I-s);
* a wall and the opposite roof side, `B₁C₁ ∥ C₂A` (and by the mirror `B₂C₂ ∥ C₁A`): the splayed pentagon
  `B₁ = (-a, 0)`, `B₂ = (a, 0)`, `C₂ = (p, q)`, `A = (0, r)`, `C₁ = (-p, q)` with `(p - a) r = q (2p - a)`,
  `0 < a < p`, `0 < q` (then `q < r`). This file.

The prism over the splayed pentagon with lateral vector `E = (dx, 0, L)` (right, or inclined across the mirror line)
is a `goldberg7I` (the side between the parallel sides `C₁B₁`, `C₂A` is `AC₁`), so it fills space (`Hepta7I.lean`).
The half-turn `(x, y, z) ↦ (dx - x, y, L - z)` about the line through its centre along the mirror line maps it to itself
and exchanges the two sides of every plane through that line, so every such half fills space (`fillsSpace_half`).
Planes meeting only the lateral edges give 7-I-s; planes meeting both pentagons give halves of the 7-X kind on this
pentagon (7-X-0 of the 5 Dec reconstruction is one of them).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section Splayed

variable (a p q r dx L : ℝ)

/-- the corners of the prism over the splayed pentagon, lateral vector `(dx, 0, L)` -/
def splPts : Set Space :=
  {!₂[-p, q, 0], !₂[-a, 0, 0], !₂[a, 0, 0], !₂[p, q, 0], !₂[0, r, 0],
    !₂[-p + dx, q, L], !₂[-a + dx, 0, L], !₂[a + dx, 0, L], !₂[p + dx, q, L], !₂[dx, r, L]}

theorem splPts_finite : (splPts a p q r dx L).Finite := by
  simp only [splPts]; exact Set.toFinite _

/-- **Goldberg's 7-I-s** (and the steep halves) on the splayed pentagon: the half of its prism below the plane
`z - L/2 = m (x - dx/2)` through the centre line along the mirror -/
def goldberg7Is (m : ℝ) : Set Space :=
  convexHull ℝ (splPts a p q r dx L) ∩ {z | inner ℝ (!₂[-m, 0, 1] : Space) z ≤ L / 2 - m * dx / 2}

variable {a p q r dx L}

/-- **the prism over the splayed symmetric type-1 pentagon fills space** -/
theorem splPrism_fillsSpace (ha : 0 < a) (hap : a < p) (hq : 0 < q) (hr : (p - a) * r = q * (2 * p - a))
    (hL : 0 < L) : FillsSpace (convexHull ℝ (splPts a p q r dx L)) := by
  have hk : 0 < 2 * p - a := by linarith
  have hr0 : 0 < r := by
    have : 0 < (p - a) * r := by rw [hr]; positivity
    exact pos_of_mul_pos_right this (by linarith)
  set s : ℝ := a / (2 * (2 * p - a)) with hs_def
  have hs : 2 * s * (2 * p - a) = a := by
    have := hk.ne'
    rw [hs_def]; field_simp
  have hqs : q = r / 2 - s * r := by
    have key : (2 * p - a) * (r / 2 - s * r - q) = 0 := by linear_combination hr - (r / 2) * hs
    rcases mul_eq_zero.mp key with h | h
    · linarith
    · linarith
  have hs0 : 0 ≤ s := by rw [hs_def]; exact div_nonneg ha.le (by linarith)
  have hs1 : s ≤ 1 / 2 := by rw [hs_def, div_le_iff₀ (by linarith : (0:ℝ) < 2 * (2 * p - a))]; linarith
  set f₁ : Space := !₂[2 * p - a, -r, 0]
  set f₂ : Space := !₂[2 * a, 0, 0]
  set f₃ : Space := !₂[p - a, q, 0]
  set E : Space := !₂[dx, 0, L]
  set o : Space := !₂[-p / 2, (q + r) / 2, 0]
  have r12 : rdet f₁ f₂ E = 2 * a * r * L := by simp [rdet, f₁, f₂, E]; ring
  have r13 : rdet f₁ f₃ E = ((2 * p - a) * q + r * (p - a)) * L := by simp [rdet, f₁, f₃, E]; ring
  have r23 : rdet f₂ f₃ E = 2 * a * q * L := by simp [rdet, f₂, f₃, E]; ring
  have hcop : rdet f₁ f₂ f₃ = 0 := by simp [rdet, f₁, f₂, f₃]
  have h12 : 0 < rdet f₁ f₂ E := by rw [r12]; positivity
  have h13 : 0 ≤ rdet f₁ f₃ E := by
    rw [r13]; have : 0 < p - a := by linarith
    positivity
  have h23 : 0 ≤ rdet f₂ f₃ E := by rw [r23]; positivity
  have h33 : 0 < rdet f₁ f₃ E + rdet f₂ f₃ E := by
    rw [r13, r23]; have : 0 < p - a := by linarith
    positivity
  have heq : convexHull ℝ (splPts a p q r dx L) = goldberg7I f₁ f₂ f₃ E o s := by
    rw [splPts, goldberg7I]
    congr 1
    subst hqs
    repeat' first | apply insert_eq_of | apply singleton_eq_of
    all_goals (ext i; fin_cases i <;> simp [hexPt, f₁, f₂, f₃, E, o] <;>
      first | ring1 | linear_combination (1 / 2 : ℝ) * hs | linear_combination (-1 / 2 : ℝ) * hs)
  rw [heq]
  exact goldberg7I_fillsSpace o h12 h13 h23 h33 (by rw [abs_le]; constructor <;> linarith) hcop

macro "pick_spl" : tactic => `(tactic| (
  simp only [splPts, mem_insert_iff, mem_singleton_iff, true_or, or_true]
  all_goals repeat (first
    | (left; ext i; fin_cases i <;> simp [isoR_coord, halfTurnY, dL] <;> ring1)
    | right)
  all_goals (ext i; fin_cases i <;> simp [isoR_coord, halfTurnY, dL] <;> ring1)))

theorem sigA_splPts_sub :
    sigA L dx '' convexHull ℝ (splPts a p q r dx L) ⊆ convexHull ℝ (splPts a p q r dx L) := by
  rw [image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [splPts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp only [sigA] <;> pick_spl

/-- **every plane through the centre line of the splayed prism along its mirror halves it into space-fillers** -/
theorem splHalf_fillsSpace (ha : 0 < a) (hap : a < p) (hq : 0 < q) (hr : (p - a) * r = q * (2 * p - a))
    (hL : 0 < L) {n₁ n₃ d : ℝ} (hn : ¬ (n₁ = 0 ∧ n₃ = 0)) (hd : 2 * d = n₁ * dx + n₃ * L) :
    FillsSpace (convexHull ℝ (splPts a p q r dx L) ∩ {z | inner ℝ (!₂[n₁, 0, n₃] : Space) z ≤ d}) := by
  refine fillsSpace_half (splPrism_fillsSpace ha hap hq hr hL) ((splPts_finite a p q r dx L).isCompact_convexHull (𝕜 := ℝ))
    (convex_convexHull ℝ _) (sigA L dx) (image_eq_of_invol (sigA_sigA dx) sigA_splPts_sub) (sigA_sigA dx) ?_ d ?_
  · intro h0; apply hn
    exact ⟨by simpa using congrArg (fun z : Space => z 0) h0, by simpa using congrArg (fun z : Space => z 2) h0⟩
  · intro z; simp [inner3, sigA, isoR_coord, halfTurnY, dL]; linear_combination (-1 : ℝ) * hd

/-- **every member of 7-I-s on the splayed pentagon fills space** (every slope `m`) -/
theorem goldberg7Is_fillsSpace (ha : 0 < a) (hap : a < p) (hq : 0 < q) (hr : (p - a) * r = q * (2 * p - a))
    (hL : 0 < L) (m : ℝ) : FillsSpace (goldberg7Is a p q r dx L m) :=
  splHalf_fillsSpace ha hap hq hr hL (fun h => one_ne_zero h.2) (by ring)

end Splayed

end GoldbergRevisited
