module

public import Mathlib
public import LoopEquality.Law18b

@[expose] public section

/-!
# #102's law at length 18: the value of one flip

`hexI σ j` is `1` when bilayer `j` has the letter h. `Phi σ v` is #102's law term at the site `v`: for the lower atom of
bilayer `j`, `12 h_{j-2} + 30 h_{j-1} + 42 h_j + 24 h_{j+1}`; for the upper atom the mirror image. One flip at a bilayer
`k` above or at `v` changes `Phi` by `coefK (v.1 - k) v.2.2` times the change of `h_k` (`Phi_flipAt`), and the polygon
count by minus that (`flip18`), from the length-18 data (`sumG18_val`).

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Classical

noncomputable def hexI (σ : ℤ → ZMod 3) (j : ℤ) : ℤ := if IsHex σ j then 1 else 0

/-- **#102's law term** at the site `v`. -/
noncomputable def Phi (σ : ℤ → ZMod 3) (v : Atom) : ℤ :=
  if v.2.2 = 0 then 12 * hexI σ (v.1 - 2) + 30 * hexI σ (v.1 - 1) + 42 * hexI σ v.1 + 24 * hexI σ (v.1 + 1)
  else 12 * hexI σ (v.1 + 2) + 30 * hexI σ (v.1 + 1) + 42 * hexI σ v.1 + 24 * hexI σ (v.1 - 1)

theorem hexI_flipAt {σ : ℤ → ZMod 3} (hσ : IsStacking σ) (k j : ℤ) :
    hexI (flipAt σ k) j = if j = k then 1 - hexI σ k else hexI σ j := by
  unfold hexI
  by_cases h : j = k
  · subst h; simp only [flipAt_hex hσ, if_true]; split_ifs <;> simp_all
  · simp only [flipAt_hex hσ, h, if_false]

theorem hexI_mirS (σ : ℤ → ZMod 3) (j : ℤ) : hexI (mirS σ) (-j) = hexI σ j := by
  unfold hexI; simp only [mirS_hex]

theorem Phi_mir (σ : ℤ → ZMod 3) (v : Atom) : Phi (mirS σ) (mirA v) = Phi σ v := by
  obtain ⟨j, p, u⟩ := v
  have e : ∀ i, hexI (mirS σ) i = hexI σ (-i) := fun i => by rw [← hexI_mirS σ (-i), neg_neg]
  unfold Phi mirA
  simp only [e]
  fin_cases u
  · simp only [Fin.zero_eta, Fin.isValue, sub_zero, one_ne_zero, if_false, if_true]
    rw [show -(-j + 2) = j - 2 by ring, show -(-j + 1) = j - 1 by ring, show -(-j - 1) = j + 1 by ring, neg_neg]
    try ring
  · simp only [Fin.mk_one, Fin.isValue, sub_self, if_true, one_ne_zero, if_false]
    rw [show -(-j - 2) = j + 2 by ring, show -(-j - 1) = j + 1 by ring, show -(-j + 1) = j - 1 by ring, neg_neg]
    try ring

theorem hexI_01 (σ : ℤ → ZMod 3) (j : ℤ) : hexI σ j = 0 ∨ hexI σ j = 1 := by
  unfold hexI; split_ifs <;> simp

/-- **A flip at `k` changes `Phi` at a site at or below `k` by the coefficient times the change of `h_k`.** -/
theorem Phi_flipAt {σ : ℤ → ZMod 3} (hσ : IsStacking σ) {k : ℤ} {w : Atom} (hw : ¬ IsFar k w) :
    Phi (flipAt σ k) w - Phi σ w = coefK (w.1 - k) w.2.2 * (hexI (flipAt σ k) k - hexI σ k) := by
  have key : ∀ x, hexI (flipAt σ k) x = hexI σ x + (if x = k then 1 - 2 * hexI σ k else 0) := by
    intro x; rw [hexI_flipAt hσ]; split_ifs with h
    · subst h; ring
    · ring
  obtain ⟨j, p, u⟩ := w
  unfold IsFar at hw; simp only at hw
  have hle : j ≤ k := by omega
  have hup : u = 1 → j < k := by
    intro hu; by_contra h; exact hw (Or.inr ⟨by omega, hu⟩)
  simp only [Phi, coefK, key]
  have hu : u = 0 ∨ u = 1 := by fin_cases u <;> simp
  rcases hu with rfl | rfl
  · simp only [Fin.isValue, and_true, true_and, if_true, zero_ne_one, and_false, if_false]
    split_ifs <;> omega
  · have hjk := hup rfl
    simp only [Fin.isValue, one_ne_zero, if_false, and_false, and_true]
    split_ifs <;> omega

