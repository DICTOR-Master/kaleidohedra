module

public import Mathlib
public import LoopEquality.Eighteen
public import LoopEquality.Mt

@[expose] public section

/-!
# Terms with four crossing points and fixed side lengths

`Grs l r s` is the sum of the terms of length `l` with four crossing points, `r` edges on the root side and `s` on the
far side; on four distinct points it is a sum over pairs of matchings (`Grs_mt`, as `G16_mt` for `r = s = 6`), and the
length-18 terms are the (6, 8) and (8, 6) parts (`G18_split`).

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Classical

/-- The terms of length `l` with four crossing points and side lengths `r` (root) and `s` (far). -/
noncomputable def Grs (l r s : ℕ) (σ : ℤ → ZMod 3) (k : ℤ) (c : ℤ × ℤ) (a : Atom) (P : Finset (ℤ × ℤ)) : ℤ :=
  ∑ x ∈ idxSet l P P (OneCycleRel P),
    if P.card = 4 ∧ x.2.1 = r ∧ x.2.2 = s then Wc σ a k P x.1.1 x.2.1 * Af σ k c P x.1.2 x.2.2 else 0

theorem G18_split (σ : ℤ → ZMod 3) (k : ℤ) (c : ℤ × ℤ) (a : Atom) (P : Finset (ℤ × ℤ)) :
    G18 σ k c a P = Grs 18 6 8 σ k c a P + Grs 18 8 6 σ k c a P := by
  unfold G18 Grs
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro x _
  by_cases hc : P.card = 4
  · by_cases ha : x.2.1 = 6 ∧ x.2.2 = 8
    · have hb : ¬ (x.2.1 = 8 ∧ x.2.2 = 6) := by rintro ⟨h3, -⟩; omega
      simp [hc, ha]
    · by_cases hb : x.2.1 = 8 ∧ x.2.2 = 6
      · simp [hc, hb]
      · simp [hc, ha, hb]
  · simp [hc]

theorem Grs_mt {l r s : ℕ} (hl : r + 4 + s = l) {σ : ℤ → ZMod 3} {k : ℤ} {c : ℤ × ℤ} (a : Atom) {p₁ p₂ p₃ p₄ : ℤ × ℤ}
    (hD : Dist4 p₁ p₂ p₃ p₄) :
    Grs l r s σ k c a {p₁, p₂, p₃, p₄} =
      ∑ y ∈ Mt p₁ p₂ p₃ p₄ ×ˢ Mt p₁ p₂ p₃ p₄, if OneCycleRel {p₁, p₂, p₃, p₄} y.1 y.2 then
        Wc σ a k {p₁, p₂, p₃, p₄} y.1 r * Af σ k c {p₁, p₂, p₃, p₄} y.2 s else 0 := by
  set S : Finset (ℤ × ℤ) := {p₁, p₂, p₃, p₄}
  have hS4 : S.card = 4 := card_four hD
  have hsub : ∀ M ∈ Mt p₁ p₂ p₃ p₄, M ⊆ S ×ˢ S := by
    intro M hM
    unfold Mt at hM; simp only [Finset.mem_insert, Finset.mem_singleton] at hM
    intro x hx
    rcases hM with rfl | rfl | rfl <;>
    · simp only [pr2, Finset.mem_union, Finset.mem_product, Finset.mem_insert, Finset.mem_singleton] at hx
      simp only [S, Finset.mem_product, Finset.mem_insert, Finset.mem_singleton]; tauto
  unfold Grs
  apply Finset.sum_bij_ne_zero (fun x _ _ => (x.1.1, x.1.2))
  · intro x hx hne
    rw [hS4] at hne
    split_ifs at hne with hcond
    · have hW := left_ne_zero_of_mul hne
      have hA := right_ne_zero_of_mul hne
      exact Finset.mem_product.mpr ⟨Wc_ne_zero_mem hD hW, Af_ne_zero_mem hD hA⟩
    · exact absurd rfl hne
  · intro x hx hne y hy hne' hxy
    rw [hS4] at hne hne'
    split_ifs at hne hne' with h1 h2 h2
    · simp only [Prod.mk.injEq] at hxy
      obtain ⟨⟨M, N⟩, r, s⟩ := x; obtain ⟨⟨M', N'⟩, r', s'⟩ := y
      simp only at h1 h2 hxy ⊢
      rw [hxy.1, hxy.2, h1.2.1, h1.2.2, h2.2.1, h2.2.2]
    all_goals exact absurd rfl (by assumption)
  · intro y hy hne
    split_ifs at hne with hoc
    · refine ⟨((y.1, y.2), (r, s)), ?_, ?_, rfl⟩
      · simp only [idxSet, Finset.mem_filter, Finset.mem_product, Finset.mem_powerset, Finset.mem_range]
        obtain ⟨h1, h2⟩ := Finset.mem_product.mp hy
        exact ⟨⟨⟨hsub _ h1, hsub _ h2⟩, by omega, by omega⟩, by rw [hS4]; omega, hoc⟩
      · simp only [hS4, and_self, if_true, ne_eq]; exact hne
    · exact absurd rfl hne
  · intro x hx hne
    rw [hS4] at hne ⊢
    split_ifs at hne ⊢ with hcond hoc
    · rw [hcond.2.1, hcond.2.2]
    all_goals first | rfl | exact absurd (Finset.mem_filter.mp hx).2.2 ‹_› | exact absurd rfl hne

end LoopEqualityProof
