module

public import Mathlib
public import LoopEquality.Sixteen
public import LoopEquality.ArcTable

@[expose] public section

/-!
# The surviving terms at length 18

At `l = 18` the only terms of the change that survive the minimal-size lemmas have four crossing points and six
and eight edges on the two sides (`term18`, `sumWc_18_iff`); they are invariant under joint lattice translations and
regroup by translation classes (`sum18_regroup`), as at length 16.

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Classical

/-- The surviving terms of Theorem B at `l = 18` for the atom `a` and the crossing set `P`. -/
noncomputable def G18 (σ : ℤ → ZMod 3) (k : ℤ) (c : ℤ × ℤ) (a : Atom) (P : Finset (ℤ × ℤ)) : ℤ :=
  ∑ x ∈ idxSet 18 P P (OneCycleRel P),
    if P.card = 4 ∧ ((x.2.1 = 6 ∧ x.2.2 = 8) ∨ (x.2.1 = 8 ∧ x.2.2 = 6)) then Wc σ a k P x.1.1 x.2.1 * Af σ k c P x.1.2 x.2.2 else 0

/-- **The surviving terms are invariant under joint lattice translations.** -/
theorem G18_translate (σ : ℤ → ZMod 3) (k : ℤ) (c : ℤ × ℤ) {d : ℤ × ℤ} (hd : GoodVec d) (a : Atom)
    (P : Finset (ℤ × ℤ)) : G18 σ k c (posA d a) (trP d P) = G18 σ k c a P := by
  unfold G18
  symm
  apply Finset.sum_nbij' (fun x => ((trM d x.1.1, trM d x.1.2), x.2)) (fun x => ((trM (-d) x.1.1, trM (-d) x.1.2), x.2))
  · intro x hx; exact idx_tr_mem hx
  · intro x hx; have := idx_tr_mem (d := -d) hx; rwa [trP_trP_neg] at this
  · intro x _; simp [trM_trM_neg]
  · intro x _
    have : ∀ M, trM d (trM (-d) M) = M := fun M => by have := trM_neg (-d) M; rwa [neg_neg] at this
    simp [this]
  · intro x _
    simp only [card_trP]
    split_ifs
    · rw [Wc_translate hd, Af_translate hd]
    · rfl

/-! ## Reduction to the (6, 6) terms -/

