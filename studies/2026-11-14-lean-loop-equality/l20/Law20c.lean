module

public import Mathlib
public import LoopEquality.Law20b
public import LoopEquality.Law18e

@[expose] public section

/-!
# Theorem 5 (b) of #102 at length 20

As `Law18c`, `Law18d` and `Law18e`, at length 20. `Phi20 σ v` is #102's law term at length 20: for the lower atom of
bilayer `j`, `30 h_{j-2} + 114 h_{j-1} + 204 h_j + 12 h_{j+1}`; for the upper atom the mirror image. One flip at a bilayer
`k` at or above `v` changes `Phi20` by `coefK20 (v.1 - k) v.2.2` times the change of `h_k` (`Phi20_flipAt`), and the
number of polygons of length 20 through `v` by minus that (`flip20`, from `flip_change`, `sumWc_20_iff` and the length-20
data through `sumG20_val`). So `F20 σ v = p₂₀(v) + Phi20 σ v` is the same for any two stackings of which `v` is a site
(`corollaryF20`), and with diamond, which has no letter h, `p₂₀(v) = p₂₀(diamond) - Phi20 σ v` (`theorem5b_20`).

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Classical

/-- **#102's law term at length 20** at the site `v`: for the lower atom of bilayer `j`,
`30 h_{j-2} + 114 h_{j-1} + 204 h_j + 12 h_{j+1}`; for the upper atom the mirror image. -/
noncomputable def Phi20 (σ : ℤ → ZMod 3) (v : Atom) : ℤ :=
  if v.2.2 = 0 then 30 * hexI σ (v.1 - 2) + 114 * hexI σ (v.1 - 1) + 204 * hexI σ v.1 + 12 * hexI σ (v.1 + 1)
  else 30 * hexI σ (v.1 + 2) + 114 * hexI σ (v.1 + 1) + 204 * hexI σ v.1 + 12 * hexI σ (v.1 - 1)

theorem Phi20_mir (σ : ℤ → ZMod 3) (v : Atom) : Phi20 (mirS σ) (mirA v) = Phi20 σ v := by
  obtain ⟨j, p, u⟩ := v
  have e : ∀ i, hexI (mirS σ) i = hexI σ (-i) := fun i => by rw [← hexI_mirS σ (-i), neg_neg]
  unfold Phi20 mirA
  simp only [e]
  fin_cases u
  · simp only [Fin.zero_eta, Fin.isValue, sub_zero, one_ne_zero, if_false, if_true]
    rw [show -(-j + 2) = j - 2 by ring, show -(-j + 1) = j - 1 by ring, show -(-j - 1) = j + 1 by ring, neg_neg]
    try ring
  · simp only [Fin.mk_one, Fin.isValue, sub_self, if_true, one_ne_zero, if_false]
    rw [show -(-j - 2) = j + 2 by ring, show -(-j - 1) = j + 1 by ring, show -(-j + 1) = j - 1 by ring, neg_neg]
    try ring

/-- **A flip at `k` changes `Phi20` at a site at or below `k` by the coefficient times the change of `h_k`.** -/
theorem Phi20_flipAt {σ : ℤ → ZMod 3} (hσ : IsStacking σ) {k : ℤ} {w : Atom} (hw : ¬ IsFar k w) :
    Phi20 (flipAt σ k) w - Phi20 σ w = coefK20 (w.1 - k) w.2.2 * (hexI (flipAt σ k) k - hexI σ k) := by
  have key : ∀ x, hexI (flipAt σ k) x = hexI σ x + (if x = k then 1 - 2 * hexI σ k else 0) := by
    intro x; rw [hexI_flipAt hσ]; split_ifs with h
    · subst h; ring
    · ring
  obtain ⟨j, p, u⟩ := w
  unfold IsFar at hw; simp only at hw
  have hle : j ≤ k := by omega
  have hup : u = 1 → j < k := by
    intro hu; by_contra h; exact hw (Or.inr ⟨by omega, hu⟩)
  simp only [Phi20, coefK20, key]
  have hu : u = 0 ∨ u = 1 := by fin_cases u <;> simp
  rcases hu with rfl | rfl
  · simp only [Fin.isValue, and_true, true_and, if_true, zero_ne_one, and_false, if_false]
    split_ifs <;> omega
  · have hjk := hup rfl
    simp only [Fin.isValue, one_ne_zero, if_false, and_false, and_true]
    split_ifs <;> omega

