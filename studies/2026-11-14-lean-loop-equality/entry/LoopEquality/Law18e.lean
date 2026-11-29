module

public import Mathlib
public import LoopEquality.Law18d

@[expose] public section

/-!
# Theorem 5 (b) of #102 at length 18

`F18 σ v` (the number of polygons of length 18 through `v` plus #102's law term) is the same for any two stackings of
which `v` is a site (`corollaryF18`, the argument of `corollaryFL` with the law term carried along), and it does not
change under shifts, mirrors and relabellings. With diamond, which has no letter h, this gives
`p₁₈(v) = p₁₈(diamond) - Phi σ v` (`theorem5b_18`): for the lower atom of bilayer `j`,
`p₁₈(v) = 349236 - 12 h_{j-2} - 30 h_{j-1} - 42 h_j - 24 h_{j+1}` once diamond's number is put in, and the mirror image
for the upper atom.

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Classical

theorem hexI_congr {ρ τ : ℤ → ZMod 3} {j : ℤ} (h : IsHex ρ j ↔ IsHex τ j) : hexI ρ j = hexI τ j := by
  unfold hexI; split_ifs <;> simp_all

theorem Phi_congr {ρ τ : ℤ → ZMod 3} {v : Atom} (h : ∀ j, v.1 - 2 ≤ j → j ≤ v.1 + 2 → (IsHex ρ j ↔ IsHex τ j)) :
    Phi ρ v = Phi τ v := by
  have e : ∀ d : ℤ, -2 ≤ d → d ≤ 2 → hexI ρ (v.1 + d) = hexI τ (v.1 + d) := fun d h1 h2 =>
    hexI_congr (h _ (by omega) (by omega))
  have e0 := e 0 (by norm_num) (by norm_num); have e1 := e 1 (by norm_num) (by norm_num)
  have e2 := e 2 (by norm_num) (by norm_num); have e3 := e (-1) (by norm_num) (by norm_num)
  have e4 := e (-2) (by norm_num) (by norm_num)
  simp only [add_zero, ← sub_eq_add_neg] at e0 e3 e4
  unfold Phi
  rw [e0, e1, e2, e3, e4]

/-- **The count plus the law term is the same for any two stackings through `v`.** -/
theorem corollaryF18 {σ τ : ℤ → ZMod 3} (hσ : IsStacking σ) (hτ : IsStacking τ) {v : Atom}
    (hvσ : IsSite σ v) (hvτ : IsSite τ v) : F18 σ v = F18 τ v := by
  set l : ℕ := 18
  set W := Finset.Icc (v.1 - (l + 1 : ℕ) + 1) (v.1 + (l + 1 : ℕ)) with hW
  set D := W.filter (fun j => ¬ (IsHex σ j ↔ IsHex τ j)) with hD
  set σ1 := flipRun v σ D.toList with hσ1
  have hσ1s : IsStacking σ1 := flipRun_isStacking _ hσ
  have hcount1 : F18 σ1 v = F18 σ v := F18_flipRun _ σ hσ hvσ
  have hhex1 : ∀ j, v.1 - (l + 1 : ℕ) + 1 ≤ j → j ≤ v.1 + (l + 1 : ℕ) → (IsHex σ1 j ↔ IsHex τ j) := by
    intro j h1 h2
    rw [hσ1, flipRun_hex _ hσ j]
    have hjW : j ∈ W := Finset.mem_Icc.mpr ⟨h1, h2⟩
    by_cases hdiff : IsHex σ j ↔ IsHex τ j
    · have : j ∉ D := fun h => (Finset.mem_filter.mp h).2 hdiff
      rw [List.count_eq_zero_of_not_mem (by rwa [Finset.mem_toList])]
      simp only [Nat.even_iff, Nat.zero_mod, iff_true]; exact hdiff
    · have hjD : j ∈ D := Finset.mem_filter.mpr ⟨hjW, hdiff⟩
      rw [List.count_eq_one_of_mem (Finset.nodup_toList D) (by rwa [Finset.mem_toList])]
      simp only [Nat.even_iff, Nat.one_mod]
      tauto
  have hv1 : σ1 v.1 = τ v.1 := by rw [hσ1, flipRun_at_v]; exact hvσ.1.symm.trans hvτ.1
  have hloc : ∀ ρ : ℤ → ZMod 3, IsStacking ρ → ρ v.1 = τ v.1 → ρ (v.1 + 1) = τ (v.1 + 1) →
      (∀ j, v.1 - (l + 1 : ℕ) + 1 ≤ j → j ≤ v.1 + (l + 1 : ℕ) → (IsHex ρ j ↔ IsHex τ j)) →
      F18 ρ v = F18 τ v := by
    intro ρ hρ h0 h1 hh
    unfold F18
    have hP : PolysQ (fun _ => True) ρ v 18 = PolysQ (fun _ => True) τ v 18 := by
      apply polysQ_local
      intro j hj1 hj2
      exact eq_window hρ hτ (l + 1) h0 h1 hh j (by push_cast; omega) (by push_cast; omega)
    rw [← polysQ_true, ← polysQ_true, hP,
      Phi_congr (fun j h1 h2 => hh j (by push_cast; omega) (by push_cast; omega))]
  by_cases hnext : σ1 (v.1 + 1) = τ (v.1 + 1)
  · rw [← hcount1, hloc σ1 hσ1s hv1 hnext hhex1]
  · obtain ⟨a, ha⟩ : ∃ a, a = σ1 v.1 := ⟨_, rfl⟩
    obtain ⟨ρ, hρ⟩ : ∃ ρ : ℤ → ZMod 3, ρ = fun j => tog a (σ1 j) := ⟨_, rfl⟩
    have hρs : IsStacking ρ := by rw [hρ]; exact isStacking_tog hσ1s a
    have hρ0 : ρ v.1 = τ v.1 := by
      rw [hρ]; show tog a (σ1 v.1) = τ v.1; rw [← ha, tog_self, ha, hv1]
    have hρ1 : ρ (v.1 + 1) = τ (v.1 + 1) := by
      rw [hρ]; show tog a (σ1 (v.1 + 1)) = τ (v.1 + 1)
      have hx : τ (v.1 + 1) ≠ a := by rw [ha, hv1]; exact hτ v.1
      have hy : σ1 (v.1 + 1) ≠ a := by rw [ha]; exact hσ1s v.1
      exact ((eq_tog_iff_ne a _ _ hx hy).mpr (fun h => hnext h.symm)).symm
    have hρhex : ∀ j, v.1 - (l + 1 : ℕ) + 1 ≤ j → j ≤ v.1 + (l + 1 : ℕ) → (IsHex ρ j ↔ IsHex τ j) := by
      intro j h1 h2; rw [hρ, hex_tog]; exact hhex1 j h1 h2
    set c : ℤ × ℤ := (((2 * a).val : ℤ), ((2 * a).val : ℤ)) with hc
    have hcg : (c.1 : ZMod 3) = 2 * a ∧ (c.2 : ZMod 3) = 2 * a := by simp [hc]
    have hrel := ncard_polysQ_relabel (fun _ => True) (σ := σ1) hcg v 18
    set d : ℤ × ℤ := v.2.1 + v.2.1 - c with hd
    have hvpos : (v.2.1.1 : ZMod 3) = a ∧ (v.2.1.2 : ZMod 3) = a := by
      rw [ha, hσ1, flipRun_at_v]; exact hvσ
    have hd0 : (d.1 : ZMod 3) = 0 ∧ (d.2 : ZMod 3) = 0 := by
      simp only [hd, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Int.cast_sub, Int.cast_add,
        hvpos.1, hvpos.2, hcg.1, hcg.2]
      constructor <;> ring
    have htr := ncard_polysQ_translate (Q := fun _ => True) (σ := ρ) hd0 (htA c v) 18
    have hback : trA d (htA c v) = v := by
      obtain ⟨j, p, u⟩ := v
      simp only [trA, htA, hd]
      congr 1; congr 1; abel
    rw [hback] at htr
    have hPhi : Phi σ1 v = Phi ρ v := Phi_congr (fun j _ _ => by rw [hρ, hex_tog])
    have hF : F18 σ1 v = F18 ρ v := by
      unfold F18
      rw [← polysQ_true, ← polysQ_true, hrel, ← hρ, htr, hPhi]
    rw [← hcount1, hF, hloc ρ hρs hρ0 hρ1 hρhex]

theorem F18_shift (σ : ℤ → ZMod 3) (m : ℤ) (v : Atom) :
    F18 σ v = F18 (fun j => σ (j - m)) (shiftA m v) := by
  unfold F18
  rw [← polysQ_true, ← polysQ_true, ← ncard_true_shift σ m v 18]
  congr 1
  have e : ∀ i, hexI (fun j => σ (j - m)) (i + m) = hexI σ i := fun i => by
    have h : IsHex (fun j => σ (j - m)) (i + m) ↔ IsHex σ i := by
      unfold IsHex; beta_reduce; rw [show i + m - 1 - m = i - 1 by ring, show i + m + 1 - m = i + 1 by ring]
    unfold hexI; split_ifs <;> simp_all
  obtain ⟨j, p, u⟩ := v
  simp only [Phi, shiftA]
  rw [show j + m - 2 = (j - 2) + m by ring, show j + m - 1 = (j - 1) + m by ring,
    show j + m + 1 = (j + 1) + m by ring, show j + m + 2 = (j + 2) + m by ring, e, e, e, e, e]
  by_cases hu : u = 0 <;> simp [hu]

theorem F18_pos (σ : ℤ → ZMod 3) {d : ℤ × ℤ} {s : ZMod 3} (hd : (d.1 : ZMod 3) = s ∧ (d.2 : ZMod 3) = s) (v : Atom) :
    F18 σ v = F18 (fun j => σ j + s) (posA d v) := by
  unfold F18
  rw [← polysQ_true, ← polysQ_true, ← ncard_true_pos σ hd v 18]
  congr 1
  have e : ∀ i, hexI (fun j => σ j + s) i = hexI σ i := fun i =>
    hexI_congr (by unfold IsHex; simp only [add_left_inj])
  obtain ⟨j, p, u⟩ := v
  simp only [Phi, posA, e]

theorem Phi_diamond (v : Atom) : Phi diamond v = 0 := by
  have h : ∀ j, hexI diamond j = 0 := by
    intro j; unfold hexI IsHex diamond
    rw [if_neg]
    intro h
    have h2 : ((j - 1 : ℤ) : ZMod 3) + 2 = ((j + 1 : ℤ) : ZMod 3) := by push_cast; ring
    rw [h] at h2
    have : (2 : ZMod 3) = 0 := by simpa using h2
    exact absurd this (by decide)
  unfold Phi; simp only [h]; split_ifs <;> ring

/-- **Theorem 5 (b) of #102 at length 18.** For every stacking `σ` and every site `v` of it, the number of polygons of
length 18 through `v` is diamond's number minus #102's law term `Phi σ v`. -/
theorem theorem5b_18 {σ : ℤ → ZMod 3} (hσ : IsStacking σ) {v : Atom} (hv : IsSite σ v) :
    ((Polys σ v 18).ncard : ℤ) = (Polys diamond (0, (0, 0), 0) 18).ncard - Phi σ v := by
  have key : F18 σ v = F18 diamond (0, (0, 0), 0) := by
    obtain ⟨j, p, u⟩ := v
    rw [F18_shift σ (-j) (j, p, u)]
    set σ1 : ℤ → ZMod 3 := fun i => σ (i - -j) with hσ1
    have hs1 : shiftA (-j) (j, p, u) = (0, p, u) := by simp [shiftA]
    rw [hs1]
    have hσ1s : IsStacking σ1 := isStacking_shiftL hσ j
    have hv1 : IsSite σ1 (0, p, u) := by unfold IsSite at hv ⊢; simpa [hσ1] using hv
    obtain ⟨σ2, hσ2s, hv2, h2⟩ : ∃ σ2 : ℤ → ZMod 3, IsStacking σ2 ∧ IsSite σ2 (0, p, 0) ∧
        F18 σ1 (0, p, u) = F18 σ2 (0, p, 0) := by
      fin_cases u
      · exact ⟨σ1, hσ1s, hv1, rfl⟩
      · refine ⟨mirS σ1, mirS_isStacking hσ1s, ?_, ?_⟩
        · have := isSite_mirA hv1; simpa [mirA] using this
        · show F18 σ1 (0, p, 1) = F18 (mirS σ1) (0, p, 0)
          rw [← F18_mir σ1 (0, p, 1)]
          congr 1
    rw [h2]
    have hd : ((-p).1 : ZMod 3) = -σ2 0 ∧ ((-p).2 : ZMod 3) = -σ2 0 := by
      unfold IsSite at hv2; simp only at hv2
      refine ⟨?_, ?_⟩ <;> simp only [Prod.fst_neg, Prod.snd_neg, Int.cast_neg, hv2.1, hv2.2] <;> rfl
    rw [F18_pos σ2 hd (0, p, 0)]
    have hp : posA (-p) (0, p, 0) = (0, (0, 0), 0) := by simp [posA]; rfl
    rw [hp]
    set σ3 : ℤ → ZMod 3 := fun i => σ2 i + -σ2 0 with hσ3
    have hσ3s : IsStacking σ3 := isStacking_addL hσ2s _
    have hv3 : IsSite σ3 (0, (0, 0), 0) := by
      unfold IsSite
      refine ⟨?_, ?_⟩ <;> simp only [hσ3, Int.cast_zero] <;> exact (add_neg_cancel _).symm
    have hvd : IsSite diamond (0, (0, 0), 0) := by unfold IsSite diamond; simp
    exact corollaryF18 hσ3s diamond_isStacking hv3 hvd
  unfold F18 at key
  rw [Phi_diamond, add_zero] at key
  linarith

end LoopEqualityProof
