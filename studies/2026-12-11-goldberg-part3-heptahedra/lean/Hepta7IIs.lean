module

public import GoldbergRevisited.Hepta7II
public import GoldbergRevisited.HeptaHalf
public import GoldbergRevisited.HeptaHex

@[expose] public section

/-!
# Goldberg's 7-II-s and 7-II-s-0 (halves of the prism on a symmetric type-2 pentagon): every one fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-II-s ("1/2 of the pentagonal prism on a
symmetric pentagon of Type 2") and 7-II-s-0 (the same, "eliminate one edge").

A type-2 pentagon (in the normal form of `Hepta7II`) is symmetric when a reflection `ρ` of the plane maps its corners to
its corners. The right prism of height `H` then has the half-turn `σ (p, z) = (ρ p, H - z)` about the horizontal line on
the mirror at height `H / 2`; every plane through that line is swapped with its other side by `σ`, so each half fills
space (`fillsSpace_half`).
* `t2Half_fillsSpace`: every half, for every symmetric member (the reflection `p ↦ M p + o`, `M = [[c, s], [s, -c]]`,
  `c² + s² = 1`, given as hypotheses).
* `t2s_member`: the member `a₂ = 3/8`, `b₁ = -1/4`, `b₂ = 5/8`, `l = 1/2` (right angles at `C` and `E`, four equal sides;
  mirror `y = x + 5/8`, swapping `A, B` and `C, E`) is convex and symmetric, so `goldberg7IIs` (the half below
  `z - H/2 = k (y - x - 5/8)`) fills space for every slope `k` and height `H`.
* The shapes (study, `scripts/t2s_edges.py`, exact): 10 corners, 7 faces, 15 edges (7-II-s) for general slopes; 9, 7, 14
  (7-II-s-0, the plane through two corners) at four slopes; 12, 8, 18 (not a heptahedron) between them.

With Claude (Anthropic).
-/

namespace GoldbergRevisited

open Set MeasureTheory

section P7IIs

variable {a2 b1 b2 l H : ℝ}

theorem isCompact_goldberg7II : IsCompact (goldberg7II a2 b1 b2 l H) := by
  have hS : (t2S a2 b1 b2 l).Finite := by simp [t2S]
  exact ((hS.image _).union (hS.image _)).isCompact_convexHull (𝕜 := ℝ)

theorem convex_goldberg7II : Convex ℝ (goldberg7II a2 b1 b2 l H) := convex_convexHull ℝ _

/-- the matrix of the half-turn: the reflection `[[c, s], [s, -c]]` across, `z ↦ -z` up -/
def rhoM (c s : ℝ) : Fin 3 → Fin 3 → ℝ := ![![c, s, 0], ![s, -c, 0], ![0, 0, -1]]

theorem rhoM_ortho {c s : ℝ} (h : c ^ 2 + s ^ 2 = 1) : OrthoR (rhoM c s) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [rhoM] <;> nlinarith [h]

/-- the planar reflection `p ↦ M p + o` -/
def rho2 (c s o1 o2 : ℝ) (p : ℝ × ℝ) : ℝ × ℝ := (c * p.1 + s * p.2 + o1, s * p.1 - c * p.2 + o2)

/-- the half-turn of the prism -/
noncomputable def t2sig {c s : ℝ} (h : c ^ 2 + s ^ 2 = 1) (o1 o2 H : ℝ) : Space ≃ᵃⁱ[ℝ] Space :=
  isoR (rhoM c s) (rhoM_ortho h) !₂[o1, o2, H]

theorem t2sig_apply {c s : ℝ} (h : c ^ 2 + s ^ 2 = 1) (o1 o2 H : ℝ) (z : Space) :
    t2sig h o1 o2 H z = !₂[o1 + (c * z 0 + s * z 1), o2 + (s * z 0 - c * z 1), H - z 2] := by
  ext i; fin_cases i <;> simp [t2sig, isoR_coord, rhoM] <;> ring

variable {c s o1 o2 : ℝ} (hcs : c ^ 2 + s ^ 2 = 1) (ho1 : (c + 1) * o1 + s * o2 = 0) (ho2 : s * o1 + (1 - c) * o2 = 0)

include ho1 ho2 in
theorem t2sig_t2sig (z : Space) : t2sig hcs o1 o2 H (t2sig hcs o1 o2 H z) = z := by
  rw [t2sig_apply, t2sig_apply]
  ext i; fin_cases i <;> simp
  · linear_combination ho1 + z 0 * hcs
  · linear_combination ho2 + z 1 * hcs

theorem t2sig_lift (c0 : ℝ) (p : ℝ × ℝ) :
    t2sig hcs o1 o2 H (liftP c0 p) = liftP (H - c0) (rho2 c s o1 o2 p) := by
  rw [t2sig_apply]; ext i; fin_cases i <;> simp [liftP, rho2] <;> ring