theorem dHex_eq {σ : ℤ → ZMod 3} (h0 : σ 0 = 0) : dHex (σ (-1)) (σ 1) = hexI (flipAt σ 0) 0 - hexI σ 0 := by
  have e1 : IsHex σ 0 ↔ σ 1 = σ (-1) := by
    unfold IsHex; rw [show (0 : ℤ) - 1 = -1 by norm_num, show (0 : ℤ) + 1 = 1 by norm_num]; exact eq_comm
  have f1 : flipAt σ 0 (-1) = σ (-1) := flipAt_of_le (by norm_num)
  have f2 : flipAt σ 0 1 = -σ 1 := by
    unfold flipAt tog; rw [if_neg (by norm_num), h0]; simp only [mul_zero, zero_sub]
    all_goals rfl
  have e2 : IsHex (flipAt σ 0) 0 ↔ -σ 1 = σ (-1) := by
    unfold IsHex; rw [show (0 : ℤ) - 1 = -1 by norm_num, show (0 : ℤ) + 1 = 1 by norm_num, f1, f2]; exact eq_comm
  unfold dHex hexI
  simp only [e1, e2]

theorem res_val {x : ℤ} {a : ZMod 3} (h : (x : ZMod 3) = a) : (x - (a.val : ℤ)) % 3 = 0 := by
  apply Int.emod_eq_zero_of_dvd
  apply (ZMod.intCast_zmod_eq_zero_iff_dvd _ 3).mp
  push_cast; rw [h]; simp

