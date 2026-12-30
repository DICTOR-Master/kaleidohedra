import Girard.Cells

/-!
# Girard's theorem for a trihedral cone

`girard_cone`: for linearly independent `u, v, w`, the cone of their non-negative combinations holds the fraction
`(α + β + γ - π) / 4π` of the unit ball, `α, β, γ` the dihedral angles at the edges `u, v, w`.
-/

open MeasureTheory Set Real Metric InnerProductGeometry
open scoped ENNReal RealInnerProductSpace

namespace Girard

open GoldbergRevisited (edgePerp)

/-- the cone of the non-negative combinations of `u, v, w` -/
def cone3 (u v w : E3) : Set E3 := {x | ∃ a b c : ℝ, 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c ∧ x = a • u + b • v + c • w}

/-- **Girard's theorem for a trihedral cone**, as volumes in the unit ball -/
theorem girard_cone (u v w : E3) (h : LinearIndependent ℝ ![u, v, w]) :
    (ballVol (cone3 u v w)).toReal =
      (angle (edgePerp u v) (edgePerp u w) + angle (edgePerp v u) (edgePerp v w) +
          angle (edgePerp w u) (edgePerp w v) - π) / (4 * π) * (volume (ball (0 : E3) 1)).toReal := by
  -- the coordinates of the basis `u, v, w`
  set B := basisOfLinearIndependentOfCardEqFinrank h (by simp) with hBdef
  have hB : ⇑B = ![u, v, w] := coe_basisOfLinearIndependentOfCardEqFinrank h _
  have hB0 : B 0 = u := by rw [hB]; rfl
  have hB1 : B 1 = v := by rw [hB]; rfl
  have hB2 : B 2 = w := by rw [hB]; rfl
  set f0 := B.coord 0
  set f1 := B.coord 1
  set f2 := B.coord 2
  have comb : ∀ a b c : ℝ, f0 (a • u + b • v + c • w) = a ∧ f1 (a • u + b • v + c • w) = b ∧
      f2 (a • u + b • v + c • w) = c := by
    intro a b c
    rw [← hB0, ← hB1, ← hB2]
    simp [f0, f1, f2, Module.Basis.coord_apply, Finsupp.single_apply]
  have dec : ∀ x, x = f0 x • u + f1 x • v + f2 x • w := by
    intro x
    have hs := B.sum_repr x
    rw [Fin.sum_univ_three, hB0, hB1, hB2] at hs
    simp only [f0, f1, f2, Module.Basis.coord_apply]
    exact hs.symm
  have f0u : f0 u ≠ 0 := by have := (comb 1 0 0).1; simp at this; simp [this]
  have f1v : f1 v ≠ 0 := by have := (comb 0 1 0).2.1; simp at this; simp [this]
  have f2w : f2 w ≠ 0 := by have := (comb 0 0 1).2.2; simp at this; simp [this]
  -- the half-spaces and cells
  set P0 := posSide f0
  set P1 := posSide f1
  set P2 := posSide f2
  set N0 := negSide f0
  set N1 := negSide f1
  set N2 := negSide f2
  have mP0 := measurableSet_posSide f0
  have mP1 := measurableSet_posSide f1
  have mP2 := measurableSet_posSide f2
  have mN0 := measurableSet_negSide f0
  have mN1 := measurableSet_negSide f1
  have mN2 := measurableSet_negSide f2
  -- the cone and the wedges in coordinates
  have hK : cone3 u v w = P0 ∩ P1 ∩ P2 := by
    ext x
    simp only [cone3, P0, P1, P2, posSide, mem_inter_iff, mem_ofPred_eq]
    constructor
    · rintro ⟨a, b, c, ha, hb, hc, rfl⟩
      obtain ⟨e0, e1, e2⟩ := comb a b c
      rw [e0, e1, e2]; exact ⟨⟨ha, hb⟩, hc⟩
    · rintro ⟨⟨ha, hb⟩, hc⟩
      exact ⟨f0 x, f1 x, f2 x, ha, hb, hc, dec x⟩
  have hWu : {x : E3 | ∃ a b c : ℝ, 0 ≤ b ∧ 0 ≤ c ∧ x = a • u + b • v + c • w} = P1 ∩ P2 := by
    ext x
    simp only [P1, P2, posSide, mem_inter_iff, mem_ofPred_eq]
    constructor
    · rintro ⟨a, b, c, hb, hc, rfl⟩
      obtain ⟨e0, e1, e2⟩ := comb a b c
      rw [e1, e2]; exact ⟨hb, hc⟩
    · rintro ⟨hb, hc⟩
      exact ⟨f0 x, f1 x, f2 x, hb, hc, dec x⟩
  have hWv : {x : E3 | ∃ a b c : ℝ, 0 ≤ b ∧ 0 ≤ c ∧ x = a • v + b • u + c • w} = P0 ∩ P2 := by
    ext x
    simp only [P0, P2, posSide, mem_inter_iff, mem_ofPred_eq]
    constructor
    · rintro ⟨a, b, c, hb, hc, rfl⟩
      have e : a • v + b • u + c • w = b • u + a • v + c • w := by module
      obtain ⟨e0, e1, e2⟩ := comb b a c
      rw [e, e0, e2]; exact ⟨hb, hc⟩
    · rintro ⟨hb, hc⟩
      exact ⟨f1 x, f0 x, f2 x, hb, hc, (dec x).trans (by module)⟩
  have hWw : {x : E3 | ∃ a b c : ℝ, 0 ≤ b ∧ 0 ≤ c ∧ x = a • w + b • u + c • v} = P0 ∩ P1 := by
    ext x
    simp only [P0, P1, posSide, mem_inter_iff, mem_ofPred_eq]
    constructor
    · rintro ⟨a, b, c, hb, hc, rfl⟩
      have e : a • w + b • u + c • v = b • u + c • v + a • w := by module
      obtain ⟨e0, e1, e2⟩ := comb b c a
      rw [e, e0, e1]; exact ⟨hb, hc⟩
    · rintro ⟨hb, hc⟩
      exact ⟨f2 x, f0 x, f1 x, hb, hc, (dec x).trans (by module)⟩
  -- the wedge values
  have hvuw : LinearIndependent ℝ ![v, u, w] := by
    have := h.comp (Equiv.swap (0 : Fin 3) 1) (Equiv.injective _)
    convert this using 1
    funext i; fin_cases i <;> rfl
  have hwuv : LinearIndependent ℝ ![w, u, v] := by
    have := h.comp (finRotate 3).symm (Equiv.injective _)
    convert this using 1
    funext i; fin_cases i <;> rfl
  have wu := ballVol_wedge u v w h
  have wv := ballVol_wedge v u w hvuw
  have ww := ballVol_wedge w u v hwuv
  rw [hWu] at wu
  rw [hWv] at wv
  rw [hWw] at ww
  -- the decompositions
  have null0 : ∀ S : Set E3, S ⊆ {x | f0 x = 0} → volume S = 0 :=
    volume_null_of_subset f0 u f0u
  have null1 : ∀ S : Set E3, S ⊆ {x | f1 x = 0} → volume S = 0 :=
    volume_null_of_subset f1 v f1v
  have null2 : ∀ S : Set E3, S ⊆ {x | f2 x = 0} → volume S = 0 :=
    volume_null_of_subset f2 w f2w
  have d1 : ballVol (P1 ∩ P2) = ballVol (P0 ∩ P1 ∩ P2) + ballVol (N0 ∩ P1 ∩ P2) := by
    rw [← ballVol_union _ _ ((mN0.inter mP1).inter mP2) (null0 _ ?_)]
    · congr 1; ext x
      simp only [P0, P1, P2, N0, posSide, negSide, mem_inter_iff, mem_union, mem_ofPred_eq]
      have := le_total 0 (f0 x); tauto
    · intro x hx
      simp only [P0, P1, P2, N0, posSide, negSide, mem_inter_iff, mem_ofPred_eq] at hx ⊢
      exact le_antisymm (by tauto) (by tauto)
  have d2 : ballVol (P0 ∩ P2) = ballVol (P0 ∩ P1 ∩ P2) + ballVol (P0 ∩ N1 ∩ P2) := by
    rw [← ballVol_union _ _ ((mP0.inter mN1).inter mP2) (null1 _ ?_)]
    · congr 1; ext x
      simp only [P0, P1, P2, N1, posSide, negSide, mem_inter_iff, mem_union, mem_ofPred_eq]
      have := le_total 0 (f1 x); tauto
    · intro x hx
      simp only [P0, P1, P2, N1, posSide, negSide, mem_inter_iff, mem_ofPred_eq] at hx ⊢
      exact le_antisymm (by tauto) (by tauto)
  have d3 : ballVol (P0 ∩ P1) = ballVol (P0 ∩ P1 ∩ P2) + ballVol (P0 ∩ P1 ∩ N2) := by
    rw [← ballVol_union _ _ ((mP0.inter mP1).inter mN2) (null2 _ ?_)]
    · congr 1; ext x
      simp only [P0, P1, P2, N2, posSide, negSide, mem_inter_iff, mem_union, mem_ofPred_eq]
      have := le_total 0 (f2 x); tauto
    · intro x hx
      simp only [P0, P1, P2, N2, posSide, negSide, mem_inter_iff, mem_ofPred_eq] at hx ⊢
      exact le_antisymm (by tauto) (by tauto)
  have d4 : ballVol P0 = ballVol (P0 ∩ P1) + ballVol (P0 ∩ N1) := by
    rw [← ballVol_union _ _ (mP0.inter mN1) (null1 _ ?_)]
    · congr 1; ext x
      simp only [P0, P1, N1, posSide, negSide, mem_inter_iff, mem_union, mem_ofPred_eq]
      have := le_total 0 (f1 x); tauto
    · intro x hx
      simp only [P0, P1, N1, posSide, negSide, mem_inter_iff, mem_ofPred_eq] at hx ⊢
      exact le_antisymm (by tauto) (by tauto)
  have d5 : ballVol (P0 ∩ N1) = ballVol (P0 ∩ N1 ∩ P2) + ballVol (P0 ∩ N1 ∩ N2) := by
    rw [← ballVol_union _ _ ((mP0.inter mN1).inter mN2) (null2 _ ?_)]
    · congr 1; ext x
      simp only [P0, P2, N1, N2, posSide, negSide, mem_inter_iff, mem_union, mem_ofPred_eq]
      have := le_total 0 (f2 x); tauto
    · intro x hx
      simp only [P0, P2, N1, N2, posSide, negSide, mem_inter_iff, mem_ofPred_eq] at hx ⊢
      exact le_antisymm (by tauto) (by tauto)
  have d6 : volume (ball (0 : E3) 1) = ballVol P0 + ballVol N0 := by
    rw [← ballVol_univ, ← ballVol_union _ _ mN0 (null0 _ ?_)]
    · congr 1; ext x
      simp only [P0, N0, posSide, negSide, mem_union, mem_ofPred_eq, mem_univ, true_iff]
      exact le_total 0 (f0 x)
    · intro x hx
      simp only [P0, N0, posSide, negSide, mem_inter_iff, mem_ofPred_eq] at hx ⊢
      exact le_antisymm hx.2 hx.1
  -- central symmetry
  have s1 : ballVol N0 = ballVol P0 := by
    rw [← ballVol_neg P0 mP0, neg_preimage_posSide]
  have s2 : ballVol (P0 ∩ N1 ∩ N2) = ballVol (N0 ∩ P1 ∩ P2) := by
    rw [← ballVol_neg _ ((mN0.inter mP1).inter mP2), preimage_inter, preimage_inter, neg_preimage_negSide,
      neg_preimage_posSide, neg_preimage_posSide]
  -- to real numbers
  set V := (volume (ball (0 : E3) 1)).toReal with hVdef
  have hVpos : 0 < V := ENNReal.toReal_pos (measure_ball_pos volume _ one_pos).ne' measure_ball_lt_top.ne
  set α := angle (edgePerp u v) (edgePerp u w)
  set β := angle (edgePerp v u) (edgePerp v w)
  set γ := angle (edgePerp w u) (edgePerp w v)
  have hα0 : 0 ≤ α := angle_nonneg _ _
  have hβ0 : 0 ≤ β := angle_nonneg _ _
  have hγ0 : 0 ≤ γ := angle_nonneg _ _
  have R : ∀ {S T U : Set E3}, ballVol S = ballVol T + ballVol U →
      (ballVol S).toReal = (ballVol T).toReal + (ballVol U).toReal := fun e => by
    rw [e, ENNReal.toReal_add (ballVol_ne_top _) (ballVol_ne_top _)]
  have W : ∀ {S : Set E3} {θ : ℝ}, 0 ≤ θ →
      ballVol S = ENNReal.ofReal (θ / (2 * π)) * volume (ball (0 : E3) 1) →
      (ballVol S).toReal = θ / (2 * π) * V := fun hθ e => by
    rw [e, ENNReal.toReal_mul, ENNReal.toReal_ofReal (div_nonneg hθ (by positivity))]
  have r1 := R d1
  have r2 := R d2
  have r3 := R d3
  have r4 := R d4
  have r5 := R d5
  have r6 : V = (ballVol P0).toReal + (ballVol N0).toReal := by
    rw [hVdef, d6, ENNReal.toReal_add (ballVol_ne_top _) (ballVol_ne_top _)]
  have q1 := W hα0 wu
  have q2 := W hβ0 wv
  have q3 := W hγ0 ww
  rw [hK]
  rw [s1] at r6
  rw [s2] at r5
  have hπ : 0 < π := pi_pos
  have key : 2 * (ballVol (P0 ∩ P1 ∩ P2)).toReal = (α + β + γ) / (2 * π) * V - V / 2 := by
    have e : (α + β + γ) / (2 * π) * V = α / (2 * π) * V + β / (2 * π) * V + γ / (2 * π) * V := by ring
    rw [e]; linarith
  have e2 : (α + β + γ - π) / (4 * π) * V = ((α + β + γ) / (2 * π) * V - V / 2) / 2 := by
    field_simp; ring
  rw [e2]; linarith

end Girard
