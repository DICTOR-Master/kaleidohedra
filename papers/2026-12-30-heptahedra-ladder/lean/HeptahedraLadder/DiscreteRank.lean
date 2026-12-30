module

public import Mathlib
public import HeptahedraLadder.BodyDataI
public import HeptahedraLadder.BodyDataD

@[expose] public section

/-!
# A subgroup of ℝ³ with more than three independent elements is not discrete (Theorem 3 (iii))

DICTO, *From Cube to C60* (draft of 30 December 2026), proof of Theorem 3, step (iii): "The rank of that module over
Q is 6 for D and for I … A finitely generated subgroup of R³ of rank greater than 3 is not discrete (standard)".

* `card_le_three_of_discrete`: **if a subgroup `L` of ℝ³ is discrete, every family of elements of `L` that is
  linearly independent over ℤ has at most 3 members.** This holds for every subgroup, spanning or not, finitely
  generated or not: the ℤ-span of the family is discrete, so its ℝ-rank equals its ℤ-rank
  (`Real.finrank_eq_int_finrank_of_discrete`, Mathlib's ℤ-lattice theory applied to the span), and the ℝ-rank is at
  most 3.
* `not_discrete_of_four`, `exists_small_of_four`: so a subgroup with four ℤ-independent elements is not discrete, and
  has non-zero elements of every small norm.
* `rank6_D`, `rank6_I`: the partner translations `t'_k` of the D and of the I body (in the frame of piece 0) include
  six elements independent over ℤ (an exact certificate: their 6 × 6 rational coordinate matrix in the basis
  `1, √5` has the inverse `Ainv`); `small_D`, `small_I`: hence their group has non-zero elements of every small norm.

With Claude (Anthropic). No `sorry`.
-/

namespace HeptahedraLadder

open Module

/-- **A discrete subgroup of ℝ³ has no more than three elements independent over ℤ.** -/
theorem card_le_three_of_discrete (L : AddSubgroup R3) [DiscreteTopology L] {n : ℕ} (v : Fin n → R3)
    (hv : ∀ i, v i ∈ L) (hli : LinearIndependent ℤ v) : n ≤ 3 := by
  have hsub : (Submodule.span ℤ (Set.range v) : Set R3) ⊆ (L : Set R3) := by
    intro x hx
    have : Submodule.span ℤ (Set.range v) ≤ L.toIntSubmodule :=
      Submodule.span_le.mpr (by rintro _ ⟨i, rfl⟩; exact hv i)
    exact this hx
  have hdisc : DiscreteTopology (Submodule.span ℤ (Set.range v)) :=
    DiscreteTopology.of_subset (s := (L : Set R3)) (t := (Submodule.span ℤ (Set.range v) : Set R3))
      (show DiscreteTopology (L : Set R3) from ‹DiscreteTopology L›) hsub
  have e := Real.finrank_eq_int_finrank_of_discrete hdisc
  have hZ : Set.finrank ℤ (Set.range v) = n := by
    rw [Set.finrank, finrank_span_eq_card hli, Fintype.card_fin]
  have hR : Set.finrank ℝ (Set.range v) ≤ 3 := by
    rw [Set.finrank]
    calc finrank ℝ (Submodule.span ℝ (Set.range v)) ≤ finrank ℝ R3 := Submodule.finrank_le _
      _ = 3 := by simp
  omega

/-- **A subgroup of ℝ³ with four elements independent over ℤ is not discrete.** -/
theorem not_discrete_of_four (L : AddSubgroup R3) {n : ℕ} (hn : 3 < n) (v : Fin n → R3) (hv : ∀ i, v i ∈ L)
    (hli : LinearIndependent ℤ v) : ¬ DiscreteTopology L := by
  intro h
  have := card_le_three_of_discrete L v hv hli
  omega

/-- **… so it has non-zero elements of every small norm.** -/
theorem exists_small_of_four (L : AddSubgroup R3) {n : ℕ} (hn : 3 < n) (v : Fin n → R3) (hv : ∀ i, v i ∈ L)
    (hli : LinearIndependent ℤ v) {ε : ℝ} (hε : 0 < ε) : ∃ x ∈ L, x ≠ 0 ∧ ‖x‖ < ε := by
  by_contra hcon
  push Not at hcon
  apply not_discrete_of_four L hn v hv hli
  apply discreteTopology_of_isOpen_singleton_zero
  have : ({0} : Set L) = Subtype.val ⁻¹' Metric.ball (0 : R3) ε := by
    ext ⟨x, hx⟩
    simp only [Set.mem_singleton_iff, Set.mem_preimage, Metric.mem_ball, dist_zero_right]
    constructor
    · intro h; have : x = 0 := congrArg Subtype.val h; rw [this, norm_zero]; exact hε
    · intro h; by_contra hne
      have hx0 : x ≠ 0 := fun h0 => hne (Subtype.ext h0)
      exact absurd (hcon x hx hx0) (not_le.mpr h)
  rw [this]
  exact Metric.isOpen_ball.preimage continuous_subtype_val

/-! ### Rank 6 for the D and I bodies -/

variable {κ : Type}

/-- Coordinate `r` of `tp (idx c)` in the basis `1, √5` (`r < 3`: rational parts, `r ≥ 3`: √5 parts). -/
def Acoef (tp : κ → V5) (idx : Fin 6 → κ) (r c : Fin 6) : ℚ :=
  if r.val < 3 then (tp (idx c) ⟨r.val % 3, Nat.mod_lt _ (by norm_num)⟩).a
  else (tp (idx c) ⟨r.val % 3, Nat.mod_lt _ (by norm_num)⟩).b

/-- The rank certificate: `Ainv` is a left inverse of the coordinate matrix. -/
def rankChk (tp : κ → V5) (idx : Fin 6 → κ) (Ainv : Fin 6 → Fin 6 → ℚ) : Prop :=
  ∀ i c : Fin 6, Ainv i 0 * Acoef tp idx 0 c + Ainv i 1 * Acoef tp idx 1 c + Ainv i 2 * Acoef tp idx 2 c +
    Ainv i 3 * Acoef tp idx 3 c + Ainv i 4 * Acoef tp idx 4 c + Ainv i 5 * Acoef tp idx 5 c =
      if i = c then 1 else 0

theorem linIndep_of_rankChk {tp : κ → V5} {idx : Fin 6 → κ} {Ainv : Fin 6 → Fin 6 → ℚ}
    (h : rankChk tp idx Ainv) : LinearIndependent ℤ fun c => toV (tp (idx c)) := by
  rw [Fintype.linearIndependent_iff]
  intro g hg
  -- the six rational equations
  have eqs : ∀ r : Fin 6, ∑ c, (g c : ℚ) * Acoef tp idx r c = 0 := by
    intro r
    set k : Fin 3 := ⟨r.val % 3, Nat.mod_lt _ (by norm_num)⟩
    have hk := congrFun hg k
    rw [Finset.sum_apply] at hk
    simp only [Pi.smul_apply, zsmul_eq_mul, toV, Q5.toR, Pi.zero_apply] at hk
    have hq : (⟨∑ c, (g c : ℚ) * (tp (idx c) k).a, ∑ c, (g c : ℚ) * (tp (idx c) k).b⟩ : Q5) = 0 := by
      apply Q5.toR_inj
      rw [Q5.toR_zero, ← hk]
      simp only [Q5.toR]; push_cast
      rw [Finset.sum_mul, ← Finset.sum_add_distrib]
      congr 1; funext c; ring
    have ha : ∑ c, (g c : ℚ) * (tp (idx c) k).a = 0 := congrArg Q5.a hq
    have hb : ∑ c, (g c : ℚ) * (tp (idx c) k).b = 0 := congrArg Q5.b hq
    by_cases hr : r.val < 3
    · simpa only [Acoef, hr, if_true] using ha
    · simpa only [Acoef, hr, if_false] using hb
  intro i
  have key : (g i : ℚ) = ∑ r, Ainv i r * ∑ c, (g c : ℚ) * Acoef tp idx r c := by
    simp only [Finset.mul_sum]
    rw [Finset.sum_comm]
    have : ∀ c, ∑ r, Ainv i r * ((g c : ℚ) * Acoef tp idx r c) = (g c : ℚ) * (if i = c then 1 else 0) := by
      intro c; rw [← h i c]; simp only [Fin.sum_univ_six]; ring
    simp only [this, mul_ite, mul_one, mul_zero, Finset.sum_ite_eq, Finset.mem_univ, if_true]
  simp only [eqs, mul_zero, Finset.sum_const_zero] at key
  exact_mod_cast key

set_option maxRecDepth 100000 in
theorem rankChk_D : rankChk BodyDataD.tp5 BodyDataD.idx6 BodyDataD.Ainv := by
  unfold rankChk; decide +kernel

set_option maxRecDepth 100000 in
theorem rankChk_I : rankChk BodyDataI.tp5 BodyDataI.idx6 BodyDataI.Ainv := by
  unfold rankChk; decide +kernel

/-- The group of the partner translations `t'` (frame of piece 0). -/
noncomputable def tGroup (tp : κ → V5) : AddSubgroup R3 := AddSubgroup.closure (Set.range fun k => toV (tp k))

/-- **D: six partner translations independent over ℤ.** -/
theorem rank6_D : LinearIndependent ℤ fun c => toV (BodyDataD.tp5 (BodyDataD.idx6 c)) := linIndep_of_rankChk rankChk_D

/-- **I: six partner translations independent over ℤ.** -/
theorem rank6_I : LinearIndependent ℤ fun c => toV (BodyDataI.tp5 (BodyDataI.idx6 c)) := linIndep_of_rankChk rankChk_I

theorem small_D {ε : ℝ} (hε : 0 < ε) : ∃ x ∈ tGroup BodyDataD.tp5, x ≠ 0 ∧ ‖x‖ < ε :=
  exists_small_of_four (tGroup BodyDataD.tp5) (by norm_num : 3 < 6) _
    (fun c => AddSubgroup.subset_closure ⟨BodyDataD.idx6 c, rfl⟩) rank6_D hε

theorem small_I {ε : ℝ} (hε : 0 < ε) : ∃ x ∈ tGroup BodyDataI.tp5, x ≠ 0 ∧ ‖x‖ < ε :=
  exists_small_of_four (tGroup BodyDataI.tp5) (by norm_num : 3 < 6) _
    (fun c => AddSubgroup.subset_closure ⟨BodyDataI.idx6 c, rfl⟩) rank6_I hε

end HeptahedraLadder