/-- **The value of the length-18 sum** for a flip at bilayer `0` (letter `0`) and a site below it. -/
theorem sumG18_val {σ : ℤ → ZMod 3} (hσ : IsStacking σ) (h0 : σ 0 = 0) {v : Atom} (hv : ¬ IsFar 0 v)
    (hs : IsSite σ v) :
    ∑ P ∈ famP σ v 18 0 (cDefault σ 0), G18 σ 0 (cDefault σ 0) v P = coefK v.1 v.2.2 * dHex (σ (-1)) (σ 1) := by
  have ha : σ (-1) ≠ 0 := by have := hσ (-1); rw [show (-1 : ℤ) + 1 = 0 by norm_num, h0] at this; exact Ne.symm this
  have ha₂ : σ (-2) ≠ σ (-1) := by have := hσ (-2); rw [show (-2 : ℤ) + 1 = -1 by norm_num] at this; exact Ne.symm this
  have hb : σ 1 ≠ 0 := by have := hσ 0; rw [zero_add, h0] at this; exact this
  have hb₂ : σ 2 ≠ σ 1 := by have := hσ 1; rw [show (1 : ℤ) + 1 = 2 by norm_num] at this; exact this
  rw [sumG18_of_data h0 hv (tabOK_of _ _ hb hb₂) (hc6_of _ _ hb hb₂) (hc8_of _ _ hb hb₂)]
  obtain ⟨j, p, u⟩ := v
  unfold IsFar at hv; simp only at hv
  by_cases hfar : j ≤ -3
  · have hz : coefK j u = 0 := by unfold coefK; split_ifs <;> first | rfl | omega
    rw [hz, zero_mul]
    apply List.sum_eq_zero
    intro x hx
    obtain ⟨q, -, rfl⟩ := List.mem_map.mp hx
    rw [shapeValRS_zero _ _ (v := (j, p, u)) hfar (by norm_num), shapeValRS_zero _ _ (v := (j, p, u)) hfar (by norm_num),
      add_zero]
  · have hk : (j = 0 ∧ u = 0) ∨ j = -1 ∨ j = -2 := by
      have hj : j ≤ 0 := by omega
      rcases (show j = 0 ∨ j = -1 ∨ j = -2 by omega) with h | h | h
      · left; refine ⟨h, ?_⟩
        by_contra hu
        exact hv (Or.inr ⟨h, by fin_cases u <;> simp_all⟩)
      · exact Or.inr (Or.inl h)
      · exact Or.inr (Or.inr h)
    -- the representative site of the same kind
    set v' := repA (σ (-1)) (σ (-2)) j u with hv'
    have hres : ((p.1 - v'.2.1.1) % 3 = 0) ∧ ((p.2 - v'.2.1.2) % 3 = 0) := by
      obtain ⟨s1, s2⟩ := hs
      simp only at s1 s2
      rcases hk with ⟨rfl, -⟩ | rfl | rfl
      · rw [h0] at s1 s2
        simp only [hv', repA, show ¬ ((0 : ℤ) = -1) by norm_num, show ¬ ((0 : ℤ) = -2) by norm_num, if_false, sub_zero]
        exact ⟨by simpa using res_val s1, by simpa using res_val s2⟩
      · simp only [hv', repA, if_true]; exact ⟨res_val s1, res_val s2⟩
      · simp only [hv', repA, show ¬ ((-2 : ℤ) = -1) by norm_num, if_false, if_true]; exact ⟨res_val s1, res_val s2⟩
    have hcong : ∀ q : Quad, shapeValRS (sab (σ (-1)) (σ (-2)) (σ 1) (σ 2)) 0 (0, 0) (j, p, u) 6 8 q.1 q.2.1 q.2.2.1 q.2.2.2 +
        shapeValRS (sab (σ (-1)) (σ (-2)) (σ 1) (σ 2)) 0 (0, 0) (j, p, u) 8 6 q.1 q.2.1 q.2.2.1 q.2.2.2 =
        shapeValRS (sab (σ (-1)) (σ (-2)) (σ 1) (σ 2)) 0 (0, 0) v' 6 8 q.1 q.2.1 q.2.2.1 q.2.2.2 +
        shapeValRS (sab (σ (-1)) (σ (-2)) (σ 1) (σ 2)) 0 (0, 0) v' 8 6 q.1 q.2.1 q.2.2.1 q.2.2.2 := by
      intro q
      rw [shapeValRS_congr _ _ _ (v := (j, p, u)) (v' := v') (by simp [hv', repA]) (by simp [hv', repA]) hres.1 hres.2,
        shapeValRS_congr _ _ _ (v := (j, p, u)) (v' := v') (by simp [hv', repA]) (by simp [hv', repA]) hres.1 hres.2]
    rw [List.map_congr_left (fun q _ => hcong q)]
    have hrows : ∀ q ∈ U18, shapeValRS (sab (σ (-1)) (σ (-2)) (σ 1) (σ 2)) 0 (0, 0) v' 6 8 q.1 q.2.1 q.2.2.1 q.2.2.2 +
        shapeValRS (sab (σ (-1)) (σ (-2)) (σ 1) (σ 2)) 0 (0, 0) v' 8 6 q.1 q.2.1 q.2.2.1 q.2.2.2 =
        combZ (rowW (Tof (σ (-1)) (σ (-2))) (mirA v') q) (rowA (Tof (σ 1) (σ 2)) q) := by
      intro q hq
      obtain ⟨hD, g1, g2, g3, g4, -⟩ := u18_props hq
      exact shapeVal18_eq (tabOK_of _ _ ha ha₂) (tabOK_of _ _ hb hb₂) v' hD g1 g2 g3 g4
    rw [List.map_congr_left hrows]
    exact S18_of _ _ _ _ ha ha₂ hb hb₂ j u hk

end LoopEqualityProof