theorem G18_support {σ : ℤ → ZMod 3} {k : ℤ} {c : ℤ × ℤ} (hc : GoodCentre σ k c) {v : Atom} (hv : ¬ IsFar k v)
    {P : Finset (ℤ × ℤ)} (h : G18 σ k c v P ≠ 0) : P ∈ famP σ v 18 k c ∧ P.Nonempty := by
  unfold G18 at h
  obtain ⟨x, hx, hne⟩ := Finset.exists_ne_zero_of_sum_ne_zero h
  split_ifs at hne with hcond
  · have hW := left_ne_zero_of_mul hne
    have hA := right_ne_zero_of_mul hne
    have hx' := Finset.mem_filter.mp hx
    have hPne : P.Nonempty := Finset.card_pos.mp (by omega)
    have hV := bonds_of_Wc hW
    have hw := window_of_term hc hv hPne hV hx'.2.2 hW hA
    rw [hx'.2.1] at hw
    refine ⟨?_, hPne⟩
    simp only [famP, Finset.mem_filter, Finset.mem_powerset]
    exact ⟨hw.trans Finset.subset_union_left, hPne, hV⟩
  · exact absurd rfl hne

/-- At `l = 18` every term is a minimal-root term or a (6, 8) or (8, 6) term with four crossing points. -/
theorem term18 {σ : ℤ → ZMod 3} {v : Atom} {k : ℤ} {c : ℤ × ℤ} (hc : GoodCentre σ k c) {P : Finset (ℤ × ℤ)}
    (hP : P ∈ famP σ v 18 k c) {x} (hx : x ∈ idxSet 18 P P (OneCycleRel P)) :
    Wc σ v k P x.1.1 x.2.1 * Af σ k c P x.1.2 x.2.2 =
      (if x.2.1 = P.card then Wc σ v k P x.1.1 x.2.1 * Af σ k c P x.1.2 x.2.2 else 0) +
      (if P.card = 4 ∧ ((x.2.1 = 6 ∧ x.2.2 = 8) ∨ (x.2.1 = 8 ∧ x.2.2 = 6)) then Wc σ v k P x.1.1 x.2.1 * Af σ k c P x.1.2 x.2.2 else 0) := by
  have hsum := (Finset.mem_filter.mp hx).2.1
  simp only [famP, Finset.mem_filter] at hP
  obtain ⟨-, hne, hV⟩ := hP
  by_cases h1 : x.2.1 = P.card
  · rw [if_pos h1, if_neg (by omega), add_zero]
  rw [if_neg h1, zero_add]
  by_cases h2 : P.card = 4 ∧ ((x.2.1 = 6 ∧ x.2.2 = 8) ∨ (x.2.1 = 8 ∧ x.2.2 = 6))
  · rw [if_pos h2]
  rw [if_neg h2]
  by_cases hr : x.2.1 < P.card
  · rw [Wc_zero hr, zero_mul]
  by_cases hs : x.2.2 < P.card
  · rw [Af_zero hs, mul_zero]
  by_cases hev : Even P.card
  swap
  · rw [Af_odd hev, mul_zero]
  by_cases hro : Even x.2.1
  swap
  · rw [Wc_odd_size hro, zero_mul]
  have hpos : 0 < P.card := Finset.card_pos.mpr hne
  obtain ⟨t, ht⟩ := hev
  obtain ⟨u, hu⟩ := hro
  have h24 : P.card = 2 ∨ P.card = 4 := by omega
  rcases h24 with h2' | h4
  · obtain ⟨a, b, hab, rfl⟩ := Finset.card_eq_two.mp h2'
    have ha := bondS_vert_iff.mp (hV a (by simp)); have hb := bondS_vert_iff.mp (hV b (by simp))
    have : Af σ k c {a, b} x.1.2 x.2.2 = 0 := by unfold Af; rw [Fc_two hc ha hb]; simp
    rw [this, mul_zero]
  · have : x.2.2 = P.card := by omega
    rw [this, Af_min hc, mul_zero]

/-- **At `l = 18` the change is carried by the (6, 8) and (8, 6) terms alone.** -/
theorem sumWc_18_iff {σ : ℤ → ZMod 3} {v : Atom} {k : ℤ} {c : ℤ × ℤ} (hc : GoodCentre σ k c) (hv : ¬ IsFar k v) :
    ∑ P ∈ famP σ v 18 k c, ∑ x ∈ idxSet 18 P P (OneCycleRel P), Wc σ v k P x.1.1 x.2.1 * Af σ k c P x.1.2 x.2.2 =
      ∑ P ∈ famP σ v 18 k c, G18 σ k c v P := by
  rw [Finset.sum_congr rfl (fun P hP => Finset.sum_congr rfl (fun x hx => term18 hc hP hx))]
  simp only [Finset.sum_add_distrib]
  rw [minRoot_zero hc hv, zero_add]
  rfl

/-! ## The shifts of `v` that can matter for a shape -/

/-- Shifts `f` with `v + 3 f` within 16 of a point of `S`. -/
def T18 (v : Atom) (S : Finset (ℤ × ℤ)) : Finset (ℤ × ℤ) :=
  S.biUnion (fun p =>
    Finset.Icc ((p.1 - v.2.1.1 - 16) / 3 - 1) ((p.1 - v.2.1.1 + 16) / 3 + 1) ×ˢ
    Finset.Icc ((p.2 - v.2.1.2 - 16) / 3 - 1) ((p.2 - v.2.1.2 + 16) / 3 + 1))

theorem mem_T18 {σ : ℤ → ZMod 3} {k : ℤ} {c : ℤ × ℤ} {v : Atom} {S : Finset (ℤ × ℤ)} {f : ℤ × ℤ}
    (h : G18 σ k c (posA (sc f) v) S ≠ 0) : f ∈ T18 v S := by
  unfold G18 at h
  obtain ⟨x, -, hne⟩ := Finset.exists_ne_zero_of_sum_ne_zero h
  split_ifs at hne with hcond
  · have hW := left_ne_zero_of_mul hne
    obtain ⟨p, hp, h1, h2⟩ := near_of_Wc hW
    have hr : x.2.1 ≤ 8 := by rcases hcond.2 with ⟨h, -⟩ | ⟨h, -⟩ <;> omega
    have h1 := h1.trans (by push_cast; omega : (2 * (x.2.1 : ℤ)) ≤ 16)
    have h2 := h2.trans (by push_cast; omega : (2 * (x.2.1 : ℤ)) ≤ 16)
    simp only [posA, sc, Prod.fst_add, Prod.snd_add] at h1 h2
    rw [abs_le] at h1 h2
    refine Finset.mem_biUnion.mpr ⟨p, hp, Finset.mem_product.mpr ⟨Finset.mem_Icc.mpr ⟨?_, ?_⟩, Finset.mem_Icc.mpr ⟨?_, ?_⟩⟩⟩ <;>
      push_cast at h1 h2 <;> omega
  · exact absurd rfl hne

/-- **Regrouped form of the length-18 sum**, for any list `Z` of class representatives containing every class that
carries a non-zero term. -/
theorem sum18_regroup {σ : ℤ → ZMod 3} {k : ℤ} {c : ℤ × ℤ} (hc : GoodCentre σ k c) {v : Atom} (hv : ¬ IsFar k v)
    (Z : Finset (Finset (ℤ × ℤ))) (hZ : ∀ P, G18 σ k c v P ≠ 0 → nrm P ∈ Z) (hZn : ∀ S ∈ Z, nrm S = S) :
    ∑ P ∈ famP σ v 18 k c, G18 σ k c v P = ∑ S ∈ Z, ∑ f ∈ T18 v S, G18 σ k c (posA (sc f) v) S :=
  regroup (G18 σ k c) v (fun f a P => G18_translate σ k c (goodVec_sc f) a P) _ (fun P h => (G18_support hc hv h).1)
    (fun P h => (G18_support hc hv h).2) Z hZ hZn (T18 v) (fun S f h => mem_T18 h)

end LoopEqualityProof