/-- **The value of the length-20 sum** for a flip at bilayer `0` (letter `0`) and a site below it. -/
theorem sumG20_val {σ : ℤ → ZMod 3} (hσ : IsStacking σ) (h0 : σ 0 = 0) {v : Atom} (hv : ¬ IsFar 0 v)
    (hs : IsSite σ v) :
    ∑ P ∈ famP σ v 20 0 (cDefault σ 0), G20 σ 0 (cDefault σ 0) v P = coefK20 v.1 v.2.2 * dHex (σ (-1)) (σ 1) := by
  have ha : σ (-1) ≠ 0 := by have := hσ (-1); rw [show (-1 : ℤ) + 1 = 0 by norm_num, h0] at this; exact Ne.symm this
  have ha₂ : σ (-2) ≠ σ (-1) := by have := hσ (-2); rw [show (-2 : ℤ) + 1 = -1 by norm_num] at this; exact Ne.symm this
  have hb : σ 1 ≠ 0 := by have := hσ 0; rw [zero_add, h0] at this; exact this
  have hb₂ : σ 2 ≠ σ 1 := by have := hσ 1; rw [show (1 : ℤ) + 1 = 2 by norm_num] at this; exact this
  rw [sumG20_of_data h0 hv (afc20_of _ _ hb hb₂)]
  obtain ⟨j, p, u⟩ := v
  unfold IsFar at hv; simp only at hv
  by_cases hfar : j ≤ -3
  · have hz : coefK20 j u = 0 := by unfold coefK20; split_ifs <;> first | rfl | omega
    rw [hz, zero_mul]
    apply List.sum_eq_zero
    intro x hx
    obtain ⟨q, hq, rfl⟩ := List.mem_map.mp hx
    have hD := (u20_props hq).1
    rw [shapeValRS_zero10 _ _ (v := (j, p, u)) hfar (by norm_num) hD,
      shapeValRS_zero10 _ _ (v := (j, p, u)) hfar (by norm_num) hD,
      shapeValRS_zero10 _ _ (v := (j, p, u)) hfar (by norm_num) hD]
    ring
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
    have hc1 : ∀ (r s : ℕ) (q : Quad), shapeValRS (sab (σ (-1)) (σ (-2)) (σ 1) (σ 2)) 0 (0, 0) (j, p, u) r s q.1 q.2.1 q.2.2.1 q.2.2.2 =
        shapeValRS (sab (σ (-1)) (σ (-2)) (σ 1) (σ 2)) 0 (0, 0) v' r s q.1 q.2.1 q.2.2.1 q.2.2.2 := fun r s q =>
      shapeValRS_congr _ _ _ (v := (j, p, u)) (v' := v') (by simp [hv', repA]) (by simp [hv', repA]) hres.1 hres.2 r s _ _ _ _
    simp only [hc1]
    have hrows : ∀ q ∈ U20, shapeValRS (sab (σ (-1)) (σ (-2)) (σ 1) (σ 2)) 0 (0, 0) v' 6 10 q.1 q.2.1 q.2.2.1 q.2.2.2 +
        shapeValRS (sab (σ (-1)) (σ (-2)) (σ 1) (σ 2)) 0 (0, 0) v' 8 8 q.1 q.2.1 q.2.2.1 q.2.2.2 +
        shapeValRS (sab (σ (-1)) (σ (-2)) (σ 1) (σ 2)) 0 (0, 0) v' 10 6 q.1 q.2.1 q.2.2.1 q.2.2.2 =
        combZ20 (rowW20 (Tof20 (σ (-1)) (σ (-2))) (mirA v') q) (rowA20 (Tof20 (σ 1) (σ 2)) q) := by
      intro q hq
      obtain ⟨hD, g1, g2, g3, g4, -⟩ := u20_props hq
      exact shapeVal20_eq (tabOK20_of _ _ ha ha₂) (tabOK20_of _ _ hb hb₂) v' hD g1 g2 g3 g4
    rw [List.map_congr_left hrows]
    exact S20_of _ _ _ _ ha ha₂ hb hb₂ j u hk

/-- **One flip at bilayer `0` (letter `0`).** -/
theorem flip20_norm {σ : ℤ → ZMod 3} (hσ : IsStacking σ) (h0 : σ 0 = 0) {v : Atom} (hv : ¬ IsFar 0 v)
    (hs : IsSite σ v) :
    ((Polys (flipAt σ 0) v 20).ncard : ℤ) - (Polys σ v 20).ncard =
      -(coefK20 v.1 v.2.2 * (hexI (flipAt σ 0) 0 - hexI σ 0)) := by
  rw [flip_change σ 0 hv 20, sumWc_20_iff (goodCentre_cDefault σ 0) hv, sumG20_val hσ h0 hv hs, dHex_eq h0]

/-- **One flip at any bilayer `k` at or above the site.** -/
theorem flip20 {τ : ℤ → ZMod 3} (hτ : IsStacking τ) (k : ℤ) {w : Atom} (hw : ¬ IsFar k w) (hs : IsSite τ w) :
    ((Polys (flipAt τ k) w 20).ncard : ℤ) - (Polys τ w 20).ncard =
      -(coefK20 (w.1 - k) w.2.2 * (hexI (flipAt τ k) k - hexI τ k)) := by
  rw [← polysQ_true, ← polysQ_true]
  rw [ncard_true_shift τ (-k) w 20, ncard_true_shift (flipAt τ k) (-k) w 20, flipAt_shift]
  set σ₁ : ℤ → ZMod 3 := fun j => τ (j - -k) with hσ₁
  set w₁ := shiftA (-k) w with hw₁def
  have hw₁ : ¬ IsFar 0 w₁ := by
    unfold IsFar at hw ⊢; simp only [w₁, shiftA]; omega
  set s : ZMod 3 := -σ₁ 0
  have hd : (((s.val : ℤ), (s.val : ℤ)).1 : ZMod 3) = s ∧ (((s.val : ℤ), (s.val : ℤ)).2 : ZMod 3) = s := by simp
  rw [ncard_true_pos σ₁ hd w₁ 20, ncard_true_pos (flipAt σ₁ 0) hd w₁ 20, flipAt_add]
  set σ₂ : ℤ → ZMod 3 := fun j => σ₁ j + s with hσ₂
  have h0 : σ₂ 0 = 0 := add_neg_cancel (σ₁ 0)
  set w₂ := posA ((s.val : ℤ), (s.val : ℤ)) w₁ with hw₂def
  have hw₂ : ¬ IsFar 0 w₂ := by unfold IsFar at hw₁ ⊢; simp only [w₂, posA]; exact hw₁
  have hσ₂s : IsStacking σ₂ := isStacking_addL (isStacking_shiftL hτ k) s
  have hs₂ : IsSite σ₂ w₂ := by
    obtain ⟨s1, s2⟩ := hs
    have hj : w₂.1 - -k = w.1 := by simp [w₂, w₁, posA, shiftA]
    refine ⟨?_, ?_⟩
    · show ((w.2.1.1 + (s.val : ℤ) : ℤ) : ZMod 3) = τ (w₂.1 - -k) + s
      rw [hj]; push_cast; rw [ZMod.natCast_zmod_val, s1]
    · show ((w.2.1.2 + (s.val : ℤ) : ℤ) : ZMod 3) = τ (w₂.1 - -k) + s
      rw [hj]; push_cast; rw [ZMod.natCast_zmod_val, s2]
  rw [polysQ_true, polysQ_true, flip20_norm hσ₂s h0 hw₂ hs₂]
  have e1 : w₂.1 = w.1 - k := by simp [w₂, w₁, posA, shiftA]; ring
  have e2 : w₂.2.2 = w.2.2 := by simp [w₂, w₁, posA, shiftA]
  have e3 : hexI σ₂ 0 = hexI τ k := by
    rw [hσ₂, hσ₁]; rw [hexI_shift_add τ k s 0, zero_add]
  have e4 : hexI (flipAt σ₂ 0) 0 = hexI (flipAt τ k) k := by
    rw [hσ₂, ← flipAt_add, hσ₁, ← flipAt_shift, hexI_shift_add (flipAt τ k) k s 0, zero_add]
  rw [e1, e2, e3, e4]

/-- The count plus #102's law term. -/
noncomputable def F20 (σ : ℤ → ZMod 3) (v : Atom) : ℤ := ((Polys σ v 20).ncard : ℤ) + Phi20 σ v

theorem F20_flipAt {σ : ℤ → ZMod 3} (hσ : IsStacking σ) {k : ℤ} {w : Atom} (hw : ¬ IsFar k w) (hs : IsSite σ w) :
    F20 (flipAt σ k) w = F20 σ w := by
  unfold F20
  have h1 := flip20 hσ k hw hs
  have h2 := Phi20_flipAt hσ hw
  linarith

theorem F20_mir (σ : ℤ → ZMod 3) (v : Atom) : F20 (mirS σ) (mirA v) = F20 σ v := by
  unfold F20
  rw [Phi20_mir, ← polysQ_true, ← polysQ_true, ncard_polysQ_mirror (fun _ => True) σ v 20, mirQ_true]

theorem F20_flipBelow {σ : ℤ → ZMod 3} (hσ : IsStacking σ) {k : ℤ} {v : Atom} (hv : IsFar k v) (hs : IsSite σ v) :
    F20 (flipBelow σ k) v = F20 σ v := by
  rw [← F20_mir (flipBelow σ k) v, mirS_flipBelow, ← F20_mir σ v]
  have hroot : ¬ IsFar (-k) (mirA v) := fun h => (isFar_mirA.mp h) hv
  exact F20_flipAt (mirS_isStacking hσ) hroot (isSite_mirA hs)

theorem F20_flipFor {σ : ℤ → ZMod 3} (hσ : IsStacking σ) {v : Atom} (hs : IsSite σ v) (k : ℤ) :
    F20 (flipFor v σ k) v = F20 σ v := by
  unfold flipFor; split
  · next h => exact F20_flipBelow hσ h hs
  · next h => exact F20_flipAt hσ h hs

theorem F20_flipRun {v : Atom} : ∀ (ks : List ℤ) (σ : ℤ → ZMod 3), IsStacking σ → IsSite σ v →
    F20 (flipRun v σ ks) v = F20 σ v
  | [], _, _, _ => rfl
  | k :: ks, σ, hσ, hs => by
    show F20 (flipRun v (flipFor v σ k) ks) v = _
    rw [F20_flipRun ks _ (flipFor_isStacking hσ k) (isSite_of_at (flipFor_at_v v σ k) hs), F20_flipFor hσ hs]

theorem Phi20_congr {ρ τ : ℤ → ZMod 3} {v : Atom} (h : ∀ j, v.1 - 2 ≤ j → j ≤ v.1 + 2 → (IsHex ρ j ↔ IsHex τ j)) :
    Phi20 ρ v = Phi20 τ v := by
  have e : ∀ d : ℤ, -2 ≤ d → d ≤ 2 → hexI ρ (v.1 + d) = hexI τ (v.1 + d) := fun d h1 h2 =>
    hexI_congr (h _ (by omega) (by omega))
  have e0 := e 0 (by norm_num) (by norm_num); have e1 := e 1 (by norm_num) (by norm_num)
  have e2 := e 2 (by norm_num) (by norm_num); have e3 := e (-1) (by norm_num) (by norm_num)
  have e4 := e (-2) (by norm_num) (by norm_num)
  simp only [add_zero, ← sub_eq_add_neg] at e0 e3 e4
  unfold Phi20
  rw [e0, e1, e2, e3, e4]

/-- **The count plus the law term is the same for any two stackings through `v`.** -/
theorem corollaryF20 {σ τ : ℤ → ZMod 3} (hσ : IsStacking σ) (hτ : IsStacking τ) {v : Atom}
    (hvσ : IsSite σ v) (hvτ : IsSite τ v) : F20 σ v = F20 τ v := by
  set l : ℕ := 20
  set W := Finset.Icc (v.1 - (l + 1 : ℕ) + 1) (v.1 + (l + 1 : ℕ)) with hW
  set D := W.filter (fun j => ¬ (IsHex σ j ↔ IsHex τ j)) with hD
  set σ1 := flipRun v σ D.toList with hσ1
  have hσ1s : IsStacking σ1 := flipRun_isStacking _ hσ
  have hcount1 : F20 σ1 v = F20 σ v := F20_flipRun _ σ hσ hvσ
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
      F20 ρ v = F20 τ v := by
    intro ρ hρ h0 h1 hh
    unfold F20
    have hP : PolysQ (fun _ => True) ρ v 20 = PolysQ (fun _ => True) τ v 20 := by
      apply polysQ_local
      intro j hj1 hj2
      exact eq_window hρ hτ (l + 1) h0 h1 hh j (by push_cast; omega) (by push_cast; omega)
    rw [← polysQ_true, ← polysQ_true, hP,
      Phi20_congr (fun j h1 h2 => hh j (by push_cast; omega) (by push_cast; omega))]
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
    have hrel := ncard_polysQ_relabel (fun _ => True) (σ := σ1) hcg v 20
    set d : ℤ × ℤ := v.2.1 + v.2.1 - c with hd
    have hvpos : (v.2.1.1 : ZMod 3) = a ∧ (v.2.1.2 : ZMod 3) = a := by
      rw [ha, hσ1, flipRun_at_v]; exact hvσ
    have hd0 : (d.1 : ZMod 3) = 0 ∧ (d.2 : ZMod 3) = 0 := by
      simp only [hd, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Int.cast_sub, Int.cast_add,
        hvpos.1, hvpos.2, hcg.1, hcg.2]
      constructor <;> ring
    have htr := ncard_polysQ_translate (Q := fun _ => True) (σ := ρ) hd0 (htA c v) 20
    have hback : trA d (htA c v) = v := by
      obtain ⟨j, p, u⟩ := v
      simp only [trA, htA, hd]
      congr 1; congr 1; abel
    rw [hback] at htr
    have hPhi : Phi20 σ1 v = Phi20 ρ v := Phi20_congr (fun j _ _ => by rw [hρ, hex_tog])
    have hF : F20 σ1 v = F20 ρ v := by
      unfold F20
      rw [← polysQ_true, ← polysQ_true, hrel, ← hρ, htr, hPhi]
    rw [← hcount1, hF, hloc ρ hρs hρ0 hρ1 hρhex]

theorem F20_shift (σ : ℤ → ZMod 3) (m : ℤ) (v : Atom) :
    F20 σ v = F20 (fun j => σ (j - m)) (shiftA m v) := by
  unfold F20
  rw [← polysQ_true, ← polysQ_true, ← ncard_true_shift σ m v 20]
  congr 1
  have e : ∀ i, hexI (fun j => σ (j - m)) (i + m) = hexI σ i := fun i => by
    have h : IsHex (fun j => σ (j - m)) (i + m) ↔ IsHex σ i := by
      unfold IsHex; beta_reduce; rw [show i + m - 1 - m = i - 1 by ring, show i + m + 1 - m = i + 1 by ring]
    unfold hexI; split_ifs <;> simp_all
  obtain ⟨j, p, u⟩ := v
  simp only [Phi20, shiftA]
  rw [show j + m - 2 = (j - 2) + m by ring, show j + m - 1 = (j - 1) + m by ring,
    show j + m + 1 = (j + 1) + m by ring, show j + m + 2 = (j + 2) + m by ring, e, e, e, e, e]
  by_cases hu : u = 0 <;> simp [hu]

theorem F20_pos (σ : ℤ → ZMod 3) {d : ℤ × ℤ} {s : ZMod 3} (hd : (d.1 : ZMod 3) = s ∧ (d.2 : ZMod 3) = s) (v : Atom) :
    F20 σ v = F20 (fun j => σ j + s) (posA d v) := by
  unfold F20
  rw [← polysQ_true, ← polysQ_true, ← ncard_true_pos σ hd v 20]
  congr 1
  have e : ∀ i, hexI (fun j => σ j + s) i = hexI σ i := fun i =>
    hexI_congr (by unfold IsHex; simp only [add_left_inj])
  obtain ⟨j, p, u⟩ := v
  simp only [Phi20, posA, e]

theorem Phi20_diamond (v : Atom) : Phi20 diamond v = 0 := by
  have h : ∀ j, hexI diamond j = 0 := by
    intro j; unfold hexI IsHex diamond
    rw [if_neg]
    intro h
    have h2 : ((j - 1 : ℤ) : ZMod 3) + 2 = ((j + 1 : ℤ) : ZMod 3) := by push_cast; ring
    rw [h] at h2
    have : (2 : ZMod 3) = 0 := by simpa using h2
    exact absurd this (by decide)
  unfold Phi20; simp only [h]; split_ifs <;> ring

/-- **Theorem 5 (b) of #102 at length 20.** For every stacking `σ` and every site `v` of it, the number of polygons of
length 20 through `v` is diamond's number minus #102's law term at length 20, `Phi20 σ v`. -/
theorem theorem5b_20 {σ : ℤ → ZMod 3} (hσ : IsStacking σ) {v : Atom} (hv : IsSite σ v) :
    ((Polys σ v 20).ncard : ℤ) = (Polys diamond (0, (0, 0), 0) 20).ncard - Phi20 σ v := by
  have key : F20 σ v = F20 diamond (0, (0, 0), 0) := by
    obtain ⟨j, p, u⟩ := v
    rw [F20_shift σ (-j) (j, p, u)]
    set σ1 : ℤ → ZMod 3 := fun i => σ (i - -j) with hσ1
    have hs1 : shiftA (-j) (j, p, u) = (0, p, u) := by simp [shiftA]
    rw [hs1]
    have hσ1s : IsStacking σ1 := isStacking_shiftL hσ j
    have hv1 : IsSite σ1 (0, p, u) := by unfold IsSite at hv ⊢; simpa [hσ1] using hv
    obtain ⟨σ2, hσ2s, hv2, h2⟩ : ∃ σ2 : ℤ → ZMod 3, IsStacking σ2 ∧ IsSite σ2 (0, p, 0) ∧
        F20 σ1 (0, p, u) = F20 σ2 (0, p, 0) := by
      fin_cases u
      · exact ⟨σ1, hσ1s, hv1, rfl⟩
      · refine ⟨mirS σ1, mirS_isStacking hσ1s, ?_, ?_⟩
        · have := isSite_mirA hv1; simpa [mirA] using this
        · show F20 σ1 (0, p, 1) = F20 (mirS σ1) (0, p, 0)
          rw [← F20_mir σ1 (0, p, 1)]
          congr 1
    rw [h2]
    have hd : ((-p).1 : ZMod 3) = -σ2 0 ∧ ((-p).2 : ZMod 3) = -σ2 0 := by
      unfold IsSite at hv2; simp only at hv2
      refine ⟨?_, ?_⟩ <;> simp only [Prod.fst_neg, Prod.snd_neg, Int.cast_neg, hv2.1, hv2.2] <;> rfl
    rw [F20_pos σ2 hd (0, p, 0)]
    have hp : posA (-p) (0, p, 0) = (0, (0, 0), 0) := by simp [posA]; rfl
    rw [hp]
    set σ3 : ℤ → ZMod 3 := fun i => σ2 i + -σ2 0 with hσ3
    have hσ3s : IsStacking σ3 := isStacking_addL hσ2s _
    have hv3 : IsSite σ3 (0, (0, 0), 0) := by
      unfold IsSite
      refine ⟨?_, ?_⟩ <;> simp only [hσ3, Int.cast_zero] <;> exact (add_neg_cancel _).symm
    have hvd : IsSite diamond (0, (0, 0), 0) := by unfold IsSite diamond; simp
    exact corollaryF20 hσ3s diamond_isStacking hv3 hvd
  unfold F20 at key
  rw [Phi20_diamond, add_zero] at key
  linarith

end LoopEqualityProof