include hcs in
theorem t2sig_sub (hρ : ∀ p ∈ t2S a2 b1 b2 l, rho2 c s o1 o2 p ∈ t2S a2 b1 b2 l) :
    t2sig hcs o1 o2 H '' goldberg7II a2 b1 b2 l H ⊆ goldberg7II a2 b1 b2 l H := by
  rw [goldberg7II, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  rcases hv with ⟨p, hp, rfl⟩ | ⟨p, hp, rfl⟩
  · rw [t2sig_lift, sub_zero]; exact Or.inr ⟨_, hρ p hp, rfl⟩
  · rw [t2sig_lift, sub_self]; exact Or.inl ⟨_, hρ p hp, rfl⟩

include hcs ho1 ho2 in
/-- **every plane through the 2-fold axis halves the prism on a symmetric type-2 pentagon into space-fillers**: the
normal `n` is across the mirror (`M (n₀, n₁) = -(n₀, n₁)`) and the plane passes through the axis (`2 d = n · (o, H)`) -/
theorem t2Half_fillsSpace (hl0 : 0 < l) (hl1 : l < 1) (hH : 0 < H)
    (hc : ConvexPos5 (t2A a2 b1 b2 l) (t2B a2 b1 b2 l) (t2C a2 b1 b2 l) (t2D a2 b1 b2 l) (t2E a2 b1 b2 l))
    (hρ : ∀ p ∈ t2S a2 b1 b2 l, rho2 c s o1 o2 p ∈ t2S a2 b1 b2 l)
    {n0 n1 n2 d : ℝ} (hn : ¬ (n0 = 0 ∧ n1 = 0 ∧ n2 = 0)) (hm0 : c * n0 + s * n1 = -n0) (hm1 : s * n0 - c * n1 = -n1)
    (hd : 2 * d = n0 * o1 + n1 * o2 + n2 * H) :
    FillsSpace (goldberg7II a2 b1 b2 l H ∩ {z | inner ℝ (!₂[n0, n1, n2] : Space) z ≤ d}) := by
  refine fillsSpace_half (goldberg7II_fillsSpace hl0 hl1 hH hc) isCompact_goldberg7II convex_goldberg7II
    (t2sig hcs o1 o2 H) (image_eq_of_invol (t2sig_t2sig hcs ho1 ho2) (t2sig_sub hcs hρ)) (t2sig_t2sig hcs ho1 ho2)
    ?_ d ?_
  · intro h0; apply hn
    exact ⟨by simpa using congrArg (fun z : Space => z 0) h0, by simpa using congrArg (fun z : Space => z 1) h0,
      by simpa using congrArg (fun z : Space => z 2) h0⟩
  · intro z; rw [t2sig_apply]; simp [inner3]
    linear_combination (-1 : ℝ) * hd + z 0 * hm0 + z 1 * hm1

/-- **the symmetric member is convex**: `a₂ = 3/8`, `b₁ = -1/4`, `b₂ = 5/8`, `l = 1/2` -/
theorem t2s_convex : ConvexPos5 (t2A (3/8) (-1/4) (5/8) (1/2)) (t2B (3/8) (-1/4) (5/8) (1/2))
    (t2C (3/8) (-1/4) (5/8) (1/2)) (t2D (3/8) (-1/4) (5/8) (1/2)) (t2E (3/8) (-1/4) (5/8) (1/2)) := by
  unfold ConvexPos5
  simp only [t2A, t2B, t2C, t2D, t2E, cr2, Prod.fst_sub, Prod.snd_sub]
  norm_num

/-- **and symmetric**: the reflection in `y = x + 5/8` (`c = 0`, `s = 1`, `o = (-5/8, 5/8)`) swaps `A, B` and `C, E` -/
theorem t2s_mirror : ∀ p ∈ t2S (3/8) (-1/4) (5/8) (1/2), rho2 0 1 (-5/8) (5/8) p ∈ t2S (3/8) (-1/4) (5/8) (1/2) := by
  intro p hp
  simp only [t2S, mem_insert_iff, mem_singleton_iff] at hp ⊢
  rcases hp with rfl | rfl | rfl | rfl | rfl <;> simp only [rho2, t2A, t2B, t2C, t2D, t2E, Prod.mk.injEq] <;> norm_num

variable (H) in
/-- **Goldberg's 7-II-s** (and, at the slopes through two corners, 7-II-s-0): the half of the prism of height `H` on the
symmetric type-2 pentagon below the plane `z - H/2 = k (y - x - 5/8)` through its 2-fold axis -/
def goldberg7IIs (k : ℝ) : Set Space :=
  goldberg7II (3/8) (-1/4) (5/8) (1/2) H ∩ {z | inner ℝ (!₂[k, -k, 1] : Space) z ≤ H / 2 - 5 / 8 * k}

theorem goldberg7IIs_fillsSpace (hH : 0 < H) (k : ℝ) : FillsSpace (goldberg7IIs H k) :=
  t2Half_fillsSpace (c := 0) (s := 1) (o1 := -5/8) (o2 := 5/8) (n0 := k) (n1 := -k) (n2 := 1) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) hH t2s_convex t2s_mirror (fun h => one_ne_zero h.2.2) (by ring) (by ring) (by ring)

end P7IIs

end GoldbergRevisited
