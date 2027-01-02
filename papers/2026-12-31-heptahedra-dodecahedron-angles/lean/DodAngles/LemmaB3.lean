import DodAngles.LemmaB2

/-! **Lemma B, assembled** (`LEMMAB-SPEC.md`): the good tuples on one relation number at most
`2(D_m·2(L + 1) + 1)·T₀|H(X)| + 4τ(D)|H(X)| + X(2ρ⌊X/T₀⌋ + 1)²·2τ_Q`: Region I (`c′ ≤ T₀`, if `E₂ ≠ 0`), Region I′
(`c ≤ T₀`, if `E₁ ≠ 0`, the swapped data), Region II (the rest, where `|p₁|, |p₂| ≤ X/T₀`). -/

namespace DodAngles.Cusp

open ZPhi QuadraticAlgebra

namespace LBData

variable (L : LBData)

lemma swap_rho_le : L.swap.ρ ≤ 2 * L.ρ := by
  simp only [ρ, swap, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Int.natAbs_neg]
  have h1 := Int.natAbs_add_le (L.r 0 1) (L.r 1 1)
  have h2 := Int.natAbs_add_le (L.r 0 0) (L.r 1 0)
  omega

open Classical in
/-- **Lemma B with explicit constants.** -/
theorem lemmaB_explicit (h : L.Ok) (hE : L.E1 ≠ 0 ∨ L.E2 ≠ 0) {a1 a2 D : ℤ} (ha1 : a1 ≠ 0) (ha2 : a2 ≠ 0)
    {X T0 : ℕ} (hX : 1 ≤ X) (hT0 : 1 ≤ T0) (A : ℕ) (hA : 1 ≤ A) (hA1 : |a1| ≤ A) (hA2 : |a2| ≤ A)
    (hE1 : |L.E1| ≤ A) (hE2 : |L.E2| ≤ A) (hm0 : |L.μ.re| ≤ A) (hm1 : |L.μ.im| ≤ A) (hn0 : |L.μ'.re| ≤ A)
    (hn1 : |L.μ'.im| ≤ A) (hρ : 2 * L.ρ ≤ A) (Dm : ℕ)
    (hDm : ∀ R : ℤ, R ≠ 0 → |R| ≤ 3 * ((6 * A ^ 3 * X ^ 2 : ℕ) : ℤ) ^ 2 → ZPhi.D (R : ZPhi) ≤ Dm) (τQ : ℕ)
    (hτ : ∀ Q ∈ box (L.ρ * (X / T0)), Q ≠ 0 → (QuadraticAlgebra.norm Q).natAbs.divisors.card ≤ τQ)
    (T : Finset Tup) (hT : ∀ t ∈ T, L.Good a1 a2 D X t) :
    T.card ≤ 2 * ((Dm * (2 * (ZPhi.L (6 * A ^ 3 * X ^ 2) + 1)) + 1) * (T0 * (Count141.H X).card)) +
      4 * (D.natAbs.divisors.card * (Count141.H X).card) +
      X * ((2 * (L.ρ * (X / T0)) + 1) ^ 2 * (2 * τQ)) := by
  set Bη := 6 * A ^ 3 * X ^ 2
  have hB : 1 ≤ Bη := by
    have hA0 : 0 < A := hA; have hX0 : 0 < X := hX
    have : 0 < 6 * A ^ 3 * X ^ 2 := by positivity
    omega
  have hρA : L.ρ ≤ A := by omega
  set RI := (Dm * (2 * (ZPhi.L Bη + 1)) + 1) * (T0 * (Count141.H X).card)
  -- Region I
  have hRA : (T.filter (fun t => L.E2 ≠ 0 ∧ t.2.1 ≤ (T0 : ℤ))).card ≤ RI := by
    by_cases hE2z : L.E2 = 0
    · have : T.filter (fun t => L.E2 ≠ 0 ∧ t.2.1 ≤ (T0 : ℤ)) = ∅ :=
        Finset.filter_false_of_mem (fun t _ h => h.1 hE2z)
      rw [this]; simp
    · have heq : T.filter (fun t => L.E2 ≠ 0 ∧ t.2.1 ≤ (T0 : ℤ)) = T.filter (fun t => t.2.1 ≤ (T0 : ℤ)) :=
        Finset.filter_congr (fun t _ => ⟨fun h => h.2, fun h' => ⟨hE2z, h'⟩⟩)
      rw [heq]
      exact L.regionI hE2z ha2 hB Dm hDm T hT (fun t ht _ =>
        L.eta_mem_box h A hA1 hA2 hE2 hm0 hm1 hn0 hn1 hρA hA (hT t ht))
  -- Region I′ (swapped)
  have hRB : (T.filter (fun t => L.E1 ≠ 0 ∧ t.1 ≤ (T0 : ℤ))).card ≤ RI := by
    by_cases hE1z : L.E1 = 0
    · have : T.filter (fun t => L.E1 ≠ 0 ∧ t.1 ≤ (T0 : ℤ)) = ∅ :=
        Finset.filter_false_of_mem (fun t _ h => h.1 hE1z)
      rw [this]; simp
    · have hT' : ∀ t ∈ T.image tswap, L.swap.Good a2 a1 (-D) X t := by
        intro t ht; obtain ⟨u, hu, rfl⟩ := Finset.mem_image.mp ht; exact L.good_swap (hT u hu)
      have hsw := L.swap.regionI (a1 := a2) (a2 := a1) (D := -D) (T0 := T0) hE1z ha1 hB Dm hDm (T.image tswap) hT'
        (fun t ht _ => L.swap.eta_mem_box (L.swap_ok h) A hA2 hA1 hE1 hn0 hn1 hm0 hm1
          ((L.swap_rho_le).trans hρ) hA (hT' t ht))
      refine le_trans ?_ hsw
      rw [← Finset.card_image_of_injective _ (Function.LeftInverse.injective tswap_tswap)]
      apply Finset.card_le_card
      intro t ht
      obtain ⟨u, hu, rfl⟩ := Finset.mem_image.mp ht
      obtain ⟨huT, -, hc⟩ := Finset.mem_filter.mp hu
      exact Finset.mem_filter.mpr ⟨Finset.mem_image_of_mem _ huT, hc⟩
  -- Region II
  set C := T.filter (fun t => ¬ (L.E2 ≠ 0 ∧ t.2.1 ≤ (T0 : ℤ)) ∧ ¬ (L.E1 ≠ 0 ∧ t.1 ≤ (T0 : ℤ)))
  have hCT : ∀ t ∈ C, L.Good a1 a2 D X t := fun t ht => hT t (Finset.mem_filter.mp ht).1
  have hP : ∀ t ∈ C, |L.p1 t.2.2.2.2| ≤ (X / T0 : ℕ) ∧ |L.p2 t.2.2.2.2| ≤ (X / T0 : ℕ) := by
    intro t ht
    obtain ⟨htT, hn1, hn2⟩ := Finset.mem_filter.mp ht
    obtain ⟨h1, h2, -, -, -, -, -, -, h9, h10, h11, h12, -⟩ := hT t htT
    have key : ∀ (c p : ℤ), (T0 : ℤ) < c → c * |p| ≤ X → |p| ≤ (X / T0 : ℕ) := by
      intro c p hc hcp
      have h3 : |p| * (T0 : ℤ) ≤ X := le_trans (by nlinarith [abs_nonneg p]) hcp
      have h4 : (|p|).toNat * T0 ≤ X := by
        have : ((|p|).toNat : ℤ) = |p| := Int.toNat_of_nonneg (abs_nonneg p)
        exact_mod_cast (show (((|p|).toNat * T0 : ℕ) : ℤ) ≤ X by push_cast; rw [this]; exact h3)
      have h5 : (|p|).toNat ≤ X / T0 := (Nat.le_div_iff_mul_le hT0).mpr h4
      have : ((|p|).toNat : ℤ) = |p| := Int.toNat_of_nonneg (abs_nonneg p)
      rw [← this]; exact_mod_cast h5
    rcases hE with hE1z | hE2z
    · have hc : (T0 : ℤ) < t.1 := by by_contra hc; exact hn2 ⟨hE1z, by omega⟩
      exact ⟨key _ _ hc h9, key _ _ hc h10⟩
    · have hc : (T0 : ℤ) < t.2.1 := by by_contra hc; exact hn1 ⟨hE2z, by omega⟩
      exact ⟨key _ _ hc h11, key _ _ hc h12⟩
  have hCU := L.regionII_U h ha1 ha2 C hCT
  have hCW := L.regionII_W h ha1 ha2 C hCT
  have hCUW := L.regionII_UW h hτ C hCT hP
  have hCsub : C ⊆ C.filter (fun t => L.U a1 a2 t = 0) ∪ C.filter (fun t => L.W a1 a2 t = 0) ∪
      C.filter (fun t => L.U a1 a2 t ≠ 0 ∧ L.W a1 a2 t ≠ 0) := by
    intro t ht
    by_cases hU : L.U a1 a2 t = 0
    · exact Finset.mem_union_left _ (Finset.mem_union_left _ (Finset.mem_filter.mpr ⟨ht, hU⟩))
    by_cases hW : L.W a1 a2 t = 0
    · exact Finset.mem_union_left _ (Finset.mem_union_right _ (Finset.mem_filter.mpr ⟨ht, hW⟩))
    · exact Finset.mem_union_right _ (Finset.mem_filter.mpr ⟨ht, hU, hW⟩)
  have hCcard : C.card ≤ 4 * (D.natAbs.divisors.card * (Count141.H X).card) +
      X * ((2 * (L.ρ * (X / T0)) + 1) ^ 2 * (2 * τQ)) := by
    refine (Finset.card_le_card hCsub).trans ?_
    refine (Finset.card_union_le _ _).trans ?_
    have := Finset.card_union_le (C.filter (fun t => L.U a1 a2 t = 0)) (C.filter (fun t => L.W a1 a2 t = 0))
    omega
  -- all of T
  have hTsub : T ⊆ T.filter (fun t => L.E2 ≠ 0 ∧ t.2.1 ≤ (T0 : ℤ)) ∪
      T.filter (fun t => L.E1 ≠ 0 ∧ t.1 ≤ (T0 : ℤ)) ∪ C := by
    intro t ht
    by_cases ha : L.E2 ≠ 0 ∧ t.2.1 ≤ (T0 : ℤ)
    · exact Finset.mem_union_left _ (Finset.mem_union_left _ (Finset.mem_filter.mpr ⟨ht, ha⟩))
    by_cases hb : L.E1 ≠ 0 ∧ t.1 ≤ (T0 : ℤ)
    · exact Finset.mem_union_left _ (Finset.mem_union_right _ (Finset.mem_filter.mpr ⟨ht, hb⟩))
    · exact Finset.mem_union_right _ (Finset.mem_filter.mpr ⟨ht, ha, hb⟩)
  refine (Finset.card_le_card hTsub).trans ?_
  refine (Finset.card_union_le _ _).trans ?_
  have := Finset.card_union_le (T.filter (fun t => L.E2 ≠ 0 ∧ t.2.1 ≤ (T0 : ℤ)))
    (T.filter (fun t => L.E1 ≠ 0 ∧ t.1 ≤ (T0 : ℤ)))
  omega

end LBData

end DodAngles.Cusp
